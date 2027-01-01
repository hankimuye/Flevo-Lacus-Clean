extends Control
## Shared layout for the journey maps and panoramas. The drawing surface
## fills the same safe area on both the landscape and the island board.
var prent:Control
var _small_picture:=Vector2(6,-62)
const FRAME:=Vector2(820,412)
const INK:=Color("102f39")
const SEA:=Color("327582")
const WATER:=Color("84bdc1")
const PAPER:=Color("fbf6df")
const GOLD:=Color("ffd582")
const MINT:=Color("a7e7d5")
const RED:=Color("ac4127")
const LAND:=Color("eae4cd")
var tekst:=""
var kop:=""
var tijd:=0.
var stip:=Vector2.ZERO
var labels:={}
var expanded:=false
var compact:=false
var _pane:=Vector2.ZERO
var _safe:=Rect2()
var _date_above:=false
var _zoom:=1.
var _origin:=Vector2.ZERO
var _font:Font
var _lines:=PackedStringArray()

func _ready()->void:
	mouse_filter=MOUSE_FILTER_IGNORE
	clip_contents=true
	add_child(prent)
	_font=ThemeDB.fallback_font
	var host:=get_parent_control()
	if host:host.resized.connect(formaat)
	else:get_viewport().size_changed.connect(formaat)
	hide()

func fit_mobile(pane:Vector2,date_above:bool,safe:Rect2)->void:
	if pane==_pane and date_above==_date_above and safe==_safe:return
	_pane=pane
	_safe=safe
	_date_above=date_above
	formaat()

func formaat()->void:
	if not is_inside_tree():return
	var host:=get_parent_control()
	var field:=host.size if host else get_viewport_rect().size
	var mobile:=_pane.x>0. and _pane.y>0.
	var safe:=_safe if mobile else Rect2(Vector2.ZERO,field)
	var top:=field.y*.119 if expanded else 62.
	var bottom:=field.y*.17 if expanded else 65.
	if mobile:
		top=48. if _date_above else 6.
		bottom=6.
	var room:=safe.size-Vector2(12.,top+bottom)
	if room.x<=0. or room.y<=0.:return
	compact=mobile and (room.x<670. or room.y<335.)
	_layout_content(room)
	var factor:=minf(room.x/size.x,room.y/size.y)
	var to_field:=field/_pane if mobile else Vector2.ONE
	scale=to_field*factor
	position=(safe.position+Vector2(6.,top)+(room-size*factor)*.5)*to_field
	queue_redraw()

func _layout_content(room:Vector2)->void:
	size=Vector2(380.,clampf(380.*room.y/room.x,272.,461.)) if compact else FRAME
	prent.scale=Vector2.ONE*(.335 if compact else 1.)
	prent.position=Vector2(0,size.y)+_small_picture if compact else Vector2(380,87)

func _along(path:PackedVector2Array,u:float)->Vector2:
	var length:=0.
	for i in range(1,path.size()):length+=path[i-1].distance_to(path[i])
	var d:=length*u
	for i in range(1,path.size()):
		var part:=path[i-1].distance_to(path[i])
		if d<=part:return path[i-1].lerp(path[i],d/part)
		d-=part
	return path[-1]

func _wrap(line:String,width:float,pt:int)->PackedStringArray:
	var lines:=PackedStringArray()
	var row:=""
	for word in line.split(" ",false):
		var next:=word if row.is_empty() else row+" "+word
		if _font.get_string_size(next,HORIZONTAL_ALIGNMENT_LEFT,-1,pt).x>width:
			lines.append(row)
			row=word
		else:row=next
	lines.append(row)
	return lines

func _p(pt:Vector2)->Vector2:return _origin+pt*_zoom

func _path(vertices:Array)->PackedVector2Array:
	var out:=PackedVector2Array()
	for pair in vertices:out.append(_p(Vector2(pair[0],pair[1])))
	return out

func _word(at:Vector2,line:String,pt:int,ink:Color,edge:=false)->void:
	if edge:draw_string_outline(_font,at,line,HORIZONTAL_ALIGNMENT_LEFT,-1,pt,4,LAND)
	draw_string(_font,at,line,HORIZONTAL_ALIGNMENT_LEFT,-1,pt,ink)
