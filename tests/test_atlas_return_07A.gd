extends SceneTree
## Send actual viewport input to the shipped scene, including the modal and Esc paths.
var app
var failed := 0

func _initialize() -> void:
	run.call_deferred()

func check(ok: bool, message: String) -> void:
	if not ok: failed += 1
	print("PASS " if ok else "FAIL ", message)

func settle() -> void:
	for i in 3: await process_frame

func click(button: Button) -> void:
	var pos := button.get_global_rect().get_center()
	var motion := InputEventMouseMotion.new()
	motion.position = pos
	motion.global_position = pos
	root.push_input(motion, true)
	check(button.is_visible_in_tree() and root.gui_get_hovered_control() == button, "Reachable " + button.text)
	for down in [true, false]:
		var event := InputEventMouseButton.new()
		event.position = pos
		event.global_position = pos
		event.button_index = MOUSE_BUTTON_LEFT
		event.pressed = down
		root.push_input(event, true)
	await settle()

func escape() -> void:
	for down in [true, false]:
		var event := InputEventKey.new()
		event.keycode = KEY_ESCAPE
		event.pressed = down
		root.push_input(event, true)
	await settle()

func run() -> void:
	root.size = Vector2i(1280, 720)
	app = load(ProjectSettings.get_setting("application/run/main_scene")).instantiate()
	root.add_child(app)
	await settle()
	for t in [-199999, -5769, 1570, 1832, 1942, 2027]:
		if t == 1832:
			app._open_urk(t, false)
		else:
			app.pick_year(t)
		if t == 1570: app.field.move_to("urk", "top", 0., 1.)
		if t == 1942: app.board.set_camera("urk", true, 0.)
		if t == 2027: app._districts("hele_urk", true)
		await settle()
		await click(app.map_archive)
		check(not app.canvas.visible and app.east_button.text == "Terug naar 3D" and app.east_button.get_index() == 0, "Back action first in Atlas " + str(t))
		if t == -199999:
			await click(app.compare_button)
			await escape()
			check(not app.comparison.visible and not app.canvas.visible, "Esc closes comparison first")
		if t == 1942 or t == -5769: await escape()
		else: await click(app.east_button)
		check(app.canvas.visible and is_equal_approx(app.selected_date, t), "Returned at " + str(t))
		if t == 1570: check(app.field.area == "urk" and app.field.depth > .99 and app.field.angle == "top", "Urk close-up")
		if t == 1832: check(app.board.visible and app.board.mode == "urk", "Cadastral close-up")
		if t == 1942: check(app.board.mode == "urk" and app.board.overhead, "Polder camera")
		if t == 2027: check(app.board.mode == "hele_urk", "Whole town")
	await click(app.map_archive)
	app.apply_date(1570.)
	await settle()
	await click(app.east_button)
	check(app.canvas.visible and app.selected_date == 1570. and not app.board.visible, "New Atlas date takes priority")
	for t in [-5769,1570,1832,1942,2027]:
		app.pick_year(t)
		if t == 1570: app.field.move_to("urk","top",0.,1.)
		if t == 1832: app._open_urk(t,true)
		app._orient(1.2)
		await settle()
		await click(app.atlas_button)
		check(home(), "Atlas opens the first map from " + str(t))
	await click(app.journey_button)
	check(app.journey != app.Leg.OFF, "Guided journey remains optional")
	await click(app.atlas_button)
	check(home(), "Atlas stops the guided journey")
	await click(app.refs_button)
	await click(app.atlas_button)
	check(home() and not app.references.visible, "Atlas closes source panel")
	print("Atlas navigation failures: ", failed)
	quit(1 if failed else 0)


func home() -> bool:
	return app.canvas.visible and not app.board.visible and app.selected_date == app._opening_year() \
		and app.bearing == 0. and app.field.area == "region" and app.field.depth == 0. \
		and app.field.angle == "tilt" and not app.moving_time and not app.work_playing \
		and app.journey == app.Leg.OFF and app.interface.slider.value == 0.
