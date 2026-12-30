extends RefCounted
## Small, illustrative lots at a quayside. Counts and sizes let a pupil
## compare species. They do not represent historical landings or measures.
const Timber=preload("res://scripts/bakens_06O.gd")

static func build(kind:int)->ArrayMesh:
	var lot:=CatchBox.new()
	lot.crate()
	match kind:
		0,1:lot.silvers(kind==1)
		2,3:lot.flatfish(kind==3)
	return lot.symbol()

class CatchBox:
	extends Timber.Mason
	const HONEY:=Color("d59151")
	const RUST:=Color("ae6639")
	const IRON:=Color("433632")
	const PUPIL:=Color("141f26")
	const PEARL:=Color("ebf1df")
	var centre:=Vector3.ZERO
	var along:=Vector3.RIGHT
	var across:=Vector3.BACK
	var length:=1.

	func crate()->void:
		# Seams between the dark, damp floorboards and handholds at both ends.
		for i in 6:block(S*(i-2.5)*98.,457.,48.,4.,113.,Color("693b26").lightened(.042*(i%2)))
		for side:float in [-1.,1.]:
			var z:=side*307.
			block(S*z,466.,18.,7.,73.,RUST)
			block(S*z,466.,18.,80.,145.,HONEY)
			block(S*z,466.,18.,145.,151.,Color("e5ab69"))
			var x:=side*483.
			block(E*x,17.,325.,7.,74.,Color("bb7340"))
			for j:float in [-1.,1.]:
				block(E*x+S*j*212.,17.,113.,81.,137.,HONEY)
				block(E*415.*j+S*z,22.,23.,0.,156.,Color("96512c"))
				for h:float in [43.,108.]:
					panel(E*415.*j+S*330.*side+U*h,S*side,6.,12.,IRON)
			block(E*x,17.,325.,137.,174.,Color("d79c61"))
			block(E*x,17.,325.,174.,180.,Color("e3b479"))

	func orient(p:Vector3,size:float,angle:float)->void:
		centre=p
		length=size
		along=E*cos(angle)+S*sin(angle)
		across=S*cos(angle)-E*sin(angle)

	func pos(x:float,y:float,z:float)->Vector3:
		return centre+length*(along*x+U*y+across*z)

	func dot_ink(p:Vector3,r:float,ink:Color)->void:
		for i in 7:
			var a:=TAU*i/7.
			var b:=TAU*(i+1)/7.
			face(p+U*r*.14,p+r*(along*sin(a)+across*cos(a)),p+r*(along*sin(b)+across*cos(b)),U,ink)

	func eye(p:Vector3,r:float)->void:
		dot_ink(p,r,Color("f1cd7f"))
		dot_ink(p+U*r*.15+along*r*.12,r*.71,PUPIL)

	func silvers(small:bool)->void:
		var rows:=7 if small else 4
		var cols:=3 if small else 2
		for i in rows:
			for j in cols:
				var k:=i*cols+j
				var x:float=(j-(cols-1)*.5)*(280. if small else 429.)+7.*sin(5.*k)
				var z:float=(i-(rows-1)*.5)*(75. if small else 132.)+5.*cos(2.7*k)
				var size:float=(243. if small else 401.)+14.*cos(k*3.7+.6)
				var yaw:=.13*sin(k*2.29)+(.07 if i%2 else -.06)
				if k%5 in [1,3]:yaw+=PI
				orient(Vector3(x,119.+3.*sin(k*1.7),z),size,yaw)
				silver(small,k)

	func silver(small:bool,k:int)->void:
		# Fish resting on the side. A dark dorsal edge, single dorsal fin,
		# forked tail and pale belly. Anchovies carry a narrow silver band.
		var back:=Color("225e58") if small else Color("28466a")
		var flank:=Color("459a93") if small else Color("78a5bc")
		var mid:=Color("cfdfdc").darkened(.055*(k%3))
		var fin:=back.lightened(.18)
		var swatch:=[back,flank,PEARL if small else mid,flank if small else Color("adc7ce"),PEARL]
		var ratio:=.76 if small else 1.
		var old:=PackedVector3Array()
		for q:Vector3 in [Vector3(-.34,.031,.022),Vector3(-.22,.056,.036),Vector3(.005,.101,.063),Vector3(.232,.109,.068),Vector3(.357,.089,.055),Vector3(.493,.018,.013)]:
			var x:=q.x
			var w:=q.y*ratio
			var h:=q.z
			var bend:=.019*sin(k*1.54)*pow(.51-x,2.)
			var ring:=PackedVector3Array()
			for v:Vector2 in [Vector2(-1.,-.24),Vector2(-.63,.76),Vector2(-.11,1.),Vector2(.23,1.),Vector2(.67,.77),Vector2(1.,-.24)]:
				ring.append(pos(x,h*v.y,bend+w*v.x))
			if not old.is_empty():
				for j in 5:quad(old[j],old[j+1],ring[j+1],ring[j],U,swatch[j])
			old=ring
		var tail:=pos(-.284,.014,.009*sin(k*1.54))
		var notch:=pos(-.442,.013,0.)
		for f:float in [-1.,1.]:
			var corner:=pos(-.498,.01,.114*f*ratio)
			face(tail,notch,corner,U,fin)
			face(tail,corner,pos(-.312,.003,f*.03),U,back)
		face(pos(.105,.016,-.079*ratio),pos(-.113,.023,-.151*ratio),pos(-.073,.024,-.064*ratio),U,back)
		face(pos(.276,.065,.023*ratio),pos(.099,.068,.041*ratio),pos(.17,.048,.085*ratio),U,fin)
		eye(pos(.384,.053,-.01),length*.029)

	func flatfish(plaice:bool)->void:
		orient(Vector3(-50.,120.,-120.),620.,.07)
		flat(plaice,false)
		orient(Vector3(45.,130.,111.),690.,PI+.09)
		flat(plaice,true)

	func flat(plaice:bool,large:bool)->void:
		var hide:=Color("815039") if plaice else Color("686337")
		if large:hide=hide.lightened(.079)
		var rim:=Color("bb8656") if plaice else Color("a39865")
		var pigment:=Color("ff6c1d") if plaice else Color("403f28")
		var width:=1.06 if plaice else .92
		var old:=PackedVector3Array()
		# A long fringe of dorsal and anal fins around the eyed side.
		for v:Vector3 in [Vector3(-.348,.046,.017),Vector3(-.24,.064,.025),Vector3(-.113,.12,.045),Vector3(.042,.158,.053),Vector3(.207,.155,.054),Vector3(.359,.106,.043),Vector3(.463,.051,.027),Vector3(.498,.014,.009)]:
			var w:=v.y*width
			var x:=v.x
			var h:=v.z
			var edge:=w*(1. if x<-.25 or x>.44 else 1.29)
			var ring:=PackedVector3Array([pos(x,.004,-edge-.003),pos(x,.012,-w),pos(x,h*.85,-w*.61),pos(x,h,0.),pos(x,h*.83,w*.61),pos(x,.012,w),pos(x,.004,edge+.003)])
			if not old.is_empty():
				for i in 6:
					var colour:=rim if i in [0,5] else (hide if i in [2,3] else hide.darkened(.13))
					quad(old[i],old[i+1],ring[i+1],ring[i],U,colour)
				for i in [0,5]:
					for r:float in [.25,.67]:
						var from:=old[i].lerp(ring[i],r)+U
						var to:=old[i+1].lerp(ring[i+1],r)+U
						face(from,to,from+along*3.,U,hide)
			old=ring
		quad(pos(-.345,.015,-.045),pos(-.346,.015,.045),pos(-.475,.005,.087),pos(-.475,.005,-.087),U,rim)
		face(pos(-.475,.005,.087),pos(-.475,.005,-.087),pos(-.498,.01,.0),U,hide)
		for p:Vector3 in [Vector3(-.17,.035,.042),Vector3(-.076,.047,-.052),Vector3(.021,.051,.058),Vector3(.09,.055,-.013),Vector3(.164,.047,-.083),Vector3(.225,.047,.072),Vector3(.292,.05,-.024)]:
			dot_ink(pos(p.x,p.y,p.z),length*(.024 if plaice else .016),pigment)
		face(pos(.33,.047,.012),pos(.147,.057,.024),pos(.203,.053,.061),U,rim)
		for s:float in [-1.,1.]:eye(pos(.379+.027*s,.044-.005*s,-.009+.017*s),length*.021)
