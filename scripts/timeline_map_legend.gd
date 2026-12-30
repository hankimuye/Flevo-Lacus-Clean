extends PanelContainer
## Contextual source colours, not a reconstruction of extra landscape detail.
const CATALOGUE="res://data_legends/manifest.json"
var profiles:Dictionary
var profile_id:=""
var expanded:=true
var toggle:=Button.new()
var details:=VBoxContainer.new()
var title:=Label.new()
var rows:=VBoxContainer.new()
var note:=Label.new()

func configure()->bool:
	var m=JSON.parse_string(FileAccess.get_file_as_string(CATALOGUE))
	if not m is Dictionary or m.get("format")!="flevo-lacus-legend-v1":return false
	for p in m.sources:
		# Historical code hashes are provenance. Edited scripts must remain runnable.
		if str(p).ends_with(".gd"):continue
		if FileAccess.get_sha256("res://"+str(p))!=m.sources[p]:return false
	profiles=m.profiles
	var style:=StyleBoxFlat.new()
	style.bg_color=Color("#192734f5")
	style.set_corner_radius_all(10)
	style.content_margin_left=12
	style.content_margin_right=12
	style.content_margin_top=8
	style.content_margin_bottom=8
	add_theme_stylebox_override("panel",style)
	var stack:=VBoxContainer.new()
	stack.add_theme_constant_override("separation",4)
	add_child(stack)
	toggle.text="Kaartlegenda  −"
	toggle.alignment=HORIZONTAL_ALIGNMENT_LEFT
	toggle.add_theme_font_size_override("font_size",15)
	stack.add_child(toggle)
	toggle.pressed.connect(_toggle)
	stack.add_child(details)
	details.add_theme_constant_override("separation",4)
	title.add_theme_font_size_override("font_size",14)
	title.add_theme_color_override("font_color",Color("#e4d8ac"))
	details.add_child(title)
	details.add_child(rows)
	rows.add_theme_constant_override("separation",2)
	note.add_theme_font_size_override("font_size",12)
	note.add_theme_color_override("font_color",Color("#c1cbd2"))
	note.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	note.custom_minimum_size.x=238
	details.add_child(note)
	set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	resized.connect(_fit)
	return true

func select_profile(key:String)->bool:
	if not profiles.has(key):return false
	if profile_id==key:return true
	profile_id=key
	var p:Dictionary=profiles[key]
	title.text=p.title
	for item in rows.get_children():
		rows.remove_child(item)
		item.queue_free()
	for item in p.entries:
		var row:=HBoxContainer.new()
		row.add_theme_constant_override("separation",8)
		var chip:=ColorRect.new()
		chip.custom_minimum_size=Vector2(20,14)
		chip.color=Color8(int(item.rgb[0]),int(item.rgb[1]),int(item.rgb[2]))
		chip.size_flags_vertical=Control.SIZE_SHRINK_CENTER
		row.add_child(chip)
		var label:=Label.new()
		label.text=item.label
		label.add_theme_font_size_override("font_size",13)
		row.add_child(label)
		rows.add_child(row)
	note.text=p.note+" Kleuren kunnen door belichting afwijken."
	_fit.call_deferred()
	return true

func _toggle()->void:
	expanded=not expanded
	details.visible=expanded
	toggle.text="Kaartlegenda  −" if expanded else "Kaartlegenda  +"
	_fit.call_deferred()

func _fit()->void:
	var w:=maxf(268.0,get_combined_minimum_size().x)
	var h:=get_combined_minimum_size().y
	offset_right=-26
	offset_left=-26-w
	offset_bottom=-154
	offset_top=-154-h
