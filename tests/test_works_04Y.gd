extends "res://tests/test_coast_04X.gd"
## F5 viewer workflow. Use actual viewport input for buttons, keys and drags.
## Headless verifies scene, geometry and shader inputs, not rendered pixels.
var board
var dikes
var nop_beds:=PackedFloat32Array()

# Only the first tick of an explicitly dated parallel story may go back.
func _story_order(previous:int,date:float)->bool:
	if app.selected_date>=date-.000001:return true
	if app.beeld<0 or app.beeld!=previous+1 or app.journey==app.Leg.OFF:return false
	var shot=app.reis.shots[app.beeld]
	return shot.terugblik and date-app.selected_date<=6. and app.selected_date>=shot.start and app.evidence.text=="INTUSSEN · "+str(floori(shot.start))

func working()->bool:
	return app.canvas.is_visible_in_tree() and board.is_visible_in_tree() and not f.visible and not f.active and not app.espelo_inset.visible and not app.east_panel.visible and app.regional_active and not app.source_choice.visible and app.guide.visible

func at_stage(i:int)->bool:
	return working() and absf(app.regional_position-25.-i)<.000001 and absf(app.interface.slider.value-25.-i)<.001 and absf(app.selected_date-board.dates[i])<.000001 and board.year==app.selected_date and dikes.year==board.year

func work_fits()->bool:
	var rect:Rect2=board.get_global_rect()
	var inside:=root.get_visible_rect()
	var row:Rect2=app.date_controls.get_global_rect()
	return text_fits() and app.fine.get_rect().end.y<394. and inside.encloses(rect) and inside.encloses(row) and not row.intersects(app.interface.date_label.get_global_rect()) and not rect.intersects(app.old_bar.get_global_rect()) and rect.encloses(app.seek.get_global_rect()) and rect.encloses(app.angles[true].get_global_rect()) and rect.encloses(app.lenses.follow.get_global_rect())

func measure_beds()->void:
	var info:Dictionary=app.regional_engineering.manifest
	var owner:=FileAccess.get_file_as_bytes("res://data_regional_engineering/"+str(info.owner.name))
	var bed:=FileAccess.get_file_as_bytes("res://data_regional_engineering/"+str(info.bed.name)).to_float32_array()
	var i:=owner.find(2)
	while i>=0:
		nop_beds.append(bed[i])
		i=owner.find(2,i+1)

func displayed_percent()->float:
	var progress:Vector2=board.surface.get_shader_parameter("dry_progress")
	var count:=0
	for bed in nop_beds:
		if bed+7.5*progress.y>0.:count+=1
	return 100.*count/maxi(nop_beds.size(),1)

func partial(id:String)->bool:
	var p:float=dikes.fraction(id)
	return p>0. and p<1.

func complete(id:String)->bool:
	return absf(dikes.fraction(id)-1.)<.000001

func work_book(id:int)->void:
	var index:int=app.book.get_item_index(id)
	check(index>0,"Period menu includes item "+str(id))
	if index<1:return
	# One real opening is enough. Headless keeps the synthetic pointer in
	# the native subwindow after we dismiss it programmatically.
	if id==11:
		click(app.book)
		await flush(3)
		var popup:PopupMenu=app.book.get_popup()
		check(popup.visible,"Period menu opens via viewport click")
		popup.hide()
	# The external popup window cannot receive native selection in headless.
	app.book.item_selected.emit(index)
	await flush(4)

func _run()->void:
	root.size=Vector2i(1280,720)
	var scene:String="res://continuous_atlas_04Y.tscn"
	app=load(scene).instantiate()
	root.add_child(app)
	if not app.unified or not app.board.view_ready:
		check(false,"Production 04Y viewer starts")
		quit(1)
		return
	f=app.field
	board=app.board
	dikes=board.embankments
	check(working() and app.selected_date==1937. and app.work_playing and not app.moving_time and app.play.text=="Pauze","F5 opens on the 1937 works in playback")
	await flush(5)
	click(app.play)
	var frozen:float=app.selected_date
	await flush(3)
	check(frozen>1937. and app.selected_date==frozen and not app.work_playing and app.play.text=="Afspelen","Real frame loop advances, then pause holds the date")
	check(board.mode=="follow" and board.current==board.NOP and board.camera.projection==Camera3D.PROJECTION_ORTHOGONAL and work_fits(),"Opening projection and toolbar fit")
	check(dikes.paths.size()==6 and dikes.fronts.size()==34 and board.dates.size()==9,"Six paths, 34 work sections and nine regional anchors")
	measure_beds()
	check(nop_beds.size()==116247,"Independent NOP sample set from 04C")
	click(app.quick[1927])
	check(working() and absf(board.year-1927.)<.000001 and app.seek.value==0. and board.current==board.NORTH and dikes.tips.is_empty() and board.water==Vector2.ZERO,"1927 starts in the north before construction")
	click(app.play)
	var progressing:=true
	var old_lengths:Dictionary={}
	var old_water:=Vector2.ZERO
	var t:float=board.year
	for i in 12:
		app._process(.125)
		progressing=progressing and board.year>=t and board.year==app.selected_date and board.water.x>=old_water.x and board.water.y>=old_water.y
		t=board.year
		old_water=board.water
		for id in dikes.paths:
			var amount:float=dikes.fraction(id)
			progressing=progressing and amount>=old_lengths.get(id,0.)
			old_lengths[id]=amount
	check(progressing and partial("wm_east") and partial("afsluitdijk") and dikes.tips.size()>=4 and board.water==Vector2.ZERO,"Simultaneous northern work fronts grow continuously with no drainage")
	click(app.play)
	var moment:float=app.work_clock
	app._process(.20)
	check(not app.work_playing and app.work_clock==moment and app.selected_date==t,"Pause preserves fractional construction time")
	click(app.play)
	app._process(.10)
	check(app.work_clock>moment and app.selected_date>t,"Resume continues the interrupted work")
	click(app.quick[1930])
	check(at_stage(3) and not app.work_playing and complete("wm_east") and partial("afsluitdijk") and board.water==Vector2(1,0),"Wieringermeer dry before closure of the Afsluitdijk")
	click(app.quick[1932])
	check(at_stage(4) and complete("afsluitdijk") and dikes.tips.is_empty() and app.interface.date_label.text.contains("28 mei 1932"),"Afsluitdijk closes on its documented day")
	click(app.play)
	app._process(.20)
	check(at_stage(4) and app.work_playing,"Playback pauses briefly on the exact closure")
	var slider:Rect2=app.seek.get_global_rect()
	drag(slider.get_center(),slider.position+Vector2(slider.size.x*.35,slider.size.y*.5))
	check(not app.work_playing and board.year>1938.2 and board.year<1939.7 and partial("urk_lemmer") and partial("nop_south") and dikes.tips.size()>=4,"Fine slider interrupts playback and exposes simultaneous dike work")
	var lens_date:float=board.year
	click(app.lenses.urk)
	board.advance(.5)
	var scale_now:float=board.camera.size
	check(board.moving and scale_now<board.NOP.y and scale_now>board.NEAR.y,"Camera passes an intermediate scale")
	board.advance(2.)
	click(app.angles[true])
	board.advance(2.)
	check(board.current==board.NEAR and board.overhead and absf(board.camera.basis.z.y-1.)<.001 and board.year==lens_date,"Top view at Urk preserves construction date")
	for name in ["all","polder","follow"]:
		click(app.lenses[name])
		board.advance(2.)
		check(board.mode==name and board.current==board.target() and board.year==lens_date and app.lenses[name].button_pressed,"Camera lands on "+name)
	click(app.angles[false])
	board.advance(2.)
	click(app.quick[1939])
	check(at_stage(5) and complete("urk_lemmer") and partial("nop_south") and board.water.y==0 and app.interface.date_label.text.contains("3 oktober 1939"),"Urk connected, southern ring open and NOP still wet")
	click(app.lenses.east)
	board.advance(2.)
	check(board.current==board.EAST and board.mode=="east" and app.lenses.east.button_pressed,"Ramspol view holds the eastern framing")
	app.pick_year(1940.)
	check(board.current==board.EAST and partial("ramspol_kadoelen") and partial("randkanaal"),"Both eastern openings still visible in January")
	app.pick_year(board.diep-1./366.)
	check(partial("ramspol_kadoelen") and partial("randkanaal") and not complete("nop_south"),"All three gaps still open on 13 November")
	await work_book(19401114)
	check(complete("ramspol_kadoelen") and partial("randkanaal") and partial("nop_south") and board.water.y==0 and board.current==board.EAST and app.interface.date_label.text.contains("14 november 1940"),"14 November completes XIII only, on the eastern camera")
	app.pick_year(board.voorst-1./366.)
	check(partial("randkanaal") and complete("ramspol_kadoelen"),"De Voorst still open on 28 November")
	await work_book(19401129)
	check(complete("ramspol_kadoelen") and complete("randkanaal") and partial("nop_south") and board.current==board.EAST and app.interface.date_label.text.contains("29 november 1940"),"29 November closes the canal embankment while the southern dike is open")
	var both_wet:=true
	for item in dikes.fronts:
		if item.id=="randkanaal":both_wet=both_wet and item.mat.get_shader_parameter("width")<=134.
	check(both_wet and board.water.y==0,"Canal bank has narrow profile and the polder is still wet")
	app.pick_year(board.dates[6]-1./366.)
	check(complete("randkanaal") and complete("ramspol_kadoelen") and partial("nop_south"),"12 December opening between Ramspol and Urk remains")
	click(app.quick[1940])
	check(at_stage(6) and complete("nop_south") and dikes.tips.is_empty() and board.water.y==0 and app.interface.date_label.text.contains("13 december 1940"),"Closed ring remains wet")
	click(app.quick[1941])
	check(at_stage(7) and board.water.y==0 and app.interface.date_label.text.contains("7 januari 1941"),"Buma begins with zero NOP emergence")
	for i in 3:
		app.seek.value=[36.,37.6,39.8][i]
		var measured:=displayed_percent()
		var expected:float=[10.,31.,70.][i]
		check(absf(board.year-app.SURVEYS[i])<.000001 and absf(measured-expected)<.05 and app._section==12+i and board.water.x==1. and work_fits(),"Report "+str(i+1)+" matches calibrated NOP samples (%.3f%%)"%measured)
	click(app.play)
	for i in 20:app._process(.2)
	check(at_stage(8) and not app.work_playing and app.play.text=="Afspelen" and app.seek.value==42. and displayed_percent()==100. and app.interface.date_label.text.contains("9 september 1942"),"Playback ends on official dry milestone and stays there")
	click(app.play)
	check(app.work_playing and absf(board.year-1927.)<.000001 and board.water==Vector2.ZERO and dikes.tips.is_empty() and board.mode=="follow","Replay resets drainage, fronts and camera")
	var previous:float=board.year
	var stable:=true
	var spans:Dictionary={}
	var increasing:=true
	var partials:Dictionary={}
	var projection_ok:=true
	var actual_east:=false
	var two_holds:=Vector2i.ZERO
	var sections:Dictionary={}
	for i in 338:
		app._process(.125)
		stable=stable and working() and board.year>=previous and board.year==app.selected_date and board.year==dikes.year
		sections[app._section]=true
		actual_east=actual_east or board.current==board.EAST
		if absf(board.year-board.diep)<1e-8:two_holds.x+=1
		if absf(board.year-board.voorst)<1e-8:two_holds.y+=1
		for part in dikes.fronts:
			var id:int=part.node.get_instance_id()
			var growth:float=part.mat.get_shader_parameter("span")
			if growth>0. and growth<1.:partials[id]=true
			increasing=increasing and growth>=spans.get(id,0.) and growth<=1.
			projection_ok=projection_ok and part.node.visible==(growth>0.) and absf(growth-part.span)<.00001
			spans[id]=growth
		previous=board.year
	check(actual_east and two_holds.x>=16 and two_holds.y>=16 and board.current==board.NOP,"Both November stops in continuous flight and smooth return to polder")
	check(stable and at_stage(8) and not app.work_playing and sections.size()==15,"Uninterrupted 1927–1942 replay visits all fifteen work captions in order")
	check(increasing and projection_ok and partials.size()==34,"All 34 mesh sections pass through visible partial builds, with nondecreasing shader spans")
	click(app.quick[1942])
	click(app.atlas_button)
	await flush(3)
	check(not app.canvas.visible and app.east_button.is_visible_in_tree() and app.regional_position==33. and not board.is_processing(),"Original Atlas stays at the same 1942 event")
	click(app.east_button)
	await flush(4)
	check(at_stage(8),"Region 3D returns from Atlas to the same dry stage")
	app.interface.slider.grab_focus()
	key(KEY_RIGHT)
	await flush(4)
	check(app.regional_position==34. and floori(app.selected_date)==1945 and not app.canvas.visible and not board.visible and not app.work_playing,"Right arrow leaves 1942 for original 1945 inundation")
	key(KEY_LEFT)
	await flush(4)
	check(at_stage(8) and board.water==Vector2.ONE,"Left arrow returns to the 1942 works")
	click(app.back_1850)
	await flush(4)
	check(one_canvas() and app.regional_position==25. and f.year==1850 and not board.visible and app.to_works.is_visible_in_tree(),"Back to 1850 restores the 04X field and link")
	click(app.route.urk)
	settle()
	check(f.local_part==1 and f.map_part==1 and app.traces.visible,"Registered 1850 detail still available")
	click(app.dates[1570])
	settle()
	check(not app.interface.date_label.text.to_lower().contains("geschatte"),"Medieval time readout uses a neutral label")
	check(one_canvas() and f.year==1570 and f.map_part==0 and f.close.church.visible and app.topic.text.contains("kerkeilandje"),"1570 still shows the church hypothesis")
	click(app.dates[1850])
	settle()
	await flush(3)
	click(app.to_works)
	check(f.running and app.selected_date==1850 and not board.visible,"Dijken shortcut begins with a camera-only return to the 1850 overview")
	frozen_step(.8)
	check(f.depth>0. and f.depth<1. and f.year==1850 and one_canvas(),"The zoom-out preserves the 1850 anchor")
	settle()
	app._process(.05)
	check(working() and board.year>1850. and board.year<1852. and app.work_playing and not app.year_group.visible and board.current.distance_to(board.OLD)<50.,"1850 handover matches the regional framing before moving north")
	for i in 16:app._process(.25)
	check(working() and floori(board.year)==1927 and app.work_playing and board.current==board.NORTH,"Continuous camera reaches the first dike works")
	for i in 171:app._process(.25)
	check(at_stage(8) and not app.work_playing and board.water==Vector2.ONE and complete("nop_south"),"Uninterrupted Dijken route from the 1850 close-up ends at the September 1942 milestone")
	await flush(3)
	await work_book(11)
	check(at_stage(4),"Chapter 11 retains the precise 1932 event")
	await work_book(1939)
	check(at_stage(5),"Inserted Urk chapter reaches the October 1939 closure")
	await work_book(12)
	check(at_stage(8),"Chapter 12 retains the exact 1942 endpoint")
	for dim in [Vector2i(1024,768),Vector2i(1536,720)]:
		root.size=dim
		await flush(4)
		var fits_all:=true
		for point in app.clock_knots:
			if point[1]==1850.:continue
			app.pick_year(point[1])
			await flush(2)
			fits_all=work_fits() and fits_all
		check(fits_all,"Works controls and captions fit "+str(dim))
	print("POC-04Y viewer workflow: %d passed, %d failed"%[passed,failed])
	quit(0 if failed==0 else 1)
