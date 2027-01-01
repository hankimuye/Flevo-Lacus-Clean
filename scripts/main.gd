extends Node3D

const Timeline = preload("res://scripts/timeline.gd")
const HistoricalData = preload("res://scripts/historical_data.gd")
const Landscape = preload("res://scripts/landscape.gd")
const OrbitCamera = preload("res://scripts/camera_orbit.gd")
const Interface = preload("res://scripts/interface.gd")
const EngineeringStages = preload("res://scripts/engineering_stages.gd")
const DrainageBasin = preload("res://scripts/drainage_basin.gd")
const DetailSurface = preload("res://scripts/relief_detail_surface.gd")
const Buildings = preload("res://scripts/building_massing.gd")
# POC-01P middle diagnostic framing, now the authored 2000 timeline view.
const CORRECTED_DATE := 2000.0
const CORRECTED_CAMERA_RADIUS := 1800.0
const CORRECTED_VERTICAL_SCALE := 4.0
# Release-year presentation; source mesh identifiers and survey dates stay unchanged.
const MODERN_DATE := 2027.0
@export var historical_preview := false
var historical_data = HistoricalData.new()
var landscape
var orbit_camera
var interface
var engineering
var drainage
var corrected_surface
var corrected_focus_y := 0.0
var corrected_active := false
var modern_surface
var modern_buildings
var modern_focus_y := 0.0
var modern_radius := 1800.0
var modern_active := false
# The source-backed engineering inventory stays at thirteen entries.
# The viewer adds a discrete modern relief stop, not a new engineering record.
var timeline_stages: Array = []
var environment: Environment
var sunlight: DirectionalLight3D
var selected_stage_index := 0
var selected_date := Timeline.START
var pending_date := Timeline.START
var has_pending := false
var dragging := false
var ready_ok := false

# Only a full application launch has a loading screen listening.
func _layer_ready(stage: StringName) -> void:
	get_tree().call_group(&"atlas_loading", &"layer_ready", stage)

func _ready() -> void:
	var manifest := "res://data_historical/manifest.json" if historical_preview else "res://data/manifest.json"
	if not historical_data.load_data(manifest):
		push_error(historical_data.error_message)
		get_tree().quit(1)
		return
	if historical_preview != (historical_data.mode == "historical_snapshots"):
		push_error("Data mode does not match the scene")
		get_tree().quit(1)
		return
	_layer_ready(&"sources")
	_setup_lighting()
	landscape = Landscape.new()
	landscape.name = "Landscape"
	add_child(landscape)
	landscape.configure(historical_data)
	if historical_preview:
		engineering = EngineeringStages.new()
		engineering.name = "EngineeringStages"
		add_child(engineering)
		if not engineering.configure("res://data_historical/engineering_stages.json"):
			push_error(engineering.error_message)
			get_tree().quit(1)
			return
		drainage = DrainageBasin.new()
		drainage.name = "DrainageBasin"
		add_child(drainage)
		if not drainage.configure(historical_data):
			push_error(drainage.error_message)
			get_tree().quit(1)
			return
		# Build once while loading the historical scene; no asset IO on scrubbing.
		corrected_surface = DetailSurface.new()
		corrected_surface.name = "Corrected2000"
		corrected_surface.visible = false
		add_child(corrected_surface)
		if not corrected_surface.configure(historical_data,DetailSurface.Variant.CORRECTED_2000):
			push_error(corrected_surface.error_message)
			get_tree().quit(1)
			return
		corrected_surface.land_mesh.scale.y = CORRECTED_VERTICAL_SCALE
		corrected_focus_y = float(corrected_surface.manifest.samples.centre_corrected_m)*CORRECTED_VERTICAL_SCALE
		modern_surface = DetailSurface.new()
		modern_surface.name = "Modern2027"
		modern_surface.visible = false
		add_child(modern_surface)
		if not modern_surface.configure(historical_data,DetailSurface.Variant.MODERN_VECTOR_2026):
			push_error(modern_surface.error_message)
			get_tree().quit(1)
			return
		# Identical presentation to the qualified vector relief trial.
		var modern_scale := float(modern_surface.manifest.display.vertical_exaggeration)
		modern_surface.land_mesh.scale.y = modern_scale
		modern_surface.water_mesh.scale.y = modern_scale
		modern_focus_y = float(modern_surface.manifest.samples.centre_height_m)*modern_scale
		modern_radius = float(modern_surface.manifest.display.coverage_radius_m)
		# Terrain meshes alone have 4× y scaling. The unscaled modern parent
		# owns the exact 1× building batch, so hiding the stop also hides shadows.
		_layer_ready(&"terrain")
		modern_buildings = Buildings.new()
		modern_buildings.name = "ModernBuildings2027"
		modern_surface.add_child(modern_buildings)
		if not modern_buildings.configure(1,modern_surface.manifest,Buildings.ROOF_COVERAGE_ROOT):
			push_error(modern_buildings.error_message)
			get_tree().quit(1)
			return
		_layer_ready(&"buildings")
		timeline_stages=engineering.stages.duplicate(true)
		timeline_stages.append({"date":MODERN_DATE,"label":"2027 CE — modern Urk","kind":"modern_relief"})
	orbit_camera = OrbitCamera.new()
	orbit_camera.name = "OrbitCamera"
	add_child(orbit_camera)
	interface = Interface.new()
	interface.historical_preview = historical_preview
	if historical_preview:
		for stage in timeline_stages:
			interface.historical_stop_labels.append(str(stage.label).split(" — ",true,1)[0])
	interface.name = "Interface"
	add_child(interface)
	interface.time_requested.connect(_request_slider)
	interface.keyboard_requested.connect(_keyboard_date)
	apply_date(-249.0 if historical_preview else Timeline.START)
	ready_ok = true

func _setup_lighting() -> void:
	var world := WorldEnvironment.new()
	var env := Environment.new()
	environment = env
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("#aec7d2")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("#d5e4e6")
	env.ambient_light_energy = 0.55
	world.environment = env
	add_child(world)
	var sun := DirectionalLight3D.new()
	sunlight = sun
	sun.rotation_degrees = Vector3(-50,-32,0)
	sun.light_energy = 1.1
	sun.shadow_enabled = false
	add_child(sun)

func apply_date(date: float) -> void:
	var t := MODERN_DATE if historical_preview and date >= MODERN_DATE else Timeline.canonical(date)
	var base_year := t
	var drainage_active := false
	if historical_preview:
		if t >= -249.0 and t <= 1850.0:
			# Only year precision for this illustrative long interval.
			t = floorf(t)
			selected_stage_index = _shore_stage(t)
			base_year = t
		else:
			if t >= drainage.start and t <= drainage.finish:
				selected_stage_index = EngineeringStages.PUMP_END if t == drainage.finish else EngineeringStages.PUMP_START
			else:
				selected_stage_index = _nearest_timeline_index(date)
				t = float(timeline_stages[selected_stage_index].date)
			var stage: Dictionary = timeline_stages[selected_stage_index]
			if stage.kind != "modern_relief":
				base_year = float(stage.base_year)
				drainage_active = stage.kind == "drainage"
	# Static relief stops do not query, rebuild or relabel schematic history.
	corrected_active = historical_preview and t == CORRECTED_DATE
	modern_active = historical_preview and t == MODERN_DATE
	var static_relief := corrected_active or modern_active
	if not static_relief:
		var state: Dictionary = historical_data.state_at(base_year)
		if drainage_active:
			state["drainage"] = drainage.state_at(t)
		landscape.apply_state(state)
		orbit_camera.set_radius(state.radius)
	landscape.visible = not static_relief
	if historical_preview:
		corrected_surface.visible = corrected_active
		modern_surface.visible = modern_active
		interface.modern_building_credit.visible = modern_active
		if modern_active:
			engineering.clear_stage()
		else:
			engineering.set_stage(selected_stage_index)
		drainage.set_active(drainage_active,t)
		_set_relief_lighting(static_relief)
	if corrected_active:
		orbit_camera.set_view(CORRECTED_CAMERA_RADIUS,corrected_focus_y)
	elif modern_active:
		orbit_camera.set_view(modern_radius,modern_focus_y)
	selected_date = t
	_show_selected_date()

func _set_relief_lighting(enabled: bool) -> void:
	# Both detailed relief trials use the same authored lighting.
	environment.ambient_light_color = Color("#e1e9e3") if enabled else Color("#d5e4e6")
	environment.ambient_light_energy = 0.45 if enabled else 0.55
	sunlight.rotation_degrees = Vector3(-30,-32,0) if enabled else Vector3(-50,-32,0)
	sunlight.light_energy = 1.15 if enabled else 1.1
	sunlight.shadow_enabled = enabled

func _show_selected_date() -> void:
	if historical_preview:
		var stage: Dictionary = timeline_stages[selected_stage_index]
		if modern_active:
			interface.show_state(stage.label,float(selected_stage_index))
			interface.notice.text = "MODERN TOP10NL VECTOR SHORELINE • NOV 2026 MAP INVENTORY\nAHN6 GROUND 2025–2026 • URK AREA FEB 2025 • 4× VERTICAL DISPLAY\nOCHRE: ESTIMATED GAPS • MODELED BANKS AND ILLUSTRATIVE WATER LEVELS\n%d DETAILED + %d FLAT BUILDINGS • 1× BUILDING HEIGHT • %d OMITTED\nBAG DEC 2026 • 3DBAG 2015–2022 / AHN6 2025 HEIGHT PROXIES\nILLUSTRATIVE BUILDING COLOURS" % [int(modern_buildings.manifest.counts.detailed_placed),int(modern_buildings.manifest.counts.flat_retained),int(modern_buildings.manifest.counts.held_contact)+int(modern_buildings.manifest.counts.height_unresolved)]
			return
		if corrected_active:
			interface.show_state(stage.label,float(selected_stage_index))
			interface.notice.text = "APPROXIMATE 2000 GROUND RELIEF • RCE SHORELINE\nAHN1 1997–1998 AREA + SELECTIVE 2009 REFERENCE • 4× VERTICAL DISPLAY\nOCHRE: ESTIMATED GAPS • WATER LEVEL ILLUSTRATIVE"
			return
		if drainage.active:
			var label: String = stage.label
			if selected_date > drainage.start and selected_date < drainage.finish:
				label = Timeline.display_date(selected_date)+" — illustrative drainage"
			interface.show_state(label,float(EngineeringStages.PUMP_START)+drainage.progress(selected_date))
			interface.notice.text = "1850 SHORELINE PROXY • DIKE ALIGNMENTS SCHEMATIC\nILLUSTRATIVE BED, WATER LEVEL AND DRY-FALL • NOT OBSERVED CONTOURS"
			return
		if selected_date > -249.0 and selected_date < 1850.0 and selected_date != float(stage.date):
			var next_date: float = timeline_stages[selected_stage_index+1].date
			var u: float = (selected_date-float(stage.date))/(next_date-float(stage.date))
			interface.show_state(Timeline.display_date(selected_date)+" — illustrative shoreline",float(selected_stage_index)+u)
			interface.notice.text = "RCE %d / %d • INTERPOLATED SHORELINE, NOT A DATED MAP\nSCHEMATIC RELIEF AND LEVEL • TIDAL ZONE SHOWN AS WATER" % [int(stage.date),int(next_date)]
			if selected_date < 100.0:
				interface.notice.text = "RCE 250 BCE / 100 CE • INTERPOLATED SHORELINE, NOT A DATED MAP\n160 M SOURCE GRID • SCHEMATIC RELIEF AND WATER LEVEL\nNO RECONSTRUCTED SALINITY OR EXACT ISLAND SEPARATION"
			elif selected_date < 800.0:
				interface.notice.text = "RCE 100 / 800 • INTERPOLATED SHORELINE, NOT A DATED MAP\n160 M / 70 M SOURCE GRIDS • SCHEMATIC RELIEF AND WATER LEVEL\nNO RECONSTRUCTED SALINITY OR EXACT ISLAND SEPARATION"
			elif selected_date < 1250.0:
				interface.notice.text = "RCE + VAN POPTA • INTERPOLATED SHORELINE, NOT A DATED MAP\nPRECISE ISLAND FORMATION UNRESOLVED • URCH DESCRIBED AS ISLAND CA. 966–972\nNATIONAL FALLBACK OUTSIDE REGIONAL COVERAGE • SCHEMATIC RELIEF"
			elif selected_date < 1500.0:
				interface.notice.text += "\nTINY DETACHED FRAGMENTS SUPPRESSED FOR DISPLAY"
			return
		interface.show_state(stage.label,float(selected_stage_index))
		if stage.kind == "milestone":
			interface.notice.text = "1850 SHORELINE PROXY • DIKE ALIGNMENTS SCHEMATIC\nCOMPLETED DIKES ONLY • SCHEMATIC RELIEF AND LEVEL • NO DRY-FALL"
		else:
			interface.notice.text = "RCE RECONSTRUCTED MAP • SCHEMATIC RELIEF AND WATER LEVEL"
		if selected_date == -249.0:
			interface.notice.text += "\n160 M SOURCE GRID • PEAT-DOMINATED SOURCE MAP, LAND/WATER DISPLAY ONLY"
		elif selected_date == 100.0:
			interface.notice.text += "\n160 M SOURCE GRID • LAKE FLEVO REGION, LAND/WATER DISPLAY ONLY"
		elif selected_date in [900.0,1100.0]:
			interface.notice.text = "VAN POPTA + RCE • APPROXIMATELY REGISTERED REGIONAL RECONSTRUCTION\nNATIONAL FALLBACK OUTSIDE REGIONAL COVERAGE • SCHEMATIC RELIEF"
		elif selected_date == 800.0:
			interface.notice.text += "\nPEAT-DOMINATED SOURCE MAP • LAND/WATER DISPLAY ONLY"
		elif selected_date in [1250.0,1500.0]:
			interface.notice.text += "\nTIDAL ZONE SHOWN AS WATER"
	else:
		interface.show_state(Timeline.display_date(selected_date),Timeline.slider_from_date(selected_date))

func _nearest_timeline_index(date: float) -> int:
	var nearest := 0
	var distance := INF
	for i in range(timeline_stages.size()):
		var delta := absf(float(timeline_stages[i].date)-date)
		# Existing policy: a tie resolves to the earlier stop.
		if delta < distance:
			nearest = i
			distance = delta
	return nearest

func _shore_stage(date: float) -> int:
	# Bracketing the eight pre-1850 map anchors.
	for i in range(EngineeringStages.SHORE_END,EngineeringStages.SHORE_START-1,-1):
		if date >= float(timeline_stages[i].date):
			return i
	return EngineeringStages.SHORE_START

func _request_slider(p: float) -> void:
	if historical_preview:
		if p >= EngineeringStages.SHORE_START and p <= EngineeringStages.SHORE_END:
			var lower := mini(floori(p),EngineeringStages.SHORE_END-1)
			pending_date = float(roundi(lerpf(float(timeline_stages[lower].date),float(timeline_stages[lower+1].date),p-float(lower))))
		elif p >= EngineeringStages.PUMP_START and p <= EngineeringStages.PUMP_END:
			pending_date = Timeline.canonical(lerpf(drainage.start,drainage.finish,p-float(EngineeringStages.PUMP_START)))
		else:
			var index := clampi(roundi(p),0,timeline_stages.size()-1)
			pending_date = float(timeline_stages[index].date)
	else:
		pending_date = Timeline.date_from_slider(p)
	has_pending = true

func _keyboard_date(key: int, control: bool) -> void:
	var base := pending_date if has_pending else selected_date
	if historical_preview:
		var index: int = _nearest_timeline_index(base)
		if key == KEY_HOME:
			index = 0
		elif key == KEY_END:
			index = timeline_stages.size()-1
		else:
			var backward := key in [KEY_LEFT,KEY_DOWN,KEY_PAGEDOWN]
			var shore_index := _shore_stage(base)
			if base > -249.0 and base < 1850.0 and base != float(timeline_stages[shore_index].date):
				index = shore_index if backward else shore_index+1
			elif base > drainage.start and base < drainage.finish:
				index = EngineeringStages.PUMP_START if backward else EngineeringStages.PUMP_END
			else:
				index = clampi(index+(-1 if backward else 1),0,timeline_stages.size()-1)
		pending_date = float(timeline_stages[index].date)
		has_pending = true
		return
	if key == KEY_HOME:
		pending_date = Timeline.START
	elif key == KEY_END:
		pending_date = Timeline.END
	else:
		var direction := -1 if key in [KEY_LEFT,KEY_DOWN,KEY_PAGEDOWN] else 1
		if control:
			pending_date = _adjacent_anchor(base,direction)
		else:
			pending_date = Timeline.step_date(base,direction,10 if key in [KEY_PAGEUP,KEY_PAGEDOWN] else 1)
	has_pending = true

func _adjacent_anchor(date: float, direction: int) -> float:
	var anchors: Array = historical_data.anchors
	if direction > 0:
		for a in anchors:
			if a.year > date:
				return a.year
		return Timeline.END
	for i in range(anchors.size()-1,-1,-1):
		if anchors[i].year < date:
			return anchors[i].year
	return Timeline.START

func _process(_delta: float) -> void:
	if has_pending and ready_ok:
		has_pending = false
		if selected_date != pending_date:
			apply_date(pending_date)
		else:
			# A drag can land within the same modern day.
			_show_selected_date()

func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and not event.pressed:
		dragging = false

func _unhandled_input(event: InputEvent) -> void:
	if not ready_ok:
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		dragging = true
		get_viewport().set_input_as_handled()
	elif event is InputEventMouseMotion and dragging:
		if (event.button_mask & MOUSE_BUTTON_MASK_LEFT) == 0:
			dragging = false
			return
		orbit_camera.rotate_pixels(event.relative.x)
		get_viewport().set_input_as_handled()

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_WINDOW_FOCUS_OUT:
		dragging = false
