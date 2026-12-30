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
	check(limits.encloses(shell.map_rect) and not shell.map_rect.intersects(shell.info.get_global_rect()) and not shell.map_rect.intersects(shell.controls.get_global_rect()),"Safe map " + str(points))
	check(app.field.get_global_rect().is_equal_approx(shell.map_rect), "Aligned map " + str(points))
	print("Layout ",points," map ",shell.map_rect, " controls ", shell.controls.size, " info ",shell.info.size)
	await click(shell.menu)
	check(shell.drawer.visible and limits.encloses(shell.panel_close.get_global_rect()), "Drawer fits " + str(points))
	await click(shell.panel_close)

func finger(id: int, position: Vector2, drag := false, down := true) -> void:
	var event
	if drag: event = InputEventScreenDrag.new()
	else:
		event = InputEventScreenTouch.new()
		event.pressed = down
	event.index = id
	event.position = position
	root.push_input(event,true)

func run() -> void:
	root.size = Vector2i(1170,2532)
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
				[Vector2i(768,1024),Vector4(0,24,0,20),2], [Vector2i(1366,1024),Vector4(0,24,0,20),2]]:
		await exercise_layout(args[0],args[1],args[2])
	await click(shell.play)
	check(app.moving_time and shell.play.text=="Pauze","Begin playback")
	await click(shell.play)
	check(not app.moving_time,"Pause at current year")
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
