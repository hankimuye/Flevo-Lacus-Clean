extends RefCounted
## Human map symbols with a common standing height of one, looking along +X.
## The poses and clothing illustrate activities, not particular individuals.
const Form=preload("res://scripts/fauna_vorm_06F.gd")

static func build(pose:int=0)->ArrayMesh:
	var figure:=Figure.new()
	var v:=posmod(pose,3)
	figure.skin=Color(["c68151","ad653e","d69a6a"][v])
	figure.coat=Color(["dfbc80","d98a50","b4693f"][v])
	figure.hair=Color(["392620","30221c","583527"][v])
	figure.body(v)
	return figure.mesh()

class Figure:
	extends Form.Sculpt
	const LEATHER:=Color("663c26")
	var skin:Color
	var hair:Color

	# Horizontal sections (x, height, depth radius, width radius).
	func form(rings:Array[Vector4],tint:Color,z:float=0.,sides:int=8)->void:
		var prev:=PackedVector3Array()
		var last:=Vector3.ZERO
		for k in rings.size():
			var q:=rings[k]
			var centre:=Vector3(q.x,q.y,z)
			var ring:=PackedVector3Array()
			for i in sides:
				var a:=(i+.5)*TAU/sides
				ring.append(centre+Vector3(q.z*cos(a),0.,q.w*sin(a)))
			if k>0:join(prev,ring,(centre+last)*.5,tint)
			if k==0 or k==rings.size()-1:
				var up:=Vector3.UP if k>0 else Vector3.DOWN
				for i in sides:face(centre,ring[i],ring[(i+1)%sides],up,tint)
			last=centre
			prev=ring

	func head(x:float,y:float,v:int)->void:
		form([Vector4(x+.018,y,.042,.044),Vector4(x+.005,y+.055,.087,.078),
			Vector4(x,y+.122,.082,.08)],skin)
		form([Vector4(x+.079,y+.046,.021,.022),Vector4(x+.073,y+.097,.008,.01)],skin)
		# Dark cap of hair and a separate sweep down the nape.
		form([Vector4(x-.005,y+.096,.097,.092),Vector4(x-.008,y+.146,.088,.084),
			Vector4(x-.013,y+.178,.05,.05)],hair)
		form([Vector4(x-.069,y-.018,.03,.044),Vector4(x-.059,y+.068,.052,.084),
			Vector4(x-.044,y+.128,.06,.085)],hair)
		if v==1:
			form([Vector4(x+.043,y-.019,.031,.031),Vector4(x+.035,y+.039,.06,.068)],hair)
		if v==0:
			form([Vector4(x-.096,y+.079,.034,.034),Vector4(x-.099,y+.124,.056,.055),
				Vector4(x-.095,y+.165,.032,.031)],hair)

	func body(v:int)->void:
		var low:=v==1
		var walking:=v==2
		for s:float in [-1.,1.]:
			var foot:float=(.178 if s>0. else -.17) if low else s*(.164 if walking else -.049)
			var z:=s*(.093 if low else .066)
			form([Vector4(foot+.026,0.,.079,.041),Vector4(foot+.027,.031,.077,.042),
				Vector4(foot,.069,.043,.039)],LEATHER,z)
			if low:
				var knee:=Vector4(.152,.299,z,.054) if s>0. else Vector4(.103,.058,z,.056)
				tube([Vector4(foot,.04,z,.037),knee,Vector4(-.122,.205,z,.072)],Color("805030"))
			else:
				tube([Vector4(foot,.042,z,.034),Vector4(foot*.61+.03,.268,z,.05),
					Vector4(.0,.48,z,.067)],Color("865336") if walking else Color("996348"))
		if low:
			form([Vector4(-.12,.145,.12,.166),Vector4(-.061,.302,.113,.126),
				Vector4(.045,.427,.094,.155),Vector4(.064,.474,.068,.075)],coat)
			form([Vector4(-.078,.27,.12,.139),Vector4(-.06,.308,.119,.133)],LEATHER)
			head(.142,.456,v)
			for s:float in [-1.,1.]:
				var elbow:=Vector4(.103,.257,.16*s,.038)
				tube([Vector4(.045,.411,.113*s,.06),elbow],coat)
				tube([elbow,Vector4(.239,.114+s*.034,.103*s,.027),
					Vector4(.27,.088+s*.034,.066*s,.033)],skin)
		else:
			form([Vector4(0.,.373,.129,.17),Vector4(0.,.561,.101,.117),
				Vector4(.002,.748,.109,.16),Vector4(.007,.793,.067,.086)],coat)
			form([Vector4(0.,.541,.111,.13),Vector4(0.,.578,.111,.125)],LEATHER)
			form([Vector4(.013,.78,.062,.059),Vector4(.019,.856,.051,.056)],skin)
			head(.034,.822,v)
			for s:float in [-1.,1.]:
				var elbow:=Vector4(.029,.573,s*.166,.041)
				var hand:=Vector4(.199,.548,s*.14,.041)
				if walking:
					elbow=Vector4(.081,.598,.17,.041) if s>0. else Vector4(-.114,.606,-.155,.043)
					hand=Vector4(.262,.649,.164,.04) if s>0. else Vector4(-.12,.409,-.15,.038)
				tube([Vector4(.003,.748,s*.121,.059),elbow],coat)
				tube([elbow,elbow.lerp(hand,.81),hand],skin)
			if walking:
				tube([Vector4(.296,.002,.171,.014),Vector4(.262,.656,.164,.016),
					Vector4(.235,.955,.178,.012)],Color("794420"))
			else:bundle()

	func bundle()->void:
		var straw:=Color("c8843a")
		form([Vector4(.22,.45,.089,.111),Vector4(.22,.503,.122,.151),
			Vector4(.22,.662,.136,.178)],straw)
		for y:float in [.51,.557,.605,.655]:
			var r:=.127+.091*(y-.51)
			form([Vector4(.22,y,r,r+.036),Vector4(.22,y+.013,r,r+.036)],Color("995028"))
		form([Vector4(.22,.649,.127,.158),Vector4(.22,.687,.109,.134),
			Vector4(.205,.711,.074,.096)],Color("e7c179"))
