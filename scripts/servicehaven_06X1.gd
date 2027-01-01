extends Node3D
## A possible sequence, with dimensions and assumptions in Servicehaven_06X1.md.
## X in the yard runs along the dike to the southeast. Z points lakeward.
const Market=preload("res://scripts/afslag_06V.gd")
const Yacht=preload("res://scripts/jacht_06X.gd")
const LAND:=-23.5
const ANGLE:=-1.0009
var yard:=Node3D.new()
var phases:Array[Dictionary]=[]
var cranes:Array[MeshInstance3D]=[]
var dredger:MeshInstance3D
var bucket:MeshInstance3D
var quay:MeshInstance3D
var wharves:Array[MeshInstance3D]=[]
var sheds:Array[MeshInstance3D]=[]

class Works:
	extends Market.Industry
	const AMBER:=Color("e19532")
	const DARK:=Color("374b58")
	const PAVING:=Color("abb1ac")
	const SIGNAL:=Color("c4462e")

	func shed(x:float,z:float,h:float,trim:Color)->ArrayMesh:
		block(Vector3.ZERO,x,z,0.,h,Color("c7d1d0"))
		block(Vector3.ZERO,x+.6,z+.6,h,h+1.,ROOF)
		for i in 4:
			var p:=E*x*(i-1.5)*.46
			block(p,x*.155,z*.78,h+1.,h+1.3,DARK)
			block(p,x*.16,z*.055,h+1.3,h+1.38,ICE)
		for side:float in [-1.,1.]:
			var n:=S*side
			panel(n*(z+.25),n,x*.58,h*.79,trim)
			panel(n*(z+.5)+U*h*.38,n,x*.515,h*.106,GLASS)
			for dx:float in [-.38,-.19,0.,.19,.38]:
				panel(n*(z+.56)+U*h*.38+E*x*dx,n,.28,h*.11,METAL)
			var row:=E*(x+.28)*side
			panel(row+U*h*.46,E*side,z*.93,h*.21,GLASS)
			for i in 7:
				panel(row+E*side*.2+S*z*(i-3.)*.29,E*side,.45,h,WHITE)
		return mesh()

	func crane()->ArrayMesh:
		var swivel:=U*11.
		block(Vector3.ZERO,5.,4.8,0.,2.,DARK)
		tube([Vector4(0.,2.,0.,2.6),Vector4(0.,10.,0.,2.2)],AMBER,8)
		block(swivel,4.,7.,-1.,1.4,AMBER)
		block(swivel-5.*S,4.,2.2,1.4,4.,DARK)
		block(swivel+1.7*E+3.*S,1.85,2.8,1.4,4.6,GLASS)
		block(swivel+1.7*E+3.*S,2.,3.,4.6,5.,WHITE)
		var tip:=S*29.+U*42.
		for side:float in [-1.,1.]:
			var foot:=swivel+E*side*2.+S*6.
			var head:=tip+E*side
			var peak:=swivel+U*14.+E*side*2.5
			pole(foot,head,.93,AMBER)
			pole(foot,peak,.63,AMBER)
			pole(peak,swivel+E*side*2.-S*5.,.54,AMBER)
			pole(peak,head,.22,DARK)
			for i in 8:
				var a:=foot.lerp(head,i/8.)
				var b:=foot.lerp(head,(i+1.)/8.)
				pole(a,b-2.*E*b.x,.28,AMBER)
			pole(head,tip-U*20.+E*side*.33,.18,DARK)
		block(tip-U*20.,1.2,1.2,-1.5,.7,SIGNAL)
		return mesh()

	func deck()->ArrayMesh:
		block(Vector3.ZERO,29.,8.5,-2.,3.3,DARK)
		block(Vector3.ZERO,28.75,8.3,3.3,3.7,METAL)
		block(-E*19.,6.,6.,3.7,9.,WHITE)
		block(-E*19.,6.1,6.1,6.4,8.1,GLASS)
		block(-E*19.,6.3,6.4,9.,9.5,AMBER)
		for i in 5:
			block(E*(i*5.-9.),2.,5.,3.7,5.,Color("baa379"))
		for x:float in [-25.,24.]:
			for z:float in [-7.,7.]:
				pole(Vector3(x,.0,z),Vector3(x,15.,z),.67,SIGNAL)
		return mesh()

	func apron()->ArrayMesh:
		# At full span the strip is 1000 by 100 m. A buried shoulder
		# closes the join with the coarser edge of the existing dike.
		block(Vector3.ZERO+E*500.+S*45.,500.,62.,-8.,5.,PAVING)
		block(E*500.+S*106.,500.,2.,-6.,5.4,DARK)
		block(E*500.+S*106.,500.,2.3,5.4,6.,LIMESTONE)
		block(E*500.+S*17.,500.,6.,5.,5.3,SLATE)
		for i in 100:
			block(E*(i*10.+5.)+S*109.,.85,1.,.3,4.9,SHADE)
			block(E*(i*10.+5.)+S*17.,2.,.32,5.3,5.5,WHITE)
		return mesh()

func _add(parent:Node3D,label:String,form:Mesh,pos:Vector3,start:float,span:float,axis:=1,scale_by:=Vector3.ONE)->MeshInstance3D:
	var n:=MeshInstance3D.new()
	n.name=label
	n.mesh=form
	n.position=pos
	n.layers=1<<18
	n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(n)
	phases.append({"node":n,"start":start,"end":start+span,"axis":axis,"size":scale_by})
	return n

func _wall(a:Vector2,b:Vector2,t:float,dt:float)->void:
	var w:=Works.new()
	var d:=a.distance_to(b)
	w.block(Vector3.RIGHT*d*.5,d*.5+3.,8.,-4.,1.2,Works.DARK)
	w.block(Vector3.RIGHT*d*.5,d*.5+2.,5.,1.2,3.2,Works.METAL)
	w.block(Vector3.RIGHT*d*.5,d*.5+1.,2.,3.2,3.75,Works.LIMESTONE)
	var n:=_add(yard,"Havendam",w.mesh(),Vector3(a.x,0.,a.y),t,dt,0)
	n.rotation.y=-(b-a).angle()

func _estates()->void:
	# The real buildings on Klaverbank are included in the survey.
	# Add examples only on the unoccupied parcels to their west.
	var lorry:=Market.truck()
	for row in 2:
		for col in 4:
			var p:=Vector3(2560.-90.*col,LAND,1526.+88.*row)
			var t:=2029.1+row*1.74+col*.93
			var pad:=Works.new()
			pad.block(Vector3.ZERO,31.,33.,-9.,0.,Works.PAVING)
			_add(self,"Kavel",pad.mesh(),p,t-.5,.53,0)
			var trim:Color=[Works.COLD,Works.SLATE,Works.BLUE,Works.BRICK][(col+row)%4]
			var building:=Works.new().shed(27.,20.,11.+float((col+row)%4)*2.,trim)
			sheds.append(_add(self,"Bedrijfshal",building,p,t,.63))
			_add(self,"Expeditie",lorry,p+Vector3(-12.,.35,26.),t+.45,.34,3)

func install(_b,next_batch:Signal)->void:
	name="Servicehaven"
	add_child(yard)
	yard.name="Buitendijks"
	yard.rotation.y=ANGLE
	yard.position=Vector3(2048.,0.,2070.)
	_estates()
	await next_batch
	quay=_add(yard,"Kade",Works.new().apron(),Vector3(-500.,0.,0.),2030.2,2.4,0)
	_wall(Vector2(-514.,-8.),Vector2(-566.,230.),2030.,.62)
	_wall(Vector2(-566.,230.),Vector2(-475.,351.),2030.62,.39)
	_wall(Vector2(-475.,351.),Vector2(299.,351.),2031.01,1.69)
	_wall(Vector2(516.,-8.),Vector2(563.,210.),2030.15,.56)
	_wall(Vector2(563.,210.),Vector2(462.,349.),2030.71,.43)
	await next_batch
	var machine:=Works.new().crane()
	var ship:=Market.cutter()
	for i in 7:
		if i==3:await next_batch
		var x:=-420.+i*140.
		var begin:=2031.42+i*.39
		var trim:Color=[Works.BLUE,Works.SIGNAL,Works.DARK][i%3]
		var shed:=Works.new().shed(39.+(i%2)*8.,28.,20.+(i%3)*3.,trim)
		wharves.append(_add(yard,"Werf",shed,Vector3(x,5.,57.),begin,.75))
		var crane:=_add(yard,"Kraan",machine,Vector3(x,5.,98.),begin+.3,.55)
		cranes.append(crane)
		var jetty:=Works.new()
		jetty.block(Vector3.BACK*39.,4.,40.,-5.,4.,Works.FOOT)
		jetty.block(Vector3.BACK*39.,4.3,40.,4.,4.8,Works.LIMESTONE)
		_add(yard,"Steiger",jetty.mesh(),Vector3(x-52.,0.,108.),begin+.05,.5,2)
		var hull:=Yacht.new().build(3,1+i%4) if i%2==0 else ship
		var size:=Vector3(4.6,3.55,3.6) if i%2==0 else Vector3(1.21,1.38,1.55)
		var vessel:=_add(yard,"Schip",hull,Vector3(x,.25,127.),begin+.9,.37,3,size)
		vessel.rotation.y=PI if i%2==0 else 0.
		var cutter:=_add(yard,"Reparatie",ship,Vector3(x-39.,.22,157.),begin+1.,.38,3)
		cutter.rotation.y=PI*.5
	dredger=_add(yard,"Werkponton",Works.new().deck(),Vector3.ZERO,2029.77,.29,3)
	bucket=_add(yard,"Grijper",machine,Vector3.ZERO,2029.8,.26)
	refresh(_b,2027.,0.)

func refresh(_b,year:float,seconds:float)->void:
	for f in phases:
		var n:MeshInstance3D=f.node
		var k:=smoothstep(f.start,f.end,year)
		n.visible=k>.002
		k=maxf(.001,k)
		var size:Vector3=f.size
		if f.axis==3:size*=k
		else:size[f.axis]*=k
		n.scale=size
	for i in cranes.size():
		cranes[i].rotation.y=.69*sin(seconds*.47+float(i)*2.)
	var amount:=1.-smoothstep(2032.75,2033.05,year)
	if amount>.001 and dredger.visible:
		dredger.scale*=amount
		bucket.scale*=amount
		dredger.position=Vector3(lerpf(-439.,423.,smoothstep(2030.1,2032.7,year)),.25,206.)
		bucket.position=dredger.position+Vector3(14.,3.7,0.)*dredger.scale.x
		bucket.rotation.y=PI+.98*sin(seconds*1.05)
	else:
		dredger.hide()
		bucket.hide()
