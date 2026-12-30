extends RefCounted
## The original CPU routines still place roads, buildings and landmarks.
## Only the regular grid and its shallow-water tint use the vertex shader.
var land:=ShaderMaterial.new()
var sea:=ShaderMaterial.new()
var shown:=Vector3.INF

func install(m)->void:
	if not m.samples_baked:m._bake_samples()
	land.shader=preload("res://scripts/klif_05L.gdshader")
	sea.shader=preload("res://scripts/ondiep_05L.gdshader")
	for item in [["forms",m._form,Image.FORMAT_RGBAF],["necks",m._neck,Image.FORMAT_RGF],["profiles",m._surface,Image.FORMAT_RGBAF]]:
		var img:=Image.create_from_data(m.NX,m.NZ,false,item[2],item[1].to_byte_array())
		var grid:=ImageTexture.create_from_image(img)
		land.set_shader_parameter(item[0],grid)
		sea.set_shader_parameter(item[0],grid)
	for mat in [land,sea]:mat.set_shader_parameter("church",m.church_center)
	for pair in [["grass",m.LAND],["turf",m.TURF],["coast",m.COAST],["till",m.TILL],["clay",Color("#c59869")],["rock",Color("#887357")]]:
		land.set_shader_parameter(pair[0],pair[1])
	sea.set_shader_parameter("water",m.WATER)
	sea.set_shader_parameter("shallow",m.SHORE)
	var grid_mesh=m._surface_mesh(m._sea_positions,m._sea_normals,PackedColorArray())
	m.ground.mesh=grid_mesh
	m.ground.extra_cull_margin=1.
	m.near_water.mesh=grid_mesh
	m.ground.material_override=land
	m.near_water.material_override=sea
	m.shore_driver=self
	sample(m.current_values)

func sample(values:Vector3)->void:
	if values==shown:return
	shown=values
	land.set_shader_parameter("extent",values)
	sea.set_shader_parameter("extent",values)
