extends "res://tests/test_oost_06X2.gd"
## Real menu, in-scene timeline, camera and layer controls of the main scene.
func _run()->void:
	root.size=Vector2i(1280,720)
	app=load(ProjectSettings.get_setting("application/run/main_scene")).instantiate()
	root.add_child(app)
	app.set_process(false)
	board=app.board
	f=app.field
	await flush()
	eye=board.camera
	var chapter=board.leven
	var ferry=chapter.veer
	var auction=chapter.zouterij
	var supplies=chapter.water
	var lock=chapter.sluis
	check(not chapter.visible and not chapter.lesson,"Prehistoric landscape has no modern scenes")
	await work_book(app.KLOK_URK)
	check(f.islet.active and app.selected_date==1461.,"Old church bell bookmark")
	await work_book(app.WEST_ROAD)
	var village=f.village
	var sites:=[]
	for i in 2:
		var pasture:MeshInstance3D=village.pasture[i]
		sites.append(Vector2(pasture.position.x,pasture.position.z))
		check(pasture.is_visible_in_tree() and not village.traps[i].visible,"Pasture before inundation")
	await work_book(app.BREAKTHROUGH)
	check(village.traps[0].visible,"First net on submerged ground")
	await work_book(app.FUIKEN)
	for i in 2:
		var net:MeshInstance3D=village.traps[i]
		check(net.is_visible_in_tree() and Vector2(net.position.x,net.position.z).is_equal_approx(sites[i]) and not village.pasture[i].visible,"Fish trap on the former pasture")
	await work_book(app.WEST_ROAD)
	check(not village.traps[0].visible and village.pasture[0].visible,"Rewinding restores dry ground")
	await work_book(app.PLAY_LEVEN)
	check(chapter.lesson and app.work_playing and app.on_bult and app._local_stops()==app.LEVEN_STOPS,"Optional chapter plays on existing timeline")
	app._pause()
	check(board.amstel.mark.is_visible_in_tree(),"Temporary beacon in place by 1786")
	for t:float in [1831.99,1832.,1832.01,1845.9,1905.45,1922.9]:
		_jump(chapter.clock(t))
		check(board.amstel.mark.is_visible_in_tree()!=board.dorp.kaap.is_visible_in_tree(),"Exactly one kaap at "+str(t))
	_jump(chapter.clock(1923.85))
	check(not board.dorp.kaap.visible,"Kaap gone in 1923")
	for i in app.LEVEN_STOPS.size():
		var id:int=app.LEVEN_STOPS[i]
		app._visit(app.bult_buttons.keys()[i])
		var stop:float=app.LEVEN_DATES[id]
		check(absf(board.year-stop)<.00001 and not app.work_playing and eye==board.camera,"Navigation and date "+str(stop))
		match i:
			0:check(board.dorp.kaap.is_visible_in_tree(),"Tower and wooden daymark coexist")
			1:check(ferry.boat.is_visible_in_tree() and ferry.service=="Minister Havelaar" and ferry.kampen,"Scheduled steamer")
			2:check(auction.hall.is_visible_in_tree() and not auction.bell.visible,"Auction first, no later bell")
			3:check(auction.bell.is_visible_in_tree(),"Bell added in 1911")
			4:check(supplies.pump.is_visible_in_tree(),"Camp water pump")
			5:check(supplies.tanker.is_visible_in_tree() and supplies.quay.is_visible_in_tree() and not supplies.pump.visible,"Landing water after drainage")
			6:check(lock.hulls[0].is_visible_in_tree() and lock.hulls[1].is_visible_in_tree() and app.interface.date_label.text=="15 april 1945","Two ships block lock on the right day")
			7:check(ferry.service=="Insula" and not ferry.kampen and ferry.boat.is_visible_in_tree() and auction.is_visible_in_tree(),"Enkhuizen service after final Kampen run")
			8:check(supplies.jet.is_visible_in_tree() and supplies.hydrant.is_visible_in_tree() and app.interface.date_label.text=="10 maart 1950","Water out of the hydrant")
	_jump(106.8)
	var state:=[supplies.jet.transform,eye.transform,eye.size]
	_jump(chapter.clock(1945.28))
	check(not lock.visible and not supplies.jet.is_visible_in_tree(),"Before the ships sank")
	_jump(106.8)
	check(state==[supplies.jet.transform,eye.transform,eye.size],"Replaying the opening gives exactly the same scene")
	var original:Transform3D=eye.transform
	app._orient(.48)
	check(eye.transform!=original and eye==board.camera and chapter.lesson,"Player still controls the camera")
	app._orient(0.)
	_jump(chapter.clock(1911.75))
	app.layers.set_layer("habitation",false)
	for obj in [auction.hall,auction.bell,ferry.boat,supplies.pump,supplies.tanker,supplies.hydrant,lock.hulls[0],board.dorp.kaap,chapter.road.bus]:
		check(not _draws(eye,obj),"Bewoning hides "+obj.name)
	app.layers.set_layer("habitation",true)
	check(_draws(eye,auction.hall) and auction.hall.is_visible_in_tree(),"Layer back on at correct date")
	_jump(110.)
	app._play()
	check(app.work_playing and board.year==1786.9,"Chapter replays from the start")
	app._pause()
	for id in [280220,280221,280223,280222]:
		await work_book(id)
		check(absf(board.year-app.LEVEN_DATES[id])<.00001 and not app.work_playing,"Additional bookmark "+str(id))
		if id==280220:check(ferry.service=="De Vrijheid","Earlier attempt in 1875")
		if id==280221:check(ferry.service=="Insula" and ferry.kampen,"1924 before closure of the route")
		if id==280223:
			var coach:MeshInstance3D=chapter.road.bus
			check(coach.is_visible_in_tree() and not ferry.kampen,"Overland service by the Urkervaart")
			var paint:StandardMaterial3D=coach.mesh.surface_get_material(0)
			check(paint.transparency==BaseMaterial3D.TRANSPARENCY_DISABLED and coach.scale.is_equal_approx(Vector3.ONE),"Solid coachwork at the eastern edge of the local view")
		if id==280222:check(not auction.market.is_visible_in_tree() and board.groei.fish.east.is_visible_in_tree(),"Oosthaven takes over trading")
	_jump(98.)
	check(not auction.is_visible_in_tree() and board.groei.fish.east.is_visible_in_tree(),"Westhaven symbol gone by 1949")
	await work_book(app.PLAY_EILAND)
	_jump(31.)
	check(not chapter.lesson and board.eiland.lesson and auction.hall.is_visible_in_tree(),"Westhaven scene shared with existing chapter")
	await work_book(app.HEEL_URK)
	check(not chapter.lesson and not chapter.is_visible_in_tree() and board.buurten.is_visible_in_tree(),"Return to present day")
	await work_book(app.PLAY_TOEKOMST)
	check(board.morgen.lesson and not chapter.visible,"Future scenario separate")
	app._future_toggle()
	app._toggle_journey()
	check(app.journey==app.Leg.ICE and not board.visible and not chapter.lesson,"Main journey still starts in the ice age")
	print("Leven 06Y: %d passed, %d failed"%[passed,failed])
	quit(0 if failed==0 else 1)
