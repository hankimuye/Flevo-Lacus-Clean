extends "res://tests/test_works_04Y.gd"
## Play through the changing river settlements at normal speed. The date,
## orientation and frame must agree after a direct jump and after replay.

func _at(year:float)->float:
	for shot in app.reis.shots:
		if shot.start<=year and year<shot.finish:
			return shot.at+inverse_lerp(shot.start,shot.finish,year)*shot.seconds
	return -1.

func _flight(angle:String)->void:
	var r=f.regional
	var cam:Camera3D=r.camera
	var start:=_at(-7499.)
	var finish:=_at(-3649.)
	f.move_to("region",angle,0.)
	app._render_tour(start)
	var date:float=r.year
	var zoom:=1.
	var shift:=0.
	var pitch:=0.
	var forward:=true
	for i in range(1,ceili(4.*(finish-start))+1):
		var previous:Vector3=r.framing
		var before:=cam.rotation.x
		app._render_tour(minf(finish,start+.25*i))
		var current:Vector3=r.framing
		zoom=maxf(zoom,maxf(previous.y,current.y)/minf(previous.y,current.y))
		var pan:=Vector2(previous.x-current.x,previous.z-current.z)
		shift=maxf(shift,pan.length()/minf(previous.y,current.y))
		pitch=maxf(pitch,absf(rad_to_deg(cam.rotation.x-before)))
		forward=forward and date<r.year
		date=r.year
		if i%50==0:await flush(1)
	print(angle," per quarter second, max zoom ratio ",zoom,", centre shift in spans ",shift,", angle change ",pitch)
	check(forward and is_equal_approx(r.year,-3649.),angle+" chronological flight to the ridge")
	check(zoom<1.20 and shift<.11 and pitch<5.,angle+" no cut between the river camps, valley, beavers and farm")
	# Inspect the actual frames either side of the change of caption.
	var cut:=_at(-5639.)
	app._render_tour(cut-1./60.)
	var previous:Transform3D=cam.transform
	var span:=cam.size
	var hut:MeshInstance3D=r.camps.dune[0].renderer
	check(hut.is_visible_in_tree() and cam.is_position_in_frustum(hut.global_position),angle+" camp visible before departure")
	app._render_tour(cut+1./60.)
	check(absf(span-cam.size)<1. and cam.position.distance_to(previous.origin)<4. and app.topic.text=="Eb en vloed",angle+" camera continues as caption changes")
	app._render_tour(cut+4.)
	var midway:Transform3D=cam.transform
	var size_mid:=cam.size
	app._render_tour(_at(-5070.))
	check(span<size_mid and size_mid<cam.size and cam.size>24000.,angle+" pull back into an overview")
	app._render_tour(_at(-4400.))
	var seen:=0
	for animal in r.fauna.animals:
		if animal.body.is_visible_in_tree() and cam.is_position_in_frustum(animal.body.global_position):seen+=1
	check(seen==2 and cam.size<2500.,angle+" both beavers in frame on arrival")
	app._render_tour(_at(-4149.))
	var boat:MeshInstance3D=r.farming.boat.renderer
	check(boat.is_visible_in_tree() and cam.is_position_in_frustum(boat.global_position),angle+" boat in frame at the farm")
	app._tour_restore(cut+4.,angle=="top")
	check(cam.transform.is_equal_approx(midway) and cam.size==size_mid and not app.moving_time,angle+" rewinding restores the exact frame during pullback")

func _run()->void:
	root.size=Vector2i(1280,720)
	app=load(ProjectSettings.get_setting("application/run/main_scene")).instantiate()
	root.add_child(app)
	app.set_process(false)
	board=app.board
	f=app.field
	await flush()
	click(app.journey_button)
	for angle in ["tilt","top"]:await _flight(angle)
	print("Rivierduin 07C: %d passed, %d failed"%[passed,failed])
	quit(1 if failed else 0)
