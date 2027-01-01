extends Control
## A north-up travelling map. The local terrain around Urk does not extend
## to Cologne. The stops are projected at about 1.6 px/km, the connecting
## lines describe their order, never surveyed roads or jurisdiction borders.
const Beeld=preload("res://scripts/keulen_beeld_07C.gd")
const FRAME:=Vector2(820,412)
const INK:=Color("102f39")
const SEA:=Color("327582")
const WATER:=Color("84bdc1")
const PAPER:=Color("fbf6df")
const GOLD:=Color("ffd582")
const MINT:=Color("a7e7d5")
const RED:=Color("ac4127")
const LAND:=Color("eae4cd")
const NAMES:=["Keulen","Neuss","Binsheim","Lüttingen","Warbeyen","Hengelo (Gld.)","Deventer","Urk","Zutphen"]
const POINTS:=[Vector2(273,380),Vector2(239,326),Vector2(240,262),Vector2(209,228),
	Vector2(175,201),Vector2(189,152),Vector2(170,111),Vector2(96,28),Vector2(175,133)]
# Schematic IJssel and Zuiderzee. Reuse the waterway in both directions
# without treating the unused landing place as a second stop.
const RIVER:=[[151,188],[159,178],[161,171],[170,164],[166,155],[168,146],[173,139],[175,133],[169,126],[170,118],[170,111],[158,100],[161,94],[155,85],[160,77],[151,68],[147,59],[136,52],[118,43],[96,28]]
const RHINE:=[[-10,204],[56,199],[86,200],[105,196],[133,192],[148,187],[166,193],[181,189],[192,199],[193,206],[206,213],[214,225],[216,237],[228,244],[238,242],[250,259],[262,265],[252,275],[260,290],[252,297],[263,306],[250,320],[264,338],[264,349],[277,364],[275,380],[292,394],[298,423]]
const COAST:=[[-10,-10],[85,-10],[101,-2],[112,-5],[121,9],[116,19],[122,26],[119,37],[126,43],[112,49],[100,64],[77,83],[57,76],[40,75],[39,67],[50,61],[46,53],[54,41],[46,30],[66,28],[68,18],[49,12],[39,0],[-10,1]]
const IJSSEL_STOPS:=[6,8]
var prent:=Beeld.new()
var terug:=false
var zutphen:=false
var halte:=-1
var plek:=-1
var plaats:=""
var tekst:=""
var kop:=""
var tijd:=0.
var voortgang:=0.
var stip:=Vector2.ZERO
var labels:={}
var expanded:=false
var compact:=false
var _pane:=Vector2.ZERO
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

func fit_mobile(pane:Vector2,date_above:bool)->void:
	if pane==_pane and date_above==_date_above:return
	_pane=pane
	_date_above=date_above
	formaat()

func formaat()->void:
	if not is_inside_tree():return
	var host:=get_parent_control()
	var field:=host.size if host else get_viewport_rect().size
	var mobile:=_pane.x>0. and _pane.y>0.
	var pane:=_pane if mobile else field
	var top:=field.y*.119 if expanded else 62.
	var bottom:=field.y*.17 if expanded else 65.
	if mobile:
		top=48. if _date_above else 6.
		bottom=6.
	var room:=pane-Vector2(12.,top+bottom)
	if room.x<=0. or room.y<=0.:return
	compact=mobile and (room.x<670. or room.y<335.)
	size=Vector2(380.,clampf(380.*room.y/room.x,272.,461.)) if compact else FRAME
	var factor:=minf(room.x/size.x,room.y/size.y)
	scale=field/pane*factor
	position=(Vector2(6.,top)+(room-size*factor)*.5)*field/pane
	prent.scale=Vector2.ONE*(.335 if compact else 1.)
	prent.position=Vector2(6.,size.y-62.) if compact else Vector2(380,87)
	queue_redraw()

func _stop(i:int)->int:
	var n:=7-i if terug else i
	return 8 if n==6 and zutphen else n

func _waterway()->PackedVector2Array:
	var pts:=PackedVector2Array()
	for pair in RIVER.slice(7 if zutphen else 10):
		pts.append(Vector2(pair[0],pair[1]))
	if terug:pts.reverse()
	return pts

func _segment(i:int)->PackedVector2Array:
	if i==(1 if terug else 7):return _waterway()
	return PackedVector2Array([POINTS[_stop(i-1)],POINTS[_stop(i)]])

func _along(path:PackedVector2Array,u:float)->Vector2:
	var length:=0.
	for i in range(1,path.size()):length+=path[i-1].distance_to(path[i])
	var d:=length*u
	for i in range(1,path.size()):
		var part:=path[i-1].distance_to(path[i])
		if d<=part:return path[i-1].lerp(path[i],d/part)
		d-=part
	return path[-1]

func toon(is_return:bool,step:int,seconds:float,body:String,via_zutphen:bool,leg_time:=0.)->void:
	if not visible:formaat()
	show()
	terug=is_return
	zutphen=via_zutphen
	halte=step
	plek=_stop(halte)
	plaats=NAMES[plek]
	tijd=seconds
	voortgang=smoothstep(0.,7. if halte==(1 if terug else 7) else 5.5,tijd)
	stip=POINTS[plek] if halte==0 else _along(_segment(halte),voortgang)
	kop="HEENREIS  ·  RECONSTRUCTIE"
	if terug:
		kop="TERUGREIS  ·  KLOOSTERREGISTER"
		if halte==2:kop="TERUGREIS  ·  MOGELIJKE HALTE"
		if halte==7:kop="TERUGREIS  ·  RECONSTRUCTIE"
	if tekst!=body:
		tekst=body
		_lines=_wrap(body,396.,16)
	var scene:="wagen"
	var scene_time:=leg_time
	if plek==0:
		scene="abdij"
		scene_time=tijd
	elif plek==7:
		scene="schip"
		scene_time=tijd
	elif plek in IJSSEL_STOPS:
		if terug and tijd<7.:scene="schip"
		else:
			scene="werf"
			scene_time=tijd-7. if terug else tijd
	# Adjacent wagon shots and the two legs on the water scroll without
	# resetting the horse, wheels or ship at a change of caption.
	prent.toon(scene,scene_time,terug)
	queue_redraw()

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

func _camera()->void:
	# The first and last stops pull out to the whole route. Elsewhere,
	# translate and zoom the terrain underneath labels of constant size.
	var k:=1.
	if halte==0:k=smoothstep(3.,11.,tijd)
	if halte==7:k=1.-smoothstep(5.,13.,tijd)
	var top:=39. if compact else 0.
	var room:=Vector2(380,size.y-top)
	var initial:=maxf(1.,room.y/412.)
	_zoom=lerpf(initial,1.66,k)
	var extent:=Vector2(380,412)*_zoom
	var center:=room*.5-stip*_zoom
	_origin=Vector2(0,top)+center.clamp(room-extent,Vector2.ZERO)

func _p(pt:Vector2)->Vector2:return _origin+pt*_zoom

func _path(vertices:Array)->PackedVector2Array:
	var out:=PackedVector2Array()
	for pair in vertices:out.append(_p(Vector2(pair[0],pair[1])))
	return out

func _word(at:Vector2,line:String,pt:int,ink:Color,edge:=false)->void:
	if edge:draw_string_outline(_font,at,line,HORIZONTAL_ALIGNMENT_LEFT,-1,pt,4,LAND)
	draw_string(_font,at,line,HORIZONTAL_ALIGNMENT_LEFT,-1,pt,ink)

func _terrain()->void:
	draw_rect(Rect2(Vector2.ZERO,size),LAND)
	draw_colored_polygon(_path([[0,94],[49,105],[78,88],[109,87],[134,97],[147,129],[115,164],[63,179],[29,162],[0,183]]),Color("d4daba"))
	draw_colored_polygon(_path([[312,259],[357,232],[390,226],[390,419],[319,419],[294,387],[299,337],[290,298]]),Color("d4daba"))
	for i in 11:
		draw_line(_p(Vector2(i*42,0)),_p(Vector2(i*42,412)),Color("57695221"))
		draw_line(_p(Vector2(0,i*42)),_p(Vector2(380,i*42)),Color("57695221"))
	for i in 28:
		var x:=80.+float((i*37)%57)
		var y:=105.+float((i*23)%40)
		draw_polyline(_path([[x-3,y],[x,y-3],[x+3,y]]),Color("8198688f"),1.,true)
	draw_colored_polygon(_path(COAST),WATER)
	var coast:=_path(COAST)
	draw_polyline(coast,SEA,1.1,true)
	draw_colored_polygon(_path([[87,32],[95,24],[102,28],[100,35],[90,36]]),LAND)
	draw_colored_polygon(_path([[106,16],[111,12],[112,35],[106,38]]),LAND)
	draw_polyline(_path(RHINE),WATER,6.6*_zoom,true)
	draw_polyline(_path([[-2,236],[45,222],[100,218],[106,248],[91,283],[83,322],[79,342],[28,347],[-3,360]]),WATER,3.*_zoom,true)
	draw_polyline(_path([[151,188],[133,177],[106,179],[94,170],[68,177],[-2,165]]),WATER,3.8*_zoom,true)
	draw_polyline(_path(RIVER),WATER,4.7*_zoom,true)
	draw_polyline(_path([[390,19],[284,46],[236,70],[196,61],[147,59]]),WATER,2.4*_zoom,true)
	for node in [[24,54,"Zuiderzee"],[103,83,"IJssel"],[264,290,"Rijn"],[35,317,"Maas"],[26,186,"Waal"]]:
		var start:=_p(Vector2(node[0],node[1]))
		if compact and (node[2] in ["Maas","Waal"] or start.y<56.):continue
		if start.x>2. and start.y>16. and start.y<size.y-3.:_word(start,node[2],13,SEA,true)

func _route()->void:
	for i in range(1,8):
		var segment:=_segment(i)
		var marked:=terug and i!=7
		var line:Color=SEA if marked else RED
		if i>halte:line=line.lerp(LAND,.47)
		var path:=PackedVector2Array()
		for q in segment:path.append(_p(q))
		draw_polyline(path,PAPER,5.5,true)
		if marked:draw_polyline(path,line,2.9,true)
		else:
			for n in range(1,path.size()):
				draw_dashed_line(path[n-1],path[n],line,2.7,4.6,true,true)
		var mid:=_along(path,.5)
		var dir:=mid.direction_to(_along(path,.55))
		var v:=dir.orthogonal()
		draw_colored_polygon(PackedVector2Array([mid+dir*5.,mid-dir*4. + v*4.,mid-dir*4. - v*4.]),line)
	var head:=_p(stip)
	draw_circle(head,12.+1.8*sin(tijd*2.7),Color("ac412743"),true,-1.,true)
	draw_circle(head,9.5,RED,false,1.3,true)
	labels.clear()
	for i in POINTS.size():
		var pt:=_p(POINTS[i])
		var alt:=i==(6 if zutphen else 8)
		var current:=plek==i
		var right:=i in [5,6,8] or (compact and i==7)
		var name:String=NAMES[i]
		var font_size:=16 if not compact else 17
		var width:=_font.get_string_size(name,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size).x
		var anchor:=pt+Vector2(16. if right else -16. - width,5.)
		if i==6:anchor.y-=6.
		if i==5:anchor.y+=6.
		if compact and i in [0,1] and anchor.x<161.:anchor.x=161.
		var rect:=Rect2(anchor-Vector2(5,16),Vector2(width+10,22))
		var link:=Vector2(rect.position.x if right else rect.end.x,rect.get_center().y)
		if alt:
			draw_circle(pt,4.,INK,false,1.4,true)
		else:
			draw_line(pt,link,INK,1.,true)
			draw_circle(pt,5.,INK,true,-1.,true)
			draw_circle(pt,3.,PAPER,true,-1.,true)
		if rect.position.y<(39. if compact else 1.) or rect.end.y>size.y or rect.position.x<1. or rect.end.x>=379.:continue
		if compact and rect.intersects(Rect2(prent.position,prent.size*prent.scale)):continue
		labels[i]=rect
		if current:draw_rect(rect,INK)
		_word(anchor,name,font_size,GOLD if current else (Color("616f65") if alt else INK),not current)
	draw_circle(head,7.,PAPER,true,-1.,true)
	draw_circle(head,5.2,RED,true,-1.,true)

func _key()->void:
	var x:=351.
	var y:=65. if compact else 26.
	_word(Vector2(x-5,y),"N",14,INK,true)
	draw_colored_polygon(PackedVector2Array([Vector2(x,y+5),Vector2(x-6,y+25),Vector2(x,y+21),Vector2(x+6,y+25)]),INK)
	if compact:
		draw_rect(Rect2(0,0,380,39),INK)
		_word(Vector2(10,25),kop,15,MINT if terug and halte!=7 else GOLD)
		_word(Vector2(331,25),str(halte+1)+" / 8",15,PAPER)
		draw_rect(Rect2(prent.position,prent.size*prent.scale).grow(2.),INK)
		return
	draw_rect(Rect2(380,0,440,412),INK)
	var accent:=MINT if terug and halte!=7 else GOLD
	_word(Vector2(401,29),kop,15,accent)
	_word(Vector2(743,29),"0%d / 08"%[halte+1],15,PAPER)
	_word(Vector2(400,68),plaats,28,PAPER)
	for i in 8:
		var x0:=402.+i*56.
		if i>0:draw_line(Vector2(x0-56.,272),Vector2(x0,272),accent if i<=halte else Color("587276"),1.8)
		if i==halte:draw_circle(Vector2(x0,272),8.,accent,false,1.4,true)
		draw_circle(Vector2(x0,272),4.,accent if i<=halte else Color("587276"),true,-1.,true)
	# Presentation mode hides the normal reading column. Keep the
	# explanation on screen there without duplicating it in the atlas.
	if expanded and (_pane==Vector2.ZERO or _date_above):
		for i in _lines.size():_word(Vector2(402,306+i*21),_lines[i],16,PAPER)
	else:
		var next:String="Hierna  ·  "+NAMES[_stop(halte+1)] if halte<7 else ("Terug bij Sint-Pantaleon" if terug else "Hierna  ·  Aan land op Urk")
		_word(Vector2(402,311),next,19,accent)
		draw_rect(Rect2(401,335,42,14),LAND)
		draw_dashed_line(Vector2(404,342),Vector2(440,342),RED,2.6,4.5)
		_word(Vector2(452,347),"Gereconstrueerde route",15,PAPER)
		if terug:
			draw_rect(Rect2(401,367,42,14),LAND)
			draw_line(Vector2(404,374),Vector2(440,374),SEA,2.9)
			_word(Vector2(452,379),"Volgorde volgens het register",15,PAPER)
		else:
			draw_circle(Vector2(422,374),4.,PAPER,false,1.4,true)
			_word(Vector2(452,379),"Andere mogelijkheid  ·  "+NAMES[6 if zutphen else 8],15,PAPER)
	draw_rect(Rect2(0,0,820,412),Color("c4b998"),false,2.)

func _draw()->void:
	if halte<0:return
	_camera()
	_terrain()
	_route()
	_key()
