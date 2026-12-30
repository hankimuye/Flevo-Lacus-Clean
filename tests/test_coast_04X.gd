extends "res://tests/test_continuous_atlas_04W.gd"
## Real viewport dispatch and rendering-state contracts, including the shared
## 1850 position on the older hydraulic-engineering timeline.
func settle()->void:
	finish()
	f.advance_change(1.)
func valid_ui()->bool:
	if not fits() or not text_fits():return false
	if app.year_group.visible and app.year_group.get_rect().intersects(app.fine.get_rect()):return false
	if app.traces.visible and (app.traces.get_rect().intersects(app.nav.get_rect()) or app.traces.get_rect().intersects(app.tilts.get_rect())):return false
	return not app.date_controls.get_global_rect().intersects(app.interface.date_label.get_global_rect())
func _run()->void:
	root.size=Vector2i(1280,720)
	app=load("res://continuous_atlas_04X.tscn").instantiate()
	root.add_child(app)
	if not app.unified:check(false,"Production viewer starts");quit(1);return
	f=app.field
	var region=f.regional
	var late=f.late
	var initial:float=app.delay
	app.delay=0.
	await flush(7)
	check(one_canvas() and app.selected_date==1850 and f.year==1850 and region.year==1850 and initial>0.,"1850 startup in a single active viewer")
	check(app.interface.slider.value==25. and app.regional_position==25. and app.regional_active,"1850 is still authoritative timeline position 25")
	check(region.frames.back().year==1850 and region.phase==1 and region.index==region.frames.size()-2,"Correct wide endpoint")
	check(late.images.size()==2 and late.images[0].get_size()==Vector2(330,240) and late.images[1].get_size()==Vector2(330,240),"Both RD fields loaded")
	check(valid_ui() and not app.traces.visible and not app.year_group.visible,"Overview fits without local controls")
	app.delay=.03
	app._process(.05)
	f.set_process(false)
	var old_depth:=0.
	var monotone:=true
	var steady:=true
	var max_delta:=0.
	var old_val:=0.
	for i in 156:
		frozen_step(f.duration/156.+.0000001)
		monotone=monotone and f.depth>=old_depth and f.local_part>=old_val
		steady=steady and app.selected_date==1850 and app.interface.slider.value==25. and one_canvas() and f.map_part==1
		if f.local_part>0. and f.local_part<1.:
			max_delta=maxf(max_delta,absf(region.camera.rotation.x-late.camera.rotation.x))
		old_depth=f.depth
		old_val=f.local_part
	check(steady and monotone and max_delta<.001 and f.depth==1. and f.local_part==1.,"156 samples of the complete flight preserve date, display and shared angle")
	check(f.new_period and not f.switching and late.phase==1. and not f.is_processing(),"Stable endpoint uses new relief and no running camera timer")
	check(app.traces.visible and app.outlines[1652].button_pressed and late.line==1652 and app.year_group.visible,"Default 1850 view shows the 1652 water boundary")
	# HBoxContainer defers layout until the first frame after show().
	await flush(3)
	check(not app.outlines[1652].get_global_rect().intersects(app.outlines[1850].get_global_rect()),"Both boundary buttons have distinct hit areas")
	var cell:Vector2i=app.tags.INLAND_CELL
	var ix:=cell.y*330+cell.x
	var earlier:=FileAccess.get_file_as_bytes("res://data_urk_1652/classes.bin")
	var later:=FileAccess.get_file_as_bytes("res://data_urk_1652_1850/1850_classes.bin")
	check(earlier[ix]==4 and later[ix]==8 and app.tags.INLAND==Vector3(-1645+10*cell.x,0,-1195+10*cell.y),"Inland-water pointer marks a cell classified inland water on the old map and land on the later one")
	check(app.tags.visible and app.tags.show_water and app.tags.water.is_finite() and app.tags.water.x>app.tags.till.x,"The two annotations project into the correct order")
	var current:Transform3D=late.camera.global_transform
	click(app.outlines[1850])
	check(late.line==1850 and app.outlines[1850].button_pressed and not app.outlines[1652].button_pressed,"User selects one boundary at a time")
	click(app.outlines[1850])
	check(not app.tags.visible and late.line==0 and not app.outlines[1850].button_pressed and not app.outlines[1652].button_pressed,"Pressing the active outline hides it")
	click(app.outlines[1652])
	check(late.camera.global_transform.is_equal_approx(current) and late.line==1652 and app.selected_date==1850,"Reference changes preserve the camera and date")
	click(app.views.top)
	settle()
	check(absf(late.camera.basis.z.y-1)<.001 and f.top==1 and late.line==1652,"Top view is vertical with the boundary attached")
	var old_label:Vector2=app.tags.till
	click(app.views.cliff)
	settle()
	check(app.tags.till.distance_to(old_label)>5 and app.tags.water.is_finite() and Rect2(Vector2.ZERO,f.size).has_point(app.tags.till),"Changing the camera reprojects pointers on the relief")
	check(late.camera.basis.z.x<-.5 and f.turn==1 and one_canvas(),"Western cliff uses the same late model")
	click(app.views.tilt)
	settle()
	click(app.dates[1668])
	await flush(3)
	check(app.selected_date==1668 and f.map_part==1. and late.phase==0 and app.interface.date_label.text.contains("1652") and app.intro.text.contains("1668"),"Nominal 1652 source is identified at Koel 1668")
	check(late.camera.global_transform.is_equal_approx(current),"Same camera registration at the two endpoints")
	click(app.dates[1663])
	f.set_process(false)
	check(f.switching and f.map_part==1 and f.close.year==1663 and not f.close.church.visible,"1663 targets the older model, with the old church gone")
	f.advance_change(.34)
	var mid:float=f.map_part
	click(app.dates[1850])
	f.set_process(false)
	check(f.switching and mid>0. and mid<1. and is_equal_approx(f.map_part,mid),"Reversing the change midway starts at the displayed blend")
	settle()
	check(app.topic.text.contains("westkant") and f.map_part==1. and not f.switching,"Late caption restored after interrupted handover")
	click(app.dates[1663])
	settle()
	check(app.topic.text=="Verdronken land" and not app.fine.text.contains("1600") and not app.traces.visible and f.map_part==0,"Earlier caption restored with no obsolete hold notice")
	click(app.dates[1570])
	settle()
	check(f.close.church.visible and app.topic.text.contains("kerkeilandje") and f.map_part==0 and f.local_part==1,"1570 islet and working hypothesis remain available")
	click(app.dates[1385])
	settle()
	check(f.close.fort.visible and f.close.extension_label.visible and not app.traces.visible,"1385 fort and extension stay in their own model")
	click(app.dates[1100])
	settle()
	check(not app.year_group.visible and not app.traces.visible and f.local_part==0 and app.views.cliff.disabled,"1100 cannot expose the later local scene")
	click(app.dates[1668])
	settle()
	await flush(3)
	var b:Rect2=app.fine_year.get_global_rect()
	drag(b.get_center(),b.position+Vector2(b.size.x*.81,b.size.y/2))
	settle()
	check(app.selected_date>=1740 and app.selected_date<=1770 and app.selected_date==f.year and app.fine_year.value==app.selected_date,"Fine year drag updates the shared timeline")
	check(app.interface.date_label.text.contains("kaartvergelijking") and app.fine.text.contains("onzeker"),"No assertion of an observed intermediate shoreline")
	app.fine_year.grab_focus()
	var tick:float=app.selected_date
	key(KEY_RIGHT)
	await flush(2)
	check(app.selected_date==tick+1 and f.year==tick+1,"Focused year slider advances by a single year on keyboard input")
	app.pick_year(1759)
	check(is_equal_approx(late.phase,.5) and is_equal_approx(region.phase,159./250.) and f.year==1759,"Local and regional clocks use their own correct source intervals")
	app.compare("pair")
	await flush(2)
	check(f.curtain.visible and not app.traces.visible and not app.year_group.visible and f.shown_source=="pair" and one_canvas(),"Unchanged registered source pair in the same canvas")
	key(KEY_ESCAPE)
	await flush(2)
	check(f.shown_source=="model" and app.selected_date==1759 and late.line==1652 and app.traces.visible,"Escape restores the same year, terrain and boundary")
	app.pick_year(1667)
	settle()
	app._play()
	app._process(.25)
	check(app.selected_date==1668 and f.switching and app.moving_time,"Playback reaches the source handover")
	app._process(.18)
	check(app.selected_date==1668,"Historical clock pauses for the representation change")
	settle()
	app._process(.2)
	check(app.selected_date==1671 and f.new_period and late.phase>0,"Playback resumes in the comparison")
	app._process(.01)
	check(is_equal_approx(late.phase,(app.counter-1668.)/182.),"Local comparison moves between integer clock ticks")
	app._pause()
	check(is_equal_approx(late.phase,(app.selected_date-1668.)/182.),"Pause returns the local comparison to the displayed year")
	app.pick_year(1849)
	settle()
	app._play()
	app._process(.24)
	check(app.selected_date==1850 and not app.moving_time and app.canvas.visible and app.play.text=="Afspelen","End holds exactly at 1850 before later engineering works")
	click(app.play)
	check(app.selected_date==1668 and app.moving_time,"Replay starts the local comparison")
	click(app.play)
	app.pick_year(1850)
	click(app.atlas_button)
	await flush(3)
	check(not app.canvas.visible and app.east_button.is_visible_in_tree() and app.regional_active and app.selected_date==1850,"Original 1850 overview remains accessible")
	click(app.east_button)
	settle()
	await flush(3)
	check(one_canvas() and f.depth==0. and f.year==1850,"Return to 3D at 1850")
	app.compare("1850")
	app._request_slider(25.001)
	await flush(4)
	check(not app.canvas.visible and not f.active and app.regional_position>25. and not f.is_processing(),"First fraction past 1850 yields to the original atlas")
	app._request_slider(25.)
	await flush(4)
	check(one_canvas() and f.shown_source=="model" and app.source_choice.selected==0 and f.year==1850,"Re-entry clears comparison selection")
	app._request_slider(24.99)
	await flush(4)
	check(one_canvas() and f.year<1850 and f.year>1800 and not app.regional_active,"Backward main slider reaches an intermediate date")
	app._choose_chapter(11)
	await flush(5)
	check(not app.canvas.visible and app.regional_active and app.regional_position==29.,"Afsluitdijk chapter still opens normally")
	app._choose_chapter(10)
	await flush(5)
	check(one_canvas() and f.year==1850 and app.selected_date==1850,"1850 chapter returns")
	app._choose_chapter(9)
	settle()
	check(one_canvas() and f.year==1570 and f.local_part==1 and f.map_part==0,"1570 chapter still opens the original detail")
	app._choose_chapter(1)
	await flush(4)
	check(app.ice_age.visible and not f.active,"Ice ages are still reachable")
	app._choose_chapter(10)
	await flush(4)
	f.move_to("region","tilt",0.)
	var retained:=true
	var valid:=true
	for t in range(1600,1851):
		region.set_year(t)
		for k in ["urk","sch","kuin","north","south"]:
			retained=retained and region.symbols[k].visible
		for place in region.spec.places:
			if region.symbols[place.id].visible and not region.safe_spot(place):valid=false
	check(valid and retained,"All five late regional symbols stay supported on dry model terrain over 251 years")
	region.set_year(1570)
	check(is_equal_approx(region.phase,.7) and region.frames[region.index].year==1500 and region.frames[region.index+1].year==1600 and region.symbols.urk.position.x==0,"1500–1600 interpolation and original icon anchors restored")
	var layouts:=true
	for t in [1385,1570,1600,1663,1668,1750,1850]:
		app.pick_year(t)
		for area in ["region","kuin","sch","urk"]:
			f.move_to(area,"tilt",0.)
			settle()
			await flush(2)
			layouts=valid_ui() and layouts
	check(layouts,"28 combinations of year and area fit around the map and timeline")
	for dim in [Vector2i(1024,768),Vector2i(1536,720)]:
		root.size=dim
		await flush(4)
		check(valid_ui(),"Desktop aspect "+str(dim)+" fits controls, year and text")
	print("POC-04X regional and registered Urk: %d passed, %d failed"%[passed,failed])
	quit(0 if failed==0 else 1)
