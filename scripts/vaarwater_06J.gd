extends Node3D
## Two independent examples of navigation. The only clock is the atlas
## date. A pupil can therefore pause, change angle and retrace the same
## short stretches of open water. See design/Vaarwater_06J.md.
const Places=preload("res://scripts/plek_06G.gd")
const Canoe=preload("res://scripts/visserij_06H.gd")
const Ship=preload("res://scripts/vaartuig_06J.gd")
const Grove=preload("res://scripts/grove_mesh_06C.gd")
const EAST:=Vector2(23250.,820.)
const WEST:=Vector2(-9300.,1030.)
const GAP:=Vector3(-6550.,22200.,150.)
const OPEN:=Vector3(7650.,37000.,-600.)
const FIND:=Vector2(23344.,-368.)
const TRACK_A:=Vector2(22500.,1000.)
const TRACK_B:=Vector2(24000.,1330.)
const TRACK_C:=Vector2(-9790.,1310.)
const TRACK_D:=Vector2(-8810.,780.)
var inspect:=false
var top:=0.
var dugout:Node3D
var vessel:Node3D

# A broad frame between the two close-ups keeps Urk in sight during
# the approach to the peat divide. Keep the same frame for both shores.
func view(r,wide:Vector3)->Vector3:
	var t:float=r.year
	if t<= -1249. or t>=350.:return wide
	var east:=Vector3(EAST.x,lerpf(1530.,1900.,top),EAST.y)
	var west:=Vector3(WEST.x,lerpf(3250.,3570.,top),WEST.y)
	if t< -639.:return r._interpolate(wide,east,smoothstep(-1249.,-639.,t))
	if t< -564.:return east
	if t< -521.:return r._interpolate(east,OPEN,smoothstep(-564.,-521.,t))
	if t< -499.:return r._interpolate(OPEN,GAP,smoothstep(-521.,-499.,t))
	if t< -209.:return GAP
	if t<45.:return r._interpolate(GAP,west,smoothstep(-209.,45.,t))
	if t<145.:return west
	return r._interpolate(west,wide,smoothstep(145.,350.,t))

static func lens(t:float)->float:
	return Places.window(t,-1249.,-639.,-564.,-521.)+Places.window(t,-209.,45.,145.,350.)

func _part(parent:Node3D,mesh:ArrayMesh)->void:
	var child:=MeshInstance3D.new()
	child.mesh=mesh
	child.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(child)

func _boat(hull:ArrayMesh,half:float,beam:float)->Node3D:
	var root:=Node3D.new()
	add_child(root)
	_part(root,hull)
	_part(root,_wake(half,beam))
	root.hide()
	return root

func configure()->void:
	name="TravelByWater"
	dugout=_boat(Canoe.build(0),1.6,.26)
	vessel=_boat(Ship.build(),4.7,.79)
	hide()

# Narrow broken foam lines and a shadow at the waterline. The whole
# patch fits inside the same three-by-three sampling grid as the oars.
func _wake(half:float,beam:float)->ArrayMesh:
	var s:=Grove.Shape.new()
	var dark:=Color("061827")
	var foam:=Color("c4e7db")
	for i in 28:
		var a:=TAU*i/28.
		var b:=TAU*(i+1)/28.
		s.points.append_array([Vector3.ZERO,Vector3(half*cos(a),0.,1.72*beam*sin(a)),Vector3(half*cos(b),0.,1.72*beam*sin(b))])
		s.colours.append_array([Color(dark,.84),Color(dark,0.),Color(dark,0.)])
	for side:float in [-1.,1.]:
		for j in 3:
			var start:=.84-.58*j
			var width:=.083 if j==0 else .051
			var last:=Vector3.ZERO
			for i in 21:
				var u:=i*.05
				var x:=half*(start-u*(1.68-.45*j))
				var z:=beam*side*(.58+.45*j+1.76*u+.036*sin(10.*u+side*2.))
				var p:=Vector3(x,.006,z)
				if i>0:
					var v:=Vector3(0.,0.,beam*width)
					var tint:=Color(foam,(.59 if j==0 else .34)*sin(PI*u)*(.75+.25*cos(i*1.9)))
					s.points.append_array([last-v,last+v,p+v,last-v,p+v,p-v])
					for k in 6:s.colours.append(tint)
				last=p
	return s.finish(true)

func _extent(boat:Node3D)->Vector2:
	return Vector2(5.24,2.74) if boat==vessel else Vector2(1.8,.92)

func clearance(r,boat:Node3D)->float:
	var limit:=INF
	var extent:=_extent(boat)
	for i in range(-1,2):
		for j in range(-1,2):
			var p:=boat.transform*Vector3(i*extent.x,0.,j*extent.y)
			limit=minf(limit,-r.sample_at(p.x,p.z))
	return limit

func _show(r,boat:Node3D,a:Vector2,b:Vector2,progress:float,unit:float,weight:float)->void:
	if weight<=.002:return
	var p:=a.lerp(b,progress)
	var axes:=Basis(Vector3.UP,-(b-a).angle())
	boat.transform=Transform3D(axes.scaled(Vector3.ONE*unit*weight),Vector3(p.x,1.3,p.y))
	var shore:=smoothstep(80.,225.,clearance(r,boat))
	if shore<=.002:return
	boat.scale*=shore
	boat.show()
	show()

func sync(r)->void:
	hide()
	dugout.hide()
	vessel.hide()
	var t:float=r.year
	if t<= -749. or t>=252. or r.stage>=0. or r.index<0:return
	var near:=1.-smoothstep(13800.,28500.,r.camera.size)
	if near<=0.:return
	var canoe:=Places.window(t,-749.,-675.,-549.,-439.)
	var roman:=Places.window(t,10.,54.,145.,252.)
	_show(r,dugout,TRACK_A,TRACK_B,smoothstep(-725.,-473.,t),181.,canoe*near)
	_show(r,vessel,TRACK_C,TRACK_D,smoothstep(10.,190.,t),143.,roman*near)
