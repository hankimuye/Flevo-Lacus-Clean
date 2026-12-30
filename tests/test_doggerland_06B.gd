extends "res://tests/test_landscape_05M.gd"
## Exercise the live viewer, including the change between both ice atlases.
func _wide_at(t:float)->void:
	app.pick_year(t)
	if f.switching:f.advance_change(1.)
	f.move_to("region","tilt",0.)

func _run()->void:
	root.size=Vector2i(1280,720)
	app=load(ProjectSettings.get_setting("application/run/main_scene")).instantiate()
	root.add_child(app)
	app.set_process(false)
	f=app.field
	board=app.board
	await flush()
	var reg=f.regional
	var land:Label3D=reg.northern_labels["Doggerland"]
	var sea:Label3D=reg.northern_labels["Noordzee van nu"]
	var anchor:=land.position
	check(not land.visible,"No Doggerland on the opening map")
	app._go_stage(.5)
	check(not land.visible,"No Doggerland during the Saalian episode")
	for t in [-120050.,-98050.,-25050.]:
		_wide_at(t)
		check(not land.visible,"Name hidden over water or ice at "+str(t))
	_wide_at(-23750.)
	var opacity:=land.modulate.a
	check(land.visible and opacity>0. and opacity<1.,"Soft transition as the ice margin moves away")
	for t in [-42550.,-23550.,-23050.,-20550.,-12550.,-9050.]:
		_wide_at(t)
		check(land.visible and land.modulate.a>.99 and not sea.visible and land.position==anchor,"Only the land name on the exposed plain at "+str(t))
	_wide_at(-23750.)
	check(is_equal_approx(land.modulate.a,opacity),"Reverse seek restores the same partial opacity")
	_wide_at(-12550.)
	app.presentation.toggle()
	await flush()
	app._line_changed(false)
	f.move_to("region","top",0.)
	var before:Vector2=reg.camera.unproject_position(anchor)
	app._orient(.38)
	check(land.visible and not sea.visible and land.position==anchor and before.distance_to(reg.camera.unproject_position(anchor))>1.,"The map rotates under a world-anchored name with modern outlines off")
	app._line_changed(true)
	app._orient(0.)
	_wide_at(-98050.)
	check(sea.visible and not land.visible,"Modern sea reference can return")
	_wide_at(-42550.)
	_wide_at(-5769.)
	check(not land.visible,"The regional map at 5770 BCE has no stale label")
	app.pick_year(app.MODERN_DATE)
	check(not land.is_visible_in_tree(),"No label on present-day Urk")
	_wide_at(-23550.)
	check(land.visible and land.modulate.a>.99 and land.position==anchor,"Return from the modern map")
	print("Doggerland 06B: %d passed, %d failed"%[passed,failed])
	quit(0 if failed==0 else 1)
