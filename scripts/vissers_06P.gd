extends RefCounted
## Generalised vessels, bow along +X. At scale 1 the hull is .32 long.
## The open boat and the larger schuit illustrate a change in fishing.
## The Amsterdam shield identifies the party, not an individual yacht.
const Cog=preload("res://scripts/kogge_06L.gd")

static func fishing(kind:int)->ArrayMesh:
	return Vessel.new().construct(kind==0,false)

static func yacht()->ArrayMesh:
	return Vessel.new().construct(false,true)

class Vessel:
	extends Cog.Cog
	const GOLD:=Color("f1b74b")
	const GREEN:=Color("19514d")
	const TRIM:=Color("f0ca80")
	const BLUE:=Color("243c54")
	const RED:=Color("bd3d31")
	const PARCHMENT:=Color("fff2ce")
	var small:bool
	var city:bool

	func construct(open:bool,delegate:bool)->ArrayMesh:
		small=open
		city=delegate
		planking()
		if city:cabin()
		if small:rowing()
		else:boards()
		canvas()
		sailor(Vector3(-2.03,.17 if small else .74,.67),-.25,BLUE,RED)
		if not small:
			sailor(Vector3(.23,.74,-.96),.25,GREEN if city else RED,PARCHMENT)
		for i in points.size():points[i]*=.032
		return mesh()

	func planking()->void:
		# The smaller craft is narrow and pointed at both ends. The
		# raised foredeck and stern are separate parts of the larger hulls.
		var sections:Array[Vector4]=[
			Vector4(-5.,.068 if small else (.97 if city else .37),1.41,-4.23),
			Vector4(-4.08,.94 if small else 1.34,1.14,-3.82),
			Vector4(-3.,1.35 if small else 1.56,1.03,-2.93),
			Vector4(-1.54,1.59,1.,-1.54),Vector4(.22,1.71,1.04,.22),
			Vector4(1.8,1.72,1.17,1.77),Vector4(3.18,1.48,1.39,3.02),
			Vector4(4.28,.91,1.63,3.83),Vector4(5.,.048,1.89,4.26)]
		var paints:=[PITCH,Color("583228"),OAK,PLANK if not city else GREEN,
			GOLD if city else RAIL,PITCH,TRIM,OAK,Color("b27a48")]
		for side:float in [-1.,1.]:
			var prev:=PackedVector3Array()
			for q in sections:
				var w:=q.y*side*(.82 if small else 1.)
				var h:=q.z*(.62 if small else 1.)
				var x:=q.x
				var deck:=.17 if small else (.74+maxf(0.,x-1.8)*.21)
				var row:=PackedVector3Array([Vector3(q.w,-.31,0.),Vector3(q.w,-.29,w*.59),
					Vector3(lerpf(q.w,x,.39),-.006,w*.83),Vector3(lerpf(q.w,x,.73),.46*h,w*.972),
					Vector3(x,h*.70,w),Vector3(x,h*.80,w*1.02),Vector3(x,h,w),
					Vector3(x,h,w*.93),Vector3(x,deck,w*(.61 if small else .89)),Vector3(x,deck,0.)])
				if not prev.is_empty():
					for j in paints.size():
						var n:=Vector3.UP if j in [6,8] else Vector3.BACK*side*(-1. if j==7 else 1.)
						panel(prev[j],prev[j+1],row[j+1],row[j],n,paints[j])
				if absf(x)==5.:
					var mid:=Vector3(1.,1.,0.)
					var out:=Vector3.RIGHT*signf(x)
					face(row[0],row[1],row[1]*mid,out,PITCH)
					for j in range(1,6):
						panel(row[j],row[j+1],row[j+1]*mid,row[j]*mid,out,paints[j])
				prev=row
		rod(Vector3(4.39,-.13,0.),Vector3(5.04,1.29 if small else 2.07,0.),.099,PITCH)

	func rowing()->void:
		for x:float in [-2.98,-.47,2.18]:
			timber(Vector3(x,.51,0.),Vector3(.47,.105,2.01),RAIL)
		# Steering oar at the quarter, no rudder or leeboards.
		rod(Vector3(-2.15,.88,.73),Vector3(-5.32,.015,1.97),.058,WOOD_TONE)
		rod(Vector3(-4.71,.2,1.73),Vector3(-5.46,-.04,2.05),.124,PLANK)

	const WOOD_TONE:=Color("c4803e")
	func boards()->void:
		timber(Vector3(-5.03,.52,0.),Vector3(.34,1.39,.143),OAK)
		rod(Vector3(-5.,1.19,0.),Vector3(-2.04,1.31,.46),.072,RAIL)
		for side:float in [-1.,1.]:
			var z:=side*1.747
			var centre:=Vector3(-.45,.51,z)
			var pivot:=Vector3(.37,.91,z)
			var ring:=PackedVector3Array([pivot,Vector3(-.94,.91,z),Vector3(-1.52,.65,z),
				Vector3(-1.58,.28,z),Vector3(-1.22,.07,z),Vector3(-.68,.08,z),Vector3(.36,.67,z)])
			for k in ring.size():
				var a:=ring[k]
				var b:=ring[(k+1)%ring.size()]
				face(centre,a,b,side*Vector3.BACK,WOOD_TONE)
				rod(a,b,.038,PITCH,4)
			rod(pivot,pivot+side*Vector3.BACK*.068,.096,TRIM)
		if not city:
			timber(Vector3(2.56,.955,0.),Vector3(1.27,.39,1.72),OAK)
			timber(Vector3(2.56,1.16,0.),Vector3(1.30,.08,1.73),RAIL)
			timber(Vector3(-.92,.88,0.),Vector3(1.54,.29,1.46),PITCH)
			for i in 6:timber(Vector3(-1.56+.25*i,1.04,0.),Vector3(.205,.045,1.38),PLANK)

	func cabin()->void:
		timber(Vector3(-3.69,1.31,0.),Vector3(2.63,1.08,2.14),GREEN)
		timber(Vector3(-3.68,1.88,0.),Vector3(2.84,.12,2.35),GOLD)
		timber(Vector3(-3.68,1.976,0.),Vector3(2.70,.094,2.24),BLUE)
		for side:float in [-1.,1.]:
			for i in 4:
				var at:=Vector3(-4.61+.605*i,1.554,1.091*side)
				timber(at,Vector3(.51,.463,.057),TRIM)
				timber(at+Vector3.BACK*.038*side,Vector3(.36,.337,.026),BLUE)
			rod(Vector3(-4.88,1.91,1.02*side),Vector3(-4.88,2.16,1.02*side),.123,GOLD)
		# Red escutcheon with a black pale and three silver saltires.
		timber(Vector3(-5.03,1.34,0.),Vector3(.08,1.07,.96),GOLD)
		timber(Vector3(-5.08,1.35,0.),Vector3(.044,.965,.80),RED)
		timber(Vector3(-5.111,1.35,0.),Vector3(.03,.965,.317),Color("171921"))
		for y:float in [1.05,1.35,1.65]:
			for side:float in [-1.,1.]:
				rod(Vector3(-5.135,y-.097,-.095*side),Vector3(-5.135,y+.097,.095*side),.036,PARCHMENT,4)
		rod(Vector3(-4.81,1.94,0.),Vector3(-5.36,4.14,0.),.05,RAIL)
		var at:=Vector3(-5.36,4.12,0.)
		for i in 3:
			var a:=at+Vector3(.061,-.243,0.)*i
			var b:=a+Vector3(-.72,-.16,.22)
			var c:=a+Vector3(-1.49,-.10,.13)
			var down:=Vector3(.061,-.243,0.)
			var colour:Color=[RED,PARCHMENT,BLUE][i]
			panel(a,b,b+down,a+down,Vector3.BACK,colour)
			panel(b,c,c+down,b+down,Vector3.BACK,colour)

	# A bowed surface interpolated between foot and head. Taper a
	# triangular staysail to a single shared vertex at the masthead.
	func sail(a:Vector3,b:Vector3,c:Vector3,d:Vector3,tint:Color)->void:
		var prev:=PackedVector3Array()
		for j in 7:
			var v:=j/6.
			var row:=PackedVector3Array()
			for k in 8:
				var u:=k/7.
				var pos:=a.lerp(b,u).lerp(d.lerp(c,u),v)
				pos.z+=.108*lerpf(a.distance_to(b),d.distance_to(c),v)*sin(PI*u)*(.51+.49*sin(PI*v))
				if c==d and j==6:pos=c
				row.append(pos)
				if j==0 or k==0:continue
				var shade:=tint.darkened(.032*(k%2)+.093*(1.-v))
				face(prev[k-1],prev[k],pos,Vector3.BACK,shade)
				if c!=d or j!=6:face(prev[k-1],pos,row[k-1],Vector3.BACK,shade)
			prev=row

	func canvas()->void:
		var base:=Vector3(1.31,.2 if small else .74,0.)
		var top:=Vector3(1.03,6.48 if small else 9.65,0.)
		var tack:=base.lerp(top,.191)
		var throat:=base.lerp(top,.778)
		var clew:=Vector3(-2.34,1.65,1.10) if small else Vector3(-4.58,2.36,1.55)
		var peak:=Vector3(-1.32,6.02,.77) if small else Vector3(-2.18,9.25,.97)
		var tint:=PARCHMENT if city else Color("d4884d")
		if small:tint=Color("ddbc88")
		rod(base,top,.089,PLANK,6)
		sail(tack,clew,peak,throat,tint)
		rod(peak,throat,.053,RAIL)
		rod(tack,clew,.054,OAK)
		rod(top,peak,.017,LINE,4)
		if small:return
		var jib:=Vector3(5.91,2.20,0.)
		var headstay:=top-Vector3.UP*.62
		rod(Vector3(3.48,1.35,0.),jib,.072,RAIL)
		rod(jib,top,.021,LINE,4)
		sail(Vector3(1.77,2.24,.56),jib,headstay,headstay,tint.lightened(.075))
		for side:float in [-1.,1.]:
			rod(throat,Vector3(.16,1.016,1.57*side),.018,LINE,4)
