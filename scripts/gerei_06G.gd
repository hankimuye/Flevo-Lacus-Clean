extends RefCounted
## Activity symbols in the same units as the people. Positions are local.
const Form=preload("res://scripts/fauna_vorm_06F.gd")

static func build(kind:int)->ArrayMesh:
	var s:=Objects.new()
	match kind:
		0,1:s.hearth(kind==1)
		2:
			s.vessel(Vector3(-.171,0.,-.052),.442,Color("be784c"))
			s.vessel(Vector3(.171,0.,.065),.326,Color("84523d"))
		3:s.flint()
		_:return null
	return s.mesh()

class Objects:
	extends Form.Sculpt

	# Uneven revolved profiles, including the inside lip of each vessel.
	func profile(p:Vector3,sections:Array[Vector2],tones:Array[Color],rough:float,depth:float=1.)->void:
		var prev:=PackedVector3Array()
		for k in sections.size():
			var ring:=PackedVector3Array()
			var r:=sections[k].x
			var y:=sections[k].y
			for i in 16:
				var a:=i*TAU/16.
				var d:=r*(1.+rough*(.7*sin(5.*a)+.55*cos(3.*a)))
				ring.append(p+Vector3(d*cos(a),y,d*sin(a)*depth))
			if k>0:
				var delta:=sections[k]-sections[k-1]
				for i in 16:
					var j:=(i+1)%16
					var a:=(i+.5)*TAU/16.
					var out:=Vector3(delta.y*cos(a),-delta.x,delta.y*sin(a))
					face(prev[i],prev[j],ring[i],out,tones[k-1])
					face(prev[j],ring[i],ring[j],out,tones[k-1])
			if k==0 or k==sections.size()-1:
				var normal:=Vector3.UP if k>0 else Vector3.DOWN
				for i in 16:
					face(p+Vector3.UP*y,ring[i],ring[(i+1)%16],normal,tones[-1] if k>0 else tones[0])
			prev=ring

	func hearth(clay:bool)->void:
		if clay:
			profile(Vector3.ZERO,[Vector2(.684,0.),Vector2(.609,.044),Vector2(.481,.055),
				Vector2(.32,.058),Vector2(.242,.061)],
				[Color("985336"),Color("c27b4f"),Color("a46849"),Color("6d4840"),Color("554039")],.059,.82)
		else:
			profile(Vector3.ZERO,[Vector2(.64,0.),Vector2(.499,.067),Vector2(.411,.079),
				Vector2(.325,.04),Vector2(.218,.03)],
				[Color("80604b"),Color("795440"),Color("483730"),Color("403632"),Color("56453b")],.087,.93)
		var bed:=.061 if clay else .038
		for i in 16:
			var a:=TAU*i/16.
			var d:=.217+.051*sin(7.*a)
			var col:=Color("f55e19") if i%3==0 else (Color("a59781") if i%2==0 else Color("332623"))
			chip(Vector3(cos(a)*d,bed,.84*sin(a)*d),Vector3(.059,.035,.038),a,col)
		var log:=Color("3a241c")
		tube([Vector4(-.386,.115,-.227,.047),Vector4(-.084,.12,-.104,.065),
			Vector4(.394,.118,-.048,.043)],log)
		tube([Vector4(-.257,.103,.182,.047),Vector4(.032,.114,.117,.056),
			Vector4(.196,.204,-.207,.035)],Color("573023"))
		tube([Vector4(.385,.102,.164,.043),Vector4(.08,.16,.026,.037)],log)
		# Small, low flames between the charred wood.
		for i in 3:
			var x:=float(i-1)*.097
			var h:float=[.237,.329,.218][i]
			var z:float=[.047,-.019,.043][i]
			tube([Vector4(x,bed,z,.07),Vector4(x+.009,.148,z,.06),
				Vector4(x-.031,h,z-.021,.004)],Color("ff7220"),5)
			tube([Vector4(x,.117,z+.053,.051),Vector4(x+.01,.161,z+.062,.031),
				Vector4(x+.032,.647*h+.032,z+.052,.004)],Color("ffd055"),5)

	func vessel(p:Vector3,h:float,clay:Color)->void:
		# A narrow base, rounded shoulder, slightly everted rim and dark hollow.
		var rings:Array[Vector2]=[Vector2(.112,0.),Vector2(.292,.211),Vector2(.391,.543),
			Vector2(.363,.722),Vector2(.305,.846),Vector2(.329,.987),Vector2(.277,1.),Vector2(.241,.73)]
		for i in rings.size():rings[i]*=h
		profile(p,rings,[clay.darkened(.17),clay,clay,clay.lightened(.086),clay,
			clay.lightened(.19),clay.darkened(.55),Color("2d201d")],.026)
		for i in 16:
			var a:=TAU*i/16.
			var n:=Vector3(cos(a),0.,sin(a))
			var c:=p+h*(n*(.315+.009*(.7*sin(5.*a)+.55*cos(3.*a)))+Vector3.UP*.922)
			var w:=n.cross(Vector3.UP)*h*.048
			face(c-w,c+w,c-Vector3.UP*h*.068,n,clay.darkened(.56))

	# Off-centre ridge and contrasting facets of the core and detached flakes.
	func chip(p:Vector3,r:Vector3,angle:float,tint:Color)->void:
		var axis:=Basis(Vector3.UP,angle)
		var edge:=PackedVector3Array()
		var top:=p+axis*(r*Vector3(.23,1.,-.12))
		for q:Vector2 in [Vector2(-1.,.04),Vector2(-.3,-.74),Vector2(.67,-1.),Vector2(1.,.4),Vector2(.32,.96)]:
			edge.append(p+axis*Vector3(q.x*r.x,0.,q.y*r.z))
		for i in 5:
			face(edge[i],edge[(i+1)%5],top,Vector3.UP,tint.lightened(.17) if i==1 else tint)

	func flint()->void:
		chip(Vector3(-.036,0.,-.009),Vector3(.109,.13,.099),.32,Color("474448"))
		for i in 11:
			var a:=TAU*i/11.
			var d:=.226+.055*sin(4.*a)
			var p:=Vector3(d*cos(a),0.,d*sin(a))
			var tint:=Color(["b7afa1","474246","726355","e0d4b8"][i%4])
			chip(p,Vector3(.062+.019*cos(3.*a),.026,.028+.013*sin(2.*a)),a*2.35,tint)
