extends Node3D
# A single static, Urk-only mesh batch. Height variants are developer-authored,
# not viewer zoom/scale controls. Terrain already has its own display scale.
const ROOT := "res://data_building_massing_2027_extended/"
const ROOF_TRIAL_ROOT := "res://data_building_roof_trial_2027/"
const ROOF_GROUP_ROOT := "res://data_building_roof_group_trial_2027/"
const ROOF_EXPANSION_ROOT := "res://data_building_roof_expansion_2027/"
const ROOF_DISTRICT_ROOT := "res://data_building_roof_district_2027/"
const ROOF_URBAN_ROOT := "res://data_building_roof_urban_2027/"
const ROOF_COVERAGE_ROOT := "res://data_building_roof_coverage_2027/"
const SURVIVOR_2000_ROOT := "res://data_building_survivor_proxy_2000/"
var active_root: String = ROOT
var manifest: Dictionary
var mesh_instance: MeshInstance3D
var error_message := ""
var height_scale := 0

func _read_asset(name: String) -> PackedByteArray:
	var spec: Dictionary = manifest.files.get(name,{})
	var path := active_root+name
	if spec.get("name") != name or not FileAccess.file_exists(path) or FileAccess.get_sha256(path) != spec.get("sha256"):
		error_message = "Invalid building asset checksum: "+name
		return PackedByteArray()
	var bytes := FileAccess.get_file_as_bytes(path)
	if bytes.size()!=int(spec.get("bytes",-1)):
		error_message = "Invalid building asset size: "+name
		return PackedByteArray()
	return bytes

func configure(scale: int, ground_manifest: Dictionary, data_root: String = ROOT) -> bool:
	if scale not in [1,2,4] or mesh_instance!=null or data_root not in [ROOT,ROOF_TRIAL_ROOT,ROOF_GROUP_ROOT,ROOF_EXPANSION_ROOT,ROOF_DISTRICT_ROOT,ROOF_URBAN_ROOT,ROOF_COVERAGE_ROOT,SURVIVOR_2000_ROOT]:
		error_message = "Invalid building scale or repeated configuration"
		return false
	active_root = data_root
	var parsed = JSON.parse_string(FileAccess.get_file_as_string(active_root+"manifest.json"))
	var proxy_2000 := data_root == SURVIVOR_2000_ROOT
	var expected_format := "flevo-lacus-2000-survivor-proxy-v1" if proxy_2000 else "flevo-lacus-2027-building-massing-v1"
	if not parsed is Dictionary or parsed.get("format") != expected_format:
		error_message = "Invalid building massing manifest"
		return false
	manifest = parsed
	var approved_scale := false
	for allowed in manifest.display.building_height_scales:
		if float(allowed)==float(scale):
			approved_scale=true
	if not approved_scale:
		error_message = "Unsupported building display scale for this asset"
		return false
	if proxy_2000:
		var expected_ground_path := "res://data_relief_2000_corrected/manifest.json"
		if int(manifest.presentation_year)!=2000 or float(manifest.display.terrain_scale)!=4.0 or scale!=1 or ground_manifest.get("format")!="flevo-lacus-2000-corrected-relief-v1" or ground_manifest!=JSON.parse_string(FileAccess.get_file_as_string(expected_ground_path)) or manifest.source.corrected_relief_manifest_sha256!=FileAccess.get_sha256(expected_ground_path):
			error_message = "Survivor proxy / corrected 2000 ground registration mismatch"
			return false
	elif int(manifest.presentation_year)!=2027 or float(manifest.display.terrain_scale)!=float(ground_manifest.get("display",{}).get("vertical_exaggeration",0.0)) or manifest.source.modern_relief_manifest_sha256!=FileAccess.get_sha256("res://data_relief_modern_2026_vector/manifest.json"):
		error_message = "Building massing / ground registration mismatch"
		return false
	var count := int(manifest.counts.vertices)
	var triangles := int(manifest.counts.triangles)
	var vb := _read_asset("vertices_base.f32").to_float32_array()
	var hb := _read_asset("roof_offsets.f32").to_float32_array()
	var nb := _read_asset("normals.f32").to_float32_array()
	var cb := _read_asset("colors.f32").to_float32_array()
	var ix := _read_asset("indices.i32").to_int32_array()
	if count<=0 or triangles<=0 or vb.size()!=count*3 or hb.size()!=count or nb.size()!=count*3 or cb.size()!=count*4 or ix.size()!=triangles*3:
		if error_message.is_empty():
			error_message = "Building massing array size mismatch"
		return false
	var positions := PackedVector3Array()
	var normals := PackedVector3Array()
	var colors := PackedColorArray()
	positions.resize(count)
	normals.resize(count)
	colors.resize(count)
	for i in range(count):
		var h := hb[i]
		var v := Vector3(vb[3*i],vb[3*i+1]+scale*h,vb[3*i+2])
		var n := Vector3(nb[3*i],nb[3*i+1],nb[3*i+2])
		var c := Color(cb[4*i],cb[4*i+1],cb[4*i+2],cb[4*i+3])
		if not v.is_finite() or not n.is_finite() or not is_finite(h) or h<0 or h>100 or absf(v.x)>2500 or absf(v.z)>2500 or absf(n.length()-1)>0.001 or not (is_finite(c.r) and is_finite(c.g) and is_finite(c.b) and is_finite(c.a)):
			error_message = "Invalid massing vertex, height offset, normal or colour"
			return false
		positions[i]=v
		normals[i]=n
		colors[i]=c
	for index in ix:
		if index<0 or index>=count:
			error_message = "Building massing index out of bounds"
			return false
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = positions
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_COLOR] = colors
	arrays[Mesh.ARRAY_INDEX] = ix
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.roughness = 1.0
	mesh_instance = MeshInstance3D.new()
	mesh_instance.name = "UrkBuildingMassingBatch"
	mesh_instance.mesh = mesh
	mesh_instance.material_override = mat
	add_child(mesh_instance)
	height_scale = scale
	return true
