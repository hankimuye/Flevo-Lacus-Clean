extends RefCounted
## Illustrative late ninth-century sailing ship. Proportions informed by
## Gokstad, not a reconstruction of a particular crew, sail or find at Urk.
## Bow +X, starboard +Z. One standing adult is about one model unit.
const Ships=preload("res://scripts/kogge_06L.gd")

static func build()->ArrayMesh:
	var ship:=Longship.new()
	ship.hull()
	ship.rig()
	ship.crew()
	return ship.mesh()

class Longship:
	extends Ships.Cog
	const PEAK:=Vector3(-.14,7.56,0.)
	const SPAR:=Vector3(.06,6.99,0.)
	const HALF:=Vector3(-2.31,.08,2.38)
	const MADDER:=Color("b03223")
	const IRON:=Color("45424a")

	# Rail x, half-beam, sheer, lower stem x. Mirror the narrow ends.
	const STATIONS:=[Vector4(0.,1.43,.88,0.),Vector4(1.6,1.36,.91,1.56),
		Vector4(3.1,1.14,1.,2.97),Vector4(4.4,.78,1.16,4.16),
		Vector4(5.4,.39,1.42,4.94),Vector4(6.09,.12,1.8,5.34),
		Vector4(6.5,0.,2.39,5.54)]

	func _plank(s:Vector4,end:float,side:float,h:float)->Vector3:
		return Vector3(end*lerpf(s.w,s.x,h),lerpf(-.45,s.z,h),side*s.y*sqrt(h))

	func hull()->void:
		for end:float in [-1.,1.]:
			for i in range(1,STATIONS.size()):
				var a:Vector4=STATIONS[i-1]
				var b:Vector4=STATIONS[i]
				for side:float in [-1.,1.]:
					# Overlap the lower plank with a narrow shadow under each lip.
					var out:=Vector3(end*.2,0.,side)
					for j in 8:
						var h:=j*.125
						var low:=_plank(a,end,side,h)
						var far:=_plank(b,end,side,h)
						var lip:=Vector3(0.,.019,side*.031)
						panel(low,far,far+lip,low+lip,out,PITCH)
						panel(low+lip,far+lip,_plank(b,end,side,h+.125),_plank(a,end,side,h+.125),
							out,OAK.lerp(PLANK,.12*j))
					rod(_plank(a,end,side,1.),_plank(b,end,side,1.),.066,RAIL)
				var left:=_plank(a,end,-1.,.64)
				var right:=_plank(b,end,-1.,.64)
				var mirror:=Vector3(1.,1.,-1.)
				panel(left,right,right*mirror,left*mirror,Vector3.UP,OAK)
				rod(left,left*mirror,.067,PLANK)
			tube([Vector4(end*5.54,-.45,0.,.095),Vector4(end*6.5,2.39,0.,.11),
				Vector4(end*6.62,2.93,0.,.099),Vector4(end*6.6,3.33,0.,.071)],PITCH)
			rod(Vector3(end*6.62,2.93,0.),Vector3(end*6.6,3.23,0.),.108,RAIL)
		# A single steering oar over the starboard quarter.
		rod(Vector3(-4.18,1.58,.46),Vector3(-5.38,-.6,1.41),.064,PITCH)
		panel(Vector3(-4.85,.56,1.),Vector3(-4.66,.56,1.),Vector3(-5.18,-.5,1.44),
			Vector3(-5.54,-.5,1.44),Vector3.BACK,PLANK)
		for side:float in [-1.,1.]:
			for i in 12:
				var x:=(i-5.5)*.696
				var at:=Vector3(x,.9+.012*x*x,side*(1.51-.032*x*x))
				var normal:=Vector3(.064*x,0.,side).normalized()
				var paint:=Color("e1a238") if i%2==0 else Color("27343a")
				rod(at,at+normal*.065,.343,PITCH,12)
				rod(at+normal*.064,at+normal*.08,.303,paint,12)
				rod(at+normal*.08,at+normal*.16,.091,IRON,8)

	func cloth(u:float,v:float)->Vector3:
		var depth:=sin(PI*v)*(.4+.9*(1.-u*u))+.46*v*(1.-u*u)
		return SPAR+HALF*u*(1.-.052*sin(PI*v))+Vector3(depth,-v*(4.68+.46*u*u),depth*.83)

	func rig()->void:
		timber(Vector3(-.14,.48,0.),Vector3(1.62,.21,.56),PLANK)
		rod(Vector3(-.14,.48,0.),PEAK,.107,OAK,8)
		rod(SPAR-HALF*1.107,SPAR+HALF*1.107,.081,PLANK,7)
		for side:float in [-1.,1.]:
			rod(PEAK,SPAR+HALF*side,.026,LINE)
			rod(PEAK,Vector3(5.97*side,1.76,0.),.026,LINE)
			rod(SPAR,Vector3(-1.32,.93,1.32*side),.023,LINE)
			rod(cloth(side,1.),Vector3(-4.54,1.22,.71*side),.027,LINE)
		# Nine bands of cloth, with the leeches and foot edged in rope.
		for i in 18:
			var u:=i/9.-1.
			var next:=(i+1)/9.-1.
			var dye:=MADDER if i%4<2 else CLOTH
			for j in 10:
				var a:=j*.1
				var b:=(j+1)*.1
				panel(cloth(u,a),cloth(next,a),cloth(next,b),cloth(u,b),Vector3(1.,.1,1.),
					dye.darkened(.09*a+.06*absf(u)))
				if i in [0,17]:
					var edge:=-1. if i==0 else 1.
					rod(cloth(edge,a),cloth(edge,b),.028,HEM,4)
			rod(cloth(u,1.),cloth(next,1.),.031,HEM,4)

	func crew()->void:
		sailor(Vector3(-4.17,.54,.24),.32,Color("346a75"),MADDER)
		sailor(Vector3(-2.24,.44,-.64),-.28,MADDER,OAK)
		sailor(Vector3(-1.73,.42,.67),.39,Color("c68a36"),PITCH)
		sailor(Vector3(1.53,.42,-.61),.22,Color("568284"),PITCH)
		sailor(Vector3(2.93,.48,.6),-.46,Color("43545a"),MADDER)
		sailor(Vector3(4.48,.61,0.),.18,MADDER,Color("674023"))
