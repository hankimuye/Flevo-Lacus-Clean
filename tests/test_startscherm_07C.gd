extends SceneTree
## Launch the real project root so the order of the splash and the atlas
## is tested, including the first frame and the handover of keyboard input.
var failed := 0
var stages: Array[StringName] = []
var previous := 0.0
var geometry_ok := true
var finished_early := false

func _initialize() -> void:
	_run.call_deferred()

func _check(ok: bool, message: String) -> void:
	if not ok: failed += 1
	print("PASS " if ok else "FAIL ", message)

func _space() -> void:
	for down in [true, false]:
		var key := InputEventKey.new()
		key.keycode = KEY_SPACE
		key.pressed = down
		root.push_input(key, true)

func _click(at: Vector2) -> void:
	for down in [true, false]:
		var event := InputEventMouseButton.new()
		event.position = at
		event.global_position = at
		event.button_index = MOUSE_BUTTON_LEFT
		event.pressed = down
		root.push_input(event, true)

func _stripes_cover(paper: ColorRect, title: TextureRect) -> bool:
	var stripes := paper.get_node_or_null("Strepen") as TextureRect
	if not is_instance_valid(stripes) or not stripes.is_visible_in_tree(): return false
	var strip := stripes.texture as AtlasTexture
	# Only the top edge may repeat. The first letters begin at y=312.
	return is_instance_valid(strip) and strip.atlas == title.texture \
		and strip.region == Rect2(0, 0, 1920, 12) and stripes.z_index < title.z_index \
		and stripes.expand_mode == TextureRect.EXPAND_IGNORE_SIZE and stripes.stretch_mode == TextureRect.STRETCH_SCALE \
		and stripes.get_global_rect().is_equal_approx(root.get_visible_rect()) \
		and title.get_global_rect().is_equal_approx(root.get_visible_rect())

# Use the actual fitted artwork, including any margins added around it.
func _in_band(cover, fraction: float) -> bool:
	var title: TextureRect = cover.get_child(0).get_child(0)
	var area := title.get_global_rect()
	var factor := minf(area.size.x / 1920.0, area.size.y / 1080.0)
	var corner := area.get_center() - Vector2(960, 540) * factor
	var bar: ColorRect = title.get_node("Laadbalk")
	var fill: ColorRect = bar.get_node("Voortgang")
	var track := bar.get_global_rect()
	var red := fill.get_global_rect()
	var band := Rect2(corner + Vector2(0, 810) * factor, Vector2(1920, 32) * factor)
	return band.encloses(track) and absf(track.get_center().x - area.get_center().x) <= 1.0 \
		and track.size.x > 1300 * factor and red.position == track.position \
		and red.size.y == track.size.y and is_equal_approx(red.size.x, track.size.x * fraction) \
		and fill.is_visible_in_tree() and fill.color.r > fill.color.g and fill.color != bar.color

func _progress(stage: StringName, fraction: float, cover, app) -> void:
	stages.append(stage)
	geometry_ok = geometry_ok and previous < fraction and fraction <= 1.0 and _in_band(cover, fraction)
	previous = fraction
	if fraction == 1.0:
		finished_early = not (app.unified and app.board.view_ready and app.reis.duration > 0.0 and app.canvas.visible)

func _run() -> void:
	var mobile := OS.has_feature("ios") or "--ios-preview" in OS.get_cmdline_user_args()
	var striped := mobile or OS.has_feature("macos") or "--mac-preview" in OS.get_cmdline_user_args()
	if mobile: root.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	if current_scene == null:
		var result := change_scene_to_file(ProjectSettings.get_setting("application/run/main_scene"))
		if result != OK:
			quit(1)
			return
		await scene_changed
	var app = current_scene
	var cover = app.get_node_or_null("Startscherm")
	_check(cover != null and cover.visible and not app.unified and not app.can_process(), "Title precedes construction of the map")
	if cover == null:
		quit(1)
		return
	var started := Time.get_ticks_msec()
	var paper: ColorRect = cover.get_child(0)
	var title: TextureRect = paper.get_child(0)
	_check(title.texture.resource_path == ProjectSettings.get_setting("application/boot_splash/image") and title.texture.get_size() == Vector2(1920,1080), "Same 1920 × 1080 artwork as the native splash")
	_check(title.stretch_mode == TextureRect.STRETCH_KEEP_ASPECT_CENTERED and title.expand_mode == TextureRect.EXPAND_IGNORE_SIZE, "Full title and subtitle retain their proportions")
	if striped:
		_check(paper.color != Color.WHITE and paper.color == ProjectSettings.get_setting("application/boot_splash/bg_color.ios") and _stripes_cover(paper, title), "Mac and iOS share a striped background from the first frame")
	else:
		_check(paper.color == Color.WHITE and not paper.has_node("Strepen"), "Other platforms keep their white background")
	_check(title.is_visible_in_tree() and title.get_global_rect() == root.get_visible_rect(), "Entire window covered before the map loads")
	_check(cover.progress > 0.0 and cover.progress < 0.1, "The first frame shows the start of the bar")
	previous = cover.progress
	cover.advanced.connect(_progress.bind(cover, app))
	var initial_size := root.size
	var fits := _in_band(cover, previous)
	for dim in [Vector2i(1280,720), Vector2i(1440,900), Vector2i(1920,800), Vector2i(768,1024),
			Vector2i(1024,768), Vector2i(390,844), Vector2i(1206,2622), Vector2i(2622,1206)]:
		root.size = dim
		fits = fits and _in_band(cover, previous)
		if striped: _check(_stripes_cover(paper, title), "Stripes cover all edges behind the title at " + str(dim))
	root.size = initial_size
	_check(fits, "Bar stays between subtitle and stripes in wide, tall and portrait windows")
	_click(root.get_visible_rect().get_center())
	_space()
	var overlap := false
	var early_release := false
	for i in 600:
		await process_frame
		if not is_instance_valid(cover):
			early_release = not app.unified or not app.board.view_ready
			break
		if app.unified and app.board.view_ready and cover.visible:
			overlap = true
			var play: Button = app.ios_viewer.play if mobile else app.play
			_click(play.get_global_rect().get_center())
			_check(not app.moving_time and app.journey == app.Leg.OFF, "A click cannot reach Play behind the title")
			_space()
			break
	_check(overlap and not early_release, "Map is ready behind the title")
	if not overlap:
		quit(1)
		return
	for i in 600:
		await process_frame
		if not is_instance_valid(cover): break
	_check(stages == [&"sources", &"terrain", &"buildings", &"holocene", &"ice", &"region", &"works",
		&"ecology", &"valleys", &"glaciers", &"north", &"climate", &"relief", &"landscape", &"journey", &"ready"],
		"Every startup checkpoint occurs once in build order")
	_check(geometry_ok and previous == 1.0 and not finished_early, "Bar grows with the work and fills only after the atlas is ready")
	_check(not has_group(&"atlas_loading"), "No progress listener remains after launch")
	_check(not is_instance_valid(cover) and app.can_process() and app.canvas.is_visible_in_tree(), "Title removed and map accessible")
	_check(Time.get_ticks_msec() - started >= 1950, "Loading counts towards the two-second minimum")
	_check(not app.moving_time and app.journey == app.Leg.OFF and app.selected_date == app._opening_year(), "Loading input did not start or skip the journey")
	_space()
	await process_frame
	_check(app.moving_time and app.journey == app.Leg.ICE, "First space after the title starts the full journey")
	print("Startscherm 07C: %d failures" % failed)
	quit(0 if failed == 0 else 1)
