extends "res://tests/test_atlas_return_07A.gd"
## Run on macOS, or on another host with -- --mac-preview.
const WINDOWS := [Vector2i(1280,720), Vector2i(1440,900), Vector2i(1024,768),
		Vector2i(1728,1117), Vector2i(2560,1080)]
var mac

func _square_pixels(item: Control) -> bool:
	var factor := item.get_global_transform().get_scale()
	return is_equal_approx(factor.x, factor.y)

func _test_bounds(expanded: bool) -> void:
	var p = app.presentation
	var full := Rect2(Vector2.ZERO, app.interface.root.size)
	var field: Rect2 = app.field.get_global_rect()
	var bar: Rect2 = app.old_bar.get_global_rect()
	var desc := str(root.size) + (" enlarged" if expanded else " with text")
	check(field.is_equal_approx(app.board.get_global_rect()) and field.is_equal_approx(
		app._illustratie.get_global_rect()) and field.is_equal_approx(app.field.curtain.get_global_rect()),
		"Both maps and artwork cover the same area " + desc)
	check(_square_pixels(app._illustratie) and _square_pixels(app.field.point) and _square_pixels(
		app.board.names) and _square_pixels(app.tags), "Proportional labels and insets " + desc)
	if expanded:
		check(full.is_equal_approx(field) and full.is_equal_approx(p.hud.get_global_rect())
				and full.encloses(p.tools.get_global_rect()) and full.encloses(p.card.get_global_rect()),
				"Presentation without unused borders " + desc)
	else:
		var rail: Rect2 = app.rail.get_global_rect()
		check(field.position.y == 0. and is_equal_approx(field.end.x, full.end.x)
				and is_equal_approx(field.end.y, bar.position.y) and bar.end.is_equal_approx(full.end)
				and bar.size.y <= 112. and rail.end.x <= field.position.x and field.position.x <= 270.,
				"Map fills space between story and controls " + desc)
		check(full.encloses(rail) and rail.encloses(app.refs_button.get_global_rect())
				and bar.encloses(app.interface.slider.get_global_rect()) and bar.encloses(app.play.get_global_rect())
				and bar.encloses(p.expand.get_global_rect()), "Timeline and story controls fit " + desc)
		var fits := true
		for item in [app.tilts,app.dial,app.seek.get_parent(),app.angles[false].get_parent(),
				app.harbour_button,app.roads_button,app.ruler,app.gauge.get_parent()]:
			fits = fits and _square_pixels(item) and field.grow(.1).encloses(item.get_global_rect())
		check(fits and not app.dial.get_global_rect().intersects(app.seek.get_parent().get_global_rect()),
				"Desktop buttons retain their shape and stay on the map " + desc)
		check(is_equal_approx(app._ruler_pixels_per_metre(), field.size.y / mac.surface.lenses[0].size),
				"Distance scale follows the render camera " + desc)
	for view: SubViewport in [app.field.wide, app.field.detail.viewport, app.field.chart]:
		check(absf(Vector2(view.size).aspect() - field.size.aspect()) < .005
				and absi(view.size.x * view.size.y - 1280 * 720) < 2200,
				"Camera aspect and pixel budget " + desc)
	print("Window ", full.size, " map ", field, " relative area ", snappedf(field.get_area() / (976.*549.),.001))

func run() -> void:
	root.size = WINDOWS[0]
	app = load(ProjectSettings.get_setting("application/run/main_scene")).instantiate()
	root.add_child(app)
	app.set_process(false)
	await settle()
	mac = app.mac_viewer
	if not is_instance_valid(mac) or is_instance_valid(app.ios_viewer):
		push_error("Expected the desktop viewer. Run on Mac or pass -- --mac-preview")
		quit(1)
		return
	app._book_date(app.book.get_item_index(app.CHARTER))
	await settle()
	for expanded in [false, true]:
		if expanded: await click(app.presentation.expand)
		for dims in WINDOWS:
			root.size = dims
			await settle()
			_test_bounds(expanded)
			var art: Rect2 = app._illustratie.get_global_transform() * app._voorbeeld_kader()
			check(app._kaartje == "otto" and app.field.get_global_rect().encloses(art)
					and (not expanded or not art.intersects(app.presentation.card.get_global_rect())),
					"Otto remains clear of the date card")
	await escape()
	await click(app.refs_button)
	check(app.references.visible and app.references.get_global_rect().is_equal_approx(app.field.get_global_rect())
			and app.references.get_global_rect().encloses(app.refs_text.get_global_rect()), "Sources use the map pane")
	await click(app.refs_button)
	root.size = WINDOWS[1]
	app._book_date(app.book.get_item_index(280241))
	await settle()
	var province = app.gewesten
	var occupied: Rect2 = province.get_global_transform() * province.bounds
	check(province.visible and province.labels.has("Westergo") and app.field.get_global_rect().encloses(occupied)
			and is_equal_approx(occupied.size.aspect(), 798./412.), "Medieval map retains its proportions")
	app._book_date(app.book.get_item_index(app.KEULEN_REIS))
	app._pause()
	await settle()
	var stamp: float = app.travel_seconds
	for dims in WINDOWS:
		root.size = dims
		await settle()
		check(app.keulen.visible and _square_pixels(app.keulen) and app.field.get_global_rect().encloses(
			app.keulen.get_global_rect()) and app.travel_seconds == stamp, "Resize retains the route and clock " + str(dims))
	app._atlas_home()
	app.pick_year(1942.)
	await settle()
	await click(app.angles[true])
	check(app.board.visible and app.board.overhead, "Polder controls receive pointer input")
	await click(app.presentation.expand)
	await escape()
	check(not app.presentation.active and app.board.visible and app.board.overhead,
			"Escape retains camera and year")
	print("Mac viewer failures: ", failed)
	quit(0 if failed == 0 else 1)
