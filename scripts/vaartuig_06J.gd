extends RefCounted
## A small Roman-period inland vessel. Bow +X, waterline Y=0, one unit
## per standing person (about 1.7 m). A sailing rig and a rowing crew are
## shown together to explain the two forms of propulsion on one symbol.
const People=preload("res://scripts/mensen_06G.gd")

static func build()->ArrayMesh:
	var ship:=Vessel.new()
	ship.hull()
	ship.rig()
	ship.crew()
	return ship.mesh()

class Vessel:
	extends People.Figure
	const OAK:=Color("824327")
	const ASH:=Color("c68a4d")
	const HEMP:=Color("926d42")
	const LINEN:=Color("edd6a3")
	const MAST:=Vector3(1.95,4.47,0.)
	const YARD:=Vector3(2.04,4.16,0.)
	const SPAN:=Vector3(.66,.02,1.66)

	func rod(a:Vector3,b:Vector3,r:float,hue:Color,sides:int=5)->void:
		tube([Vector4(a.x,a.y,a.z,r),Vector4(b.x,b.y,b.z,r)],hue,sides)

	func panel(a:Vector3,b:Vector3,c:Vector3,d:Vector3,n:Vector3,hue:Color)->void:
		face(a,b,c,n,hue)
		face(a,c,d,n,hue)

	func hull()->void:
		# Stations give length, half-beam, keel and top of gunwale.
		var stations:Array[Vector4]=[
			Vector4(-4.65,.025,.79,1.04),Vector4(-4.48,.142,.40,.77),
			Vector4(-4.14,.31,.06,.612),Vector4(-3.52,.567,-.125,.495),
			Vector4(-2.78,.74,-.196,.426),Vector4(-1.51,.79,-.23,.404),
			Vector4(.33,.79,-.23,.397),Vector4(1.73,.771,-.217,.402),
			Vector4(2.81,.707,-.183,.423),Vector4(3.62,.535,-.11,.476),
			Vector4(4.24,.281,-.042,.56),Vector4(4.65,.031,.062,.704)]
		var tints:Array[Color]=[Color("43261e"),OAK,Color("a85e30"),
			Color("803728"),ASH,Color("e4b46e"),Color("62361f")]
		for side:float in [-1.,1.]:
			var prev:=PackedVector3Array()
			for q in stations:
				var w:=side*q.y
				var x:=q.x
				var h:=q.w
				var y:=q.z
				var deck:=maxf(.098,h-.274)
				var ring:=PackedVector3Array([Vector3(x,y,0.),
					Vector3(x,lerpf(y,h,.32),w*.74),Vector3(x,lerpf(y,h,.56),w*.898),
					Vector3(x,lerpf(y,h,.77),w*.964),Vector3(x,h-.046,w),
					Vector3(x,h,w),Vector3(x,h,.91*w),Vector3(x,deck,.78*w)])
				if prev.size()>0:
					for j in tints.size():
						var normal:=Vector3.BACK*side if j<5 else (Vector3.UP if j==5 else Vector3.FORWARD*side)
						panel(prev[j],prev[j+1],ring[j+1],ring[j],normal,tints[j])
					panel(prev[7],prev[7]*Vector3(1.,1.,0.),Vector3(x,deck,0.),ring[7],Vector3.UP,Color("97582d"))
				if absf(x)>4.6:
					for j in 5:
						panel(ring[j],ring[j+1],ring[j+1]*Vector3(1.,1.,0.),ring[j]*Vector3(1.,1.,0.),Vector3.RIGHT*x,OAK)
				prev=ring
		# Raised stern and stem cappings.
		tube([Vector4(-4.51,.56,0.,.11),Vector4(-4.65,.923,0.,.077),
			Vector4(-4.642,1.141,0.,.067),Vector4(-4.55,1.26,0.,.052)],OAK)
		tube([Vector4(4.56,.128,0.,.074),Vector4(4.66,.594,0.,.071),
			Vector4(4.72,.851,0.,.053)],OAK)
		rod(Vector3(4.72,.84,0.),Vector3(4.725,.91,0.),.06,ASH)

	# Square on the yard, braced slightly across the boat. The lower edge
	# lifts in the middle and the seams follow the curve of the cloth.
	func cloth(u:float,v:float)->Vector3:
		var belly:=sin(PI*v)*(.52-.37*u*u)+v*(.216-.41*u*u)
		return YARD+SPAN*(u*(1.-.054*v))+Vector3(belly,-v*(2.15+.28*u*u),-.3*belly)

	func rig()->void:
		tube([Vector4(1.95,.099,0.,.085),Vector4(1.95,3.98,0.,.056),
			Vector4(MAST.x,MAST.y,0.,.045)],OAK,8)
		rod(YARD-SPAN*1.105,YARD+SPAN*1.105,.048,ASH)
		for i in 12:
			var u:=i/6.-1.
			var right:=u+1./6.
			for j in 5:
				var a:=j*.2
				var b:=a+.2
				var tone:=LINEN.darkened(.031 if i%2==0 else .0)
				panel(cloth(u,a),cloth(right,a),cloth(right,b),cloth(u,b),Vector3.RIGHT,tone)
				if i%3==0:
					rod(cloth(u,a),cloth(u,b),.013,Color("c79f6a"),4)
				if i==11:rod(cloth(right,a),cloth(right,b),.013,Color("c79f6a"),4)
			rod(cloth(u,1.),cloth(right,1.),.015,Color("c79f6a"),4)
		for side:float in [-1.,1.]:
			rod(MAST,YARD+SPAN*side,.014,HEMP)
			rod(MAST,Vector3(.21,.41,.76*side),.016,HEMP)
			rod(cloth(side,1.),Vector3(-1.,.41,.77*side),.015,HEMP)
		rod(MAST,Vector3(4.52,.67,0.),.015,HEMP)

	# A broad, tapered oar blade set into the water. The steering oars
	# are larger and sweep aft, well behind the last rowing bench.
	func sweep(grip:Vector3,tip:Vector3,width:Vector3)->void:
		var neck:=grip.lerp(tip,.77)
		rod(grip,neck,.024,ASH)
		var prev:=PackedVector3Array()
		for q:Vector2 in [Vector2(.753,.24),Vector2(.818,.86),Vector2(.96,1.),Vector2(1.,.58)]:
			var mid:=grip.lerp(tip,q.x)
			var w:=width*q.y
			var h:=Vector3.UP*.021
			var ring:=PackedVector3Array([mid+w,mid+h,mid-w,mid-h])
			if prev.size()>0:join(prev,ring,mid,Color("d69247"))
			prev=ring

	# Seated rowers look aft. Each pair of hands straddles the inboard grip.
	func rower(x:float,s:float,v:int)->void:
		var first:=points.size()
		coat=Color(["e1ba7e","bd5e3d","dec590","a04b35"][v%4])
		skin=Color("bd7345") if v%2==0 else Color("d18a53")
		hair=Color("382621") if v%3==0 else Color("603523")
		form([Vector4(.0,.248,.118,.145),Vector4(.06,.434,.112,.127),
			Vector4(.084,.571,.096,.157),Vector4(.086,.637,.067,.083)],coat,0.,6)
		head(.139,.624,v%2+1)
		for side:float in [-1.,1.]:
			tube([Vector4(.018,.304,.071*side,.062),Vector4(.267,.355,.072*side,.054),
				Vector4(.365,.137,.072*side,.034)],LEATHER,5)
			var elbow:=Vector4(.172,.404,.18*side,.041)
			tube([Vector4(.09,.56,.117*side,.059),elbow],coat,5)
			tube([elbow,Vector4(.316-.03*side,.541-.029*side,.108*side,.042)],skin,5)
		for k in range(first,points.size()):
			var p:=points[k]
			points[k]=Vector3(x-p.x,p.y,s*(.314+p.z))
		var grip:=Vector3(x-.36,.582,.159*s)
		var tip:=Vector3(x+.26,-.063,2.426*s)
		sweep(grip,tip,Vector3(.086,0.,-.024*s))
		rod(Vector3(x-.193,.362,.733*s),Vector3(x-.193,.478,.733*s),.029,OAK)

	func crew()->void:
		for i in 8:
			var x:=-2.435+i*.677
			rod(Vector3(x,.24,-.692),Vector3(x,.24,.692),.05,ASH,4)
			rower(x,-1.,i)
			rower(x,1.,i+1)
		# Steersman facing the bow.
		coat=Color("a3452e")
		skin=Color("cd8656")
		hair=Color("4e3329")
		var at:=Vector3(-3.72,.283,0.)
		var first:=points.size()
		for side:float in [-1.,1.]:
			var z:=side*.113
			tube([Vector4(side*.068,0.,z,.046),Vector4(.067,.253,z,.054),
				Vector4(.0,.437,z*.59,.072)],LEATHER)
			var elbow:=Vector4(.056,.548,.226*side,.046)
			tube([Vector4(.014,.747,.124*side,.059),elbow],coat)
			tube([elbow,Vector4(.196,.536,.306*side,.04)],skin)
		form([Vector4(.0,.389,.15,.17),Vector4(.0,.551,.102,.127),
			Vector4(.013,.757,.108,.166),Vector4(.029,.818,.061,.084)],coat)
		head(.052,.821,1)
		for k in range(first,points.size()):points[k]+=at
		for side:float in [-1.,1.]:
			sweep(at+Vector3(.236,.572,.257*side),Vector3(-4.57,-.07,1.38*side),Vector3(.143,0.,.127*side))
