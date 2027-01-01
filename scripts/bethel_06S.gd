extends RefCounted
## The north front faces local -Z. Place at (118.76, 99.78), yaw -.284.
## The later gable centres (124.25,81.01) and (116.44,107.75) and the
## chamfered rear follow data_building_roof_coverage_2027/vertices_base.f32.
## The form of the disappeared hall and first turret is illustrative.
## https://www.gku-pkn.nl/kerkgebouwen-gku/bethelkerk/
## https://monumentenregister.cultureelerfgoed.nl/monumenten/515906
## https://www.flevolanderfgoed.nl/home/erfgoed/noordoostpolder-2/urk-3/bethelkerk.html
## https://www.flevolanderfgoed.nl/home/kunst/noordoostpolder/urk/de-wonderbare-visvangst.html
## Ornament and the colours of the glazing are simplified for the map.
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

	const STONE:=Color("c4bcb2")
	const ENAMEL:=Color("22372f")
	const REVEAL:=Color("6d3d2c")

	# Two curved halves, a forked mullion and light stones at the spring
	# and apex of each lancet. Flat tracery shares the shell's draw call.
	func window(p:Vector3,n:Vector3,w:float,h:float)->void:
		var d:=n.cross(U)
		var a:=p+n*.054
		var b:=a+U*h
		var trim:=clampf(.13*w,.089,.15)
		panel(a,n,w,h,GLASS)
		panel(a+n*.032,n,trim*.42,h+w*1.30,STONE)
		for y:float in [.33,.66,1.]:
			panel(a+U*h*y+n*.026,n,w,.066,ZINC)
		for side:float in [-1.,1.]:
			var r:=d*side
			panel(a+r*(w+trim*.5),n,trim*.5,h,STONE)
			var last:=b+r*w
			var edge:=last+r*trim
			for i in 4:
				var u:float=(i+1)*.25
				var shape:=r*(1.-u*u)+U*u*(1.9-.60*u)
				var arc:=b+shape*w
				var border:=b+shape*(w+trim)
				face(b,last,arc,n,GLASS.lightened(.1))
				quad(last,edge,border,arc,n,PALE if i in [0,3] else STONE)
				last=arc
				edge=border
			var fork:=b+n*.044-U*.22*w
			var tip:=fork+r*(w*.72)+U*w*1.02
			quad(fork-U*trim,fork,tip,tip-U*trim,n,STONE)
			panel(b+r*(w+trim*.5)+n*.023-U*.12,n,trim*1.23,.25,PALE)
		panel(p+n*.085-U*.18,n,w+.23,.18,STONE)

	func doors(p:Vector3,n:Vector3,transom:=false)->void:
		var d:=n.cross(U)
		var height:=4.36 if transom else 3.42
		panel(p+n*.072,n,1.19,height,PALE)
		panel(p+n*.114,n,1.03,3.24,IRON)
		for side:float in [-1.,1.]:
			var c:=p+d*.5*side+n*.16
			panel(c,n,.46,3.19,ENAMEL)
			for y:float in [.6,2.66]:panel(c+n*.027+U*y,n,.42,.085,SHADE)
			panel(c+n*.041-d*.34*side+U*1.34,n,.048,.29,GOLD)
		if transom:
			for i in 6:
				for j in 2:
					panel(p+n*.12+d*(i-2.5)*.341+U*(3.34+j*.464),n,.134,.37,GLASS)
		panel(p+n*.145+U*height,n,1.38,.23,LIMESTONE)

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
			# Slight tonal variations suggest overlapping courses from above.
			for i in 12:
				var a:=edge.lerp(ridge,i/12.)
				var b:=edge.lerp(ridge,(i+1)/12.)
				for j in 7:
					var v:=S*z*(j*2./7.-1.)
					var t:=v+S*z*2./7.
					quad(a+v,a+t,b+t,b+v,U,roof.lightened((i%2)*.034+((i*3+j*5)%7)*.004))
			quad(edge-S*z,edge+S*z,edge+S*z-U*.22,edge-S*z-U*.22,dx,BEAM)
			for dir:float in [-1.,1.]:
				var outside:=S*(z+.05)*dir
				var p:=edge+outside
				var q:=ridge+outside
				quad(p-U*.39,q-U*.39,q+U*.14,p+U*.14,outside,STONE)
				pole(p+U*.14,q+U*.14,.13,LIMESTONE)
			block(c+E*side*x,.16,z,eave-.46,eave-.12,LIMESTONE)
		pole(ridge-S*z,ridge+S*z,.16,roof.lightened(.24))

	func first_hall()->void:
		shell(5.92,-6.9,8.,7.12,11.96,BRICK,SLATE)
		doors(-S*7.+U*.08,-S)
		for side:float in [-1.,1.]:
			var n:=E*side
			window(n*3.39-S*6.90+U*1.37,-S,.72,3.41)
			window(n*3.39+S*8.+U*1.37,S,.72,3.41)
			for i in 4:window(n*5.92+S*(-5.12+i*3.74)+U*1.37,n,.77,3.73)
		panel(-S*6.94+U*6.,-S,.8,.53,LIMESTONE)

	# The round window replaced the three tall openings in 1951.
	func wheel(p:Vector3)->void:
		var glass:=[Color("43859a"),Color("355d82"),Color("bf8741")]
		for i in 24:
			var d:=E*cos(TAU*i/24.)+U*sin(TAU*i/24.)
			var f:=E*cos(TAU*(i+1)/24.)+U*sin(TAU*(i+1)/24.)
			face(p,p+d*.73,p+f*.73,-S,glass[2])
			quad(p+d*.73,p+f*.73,p+f*.86,p+d*.86,-S,IRON)
			quad(p+d*.86,p+f*.86,p+f*2.03,p+d*2.03,-S,glass[(i>>1)%2])
			quad(p+d*2.03,p+f*2.03,p+f*2.24,p+d*2.24,-S,glass[1+i%2])
			quad(p+d*2.24,p+f*2.24,p+f*2.38,p+d*2.38,-S,IRON)
			quad(p+d*2.38,p+f*2.38,p+f*2.56,p+d*2.56,-S,STONE)
			if i%2==0:
				var spoke:=p-S*.045
				var t:=d.cross(S)*.061
				quad(spoke-t,spoke+t,spoke+d*2.25+t,spoke+d*2.25-t,-S,IRON)
			if i%6==0:
				var k:=p+d*2.57-S*.07
				panel(k-U*.21,-S,.24,.42,PALE)

	func frieze(p:Vector3,n:Vector3,w:float,count:int)->void:
		var step:=n.cross(U)*w/count
		panel(p,n,w,.26,REVEAL)
		for i in count:
			var base:=p+step*(2*i-count+1)+n*.03
			face(base-step,base+step,base+U*.26,n,BRICK)

	func vent(p:Vector3,n:Vector3)->void:
		var d:=n.cross(U)
		for i in 8:
			var a:=d*cos(TAU*i/8.)+U*sin(TAU*i/8.)
			var b:=d*cos(TAU*(i+1)/8.)+U*sin(TAU*(i+1)/8.)
			face(p,p+a*.32,p+b*.32,n,REVEAL)
			quad(p+a*.32,p+b*.32,p+b*.42,p+a*.42,n,BRICK)

	func large_hall(round_light:bool)->void:
		shell(10.25,-19.59,8.,12.83,19.16,BROWN,ASH)
		var front:=-S*19.64
		frieze(front+U*5.49,-S,9.44,36)
		frieze(front+U*12.89-S*.03,-S,9.44,36)
		panel(front+U*5.75,-S,9.44,.14,STONE)
		panel(S*8.08+U*16.58,S,.48,.89,GLASS)
		panel(S*8.12+U*17.47,S,.6,.16,STONE)
		for x:float in [-7.07,0.,7.07]:
			doors(front+E*x+U*.12,-S)
			block(front+E*x,1.39,.47,0.,.14,STONE)
		for side:float in [-1.,1.]:
			var n:=E*side
			for i in 6:
				var z:float=-17.19+i*4.55
				window(n*10.25+S*z+U*2.76,n,1.11,6.91)
				vent(n*10.30+S*z+U*1.45,n)
				frieze(n*10.30+S*z+U*2.15,n,1.95,8)
				frieze(n*10.30+S*z+U*11.88,n,1.95,8)
			for i in 7:
				var pier:=n*10.23+S*(-19.38+i*4.535)
				block(pier,.31,.37,.25,12.46,BRICK)
				block(pier,.39,.41,11.93,12.22,STONE)
				block(pier,.36,.41,.25,1.02,FOOT)
			var corner:=front+n*9.73
			block(corner,.51,.26,.55,13.12,BRICK)
			block(corner,.58,.31,12.86,13.25,PALE)
			for i in 3:
				var small:=front+n*(5.86+1.2*i)+U*6.73
				panel(small-S*.06,-S,.45,1.73,LIMESTONE)
				panel(small-S*.10+U*.09,-S,.35,1.54,GLASS)
				panel(small-S*.13+U*1.11,-S,.35,.08,STONE)
			for i in 5:
				for gable in [front,S*8.]:
					var ornament:Vector3=gable+n*(1.89+i*1.46)+U*(16.89-i*.86)+S*signf(gable.z)*.06
					var out:=S*signf(gable.z)
					panel(ornament-U*.44,out,.13,.88,BRICK.lightened(.22))
					panel(ornament-U*.13,out,.41,.26,BRICK.lightened(.22))
			window(S*8.+n*8.02+U*2.73,S,1.05,6.95)
			block(-S*5.79+n*10.28,.19,13.77,2.42,2.66,STONE)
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
			pole(aa,bb,.15,STONE)
			if i!=0:pole(aa,ridge,.10,SLATE.lightened(.26))
			face(aa,bb,ridge,U,SLATE)
			if i==0 or i==4:
				face(aa if i==0 else bb,ridge,north,U,SLATE)
				if i==0:
					# Plastered lower bays and gridded transom on the east.
					panel(n*5.81+S*11.55+U*.62,n,3.54,5.01,Color("eedbc4"))
					doors(n*5.79+S*16.28+U*.095,n,true)
					for z:float in [10.26,14.99]:block(n*5.8+S*z,.17,.13,.34,11.57,BROWN)
					for z:float in [9.18,11.54,13.71]:window(S*z+n*5.79+U*1.31,n,.74,2.65)
					for z:float in [9.18,11.05,12.07,13.2,14.22]:window(S*z+n*5.79+U*6.85,n,.38,2.96)
				else:
					for j in 4:
						var stop:=S*(9.41+2.11*j)+n*5.79
						window(stop+U*1.17,n,.49,3.19)
						window(stop+U*6.85,n,.46,2.96)
			elif i==2:
				for j in 3:
					var stop:=p+E*(j-1)*2.20
					window(stop+U*1.17,n,.66,3.23)
					window(stop+U*6.85,n,.54,3.01)
			else:
				window(p+U*6.85,n,.51,2.93)
				var corner:=Vector3(signf(a.x)*5.79,4.27,19.56)
				face(a+U*5.62,b+U*5.62,corner,U,PALE)
				for tip in [a,b]:
					var foot:=corner-U*4.27
					quad(tip,foot,foot+U*.62,tip+U*.62,n,FOOT)
					quad(tip+U*.62,foot+U*.62,corner,tip+U*5.62,n,BRICK)
		pole(ridge,north,.13,SLATE.lightened(.26))
		# Close the north wall even when the earlier hall is taken down.
		var seam:=S*.027
		quad(ring[0]+seam,ring[5]+seam,ring[5]+seam+U*11.9,ring[0]+seam+U*11.9,-S,BRICK)
		face(ring[0]+U*11.9,ring[5]+U*11.9,north,-S,BRICK)

	func bell(later:bool)->void:
		var c:=S*14.
		var w:=1.58 if later else 1.15
		var h:=21.16 if later else 18.96
		var skin:=ZINC if later else BROWN
		block(c,w,w,13.8,h,skin)
		block(c,w+.15,w+.15,h-3.22,h-2.92,STONE)
		for n:Vector3 in [S,-S,E,-E]:
			var p:=c+n*w+U*(h-2.62)
			var d:=n.cross(U)
			if later:
				var arch_base:=p+U*1.88+n*.046
				var top:=arch_base+U*.76
				panel(p+n*.046,n,.89,1.88,IRON)
				face(arch_base+d*.89,arch_base-d*.89,top,n,IRON)
				for side:float in [-1.,1.]:
					var edge:=arch_base+d*side*.89
					face(edge,edge+U*.36,top,n,IRON)
					panel(p+n*.06+d*side*1.29,n,.093,2.42,STONE)
					var lip:=c+n*(w+.16)+U*(h-.26)+d*w*side
					var peak:=c+n*(w+.16)+U*(h+.74)
					face(lip,peak,peak-U*1.0,n,skin)
					quad(lip,peak,peak-n*.3,lip-n*.3,U,skin)
					pole(lip,peak,.144,STONE)
				for j in 5:panel(p+n*.092+U*(j*.365+.11),n,.86,.145,FOOT)
			else:
				window(p,n,.56,1.27)
				for j in 4:panel(p+n*.092+U*(j*.31+.11),n,.53,.111,BEAM)
		if later:
			# Eight slim lead seams follow the steep spire up to the vane.
			tube([Vector4(0.,h-.08,14.,2.05),Vector4(0.,h+.96,14.,1.58),
				Vector4(0.,h+7.32,14.,.12)],SLATE,8)
			for i in 8:
				var d:=E*cos(TAU*i/8.)+S*sin(TAU*i/8.)
				pole(c+U*(h+.96)+d*1.58,c+U*(h+7.32)+d*.12,.051,ZINC)
			pole(c+U*(h+7.32),c+U*(h+8.58),.084,IRON)
			var vane:=c+U*(h+8.12)
			quad(vane-E*.47,vane-U*.28,vane+E*.47,vane+U*.25,S,GOLD)
			face(vane+E*.25,vane+E*.44+U*.55,vane+E*.86+U*.21,S,GOLD)
			face(vane-E*.24,vane-E*.76+U*.42,vane-E*.64-U*.28,S,GOLD)
		else:
			block(c,w+.23,w+.23,h-.30,h,PALE)
			for n:Vector3 in [S,-S,E,-E]:
				var side:=n.cross(U)*(w+.25)
				var edge:=c+n*(w+.25)+U*h
				face(edge-side,edge+side,c+U*(h+2.72),n,ASH)
			tube([Vector4(0.,h+2.62,14.,.12),Vector4(0.,h+2.93,14.,.26),Vector4(0.,h+3.2,14.,.06)],GOLD,6)
