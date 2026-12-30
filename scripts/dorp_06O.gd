extends "res://scripts/dorp_05U.gd"
## The original unitless shoreline and route, dressed at the local scale.
## Dates for additional homes, vegetation and the crossing are illustration
## intervals, not construction dates, censuses or a documented itinerary.
const Beacons=preload("res://scripts/bakens_06O.gd")
const Boat=preload("res://scripts/schuit_06O.gd")
const Farm=preload("res://scripts/boerderij_06M.gd")
const Grove=preload("res://scripts/grove_mesh_06C.gd")
const People=preload("res://scripts/mensen_06G.gd")
const Stock=preload("res://scripts/vee_06H.gd")
const Field=preload("res://scripts/ontginning_06M.gd")
const Hut=preload("res://scripts/hut_06G.gd")
const Wattle=preload("res://scripts/erf_06K.gd")
const TRANSIT:=Vector2(-1.197,-.28)
const LANDING:=Vector2(-1.784,-.506)
# The same two places can be recognised on either side of the flood.
const PASTURE:=[Vector2(-1.60,-.133),Vector2(-1.994,-.212)]
var traps:Array[MeshInstance3D]=[]
var pasture:Array[MeshInstance3D]=[]
var village:=Node3D.new()
var plants:=Node3D.new()
var animals:=Node3D.new()
var boat:MeshInstance3D
var coal_light:MeshInstance3D
var smacks:Array[MeshInstance3D]=[]
const LOOKOUT:=Vector2(-.852,.615)
var houses:Array[MeshInstance3D]=[]
var _furniture:Array[MeshInstance3D]=[]
var _windows:Array[Vector3]=[]
var _surface:ShaderMaterial
var _sea:ShaderMaterial
var _stamp:=-1.

func _mesh(parent:Node3D,form:ArrayMesh)->MeshInstance3D:
	var obj:=MeshInstance3D.new()
	obj.mesh=form
	parent.add_child(obj)
	# Shared faceted materials follow the same zoom handover as the road.
	var mat:StandardMaterial3D=form.surface_get_material(0)
	_materials[mat.get_instance_id()]=mat
	return obj

func _chapel(body:Node3D,old:bool)->void:
	_mesh(body,Beacons.nave() if old else Beacons.successor())

func _belfry(body:Node3D)->void:
	_mesh(body,Beacons.tower())

func _fortified_house(body:Node3D)->void:
	_mesh(body,Beacons.keep())

# Below the sill, a short plinth intersects the sloping terrain. Above
# the sill, roofs and gables stay level even on the flank of the bult.
static func _house(kind:int,tiles:bool)->ArrayMesh:
	var s:=Farm.Farm.new()
	s.layout(kind)
	if tiles:
		s.straw=Color("be6041" if kind==0 else "8f402c")
		s.daub=Color("deb892" if kind==0 else "c59067")
	s.walls()
	s.roof()
	for side:float in [-1.,1.]:
		var a:=Vector3(-s.x+.39,.04,side*(s.z-.46))
		var b:=Vector3(-a.x,.04,a.z)
		var c:=Vector3(b.x*side,.04,-a.z)
		var foot:=Vector3.DOWN*(10. if kind==2 else 7.5)
		s.quad(a,b,b+foot,a+foot,Vector3.BACK*side,Color("775239"))
		var edge:=Vector3(c.x,.04,a.z)
		s.quad(edge,c,c+foot,edge+foot,Vector3.RIGHT*side,Color("81563b"))
	return s.mesh()

func _place_item(parent:Node3D,model:ArrayMesh,p:Vector2,unit:float,yaw:float,begin:=1300.,end:=1700.)->MeshInstance3D:
	var obj:=_mesh(parent,model)
	obj.position=Vector3(p.x,0.,p.y)
	obj.rotation.y=yaw
	_furniture.append(obj)
	_windows.append(Vector3(begin,end,unit))
	return obj

func install(m)->void:
	super.install(m)
	_surface=m.shore_driver.land
	_sea=m.shore_driver.sea
	# Paint the same road directly on the moving mesh to avoid gaps and
	# floating edges where the western ramp becomes a cliff.
	m.street.hide()
	m.extension.hide()
	for i in m.road_points.size():_surface.set_shader_parameter("lane_"+str(i),m.road_points[i])
	_surface.set_shader_parameter("bend",m.extension_points[1])
	_surface.set_shader_parameter("local_village",true)
	_sea.set_shader_parameter("local_village",true)
	village.name="ErvenOpDeBult"
	plants.name="Begroeiing"
	animals.name="Weidevee"
	for node in [village,plants,animals]:m.add_child(node)
	for child in m.get_children():
		if child is DirectionalLight3D:
			child.shadow_enabled=true
			child.directional_shadow_mode=DirectionalLight3D.SHADOW_ORTHOGONAL
			child.directional_shadow_max_distance=15.
			child.shadow_opacity=.64
			child.shadow_bias=.038
			child.shadow_normal_bias=.36
			child.rotation_degrees=Vector3(-42.,38.,0.)
	var straw:=[_house(0,false),_house(1,false),_house(2,false)]
	var roof:=[_house(0,true),_house(1,true)]
	for j in m.farm_nodes.size():
		var group:Node3D=m.farm_nodes[j].get_node("Boerderij")
		for part in group.get_children():part.hide()
		var house:=_mesh(group,straw[j%2])
		house.scale=Vector3.ONE*(.012 if j==1 else .013)
		houses.append(house)
	# More households on the surviving high ground, in small groups.
	# No exchange of the whole village at a keyframe.
	for row in [
		[-.232,.401,.0104,-.34,1320.,0],[-.894,.375,.0073,-1.32,1350.,2],
		[-.487,.243,.0088,-.49,1372.,1],[.372,.216,.0098,-.18,1410.,0],
		[-.094,.575,.0096,-.39,1432.,0],[.165,.513,.0108,-.72,1452.,1],
		[-.325,.626,.009,-.08,1470.,3],[.393,.442,.0094,-.43,1482.,0],
		[-.808,.594,.0084,-1.05,1509.,1],[.075,.688,.0091,-.23,1526.,4],
		[-.619,.73,.0076,.14,1546.,1],[.542,.284,.0078,-.62,1560.,3],
		[-.051,.035,.0076,-.38,1573.,1],[.313,.663,.009,-.12,1582.,3],
		[.255,.064,.0072,-.09,1594.,4],[-.431,.777,.0081,-.31,1603.,3],
		[.515,.557,.0081,-.14,1625.,1]]:
		var kind:int=row[5]
		var form:ArrayMesh=straw[kind] if kind<3 else roof[kind-3]
		houses.append(_place_item(village,form,Vector2(row[0],row[1]),row[2],row[3],row[4]))
	var hay:=Field._hay()
	for p:Vector2 in [Vector2(-.877,.21),Vector2(.199,.245),Vector2(.584,.437),Vector2(-.257,-.019),Vector2(.788,.232)]:
		_place_item(village,hay,p,.041,.13)
	var fence:=Wattle._hurdle()
	for p:Vector2 in [Vector2(-.71,.315),Vector2(-.61,.347),Vector2(.428,.098),Vector2(.536,.133),Vector2(.639,.168)]:
		_place_item(village,fence,p,.032,AXIS)
	var walkers:=[People.build(0),People.build(2)]
	for j in 7:
		var p:Vector2=[Vector2(-.13,.288),Vector2(-.073,.302),Vector2(.064,.368),Vector2(-.652,.091),Vector2(-.29,.475),Vector2(-.403,.47),Vector2(-.24,.194)][j]
		_place_item(village,walkers[j%2],p,.051,j*2.7,1340.+j*6.)
	_place_item(village,walkers[0],Vector2(-2.165,-.485),.058,1.8,1300.,1598.)
	_place_item(village,walkers[1],Vector2(-2.221,-.455),.054,-.83,1300.,1598.)
	var cattle:=[Stock.build(0),Stock.build(1)]
	# Reuse the farm symbols so grass, people and cattle keep their
	# individual ground tests and normal layer controls on rewind.
	pasture.append(_place_item(village,hay,PASTURE[0],.059,.22))
	pasture.append(_place_item(animals,cattle[0],PASTURE[1],.071,AXIS))
	_place_item(animals,cattle[1],Vector2(-1.823,-.176),.068,AXIS+.14)
	_place_item(village,hay,Vector2(-1.498,-.090),.043,.12)
	var fyke:=preload("res://scripts/fuik_06Y.gd").new().build()
	for j in PASTURE.size():
		var net:=_mesh(village,fyke)
		net.name="Fuik%d"%(j+1)
		net.position=Vector3(PASTURE[j].x,0.,PASTURE[j].y)
		net.rotation.y=-.31 if j==0 else .19
		net.hide()
		traps.append(net)
	for j in 9:
		var p:Vector2=[Vector2(.87,.061),Vector2(.97,.134),Vector2(1.174,-.123),Vector2(1.082,-.192),Vector2(1.32,-.216),Vector2(1.68,-.67),Vector2(1.775,-.58),Vector2(1.99,-.715),Vector2(1.41,.146)][j]
		_place_item(animals,cattle[1 if j in [1,3,7] else 0],p,.074,j*1.88)
	# Sparse trees and short growth on sheltered ground. Keep the exposed
	# western lip and the path to the church legible from above.
	for j in 16:
		var p:Vector2=[Vector2(-.61,-.136),Vector2(-.79,-.069),Vector2(.125,-.051),Vector2(.52,-.061),Vector2(.662,.405),Vector2(.699,.548),Vector2(.743,.465),Vector2(1.24,-.507),Vector2(1.378,-.56),Vector2(1.205,-.61),Vector2(1.75,-1.04),Vector2(2.21,-.851),Vector2(2.363,-.881),Vector2(2.416,-1.028),Vector2(2.016,-.235),Vector2(1.883,-.216)][j]
		_place_item(plants,Grove.build(j%3,j*2),p,.117+.064*absf(sin(3.7*j)),j*2.)
	var tufts:=[Grove.build(3,0),Grove.build(3,1),Grove.build(3,2)]
	for j in 145:
		var p:=Vector2(-2.91+fmod(2.2983*j,5.86),-1.44+fmod(1.837*j,2.5))
		if m.score(p,m.values_for(1350.))<.05:continue
		if p.x<.68 and (m._link_profile(p).x<.158 or absf(p.y-.34*p.x-.338)<.49):continue
		_place_item(plants,tufts[j%3],p,.031+.025*absf(sin(1.71*j)),j*.79)
	# The two successive local maps share the symbols for the early
	# fire and fishery, never geographic coordinates or a claimed scale.
	coal_light=_mesh(village,preload("res://scripts/kerkbaak_06P.gd").early())
	coal_light.hide()
	var fishing:=preload("res://scripts/vissers_06P.gd").fishing(0)
	for j in 3:
		var craft:=_mesh(village,fishing)
		craft.hide()
		smacks.append(craft)
	boat=_mesh(village,Boat.build())
	boat.name="Oversteek"
	boat.hide()
	# The shoal is below the water. Its stones are shown in the water
	# material, so they never become new islands or alter the coast.
	if m.year>=1350.:sample(m,m.year)

# Match the very triangles of the local height mesh. In particular a
# short figure at a bank must follow the rendered surface on a rewind.
static func _height(m,p:Vector2,v:Vector3)->float:
	var uv:Vector2=(p-Vector2(m.XMIN,m.ZMIN))*Vector2((m.NX-1.)/(m.XMAX-m.XMIN),(m.NZ-1.)/(m.ZMAX-m.ZMIN))
	var cell:=Vector2i(uv)
	var d:=uv-Vector2(cell)
	var idx:int=cell.y*m.NX+cell.x
	var corner:=idx
	if d.x+d.y>1.:corner+=m.NX+1
	var heights:=Vector3.ZERO
	var indices:=[corner,idx+1,idx+m.NX]
	for j in 3:
		var k:int=indices[j]
		var q:Vector2=m._base_pos[k]
		var a:Vector4=m._form[k]
		heights[j]=m._height(m._coast(q,v,a,m._neck[k]),a.y,m._surface[k],q.x)
	if corner==idx:return heights.dot(Vector3(1.-d.x-d.y,d.x,d.y))
	return heights.dot(Vector3(d.x+d.y-1.,1.-d.y,1.-d.x))

func _crossing(t:float)->void:
	var w:=smoothstep(1570.,1572.,t)*(1.-smoothstep(1590.,1593.,t))
	boat.visible=w>.001
	if w<=.001:
		_sea.set_shader_parameter("crossing",Vector4.ZERO)
		return
	var u:=smoothstep(1571.,1591.,t)
	var delta:=LANDING-TRANSIT
	var p:=TRANSIT.lerp(LANDING,u)+Vector2(.04,-.14)*sin(PI*u)
	var direction:=(delta+Vector2(.04,-.14)*PI*cos(PI*u)).normalized()
	boat.position=Vector3(p.x,.001,p.y)
	boat.rotation.y=-direction.angle()
	boat.scale=Vector3.ONE*w
	_sea.set_shader_parameter("crossing",Vector4(p.x,p.y,direction.x,direction.y))
	_sea.set_shader_parameter("wake",sin(PI*u)*w)

func sample(m,t:float)->void:
	super.sample(m,t)
	# The painted track is clipped per fragment on the surviving ground.
	m.extension.hide()
	if _stamp==t:return
	_stamp=t
	var v:Vector3=m.values_for(t)
	var settlement:=smoothstep(1380.,1610.,t)
	_surface.set_shader_parameter("yard_time",Vector3(settlement,1.-smoothstep(1568.8,1569.75,t),smoothstep(1580.,1602.,t)))
	_sea.set_shader_parameter("stone_time",smoothstep(1600.,1643.,t))
	# The houses have deep footings. Raise the highest gable just enough
	# to keep it above the steeper north flank of the model.
	for i in 3:
		houses[i].position.y=.061 if i==1 else .029
	for i in _furniture.size():
		var obj:=_furniture[i]
		var interval:=_windows[i]
		var weight:=smoothstep(interval.x,interval.x+14.,t)*(1.-smoothstep(interval.y-4.,interval.y,t))
		var p:=Vector2(obj.position.x,obj.position.z)
		var y:=_height(m,p,v)
		weight*=smoothstep(.012,.062,y)
		obj.visible=weight>.001
		if obj.visible:
			obj.position.y=y+(.021 if obj in houses else 0.)
			obj.scale=Vector3.ONE*(interval.z*weight)
	# Keep the middle of the crossing free. A short animation after
	# submergence shows fishing beside the surviving farms on the Bult.
	for i in traps.size():
		var w:=smoothstep(1569.57,1570.,t) if i==0 else smoothstep(1583.,1591.,t)
		w*=1.-smoothstep(1620.+i*9.,1638.+i*9.,t)
		if w>.001:w*=smoothstep(.012,.06,-_height(m,PASTURE[i],v))
		traps[i].visible=w>.001
		traps[i].scale=Vector3.ONE*maxf(.001,w)
	_crossing(t)
	var beacon:=smoothstep(1616.55,1617.,t)
	coal_light.visible=beacon>.001
	if coal_light.visible:
		coal_light.position=Vector3(LOOKOUT.x,_height(m,LOOKOUT,v),LOOKOUT.y)
		coal_light.scale=Vector3.ONE*(.73*beacon)
	for j in smacks.size():
		var w:=smoothstep(1599.+j*11.,1604.+j*11.,t)
		var theta:=.071*(t-1600.)+j*1.5
		var craft:=smacks[j]
		craft.visible=w>.001
		if craft.visible:
			craft.position=Vector3(-1.16+j*.92+.31*sin(theta),.002,1.39+.092*cos(theta))
			craft.scale=Vector3.ONE*(.72*w)
			craft.rotation.y=.24+.13*cos(theta)
