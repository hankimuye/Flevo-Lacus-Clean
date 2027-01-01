extends "res://tests/test_atlas_return_07A.gd"

func running() -> bool:
	return app.work_playing or app.moving_time

func space() -> void:
	for down in [true, false]:
		var event := InputEventKey.new()
		event.keycode = KEY_SPACE
		event.pressed = down
		root.push_input(event, true)
	await settle()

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
		var opening: bool = t == app._opening_year()
		var mode: int = app.Leg.ICE if opening else app.Leg.OFF
		check(running() and app.play.text == "Pauze" and app.journey == mode, "Correct playback " + str(t))
		check(app.replay_row.is_visible_in_tree() == opening, "Journey timer only on the guided route " + str(t))
		await click(app.play)
		check(not running() and app.play.text == "Afspelen", "Pause " + str(t))
		app.pick_year(t)
		await settle()
		await click(app.map_archive)
		check(not app.canvas.visible and app.play.is_visible_in_tree(), "Comparison playback available")
		await click(app.play)
		check(app.canvas.visible and running() and app.play.text == "Pauze" and app.journey == mode, "Comparison to 3D playback")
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
	check("hele reis" in app.play.tooltip_text, "Start explains what Play will do")
	await space()
	check(app.journey == app.Leg.ICE and running() and app.journey_button.text == "Stop reis", "Space starts the whole journey")
	await click(app.play)
	var tick: float = app.travel_seconds
	await settle()
	check(not running() and app.travel_seconds == tick, "Pause retains journey position")
	await space()
	check(running() and app.travel_seconds > tick and app.journey == app.Leg.ICE, "Space continues instead of restarting")
	await click(app.atlas_button)
	await click(app.presentation.expand)
	await click(app.presentation.play)
	check(app.presentation.active and app.journey == app.Leg.ICE and running(), "Expanded Play at the beginning starts the whole journey")
	await escape()
	var short_index: int = app.book.get_item_index(app.KORT_OVERZICHT)
	check(short_index == 1 and "27 min" in app.book.get_item_text(short_index), "Short overview is the first menu option")
	app.book.item_selected.emit(short_index)
	check(app.selected_date == app._opening_year() and app.journey == app.Leg.OFF and running(), "Choose overview while a journey is running")
	# No frame between pause and resume, so the calendar still reads the opening year.
	app.play.pressed.emit()
	check(not running(), "Overview can be paused at the beginning")
	app.play.pressed.emit()
	await settle()
	check(running() and app.journey == app.Leg.OFF and not app.replay_row.visible, "Explicit overview survives pause on frame one")
	await click(app.atlas_button)
	await click(app.play)
	check(running() and app.journey == app.Leg.ICE and app.replay_row.visible, "Atlas resets the default after a short overview")
	print("Playback failures: ",failed)
	quit(1 if failed else 0)
