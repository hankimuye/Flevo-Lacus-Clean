extends "res://scripts/kaartsymbool_06H.gd"
## An example of land use in the charter period, not a second village.
const Bank=preload("res://scripts/oever_06K.gd")
const House=preload("res://scripts/hoeve_06K.gd")
const Form=preload("res://scripts/fauna_vorm_06F.gd")
const Gear=preload("res://scripts/gerei_06G.gd")
const People=preload("res://scripts/mensen_06G.gd")
const Cattle=preload("res://scripts/vee_06H.gd")
var inspect:=false
var top:=0.
var home:Array[Piece]=[]
var herd:Array[Piece]=[]

func view(r,frame:Vector3,overview:=Bank.OVERVIEW)->Vector3:
	# Two rests at the same regional scale, before and after the farm.
	var t:float=r.year
	var regional:=smoothstep(350.,724.,t)*(1.-smoothstep(1070.,1100.,t))
	if regional<=0.:return frame
	var medium:Vector3=r._interpolate(frame,overview,regional)
	# Compensate for relief in the oblique view. Keep the shoreline in
	# the background without moving the farm as the camera turns.
	var at:=Bank.CENTER-Vector2(sin(r.bearing),cos(r.bearing))*260.*(1.-top)
	var close:=Vector3(at.x,lerpf(1090.,1650.,top),at.y)
	return r._interpolate(medium,close,Bank.lens(t))

# Hazel rods alternate in front of and behind the uprights.
static func _hurdle()->ArrayMesh:
	var s:=Form.Sculpt.new()
	for i in 7:
		var x:=(i-3)*.51
		s.tube([Vector4(x,-.027,0.,.047),Vector4(x+.017,.67+.033*cos(2.*i),0.,.038)],Color("795237"),5)
	for j in 8:
		var path:Array[Vector4]=[]
		for i in 7:
			var z:=.074 if (i+j)%2==0 else -.074
			path.append(Vector4((i-3)*.527,.062+j*.071+.008*sin(i*1.7),z,.035))
		s.tube(path,Color("be8d52") if j%2==0 else Color("a66b38"),4)
	return s.mesh()

func _add(group:Array[Piece],mesh:ArrayMesh,x:float,z:float,turn:float,unit:float)->void:
	group.append(_make_piece(mesh,Bank.HOUSE+Vector2(x,z),turn,unit))

func configure()->void:
	name="Urch"
	hide()
	_add(home,House.build(),0.,0.,.17,57.)
	var hurdle:=_hurdle()
	_add(home,hurdle,384.,47.,1.31,80.)
	_add(home,hurdle,379.,357.,1.79,68.)
	_add(home,hurdle,515.,480.,-.18,76.)
	_add(home,People.build(0),100.,193.,.92,83.)
	_add(home,Gear.build(2),25.,195.,.32,88.)
	_add(home,People.build(2),268.,246.,-1.42,81.)
	_add(herd,Cattle.build(0),613.,120.,-.42,123.)
	_add(herd,Cattle.build(1),573.,279.,.23,118.)
	_add(herd,Cattle.build(0),815.,340.,2.86,116.)

func _group(r,items:Array[Piece],w:float)->float:
	if w>0.:
		var margin:=INF
		for item in items:margin=minf(margin,_clearance(r,item))
		w*=smoothstep(145.,280.,margin)
	for item in items:
		item.renderer.visible=w>.005
		item.shadow.visible=w>.005
		if w>.005:_place(r,item,w)
	return w

func sync(r)->void:
	r.paint.set_shader_parameter("erf_yard",Vector3.ZERO)
	var t:float=r.year
	if t<=920. or t>=1050. or r.stage>=0. or r.index<0 or r.ecology.current.get("mode","")!="peat":
		hide()
		return
	var w:=Bank.activity(t)*(1.-smoothstep(8500.,16500.,r.camera.size))
	var yard:=_group(r,home,w)
	var stock:=_group(r,herd,w if r.ecology.wildlife else 0.)
	visible=maxf(yard,stock)>.005
	if yard>.005:
		r.paint.set_shader_parameter("erf_yard",Vector3(Bank.HOUSE.x,Bank.HOUSE.y,yard))
