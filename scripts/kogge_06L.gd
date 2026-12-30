extends RefCounted
## Late medieval merchant cog. Illustrative proportions informed by the
## Bremen find and the Kamper Kogge reconstruction. No specific vessel,
## town colours or ownership implied. Bow +X, water Y=0, person = 1 unit.
const People=preload("res://scripts/mensen_06G.gd")

static func build()->ArrayMesh:
	var ship:=Cog.new()
	ship.hull()
	ship.castle()
	ship.rig()
	ship.crew()
	return ship.mesh()

class Cog:
	extends People.Figure
	const PITCH:=Color("44251b")
	const OAK:=Color("7e4125")
	const PLANK:=Color("ab6330")
	const RAIL:=Color("d29548")
	const LINE:=Color("674226")
	const HEM:=Color("be9159")
	const CLOTH:=Color("f2dfb8")
	const MAST:=Vector3(.83,11.1,0.)
	const YARD:=Vector3(1.05,10.17,0.)
	const ARM:=Vector3(-1.66,.08,3.13)

	func rod(a:Vector3,b:Vector3,r:float,tint:Color,sides:int=5)->void:
		tube([Vector4(a.x,a.y,a.z,r),Vector4(b.x,b.y,b.z,r)],tint,sides)

	func panel(a:Vector3,b:Vector3,c:Vector3,d:Vector3,n:Vector3,tint:Color)->void:
		face(a,b,c,n,tint)
		face(a,c,d,n,tint)

	# Timber with its broad face parallel to the deck.
	func timber(at:Vector3,span:Vector3,tint:Color)->void:
		var x:=Vector3.RIGHT*span.x*.5
		var z:=Vector3.BACK*span.z*.5
		var y:=Vector3.UP*span.y*.5
		for s:float in [-1.,1.]:
			var p:=at+s*y
			panel(p-x-z,p-x+z,p+x+z,p+x-z,s*y,tint)
			p=at+s*z
			panel(p-x-y,p-x+y,p+x+y,p+x-y,s*z,tint)
			p=at+s*x
			panel(p-y-z,p-y+z,p+y+z,p+y-z,s*x,tint.darkened(.16))

	func hull()->void:
		# Stations store rail x, half-beam, sheer and keel x. Stem and
		# sternpost rake above a shorter waterline. Each strake overhangs
		# its neighbour, with a narrow dark return along its lower edge.
		var stations:Array[Vector4]=[
			Vector4(-5.80,.06,2.34,-4.46),Vector4(-5.17,.81,2.07,-3.96),
			Vector4(-4.29,1.49,1.82,-3.34),Vector4(-3.1,1.94,1.61,-2.53),
			Vector4(-1.5,2.09,1.49,-1.33),Vector4(.2,2.15,1.48,.18),
			Vector4(1.83,2.12,1.52,1.45),Vector4(3.30,1.94,1.65,2.55),
			Vector4(4.52,1.48,1.86,3.36),Vector4(5.51,.81,2.16,3.99),
			Vector4(6.18,.06,2.43,4.47)]
		var shades:Array[Color]=[OAK,Color("874826"),Color("9a572f"),PLANK,
			Color("a35c31"),Color("b86e3d"),Color("733a24"),Color("ad612e")]
		for side:float in [-1.,1.]:
			var normal:=Vector3.BACK*side
			var prev:=PackedVector3Array()
			for q in stations:
				var ring:=PackedVector3Array()
				var x:=q.x
				var w:=q.y*side
				var h:=q.z
				for k in 8:
					var u:=k*.125
					var out:=w*(.67+.33*sin(PI*.5*u))
					var y:=lerpf(-.47,h-.12,u)
					var p:=Vector3(lerpf(q.w,x,u),y,out)
					ring.push_back(p)
					ring.push_back(p+normal*.043)
				var deck:=maxf(1.,h-.66)
				ring.append_array([Vector3(x,h-.12,w),Vector3(x,h,w),Vector3(x,h,.912*w),
					Vector3(x,deck,.89*w),Vector3(x,deck,0.)])
				if not prev.is_empty():
					for k in 8:
						var i:=2*k
						panel(prev[i],prev[i+1],ring[i+1],ring[i],Vector3.DOWN,PITCH)
						panel(prev[i+1],prev[i+2],ring[i+2],ring[i+1],normal,shades[k])
					panel(prev[16],prev[17],ring[17],ring[16],normal,RAIL)
					panel(prev[17],prev[18],ring[18],ring[17],Vector3.UP,RAIL)
					panel(prev[18],prev[19],ring[19],ring[18],-normal,OAK)
					for j in 5:
						var a:=j*.2
						var b:=a+.2
						var plank:=Color(["97562e","ad703d","b27641","b87a41","b37640"][j])
						panel(prev[19].lerp(prev[20],a),prev[19].lerp(prev[20],b),
							ring[19].lerp(ring[20],b),ring[19].lerp(ring[20],a),Vector3.UP,plank)
				rod(Vector3(x,deck,.89*w),Vector3(x,h,.89*w),.060,PLANK,4)
				if absf(x)>5.7:
					var lower:=Vector3(q.w,-.5,0.)
					var upper:=Vector3(x,h,0.)
					rod(lower,upper,.172,OAK,8)
					rod(upper-Vector3.UP*.08,upper+Vector3.UP*.34,.152,RAIL,8)
				prev=ring
		# Ends of through-beams project beyond the clinker sides.
		for i in [3,4,6,7]:
			var q:=stations[i]
			timber(Vector3((q.x+q.w)*.5,.83,0.),Vector3(.18,.16,2.*q.y+.22),PITCH)
		# Sternpost rudder with three fittings.
		rod(Vector3(-4.74,-.38,0.),Vector3(-6.07,2.48,0.),.101,PITCH)
		for side:float in [-1.,1.]:
			var z:=.068*side
			panel(Vector3(-4.73,-.36,z),Vector3(-5.57,-.36,z),Vector3(-6.17,1.83,z),
				Vector3(-5.77,1.83,z),Vector3.BACK*side,PLANK)
			for h:float in [.34,.91,1.52]:
				var a:=Vector3(-4.41-.47*(h+.47),h,z)
				rod(a,a+Vector3.LEFT*.54,.044,PITCH,4)
		# Central cargo hatch and coaming.
		timber(Vector3(-1.29,1.08,0.),Vector3(2.36,.18,1.84),OAK)
		for i in 8:
			timber(Vector3(-2.29+.285*i,1.19,0.),Vector3(.275,.06,1.69),RAIL)
		for x:float in [-2.11,-.47]:
			timber(Vector3(x,1.24,0.),Vector3(.10,.06,1.70),PLANK)

	# Raised working platform over the stern, on braced uprights.
	func castle()->void:
		timber(Vector3(-4.86,2.93,0.),Vector3(3.26,.19,3.12),PLANK)
		for s:float in [-1.,1.]:
			for x:float in [-5.08,-3.58]:
				rod(Vector3(x,1.32,s*(.77 if x< -4. else 1.43)),
					Vector3(x,2.93,s*1.41),.111,OAK,4)
			rod(Vector3(-5.1,1.99,s*.80),Vector3(-6.31,2.91,s*1.41),.097,PLANK,4)
			rod(Vector3(-3.56,1.68,s*1.51),Vector3(-4.63,2.91,s*1.41),.091,OAK,4)
			var edge:=Vector3(-4.86,3.27,s*1.50)
			timber(edge,Vector3(3.26,.53,.11),PLANK)
			timber(edge+Vector3.UP*.286,Vector3(3.32,.094,.167),RAIL)
			for i in 5:
				timber(edge+Vector3(-1.55+.775*i,.02,s*.063),Vector3(.101,.72,.113),OAK)
		for x:float in [-6.415,-3.30]:
			timber(Vector3(x,3.26,0.),Vector3(.115,.52,2.90),PLANK)
			timber(Vector3(x,3.556,0.),Vector3(.16,.10,2.90),RAIL)
		# A ladder rises from the cargo deck.
		for s:float in [-1.,1.]:
			rod(Vector3(-2.72,1.,s*.26),Vector3(-3.29,3.23,s*.26),.046,OAK)
		for i in 6:
			timber(Vector3(-2.79-.079*i,1.22+.314*i,0.),Vector3(.10,.07,.54),RAIL)

	# A single square sail braced across the deck. The foot and leeches
	# curve in the wind, with a lighter, raised belly in the centre.
	func cloth(u:float,v:float)->Vector3:
		var full:=1.-u*u
		var billow:=sin(PI*pow(v,1.35))*(.38+1.10*full)+v*(1.09*full-.56)
		return YARD+ARM*u*(1.-.046*sin(PI*v))+Vector3(billow,-v*(6.07+.64*u*u),.53*billow)

	func rig()->void:
		timber(Vector3(MAST.x,1.06,0.),Vector3(.70,.13,1.04),OAK)
		rod(Vector3(MAST.x,1.12,0.),Vector3(MAST.x,1.24,0.),.268,PLANK,8)
		tube([Vector4(MAST.x,1.,0.,.184),Vector4(MAST.x,8.4,0.,.121),
			Vector4(MAST.x,MAST.y,0.,.067)],OAK,8)
		rod(MAST-Vector3.UP*.18,MAST+Vector3.UP*.044,.108,RAIL,8)
		rod(YARD-ARM*1.104,YARD+ARM*1.104,.078,PLANK,7)
		for side:float in [-1.,1.]:
			rod(MAST,YARD+ARM*side,.022,LINE)
			for x:float in [-1.52,-.69,.05]:
				rod(MAST-Vector3.UP*.49,Vector3(x,1.46,2.09*side),.023,LINE)
			rod(cloth(side,1.),Vector3(-2.97,1.58,1.91*side),.025,LINE)
		rod(MAST-Vector3.UP*.02,Vector3(6.17,2.47,0.),.028,LINE)
		for i in 14:
			var u:=i/7.-1.
			var right:=u+1./7.
			for j in 8:
				var a:=j*.125
				var b:=a+.125
				var shaded:=.024 if i%2==0 else .0
				var tint:=CLOTH.darkened(shaded+.055*a+.084*pow(absf(u),3.))
				panel(cloth(u,a),cloth(right,a),cloth(right,b),cloth(u,b),Vector3.RIGHT,tint)
				if i==0 or i==13:
					var edge:=-1. if i==0 else 1.
					rod(cloth(edge,a),cloth(edge,b),.030,HEM,4)
			rod(cloth(u,1.),cloth(right,1.),.034,HEM,4)
			rod(cloth(u,.75),cloth(right,.75),.017,Color("d8b585"),4)

	func sailor(at:Vector3,turn:float,tint:Color,cap:Color)->void:
		var first:=points.size()
		coat=tint
		skin=Color("d28a57")
		hair=Color("452722")
		form([Vector4(0.,.35,.147,.166),Vector4(.0,.531,.113,.128),
			Vector4(.012,.738,.12,.159),Vector4(.018,.819,.074,.087)],coat)
		form([Vector4(0.,.50,.125,.149),Vector4(.0,.54,.123,.143)],LEATHER)
		head(.052,.815,1)
		form([Vector4(.052,.931,.105,.10),Vector4(.052,1.01,.098,.094),
			Vector4(.015,1.067,.045,.054)],cap)
		for s:float in [-1.,1.]:
			var z:=.086*s
			tube([Vector4(.059*s,.0,z,.049),Vector4(.046,.23,z,.061),
				Vector4(.0,.39,z,.074)],LEATHER)
			tube([Vector4(.016,.74,.135*s,.061),Vector4(.062,.576,.19*s,.052),
				Vector4(.206,.643,.106*s,.04)],coat)
			rod(Vector3(.18,.63,.122*s),Vector3(.245,.663,.084*s),.04,skin)
		for i in range(first,points.size()):points[i]=at+points[i].rotated(Vector3.UP,turn)

	func crew()->void:
		sailor(Vector3(-4.12,3.025,.76),-.21,Color("8f3524"),Color("c94323"))
		sailor(Vector3(-.98,1.,1.49),.49,Color("3d616b"),Color("bb4b25"))
		sailor(Vector3(3.26,1.,-.82),2.30,Color("ab4729"),Color("b98c52"))
