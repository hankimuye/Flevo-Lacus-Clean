extends "res://tests/test_atlas_return_07A.gd"

func running() -> bool:
	return app.work_playing or app.moving_time

func run() -> void:
	root.size = Vector2i(1280,720)
	app = load(ProjectSettings.get_setting("application/run/main_scene")).instantiate()
	root.add_child(app)
	await settle()
	var start: Vector2 = app.play.get_global_rect().position
	var bar: Rect2 = app.old_bar.get_global_rect()
	for t in [-199999, -5769, 1570, 1942]:
		app.pick_year(t)
		await settle()
		check(app.play.get_global_rect().position.is_equal_approx(start) and app.play.text == "Afspelen", "Stable Play location " + str(t))
		check(bar.encloses(app.play.get_global_rect()) and not app.play.get_global_rect().intersects(app.interface.date_label.get_global_rect()), "Separate date and button " + str(t))
		await click(app.play)
		check(running() and app.play.text == "Pauze" and app.journey == app.Leg.OFF, "Normal playback " + str(t))
		await click(app.play)
		check(not running() and app.play.text == "Afspelen", "Pause " + str(t))
		app.pick_year(t)
		await settle()
		await click(app.map_archive)
		check(not app.canvas.visible and app.play.is_visible_in_tree(), "Comparison playback available")
		await click(app.play)
		check(app.canvas.visible and running() and app.play.text == "Pauze", "Comparison to 3D playback")
		await click(app.play)
		check(not running(), "Pause after return")
	app.pick_year(-5769.)
	await settle()
	await click(app.presentation.expand)
	app.presentation.tick(8.)
	check(app.presentation.tools.visible and app.presentation.play.is_visible_in_tree(), "Expanded Play remains visible when paused")
	await click(app.presentation.play)
	check(running() and app.presentation.play.text == "Pauze", "Play from full map")
	var touch := InputEventScreenTouch.new()
	touch.position = Vector2(650, 380)
	touch.pressed = true
	app.presentation.capture(touch)
	check(app.presentation._idle == 0., "Tap wakes transport")
	await click(app.presentation.play)
	app.presentation.tick(8.)
	check(not running() and app.presentation.tools.visible, "No idle timeout while paused")
	await escape()
	await click(app.atlas_button)
	check(home(), "Back to opening")
	print("Playback failures: ",failed)
	quit(1 if failed else 0)
