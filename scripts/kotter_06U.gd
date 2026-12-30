extends RefCounted
## Small pre-war North Sea cutter, anonymous. Drawing metres, bow +X,
## starboard +Z. The proportions follow the register entry for UK 18
## Gelabo (18.60 x 5.58 m, listed at Urk 1935–39). Colours, rig, load,
## deck layout, draught, people and their movements are illustrative.
## https://www.zuiderzeecollectie.nl/object/cvr/Centraal_Visserijregister-40022691
## For the working principle of side trawling see the later museum model
## https://www.zuiderzeecollectie.nl/object/collect/Fries_Scheepvaart_Museum-1000016237
## https://www.urkeruitgaven.nl/canon/grote-schepen-vangen-meer/
const Fleet=preload("res://scripts/vissers_06P.gd")

static func build()->ArrayMesh:
	var boat:=Cutter.new()
	boat.steel()
	boat.bridge()
	boat.tackle()
	return boat.mesh()

# 6.8 x 2.3 m patch parallel to a quay. The origin is at foot level.
# https://www.oorlogsbronnen.nl/artikel/vissen-oorlogstijd-de-vermissing-van-uk-83-jonge-louwe
static func quay()->ArrayMesh:
	var group:=Cutter.new()
	group.unloading()
	return group.mesh()

class Cutter:
	extends Fleet.Vessel
	const U:=Vector3.UP
	const E:=Vector3.RIGHT
	const S:=Vector3.BACK
	const IRON:=Color("2b3941")
	const PAINT:=Color("f9ead1")
	const HULL:=Color("135655")
	const BULWARK:=Color("476763")
	const SLATE:=Color("698185")
	const DECK:=Color("bc8555")
	const GLASS:=Color("26445c")
	const RUST:=Color("9e4c32")

	func steel()->void:
		# Station x, half-beam, deck level, x at keel. The aft deck
		# rounds up gently, the high, narrow stem stands nearly upright.
		var stations:Array[Vector4]=[
			Vector4(-9.30,.13,1.35,-8.24),Vector4(-9.17,.96,1.31,-8.17),
			Vector4(-8.67,1.68,1.22,-7.86),Vector4(-7.77,2.22,1.08,-7.22),
			Vector4(-6.24,2.57,.95,-6.),Vector4(-4.70,2.71,.87,-4.6),
			Vector4(-2.57,2.77,.83,-2.52),Vector4(-.2,2.79,.82,-.2),
			Vector4(1.87,2.76,.86,1.84),Vector4(3.82,2.55,.96,3.67),
			Vector4(5.49,2.21,1.14,5.31),Vector4(7.,1.62,1.44,6.79),
			Vector4(8.16,.96,1.75,7.9),Vector4(9.30,.043,2.07,8.95)]
		var hues:=[IRON,RUST,RUST,HULL,HULL,PAINT,HULL,IRON,WOOD_TONE,BULWARK,DECK]
		for signum:float in [-1.,1.]:
			var prev:=PackedVector3Array()
			var out:=S*signum
			for station in stations:
				var x:=station.x
				var h:=station.z
				var w:=station.y*signum
				var high:=h+.71
				var ring:=PackedVector3Array([
					Vector3(station.w,-1.17,0.),Vector3(station.w,-1.03,.53*w),
					Vector3(lerpf(station.w,x,.29),-.64,w*.80),
					Vector3(lerpf(station.w,x,.61),.19,w*.941),
					Vector3(x,h,w*.994),Vector3(x,h+.29,w),
					Vector3(x,h+.38,w),Vector3(x,high-.09,w),
					Vector3(x,high,w),Vector3(x,high,.952*w),
					Vector3(x,h,.940*w),Vector3(x,h,0.)])
				if not prev.is_empty():
					for j in hues.size():
						var n:=out
						if j in [8,10]:n=U
						if j==9:n=-out
						var tint:Color=hues[j]
						if j==10 and (x>7. or x< -7.):tint=SLATE
						panel(prev[j],ring[j],ring[j+1],prev[j+1],n,tint)
				if absf(x)>9.25:
					var mid:=Vector3(1.,1.,0.)
					var end:=E*signf(x)
					face(ring[0],ring[1],ring[1]*mid,end,IRON)
					for j in range(1,8):
						panel(ring[j],ring[j+1],ring[j+1]*mid,ring[j]*mid,end,hues[j])
					panel(ring[8],ring[8]*mid,ring[11],ring[10],-end,BULWARK)
				else:
					rod(ring[10],ring[9],.044,SLATE,4)
				prev=ring
			for x:float in [-2.45,-.28,1.84]:
				timber(Vector3(x,.958,signum*(2.789-.006*x*x)),Vector3(.70,.12,.045),IRON)

	func bridge()->void:
		# Low engine casing. The raised wooden wheelhouse sits aft of
		# the workspace with room to pass on both sides.
		timber(Vector3(-4.26,1.39,0.),Vector3(5.90,1.20,2.68),BULWARK)
		timber(Vector3(-4.26,2.,0.),Vector3(5.97,.1,2.74),PAINT)
		timber(Vector3(-4.06,2.99,0.),Vector3(2.42,1.91,2.48),PLANK)
		timber(Vector3(-4.06,3.93,0.),Vector3(2.72,.18,2.82),PAINT)
		for side:float in [-1.,1.]:
			for i in 3:
				var pane:=Vector3(-4.80+i*.747,3.36,1.251*side)
				timber(pane,Vector3(.63,.83,.057),GLASS)
				var fore:=Vector3(-4.06+side*1.22,3.36,(i-1)*.751)
				timber(fore,Vector3(.053,.83,.65),GLASS)
			for i in 5:
				var p:=Vector3(-6.49+1.12*i,1.63,side*1.33)
				rod(p,p+S*.083*side,.168,PAINT,9)
				rod(p+S*.079*side,p+S*.10*side,.127,GLASS,9)
			var lamp:=Vector3(-3.08,4.125,side*1.201)
			timber(lamp,Vector3(.42,.235,.29),IRON)
			timber(lamp+E*.14,Vector3(.24,.19,.314),RED if side<0. else Color("44ad72"))
			# Ring buoy alongside the wheelhouse.
			var hub:=Vector3(-4.24,2.486,side*1.303)
			for i in 12:
				var a:=TAU*i/12.
				var b:=TAU*(i+1)/12.
				rod(hub+.376*(U*cos(a)+E*sin(a)),hub+.376*(U*cos(b)+E*sin(b)),
					.095,PAINT if i%3==0 else RED,5)
		var stack:=Vector3(-5.99,2.,.31)
		rod(stack,stack+U*2.42,.29,IRON,9)
		rod(stack+U*1.77,stack+U*2.24,.31,RUST,9)
		rod(stack+U*2.38,stack+U*2.48,.331,IRON,9)
		for j in 4:
			timber(Vector3(-2.54+j*.301,2.114,0.),Vector3(.204,.139,1.54),SLATE)

	func tackle()->void:
		var high:=Vector3(3.94,11.31,0.)
		var low:=Vector3(4.46,.95,0.)
		tube([Vector4(low.x,low.y,0.,.19),Vector4(4.14,7.44,0.,.124),
			Vector4(high.x,high.y,0.,.078)],WOOD_TONE,7)
		var mizzen:=Vector3(-7.21,8.14,0.)
		rod(Vector3(-6.88,1.94,0.),mizzen,.093,PLANK,7)
		var tip:=Vector3(-8.945,3.01,0.)
		rod(Vector3(-6.95,3.,0.),tip,.068,PLANK)
		rod(tip,mizzen,.026,LINE,4)
		rod(high,mizzen,.023,LINE,4)
		rod(high,Vector3(9.26,2.73,0.),.026,LINE,4)
		for side:float in [-1.,1.]:
			rod(high,Vector3(3.14,1.55,2.48*side),.029,LINE,4)
			rod(mizzen,Vector3(-7.6,1.77,2.13*side),.026,LINE,4)
		# Topped-up derrick, cargo hatch and gaff, no twin beam trawls.
		var end:=Vector3(-.93,5.21,0.)
		rod(Vector3(4.38,2.36,0.),end,.10,RAIL,7)
		rod(end,high-U*1.38,.031,LINE,4)
		rod(end,end-U*.47,.052,IRON,5)
		timber(Vector3(1.74,1.,0.),Vector3(2.48,.36,2.12),IRON)
		for j in 6:
			timber(Vector3(.78+j*.38,1.21,0.),Vector3(.353,.099,2.),DECK.lightened(.1*(j%2)))
		timber(Vector3(6.14,1.39,0.),Vector3(1.74,.68,1.69),SLATE)
		timber(Vector3(6.14,1.77,0.),Vector3(1.83,.108,1.8),BULWARK)
		# Drum winch and paired gallows on the working side of the vessel.
		var hub:=Vector3(-.65,1.35,0.)
		timber(hub-U*.348,Vector3(1.06,.36,2.6),IRON)
		rod(hub-S*1.25,hub+S*1.25,.30,LINE,8)
		for k:float in [-1.16,-.24,.24,1.16]:
			rod(hub+S*(k-.048),hub+S*(k+.048),.46,SLATE,8)
		for x:float in [-3.08,3.42]:
			var p:=Vector3(x,1.52,2.53)
			var peak:=p+U*1.98
			for side:float in [-1.,1.]:
				rod(p+E*.41*side,peak+E*.15*side,.074,IRON)
			rod(peak-E*.22,peak+E*.22,.085,IRON)
			rod(peak,peak-U*.444,.047,LINE)
			rod(peak-U*.44,hub+S*1.08,.031,LINE,4)
		worker(Vector3(-.04,.83,-1.54),-2.03,BLUE,RED)

	func worker(p:Vector3,angle:float,jacket:Color,hat:Color)->void:
		var first:=points.size()
		sailor(Vector3.ZERO,angle,jacket,hat)
		for i in range(first,points.size()):points[i]=p+points[i]*1.66

	func box(p:Vector3,full:bool)->void:
		timber(p+U*.025,Vector3(1.02,.05,.65),OAK)
		for s:float in [-1.,1.]:
			for h:float in [.101,.23]:
				timber(p+S*.317*s+U*h,Vector3(.96,.114,.047),DECK)
				timber(p+E*.49*s+U*h,Vector3(.048,.114,.68),RAIL)
		if full:
			for j in 4:
				var path:Array[Vector4]=[]
				for i in 8:
					var a:=float(i)/7.
					var q:=p+Vector3((a-.5)*.83,.229,-.185+.125*j+.047*sin(a*TAU+j*.67))
					path.append(Vector4(q.x,q.y,q.z,.063-.051*pow(a,3.)))
				tube(path,Color("69734e").lightened(.13*(j%2)),5)

	func unloading()->void:
		# Reusable patch of quay, three fishers and hand-sized stacks.
		for i in 3:
			box(Vector3(-2.69,.29*i,.163),i==2)
			box(Vector3(2.67,.29*i,-.496),false)
		box(Vector3(2.67,0.,.269),true)
		box(Vector3(-1.34,0.,.54),true)
		# A small wooden crate carried at waist height between two men.
		worker(Vector3(-.72,0.,-.34),0.,BLUE,RUST)
		worker(Vector3(.72,0.,-.34),PI,Color("6b564c"),BLUE)
		box(Vector3(0.,.83,-.34),true)
		worker(Vector3(1.59,0.,.47),2.79,BULWARK,IRON)
