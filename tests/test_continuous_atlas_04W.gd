extends "res://tests/test_classroom_input_04F.gd"
## Uses the production scene, viewport dispatch and the actual camera interpolation.
## No claim about historical coordinates is tested here.
var app
var f
func one_canvas()->bool:
	return app.canvas.is_visible_in_tree() and f.is_visible_in_tree() and not app.espelo_inset.visible and not app.east_panel.visible and not app.east_backdrop.visible and not app.source_credits_dialog.visible

func frozen_step(d:float)->void:
	f.set_process(false)
	f.advance(d)

func finish()->void:
	if f.running:frozen_step(f.duration)

func wheel(direction:int)->void:
	var e:=InputEventMouseButton.new()
	e.button_index=direction
	e.position=f.get_global_rect().get_center()
	e.global_position=e.position
	e.pressed=true
	root.push_input(e,true)
	e.pressed=false
	root.push_input(e,true)

func fits()->bool:
	var inside:=root.get_visible_rect()
	var rect:Rect2=f.get_global_rect()
	return inside.encloses(rect) and not rect.intersects(app.old_bar.get_global_rect()) and rect.encloses(app.tilts.get_global_rect()) and rect.encloses(app.nav.get_global_rect()) and inside.encloses(app.date_controls.get_global_rect())

func text_fits()->bool:
	var head:Rect2=app.topic.get_rect()
	var body:Rect2=app.intro.get_rect()
	var note:Rect2=app.fine.get_rect()
	var limit:=394. if app.key_box.visible else 457.
	if is_instance_valid(app.get("mac_viewer")):
		# Measure the real lower controls, which follow the window bottom.
		limit=app.rail.size.y-88.
		for item in [app.key_box,app.year_group,app.guide]:
			if item.visible:limit=minf(limit,item.position.y)
		if not app.fine.visible or app.fine.text.is_empty():note.size.y=0.
	var ok:=head.end.y<=body.position.y+.1 and body.end.y<=note.position.y+.1 and note.end.y<=limit
	if not ok:print("TEXT ",app.selected_date," ",app.topic.text," ",head," ",body," ",note)
	return ok

func _run()->void:
	root.size=Vector2i(1280,720)
	app=load("res://continuous_atlas_04W.tscn").instantiate()
	root.add_child(app)
	if not app.unified:check(false,"Production scene starts");quit(1);return
	f=app.field
	var m=f.regional
	var c=f.close
	var opening:float=app.delay
	app.delay=0.
	await flush(7)
	check(app.classroom_ready and app.ready_ok and one_canvas(),"One active map, no regional or local panels at startup")
	check(opening>0 and app.selected_date==1570 and f.depth==0.,"Opens over the Zuiderzee in 1570")
	check(m.frames.back().year==1600 and is_equal_approx(m.phase,.7) and m.year==1570,"1570 is interpolated on the 1500–1600 regional interval")
	check(fits() and app.book.selected==0 and app.dates[1570].button_pressed,"Desktop layout, period selector and current year agree")
	var first:Transform3D=m.camera.global_transform
	var date_position:float=app.interface.slider.value
	app.delay=.03
	app._process(.05)
	f.set_process(false)
	check(f.running and f.area=="urk" and f.goal_depth==1.,"Automatic approach uses the same navigation as the controls")
	var prev:=0.
	var monotone:=true
	var continuous:=true
	var clean:=true
	var opacity:=0.
	var blended:=0
	var old_zoom:float=m.camera.size
	for i in 180:
		frozen_step(f.duration/180.+.0000001)
		monotone=monotone and f.depth>=prev and f.depth-prev<.009 and f.local_part>=opacity and f.local_part-opacity<.09
		continuous=continuous and f.base.is_finite() and m.camera.global_transform.is_finite() and c.camera.global_transform.is_finite() and m.camera.size<=old_zoom+.01
		if f.local_part>0. and f.local_part<1.:
			blended+=1
			continuous=continuous and absf(m.camera.rotation.x-c.camera.rotation.x)<.02
		clean=clean and one_canvas() and app.selected_date==1570 and app.interface.slider.value==date_position
		prev=f.depth
		opacity=f.local_part
		old_zoom=m.camera.size
	check(monotone and continuous and blended>=12,"180 sampled steps have bounded monotone zoom and matching camera angles during the transition")
	check(clean,"No panel or date changes along the whole route")
	check(is_equal_approx(f.local_part,1.) and not f.running and not f.is_processing() and c.church.visible and not c.fort.visible,"1570 ends on the church islet with the flight clock stopped")
	check(app.evidence.text.contains("WERKHYPOTHESE") and app.fine.text.contains("schaal") and not app.key_box.visible,"Local panel states uncertainty, scale and exaggerated relief")
	check(c.score(c.church_center,c.current_values)>0 and not c.extension_label.visible,"Church stands on dry terrain and no route label crosses the water")
	click(app.views.top)
	finish()
	check(f.top==1 and absf(c.camera.basis.z.y-1)<.001 and app.selected_date==1570,"Top view is vertical at the identical date")
	click(app.views.cliff)
	finish()
	check(f.turn==1 and c.camera.basis.z.x<-.5 and c.coast_label.visible and one_canvas(),"Cliff view turns the existing camera west")
	var heading:Vector3=c.camera.basis.z
	app._scrub_distance(.9999)
	check(heading.distance_to(c.camera.basis.z)<.001,"Grabbing the zoom slider at the cliff retains the viewing direction")
	app._scrub_distance(1.)
	click(app.views.tilt)
	finish()
	check(f.turn==0 and f.top==0 and c.view_id=="overview" and app.topic.text.contains("kerkeilandje"),"Oblique view restores date-specific caption")
	click(app.route.region)
	frozen_step(f.duration*.48)
	var mid:=Vector3(f.depth,f.top,f.turn)
	var transform:Transform3D=c.camera.global_transform
	click(app.route.urk)
	check(Vector3(f.depth,f.top,f.turn).is_equal_approx(mid) and c.camera.global_transform.is_equal_approx(transform),"Midflight reversal starts at the displayed pose")
	frozen_step(.13)
	check(f.depth>mid.x and app.selected_date==1570,"Motion reverses without advancing time")
	key(KEY_ESCAPE)
	finish()
	check(f.depth==0 and m.camera.global_transform.is_equal_approx(first) and is_equal_approx(app.gauge.value,0.),"Escape restores the original regional frame")
	for k in ["sch","kuin","region"]:
		click(app.route[k])
		finish()
		check(m.framing.is_equal_approx(m.FRAMES[k]) and one_canvas(),"Regional camera reaches "+k)
	wheel(MOUSE_BUTTON_WHEEL_UP)
	finish()
	check(is_equal_approx(f.depth,.15),"Map wheel advances along the flight")
	wheel(MOUSE_BUTTON_WHEEL_DOWN)
	finish()
	check(f.depth==0,"Reverse wheel returns to the start")
	app.go("urk")
	frozen_step(f.duration*.30)
	var now:float=f.depth
	wheel(MOUSE_BUTTON_WHEEL_DOWN)
	finish()
	check(f.depth<now,"An opposite wheel movement interrupts the current flight immediately")
	app.go("region")
	finish()
	var box:Rect2=app.gauge.get_global_rect()
	drag(box.position+Vector2(7,box.size.y/2.),box.get_center())
	finish()
	check(f.depth>.35 and f.depth<.7 and (f.local_part==0 or f.local_part==1),"Dragging and releasing never leaves overlapping coastlines")
	click(app.route.urk)
	finish()
	click(app.dates[1385])
	await flush(2)
	check(app.selected_date==1385 and c.year==1385 and c.fort.visible and c.church.visible and c.extension_label.visible,"1385 shows the Sterkte and the proposed street extension")
	var saved:Transform3D=c.camera.global_transform
	var notes_ok:=true
	for name in ["location","1652","1850","pair","difference","model"]:
		app.compare(name)
		await flush(2)
		notes_ok=notes_ok and text_fits()
		check(f.shown_source==name and f.curtain.visible==(name!="model") and one_canvas() and (name=="model" or f.curtain.texture!=null),"Inline map selection "+name)
	check(notes_ok and saved.is_equal_approx(c.camera.global_transform) and app.selected_date==1385,"Reference texts fit and comparison preserves camera and date")
	click(app.refs_button)
	await flush(2)
	check(app.references.visible and app.refs_text.text.contains("Van Popta") and one_canvas(),"Credits are inline without a new window")
	key(KEY_ESCAPE)
	check(not app.references.visible and f.depth==1,"Escape returns from the credits to the same pose")
	app.pick_year(1663)
	check(m.year==1600 and f.year==1663 and c.year==1663 and not c.church.visible and c.replacement.visible and app.fine.text.contains("1600"),"After 1600 the region holds while the local church changes")
	app.pick_year(1100)
	finish()
	check(f.local_part==0 and app.views.cliff.disabled and m.year==1100 and app.selected_date==1100,"1100 has no anachronistic local church")
	app.pick_year(1349)
	var pre:float=m.camera.size
	app.pick_year(1350)
	check(absf(m.camera.size-pre)<.1 and f.local_part==0 and f.running,"The first local year starts from the previous regional view")
	finish()
	check(c.year==1350 and f.local_part==1,"Local coverage starts at 1350")
	app.pick_year(1559)
	click(app.play)
	app._process(.22)
	check(app.moving_time and app.selected_date==1560 and c.year==1560 and m.year==1560,"Playback advances both representations together")
	click(app.play)
	check(not app.moving_time and app.play.text=="Afspelen","Pause stops the timeline")
	app.pick_year(1667)
	app._play()
	app._process(.25)
	check(not app.moving_time and app.selected_date==1668 and f.year==1668 and m.year==1600,"Playback ends at 1668 without extrapolating the wide terrain")
	app.pick_year(1570)
	click(app.atlas_button)
	await flush(5)
	check(not app.canvas.visible and app.east_button.is_visible_in_tree() and app.selected_date==1570,"Full atlas can be reached in the selected year")
	click(app.east_button)
	finish()
	await flush(3)
	check(one_canvas() and app.selected_date==1570 and f.depth==0,"Return to the continuous map uses the same date")
	app._choose_chapter(11)
	await flush(5)
	check(app.regional_active and not app.canvas.visible and not f.active,"Afsluitdijk chapter still opens on the original timeline")
	app._choose_chapter(9)
	finish()
	await flush(3)
	check(one_canvas() and app.selected_date==1570 and f.local_part==1,"Espelo chapter re-enters the new view")
	app._choose_chapter(16)
	finish()
	check(app.selected_date==1385 and c.fort.visible and one_canvas(),"Sterkte chapter re-enters the new view")
	app._choose_chapter(1)
	await flush(4)
	check(not app.canvas.visible and app.ice_age.visible,"The earliest ice-age view remains reachable")
	app._choose_chapter(8)
	finish()
	await flush(3)
	check(one_canvas() and app.selected_date==1100 and f.depth==0,"The medieval chapter opens the full region")
	var dates_ok:=true
	for t in [800,1250,1350,1400,1500,1668]:
		app.book.item_selected.emit(app.book.get_item_index(t))
		dates_ok=dates_ok and app.selected_date==t and app.book.selected==0 and one_canvas()
	check(dates_ok,"The period menu retains earlier regional and local dates")
	app.book.item_selected.emit(app.book.get_item_index(9))
	finish()
	check(f.local_part==1 and app.selected_date==1570,"Menu item IDs still reach the automatic Urk approach")
	app.go("kuin")
	finish()
	var start:Transform3D=m.camera.global_transform
	app._scrub_distance(.00001)
	check(start.origin.distance_to(m.camera.global_position)<3,"Moving the slider at Kuinre starts from the actual camera")
	app._scrub_distance(.5)
	app._settle(true)
	finish()
	check(f.local_part==0 or f.local_part==1,"Slider from Kuinre settles on a single terrain")
	var valid_late:=true
	for tick in range(1500,1601):
		m.set_year(tick)
		valid_late=valid_late and m.sample_at(0,0)>0 and m.sample_at(12032,2176)>0
		for site in m.spec.places:
			if m.symbols[site.id].visible and not m.safe_spot(site):valid_late=false
	check(valid_late,"Regional Urk and Schokland stay dry and visible symbols stay on land for all 101 late years")
	var fits_all:=true
	for t in [800,900,1100,1300,1350,1385,1400,1500,1559,1570,1600,1663]:
		app.pick_year(t)
		for a in ["region","kuin","sch","urk"]:
			f.move_to(a,"tilt",0.)
			await flush(1)
			fits_all=text_fits() and fits_all
	check(fits_all,"Headings and notes fit for 48 date and location combinations")
	root.size=Vector2i(1024,768)
	await flush(5)
	check(fits(),"Taller desktop aspect keeps navigation above the timeline")
	root.size=Vector2i(1536,720)
	await flush(5)
	check(fits(),"Wide desktop aspect keeps navigation above the timeline")
	print("POC-04W continuous viewer: %d passed, %d failed"%[passed,failed])
	quit(0 if failed==0 else 1)
