extends "res://tests/test_landbouw_06H.gd"
## Exercise the optional chapter through the live viewer and its shared clock.
var island
var eye:Camera3D

func _shown(parts:Array)->int:
	var n:=0
	for item in parts:
		if item.is_visible_in_tree():n+=1
	return n

func _state()->Array:
	var state:=[board.current,eye.transform,eye.size,board.precinct.phase_pair,
		board.surface.get_shader_parameter("civic_sites"),board.surface.get_shader_parameter("january_flood"),
		board.surface.get_shader_parameter("fishing_wake"),board.water]
	for node in island.get_children():
		if node is MeshInstance3D:state.append(node.transform if node.is_visible_in_tree() else null)
	return state

func _at_second(s:float)->void:
	app._seek_works(s*app.seek.max_value/app.DURATION_V)

func _run()->void:
	root.size=Vector2i(1280,720)
	app=load(ProjectSettings.get_setting("application/run/main_scene")).instantiate()
	root.add_child(app)
	app.set_process(false)
	board=app.board
	f=app.field
	await flush()
	island=board.eiland
	eye=board.camera
	var original:Mesh=board.region.ground.mesh
	check(not island.visible and not island.lesson,"Chapter inactive on startup")
	await work_book(app.PLAY_EILAND)
	check(island.lesson and app.work_playing and app.on_bult and app.presentation.active and app.journey==app.Leg.OFF,"Optional chapter from period menu")
	check(board.year==1896. and island.former.visible and island.wings.visible and not island.hall.visible,"Old school and wings precede the town hall")
	check(island.east.visible and island.west.visible and not island.wall.visible and island.east.position!=island.west.position,"Distinct shipyards already present")
	var wings:Transform3D=island.wings.transform
	var hut:Transform3D
	var start:Vector3
	var saved:=[]
	var crest:=[]
	var primary:Vector3
	var continuous:=true
	var local:=true
	var step:=0.
	var shift:=0.
	var water:=0.
	var drainage:=true
	for i in range(1,441):
		var prev:Vector3=board.current
		var year:float=board.year
		app._process(.25)
		var now:Vector3=board.current
		continuous=continuous and eye==board.camera and original==board.region.ground.mesh and board.year>year and eye.transform.is_finite()
		if i<=380:local=local and board.precinct.active and island.visible
		drainage=drainage and board.water.x>=water and board.water.x<=1.
		water=board.water.x
		shift=maxf(shift,Vector2(now.x-prev.x,now.z-prev.z).length()/prev.y)
		step=maxf(step,absf(log(now.y/prev.y)))
		match i:
			28:
				primary=island.low_school.position
				check(island.low_school.visible and not island.upper_school.visible and _shown(island.pupils)>0,"Pupils at the original school")
			56:check(board.precinct.phase_pair.x==5. and board.precinct.phase_pair.z>0. and board.precinct.phase_pair.z<1.,"Nieuwe Haven in progress")
			72:check(board.precinct.phase_pair.x==6. and _shown(island.harbour)>0,"Boats in the new basin")
			92:check(not island.former.visible and not island.hall.visible and island.wings.visible and island.wings.transform==wings,"Central part removed, wings retained")
			104:check(island.hall.visible and island.wings.transform==wings and not island.former.visible,"Town hall completes the same wings")
			152:
				start=island.motor.position
				check(island.motor.visible and board.surface.get_shader_parameter("fishing_wake").w>0.,"Auxiliary engine and wake")
			164:check(island.motor.visible and island.motor.position.x<start.x and island.motor.position.z==start.z,"Motor vessel crosses the basin")
			175:check(_shown(island.arrivals)==0,"December arrivals stay off the earlier map")
			184:
				check(not island.motor.visible and board.surface.get_shader_parameter("fishing_wake")==Vector4.ZERO,"No lingering wake")
				check(_shown(island.arrivals)==4 and not island.hut.visible and not island.fence.visible,"Four initial arrivals before the camp")
			224:
				hut=island.hut.transform
				saved=_state()
				check(island.hut.visible and island.fence.visible and _shown(island.officers)>0 and _shown(island.guards)>0 and _shown(island.arrivals)==0,"Guarded barrack in 1915")
			248:check(island.flood<.001,"No storm before 13 January")
			256:check(island.flood>0. and island.flood<1.,"Storm rising")
			260:
				crest=_state()
				check(island.flood>.98 and board.surface.get_shader_parameter("january_flood")>.98 and island.hut.transform==hut,"Surge on the lowland, camp position unchanged")
			276:check(island.flood>0. and island.flood<.85,"Ebb after the peak")
			280:check(island.flood==0. and board.surface.get_shader_parameter("january_flood")==0.,"Water recedes")
			300:check(island.west.visible and island.wall.visible and island.wall.position==island.west.position,"Retaining wall at the western shipyard")
			324:check(_shown(island.officers)==0 and _shown(island.guards)==0 and island.hut.visible and island.fence.visible,"Officers leave in 1917")
			328:check(_shown(island.guards)>0 and _shown(island.officers)==0 and island.fence.visible,"Guard duty resumes in 1918")
			336:check(_shown(island.medical)==3 and island.hut.visible and island.hut.transform==hut and not island.fence.visible and _shown(island.guards+island.officers)==0,"Hospital staff at the same barrack, no guards or wire")
			348:check(_shown(island.medical)==0 and island.hut.visible and island.hut.scale.y<1.,"Barrack coming down in 1924")
			352:check(not island.hut.visible and not island.fence.visible,"No camp after demolition")
			372:check(not island.low_school.visible and island.upper_school.visible and island.upper_school.position==primary and _shown(island.pupils)>0,"New school on the earlier site")
			404:check(not board.precinct.active and not island.visible and now.y>20000.,"Regional flight releases village detail")
	print("Maximum shift per 0.25 s ",shift," log zoom ",step)
	check(continuous and local and step<.32 and shift<.29,"Same camera and terrain through 440 quarter seconds")
	check(drainage and board.water.x==1.,"Wieringermeer drainage complete on the shared clock")
	check(absf(board.year-1932.49)<.00001 and board.year>board.dates[4] and not app.work_playing and app.seek.get_parent().get_child(1).text=="1932","Stop after closure")
	_at_second(65.)
	check(_state()==crest,"Rewinding reproduces the surge and camera")
	_at_second(56.)
	check(_state()==saved,"Rewinding reproduces the camp and figures")
	app._orient(.83)
	check(eye.transform!=saved[1] and island.hut.transform==hut,"Orbit keeps the barrack registered")
	app._orient(0.)
	board.set_camera("urk",true,0.)
	check(eye.basis.z.y>.999 and island.hut.transform==hut,"Overhead view")
	board.set_camera("urk",false,0.)
	for id in app.EILAND_DATES:
		if id==app.PLAY_EILAND:continue
		await work_book(id)
		check(not app.work_playing and island.lesson and absf(board.year-app.EILAND_DATES[id])<.00001,"Menu date "+str(id))
		check(app.topic.text==island.story(board.year)[1] and app.intro.text==island.story(board.year)[2],"Side text "+str(id))
		if id==app.E_LOGIES:
			check(_shown(island.arrivals)==4 and not island.hut.visible,"Initial lodging from bookmark")
			for officer in island.arrivals:
				var at:Vector3=officer.position
				var crest_z:=167.+.1*(at.x-18.)
				check(at.x>18. and at.x<68. and absf(at.z-crest_z)<1. and absf(at.y-5.1)<.025,"Arrival stands on the 1903 quay")
		if id==app.E_BARAK:check(_state()==saved,"Direct camp bookmark reproduces playback")
	for i in app.EILAND_STOPS.size():
		app.bult_buttons[app.bult_buttons.keys()[i]].pressed.emit()
		check(absf(board.year-app.EILAND_DATES[app.EILAND_STOPS[i]])<.00001,"Shortcut "+str(i))
	await work_book(app.E_BARAK)
	app.layers.set_layer("habitation",false)
	check(not _draws(eye,island.hut) and not _draws(eye,island.fence) and not _draws(eye,island.guards[0]) and not _draws(eye,island.officers[0]) and _draws(eye,board.precinct.old_quays),"Hide camp while retaining quays")
	await work_book(app.E_VLOED)
	check(not _draws(eye,island.east) and not _draws(eye,island.west) and not _draws(eye,island.low_school) and not _draws(eye,island.wings) and not _draws(eye,island.hall) and island.flood>.98,"Storm remains with buildings hidden")
	app.layers.set_layer("habitation",true)
	check(_draws(eye,island.hut) and _draws(eye,island.hall) and _draws(eye,island.guards[0]),"Restore habitation")
	_at_second(110.)
	app._play()
	check(app.work_playing and board.year==1896. and island.lesson and board.water.x==0.,"Replay returns to 1896")
	await work_book(app.DORP_ZAAL)
	check(not island.lesson and board.dorp.lesson and not island.hut.visible and island.former.visible and not island.hall.visible,"Switch to earlier chapter")
	app._open_urk(1915.999,false)
	check(not island.lesson and island.hut.is_visible_in_tree() and island.hut.transform==hut and island.hall.visible,"Camp on ordinary timeline")
	app._open_urk(1919.35,false)
	check(island.hut.is_visible_in_tree() and not island.fence.visible and _shown(island.officers+island.guards)==0,"Hospital on ordinary timeline")
	await work_book(app.ROWING)
	check(not island.visible and not island.lesson and board.surface.get_shader_parameter("civic_sites")==Vector3.ZERO and board.surface.get_shader_parameter("january_flood")==0.,"Reset on prehistoric map")
	print("Eiland 06T: %d passed, %d failed"%[passed,failed])
	quit(0 if failed==0 else 1)
