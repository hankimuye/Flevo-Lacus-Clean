extends "res://tests/test_landscape_05W.gd"
## Exercise drag events, including the first click before drag_started and
## the interval between a seek and the first ten seconds of fresh history.

func _drag_to(control:HSlider,ratio:float)->void:
	var rect:=control.get_global_rect()
	var grip:float=control.get_theme_icon("grabber").get_width()
	var start:=rect.position+Vector2(.5*grip,rect.size.y*.5)
	var span:=Vector2.RIGHT*(rect.size.x-grip)
	var p:Vector2=start+span*control.ratio
	var target:=start+span*ratio
	button_event(p,true)
	_motion(p,target,true)
	_step(.05)
	check(not app.moving_time and not app.work_playing,"Clock waits for release")
	button_event(target,false)
	_step(.25)
	await flush(1)

func _master(seconds:float,large:=false)->void:
	var control:HSlider=app.presentation.slider if large else app.interface.slider
	await _drag_to(control,seconds/(app._ijsduur+app.reis.duration))
	check(absf(app.travel_seconds-seconds)<1.,"Guide clock at "+str(seconds))

func _shot(title:String)->float:
	for shot in app.reis.shots:
		if shot.copy[1]==title:return shot.at
	check(false,"Missing stop "+title)
	return 0.

func _run()->void:
	root.size=Vector2i(1280,720)
	app=load(ProjectSettings.get_setting("application/run/main_scene")).instantiate()
	root.add_child(app)
	app.set_process(false)
	board=app.board
	f=app.field
	dikes=board.embankments
	await flush()
	await _start_at(1981.)
	var at:=_shot("Twee netten over de bodem")+5.
	await _drag_to(app.seek,inverse_lerp(app._kaart_start,app.reis.duration,at))
	check(app.journey==app.Leg.MODERN and app.work_playing and board.zee.lesson and app.topic.text=="Twee netten over de bodem","The trawler survives release at 1975")
	var phase:float=board.zee.seconds
	_step(.5)
	check(board.zee.seconds>phase and app.selected_date==1975.,"Motion continues inside a held year")
	click(app.play)
	await _master(app._ijsduur+_shot("Aan land bij de hof")+6.)
	check(not app.moving_time and app.journey==app.Leg.LAKES and f.regional.voyage.inspect and app.topic.text=="Aan land bij de hof","A paused journey remains paused in 1225")
	var time:float=app.travel_seconds
	click(app.rewind_button)
	check(absf(app.travel_seconds-time+10.)<.01 and app.topic.text=="Bezoek uit Keulen" and not app.moving_time,"Ten seconds back works immediately after dragging")
	click(app.play)
	_step(.5)
	check(app.moving_time and f.regional.voyage.inspect and app.travel_seconds>time-10.,"Playback returns to the visit, not the overview")
	await _master(app._ijsduur+_shot("Van Sudergo naar Westergo")+3.)
	check(app.gewesten.page=="westergo" and app.moving_time and not app.gewesten.labels.has("Sudergo"),"Seek to the later Westergo map")
	await _master(app._ijsduur+_shot("De drie Friese gouwen")+3.)
	check(app.gewesten.page=="gouwen" and app.gewesten.labels.has("Sudergo") and app.moving_time,"Reverse drag restores all three gouwen and playback")
	await _master(315.)
	check(not app.gewesten.visible,"No regional labels left over the mammoths")
	check(app.journey==app.Leg.ICE and app.moving_time and app.topic.text=="Mammoeten en rendieren" and "mammoetbotten" in app.intro.text,"Back across the ice age boundary")
	await _master(60.)
	check(app.episode_active and app.moving_time and app.journey==app.Leg.ICE and "morene" in app.intro.text,"Seek into an undated ice phase")
	await _master(app._ijsduur+_shot("Urch in de oorkonde")+3.)
	check(not app.episode_active and app.moving_time and app._kaartje=="otto" and app.selected_date==966.,"Jump ahead to the charter")
	app.presentation.toggle()
	await flush()
	await _master(app._ijsduur+_shot("Gemaal Vissering")+4.,true)
	check(board.visible and app.work_playing and board.polder.pompseconden>0. and app.topic.text=="Gemaal Vissering","Shared large view retains the pump")
	app.presentation.toggle()
	await flush()
	await _master(314.)
	check(app.journey==app.Leg.ICE and not board.visible and app.moving_time and app.topic.text=="Mammoeten en rendieren","Back from the engineering map to Doggerland")
	click(app.journey_button)
	app.pick_year(1981.)
	click(app.play)
	await flush()
	await _drag_to(app.interface.slider,app.position_for_date(1941.)/app.interface.slider.max_value)
	check(app.journey==app.Leg.OFF and app.work_playing and app.selected_date>=1941. and app.selected_date<1942.,"Ordinary overview resumes after a pending year")
	click(app.play)
	await _drag_to(app.seek,.4)
	check(not app.work_playing and not app.moving_time and app.journey==app.Leg.OFF,"Ordinary paused overview is still paused")
	print("Tijdschuif 07C: %d passed, %d failed"%[passed,failed])
	quit(1 if failed else 0)
