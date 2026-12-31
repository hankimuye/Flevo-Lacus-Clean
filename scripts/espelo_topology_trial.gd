extends Control
const Model = preload("res://scripts/espelo_topology_field.gd")
const REF_YEARS := [1559, 1570, 1585, 1600, 1663, 1668]
const NOTICE := "Schematische reconstructie • ligging, vorm en afmetingen onbekend • niet op schaal"
var model = Model.new()
var year := 1559.0
var scores: PackedFloat32Array
var map: TextureRect
var overlay: Control
var slider: HSlider
var date_label: Label
var stage_label: Label
var explanation: Label
var notice_label: Label
var play_button: Button
var playing := false
var clock := 1559.0

class MapSymbols extends Control:
	var trial: Control
	func _draw() -> void:
		var font := ThemeDB.fallback_font
		var text_color := Color("#f8f6e8")
		var shadow := Color("#253e49")
		var u: Vector2 = trial.model.urk_symbol * size
		draw_circle(u, 5, shadow)
		draw_circle(u, 3, text_color)
		draw_string(font, u+Vector2(-13, 25), "Urk", HORIZONTAL_ALIGNMENT_LEFT, -1, 21, text_color)
		if trial.year < 1600:
			var p: Vector2 = trial.model.remnant_center * size
			_symbol(p, trial.year >= 1570, Color("#f7e4b6"))
			var label := "Oude kerk (geschat)" if trial.year >= 1570 else "Oude kerk"
			_label(font, p+Vector2(-40, -26), label)
		else:
			var p: Vector2 = trial.model.replacement_symbol * size
			_symbol(p, false, Color("#f8f6e8"))
			_label(font, p+Vector2(-40, -26), "Nieuwe kerk")
	func _symbol(p: Vector2, uncertain: bool, color: Color) -> void:
		draw_circle(p, 14, Color("#243b46"))
		if uncertain:
			draw_string(ThemeDB.fallback_font, p+Vector2(-5, 6), "?", HORIZONTAL_ALIGNMENT_LEFT, -1, 20, color)
		else:
			draw_line(p+Vector2(0,-8), p+Vector2(0,8), color, 3, true)
			draw_line(p+Vector2(-6,-2), p+Vector2(6,-2), color, 3, true)
	func _label(font: Font, p: Vector2, value: String) -> void:
		draw_string_outline(font, p, value, HORIZONTAL_ALIGNMENT_LEFT, -1, 20, 5, Color("#243b46"))
		draw_string(font, p, value, HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color("#f8f6e8"))

func _ready() -> void:
	var bg := ColorRect.new()
	bg.color = Color("#192c36")
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for edge in ["left","right","top","bottom"]:
		margin.add_theme_constant_override("margin_"+edge, 20)
	add_child(margin)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 6)
	margin.add_child(column)
	_add_label(column, "Espelo — de verdwenen kerk van Urk", 30)
	notice_label = _add_label(column, NOTICE, 18)
	notice_label.modulate = Color("#f5d88a")
	notice_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var aspect := AspectRatioContainer.new()
	aspect.ratio = float(Model.SIZE.x)/Model.SIZE.y
	aspect.size_flags_vertical = Control.SIZE_EXPAND_FILL
	column.add_child(aspect)
	map = TextureRect.new()
	map.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	map.stretch_mode = TextureRect.STRETCH_SCALE
	map.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	aspect.add_child(map)
	overlay = MapSymbols.new()
	overlay.trial = self
	overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	map.add_child(overlay)
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var info := HBoxContainer.new()
	column.add_child(info)
	date_label = _add_label(info, "", 26)
	stage_label = _add_label(info, "", 24)
	stage_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	stage_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	explanation = _add_label(column, "", 19)
	explanation.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	explanation.custom_minimum_size.y = 50
	_add_label(column, "Modeltijd — de tussenliggende kustlijnen zijn illustratief", 15)
	slider = HSlider.new()
	slider.min_value = 1559
	slider.max_value = 1668
	slider.step = 1
	slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	column.add_child(slider)
	slider.value_changed.connect(_scrub)
	var controls := HBoxContainer.new()
	controls.add_theme_constant_override("separation", 8)
	column.add_child(controls)
	var prev := Button.new()
	prev.text = "◀ Vorige fase"
	controls.add_child(prev)
	prev.pressed.connect(func(): move_phase(-1))
	play_button = Button.new()
	play_button.text = "Afspelen"
	controls.add_child(play_button)
	play_button.pressed.connect(toggle_play)
	var next := Button.new()
	next.text = "Volgende fase ▶"
	controls.add_child(next)
	next.pressed.connect(func(): move_phase(1))
	for ref in REF_YEARS:
		var b := Button.new()
		b.text = str(ref)
		b.custom_minimum_size.x = 62
		controls.add_child(b)
		var ref_year := float(ref)
		b.pressed.connect(func(): _scrub(ref_year))
	_add_label(column, "Bronbasis: gemeentelijke archeologienota Urk en lokale historische studies. Kerksymbolen zijn geen vindplaatsen.", 15)
	apply_year(1559)

func _add_label(parent: Control, message: String, font_size: int) -> Label:
	var label := Label.new()
	label.text = message
	label.add_theme_font_size_override("font_size",font_size)
	parent.add_child(label)
	return label

func apply_year(value: float) -> void:
	year = clampf(roundf(value), 1559, 1668)
	scores = model.sample(year)
	var img: Image = model.image(scores)
	if map.texture == null:
		map.texture = ImageTexture.create_from_image(img)
	else:
		(map.texture as ImageTexture).update(img)
	slider.set_value_no_signal(year)
	date_label.text = "ca. %d (model)" % int(year)
	if year < 1570:
		stage_label.text = "Verbonden land"
		explanation.text = "De oude kerk lag op een deel van Urk dat later door de zee werd afgescheiden. De vroegere kust is onbekend."
	elif year < 1600:
		stage_label.text = "Afgescheiden eilandje"
		explanation.text = "Rond de stormvloed van 1570 raakte de kerk afgescheiden. De bronnen verschillen over hoe lang de kerk intact bleef."
	elif year < 1663:
		stage_label.text = "Afkalving en verplaatsing"
		explanation.text = "Rond 1600 kwam er een andere kerk op Urk. Hoe het eilandje daarna verdween, is niet precies bekend."
	else:
		stage_label.text = "Verdronken land"
		explanation.text = "In 1663 wordt de plek als onderwaterlocatie beschreven. De oude kerk is niet meer als gebouw weergegeven."
	overlay.queue_redraw()

func stop_play() -> void:
	playing = false
	play_button.text = "Afspelen"

func _scrub(value: float) -> void:
	stop_play()
	clock = value
	apply_year(value)

func toggle_play() -> void:
	if playing:
		stop_play()
	else:
		if year >= 1668:
			apply_year(1559)
		clock = year
		playing = true
		play_button.text = "Pauzeren"

func move_phase(direction: int) -> void:
	if direction > 0:
		for ref in REF_YEARS:
			if ref > year:
				_scrub(ref)
				return
	else:
		for i in range(REF_YEARS.size()-1, -1, -1):
			if REF_YEARS[i] < year:
				_scrub(REF_YEARS[i])
				return

func _process(delta: float) -> void:
	if not playing:
		return
	clock = minf(clock+delta*5.0, 1668)
	if roundf(clock) != year:
		apply_year(clock)
	if clock >= 1668:
		stop_play()
