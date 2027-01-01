extends "res://tests/test_tijdschuif_07C.gd"
## The passage across the Almere is shared by the period menu and Hele reis.
const TITLE:="Vikingen in de streek"
var v

func _in_view()->bool:
	var ship:MeshInstance3D=v.vessel.get_child(0)
	var cam:Camera3D=f.regional.camera
	if not _drawn(true) or not ship.is_visible_in_tree() or not v.vessel.get_child(1).is_visible_in_tree():return false
	var box:=ship.get_aabb()
	var pixels:=Rect2(cam.unproject_position(ship.global_position),Vector2.ZERO)
	for i in 8:
		var point:Vector3=ship.global_transform*box.get_endpoint(i)
		if not cam.is_position_in_frustum(point):return false
		pixels=pixels.expand(cam.unproject_position(point))
	return pixels.size.x>80. and pixels.size.y>40.

func _drawn(enabled:bool)->bool:
	for part in v.vessel.get_children():
		if bool(part.layers & f.regional.camera.cull_mask)!=enabled:return false
	return true

func _angles()->bool:
	var valid:=true
	for view in ["tilt","top"]:
		f.move_to("region",view,0.)
		for i in 12:
			app._orient(i*TAU/12.)
			valid=valid and _in_view()
	app._orient(0.)
	f.move_to("region","tilt",0.)
	return valid

func _passage()->void:
	await work_book(app.VIKINGEN)
	check(app.moving_time and app.travel_seconds==0. and app.topic.text==TITLE and is_equal_approx(app._reisduur(),14.6),"Period menu plays only the Viking passage")
	check(text_fits() and "vermoeden" in app.intro.text and "Bewijs daarvoor ontbreekt" in app.intro.text,
		"The caption distinguishes a possible settlement from a find")
	var first:Vector3
	var safe:=true
	for i in range(1,14):
		for j in 4:app._process(.25)
		if i==2:first=v.vessel.position
		safe=safe and v.inspect and v.vessel.is_visible_in_tree() and v.clearance(f.regional,v.vessel)>0.
		if i in [5,7,9]:check(_in_view(),"Hull, mast and wake in close-up at "+str(i))
	check(safe and first.distance_to(v.vessel.position)>500.,"Ship moves across open water")
	await _drag_to(app.interface.slider,.3)
	var back:float=v.progress
	await _drag_to(app.interface.slider,.7)
	check(app.moving_time and back<.4 and v.progress>.65 and _in_view(),"Playback resumes after backward and forward drags")
	for i in 20:app._process(.25)
	check(not app.moving_time and app.interface.slider.ratio>.999,"Stop at the end of the short journey")
	click(app.play)
	check(app.moving_time and app.travel_seconds==0.,"Replay starts at the beginning")
	click(app.journey_button)
	check(not v.inspect and not v.vessel.is_visible_in_tree(),"Stop removes ship and wake")

func _run()->void:
	root.size=Vector2i(1280,720)
	app=load(ProjectSettings.get_setting("application/run/main_scene")).instantiate()
	root.add_child(app)
	app.set_process(false)
	board=app.board
	dikes=board.embankments
	f=app.field
	v=f.regional.viking
	await flush()
	await _passage()
	app._atlas_home()
	await flush()
	click(app.journey_button)
	var start:float=app._ijsduur+_shot(TITLE)
	app._seek_trip(start-1.)
	check(is_equal_approx(start,865.8) and not v.vessel.is_visible_in_tree(),"No ship before 14:26")
	app._seek_trip(start+7.)
	var here:Transform3D=v.vessel.transform
	check(v.inspect and _in_view(),"Hele reis shows the passing ship")
	app.presentation.toggle()
	await flush()
	app.presentation.toggle()
	await flush()
	check(_in_view() and not app.moving_time and v.vessel.transform.is_equal_approx(here),"Paused view survives a presentation toggle")
	app._seek_trip(start+11.)
	check(_angles(),"Hull and mast stay in frame at twelve bearings, oblique and overhead")
	app.layers.set_layer("habitation",false)
	check(_drawn(false),"Habitation hides both ship and wake")
	app.layers.set_layer("habitation",true)
	check(_in_view(),"Habitation restores the passage")
	app._seek_trip(start+15.)
	check(app.topic.text=="Een erf aan het water" and not v.inspect and not v.vessel.is_visible_in_tree(),"No ship or wake at the farm")
	app._seek_trip(start+7.)
	check(_in_view() and v.vessel.transform.is_equal_approx(here),"Rewind restores the same ship position")
	click(app.journey_button)
	print("Vikingvaart 07C: %d passed, %d failed"%[passed,failed])
	quit(1 if failed else 0)
