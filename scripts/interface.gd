extends CanvasLayer

signal time_requested(p: float)
signal keyboard_requested(key: int, control: bool)
var slider := HSlider.new()
var date_label := Label.new()
var feedback := Label.new()
var root := Control.new()
var historical_preview := false
var historical_stop_labels: Array[String] = []
var notice := Label.new()
var modern_building_credit: HBoxContainer
var endpoint_row: HBoxContainer

func _ready() -> void:
	add_child(root)
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var header := VBoxContainer.new()
	header.position = Vector2(26,20)
	header.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(header)
	var heading := Label.new()
	heading.text = "FLEVO LACUS"
	heading.add_theme_font_size_override("font_size",25)
	header.add_child(heading)
	notice.text = "RCE 1850 / 2000 • SNAPSHOTS ONLY • SCHEMATIC RELIEF AND WATER LEVEL" if historical_preview else "SYNTHETIC DEMONSTRATION • NOT HISTORICAL GEOGRAPHY"
	notice.add_theme_font_size_override("font_size",14)
	notice.add_theme_color_override("font_color",Color("#e4d8ac"))
	header.add_child(notice)
	# Credit is part of the selected date, and must not leak into older views.
	if historical_preview:
		modern_building_credit = HBoxContainer.new()
		modern_building_credit.name = "ModernBuildingCredit"
		modern_building_credit.visible = false
		header.add_child(modern_building_credit)
		for item in [
			["© 3DBAG by tudelft3d and 3DGI","https://docs.3dbag.nl/en/copyright/"],
			["CC BY 4.0","https://creativecommons.org/licenses/by/4.0/"],
			["AHN6 Dataroom","https://www.ahn.nl/dataroom"]
		]:
			var link := LinkButton.new()
			link.text = item[0]
			link.add_theme_font_size_override("font_size",13)
			var url: String = item[1]
			link.pressed.connect(func(): OS.shell_open(url))
			modern_building_credit.add_child(link)
	var dot := ColorRect.new()
	dot.color = Color("#f1dc8a")
	root.add_child(dot)
	dot.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	dot.offset_left = -3
	dot.offset_top = -3
	dot.offset_right = 3
	dot.offset_bottom = 3
	dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var centre := Label.new()
	centre.text = "Urk"
	centre.add_theme_font_size_override("font_size",16)
	centre.add_theme_color_override("font_color",Color("#fff2bd"))
	centre.add_theme_color_override("font_shadow_color",Color("#20302a"))
	centre.add_theme_constant_override("shadow_offset_x",1)
	centre.add_theme_constant_override("shadow_offset_y",2)
	root.add_child(centre)
	centre.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	centre.offset_left = 10
	centre.offset_top = -12
	centre.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var panel := PanelContainer.new()
	root.add_child(panel)
	panel.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	panel.offset_left = 26
	panel.offset_right = -26
	panel.offset_top = -142
	panel.offset_bottom = -18
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#192734ee")
	style.corner_radius_top_left = 12
	style.corner_radius_top_right = 12
	style.corner_radius_bottom_left = 12
	style.corner_radius_bottom_right = 12
	style.content_margin_top = 12
	style.content_margin_bottom = 12
	style.content_margin_left = 18
	style.content_margin_right = 18
	panel.add_theme_stylebox_override("panel",style)
	var stack := VBoxContainer.new()
	panel.add_child(stack)
	stack.add_theme_constant_override("separation",7)
	var row := HBoxContainer.new()
	stack.add_child(row)
	date_label.add_theme_font_size_override("font_size",25)
	row.add_child(date_label)
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(spacer)
	feedback.text = "Drag the landscape to rotate"
	feedback.add_theme_font_size_override("font_size",15)
	row.add_child(feedback)
	slider.min_value = 0.0
	slider.max_value = float(historical_stop_labels.size()-1) if historical_preview else 1.0
	slider.step = 0.0
	slider.custom_minimum_size.y = 25
	slider.focus_mode = Control.FOCUS_ALL
	stack.add_child(slider)
	slider.value_changed.connect(func(p: float): time_requested.emit(p))
	slider.gui_input.connect(_slider_key.bind(slider))
	endpoint_row = HBoxContainer.new()
	stack.add_child(endpoint_row)
	var endpoint_labels: Array[String] = ["200,000 BCE","2026 CE"]
	if historical_preview:
		endpoint_labels = historical_stop_labels
	_set_endpoint_labels(endpoint_labels)

func configure_timeline_range(maximum: float, labels: Array[String]) -> void:
	slider.max_value = maximum
	_set_endpoint_labels(labels)

func _set_endpoint_labels(endpoint_labels: Array[String]) -> void:
	for child in endpoint_row.get_children():
		endpoint_row.remove_child(child)
		child.queue_free()
	for item in endpoint_labels:
		var label := Label.new()
		label.text = item
		label.add_theme_font_size_override("font_size",13)
		endpoint_row.add_child(label)
		if item != endpoint_labels[-1]:
			var gap := Control.new()
			gap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			endpoint_row.add_child(gap)

func link_timeline(other: HSlider) -> void:
	slider.share(other)
	other.gui_input.connect(_slider_key.bind(other))

func _slider_key(event: InputEvent, origin: HSlider) -> void:
	if event is InputEventKey and event.pressed:
		if event.keycode in [KEY_LEFT,KEY_RIGHT,KEY_UP,KEY_DOWN,KEY_PAGEUP,KEY_PAGEDOWN,KEY_HOME,KEY_END]:
			origin.accept_event()
			keyboard_requested.emit(event.keycode,event.ctrl_pressed)

func show_state(date_text: String, p: float) -> void:
	date_label.text = date_text
	slider.set_value_no_signal(p)
