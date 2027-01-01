extends "res://tests/test_atlas_return_07A.gd"
## Exercise the same upload as a device without full-float linear filtering.
const Region = preload("res://scripts/region_05Z.gd")
const VALLEY := Rect2i(1200, 1200, 400, 400)

func sample(img: Image, cell: Vector2i, tile: int) -> Vector2:
	@warning_ignore("integer_division")
	var q := img.get_pixelv(cell + Vector2i(tile % 4, tile / 4) * 400)
	return Vector2(q.r, q.g)

func check_distances(source: Image, half: Image) -> void:
	# All 2.4 million cells, both channels, excluding the valley inset.
	var before := source.get_data().to_float32_array()
	var after := half.get_data().to_float32_array()
	var peak := 0.
	var valid := true
	for y in 1600:
		var start := y * 3200
		for i in range(start, start + (2400 if y >= VALLEY.position.y else 3200)):
			var distance := absf(before[i])
			peak = maxf(peak, distance)
			var decoded := after[i] * Region.DATED_UNIT_M
			# Allow half-float truncation and centimetre-level cancellation
			# during brightness scaling, but no change of ice or land class.
			if not is_finite(decoded) or signf(decoded) != signf(before[i]) or absf(decoded - before[i]) > maxf(.05, distance * .001):
				if valid: print("First mismatch at ", i, " expected ", before[i], " decoded ", decoded)
				valid = false
	check(peak > 65504. and peak / Region.DATED_UNIT_M < 27000.,
		"Peak DATED-1 distance fits after encoding: %.2f m" % peak)
	check(valid, "RG16F preserves every sign and distance within 0.1% or 5 cm")

func run() -> void:
	app = load(ProjectSettings.get_setting("application/run/main_scene")).instantiate()
	root.add_child(app)
	await settle()
	var region: Region = app.field.regional
	var atlas: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(Region.DIR + "manifest.json")).atlas
	var bytes := region._grid(Region.DIR + atlas.file, atlas.sha256)
	var source := Image.create_from_data(1600, 1600, false, Image.FORMAT_RGF, bytes)
	var gpu := region.ages.get_image()
	check(source.get_region(VALLEY).get_data() == gpu.get_region(VALLEY).get_data(),
		"The auxiliary valley tile retains its original weights")
	var dry := sample(source, Region.DOGGER_CELL, 5)
	check(dry.y > 65504. and region._younger_plain[5].is_equal_approx(Vector2(-dry.x, dry.y) * .001),
		"Doggerland label reads original metres before upload")
	var animal := region.fauna.animals[4]
	var ground := sample(source, animal.late_cell, 5)
	check(animal.late_distances[5].is_equal_approx(Vector2(-ground.x, ground.y) * .001),
		"Reindeer read original metres before upload")
	# Decode the actual half-precision texels, not a second full-precision copy.
	gpu.convert(Image.FORMAT_RGH)
	gpu.convert(Image.FORMAT_RGF)
	check_distances(source, gpu)
	for cell: Vector2i in [Region.DOGGER_CELL, Vector2i(200, 200)]:
		var q := sample(gpu, cell, 5).lerp(sample(gpu, cell, 6), .05) * Region.DATED_UNIT_M
		check(q.x < -1250. and q.y > 2300., "Dry, ice-free at 18,000 BCE: " + str(cell))
	check(sample(gpu, Vector2i(71, 70), 5).x > 0., "Ice sheet interior stays covered")
	check(sample(gpu, Vector2i(7, 366), 5).y < 0., "Open water stays wet")
	for grid in [[Region.MODEL_DIR, region.climate], [Region.SAAL_DIR, region.saal_atlas]]:
		var meta: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(grid[0] + "manifest.json")).atlas
		var original := region._grid(grid[0] + meta.file, meta.sha256)
		check(grid[1].get_image().get_data() == original, "Existing kilometre grid unchanged: " + grid[0])
	for pair in [[-18000., region.ages], [-41050., region.climate], [-199999., region.saal_atlas], [-9050., region.ages]]:
		region.set_year(pair[0])
		check(region.paint.get_shader_parameter("ages") == pair[1], "Correct atlas at " + str(pair[0]))
	print("iOS glacial failures: ", failed)
	quit(1 if failed else 0)
