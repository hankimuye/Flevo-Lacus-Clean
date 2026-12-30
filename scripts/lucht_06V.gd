extends RefCounted
## Avro Lancaster in flight, a generic RAF silhouette in drawing metres.
## The four engines, outline and dimensions follow the RAF type description.
## https://www.raf.mod.uk/aircraft/lancaster/
## Local evidence for night passages and for a Lancaster above Urk:
## https://oorlogsverhalen.com/oorlogsverhalen/geert-loosman/
## https://www.flevolanderfgoed.nl/home/herinneringsmonumenten/noordoostpolder-4/urk-2/monument-lancaster-ed333.html
## No serial number, squadron code, flight height or precise track implied.
## Nose +X, right wing +Z, up +Y. Origin near the centre of the wing.
const Base=preload("res://scripts/bakens_06O.gd")
const SPAN:=31.09
const LENGTH:=21.11

static func build()->ArrayMesh:
	var plane:=Lancaster.new()
	plane.fuselage()
	for side:float in [-1.,1.]:
		plane.wing(side)
		plane.engine(side*3.55,0.,6.35,true)
		plane.engine(side*7.43,.18,5.76,false)
		plane.tail(side)
	return plane.mesh()

class Lancaster:
	extends Base.Mason
	const NIGHT:=Color("202533")
	const GREEN:=Color("474f38")
	const EARTH:=Color("836749")
	const GLASS:=Color("7595a3")
	const FRAME:=Color("30383c")
	const RED:=Color("b24336")
	const BLUE:=Color("233b63")
	const GOLD:=Color("e5b449")

	# Elliptical bulkheads, tail to nose. Each entry gives longitudinal
	# location, lower and upper surfaces and half the breadth.
	func shell(z:float,profile:Array[Vector4],paint:Array[Color],belly:Color=NIGHT)->void:
		var prev:=PackedVector3Array()
		for j in profile.size():
			var q:=profile[j]
			var mid:=Vector3(q.x,(q.y+q.z)*.5,z)
			var ring:=PackedVector3Array()
			for i in 10:
				var a:=TAU*i/10.
				ring.append(mid+U*(q.z-q.y)*.5*cos(a)+S*q.w*sin(a))
			for i in 10:
				var k:=(i+1)%10
				if j==0 or j==profile.size()-1:
					face(mid,ring[i],ring[k],-E if j==0 else E,belly)
				if j==0:continue
				var outward:=ring[i].lerp(ring[k],.5)-mid
				var tint:Color=paint[(j-1)%paint.size()] if outward.y>0. else belly
				quad(prev[i],ring[i],ring[k],prev[k],outward,tint)
			prev=ring

	func fuselage()->void:
		shell(0.,[Vector4(-9.74,-.38,.91,.52),Vector4(-8.,-.56,1.,.61),
			Vector4(-5.6,-.85,1.10,.73),Vector4(-2.8,-1.19,1.25,.87),
			Vector4(.2,-1.38,1.31,.96),Vector4(4.6,-1.38,1.26,.96),
			Vector4(7.3,-1.16,1.11,.93),Vector4(8.7,-1.,.77,.83),
			Vector4(9.66,-.85,.64,.62)], [GREEN,EARTH,GREEN,GREEN,EARTH,GREEN,EARTH,GREEN])
		# Glazed rear turret, dorsal cupola, long cockpit and bomb-aimer's blister.
		shell(0.,[Vector4(-LENGTH*.5,-.03,.56,.23),Vector4(-10.27,-.27,.79,.47),
			Vector4(-9.69,-.32,.85,.53)],[GLASS,FRAME],FRAME)
		shell(0.,[Vector4(-4.98,.81,1.32,.43),Vector4(-4.51,.72,1.74,.59),
			Vector4(-4.03,.78,1.29,.41)],[GLASS,FRAME],FRAME)
		shell(0.,[Vector4(3.22,1.,1.38,.62),Vector4(4.8,.96,1.74,.77),
			Vector4(6.76,.88,1.91,.76),Vector4(7.4,.74,1.78,.65),
			Vector4(7.97,.71,1.07,.61)],[GREEN,GLASS,GLASS,GLASS],FRAME)
		for i in 5:
			var x:=4.84+i*.62
			var height:=minf(1.92,1.76+.084*(x-4.8))-.18*maxf(x-6.78,0.)
			for signum:float in [-1.,1.]:
				var shoulder:=Vector3(x,height-.21,.6*signum)
				pole(Vector3(x,height,0.),shoulder,.045,FRAME)
				pole(shoulder,Vector3(x,1.,.76*signum),.044,FRAME)
		shell(0.,[Vector4(9.52,-.89,.59,.67),Vector4(10.06,-.78,.52,.59),
			Vector4(LENGTH*.5,-.43,.09,.21)],[FRAME,GLASS],GLASS.darkened(.32))
		shell(0.,[Vector4(8.98,.32,.96,.48),Vector4(9.52,.25,1.11,.57),
			Vector4(9.96,.18,.79,.4)],[FRAME,GLASS],FRAME)
		for side:float in [-1.,1.]:
			var c:=Vector3(-2.87,-.015,.89*side)
			badge(c,E,U,side*S,.67,true)
			for j in 6:
				panel(Vector3(.25+.65*j,-.11,.965*side),side*S,.12,.21,GLASS.darkened(.32))

	# Concentric rings share vertices and stay readable from a distance.
	func badge(c:Vector3,u:Vector3,v:Vector3,n:Vector3,r:float,body:bool)->void:
		var rings:=[.31,.47,.88,1.] if body else [.4,1.]
		var inks:=[RED,Color("ece3c8"),BLUE,GOLD] if body else [RED,BLUE]
		for i in 16:
			var a:=TAU*i/16.
			var b:=TAU*(i+1)/16.
			var p:=r*(u*cos(a)+v*sin(a))
			var q:=r*(u*cos(b)+v*sin(b))
			face(c,c+p*rings[0],c+q*rings[0],n,inks[0])
			for j in range(1,rings.size()):
				quad(c+p*rings[j-1],c+q*rings[j-1],c+q*rings[j],c+p*rings[j],n,inks[j])

	# The centre section has little dihedral. The outer wings rise to
	# rounded tips. Make the leading edge thicker than the trailing edge.
	func wing(side:float)->void:
		# Span station, leading and trailing x, upper surface height.
		var ribs:Array[Vector4]=[Vector4(.38,4.18,-2.01,.70),Vector4(3.55,4.1,-1.89,.69),
			Vector4(5.3,3.99,-1.73,.66),Vector4(7.43,3.54,-1.51,.77),
			Vector4(9.64,3.13,-1.26,.91),Vector4(12.56,2.57,-.92,1.09),
			Vector4(14.53,2.14,-.58,1.21),Vector4(15.19,1.86,-.26,1.25),
			Vector4(SPAN*.5,1.35,.35,1.24)]
		var prev:=PackedVector3Array()
		for j in ribs.size():
			var q:=ribs[j]
			var nose:=Vector3(q.y,q.w,q.x*side)
			var rear:=Vector3(q.z,q.w,q.x*side)
			var depth:=.15*(q.y-q.z)
			var rib:=PackedVector3Array([nose-U*depth*.35,nose.lerp(rear,.17),
				nose.lerp(rear,.78),rear-U*depth*.28,rear-U*depth*.39,
				nose.lerp(rear,.4)-U*depth,nose-U*depth*.65])
			if j>0:
				var camo:Color=[GREEN,EARTH,EARTH,GREEN,EARTH,GREEN,GREEN,EARTH][j-1]
				for i in rib.size():
					var k:=(i+1)%rib.size()
					var n:Vector3=[U,U,U,-E,-U,-U,E][i]
					var tint:=camo if i<3 else NIGHT
					if i==2:tint=tint.darkened(.16)
					quad(prev[i],rib[i],rib[k],prev[k],n,tint)
			if j==ribs.size()-1:
				for i in range(1,rib.size()-1):face(rib[0],rib[i],rib[i+1],side*S,FRAME)
			prev=rib
		badge(Vector3(.99,1.065,11.46*side),E,Vector3(0.,.0616,side),U,1.13,false)

	func engine(z:float,y:float,front:float,inner:bool)->void:
		var skin:=GREEN if inner else EARTH
		shell(z,[Vector4(-1.26 if inner else .85,y-.25,y+.35,.29),
			Vector4(2.08,y-1.03,y+.62,.73),Vector4(front-1.47,y-.83,y+.64,.66),
			Vector4(front-.29,y-.66,y+.48,.53),Vector4(front-.09,y-.47,y+.32,.43)],
			[skin,skin,skin.darkened(.16),FRAME])
		var hub:=Vector3(front,y-.02,z)
		# Three propeller blades with narrow yellow ends. No landing gear in flight.
		for i in 3:
			var a:=TAU*i/3.+z*.36
			var blade:=U*cos(a)+S*sin(a)
			var chord:=blade.cross(E)
			var edge:=hub+blade*1.79
			quad(hub-chord*.09,hub+chord*.10,edge+chord*.06,edge-chord*.12,E,NIGHT)
			quad(edge-chord*.12,edge+chord*.06,edge+blade*.13+chord*.025,edge+blade*.13-chord*.085,E,GOLD)
		tube([Vector4(front-.18,y-.02,z,.32),Vector4(front+.22,y-.02,z,.23),
			Vector4(front+.38,y-.02,z,.08)],FRAME,8)
		for s:float in [-1.,1.]:
			block(hub-E*1.09+S*s*.635,.55,.04,.075,.197,NIGHT)

	func tail(side:float)->void:
		var a:=Vector3(-7.05,.55,side*.34)
		var b:=Vector3(-7.54,.55,side*4.99)
		var c:=Vector3(-9.62,.55,side*4.99)
		var d:=Vector3(-9.93,.55,side*.34)
		var drop:=U*.22
		quad(a,b,c,d,U,GREEN)
		quad(a-drop,b-drop,c-drop,d-drop,-U,NIGHT)
		quad(a,b,b-drop,a-drop,E,EARTH)
		quad(c,d,d-drop,c-drop,-E,NIGHT)
		quad(b,c,c-drop,b-drop,S*side,NIGHT)
		# The twin oval fins are essential to the Lancaster's outline.
		var centre:=Vector3(-8.76,.83,side*4.57)
		var dz:=S*.10
		for i in 16:
			var r:=TAU*i/16.
			var t:=TAU*(i+1)/16.
			var p:=centre+E*(1.31*cos(r)-.23*sin(r))+U*1.99*sin(r)
			var q:=centre+E*(1.31*cos(t)-.23*sin(t))+U*1.99*sin(t)
			for v in [-dz,dz]:
				face(centre+v,p+v,q+v,v,GREEN if i<8 else NIGHT)
			quad(p+dz,q+dz,q-dz,p-dz,p-centre,FRAME)
		for j in 3:
			var mark:=centre+S*.113*side+E*(1.-j)*.25
			panel(mark,S*side,.126,.86,[RED,Color("e5ddc9"),BLUE][j])
