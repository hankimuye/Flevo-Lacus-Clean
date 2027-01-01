extends Control
## Schematische titelpagina, geen facsimile. Van Diepen begon aan de andere
## kant van hetzelfde boek met de dopen.
const INKT:=Color("193642")
const PAPIER:=Color("fff6da")
const GOUD:=Color("bf9050")
var mobiel

func _ready()->void:
	mouse_filter=MOUSE_FILTER_IGNORE
	size=Vector2(208,176)
	hide()
	visibility_changed.connect(formaat)
	get_parent_control().resized.connect(formaat)
	if mobiel:mobiel.map_layout_changed.connect(formaat)

func formaat()->void:
	if not is_visible_in_tree():return
	# Het kaartvlak wordt op een telefoon soms in één richting uitgerekt.
	var kaart:=get_parent_control()
	var vlak:Vector2=mobiel.map.size if mobiel else kaart.size*kaart.scale
	if vlak.x<=0. or vlak.y<=0.:return
	var vrij:Rect2=mobiel.safe_map if mobiel else Rect2(Vector2.ZERO,vlak)
	var factor:=minf(vrij.size.x*.37/size.x,vrij.size.y*(.36 if mobiel else .33)/size.y)
	var hoek:=vrij.position+vrij.size*Vector2(.98,.145)-Vector2(size.x*factor,0.)
	if mobiel and mobiel.mini_date.visible and Rect2(hoek,size*factor).intersects(mobiel.mini_date.get_rect()):
		hoek.y=mobiel.mini_date.get_rect().end.y+6.
	scale=kaart.size/vlak*factor
	position=hoek*kaart.size/vlak

func _vlak(punten:Array,kleur:Color)->void:
	var vorm:=PackedVector2Array()
	for p in punten:vorm.append(Vector2(p[0],p[1]))
	draw_colored_polygon(vorm,kleur)

func _draw()->void:
	# Leren band, snede, leeslint en een omgeslagen hoek.
	draw_rect(Rect2(36,20,170,149),Color("102f395e"))
	draw_rect(Rect2(32,14,170,150),INKT)
	draw_rect(Rect2(34,16,166,146),Color("703a2b"))
	for y in [29,36,140,147]:draw_rect(Rect2(34,y,14,2),GOUD)
	draw_rect(Rect2(48,15,149,143),GOUD)
	for y in [153,156]:draw_line(Vector2(50,y),Vector2(195,y),PAPIER)
	_vlak([[152,149],[165,149],[165,175],[158,170],[152,175]],Color("ad4226"))
	_vlak([[47,11],[195,11],[195,132],[177,150],[47,150]],PAPIER)
	_vlak([[177,132],[195,132],[177,150]],Color("e5c688"))
	draw_rect(Rect2(47,11,8,139),Color("e6cd98"))
	draw_line(Vector2(57,11),Vector2(57,149),GOUD)
	var font:=ThemeDB.fallback_font
	draw_string(font,Vector2(62,67),"Trouwboek",HORIZONTAL_ALIGNMENT_CENTER,130,23,INKT)
	draw_string(font,Vector2(62,110),"1711",HORIZONTAL_ALIGNMENT_CENTER,130,27,INKT)
	for y in [40,78,123]:
		draw_line(Vector2(90,y),Vector2(164,y),GOUD,1.5)
		_vlak([[122,y],[127,y-3],[132,y],[127,y+3]],GOUD)
	# De schacht van de ganzenveer loopt gebogen naar de gesneden punt.
	_vlak([[4,2],[27,14],[46,38],[55,65],[55,89],[50,107],[57,133],[57,145],[51,136],[44,109],[24,94],[11,71],[5,46]],INKT)
	_vlak([[7,6],[25,16],[42,37],[51,61],[42,54],[52,68],[52,87],[47,104],[29,93],[17,76],[27,80],[13,69],[8,44]],PAPIER)
	_vlak([[8,11],[29,45],[44,104],[30,92],[18,78],[33,84],[14,67],[10,49],[24,60],[10,42]],Color("b1d6d1"))
	draw_polyline(PackedVector2Array([Vector2(11,14),Vector2(29,46),Vector2(45,99),Vector2(55,137)]),GOUD,2.5,true)
