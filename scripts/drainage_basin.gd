extends Node3D
# POC-only water-level demonstration. Not historical bathymetry or surveyed contours.
const Timeline = preload("res://scripts/timeline.gd")
const ROOT = "res://data_historical/"
var basin := PackedByteArray()
var eligible := PackedByteArray()
var bed := PackedFloat32Array()
var outside: MeshInstance3D
var inside: MeshInstance3D
var start := Timeline.date_value(1941,1,7)
var finish := Timeline.date_value(1942,9,9)
var end_level := -7.5
var level := 0.0
var active := false
var error_message := ""

func configure(data) -> bool:
	var manifest = JSON.parse_string(FileAccess.get_file_as_string(ROOT+"drainage_basin.json"))
	if not manifest is Dictionary or manifest.get("format") != "flevo-lacus-nop-drainage-v1":
		error_message = "Invalid drainage manifest"
		return false
	if absf(float(manifest.timeline.pump_start)-start)>0.00000001 or absf(float(manifest.timeline.official_dry)-finish)>0.00000001 or float(manifest.timeline.end_level)!=end_level:
		error_message = "Drainage dates or illustrative end level mismatch"
		return false
	basin = FileAccess.get_file_as_bytes(ROOT+manifest.files.basin)
	eligible = FileAccess.get_file_as_bytes(ROOT+manifest.files.eligible)
	bed = FileAccess.get_file_as_bytes(ROOT+manifest.files.bed).to_float32_array()
	var count: int = data.samples*data.samples
	if basin.size()!=count or eligible.size()!=count or bed.size()!=count:
		error_message = "Drainage grid sizes do not match the terrain"
		return false
	var old: Dictionary = data.anchor_at(1850.0)
	var modern: Dictionary = data.anchor_at(2000.0)
	var expected_eligible := 0
	for k in range(count):
		var expected: bool = basin[k]==1 and old.distance[k]<0.0 and modern.distance[k]>=0.0
		if basin[k]>1 or eligible[k]>1 or (eligible[k]==1)!=expected or not is_finite(bed[k]):
			error_message = "Invalid drainage grid sample"
			return false
		if basin[k]==0 or old.distance[k]>=0.0:
			if bed[k]!=old.height[k]:
				error_message = "Drainage may not change original land or exterior"
				return false
		elif expected:
			expected_eligible += 1
			if bed[k]<-7.000001 or bed[k]>-0.999999:
				error_message = "Schematic emergence bed outside declared range"
				return false
		elif bed[k]!=-9.0:
			error_message = "Residual-water proxy changed"
			return false
	if expected_eligible!=int(manifest.counts.eligible_samples) or basin.count(1)!=int(manifest.counts.basin_samples):
		error_message = "Drainage inventory mismatch"
		return false
	var material := StandardMaterial3D.new()
	material.albedo_color = Color("#477e99")
	material.roughness = 0.82
	outside = _water_mesh(manifest.water_meshes.outside,material)
	inside = _water_mesh(manifest.water_meshes.inside,material)
	if outside==null or inside==null:
		error_message = "Invalid partitioned water geometry"
		return false
	outside.name = "ExteriorWater"
	inside.name = "BasinWater"
	set_active(false,start)
	return true

func _water_mesh(spec: Dictionary, material: StandardMaterial3D) -> MeshInstance3D:
	var xz := FileAccess.get_file_as_bytes(ROOT+spec.vertices).to_float32_array()
	var indices := FileAccess.get_file_as_bytes(ROOT+spec.indices).to_int32_array()
	var count := int(spec.vertex_count)
	if count<=0 or xz.size()!=count*2 or indices.size()!=int(spec.index_count) or indices.size()%3!=0:
		return null
	var vertices := PackedVector3Array()
	var normals := PackedVector3Array()
	vertices.resize(count)
	normals.resize(count)
	for i in range(count):
		var x := xz[i*2]
		var z := xz[i*2+1]
		if not is_finite(x) or not is_finite(z) or absf(x)>8192.0 or absf(z)>8192.0:
			return null
		vertices[i] = Vector3(x,0,z)
		normals[i] = Vector3.UP
	for i in indices:
		if i<0 or i>=count:
			return null
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = vertices
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_INDEX] = indices
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	var instance := MeshInstance3D.new()
	instance.mesh = mesh
	instance.material_override = material
	add_child(instance)
	return instance

func progress(date: float) -> float:
	return clampf((date-start)/(finish-start),0.0,1.0)

func state_at(date: float) -> Dictionary:
	return {"basin":basin,"bed":bed,"level":lerpf(0.0,end_level,progress(date))}

func set_active(enabled: bool,date: float) -> void:
	active = enabled
	level = lerpf(0.0,end_level,progress(date)) if enabled else 0.0
	outside.visible = active
	inside.visible = active
	inside.position.y = level
