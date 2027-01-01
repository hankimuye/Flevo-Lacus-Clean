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

	# The finds at Wijk 5-126 include a foundation trench with large erratics.
	# Its identification is tentative. The house, gallery, stairs and roof
	# are an interpretation, not a reconstruction of a known elevation.
	# https://www.urkeruitgaven.nl/canon/het-huys-te-urck/
	# https://archisarchief.cultureelerfgoed.nl/Archis2/Archeorapporten/24/AR26464/Rapportage%20IVO%20Wijk%201%20nr10%20def.pdf#page=7
	func house_of_urk()->void:
		var c:=Vector3.ZERO
		block(c,149.,115.,-115.,48.,Color("54483c"))
		block(c,151.,117.,48.,55.,Color("b09b7d"))
		block(c,140.,107.,55.,166.,Color("a95237"))
		block(c,157.,124.,166.,176.,BEAM)
		block(c,154.,121.,176.,236.,Color("ad7444"))
		block(c,157.,124.,236.,243.,BEAM)
		# Half-hipped slate roof. The ridge stops short of both gable walls.
		var ridge:=U*366.
		for side:float in [-1.,1.]:
			var end:=E*side
			var flank:=S*side
			_watch_wall(flank,107.,140.,5)
			_watch_wall(end,140.,107.,4)
			var left:=end*154.-S*121.+U*243.
			var right:=left+S*242.
			var gable_top:=end*154.+U*327.
			quad(left,right,gable_top+S*40.,gable_top-S*40.,end,Color("946239"))
			for k:float in [-1.,1.]:
				var foot:=end*155.+U*243.+S*k*93.
				quad(foot,foot-S*k*12.,gable_top+end-S*k*6.,gable_top+end+S*k*6.,end,BEAM)
			panel(end*157.+U*243.,end,5.,78.,BEAM)
			var edge:=U*230.+flank*137.
			for i in 9:
				var p:=edge.lerp(ridge,i/9.)
				var q:=edge.lerp(ridge,(i+1)/9.)
				var px:=E*(168.-maxf(0.,i-6.)*18.)
				var qx:=E*(168.-maxf(0.,i-5.)*18.)
				quad(p-px,p+px,q+qx,q-qx,U,SLATE.lightened(.045*(i%2)))
			var hip:=end*168.+U*(230.+(366.-230.)*2./3.)
			face(hip-S*(137./3.),hip+S*(137./3.),ridge+end*114.,U,SLATE.darkened(.13))
			pole(hip+flank*(137./3.),ridge+end*114.,4.,SLATE.lightened(.25))
			pole(hip-flank*(137./3.),ridge+end*114.,4.,SLATE.lightened(.25))
			for z:float in [-1.,1.]:
				pole(end*168.+U*230.+S*z*137.,hip+S*z*(137./3.),5.,WOOD)
			block(flank*135.,168.,3.,223.,230.,BEAM)
		pole(ridge-E*117.,ridge+E*117.,5.,SLATE.lightened(.26))
		var flue:=Vector3(76.,0.,-52.)
		block(flue,14.,14.,284.,370.,BRICK)
		block(flue,17.,17.,370.,379.,FOOT)
		block(flue,12.,12.,379.,380.,SHADE)
		# The raised entrance faces the surviving street.
		arch(-E*140.+U*56.,-E,24.,56.,true)
		for i in 7:block(-E*(144.+i*8.),4.,30.,-34.,56.-i*9.,WOOD)
		for side:float in [-1.,1.]:
			var foot:=-E*197.+S*27.*side
			block(foot,3.,3.,-32.,38.,BEAM)
			pole(foot+U*38.,-E*142.+S*27.*side+U*91.,3.4,WOOD)

	func _watch_wall(n:Vector3,dist:float,width:float,bays:int)->void:
		var d:=n.cross(U)
		var lower:=n*dist
		var upper:=lower+n*14.
		# Stagger two courses of fieldstones at the exposed plinth.
		var count:=bays*2
		var w:=(width+7.)/count
		for row in 2:
			for i in count+row:
				var x:=w*(2*i-count+1-row)
				var half:=w*.95 if row==0 or i not in [0,count] else w*.45
				if half<w*.5:x+=w*.5 if x<0. else -w*.5
				var p:=lower+n*10.+d*x+U*(row*24.-1.)
				var tint:=Color("92816d").lightened(.066*((i*7+row)%4))
				quad(p-d*half,p+d*half,p+d*(half*.86)+U*21.,p-d*half*.9+U*22.,n,tint)
		var span:=(width+13.)/bays
		for i in bays:
			var x:=(2*i-bays+1)*span
			var p:=upper+d*x
			# Slits and small shuttered openings read at the scale of the map.
			if n!=-E or absf(x)>34.:
				var base:=lower+d*(x*.91)+n*2.+U*84.
				panel(base,n,5.,38.,SHADE)
				panel(base+U*37.,n,10.,5.,LIMESTONE)
			panel(p+n*1.5+U*193.,n,span*.52,22.,SHADE)
			panel(p+n*3.+U*190.,n,span*.65,5.,BEAM)
			panel(p+n*3.+U*215.,n,span*.65,4.,BEAM)
			var shutter:=p+n*3.+U*219.
			var lip:=shutter+n*12.-U*7.
			quad(shutter-d*span*.63,shutter+d*span*.63,lip+d*span*.63,lip-d*span*.63,U,WOOD.lightened(.2))
		for i in bays+1:
			var x:=(2*i-bays)*span
			var anchor:=upper+d*x+n*2.
			panel(anchor+U*176.,n,4.,60.,BEAM)
			var shoe:=lower+d*(x*.89)+U*134.
			var head:=shoe+n*17.+U*33.
			pole(shoe,head,5.,BEAM)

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
