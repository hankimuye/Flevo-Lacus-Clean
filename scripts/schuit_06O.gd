extends RefCounted
## Open rowing boat in the local Urk scene, bow +X and water at Y=0.
## Illustrative transport. The hull is .205 by .068, excluding the oars.
const Hut=preload("res://scripts/hut_06G.gd")
const People=preload("res://scripts/mensen_06G.gd")

static func build()->ArrayMesh:
	var s:=Boat.new()
	s.hull()
	s.seat(-1.17,.46,false)
	s.seat(.40,.59,true)
	for side:float in [-1.,1.]:s.oar(side)
	for i in s.points.size():s.points[i]*=.05
	return s.mesh()

class Boat:
	extends Hut.Builder
	const OAK:=Color("885134")
	const LARCH:=Color("b47a49")
	const RIM:=Color("ce9760")
	const TAR:=Color("462d24")
	const HAND:=Vector3(-.11,.603,.091)

	func hull()->void:
		# Sheer, beam, freeboard and keel end. A broad transom aft,
		# narrowing to the raked stem in front of the rower.
		var stations:Array[Vector4]=[
			Vector4(-2.05,.34,.415,-1.89),Vector4(-1.70,.48,.37,-1.61),
			Vector4(-1.17,.58,.345,-1.14),Vector4(-.59,.66,.326,-.58),
			Vector4(.12,.68,.32,.12),Vector4(.60,.68,.326,.60),
			Vector4(1.12,.59,.35,1.07),Vector4(1.56,.42,.399,1.46),
			Vector4(1.88,.20,.457,1.68),Vector4(2.05,.018,.504,1.78)]
		var wood:=[TAR,BARK,OAK,LARCH,TAR,RIM,OAK,Color("775039")]
		for side:float in [-1.,1.]:
			var prev:=PackedVector3Array()
			for q in stations:
				var x:=q.x
				var w:=q.y*side
				var h:=q.z
				var row:=PackedVector3Array([Vector3(q.w,-.15,0.),
					Vector3(q.w,-.122,w*.57),Vector3(lerpf(q.w,x,.44),.012,w*.82),
					Vector3(lerpf(q.w,x,.72),h*.52,w*.945),
					Vector3(x,h-.046,w),Vector3(x,h,w),Vector3(x,h,w*.91),
					Vector3(lerpf(q.w,x,.5),.019,w*.73),Vector3(lerpf(q.w,x,.5),.019,0.)])
				if not prev.is_empty():
					for i in wood.size():
						var out:=Vector3.BACK*side if i<5 else Vector3.UP
						if i==6:out=Vector3.FORWARD*side
						quad(prev[i],prev[i+1],row[i+1],row[i],out,wood[i])
				# Close each end across the planking, including the top edge.
				if absf(x)>2.:
					var n:=Vector3.RIGHT*signf(x)
					var mid:=Vector3(1.,1.,0.)
					face(row[0],row[1],row[1]*mid,n,TAR)
					for i in range(1,5):
						quad(row[i],row[i+1],row[i+1]*mid,row[i]*mid,n,wood[i])
				elif absf(x)>.5:
					pole(row[7],row[6],.024,LARCH)
				prev=row

	func seat(x:float,w:float,rowing:bool)->void:
		var a:=Vector3(x-.133,.265,-w)
		var b:=a+Vector3.BACK*(2.*w)
		var span:=Vector3.RIGHT*.266
		var lip:=Vector3.DOWN*.052
		quad(a,b,b+span,a+span,Vector3.UP,RIM)
		quad(a,b,b+lip,a+lip,Vector3.LEFT,OAK)
		quad(a+span,b+span,b+span+lip,a+span+lip,Vector3.RIGHT,OAK)
		var person:=People.Figure.new()
		person.coat=Color("49666b") if rowing else Color("884634")
		person.hair=Color("543426")
		person.skin=Color("cc9165")
		var lean:=.055 if rowing else .012
		person.form([Vector4(0.,0.,.10,.14),Vector4(.012,.14,.095,.125),
			Vector4(lean,.296,.099,.159),Vector4(lean,.341,.063,.087)],person.coat)
		person.head(lean+.026,.337,1 if rowing else 0)
		person.form([Vector4(lean+.02,.443,.102,.096),Vector4(lean+.017,.504,.093,.09),
			Vector4(lean-.018,.55,.058,.06)],Color("743728") if rowing else Color("d0bc94"))
		# Rotate the rower to face aft. The passenger looks ahead.
		var turn:=Basis(Vector3.UP,PI if rowing else 0.)
		for p in person.points:points.append(Vector3(x,.26,0.)+turn*p*1.62)
		colours.append_array(person.colours)
		var f:=-1. if rowing else 1.
		for side:float in [-1.,1.]:
			var z:=.135*side
			var foot:=Vector3(x+f*.422,.078,z)
			tube([Vector4(x,.331,z,.096),Vector4(x+f*.35,.354,z,.084),
				Vector4(foot.x,foot.y,z,.059)],Color("64412d"),6)
			pole(foot,foot+Vector3.RIGHT*f*.143,.057,TAR)
			var grip:=HAND*Vector3(1.,1.,side) if rowing else Vector3(x+.338,.455,z)
			var elbow:=Vector4(x+f*(.296 if rowing else .114),.553,side*.283,.071)
			tube([Vector4(x+lean*f*1.62,.734,.198*side,.09),elbow,
				Vector4(grip.x-f*.071,grip.y,grip.z,.064)],person.coat,6)
			pole(grip-Vector3.RIGHT*f*.085,grip+Vector3.RIGHT*f*.038,.065,person.skin)

	func oar(side:float)->void:
		var hand:=HAND*Vector3(1.,1.,side)
		var pin:=Vector3(.15,.389,.65*side)
		var shaft:=(pin-hand).normalized()
		for dx:float in [-.054,.054]:
			var base:=pin+Vector3(dx,-.08,0.)
			pole(base,base+Vector3.UP*.142,.022,BARK)
		pole(hand-shaft*.073,hand+shaft*1.51,.036,RIM)
		# A blade edge enters the water while the handle remains in hand.
		var edge:=shaft.cross(Vector3.UP).normalized().rotated(shaft,.85)
		var thin:=shaft.cross(edge)*.015
		var prev:=PackedVector3Array()
		for q:Vector2 in [Vector2(1.47,.031),Vector2(1.61,.092),Vector2(1.94,.103),Vector2(1.99,.075)]:
			var p:=hand+shaft*q.x
			var row:=PackedVector3Array([p+edge*q.y,p+thin,p-edge*q.y,p-thin])
			if not prev.is_empty():join(prev,row,p,LARCH)
			prev=row
		quad(prev[0],prev[1],prev[2],prev[3],shaft,OAK)
