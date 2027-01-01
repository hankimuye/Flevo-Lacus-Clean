extends "res://tests/test_atlas_return_07A.gd"

var shell

func exercise_layout(points: Vector2i, insets: Vector4, density: int) -> void:
	var pixel_size := points * density
	root.size = pixel_size
	await settle()
	var safe := Rect2(Vector2(insets.x, insets.y), Vector2(points) - Vector2(insets.x + insets.z, insets.y + insets.w))
	shell.layout(Vector2(pixel_size),Rect2(safe.position*density,safe.size*density),float(density))
	await settle()
	var limits := Rect2(shell.content.position,shell.content.scale*shell.content.size).grow(0.1)
	for ctl in [shell.play,shell.menu,shell.clock,shell.home,shell.angle,shell.chapters]:
		var rect: Rect2 = ctl.get_global_rect()
		check(limits.encloses(rect) and ctl.size.y >= 44., "Reachable " + str(points) + " " + str(ctl.name))
	var screen := root.get_visible_rect()
	var art: Rect2 = (shell.map.get_global_transform() * shell.safe_map).grow(.1)
	check(limits.grow(.2).encloses(art) and screen.grow(.1).encloses(shell.map_rect)
			and not shell.map_rect.intersects(shell.info.get_global_rect())
			and not shell.map_rect.intersects(shell.controls.get_global_rect()), "Safe map " + str(points))
	if mini(points.x, points.y) < 600:
		check(shell.map_rect.position.is_zero_approx() and shell.controls.size.y == 44.
				and shell.description.get_theme_font_size("font_size") == (14 if points.x < 360 else 15)
				and shell.play.get_theme_font_size("font_size") == 15, "Compact phone " + str(points))
		if points.x < points.y:
			check(shell.map.size.x == points.x and shell.home.position.y == shell.chapters.position.y
					and shell.navigation == shell.home.get_parent(), "Full width and one navigation row")
			if points.x == 402:
				check(shell.map.size.y >= 500., "More height for Urk in portrait")
	check(app.field.get_global_rect().is_equal_approx(shell.map_rect), "Aligned map " + str(points))
	if points.x > points.y:
		check(is_equal_approx(shell.map.size.y,shell.info.size.y) and is_equal_approx(shell.map.position.y,shell.info.position.y), "Full height " + str(points))
	else:
		check(shell.map.size.y > shell.map.size.x * .68, "Use portrait space " + str(points))
	if points == Vector2i(1024,768):
		check(shell.map.size.x >= 720. and shell.map.size.y >= 640., "Full iPad map with story")
	for view: SubViewport in [app.field.wide,app.field.detail.viewport,app.field.chart]:
		check(absf(Vector2(view.size).aspect() - shell.map.size.aspect()) < .004, "Render aspect " + str(points))
		check(view.get_visible_rect().size == Vector2(1280,720) and absi(view.size.x * view.size.y - 1280 * 720) < 2100, "Reference and pixel budget " + str(points))
	app._book_date(app.book.get_item_index(280241))
	await settle()
	var chart = app.gewesten
	var occupied: Rect2 = chart.get_global_transform() * chart.bounds
	# The viewport rounds the reference canvas to whole pixels on each axis. Compare in display points.
	var size_points: Vector2 = occupied.size / shell.content.scale
	var ratio := 486./412. if shell.safe_map.size.x < 700. or shell.safe_map.size.y < 372. else 798./412.
	check(chart.is_visible_in_tree() and chart.labels.has("Westergo") and art.encloses(occupied) and absf(size_points.aspect()-ratio)<.00001, "Medieval map fits without stretching " + str(points))
	shell._home()
	await settle()
	check(not app.gewesten.visible, "Leave the regional chart " + str(points))
	app._book_date(app.book.get_item_index(app.KEULEN_REIS))
	app._pause()
	await settle()
	var route = app.keulen
	var footprint: Rect2 = route.get_global_rect()
	var actual: Vector2 = footprint.size / shell.content.scale
	check(route.is_visible_in_tree() and route.plaats=="Keulen" and "RECONSTRUCTIE" in route.kop and route.labels.has(0) and art.encloses(footprint) and absf(actual.aspect()-route.size.aspect())<.0001, "Cologne and reconstruction fit " + str(points))
	app._seek_trip(app.reis.keulen_terug-app.reis.keulen_start+25.)
	await settle()
	check(route.terug and route.labels.has(6) and route.prent.is_visible_in_tree() and route.plaats=="Deventer", "Return and transfer fit " + str(points))
	shell._home()
	await settle()
	check(not route.visible and home(), "Leave the visit " + str(points))
	app._book_date(app.book.get_item_index(app.DIENEN))
	app._pause()
	await settle()
	var trip = app.dienen
	var bounds: Rect2 = trip.get_global_rect()
	var labels_fit: bool = trip.labels.size()==3
	for box in trip.labels.values():
		labels_fit = labels_fit and Rect2(Vector2.ZERO,trip.size).encloses(box)
		if trip.compact:
			labels_fit = labels_fit and box.position.y >= 39. and not box.intersects(trip.prent.get_rect())
	check(trip.is_visible_in_tree() and art.encloses(bounds) and labels_fit, "Amsterdam map and stops fit " + str(points))
	app._seek_trip(24.)
	await settle()
	check(trip.fase==3 and trip.prent.is_visible_in_tree(), "Amsterdam arrival " + str(points))
	shell._home()
	await settle()
	check(not trip.visible and home(), "Leave Amsterdam " + str(points))
	app._book_date(app.book.get_item_index(app.U_MOLEN))
	app._seek_trip(7.)
	await settle()
	var dredge: Rect2 = app.bagger.get_global_rect()
	var section: Vector2 = dredge.size / shell.content.scale
	check(app.bagger.is_visible_in_tree() and art.encloses(dredge) and absf(section.aspect()-app.bagger.size.aspect())<.0001, "Dredger cutaway fits " + str(points))
	if points.x>points.y:
		shell._toggle_wide()
		await settle()
		check(app.bagger._date_above and app.bagger._lines.size()<=3 and not app.bagger.get_global_rect().intersects(shell.mini_date.get_global_rect()), "Large cutaway with caption " + str(points))
	shell._home()
	await settle()
	check(not app.bagger.visible, "Leave the dredger " + str(points))
	var panel = app.vissersleed
	for episode in [app.RAMPJAAR,app.MONUMENT]:
		app._book_date(app.book.get_item_index(episode))
		app._pause()
		await settle()
		var fits := true
		for seconds in [1.,29.]:
			app._seek_trip(seconds)
			await settle()
			var illustration = panel.ramp if episode == app.RAMPJAAR else panel.gedenkteken
			var rect: Rect2 = panel.get_global_rect()
			var image_size: Vector2 = rect.size / shell.content.scale
			fits = fits and illustration.is_visible_in_tree() and art.encloses(rect)
			fits = fits and absf(image_size.aspect() - panel.size.aspect()) < .0001
			fits = fits and illustration.get_global_rect().grow(.1).encloses(panel.prent.get_global_rect())
		check(fits, "Maritime history fits " + str(points) + " " + str(episode))
		if points.x>points.y:
			shell._toggle_wide()
			await settle()
			check(panel._date_above and panel._lines.size()<=3 and not panel.get_global_rect().intersects(shell.mini_date.get_global_rect()), "Large panorama with caption " + str(points))
		shell._home()
		await settle()
		check(not panel.visible and home(), "Leave panorama " + str(points))
	print("Layout ",points," map ",shell.map.size, " controls ", shell.controls.size, " info ",shell.info.size)
	await click(shell.menu)
	check(shell.drawer.visible and limits.encloses(shell.panel_close.get_global_rect()), "Drawer fits " + str(points))
	var test_speed: Button
	for row in shell.rows.get_children():
		if row is HBoxContainer:
			for child in row.get_children():
				if child is Button and child.text == "4×": test_speed = child
	var clip: Rect2 = shell.scroll.get_global_rect()
	check(is_instance_valid(test_speed) and test_speed.size.x >= 44. and test_speed.get_global_rect().end.x <= clip.end.x + .01, "4× fits in the speed selector " + str(points))
	var sources = shell.rows.get_child(-1)
	check(sources is Button and sources.text == "Bronnen en privacy", "Find sources in menu " + str(points))
	if sources is Button and sources.text == "Bronnen en privacy":
		shell.scroll.ensure_control_visible(sources)
		await settle()
		await click(sources)
		var refs = shell.rows.get_child(0)
		check(refs is RichTextLabel and refs.text == app.refs_text.text and "Privacyverklaring" in refs.text and "Hulp en contact" in refs.text and refs.meta_clicked.is_connected(app._open_credit_link), "Privacy and help links in drawer " + str(points))
	await click(shell.panel_close)
	if points.x == 568: await exercise_touch_scroll()
	if points.x in [844,874] or points == Vector2i(1024,768):
		var old_width: float = shell.map.size.x
		await click(shell.menu)
		await click(shell.rows.get_child(3))
		if points.x in [844,874]:
			check(shell.map_rect.is_equal_approx(screen) and shell.transport_bg.visible
					and limits.encloses(shell.mini_date.get_global_rect())
					and limits.encloses(shell.credit.get_global_rect())
					and not shell._touch_map.intersects(shell.controls.get_rect()),
					"Large map fills screen while controls and captions stay safe")
			print("Phone landscape ", shell.map.size, " safe ", shell.safe_map)
			await click(shell.play)
			check(app.moving_time, "Play over full screen map")
			await click(shell.play)
			check(not app.moving_time, "Pause over full screen map")
			shell._home()
			await settle()
			shell._toggle_wide()
			await settle()
		check(shell.map.size.x > old_width and shell.mini_date.is_visible_in_tree() and not shell.info.visible, "Larger map keeps year visible")
		await click(shell.menu)
		await click(shell.rows.get_child(3))
		print("Map width restored ",shell.map.size.x, " original ",old_width," story ",shell.info.visible)
		check(shell.info.visible and is_equal_approx(shell.map.size.x, old_width), "Restore story panel")

func finger(id: int, position: Vector2, drag := false, down := true) -> void:
	var event
	if drag: event = InputEventScreenDrag.new()
	else:
		event = InputEventScreenTouch.new()
		event.pressed = down
	event.index = id
	event.position = position
	root.push_input(event,true)

func check_projection(anchor: Vector3, marker: Vector2, label: String) -> void:
	var lens: Camera3D = shell.surface.lenses[0]
	var relative: Vector3 = lens.to_local(anchor)
	var screen: Vector2 = shell.map_rect.get_center() + Vector2(relative.x,-relative.y) * shell.map_rect.size.y / lens.size
	check(lens.get_viewport().get_camera_3d() == lens and marker.distance_to(screen) < .1, label + " aligned with 3D terrain")

func run() -> void:
	root.size = Vector2i(1170,2532)
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	app = load(ProjectSettings.get_setting("application/run/main_scene")).instantiate()
	root.add_child(app)
	current_scene = app
	await settle()
	shell = app.ios_viewer
	if not is_instance_valid(shell):
		push_error("Run this test with -- --ios-preview")
		quit(1)
		return
	check(home() and app.presentation.active, "Start still in the Ice Age")
	for args in [[Vector2i(320,568),Vector4(0,20,0,0),2], [Vector2i(568,320),Vector4.ZERO,2],
				[Vector2i(390,844),Vector4(0,47,0,34),3], [Vector2i(844,390),Vector4(47,0,47,21),3],
				[Vector2i(402,874),Vector4(0,62,0,34),3], [Vector2i(874,402),Vector4(62,0,62,21),3],
				[Vector2i(768,1024),Vector4(0,24,0,20),2], [Vector2i(1024,768),Vector4(0,24,0,20),2],
				[Vector2i(1024,1366),Vector4(0,24,0,20),2], [Vector2i(1366,1024),Vector4(0,24,0,20),2]]:
		await exercise_layout(args[0],args[1],args[2])
	await click(shell.play)
	check(app.journey==app.Leg.ICE and app.moving_time and shell.play.text=="Pauze","First Play starts the full journey")
	await click(shell.play)
	check(not app.moving_time,"Pause at current year")
	app.pick_year(-5769)
	await settle()
	var regional = app.field.regional
	check(regional.marker_weight > 0., "Urk marker in the prehistoric landscape")
	check_projection(Vector3.ZERO, app.field.point.get_global_transform() * (regional.marker_at * app.field.size / Vector2(1280,720)), "Urk marker")
	app.pick_year(1570)
	await settle()
	var center: Vector2 = shell.map_rect.get_center()
	finger(0,center)
	finger(0,center+Vector2(95,0),true)
	finger(0,center,false,false)
	check(absf(app.bearing)>.01 and app.selected_date==1570,"Orbit without scrubbing")
	var depth: float=app.field.depth
	finger(0,center-Vector2(60,0))
	finger(1,center+Vector2(60,0))
	finger(1,center+Vector2(105,0),true)
	finger(1,center,false,false)
	finger(0,center,false,false)
	check(app.field.depth>depth, "Pinch in the regional view")
	await click(shell.angle)
	check(app.field.angle=="top","Top-down control")
	await click(shell.menu)
	await click(shell.rows.get_child(1))
	check(not app.canvas.visible and shell.back.is_visible_in_tree(),"Map archive return")
	await click(shell.back)
	check(app.canvas.visible and app.selected_date==1570,"Back at the same year")
	await click(shell.chapters)
	check(shell.rows.get_child_count()>=app.book.item_count-2,"Retain period and chapter choices")
	await click(shell.rows.get_child(1))
	check(app.board.visible and app.selected_date==app.MODERN_DATE,"Modern Urk")
	var anchor := Vector3(2080,0,-86)
	check_projection(anchor, app.board.names.get_global_transform() * app.board.project(anchor), "Modern map")
	check(is_equal_approx(shell.surface.lenses[0].size * shell.map.size.aspect(), app.board.camera.size * 16. / 9.), "Keep the width of Urk in view")
	check(app.board.mobile_credits and shell.credit.is_visible_in_tree() and shell.credit.text.contains("openstreetmap.org/copyright"), "Attribution at display resolution")
	shell._building_detail()
	await settle()
	check(app.board.buurten.detail and shell.credit.text.contains("3DBAG"), "Switch building layer and credit")
	shell._building_detail()
	await settle()
	check(not app.board.buurten.detail and not shell.credit.text.contains("3DBAG"), "Restore the OSM map")
	var span:float=app.board.current.y
	finger(0,center-Vector2(60,0))
	finger(1,center+Vector2(60,0))
	finger(1,center+Vector2(105,0),true)
	finger(1,center,false,false)
	finger(0,center,false,false)
	check(app.board.current.y<span,"Pinch in the local view")
	await click(shell.home)
	check(home(),"Atlas resets the clock")
	await click(shell.menu)
	await click(shell.rows.get_child(0))
	check(app.journey!=app.Leg.OFF,"Optional guided journey")
	shell._suspend()
	check(not app.moving_time and not app.work_playing,"Pause on interruption")
	await click(shell.home)
	check(home(),"Opening after guided journey")
	print("Native viewer failures: ",failed)
	quit(1 if failed else 0)

func touch_path(start: Vector2, delta := Vector2.ZERO) -> void:
	# Use the input parser, not push_input. The parser also generates the
	# mouse events that let a touchscreen press a normal Godot Button.
	var transform := root.get_final_transform()
	var p := transform * start
	var step := transform.basis_xform(delta / 5.)
	for i in ([0, 6] if delta == Vector2.ZERO else range(7)):
		var e
		if i == 0 or i == 6:
			e = InputEventScreenTouch.new()
			e.pressed = i == 0
		else:
			e = InputEventScreenDrag.new()
			e.relative = step
			e.screen_relative = step
			p += step
		e.index = 0
		e.position = p
		Input.parse_input_event(e)
		Input.flush_buffered_events()
		await settle()

func exercise_touch_scroll() -> void:
	# Headless DisplayServer has no touchscreen until emulation is enabled.
	var previous := Input.is_emulating_touch_from_mouse()
	Input.set_emulate_touch_from_mouse(true)
	for opener in [shell.menu, shell.chapters]:
		await touch_path(opener.get_global_rect().get_center())
		check(shell.drawer.visible, "Touch opened " + opener.text)
		if not shell.drawer.visible: break
		# Begin on a button, not in the gutter between two controls.
		var row: Button = shell.rows.get_child(1)
		var start: Vector2 = row.get_global_rect().get_center()
		check(shell.scroll.get_global_rect().has_point(start), "Swipe begins on visible drawer row")
		await touch_path(start, Vector2(0., -60. * shell.content.scale.y))
		check(shell.drawer.visible and shell.scroll.scroll_vertical > 0 and home(),
				"Swipe on " + opener.text + " scrolls without activating row")
		await touch_path(shell.panel_close.get_global_rect().get_center())
		check(not shell.drawer.visible, "Touch closed drawer")
	await touch_path(shell.play.get_global_rect().get_center())
	check(app.moving_time, "Tap Play with the touch parser")
	var reading_rect: Rect2 = shell.story_scroll.get_global_rect()
	await touch_path(reading_rect.get_center(), Vector2(0., -40. * shell.content.scale.y))
	var year: float = app.selected_date
	await settle()
	check(shell.story_scroll.scroll_vertical > 0 and not app.moving_time and app.selected_date == year,
			"Scrolling the story pauses playback and keeps the same date")
	await touch_path(shell.play.get_global_rect().get_center())
	check(app.moving_time, "Play resumes after reading")
	await touch_path(shell.play.get_global_rect().get_center())
	check(not app.moving_time, "Tap Pause with the touch parser")
	await touch_path(shell.clock.get_global_rect().get_center())
	check(shell.clock.value == app.interface.slider.value and app.selected_date > app._opening_year(), "Scrub the shared clock")
	await touch_path(shell.home.get_global_rect().get_center())
	check(home(), "Tap Atlas after scrubbing")
	Input.set_emulate_touch_from_mouse(previous)
