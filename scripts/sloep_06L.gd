extends RefCounted
## An illustrative open boat. Bow +X, water y=0, deck y=.24.
## The rowers face aft. Their oars pivot independently about the pins.
const People=preload("res://scripts/mensen_06G.gd")

static func build()->ArrayMesh:
	var boat:=Boat.new()
	boat.hull()
	boat.rower(-.84,Color("99512e"),Color("733522"))
	boat.rower(.12,Color("44646a"),Color("b2884d"))
	return boat.mesh()

# Starboard blade extends toward +Z. Turn by PI about Y for the other
# side. Local origin is the pivot at (seat_x-.29, .60, side*.56).
static func oar()->ArrayMesh:
	var s:=Boat.new()
	s.rod(Vector3(0.,.166,-.35),Vector3(0.,-.398,.83),.023,Boat.RAIL)
	var prev:=PackedVector3Array()
	for q:Vector3 in [Vector3(.81,-.39,.027),Vector3(.89,-.43,.084),
			Vector3(1.24,-.607,.096),Vector3(1.29,-.64,.076)]:
		var p:=Vector3(0.,q.y,q.x)
		var edge:=Vector3.RIGHT*q.z
		var top:=Vector3(0.,.018,.009)
		var ring:=PackedVector3Array([p+edge,p+top,p-edge,p-top])
		if not prev.is_empty():s.join(prev,ring,p,Color("d29348"))
		prev=ring
	s.panel(prev[0],prev[1],prev[2],prev[3],Vector3.BACK,s.OAK)
	return s.mesh()

class Boat:
	extends People.Figure
	const OAK:=Color("824729")
	const RAIL:=Color("dca45d")
	const DARK:=Color("532c20")
	const HONEY:=Color("b7753d")

	func panel(a:Vector3,b:Vector3,c:Vector3,d:Vector3,out:Vector3,tint:Color)->void:
		face(a,b,c,out,tint)
		face(a,c,d,out,tint)

	func rod(a:Vector3,b:Vector3,r:float,tint:Color,n:int=6)->void:
		tube([Vector4(a.x,a.y,a.z,r),Vector4(b.x,b.y,b.z,r)],tint,n)

	# The forward part is clear for the traveller and landing plank.
	func hull()->void:
		var stations:Array[Vector4]=[
			Vector4(-2.31,.026,.73,-1.97),Vector4(-2.03,.281,.646,-1.77),
			Vector4(-1.62,.455,.576,-1.42),Vector4(-1.13,.56,.548,-1.04),
			Vector4(-.17,.56,.548,-.16),Vector4(.55,.56,.548,.52),
			Vector4(1.06,.536,.553,1.02),Vector4(1.56,.462,.58,1.43),
			Vector4(1.99,.288,.669,1.76),Vector4(2.32,.027,.775,1.96)]
		var hues:Array[Color]=[DARK,Color("9c542d"),OAK,HONEY,Color("864224"),RAIL,RAIL,OAK]
		for side:float in [-1.,1.]:
			var prev:=PackedVector3Array()
			for q in stations:
				var x:=q.x
				var w:=side*q.y
				var h:=q.z
				var p:=Vector3(x,.24,w*.755)
				var ring:=PackedVector3Array([Vector3(q.w,-.155,0.),
					Vector3(lerpf(q.w,x,.31),-.016,w*.633),
					Vector3(lerpf(q.w,x,.59),h*.223,w*.769),
					Vector3(lerpf(q.w,x,.77),h*.473,w*.881),
					Vector3(lerpf(q.w,x,.93),h*.733,w*.969),
					Vector3(x,h-.066,w),Vector3(x,h,w),
					Vector3(x,h,.88*w),p])
				if prev.size()>0:
					for i in hues.size():
						var out:=Vector3.BACK*side if i<6 else (Vector3.UP if i==6 else Vector3.FORWARD*side)
						panel(prev[i],prev[i+1],ring[i+1],ring[i],out,hues[i])
					var mid:=Vector3(1.,1.,0.)
					panel(prev[8],prev[8]*mid,p*mid,p,Vector3.UP,Color("bb814c"))
				if absf(x)>2.29:
					rod(Vector3(q.w,-.124,0.),Vector3(x,h,0.),.056,OAK)
					rod(Vector3(x,h-.04,0.),Vector3(x+.024*signf(x),h+.096,0.),.048,RAIL)
				elif x<.95 or x>1.65:
					rod(p,Vector3(x,h,w*.88),.034,HONEY,4)
				prev=ring
			for x:float in [-1.13,-.17]:
				rod(Vector3(x,.51,.54*side),Vector3(x,.653,.54*side),.028,DARK)
		for x:float in [-.84,.12]:
			var a:=Vector3(x-.112,.435,-.477)
			var b:=Vector3(x-.112,.435,.477)
			var dx:=Vector3.RIGHT*.224
			var dy:=Vector3.DOWN*.047
			panel(a,b,b+dx,a+dx,Vector3.UP,RAIL)
			panel(a,b,b+dy,a+dy,Vector3.LEFT,HONEY)
			panel(a+dx,b+dx,b+dx+dy,a+dx+dy,Vector3.RIGHT,HONEY)

	func rower(x:float,tint:Color,cap:Color)->void:
		var first:=points.size()
		skin=Color("cd8452")
		hair=Color("493122")
		coat=tint
		form([Vector4(.0,.424,.107,.142),Vector4(.028,.582,.107,.128),
			Vector4(.061,.743,.105,.166),Vector4(.076,.804,.066,.089)],coat)
		form([Vector4(.021,.551,.12,.136),Vector4(.03,.581,.118,.138)],LEATHER)
		head(.117,.798,1)
		form([Vector4(.109,.914,.104,.096),Vector4(.099,.987,.096,.091),
			Vector4(.048,1.042,.048,.056)],cap)
		for s:float in [-1.,1.]:
			var z:=.087*s
			tube([Vector4(.0,.474,z,.068),Vector4(.216,.49,z,.055),
				Vector4(.27,.263,z,.037)],Color("694734"),6)
			rod(Vector3(.263,.272,z),Vector3(.359,.272,z),.033,DARK)
			var elbow:=Vector4(.143,.607,s*.228,.046)
			tube([Vector4(.062,.733,s*.135,.056),elbow,
				Vector4(.257,.728,s*.235,.042)],coat)
			tube([Vector4(.254,.724,s*.235,.039),Vector4(.296,.75,s*.236,.042)],skin)
		for i in range(first,points.size()):
			points[i]=Vector3(x-points[i].x,points[i].y,points[i].z)
