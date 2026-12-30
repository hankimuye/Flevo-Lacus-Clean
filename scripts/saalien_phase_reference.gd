extends Control
## A separate, relative phase viewer. No phase polygons or absolute dates.
const DATA := "res://data_saalien_phase_trial/phases.json"
const ICE := Color("#79b9d6")
const NO_ICE := Color("#ded9c9")
const MUTED := Color("#abc0cf")
const BG := Color("#152630")
const PANEL := Color("#203744")
const ACCENT := Color("#efca82")
var records: Array = []
var reference_texture: ImageTexture
var phase_index := -1
var buttons: Array[Button] = []
var title_label: Label
var group_label: Label
var event_label: Label
var detail_label: Label
var direction_label: Label
var status_label: Label
var prev_button: Button
var next_button: Button
var map_rect: TextureRect
var ready_ok := false

func _read_register() -> bool:
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(DATA))
	if not data is Dictionary or data.get("format") != "flevo-lacus-saalien-phase-reference-v1":
		return false
	if data.get("status") != "relative_sequence_only" or data.get("phase_geometry_status") != "unavailable" or data.get("absolute_phase_dates_status") != "unqualified":
		return false
	var phases: Variant = data.get("phases")
	if not phases is Array or phases.size() != 6:
		return false
	var groups := ["Advance", "Advance", "Advance", "Turning point", "Retreat", "Retreat"]
	for i in range(6):
		var p: Variant = phases[i]
		if not p is Dictionary or p.get("id") != i+1 or p.get("group") != groups[i]:
			return false
		# Reject accidental geographic or age fields on phase records.
		for k in p:
			if k not in ["id","short","group","event","detail","direction"]: return false
		for k in ["short","event","detail","direction"]:
			if not p.get(k) is String or p[k].is_empty(): return false
	var ref: Variant = data.get("reference_extent")
	if not ref is Dictionary or ref.get("path") != "res://data_saalien/150_ice.bin" or ref.get("cells") != 400 or ref.get("spacing_m") != 4000 or ref.get("crs") != "EPSG:3035":
		return false
	var path: String = ref.path
	var raw := FileAccess.get_file_as_bytes(path)
	if raw.size() != 160000 or FileAccess.get_sha256(path) != ref.get("sha256") or ref.get("sha256") != "135736c42c3762b2c12ba906a4649af456a7c2dd9fc6e61f3f7fce523834a27b":
		return false
	var rgb := PackedByteArray()
	rgb.resize(480000)
	var count := 0
	for i in range(raw.size()):
		if raw[i] > 1: return false
		count += raw[i]
		var c := ICE if raw[i] == 1 else NO_ICE
		rgb[3*i] = roundi(c.r*255)
		rgb[3*i+1] = roundi(c.g*255)
		rgb[3*i+2] = roundi(c.b*255)
	if count != 87116 or count != ref.get("ice_cells"): return false
	for y in [199,200]:
		for x in [199,200]:
			if raw[y*400+x] != 1: return false
	reference_texture = ImageTexture.create_from_image(Image.create_from_data(400,400,false,Image.FORMAT_RGB8,rgb))
	records = phases
	return true

func _label(parent: Node, text: String, size: int, color: Color = Color.WHITE, wrap := false) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size",size)
	l.add_theme_color_override("font_color",color)
	if wrap: l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	parent.add_child(l)
	return l

func _panel(parent: Node) -> VBoxContainer:
	var p := PanelContainer.new()
	p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	p.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var s := StyleBoxFlat.new()
	s.bg_color = PANEL
	s.set_corner_radius_all(10)
	s.content_margin_left = 22
	s.content_margin_right = 22
	s.content_margin_top = 16
	s.content_margin_bottom = 16
	p.add_theme_stylebox_override("panel",s)
	parent.add_child(p)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation",9)
	p.add_child(box)
	return box

func _space(parent: Node) -> void:
	var s := Control.new()
	s.size_flags_vertical = Control.SIZE_EXPAND_FILL
	parent.add_child(s)

func _ready() -> void:
	var bg := ColorRect.new()
	bg.color = BG
	add_child(bg)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var scroll := ScrollContainer.new()
	add_child(scroll)
	scroll.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	var margins := MarginContainer.new()
	margins.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	margins.size_flags_vertical = Control.SIZE_EXPAND_FILL
	for side in ["left","right","top","bottom"]: margins.add_theme_constant_override("margin_"+side,24)
	scroll.add_child(margins)
	var body := VBoxContainer.new()
	body.add_theme_constant_override("separation",12)
	margins.add_child(body)
	_label(body,"FLEVO LACUS  /  Saalian phase reference",29)
	_label(body,"Relative order only • Phase geometry and absolute Urk dates not qualified • Separate reference scene",16,ACCENT,true)
	if not _read_register():
		_label(body,"ERROR: phase register or reference extent failed validation.",22,ACCENT)
		return
	var phase_row := HBoxContainer.new()
	phase_row.add_theme_constant_override("separation",6)
	body.add_child(phase_row)
	for i in range(records.size()):
		var b := Button.new()
		b.text = "%d\n%s"%[i+1,records[i].short]
		b.custom_minimum_size.y = 57
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.toggle_mode = true
		b.pressed.connect(func(): select_phase(i))
		phase_row.add_child(b)
		buttons.append(b)
	var columns := HBoxContainer.new()
	columns.size_flags_vertical = Control.SIZE_EXPAND_FILL
	columns.add_theme_constant_override("separation",14)
	body.add_child(columns)
	var left := _panel(columns)
	group_label = _label(left,"",17,ACCENT)
	title_label = _label(left,"",27,Color.WHITE,true)
	event_label = _label(left,"",20,Color.WHITE,true)
	_label(left,"Regional process",15,MUTED)
	direction_label = _label(left,"",20,Color.WHITE,true)
	detail_label = _label(left,"",17,MUTED,true)
	_space(left)
	status_label = _label(left,"Urk: phase-specific ice coverage and timing are unresolved.",17,ACCENT,true)
	var nav := HBoxContainer.new()
	nav.add_theme_constant_override("separation",12)
	left.add_child(nav)
	prev_button = Button.new()
	prev_button.text = "← Previous phase"
	prev_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	prev_button.pressed.connect(func(): select_phase(phase_index-1))
	nav.add_child(prev_button)
	next_button = Button.new()
	next_button.text = "Next phase →"
	next_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	next_button.pressed.connect(func(): select_phase(phase_index+1))
	nav.add_child(next_button)
	var right := _panel(columns)
	_label(right,"Separate MIS 6 maximum-extent reference",20,Color.WHITE,true)
	_label(right,"Batchelor et al. (2019) • archived 150 ka slot; illustrative date",15,MUTED,true)
	var square := AspectRatioContainer.new()
	square.ratio = 1.0
	square.custom_minimum_size = Vector2(280,280)
	square.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	square.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right.add_child(square)
	var overlay := Control.new()
	square.add_child(overlay)
	map_rect = TextureRect.new()
	map_rect.texture = reference_texture
	map_rect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	map_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	map_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	overlay.add_child(map_rect)
	map_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var dot := ColorRect.new()
	dot.color = Color("#a13c32")
	dot.size = Vector2(8,8)
	overlay.add_child(dot)
	dot.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	dot.offset_left = -4
	dot.offset_top = -4
	dot.offset_right = 4
	dot.offset_bottom = 4
	var urk := Label.new()
	urk.text = "Urk"
	urk.add_theme_color_override("font_color", Color("#56261e"))
	urk.add_theme_color_override("font_shadow_color",Color.WHITE)
	urk.add_theme_constant_override("shadow_offset_x",1)
	urk.add_theme_constant_override("shadow_offset_y",1)
	overlay.add_child(urk)
	urk.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	urk.offset_left = 9
	urk.offset_top = -13
	urk.offset_right = 45
	urk.offset_bottom = 11
	_label(right,"Blue = ice  •  Pale = no ice in source  •  1,600 km square",15,MUTED,true)
	_label(right,"This map never changes with the phase selection.",16,ACCENT,true)
	_label(body,"Source sequence: Pierik, Bregman & Cohen (2011 poster; 2012 abstract). No new geospatial data, durations or calendar ages assigned.",14,MUTED,true)
	ready_ok = true
	select_phase(0)

func select_phase(index: int) -> void:
	if not ready_ok or index < 0 or index >= records.size(): return
	phase_index = index
	var p: Dictionary = records[index]
	for i in range(buttons.size()): buttons[i].set_pressed_no_signal(i == index)
	group_label.text = "PHASE %d OF 6  •  %s"%[p.id,p.group.to_upper()]
	title_label.text = p.short
	event_label.text = p.event
	direction_label.text = p.direction
	detail_label.text = p.detail
	prev_button.disabled = index == 0
	next_button.disabled = index == records.size()-1

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_LEFT:
			select_phase(phase_index-1)
			get_viewport().set_input_as_handled()
		elif event.keycode == KEY_RIGHT:
			select_phase(phase_index+1)
			get_viewport().set_input_as_handled()
