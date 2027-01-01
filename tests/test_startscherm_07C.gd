extends SceneTree
## Launch the real project root so the order of the splash and the atlas
## is tested, including the first frame and the handover of keyboard input.
var failed := 0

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

func _run() -> void:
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
	_check(paper.color == Color.WHITE and title.stretch_mode == TextureRect.STRETCH_KEEP_ASPECT_CENTERED and title.expand_mode == TextureRect.EXPAND_IGNORE_SIZE, "Full title and subtitle on a white background")
	_check(title.is_visible_in_tree() and title.get_global_rect() == root.get_visible_rect(), "Entire window covered before the map loads")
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
			_click(app.play.get_global_rect().get_center())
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
	_check(not is_instance_valid(cover) and app.can_process() and app.canvas.is_visible_in_tree(), "Title removed and map accessible")
	_check(Time.get_ticks_msec() - started >= 1950, "Loading counts towards the two-second minimum")
	_check(not app.moving_time and app.journey == app.Leg.OFF and app.selected_date == app._opening_year(), "Loading input did not start or skip the journey")
	_space()
	await process_frame
	_check(app.moving_time and app.journey == app.Leg.ICE, "First space after the title starts the full journey")
	print("Startscherm 07C: %d failures" % failed)
	quit(0 if failed == 0 else 1)
