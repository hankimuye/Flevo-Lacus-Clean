extends Node3D
## Westermeerdijk, 3 October 1939. The plank, coats and stance follow
## the supplied photograph. See also the Polygoon shot list (Keijzer
## right, Krijger left, decorated vessels) at www.openbeelden.nl/media/27585.
## The plank crosses a hollow in the new clay after the waterway closes.
## Staging, colours and motion are illustrative. No archival pixels used.
const Fleet=preload("res://scripts/werkvloot_06U.gd")
const CREST:=.14+13.*.29
const FLOOR:=.48
var vessel:MeshInstance3D
var soil:MeshInstance3D
var plank:MeshInstance3D
var pair:Array[Visitor]=[]

func _prop(form:ArrayMesh)->MeshInstance3D:
	var part:=MeshInstance3D.new()
	part.mesh=form
	add_child(part)
	return part

func install(gap:Vector2)->void:
	name="Handdruk"
	position=Vector3(gap.x,CREST,gap.y)
	# +X points south towards Urk, +Z faces the IJsselmeer.
	rotation.y=-PI*.5
	var clay:=Shapes.new()
	clay.banks()
	soil=_prop(clay.mesh())
	var board:=Shapes.new()
	board.crossing()
	plank=_prop(board.mesh())
	var scow:=Shapes.new()
	scow.spectators()
	vessel=_prop(scow.mesh())
	vessel.position=Vector3(-.4,.32-CREST,-10.5)
	for i in 2:
		var mayor:=Visitor.new()
		add_child(mayor)
		mayor.dress(i)
		pair.append(mayor)
	hide()

func show_at(s:float,amount:float)->void:
	visible=amount>.01
	if not visible:return
	vessel.scale=Vector3.ONE*amount
	var stop:=1.-smoothstep(43.6,44.4,s)
	var fill:=smoothstep(40.,40.38,s)*stop
	soil.visible=fill>.001
	if soil.visible:soil.scale.y=fill
	var cross:=smoothstep(40.34,40.76,s)*stop
	plank.visible=cross>.001
	if plank.visible:
		plank.scale.x=cross
		plank.position.z=(1.-cross)*.53
	for person in pair:person.pose(s,stop)

class Visitor:
	extends Node3D
	const LEGS:=Color("394150")
	const BOOTS:=Color("302b2a")
	const SKIN:=Color("da9e72")
	const WHITE:=Color("fff1d3")
	var side:float
	var upper:MeshInstance3D
	var upper_arm:MeshInstance3D
	var cuff:MeshInstance3D
	var hand:MeshInstance3D
	var shoes:Array[MeshInstance3D]=[]
	var thighs:Array[MeshInstance3D]=[]
	var calves:Array[MeshInstance3D]=[]

	func part(shape:Shapes)->MeshInstance3D:
		var item:=MeshInstance3D.new()
		item.mesh=shape.mesh()
		add_child(item)
		return item

	func link(r:float,tint:Color,end:float)->MeshInstance3D:
		var shape:=Shapes.new()
		shape.form([Vector4(0.,-.055,r*.88,r*.88),Vector4(0.,.11,r,r),Vector4(0.,1.04,end,end)],tint)
		return part(shape)

	func dress(i:int)->void:
		side=1. if i==0 else -1.
		name="Krijger" if i==0 else "Keijzer"
		rotation.y=0. if i==0 else PI
		var wool:=Color("c0b19a") if i==0 else Color("303944")
		var jacket:=Shapes.new()
		jacket.coat_and_hat(wool,i==0)
		upper=part(jacket)
		upper_arm=link(.121,wool,.091)
		var sleeve:=Shapes.new()
		sleeve.form([Vector4(0.,-.1,.088,.088),Vector4(0.,.87,.079,.079)],wool)
		sleeve.form([Vector4(0.,.87,.064,.064),Vector4(0.,1.,.063,.063)],WHITE)
		cuff=part(sleeve)
		var palm:=Shapes.new()
		palm.form([Vector4(0.,-.084,.077,.044),Vector4(0.,.011,.106,.06),Vector4(-.024,.079,.075,.043)],SKIN)
		palm.rod(Vector3(-.056,.01,.013),Vector3(.008,.081,-.056),.036,SKIN)
		hand=part(palm)
		for j in 2:
			var shoe:=Shapes.new()
			shoe.form([Vector4(.055,0.,.183,.091),Vector4(.067,.068,.184,.093),
				Vector4(-.014,.143,.102,.084)],BOOTS)
			shoes.append(part(shoe))
			thighs.append(link(.134,LEGS,.102))
			calves.append(link(.109,BOOTS if i==1 else LEGS,.085))

	static func place(piece:MeshInstance3D,a:Vector3,b:Vector3)->void:
		var dy:=b-a
		var x:=dy.cross(Vector3.BACK).normalized()
		piece.transform=Transform3D(Basis(x,dy,x.cross(dy).normalized()),a)

	func pose(s:float,stop:float)->void:
		var enter:=smoothstep(40.46,40.86,s)*stop
		visible=enter>.001
		if not visible:return
		scale=Vector3.ONE*enter
		# One pace onto the plank, then a bow and an exchange of hands.
		# Both right hands follow a shared height, including on rewind.
		var pace:=smoothstep(40.65,41.38,s)
		var bow:=smoothstep(40.98,41.55,s)*(1.-smoothstep(42.45,43.16,s))
		var reach:=smoothstep(41.04,41.58,s)*(1.-smoothstep(42.42,43.08,s))
		var shake:=.075*sin((s-41.58)*TAU*1.94)*bow
		var dist:=1.24+.77*(1.-pace)
		position=Vector3(-side*dist,FLOOR,-side*.041)
		var hip:=1.025-.048*bow
		for j in 2:
			var offset:=1. if j==0 else -1.
			var step:=smoothstep(40.65+j*.31,41.06+j*.31,s)
			var foot:=Vector3(.25*offset+.77*(step-pace),.158*sin(PI*step),.137*offset)
			var joint:=Vector3(0.,hip,.118*offset)
			var knee:=foot.lerp(joint,.53)+Vector3(.093+.063*bow+foot.y*.66,0.,0.)
			shoes[j].position=foot
			place(thighs[j],joint,knee)
			place(calves[j],knee,foot+Vector3.UP*.093)
		upper.position=Vector3(0.,hip,0.)
		upper.rotation.z=-.055-.578*bow
		var shoulder:=upper.transform*Vector3(.016,.624,.228)
		var clasp:=Vector3(dist-.014,1.087+shake,.08)
		var palm:=Vector3(.13,.79,.304).lerp(clasp,reach)
		var joint:=shoulder.lerp(palm,.5)+Vector3(-.057,-.16,.046)*reach
		place(upper_arm,shoulder,joint)
		place(cuff,joint,palm.lerp(joint,.167))
		hand.position=palm

class Shapes:
	extends Fleet.Works
	const SKIN:=Color("da9e72")
	const DARK:=Color("24252c")
	const IVORY:=Color("fff3da")

	func coat_and_hat(wool:Color,light:bool)->void:
		# The free arm holds a felt hat against the body, leaving
		# the other arm free to swing at the shoulder and elbow.
		form([Vector4(-.035,-.313,.215,.281),Vector4(0.,.078,.163,.244),
			Vector4(0.,.574,.181,.27),Vector4(.013,.681,.159,.251),
			Vector4(0.,.754,.121,.127)],wool)
		var chin:=Vector3(.046,.785,0.)
		rod(chin-Y*.14,chin+Y*.109,.115,IVORY,9)
		face(Vector3(.185,.466,0.),Vector3(.125,.739,.116),Vector3(.125,.739,-.116),X,IVORY)
		rod(Vector3(.146,.698,0.),Vector3(.192,.474,0.),.033,Color("784034"))
		for i in 3:
			rod(X*.164+Y*(.063+i*.133),X*.187+Y*(.063+i*.133),.016,DECK)
		for signum:float in [-1.,1.]:
			rod(Vector3(.082,.704,.148*signum),Vector3(.145,.491,.13*signum),.026,wool.darkened(.14))
		# Face in profile, modestly counter-rotated when leaning forward.
		var first:=points.size()
		form([Vector4(.111,.781,.073,.071),Vector4(.066,.866,.148,.124),
			Vector4(.036,1.018,.151,.137),Vector4(.011,1.091,.097,.091)],SKIN)
		form([Vector4(.211,.888,.041,.038),Vector4(.177,.98,.018,.026)],SKIN)
		var hair_colour:=Color("827363") if light else Color("3b2f29")
		form([Vector4(-.065,.844,.049,.112),Vector4(-.067,.969,.083,.143),
			Vector4(.028,1.02,.173,.15),Vector4(.004,1.12,.093,.098)],hair_colour)
		for signum:float in [-1.,1.]:
			rod(Vector3(-.007,.898,.131*signum),Vector3(.012,.944,.134*signum),.029,SKIN)
			if not light:
				for i in 8:
					var a:=i*TAU/8.
					var b:=(i+1)*TAU/8.
					var p:=Vector3(.154,.957,.107*signum)
					var side:=Vector3(-.6,0.,.8*signum)
					rod(p+.047*(Y*cos(a)+side*sin(a)),p+.047*(Y*cos(b)+side*sin(b)),.008,DARK,4)
				rod(Vector3(-.029,.946,.145*signum),Vector3(.139,.969,.133*signum),.011,DARK)
		if not light:rod(Vector3(.192,.965,.086),Vector3(.192,.965,-.086),.01,DARK)
		for i in range(first,points.size()):points[i]=chin+(points[i]-chin).rotated(Z,.39)
		tube([Vector4(.003,.612,-.228,.112),Vector4(-.059,.234,-.309,.102),
			Vector4(.138,.411,-.354,.084)],wool)
		rod(Vector3(.138,.411,-.354),Vector3(.204,.458,-.357),.057,SKIN)
		var hub:=Vector3(.088,.493,-.378)
		rod(hub+Z*.02,hub-Z*.021,.238,DARK,12)
		rod(hub-Z*.006,hub-Z*.141,.161,Color("39363a"),12)
		rod(hub-Z*.025,hub-Z*.067,.164,Color("695241"),12)

	func crossing()->void:
		timber(Y*.41,Vector3(4.78,.14,.706),Color("986844"))
		for i in 3:timber(Vector3(0.,.477,.229*(i-1)),Vector3(4.77,.008,.223),Color("ae7950").lightened(i*.044))
		for i in 2:
			for j in 2:
				var h:=Vector3(1.98*(i*2.-1.),.48,.231*(j*2.-1.))
				rod(h,h+Y*.009,.022,STEEL,6)

	func banks()->void:
		# Raised shoulders of fresh till on either end of the walking
		# board. They sit on the water-tight clay core of the main dike.
		for side:float in [-1.,1.]:
			var prev:=PackedVector3Array()
			for i in 13:
				var z:=(i-6.)*.34
				var h:=.338+.029*sin(i*side*2.61)
				var d:=.88+.08*sin(i*1.89)
				var row:=PackedVector3Array([Vector3(.58*d,-.035,z),Vector3(d,h,z),
					Vector3(1.94,h*.965,z),Vector3(2.77,h*.73,z),Vector3(3.7,-.045,z)])
				for k in row.size():row[k].x*=side
				if i==0 or i==12:
					var front:=Z if i==12 else -Z
					for k in range(1,row.size()):
						var a:=row[k-1]
						var b:=row[k]
						panel(a,b,b-Y*.37,a-Y*.37,front,Color("735336"))
				if i>0:
					for k in range(1,row.size()):
						panel(prev[k-1],prev[k],row[k],row[k-1],Y,Color("866344").lightened(.045*((k+i)%3)))
				prev=row
			for i in 22:
				var p:=Vector3((1.15+.71*sin(i*2.7))*side,0.,(.46+.59*absf(sin(i*6.79)))*(1. if i%2==0 else -1.))
				if absf(p.x)<.95:continue
				p.z*=1.67
				rod(p+Y*.196,p+Y*(.347+.108*sin(i*4.39)),.124,Color("7d6044"),5)

	func spectators()->void:
		pontoon(16.,4.)
		# A few bystanders and bunting, after the supplied photograph.
		# Group onlookers by the ends of the scow, looking out over
		# the near rail at the dyke without obscuring the two figures.
		for i in 9:
			var x:float=[-5.72,-4.96,-3.83,-3.09,2.78,3.77,4.4,5.31,5.92][i]
			var p:=Vector3(x,1.39,.33+.88*sin(i*7.91))
			var first:=points.size()
			var wool:Color=[Color("36546b"),Color("413f42"),Color("596364"),Color("73584a")][i%4]
			sailor(Vector3.ZERO,-PI*.5-.071*x+.21*cos(i*5.1),wool,CABLE)
			for j in range(first,points.size()):points[j]=p+points[j]*(1.61+.081*cos(i*3.71))
		for side:float in [-1.,1.]:
			var post:=X*6.7*side
			rod(post+Y*1.39,post+Y*6.36,.061,OAK)
		for i in 24:
			var x:=-6.7+i*13.4/24.
			var a:=Vector3(x,5.26+.021*x*x,0.)
			var b:=Vector3(x+.559,5.26+.021*(x+.559)*(x+.559),0.)
			rod(a,b,.017,CABLE,4)
			if i%2==0:
				face(a,b,a+Vector3(.37,-.58,.11),Z,[PAINT,TEAL,OCHRE,RUST][(i/2)%4])
		for i in 3:
			var a:=Vector3(6.69,6.28-i*.286,.0)
			var b:=a+Vector3(1.41,-.179,.068)
			panel(a,b,b-Y*.289,a-Y*.289,Z,[Color("b94c37"),PAINT,Color("354e74")][i])
