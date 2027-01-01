extends "res://tests/test_tijdschuif_07C.gd"
## Verify the temporary speed with ordinary UI events and slow frames. This
## is separate from the real-time caption and chronology regression suite.
func _fast_seek(seconds:float)->void:
	await _drag_to(app.interface.slider,seconds/(app._ijsduur+app.reis.duration))
	# _drag_to runs a quarter second after release. At 4× that adds
	# exactly one second of journey time before this assertion.
	check(absf(app.travel_seconds-(seconds+1.))<.1,"Seek and resume at 4× near "+str(seconds)+", observed "+str(app.travel_seconds))

func _run()->void:
	root.size=Vector2i(1280,720)
	app=load(ProjectSettings.get_setting("application/run/main_scene")).instantiate()
	root.add_child(app)
	app.set_process(false)
	board=app.board
	f=app.field
	dikes=board.embankments
	await flush()
	check(app.speed==1. and app.speed_buttons[1.].button_pressed,"Normal speed at startup")
	click(app.journey_button)
	await flush()
	for dim in [Vector2i(1024,768),Vector2i(1536,720),Vector2i(1280,720)]:
		root.size=dim
		await flush()
		var frame:Rect2=app.tempo_row.get_parent().get_global_rect().grow(.5)
		var fits:=true
		for btn:Button in app.speed_buttons.values():
			fits=fits and btn.is_visible_in_tree() and frame.encloses(btn.get_global_rect())
		check(fits,"All speeds fit at "+str(dim))
		click(app.speed_buttons[4.])
		check(app.speed==4. and app.speed_buttons[4.].button_pressed and not app.speed_buttons[1.].button_pressed,"Select 4× at "+str(dim))
		click(app.speed_buttons[1.])
		check(app.speed==1. and not app.speed_buttons[4.].button_pressed,"Restore 1× at "+str(dim))
	click(app.speed_buttons[4.])
	for i in 12:app._process(.25)
	check(app.travel_seconds==12. and app.elapsed_label.text=="00:12","Three seconds at 4× advance the original clock by twelve seconds")
	click(app.play)
	click(app.rewind_button)
	app._process(.25)
	check(not app.moving_time and app.travel_seconds==2. and app.speed==4.,"Paused ten-second replay uses normal journey seconds")
	click(app.play)
	await _fast_seek(app._ijsduur+_shot("Aan land bij de hof")+3.)
	var t:float=app.travel_seconds
	var phase:float=f.regional.voyage.seconds
	app._process(.25)
	check(app.moving_time and f.regional.voyage.seconds>phase and absf(app.travel_seconds-t-1.)<.001,"The Cologne visit resumes after dragging at 4×")
	click(app.speed_buttons[1.])
	t=app.travel_seconds
	app._process(.25)
	check(absf(app.travel_seconds-t-.25)<.001 and app.topic.text=="Aan land bij de hof","Return to normal within the same shot")
	click(app.speed_buttons[4.])
	await _fast_seek(app._ijsduur+_shot("Gemaal Vissering")+2.)
	t=app.travel_seconds
	var pump:float=board.polder.pompseconden
	app._process(.25)
	check(app.work_playing and absf(app.travel_seconds-t-1.)<.001 and absf(board.polder.pompseconden-pump-1.)<.001,"Pumping animation and clock agree at 4×")
	print("Tempo 07C: %d passed, %d failed"%[passed,failed])
	quit(1 if failed else 0)
