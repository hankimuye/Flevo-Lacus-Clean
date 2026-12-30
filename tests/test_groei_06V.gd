extends "res://tests/test_polder_06U.gd"
## Run the real app. Check the shared geography and scrubbing, not just the
## new stand-alone meshes. The old chapter's helper reads the shader dates.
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
	dikes=board.embankments
	var fish=chapter.fish
	var earth:Mesh=board.region.ground.mesh
	var u=board.polder
	var town=board.eiland
	check(not chapter.lesson and not chapter.visible,"Hidden at start")
	await work_book(app.E_SCHOOL)
	check(town.low_school.visible and town.low_school.basis.z.normalized().dot(Vector3.BACK)<-.9,"Older school turned 180 degrees")
	check(_shown(town.pupils)>0,"Pupils in front of the early school")
	app._orient(0.)
	await work_book(app.PLAY_POLDER)
	_jump(42.)
	check(absf(board.bearing+1.5)<.0001,"Automatic view opens across the plank")
	app._orient(.53)
	_jump(42.3)
	check(absf(board.bearing-.53)<.0001,"Player bearing immediately overrides the turn")
	app._orient(0.)
	await work_book(app.U_GRIJP)
	check(u.crane.position.x<u.gap.x and absf(u.shut.position.x-u.gap.x)<.01,"Crane west of gap and closed grab above the dike")
	await work_book(app.U_VAST)
	var visitors=u.greeting.pair
	check(u.greeting.plank.is_visible_in_tree() and visitors[0].hand.global_position.distance_to(visitors[1].hand.global_position)<.16,"Mayors meet over the plank")
	check(app.interface.date_label.text=="3 oktober 1939","Handshake date")
	await work_book(app.U_LUCHT)
	check(app.interface.date_label.text=="17 december 1942" and _shown(u.planes)==3 and u.dusk>.98,"Lancasters in the dark")
	var p:Vector3=u.planes[1].position
	_jump(86.6)
	check(u.planes[1].position.x>p.x+80.,"Aircraft travel east")
	_jump(86.3)
	check(u.planes[1].position.is_equal_approx(p),"Flight rewinds")
	await work_book(app.U_RAZZIA)
	check(u.dusk==0. and _shown(u.planes)==0 and board.picture.self_modulate==Color.WHITE,"Daylight restored")
	var entrance:=true
	for man in u.men:
		if town.upper_school.to_local(man.global_position).z>=-10.:entrance=false
	check(town.upper_school.basis.z.normalized().dot(Vector3.BACK)<-.9 and entrance and _shown(u.men)>0,"School and assembly share the turned entrance")
	await work_book(app.U_EIND)
	app._orient(0.)
	var handover:=eye.transform
	var span:=eye.size
	await work_book(app.PLAY_GROEI)
	check(app.on_bult and app.presentation.active and app.work_playing and chapter.lesson and not u.lesson,"Separate optional playback")
	check(eye.transform.is_equal_approx(handover) and is_equal_approx(eye.size,span),"Matching view in 1945")
	var size:=0.
	var delta_pos:=0.
	var keep:=true
	var shown:=_growth()
	var sample:={}
	var years:=[]
	var hulls:=true
	var homes:Mesh=board.precinct.town.mesh
	for i in range(1,441):
		var prev:Vector3=board.current
		var prev_year:float=board.year
		app._process(.25)
		var now:Vector3=board.current
		var count:=_growth()
		keep=keep and count>=shown and board.year>prev_year and board.precinct.town_size>.99 and board.water.y==1.
		keep=keep and board.region.ground.mesh==earth and eye==board.camera and board.precinct.town.mesh==homes
		keep=keep and eye.transform.is_finite() and board.picture.self_modulate==Color.WHITE
		shown=count
		size=maxf(size,absf(log(now.y/prev.y)))
		delta_pos=maxf(delta_pos,Vector2(now.x-prev.x,now.z-prev.z).length()/prev.y)
		if i in [28,72,104,136,164,200,236,264,292,316,336,368,392,420,440]:
			years.append([floori(board.year),count])
			sample[i]=[eye.transform,eye.size,count,fish.inland.visible,fish.quay.visible,_shown(fish.cutters),_shown(fish.freight)]
		if i%4==0:
			var stage=board.precinct.stages[int(board.precinct.phase_pair.x)]
			hulls=hulls and _clear_water(fish.cutters,stage,3.) and _clear_water(fish.lake,stage,2.)
		match i:
			28:check(fish.east.visible and not fish.quay.visible and _shown(fish.lake)>0,"Oosthavenkade")
			144:check(fish.quay.visible and not fish.east.visible and _shown(fish.cutters)>0,"Schipperkade and flatfish fleet")
			200:check(fish.wing.visible and not fish.apron.visible and _shown(fish.cutters)>8,"Extension and larger vessels")
			264:check(fish.apron.visible and _shown(fish.freight)==4 and not fish.inland.visible,"Loading apron")
			368:check(fish.inland.visible and fish.quay.visible and _shown(fish.freight)==6 and fish.crates[4].visible and fish.crates[7].visible,"Lake fish and North Sea fish handled at separate sites")
			420:check(fish.crates[10].visible and not fish.quay.visible,"Later inland and harbour sales stay distinct")
	print("Completed growth symbols, including industrial sites ",years)
	print("Camera steps ",size," / ",delta_pos)
	check(keep,"Same terrain, town, water and camera across 440 steps")
	check(hulls,"New mooring centres clear dikes and harbour walls")
	check(size<.32 and delta_pos<.29,"Continuous quarter-second camera limits")
	check(not app.work_playing and absf(board.year-2005.96)<.00001 and shown>4200,"Stop at the final panorama")
	for i in [420,392,368,336,316,292,264,236,200,164,136,104,72,28]:
		_jump(i*.25)
		check(sample[i]==[eye.transform,eye.size,_growth(),fish.inland.visible,fish.quay.visible,_shown(fish.cutters),_shown(fish.freight)],"Rewind "+str(i*.25))
	for id in app.GROEI_DATES:
		if id==app.PLAY_GROEI:continue
		await work_book(id)
		check(not app.work_playing and chapter.lesson and absf(board.year-app.GROEI_DATES[id])<.00001,"Menu date "+str(id))
		check(app.topic.text==chapter.story(board.year)[1] and app.intro.text==chapter.story(board.year)[2],"Period text "+str(id))
	for i in app.GROEI_STOPS.size():
		app.bult_buttons[app.bult_buttons.keys()[i]].pressed.emit()
		check(absf(board.year-app.GROEI_DATES[app.GROEI_STOPS[i]])<.00001,"Shortcut "+str(i))
	await work_book(app.V_WAL)
	var pos:Transform3D=fish.inland.transform
	app._orient(-.44)
	board.set_camera("urk",true,0.)
	check(eye.basis.z.y>.999 and fish.inland.transform==pos,"Overhead and orbit leave Westwal fixed")
	app.layers.set_layer("habitation",false)
	check(not _draws(eye,fish.inland) and not _draws(eye,board.precinct.town),"Habitation filter hides industry and town")
	app.layers.set_layer("habitation",true)
	check(_draws(eye,fish.inland) and _draws(eye,board.precinct.town),"Restore the built environment")
	_jump(110.)
	app._play()
	check(app.work_playing and absf(board.year-1945.34)<.00001 and not fish.is_visible_in_tree(),"Replay from 1945")
	await work_book(app.ROWING)
	check(not chapter.visible and not chapter.lesson and not u.lesson and not u.visible,"Back to prehistory")
	print("Groei 06V: %d passed, %d failed"%[passed,failed])
	quit(0 if failed==0 else 1)
