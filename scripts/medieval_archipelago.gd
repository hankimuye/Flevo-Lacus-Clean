extends Node3D
## POC-04T. Scenario layer in the same display frame as the original atlas.
## Coordinates are model slots, not a reconstruction of historical site coordinates.
const DATA:="res://data_medieval_archipelago/"
const N:=129
const STEP:=128.0
const MIN:=-8192.0
const PEAT:=Color("#719561")
const COAST:=Color("#b9af7d")
const CLAY:=Color("#4c7451")
var spec:Dictionary
var frames:Array[Dictionary]=[]
var ground:=MeshInstance3D.new()
var water:=MeshInstance3D.new()
var terrain_material:=StandardMaterial3D.new()
var indices:=PackedInt32Array()
var heights:=PackedFloat32Array()
var distances:=PackedFloat32Array()
var towns:Array[Node3D]=[]
var river:Label3D
var year:float=-1
var dry_count:=0

func configure()->bool:
	var parsed=JSON.parse_string(FileAccess.get_file_as_string(DATA+"manifest.json"))
	if not parsed is Dictionary or parsed.get("format")!="flevo-lacus-archipelago-scenario-v1":return false
	spec=parsed
	if int(spec.grid.samples)!=N or float(spec.grid.step_m_display)!=STEP:return false
	if FileAccess.get_sha256("res://data_historical/manifest.json")!=spec.source.source_manifest_sha256:return false
	for f in spec.files:
		var path:String=DATA+str(f.file)
		var data:=FileAccess.get_file_as_bytes(path)
		if data.size()!=N*N*4 or FileAccess.get_sha256(path)!=f.sha256:return false
		frames.append({"year":float(f.year),"d":data.to_float32_array()})
	if frames.size()<2 or frames.front().year!=800.0 or frames.back().year!=1500.0:return false
	terrain_material.vertex_color_use_as_albedo=true
	terrain_material.roughness=1.0
	terrain_material.cull_mode=BaseMaterial3D.CULL_DISABLED
	ground.material_override=terrain_material
	ground.name="ScenarioTerrain"
	add_child(ground)
	var plane:=PlaneMesh.new()
	plane.size=Vector2(16384,16384)
	water.mesh=plane
	water.material_override=material(Color("#477e99"))
	water.name="ScenarioWater"
	add_child(water)
	for j in range(N-1):
		for i in range(N-1):
			var a:=j*N+i
			indices.append_array(PackedInt32Array([a,a+1,a+N,a+1,a+N+1,a+N]))
	for s in spec.settlements:
		var town:=Node3D.new()
		town.name=str(s.name).replace("/","_")
		add_child(town)
		towns.append(town)
		# Overview symbols: a few roofed farm masses and chapel, not building plans.
		for p in [Vector2(-95,-48),Vector2(50,-28),Vector2(-45,80)]:
			box(town,Vector3(76,38,53),Vector3(p.x,19,p.y),Color("#c5b298"))
			var roof:=MeshInstance3D.new()
			var prism:=PrismMesh.new()
			prism.size=Vector3(79,24,57)
			roof.mesh=prism
			roof.position=Vector3(p.x,50,p.y)
			roof.material_override=material(Color("#846951"))
			town.add_child(roof)
		box(town,Vector3(48,64,48),Vector3(105,32,63),Color("#dfccb0"))
		box(town,Vector3(27,95,27),Vector3(105,47.5,35),Color("#987c60"))
		var name_label:=make_label(str(s.name))
		name_label.position=Vector3(0,170,0)
		town.add_child(name_label)
	river=make_label("Naeghel • verloop geschat")
	river.modulate=Color("#b9e8f3")
	river.pixel_size=6.0
	add_child(river)
	hide()
	return true

func material(c:Color)->StandardMaterial3D:
	var m:=StandardMaterial3D.new()
	m.albedo_color=c
	m.roughness=1
	return m

func box(parent:Node3D,size:Vector3,pos:Vector3,c:Color)->MeshInstance3D:
	var b:=MeshInstance3D.new()
	var m:=BoxMesh.new()
	m.size=size
	b.mesh=m
	b.position=pos
	b.material_override=material(c)
	parent.add_child(b)
	return b

func make_label(value:String)->Label3D:
	var label:=Label3D.new()
	label.text=value
	label.font_size=42
	label.pixel_size=8.0
	label.outline_size=9
	label.modulate=Color("#fff5d8")
	label.outline_modulate=Color("#21313b")
	label.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	label.no_depth_test=true
	return label

func sample_index(x:float,z:float)->int:
	return clampi(roundi((z-MIN)/STEP),0,N-1)*N+clampi(roundi((x-MIN)/STEP),0,N-1)

func clay_hill(x:float,z:float)->float:
	# Schematic asymmetric keileem hill: steep western flank, gentler NE flank.
	# Display exaggerated to read at this scale. No historical datum.
	var dx:=x+300.0
	var dz:=z-120.0
	var wx:=450.0 if dx<0.0 else 1100.0
	var wz:=900.0 if dz<0.0 else 550.0
	return exp(-pow(dx/wx,2)-pow(dz/wz,2))

func select_year(value:float)->void:
	var t:=clampf(value,800.0,1500.0)
	if year==t:return
	year=t
	var a:Dictionary=frames.front()
	var b:Dictionary=frames.back()
	for k in range(frames.size()-1):
		if t<=float(frames[k+1].year):
			a=frames[k]
			b=frames[k+1]
			break
	var u:=inverse_lerp(float(a.year),float(b.year),t)
	var da:PackedFloat32Array=a.d
	var db:PackedFloat32Array=b.d
	distances.resize(N*N)
	heights.resize(N*N)
	var verts:=PackedVector3Array()
	var colors:=PackedColorArray()
	var normals:=PackedVector3Array()
	verts.resize(N*N);colors.resize(N*N);normals.resize(N*N)
	dry_count=0
	for j in range(N):
		for i in range(N):
			var k:=j*N+i
			var x:=MIN+i*STEP
			var z:=MIN+j*STEP
			var d:=lerpf(da[k],db[k],u)
			distances[k]=d
			var hill:=clay_hill(x,z)
			var h:=clampf(d*.035,-12.0,18.0)
			if d>0.0:
				dry_count+=1
				# Abrupt boulder-clay/peat relief contrast; coast remains low
				# at the emergence line so no dry land is rendered under water.
				h+=85.0*hill*clampf(d/96.0,0.0,1.0)
			heights[k]=h
			verts[k]=Vector3(x,h,z)
			colors[k]=COAST.lerp(PEAT,clampf(d/250.0,0.0,1.0)).lerp(CLAY,clampf(hill*1.35,0.0,1.0)) if d>0 else COAST
	for j in range(N):
		for i in range(N):
			var k:=j*N+i
			var dx:float=(heights[j*N+mini(N-1,i+1)]-heights[j*N+maxi(0,i-1)])/(STEP*float(mini(N-1,i+1)-maxi(0,i-1)))
			var dz:float=(heights[mini(N-1,j+1)*N+i]-heights[maxi(0,j-1)*N+i])/(STEP*float(mini(N-1,j+1)-maxi(0,j-1)))
			normals[k]=Vector3(-dx,1,-dz).normalized()
	var arrays:=[]
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX]=verts
	arrays[Mesh.ARRAY_NORMAL]=normals
	arrays[Mesh.ARRAY_COLOR]=colors
	arrays[Mesh.ARRAY_INDEX]=indices
	var mesh:=ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	ground.mesh=mesh
	for k in range(towns.size()):
		var s:Dictionary=spec.settlements[k]
		var town:Node3D=towns[k]
		var x:=float(s.x)
		var z:=float(s.z)
		var i:=sample_index(x,z)
		# Require all symbol footprints to remain dry, rather than floating.
		var dry:=true
		for p in [Vector2(-150,-100),Vector2(150,-100),Vector2(-150,120),Vector2(150,120),Vector2.ZERO]:
			if distances[sample_index(x+p.x,z+p.y)]<=64.0:dry=false
		town.visible=t>=float(s.from) and t<float(s.until) and dry
		town.position=Vector3(x,heights[i],z)
	# Locate label only over actual model water north of Urk. No false
	# line or exact historic river geometry is traced into the source.
	river.visible=t<1250.0
	var progress:=clampf((t-900)/200,0,1)
	var desired:=Vector2(lerpf(-500,1600,progress),lerpf(-2900,-3500,progress))
	var best:=INF
	var point:=desired
	for j in range(1,63):
		for i in range(45,99):
			var k:=j*N+i
			if distances[k]>-128:continue
			var p:=Vector2(MIN+i*STEP,MIN+j*STEP)
			var ds:=p.distance_squared_to(desired)
			if ds<best:best=ds;point=p
	river.position=Vector3(point.x,80,point.y)
	river.visible=river.visible and best<INF
