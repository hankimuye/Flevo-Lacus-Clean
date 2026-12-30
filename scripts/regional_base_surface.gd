extends Node3D
## POC-04B standalone source surface. No timeline or chronology.
const ROOT := "res://data_regional_base/"
const SIDE := 2501
const EXTENT := 160000.0
const MapShader = preload("res://shaders/regional_base_04B.gdshader")
var manifest:Dictionary
var camera_points:=PackedVector3Array()
var feature_count:=0
var class_textures:Dictionary={}
var height_textures:Dictionary={}
var map_material:ShaderMaterial
var mesh_node:MeshInstance3D
var selected_year:=1850
var ready_ok:=false

func _read_field(spec:Dictionary,expected:int)->PackedByteArray:
	var path:=ROOT+str(spec.name)
	if int(spec.bytes)!=expected or FileAccess.get_sha256(path)!=str(spec.sha256):return PackedByteArray()
	var raw:=FileAccess.get_file_as_bytes(path)
	return raw if raw.size()==expected else PackedByteArray()

func configure()->bool:
	var m=JSON.parse_string(FileAccess.get_file_as_string(ROOT+"manifest.json"))
	if not m is Dictionary or m.get("format")!="flevo-lacus-regional-base-v1":return false
	if int(m.nodes)!=SIDE or int(m.pitch_m)!=64 or int(m.extent_m)!=int(EXTENT) or m.anchors.size()!=2:return false
	for path in m.dependencies:
		if FileAccess.get_sha256("res://"+str(path))!=str(m.dependencies[path]):return false
	var fixture_bytes:=_read_field(m.camera_fixture,int(m.camera_fixture.bytes))
	var fixture=JSON.parse_string(fixture_bytes.get_string_from_utf8())
	if not fixture is Dictionary or fixture.features.size()!=14:return false
	for feat in fixture.features:
		for pt in feat.vertices_xz_m:
			var p:=Vector3(float(pt[0]),0.0,float(pt[1]))
			if absf(p.x)>EXTENT/2 or absf(p.z)>EXTENT/2:return false
			camera_points.append(p)
	feature_count=fixture.features.size()
	for a in m.anchors:
		var year:=int(a.year)
		if year not in [1850,2000] or class_textures.has(year):return false
		var classes:=_read_field(a.class_file,SIDE*SIDE)
		var heights:=_read_field(a.height_file,SIDE*SIDE*4)
		if classes.is_empty() or heights.is_empty():return false
		if classes.count(0)!=int(a.unknown_nodes) or classes[SIDE*1250+1250]!=int(a.centre_class):return false
		var ci:=Image.create_from_data(SIDE,SIDE,false,Image.FORMAT_R8,classes)
		var hi:=Image.create_from_data(SIDE,SIDE,false,Image.FORMAT_RF,heights)
		if ci.is_empty() or hi.is_empty():return false
		class_textures[year]=ImageTexture.create_from_image(ci)
		height_textures[year]=ImageTexture.create_from_image(hi)
	manifest=m
	map_material=ShaderMaterial.new()
	map_material.shader=MapShader
	for key in ["land","coast","upland","water","unknown"]:
		map_material.set_shader_parameter(key+"_color",Color(str(m.palette[key])))
	var plane:=PlaneMesh.new()
	plane.size=Vector2(EXTENT,EXTENT)
	mesh_node=MeshInstance3D.new()
	mesh_node.name="CommonRegionalSourcePlane"
	mesh_node.mesh=plane
	mesh_node.material_override=map_material
	add_child(mesh_node)
	ready_ok=true
	return select_year(1850)

func select_year(year:int)->bool:
	if not ready_ok or not class_textures.has(year):return false
	selected_year=year
	map_material.set_shader_parameter("class_grid",class_textures[year])
	map_material.set_shader_parameter("height_grid",height_textures[year])
	return true
