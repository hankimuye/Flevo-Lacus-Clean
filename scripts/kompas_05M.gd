extends Control
## Compact bearing control for both viewports. The letter stays upright.
signal step_requested(direction:int)
signal north_requested
var left_button:=Button.new()
var right_button:=Button.new()
var north_button:=Button.new()
var north:=Vector2.UP
var _font:=ThemeDB.fallback_font
const INK:=Color("#142e39f5")
const MINT:=Color("#9dded0")
const IVORY:=Color("#faf7e9")
const CENTRE:=Vector2(89.,23.)

func _ready()->void:
	name="Kijkrichting"
	size=Vector2(180.,46.)
	mouse_filter=MOUSE_FILTER_STOP
	for item in [[left_button,"Links",2.,60.,-1,"A"],[right_button,"Rechts",116.,62.,1,"D"]]:
		var button:Button=item[0]
		add_child(button)
		button.position=Vector2(item[2],4.)
		button.size=Vector2(item[3],38.)
		button.text=item[1]
		button.add_theme_font_size_override("font_size",14)
		button.tooltip_text="Draai de camera naar %s (%s). Je kunt ook op de kaart slepen."%[button.text.to_lower(),item[5]]
		for pair in [["normal",Color.TRANSPARENT],["hover",Color("#375965")],["pressed",MINT],["hover_pressed",MINT]]:
			var style:=StyleBoxFlat.new()
			style.bg_color=pair[1]
			style.set_corner_radius_all(7)
			button.add_theme_stylebox_override(pair[0],style)
		button.add_theme_color_override("font_color",IVORY)
		button.add_theme_color_override("font_pressed_color",INK)
		button.add_theme_color_override("font_hover_pressed_color",INK)
		button.pressed.connect(step_requested.emit.bind(item[4]))
		button.mouse_default_cursor_shape=CURSOR_POINTING_HAND
	add_child(north_button)
	north_button.position=CENTRE-Vector2(23.,23.)
	north_button.size=Vector2(46.,46.)
	north_button.flat=true
	north_button.tooltip_text="Zet het noorden weer boven (N)"
	north_button.mouse_default_cursor_shape=CURSOR_POINTING_HAND
	for mode in ["normal","hover","pressed","hover_pressed"]:
		north_button.add_theme_stylebox_override(mode,StyleBoxEmpty.new())
	north_button.pressed.connect(north_requested.emit)
	north_button.mouse_entered.connect(queue_redraw)
	north_button.mouse_exited.connect(queue_redraw)

func refresh(cam:Camera3D)->void:
	var b:=cam.basis
	var direction:=Vector2(-b.x.z,b.y.z).normalized()
	if not direction.is_equal_approx(north):
		north=direction
		queue_redraw()

func _draw()->void:
	var back:=StyleBoxFlat.new()
	back.bg_color=INK
	back.set_corner_radius_all(10)
	draw_style_box(back,Rect2(Vector2.ZERO,size))
	var c:=CENTRE
	var hover:=north_button.is_hovered()
	draw_circle(c,20.,Color("#375965") if hover else Color("#203d49"),true,-1,true)
	draw_arc(c,19.5,0.,TAU,72,Color("#80b4ba"),1.,true)
	for i in 8:
		var ray:=north.rotated(i*TAU/8.)
		draw_line(c+ray*16.,c+ray*19.,Color("#80b4ba"),1.,true)
	var turn:=north.angle()
	draw_arc(c,19.5,turn-.35,turn+.35,16,MINT,3.4,true)
	draw_circle(c+north*14.,2.5,MINT,true,-1.,true)
	draw_string(_font,c+Vector2(-10.,5.),"N",HORIZONTAL_ALIGNMENT_CENTER,20.,15,IVORY)
