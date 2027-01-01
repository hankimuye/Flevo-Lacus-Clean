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
	var overflow:={}
	var years:={}
	var crossing:=0
	var held:=0
	var steps:=0
	var mix_ok:=true
	var previous_mix:=-1.
	var previous_shot:=-1
	var sequence:=true
	var interval:=.25
	while steps<85*60*4 and (app.moving_time or app.work_playing):
		var state:int=app.journey
		visited[state]=true
		app._process(interval)
		steps+=1
		ok=ok and canvas==app.canvas and (working() if board.visible else one_canvas()) and f.regional.ground.mesh==mesh and f.wide==board.screen and board.camera==cam and board.surface==f.regional.paint
		view_ok=view_ok and (board.overhead if board.visible else f.angle=="top")==above and app.bearing==bearing and board.bearing==bearing and f.regional.bearing==bearing
		if order_ok and (not _story_order(previous_shot,date) or app.interface.slider.value<pos-.000001):
			print("Backwards at ",date," to ",app.selected_date," slider ",pos," to ",app.interface.slider.value)
			order_ok=false
		if app.beeld>=0 and previous_shot!=app.beeld:
			sequence=sequence and app.beeld==previous_shot+1
			previous_shot=app.beeld
		date=app.selected_date
		pos=app.interface.slider.value
		if steps%16==0 and board.visible and not overflow.has(app.topic.text) and not work_fits():
			overflow[app.topic.text]=date
			print("Layout at ",date," ",app.topic.text," ends at ",app.fine.get_rect().end.y)
		if app.episode_active and f.regional.focus>.67:years.ice=true
		if date>=-399. and date< -209. and f.regional.travel.inspect:years.gap=true
		if date==1225. and f.regional.voyage.landing.is_visible_in_tree():years.cologne=true
		if f.local_part==1. and f.guided and f.church_trip:
			if date==1385. and f.village.keep.is_visible_in_tree():years.fort=true
			if date>=1570. and date<1585. and f.village.boat.is_visible_in_tree():years.islet=true
			if date==1598. and f.village.nave.is_visible_in_tree() and not f.village.tower.visible:years.tower=true
			if date>=1629. and date<1644. and f.islet.active and f.village.successor.is_visible_in_tree():years.remnant=true
		if app.crossing_time>=0.:
			crossing+=1
			mix_ok=mix_ok and board.picture.material!=null and board.year>=1617.68 and board.year<1617.99 and f.close.year==1617. and app.interface.date_label.text=="1617"
			mix_ok=mix_ok and app.crossing_time>previous_mix and app.crossing_time<app.CROSSING
			if not mix_ok:print("Crossing time ",app.crossing_time," years ",board.year," / ",f.close.year," label ",app.interface.date_label.text)
			previous_mix=app.crossing_time
		if date>=1819. and date<1819.9 and board.precinct.new_quays.is_visible_in_tree():years.dam=true
		if date>=1832. and date<1834. and app.work_playing and board.fish.lesson and board.precinct.active:years.cadastre=true
		if date>=board.dates[4] and date<1932.49 and board.current==board.NORTH and complete("afsluitdijk"):held+=1
		if floori(date)==1936 and board.current.y<1000. and board.polder.lesson:years.dock=true
		if date>=1942. and date<1943. and board.mode=="polder" and board.current.y>30000. and board.water.y==1.:years.polder=true
		if date>=1968. and date<1971. and board.current==board.KETEL and board.bridges.ketel.is_visible_in_tree():years.bridge=true
		if date>1972.92 and date<1973.6 and board.current==board.NORTH_ROAD and board.lanes.active and board.surface.get_shader_parameter("route_year")>=1972.92:years.road=true
		if date==1975. and board.zee.kotter.is_visible_in_tree():years.cutter=true
	print(side," ticks ",steps," seconds ",steps*interval," landmarks ",years.keys()," dike hold ",held," blend ",crossing)
	check(ok and visited.keys()==[1,2,3,4,5],"One continuous canvas through all legs, "+side)
	check(order_ok,"Only marked cuts back in time, slider moves forward, "+side)
	check(sequence and previous_shot==app.reis.shots.size()-1,"All shots play in order without skips, "+side)
	check(view_ok,"Player angle survives every handover, "+side)
	check(overflow.is_empty(),"Captions and controls fit, "+side)
	check(years.size()==14,"Ice, passage, Cologne, Sterkte, islet, tower, remnant, harbour, cadastre, Werkhaven, polder, Ketelbrug, A6 and beam trawler, "+side)
	check(mix_ok and crossing==roundi(app.CROSSING/interval) and board.picture.material==null and board.names.modulate.a==1.,"Three-second blend in 1617 without a lingering overlay, "+side)
	check(held*interval>=12.,"Afsluitdijk closure stays visible long enough to read, "+side)
	check(app.journey==app.Leg.OFF and not app.work_playing and not board.touring and date==app.MODERN_DATE and app.interface.date_label.text=="2040" and board.morgen.lesson and board.morgen.year==2040. and app.journey_button.text=="Hele reis","Stops at the 2040 scenario and releases the guide, "+side)

# Take a position from the production itinerary for the interruption
# tests only. The two complete journeys never call this helper.
func _time_at(year:float)->float:
	for shot in app.reis.shots:
		if year>=shot.start and year<shot.finish:
			if year==shot.start:return shot.at
			# Some local animations use a non-linear calendar.
			var lo:=0.
			var hi:=1.
			for i in 28:
				var mid:=(lo+hi)*.5
				if app._shot_year(shot,mid)<year:lo=mid
				else:hi=mid
			return shot.at+hi*shot.seconds
	check(false,"Missing journey date "+str(year))
	return -1.

func _start_at(year:float,offset:=0.)->void:
	if app.journey!=app.Leg.OFF:click(app.journey_button)
	click(app.journey_button)
	app._render_tour(_time_at(year)+offset)
	await flush()

func _handover()->void:
	await _start_at(1617.68,-.10)
	app._process(.25)
	await flush()
	check(board.visible and app.crossing_time>=0.,"Entered the 1617 blend on the running clock")

func _drag_works()->void:
	await _start_at(1832.)
	var box:Rect2=app.seek.get_global_rect()
	var grip:float=app.seek.get_theme_icon("grabber").get_width()
	var start:=box.position+Vector2(.5*grip,box.size.y*.5)
	var span:=Vector2.RIGHT*(box.size.x-grip)
	var p:Vector2=start+span*app.seek.ratio
	button_event(p,true)
	for year:float in [1856.,1870.,1920.,1955.]:
		var ratio:=inverse_lerp(_time_at(1617.68),app.reis.duration,_time_at(year))
		var target:=start+span*ratio
		_motion(p,target,true)
		await flush()
		check(not app.work_playing and absf(app.selected_date-year)<.25 and absf(app.seek.ratio-ratio)<.001,"Drag keeps the local time scale through "+str(int(year)))
		p=target
	button_event(p,false)
	var stop:float=app.selected_date
	_step(.35)
	check(app.journey==app.Leg.MODERN and app.work_playing and board.year>stop and absf(stop-1955.)<.25 and _matches(90.),"Releasing the local slider resumes at the selected year and bearing")
	click(app.journey_button)

func _take_control()->void:
	await work_book(app.KORT_OVERZICHT)
	app._process(.125)
	check(app.moving_time and app.journey==app.Leg.OFF,"Explicit overview stays independent")
	click(app.atlas_button)
	click(app.play)
	check(app.journey==app.Leg.ICE,"Main Play starts the complete itinerary")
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
	await _start_at(1573.5)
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
	check(app.journey!=app.Leg.OFF and not app.moving_time and not app.work_playing and app.selected_date!=roundf(held) and _matches(60.),"Jaar op Urk preserves a paused journey and the bearing")
	await _start_at(1573.5)
	click(app.route.sch)
	_step(4.)
	check(app.journey==app.Leg.OFF and f.area=="sch" and not f.guided and _matches(60.),"A geographic choice releases the long route")
	await _start_at(1617.68,-.10)
	click(app.views.tilt)
	f.advance(.09)
	var pitch:float=f.top
	app._process(.25)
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
	check(app.journey!=app.Leg.OFF and app.work_playing and board.picture.material==null and board.names.modulate.a==1. and board.year>1618. and _matches(90.),"Local slider clears both blend layers immediately")
	await _handover()
	box=app.interface.slider.get_global_rect()
	drag(box.get_center(),box.position+Vector2(box.size.x*.25,box.size.y*.5))
	_step(.25)
	check(app.journey==app.Leg.LAKES and one_canvas() and app.selected_date<1350. and not app.work_playing and app.moving_time and board.picture.material==null and _matches(90.),"Master slider exits the blend and keeps the bearing")
	await _start_at(1932.44)
	check(board.current==board.NORTH and complete("afsluitdijk"),"Afsluitdijk is closed in its own shot")
	click(app.journey_button)
	var date:float=app.selected_date
	click(app.angles[not board.overhead])
	_step(1.6)
	check(app.journey==app.Leg.OFF and not board.touring and not app.work_playing and board.current==board.NORTH and app.selected_date==date and app.topic.text=="De dijk is dicht","Stop reis holds the dike view through a tilt")
	click(app.play)
	_step(.05)
	check(app.journey==app.Leg.OFF and app.work_playing and board.current.y>50000. and board.held_view==Vector3.ZERO,"Ordinary playback eases out from the stopped view")
	click(app.play)
	await _drag_works()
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
