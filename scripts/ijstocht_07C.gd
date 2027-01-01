extends Node3D
## A winter on the same terrain as the New Harbour and town hall. All poses
## are sampled from the travel clock so a backward seek never leaves tracks.
const Flight=preload("res://scripts/visserij_06R.gd")
const START:=Vector2(293.,360.) # Seaward side of the eastern mole, 1902 plan
const RICHTING:=Vector2(118.,34.) / sqrt(15080.)
const WAK:=START+RICHTING*24.
const RAND:=7.
const HAVEN:=1903.1
const LANDING:=Vector2(16850.,6025.)
const KAMPEN:=Vector2(21834.,11664.)
# Travel distance on the ice, in metres. Pause to embark with enough ice
# in front of the bow for the last pair of haulers, then slide into the lead.
const DICHTBIJ:=[[0.,0.],[3.3,0.],[5.,.97],[8.8,5.73],[9.9,6.7],
	[12.15,6.7],[13.2,10.8],[14.5,17.],[16.4,24.],[18.3,31.],
	[19.55,36.7],[21.6,36.7],[23.1,38.2],[24.4,40.9],[25.,47.]]
# Times, easting, southing in local drawing metres. Round Schokland to
# the south. The last part on Kampereiland is an indicative walk.
const ROUTE:=[
	[25.,START.x+47.*RICHTING.x,START.y+47.*RICHTING.y],
	[25.6,411.,394.],[26.1,650.,425.],[26.5,1000.,490.],
	[28.75,5800.,1560.],[30.8,10900.,2670.],[31.6,11780.,2940.],
	[32.35,11680.,3940.],[32.75,11740.,4750.],[32.95,12030.,5040.],
	[33.15,12500.,5130.],[34.65,16200.,5710.],[35.2,LANDING.x,LANDING.y],
	[35.85,17420.,6300.],[36.2,18000.,6870.],[36.85,19700.,7950.],
	[37.35,20900.,9200.],[38.,21900.,10750.],[38.5,KAMPEN.x,KAMPEN.y]]
const AAN_WAL:=35.2
const TERUG:=39.6
var lesson:=false
var seconds:=0.
var vlet:=preload("res://scripts/ijsvlet_07C.gd").new()
var spoor:=MultiMeshInstance3D.new()
var stippen:=PackedFloat32Array()

func install()->void:
	name="IJstocht"
	hide()
	add_child(vlet)
	vlet.bouw()
	# Short, raised dashes stay registered to the historic map during orbit.
	# A different colour marks where the crew leave the boat at Ramspol.
	var mat:=StandardMaterial3D.new()
	mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.vertex_color_use_as_albedo=true
	var dot:=CylinderMesh.new()
	dot.height=1.
	dot.top_radius=.5
	dot.bottom_radius=.5
	dot.radial_segments=10
	dot.rings=0
	dot.material=mat
	var m:=MultiMesh.new()
	m.transform_format=MultiMesh.TRANSFORM_3D
	m.use_colors=true
	m.mesh=dot
	var last:=START
	for i in range(250,386):
		var t:=i*.1
		var point:=route_at(t)
		if last.distance_to(point)>=300.:
			stippen.append(t)
			last=point
	m.instance_count=stippen.size()
	for i in stippen.size():
		var t:=stippen[i]
		var point:=route_at(t)
		var walk:=t>AAN_WAL
		var width:=100. if walk else 127.
		m.set_instance_transform(i,Transform3D(Basis.from_scale(Vector3(width,28.,width)),Vector3(point.x,37.,point.y)))
		m.set_instance_color(i,Color("763520") if walk else Color("235060"))
	spoor.multimesh=m
	spoor.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(spoor)

func active(b)->bool:
	return lesson and b.mode=="urk" and not b.port_only and b.held_view.y<=0.

static func route_at(t:float)->Vector2:
	if t<25.:return START+RICHTING*Flight.interpolate(DICHTBIJ,t,1)
	return Vector2(Flight.interpolate(ROUTE,t,1),Flight.interpolate(ROUTE,t,2))

static func koers(t:float)->Vector2:
	if t<25.:return RICHTING
	t=minf(t,38.37)
	return route_at(t-.13).direction_to(route_at(t+.13))

static func instappen(t:float)->float:
	return smoothstep(9.8,12.15,t)*(1.-smoothstep(19.55,21.65,t))

static func water(t:float)->float:
	# Sink only when the flat bottom is clear of the bank.
	var afstand:=absf((route_at(t)-WAK).dot(RICHTING))
	return 1.-smoothstep(RAND-3.1,RAND+.4,afstand)

func _regio(b)->Vector3:
	# Include both endpoints even when the viewer looks along the route.
	var yaw:float=b.bearing
	var dy:=absf(sin(yaw)*10770.+cos(yaw)*5650.)
	var span:=maxf(17100.,dy*2.83)
	return Vector3(11020.,span,6180.)

func framing(b)->Vector4:
	var t:=seconds
	var wide:=_regio(b)
	if t>=28.:
		var end:Vector4=b.eiland.framing(1905.)
		var p:Vector3=b._flight(wide,Vector3(end.x,end.y,end.z),smoothstep(TERUG,44.,t))
		return Vector4(p.x,p.y,p.z,end.w*(1.-smoothstep(end.y,395.,p.y)))
	# First show the freeze from the same camera as the previous shot.
	# Pan in proportion to the change in span to keep the launch in frame.
	var a:Vector4=b.eiland.framing(HAVEN)
	var departure:=Vector3(a.x,a.y,a.z)
	var start:=Vector3(235.,527.,172.)
	var u:=smoothstep(0.,2.8,t)
	var p:Vector3=b._flight(departure,start,u)
	var step:=instappen(t)
	var crew:=1.-smoothstep(.0,.54,step)
	var focus:=route_at(t)+RICHTING*2.27*crew
	var along:=absf(RICHTING.rotated(b.bearing).y)
	var narrow:=lerpf(9.3,11.9,crew)+smoothstep(.26,.97,along)*lerpf(1.7,7.8,crew)
	var close:=Vector3(focus.x,narrow,focus.y)
	var aim:=lerpf(a.w,3.,u)
	if t>=2.8:
		p=b._flight(start,close,smoothstep(2.8,7.2,t))
		aim=lerpf(1.49,3.,smoothstep(narrow,170.,p.y))
	if t>21.7:
		# Follow the vlet out of the harbour, then reveal the full crossing.
		var zoom:=smoothstep(21.7,28.,t)
		p=b._flight(close,wide,zoom)
		aim=1.49*(1.-smoothstep(12.,450.,p.y))
	return Vector4(p.x,p.y,p.z,aim)

func inclination(b)->float:
	var low:=lerpf(27.,45.,smoothstep(11.,14.8,seconds)*(1.-smoothstep(17.,21.7,seconds)))
	var pitch:=lerpf(low,53.,smoothstep(28.,6000.,b.current.y))
	var endpoint:=1.-smoothstep(0.,2.8,seconds)+smoothstep(42.,44.,seconds)
	var original:=lerpf(36.,29.,smoothstep(100.,400.,b.current.y))
	return lerpf(pitch,original,endpoint)

func clear(b)->void:
	lesson=false
	seconds=0.
	if not visible:return
	hide()
	b.surface.set_shader_parameter("ijswinter",0.)
	b.surface.set_shader_parameter("ijsspoor",Vector2(-30.,0.))
	b.precinct.town.material_override.set_shader_parameter("ijswinter",0.)

func refresh(b)->void:
	if not active(b) or not b.in_works:
		if visible:clear(b)
		return
	show()
	var t:=seconds
	var cold:=smoothstep(.18,3.8,t)*(1.-smoothstep(40.,43.6,t))
	b.surface.set_shader_parameter("ijswinter",cold)
	b.surface.set_shader_parameter("ijswak",Vector4(WAK.x,WAK.y,RICHTING.x,RICHTING.y))
	b.surface.set_shader_parameter("ijsmaat",Vector2(RAND,32.))
	b.precinct.town.material_override.set_shader_parameter("ijswinter",cold)
	# Keep the boats at their berths. No sailing cutters on frozen water.
	if cold>0. and b.fish.visible:
		var open:=1.-smoothstep(0.,.48,cold)
		for boat in b.fish.underway:
			if open<.01:boat.hide()
			elif boat.visible:boat.scale*=open
	var draw:=smoothstep(1.5,3.4,t)*(1.-smoothstep(TERUG,40.86,t))
	if t<1.5 or t>40.86:b.surface.set_shader_parameter("ijsspoor",Vector2(-30.,0.))
	vlet.visible=draw>.001
	spoor.visible=t>=25. and draw>.001
	if spoor.visible:spoor.multimesh.visible_instance_count=stippen.bsearch(t)
	if not vlet.visible:return
	var time_at_boat:=minf(t,AAN_WAL)
	var q:=route_at(time_at_boat)
	var d:=koers(time_at_boat)
	# The harbour plane is 70 cm above chart datum in the local survey.
	b.surface.set_shader_parameter("ijsspoor",Vector2((q-WAK).dot(RICHTING),t))
	var y:float=.7*(1.-smoothstep(670.,840.,q.x))*b._near_town()
	# At chart scale the same 3D vlet becomes a legible moving symbol.
	var k:=maxf(1.,b.current.y*.0065)*draw
	var turn:=Basis(Vector3.UP,atan2(-d.x,-d.y))
	vlet.transform=Transform3D(turn.scaled(Vector3.ONE*k),Vector3(q.x,y+.025*k,q.y))
	var tempo:=(smoothstep(3.35,4.4,t)*(1.-smoothstep(9.1,9.9,t))
		+smoothstep(12.1,13.3,t)*(1.-smoothstep(18.9,19.65,t))
		+smoothstep(21.3,22.2,t)*(1.-smoothstep(38.,38.5,t)))
	# At Ramspol the hull stays on the ice. Keep the same ten walkers
	# while the camera shows the rest of the route across Kampereiland.
	vlet.te_voet=smoothstep(AAN_WAL,36.65,t)
	vlet.ploeg=Transform3D.IDENTITY
	if t>35.55:
		var step:=smoothstep(35.55,36.45,t)
		var walk:=route_at(t)
		var voort:=koers(t)
		var basis:=Basis(Vector3.UP,atan2(-voort.x,-voort.y)).scaled(Vector3.ONE*k*1.35)
		var centre:=Vector3(walk.x,24.,walk.y)-basis*Vector3(0.,0.,-6.38)
		var group:=Transform3D(basis,centre)
		vlet.ploeg=vlet.transform.affine_inverse()*vlet.transform.interpolate_with(group,step)
	vlet.beweeg(t,instappen(t),tempo,water(t))

func captions(b)->void:
	b.tag_rects.clear()
	if b.current.y<180.:return
	if b.current.y<3600.:
		b._tag("Urk",Vector3(154.,35.,-12.),Vector2(0.,-15.),false,false,17)
		return
	b._tag("Urk",Vector3(170.,0.,0.),Vector2.ZERO,true,false,17)
	b._tag("Schokland",Vector3(12416.,0.,2176.),Vector2(6.,-26.),true,false,16)
	b._tag("Ramspol",Vector3(16200.,0.,5710.),Vector2(38.,-23.),true,false,15)
	b._tag("Kampen",Vector3(KAMPEN.x,0.,KAMPEN.y),Vector2(34.,18.),true,seconds>=38.,17)
	b._tag("Zuiderzee",Vector3(4490.,0.,8410.),Vector2.ZERO,false,false,18)
