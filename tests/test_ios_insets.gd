extends "res://tests/test_atlas_return_07A.gd"
## Verify the actual inset canvas and mobile camera together, in display points.
var shell

func projected(subject: Node3D) -> Vector2:
	var lens: Camera3D = shell.surface.lenses[0]
	var point := lens.to_local(subject.global_position)
	return shell.map.size * .5 + Vector2(point.x, -point.y) * shell.map.size.y / lens.size

func fits(key: String) -> bool:
	var canvas: Control = app._illustratie
	var box: Rect2 = app._voorbeeld_kader()
	if app._kaartje != key or not canvas.is_visible_in_tree() or canvas.mouse_filter != Control.MOUSE_FILTER_IGNORE:
		return false
	if not canvas.get_global_rect().is_equal_approx(shell.map_rect) or not canvas.get_global_transform().get_scale().is_equal_approx(shell.content.get_global_transform().get_scale()):
		return false
	if not Rect2(Vector2.ZERO, shell.map.size).encloses(box) or not shell.safe_map.encloses(box):
		return false
	if not shell.content.get_global_rect().grow(.1).encloses(canvas.get_global_transform() * box):
		return false
	if shell.mini_date.visible and shell.mini_date.get_rect().intersects(box):
		return false
	var region = app.field.regional
	if key == "otto":
		var side := box.size.x - 8.
		var narrow := box.size.y > side + 30.
		var width := ThemeDB.fallback_font.get_string_size("reconstructie" if narrow else app.OTTO_CAPTION,
			HORIZONTAL_ALIGNMENT_LEFT, -1, 12 if narrow else 13).x
		if width > side: return false
		for label: Label3D in [region.labels.urk, region.labels.sch]:
			if label.is_visible_in_tree() and label.layers != 0 and box.grow(16.).has_point(projected(label)):
				return false
	elif key == "beker":
		return is_equal_approx(box.size.aspect(), 140. / 148.)
	elif key == "mela":
		return not box.grow(8.).has_point(projected(region.travel.vessel))
	return true

func run() -> void:
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	app = load(ProjectSettings.get_setting("application/run/main_scene")).instantiate()
	root.add_child(app)
	app.set_process(false)
	await settle()
	shell = app.ios_viewer
	if not is_instance_valid(shell):
		push_error("Run with -- --ios-preview")
		quit(1)
		return
	for entry in [[app.CHARTER,"otto"],[app.BEKER,"beker"],[app.MELA,"mela"]]:
		app._book_date(app.book.get_item_index(entry[0]))
		for dims in [Vector2i(402,874), Vector2i(874,402), Vector2i(320,568), Vector2i(568,320), Vector2i(768,1024), Vector2i(1024,768)]:
			root.size = dims * 3
			await settle()
			var safe := Rect2(Vector2.ZERO, Vector2(dims))
			if dims.x == 402: safe = Rect2(0,62,402,778)
			if dims.x == 874: safe = Rect2(62,0,750,381)
			shell.layout(Vector2(root.size), Rect2(safe.position*3.,safe.size*3.),3.)
			await settle()
			check(fits(entry[1]), "%s at %s" % [entry[1],dims])
			if dims.x > dims.y:
				shell._toggle_wide()
				await settle()
				check(fits(entry[1]), "%s with large map at %s" % [entry[1],dims])
				if dims.x == 874:
					# Same full screen, different safe rectangle after rotation.
					shell.layout(Vector2(root.size), Rect2(0,0,2436,1143),3.)
					await settle()
					check(fits(entry[1]), "%s with one landscape inset" % entry[1])
				shell._toggle_wide()
		shell._home()
		await settle()
		check(not app._illustratie.visible, "Inset cleared on return")
	app._toggle_journey()
	for shot in app.reis.shots:
		if shot.lens != "otto": continue
		app._seek_trip(app._ijsduur + shot.at + 3.)
		shell.layout(Vector2(1206,2622),Rect2(0,186,1206,2334),3.)
		await settle()
		check(fits("otto") and app.topic.text == "Urch in de oorkonde", "Otto in the full tour")
		app._seek_trip(app._ijsduur + shot.at + shot.seconds + .5)
		await settle()
		check(not app._illustratie.visible, "No portrait in the next scene")
		break
	print("Mobile inset failures: ",failed)
	quit(1 if failed else 0)
