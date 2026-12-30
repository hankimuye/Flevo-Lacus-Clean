extends RefCounted
## Reindeer map symbols, facing +X. Scale the antlerless pose to about
## three quarters of the first pose's height to align the shoulders.
const Form=preload("res://scripts/fauna_vorm_06F.gd")

static func build(variant:int=0)->ArrayMesh:
	var reindeer:=Reindeer.new()
	var v:=posmod(variant,3)
	reindeer.coat=Color(["85604a","644939","ad8660"][v])
	reindeer.body(v)
	reindeer.head(v)
	return reindeer.finish()

class Reindeer:
	extends Form.Sculpt
	const RUFF:=Color("e9dbc0")
	const DARK:=Color("372727")
	const HORN:=Color("ebcc98")

	func body(v:int)->void:
		torso([Vector4(-.483,.381,.472,.047),Vector4(-.427,.324,.545,.096),
			Vector4(-.33,.315,.561,.118),Vector4(-.22,.291,.536,.112),
			Vector4(-.07,.272,.544,.12),Vector4(.081,.276,.577,.112),
			Vector4(.185,.319,.528,.086),Vector4(.224,.367,.479,.054)],coat)
		# Contrasting rump, small tail and pale underparts.
		torso([Vector4(-.502,.406,.47,.031),Vector4(-.459,.348,.519,.084),
			Vector4(-.397,.365,.519,.101)],RUFF)
		tube([Vector4(-.46,.49,0.,.023),Vector4(-.514,.449,0.,.034),
			Vector4(-.531,.392,0.,.012)],RUFF,5)
		torso([Vector4(-.315,.31,.378,.051),Vector4(-.109,.261,.356,.097),
			Vector4(.074,.273,.369,.073)],RUFF)
		for s:float in [-1.,1.]:
			var stride:float=s*[.047,-.054,-.031][v]
			leg(s,stride,true)
			leg(s,-stride,false)

	func leg(s:float,stride:float,hind:bool)->void:
		var x:=-.373 if hind else .095
		var knee:=x+.31*stride+(.069 if hind else -.023)
		var hock:=x+.68*stride+(-.042 if hind else .008)
		var foot:=x+stride+(-.024 if hind else .016)
		var z:=s*.068
		tube([Vector4(x,.438,z*.76,.079),Vector4(knee,.286,z,.052),
			Vector4(hock,.161,z,.026),Vector4(foot,.069,z,.019),
			Vector4(foot-.004,.032,z,.023)],coat.darkened(.21),6)
		tube([Vector4(foot,.066,z,.02),Vector4(foot-.004,.029,z,.024)],RUFF,5)
		tube([Vector4(foot-.004,.037,z,.021),Vector4(foot+.008,.012,z,.03),
			Vector4(foot+.011,0.,z,.028)],DARK,5)

	func head(v:int)->void:
		var start:=points.size()
		# The broad pale neck and beard remain visible from a high camera.
		tube([Vector4(.089,.449,0.,.119),Vector4(.187,.52,0.,.113),
			Vector4(.247,.599,0.,.091),Vector4(.315,.672,0.,.064)],RUFF,8)
		tube([Vector4(.299,.634,0.,.061),Vector4(.297,.534,0.,.051),
			Vector4(.228,.387,0.,.012)],RUFF,6)
		torso([Vector4(.274,.65,.722,.036),Vector4(.328,.615,.754,.071),
			Vector4(.408,.6,.733,.067),Vector4(.453,.599,.69,.059),
			Vector4(.54,.557,.646,.045)],coat)
		torso([Vector4(.514,.569,.649,.046),Vector4(.559,.558,.634,.044),
			Vector4(.575,.581,.614,.028)],DARK)
		for s:float in [-1.,1.]:
			tube([Vector4(.329,.719,.042*s,.021),Vector4(.283,.738,.098*s,.032),
				Vector4(.255,.765,.133*s,.006)],coat.darkened(.25),5)
			face(Vector3(.329,.714,.061*s),Vector3(.302,.759,.093*s),
				Vector3(.273,.756,.128*s),Vector3.RIGHT,RUFF)
			var eye:=Vector3(.414,.69,.064*s)
			face(eye+Vector3(-.016,.005,0.),eye+Vector3(.016,.006,0.),
				eye+Vector3(.005,-.017,.003*s),Vector3.BACK*s,DARK)
			if v!=2:antler(s,v)
		if v==1:
			var pivot:=Vector3(.088,.46,0.)
			for i in range(start,points.size()):
				points[i]=pivot+(points[i]-pivot).rotated(Vector3.BACK,-.14)

	func antler(s:float,v:int)->void:
		var z:=s*(.201 if v==0 else .163)
		# Swept main beam, crown tines, then the forward palm over the brow.
		tube([Vector4(.368,.721,.034*s,.026),Vector4(.332,.802,.089*s,.023),
			Vector4(.197,.828,z*.86,.024),Vector4(.123,.866,z,.021),
			Vector4(.103,.936,z,.019),Vector4(.116,.997,z*.97,.006)],HORN,5)
		tube([Vector4(.106,.928,z,.020),Vector4(.163,.966,z*.92,.015),
			Vector4(.203,.992,z*.89,.005)],HORN,4)
		tube([Vector4(.191,.826,z*.86,.019),Vector4(.244,.878,z*.88,.016),
			Vector4(.302,.913,z*.75,.005)],HORN,4)
		if s>0.:
			tube([Vector4(.332,.796,.081,.021),Vector4(.446,.8,.046,.029),
				Vector4(.508,.842,.015,.008)],HORN,5)
			tube([Vector4(.442,.807,.044,.021),Vector4(.444,.857,.028,.005)],HORN,4)
