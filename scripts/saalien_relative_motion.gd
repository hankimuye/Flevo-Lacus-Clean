extends Node3D
## Standalone educational demonstration of one hypothetical ice-front cycle.
## No absolute dates, six-phase polygons, or historical-timeline integration.
const Orbit = preload("res://scripts/camera_orbit.gd")
const ROOT := "res://data_saalien_relative_motion/"
const SRC := "res://data_saalien/"
const CELLS := 400
const PITCH := 4000.0
const EDGE := 800000.0
const RADIUS := 740000.0
const MASK_SHA := "135736c42c3762b2c12ba906a4649af456a7c2dd9fc6e61f3f7fce523834a27b"
const HEIGHT_SHA := "154a8ca728c3afeafc7e8d04721f46fb29a733b93f415ea7af563f81f718714c"
var manifest: Dictionary
var ready_ok := false
var progress := 0.0
var threshold := -4000.0
var threshold_min := -4000.0
var threshold_max := 0.0
var ramp := 60000.0
var playback_seconds := 20.0
var playing := false
var dragging := false
var centre_peak := 0.0
var centre_arrival := 0.0
var centre_cells := PackedFloat32Array()
var orbit_camera: Camera3D
var surface := MeshInstance3D.new()
var material := ShaderMaterial.new()
var cell_texture: ImageTexture
var vertex_texture: ImageTexture
var background_texture: ImageTexture
var slider := HSlider.new()
var stage_label := Label.new()
var urk_label := Label.new()
var play_button := Button.new()
var max_button := Button.new()
var header: PanelContainer
var controls: PanelContainer

func _checked(spec: Dictionary, expected: int) -> PackedByteArray:
	var path := ROOT+str(spec.get("name",""))
	var b := FileAccess.get_file_as_bytes(path)
	if b.size()!=expected or int(spec.get("bytes",0))!=expected or FileAccess.get_sha256(path)!=str(spec.get("sha256","")):return PackedByteArray()
	return b

func _load_data() -> bool:
	var m: Variant = JSON.parse_string(FileAccess.get_file_as_string(ROOT+"manifest.json"))
	if not m is Dictionary or m.get("format")!="flevo-lacus-saalien-relative-motion-v1" or m.get("status")!="illustrative_relative_only":push_error("Data validation failed at load step 48");return false
	var g: Dictionary = m.get("grid",{})
	if int(g.get("cells",0))!=CELLS or float(g.get("spacing_m",0))!=PITCH or g.get("projection")!="EPSG:3035" or float(g.get("extent_m",0))!=2*EDGE:push_error("Data validation failed at load step 50");return false
	if float(g.get("origin_easting",0))!=4023052.38099789 or float(g.get("origin_northing",0))!=3292726.19320179:push_error("Data validation failed at load step 51");return false
	if m.get("source_manifest_sha256")!=FileAccess.get_sha256(SRC+"manifest.json") or m.get("source_mask_sha256")!=MASK_SHA or m.get("source_height_sha256")!=HEIGHT_SHA:push_error("Data validation failed at load step 52");return false
	if FileAccess.get_sha256(SRC+"150_ice.bin")!=MASK_SHA or FileAccess.get_sha256(SRC+"150_display_height.bin")!=HEIGHT_SHA or FileAccess.get_sha256(SRC+"150_classes.bin")!=m.get("source_classes_sha256"):push_error("Data validation failed at load step 53");return false
	threshold_min=float(m.get("threshold_min",0))
	threshold_max=float(m.get("threshold_max",0))
	ramp=float(m.get("front_relief_ramp",0))
	playback_seconds=float(m.get("preview_playback_seconds",0))
	if threshold_min!=-PITCH or not is_finite(threshold_max) or threshold_max<=0 or ramp!=60000.0 or playback_seconds!=20.0:push_error("Data validation failed at load step 58");return false
	if int(m.get("ice_cells",0))!=87116 or m.get("ice_rgb",[]).size()!=3 or int(m.ice_rgb[0])!=233 or int(m.ice_rgb[1])!=246 or int(m.ice_rgb[2])!=251:push_error("Data validation failed at load step 59");return false
	var c:=_checked(m.cell_field,CELLS*CELLS*16)
	var v:=_checked(m.vertex_field,(CELLS+1)*(CELLS+1)*16)
	var bg:=_checked(m.background,CELLS*CELLS*3)
	if c.is_empty() or v.is_empty() or bg.is_empty():push_error("Data validation failed at load step 63");return false
	var source_mask:=FileAccess.get_file_as_bytes(SRC+"150_ice.bin")
	var source_height:=FileAccess.get_file_as_bytes(SRC+"150_display_height.bin").to_float32_array()
	var cells:=c.to_float32_array()
	var vertices:=v.to_float32_array()
	var inside_count:=0
	for i in range(CELLS*CELLS):
		var covered:=source_mask[i]==1
		var arrival:=cells[i*4+1]
		if cells[i*4]!=float(source_mask[i]) or not is_finite(arrival):push_error("Data validation failed at load step 72");return false
		if covered:
			if arrival<0 or arrival>threshold_max-ramp:push_error("Data validation failed at load step 74");return false
			inside_count+=1
		elif arrival<=threshold_max:push_error("Data validation failed at load step 76");return false
	if inside_count!=87116:push_error("Data validation failed at load step 77");return false
	# Check the exact peak relief and conservative four-cell support.
	for y in range(CELLS+1):
		for x in range(CELLS+1):
			var i:=y*(CELLS+1)+x
			var max_arrival:float=-1.0
			for cy in [maxi(y-1,0),mini(y,CELLS-1)]:
				for cx in [maxi(x-1,0),mini(x,CELLS-1)]:
					max_arrival=maxf(max_arrival,cells[(cy*CELLS+cx)*4+1])
			if vertices[i*4]!=source_height[i] or vertices[i*4+1]!=max_arrival or not is_finite(vertices[i*4]) or vertices[i*4]<0 or vertices[i*4]>16000:push_error("Data validation failed at load step 86");return false
			if max_arrival>threshold_max and vertices[i*4]!=0:push_error("Data validation failed at load step 87");return false
	var centre:=(200*(CELLS+1)+200)*4
	centre_peak=vertices[centre]
	centre_arrival=vertices[centre+1]
	for cy in [199,200]:
		for cx in [199,200]:centre_cells.append(cells[(cy*CELLS+cx)*4+1])
	cell_texture=ImageTexture.create_from_image(Image.create_from_data(CELLS,CELLS,false,Image.FORMAT_RGBAF,c))
	vertex_texture=ImageTexture.create_from_image(Image.create_from_data(CELLS+1,CELLS+1,false,Image.FORMAT_RGBAF,v))
	background_texture=ImageTexture.create_from_image(Image.create_from_data(CELLS,CELLS,false,Image.FORMAT_RGB8,bg))
	manifest=m
	return true

func _build_mesh() -> void:
	var n:=CELLS+1
	var pos:=PackedVector3Array()
	var norm:=PackedVector3Array()
	var uv:=PackedVector2Array()
	var indices:=PackedInt32Array()
	pos.resize(n*n)
	norm.resize(n*n)
	norm.fill(Vector3.UP)
	uv.resize(n*n)
	indices.resize(CELLS*CELLS*6)
	for z in range(n):
		for x in range(n):
			var i:=z*n+x
			pos[i]=Vector3(x*PITCH-EDGE,0,z*PITCH-EDGE)
			uv[i]=Vector2(float(x)/CELLS,float(z)/CELLS)
			if x<CELLS and z<CELLS:
				var k:=(z*CELLS+x)*6
				indices[k]=i
				indices[k+1]=i+1
				indices[k+2]=i+n
				indices[k+3]=i+1
				indices[k+4]=i+n+1
				indices[k+5]=i+n
	var a:Array=[]
	a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX]=pos
	a[Mesh.ARRAY_NORMAL]=norm
	a[Mesh.ARRAY_TEX_UV]=uv
	a[Mesh.ARRAY_INDEX]=indices
	var mesh:=ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,a)
	surface.mesh=mesh
	surface.custom_aabb=AABB(Vector3(-EDGE,0,-EDGE),Vector3(EDGE*2,16000,EDGE*2))
	material.shader=preload("res://shaders/saalien_relative_motion.gdshader")
	material.set_shader_parameter("cell_field",cell_texture)
	material.set_shader_parameter("vertex_field",vertex_texture)
	material.set_shader_parameter("background_map",background_texture)
	material.set_shader_parameter("front_relief_ramp",ramp)
	surface.material_override=material
	# Same EPSG:3035 -> local bearing correction as the existing regional atlas.
	surface.rotation.y=asin(0.060922688058304024)
	add_child(surface)

func _build_world() -> void:
	var world:=WorldEnvironment.new()
	var env:=Environment.new()
	env.background_mode=Environment.BG_COLOR
	env.background_color=Color("#a7c4d3")
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color.WHITE
	env.ambient_light_energy=0.68
	world.environment=env
	add_child(world)
	var sun:=DirectionalLight3D.new()
	sun.rotation_degrees=Vector3(-35,-40,0)
	sun.light_energy=0.7
	sun.shadow_enabled=false
	add_child(sun)
	orbit_camera=Orbit.new()
	add_child(orbit_camera)
	orbit_camera.set_azimuth(180.0-rad_to_deg(asin(0.060922688058304024)))

func _ready() -> void:
	if not _load_data():
		push_error("Invalid Saalian relative motion data")
		for node in [surface,slider,stage_label,urk_label,play_button,max_button]:node.free()
		var message:=Label.new()
		message.text="Het ijsmodel kan niet worden geladen."
		add_child(message)
		return
	_build_mesh()
	_build_world()
	_build_ui()
	ready_ok=true
	set_progress(0)

func _panel_style() -> StyleBoxFlat:
	var s:=StyleBoxFlat.new()
	s.bg_color=Color("#182e3aeb")
	s.set_corner_radius_all(10)
	s.content_margin_left=16
	s.content_margin_right=16
	s.content_margin_top=10
	s.content_margin_bottom=10
	return s

func _label(parent: Node, value: String, size: int, colour: Color=Color.WHITE) -> Label:
	var l:=Label.new()
	l.text=value
	l.add_theme_font_size_override("font_size",size)
	l.add_theme_color_override("font_color",colour)
	parent.add_child(l)
	return l

func _build_ui() -> void:
	var layer:=CanvasLayer.new()
	add_child(layer)
	var hud:=Control.new()
	layer.add_child(hud)
	hud.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hud.mouse_filter=Control.MOUSE_FILTER_IGNORE
	header=PanelContainer.new()
	header.mouse_filter=Control.MOUSE_FILTER_IGNORE
	header.position=Vector2(18,16)
	header.add_theme_stylebox_override("panel",_panel_style())
	hud.add_child(header)
	var hs:=VBoxContainer.new()
	header.add_child(hs)
	_label(hs,"SAALIEN  •  Landijs in beweging",25)
	_label(hs,"Schematisch voorbeeld, geen precieze datering of ijsdikte.",16,Color("#ffdb94"))
	_label(hs,"Wit: ijs   •   Blauw: water   •   Beige: land   •   Grijs: onbekende ondergrond",14)
	_label(hs,"Grootste uitbreiding gebaseerd op het MIS 6-bronmodel.",14)
	var marker:=Label.new()
	marker.text="• Urk"
	marker.add_theme_font_size_override("font_size",18)
	marker.add_theme_color_override("font_color",Color("#ffde86"))
	marker.add_theme_color_override("font_shadow_color",Color("#25343d"))
	marker.add_theme_constant_override("shadow_offset_x",2)
	marker.add_theme_constant_override("shadow_offset_y",2)
	marker.mouse_filter=Control.MOUSE_FILTER_IGNORE
	hud.add_child(marker)
	marker.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	marker.offset_left=-4
	marker.offset_top=-12
	controls=PanelContainer.new()
	hud.add_child(controls)
	controls.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	controls.offset_left=22
	controls.offset_right=-22
	controls.offset_top=-143
	controls.offset_bottom=-18
	controls.add_theme_stylebox_override("panel",_panel_style())
	var vb:=VBoxContainer.new()
	vb.add_theme_constant_override("separation",6)
	controls.add_child(vb)
	var row:=HBoxContainer.new()
	row.add_theme_constant_override("separation",14)
	vb.add_child(row)
	stage_label.add_theme_font_size_override("font_size",23)
	stage_label.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	row.add_child(stage_label)
	urk_label.add_theme_font_size_override("font_size",16)
	urk_label.add_theme_color_override("font_color",Color("#ffdb94"))
	row.add_child(urk_label)
	play_button.text="Afspelen"
	play_button.custom_minimum_size.x=104
	play_button.pressed.connect(toggle_playback)
	row.add_child(play_button)
	max_button.text="Maximum"
	max_button.pressed.connect(func(): stop_playback();set_progress(0.5))
	row.add_child(max_button)
	slider.min_value=0
	slider.max_value=1
	slider.step=0.001
	slider.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	vb.add_child(slider)
	slider.value_changed.connect(func(p:float):stop_playback();set_progress(p))
	var stops:=HBoxContainer.new()
	vb.add_child(stops)
	for n in ["Begin","Grootste uitbreiding","Einde"]:
		var l:=_label(stops,n,15)
		l.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		l.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	_label(vb,"Sleep de schuif om het ijs te laten groeien of krimpen  •  Sleep de kaart om rond Urk te draaien",14,Color("#b9cfdb"))

func set_progress(p:float) -> void:
	if not ready_ok or not is_finite(p):return
	progress=clampf(p,0,1)
	var amount:=1.0-absf(2.0*progress-1.0)
	threshold=lerpf(threshold_min,threshold_max,amount)
	material.set_shader_parameter("front_threshold",threshold)
	var h:=centre_peak*smoothstep(0.0,ramp,threshold-centre_arrival)
	orbit_camera.set_view(RADIUS,h)
	slider.set_value_no_signal(progress)
	var covered:=0
	for cost in centre_cells:
		if threshold>=cost:covered+=1
	if covered==0:urk_label.text="Urk: ijsvrij in dit voorbeeld"
	elif covered==4:urk_label.text="Urk: bedekt met landijs"
	else:urk_label.text="Urk: bij de ijsrand"
	if progress==0:stage_label.text="Voor de aangroei"
	elif progress==1:stage_label.text="Na de terugtrekking"
	elif progress==0.5:stage_label.text="Grootste uitbreiding"
	elif progress<0.5:stage_label.text="Het landijs groeit aan"
	else:stage_label.text="Het landijs trekt zich terug"

func stop_playback() -> void:
	playing=false
	play_button.text="Afspelen"

func toggle_playback() -> void:
	if not ready_ok:return
	if playing:
		stop_playback()
	else:
		if progress>=1:set_progress(0.0)
		playing=true
		play_button.text="Pauze"

func advance_playback(delta:float) -> void:
	if not playing or not is_finite(delta) or delta<=0:return
	set_progress(progress+delta/playback_seconds)
	if progress>=1:stop_playback()

func _process(delta:float) -> void:
	advance_playback(delta)

func _input(event:InputEvent) -> void:
	if not ready_ok:return
	if event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT and not event.pressed:dragging=false
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode==KEY_SPACE:toggle_playback()
		elif event.keycode==KEY_LEFT:stop_playback();set_progress(progress-0.01)
		elif event.keycode==KEY_RIGHT:stop_playback();set_progress(progress+0.01)
		elif event.keycode==KEY_HOME:stop_playback();set_progress(0)
		elif event.keycode==KEY_END:stop_playback();set_progress(1)
		else:return
		get_viewport().set_input_as_handled()

func _unhandled_input(event:InputEvent) -> void:
	if not ready_ok:return
	if event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT:dragging=event.pressed
	elif event is InputEventMouseMotion and dragging:orbit_camera.rotate_pixels(event.relative.x)
