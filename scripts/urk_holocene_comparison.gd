extends Control
## Compare consecutive exact source maps on the native RD grid; no intermediate class inference.
const ROOT="res://data_urk_holocene/"
var manifest:Dictionary
var extended:=false
var textures:Array[ImageTexture]=[]
var raw_crops:Array[PackedByteArray]=[]
var map_controls:Array[Control]=[]
var markers:Array[ColorRect]=[]
var map_views:Array[TextureRect]=[]
var dates:Array[Label]=[]
var summaries:Array[Label]=[]
var site_labels:Array[Label]=[]
var pair_index:=0
var panel:PanelContainer
var key_rows:HFlowContainer
var previous:Button
var next:Button
var close_button:Button
var ready_ok:=false
signal dismissed

func configure(include_flevo:bool=false)->bool:
	extended=include_flevo
	var catalogue:="res://data_urk_flevo/" if extended else ROOT
	var m=JSON.parse_string(FileAccess.get_file_as_string(catalogue+"manifest.json"))
	var expected_format:="flevo-lacus-urk-flevo-v1" if extended else "flevo-lacus-urk-holocene-v1"
	if not m is Dictionary or m.get("format")!=expected_format:return false
	if extended:
		if FileAccess.get_sha256("res://data_historical/manifest.json")!=m.historical_manifest_sha256:return false
		if FileAccess.get_sha256(ROOT+"manifest.json")!=m.comparison_source_manifest_sha256:return false
		if FileAccess.get_sha256(catalogue+"topology.json")!=m.topology_sha256:return false
	if FileAccess.get_sha256("res://data_holocene/manifest.json")!=m.source_manifest_sha256:return false
	if int(m.cells)!=256 or int(m.pitch_m)!=160 or m.anchors.size()!=(9 if extended else 7):return false
	manifest=m
	var lookup:Array[Color]=[]
	lookup.resize(14)
	for group in m.groups:
		var col:=Color8(int(group.rgb[0]),int(group.rgb[1]),int(group.rgb[2]))
		for k in group.classes:lookup[int(k)]=col
	for a in m.anchors:
		var folder:=ROOT
		if extended:
			if a.directory not in ["data_urk_holocene","data_urk_flevo"]:return false
			folder="res://"+str(a.directory)+"/"
		var b:=FileAccess.get_file_as_bytes(folder+str(a.name))
		if b.size()!=65536 or b.size()!=int(a.bytes) or FileAccess.get_sha256(folder+str(a.name))!=a.sha256:return false
		var rgb:=PackedByteArray()
		rgb.resize(b.size()*3)
		for j in range(b.size()):
			if b[j]<1 or b[j]>13:return false
			var col:Color=lookup[b[j]]
			rgb[j*3]=col.r8;rgb[j*3+1]=col.g8;rgb[j*3+2]=col.b8
		raw_crops.append(b)
		textures.append(ImageTexture.create_from_image(Image.create_from_data(256,256,false,Image.FORMAT_RGB8,rgb)))
	_build_ui()
	ready_ok=true
	select_pair(0)
	return true

func _label(parent:Control,value:String,font_size:int,wrap:bool=false)->Label:
	var l:=Label.new()
	l.text=value
	l.add_theme_font_size_override("font_size",font_size)
	if wrap:l.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	l.mouse_filter=Control.MOUSE_FILTER_IGNORE
	parent.add_child(l)
	return l

func _button(parent:Control,caption:String,action:Callable)->Button:
	var b:=Button.new()
	b.text=caption
	b.add_theme_font_size_override("font_size",14)
	b.pressed.connect(action)
	parent.add_child(b)
	return b

func _build_ui()->void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter=Control.MOUSE_FILTER_STOP
	hide()
	var shade:=ColorRect.new()
	add_child(shade)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.color=Color("#101e2df2")
	panel=PanelContainer.new()
	add_child(panel)
	panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	panel.offset_left=24;panel.offset_right=-24;panel.offset_top=24;panel.offset_bottom=-24
	var style:=StyleBoxFlat.new()
	style.bg_color=Color("#233845")
	style.set_corner_radius_all(12)
	for side in [SIDE_LEFT,SIDE_RIGHT,SIDE_TOP,SIDE_BOTTOM]:style.set_content_margin(side,16)
	panel.add_theme_stylebox_override("panel",style)
	var body:=VBoxContainer.new()
	body.add_theme_constant_override("separation",8)
	panel.add_child(body)
	_label(body,str(manifest.title) if extended else "Van land naar water en veen",23,true)
	_label(body,"Twee RCE-bronkaarten • dezelfde uitsnede (ca. 41 × 41 km) • huidige locatie Urk",15,true)
	var row:=HBoxContainer.new()
	row.add_theme_constant_override("separation",16)
	row.size_flags_vertical=Control.SIZE_EXPAND_FILL
	body.add_child(row)
	for i in range(2):
		var col:=VBoxContainer.new()
		col.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		col.add_theme_constant_override("separation",4)
		row.add_child(col)
		dates.append(_label(col,"",19))
		var frame:=AspectRatioContainer.new()
		frame.ratio=1.0
		frame.size_flags_vertical=Control.SIZE_EXPAND_FILL
		frame.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		col.add_child(frame)
		var map:=Control.new()
		map.clip_contents=true
		frame.add_child(map)
		map_controls.append(map)
		var texture:=TextureRect.new()
		map.add_child(texture)
		texture.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		texture.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
		texture.stretch_mode=TextureRect.STRETCH_SCALE
		texture.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
		texture.mouse_filter=Control.MOUSE_FILTER_IGNORE
		map_views.append(texture)
		var marker:=ColorRect.new()
		map.add_child(marker)
		marker.color=Color("#ffe093")
		marker.anchor_left=float(manifest.marker_uv[0]);marker.anchor_right=marker.anchor_left
		marker.anchor_top=float(manifest.marker_uv[1]);marker.anchor_bottom=marker.anchor_top
		marker.offset_left=-4;marker.offset_right=4;marker.offset_top=-4;marker.offset_bottom=4
		marker.mouse_filter=Control.MOUSE_FILTER_IGNORE
		markers.append(marker)
		var urk:=_label(map,"Urk",15)
		urk.add_theme_color_override("font_color",Color("#fff0b3"))
		urk.add_theme_color_override("font_outline_color",Color("#192b34"))
		urk.add_theme_constant_override("outline_size",6)
		urk.anchor_left=marker.anchor_left;urk.anchor_right=marker.anchor_right
		urk.anchor_top=marker.anchor_top;urk.anchor_bottom=marker.anchor_bottom
		urk.offset_left=8;urk.offset_top=-12
		var north:=_label(map,"N ↑",13)
		north.add_theme_color_override("font_outline_color",Color("#192b34"))
		north.add_theme_constant_override("outline_size",5)
		north.position=Vector2(7,5)
		var scale:=ColorRect.new()
		map.add_child(scale)
		scale.color=Color("#fff0b3")
		scale.anchor_left=0.04;scale.anchor_right=0.04+10000.0/float(manifest.extent_m)
		scale.anchor_top=1;scale.anchor_bottom=1
		scale.offset_top=-11;scale.offset_bottom=-8
		scale.mouse_filter=Control.MOUSE_FILTER_IGNORE
		var scale_text:=_label(map,"10 km",12)
		scale_text.add_theme_color_override("font_outline_color",Color("#192b34"))
		scale_text.add_theme_constant_override("outline_size",5)
		scale_text.anchor_left=0.04;scale_text.anchor_right=0.04
		scale_text.anchor_top=1;scale_text.anchor_bottom=1
		scale_text.offset_top=-31
		site_labels.append(_label(col,"",15,true))
		# Reserve the same two/three lines regardless of which pair is chosen.
		var summary:=_label(col,"",14,true)
		summary.custom_minimum_size.y=60
		summaries.append(summary)
	key_rows=HFlowContainer.new()
	key_rows.add_theme_constant_override("h_separation",15)
	key_rows.add_theme_constant_override("v_separation",3)
	body.add_child(key_rows)
	_label(body,str(manifest.footer) if extended else "Kaarten zijn reconstructies; de markering bewijst geen precieze historische ligging of kustlijn.",13,true)
	var controls:=HBoxContainer.new()
	body.add_child(controls)
	previous=_button(controls,"← Vorige kaarten",func():select_pair(pair_index-1))
	next=_button(controls,"Volgende kaarten →",func():select_pair(pair_index+1))
	var gap:=Control.new()
	gap.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	controls.add_child(gap)
	close_button=_button(controls,"Terug naar tijdlijn",close_comparison)

func select_pair(k:int)->void:
	pair_index=clampi(k,0,manifest.anchors.size()-2)
	for i in range(2):
		var j:=pair_index+i
		var a:Dictionary=manifest.anchors[j]
		map_views[i].texture=textures[j]
		dates[i].text=("%s • bron %d m"%[str(a.label),int(a.source_pitch_m)]) if extended else ("%s v.Chr."%str(int(a.bce)))
		site_labels[i].text="Urk-markering: "+str(a.site_label)
		summaries[i].text=a.summary
	for child in key_rows.get_children():
		key_rows.remove_child(child);child.queue_free()
	for group in manifest.groups:
		var found:=false
		for k2 in group.classes:
			if int(manifest.anchors[pair_index].class_counts[int(k2)])+int(manifest.anchors[pair_index+1].class_counts[int(k2)])>0:found=true
		if found:
			var item:=HBoxContainer.new()
			key_rows.add_child(item)
			var chip:=ColorRect.new()
			chip.color=Color8(int(group.rgb[0]),int(group.rgb[1]),int(group.rgb[2]))
			chip.custom_minimum_size=Vector2(18,13)
			chip.size_flags_vertical=Control.SIZE_SHRINK_CENTER
			item.add_child(chip)
			_label(item,str(group.label),13)
	previous.disabled=pair_index==0
	next.disabled=pair_index==manifest.anchors.size()-2

func open_for_date(date:float)->void:
	if not ready_ok:return
	var k:=0
	while k<manifest.anchors.size()-2 and date>float(manifest.anchors[k+1].year):k+=1
	select_pair(k)
	show()
	close_button.grab_focus()

func close_comparison()->void:
	hide()
	dismissed.emit()
