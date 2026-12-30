extends RefCounted
## Small, original map symbols. A standing person is one unit tall.
## Canoe, stance, catch and trap illustrate activities in the wetland.
const People=preload("res://scripts/mensen_06G.gd")

static func build(kind:int)->ArrayMesh:
	var s:=Fisher.new()
	match kind:
		0:
			s.dugout()
			s.paddler()
		1:
			s.trap()
			s.fish(Vector3(.207,.044,.197),.11,.88)
			s.fish(Vector3(-.172,.05,.334),-.23,1.)
		_:return null
	return s.mesh()

class Fisher:
	extends People.Figure
	const WOOD:=Color("995026")
	const RIM:=Color("e7a052")
	const INSIDE:=Color("5f311c")
	const WICKER:=Color("c98b43")

	# Cross-sections follow a single hollowed trunk. The return path
	# around each cut rim runs down the inner wall and across the floor.
	func dugout()->void:
		var prev:=PackedVector3Array()
		var tint:Array[Color]=[WOOD,WOOD.darkened(.16),WOOD.darkened(.32),WOOD.darkened(.16),WOOD,
			RIM,INSIDE,INSIDE.lightened(.08),INSIDE.lightened(.18),INSIDE.lightened(.08),INSIDE,RIM]
		var profile:Array[Vector4]=[Vector4(-1.60,.075,.05,.14),Vector4(-1.42,.175,-.038,.128),
			Vector4(-1.22,.225,-.084,.119),Vector4(-.72,.258,-.101,.113),
			Vector4(.2,.26,-.107,.11),Vector4(1.,.232,-.091,.122),
			Vector4(1.34,.174,-.036,.14),Vector4(1.52,.092,.032,.153),Vector4(1.60,.023,.103,.157)]
		for k in profile.size():
			var q:=profile[k]
			var x:=q.x
			var w:=q.y
			var y:=q.z
			var h:=q.w
			var rim:=minf(.042,w*.37)
			var floor_y:=maxf(.014,y+.34*(h-y))
			var loop:=PackedVector3Array([
				Vector3(x,h,-w),Vector3(x,lerpf(y,h,.39),-w*.96),Vector3(x,y,-w*.53),
				Vector3(x,y,w*.53),Vector3(x,lerpf(y,h,.39),w*.96),Vector3(x,h,w),
				Vector3(x,h+.007,w-rim),Vector3(x,lerpf(y,h,.62),.74*w),
				Vector3(x,floor_y,w*.47),Vector3(x,floor_y,-w*.47),
				Vector3(x,lerpf(y,h,.62),-.74*w),Vector3(x,h+.007,-w+rim)])
			if k>0:
				var block:=k<=2 or k>6
				if block:
					face(prev[6],loop[6],loop[11],Vector3.UP,RIM)
					face(prev[6],loop[11],prev[11],Vector3.UP,RIM)
				for i in loop.size():
					if block and i>=6 and i<=10:continue
					var j:=(i+1)%loop.size()
					var normal:=Vector3.RIGHT.cross(loop[j]-loop[i])
					face(prev[i],prev[j],loop[i],normal,tint[i])
					face(prev[j],loop[j],loop[i],normal,tint[i])
			if k in [0,2,6,8]:
				var end:=k==0 or k==8
				var cap:=Color("ad6332") if end else INSIDE
				var outward:=Vector3.LEFT if k==0 or k==6 else Vector3.RIGHT
				var c:=Vector3(x,lerpf(y,h,.7),0.)
				var first:=0 if end else 6
				for i in range(first,first+6):
					face(c,loop[i],loop[first+(i+1)%6],outward,cap)
			prev=loop

	func paddler()->void:
		skin=Color("c47b4b")
		hair=Color("37221f")
		coat=Color("dea14d")
		for s:float in [-1.,1.]:
			var z:=s*.068
			tube([Vector4(-.43,.055,z,.042),Vector4(-.128,.069,z,.057),
				Vector4(-.248,.207,z,.071)],LEATHER)
		form([Vector4(-.25,.134,.125,.158),Vector4(-.207,.287,.113,.121),
			Vector4(-.155,.427,.105,.156),Vector4(-.135,.478,.071,.085)],coat)
		form([Vector4(-.229,.234,.13,.148),Vector4(-.218,.268,.127,.144)],LEATHER)
		head(-.092,.469,1)
		# Two different grips on the same slanting shaft.
		var high:=Vector4(.137,.481,-.02,.04)
		var low:=Vector4(.097,.284,.293,.04)
		for s:float in [-1.,1.]:
			var elbow:=Vector4(-.018,.375,-.149,.043) if s<0. else Vector4(-.073,.28,.229,.043)
			var grip:=high if s<0. else low
			tube([Vector4(-.152,.413,.122*s,.059),elbow],coat)
			tube([elbow,elbow.lerp(grip,.81),grip],skin)
		tube([Vector4(.149,.54,-.115,.019),Vector4(.063,.116,.56,.018)],RIM)
		# Flattened blade entering the water on the right.
		var prev:=PackedVector3Array()
		for q:Vector4 in [Vector4(.067,.135,.53,.019),Vector4(.052,.059,.65,.078),
				Vector4(.031,-.04,.81,.083),Vector4(.024,-.077,.87,.014)]:
			var c:=Vector3(q.x,q.y,q.z)
			var a:=Vector3.RIGHT*q.w
			var b:=Vector3(0.,.019,.011)
			var ring:=PackedVector3Array([c+a,c+b,c-a,c-b])
			if prev.size():join(prev,ring,c,Color("d28237"))
			prev=ring

	# Longitudinal willow rods, transverse lashings and an inward funnel.
	func trap()->void:
		var sections:Array[Vector2]=[Vector2(-.52,.042),Vector2(-.43,.102),Vector2(-.27,.152),
			Vector2(-.056,.196),Vector2(.137,.207),Vector2(.318,.204),Vector2(.504,.187),
			Vector2(.37,.105),Vector2(.254,.048)]
		var prev:=PackedVector3Array()
		for k in sections.size():
			var q:=sections[k]
			var centre:=Vector3(q.x,.215,-.112)
			var radius:=q.y
			var ring:=PackedVector3Array()
			for i in 32:
				var a:=(i+.5)*TAU/32.
				var dir:=Vector3(0.,cos(a),sin(a))
				ring.append(centre+dir*radius)
			if k>0:
				for i in range(0,32,2):
					var normal:=ring[i]-centre
					var colour:=WICKER if i%4==0 else WICKER.darkened(.21)
					if k>=7:colour=colour.darkened(.4)
					face(prev[i],prev[i+1],ring[i],normal,colour)
					face(prev[i+1],ring[i+1],ring[i],normal,colour)
			if k<7:
				var rope:=Color("78411e") if k%2==0 else Color("edb771")
				for sign_x:float in [-1.,1.]:
					var stripe:=PackedVector3Array()
					for point in ring:
						stripe.append(point+Vector3.RIGHT*sign_x*.015+(point-centre).normalized()*.007)
					if sign_x>0.:join(prev,stripe,centre,rope)
					prev=stripe
			prev=ring
		tube([Vector4(-.58,.215,-.112,.045),Vector4(-.482,.215,-.112,.034)],LEATHER)

	func fish(p:Vector3,angle:float,h:float)->void:
		var first:=points.size()
		var silver:=Color("b8ced0")
		torso([Vector4(-.196,-.019,.019,.022),Vector4(-.026,-.05,.05,.087),
			Vector4(.091,-.045,.045,.067),Vector4(.18,-.012,.012,.014)],silver)
		var tail:=Vector3(-.153,.01,0.)
		var mid:=Vector3(-.264,.0,0.)
		for s:float in [-1.,1.]:
			face(tail,mid,Vector3(-.303,.003,.085*s),Vector3.UP,Color("435b64"))
		tube([Vector4(.102,.034,0.,.018),Vector4(.102,.057,0.,.015)],Color("142130"),5)
		var yaw:=Basis(Vector3.UP,angle)
		for i in range(first,points.size()):points[i]=p+yaw*points[i]*h
