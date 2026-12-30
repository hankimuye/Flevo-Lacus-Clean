extends RefCounted
## A possible team for the ard marks at Schokland. The woodwork, yoke
## and use of draft animals illustrate a technique, not excavated gear.
## Both parts face +X, share one origin and require the same transform.
const Stock=preload("res://scripts/vee_06H.gd")
const People=preload("res://scripts/mensen_06G.gd")
const Form=preload("res://scripts/fauna_vorm_06F.gd")
const OX_X:=1.066
const OX_Z:=.328
const YOKE_X:=OX_X+.314

static func build(animals:bool)->ArrayMesh:
	if animals:
		var pair:=Form.Sculpt.new()
		for side:float in [-1.,1.]:
			var ox:=Stock.Stock.new()
			ox.cattle(false)
			for i in ox.points.size():
				var p:=ox.points[i]
				p.z*=side
				pair.points.append(p+Vector3(OX_X,0.,OX_Z*side))
				var colour:=ox.colours[i]
				if side<0.:colour*=Color(.78,.69,.63)
				pair.colours.append(colour)
		return pair.mesh()
	var guide:=Ploughman.new()
	guide.walk()
	guide.ard()
	guide.yoke()
	return guide.mesh()

class Ploughman:
	extends People.Figure
	const WOOD:=Color("ad6d36")
	const CUT:=Color("ddaa60")
	const HIDE:=Color("713a1d")

	func walk()->void:
		skin=Color("c27e4f")
		hair=Color("34241b")
		coat=Color("e2ad62")
		# A braced stride with one leg trailing, hands gripping the stilt.
		for s:float in [-1.,1.]:
			var foot:=.159*s
			var z:=.083*s
			form([Vector4(foot+.026,0.,.079,.041),Vector4(foot+.027,.031,.077,.042),
				Vector4(foot,.069,.043,.039)],LEATHER,z)
			tube([Vector4(foot,.04,z,.037),Vector4(foot*.61+.063,.246,z,.05),
				Vector4(0.,.462,z,.067)],Color("825233"))
			var hand:=Vector4(.302-.025*s,.57+.045*s,.043*s,.043)
			var elbow:=Vector4(.147,.572+.026*s,.168*s,.044)
			tube([Vector4(.087,.715,s*.118,.06),elbow],coat)
			tube([elbow,elbow.lerp(hand,.81),hand],skin)
		form([Vector4(0.,.365,.143,.175),Vector4(.022,.55,.114,.13),
			Vector4(.087,.704,.113,.163),Vector4(.107,.761,.069,.087)],coat)
		form([Vector4(.013,.52,.123,.14),Vector4(.023,.561,.124,.144)],LEATHER)
		form([Vector4(.117,.751,.06,.062),Vector4(.141,.821,.053,.056)],skin)
		head(.16,.78,2)
		for i in points.size():points[i].x-=1.61

	func ard()->void:
		# A curved beam and forward-pointing wooden share, without a
		# mouldboard. The tip meets the same ground plane as the hooves.
		tube([Vector4(-1.095,.126,0.,.074),Vector4(-1.015,.247,0.,.071),
			Vector4(-.737,.392,0.,.065),Vector4(-.116,.526,0.,.053),
			Vector4(.89,.664,0.,.045),Vector4(YOKE_X+.15,.721,0.,.041)],WOOD,7)
		var share:=points.size()
		tube([Vector4(-1.15,.18,0.,.067),Vector4(-1.018,.102,0.,.064),
			Vector4(-.792,.054,0.,.043),Vector4(-.697,.013,0.,.013)],CUT)
		for i in range(share,points.size()):
			if points[i].y<.006:points[i].y=0.
		tube([Vector4(-1.085,.137,0.,.048),Vector4(-1.19,.353,0.,.036),
			Vector4(-1.367,.687,0.,.026)],WOOD)
		for i in 3:
			var x:=-1.071+.021*i
			var h:=.157+.029*i
			tube([Vector4(x,h,-.073,.016),Vector4(x+.017,h+.015,0.,.018),
				Vector4(x,h,.073,.016)],HIDE,5)

	func yoke()->void:
		# The beam is lashed below the crossbar at the centre. Two
		# shallow saddles with loops straddle the necks just ahead of
		# the withers, leaving both animals' legs free.
		for s:float in [-1.,1.]:
			var z:=s*OX_Z
			tube([Vector4(YOKE_X,.766,0.,.062),Vector4(YOKE_X,.737,.18*s,.054),
				Vector4(YOKE_X,.765,z,.059),Vector4(YOKE_X,.732,.486*s,.052),
				Vector4(YOKE_X,.744,.582*s,.043)],CUT,7)
			tube([Vector4(YOKE_X,.769,z-.135,.019),Vector4(YOKE_X,.505,z-.124,.016),
				Vector4(YOKE_X,.366,z-.069,.016),Vector4(YOKE_X,.347,z+.071,.016),
				Vector4(YOKE_X,.516,z+.129,.016),Vector4(YOKE_X,.768,z+.135,.019)],HIDE)
			tube([Vector4(YOKE_X-.064,.693,.047*s,.019),Vector4(YOKE_X-.057,.808,.038*s,.019),
				Vector4(YOKE_X,.827,.035*s,.019),Vector4(YOKE_X+.065,.801,.038*s,.019),
				Vector4(YOKE_X+.055,.674,.047*s,.019),Vector4(YOKE_X,.662,0.,.019)],HIDE,5)
