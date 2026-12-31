extends RefCounted
## Urk, seen from sea. Same local axes, palette and thousandths as 06O.
## Original map symbols. The square coal beacon, oil lantern and wooden
## daymark are separate to avoid backdating the later round lighthouse.
const Bakens=preload("res://scripts/bakens_06O.gd")

# The old building came down in spring. The first service was on
# 17 December. Intermediate steps illustrate a building sequence only.
const FIRST:=1786.30
const FINISHED:=1786.94
const LAST_STEP:=14

static func church_step(year:float)->int:
	if year<FIRST:return -1
	return mini(LAST_STEP,floori((year-FIRST)*LAST_STEP/(FINISHED-FIRST)+.00001))

static func church(step:int=LAST_STEP)->ArrayMesh:
	var s:=Builder.new()
	s.kerk(step)
	return s.symbol()

static func early()->ArrayMesh:
	var s:=Builder.new()
	s.vuurbaak(false)
	return s.symbol()

static func late()->ArrayMesh:
	var s:=Builder.new()
	s.vuurbaak(true)
	return s.symbol()

static func kaap()->ArrayMesh:
	var s:=Builder.new()
	s.dagmerk()
	return s.symbol()

class Builder:
	extends Bakens.Mason
	const PALE:=Color("f3e3bf")
	const IRON:=Color("323941")
	const GOLD:=Color("f8bb49")
	const WARM:=Color("aa5d43")
	const SEA:=Color("394855")

	# Straight sides and semicircular head, with a pale masonry surround.
	func light(p:Vector3,n:Vector3,w:float,h:float,glass:Color)->void:
		var span:=n.cross(U)
		panel(p,n,w+3.,h,PALE)
		panel(p+n,n,w,h,glass)
		var q:=p+U*h
		for i in 8:
			var a:=span*cos(PI*i/8.)+U*sin(PI*i/8.)
			var b:=span*cos(PI*(i+1)/8.)+U*sin(PI*(i+1)/8.)
			face(q+n,q+n+a*w,q+n+b*w,n,glass)
			quad(q+a*w,q+b*w,q+b*(w+3.),q+a*(w+3.),n,PALE)
		panel(p+n*2.,n,1.25,h+w,LIMESTONE)
		panel(p+n*2.+U*h,n,w,2.,LIMESTONE)
		panel(p+n*2.+U*h*.5,n,w,2.,LIMESTONE)
		panel(p-U*4.,n,w+5.,4.,PALE)

	# A fixed footprint throughout. The open nave and trusses are visible
	# while the roof is being covered. All sizes use the final church grid.
	func kerk(step:int)->void:
		var hall:=E*36.
		var t:=-E*155.
		block(hall,161.,103.,-65.,15.,FOOT)
		block(hall,160.,101.,15.,21.,LIMESTONE)
		block(t,51.,51.,-64.,17.,FOOT)
		if step==0:return
		var wall_top:=minf(135.,21.+step*28.5)
		if step<9:
			for side:float in [-1.,1.]:
				block(hall+S*side*92.,158.,7.,21.,wall_top,WARM)
				block(hall+E*side*151.,7.,85.,21.,wall_top,WARM)
				for k in 6:
					var centre:=hall+S*side*101.+E*(k-2.5)*61.
					block(centre,5.,6.,15.,minf(wall_top,128.),BRICK)
			if step<4:return
			# Tie beams, then paired rafters. The roof advances from the
			# east gable to the end where the tower will stand.
			for i in 6:
				var tie:=hall+E*(i-2.5)*58.
				block(tie,4.,98.,135.,144.,OAK)
				if step<6:continue
				for signum:float in [-1.,1.]:
					pole(tie+U*143.+S*signum*98.,tie+U*223.,4.,BEAM)
			if step>=7:
				var run:float=158.*(step-6)/3.
				gable(hall+E*(158.-run),run,99.,145.,228.,WARM,SLATE,10.)
			if step==4:return
		else:
			block(hall,158.,99.,21.,135.,WARM)
			block(hall,160.,102.,135.,145.,PALE)
			gable(hall,158.,99.,145.,228.,WARM,SLATE,10.)
		# The cornice surrounds the open nave before the slate goes on.
		if step<9:
			for side:float in [-1.,1.]:
				block(hall+S*side*95.,160.,7.,135.,145.,PALE)
				block(hall+E*side*153.,7.,88.,135.,145.,PALE)
		for signum:float in [-1.,1.]:
			var n:=S*signum
			for j in 5:
				if signum<0. and j==2:continue
				light(hall+E*(j-2)*61.+n*100.+U*41.,n,15.,65.,SEA)
			for j in 6:
				var pier:=hall+E*(j-2.5)*61.+n*101.
				if step>=9:block(pier,5.,6.,15.,128.,BRICK)
				block(pier,6.,7.,128.,133.,LIMESTONE)
			light(E*195.+S*signum*49.+U*41.,E,15.,65.,SEA)
		# North door with a sandstone frame and a small heraldic panel.
		var door:=hall-S*101.
		block(door,25.,5.,4.,85.,LIMESTONE)
		panel(door-S*6.+U*5.,-S,19.,72.,Color("3d4540"))
		block(door,29.,7.,82.,89.,PALE)
		block(door,20.,5.,89.,125.,LIMESTONE)
		for i in 4:panel(door+E*(i-1.5)*8.-S*6.+U*103.,-S,3.,13.,BRICK if i%2==0 else SEA)
		# The earlier cap was rounded with ball and vane. The taller
		# pointed roof of 1896 and open lantern of 1955 are absent.
		if step<10:return
		var tower_top:=minf(285.,17.+(step-9)*67.)
		block(t,48.,48.,17.,tower_top,BRICK)
		for i:float in [-1.,1.]:
			for j:float in [-1.,1.]:
				var pilaster:=t+E*i*42.+S*j*42.
				block(pilaster,9.,9.,17.,minf(tower_top,283.),WARM)
				for k in 9:
					if 32.+29.*k<=tower_top:block(pilaster,10.,10.,28.+29.*k,32.+29.*k,Color("c68a64"))
		if tower_top>=198.:block(t,51.,51.,192.,198.,LIMESTONE)
		if step<13:return
		for n:Vector3 in [S,-S,E,-E]:
			var p:=t+n*49.+U*218.
			light(p,n,15.,39.,SHADE)
			for i in 5:panel(p+n*3.+U*(5.+i*8.),n,15.,3.,OAK)
			if n!=E:panel(t+n*49.+U*103.,n,5.,32.,SHADE)
		block(t,53.,53.,282.,289.,BEAM)
		block(t,56.,56.,289.,298.,PALE)
		if step<14:return
		var cap:Array[Vector4]=[]
		for i in 7:
			var r:float=1.-i/6.
			cap.append(Vector4(t.x,298.+63.*(1.-r*r),0.,4.+52.*r))
		tube(cap,SEA,12)
		tube([Vector4(t.x,358.,0.,3.),Vector4(t.x,366.,0.,9.),Vector4(t.x,374.,0.,3.)],GOLD,8)
		pole(t+U*373.,t+U*396.,2.2,IRON)
		var hen:=t+U*388.
		quad(hen-E*8.,hen-U*7.,hen+E*11.,hen+U*5.,S,GOLD)
		face(hen+E*5.,hen+E*13.+U*11.,hen+E*19.+U*4.,S,GOLD)
		face(hen-E*4.,hen-E*17.+U*11.,hen-E*14.,S,GOLD)

	func vuurbaak(oil:bool)->void:
		var c:=Vector3.ZERO
		var brick:=Color("c38258")
		block(c,59.,59.,-58.,17.,FOOT)
		block(c,56.,56.,17.,219.,brick)
		block(c,59.,59.,211.,217.,WARM)
		block(c,61.,61.,217.,225.,LIMESTONE)
		for n:Vector3 in [S,-S,E,-E]:
			var a:=n*57.
			if n==E:
				panel(a+U*8.,n,17.,54.,LIMESTONE)
				panel(a+n+U*8.,n,14.,51.,Color("22231f"))
				panel(a+U*73.,n,16.,11.,LIMESTONE)
			else:
				panel(a+U*47.,n,6.,15.,SHADE)
			for side:float in [-1.,1.]:
				var point:=a+n.cross(U)*side*20.+U*123.
				panel(point,n,8.,19.,PALE)
				panel(point+n,n,6.,16.,SEA)
				panel(point+n*2.+U*7.,n,6.,2.,PALE)
			var edge:=n*54.+U*247.
			var end:=edge+n.cross(U)*54.
			pole(edge-n.cross(U)*54.,end,2.,IRON)
			pole(end-U*23.,end+U*2.,2.,IRON)
		if oil:
			# Silhouette based on the 1833 revision drawing.
			tube([Vector4(0.,225.,0.,25.),Vector4(0.,231.,0.,23.)],IRON,10)
			tube([Vector4(0.,231.,0.,20.),Vector4(0.,267.,0.,20.)],Color("ffd781"),10)
			for i in 10:
				var post:=Vector3(cos(i*TAU/10.),0.,sin(i*TAU/10.))*21.
				pole(post+U*230.,post+U*268.,1.8,IRON)
			tube([Vector4(0.,247.,0.,22.),Vector4(0.,250.,0.,22.)],IRON,10)
			tube([Vector4(0.,266.,0.,29.),Vector4(0.,292.,0.,4.),
				Vector4(0.,301.,0.,4.),Vector4(0.,302.,0.,8.),Vector4(0.,315.,0.,1.)],SEA,10)
		else:
			tube([Vector4(0.,225.,0.,13.),Vector4(0.,245.,0.,15.),
				Vector4(0.,248.,0.,21.)],IRON,10)
			tube([Vector4(0.,247.,0.,19.),Vector4(0.,272.,0.,26.),
				Vector4(-4.,284.,0.,18.),Vector4(4.,308.,0.,2.)],Color("f07126"),8)
			for i in 10:
				var arm:=Vector3(cos(i*TAU/10.),0.,sin(i*TAU/10.))
				pole(arm*20.+U*246.,arm*31.+U*275.,2.,IRON)
				if i%3==0:
					var p:=arm*17.+U*271.
					tube([Vector4(p.x,p.y,p.z,9.),Vector4(p.x*1.23,291.+i,p.z*1.2,1.)],GOLD,5)
			tube([Vector4(0.,273.,0.,32.),Vector4(0.,277.,0.,32.)],IRON,10)

	# Separate wooden daymark. The later photograph guides its outline.
	func dagmerk()->void:
		pole(-U*35.,U*250.,6.,BEAM)
		for n:Vector3 in [E,S,-E,-S]:
			var k:=n.cross(U)
			var post:=n*113.-U*25.
			pole(post,n*26.+U*152.,5.7,BEAM)
			pole(post+k*53.,n*27.+k*28.+U*150.,5.,OAK)
			pole(n*64.+k*66.+U*74.,n*64.-k*66.+U*74.,4.5,BEAM)
			var corner:=n*34.+k*34.
			pole(corner+U*145.,corner+U*231.,3.5,BEAM)
			pole(corner+U*145.,corner-k*68.+U*145.,4.,BEAM)
			pole(corner+U*227.,corner-k*68.+U*227.,4.,BEAM)
			pole(corner+U*145.,corner-k*68.+U*227.,3.,OAK)
			for j in 7:
				var p:=n*33.+k*(j-3)*9.
				panel(p+U*148.,n,3.2,79.,BARK)
