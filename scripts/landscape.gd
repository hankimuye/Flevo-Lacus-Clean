extends Node3D

var terrain: MeshInstance3D
var terrain_tiles: Array[MeshInstance3D] = []
var water := MeshInstance3D.new()
var terrain_material := StandardMaterial3D.new()
var mesh_indices := PackedInt32Array()
var terrain_vertices := PackedVector3Array()
var rendered_heights := PackedFloat32Array()
var rendered_distances := PackedFloat32Array()
var exposed_mask := PackedByteArray()
var data
var current_land_count := 0

func configure(source) -> void:
	data = source
	terrain_material.vertex_color_use_as_albedo = true
	terrain_material.roughness = 1.0
	for tz in range(data.tiles_per_side):
		for tx in range(data.tiles_per_side):
			var instance := MeshInstance3D.new()
			instance.name = "Terrain_%d_%d" % [tx+data.min_tile_x,tz+data.min_tile_z]
			instance.material_override = terrain_material
			add_child(instance)
			terrain_tiles.append(instance)
	terrain = terrain_tiles[0]
	var water_mesh := PlaneMesh.new()
	var width: float = (data.samples - 1) * data.spacing
	water_mesh.size = Vector2(width,width)
	water.mesh = water_mesh
	var water_material := StandardMaterial3D.new()
	water_material.albedo_color = Color("#477e99")
	water_material.roughness = 0.82
	water.material_override = water_material
	water.name = "Water"
	add_child(water)
	var n: int = data.tile_samples
	for j in range(n - 1):
		for i in range(n - 1):
			var a := j * n + i
			var b := a + 1
			var c := a + n
			var d := c + 1
			# Godot's front face is clockwise; seen from above.
			mesh_indices.append_array(PackedInt32Array([a,b,c,b,d,c]))
	var count: int = data.samples*data.samples
	terrain_vertices.resize(count)
	rendered_heights.resize(count)
	rendered_distances.resize(count)
	exposed_mask.resize(count)

func apply_state(state: Dictionary) -> void:
	var a: Dictionary = state.a
	var b: Dictionary = state.b
	var weight: float = state.weight
	var n: int = data.samples
	var pitch: float = data.spacing
	var heights_a: PackedFloat32Array = a.height
	var heights_b: PackedFloat32Array = b.height
	var distance_a: PackedFloat32Array = a.distance
	var distance_b: PackedFloat32Array = b.distance
	var drainage: Dictionary = state.get("drainage", {})
	var shoreline_interpolation: bool = state.get("shoreline_interpolation",false)
	var shoreline_removed: Dictionary = state.get("shoreline_removed",{})
	var colors := PackedColorArray()
	var normals := PackedVector3Array()
	var count := n*n
	colors.resize(count)
	normals.resize(count)
	current_land_count = 0
	var base := Color("#719561")
	var coast := Color("#b9af7d")
	var upland := Color("#4c7451")
	# Resolve shared samples once, so every neighbouring tile has exactly the same geometry.
	for j in range(n):
		for i in range(n):
			var k := j*n+i
			var h := lerpf(heights_a[k], heights_b[k], weight)
			var d := lerpf(distance_a[k], distance_b[k], weight)
			# Keep the visible water-plane crossing at the blended zero
			# contour, not at a separately interpolated clipped height.
			if shoreline_interpolation:
				# Documented loss-only, tiny-fragment correction for the
				# medieval interval. Never applied to source anchors.
				if shoreline_removed.has(k):
					d = minf(d,-8.0)
				h = clampf(d*0.02,-8.0,8.0)
			var land := d >= 0.0
			var shade_d := d
			if not drainage.is_empty() and drainage.basin[k] == 1 and not land:
				h = drainage.bed[k]
				land = h > float(drainage.level)
				shade_d = (h-float(drainage.level))*50.0
			exposed_mask[k] = 1 if land else 0
			rendered_heights[k] = h
			rendered_distances[k] = d
			terrain_vertices[k] = Vector3(data.min_x + i*pitch,h,data.min_z + j*pitch)
			if land:
				current_land_count += 1
			colors[k] = coast.lerp(base, clampf(shade_d/320.0,0.0,1.0)).lerp(
				upland,clampf(h/240.0,0.0,1.0))
	# Gradients see across the joins; one-sided differences only at the outer map edge.
	for j in range(n):
		for i in range(n):
			var k := j*n+i
			var west := j*n+maxi(0,i-1)
			var east := j*n+mini(n-1,i+1)
			var north := maxi(0,j-1)*n+i
			var south := mini(n-1,j+1)*n+i
			var dx: float = (rendered_heights[east]-rendered_heights[west]) / (pitch*float(mini(n-1,i+1)-maxi(0,i-1)))
			var dz: float = (rendered_heights[south]-rendered_heights[north]) / (pitch*float(mini(n-1,j+1)-maxi(0,j-1)))
			normals[k] = Vector3(-dx,1.0,-dz).normalized()
	var tile_samples: int = data.tile_samples
	var cells := tile_samples - 1
	var side: int = data.tiles_per_side
	# Build all surfaces from the same resolved date before committing them.
	var meshes: Array[ArrayMesh] = []
	for tz in range(side):
		for tx in range(side):
			var tv := PackedVector3Array()
			var tn := PackedVector3Array()
			var tc := PackedColorArray()
			for j in range(tile_samples):
				var start := (tz*cells+j)*n+tx*cells
				tv.append_array(terrain_vertices.slice(start,start+tile_samples))
				tn.append_array(normals.slice(start,start+tile_samples))
				tc.append_array(colors.slice(start,start+tile_samples))
			var arrays := []
			arrays.resize(Mesh.ARRAY_MAX)
			arrays[Mesh.ARRAY_VERTEX] = tv
			arrays[Mesh.ARRAY_NORMAL] = tn
			arrays[Mesh.ARRAY_COLOR] = tc
			arrays[Mesh.ARRAY_INDEX] = mesh_indices
			var new_mesh := ArrayMesh.new()
			new_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
			meshes.append(new_mesh)
	for i in range(meshes.size()):
		terrain_tiles[i].mesh = meshes[i]
	water.position.y = float(state.water)
	water.visible = drainage.is_empty()
