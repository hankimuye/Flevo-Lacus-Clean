extends RefCounted
## The north front faces local -Z. Place at (118.76, 99.78), yaw -.284.
## The later gable centres (124.25,81.01) and (116.44,107.75) and the
## chamfered rear follow data_building_roof_coverage_2027/vertices_base.f32.
## The form of the disappeared hall and first turret is illustrative.
## https://www.gku-pkn.nl/kerkgebouwen-gku/bethelkerk/
## https://monumentenregister.cultureelerfgoed.nl/monumenten/515906
## https://www.flevolanderfgoed.nl/home/erfgoed/noordoostpolder-2/urk-3/bethelkerk.html
const Base=preload("res://scripts/bakens_06O.gd")
const YEARS:=[1851,1867,1870,1885,1910,1951]
const HALL:=1
const REAR:=2
const TURRET:=3

# All parts share local coordinates, including the turret on the rear.
static func build(stage:int,part:int=0)->ArrayMesh:
	var s:=Church.new()
	if stage<0 or stage>=YEARS.size():return null
	if part==0 or part==HALL:
		if stage<3:s.first_hall()
		else:s.large_hall(stage>=5)
	if stage>=1 and (part==0 or part==REAR):s.consistory()
	if stage>=2 and (part==0 or part==TURRET):s.bell(stage>=4)
	return null if s.points.is_empty() else s.mesh()

class Church:
	extends Base.Mason
	const ASH:=Color("474c58")
	const GLASS:=Color("2c4050")
	const BROWN:=Color("975033")
	const PALE:=Color("f8dfac")
	const ZINC:=Color("9babb5")
	const GOLD:=Color("eab045")
	const IRON:=Color("303538")

	# Glazing and sills set just proud of their brick panel.
	func window(p:Vector3,n:Vector3,w:float,h:float)->void:
		var d:=n.cross(U)
		var a:=p+n*.043
		var b:=a+U*h
		var top:=b+U*w*1.31
		panel(a,n,w,h,GLASS)
		face(b-d*w,b+d*w,top,n,GLASS)
		panel(a+n*.024,n,.058,h+w*1.30,ZINC)
		panel(b+n*.024,n,w,.078,ZINC)
		for side:float in [-1.,1.]:
			var l:=d*side*w
			var t:=d*side*(w+.135)
			quad(a+l,a+t,b+t,b+l,n,PALE)
			quad(b+l,b+t,top+U*.17,top,n,PALE)
			var corner:=b+l*.7+n*.024
			quad(corner,corner+U*.12,b+n*.024-U*.48,b+n*.024-U*.60,n,ZINC)
		panel(p+n*.066-U*.17,n,w+.27,.17,LIMESTONE)

	func doors(p:Vector3,n:Vector3)->void:
		panel(p+n*.045,n,1.19,3.49,PALE)
		panel(p+n*.074,n,.99,3.24,BEAM)
		var d:=n.cross(U)
		for signum:float in [-1.,1.]:
			var c:=p+d*.5*signum+n*.12
			panel(c,n,.44,3.19,OAK)
			for y:float in [.6,2.66]:panel(c+n*.027+U*y,n,.42,.085,IRON)
		panel(p+n*.096+U*3.42,n,1.38,.23,LIMESTONE)

	# A north-south saddle roof. Eaves project on the long sides.
	func shell(x:float,z0:float,z1:float,eave:float,peak:float,brick:Color,roof:Color)->void:
		var c:=S*(z0+z1)*.5
		var z:=(z1-z0)*.5
		block(c,x+.09,z+.05,0.,.58,FOOT)
		block(c,x,z,.58,eave,brick)
		var ridge:=c+U*peak
		for side:float in [-1.,1.]:
			var n:=S*side
			var base:=c+n*z+U*eave
			face(base-E*x,base+E*x,ridge+n*z,n,brick)
			var dx:=E*side*(x+.35)
			var edge:=c+dx+U*(eave-.21)
			for i in 8:
				var a:=edge.lerp(ridge,i*.125)
				var b:=edge.lerp(ridge,(i+1)*.125)
				quad(a-S*z,a+S*z,b+S*z,b-S*z,U,roof.lightened((i%2)*.027))
			quad(edge-S*z,edge+S*z,edge+S*z-U*.22,edge-S*z-U*.22,dx,BEAM)
			for dir:float in [-1.,1.]:
				var outside:=S*z*dir
				var p:=edge+outside
				var q:=ridge+outside
				quad(p-U*.29,q-U*.29,q+U*.21,p+U*.21,outside,LIMESTONE)
			block(c+E*side*x,.16,z,eave-.46,eave-.12,LIMESTONE)
		pole(ridge-S*z,ridge+S*z,.16,roof.lightened(.24))

	func first_hall()->void:
		shell(5.92,-6.9,8.,7.12,11.96,BRICK,SLATE)
		doors(-S*7.+U*.08,-S)
		for side:float in [-1.,1.]:
			var n:=E*side
			window(n*3.39-S*6.90+U*1.37,-S,.72,3.41)
			for i in 4:window(n*5.92+S*(-5.12+i*3.74)+U*1.37,n,.77,3.73)
		panel(-S*6.94+U*6.,-S,.8,.53,LIMESTONE)

	func wheel(p:Vector3)->void:
		for i in 16:
			var a:float=TAU*i/16.
			var b:float=TAU*(i+1)/16.
			var d:=E*cos(a)+U*sin(a)
			var f:=E*cos(b)+U*sin(b)
			face(p,p+d*2.29,p+f*2.29,-S,GLASS.lightened(.12*(i%2)))
			quad(p+d*2.29,p+f*2.29,p+f*2.56,p+d*2.56,-S,PALE)
			if i%2==0:pole(p-S*.04,p-S*.04+d*2.29,.072,ZINC)

	func large_hall(round_light:bool)->void:
		shell(10.25,-19.59,8.,12.83,19.16,BROWN,ASH)
		var front:=-S*19.64
		for x:float in [-7.07,0.,7.07]:doors(front+E*x+U*.09,-S)
		for side:float in [-1.,1.]:
			var n:=E*side
			for i in 6:
				var z:float=-17.19+i*4.55
				window(n*10.25+S*z+U*2.76,n,1.11,6.91)
			for i in 7:
				var pier:=n*10.23+S*(-19.38+i*4.535)
				block(pier,.31,.37,.25,12.46,BRICK)
				block(pier,.39,.41,11.93,12.22,LIMESTONE)
			var corner:=front+n*9.73
			block(corner,.51,.26,.55,13.12,BRICK)
			block(corner,.58,.31,12.86,13.25,PALE)
			for i in 3:
				var small:=front+n*(5.86+1.2*i)+U*6.73
				panel(small-S*.06,-S,.45,1.73,LIMESTONE)
				panel(small-S*.10+U*.09,-S,.35,1.54,GLASS)
			for i in 5:
				var ornament:=front+n*(1.89+i*1.46)+U*(16.89-i*.86)
				panel(ornament-S*.06-U*.36,-S,.105,.72,BRICK)
				panel(ornament-S*.06-U*.105,-S,.38,.21,BRICK)
			window(S*8.+n*8.02+U*2.73,S,1.05,6.95)
			block(-S*5.79+n*10.28,.19,13.77,2.42,2.66,LIMESTONE)
			for i in 7:
				block(n*10.28+S*(-19.14+4.45*i),.16,.81,9.40,9.62,BRICK)
			block(S*side*13.795-S*5.795,.51,.24,18.62,19.66,BROWN)
			block(S*side*13.795-S*5.795,.62,.31,19.66,19.89,PALE)
			panel(front+n*3.9+U*1.91-S*.061,-S,.67,.58,LIMESTONE)
		if round_light:wheel(front+U*9.93-S*.087)
		else:
			for i in 3:window(front+E*(i-1)*2.14+U*6.3,-S,.78,5.37 if i==1 else 4.30)

	# Chamfered southern end, retained through the rebuilding of the nave.
	func consistory()->void:
		var ring:=[Vector3(5.79,0.,8.),Vector3(5.79,0.,17.61),Vector3(3.59,0.,19.56),
			Vector3(-3.59,0.,19.56),Vector3(-5.79,0.,17.61),Vector3(-5.79,0.,8.)]
		var ridge:=Vector3(0.,15.69,15.30)
		var north:=Vector3(0.,15.69,8.)
		for i in 5:
			var a:Vector3=ring[i]
			var b:Vector3=ring[i+1]
			var n:=U.cross(b-a).normalized()
			var p:=(a+b)*.5
			for band in [[0.,.62,FOOT],[.62,5.63,BRICK],[5.63,5.85,LIMESTONE],[5.85,11.57,BRICK],[11.57,11.9,PALE]]:
				quad(a+U*band[0],b+U*band[0],b+U*band[1],a+U*band[1],n,band[2])
			var aa:=a+U*11.90
			var bb:=b+U*11.90
			face(aa,bb,ridge,U,SLATE)
			if i==0 or i==4:
				face(aa if i==0 else bb,ridge,north,U,SLATE)
				for j in 4:
					var stop:=S*(9.41+2.11*j)+n*5.79
					if i==0 and j==3:doors(stop+U*.095,n)
					else:window(stop+U*1.17,n,.49,3.19)
					window(stop+U*6.85,n,.46,2.96)
			elif i==2:
				for j in 3:
					var stop:=p+E*(j-1)*2.20
					window(stop+U*1.17,n,.66,3.23)
					window(stop+U*6.85,n,.54,3.01)
			else:window(p+U*6.85,n,.51,2.93)
		# Close the north wall even when the earlier hall is taken down.
		var seam:=S*.027
		quad(ring[0]+seam,ring[5]+seam,ring[5]+seam+U*11.9,ring[0]+seam+U*11.9,-S,BRICK)
		face(ring[0]+U*11.9,ring[5]+U*11.9,north,-S,BRICK)

	func bell(later:bool)->void:
		var c:=S*14.
		var w:=1.58 if later else 1.15
		var h:=21.16 if later else 18.96
		block(c,w,w,13.8,h,ZINC if later else BROWN)
		block(c,w+.15,w+.15,h-3.22,h-2.92,PALE)
		for n:Vector3 in [S,-S,E,-E]:
			var p:=c+n*w+U*(h-2.62)
			window(p,n,.56,1.27)
			for j in 4:panel(p+n*.092+U*(j*.31+.11),n,.53,.111,BEAM)
		block(c,w+.23,w+.23,h-.30,h,PALE)
		if later:
			tube([Vector4(0.,h,14.,2.05),Vector4(0.,h+.96,14.,1.58),
				Vector4(0.,h+7.32,14.,.12)],SLATE,8)
			pole(c+U*(h+7.32),c+U*(h+8.58),.084,IRON)
			var vane:=c+U*(h+8.12)
			quad(vane-E*.47,vane-U*.28,vane+E*.47,vane+U*.25,S,GOLD)
			face(vane+E*.25,vane+E*.44+U*.55,vane+E*.86+U*.21,S,GOLD)
			face(vane-E*.24,vane-E*.76+U*.42,vane-E*.64-U*.28,S,GOLD)
		else:
			tube([Vector4(0.,h,14.,1.94),Vector4(0.,h+2.72,14.,.12)],ASH,4)
			tube([Vector4(0.,h+2.62,14.,.12),Vector4(0.,h+2.93,14.,.26),Vector4(0.,h+3.2,14.,.06)],GOLD,6)
