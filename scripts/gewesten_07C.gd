extends Control
## A north-up locator, independent of the bearing of the underlying local
## model. The latter covers only 41 x 31 km after 900. Do not extrapolate
## that terrain or turn area names into invented jurisdiction polygons.
const PAGES:={
	"gooi":["Rond het Almere","Naerdinkland","Het Gooi van nu","Urk","Ook hier heeft Elten grond","Utrecht","Zetel van de bisschop"],
	"gouwen":["Friesland","Westergo","Ten westen van de Middelzee","Oostergo","Ten oosten van de Middelzee","Sudergo","Ook Zuidergo genoemd"],
	"holland":["De westelijke oever","Holland","Het graafschap van Floris V","Naerdinkland","In pacht vanaf 1280","West-Friesland","Aan de overkant van Westergo"],
	"westergo":["Friesland","Westergo","Nu ook in het zuidwesten","Stavoren","De oude haven van Sudergo","West-Friesland","Aan de Hollandse kant"],
	"sticht":["Het Sticht en Gelre","Nedersticht","Rond de stad Utrecht","Oversticht","Onder meer Salland en Drenthe","Gelre","Met de Veluwe"]
}
const FRAME:=Vector2(798,412)
const SEA:=Color("27566a")
const INK:=Color("102f39")
const DRY:=Color("bac6a3")
const SAND:=Color("e2d9ad")
const PAPER:=Color("fbf6df")
const KEYS:=[Color("ffd582"),Color("a7e7d5"),Color("ffc1a8")]
# Simplified coastlines, in kilometres east and south of Urk. The early
# lake follows the broad 05A reconstruction. The later sketch only gives
# the general orientation of the bays and islands around the Zuiderzee.
const WEST:=[[-72,84],[-71,41],[-67,17],[-65,-3],[-62,-23],[-57,-35],[-53,-35]]
const EARLY_W:=[[-49,-32],[-50,-27],[-36,-29],[-32,-22],[-34,-16],[-31,-8],[-18,-6],[-17,0],[-24,4],[-28,11],[-31,18],[-28,24],[-35,30],[-43,33],[-31,36],[-23,38],[-19,42],[-12,41],[-5,39],[1,33],[8,25],[14,17],[12,10],[3,7],[-2,5],[-5,0],[1,-3],[7,-10],[10,-15],[-9,-21],[-17,-24],[-15,-33]]
const LATE_W:=[[-54,-29],[-46,-22],[-34,-15],[-30,-12],[-22,-12],[-22,-6],[-26,-3],[-29,3],[-37,1],[-42,4],[-39,9],[-36,13],[-38,19],[-42,20],[-44,26],[-47,29],[-55,29],[-45,32],[-38,32],[-32,37],[-20,39],[-14,44],[-8,40],[1,34],[7,32],[17,22],[22,14],[21,8],[26,5],[26,0],[22,-6],[19,-13],[12,-15],[8,-13],[3,-17],[-1,-21],[-9,-21],[-15,-25],[-14,-34]]
const NORTH:=[[-13,-42],[-14,-50],[-9,-58],[-7,-63],[3,-65],[8,-64]]
const EAST:=[[16,-66],[29,-73],[41,-71],[45,-65],[51,-65],[54,-71],[62,-75],[80,-78],[100,-82],[100,84]]
var expanded:=false
var _pane:=Vector2.ZERO
var _safe:=Rect2()
var _date_above:=false

func fit_mobile(pane:Vector2,date_above:bool,safe:Rect2)->void:
	if pane==_pane and date_above==_date_above and safe==_safe:return
	_pane=pane
	_safe=safe
	_date_above=date_above
	queue_redraw()

var page:=""
var bounds:=Rect2()
var labels:Dictionary={}
var _font:Font

func _ready()->void:
	mouse_filter=MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	resized.connect(queue_redraw)
	hide()

func select(key:String)->void:
	if key==page:return
	page=key
	visible=PAGES.has(key)
	labels.clear()
	queue_redraw()

static func at(t:float)->String:
	if t<968. or t>=1500.:return ""
	if t<1050.:return "gooi"
	if t<1200.:return "gouwen"
	if t>=1280. and t<1300.:return "holland"
	return "westergo" if t<1315. else "sticht"

func _point(x:float,z:float)->Vector2:
	return Vector2(236.,201.)+Vector2(x,z)*2.55

func _line(nodes:Array)->PackedVector2Array:
	var pts:=PackedVector2Array()
	for node in nodes:pts.append(_point(node[0],node[1]))
	return pts

func _shore(nodes:Array)->void:
	var pts:=_line(nodes)
	draw_colored_polygon(pts,DRY)
	pts.append(pts[0])
	draw_polyline(pts,SAND,2.4,true)

func _terrain(early:bool)->void:
	draw_rect(Rect2(0,0,486,412),SEA)
	var inlet:=[[9,-58],[6,-49],[4,-45],[2,-43],[5,-44],[9,-49],[12,-57],[14,-64]] if early else [[11,-63],[13,-64]]
	_shore(WEST+(EARLY_W if early else LATE_W)+NORTH+inlet+EAST)
	_shore([[-58,-41],[-53,-49],[-49,-51],[-49,-46],[-55,-40]])
	_shore([[-46,-54],[-41,-59],[-39,-58],[-43,-53]])
	_shore([[-35,-64],[-26,-70],[-19,-71],[-26,-68],[-34,-62]])
	_shore([[-9,-74],[2,-75],[4,-73],[-6,-72]])
	if not early:
		_shore([[-48,-30],[-43,-31],[-40,-29],[-45,-28]])
		_shore([[-1,-1],[2,0],[1,1],[-1,1]])
		_shore([[10,-4],[12,-5],[13,1],[12,6],[10,4]])
	var ijssel:=[[40,85],[36,65],[36,53],[34,46],[37,39],[35,29],[32,22],[32,15],[23,11],[19,9]] if not early else [[40,85],[36,65],[36,53],[34,46],[37,39],[35,29],[32,22],[32,15],[22,10],[12,8]]
	draw_polyline(_line(ijssel),SEA,2.3,true)
	draw_polyline(_line([[-29,85],[-22,66],[-23,60],[-30,51],[-29,42],[-34,33]]),SEA,1.8,true)
	draw_polyline(_line([[47,-22],[38,-14],[27,-14],[17,-12],[9,-12]]),SEA,1.6,true)
	# North and water are always visible, even with the 3D view tilted.
	_text("N",Vector2(25,27),14,PAPER)
	draw_colored_polygon(PackedVector2Array([Vector2(25,34),Vector2(32,56),Vector2(25,51),Vector2(18,56)]),PAPER)
	_text("Almere" if early else "Zuiderzee",Vector2(211,261),14,Color("d4eef1"),true)
	_text("Noordzee",Vector2(42,142),13,Color("d4eef1"),true)

func _text(word:String,at_px:Vector2,pt:int,ink:Color,outline:=false)->void:
	var w:=_font.get_string_size(word,HORIZONTAL_ALIGNMENT_LEFT,-1,pt).x
	var start:=(at_px-Vector2(w*.5,-pt*.34)).round()
	if outline:draw_string_outline(_font,start,word,HORIZONTAL_ALIGNMENT_LEFT,-1,pt,4,INK)
	draw_string(_font,start,word,HORIZONTAL_ALIGNMENT_LEFT,-1,pt,ink)
	labels[word]=Rect2(at_px-Vector2(w*.5,pt*.65),Vector2(w,pt*1.3))

# Keep the marker at the geographic position even if a label has to
# move out over the water. Only the three entries in the key use colour.
func _site(word:String,x:float,z:float,u:float,v:float,key:=-1,city:=false)->void:
	var anchor:=_point(x,z)
	var pos:=Vector2(u,v)
	var pt:=14 if city else 15
	var w:=_font.get_string_size(word,HORIZONTAL_ALIGNMENT_LEFT,-1,pt).x
	var item:=Rect2(pos-Vector2(w*.5+7.,12.),Vector2(w+14.,24.))
	var fill:Color=KEYS[key] if key>=0 else INK
	if not item.grow(2.).has_point(anchor):
		var end:=anchor.clamp(item.position+Vector2(5,5),item.end-Vector2(5,5))
		draw_line(anchor,end,INK,2.6,true)
		draw_line(anchor,end,SAND,1.1,true)
		draw_circle(anchor,5.5 if word=="Urk" else 4.,INK,true,-1.,true)
		draw_circle(anchor,3.8 if word=="Urk" else 2.4,Color("ff9565") if word=="Urk" else PAPER,true,-1.,true)
	if key>=0 or not city:
		var style:=StyleBoxFlat.new()
		style.bg_color=fill
		style.set_corner_radius_all(5)
		style.set_border_width_all(1)
		style.border_color=INK
		draw_style_box(style,item)
	_text(word,pos,pt,INK if key>=0 else PAPER,city and key<0)
	labels[word]=item

func _places(early:bool)->void:
	var frisia:=page=="gouwen"
	var late:=page=="westergo"
	var west:=page=="holland"
	var east:=page=="sticht"
	_site("Urk",0,0,196,207,1 if page=="gooi" else -1,true)
	_site("Stavoren",-15.8,-24.8,146,101,1 if late else -1,true)
	_site("Westergo",-4,-49,152,59,0 if frisia or late else -1)
	if late:
		# A second anchor includes the southwest, leaving Stavoren separate.
		var end:=_point(-3,-29)
		var fork:=PackedVector2Array([_point(-4,-49),Vector2(216,99),end])
		draw_polyline(fork,INK,2.6,true)
		draw_polyline(fork,KEYS[0],1.2,true)
		draw_circle(end,4.,INK,true,-1.,true)
		draw_circle(end,2.4,KEYS[0],true,-1.,true)
	_site("Oostergo",28,-57,351,52,1 if frisia else -1)
	if early:
		_site("Middelzee",8,-52,322,92,-1,true)
		_site("Sudergo",0,-28,264,135,2 if frisia else -1)
	else:
		_site("Friesland",10,-35,278,98)
		_site("West-Friesland",-39,-5,93,187,2 if west or late else -1)
		_site("Holland",-59,24,64,281,0 if west else -1)
		_site("Kuinre",19,-13,330,138,-1,true)
		_site("Vollenhove",26,-1,355,177,-1,true)
		_site("Kampen",22,12,341,253,-1,true)
	_site("Drenthe",59,-34,423,110)
	_site("Salland",56,19,436,257)
	_site("Veluwe",18,43,279,308,-1,true)
	_site("Utrecht",-32,64,101,377,2 if page=="gooi" else -1,true)
	if early or west or late:
		_site("Naerdinkland",-27,47,135,334,0 if page=="gooi" else (1 if west else -1))
		if early or west:_site("Kennemerland",-63,15,82,239)
	else:
		_site("Het Gooi",-27,47,134,323)
	if not early:
		_site("Oversticht",58,1,426,205,1 if east else -1)
		_site("Nedersticht",-17,65,231,377,0 if east else -1)
		_site("Gelre",22,54,309,344,2 if east else -1)
		_site("IJssel",35,39,389,308,-1,true)

func _draw()->void:
	if not PAGES.has(page):return
	_font=ThemeDB.fallback_font
	# In presentation mode the whole UI is scaled, not resized.
	var mobile:=_pane.x>0. and _pane.y>0.
	var pane:=_safe.size if mobile else size
	var top:=size.y*.119 if expanded else 62.
	var bottom:=size.y*.17 if expanded else 65.
	if mobile:
		top=48. if _date_above else 6.
		bottom=6.
	# Phones show the key names directly on the map. Invert the UI's
	# nonuniform mobile scale so that a north-up map stays in proportion.
	var compact:=mobile and (pane.x<700. or pane.y-top-bottom<360.)
	var frame:=Vector2(486.,FRAME.y) if compact else FRAME
	var factor:=minf((pane.x-12.)/frame.x,(pane.y-top-bottom)/frame.y)
	if factor<=0.:return
	var origin:=Vector2((pane.x-frame.x*factor)*.5,top+(pane.y-top-bottom-frame.y*factor)*.5)
	# Position in safe points, then undo the stretch of the entire map.
	if mobile:origin+=_safe.position
	var scale_px:=size/_pane if mobile else Vector2.ONE
	bounds=Rect2(origin*scale_px,frame*factor*scale_px)
	draw_set_transform(bounds.position,0.,scale_px*factor)
	draw_rect(Rect2(Vector2(-4,-3),frame+Vector2(8,9)),Color("081e26bb"))
	draw_rect(Rect2(Vector2.ZERO,frame),INK)
	var early:=page in ["gooi","gouwen"]
	_terrain(early)
	_places(early)
	draw_rect(Rect2(Vector2.ZERO,frame),SAND,false,1.6)
	if compact:return
	draw_line(Vector2(486,0),Vector2(486,412),SAND,1.6)
	var info:Array=PAGES[page]
	var x:=Vector2(511.,0.)
	draw_string(_font,x+Vector2(0,34),"GEWESTEN   /   MIDDELEEUWEN",HORIZONTAL_ALIGNMENT_LEFT,-1,13,KEYS[0])
	draw_string(_font,x+Vector2(0,68),info[0],HORIZONTAL_ALIGNMENT_LEFT,-1,22,PAPER)
	for i in 3:
		var at_px:=x+Vector2(0.,92.+i*80.)
		draw_line(at_px,at_px+Vector2(261.,0.),Color("44646a"),1.)
		draw_circle(at_px+Vector2(6.,28.),5.5,KEYS[i],true,-1.,true)
		draw_string(_font,at_px+Vector2(22,34),info[1+i*2],HORIZONTAL_ALIGNMENT_LEFT,-1,18,KEYS[i])
		draw_string(_font,at_px+Vector2(22,57),info[2+i*2],HORIZONTAL_ALIGNMENT_LEFT,-1,14,PAPER)
	draw_line(x+Vector2(0,333),x+Vector2(261,333),Color("44646a"),1.)
	draw_string(_font,x+Vector2(0,362),"De namen geven de ligging aan.",HORIZONTAL_ALIGNMENT_LEFT,-1,14,Color("c4d9d7"))
	draw_string(_font,x+Vector2(0,384),"De kustlijn is schematisch.",HORIZONTAL_ALIGNMENT_LEFT,-1,14,Color("c4d9d7"))
