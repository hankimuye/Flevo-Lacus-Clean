extends RefCounted
## The station by Urk in the 1940s. No modern sign or 1983 steel chimney.
## In drawing metres. X runs along the ridge, Z points to the harbour.
## Centre, angle and main roof masses from data_urban_05J (© 3DBAG by
## tudelft3d and 3DGI, BAG Kadaster/PDOK, CC BY 4.0). Details illustrative.
## https://monumentenregister.cultureelerfgoed.nl/monumenten/515898
## https://www.flevolanderfgoed.nl/home/erfgoed/noordoostpolder-2/gemalen/gemaal-vissering.html
const Base=preload("res://scripts/bakens_06O.gd")
const SITE:=Vector2(673.25,550.2)
const YAW:=-1.4045
const LEVEL:=.70
const FLOOR:=4.5

# Construction pit and bracing mark the working area rather than a
# surveyed excavation. The same origin is used in every phase.
static func pit()->ArrayMesh:
	var s:=Station.new()
	s.coffer()
	return s.mesh()

static func foundation()->ArrayMesh:
	var s:=Station.new()
	s.channels()
	return s.mesh()

# The first pumping here was by steam only after the polder fell dry.
# No running effect is baked into the building.
static func hall()->ArrayMesh:
	var s:=Station.new()
	s.machinery_hall()
	return s.mesh()

static func build()->ArrayMesh:
	var s:=Station.new()
	s.channels()
	s.machinery_hall()
	return s.mesh()

class Station:
	extends Base.Mason
	const STEEL:=Color("344945")
	const CAP:=Color("dfd5b9")
	const CONCRETE:=Color("acaa9b")
	const HONEY:=Color("d6a268")
	const STACK:=Color("a7613e")
	const LIGHT:=Color("ebdfbd")
	const GLASS:=Color("4f6b78")
	const TILES:=Color("50515a")
	const GUTTER:=Color("373a40")
	const EAVE:=FLOOR+9.65
	const RIDGE:=FLOOR+14.25

	func coffer()->void:
		block(Vector3.ZERO,24.,14.,-2.1,.18,Color("74593e"))
		block(Vector3.ZERO,22.7,12.7,.18,.26,Color("516a69"))
		for side:float in [-1.,1.]:
			var a:=S*13.54*side
			var b:=E*23.54*side
			block(a,23.98,.46,.18,1.94,OAK)
			block(b,.46,13.1,.18,1.94,OAK)
			block(a,24.08,.56,1.94,2.15,WOOD)
			block(b,.56,13.,1.94,2.15,WOOD)
			for j in 15:
				block(a+S*.49*side+E*(j-7.)*3.25,.14,.14,-.5,2.43,BEAM)
			for j in 7:
				block(b+E*.49*side+S*(j-3.)*3.3,.14,.14,-.5,2.43,BEAM)
			for j:float in [-1.,1.]:
				pole(E*15.*side+S*13.3*j+U*1.5,E*23.2*side+S*5.1*j+U*1.5,.19,OAK)
		for j in 4:
			block(E*(j-1.5)*8.,.19,13.88,2.15,2.49,WOOD)

	func channels()->void:
		# Water within the retaining walls continues beneath the
		# symbolic dike crest and into the existing lake.
		var water:=Color("427f99")
		block(E*1.5+S*42.,10.75,24.,.04,.16,water)
		for side:float in [-1.,1.]:
			block(E*(1.5+side*10.92)+S*32.,.23,9.4,-.6,.45,CONCRETE)
		# Concrete substructure, wing walls, three delivery culverts.
		block(Vector3.ZERO,21.84,11.28,-2.,FLOOR-.35,CONCRETE)
		block(Vector3.ZERO,22.,11.49,FLOOR-.35,FLOOR,CAP)
		block(E*1.5+S*14.8,11.65,3.52,-1.9,3.15,CONCRETE)
		block(E*1.5+S*14.95,11.86,3.6,3.15,3.5,CAP)
		for j:float in [-1.,0.,1.]:
			var p:=E*(1.5+j*7.)+S*18.37
			panel(p-U*.46,S,2.73,3.35,SHADE)
			for x in 9:
				var v:=p+S*.06+E*(x-4.)*.59
				block(v,.045,.07,-.66,2.86,STEEL)
			block(p+S*.1,2.75,.08,2.25,2.39,STEEL)
			panel(E*(1.5+j*7.)-S*11.35-U*.45,-S,2.52,3.10,SHADE)
		for side:float in [-1.,1.]:
			var wall:=E*(1.5+11.16*side)+S*20.
			block(wall,.51,2.76,-1.86,2.2,CONCRETE)
			block(wall,.61,2.86,2.2,2.43,CAP)
			# A flight of steps at each end.
			for i in 10:
				var p:=E*side*(22.18+i*.36)+S*3.52
				block(p,.18,1.45,-1.44,FLOOR-.43*(i+1),CONCRETE.lightened(.05*(i%2)))

	# Steel frames around the glazing, with broad mullions for map scale.
	func glazing(p:Vector3,n:Vector3,half_width:float,h:float,cols:int,rows:int)->void:
		var axis:=n.cross(U)
		panel(p+n*.04,n,half_width+.12,h+.22,STEEL)
		var o:=p+n*.082+U*.11
		panel(o,n,half_width,h,GLASS)
		panel(o+n*.035+U*h*.54,n,half_width,h*.46,Color("708e95"))
		for k in range(1,cols):
			panel(o+n*.067+axis*half_width*(2.*k/cols-1.),n,.048,h,STEEL)
		for k in range(1,rows):
			panel(o+n*.082+U*(h*k/rows-.047),n,half_width,.094,STEEL)
		panel(p+n*.07-U*.11,n,half_width+.21,.12,CAP)

	func oculus(p:Vector3,n:Vector3,r:float)->void:
		var axis:=n.cross(U)
		for i in 12:
			var a:=i*TAU/12.
			var b:=(i+1)*TAU/12.
			var from:=(axis*cos(a)+U*sin(a))*r
			var to:=(axis*cos(b)+U*sin(b))*r
			quad(p+from,p+to,p+to*.76,p+from*.76,n,LIGHT)
			face(p,p+from*.76,p+to*.76,n,GLASS.darkened(.28))
		panel(p+n*.04-U*r*.76,n,.046,r*1.52,STEEL)
		panel(p+n*.04-U*.046,n,.76*r,.092,STEEL)

	func stack_at(p:Vector3,bottom:float,top:float)->void:
		block(p,.73,.73,bottom,top-.51,STACK)
		block(p,.77,.77,top-.51,top-.20,BEAM)
		block(p,.83,.83,top-.20,top,CONCRETE)
		block(p,.53,.53,top,top+.035,SHADE)

	func roof()->void:
		# Broad overhang, with a deeper cantilever at the gable ridges.
		for side:float in [-1.,1.]:
			var edge:=S*side*8.83+U*(EAVE-.22)
			var apex:=U*(RIDGE+.14)
			var dx:=E*21.25
			var top:=E*22.38
			quad(edge-dx,edge+dx,apex+top,apex-top,U,TILES)
			quad(edge-dx,edge+dx,edge+dx-U*.32,edge-dx-U*.32,S*side,GUTTER)
			quad(edge-dx-U*.32,edge+dx-U*.32,apex+top-U*.32,apex-top-U*.32,-U,CONCRETE)
			for k:float in [-1.,1.]:
				var a:=edge+dx*k
				var b:=apex+top*k
				quad(a,b,b-U*.32,a-U*.32,E*k,LIGHT)
		pole(U*(RIDGE+.15)-E*22.4,U*(RIDGE+.15)+E*22.4,.128,GUTTER)

	func machinery_hall()->void:
		var centre:=E*2.95
		block(centre,17.35,8.1,FLOOR,EAVE,HONEY)
		block(-E*17.35,2.95,6.24,FLOOR,EAVE+.96,HONEY)
		block(centre,17.42,8.17,FLOOR,FLOOR+.46,FOOT)
		block(-E*17.4,2.98,6.29,FLOOR,FLOOR+.46,FOOT)
		# Nine high bays on the west. The low volume below them has
		# round windows. The east has three original masonry stacks.
		for side:float in [-1.,1.]:
			var n:=S*side
			for i in 10:
				var x:=-12.665+3.47*i
				var p:=E*x+n*8.1
				block(p-E*1.735,.072,.085,FLOOR+.46,EAVE,STEEL)
				if i==9:continue
				glazing(p+U*(FLOOR+5.46),n,1.465,3.18,3,2)
				if (side>0. and i>=7) or (side<0. and i in [0,1,7,8]):
					for j:float in [-.78,.78]:
						glazing(p+U*(FLOOR+1.22)+E*j,n,.49,1.53,1,1)
			block(centre+n*8.14,17.44,.118,EAVE-.44,EAVE-.21,STEEL)
			if side>0.:
				for j:float in [-18.62,-16.04]:
					glazing(E*j+n*6.24+U*(FLOOR+1.25),n,.82,1.62,2,1)
			else:
				panel(-E*15.92+n*6.31+U*FLOOR,n,1.24,3.41,STEEL)
				glazing(-E*15.92+n*6.31+U*(FLOOR+3.46),n,1.14,.74,3,1)
				glazing(-E*18.8+n*6.31+U*(FLOOR+1.75),n,.87,1.15,2,1)
		for j:float in [-1.,0.,1.]:
			stack_at(E*(1.46+6.98*j)-S*8.93,FLOOR,RIDGE+1.69)
		block(-E*3.82+S*9.1,10.58,1.00,FLOOR,FLOOR+4.29,HONEY)
		block(-E*3.82+S*9.22,10.81,1.25,FLOOR+4.29,FLOOR+4.64,CAP)
		for i in 7:oculus(E*(-12.84+3.*i)+U*(FLOOR+2.39)+S*10.17,S,.68)
		for side:float in [-1.,1.]:
			var n:=E*side
			var g:=n*20.3
			var half:=8.1 if side>0. else 6.24
			var e:=EAVE if side>0. else EAVE+.96
			face(g-S*half+U*e,g+S*half+U*e,g+U*RIDGE,n,HONEY)
			glazing(g+U*(FLOOR+3.12),n,2.59,6.58,4,4)
			oculus(g+n*.16+U*(RIDGE-2.05),n,.79)
			for j:float in [-1.,1.]:
				if side>0.:stack_at(g+S*3.42*j+n*.31,FLOOR,RIDGE-.10)
				else:block(g+S*3.49*j,.083,.071,FLOOR,EAVE,STEEL)
			panel(g+n*.14+S*5.52+U*FLOOR,n,.97,3.76,STEEL)
			glazing(g-S*(5.5 if side>0. else 4.79)+U*(FLOOR+1.13),n,.72,2.21,2,2)
		roof()

# Animated principle in cross section. One vertical shaft and one pump,
# seen from the south. The harbour and the higher IJsselmeer are west.
const FLOW:=[Vector2(289,125),Vector2(171,125),Vector2(171,107),
	Vector2(150,107),Vector2(118,81),Vector2(45,81)]

static func water_at(fraction:float)->Vector2:
	var length:=0.
	for i in range(1,FLOW.size()):length+=FLOW[i].distance_to(FLOW[i-1])
	var along:=clampf(fraction,0.,1.)*length
	for i in range(1,FLOW.size()):
		var d:float=FLOW[i].distance_to(FLOW[i-1])
		if along<=d:return FLOW[i-1].lerp(FLOW[i],along/d)
		along-=d
	return FLOW[-1]

static func doorsnede(n:Control,seconds:float)->Rect2:
	var size:=Vector2(340.,156.)
	var scale:=minf(1.,minf((n.size.x-20.)/size.x,(n.size.y-105.)/size.y))
	if scale<=0.:return Rect2()
	var anchor:=Vector2(n.size.x-size.x*scale-13.,62.)
	n.draw_set_transform(anchor,0.,Vector2.ONE*scale)
	var font:=ThemeDB.fallback_font
	var ink:=Color("102e3ef5")
	var paper:=Color("fffbed")
	var water:=Color("276889")
	var stream:=Color("80dad6")
	var gold:=Color("ffdb88")
	n.draw_rect(Rect2(Vector2.ZERO,size),ink)
	# Different, constant levels. Arrows always travel west and upwards.
	n.draw_rect(Rect2(10,67,103,79),water)
	n.draw_rect(Rect2(231,111,99,35),water)
	n.draw_line(Vector2(10,67),Vector2(113,67),stream,2.)
	n.draw_line(Vector2(231,111),Vector2(330,111),stream,2.)
	n.draw_rect(Rect2(113,61,118,85),Color("846c4d"))
	n.draw_rect(Rect2(113,59,118,5),Color("dec392"))
	n.draw_string(font,Vector2(12.,44.),"IJsselmeer",HORIZONTAL_ALIGNMENT_CENTER,98.,15,paper)
	n.draw_string(font,Vector2(12.,60.),"hoger",HORIZONTAL_ALIGNMENT_CENTER,98.,13,stream)
	n.draw_string(font,Vector2(231.,88.),"Urkervaart",HORIZONTAL_ALIGNMENT_CENTER,99.,15,paper)
	n.draw_string(font,Vector2(231.,104.),"lager",HORIZONTAL_ALIGNMENT_CENTER,99.,13,stream)
	n.draw_polyline(PackedVector2Array(FLOW),water,16.,true)
	for i in 7:
		var phase:=fposmod(seconds*.28+i/7.,1.)
		var p:=water_at(phase)
		var heading:=(water_at(phase+.008)-water_at(phase-.008)).normalized()
		var tail:=p-6.*heading
		var fin:=4.*heading.orthogonal()
		n.draw_polyline(PackedVector2Array([tail+fin,p,tail-fin]),paper,2.4,true)
	# Simplified impeller seen obliquely from above. Its vertical shaft
	# connects to the steam drive in the hall. Speed is illustrative.
	n.draw_string(font,Vector2(80.,23.),"Stoommachine",HORIZONTAL_ALIGNMENT_CENTER,180.,15,paper)
	n.draw_rect(Rect2(138,32,66,27),Color("cc8e54"))
	n.draw_line(Vector2(171.,46.),Vector2(171.,107.),gold,4.)
	n.draw_line(Vector2(145.,45.),Vector2(197.,45.),ink,8.)
	var slider:=Vector2(171.+17.*cos(seconds*4.),45.)
	n.draw_line(slider-Vector2(6.,0.),slider+Vector2(6.,0.),gold,6.)
	var hub:=Vector2(171.,107.)
	n.draw_circle(hub,14.,water)
	for i in 4:
		var a:=seconds*4.+i*PI*.5
		n.draw_line(hub,hub+Vector2(12.*cos(a),9.*sin(a)),gold,3.,true)
	n.draw_circle(hub,3.8,ink)
	n.draw_string(font,Vector2(129.,85.),"pomp",HORIZONTAL_ALIGNMENT_LEFT,-1.,13,paper)
	n.draw_set_transform(Vector2.ZERO)
	return Rect2(anchor,size*scale)
