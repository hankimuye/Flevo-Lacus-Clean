extends RefCounted
## Dimensionless signed land score, positive on land. No physical distances.
const SIZE := Vector2i(320, 192)
const MANIFEST := "res://data_espelo_trial/manifest.json"
const LAND := Color("#719561")
const COAST := Color("#b9af7d")
const WATER := Color("#477e99")
var manifest: Dictionary
var keys: Array
var main_center: Vector2
var remnant_center: Vector2
var bridge_end: Vector2
var urk_symbol: Vector2
var replacement_symbol: Vector2

func _init() -> void:
	manifest = JSON.parse_string(FileAccess.get_file_as_string(MANIFEST))
	keys = manifest.keyframes
	var p: Dictionary = manifest.illustrative_parameters
	main_center = _vec(p.main_center)
	remnant_center = _vec(p.remnant_center)
	bridge_end = _vec(p.bridge_end)
	urk_symbol = _vec(p.urk_symbol)
	replacement_symbol = _vec(p.replacement_symbol)

func _vec(a: Array) -> Vector2:
	return Vector2(float(a[0]), float(a[1]))

func params(year: float) -> Vector3:
	var t := clampf(year, float(keys[0][0]), float(keys[-1][0]))
	for i in range(keys.size()-1):
		var a: Array = keys[i]
		var b: Array = keys[i+1]
		if t <= float(b[0]):
			return Vector3(a[1], a[2], a[3]).lerp(Vector3(b[1], b[2], b[3]), inverse_lerp(float(a[0]), float(b[0]), t))
	return Vector3(keys[-1][1], keys[-1][2], keys[-1][3])

func score(p: Vector2, values: Vector3) -> float:
	var m := p-main_center
	# Slightly irregular illustrative outline formed from overlapping ellipses.
	var main := values.x - Vector2(m.x, m.y*0.70).length()
	var lobe := 0.155 - Vector2(m.x-0.09, (m.y+0.12)*0.82).length()
	main = maxf(main, lobe)
	var q := p-remnant_center
	var remnant := values.y - Vector2(q.x, q.y*0.72).length()
	var along := bridge_end-remnant_center
	var nearest := remnant_center+along*clampf(q.dot(along)/along.length_squared(), 0.0, 1.0)
	var bridge := values.z - Vector2(p.x-nearest.x, (p.y-nearest.y)*0.72).length()
	return maxf(main, maxf(remnant, bridge))

func sample(year: float) -> PackedFloat32Array:
	var values := params(year)
	var result := PackedFloat32Array()
	result.resize(SIZE.x*SIZE.y)
	for row in range(SIZE.y):
		var y := (float(row)+0.5)/SIZE.y
		for col in range(SIZE.x):
			result[row*SIZE.x+col] = score(Vector2((float(col)+0.5)/SIZE.x, y), values)
	return result

func image(scores: PackedFloat32Array) -> Image:
	# Actual moving land/water classification, with a narrow antialias/coast band.
	var pixels := PackedByteArray()
	pixels.resize(scores.size()*3)
	for i in range(scores.size()):
		var d := scores[i]
		var c := WATER
		if d >= 0.0:
			c = COAST.lerp(LAND, smoothstep(0.0, 0.014, d))
		pixels[3*i]=c.r8
		pixels[3*i+1]=c.g8
		pixels[3*i+2]=c.b8
	return Image.create_from_data(SIZE.x, SIZE.y, false, Image.FORMAT_RGB8, pixels)
