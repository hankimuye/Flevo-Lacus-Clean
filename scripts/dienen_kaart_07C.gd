extends "res://scripts/reiskaart_07C.gd"
## A composite trip around 1920. No particular family's itinerary or
## address is implied. North is up, before the Zuiderzee was enclosed.
const URK:=Vector2(345,191)
const ENK:=Vector2(224,171)
const AMS:=Vector2(77,354)
const SEA_TRIP:=[URK,Vector2(299,182),Vector2(250,176),ENK]
# Via Hoorn, Purmerend and Zaandam. The angular bends are schematic.
const RAIL:=[ENK,Vector2(211,166),Vector2(185,165),Vector2(161,170),
	Vector2(150,176),Vector2(138,180),Vector2(117,178),Vector2(109,196),
	Vector2(94,206),Vector2(95,252),Vector2(89,278),Vector2(69,294),
	Vector2(44,297),Vector2(39,320),Vector2(48,332),Vector2(49,346),Vector2(62,350),AMS]
const WEST:=[[-115,-30],[-5,32],[17,39],[35,43],[46,66],[60,77],[81,83],
	[100,103],[128,111],[138,109],[151,121],[172,125],[198,137],[222,143],
	[226,158],[225,172],[216,175],[214,183],[199,183],[193,193],[181,189],
	[165,191],[148,184],[135,185],[125,194],[127,203],[145,213],[150,242],
	[165,257],[170,270],[161,278],[153,278],[141,296],[122,305],[129,313],
	[134,330],[122,337],[111,335],[109,343],[93,351],[116,356],[126,369],
	[145,374],[161,386],[191,362],[211,358],[218,375],[237,381],[257,377],
	[281,359],[288,358],[297,340],[310,328],[325,315],[332,307],[334,292],
	[351,272],[368,265],[387,253],[480,210],[480,485],[-115,485]]
const NORTH:=[[232,-32],[236,26],[233,42],[244,54],[259,60],[271,71],
	[289,71],[312,65],[331,74],[336,79],[354,76],[382,100],[402,119],[440,123],[450,-32]]
const PHASES:=["kade","boot","trein","deur"]
const TITLES:=["Aan de haven van Urk","De boot naar Enkhuizen","De trein naar Amsterdam","Bij het gezin in Amsterdam"]
var fase:=-1
var _leg:=0.

func _init()->void:
	prent=preload("res://scripts/dienen_beeld_07C.gd").new()
	_small_picture=Vector2(226,-62)
	kop="ROND 1920  ·  RECONSTRUCTIE"

func toon(seconds:float,body:String)->void:
	if not visible:formaat()
	show()
	tijd=seconds
	fase=clampi(floori(tijd/6.),0,3)
	_leg=smoothstep(6.,12.,tijd)+smoothstep(12.,18.,tijd)
	stip=_along(PackedVector2Array(SEA_TRIP),_leg) if _leg<1. else _along(PackedVector2Array(RAIL),_leg-1.)
	if tekst!=body:
		tekst=body
		_lines=_wrap(body,396.,16)
	prent.toon(PHASES[fase],tijd-6.*fase)
	queue_redraw()

func _island(vertices:Array)->void:
	var path:=_path(vertices)
	draw_colored_polygon(path,LAND)
	path.append(path[0])
	draw_polyline(path,SEA,1.3,true)

func _terrain()->void:
	draw_rect(Rect2(Vector2.ZERO,size),WATER)
	for i in 12:
		for j in 11:
			var start:=Vector2(i*36+12*(j%2),j*39+12)
			draw_polyline(PackedVector2Array([start,start+Vector2(4,1.5),start+Vector2(8,0)]),Color("52929d9a"),1.,true)
	_island(WEST)
	_island(NORTH)
	_island([[47,42],[58,39],[75,46],[86,53],[88,62],[76,65],[65,57],[49,52]])
	_island([[337,192],[342,185],[352,185],[356,189],[349,196],[339,197]])
	_island([[379,176],[382,187],[379,203],[382,213],[376,212],[373,203]])
	_island([[151,300],[158,297],[168,299],[167,304],[162,309],[153,305]])
	draw_polyline(_path([[-115,331],[0,331],[21,330],[41,335],[61,345],[78,352],[99,353]]),WATER,4.*_zoom,true)
	draw_polyline(_path([[-115,247],[0,247],[21,252],[40,246],[64,251],[74,242],[81,214],[102,216],[112,257],[90,268],[70,265],[64,251]]),Color("96bab3"),1.7,true)
	if not compact:
		_word(Vector2(24,125),"West-Friesland",14,Color("636f57"))
		_word(Vector2(211,282),"Zuiderzee",19,Color("165461"))
		_word(Vector2(342,30),"N",14,INK)
		draw_colored_polygon(PackedVector2Array([Vector2(348,36),Vector2(341,58),Vector2(348,54),Vector2(355,58)]),INK)

func _name(title:String,pt:Vector2,offset:Vector2,active:bool)->void:
	var anchor:=_p(pt)
	var width:=_font.get_string_size(title,HORIZONTAL_ALIGNMENT_LEFT,-1,17).x
	var rect:=Rect2((anchor+offset-Vector2(width*.5+7.,12.)).round(),Vector2(width+14.,24.))
	labels[title]=rect
	draw_line(anchor,anchor.clamp(rect.position,rect.end),INK,1.4,true)
	draw_circle(anchor,5.,INK,true,-1.,true)
	draw_circle(anchor,3.,PAPER,true,-1.,true)
	draw_rect(rect,INK if active else PAPER)
	_word(rect.position+Vector2(7,18),title,17,GOLD if active else INK)

func _route()->void:
	var sea:=PackedVector2Array()
	for pt in SEA_TRIP:sea.append(_p(pt))
	var rail:=PackedVector2Array()
	for pt in RAIL:rail.append(_p(pt))
	draw_polyline(sea,PAPER,5.,true)
	for i in range(1,sea.size()):draw_dashed_line(sea[i-1],sea[i],SEA,3.,5.,true,true)
	draw_polyline(rail,PAPER,6.,true)
	draw_polyline(rail,INK,4.,true)
	for i in 33:
		var dot:=_along(rail,(i+.5)/33.)
		draw_circle(dot,1.15,PAPER,true,-1.,true)
	if not compact:
		draw_circle(_p(RAIL[5]),3.4,INK,true,-1.,true)
		_word(_p(RAIL[5])+Vector2(-55,-7),"Hoorn",14,INK,true)
	_name("Urk",URK,Vector2(-4,-31),fase==0)
	_name("Enkhuizen",ENK,Vector2(-15,-35),fase==1)
	_name("Amsterdam",AMS,Vector2(14,29) if not compact else Vector2(33,26),fase>=2)
	var mark:=_p(stip)
	draw_circle(mark,11.+1.4*sin(tijd*2.7),Color("ac412743"),true,-1.,true)
	draw_circle(mark,9.,RED,false,1.2,true)
	draw_circle(mark,7.,PAPER,true,-1.,true)
	draw_circle(mark,5.,RED,true,-1.,true)

func _draw()->void:
	if fase<0:return
	# On a phone concentrate on the crossing and the railway, keeping
	# the lower-right corner free for the travelling illustration.
	_zoom=minf(1.,(size.y-141.)/183.) if compact else 1.
	_origin=Vector2(190.-190.*_zoom, size.y-49.-354.*_zoom) if compact else Vector2.ZERO
	_terrain()
	_route()
	if compact:
		draw_rect(Rect2(0,0,380,39),INK)
		_word(Vector2(12,25),kop,15,GOLD)
		draw_rect(Rect2(prent.position,prent.size*prent.scale).grow(2.),INK)
		return
	draw_rect(Rect2(380,0,440,412),INK)
	_word(Vector2(402,30),kop,15,GOLD)
	_word(Vector2(402,68),TITLES[fase],26,PAPER)
	if expanded and (_pane==Vector2.ZERO or _date_above):
		for i in _lines.size():_word(Vector2(402,287+i*22),_lines[i],16,PAPER)
	else:
		var points:=[Vector2(427,327),Vector2(584,327),Vector2(738,327)]
		draw_line(points[0],points[2],Color("648389"),2.)
		draw_line(points[0],Vector2(427.+311.*_leg*.5,327),GOLD,3.)
		for i in 3:
			var pos:Vector2=points[i]
			draw_circle(pos,6.,GOLD if _leg>=i else PAPER,true,-1.,true)
			var city:String=["Urk","Enkhuizen","Amsterdam"][i]
			draw_string(_font,pos+Vector2(-61,36),city,HORIZONTAL_ALIGNMENT_CENTER,122,16,PAPER)
		_word(Vector2(486,306),"boot",15,MINT)
		_word(Vector2(641,306),"trein",15,MINT)
	draw_rect(Rect2(Vector2.ZERO,FRAME),Color("c4b998"),false,2.)
