extends Control
## Compare the original, registered ice masks without inventing coastline or local terrain.
const DARK := Color8(66,91,97)
const ICE := Color8(233,246,251)
const CELLS:=400
const AGES:=[150,20]
const INDICES:=[2,9]
var map_textures:Array[ImageTexture]=[]
var source_masks:Array[PackedByteArray]=[]
var panels:Array[Control]=[]
var markers:Array[Label]=[]
var close_button:Button
var panel:PanelContainer
var ready_ok:=false
signal dismissed

func configure(ice:Node3D)->bool:
	for index in INDICES:
		var b:PackedByteArray=ice._checked(ice.ROOT,ice.manifest.anchors[index].fields.ice,CELLS*CELLS)
		if b.is_empty():return false
		var rgb:=PackedByteArray()
		rgb.resize(CELLS*CELLS*3)
		for j in range(b.size()):
			if b[j] not in [0,1]:return false
			var col:=ICE if b[j]==1 else DARK
			rgb[j*3]=col.r8
			rgb[j*3+1]=col.g8
			rgb[j*3+2]=col.b8
		source_masks.append(b)
		map_textures.append(ImageTexture.create_from_image(Image.create_from_data(CELLS,CELLS,false,Image.FORMAT_RGB8,rgb)))
	_build_ui()
	ready_ok=true
	return true

func covered_at_urk(which:int)->int:
	var count:=0
	for z in [199,200]:
		for x in [199,200]:count+=source_masks[which][z*CELLS+x]
	return count

func _label(parent:Control,value:String,font_size:int,wrap:bool=false)->Label:
	var l:=Label.new()
	l.text=value
	l.add_theme_font_size_override("font_size",font_size)
	if wrap:l.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	l.mouse_filter=Control.MOUSE_FILTER_IGNORE
	parent.add_child(l)
	return l

func _build_ui()->void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter=Control.MOUSE_FILTER_STOP
	visible=false
	var shade:=ColorRect.new()
	add_child(shade)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.color=Color("#101e2dde")
	shade.mouse_filter=Control.MOUSE_FILTER_STOP
	panel=PanelContainer.new()
	add_child(panel)
	panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	panel.offset_left=24;panel.offset_right=-24;panel.offset_top=24;panel.offset_bottom=-24
	var style:=StyleBoxFlat.new()
	style.bg_color=Color("#233845")
	style.set_corner_radius_all(12)
	for side in [SIDE_LEFT,SIDE_RIGHT,SIDE_TOP,SIDE_BOTTOM]:style.set_content_margin(side,18)
	panel.add_theme_stylebox_override("panel",style)
	var body:=VBoxContainer.new()
	body.add_theme_constant_override("separation",10)
	panel.add_child(body)
	_label(body,"Twee ijstijden, twee verschillende landschappen",24,true)
	_label(body,"Dezelfde kaartuitsnede (1.600 × 1.600 km), met Urk in het midden.",15,true)
	var row:=HBoxContainer.new()
	row.add_theme_constant_override("separation",16)
	row.size_flags_vertical=Control.SIZE_EXPAND_FILL
	body.add_child(row)
	for i in range(2):
		var col:=VBoxContainer.new()
		col.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		col.add_theme_constant_override("separation",5)
		row.add_child(col)
		_label(col,"Saalien" if i==0 else "Weichselien",21)
		_label(col,"Grootste uitbreiding (MIS 6)" if i==0 else "Ca. 20.000 jaar geleden",15,true)
		var frame:=AspectRatioContainer.new()
		frame.ratio=1.0
		frame.size_flags_vertical=Control.SIZE_EXPAND_FILL
		frame.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		col.add_child(frame)
		var map:=Control.new()
		map.clip_contents=true
		frame.add_child(map)
		panels.append(map)
		var texture:=TextureRect.new()
		map.add_child(texture)
		texture.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		texture.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
		texture.stretch_mode=TextureRect.STRETCH_SCALE
		texture.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
		texture.texture=map_textures[i]
		texture.mouse_filter=Control.MOUSE_FILTER_IGNORE
		var dot:=ColorRect.new()
		map.add_child(dot)
		dot.color=Color("#ffe093")
		dot.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
		dot.offset_left=-4;dot.offset_right=4;dot.offset_top=-4;dot.offset_bottom=4
		dot.mouse_filter=Control.MOUSE_FILTER_IGNORE
		var label:=_label(map,"Urk",17)
		label.add_theme_color_override("font_color",Color("#ffdd90"))
		label.add_theme_color_override("font_outline_color",Color("#192b34"))
		label.add_theme_constant_override("outline_size",6)
		label.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
		label.offset_left=9;label.offset_top=-13
		markers.append(label)
		var north:=_label(map,"N ↑",13)
		north.add_theme_color_override("font_color",Color("#ffe093"))
		north.add_theme_color_override("font_outline_color",Color("#192b34"))
		north.add_theme_constant_override("outline_size",5)
		north.position=Vector2(7,5)
		_label(col,"Urk onder landijs" if i==0 else "Urk buiten het landijs",18,true)
		_label(col,"Batchelor • omvang, geen exacte datum" if i==0 else "DATED-1 • gereconstrueerde ijsrand",13,true)
	_label(body,"Licht: landijs  •  Donker: geen landijs (land of water)",14,true)
	_label(body,"Ook in het Weichselien was het in Nederland vaak zeer koud. IJsvrij betekent niet warm.",15,true)
	close_button=Button.new()
	close_button.text="Terug naar de tijdlijn"
	close_button.pressed.connect(close_comparison)
	body.add_child(close_button)

func open_comparison()->void:
	if not ready_ok:return
	visible=true
	close_button.grab_focus()

func close_comparison()->void:
	visible=false
	dismissed.emit()
