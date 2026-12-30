extends RefCounted

var anchors: Array = []
var samples := 0 # unique samples across the whole POC map
var tile_samples := 0
var tiles_per_side := 0
var spacing := 0.0
var min_x := 0.0
var min_z := 0.0
var min_tile_x := 0
var min_tile_z := 0
var error_message := ""
var mode := "synthetic"
var medieval_corrections := {}

func load_data(path: String) -> bool:
	anchors.clear()
	medieval_corrections.clear()
	error_message = ""
	var parsed = JSON.parse_string(FileAccess.get_file_as_string(path))
	if not parsed is Dictionary or parsed.get("format") != "flevo-lacus-poc-tiles-v2":
		return _fail("Invalid tiled manifest")
	mode = str(parsed.get("mode","synthetic"))
	if mode not in ["synthetic","historical_snapshots"]:
		return _fail("Unsupported POC data mode")
	var grid: Dictionary = parsed.grid
	tile_samples = int(grid.tile_samples)
	tiles_per_side = int(grid.tiles_x)
	spacing = float(grid.spacing_m)
	min_tile_x = int(grid.min_tile_x)
	min_tile_z = int(grid.min_tile_z)
	if tile_samples != 129 or tiles_per_side != 2 or int(grid.tiles_z) != tiles_per_side or not is_finite(spacing) or spacing != 64.0 or min_tile_x != -1 or min_tile_z != -1:
		return _fail("Unsupported POC grid settings")
	var cells := tile_samples - 1
	var span := cells * spacing
	samples = tiles_per_side * cells + 1
	min_x = min_tile_x * span
	min_z = min_tile_z * span
	var tile_count := tile_samples * tile_samples
	var count := samples * samples
	var previous := -INF
	var directory := path.get_base_dir()
	for item in parsed.anchors:
		var t := float(item.year)
		var radius := float(item.coverage_radius_m)
		var blended: bool = mode=="historical_snapshots" and t in [900.0,1100.0]
		if blended and item.get("source_id","")!="RCE-POP-2020-MIX":
			return _fail("Invalid composite source")
		if not is_finite(t) or t <= previous or not is_finite(radius) or radius <= 0.0 or radius > -min_x:
			return _fail("Invalid anchor date or coverage radius")
		var heights := PackedFloat32Array()
		var distances := PackedFloat32Array()
		var seen := PackedByteArray()
		var classes := PackedByteArray()
		if mode == "historical_snapshots":
			classes.resize(count)
		heights.resize(count)
		distances.resize(count)
		seen.resize(count)
		var tile_seen := {}
		var tiles: Array = item.tiles
		if tiles.size() != tiles_per_side * tiles_per_side:
			return _fail("Missing or extra tiles in " + item.id)
		for tile in tiles:
			var tx := int(tile.x)
			var tz := int(tile.z)
			if float(tile.x) != float(tx) or float(tile.z) != float(tz):
				return _fail("Noninteger tile coordinates")
			var ix := tx - min_tile_x
			var iz := tz - min_tile_z
			var key := Vector2i(ix,iz)
			if ix < 0 or ix >= tiles_per_side or iz < 0 or iz >= tiles_per_side or tile_seen.has(key):
				return _fail("Duplicate or unexpected tile coordinate in " + item.id)
			tile_seen[key] = true
			var height := _read_bytes(directory.path_join(tile.height_file), tile_count * 4)
			var distance := _read_bytes(directory.path_join(tile.land_distance_file), tile_count * 4)
			var validity := _read_bytes(directory.path_join(tile.validity_file), tile_count)
			if height.size() != tile_count * 4 or distance.size() != tile_count * 4 or validity.size() != tile_count:
				return _fail("Missing or incorrectly sized tile sample array: " + item.id)
			var tile_heights := height.to_float32_array()
			var tile_distances := distance.to_float32_array()
			var tile_classes := PackedByteArray()
			if mode == "historical_snapshots":
				tile_classes = _read_bytes(directory.path_join(tile.get("class_file","")), tile_count)
				if tile_classes.size() != tile_count:
					return _fail("Missing historical class samples")
			for j in range(tile_samples):
				for i in range(tile_samples):
					var k := j*tile_samples+i
					var g := (iz*cells+j)*samples+ix*cells+i
					var h := tile_heights[k]
					var d := tile_distances[k]
					if validity[k] != 1 or not is_finite(h) or not is_finite(d):
						return _fail("Unsupported invalid sample in tile")
					if seen[g] != 0 and (heights[g] != h or distances[g] != d):
						return _fail("Mismatched shared tile sample in %s at (%d,%d)" % [item.id,ix*cells+i,iz*cells+j])
					if mode == "historical_snapshots":
						var cls := int(tile_classes[k])
						var land := cls == 14 if blended else cls >= 4 and cls <= 12
						var supported := cls in [14,15] if blended else cls >= 1 and cls <= 13
						if not supported or d == 0.0 or h == 0.0 or (d > 0.0) != land or (h > 0.0) != land:
							return _fail("Historical class/distance/relief mismatch")
						if seen[g] != 0 and classes[g] != cls:
							return _fail("Mismatched shared historical class")
						classes[g] = cls
					heights[g] = h
					distances[g] = d
					seen[g] = 1
		if seen.count(0) != 0:
			return _fail("Incomplete grid coverage in " + item.id)
		var water := float(item.water_level_m)
		if not is_finite(water):
			return _fail("Invalid water level")
		var anchor := {"id":item.id,"year":t,"radius":radius,
			"height":heights,"distance":distances,"water":water,"classes":classes}
		if blended:
			var regional := _read_bytes(directory.path_join(item.regional_class_file),count)
			var validity := _read_bytes(directory.path_join(item.regional_validity_file),count)
			var weights := _read_bytes(directory.path_join(item.regional_weight_file),count*4).to_float32_array()
			if regional.size()!=count or validity.size()!=count or weights.size()!=count:
				return _fail("Missing composite source masks")
			for k in range(count):
				if validity[k]>1 or not is_finite(weights[k]) or weights[k]<0.0 or weights[k]>1.0:
					return _fail("Invalid composite source weight")
				if validity[k]==0:
					if regional[k]!=255 or weights[k]!=0.0:
						return _fail("Unknown regional coverage may not affect blend")
				elif regional[k]>3 or (weights[k]==1.0 and (regional[k]>=2)!=(classes[k]==14)):
					return _fail("Inconsistent fully weighted regional class")
			anchor["regional_classes"] = regional
			anchor["regional_validity"] = validity
			anchor["regional_weights"] = weights
		elif mode == "historical_snapshots":
			var resolution := float(item.get("source_resolution_m",-1.0))
			var expected_resolution := 160.0 if t < 800.0 else 70.0
			if resolution != expected_resolution:
				return _fail("Source grid spacing mismatch")
			var epoch := float(item.get("source_epoch",INF))
			var expected_epoch := t-1.0 if t<=0.0 else t
			if not is_finite(epoch) or epoch != expected_epoch or epoch==0.0:
				return _fail("Conventional source epoch / astronomical date mismatch")
			anchor["source_resolution_m"] = resolution
			anchor["source_epoch"] = int(epoch)
		anchors.append(anchor)
		previous = t
	if mode == "synthetic" and anchors.size() != 3:
		return _fail("Expected three synthetic anchors")
	if mode == "historical_snapshots":
		if anchors.size() != 9 or anchors[0].year != -249.0 or anchors[1].year != 100.0 or anchors[2].year != 800.0 or anchors[3].year != 900.0 or anchors[4].year != 1100.0 or anchors[5].year != 1250.0 or anchors[6].year != 1500.0 or anchors[7].year != 1850.0 or anchors[8].year != 2000.0:
			return _fail("Expected seven national and two composite anchor dates")
		if not _load_medieval_corrections(directory.path_join("medieval_corrections.json")):
			return _fail("Invalid medieval display corrections")
	return true

func _load_medieval_corrections(path: String) -> bool:
	var manifest = JSON.parse_string(FileAccess.get_file_as_string(path))
	if not manifest is Dictionary or manifest.get("format") != "flevo-lacus-medieval-corrections-v1" or manifest.get("interval") != [1250.0,1500.0] or int(manifest.grid_samples)!=samples or float(manifest.negative_display_distance_m)!=-8.0:
		return false
	var a: PackedFloat32Array = anchor_at(1250.0).distance
	var b: PackedFloat32Array = anchor_at(1500.0).distance
	if manifest.nodes.size()!=int(manifest.counts.corrected_nodes) or manifest.nodes.size()!=22:
		return false
	for node in manifest.nodes:
		var k := int(node.index)
		var year := int(node.from_year)
		if k<0 or k>=a.size() or float(k)!=float(node.index) or float(year)!=float(node.from_year) or year<=1250 or year>=1500 or medieval_corrections.has(k):
			return false
		if a[k]<=0 or b[k]>=0 or lerpf(a[k],b[k],(year-1250.0)/250.0)<0:
			return false
		medieval_corrections[k] = year
	return true

func _read_bytes(path: String, expected: int) -> PackedByteArray:
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null or file.get_length() != expected:
		return PackedByteArray()
	return file.get_buffer(expected)

func _fail(message: String) -> bool:
	error_message = message
	anchors.clear()
	return false

func anchor_at(year: float) -> Dictionary:
	for a in anchors:
		if a.year == year:
			return a
	return {}

func state_at(date: float) -> Dictionary:
	if mode == "historical_snapshots":
		for a in anchors:
			if date == a.year:
				return {"a":a,"b":a,"weight":0.0,"radius":a.radius,"water":a.water}
		# Only historically compatible pre-1850 pairs. Engineering is separate.
		for i in range(7):
			var a: Dictionary = anchors[i]
			var b: Dictionary = anchors[i+1]
			if date > a.year and date < b.year:
				var u: float = (date-a.year)/(b.year-a.year)
				var state := {"a":a,"b":b,"weight":u,"radius":a.radius,"water":a.water,"shoreline_interpolation":true}
				if a.year==1250.0:
					var removed := {}
					for k in medieval_corrections:
						if date>=medieval_corrections[k]:
							removed[k] = true
					state["shoreline_removed"] = removed
				return state
		return {}
	var t := clampf(date, anchors.front().year, anchors.back().year)
	for i in range(anchors.size() - 1):
		var a: Dictionary = anchors[i]
		var b: Dictionary = anchors[i + 1]
		if t <= b.year:
			var u: float = clampf((t - a.year) / (b.year - a.year), 0.0, 1.0)
			var smooth := u * u * (3.0 - 2.0 * u)
			return {"a":a,"b":b,"weight":u,
				"radius":exp(lerpf(log(a.radius),log(b.radius),smooth)),
				"water":lerpf(a.water,b.water,u)}
	return {}
