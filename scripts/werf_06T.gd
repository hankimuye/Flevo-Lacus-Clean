extends RefCounted
## Shipyards in drawing metres. Origin on the front edge of the land,
## slip running south (+Z). The general sites follow the two basins.
## Layout, hull under construction, stack and workers are illustrative.
## https://www.flevolanderfgoed.nl/home/erfgoed/noordoostpolder-2/urk-3/scheepswerf-metz.html
## https://www.flevolanderfgoed.nl/home/erfgoed/noordoostpolder-2/urk-3/botterschuur.html
## https://www.scheepswerfwesthaven.nl/historie
const Boats=preload("res://scripts/botters_06R.gd")
const Tools=preload("res://scripts/vissers_06P.gd")
const EAST:=Vector2(367.5,144.)
const EAST_ANGLE:=.203
const WEST:=Vector2(2.,160.)
const LEVEL:=5.25
const ROOS:=Vector2(176.,180.)
# Three beds opposite the old mouth, not the eastern Koopman/Metz yard.
# https://www.flevolanderfgoed.nl/home/kunst/noordoostpolder/urk/de-ellege.html
# Photo 014 informs the two flanking sheds, slipways and vessels.
static func roos()->ArrayMesh:
	var s:=Yard.new()
	s.roos_yard()
	return s.mesh()

static func build(west:=false,with_wall:=false)->ArrayMesh:
	var s:=Yard.new()
	s.workshop(west)
	s.slip(west)
	if west and with_wall:s.retaining_wall()
	return s.mesh()

static func wall()->ArrayMesh:
	var s:=Yard.new()
	s.retaining_wall()
	return s.mesh()

## 13 m hull, waterline y=0, bow +X. A sailing botter with a helper
## engine in the aft bun, still steered by the original tiller.
## https://www.urkeruitgaven.nl/canon/hout-wordt-staal-zeil-een-diesel/
## https://www.urkeruitgaven.nl/canon/grote-schepen-vangen-meer/
static func motor()->ArrayMesh:
	var b:=Launch.new()
	b.berthed=true # Bundled sail and raised leeboards while under power.
	b.offshore=false
	b.shell()
	b.fit_out()
	b.sails()
	b.engine()
	for i in b.points.size():b.points[i]*=1.3
	return b.mesh()

class Launch:
	extends Boats.Botter
	const IRON:=Color("34383d")
	func engine()->void:
		# The aft hatch marks the dry compartment. Its colours and the
		# visible run of the exhaust are drawing conventions.
		timber(Vector3(-1.56,.887,0.),Vector3(1.16,.38,1.42),GREEN)
		timber(Vector3(-1.56,1.109,0.),Vector3(1.23,.074,1.46),TRIM)
		for i in 5:
			timber(Vector3(-1.91+i*.157,1.156,.16),Vector3(.068,.04,.71),IRON)
		var p:=Vector3(-1.94,1.14,-.53)
		rod(p,p+Vector3.UP*1.69,.082,IRON,8)
		rod(p,p+Vector3.UP*.52,.143,IRON,8)
		rod(p+Vector3.UP*1.52,p+Vector3.UP*1.69,.127,RED,8)
		rod(p+Vector3.UP*1.68,p+Vector3.UP*1.75,.105,IRON,8)
		sailor(Vector3(-3.11,.29,-.49),.03,BLUE,RED)
		sailor(Vector3(.43,.29,.87),2.67,Color("9a5133"),BLUE)

class Yard:
	extends Tools.Vessel
	const U:=Vector3.UP
	const E:=Vector3.RIGHT
	const S:=Vector3.BACK
	const IRON:=Color("3b4344")
	const STONE:=Color("897461")
	const BOARD:=Color("664535")
	const LIGHT:=Color("ecdcaf")
	const GLASS:=Color("3c5a62")

	func roos_yard()->void:
		# A low central apron fits between the quay and the first row of
		# roofs. The outer beds carry botters, the middle one lies open.
		timber(Vector3(0.,-2.58,-9.),Vector3(40.,5.2,18.4),Color("897463"))
		for side:float in [-1.,1.]:
			var c:=Vector3(15.6*side,0.,-7.9)
			var tile:=Color("994a31") if side<0. else Color("777575")
			var wood:=Color("634332") if side<0. else Color("524c42")
			timber(c+U*2.17,Vector3(8.5,4.34,14.3),wood)
			for d:float in [-1.,1.]:
				var edge:=c+U*4.11+E*4.55*d
				var top:=c+U*7.25
				var g:=c+U*4.32+S*7.15*d
				face(g-E*4.25,g+E*4.25,top+S*7.15*d,S*d,wood)
				for j in 16:
					var a:=S*(j-8)*.94
					panel(top+a,edge+a,edge+a+S*.94,top+a+S*.94,U,tile.lightened(.048*(j%2)))
				rod(top+S*7.54,edge+S*7.54,.09,LIGHT)
				for j in 4:
					var w:=c+E*4.27*d+U*2.58+S*(4.8-j*3.1)
					timber(w,Vector3(.12,1.49,1.91),LIGHT)
					timber(w+E*d*.07,Vector3(.08,1.29,1.69),GLASS)
					timber(w+E*d*.13,Vector3(.06,.09,1.73),LIGHT)
			var gate:=c+S*7.23
			timber(gate+U*1.8,Vector3(4.03,3.6,.2),LIGHT)
			timber(gate+U*1.67+S*.11,Vector3(3.64,3.34,.2),GREEN)
			timber(gate+U*1.67+S*.24,Vector3(.13,3.34,.17),BOARD)
			timber(gate+U*5.3,Vector3(1.32,1.02,.1),LIGHT)
			timber(gate+U*5.3+S*.07,Vector3(1.12,.86,.1),GLASS)
			for j in 6:
				var foot:=c+E*(j-2.5)*1.52+S*9.2
				rod(foot-U*5.6,foot+U*.45,.23,PITCH,7)
		for bed in [-1.,0.,1.]:
			var x:float=bed*7.1
			for j in 15:
				timber(Vector3(x,.16,-16.2+j*1.25),Vector3(5.65,.24,.34),BOARD)
			for edge:float in [-1.,1.]:
				var head:=Vector3(x+edge*1.6,.35,-16.5)
				var lip:=head+S*18.
				rod(head,lip,.16,RAIL,5)
				rod(lip,lip+S*10.-U*5.93,.18,OAK,5)
			for j in 8:
				timber(Vector3(x,.25-j*.715,1.7+j*1.2),Vector3(5.58,.25,.4),BOARD)
			if bed==0.:continue
			for j in 4:
				timber(Vector3(x,.53,-13.+j*3.1),Vector3(4.6,.42,.5),OAK)
			var boat:=Boats.Botter.new()
			boat.berthed=true
			boat.shell()
			boat.fit_out()
			boat.sails()
			var turn:=Basis(U,PI*.5 if bed<0. else -PI*.5)
			for v in boat.points:
				points.append(turn*v*1.25+Vector3(x,1.18,-8.65))
			colours.append_array(boat.colours)
		var first:=points.size()
		sailor(Vector3.ZERO,.1,BLUE,RED)
		for j in range(first,points.size()):points[j]=points[j]*1.72+Vector3(2.4,.25,-7.2)

	func retaining_wall()->void:
		# Sources differ on which side. Wrap part of the northwest corner.
		for n in 7:
			var p:=Vector3(-10.19+1.7*n,.92,-16.79)
			timber(p,Vector3(1.71,1.86,.38),STONE.lightened(.043*(n%3)))
		for n in 5:
			var p:=Vector3(-10.8,.91,-15.96+n*1.72)
			timber(p,Vector3(.43,1.84,1.73),STONE.darkened(.07*(n%2)))
		timber(Vector3(-5.1,1.94,-16.78),Vector3(11.9,.19,.51),STONE.lightened(.24))
		timber(Vector3(-10.8,1.94,-12.49),Vector3(.51,.19,8.73),STONE.lightened(.24))

	func workshop(west:bool)->void:
		# The raised quay is already in the shared harbour map.
		timber(Vector3(0.,-2.79,-8.31),Vector3(21.35,5.6,16.62),Color("957a5c"))
		for j in 3:
			timber(Vector3(0.,-.077,-.26-j*.53),Vector3(21.43,.22,.5),PLANK)
		var side:float=-1. if west else 1.
		var centre:=Vector3(6.15*side,0.,-10.75)
		var height:=3.61 if west else 4.16
		var half:=3.36 if west else 3.90
		var peak:=height+2.35
		var colour:=Color("48423a") if west else Color("7c4935")
		var tile:=Color("ab5331") if west else Color("53606a")
		timber(centre+U*(height*.5),Vector3(half*2.,height,10.1),colour)
		for signum:float in [-1.,1.]:
			var g:=centre+U*height+S*5.07*signum
			var top:=g+U*(peak-height)
			face(g-E*half,g+E*half,top,S*signum,colour)
			var ridge:=centre+U*peak
			var edge:=centre+U*(height-.22)+E*signum*(half+.36)
			for k in 10:
				var d:=S*(k-5)*1.09
				panel(ridge+d,ridge+d+S*1.09,edge+d+S*1.09,edge+d,U,tile.lightened(.036*(k%2)))
			rod(edge-S*5.46,edge+S*5.46,.093,BOARD,4)
			rod(ridge+S*5.46,edge+S*5.46,.106,LIGHT,4)
			for i in 4:
				var q:=centre+E*(half+.036)*signum+U*2.24+S*(i-1.5)*2.31
				timber(q,Vector3(.1,1.32,1.41),LIGHT)
				timber(q+E*signum*.063,Vector3(.08,1.14,1.2),GLASS)
				timber(q+E*signum*.119,Vector3(.05,.073,1.26),LIGHT)
				timber(q+E*signum*.118,Vector3(.05,1.15,.063),LIGHT)
		var gate:=centre+S*5.13
		timber(gate+U*1.61,Vector3(4.15,3.22,.14),LIGHT)
		timber(gate+U*1.54+S*.09,Vector3(3.85,3.08,.14),PITCH)
		for signum:float in [-1.,1.]:
			var door:=gate+E*signum*1.38+S*.20
			timber(door+U*1.55,Vector3(1.72,3.10,.15),GREEN)
			for y:float in [.41,2.66]:
				timber(door+U*y+S*.084,Vector3(1.7,.095,.052),LIGHT)
			rod(door+Vector3(-.76,.45,.094),door+Vector3(.76,2.56,.094),.058,LIGHT,4)
		timber(gate+U*(height+.8),Vector3(1.41,1.28,.11),LIGHT)
		timber(gate+U*(height+.8)+S*.081,Vector3(1.22,1.10,.09),GLASS)
		# Racked oak planks and a pair of trestles at the open doors.
		for x:float in [3.65,8.32]:
			timber(Vector3(side*x,.19,-2.85),Vector3(.27,.37,2.55),BOARD)
		for i in 5:
			for j in 4:
				var p:=Vector3(6.1*side+.16*sin(i*3.+j),.46+i*.16,-3.81+j*.56)
				timber(p,Vector3(6.79,.139,.54),RAIL.darkened(.095*((i+j)%3)))
		var start:=points.size()
		sailor(Vector3.ZERO,side*PI-.32,BLUE,RED)
		for i in range(start,points.size()):points[i]=Vector3(side*1.61,.05,-3.92)+points[i]*1.64

	func slip(west:bool)->void:
		var side:float=1. if west else -1.
		var c:=E*3.12*side
		# The cradle stands on sleepers. Rails descend over the high
		# stylised quay and follow the incline down into the water.
		for k in 14:
			timber(c+Vector3(0.,.125,-15.45+k*1.20),Vector3(5.81,.22,.31),BOARD)
		for k in 9:
			var p:=c+Vector3(0.,.17-.76*k,2.15+1.08*k)
			timber(p,Vector3(5.49,.25,.29),BOARD)
		for t:float in [-1.,1.]:
			var post:=c+E*1.59*t+U*.32
			rod(post-S*15.8,post+S*2.15,.171,IRON,4)
			rod(post+S*2.15,post+Vector3(0.,-6.18,11.03),.171,IRON,4)
			for i in 3:
				var foot:=c+Vector3(2.48*t,.13,-11.92+4.2*i)
				rod(foot,foot+Vector3(-1.15*t,1.42,0.),.131,OAK,4)
		for j in 6:
			timber(c+Vector3(0.,.585,-13.03+2.25*j),Vector3(4.3,.38,.44),PLANK)
		hull_frames(c,west)
		var start:=points.size()
		sailor(Vector3.ZERO,0. if west else PI,Color("9b5333"),BLUE)
		for i in range(start,points.size()):points[i]=c+points[i]*1.64+Vector3(-2.92*side,.05,-9.16)

	func hull_frames(c:Vector3,west:bool)->void:
		# Open hull, high bow up the slip. Lower oak strakes already
		# fastened, with the transverse frames visible above them.
		for side:float in [-1.,1.]:
			var prev:=PackedVector3Array()
			for i in 17:
				var u:=float(i)/16.
				var w:=side*(.062+2.12*pow(sin(PI*u),.68))
				var h:=1.93+.99*pow(1.-u,3.)+.47*pow(u,3.)
				var p:=c+Vector3(0.,.81,-14.62+13.3*u)
				var base:=p+S*(.61-1.22*u)
				var section:=PackedVector3Array([base,base+E*w*.63+U*.059,
					p+Vector3(w*.84,h*.34,.34-.68*u),p+Vector3(w*.97,h*.60,.13-.26*u),
					p+Vector3(w,h*.78,0.),p+Vector3(w*.97,h,0.)])
				var rib:Array[Vector4]=[]
				for v in section:
					var a:Vector3=v+U*.048-E*side*.051
					rib.append(Vector4(a.x,a.y,a.z,.093))
				tube(rib,RAIL if i%2==0 else PLANK,5)
				if i>0:
					var n:=E*side
					for k in (4 if west else 3):
						panel(prev[k],section[k],section[k+1],prev[k+1],n if k>0 else U,PLANK.lightened(.082*(k%2)))
					rod(prev[5],section[5],.091,OAK,5)
				if i==0 or i==16:rod(base,p+U*(h+.25),.14,OAK,5)
				prev=section
