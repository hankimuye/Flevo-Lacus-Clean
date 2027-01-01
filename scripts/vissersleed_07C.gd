extends "res://scripts/reiskaart_07C.gd"
## Four illustrations, two calendar dates. Everything including the view
## over the wall is a function of the selected moment, also on rewind.
const SCENES:={
	"storm":["Noordzee","Nacht van 5 op 6 maart 1883"],
	"thuis":["Urk","Maart 1883"],
	"namen":["De namen op de muur","Urk  ·  11 mei 1968"],
	"monument":["Het Vissersmonument","Urk  ·  11 mei 1968"]
}
var ramp:=preload("res://scripts/rampjaar_07C.gd").new()
var gedenkteken:=preload("res://scripts/vissersmonument_07C.gd").new()
var scene:=""
var _duur:=0.

func _init()->void:
	prent=Control.new()
	prent.mouse_filter=MOUSE_FILTER_IGNORE
	prent.clip_contents=true
	prent.add_child(ramp)
	prent.add_child(gedenkteken)

func _layout_content(room:Vector2)->void:
	# Trim only the outer edges of the panorama on portrait phones.
	var width:=clampf(412.*room.x/room.y,610.,820.) if compact and not _date_above else FRAME.x
	size=Vector2(width,FRAME.y)
	prent.size=Vector2(width,320.)
	_framing()

func _framing()->void:
	ramp.position=Vector2((size.x-FRAME.x)*.5,0.)
	# Follow the tablets from the left, widening the view to the woman.
	# Hold the complete figure for the entire second caption.
	var u:=smoothstep(0.,.95,tijd/maxf(_duur,.01)) if scene=="namen" else 1.
	var zoom:=lerpf(2.45,1.,u)
	gedenkteken.scale=Vector2.ONE*zoom
	# Raise the view before the figure enters from the right.
	var left:=18.*(1.-smoothstep(0.,.45,u))+(FRAME.x-size.x)*.5*smoothstep(.45,1.,u)
	var top:=135.*(1.-smoothstep(0.,.62,u))
	gedenkteken.position=-Vector2(left,top)*zoom

func toon(lens:String,elapsed:float,duration:float,body:String,monument_time:float)->void:
	if not visible:formaat()
	show()
	scene=lens
	tijd=elapsed
	_duur=duration
	_framing()
	ramp.visible=scene=="storm" or scene=="thuis"
	gedenkteken.visible=not ramp.visible
	if ramp.visible:ramp.toon(scene=="thuis",tijd)
	else:gedenkteken.toon(monument_time)
	if tekst!=body:
		tekst=body
		_lines=_wrap(body,774.,18)
	queue_redraw()

func _draw()->void:
	if not SCENES.has(scene):return
	draw_rect(Rect2(Vector2.ZERO,size),INK)
	if expanded and (_pane==Vector2.ZERO or _date_above):
		for i in _lines.size():_word(Vector2(22,345+i*24),_lines[i],18,PAPER)
	else:
		var big:=compact
		_word(Vector2(23,358),SCENES[scene][0],29 if big else 26,PAPER)
		_word(Vector2(24,391),SCENES[scene][1],23 if big else 20,GOLD)
		var label:="Illustratie"
		var w:=_font.get_string_size(label,HORIZONTAL_ALIGNMENT_LEFT,-1,18).x
		_word(Vector2(size.x-22.-w,391),label,18,MINT)
	draw_line(Vector2(0,320),Vector2(size.x,320),GOLD,2.)
