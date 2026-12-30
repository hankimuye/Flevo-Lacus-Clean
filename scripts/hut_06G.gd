extends RefCounted
## Original map symbols. One unit is the height of a standing person.
## A wind shelter is conjectural. Only the later plan has a post pattern.
const Form=preload("res://scripts/fauna_vorm_06F.gd")

static func build(late:bool)->ArrayMesh:
	var s:=Builder.new()
	if late:s.house()
	else:s.shelter()
	return s.mesh()

class Builder:
	extends Form.Sculpt
	const WOOD:=Color("8f5933")
	const BARK:=Color("5c3927")
	const REED:=Color("d4a554")
	const LASH:=Color("deaf67")

	func pole(a:Vector3,b:Vector3,r:float,tint:=WOOD)->void:
		tube([Vector4(a.x,a.y,a.z,r),Vector4(b.x,b.y,b.z,r*.82)],tint,5)

	func quad(a:Vector3,b:Vector3,c:Vector3,d:Vector3,n:Vector3,tint:Color)->void:
		face(a,b,c,n,tint)
		face(c,d,a,n,tint)

	# Curved hoops, a low back, irregular sewn panels and an open front.
	func _hoop(i:int,j:int)->Vector3:
		var angle:=j*PI/8.
		var z:float=[-1.11,-.83,-.18,.49,.93][i]
		var width:float=[.59,.88,1.20,1.31,1.29][i]
		var h:float=[.39,.75,1.06,1.31,1.34][i]
		var gather:=sin(i*4.8+j*2.32)
		return Vector3(cos(angle)*(width+.047*gather)+.06*sin(angle),
			-.035+(h+.054*gather)*sin(angle),z+.10*sin(angle*2.+i*.65))

	func shelter()->void:
		for i in 5:
			var path:Array[Vector4]=[]
			for j in 9:
				var p:=_hoop(i,j)
				path.append(Vector4(p.x,p.y,p.z+.01,.021))
				if i==4 or j==8:continue
				var a:=(j+.5)*PI/8.
				var outward:=Vector3(cos(a),sin(a),-.4)
				var tint:=Color(["a75931","bf884d","c5874f","95552f","d69b55"][(j+i*3)%5])
				quad(p,_hoop(i,j+1),_hoop(i+1,j+1),_hoop(i+1,j),outward,tint)
			tube(path,BARK,5)
		for j in 8:
			face(_hoop(0,j),_hoop(0,j+1),Vector3(0.,-.03,-1.15),Vector3.FORWARD,BARK)
		for side:float in [-1.,1.]:
			var foot:=Vector3(side*1.04,-.04,1.03)
			var tip:=Vector3(-side*.16,1.54,.87)
			pole(foot,tip,.05)
			pole(foot,foot+Vector3(-side*.06,.09,0.),.061,LASH)
			pole(Vector3(1.34*side,0.,.9),Vector3(1.28*side,.36,.83),.039,BARK)
			for i in 3:
				var outer:=_hoop(4,i if side>0. else 8-i)
				var inner:=_hoop(4,i+1 if side>0. else 7-i)
				face(outer,inner,Vector3(side*.74,-.025,.94),Vector3.BACK,Color("c37c45"))
		pole(Vector3(0.,1.29,.94),Vector3(.028,1.41,.94),.085,LASH)
		for i in 4:
			pole(_hoop(i,4)+Vector3.UP*.025,_hoop(i+1,4)+Vector3.UP*.025,.034,WOOD)
		for side:float in [-1.,1.]:
			for i in 4:
				var p:=_hoop(i,0 if side>0. else 8)
				pole(p,p+Vector3(.07*side,.22,.025),.035,BARK)
		quad(Vector3(-1.,.008,-.75),Vector3(1.,.008,-.75),Vector3(1.,.008,1.),Vector3(-1.,.008,1.),Vector3.UP,Color("42281d"))

	# S3 plan ratio 8 : 4.5. Light posts, wall panels, layered reed cover.
	# Door, gables, height, roofing and lashing are drawing choices.
	func house()->void:
		var length:=2.35
		var breadth:=length*4.5/8.
		for side:float in [-1.,1.]:
			var z:=side*breadth
			var x:=side*length
			quad(Vector3(-length,-.08,z),Vector3(length,-.08,z),Vector3(length,.85,z),Vector3(-length,.85,z),Vector3.BACK*side,Color("b88048"))
			for j in 12:
				var at:=-length+2.*length*j/11.
				pole(Vector3(at,-.075,z),Vector3(at+.017*sin(j),.935,z),.033,BARK)
			for t in [.14,.59]:
				pole(Vector3(-length,t,z*1.02),Vector3(length,t,z*1.02),.019,WOOD)
			# Reed wall with darker inner space at the entrance.
			for j in 18:
				var a:=lerpf(-breadth,breadth,j/18.)
				var b:=lerpf(-breadth,breadth,(j+1)/18.)
				var h0:=1.995-1.21*absf(a)/breadth
				var h1:=1.995-1.21*absf(b)/breadth
				var sill:=1.035 if side>0. and j>=6 and j<12 else -.07
				var tint:=Color("ca9957").darkened(.095*(j%3))
				quad(Vector3(x,sill,a),Vector3(x,sill,b),Vector3(x,h1,b),Vector3(x,h0,a),Vector3.RIGHT*side,tint)
			pole(Vector3(x,-.06,-.44),Vector3(x,1.63,-.44),.045,BARK)
			pole(Vector3(x,-.06,.44),Vector3(x,1.63,.44),.045,BARK)
			pole(Vector3(x,1.04,-.56),Vector3(x,1.04,.56),.052,WOOD)
			pole(Vector3(2.40,.75,z),Vector3(2.40,2.035,0.),.04,WOOD)
			for j in 3:
				var run:=.565
				var t:=j*run
				var y:=2.126-.852*t
				for i in 25:
					var ax:=-2.62+5.24*i/25.
					var bx:=-2.62+5.24*(i+1)/25.
					var end:=t+run+.095+.05*sin(i*3.4+j)
					var sag:=.038*sin(ax*1.24)
					var a:=Vector3(ax,y+sag,side*t)
					var b:=Vector3(bx,y+sag,side*t)
					var d:=Vector3(ax,y-.857*(end-t)+sag,side*end)
					var c:=Vector3(bx,d.y,side*end)
					var straw:=REED.darkened(.057*j+.046*(i%3)).lightened(.05*sin(i))
					quad(a,b,c,d,Vector3(0.,.86,side),straw)
					quad(c,d,d-Vector3.UP*.096,c-Vector3.UP*.096,Vector3.BACK*side,straw.darkened(.24))
					if i in [0,24]:
						var edge:=a if i==0 else b
						var tip:=d if i==0 else c
						quad(edge,tip,tip-Vector3.UP*.13,edge-Vector3.UP*.13,Vector3.LEFT if i==0 else Vector3.RIGHT,straw.darkened(.18))
					if i%2==0:pole(a+Vector3.UP*.012,d+Vector3.UP*.009,.011,straw.lightened(.23))
				pole(Vector3(-2.61,y-.255,side*(t+.36)),Vector3(2.61,y-.255,side*(t+.36)),.029,WOOD)
		pole(Vector3(-2.72,2.14,0.),Vector3(2.7,2.14,0.),.105,REED)
		for i in 7:
			var x:=-2.47+i*.82
			pole(Vector3(x,2.14,0.),Vector3(x+.06,2.14,0.),.12,WOOD)
		quad(Vector3(2.21,-.08,-.54),Vector3(2.21,-.08,.54),Vector3(2.21,1.11,.54),Vector3(2.21,1.11,-.54),Vector3.RIGHT,Color("30221c"))
