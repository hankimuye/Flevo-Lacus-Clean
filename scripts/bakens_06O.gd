extends RefCounted
## Four independent Urk symbols. Coordinates below are thousandths of a
## 05U scene unit, not measurements. Local east is +X and south is +Z.
## Roofs, openings, finish and the small bell frame are visual choices.
const Hut=preload("res://scripts/hut_06G.gd")

static func keep()->ArrayMesh:
	var s:=Mason.new()
	s.house_of_urk()
	return s.symbol()

static func nave()->ArrayMesh:
	var s:=Mason.new()
	s.church(false)
	return s.symbol()

static func tower()->ArrayMesh:
	var s:=Mason.new()
	s.west_tower()
	return s.symbol()

static func successor()->ArrayMesh:
	var s:=Mason.new()
	s.church(true)
	return s.symbol()

class Mason:
	extends Hut.Builder
	const U:=Vector3.UP
	const E:=Vector3.RIGHT
	const S:=Vector3.BACK
	const LIMESTONE:=Color("e6c99c")
	const BRICK:=Color("b86440")
	const FOOT:=Color("88634e")
	const SLATE:=Color("455569")
	const TILE:=Color("ae4f32")
	const SHADE:=Color("272830")
	const OAK:=Color("65402e")
	const BEAM:=Color("462d26")

	func symbol()->ArrayMesh:
		for i in points.size():points[i]*=.001
		return mesh()

	# Centre in XZ, half-spans, bottom and top.
	func block(c:Vector3,x:float,z:float,low:float,high:float,tint:Color)->void:
		var a:=c+U*low
		var b:=c+U*high
		var dx:=E*x
		var dz:=S*z
		for side:float in [-1.,1.]:
			var p:=dx*side
			var q:=dz*side
			quad(a+p-dz,a+p+dz,b+p+dz,b+p-dz,p,tint)
			quad(a+q-dx,a+q+dx,b+q+dx,b+q-dx,q,tint)
		quad(b-dx-dz,b+dx-dz,b+dx+dz,b-dx+dz,U,tint)
		quad(a-dx-dz,a+dx-dz,a+dx+dz,a-dx+dz,-U,tint.darkened(.18))

	func panel(p:Vector3,n:Vector3,w:float,h:float,tint:Color)->void:
		var span:=n.cross(U)*w
		quad(p-span,p+span,p+span+U*h,p-span+U*h,n,tint)

	# Flat inset panels at map scale, with a short pointed head.
	func arch(c:Vector3,n:Vector3,w:float,h:float,door:=false)->void:
		var span:=n.cross(U)
		var p:=c+n*2.
		var q:=p+U*h
		var tip:=q+U*(w*1.12)
		var colour:=OAK if door else SHADE
		panel(p,n,w,h,colour)
		face(q-span*w,q+span*w,tip,n,colour)
		for side:float in [-1.,1.]:
			var i:=span*w*side
			var o:=span*(w+3.5)*side
			quad(p+i,p+o,q+o,q+i,n,LIMESTONE)
			quad(q+i,q+o,tip+U*5.,tip,n,LIMESTONE)
		if door:
			for f:float in [.22,.79]:panel(p+n+U*h*f,n,w,3.5,BEAM)
			panel(p+n*1.5,n,1.4,h,BEAM)
		else:
			panel(p+n,n,1.25,h,LIMESTONE)
			panel(p-U*3.,n,w+4.5,3.,LIMESTONE)

	# A saddle roof. The slightly projecting eave and ridge are readable
	# from overhead. A few gentle changes in tone suggest courses.
	func gable(c:Vector3,x:float,z:float,eave:float,peak:float,wall:Color,cover:Color,lip:float)->void:
		var dx:=E*(x+lip)
		var rise:=peak-eave
		var top:=c+U*peak
		var outer:=z+lip
		var base:=c+U*(eave-rise*lip/z)
		for side:float in [-1.,1.]:
			var g:=c+side*x*E
			var left:=g+U*eave-S*z
			var right:=g+U*eave+S*z
			face(left,right,g+U*peak,E*side,wall)
			var edge:=base+S*side*outer
			for i in 5:
				var p:=edge.lerp(top,i/5.)
				var q:=edge.lerp(top,(i+1)/5.)
				quad(p-dx,p+dx,q+dx,q-dx,U,cover.lightened(.034*(i%2)))
			quad(edge-dx,edge+dx,edge+dx-U*4.,edge-dx-U*4.,S*side,BEAM)
			for end:float in [-1.,1.]:
				var trim:=dx*end
				quad(edge+trim,top+trim,top+trim-U*5.,edge+trim-U*5.,E*end,cover.lightened(.21))
		pole(top-dx,top+dx,minf(3.6,lip*.6),cover.lightened(.17))

	func house_of_urk()->void:
		# Plain two-storey house on a broad masonry footing. Its west
		# entrance meets the higher side of the road up the shoulder.
		var c:=Vector3.ZERO
		block(c,153.,120.,-115.,50.,FOOT)
		block(c,154.,121.,50.,58.,Color("ba9570"))
		block(c,141.,109.,58.,232.,BRICK)
		block(c,145.,112.,139.,144.,Color("d99a64"))
		block(c,143.,108.,232.,241.,BEAM)
		gable(c,141.,109.,241.,361.,BRICK,SLATE,17.)
		# A single low stack on the back slope.
		var flue:=Vector3(89.,0.,-52.)
		block(flue,14.,13.,286.,352.,BRICK)
		block(flue,17.,16.,352.,361.,FOOT)
		block(flue,12.,11.,361.,362.,SHADE)
		for side:float in [-1.,1.]:
			var n:=S*side
			for x:float in [-89.,0.,89.]:
				var p:=n*111.+E*x
				panel(p+U*148.,n,18.,54.,LIMESTONE)
				panel(p+U*153.+n,n,14.,45.,SHADE)
				panel(p+U*153.+n*2.,n,2.,45.,WOOD)
				panel(p+U*181.+n*2.,n,14.,3.,WOOD)
				panel(p+U*75.,n,5.,28.,BEAM)
			var end:=E*side
			for z:float in [-53.,53.]:
				var p:=end*143.+S*z
				panel(p+U*146.,end,13.,51.,LIMESTONE)
				panel(p+U*150.+end,end,9.,43.,SHADE)
			panel(end*143.+U*260.,end,6.,26.,BEAM)
		arch(-E*141.+U*58.,-E,24.,47.,true)

	func church(later:bool)->void:
		var c:=Vector3.ZERO
		var wall:=Color("c6855e") if later else Color("cc9a6b")
		var roof:=TILE if later else SLATE
		block(c,141.,83.,-75.,20.,FOOT)
		block(c,138.,80.,20.,25.,LIMESTONE)
		block(c,134.5,76.5,25.,143.,wall)
		block(c,135.,75.5,143.,150.,LIMESTONE)
		gable(c,134.5,76.5,150.,252.,wall,roof,16.)
		for side:float in [-1.,1.]:
			var n:=S*side
			for x:float in [-82.,0.,82.]:
				arch(E*x+n*76.5+U*52.,n,13.,58.)
			# Shallow brick piers between bays.
			for x:float in [-123.,-41.,41.,123.]:
				var pier:=E*x+n*79.
				block(pier,5.5,5.,23.,125.,wall.darkened(.13))
				block(pier,6.5,6.,125.,131.,LIMESTONE)
		# The nave must still have a closed west end when the tower goes.
		arch(-E*134.5+U*25.,-E,18.,56.,true)
		for z:float in [-24.,24.]:
			arch(E*134.5+S*z+U*51.,E,11.,61.)
		if later:bell_frame()

	func west_tower()->void:
		# The host applies the -0.169 displacement. On the east side the
		# wall joins the nave. The western portal faces away from it.
		var c:=Vector3.ZERO
		var stone:=Color("c28c61")
		block(c,57.,68.,-66.,21.,FOOT)
		block(c,54.,65.,21.,28.,LIMESTONE)
		block(c,51.,62.5,28.,282.,stone)
		block(c,54.,65.,148.,154.,LIMESTONE)
		block(c,54.,65.,195.,202.,LIMESTONE)
		block(c,54.,66.,282.,290.,LIMESTONE)
		block(c,53.,61.5,290.,298.,BEAM)
		gable(c,51.,62.5,298.,392.,BRICK,TILE,16.)
		arch(-E*51.+U*28.,-E,18.,54.,true)
		for side:float in [-1.,1.]:
			panel(S*64.*side+U*93.,S*side,5.,32.,SHADE)
			for n:Vector3 in [S*side,E*side]:
				var d:=62.5 if n.z!=0. else 51.
				for k:float in [-1.,1.]:
					var p:=n*d+n.cross(U)*k*16.+U*216.
					arch(p,n,10.,39.)
					for j in 3:panel(p+n*4.+U*(7.+10.*j),n,10.,3.,OAK)

	func bell_frame()->void:
		# A low open timber frame distinguishes the church on the Bult.
		# No west tower or ornament from the present 1786 building.
		var c:=-E*85.
		block(c,24.,24.,222.,254.,BEAM)
		for side:float in [-1.,1.]:
			for k:float in [-1.,1.]:
				block(c+E*18.*side+S*18.*k,3.5,3.5,254.,304.,WOOD)
		block(c,23.,21.,300.,306.,BEAM)
		tube([Vector4(-85.,264.,0.,12.),Vector4(-85.,270.,0.,8.),
			Vector4(-85.,288.,0.,6.),Vector4(-85.,300.,0.,3.)],Color("be9551"),8)
		gable(c,23.,22.,306.,342.,OAK,SLATE,8.)
