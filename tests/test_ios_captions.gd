extends SceneTree
## godot --headless --script tests/test_ios_captions.gd -- --ios-preview
var app
var ios
var failures := 0

func _initialize() -> void:
	_run.call_deferred()

func _check(ok: bool, message: String) -> void:
	if not ok:
		failures += 1
		push_error(message)

func _layout(points: Vector2i, top := 0, bottom := 0) -> void:
	root.size = points * 3
	await process_frame
	var safe := Rect2(0, top * 3, root.size.x, root.size.y - (top + bottom) * 3)
	ios.layout(Vector2(root.size), safe, 3.)
	await process_frame
	await process_frame

func _check_tour() -> void:
	# Check the actual paragraphs, including longer titles and changes
	# in the number of date lines, at both orientations of the same phone.
	for portrait in [true, false]:
		root.size = Vector2i(1206,2622) if portrait else Vector2i(2622,1206)
		await process_frame
		var safe := Rect2(0,186,1206,2334) if portrait else Rect2(186,0,2250,1143)
		ios.layout(Vector2(root.size), safe, 3.)
		var frame: Rect2 = ios.map_rect
		for shot in app.reis.shots:
			app._seek_trip(app._ijsduur + shot.at + shot.seconds * .45)
			for i in 4: await process_frame
			_check(ios.heading.text == shot.copy[1] and ios.description.text == shot.copy[2]
					and not ios.story_scroll.get_v_scroll_bar().visible and ios.map_rect == frame,
					"Read full text at %s · %s" % [root.size, shot.copy[1]])
		print("Checked ", app.reis.shots.size(), " shots at ", root.size)

func _run() -> void:
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	app = load(ProjectSettings.get_setting("application/run/main_scene")).instantiate()
	root.add_child(app)
	ios = app.ios_viewer
	if not is_instance_valid(ios):
		push_error("Run with -- --ios-preview")
		quit(1)
		return
	app._seek_trip(130.)
	await _layout(Vector2i(402, 874), 62, 34)
	_check(ios.heading.text == "Het ijs verdwijnt" and ios.small_elapsed.is_visible_in_tree()
			and ios.small_elapsed.text == app.ICE_WINDOW and not ios.category.is_visible_in_tree(),
			"Portrait shows the Saalien interval once in the compact header")
	await _layout(Vector2i(568, 320))
	_check(not ios.small_elapsed.is_visible_in_tree() and ios.category.is_visible_in_tree()
			and ios.category.text == app.ICE_WINDOW, "Keep the interval when the narrow header hides it")
	await _layout(Vector2i(1024, 768))
	_check(ios.elapsed.is_visible_in_tree() and ios.elapsed.text == app.ICE_WINDOW
			and not ios.category.is_visible_in_tree(), "Tablet shows the interval once after rotation")
	app._book_date(app.book.get_item_index(app.CHARTER))
	await _layout(Vector2i(402, 874), 62, 34)
	_check(ios.small_date.is_visible_in_tree() and ios.small_date.text == "966 n.Chr."
			and not ios.category.is_visible_in_tree(), "Suppress the duplicate year of the charter")
	ios.small_date.hide()
	ios.tick()
	_check(ios.category.is_visible_in_tree() and ios.category.text == "966", "Hidden date needs the year below")
	ios.small_date.show()
	app.pick_year(967)
	await process_frame
	await process_frame
	_check(ios.small_date.text == "967 n.Chr." and ios.category.is_visible_in_tree()
			and ios.category.text == "966", "A different year must stay with the charter")
	app.pick_year(-8958)
	await process_frame
	await process_frame
	_check(ios.category.is_visible_in_tree() and ios.category.text == "VROEG HOLOCEEN"
			and ios.heading.text == "Het dal van de Oer-Vecht", "Keep the era alongside the year")
	ios._home()
	app._toggle_journey()
	var checked := 0
	var frame: Rect2 = ios.map_rect
	for shot in app.reis.shots:
		if shot.copy[1] not in ["De familie Zoudenbalch", "Vis te koop"]: continue
		app._seek_trip(app._ijsduur + shot.at + shot.seconds * .45)
		app._pause()
		for i in 6: await process_frame
		checked += 1
		var expected := "1479 n.Chr." if shot.copy[1] == "De familie Zoudenbalch" else "Intussen · 1905"
		_check(ios.small_date.text == expected and not ios.category.is_visible_in_tree()
				and not ios.small_elapsed.is_visible_in_tree(), "One event date for " + shot.copy[1])
		_check(ios.map_rect == frame and ios.heading.text == shot.copy[1]
				and ios.description.text == shot.copy[2] and not ios.story_scroll.get_v_scroll_bar().visible,
				"Stable map and complete paragraph for " + shot.copy[1])
		print("Phone ", ios.small_date.text, " · ", ios.heading.text, " map ", ios.map.size,
				" body ", ios.description.size, " reading area ", ios.story_scroll.size)
	_check(checked == 2, "Both phone examples exercised")
	if "--full-tour" in OS.get_cmdline_user_args(): await _check_tour()
	print("iOS caption failures: ", failures)
	quit(1 if failures else 0)
