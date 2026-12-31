extends "res://tests/test_landscape_05M.gd"
## Real GUI events and the main scene's normal clock. The two complete
## playthroughs below do not seek, change chapters or replace the scene.
func _complete_trip(above:bool)->void:
	var side:="top" if above else "tilt"
	if board.visible:board.set_camera("urk",above,0.)
	else:f.move_to("region",side,0.)
	app._orient(.54 if above else -.35)
	await flush()
	click(app.journey_button)
	var bearing:float=app.bearing
	var mesh=f.regional.ground.mesh
	var cam:Camera3D=f.regional.camera
	var canvas=app.canvas
	var pos:float=app.interface.slider.value
	var date:float=app.selected_date
	check(app.journey==app.Leg.ICE and app.moving_time and date==app._opening_year() and app.journey_button.text=="Stop reis","Explicit start, "+side)
	var visited:={}
	var ok:=true
	var order_ok:=true
	var view_ok:=true
	var labels_ok:=true
	var years:={}
	var crossing:=0
	var held:=0
	var steps:=0
	var zoom:=0.
	var move:=0.
	var interval:=.125
	while steps<35*60*8 and (app.moving_time or app.work_playing):
		var span:float=cam.size
		var place:Vector3=board.current
		var state:int=app.journey
		visited[state]=true
		app._process(interval)
		steps+=1
		ok=ok and canvas==app.canvas and (working() if board.visible else one_canvas()) and f.regional.ground.mesh==mesh and f.wide==board.screen and board.camera==cam and board.surface==f.regional.paint
		view_ok=view_ok and (board.overhead if board.visible else f.angle=="top")==above and app.bearing==bearing and board.bearing==bearing and f.regional.bearing==bearing
		order_ok=order_ok and app.selected_date>=date-.000001 and app.interface.slider.value>=pos-.000001
		if app.selected_date>=1903. and app.selected_date<=1936.:
			zoom=maxf(zoom,absf(log(cam.size/span)))
			move=maxf(move,place.distance_to(board.current)/span)
		date=app.selected_date
		pos=app.interface.slider.value
		if steps%16==0 and board.visible:labels_ok=labels_ok and work_fits()
		if app.episode_active and f.regional.focus>.67:years.ice=true
		if date>=-500. and date< -400. and f.regional.follow_passage:years.gap=true
		if date==1385. and f.local_part==1. and f.guided and f.church_trip:years.fort=true
		if date==1570. and f.local_part==1.:years.islet=true
		if date==1598. and f.local_part==1.:years.tower=true
		if app.crossing_time>=0.:
			crossing+=1
			ok=ok and board.picture.material!=null and board.year==1668. and f.close.year==1663. and app.interface.date_label.text=="1663 – 1668"
		if date>=1819. and date<1819.9 and board.precinct.new_quays.visible:years.dam=true
		if date==1832. and app.work_playing and board.touring and board.current==board.KERN:years.cadastre=true
		if date==board.dates[4] and board.current==board.NORTH:held+=1
		if floori(date)==1936 and board.current.y<1000.:years.dock=true
		if date>=1942. and date<1943. and board.current==board.ISLE:years.polder=true
		if date>=1968. and date<1969. and board.current==board.KETEL:years.bridge=true
		if date>1972.92 and date<1973. and board.current==board.NORTH_ROAD:years.road=true
	print(side," ticks ",steps," seconds ",steps*interval," landmarks ",years.keys()," dike hold ",held," blend ",crossing," max dike pan/span ",move," log size step ",zoom)
	check(ok and order_ok and visited.keys()==[1,2,3,4,5],"One continuous canvas and chronological dates and slider through all legs, "+side)
	check(view_ok and labels_ok,"Player angle survives every handover and the controls fit, "+side)
	check(years.size()==11,"Ice, passage, Sterkte, islet, tower, harbour, cadastre, Werkhaven, polder, Ketelbrug and A6, "+side)
	check(crossing==24 and board.picture.material==null and board.names.modulate.a==1.,"Three-second blend without a lingering overlay, "+side)
	check(held>=15 and zoom<.065 and move<.1,"Afsluitdijk closure on screen and gradual return to the port, "+side)
	check(app.journey==app.Leg.OFF and not app.work_playing and not board.touring and date==app.MODERN_DATE and app.interface.date_label.text=="Heden" and app.journey_button.text=="Hele reis","Stops at Heden and releases the guide, "+side)

# Short setups only for the separate interruption tests.
func _in_village(time:float)->void:
	if app.journey!=app.Leg.OFF:click(app.journey_button)
	click(app.journey_button)
	app.counter=app.Polar.FINAL
	app._process(.25)
	app.valley_clock=216.
	app._process(.25)
	app._process(.25)
	app.valley_clock=time
	app._process(0.)
	await flush()

# Model coordinates no longer advance one second per second of reading.
func _next_leg()->void:
	var leg:int=app.journey
	for i in 12:
		app._process(.125)
		if app.journey!=leg:return
	check(false,"Expected the next leg near the end of the current clock")

func _take_control()->void:
	click(app.play)
	app._process(.125)
	check(app.moving_time and app.journey==app.Leg.OFF,"Ordinary Afspelen stays independent")
	click(app.play)
	click(app.journey_button)
	var origin:float=app.selected_date
	app._process(.125)
	key(KEY_SPACE)
	var tick:float=app.counter
	_step(.2)
	check(tick==app.counter and app.selected_date>origin and not app.moving_time,"Space pauses early years between date ticks")
	key(KEY_SPACE)
	check(app.moving_time and tick==app.counter,"Space resumes the exact early clock")
	click(app.stage_buttons.till)
	check(app.journey==app.Leg.OFF and not app.moving_time and app.episode_active and app.episode.progress==.80,"Manual ice phase cancels automatic continuation")
	click(app.journey_button)
	await work_book(app.PLAY_PEAT)
	check(app.journey==app.Leg.OFF and app.moving_time and app.chapter_times==app.PEAT_TIMES,"Choosing a separate chapter keeps its normal stop")
	app._pause()
	app._orient(0.)
	await _in_village(269.8)
	drag(_at(580,250),_at(420,285))
	key(KEY_SPACE)
	var held:float=app.counter
	click(app.views.top)
	_step(1.5)
	check(f.guided and f.top==1. and _matches(60.) and _compass() and not app.moving_time and held==app.counter,"Drag and tilt independently while village playback is paused")
	key(KEY_SPACE)
	check(app.counter==held and app.journey==app.Leg.VILLAGE and app.moving_time,"Resume without rounding the village year")
	var box:Rect2=app.fine_year.get_global_rect()
	drag(box.get_center(),box.get_center()+Vector2(24,0))
	_step(.2)
	check(app.journey==app.Leg.OFF and not app.moving_time and app.selected_date!=roundf(held) and _matches(60.) and not f.guided,"Jaar op Urk takes over without rotating the map")
	await _in_village(269.8)
	click(app.route.sch)
	_step(4.)
	check(app.journey==app.Leg.OFF and f.area=="sch" and not f.guided and _matches(60.),"A geographic choice releases the long route")
	await _in_village(320.375)
	click(app.views.tilt)
	f.advance(.09)
	var pitch:float=f.top
	_next_leg()
	check(board.visible and not board.overhead and board.moving and absf(pitch-board.top)<.00001,"A tilt requested just before the handover continues on the new terrain")
	await flush()
	_step(.9)
	key(KEY_SPACE)
	var mix:float=app.crossing_time
	var old:Basis=f.close.camera.basis
	drag(_at(680,240),_at(600,280))
	click(app.angles[true])
	_step(1.6)
	check(not app.work_playing and mix==app.crossing_time and mix>0. and board.top==1. and f.close.camera.basis!=old and _matches(90.) and _compass(),"Both live cameras turn and tilt with a paused mix")
	key(KEY_SPACE)
	_step(.1)
	check(app.crossing_time>mix and app.work_playing,"Resume inside the mix")
	box=app.seek.get_global_rect()
	drag(box.get_center(),box.get_center()+Vector2(28,0))
	check(app.journey==app.Leg.OFF and app.on_bult and not app.work_playing and board.picture.material==null and board.names.modulate.a==1. and board.year>1668. and _matches(90.),"1668–1832 slider clears both blend layers immediately")
	await _in_village(320.375)
	_next_leg()
	app._process(.25)
	await flush()
	box=app.interface.slider.get_global_rect()
	drag(box.get_center(),box.get_center()-Vector2(168.,0.))
	_step(.25)
	check(app.journey==app.Leg.OFF and one_canvas() and app.selected_date<1350. and not app.work_playing and not app.moving_time and board.picture.material==null and _matches(90.),"Master slider exits the blend and keeps the bearing")
	await _in_village(320.375)
	_next_leg()
	for i in 12:app._process(.25)
	app.work_clock=app.LEAD-.125
	_next_leg()
	app.work_clock=11.6
	app._drive_works()
	await flush()
	click(app.journey_button)
	var date:float=app.selected_date
	click(app.angles[not board.overhead])
	_step(1.6)
	check(app.journey==app.Leg.OFF and not board.touring and not app.work_playing and board.current==board.NORTH and app.selected_date==date and app.topic.text=="De dijk is dicht","Stop reis holds the dike view through a tilt")
	click(app.play)
	_step(.05)
	check(app.journey==app.Leg.OFF and app.work_playing and board.current.y>50000. and board.held_view==Vector3.ZERO,"Ordinary playback eases out from the stopped view")
	click(app.play)
	await _in_village(320.375)
	_next_leg()
	for i in 12:app._process(.25)
	app.work_clock=app.LEAD-.125
	_next_leg()
	await flush()
	box=app.seek.get_global_rect()
	drag(box.get_center(),box.get_center()+Vector2(12.,0.))
	var stop:float=app.selected_date
	_step(.35)
	check(app.journey==app.Leg.OFF and not app.work_playing and board.year==stop and stop>1942. and stop<1970. and _matches(90.),"Modern short slider still selects the year on the local route")
	click(app.journey_button)
	_step(.5)
	click(app.journey_button)
	check(app.journey==app.Leg.OFF and not app.moving_time and not app.work_playing and app.selected_date< -190000. and _matches(90.),"Restart from a later year and stop on the ice map")

func _run()->void:
	root.size=Vector2i(1280,720)
	app=load(ProjectSettings.get_setting("application/run/main_scene")).instantiate()
	root.add_child(app)
	app.set_process(false)
	board=app.board
	f=app.field
	dikes=board.embankments
	await flush()
	check(one_canvas() and not app.moving_time and not app.work_playing and not app.resume_view.visible and not app.journey_button.button_pressed and not app.book.get_global_rect().intersects(app.journey_button.get_global_rect()),"F5 opens on a stationary, interactive map")
	await _take_control()
	for above in [false,true]:await _complete_trip(above)
	print("Landschap 05W: %d passed, %d failed"%[passed,failed])
	quit(0 if failed==0 else 1)
