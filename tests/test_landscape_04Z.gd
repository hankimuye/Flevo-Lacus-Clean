extends "res://tests/test_works_04Y.gd"
## Exercise the same scene the user sees, including play and backwards seeks.
# Split the last playback tick at the historical anchor, without pausing,
# seeking or skipping any of the frames that precede the modern map.
const CLOSURE_CLOCK:=151.4
# 05L slows the lake crossing and shows the lost church before 1668.
# 05P adds the harbour visit, forest and northbound A6 to normal playback.
# Include the reading time on the same underlying engineering clock.
const FROM_800_LIMIT:=8*1100

func _step_to_closure(delta:float=.125)->void:
	if app.work_playing and app.work_clock<CLOSURE_CLOCK:
		delta=minf(delta,CLOSURE_CLOCK-app.work_clock)
	app._process(delta)

func _continue_to_urk()->void:
	check(at_stage(16) and app.work_playing and complete("houtribdijk") and app.interface.date_label.text.contains("4 september 1975"),"Position 41 shows the Houtribdijk closure without interrupting playback")
	var mesh=f.regional.ground.mesh
	var cam:Camera3D=board.camera
	var screen:SubViewport=board.screen
	var material:ShaderMaterial=board.surface
	var slider:Slider=app.interface.slider
	var previous:float=app.selected_date
	var pos:float=slider.value
	var continuous:=true
	var approaching:=false
	var zooming:=false
	var reference_clock:float=app.REGIONAL_CLOCK
	var detail_clock:float=app.URK_CLOCK
	var ticks:=0
	while app.work_playing and ticks<8*70 and app.work_clock<detail_clock:
		var before:float=cam.size
		var target:float=reference_clock if app.work_clock<reference_clock else detail_clock
		app._process(minf(.125,target-app.work_clock))
		ticks+=1
		continuous=continuous and app.canvas.visible and board.visible and board.screen==screen and f.wide==screen and f.regional.ground.mesh==mesh and board.camera==cam and f.regional.camera==cam and board.surface==material and f.regional.paint==material
		continuous=continuous and app.selected_date>=previous and slider.value>=pos-.00001 and complete("houtribdijk")
		if app.work_clock<reference_clock:
			approaching=approaching or (app.selected_date>board.dates[16] and app.selected_date<board.dates[17] and slider.value>41. and slider.value<42.)
		elif app.work_clock==reference_clock:
			check(at_stage(17) and app.work_playing,"Position 42 reaches the regional map around 2000 before the camera approaches Urk")
		else:
			continuous=continuous and app.selected_date==board.dates[17] and board.year==app.selected_date and cam.size<=before+.01 and cam.size>before*.9
			zooming=zooming or (slider.value>42. and slider.value<43. and cam.size<before-.01)
		previous=app.selected_date
		pos=slider.value
	check(continuous and approaching and zooming and absf(detail_clock-reference_clock-11.)<.00001,"Same terrain, viewport and camera through the regional transition and 11-second zoom at a fixed date")
	check(app.work_playing and absf(app.work_clock-detail_clock)<.00001 and app.selected_date==board.dates[17] and slider.value==app.DETAIL_STOP and board.present_phase==0. and board.urban.amount==0.,"Position 43 reaches Urk around 2000 before the modern transition")
	var final_clock:float=app.TODAY_CLOCK
	var passed_transition:=false
	var last_phase:=0.
	ticks=0
	while app.work_playing and app.work_clock<final_clock and ticks<8*45:
		app._process(minf(.125,final_clock-app.work_clock))
		ticks+=1
		continuous=continuous and working() and board.screen==screen and f.wide==screen and f.regional.ground.mesh==mesh and board.camera==cam and f.regional.camera==cam and board.surface==material and f.regional.paint==material
		continuous=continuous and board.present_phase>=last_phase and slider.value>=pos-.00001 and app.selected_date in [2000.,2027.]
		passed_transition=passed_transition or (slider.value>app.DETAIL_STOP and slider.value<app.MODERN_STOP and board.present_phase>0. and board.present_phase<1.)
		pos=slider.value
		last_phase=board.present_phase
	check(continuous and passed_transition and absf(final_clock-detail_clock-15.)<.00001,"The same landscape continues through the 15-second transition to present-day Urk")
	check(not app.work_playing and not app.moving_time and absf(app.work_clock-final_clock)<.00001 and app.selected_date==2027. and slider.value==app.MODERN_STOP and board.present_phase==1. and board.current==board.TODAY_URK and board.urban.amount==1.,"Playback finishes on the built-up shore at position 44")

func _run()->void:
	root.size=Vector2i(1280,720)
	app=load(ProjectSettings.get_setting("application/run/main_scene")).instantiate()
	root.add_child(app)
	if not app.unified or not app.board.view_ready:
		check(false,"F5 starts")
		quit(1)
		return
	app.set_process(false)
	f=app.field
	board=app.board
	dikes=board.embankments
	await flush(4)
	check(one_canvas() and app.selected_date==app._opening_year() and not app.moving_time and valid_ui(),"Open at the configured regional start")
	check(board.attached and board.screen==f.wide and board.camera==f.regional.camera and board.surface==f.regional.paint and f.regional.ground.material_override==board.surface,"A single shared regional viewport, camera, mesh material")
	check(dikes.get_parent()==f.regional and not dikes.visible and dikes.fronts.size()==54 and dikes.paths.size()==12,"12 routes in 54 sections hidden before the works")
	var mesh=f.regional.ground.mesh
	var before:=Vector3(12416.,0.,2176.)
	for top in [false,true]:
		app.pick_year(1850)
		f.move_to("region","top" if top else "tilt",0.)
		var p:Vector2=board.camera.unproject_position(before)
		click(app.play)
		await flush(2)
		var drift:float=p.distance_to(board.camera.unproject_position(before))
		print("Projected displacement at 1850 (pixels) ",top," ",drift)
		check(working() and app.work_playing and drift<.05 and board.overhead==top and f.regional.ground.mesh==mesh,"1850 continuous projection, overhead="+str(top))
		click(app.play)
		check(not app.work_playing,"Pause at the boundary")
		app.pick_year(1850.)
		check(one_canvas() and (f.top>.5)==top and not dikes.visible,"Reverse to 1850 preserves angle")
	app.pick_year(800.)
	f.move_to("region","tilt",0.)
	click(app.play)
	for i in 12:app._process(.125)
	var early_date:float=app.selected_date
	var position:float=app.interface.slider.value
	check(app.atlas_stale and early_date>800.,"Only the visible regional terrain advances during playback")
	app._show_original()
	check(not app.atlas_stale and not app.canvas.visible and not app.moving_time and app.selected_date==early_date and absf(app.interface.slider.value-position)<.001,"Atlas reopens on the same year and matching slider position")
	app._open_east()
	finish()
	app.pick_year(800.)
	click(app.play)
	var started:=false
	var passed_mid:=false
	var steady:=true
	var prev:=800.
	var n:=0
	while n<FROM_800_LIMIT and (app.moving_time or app.work_playing) and app.selected_date<board.dates[16]:
		_step_to_closure()
		n+=1
		steady=steady and app.selected_date+.00001>=prev and app.canvas.visible and board.screen==f.wide and mesh==f.regional.ground.mesh
		prev=app.selected_date
		started=started or app.moving_time
		passed_mid=passed_mid or (app.selected_date>1942.7 and working())
	check(started and steady and n<FROM_800_LIMIT,"Full run from 800, monotone date and persistent mesh")
	check(passed_mid and at_stage(16),"No stop at 1850 or 1942 before the Houtribdijk closes")
	check(board.water==Vector2.ONE and board.east_water==Vector2.ONE and complete("houtribdijk"),"1975 land masks and dike complete")
	_continue_to_urk()
	var d:Array=board.dates
	await work_book(1930)
	check(board.water==Vector2(1.,0.) and app.selected_date==d[3],"Wieringermeer remains accessible in 1930")
	app.pick_year(d[9]-.01)
	check(board.water==Vector2.ONE and not board.breach_open and board.wm_sections[0].get_shader_parameter("straight"),"Old dike and dry Wieringermeer")
	app.pick_year(d[9]+1.5/365.)
	check(board.breach_open and absf(board.water.x-.5)<.001 and board.water.y==1. and board.east_water==Vector2.ZERO,"Flood drawn over several days, confined to Wieringermeer")
	app.pick_year(1945.45)
	check(board.water.x==0. and board.wm_sections[0].get_shader_parameter("breached"),"Polder submerged and real profile cut")
	await work_book(19450805)
	check(not board.breach_open and board.water.x==0. and not board.wm_sections[0].get_shader_parameter("straight"),"5 August repair around the holes, pumping has not started")
	await work_book(19450809)
	check(board.water.x<.00001 and app.topic.text=="Opnieuw pompen","9 August pump start")
	app.pick_year(1945.80)
	check(board.water.x>0. and board.water.x<1.,"Pumping underway")
	app.pick_year(d[11])
	check(board.water==Vector2.ONE and board.east_water==Vector2.ZERO,"11 December restoration")
	app.pick_year(1953.)
	check(partial("knardijk") and partial("of_north") and board.east_water==Vector2.ZERO,"New earthworks before eastern drainage")
	await work_book(1956)
	check(complete("knardijk") and complete("of_north") and complete("of_east") and board.east_water==Vector2.ZERO,"Eastern ring complete before drainage")
	for pair in board.east_knots:
		app.pick_year(pair[0])
		check(absf(board.east_water.x-pair[1])<.000001 and board.east_water.y==0.,"1956–1957 dry area calibration at "+str(pair[0]))
	await work_book(1957)
	check(absf(app.selected_date-1957.-179./365.)<.00001 and app.interface.date_label.text.begins_with("29 juni 1957"),"29 June criterion shown explicitly")
	app.pick_year(1965.7)
	check(partial("zf_south") and partial("zf_north") and partial("houtribdijk") and board.east_water==Vector2(1,0),"Three simultaneous works, two different polder states")
	await work_book(19671011)
	var closed:=0
	var open:=0
	for section in dikes.fronts:
		if section.id!="zf_south":continue
		if section.b==.72 and section.span==1.:closed+=1
		if section.b==.94 and section.span<1.:open+=1
	check(closed==2 and open==2 and app.topic.text=="Nog één opening","11 October at Nijkerk before 25 October by Knardijk")
	await work_book(1967)
	check(complete("zf_south") and complete("zf_north") and board.east_water==Vector2(1,0),"Southern ring complete")
	app.pick_year(1968.2)
	check(board.east_water.y>0. and board.east_water.y<1. and board.east_water.x==1.,"Southern drainage")
	await work_book(1968)
	check(board.east_water==Vector2.ONE and partial("houtribdijk"),"Four polders, Houtribdijk still being built")
	app._select_full_position(41.)
	check(at_stage(16) and complete("houtribdijk") and app.topic.text=="Twee meren","4 September 1975 remains directly accessible")
	app.seek.value=app.URK_CLOCK-3.6
	check(app.canvas.visible and board.visible and app.selected_date==d[17] and app.interface.slider.value==43. and complete("houtribdijk"),"Fine slider reaches Urk around 2000 on the shared map")
	app.seek.value=app.seek.max_value
	check(working() and app.selected_date==2027. and app.interface.slider.value==app.MODERN_STOP and board.present_phase==1.,"The end of the fine slider reaches present-day Urk in the same view")
	app.seek.value=0.
	check(working() and app.selected_date==1927. and board.water==Vector2.ZERO and board.east_water==Vector2.ZERO and not board.breach_open,"Reverse drag clears all four polders and breach")
	click(app.quick[1945])
	check(working() and board.breach_open and app.selected_date==d[9],"Quick jump to 1945")
	app.pick_year(1570)
	f.move_to("urk","cliff",0.)
	settle()
	check(one_canvas() and f.depth==1. and f.angle=="cliff" and not dikes.visible and board.east_water==Vector2.ZERO and not f.new_period,"Revisit historical Urk after drainage")
	app.pick_year(1850.)
	settle()
	click(app.play)
	check(f.running and app._wait_for_region,"Local view first returns to common frame")
	finish()
	app._process(.05)
	check(working() and app.work_playing and not app._wait_for_region,"Automatic onward playback after local approach")
	app._pause()
	app.pick_year(1980.)
	check(working() and absf(app.selected_date-1980.)<.00001 and app.interface.slider.value>41. and app.interface.slider.value<42. and app.interface.date_label.text.contains("1980"),"1980 lies between the closure and the regional map around 2000")
	app._select_full_position(42.)
	check(at_stage(17) and f.regional.ground.mesh==mesh,"Position 42 shows the regional reference on the shared terrain")
	app._show_original()
	check(not app.canvas.visible and app.regional_engineering.modern_reference,"The regional reference remains independently available in the Atlas")
	app._select_full_position(43.)
	check(not app.canvas.visible and app.corrected_active,"Atlas retains the local relief around 2000")
	app._select_full_position(44.)
	check(not app.canvas.visible and app.modern_active and app.east_button.visible,"Position 44 retains the modern Atlas when explicitly opened")
	app.east_button.pressed.emit()
	check(working() and app.selected_date==2027. and app.interface.slider.value==app.MODERN_STOP,"Return from the modern Atlas to the matching landscape")
	app.pick_year(1200.)
	check(one_canvas() and not dikes.visible and not board.in_works and board.surface.get_shader_parameter("resolution_blend")==0.,"Return from original atlas resets new layers")
	for dim in [Vector2i(1280,720),Vector2i(1540,900)]:
		root.size=dim
		await flush(4)
		var ok:=true
		for point in app.clock_knots:
			if point[1]==1850.:continue
			app.pick_year(point[1])
			await flush(2)
			if not work_fits():
				print("Overflow at ",point[1]," ",app.topic.text," ",app.fine.get_rect()," ",app.interface.date_label.get_global_rect())
				ok=false
		check(ok,"Caption and controls fit at "+str(dim))
	print("POC-04Z viewer: %d passed, %d failed"%[passed,failed])
	quit(0 if failed==0 else 1)
