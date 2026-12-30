extends RefCounted
## Symbols for the abbey register. No imagery taken from a modern coin or seal.
const People=preload("res://scripts/mensen_06G.gd")
const Form=preload("res://scripts/fauna_vorm_06F.gd")
const WOOD:=Color("895036")
const EDGE:=Color("d39958")
const OCHRE:=Color("d7aa5c")
const WAX:=Color("962e22")
const BLACK:=Color("3d3030")
const BLUE:=Color("255469")

class Kit:
	extends People.Figure
	func rod(a:Vector3,b:Vector3,r:float,c:Color,sides:int=6)->void:
		tube([Vector4(a.x,a.y,a.z,r),Vector4(b.x,b.y,b.z,r)],c,sides)
	func box(center:Vector3,size:Vector3,c:Color)->void:
		for i in 3:
			var u:=Vector3.ZERO
			var v:=Vector3.ZERO
			var out:=Vector3.ZERO
			u[(i+1)%3]=size[(i+1)%3]*.5
			v[(i+2)%3]=size[(i+2)%3]*.5
			out[i]=size[i]*.5
			for side in [-1.,1.]:
				var p:Vector3=center+out*side
				face(p-u-v,p+u-v,p+u+v,side*out,c)
				face(p-u-v,p+u+v,p-u+v,side*out,c)
	func coin(x:float,y:float,z:float)->void:
		rod(Vector3(x,y,z),Vector3(x,y+.013,z),.042,Color("e7edef"),12)
		rod(Vector3(x-.021,y+.014,z),Vector3(x+.021,y+.014,z),.004,Color("9a9ea4"),4)
		rod(Vector3(x,y+.014,z-.021),Vector3(x,y+.014,z+.021),.004,Color("9a9ea4"),4)
	func bench(w:float,d:float,h:float)->void:
		for a in [-1.,1.]:
			for b in [-1.,1.]:
				box(Vector3(a*w*.39,h*.48,b*d*.37),Vector3(.059,h*.96,.059),WOOD)
			box(Vector3(a*w*.39,h-.095,0),Vector3(.075,.083,d*.93),WOOD)
		for j in 3:
			box(Vector3(0,h-.026,(j-1)*d/3.),Vector3(w,.052,d/3.-.006),EDGE.lightened(.055*j))
	func jug(x:float,z:float)->void:
		var clay:=Color("ae6238")
		form([Vector4(x,0.,.096,.096),Vector4(x,.052,.147,.147),Vector4(x,.238,.176,.176),
			Vector4(x,.286,.134,.134),Vector4(x,.312,.093,.093),Vector4(x,.344,.097,.097)],clay,z,10)
		form([Vector4(x,.324,.111,.111),Vector4(x,.353,.112,.112)],Color("dda55e"),z,10)
		rod(Vector3(x,.353,z),Vector3(x,.362,z),.083,Color("ffe59c"),10)
		tube([Vector4(x+.09,.31,z,.022),Vector4(x+.192,.29,z,.027),Vector4(x+.222,.212,z,.024),Vector4(x+.16,.155,z,.022)],clay)
	func sack(x:float,z:float,h:float)->void:
		var linen:=Color("bf9d64")
		form([Vector4(x,0.,.134,.137),Vector4(x,h*.18,.173,.161),Vector4(x,h*.77,.161,.154),
			Vector4(x+.03,h*.9,.055,.055),Vector4(x+.029,h,.092,.101)],linen,z,9)
		rod(Vector3(x+.03,h*.87,z),Vector3(x+.03,h*.92,z),.069,WOOD)

static func boots()->ArrayMesh:
	var s:=Kit.new()
	s.bench(1.93,.79,.296)
	# Four pairs in front and three behind. Pointed toes and a low cuff.
	for i in 7:
		var x:float=(i-1.5)*.469 if i<4 else (i-5)*.469
		var z:=.193 if i<4 else -.184
		var hide:=Color("713722") if i%2 else Color("9a4b2d")
		for side in [1.,-1.]:
			var u:float=x+side*.106
			var first:=s.points.size()
			s.form([Vector4(.0,.298,.064,.154),Vector4(.012,.322,.068,.174),
				Vector4(-.022,.366,.064,.132),Vector4(-.049,.407,.056,.079)],hide)
			s.form([Vector4(-.062,.385,.059,.073),Vector4(-.062,.453,.062,.066)],hide)
			s.rod(Vector3(0.,.453,-.062),Vector3(0.,.457,-.062),.046,BLACK,8)
			s.rod(Vector3(-.047,.38,.042),Vector3(.047,.38,.042),.008,OCHRE)
			for j in range(first,s.points.size()):
				s.points[j]=s.points[j].rotated(Vector3.UP,.62)+Vector3(u,0.,z)
	return s.mesh()

static func stores()->ArrayMesh:
	var s:=Kit.new()
	for i in 4:s.jug((i%2)*.49-.24,.21-(i/2)*.411)
	for i in 3:s.sack(-.45+i*.407,-.566,.57+.109*sin(i*2.))
	return s.mesh()

static func money()->ArrayMesh:
	var s:=Kit.new()
	s.bench(.72,1.112,.423)
	for i in 5:
		for j in 1+i%3:s.coin(-.215+.11*i,.424+.014*j,.237+.057*cos(i*3.))
	s.box(Vector3(.05,.434,-.303),Vector3(.32,.016,.321),Color("f3d797"))
	for i in 4:s.box(Vector3(.048,.444,-.376+i*.04),Vector3(.234-.032*(i%2),.003,.011),WOOD)
	s.rod(Vector3(.118,.444,-.202),Vector3(.118,.467,-.202),.052,WAX,10)
	return s.mesh()

static func pouch()->ArrayMesh:
	var s:=Kit.new()
	s.form([Vector4(0.,-.14,.073,.071),Vector4(.0,-.083,.109,.117),Vector4(.0,.014,.066,.074),
		Vector4(.0,.034,.044,.043),Vector4(.0,.076,.085,.086)],Color("a8522c"))
	s.rod(Vector3(0,.009,0),Vector3(0,.032,0),.061,OCHRE,9)
	for j in 3:s.coin(.03*cos(j*2.),.077+j*.006,.029*sin(j*2.))
	return s.mesh()

static func torso(visitor:bool)->ArrayMesh:
	var s:=Kit.new()
	var cloth:=BLACK if visitor else BLUE
	s.skin=Color("da9e75") if visitor else Color("bd7853")
	s.hair=Color("594134") if visitor else Color("723421")
	s.form([Vector4(0.,.235 if visitor else .338,.151,.184),Vector4(0.,.511,.112,.147),Vector4(0.,.72,.122,.174),Vector4(.0,.786,.074,.096)],cloth)
	s.form([Vector4(0.,.5,.123,.163),Vector4(0.,.532,.119,.156)],WOOD)
	s.box(Vector3(.122,.516,.0),Vector3(.016,.036,.056),OCHRE)
	s.form([Vector4(0.,.647,.164,.198),Vector4(-.004,.777,.123,.192),Vector4(.0,.83,.092,.11)],Color("5d4740") if visitor else Color("487989"))
	s.form([Vector4(.02,.792,.058,.051),Vector4(.02,.875,.059,.05)],s.skin)
	s.head(.021,.812,1)
	if visitor:
		s.form([Vector4(-.116,.643,.061,.089),Vector4(-.141,.826,.098,.123),Vector4(-.08,.846,.069,.103)],BLACK)
		s.form([Vector4(.018,.932,.105,.103),Vector4(.018,.982,.094,.094),Vector4(.018,1.004,.048,.064)],Color("4a3734"))
		s.rod(Vector3(.139,.702,0),Vector3(.17,.704,0),.023,OCHRE)
	else:
		s.form([Vector4(.017,.919,.114,.107),Vector4(.01,.958,.119,.119),Vector4(-.013,1.013,.062,.087)],Color("ad4327"))
	return s.mesh()

static func leg()->ArrayMesh:
	var s:=Kit.new()
	s.tube([Vector4(.0,.0,0.,.061),Vector4(.017,-.202,0.,.05),Vector4(.0,-.402,0.,.037)],Color("513d31"))
	s.form([Vector4(.028,-.45,.091,.046),Vector4(.034,-.409,.093,.052),Vector4(.0,-.373,.061,.047)],Color("482719"))
	return s.mesh()

static func sleeve(visitor:bool)->ArrayMesh:
	var s:=Kit.new()
	s.rod(Vector3.ZERO,Vector3(.30,0,0),.052,BLACK if visitor else BLUE)
	s.rod(Vector3(.26,0,0),Vector3(.296,0,0),.056,Color("836347") if visitor else Color("76a8a7"))
	return s.mesh()

static func hand()->ArrayMesh:
	var s:=Kit.new()
	s.rod(Vector3(-.047,0.,0.),Vector3(.047,.0,.0),.043,Color("e4a374"))
	return s.mesh()

static func pier()->ArrayMesh:
	var s:=Kit.new()
	# Coordinates relative to a landing on the west bank, in display metres.
	for i in 28:
		var x:=i*25.+12.5
		s.box(Vector3(x,72.,sin(7.*i)*1.17),Vector3(24.,8.,113.+cos(i*2.)*4.),EDGE.darkened(.22+.08*cos(i*4.)))
	for side in [-1.,1.]:
		s.box(Vector3(350.,62.,side*39.),Vector3(694.,12.,11.),WOOD)
		for i in 5:
			if i==0 and side>0.:continue
			var x:=21.+140.*i
			s.rod(Vector3(x,-3.,side*51.),Vector3(x,100.,side*51.),8.,WOOD)
			s.rod(Vector3(x,94.,side*51.),Vector3(x,101.,side*51.),8.15,EDGE)
	return s.mesh()

static func plank()->ArrayMesh:
	var s:=Kit.new()
	for i in 3:s.box(Vector3((i-1)*17.,-3.,-.5),Vector3(16.,6.,1.),EDGE.darkened(.12*i))
	return s.mesh()
