extends Node3D
# Isolated Urk 2000 relief trial. RCE controls the land/water classification.
# The same zero-distance crossing is shared by land and water polygons.
const ROOT := "res://data_relief/"
var land_mesh: MeshInstance3D
var water_mesh: MeshInstance3D
var heights := PackedFloat32Array()
var provenance := PackedByteArray()
var raw := PackedFloat32Array()
var raw_valid := PackedByteArray()
var distances := PackedFloat32Array()
var sample_positions := PackedVector3Array()
var manifest: Dictionary
var land_triangles := 0
var water_triangles := 0
var error_message := ""
const LAND := Color("#70965b")
const ESTIMATED := Color("#b4a57a")
const COAST := Color("#99a477")
const WATER := Color("#477e99")

func configure(data) -> bool:
	var parsed = JSON.parse_string(FileAccess.get_file_as_string(ROOT+"manifest.json"))
	if not parsed is Dictionary or parsed.get("format") != "flevo-lacus-ahn1-2000-trial-v1":
		error_message = "Invalid relief manifest"
		return false
	manifest = parsed
	if int(manifest.grid.samples) != data.samples or float(manifest.grid.pitch_m) != data.spacing:
		error_message = "Relief registration mismatch"
		return false
	heights = FileAccess.get_file_as_bytes(ROOT+"land_height_m.f32").to_float32_array()
	provenance = FileAccess.get_file_as_bytes(ROOT+"land_provenance.u8")
	raw = FileAccess.get_file_as_bytes(ROOT+"raw_values.f32").to_float32_array()
	raw_valid = FileAccess.get_file_as_bytes(ROOT+"raw_valid.u8")
	var anchor: Dictionary = data.anchor_at(2000.0)
	distances = anchor.distance
	var n: int = data.samples
	var count := n*n
	if heights.size()!=count or provenance.size()!=count or raw.size()!=count or raw_valid.size()!=count or distances.size()!=count:
		error_message = "Relief grid size mismatch"
		return false
	sample_positions.resize(count)
	for j in range(n):
		for i in range(n):
			var k := j*n+i
			var land := distances[k]>=0
			if provenance[k]>2 or raw_valid[k]>1 or not is_finite(raw[k]) or not is_finite(heights[k]):
				error_message = "Invalid relief sample"
				return false
			if (provenance[k]!=0)!=land or (provenance[k]==1)!=(land and raw_valid[k]==1):
				error_message = "Relief does not match RCE land classification"
				return false
			if provenance[k]==1 and absf(heights[k]-raw[k]*0.01)>0.00001:
				error_message = "Elevation conversion mismatch"
				return false
			if not land and heights[k]!=0.0:
				error_message = "Water sample is not a measured bed"
				return false
			sample_positions[k] = Vector3(data.min_x+i*data.spacing,heights[k] if land else 0.0,data.min_z+j*data.spacing)
	if provenance.count(1)!=int(manifest.counts.measured_land) or provenance.count(2)!=int(manifest.counts.estimated_land):
		error_message = "Relief source coverage mismatch"
		return false
	var land_surface := SurfaceTool.new()
	var water_surface := SurfaceTool.new()
	land_surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	water_surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for j in range(n-1):
		for i in range(n-1):
			var a := j*n+i
			var b := a+1
			var c := a+n
			var d := c+1
			_triangle([a,b,c],land_surface,water_surface)
			_triangle([b,d,c],land_surface,water_surface)
	land_mesh = _finish(land_surface,"AHN1Land")
	water_mesh = _finish(water_surface,"RCEWater")
	return true

func _triangle(ids: Array, land_surface: SurfaceTool, water_surface: SurfaceTool) -> void:
	# Sutherland–Hodgman clipping against the scalar shoreline in a triangle.
	for land in [true,false]:
		var positions := PackedVector3Array()
		var colors := PackedColorArray()
		for q in range(3):
			var a: int = ids[q]
			var b: int = ids[(q+1)%3]
			var a_inside: bool = (distances[a]>=0)==land
			var b_inside: bool = (distances[b]>=0)==land
			if a_inside:
				positions.append(sample_positions[a])
				colors.append((ESTIMATED if provenance[a]==2 else LAND) if land else WATER)
			if a_inside!=b_inside:
				# Canonical edge order gives identical crossing on neighbouring triangles.
				var lo := mini(a,b)
				var hi := maxi(a,b)
				var t := distances[lo]/(distances[lo]-distances[hi])
				var p := sample_positions[lo].lerp(sample_positions[hi],t)
				p.y = 0.0 # illustrative shoreline interface, not a surveyed crest
				positions.append(p)
				colors.append(COAST if land else WATER)
		if positions.size()<3:
			continue
		var st: SurfaceTool = land_surface if land else water_surface
		for q in range(1,positions.size()-1):
			var p0 := positions[0]
			var p1 := positions[q]
			var p2 := positions[q+1]
			var area := absf((p1.x-p0.x)*(p2.z-p0.z)-(p1.z-p0.z)*(p2.x-p0.x))
			if area<=0.000001:
				continue
			for i in [0,q,q+1]:
				st.set_color(colors[i])
				st.add_vertex(positions[i])
			if land:
				land_triangles+=1
			else:
				water_triangles+=1

func _finish(st: SurfaceTool,label: String) -> MeshInstance3D:
	st.index()
	st.generate_normals()
	var node := MeshInstance3D.new()
	node.name = label
	node.mesh = st.commit()
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.roughness = 1.0
	node.material_override = mat
	add_child(node)
	return node
