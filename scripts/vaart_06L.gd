extends "res://scripts/vaarwater_06J.gd"
## The clock has two stays. The year, terrain and shore do not move while
## the pupil watches a single visit, or the short passage of a cog.
const Kit=preload("res://scripts/pacht_06L.gd")
const Actor=preload("res://scripts/kameraar_06L.gd")
const Boat=preload("res://scripts/sloep_06L.gd")
const Shipyard=preload("res://scripts/kogge_06L.gd")
const House=preload("res://scripts/hoeve_06K.gd")
const TIMES:=[[0.,1100.],[10.,1120.],[23.,1180.],[31.,1200.],[45.,1225.],[80.,1225.],
	[94.,1250.],[102.,1280.],[107.,1300.],[120.,1340.],[136.,1340.],[150.,1350.]]
const STOP:=Vector3(-2750.,1.3,74.)
const UNIT:=89.
const TABLE:=Vector3(-1750.,72.,0.)
const VISITOR:=TABLE+Vector3(-57.,0.,0.)
const HOST:=TABLE+Vector3(57.,0.,0.)
const SCALE:=108.
const WALK_END:=Vector3(-1910.,76.,-100.)
const DECK:=Vector3(1.43,.24,0.)
const PORT:=Vector3(-2563.,76.,-81.)
const TRADER_A:=Vector2(-3420.,1140.)
const TRADER_B:=Vector2(-1250.,2350.)
var seconds:=-1.
var landing:=Node3D.new()
var pier:MeshInstance3D
var board:MeshInstance3D
var ferry:Node3D
var oars:Array[MeshInstance3D]=[]
var visitor:=Actor.new()
var host:=Actor.new()
var pouch:MeshInstance3D
var cog:Node3D
var objects:Array[MeshInstance3D]=[]
var shadows:Array[MeshInstance3D]=[]
var clumps:Array[MeshInstance3D]=[]

func window(a:float,b:float,c:float,d:float)->float:
	return Places.window(seconds,a,b,c,d)

func visit()->float:
	return window(31.,45.,80.,94.)

func passage()->float:
	return window(107.,120.,136.,150.)

func view(r,frame:Vector3)->Vector3:
	var near:=visit()
	var sail:=passage()
	var regional:=window(0.,13.,107.,118.)
	var focus:Vector3=r._interpolate(frame,Vector3(5230.,16850.,-1600.),regional)
	var direction:=Vector3(sin(r.bearing),0.,cos(r.bearing))
	var toward:=direction*(1.-top)
	if near>0.:
		var dock:=smoothstep(48.,57.,seconds)
		var pay:=smoothstep(57.,68.,seconds)*(1.-smoothstep(77.,84.,seconds))
		var arrival:=Vector3(-3050.+635.*dock,lerpf(880.,1200.,top),-72.)
		var at:=Vector3(-1678.,lerpf(601.,826.,top),-5.)-toward*170.
		return r._interpolate(focus,arrival.lerp(at,pay),near)
	if sail>0.:
		var p:=TRADER_A.lerp(TRADER_B,clampf((seconds-120.)/16.,0.,1.))
		# Keep Urk in the background where possible. When looking out
		# from the island, reserve headroom for the mast instead.
		var bias:=Vector3(p.x*.20,0.,p.y*.23)
		var depth:=bias.dot(direction)
		var room:=clampf(depth,180.,545.)
		var center:=Vector3(p.x,lerpf(2660.,3350.,top),p.y)-bias-toward*345.-direction*(room-depth)
		return r._interpolate(focus,center,sail)
	return focus

func _mesh(mesh:ArrayMesh,at:Vector3,unit:float=1.,turn:float=0.)->MeshInstance3D:
	_part(landing,mesh)
	var node:MeshInstance3D=landing.get_child(-1)
	node.transform=Transform3D(Basis(Vector3.UP,turn).scaled(Vector3.ONE*unit),at)
	return node

func _shade(at:Vector3,radius:float)->MeshInstance3D:
	var item:=_mesh(Grove.build(5,0),at+Vector3.UP*1.2,radius)
	shadows.append(item)
	return item

func _object(mesh:ArrayMesh,at:Vector3,unit:float,turn:float=0.)->void:
	objects.append(_mesh(mesh,at,unit,turn))
	_shade(at,minf(86.,.64*unit*maxf(mesh.get_aabb().size.x,mesh.get_aabb().size.z)))

func configure()->void:
	name="HofEnHanze"
	add_child(landing)
	cog=_boat(Shipyard.build(),6.3,2.)
	ferry=_boat(Boat.build(),2.32,.52)
	var oar:=Boat.oar()
	for x in [-1.13,-.17]:
		for side in [-1.,1.]:
			_part(ferry,oar)
			var stick:MeshInstance3D=ferry.get_child(-1)
			oars.append(stick)
			stick.position=Vector3(x,.60,side*.56)
	pier=_mesh(Kit.pier(),Vector3(-2610.,0.,-100.))
	board=_mesh(Kit.plank(),Vector3.ZERO)
	landing.add_child(visitor)
	visitor.build(true)
	landing.add_child(host)
	host.build(false)
	_shade(VISITOR,76.)
	_shade(HOST,76.)
	_object(Kit.money(),TABLE,SCALE)
	_object(Kit.stores(),Vector3(-1500.,72.,-33.),110.,-.12)
	_object(Kit.boots(),Vector3(-1537.,72.,122.),108.,.05)
	_object(House.build(),Vector3(-1490.,69.,-382.),44.,-.03)
	pouch=_mesh(Kit.pouch(),TABLE,SCALE)
	# Low sedges just outside the yard. They share Begroeiing with the
	# rest of the bank rather than inheriting the settlement filter.
	var sedge:=Grove.build(3,1)
	for i in 39:
		var bank:Vector2=[Vector2(-2184.,172.),Vector2(-2077.,-336.),Vector2(-1912.,239.),Vector2(-1925.,-335.),Vector2(-1308.,262.)][i%5]
		var p:=bank+Vector2(cos(i*7.4)*86.,sin(i*4.)*57.)
		clumps.append(_mesh(sedge,Vector3(p.x,0.,p.y),31.+fmod(i*29.,23.),i*2.21))
	hide()

func _row(t:float)->void:
	# Ease into the landing, raise the blades and ship the oars.
	var u:=clampf(t/9.,0.,1.)
	var glide:=u*(1.+u-u*u)
	var scale_now:=UNIT*maxf(.001,window(34.,42.,84.,92.))
	ferry.transform=Transform3D(Basis.IDENTITY.scaled(Vector3.ONE*scale_now),STOP-Vector3(1010.*(1.-glide),0.,0.))
	var foam:MeshInstance3D=ferry.get_child(1)
	var left:=1.-smoothstep(5.,9.,t)
	foam.scale=Vector3.ONE*maxf(.001,left)
	foam.visible=left>.01
	var pull:=TAU*t/1.95
	for stick in oars:
		var side:=signf(stick.position.z)
		var yaw:=lerpf(-1.42,.44*cos(pull),left)
		var raise:=lerpf(-.57,-.115+.23*sin(pull),left)
		stick.basis=Basis(Vector3.UP,(PI if side<0. else 0.)+side*yaw)*Basis(Vector3.RIGHT,raise)

func _walk(t:float)->void:
	var start:Vector3=ferry.transform*DECK
	var rail:=start+Vector3(0.,.33,-.43)*UNIT
	var diff:=PORT-rail
	var dir:=diff.normalized()
	var right:=dir.cross(Vector3.UP).normalized()
	board.visible=t>=9.
	if board.visible:
		var lowered:=smoothstep(9.,10.4,t)
		var ramp:=right.cross(dir).slerp(dir,lowered)*diff.length()
		board.transform=Transform3D(Basis(right,right.cross(ramp.normalized()),-ramp),rail)
	var on_rail:=smoothstep(10.5,11.5,t)
	var step_off:=smoothstep(11.5,13.2,t)
	var path:=smoothstep(13.2,20.5,t)
	var approach:=smoothstep(20.5,22.6,t)
	var at:=start.lerp(rail,on_rail).lerp(PORT,step_off).lerp(WALK_END,path).lerp(VISITOR,approach)
	var yaw:=1.41*Places.window(t,9.,10.5,12.4,13.85)-.71*Places.window(t,19.5,20.7,21.7,22.7)
	var stride:=Places.window(t,10.5,11.,12.9,13.35)+Places.window(t,13.3,14.7,19.,20.65)+Places.window(t,20.6,21.,22.1,22.65)
	var distance:=on_rail*47.+step_off*122.+path*685.+approach*144.
	var amount:=maxf(.001,window(34.,43.,84.,92.))
	visitor.transform=Transform3D(Basis(Vector3.UP,yaw).scaled(Vector3.ONE*lerpf(UNIT,SCALE,step_off)*amount),at)
	shadows[0].visible=t>=13.2
	shadows[0].position=at+Vector3.UP*1.3
	host.transform=Transform3D(Basis(Vector3.UP,PI).scaled(Vector3.ONE*SCALE*amount),HOST)
	# The receiver and the steward both hold the bag briefly, one on
	# each side. Keep it above the trestle and the coins throughout.
	var offer:=smoothstep(23.,26.,t)
	var accept:=smoothstep(28.,31.,t)
	pouch.position=TABLE+Vector3(31.*(1.-offer-accept),65.+12.*offer-12.*accept,0.)
	host.pose(0.,0.,1.-smoothstep(27.4,29.3,t),pouch.position)
	visitor.pose(distance*TAU/82.,stride,smoothstep(24.6,26.6,t),pouch.position)

func sync(r)->void:
	hide()
	ferry.hide()
	landing.hide()
	cog.hide()
	if not inspect or not r.full_map or r.index<0 or r.stage>=0.:return
	if seconds>34. and seconds<92. and r.year>=1200. and r.year<=1250.:
		for item in clumps:
			var p:=Vector2(item.position.x,item.position.z)
			item.visible=r.ecology.vegetation and r.sample_at(p.x,p.y)>100.
			if item.visible:item.position.y=r.ecology._height(r,r.ecology.site_at(p))
		_row(seconds-45.)
		_walk(seconds-45.)
		var weight:=maxf(.001,window(34.,43.,84.,92.))
		landing.scale=Vector3(1.,weight,1.)
		r.paint.set_shader_parameter("ridge_yard",Vector4(-1697.,-56.,465.,weight*.90))
		ferry.show()
		landing.show()
		show()
	elif seconds>110. and seconds<148. and r.year>=1300. and r.year<=1350.:
		var u:=clampf((seconds-120.)/16.,0.,1.)
		_show(r,cog,TRADER_A,TRADER_B,u,114.,window(110.,119.,137.,148.))

func clearance(r,boat:Node3D)->float:
	var limit:=INF
	for part:MeshInstance3D in boat.get_children():
		if not part.visible:continue
		var bounds:=part.mesh.get_aabb()
		for i in 8:
			var p:=boat.transform*part.transform*bounds.get_endpoint(i)
			limit=minf(limit,-r.sample_at(p.x,p.z))
	return limit
