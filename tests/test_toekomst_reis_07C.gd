extends "res://tests/test_tijdschuif_07C.gd"
## Verify the automatic handover to the scenario, in both directions.
## The source map stays on its latest measured year throughout.
func _run()->void:
	root.size=Vector2i(1280,720)
	app=load(ProjectSettings.get_setting("application/run/main_scene")).instantiate()
	root.add_child(app)
	app.set_process(false)
	board=app.board
	f=app.field
	dikes=board.embankments
	await flush()
	var p=app.presentation
	var future=board.morgen
	var endpoint:Label=app.interface.endpoint_row.get_child(-1)
	var camera=board.camera
	click(app.play)
	check(app.journey==app.Leg.ICE and endpoint.text=="2040","Opening Play includes the final scenario")
	var start:float=app._ijsduur+app.reis.toekomst_start
	app._seek_trip(start-4.)
	click(app.play)
	await flush()
	check(board.mode=="wijken" and future.haven==null and not future.lesson,"The last present-day view precedes the scenario")
	var eye:Vector3=board.current
	for i in 16:app._process(.25)
	await flush()
	check(future.lesson and future.is_visible_in_tree() and app.work_playing and app.journey==app.Leg.MODERN,"The scenario starts without a click")
	check(board.current.distance_to(eye)<.01 and board.camera==camera,"The camera continues from the last town view")
	check(app.interface.date_label.text=="2027" and app.evidence.text=="TOEKOMSTBEELD" and app.topic.text=="Urk na 2027","Plans are distinct from present-day observations")
	click(app.presentation.expand)
	await flush()
	check(p.active and p.era.text=="Toekomstbeeld" and p.slider.visible and not p.scenario.visible,"Expanded view keeps the full journey slider and scenario label")
	for i in 20:app._process(.25)
	key(KEY_SPACE)
	var paused:float=future.seconds
	app._process(.25)
	check(not app.work_playing and paused==future.seconds and paused>0.,"Pause freezes the scenario")
	app._rewind()
	_step(.05)
	check(app.journey==app.Leg.MODERN and not app.work_playing and not future.lesson and board.mode!="urk","Ten seconds back crosses the boundary into the present")
	key(KEY_SPACE)
	await _master(start+70.,true)
	check(future.lesson and app.work_playing and p.slider.visible and not p.scenario.visible,"Seeking forward in the full-screen journey resumes the scenario")
	await _master(start-10.,true)
	check(not future.lesson and not future.visible and is_zero_approx(board.surface.get_shader_parameter("spui_age")),"Backward drag removes the proposed works")
	await _master(start+36.,true)
	p.toggle()
	await flush()
	for i in app.FUTURE_STOPS.size():
		var id:int=app.FUTURE_STOPS[i]
		var button:Button=app.bult_buttons[app.bult_buttons.keys()[i]]
		click(button)
		check(app.journey==app.Leg.MODERN and not app.work_playing and absf(future.seconds-app.FUTURE_SEC[id])<.001,"Scenario button keeps its position on the full journey "+str(id))
	app._seek_trip(start-.25)
	click(app.play)
	var titles:=[]
	var steady:=true
	var fits:=true
	var previous:=2027.
	var time:float=app.interface.slider.value
	var local_time:float=app.seek.value
	var count:=0
	while app.work_playing and count<1600:
		count+=1
		app._process(.25)
		if not app.work_playing:break
		if app.topic.text not in titles:
			titles.append(app.topic.text)
			await flush(1)
			fits=fits and text_fits() and app.evidence.text=="TOEKOMSTBEELD"
		steady=steady and app.interface.slider.value>=time and app.seek.value>=local_time and future.year>=previous
		steady=steady and board.year==app.MODERN_DATE and app.selected_date==app.MODERN_DATE
		steady=steady and app.interface.date_label.text==str(floori(future.year)) and future.is_visible_in_tree()
		previous=future.year
		time=app.interface.slider.value
		local_time=app.seek.value
	check(steady and fits and titles.size()==12,"All twelve captions fit and the scenario clock advances over the unchanged base map")
	check(app.journey==app.Leg.OFF and not app.work_playing and app.on_bult and app.travel_seconds==app._reisduur(),"The journey stops after the finale")
	check(app.interface.date_label.text=="2040" and future.lesson and future.year==2040. and future.seconds==110. and future.ring.size()>300,"The 1924/2040 comparison stays on screen")
	check(endpoint.text=="Heden" and app.future_button.is_visible_in_tree(),"The atlas returns to its regular endpoints")
	check(app.seek.get_parent().get_child(0).text=="2027" and app.seek.value==app.seek.max_value,"The short slider now explores 2027–2040")
	click(app.play)
	_step(.25)
	check(app.work_playing and future.seconds<1. and future.lesson and app.journey==app.Leg.OFF,"Play after the finale replays just the scenario")
	click(app.future_button)
	await flush()
	check(not future.lesson and not future.visible and not app.on_bult and not app.work_playing and app.interface.date_label.text=="Heden","Back to today clears the plans")
	click(app.journey_button)
	app._seek_trip(start+30.)
	click(app.future_button)
	await flush()
	check(app.journey==app.Leg.OFF and not future.lesson and app.interface.date_label.text=="Heden","Return to today also works during the journey")
	print("Toekomst reis 07C: %d passed, %d failed"%[passed,failed])
	quit(1 if failed else 0)
