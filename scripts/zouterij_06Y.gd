extends Node3D
## Municipal fish auction on the Westhaven, 1905 to October 1948.
## The marker denotes the quayside activity. See design/Zouterij_06Y.md
## on the conflicting accounts of the property bought in 1911.
const People=preload("res://scripts/buurt_06S.gd")
const Industry=preload("res://scripts/afslag_06V.gd")
const SITE:=Vector2(136.,165.)
const LEVEL:=5.25
const OPEN_EAST:=1948.+291./366.
var hall:MeshInstance3D
var bell:MeshInstance3D
var market:MeshInstance3D
var porter:MeshInstance3D
var basket:MeshInstance3D
var buyers:Array[MeshInstance3D]=[]

class Shed:
	extends Industry.Industry
	const PLASTER:=Color("e5c494")
	const SHUTTER:=Color("28574f")
	const IRON:=Color("353e40")
	const TILE_DARK:=Color("7e4030")
	const BRASS:=Color("deb262")
	const BARREL:=Color("af743b")

	func building()->ArrayMesh:
		# Eaves parallel to the slipways, gable facing the quay.
		block(Vector3.ZERO,11.8,8.52,-5.1,0.,Color("b49772"))
		block(S*9.91,11.8,1.4,-5.1,0.,Color("bca57e"))
		for i in 12:
			block(E*(i-5.5)*1.95+S*11.11,.96,.2,.0,.12,FOOT)
		var c:=-S*1.14
		block(c,6.,6.5,0.,4.75,BRICK)
		block(c,6.06,6.56,.0,.53,FOOT)
		var peak:=c+U*8.15
		for side:float in [-1.,1.]:
			var normal:=E*side
			var edge:=c+normal*6.39+U*4.53
			for i in 18:
				var p:=S*(i-9)*.76
				quad(peak+p,edge+p,edge+p+S*.76,peak+p+S*.76,U,TILE_DARK.lightened((i%3)*.035))
			block(c+normal*6.34,.08,6.87,4.32,4.57,WHITE)
			for i in 4:
				var w:=c+normal*6.03+U*1.42+S*(i-1.5)*3.
				panel(w,normal,.87,2.24,PLASTER)
				panel(w+normal*.04+U*.16,normal,.72,1.93,GLASS)
				panel(w+normal*.08+U*1.31,normal,.76,.10,WHITE)
				panel(w+normal*.09,normal,.06,2.24,WHITE)
			var g:=c+S*6.5*side
			face(g-E*6.+U*4.75,g+E*6.+U*4.75,g+U*8.15,S*side,BRICK)
			for sign_x:float in [-1.,1.]:
				var f:=c+S*6.84*side
				pole(f+U*8.15,f+U*4.53+E*6.39*sign_x,.14,WHITE)
			panel(g+S*side*.03+U*5.49,S*side,.89,1.45,PLASTER)
			panel(g+S*side*.06+U*5.58,S*side,.77,1.28,SHUTTER)
			var w:=g+S*side*.04+U*1.33
			for x:float in [-4.25,4.25]:
				panel(w+E*x,S*side,.87,2.23,PLASTER)
				panel(w+E*x+U*.13+S*side*.04,S*side,.74,1.97,GLASS)
				panel(w+E*x+U*1.31+S*side*.08,S*side,.79,.11,WHITE)
				panel(w+E*x+S*side*.09,S*side,.055,2.2,WHITE)
		pole(peak-S*6.85,peak+S*6.85,.16,TILE)
		var gate:=S*5.45
		panel(gate,S,2.2,4.22,PLASTER)
		panel(gate+S*.05,S,2.,4.,SHADE)
		for side:float in [-1.,1.]:
			var door:=gate+E*side*2.15+S*.18
			block(door,.93,.12,.08,4.02,SHUTTER)
			for h:float in [.44,3.54]:block(door+S*.13,.91,.06,h,h+.16,WOOD)
			pole(door+S*.2+E*side*.78+U*.44,door+S*.2-E*side*.78+U*3.54,.085,WOOD)
		return mesh()

	func cupola()->ArrayMesh:
		# A small open frame on the south end of the ridge.
		block(Vector3.ZERO,.89,1.,-.51,.31,SHUTTER)
		block(Vector3.ZERO,1.09,1.15,.22,.45,WHITE)
		for x:float in [-.81,.81]:
			for z:float in [-.88,.88]:block(Vector3(x,0.,z),.1,.1,.4,2.73,WHITE)
		block(Vector3.ZERO,1.08,1.14,2.58,2.77,SHUTTER)
		tube([Vector4(0.,2.74,0.,1.53),Vector4(0.,3.17,0.,1.14),
			Vector4(0.,3.54,0.,.39),Vector4(0.,3.9,0.,.06)],SLATE,8)
		tube([Vector4(0.,1.,0.,.68),Vector4(0.,1.24,0.,.51),
			Vector4(0.,1.95,0.,.32),Vector4(0.,2.11,0.,.11)],BRASS,10)
		pole(U*.77,U*2.65,.094,IRON)
		return mesh()

	func _cask(p:Vector3)->void:
		tube([Vector4(p.x,.02,p.z,.47),Vector4(p.x,.69,p.z,.56),Vector4(p.x,1.35,p.z,.47)],BARREL,10)
		for h:float in [.23,1.08]:
			tube([Vector4(p.x,h,p.z,.544),Vector4(p.x,h+.10,p.z,.544)],IRON,10)

	func catch_box(c:Vector3)->void:
		block(c,.88,.53,.0,.39,WOOD)
		block(c,.91,.56,.35,.47,Color("d8af76"))
		block(c,.80,.45,.47,.49,SHADE)
		for i in 5:
			var p:=c+E*(i-2)*.28+U*.55
			tube([Vector4(p.x,p.y-.01,p.z-.37,.03),Vector4(p.x+.04,p.y,p.z+.05,.115),
				Vector4(p.x,p.y,p.z+.38,.05)],ICE if i%2 else METAL,5)

	func selling()->ArrayMesh:
		for i in 6:_cask(Vector3(-9.85+(i%2)*1.39,0.,5.19+floorf(i/2.)*1.51))
		for i in 3:
			var p:=S*(7.58+i*1.21)+E*5.47
			block(p,1.92,.56,.0,.81,FOOT)
			catch_box(p+E*.95+U*.81)
			catch_box(p-E*.95+U*.81)
		return mesh()

func _add(label:String,form:Mesh)->MeshInstance3D:
	var n:=MeshInstance3D.new()
	n.name=label
	n.mesh=form
	n.layers=1<<18
	n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(n)
	return n

func install(_b)->void:
	name="VisafslagWesthaven"
	position=Vector3(SITE.x,LEVEL,SITE.y)
	rotation.y=-atan2(7.,80.)
	hall=_add("Zouterij",Shed.new().building())
	bell=_add("Afslagbel",Shed.new().cupola())
	bell.position=Vector3(0.,8.12,4.47)
	market=_add("VisEnVaatjes",Shed.new().selling())
	var box:=Shed.new()
	box.catch_box(Vector3.ZERO)
	basket=_add("VisKist",box.mesh())
	porter=_add("Drager",People.build(1))
	porter.rotation.y=PI*.5
	var queue:=[Vector3(2.42,0.,8.),Vector3(8.69,0.,9.53),Vector3(8.73,0.,7.71),
		Vector3(2.25,0.,10.12),Vector3(-6.73,0.,7.6)]
	for i in queue.size():
		var n:=_add("Handel%d"%i,People.build(i%4))
		n.position=queue[i]
		n.rotation.y=PI if i in [1,2,4] else .0
		buyers.append(n)
	clear()

func clear()->void:
	hide()
	for n in get_children():n.hide()

func refresh(b)->void:
	var t:float=b.year
	if not b.in_works or b.mode not in ["urk","follow"] or not b.precinct.active or t<1905. or t>=1949.:
		if visible:clear()
		return
	var k:float=b.precinct.town_size
	var w:=k*smoothstep(1905.,1905.07,t)*(1.-smoothstep(OPEN_EAST,1949.,t))
	if w<=.001:
		if visible:clear()
		return
	show()
	position.y=lerpf(.7,LEVEL,w)
	scale=Vector3.ONE*w
	hall.show()
	var later:=smoothstep(1911.,1911.6,t)
	bell.visible=later>.001
	bell.scale=Vector3.ONE*maxf(later,.001)
	var trade:=1.-smoothstep(OPEN_EAST-.15,OPEN_EAST,t)
	market.visible=trade>.001
	market.scale=Vector3.ONE*maxf(trade,.001)
	# Illustrative movement tied to the date, identical after a rewind.
	var u:=.5-.5*cos(TAU*(t-1905.))
	for i in buyers.size():
		var buyer:MeshInstance3D=buyers[i]
		buyer.visible=market.visible
		buyer.scale=Vector3.ONE*maxf(.001,trade*(2.08+.085*(i%3)))
		buyer.rotation.y=(PI if i in [1,2,4] else .0)+.16*sin(i*1.7+u*PI)
	porter.visible=market.visible
	basket.visible=market.visible
	porter.position=Vector3(.0,.0,lerpf(10.3,6.89,u))
	porter.scale=Vector3.ONE*maxf(.001,2.22*trade)
	basket.position=porter.position+Vector3(0.,1.18,-.56)*trade
	basket.scale=Vector3.ONE*maxf(.001,.81*trade)

func story(t:float)->Array:
	if t<1911.:return ["WESTHAVEN","Vis te koop","Naast de werf van Roos ligt de zouterij van Jacob ten Napel. In januari 1905 begint de gemeente hier met het veilen van vis. Handelaren bieden op haring en ansjovis."]
	if t<1948.:return ["WESTHAVEN","De afslagbel","Boven de gevel hangt een bel. Binnen kunnen kopers vanaf 1911 met een elektrisch toestel bieden. De prijs zakt. Wie het eerst drukt, koopt de vis voor die prijs."]
	return ["URK","Meer ruimte voor de vis","Aan de Westhaven is te weinig ruimte voor de vangst. Op 18 oktober 1948 opent een grotere visafslag aan de Oosthavenkade. De langere kade biedt meer ruimte om vis te lossen."]
