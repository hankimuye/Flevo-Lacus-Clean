extends SceneTree
## Use Viewport.push_input rather than directly emitting control signals.
## Headless exercises actual Godot GUI dispatch and geometry, not GPU pixels.
var passed:=0
var failed:=0
func _initialize()->void:call_deferred("_run")
func check(ok:bool,message:String)->void:
	if ok:passed+=1;print("PASS: ",message)
	else:failed+=1;push_error("FAIL: "+message)

func flush(frames:int=4)->void:
	for i in range(frames):await process_frame

func key(code:int,ctrl:bool=false)->void:
	for pressed in [true,false]:
		var e:=InputEventKey.new()
		e.keycode=code
		e.physical_keycode=code
		e.pressed=pressed
		e.ctrl_pressed=ctrl
		root.push_input(e,true)

func button_event(pos:Vector2,pressed:bool)->void:
	var e:=InputEventMouseButton.new()
	e.button_index=MOUSE_BUTTON_LEFT
	e.position=pos
	e.global_position=pos
	e.button_mask=MOUSE_BUTTON_MASK_LEFT if pressed else 0
	e.pressed=pressed
	root.push_input(e,true)

func click(control:Control)->void:
	var p:=control.get_global_rect().get_center()
	button_event(p,true)
	button_event(p,false)

func drag(from:Vector2,to:Vector2)->void:
	button_event(from,true)
	var e:=InputEventMouseMotion.new()
	e.position=to
	e.global_position=to
	e.relative=to-from
	e.button_mask=MOUSE_BUTTON_MASK_LEFT
	root.push_input(e,true)
	button_event(to,false)

func choose(app,index:int)->void:
	# Headless opens the popup through a real GUI hit-test but does not dispatch
	# keyboard focus inside a separate PopupMenu Window. Native menu selection
	# remains in the manual checklist. Deliver its documented item signal.
	click(app.chapter_choice)
	await flush()
	var menu:PopupMenu=app.chapter_choice.get_popup()
	check(menu.visible,"Chapter dropdown opens through mouse input")
	menu.hide()
	app.chapter_choice.item_selected.emit(index)
	await flush(6)

func _run()->void:
	root.size=Vector2i(1280,720)
	var app=load(ProjectSettings.get_setting("application/run/main_scene")).instantiate()
	root.add_child(app)
	await flush(8)
	check(app.ready_ok and app.classroom_ready,"Classroom scene boots")
	if not app.classroom_ready:quit(1);return
	print("ROOT ",root.size," CONTENT ",root.get_visible_rect()," HEADER ",app.interface.notice.get_parent().get_global_rect())
	await choose(app,9)
	check(app.espelo_inset.visible and app.espelo_inset.year==1570,"Chapter selection opens Espelo 1570")
	if app.espelo_inset.visible:
		click(app.espelo_inset.phase_buttons[1663])
		await flush(6)
		check(app.espelo_inset.year==1663 and app.selected_date==1663,"Physical click on 1663 phase synchronises main timeline")
		key(KEY_ESCAPE)
		await flush()
		check(not app.espelo_inset.visible and app.legend.visible,"Escape closes Espelo and restores legend")
	await choose(app,11)
	check(app.regional_active and absf(app.selected_date-app.regional_engineering.manifest.stages[4].t)<0.0001,"Chapter selection signal selects exact Afsluitdijk")
	var before:float=app.interface.slider.value
	key(KEY_RIGHT)
	await flush()
	check(app.interface.slider.value>before and app.regional_active,"Right arrow reaches next event after chapter selection")
	before=app.interface.slider.value
	key(KEY_LEFT)
	await flush()
	check(app.interface.slider.value<before and app.regional_active,"Left arrow reverses event")
	var camera:float=app.orbit_camera.azimuth
	var pos:=Vector2(640,360)
	drag(pos,pos+Vector2(80,0))
	await flush()
	check(absf(camera-app.orbit_camera.azimuth)>0.05 and not app.dragging,"Dragging unobstructed map rotates camera and release stops it")
	var timeline_rect:Rect2=app.interface.slider.get_global_rect()
	camera=app.orbit_camera.azimuth
	drag(timeline_rect.get_center(),timeline_rect.position+Vector2(timeline_rect.size.x-4,timeline_rect.size.y*.5))
	await flush(6)
	check(app.interface.slider.value>40 and absf(camera-app.orbit_camera.azimuth)<0.001,"Dragging timeline seeks without rotating camera")
	click(app.help_button)
	await flush()
	check(app.help_dialog.visible,"Help opens through actual button hit-test")
	if app.help_dialog.visible:
		# Native dialog subwindow focus/dismissal cannot be established headlessly.
		app.help_dialog.hide()
		app.help_dialog.confirmed.emit()
		await flush()
		check(root.gui_get_focus_owner()==app.help_button,"Help close signal restores focus")
	await choose(app,1)
	check(app.ice_age.visible and app.interface.slider.value<1,"Return to early ice-age source")
	if app.compare_button.visible:
		click(app.compare_button)
		await flush()
		check(app.comparison.visible,"Ice-age comparison opens through button hit-test")
		key(KEY_ESCAPE)
		await flush()
		check(not app.comparison.visible and app.legend.visible,"Escape dismisses comparison")
	app.interface.slider.grab_focus()
	key(KEY_END)
	await flush(8)
	check(app.modern_active and app.interface.slider.value==44,"End key reaches 2027 view")
	key(KEY_HOME)
	await flush(8)
	check(app.ice_age.visible and app.interface.slider.value==0,"Home key returns to start")
	# A regional view remains the same when the teacher opens its source notice.
	await choose(app,12)
	before=app.interface.slider.value
	click(app.learner_detail_button)
	await flush()
	check(app.learner_dialog.visible and app.interface.slider.value==before,"Source explanation button opens without moving timeline")
	if app.learner_dialog.visible:
		app.learner_dialog.hide()
		app.learner_dialog.confirmed.emit()
		await flush()
		check(root.gui_get_focus_owner()==app.learner_detail_button,"Source close signal restores focus")
	root.size=Vector2i(1024,768)
	await flush(8)
	await choose(app,9)
	if app.espelo_inset.visible:
		var bounds:Rect2=app.interface.root.get_global_rect()
		var inset:Rect2=app.espelo_inset.get_global_rect()
		var timeline:Rect2=app.interface.slider.get_parent().get_parent().get_global_rect()
		check(bounds.encloses(inset) and not inset.intersects(timeline),"Espelo inset fits smaller desktop without covering timeline")
		click(app.espelo_inset.close_button)
		await flush()
		check(not app.espelo_inset.visible,"Espelo Close button works at smaller desktop size")
	# Fit the existing regional map bounds between the actual classroom side panels.
	await choose(app,11)
	for dimensions in [Vector2i(1280,720),Vector2i(1024,768),Vector2i(1440,900),Vector2i(1280,800)]:
		root.size=dimensions
		await flush(8)
		var header:Rect2=app.interface.notice.get_parent().get_global_rect()
		var legend_bounds:Rect2=app.legend.get_global_rect()
		var map_bounds:=Rect2(app.orbit_camera.unproject_position(app.frame_hull[0]),Vector2.ZERO)
		for point in app.frame_hull:map_bounds=map_bounds.expand(app.orbit_camera.unproject_position(point))
		check(map_bounds.position.x>=header.end.x+11.8 and map_bounds.end.x<=legend_bounds.position.x-11.8,"Regional source has gutter beside classroom panels at "+str(dimensions))
		print("PROJECTED BOUNDS ",map_bounds," header ",header," legend ",legend_bounds)
	print("POC-04F classroom input: %d passed, %d failed"%[passed,failed])
	quit(0 if failed==0 else 1)
