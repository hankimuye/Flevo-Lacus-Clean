extends RefCounted
## Illustrative farm buildings for the peat settlement. Local units are
## metres before map enlargement. Both house forms and the shed share
## an east-west local ridge (X), an entrance at +Z and a sill at Y=0.
const Hut=preload("res://scripts/hut_06G.gd")

static func build(variant:int,raised:bool=false)->ArrayMesh:
	var s:=Farm.new()
	s.layout(variant)
	s.walls()
	s.roof()
	if raised:s.mound()
	return s.mesh()

class Farm:
	extends Hut.Builder
	const DARK:=Color("39251d")
	const OAK:=Color("79482e")
	const BOARD:=Color("aa7141")
	var x:float
	var z:float
	var peak:float
	var edge:float
	var clip:float
	var door:float
	var daub:Color
	var straw:Color
	var shed:bool

	# Low, individual turf mounds at Marcnesse. Their footprints form
	# part of the house mesh, so the same nine dry-land checks apply.
	func mound()->void:
		var lift:=Vector3.UP*1.72
		for k in points.size():points[k]+=lift
		var rim:=PackedVector3Array()
		var toe:=PackedVector3Array()
		for i in 22:
			var a:=TAU*i/22.
			var v:=Vector3(cos(a),0.,sin(a))
			var d:=1.+.038*sin(7.*a)
			rim.append(lift+v*Vector3(x+1.54,0.,z+2.47)*d)
			toe.append(v*Vector3(x+3.0,0.,z+4.6)*d-Vector3.UP*.29)
		for i in 22:
			var j:=(i+1)%22
			face(lift,rim[i],rim[j],Vector3.UP,Color("be9e5e"))
			var earth:=Color("ac9652") if i in [4,5,6] else Color("859245")
			quad(toe[i],toe[j],rim[j],rim[i],Vector3.UP,earth)

	func layout(kind:int)->void:
		shed=kind==2
		x=Vector3(7.45,6.91,3.02)[kind]
		z=Vector3(3.04,3.16,2.05)[kind]
		peak=Vector3(4.96,4.77,3.69)[kind]
		edge=Vector3(1.94,1.87,1.82)[kind]
		clip=1.63 if kind==1 else 0.
		door=Vector3(-1.34,1.29,0.)[kind]
		daub=Color(["e2bd87","d6aa6b","ac7541"][kind])
		straw=Color(["c59859","a37b45","b98646"][kind])

	# Plane of the reed covering. The end hips reach the gable at t=.4.
	# At the entrance the skirt rises slightly for headroom.
	func tile(u:float,t:float,side:float)->Vector3:
		var px:=u*(x-clip*maxf(0.,1.-t/.4))
		var py:=lerpf(peak,edge,t)-.28*t*(1.-t)
		py+=.041*sin(6.*u)*(1.-u*u)
		if side>0.:py+=.26*t*t*(1.-smoothstep(.6,1.8,absf(px-door)))
		return Vector3(px,py,side*z*t)

	func walls()->void:
		var hx:=x-.42
		var hz:=z-.49
		for side:float in [-1.,1.]:
			var n:=side*Vector3.BACK
			var base:=Vector3(-hx,0.,side*hz)
			var count:=14 if shed else 10
			var span:=Vector3.RIGHT*(2.*hx/count)
			for i in count:
				var a:=base+i*span
				var b:=a+span
				var h:=Vector3.UP*(tile(a.x/x,hz/z,side).y-.055)
				var k:=Vector3.UP*(tile(b.x/x,hz/z,side).y-.055)
				quad(a,b,b+k,a+h,n,daub.darkened(.055*sin(3.83*i)))
				if not shed or i%7==0:pole(a+n*.014,a+h+n*.014-Vector3.UP*.12,.095,BARK)
			pole(base+Vector3.UP*.11,base+Vector3(2.*hx,.11,0.),.10,OAK)
			pole(base+Vector3.UP*1.86,base+Vector3(2.*hx,1.86,0.),.094,BARK)
			if not shed:
				for end:float in [-1.,1.]:
					var foot:=Vector3(end*(hx-.02),.19,side*(hz+.035))
					pole(foot,foot+Vector3(-end*1.28,1.67,0.),.067,OAK)
			gable(hx,hz,side)
		entrance(hz)
		if not shed:
			var spot:=Vector3(-door*2.49,1.26,hz+.04)
			quad(spot,spot+Vector3.RIGHT*.61,spot+Vector3(.61,.48,0.),spot+Vector3.UP*.48,Vector3.BACK,DARK)
			pole(spot+Vector3.LEFT*.09,spot+Vector3.RIGHT*.71,.065,BOARD)
			for dx in [.19,.42]:pole(spot+Vector3.RIGHT*dx,spot+Vector3(dx,.48,0.),.029,OAK)

	func gable(hx:float,hz:float,side:float)->void:
		var n:=Vector3.RIGHT*side
		var center:=Vector3(hx*side,0.,0.)
		var ends:=PackedVector3Array()
		# Clamp the top planks to the underside of the short hip.
		var stop:=.4*(1.-(x-hx)/clip) if clip>0. else 0.
		for i in 13:
			var p:=lerpf(-hz,hz,i/12.)
			var h:=tile(side,maxf(stop,absf(p)/z),signf(p)).y-.067
			ends.append(center+Vector3(0.,h,p))
		for i in 12:
			var a:=center+Vector3.BACK*ends[i].z
			var b:=center+Vector3.BACK*ends[i+1].z
			var tint:=BOARD.darkened(.1*cos(i*2.02))
			quad(a,b,ends[i+1],ends[i],n,tint)
		var beam:=center+n*.053+Vector3.UP*1.86
		pole(beam+Vector3.FORWARD*hz,beam+Vector3.BACK*hz,.101,BARK)
		pole(center+n*.044,ends[6]+n*.044,.092,BARK)
		for i in [0,12]:
			var corner:=center+n*.042+Vector3.BACK*ends[i].z
			pole(corner,ends[i]+n*.042,.099,BARK)
			pole(corner+Vector3.UP*1.86,beam+Vector3.UP*(.97 if shed else 1.43),.074,OAK)

	func entrance(hz:float)->void:
		var half:=.86 if shed else .67
		var a:=Vector3(door-half,0.,hz+.13)
		var b:=Vector3(door+half,0.,hz+.13)
		var high:=Vector3.UP*1.89
		quad(a,b,b+high,a+high,Vector3.BACK,DARK)
		for p:Vector3 in [a,b]:pole(p,p+high,.125,BOARD)
		pole(a+high-Vector3.RIGHT*.13,b+high+Vector3.RIGHT*.13,.119,OAK)
		# An angled leaf of split boards leaves a dark opening beside it.
		var slat:=Vector3(half*.24,0.,.05)
		for i in 4:
			var p:=a+slat*i+Vector3.BACK*.035
			quad(p,p+slat,p+slat+high,p+high,Vector3.BACK,BOARD.darkened(.075*(i%3)))
		for y in [.29,1.48]:
			var foot:=a+Vector3(0.,y,.087)
			pole(foot,foot+4.*slat,.054,BARK)

	func roof()->void:
		var strips:=12 if shed else 30
		for side:float in [-1.,1.]:
			for j in 5:
				var t:=.2*j
				var layer:=Vector3.UP*(4-j)*.026
				var lip:=Vector3.DOWN*(.026 if j<4 else .19)
				for i in strips:
					var u:=2.*i/strips-1.
					var v:=2.*(i+1)/strips-1.
					var a:=tile(u,t,side)+layer
					var b:=tile(v,t,side)+layer
					var c:=tile(v,t+.2,side)+layer
					var d:=tile(u,t+.2,side)+layer
					var tint:=straw.darkened(.041*j+.054*cos(2.21*i+.74*j))
					quad(a,b,c,d,Vector3.UP+Vector3.BACK*side,tint)
					quad(d,c,c+lip,d+lip,Vector3.BACK*side,tint.darkened(.31))
					var drop:=Vector3.DOWN*.19
					quad(a+drop,b+drop,c+drop,d+drop,Vector3.DOWN,DARK)
					if clip==0. or j>=2:
						if i==0:quad(a,d,d+drop,a+drop,Vector3.LEFT,tint.darkened(.27))
						if i==strips-1:quad(b,c,c+drop,b+drop,Vector3.RIGHT,tint.darkened(.27))
				if clip>0. and j<2:
					var crown:=tile(side,t,1.)+layer
					var near:=tile(side,t+.2,1.)+layer
					var far:=tile(side,t+.2,-1.)+layer
					var out:=Vector3.UP+Vector3.RIGHT*side
					face(crown,near,far,out,straw)
					if j==1:face(crown,far,tile(side,t,-1.)+layer,out,straw)
					var drop:=Vector3.DOWN*(.026 if j==0 else .19)
					quad(near,far,far+drop,near+drop,Vector3.RIGHT*side,straw.darkened(.31))
			# Bound ridge cap and end lashings.
			for end:float in [-1.,1.]:
				var last:=tile(end,0.,side)+Vector3.UP*.10
				for j in 5:
					var tip:=tile(end,(j+1)*.2,side)+Vector3.UP*(3-j)*.026
					pole(last,tip,.058,REED)
					last=tip
		var ridge:=x-clip
		pole(Vector3(-ridge,peak+.101,0.),Vector3(ridge,peak+.101,0.),.157,straw)
		var ties:=5 if shed else 11
		for i in ties:
			var p:=Vector3(lerpf(-ridge+.22,ridge-.22,i/float(ties-1)),peak+.101,0.)
			pole(p-Vector3.RIGHT*.062,p+Vector3.RIGHT*.062,.192,OAK)
