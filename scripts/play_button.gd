extends RefCounted
## A stable, high-contrast control. Draw the symbols so they also work with
## the compact web font and keep the full Dutch name available to keyboards.
static func install(button: Button) -> void:
	button.custom_minimum_size = Vector2(122, 38)
	button.add_theme_font_size_override("font_size", 16)
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	for state in ["normal", "hover", "pressed", "hover_pressed"]:
		var box := StyleBoxFlat.new()
		box.set_corner_radius_all(7)
		box.content_margin_left = 30
		box.content_margin_right = 6
		box.bg_color = Color("#f1c87d") if state == "normal" else Color("#ffe3ab")
		button.add_theme_stylebox_override(state, box)
	for name in ["font_color", "font_hover_color", "font_pressed_color", "font_hover_pressed_color", "font_focus_color"]:
		button.add_theme_color_override(name, Color("#102d36"))
	button.draw.connect(draw_symbol.bind(button))

static func draw_symbol(button: Button) -> void:
	var c := Vector2(19, button.size.y * 0.5)
	var ink := Color("#102d36")
	if button.text == "Pauze":
		for dx in [-6, 2]:
			button.draw_rect(Rect2(c + Vector2(dx, -7), Vector2(4, 14)), ink)
	else:
		button.draw_colored_polygon(PackedVector2Array([c + Vector2(-5, -8),
				c + Vector2(8, 0), c + Vector2(-5, 8)]), ink)
