extends "res://tests/test_atlas_return_07A.gd"
## Exercise the same commands without depending on a web export or a GPU.
class Dock:
	var action := ""
	var active := true
	var stamp := ""
	var playing := false
	var maps := false
	var blocked := false

	func update(date: String, running: bool, comparing: bool, modal: bool) -> void:
		stamp = date
		playing = running
		maps = comparing
		blocked = modal

var dock := Dock.new()
var bridge

func send(action: String) -> void:
	dock.action = action
	await settle()
	check(dock.action == "", "Consumed " + action + " once")
	check(dock.stamp == app.interface.date_label.text, "Current Dutch date")
	check(dock.playing == (app.moving_time or app.work_playing), "Same clock")

func run() -> void:
	root.size = Vector2i(780, 712)
	app = load(ProjectSettings.get_setting("application/run/main_scene")).instantiate()
	root.add_child(app)
	current_scene = app
	await settle()
	bridge = root.get_node("BrowserControls")
	bridge._controls = dock
	bridge.set_process(true)
	await send("play")
	check(app.journey == app.Leg.ICE, "First Play starts the full journey")
	var first: String = dock.stamp
	var synced := true
	# The opening date is rounded to 50-year intervals. Fast displays can
	# show the same number for more than twelve consecutive frames.
	var until: float = app.travel_seconds + .35
	for frame in 240:
		await process_frame
		if dock.stamp != app.interface.date_label.text:
			synced = false
		if frame >= 11 and app.travel_seconds >= until: break
	check(dock.stamp != first and synced, "Phone and atlas agree on each advancing frame")
	await send("play")
	app.pick_year(1570)
	await send("play")
	check(dock.playing and app.journey == app.Leg.OFF, "Playback without starting a tour")
	await send("play")
	check(not dock.playing, "Paused")
	app.pick_year(1570)
	app._show_original()
	await send("return")
	check(app.canvas.visible and not dock.maps and app.selected_date == 1570., "Restore selected year")
	app._show_original()
	await send("play")
	check(app.canvas.visible and dock.playing, "Play on a comparison map")
	await send("atlas")
	check(home(), "Atlas after entering from maps")
	app.pick_year(-5769.)
	app.presentation.toggle()
	await send("atlas")
	check(home() and not app.presentation.active, "Home from full map")
	app.help_dialog.popup_centered()
	await send("play")
	check(dock.blocked and not dock.playing, "Respect modal help")
	app.help_dialog.hide()
	await send("play")
	check(not dock.blocked and dock.playing, "Resume after help")
	await send("atlas")
	check(home(), "Same camera and date after reset")
	print("Phone dock failures: ", failed)
	quit(1 if failed else 0)
