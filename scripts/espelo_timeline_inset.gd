extends PanelContainer
## Educational inset only. Atlas state is the single source of selected time.
signal date_requested(value: float)
signal dismissed

const Trial=preload("res://scripts/espelo_topology_trial.gd")
const Model=preload("res://scripts/espelo_topology_field.gd")
const FIRST:=1559
const LAST:=1668
const PHASES:=[1559,1570,1600,1663]
const NOTICE:="Schematische illustratie • niet op schaal"
const LIMITS:="Ligging, vorm en afmetingen onbekend. Kerksymbolen zijn geen vindplaatsen."
const CAPTIONS:=[
	"Volgens historische studies lag de oude kerk op land dat later door de zee werd afgescheiden.",
	"Rond de stormvloed van 1570 raakte het eilandje afgescheiden. Hoelang de oude kerk intact bleef, is onzeker.",
	"Rond 1600 kwam er een andere kerk op Urk. Wanneer en hoe het eilandje verdween, is niet precies bekend.",
	"In 1663 wordt de plek als onderwaterlocatie beschreven. Van de oude kerk is geen gebouw weergegeven."
]

var model=Model.new()
var year:float=-1.0
var map:TextureRect
var overlay:Control
var warning:Label
var limitations:Label
var date_label:Label
var stage_label:Label
var caption:Label
var source_note:Label
var slider:=HSlider.new()
var close_button:=Button.new()
var phase_buttons:Dictionary={}
var render_count:=0

func configure()->void:
	var style:=StyleBoxFlat.new()
	style.bg_color=Color("#192c36")
	style.border_color=Color("#7f9aa5")
	style.set_border_width_all(1)
	style.set_corner_radius_all(10)
	for side in [SIDE_LEFT,SIDE_RIGHT,SIDE_TOP,SIDE_BOTTOM]:
		style.set_content_margin(side,10)
	add_theme_stylebox_override("panel",style)
	var stack:=VBoxContainer.new()
	stack.add_theme_constant_override("separation",4)
	add_child(stack)
	var title_row:=HBoxContainer.new()
	stack.add_child(title_row)
	var title:=_label(title_row,"Espelo · de verdwenen kerk",20)
	title.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	close_button.text="Sluiten"
	close_button.pressed.connect(func():dismissed.emit())
	title_row.add_child(close_button)
	warning=_label(stack,NOTICE,15,Color("#f5d88a"))
	limitations=_label(stack,LIMITS,13,Color("#e4d8ac"))
	limitations.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	# Keep actual model samples and all symbols aligned, with an explicit inset boundary.
	var aspect:=AspectRatioContainer.new()
	aspect.ratio=float(Model.SIZE.x)/Model.SIZE.y
	aspect.custom_minimum_size=Vector2(390,234)
	aspect.size_flags_horizontal=Control.SIZE_SHRINK_CENTER
	stack.add_child(aspect)
	map=TextureRect.new()
	map.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	map.stretch_mode=TextureRect.STRETCH_SCALE
	map.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
	aspect.add_child(map)
	overlay=Trial.MapSymbols.new()
	overlay.trial=self
	overlay.mouse_filter=Control.MOUSE_FILTER_IGNORE
	map.add_child(overlay)
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var date_row:=HBoxContainer.new()
	stack.add_child(date_row)
	date_label=_label(date_row,"Modeljaar",15)
	stage_label=_label(date_row,"",15)
	stage_label.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	stage_label.horizontal_alignment=HORIZONTAL_ALIGNMENT_RIGHT
	caption=_label(stack,"",14)
	caption.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	# Fixed space for three caption lines, so scrubbing never shifts the controls.
	caption.custom_minimum_size.y=63
	slider.min_value=FIRST
	slider.max_value=LAST
	slider.step=1
	slider.custom_minimum_size.y=22
	stack.add_child(slider)
	slider.value_changed.connect(func(value:float):date_requested.emit(value))
	var row:=HBoxContainer.new()
	stack.add_child(row)
	for p in PHASES:
		var b:=Button.new()
		b.text="ca. "+str(p) if p!=1663 else "1663"
		b.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		b.add_theme_font_size_override("font_size",13)
		b.tooltip_text="Selecteer dit jaar op de hoofdtijdlijn."
		var selected:=float(p)
		b.pressed.connect(func():date_requested.emit(selected))
		row.add_child(b)
		phase_buttons[p]=b
	source_note=_label(stack,"Bronbasis: archeologienota Urk en lokale historische studies. De hoofdkaart toont Espelo niet afzonderlijk.",12,Color("#b7c8ce"))
	source_note.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	offset_left=-470
	offset_right=-26
	offset_top=20
	offset_bottom=550
	hide()

func _label(parent:Control,message:String,pixels:int,color:Color=Color("#f8f6e8"))->Label:
	var label:=Label.new()
	label.text=message
	label.add_theme_font_size_override("font_size",pixels)
	label.add_theme_color_override("font_color",color)
	parent.add_child(label)
	return label

func show_year(value:float)->void:
	# Called only for a valid selected atlas date. No separate playhead.
	if value<FIRST or value>LAST:return
	slider.set_value_no_signal(value)
	if value==year:return
	year=value
	var img:Image=model.image(model.sample(year))
	# Use a fresh small texture per changed year. This also supports reliable
	# texture readback in Godot headless, whose dummy backend does not update it.
	map.texture=ImageTexture.create_from_image(img)
	render_count+=1
	date_label.text="Modeljaar %d"%int(year)
	var i:=0 if year<1570 else (1 if year<1600 else (2 if year<1663 else 3))
	stage_label.text=["Verbonden land","Afgescheiden eilandje","Afkalving en verplaatsing","Verdronken land"][i]
	caption.text=CAPTIONS[i]
	overlay.queue_redraw()
