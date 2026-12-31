extends Node3D
## POC-04U. Local W/SW cliff and retreating mainland margin. All scene
## units are illustrative, not metres or a registered historical terrain patch.
const MANIFEST:="res://data_medieval_urk_hypothesis/manifest.json"
const LAND:=Color("#719561")
const COAST:=Color("#b9af7d")
const WATER:=Color("#477e99")
const NX:=161
const NZ:=103
const TILL:=Color("#a07351")
const TURF:=Color("#638754")
const SHORE:=Color("#92c7c2")
var near_water:MeshInstance3D
var north:Label3D
var coast_label:Label3D
var view_id:="overview"
# The guide, relief envelope, route and wave exposure are time independent.
# Cache those fields for playback. The moving shore is sampled afresh.
var _form:=PackedVector4Array()
var _neck:=PackedVector2Array()
var _base_pos:=PackedVector2Array()
var _surface:=PackedVector4Array()
var _indices:=PackedInt32Array()
var _sea_positions:=PackedVector3Array()
var _sea_normals:=PackedVector3Array()
var samples_baked:=false
var shore_driver:RefCounted
const XMIN:=-3.25
const XMAX:=3.25
const ZMIN:=-2.05
const ZMAX:=2.05
var spec:Dictionary
var main_center:Vector2
var church_center:Vector2
var fort_center:Vector2
var replacement_center:Vector2
var road_points:Array[Vector2]=[]
var extension_points:Array[Vector2]=[]
var keys:Array
var later_guide:Array[Vector2]=[]
var ground:MeshInstance3D
var street:MeshInstance3D
var extension:MeshInstance3D
var church:Node3D
var fort:Node3D
var replacement:Node3D
var farm_nodes:Array[Node3D]=[]
const FARM_EXAMPLES:=[Vector2(.04,.17),Vector2(-.37,.05),Vector2(-.73,.19)]
var church_label:Label3D
var street_label:Label3D
var extension_label:Label3D
var year:float=-1.0
var road_segments:=0
var extension_segments:=0
var earth_path:=false
var current_values:Vector3
var camera:Camera3D

func vec(a:Array)->Vector2:return Vector2(float(a[0]),float(a[1]))

func configure()->void:
	spec=JSON.parse_string(FileAccess.get_file_as_string(MANIFEST))
	var m:Dictionary=spec.model
	main_center=vec(m.main_center)
	church_center=vec(m.church_center)
	fort_center=vec(m.fort_center)
	replacement_center=vec(m.new_church_center)
	for p in m.road:road_points.append(vec(p))
	for p in m.extension:extension_points.append(vec(p))
	keys=m.keyframes
	var guide:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data_medieval_urk_hypothesis/later_shape_guide_04S.json"))
	for point in guide.outline_1652:later_guide.append(vec(point))
	var env:=WorldEnvironment.new()
	var environment:=Environment.new()
	environment.background_mode=Environment.BG_COLOR
	environment.background_color=WATER
	environment.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color=Color("#ffffff")
	environment.ambient_light_energy=0.59
	env.environment=environment
	add_child(env)
	var sun:=DirectionalLight3D.new()
	sun.rotation_degrees=Vector3(-47,-51,0)
	sun.light_energy=0.81
	add_child(sun)
	var sea:=MeshInstance3D.new()
	var plane:=PlaneMesh.new()
	plane.size=Vector2(40,40)
	sea.mesh=plane
	sea.position.y=-.003
	sea.material_override=material(WATER)
	sea.material_override.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	add_child(sea)
	near_water=MeshInstance3D.new()
	near_water.name="ShoreWater"
	var water_mat:=material(Color.WHITE)
	water_mat.vertex_color_use_as_albedo=true
	water_mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	near_water.material_override=water_mat
	add_child(near_water)
	ground=MeshInstance3D.new()
	ground.name="MovingTerrain"
	var terrain_mat:=material(Color.WHITE)
	terrain_mat.vertex_color_use_as_albedo=true
	ground.material_override=terrain_mat
	add_child(ground)
	street=MeshInstance3D.new()
	street.name="OudeStraatCorridor"
	street.material_override=material(Color("#c9bc9b"))
	add_child(street)
	extension=MeshInstance3D.new()
	extension.name="ProposedSeawardContinuation"
	extension.material_override=material(Color("#e7c37d"))
	add_child(extension)
	church=building(false,"Oude kerk (geschat)",Color("#d3c5ac"))
	church_label=church.get_node("Label")
	fort=building(true,"Sterkte (plek geschat)",Color("#896d50"))
	fort.get_node("Label").position=Vector3(.34,.58,.18)
	replacement=building(false,"Nieuwe kerk",Color("#d3c5ac"))
	replacement.get_node("Label").position=Vector3(.06,.38,.48)
	# Representative farmsteads only: the evidence supports a farm ribbon,
	# not these individual sites, counts, plans or construction materials.
	for p in FARM_EXAMPLES:
		var farm:=Node3D.new()
		add_child(farm)
		box(farm,Vector3(.20,.095,.13),Vector3(0,.0475,0),Color("#b5a085"))
		box(farm,Vector3(.23,.095,.16),Vector3(0,.1425,0),Color("#8c7852"),true)
		farm_nodes.append(farm)
	street_label=label3d("Oude Straat")
	add_child(street_label)
	extension_label=label3d("Mogelijk vervolg")
	add_child(extension_label)
	coast_label=label3d("Keileemklif")
	add_child(coast_label)
	north=label3d("N")
	north.position=Vector3(2.83,.08,-1.69)
	add_child(north)
	camera=Camera3D.new()
	camera.projection=Camera3D.PROJECTION_ORTHOGONAL
	camera.size=4.65
	camera.near=0.1
	camera.far=60
	add_child(camera)
	camera.current=true
	set_view("overview")

func set_view(mode:String)->void:
	if mode not in ["overview","cliff","top"]:return
	view_id=mode
	match mode:
		"cliff":
			camera.size=3.1
			camera.position=Vector3(-5.9,3.2,5.25)
			camera.look_at(Vector3(-.20,.23,0),Vector3.UP)
		"top":
			camera.size=4.10
			camera.position=Vector3(0,8,0)
			camera.look_at(Vector3.ZERO,Vector3.FORWARD)
		_:
			camera.size=4.05
			camera.position=Vector3(0,6.2,7.8)
			camera.look_at(Vector3(0,.09,0),Vector3.UP)
	north.visible=mode!="cliff"
	coast_label.visible=mode=="cliff"
	if year>=0:_update_labels()

func _update_labels()->void:
	var close_up:=view_id=="cliff"
	var above:=view_id=="top"
	var road_mid:=road_points[1].lerp(road_points[2],.45)
	street_label.position=Vector3(road_mid.x-.12,height_at(road_mid,current_values)+.46,road_mid.y-.36)
	street_label.visible=not close_up
	var link_mid:=extension_points[1]
	extension_label.visible=year<1570 and not close_up
	extension_label.position=Vector3(link_mid.x-.07,height_at(link_mid,current_values)+.11,link_mid.y+.41)
	church_label.position=Vector3(-.01,.495,-.32 if above else -.12)
	fort.get_node("Label").position=Vector3(.37,.53,.36 if above else .04)
	replacement.get_node("Label").position=Vector3(.28,.53,.47 if above else .06)
	coast_label.position=Vector3(-1.32,.02,1.26)
	for lab in [street_label,extension_label,church_label,fort.get_node("Label"),replacement.get_node("Label"),north,coast_label]:
		lab.pixel_size=.00338 if close_up else .00435


func material(c:Color)->StandardMaterial3D:
	var mat:=StandardMaterial3D.new()
	mat.albedo_color=c
	mat.roughness=1.0
	mat.cull_mode=BaseMaterial3D.CULL_DISABLED
	return mat

func label3d(value:String)->Label3D:
	var label:=Label3D.new()
	label.text=value
	label.font_size=48
	label.pixel_size=0.0048
	label.modulate=Color("#fff4d7")
	label.outline_modulate=Color("#20323c")
	label.outline_size=10
	label.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	label.no_depth_test=true
	return label

func box(parent:Node3D,dimensions:Vector3,offset:Vector3,c:Color,roof:bool=false)->void:
	var node:=MeshInstance3D.new()
	# Diagram-scale massing: not actual dimensions.
	dimensions*=.72
	offset*=.72
	if roof:
		var mesh:=PrismMesh.new()
		mesh.size=dimensions
		node.mesh=mesh
	else:
		var mesh:=BoxMesh.new()
		mesh.size=dimensions
		node.mesh=mesh
	node.position=offset
	node.material_override=material(c)
	parent.add_child(node)

func building(is_fort:bool,caption:String,wall:Color)->Node3D:
	var parent:=Node3D.new()
	add_child(parent)
	if is_fort:
		# Restrained fortified house mass; no conjectural towers or castle plan.
		box(parent,Vector3(.36,.27,.31),Vector3(0,.135,0),wall)
		box(parent,Vector3(.42,.16,.36),Vector3(0,.35,0),Color("#574f43"),true)
	else:
		box(parent,Vector3(.22,.20,.34),Vector3(0,.10,0),wall)
		box(parent,Vector3(.27,.13,.39),Vector3(0,.265,0),Color("#655951"),true)
		box(parent,Vector3(.115,.35,.13),Vector3(0,.175,.17),wall)
		box(parent,Vector3(.15,.12,.17),Vector3(0,.41,.17),Color("#655951"),true)
	var title:=label3d(caption)
	title.name="Label"
	title.position.y=.50 if not is_fort else .49
	parent.add_child(title)
	return parent

func values_for(t:float)->Vector3:
	for i in range(keys.size()-1):
		var a:Array=keys[i]
		var b:Array=keys[i+1]
		if t<=float(b[0]):
			return Vector3(a[1],a[2],a[3]).lerp(Vector3(b[1],b[2],b[3]),clampf(inverse_lerp(float(a[0]),float(b[0]),t),0,1))
	var a:Array=keys.back()
	return Vector3(a[1],a[2],a[3])

# Signed distance to a heavily generalized, unitless later-landform guide.
# Not a historical coastline; broad recognizable SW/NE orientation only.
func _later_landform(p:Vector2)->float:
	var nearest:=INF
	var inside:=false
	for i in range(later_guide.size()):
		var a:=later_guide[i]
		var b:=later_guide[(i+1)%later_guide.size()]
		var e:=b-a
		var q:=p-a
		nearest=minf(nearest,(q-e*clampf(q.dot(e)/maxf(e.length_squared(),.000001),0,1)).length())
		if (a.y>p.y)!=(b.y>p.y) and p.x<(b.x-a.x)*(p.y-a.y)/(b.y-a.y)+a.x:inside=not inside
	return nearest if inside else -nearest

# Smooth union for rounded MODEL terrain; not a geographical interpolation.
func _soft_union(a:float,b:float,k:float)->float:
	var h:=maxf(k-absf(a-b),0.0)/k
	return maxf(a,b)+h*h*k*.25

# Exposure describes only the part of the bult that faces W/SW. The
# cliff dies out before reaching the low NE shore or the church islet.
func exposure(p:Vector2)->float:
	var west:=(1.0-smoothstep(-1.04,-.52,p.x))*smoothstep(-.27,.24,p.y)
	var sw:=(1.0-smoothstep(-.59,.20,p.x))*smoothstep(.18,.75,p.y)
	return smoothstep(-1.83,-1.35,p.x)*maxf(west,sw)

func _fixed_form(p:Vector2)->Vector4:
	var main:=_later_landform(p)+.065
	var core:=.55-Vector2((p.x-main_center.x)*.84,(p.y-main_center.y)*1.28).length()
	var shoulder:=.47-Vector2(p.x+.60,(p.y-.035)*1.38).length()
	main=_soft_union(_soft_union(main,core,.12),shoulder,.11)
	var apron:=.43-Vector2((p.x+.48)*.96,(p.y-.68)*1.70).length()
	main=_soft_union(main,apron,.08)
	var e:=exposure(p)
	main+=.024*sin(6.3*p.x+2*p.y)*sin(5.1*p.y-1.7*p.x)
	main+=e*(.016*sin(10.2*p.x+7.7*p.y)+.008*sin(19.0*p.y-7.1*p.x))
	var q:=p-church_center
	# Tapered WNW remnant. The centre follows the owner's proposed route.
	var dist:=Vector2(q.x*.97,(q.y+q.x*.16)*1.42).length()
	var notch:=sin(q.x*10.0+q.y*5.0)*sin(q.y*8.0-q.x*3.0)
	return Vector4(main,e,dist,notch)

func _link_profile(p:Vector2)->Vector2:
	# Nearest point on the gently bent route. These are dimensionless
	# land-width controls, independent of the painted path width.
	var best:=Vector2(INF,0)
	for i in range(extension_points.size()-1):
		var a:=extension_points[i]
		var along:=extension_points[i+1]-a
		var t:=clampf((p-a).dot(along)/along.length_squared(),0.0,1.0)
		var dist:=p.distance_to(a+along*t)
		if dist<best.x:best=Vector2(dist,.90+.13*sin(t*PI))
	return best

func _coast(p:Vector2,v:Vector3,form:Vector4,neck:Vector2)->float:
	# A persistent inland bult with faster loss of exposed margins.
	# The extra late change illustrates the beacon account. Its extent
	# is a visual choice, never a conversion of the reported metres.
	var growth:=v.x-1.34
	var late:=.055*smoothstep(1.342,1.357,v.x)
	var main:=form.x+.15*growth+form.y*(.47*growth+late)
	var remnant:=(v.y if v.y>0 else v.y*5.0)-form.z
	if v.y>0 and form.z<1.55:
		var q:=p-church_center
		var lobe:=v.y*.57-Vector2((q.x+v.y*.42)*1.12,(q.y-v.y*.10)*1.48).length()
		remnant=_soft_union(remnant,lobe,minf(.075,v.y*.24))
		remnant+=minf(.022,v.y*.08)*form.w
	# Withdraw the graphic fringe as well, avoiding a ghost causeway
	# across the sea after the neck and later the remnant disappear.
	var link:=(v.z*neck.y if v.z>0 else v.z*6.25)-neck.x
	if v.z>0:return _soft_union(_soft_union(main,link,.045),remnant,.045)
	return maxf(main,maxf(remnant,link))

func score(p:Vector2,v:Vector3)->float:
	return _coast(p,v,_fixed_form(p),_link_profile(p))

func _fixed_relief(p:Vector2)->Vector4:
	# A broad high shoulder on the seaward side, grading out to the NE.
	var q:=p-main_center
	var crest:=Vector2(q.x*(.76 if q.x<0 else .96),q.y*(1.58 if q.y<0 else 1.16))
	var top:=.495*exp(-crest.length_squared())
	var tail:=.10*exp(-Vector2((p.x-1.55)*.76,(p.y+.64)*1.3).length_squared())
	var church_q:=p-church_center
	# Broad dry crown for the enlarged church symbol. Avoid a pointed
	# radial peak that would support only the centre of the building.
	var crown:=maxf(0.0,Vector2(church_q.x*1.42,church_q.y*1.95).length()-.41)
	var mound:=.079*exp(-crown*crown)
	var cap:=.063+maxf(maxf(top,tail),mound)
	# Feet of the scarp vary along the edge. This is a drawing treatment.
	var width:=.127+.018*sin(13*p.x+8*p.y)+.009*sin(7*p.x-20*p.y)
	var turf:=.5+.23*sin(3.2*p.x+2.8*p.y)+.18*sin(6.3*p.y-4.1*p.x)
	var face:=.5+.31*sin(17*p.x-11*p.y)+.16*sin(46*p.x-23*p.y)
	return Vector4(cap,width,turf,face)

func _height(d:float,e:float,profile:Vector4,x:float)->float:
	if d<=0:return maxf(-.14,d*.60)
	# The moving land/water intersection drives both the lip and the toe.
	# A short steep rise in exposed till, broad ramp in the lowland.
	var bank:=smoothstep(0,lerpf(.136,.34,smoothstep(church_center.x+.26,church_center.x+.76,x)),d)
	var scarp:=.12*smoothstep(0,.035,d)+.88*smoothstep(.025,profile.y,d)
	return profile.x*lerpf(bank,scarp,e)

func height_at(p:Vector2,v:Vector3)->float:
	return _height(score(p,v),exposure(p),_fixed_relief(p),p.x)

func _land_colour(d:float,e:float,profile:Vector4)->Color:
	var grass:=LAND.lerp(TURF,clampf(profile.x*1.24+profile.z*.17,0,1))
	var bank:=COAST.lerp(grass,smoothstep(0,.15,d))
	if e<.001:return bank
	var slope:=TILL.lerp(Color("#c59869"),profile.w)
	var face:=Color("#887357").lerp(slope,smoothstep(.018,.060,d))
	face=face.lerp(grass,smoothstep(profile.y*.72,profile.y*1.12,d))
	return bank.lerp(face,e)

func _bake_samples()->void:
	# Only done on the first visit to the 3D detail. The terrain and
	# shallow-water meshes share grid coordinates and triangle topology.
	var dx:=(XMAX-XMIN)/(NX-1)
	var dz:=(ZMAX-ZMIN)/(NZ-1)
	_indices.resize(6*(NX-1)*(NZ-1))
	var k:=0
	for z in range(NZ):
		for x in range(NX):
			var p:=Vector2(XMIN+x*dx,ZMIN+z*dz)
			_base_pos.append(p)
			_form.append(_fixed_form(p))
			_neck.append(_link_profile(p))
			_surface.append(_fixed_relief(p))
			_sea_positions.append(Vector3(p.x,0,p.y))
			_sea_normals.append(Vector3.UP)
			if x==NX-1 or z==NZ-1:continue
			var i:=z*NX+x
			_indices[k]=i
			_indices[k+1]=i+1
			_indices[k+2]=i+NX
			_indices[k+3]=i+1
			_indices[k+4]=i+NX+1
			_indices[k+5]=i+NX
			k+=6
	samples_baked=true

func _surface_mesh(verts:PackedVector3Array,normals:PackedVector3Array,colors:PackedColorArray)->ArrayMesh:
	var arrays:=[]
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX]=verts
	arrays[Mesh.ARRAY_NORMAL]=normals
	if not colors.is_empty():arrays[Mesh.ARRAY_COLOR]=colors
	arrays[Mesh.ARRAY_INDEX]=_indices
	var mesh:=ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	return mesh

func _ground_mesh(v:Vector3)->ArrayMesh:
	if not samples_baked:_bake_samples()
	var verts:=PackedVector3Array()
	var normals:=PackedVector3Array()
	var colors:=PackedColorArray()
	var sea_colors:=PackedColorArray()
	var dx:=(XMAX-XMIN)/(NX-1)
	var dz:=(ZMAX-ZMIN)/(NZ-1)
	for i in range(NX*NZ):
		var p:=_base_pos[i]
		var form:=_form[i]
		var profile:=_surface[i]
		var d:=_coast(p,v,form,_neck[i])
		verts.append(Vector3(p.x,_height(d,form.y,profile,p.x),p.y))
		colors.append(_land_colour(d,form.y,profile))
		# The water tint follows the visible shore. Fade before the edge
		# of the mesh so that it meets the outer sea without a rectangle.
		var edge:=minf(XMAX-absf(p.x),ZMAX-absf(p.y))
		var wet:=smoothstep(0,.17,edge)*(.52*smoothstep(-.24,0,d)+.37*smoothstep(-.05,0,d))
		sea_colors.append(WATER.lerp(SHORE,wet))
	for z in range(NZ):
		for x in range(NX):
			var i:=z*NX+x
			var left:=verts[i-1 if x>0 else i].y
			var right:=verts[i+1 if x<NX-1 else i].y
			var top:=verts[i-NX if z>0 else i].y
			var bottom:=verts[i+NX if z<NZ-1 else i].y
			normals.append(Vector3((left-right)/(2*dx),1,(top-bottom)/(2*dz)).normalized())
	near_water.mesh=_surface_mesh(_sea_positions,_sea_normals,sea_colors)
	return _surface_mesh(verts,normals,colors)

func _road_mesh(points:Array[Vector2],v:Vector3,dashed:bool)->Dictionary:
	var vertices:=PackedVector3Array()
	var normals:=PackedVector3Array()
	var count:=0
	for i in range(points.size()-1):
		var a:=points[i]
		var b:=points[i+1]
		var n:=(b-a).normalized().orthogonal()*.029
		var steps:=maxi(1,ceili(a.distance_to(b)/.035))
		for j in range(steps):
			if dashed and not earth_path and j%4>=2:continue
			var p:=a.lerp(b,float(j)/steps)
			var q:=a.lerp(b,float(j+1)/steps)
			var corners:=[p-n,p+n,q-n,q+n]
			var dry:=true
			for c in corners:
				if score(c,v)<=.035:dry=false
			if not dry:continue
			for k in [0,2,1,1,2,3]:
				var c:Vector2=corners[k]
				vertices.append(Vector3(c.x,height_at(c,v)+.012,c.y))
				normals.append(Vector3.UP)
			count+=1
	var mesh:=ArrayMesh.new()
	if not vertices.is_empty():
		var arrays:=[]
		arrays.resize(Mesh.ARRAY_MAX)
		arrays[Mesh.ARRAY_VERTEX]=vertices
		arrays[Mesh.ARRAY_NORMAL]=normals
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	return {"mesh":mesh,"count":count}

func pose(node:Node3D,p:Vector2,v:Vector3)->void:
	node.position=Vector3(p.x,maxf(0.0,height_at(p,v)),p.y)

func _place_link(values:Vector3)->void:
	var proposed:=_road_mesh(extension_points,values,true)
	extension.mesh=proposed.mesh
	extension_segments=proposed.count

func sample_shore(t:float)->void:
	var values:=values_for(t)
	if shore_driver.shown==values:return
	shore_driver.sample(values)
	# Through the breach use the fractional shore test for the road too.
	if year>=1568. and year<=1570.:_place_link(values)

func set_year(value:float)->void:
	if value==year:return
	year=value
	current_values=values_for(year)
	if shore_driver:shore_driver.sample(current_values)
	else:ground.mesh=_ground_mesh(current_values)
	var known:=_road_mesh(road_points,current_values,false)
	_place_link(current_values)
	street.mesh=known.mesh
	road_segments=known.count
	pose(church,church_center,current_values)
	pose(fort,fort_center,current_values)
	pose(replacement,replacement_center,current_values)
	church.visible=year<1600 and score(church_center,current_values)>0
	church_label.text="Oude kerk (geschat)"
	fort.visible=year>=1381 and year<1450
	replacement.visible=year>=1600
	for i in range(farm_nodes.size()):
		pose(farm_nodes[i],FARM_EXAMPLES[i],current_values)
		farm_nodes[i].visible=score(FARM_EXAMPLES[i],current_values)>.12
	_update_labels()
