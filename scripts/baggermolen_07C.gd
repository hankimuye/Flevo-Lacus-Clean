extends "res://scripts/reiskaart_07C.gd"
## Reveal the cutaway between the approach to the working ship and the
## departure of the tug. All motion comes from the same 17-second shot.
var actief:=false

func _init()->void:
	prent=preload("res://scripts/baggerbeeld_07C.gd").new()

func _layout_content(_room:Vector2)->void:
	var caption:=expanded and (_pane==Vector2.ZERO or _date_above)
	size=Vector2(820.,384.+(94. if caption else 0.))

func toon(seconds:float,body:String,enabled:bool)->void:
	tijd=seconds
	var weight:=smoothstep(2.35,3.05,tijd)*(1.-smoothstep(12.85,13.55,tijd))
	actief=weight>0.
	if actief and not visible:formaat()
	visible=actief and enabled
	if not actief:return
	modulate.a=weight
	prent.toon("bagger",tijd,false)
	if tekst!=body:
		tekst=body
		_lines=_wrap(body,774.,18)
	queue_redraw()

func sluit()->void:
	actief=false
	hide()

func _draw()->void:
	draw_rect(Rect2(Vector2.ZERO,size),INK)
	if size.y>384.:
		draw_line(Vector2(0,384),Vector2(820,384),GOLD,3.)
		var baseline:=438.-(_lines.size()-1)*11.
		for i in _lines.size():_word(Vector2(22,baseline+i*22),_lines[i],18,PAPER)
