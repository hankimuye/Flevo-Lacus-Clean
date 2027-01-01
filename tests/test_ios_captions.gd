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
	print("iOS caption failures: ", failures)
	quit(1 if failures else 0)
