extends "res://tests/test_tijdschuif_07C.gd"
## Follow the real 3D boat in the chart camera, including the walk to Kampen.
var ice
var boat

func _on_map()->bool:
	return board.is_visible_in_tree() and boat.romp.is_visible_in_tree() and app._kaartje.is_empty() \
		and not app.bagger.visible and not app.dienen.visible and (board.camera.cull_mask & boat.romp.layers)!=0 \
		and board.camera.is_position_in_frustum(boat.romp.global_position)

func _place()->Vector2:
	return Vector2(boat.position.x,boat.position.z)

func _cold()->float:
	return board.surface.get_shader_parameter("ijswinter")

func _crossing()->void:
	var entries:=0
	for i in app.book.item_count:
		if app.book.get_item_id(i)==app.IJSVLET:entries+=1
	check(entries==1,"Exactly one ice boat in Ga naar periode")
	await work_book(app.IJSVLET)
	check(app.work_playing and app.travel_seconds==0. and app._reisduur()==44.
		and _cold()==0. and app.topic.text=="Een eiland in het ijs","44-second chapter starts in Urk before the freeze")
	app._choose_speed(4.)
	for i in 4:app._process(.25)
	check(_on_map() and _cold()==1. and absf(ice.seconds-4.)<.01 and _place().distance_to(Vector2(293,360))<1.,
		"At 4x the ice boat appears just off the Nieuwe Haven")
	for i in 4:app._process(.25)
	check(_on_map() and _place().x>296. and boat.trekzelen.visible_instance_count==8 and boat.riemen.visible_instance_count==0
		and boat.jassen[0].instance_count+boat.jassen[1].instance_count==10,"Ten men walk on ice, eight towing lines out")
	click(app.play)
	var frozen:Transform3D=boat.transform
	app._process(.25)
	check(not app.work_playing and boat.transform==frozen and ice.seconds==8.,"Pause freezes the animation")
	drag(_at(680,260),_at(440,288))
	check(_matches(90.) and _on_map() and boat.transform==frozen,"Turn the camera around the paused boat")
	key(KEY_N)
	_step()
	app.layers.set_layer("habitation",false)
	app._process(.01)
	check((board.camera.cull_mask & boat.romp.layers)==0 and (board.camera.cull_mask & ice.spoor.layers)==0
		and _cold()==1.,"Bewoning hides the crew and route without thawing the sea")
	app.layers.set_layer("habitation",true)
	app._process(.01)
	check(_on_map() and boat.transform==frozen,"Restore the team at the same spot")
	app._seek_trip(16.4)
	var lead:Vector4=board.surface.get_shader_parameter("ijswak")
	var afloat:Transform3D=boat.transform
	check(_on_map() and _place().distance_to(Vector2(lead.x,lead.y))<.1 and boat.romp.position.y<-.2
		and boat.trekzelen.visible_instance_count==0 and boat.riemen.visible_instance_count==6,"Crew rows through the open lead")
	app._seek_trip(22.5)
	check(_on_map() and boat.romp.position.y==0. and boat.riemen.visible_instance_count==0
		and boat.trekzelen.visible_instance_count==8,"Back on the ice beyond the lead")
	app._seek_trip(31.6)
	var trail:int=ice.spoor.multimesh.visible_instance_count
	check(_on_map() and trail>0 and ice.spoor.visible and _place().distance_to(Vector2(11780,2940))<1.
		and (-boat.basis.z).normalized().z>.6,"The boat turns south beside Schokland")
	app._seek_trip(35.2)
	check(_on_map() and _place().distance_to(Vector2(16850,6025))<1.
		and ice.spoor.multimesh.visible_instance_count>trail,"Ramspol landing on the water side")
	await _drag_to(app.seek,.37)
	check(not app.work_playing and absf(ice.seconds-16.28)<.1 and not ice.spoor.visible,"Dragging back erases the route")
	app._seek_trip(16.4)
	check(_on_map() and boat.transform.is_equal_approx(afloat) and boat.riemen.visible_instance_count==6,
		"Backward seek reconstructs the rowing pose")
	click(app.play)
	for i in 28:app._process(.25)
	var walkers:Vector3=boat.transform*boat.ploeg*Vector3(0.,0.,-6.38)
	check(not app.work_playing and app.interface.slider.ratio>.999 and absf(ice.seconds-39.6)<.01 and _on_map(),
		"Short chapter ends with the route in view")
	check(_place().distance_to(ice.LANDING)<1. and boat.te_voet==1. and Vector2(walkers.x,walkers.z).distance_to(ice.KAMPEN)<1.
		and board.camera.is_position_in_frustum(walkers),"Crew reaches Kampen on foot while the hull stays at Ramspol")
	click(app.play)
	check(app.work_playing and app.travel_seconds==0. and _cold()==0.,"Replay starts in Urk")
	app._seek_trip(31.)
	click(app.journey_button)
	check(not ice.lesson and not ice.visible and _cold()==0. and Vector2(board.current.x,board.current.z).length()<800.
		and board.precinct.town.material_override.get_shader_parameter("ijswinter")==0.,"Stop returns to Urk and clears all frost")

func _tour()->void:
	app._atlas_home()
	await flush()
	app._choose_speed(1.)
	click(app.journey_button)
	var start:float=app._ijsduur+_shot("Een eiland in het ijs")
	print("IJsvlet in Hele reis at ",start)
	app._seek_trip(start-1.)
	check(app.topic.text=="De Nieuwe Haven" and not ice.visible,"The harbour precedes the ice boat")
	for t in [8.,16.4,32.]:
		app._seek_trip(start+t)
		await flush()
		check(_on_map() and app.reis.shots[app.beeld].lens=="ijsvlet" and absf(ice.seconds-t)<.01 and text_fits(),
			"One continuous 3D tour at "+str(t))
	app._seek_trip(start+43.)
	click(app.play)
	for i in 8:app._process(.25)
	check(app.work_playing and app.topic.text=="Van school naar raadhuis" and not ice.visible and _cold()==0.,
		"Tour continues to the town hall after thawing")
	click(app.journey_button)

func _run()->void:
	root.size=Vector2i(1280,720)
	app=load(ProjectSettings.get_setting("application/run/main_scene")).instantiate()
	root.add_child(app)
	app.set_process(false)
	board=app.board
	dikes=board.embankments
	f=app.field
	ice=board.ijstocht
	boat=ice.vlet
	await flush()
	await _crossing()
	await _tour()
	print("IJsvlet 07C: %d passed, %d failed"%[passed,failed])
	quit(1 if failed else 0)
