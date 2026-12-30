extends Node3D
# Static, prevalidated two-resolution Urk relief surfaces, not runtime LOD.
const ROOT := "res://data_relief_detail/"
const REFERENCE_ROOT := "res://data_relief_conditioned/"
const CORRECTED_ROOT := "res://data_relief_2000_corrected/"
const MODERN_ROOT := "res://data_relief_modern_2026/"
const MODERN_VECTOR_ROOT := "res://data_relief_modern_2026_vector/"
const LIGHTHOUSE_SHORE_TRIAL_ROOT := "res://data_relief_2000_shore_trial/"
enum Variant { AHN1, AHN2_REFERENCE, CORRECTED_2000, MODERN_2026, MODERN_VECTOR_2026, LIGHTHOUSE_SHORE_TRIAL_2000 }
var asset_root := ROOT
var land_mesh: MeshInstance3D
var water_mesh: MeshInstance3D
var manifest: Dictionary
var error_message := ""
var modern_water := false

func configure(data, variant: int = Variant.AHN1) -> bool:
	var expected_format: String
	var land_label: String
	modern_water = variant == Variant.MODERN_2026 or variant == Variant.MODERN_VECTOR_2026
	match variant:
		Variant.AHN1:
			asset_root = ROOT
			expected_format = "flevo-lacus-ahn1-2000-detail-v1"
			land_label = "AHN1Land"
		Variant.AHN2_REFERENCE:
			asset_root = REFERENCE_ROOT
			expected_format = "flevo-lacus-ahn2-ground-reference-v1"
			land_label = "AHN2ReferenceLand"
		Variant.CORRECTED_2000:
			asset_root = CORRECTED_ROOT
			expected_format = "flevo-lacus-2000-corrected-relief-v1"
			land_label = "Corrected2000Land"
		Variant.MODERN_2026:
			asset_root = MODERN_ROOT
			expected_format = "flevo-lacus-2026-modern-relief-v1"
			land_label = "AHN6ModernLand"
		Variant.MODERN_VECTOR_2026:
			asset_root = MODERN_VECTOR_ROOT
			expected_format = "flevo-lacus-2026-vector-relief-v1"
			land_label = "AHN6VectorModernLand"
		Variant.LIGHTHOUSE_SHORE_TRIAL_2000:
			asset_root = LIGHTHOUSE_SHORE_TRIAL_ROOT
			expected_format = "flevo-lacus-2000-lighthouse-shore-trial-v1"
			land_label = "LighthouseShoreTrialLand"
		_:
			error_message = "Unknown Urk detail variant"
			return false
	var parsed = JSON.parse_string(FileAccess.get_file_as_string(asset_root+"manifest.json"))
	if not parsed is Dictionary or parsed.get("format") != expected_format:
		error_message = "Invalid detailed relief manifest"
		return false
	manifest = parsed
	if data.samples!=257 or data.spacing!=64.0 or int(manifest.grid.extent_m)!=16384 or int(manifest.grid.fine_spacing_m)!=16 or int(manifest.grid.fine_extent_m)!=4096:
		error_message = "Fine detail registration mismatch"
		return false
	land_mesh = _load_mesh("land", land_label)
	water_mesh = _load_mesh("water", "TOP10NLWater" if modern_water else "RCEWater")
	if land_mesh==null or water_mesh==null:
		if error_message.is_empty():
			error_message = "Detailed relief mesh invalid"
		return false
	add_child(land_mesh)
	add_child(water_mesh)
	return true

func _read_field(spec: Dictionary) -> PackedByteArray:
	var file: String = asset_root + str(spec.name)
	if not FileAccess.file_exists(file) or FileAccess.get_sha256(file) != str(spec.sha256):
		error_message = "Detailed mesh asset failed checksum: "+file
		return PackedByteArray()
	return FileAccess.get_file_as_bytes(file)

func _load_mesh(kind: String,label_text: String) -> MeshInstance3D:
	var record: Dictionary = manifest.meshes[kind]
	var count := int(record.vertices)
	var triangles := int(record.triangles)
	var vb := _read_field(record.files.vertices).to_float32_array()
	var nb := _read_field(record.files.normals).to_float32_array()
	var cb := _read_field(record.files.colors).to_float32_array()
	var indices := _read_field(record.files.indices).to_int32_array()
	if count<=0 or triangles<=0 or vb.size()!=count*3 or nb.size()!=count*3 or cb.size()!=count*4 or indices.size()!=triangles*3:
		error_message = "Detailed mesh array size mismatch"
		return null
	var vertices := PackedVector3Array()
	var normals := PackedVector3Array()
	var colors := PackedColorArray()
	vertices.resize(count)
	normals.resize(count)
	colors.resize(count)
	for i in range(count):
		var v := Vector3(vb[3*i],vb[3*i+1],vb[3*i+2])
		var n := Vector3(nb[3*i],nb[3*i+1],nb[3*i+2])
		var c := Color(cb[4*i],cb[4*i+1],cb[4*i+2],cb[4*i+3])
		if not v.is_finite() or not n.is_finite() or absf(v.x)>8192.001 or absf(v.z)>8192.001 or absf(n.length()-1)>0.001 or n.y<=0 or (kind=="water" and not modern_water and v.y!=0) or (kind=="water" and modern_water and (v.y < -10 or v.y > 5 or not n.is_equal_approx(Vector3.UP))):
			error_message = "Invalid detailed mesh vertex or normal"
			return null
		vertices[i]=v
		normals[i]=n
		colors[i]=c
	for index in indices:
		if index<0 or index>=count:
			error_message = "Detailed mesh index out of bounds"
			return null
	# Modern disconnected water components have different illustrative levels,
	# but every individual water triangle must remain horizontal.
	if kind=="water" and modern_water:
		for i in range(0,indices.size(),3):
			if vertices[indices[i]].y != vertices[indices[i+1]].y or vertices[indices[i]].y != vertices[indices[i+2]].y:
				error_message = "Modern water triangle is not horizontal"
				return null
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = vertices
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_COLOR] = colors
	arrays[Mesh.ARRAY_INDEX] = indices
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	var node := MeshInstance3D.new()
	node.name = label_text
	node.mesh = mesh
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.roughness = 1.0
	node.material_override = mat
	return node
