extends "res://scripts/holocene_learning_timeline.gd"
## POC-03R: unified geographic albedo for the main map; all original source hues remain available.
const STYLE_ROOT="res://data_unified_style/"
var style_manifest:Dictionary
var styled_textures:Dictionary={}
var relative_source_texture:Texture2D
var style_button:Button
var base_map:=true
var style_ready:=false

func _ready()->void:
	super._ready()
	if not holocene_ready:return
	if not _load_style():
		push_error("Unified map style failed verification")
		ready_ok=false
		get_tree().quit(1)
		return
	relative_source_texture=episode.material.get_shader_parameter("background_map")
	for k in style_manifest.profiles:
		legend.profiles[k]=style_manifest.profiles[k]
	style_button=Button.new()
	style_button.add_theme_font_size_override("font_size",14)
	style_button.alignment=HORIZONTAL_ALIGNMENT_LEFT
	style_button.pressed.connect(_toggle_style)
	var stack:Control=legend.toggle.get_parent()
	stack.add_child(style_button)
	stack.move_child(style_button,1)
	style_ready=true
	_show_selected_date()

func _load_style()->bool:
	var m=JSON.parse_string(FileAccess.get_file_as_string(STYLE_ROOT+"manifest.json"))
	if not m is Dictionary or m.get("format")!="flevo-lacus-unified-style-v1":return false
	for path in m.sources:
		# Historical code hashes are provenance. Edited scripts must remain runnable.
		if str(path).ends_with(".gd"):continue
		if FileAccess.get_sha256("res://"+str(path))!=str(m.sources[path]):return false
	style_manifest=m
	for key in m.maps:
		var spec:Dictionary=m.maps[key]
		var p:=STYLE_ROOT+str(spec.name)
		var b:=FileAccess.get_file_as_bytes(p)
		var w:=int(spec.width);var h:=int(spec.height);var channels:=int(spec.channels)
		if channels not in [3,4] or b.size()!=w*h*channels or b.size()!=int(spec.bytes) or FileAccess.get_sha256(p)!=spec.sha256:return false
		var format:=Image.FORMAT_RGB8 if channels==3 else Image.FORMAT_RGBA8
		styled_textures[key]=ImageTexture.create_from_image(Image.create_from_data(w,h,false,format,b))
	return styled_textures.size()==31

func _toggle_style()->void:
	base_map=not base_map
	_show_selected_date()

func _show_selected_date()->void:
	super._show_selected_date()
	if not style_ready:return
	# A source-map peek is expressly a view of the original source hues.
	style_button.visible=selected_date<Early.END and not source_peek
	style_button.text="Bronkleuren tonen" if base_map else "Basiskaart tonen"
	if selected_date>=Early.END:
		legend._fit.call_deferred()
		return
	var styled:=base_map and not source_peek
	var key:String
	if selected_date<Early.START:
		if episode_active and not source_peek:
			key="relative"
			episode.material.set_shader_parameter("background_map",styled_textures[key] if styled else relative_source_texture)
			if styled:
				interface.notice.text=interface.notice.text.replace("beige: land","groen: land")
		elif ice_age.moving_active:
			var i:int=ice_age.motion_background_index
			key="motion:%d"%i
			var original:Texture2D=ice_age.backgrounds[i-DatedIce.FIRST_INDEX] if i>=DatedIce.FIRST_INDEX else ice_age.earlier_backgrounds[i]
			ice_age.motion_material.set_shader_parameter("background_map",styled_textures[key] if styled else original)
		else:
			var i:int=ice_age.selected_index
			key="climate:%d"%i
			ice_age.material.albedo_texture=styled_textures[key] if styled else ice_age.textures[i]
		if styled:
			interface.notice.text=interface.notice.text.replace("Land, water en vegetatie:", "Land en water:")
			interface.notice.text=interface.notice.text.replace("Bronkaart: model van land, water, ijs en vegetatie.", "Bronkaart: klimaatmodel; basiskaart toont geen vegetatie.")
	else:
		var k:int=early.interval_index
		early.material.set_shader_parameter("colour_a",styled_textures["rce:%d"%k] if styled else early.colours[k])
		early.material.set_shader_parameter("colour_b",styled_textures["rce:%d"%(k+1)] if styled else early.colours[k+1])
		key="rce:%d"%k if early.fraction==0.0 else "rce:%d-%d"%[k,k+1]
		if styled:
			interface.notice.text=interface.notice.text.replace("landschapskleuren mengen","terreinkleuren mengen")
			interface.notice.text=interface.notice.text.replace("kleuren gaan over in lokaal terrein","de basiskaart blijft gelijk")
	if styled:
		if not legend.select_profile("base:"+key):
			push_error("Missing unified map legend: "+key)
	legend._fit.call_deferred()
