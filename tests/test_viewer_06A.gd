extends "res://tests/test_landscape_05M.gd"
## Exercise keyboard dispatch on the live UI, including the shared slider.
func _run()->void:
	root.size=Vector2i(1280,720)
	app=load(ProjectSettings.get_setting("application/run/main_scene")).instantiate()
	root.add_child(app)
	app.set_process(false)
	f=app.field
	board=app.board
	await flush()
	var p=app.presentation
	var regular=app.interface.slider
	check(app.unified and board.view_ready and not app.moving_time and app.journey==app.Leg.OFF,"Opens in exploration mode")
	app._go_stage(.5)
	regular.grab_focus()
	key(KEY_RIGHT)
	_step(.08)
	var step:float=regular.value
	check(is_equal_approx(step,2.1) and app.episode_active,"Atlas advances one relative ice step")
	app._go_stage(.5)
	key(KEY_M)
	await flush()
	p.slider.grab_focus()
	_motion(Vector2(200,90),Vector2(500,420),false)
	p.tick(2.35)
	key(KEY_RIGHT)
	_step(.08)
	check(is_equal_approx(p.slider.value,step) and app.episode_active,"Map and atlas step by the same ice interval")
	p.tick(.8)
	check(p.tools.visible and p.slider.has_focus(),"Keyboard activity keeps the map timeline visible")
	key(KEY_LEFT,true)
	_step(.08)
	check(is_equal_approx(regular.value,2.),"Ctrl + Left returns to the preceding ice anchor")
	key(KEY_END)
	_step(.08)
	check(app.selected_date==app.MODERN_DATE and board.visible and p.date.text=="Heden","End reaches present day on the map")
	key(KEY_HOME)
	_step(.08)
	check(app.selected_date==app._opening_year() and not board.visible and p.active,"Home returns to the first dated view")
	app.pick_year(1932.)
	_step(.08)
	var t:float=app.selected_date
	var view:Vector3=board.current
	check(board.visible and board.get("show_distance_scale")==false and p.card.is_visible_in_tree(),"Date card owns lower-left corner during works")
	key(KEY_ESCAPE)
	await flush()
	check(board.get("show_distance_scale")==true and not p.active and board.current==view and app.selected_date==t,"Scale returns without changing date or framing")
	key(KEY_M)
	app.pick_year(1570.)
	app.pick_year(1942.)
	_step(.08)
	check(board.visible and board.get("show_distance_scale")==false and board.names.is_visible_in_tree(),"No stray scale after returning to polder, captions still live")
	print("Viewer 06A: %d passed, %d failed"%[passed,failed])
	quit(0 if failed==0 else 1)
