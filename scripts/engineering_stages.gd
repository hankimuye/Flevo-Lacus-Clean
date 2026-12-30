extends Node3D
# Local schematic dike overlay. The terrain is never changed by a closure event.
const Timeline = preload("res://scripts/timeline.gd")
# Authored order of this small local timeline.
const SHORE_START := 0
const SHORE_END := 7
const PUMP_START := 10
const PUMP_END := 11
var stages: Array = []
var dikes := {}
var error_message := ""
var geometry: Dictionary
var active_ids: Array = []

func configure(path: String) -> bool:
	var parsed = JSON.parse_string(FileAccess.get_file_as_string(path))
	if not parsed is Dictionary or parsed.get("format") != "flevo-lacus-nop-stages-v8":
		error_message = "Invalid engineering manifest"
		return false
	geometry = parsed.geometry
	stages = parsed.stages
	var features: Array = parsed.dikes
	if features.size() != 2 or stages.size() != 13:
		error_message = "Unexpected engineering preview inventory"
		return false
	if not _validate(features):
		return false
	var material := StandardMaterial3D.new()
	material.albedo_color = Color("#c7b28d")
	material.roughness = 0.94
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	for feature in features:
		var parent := Node3D.new()
		parent.name = "Dike_" + str(feature.id)
		add_child(parent)
		for path_points in feature.paths:
			var instance := MeshInstance3D.new()
			instance.mesh = _ribbon(path_points)
			instance.material_override = material
			parent.add_child(instance)
		parent.visible = false
		dikes[feature.id] = parent
	return true

func _validate(features: Array) -> bool:
	var known := {}
	for f in features:
		if known.has(f.id) or f.paths.is_empty():
			error_message = "Duplicate or empty dike geometry"
			return false
		known[f.id] = float(f.completed_year)
		for path_points in f.paths:
			if path_points.size() < 2:
				error_message = "Dike needs at least two points"
				return false
			var prev := Vector2(INF, INF)
			for p in path_points:
				var pos := Vector2(float(p[0]),float(p[1]))
				if not is_finite(pos.x) or not is_finite(pos.y) or absf(pos.x)>8100.001 or absf(pos.y)>8100.001 or pos == prev:
					error_message = "Invalid clipped dike coordinate"
					return false
				prev = pos
	if not known.has("urk_lemmer") or not known.has("nop_south"):
		error_message = "Unexpected dike identifiers"
		return false
	var first_date := Timeline.date_value(1939,10,3)
	var second_date := Timeline.date_value(1940,12,13)
	if absf(float(known["urk_lemmer"])-first_date) > 0.00000001 or absf(float(known["nop_south"])-second_date) > 0.00000001:
		error_message = "Completion dates do not match researched milestones"
		return false
	var dates := [-249.0,100.0,800.0,900.0,1100.0,1250.0,1500.0,1850.0,first_date,second_date,Timeline.date_value(1941,1,7),Timeline.date_value(1942,9,9),2000.0]
	var expected_ids := [[],[],[],[],[],[],[],[],["urk_lemmer"],["urk_lemmer","nop_south"],["urk_lemmer","nop_south"],["urk_lemmer","nop_south"],[]]
	for i in range(stages.size()):
		var stage: Dictionary = stages[i]
		var expected_base: float = dates[i] if i in [0,1,2,3,4,5,6,7,12] else 1850.0
		if absf(float(stage.date)-dates[i]) > 0.00000001 or float(stage.base_year) != expected_base or stage.dikes != expected_ids[i]:
			error_message = "Incorrect stage ordering, base map or completed dikes"
			return false
	return true

func nearest_index(date: float) -> int:
	var nearest := 0
	var distance := INF
	for i in range(stages.size()):
		var delta := absf(float(stages[i].date)-date)
		if delta < distance:
			nearest = i
			distance = delta
	return nearest

func set_stage(index: int) -> void:
	active_ids = stages[index].dikes.duplicate()
	_update_visibility()

func clear_stage() -> void:
	active_ids.clear()
	_update_visibility()

func _update_visibility() -> void:
	for id in dikes:
		dikes[id].visible = active_ids.has(id)

func _ribbon(path_points: Array) -> ArrayMesh:
	# Schematic trapezoidal cross-section. Shared cross-sections
	# make a continuous strip at turns; no claim about historical dimensions.
	var base_half := float(geometry.display_base_width_m)*0.5
	var crest_half := float(geometry.display_crest_width_m)*0.5
	var base_y := float(geometry.display_base_y_m)
	var crest_y := float(geometry.display_crest_y_m)
	var points := PackedVector2Array()
	for p in path_points:
		points.append(Vector2(float(p[0]),float(p[1])))
	var sections := []
	for i in range(points.size()):
		var incoming := (points[i]-points[maxi(i-1,0)]).normalized()
		var outgoing := (points[mini(i+1,points.size()-1)]-points[i]).normalized()
		var tangent := (incoming+outgoing).normalized()
		if tangent.length_squared() < 0.001:
			tangent = incoming if incoming.length_squared() > 0 else outgoing
		var cross := Vector2(-tangent.y,tangent.x)
		var left_base := points[i]+cross*base_half
		var right_base := points[i]-cross*base_half
		var left_crest := points[i]+cross*crest_half
		var right_crest := points[i]-cross*crest_half
		sections.append([
			Vector3(left_base.x,base_y,left_base.y),Vector3(left_crest.x,crest_y,left_crest.y),
			Vector3(right_crest.x,crest_y,right_crest.y),Vector3(right_base.x,base_y,right_base.y)])
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in range(sections.size()-1):
		for edge in range(3):
			var a: Vector3 = sections[i][edge]
			var b: Vector3 = sections[i+1][edge]
			var c: Vector3 = sections[i+1][edge+1]
			var d: Vector3 = sections[i][edge+1]
			_quad(surface,a,b,c,d)
	# Caps mark the end of the preview geometry, not a historically observed dike end.
	var first: Array = sections.front()
	var last: Array = sections.back()
	_quad(surface,first[0],first[1],first[2],first[3])
	_quad(surface,last[3],last[2],last[1],last[0])
	return surface.commit()

func _quad(surface: SurfaceTool,a: Vector3,b: Vector3,c: Vector3,d: Vector3) -> void:
	_triangle(surface,a,d,c)
	_triangle(surface,a,c,b)

func _triangle(surface: SurfaceTool,a: Vector3,b: Vector3,c: Vector3) -> void:
	var normal := (c-a).cross(b-a).normalized()
	for v in [a,b,c]:
		surface.set_normal(normal)
		surface.add_vertex(v)
