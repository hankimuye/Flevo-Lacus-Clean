extends "res://tests/test_haven_06W.gd"

func _traffic()->Array:
	var state:=[eye.transform,eye.size]
	for truck in board.koelvervoer.fleet:
		state.append(truck.transform if truck.is_visible_in_tree() else null)
	return state

func _apart(item:Dictionary,other:Dictionary)->bool:
	for axis in [item.bow,item.bow.orthogonal(),other.bow,other.bow.orthogonal()]:
		var need:=0.
		for hull in [item,other]:
			need+=.5*(absf(axis.dot(hull.bow))*hull.length+absf(axis.dot(hull.bow.orthogonal()))*hull.width)
		if absf(axis.dot(item.centre-other.centre))>need:return true
	return false

func _body(truck:MeshInstance3D)->Dictionary:
	var box:=truck.mesh.get_aabb()
	var p:=truck.global_transform*box.get_center()
	var x:=truck.global_basis.x
	var z:=truck.global_basis.z
	return {"centre":Vector2(p.x,p.z),"bow":Vector2(x.x,x.z).normalized(),
		"length":x.length()*box.size.x,"width":z.length()*box.size.z}

func _traffic_clear(yard)->bool:
	var parked:=[]
	for node in yard.terminal.get_children():
		if node.mesh==yard.fleet[0].mesh:parked.append(_body(node))
	if parked.size()!=4:return false
	# Both streams repeat their spacing every 15 s. At 60 Hz check the
	# oriented footprint of each truck, including the reversing manoeuvre.
	for step in 900:
		yard.move(board,step/60.)
		var footprints:=parked.duplicate()
		for truck in yard.fleet:
			if not truck.visible:continue
			var moving:=_body(truck)
			for other in footprints:
				if not _apart(moving,other):
					print("Contact ",step," ",truck.name," ",moving," ",other)
					return false
			footprints.append(moving)
	return true

func _run()->void:
	root.size=Vector2i(1280,720)
	app=load(ProjectSettings.get_setting("application/run/main_scene")).instantiate()
	root.add_child(app)
	app.set_process(false)
	board=app.board
	f=app.field
	await flush()
	eye=board.camera
	chapter=board.groei
	var trip=board.zee
	var boat=trip.kotter
	var yard=board.koelvervoer
	var harbour=board.jachthaven
	var ground=board.region.ground.mesh
	await work_book(15)
	check(not trip.lesson and not trip.visible and yard.visible and harbour.visible,"Ordinary Heden includes road traffic and yachts")
	check(yard.fleet.size()==7 and _shown(yard.fleet)>=5,"Traffic arriving and departing")
	var t0:=_traffic()
	app._process(.20)
	check(_traffic()!=t0 and app.selected_date==2027.,"Moving while the ordinary year holds")
	var sailing:=0
	var places:={}
	var clear:=true
	for item in harbour.berths:
		sailing+=int(item.sail)
		places[item.basin]=true
		for other in harbour.berths:
			if item==other:continue
			if not _apart(item,other):clear=false
	check(harbour.berths.size()==80 and sailing==47 and places.size()==3 and clear,"80 distinct berths in three groups, no hull overlap")
	await work_book(app.PLAY_VISREIS)
	check(app.work_playing and app.on_bult and trip.lesson and board.year==1970.,"Optional journey from 1970")
	var forward:=true
	var context:=true
	for i in range(1,441):
		var last:float=app.selected_date
		app._process(.25)
		forward=forward and app.selected_date>=last and absf(trip.seconds-.25*i)<.001
		context=context and eye==board.camera and board.region.ground.mesh==ground
		if i<252:context=context and not yard.visible and not harbour.visible
		if i in [8,88,124,216,236,288,304,336,396,412,440]:
			print(i*.25,"s ",board.year," ",board.current," ",trip.visible," ",yard.visible," ",harbour.visible)
	check(context and forward,"440 steps with one terrain and camera, no modern traffic in historical views")
	check(not app.work_playing and board.year==2027. and harbour.visible and yard.visible and not trip.visible,"Holds at the modern harbour")
	app._play()
	check(app.work_playing and board.year==1970.,"Replay")
	_jump(22.)
	# A live scrub resumes at the new location. Pause explicitly before
	# comparing the poses of the trawler and the trucks at fixed times.
	app._process(0.)
	check(app.work_playing and is_equal_approx(trip.seconds,22.),"Active scrub resumes at the trawler")
	app._play()
	check(not app.work_playing,"Pause the separate fishing trip")
	var original:Transform3D=boat.global_transform
	var view:Transform3D=eye.transform
	check(trip.visible and boat.is_visible_in_tree() and boat.warps.size()==2 and boat.trawls.size()==2 and board.year==1975.,"Two trawls on the North Sea")
	var attached:=true
	for step in 61:
		_jump(20.+step*.3)
		for i in 2:
			var side:=Vector3(1.,1.,1. if i==1 else -1.)
			var cable:Transform3D=boat.warps[i].transform
			attached=attached and cable.origin.is_equal_approx(boat.cutter.transform*(boat.TOW*side)) and (cable*Vector3.RIGHT).is_equal_approx(boat.RING*side)
	check(attached,"Both ends of each warp follow the gear during the tow")
	_jump(31.)
	check(board.year==1975. and boat.global_position.x>original.origin.x+19. and eye.transform!=view,"Trawler advances and camera opens out during one year")
	_jump(22.)
	check(original==boat.global_transform and view==eye.transform,"Seek back to the same tow and viewpoint")
	app.layers.set_layer("habitation",false)
	check(not _draws(eye,boat.cutter) and _draws(eye,trip.waves),"Sea remains visible without ships")
	_jump(72.)
	check(not _draws(eye,yard.fleet[0]) and not _draws(eye,harbour.get_child(0)),"Traffic and boats under the habitation toggle")
	app.layers.set_layer("habitation",true)
	check(_draws(eye,yard.fleet[0]) and _draws(eye,harbour.get_child(0)),"Visible on re-enabling")
	check(_traffic_clear(yard),"Reversing, parked, turning and passing vehicles remain separate")
	_jump(72.)
	var first:=_traffic()
	app._process(.25)
	check(first==_traffic() and not app.work_playing,"Pause holds vehicle positions")
	app._play()
	app._process(.25)
	check(first!=_traffic() and app.work_playing and board.year==2027.,"Drive during the final year")
	_jump(72.)
	check(first==_traffic(),"Exact return to the same traffic")
	app._orient(.54)
	for i in app.VISREIS_STOPS.size():
		var id:int=app.VISREIS_STOPS[i]
		app.bult_buttons[app.bult_buttons.keys()[i]].pressed.emit()
		check(absf(trip.seconds-app.VISREIS_SEC[id])<.001 and not app.work_playing and app.topic.text==trip.story()[1],"Stop "+str(i+1))
	check(absf(board.bearing-.54)<.001,"User orbit across stops")
	await work_book(app.X_NETTEN)
	check(trip.visible and is_equal_approx(trip.seconds,31.),"Direct offshore bookmark")
	await work_book(app.X_WEG)
	check(not trip.visible and yard.visible and is_equal_approx(trip.seconds,84.),"Direct road bookmark")
	await work_book(app.X_OOST)
	check(harbour.is_visible_in_tree() and board.year==2027.,"Direct marina bookmark")
	await work_book(app.W_BREED)
	check(not trip.lesson and chapter.harbour and not yard.visible and not harbour.visible and _connected(chapter.fish),"1982 joined fish auction survives the transition back")
	print("Visreis 06X: %d passed, %d failed"%[passed,failed])
	quit(0 if failed==0 else 1)
