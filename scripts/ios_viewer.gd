extends CanvasLayer
## Native layout over the same timeline, camera and landscape as the desktop atlas.
## Only the display adapter knows about physical pixels and safe insets.
signal map_layout_changed

const Gestures = preload("res://scripts/ios_gestures.gd")
const PlayStyle = preload("res://scripts/play_button.gd")
const INK := Color("#102b36")
const TEAL := Color("#1e4450")
const LIGHT := Color("#fff9eb")
const MINT := Color("#99dfd0")
const GOLD := Color("#f1c87d")
const WIDE_COLUMN_MIN := 660.
const PHONE_BUTTON := 44
var app
var gestures := Gestures.new()
var surface := preload("res://scripts/ios_map.gd").new()
var content := Control.new()
var info := Panel.new()
var controls := HBoxContainer.new()
var transport_bg := Panel.new()
var head := HBoxContainer.new()
var navigation := HBoxContainer.new()
var drawer := Panel.new()
var sheet := PanelContainer.new()
var rows := VBoxContainer.new()
var scroll := ScrollContainer.new()
var story_scroll := ScrollContainer.new()
var map := Control.new()
var play: Button
var home: Button
var angle: Button
var chapters: Button
var menu: Button
var back: Button
var clock := HSlider.new()
var scenario := HSlider.new()
var date: Label
var elapsed: Label
var directions: Label
var category: Label
var heading: Label
var description: Label
var credit: Label
var title: Label
var summary: VBoxContainer
var small_date: Label
var small_elapsed: Label
var panel_title: Label
var panel_close: Button
var area := Rect2()
var map_rect := Rect2()
# Bounds for artwork in map-local points. Only terrain can extend behind
# the phone cutout and the floating transport in the large map view.
var safe_map := Rect2()
var _touch_map := Rect2()
var _phone := false
var _last_bounds := Rect2()
var _last_size := Vector2.ZERO
var _last_scale := -1.0
var _changing_density := false
var _archive := false
var _original_transform := Transform2D.IDENTITY
var _first := true
var _last_story := ""
var _last_body := ""
var _landscape := false
var _wide_map := false
var mini_date: Label

func _box(fill: Color, radius: int = 0, inset: int = 0) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.set_corner_radius_all(radius)
	style.set_content_margin_all(inset)
	return style

func _button(parent: Control, caption: String, callback: Callable, w: int = 0) -> Button:
	var btn := Button.new()
	btn.text = caption
	btn.custom_minimum_size = Vector2(w, 46)
	btn.focus_mode = Control.FOCUS_NONE
	btn.action_mode = BaseButton.ACTION_MODE_BUTTON_RELEASE
	# Let a swipe over a list entry reach its ScrollContainer.
	if parent == rows or rows.is_ancestor_of(parent):
		btn.mouse_filter = Control.MOUSE_FILTER_PASS
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn.add_theme_stylebox_override("normal", _box(TEAL, 10, 8))
	for style in ["pressed", "hover", "hover_pressed"]:
		btn.add_theme_stylebox_override(style, _box(Color("#32606a"), 10, 8))
	btn.add_theme_font_size_override("font_size", 16)
	btn.add_theme_color_override("font_color", LIGHT)
	btn.pressed.connect(callback)
	parent.add_child(btn)
	return btn

func _label(parent: Control, caption: String, pt: int, color: Color, wrap := false) -> Label:
	var label := Label.new()
	label.text = caption
	label.add_theme_font_size_override("font_size", pt)
	label.add_theme_color_override("font_color", color)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART if wrap else TextServer.AUTOWRAP_OFF
	label.clip_text = not wrap
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	parent.add_child(label)
	return label

func _fill(node: Control, padding: float = 0.) -> void:
	node.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	node.offset_left = padding
	node.offset_right = -padding
	node.offset_top = padding
	node.offset_bottom = -padding

func _stack(parent: Control, gap: int) -> VBoxContainer:
	var stack := VBoxContainer.new()
	parent.add_child(stack)
	stack.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	stack.add_theme_constant_override("separation", gap)
	return stack

func _transport() -> void:
	content.add_child(transport_bg)
	transport_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	transport_bg.add_theme_stylebox_override("panel", _box(Color("#102b36e8"), 13))
	transport_bg.hide()
	content.add_child(controls)
	controls.add_theme_constant_override("separation", 10)
	play = _button(controls, "Afspelen", app._play_here)
	PlayStyle.install(play)
	play.custom_minimum_size = Vector2(122, 48)
	for line in [clock, scenario]:
		controls.add_child(line)
		line.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		line.custom_minimum_size = Vector2(66, 48)
		line.focus_mode = Control.FOCUS_NONE
		line.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		line.add_theme_stylebox_override("slider", _box(Color("#366270"), 4, 3))
		for key in ["grabber_area", "grabber_area_highlight"]:
			line.add_theme_stylebox_override(key, _box(MINT, 4, 3))
	app.interface.link_timeline(clock)
	scenario.max_value = app.DURATION_V
	scenario.step = .01
	scenario.value_changed.connect(app.presentation._future_seek)
	scenario.hide()
	menu = _button(controls, "Menu", _show_menu, 68)
	back = _button(controls, "Terug naar 3D", _return_to_map, 138)
	back.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	back.hide()

func _build_info() -> void:
	content.add_child(info)
	info.add_theme_stylebox_override("panel", _box(INK, 16))
	var col := _stack(info, 6)
	_fill(col, 10.)
	col.add_child(head)
	title = _label(head, "FLEVO LACUS", 16, MINT)
	summary = _stack(head, 0)
	small_date = _label(summary, "", 18, GOLD)
	small_elapsed = _label(summary, "", 13, MINT)
	home = _button(head, "Atlas", _home, 68)
	date = _label(col, "", 23, GOLD)
	elapsed = _label(col, "", 14, MINT)
	story_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	story_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	col.add_child(story_scroll)
	story_scroll.scroll_started.connect(app._pause)
	var text := _stack(story_scroll, 5)
	category = _label(text, "", 13, MINT, true)
	heading = _label(text, "", 20, LIGHT, true)
	description = _label(text, "", 16, Color("#deeeea"), true)
	directions = _label(col, "Veeg om te draaien. Beweeg twee vingers uit elkaar om in te zoomen.", 14, MINT, true)
	col.add_child(navigation)
	navigation.add_theme_constant_override("separation", 7)
	chapters = _button(navigation, "Periodes", _show_periods, 94)
	chapters.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	angle = _button(navigation, "Boven", _look, 83)
	angle.size_flags_horizontal = Control.SIZE_EXPAND_FILL

func _build_drawer() -> void:
	content.add_child(drawer)
	drawer.add_theme_stylebox_override("panel", _box(Color("#071e2ae8")))
	drawer.mouse_filter = Control.MOUSE_FILTER_STOP
	drawer.add_child(sheet)
	sheet.add_theme_stylebox_override("panel", _box(INK, 16, 12))
	var col := _stack(sheet, 8)
	var line := HBoxContainer.new()
	col.add_child(line)
	panel_title = _label(line, "", 19, MINT)
	panel_close = _button(line, "Sluiten", _close, 78)
	col.add_child(scroll)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.scroll_deadzone = 8
	scroll.add_child(rows)
	rows.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rows.add_theme_constant_override("separation", 6)
	drawer.hide()

func install(viewer) -> void:
	app = viewer
	surface.install(app)
	_original_transform = app.interface.transform
	layer = app.interface.layer + 5
	process_priority = 5
	add_child(content)
	content.mouse_filter = Control.MOUSE_FILTER_IGNORE
	content.add_child(map)
	map.mouse_filter = Control.MOUSE_FILTER_STOP
	map.clip_contents = true
	credit = _label(map, "", 11, LIGHT)
	app.board.mobile_credits = true
	app.board.names.queue_redraw()
	credit.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	credit.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	credit.add_theme_constant_override("outline_size", 4)
	credit.add_theme_color_override("font_outline_color", INK)
	mini_date = _label(map, "", 16, GOLD)
	mini_date.add_theme_stylebox_override("normal", _box(INK, 7, 6))
	mini_date.position = Vector2(6., 6.)
	mini_date.hide()
	_build_info()
	_transport()
	_build_drawer()
	var hud: Control = app.presentation.hud
	hud.modulate.a = 0.
	hud.mouse_behavior_recursive = Control.MOUSE_BEHAVIOR_DISABLED
	hud.focus_behavior_recursive = Control.FOCUS_BEHAVIOR_DISABLED
	get_window().focus_exited.connect(_suspend)
	get_viewport().size_changed.connect(_resize)
	_resize()
	tick()
	if DisplayServer.get_name() != "headless":
		RenderingServer.frame_post_draw.connect(_first_draw, CONNECT_ONE_SHOT)

func _first_draw() -> void:
	print("FLEVO_IOS_READY ", content.size, " ", map_rect)

func _suspend() -> void:
	gestures.reset()
	if is_instance_valid(app):
		app._pause()
		app._cancel_orbit()

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		_suspend()
	if what == NOTIFICATION_APPLICATION_RESUMED and is_inside_tree():
		_resize.call_deferred()

func _resize() -> void:
	if _changing_density or not is_instance_valid(app): return
	var pixels := Vector2(get_window().size)
	var safe := Rect2(Vector2.ZERO, pixels)
	var density := 1.0
	if OS.has_feature("ios"):
		density = maxf(DisplayServer.screen_get_scale(), 1.)
		var display := Rect2(DisplayServer.get_display_safe_area())
		display.position -= Vector2(DisplayServer.window_get_position())
		if display.intersects(safe): safe = safe.intersection(display)
	layout(pixels, safe, density)

func _size_controls(height: int) -> void:
	# Keep the tappable areas at least 44 points high, even on a small phone.
	for button: Button in [home, chapters, angle, menu, back, play]:
		button.add_theme_font_size_override("font_size", 15 if _phone else 16)
		button.custom_minimum_size.y = mini(height, 46) if button in [home, chapters, angle] else height
	play.custom_minimum_size.x = 112 if _phone else 122
	for button: Button in [home, menu]:
		button.custom_minimum_size.x = 60 if _phone else 68
	for line: HSlider in [clock, scenario]:
		line.custom_minimum_size.y = height
	var narrow := _phone and content.size.x < 360.
	heading.add_theme_font_size_override("font_size", 17 if narrow else (18 if _phone else 20))
	description.add_theme_font_size_override("font_size", 14 if narrow else (15 if _phone else 16))
	description.add_theme_constant_override("line_spacing", 0 if narrow else (1 if _phone else 3))
	mini_date.add_theme_font_size_override("font_size", 15 if _phone else 16)
	# One navigation row leaves the full story column for dates and text.
	var together := _phone and (not _landscape or content.size.x >= WIDE_COLUMN_MIN)
	var parent := navigation if together else head
	if home.get_parent() != parent:
		home.reparent(parent, false)
		if together: navigation.move_child(home, 0)
	home.size_flags_horizontal = Control.SIZE_EXPAND_FILL if together else Control.SIZE_FILL
	_fill(head.get_parent(), 6. if _phone else 10.)
	head.get_parent().add_theme_constant_override("separation", 4 if _phone else 6)
	category.get_parent().add_theme_constant_override("separation", 3 if _phone else 5)

func layout(pixels: Vector2, safe: Rect2, density: float) -> void:
	if pixels.x <= 0. or pixels.y <= 0. or not safe.has_area(): return
	var view := get_viewport().get_visible_rect().size
	if view.x <= 0. or view.y <= 0.: return
	gestures.reset()
	_last_size = pixels
	_last_bounds = safe
	_last_scale = density
	# The atlas stretches a 1280 × 720 canvas. The text is laid out in
	# points instead, so rasterise fonts at the display's actual density.
	# Changing oversampling emits size_changed synchronously. A second
	# layout here would discard the safe rectangle supplied by the caller.
	if not is_equal_approx(get_viewport().oversampling_override, density):
		_changing_density = true
		get_viewport().oversampling_override = density
		_changing_density = false
	# Controls use the safe area in points. The landscape can continue
	# underneath the cutout, including when the phone is rotated.
	var points := (safe.size / density).floor()
	var sx := view / pixels
	content.scale = sx * density
	content.position = (safe.position / density) * content.scale
	content.size = points
	_phone = minf(pixels.x, pixels.y) / density < 600.
	_landscape = points.x > points.y
	var wide := _landscape and _wide_map
	var height := PHONE_BUTTON if _phone else 48
	_size_controls(height)
	var gap := 6. if _phone else 10.
	var pad := 4. if _phone else gap
	area = Rect2(Vector2.ONE * gap, points - Vector2.ONE * gap * 2.)
	var width := area.size.x
	controls.position = Vector2(gap, points.y - pad - height)
	controls.size = Vector2(width, height)
	controls.add_theme_constant_override("separation", int(gap))
	var screen := Rect2(-safe.position / density, pixels / density)
	drawer.position = screen.position
	drawer.size = screen.size
	sheet.size = area.size.min(Vector2(620, 860))
	sheet.position = (points - sheet.size) * .5 - drawer.position
	var room := Vector2(width, controls.position.y - gap * 2.)
	var pane := Rect2(area.position, room)
	info.visible = not _archive and not wide
	mini_date.visible = wide
	if _landscape and not wide:
		var col := clampf(roundf(width * .265), 222., 310.)
		if _phone and points.x >= WIDE_COLUMN_MIN: col = 264.
		pane.size.x = width - col - gap
		info.position = Vector2(pane.end.x + gap, gap)
		info.size = Vector2(col, room.y)
	elif not _landscape:
		# Stable height across shots, including when the title wraps.
		var story_height := clampf(roundf(room.y * .38), 254. if _phone else 224., 302.)
		pane.size.y = maxf(1., room.y - gap - story_height)
		if not _phone: pane.size.y = minf(width, pane.size.y)
		info.position = Vector2(gap, pane.end.y + gap)
		info.size = Vector2(width, room.y - pane.size.y - gap)
	var compact := _phone or info.size.y < 380.
	title.visible = not compact
	summary.visible = compact
	date.visible = not compact
	small_date.add_theme_font_size_override("font_size", 14 if info.size.x < 260. else (17 if _phone else 18))
	directions.visible = not _phone and info.size.y >= 430.
	if _phone:
		var end := pane.end
		if not _landscape or wide: end.x = screen.end.x
		if wide: end.y = screen.end.y
		pane = Rect2(screen.position, end - screen.position)
		if _landscape and not wide:
			info.position.y = 0.
			info.size.y = pane.end.y
	map.position = pane.position
	map.size = pane.size
	_touch_map = pane
	_touch_map.end.y = minf(pane.end.y, controls.position.y - gap)
	safe_map = _touch_map.intersection(Rect2(Vector2.ZERO, points))
	safe_map.position -= map.position
	transport_bg.position = controls.position - Vector2.ONE * pad
	transport_bg.size = controls.size + Vector2.ONE * pad * 2.
	transport_bg.visible = _phone and wide and not _archive
	mini_date.position = safe_map.position + Vector2(6., 6.)
	_fit_stamp()
	surface.resize(map.size, safe_map)
	map_rect = map.get_global_rect()
	credit.position = Vector2(safe_map.position.x + 4., safe_map.end.y - 58.)
	credit.size = Vector2(safe_map.size.x - 10., 54.)
	_fit_surface()
	map_layout_changed.emit()

func _fit_surface() -> void:
	if not is_instance_valid(app): return
	if _archive:
		# Keep both the reference map and the large return action reachable.
		var screen := get_viewport().get_visible_rect().size
		var room := Vector2(area.size.x, controls.position.y - area.position.y * 2.) * content.scale
		var scale_factor := minf(room.x / screen.x, room.y / screen.y)
		var origin := content.position + area.position * content.scale + (room - screen * scale_factor) * .5
		app.interface.transform = Transform2D.IDENTITY.scaled(Vector2.ONE * scale_factor).translated(origin)
		return
	app.interface.transform = _original_transform
	if not app.presentation.active: return
	surface.sync()
	var zoom: Vector2 = map_rect.size / app.field.size
	app.ui.scale = zoom
	app.ui.position = map_rect.position - app.field.position * zoom
	if is_instance_valid(app.get("gewesten")):
		app.gewesten.fit_mobile(map.size, mini_date.visible, safe_map)
	if is_instance_valid(app.get("keulen")):
		app.keulen.fit_mobile(map.size, mini_date.visible, safe_map)
	if is_instance_valid(app.get("dienen")):
		app.dienen.fit_mobile(map.size, mini_date.visible, safe_map)
	if is_instance_valid(app.get("bagger")):
		app.bagger.fit_mobile(map.size, mini_date.visible, safe_map)
	if is_instance_valid(app.get("vissersleed")):
		app.vissersleed.fit_mobile(map.size, mini_date.visible, safe_map)

func _process(_delta: float) -> void:
	if OS.has_feature("ios"): _resize_if_needed()
	tick()

func _resize_if_needed() -> void:
	# Rotation may update the insets one frame after the window size.
	var r := Rect2(DisplayServer.get_display_safe_area())
	r.position -= Vector2(DisplayServer.window_get_position())
	var size := Vector2(get_window().size)
	var frame := Rect2(Vector2.ZERO, size)
	r = r.intersection(frame) if r.intersects(frame) else frame
	if _last_size != size or r != _last_bounds or _last_scale != maxf(1.,DisplayServer.screen_get_scale()):
		_resize()

func _fit_stamp() -> void:
	var font := mini_date.get_theme_font("font")
	var pt := mini_date.get_theme_font_size("font_size")
	var width := ceilf(font.get_string_size(mini_date.text, HORIZONTAL_ALIGNMENT_LEFT, -1, pt).x)
	mini_date.size = Vector2(minf(width + 16., safe_map.size.x - 12.), 36.)

func _header_shows(caption: String) -> bool:
	# In narrow landscape the interval is only available in the story.
	var interval := small_elapsed if summary.visible else elapsed
	if interval.is_visible_in_tree() and interval.text == caption: return true
	var stamp := small_date if summary.visible else date
	if not stamp.is_visible_in_tree(): return false
	return stamp.text.nocasecmp_to(caption) == 0 or (caption.is_valid_int() and stamp.text == caption + " n.Chr.")

func _update_dates(future: bool) -> void:
	var year: String = app.interface.date_label.text
	var cue: String = app.evidence.text
	var parallel := cue.begins_with("INTUSSEN · ")
	# A tour shot can span decades while the text describes one event.
	# Keep the slider's exact map date when exploring the atlas freely.
	if not future and app.journey != app.Leg.OFF and app.beeld >= 0:
		if parallel:
			year = "Intussen · " + cue.trim_prefix("INTUSSEN · ")
		elif _phone and cue.is_valid_int() and year.trim_suffix(" n.Chr.").is_valid_int():
			year = cue + (" n.Chr." if year.ends_with(" n.Chr.") else "")
	var stamp := year + " · toekomstbeeld" if future else year
	if date.text != stamp:
		date.text = stamp
		mini_date.text = stamp
		_fit_stamp()
		small_date.text = year + " · scenario" if future else year
		date.add_theme_font_size_override("font_size", 17 if stamp.length() > 17 else 22)
	var detail: String = app.presentation.elapsed.text
	var useful := not detail.is_empty() and detail != "Intussen" and not (_phone and detail.ends_with("jaar verstreken"))
	elapsed.text = detail
	small_elapsed.text = detail
	elapsed.visible = not summary.visible and useful
	small_elapsed.visible = info.size.x >= 278. and useful
	category.text = cue
	category.visible = not cue.is_empty() and not _header_shows(cue)

func tick() -> void:
	if not is_instance_valid(app): return
	var archive: bool = not app.canvas.visible
	if _archive != archive or _first:
		_close()
		_archive = archive
		_first = false
		info.visible = not archive and not (_landscape and _wide_map)
		map.visible = not archive
		transport_bg.visible = _phone and mini_date.visible and not archive
		menu.visible = not archive
		back.visible = archive
		_fit_surface()
	if not archive and not app.presentation.active and app._can_turn():
		app.presentation.toggle()
	_fit_surface()
	var future: bool = not archive and app.board.morgen.lesson and app.on_bult
	scenario.visible = future and app.journey == app.Leg.OFF
	clock.visible = not archive and not scenario.visible
	if scenario.visible: scenario.set_value_no_signal(app.board.morgen.seconds)
	play.text = app.play.text
	if archive: return
	_update_dates(future)
	var above: bool = app.board.overhead if app.board.visible else app.field.angle == "top"
	angle.text = "Schuin" if above else "Boven"
	credit.visible = app.board.visible and app.board.in_works and app.board.buurten.is_visible_in_tree() and app.board.camera.get_cull_mask_value(19)
	if credit.visible:
		var caption: String = app.board.buurten.CREDIT
		if safe_map.size.x < 390.: caption = caption.replace("  ·  ", "\n")
		if app.board.buurten.detail: caption = "© 3DBAG by tudelft3d and 3DGI\n" + caption
		credit.text = caption
	var story: String = app.topic.text
	if story != _last_story or app.intro.text != _last_body:
		story_scroll.scroll_vertical = 0
		_last_story = story
		_last_body = app.intro.text
	heading.text = story
	description.text = app.intro.text

func _input(event: InputEvent) -> void:
	if drawer.visible and event is InputEventKey:
		if event.pressed and event.keycode == KEY_ESCAPE: _close()
		get_viewport().set_input_as_handled()
		return
	if not is_instance_valid(app) or drawer.visible or _archive or not app._can_turn(): return
	if not (event is InputEventScreenTouch or event is InputEventScreenDrag): return
	var touch = event.duplicate()
	touch.position = (event.position - content.position) / content.scale
	var result: Dictionary = gestures.feed(touch, _touch_map)
	if not result.handled: return
	get_viewport().set_input_as_handled()
	if not is_zero_approx(result.drag.x):
		app._cancel_orbit()
		app._orient(app.bearing - result.drag.x * TAU / map.size.x)
	if not is_equal_approx(result.pinch, 1.):
		if app.board.visible:
			var b = app.board
			app._release_journey()
			b.moving = false
			b.set_process(false)
			b.current.y = clampf(b.current.y / result.pinch, minf(b.current.y,120.), maxf(b.current.y,42000.))
			b.held_view = b.current
			b.set_projection()
		else:
			app._scrub_distance(clampf(app.field.depth + log(result.pinch) * .45, 0., 1.))
	if result.pinch_end and not app.board.visible: app._settle(true)

func _look() -> void:
	var above: bool = app.board.overhead if app.board.visible else app.field.angle == "top"
	app.presentation._look(not above)

func _toggle_wide() -> void:
	_wide_map = not _wide_map
	layout(_last_size, _last_bounds, _last_scale)

func _home() -> void:
	_close()
	if _wide_map: _toggle_wide()
	app._atlas_home()
	tick()

func _return_to_map() -> void:
	if app.comparison.visible: app.comparison.close_comparison()
	if app.holocene_comparison.visible: app.holocene_comparison.close_comparison()
	app._open_east()
	tick()

func _close() -> void:
	gestures.reset()
	drawer.hide()

func _open(caption: String) -> void:
	gestures.reset()
	app._cancel_orbit()
	panel_title.text = caption
	for child in rows.get_children():
		rows.remove_child(child)
		child.queue_free()
	scroll.scroll_vertical = 0
	drawer.show()

func _perform(cb: Callable) -> void:
	_close()
	cb.call()
	tick()

func _item(caption: String, cb: Callable) -> Button:
	var btn := _button(rows, caption, _perform.bind(cb))
	btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
	btn.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return btn

func _section(caption: String) -> void:
	var node := _label(rows, caption, 14, GOLD, true)
	node.custom_minimum_size.y = 30.
	node.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM

func _show_periods() -> void:
	_open("Periodes")
	_item("Begin · ca. 200.000 v.Chr.", _home)
	_item("Heden · Heel Urk", app._districts.bind("hele_urk", true))
	for index in range(1, app.book.item_count):
		var label: String = app.book.get_item_text(index)
		if label.is_empty(): continue
		if app.book.is_item_separator(index) or app.book.is_item_disabled(index):
			_section(label)
		else:
			_item(label, app._book_date.bind(index))

func _show_menu() -> void:
	_open("Flevo Lacus")
	_item(app.journey_button.text, app._toggle_journey)
	if app.journey != app.Leg.OFF: _item("10 seconden terug", app._rewind)
	_item("Kaarten vergelijken", app._show_original)
	_item("Periodes", _show_periods)
	if _landscape:
		_item("Kaart met uitleg" if _wide_map else "Grotere kaart", _toggle_wide)
		if _wide_map:
			_item("Atlas · naar het begin", _home)
			_item(angle.text, _look)
	_section("Afspeeltempo")
	var tempos := HBoxContainer.new()
	rows.add_child(tempos)
	for rate in app.SPEEDS:
		var chip := _button(tempos, app.SPEEDS[rate], _perform.bind(app._choose_speed.bind(rate)), 44)
		chip.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		if app.speed == rate: chip.add_theme_color_override("font_color", GOLD)
	_section("Kijkrichting")
	_item("Noorden boven", app._north_up)
	if app.board.visible:
		_item("Urk", app._focus_work.bind("urk"))
		if app.harbour_button.visible: _item("Haven", app._toggle_port)
		if app.entire.visible:
			_item("Heel Urk", app._districts.bind("hele_urk"))
			_item("Oostelijke wijken", app._districts.bind("wijken"))
		if app.future_button.visible: _item(app.future_button.text, app._future_toggle)
	else:
		for key in app.route:
			if app.route[key].visible: _item(app.route[key].text, app.go.bind(key))
		if app.resume_view.visible: _item("Camera laten volgen", app._follow_here)
	_section("Kaartlagen")
	for key in app.layers.enabled:
		var on: bool = app.layers.enabled[key]
		var row := _button(rows, app.layers.NAMES[key], _switch.bind(key))
		row.text += "   ·   " + ("Aan" if on else "Uit")
		row.alignment = HORIZONTAL_ALIGNMENT_LEFT
		row.add_theme_color_override("font_color", MINT if on else LIGHT)
	if credit.visible:
		_item("Terug naar de basiskaart" if app.board.buurten.detail else "Gebouwen van 3DBAG", _building_detail)
	if app.layers.areas.visible:
		_item("Gewesten verbergen" if app.gewesten.visible else "Gewesten tonen", app._kies_gewesten.bind(not app.gewesten.visible))
	if app.layers._off_urk():
		_item("Dieptekleuren wisselen", app.layers._colour_depth.bind(not app.board.pilot.depths))
	if app.shore_key.visible or app.coast_button.visible:
		_item("Kust van nu wisselen", app._line_changed.bind(not app.field.regional.coast_on))
	_section("Over de atlas")
	_item("Bronnen en privacy", _sources)

func _building_detail() -> void:
	app.board.buurten.set_detail(not app.board.buurten.detail)
	app.board.names.queue_redraw()

func _switch(key: String) -> void:
	var offset := scroll.scroll_vertical
	app.layers.set_layer(key, not app.layers.enabled[key])
	_show_menu()
	scroll.set_deferred("scroll_vertical", offset)

func _sources() -> void:
	_open("Bronnen en privacy")
	var refs := RichTextLabel.new()
	refs.bbcode_enabled = true
	refs.fit_content = true
	refs.scroll_active = false
	refs.mouse_filter = Control.MOUSE_FILTER_PASS
	refs.add_theme_font_size_override("normal_font_size", 16)
	refs.add_theme_font_size_override("bold_font_size", 17)
	refs.text = app.refs_text.text
	refs.meta_clicked.connect(app._open_credit_link)
	rows.add_child(refs)
