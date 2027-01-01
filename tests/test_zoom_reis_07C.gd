extends "res://tests/test_tijdschuif_07C.gd"
## Mouse-wheel and slider input on the live map must never change playback mode.
func _wheel(direction:int)->void:
	var p:=_at(480.,270.)
	_motion(p,p,false)
	for down in [true,false]:
		var event:=InputEventMouseButton.new()
		event.position=p
		event.global_position=p
		event.button_index=direction
		event.pressed=down
		root.push_input(event,true)

func _run()->void:
	root.size=Vector2i(1280,720)
	app=load(ProjectSettings.get_setting("application/run/main_scene")).instantiate()
	root.add_child(app)
	app.set_process(false)
	board=app.board
	f=app.field
	dikes=board.embankments
	await flush()
	click(app.journey_button)
	_step(.5)
	_wheel(MOUSE_BUTTON_WHEEL_UP)
	_step(.5)
	check(app.journey==app.Leg.ICE and app.moving_time and app.elapsed_label.is_visible_in_tree() and is_equal_approx(app.travel_seconds,1.),"Wheel keeps the opening clock even where the ice map cannot zoom")
	app._seek_trip(app._ijsduur+app.reis.keulen_start+5.)
	click(app.play)
	await flush()
	_wheel(MOUSE_BUTTON_WHEEL_UP)
	_step(1.25)
	check(app.journey==app.Leg.LAKES and app.selected_date==1225. and app.topic.text=="Vertrek uit Keulen" and app.moving_time and app.keulen.visible,"Zoom stays with the traveller in 1225")
	check(f.depth>0. and app.replay_row.visible,"The wheel changes the view without losing the travel clock")
	click(app.play)
	var time:float=app.travel_seconds
	await flush()
	var box:Rect2=app.gauge.get_global_rect()
	var grip:float=app.gauge.get_theme_icon("grabber").get_width()
	var start:=box.position+Vector2(.5*grip,.5*box.size.y)
	var span:=Vector2.RIGHT*(box.size.x-grip)
	drag(start+span*app.gauge.ratio,start+span*.32)
	_step(.5)
	check(app.journey==app.Leg.LAKES and not app.moving_time and app.travel_seconds==time and absf(f.depth-.32)<.03,"Slider changes only the view while paused")
	click(app.play)
	_step(.5)
	check(app.journey!=app.Leg.OFF and app.travel_seconds>time and absf(f.depth-.32)<.03,"Resume preserves zoom within this scene")
	for i in 50:app._process(.25)
	check(app.topic.text=="Bezoek uit Keulen" and app.selected_date==1225. and f.goal_depth==0. and app.moving_time and not app.keulen.visible and f.regional.voyage.inspect,"Arrival restores the itinerary view")
	click(app.journey_button)
	check(app.journey==app.Leg.OFF and not app.moving_time,"Explicit Stop still exits")
	await work_book(app.KORT_OVERZICHT)
	_wheel(MOUSE_BUTTON_WHEEL_DOWN)
	_step(.5)
	check(app.journey==app.Leg.OFF and app.moving_time,"Ordinary playback is independent")
	print("Zoom 07C: %d passed, %d failed"%[passed,failed])
	quit(1 if failed else 0)
