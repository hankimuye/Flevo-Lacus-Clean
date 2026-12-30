extends "res://tests/test_landbouw_06H.gd"
## Drive the same chapter, dates and layers as the viewer.
var dorp
var eye:Camera3D

func _shown(parts:Array)->int:
	var n:=0
	for p in parts:
		if p.is_visible_in_tree():n+=1
	return n

func _state()->Array:
	var state:=[board.current,eye.transform,eye.size,board.precinct.phase_pair,
		board.surface.get_shader_parameter("village_works"),board.surface.get_shader_parameter("hall_parts")]
	for p in dorp.get_children():
		if p is MeshInstance3D:state.append(p.transform if p.visible else null)
	return state

func _at_second(s:float)->void:
	app._seek_works(s*app.seek.max_value/app.DURATION_V)

func _run()->void:
	root.size=Vector2i(1280,720)
	app=load(ProjectSettings.get_setting("application/run/main_scene")).instantiate()
	root.add_child(app)
	app.set_process(false)
	board=app.board
	f=app.field
	await flush()
	dorp=board.dorp
	eye=board.camera
	var original:Mesh=board.region.ground.mesh
	check(not dorp.visible and not dorp.lesson,"Chapter inactive on startup")
	await work_book(app.PLAY_DORP)
	check(dorp.lesson and app.work_playing and app.on_bult and app.presentation.active and app.journey==app.Leg.OFF,"Optional chapter from main menu")
	check(board.year==1818. and board.precinct.phase_pair.x<0. and not board.precinct.new_quays.visible,"Roadstead before the harbour")
	var continuous:=true
	var step:=0.
	var shift:=0.
	for y in [1834.,1837.,1856.]:
		var early:Vector3=board.precinct._phase(y-.1,0.)
		var work:Vector3=board.precinct._phase(y+.54,0.)
		var end:Vector3=board.precinct._phase(y+.95,0.)
		check(early.z==0. and work.z>0. and work.z<1. and end.x==early.y,"Work begins within the documented year "+str(int(y)))
	var saved:=[]
	var base:Transform3D
	var clock:Transform3D
	var low:=0.
	for i in range(1,441):
		var prev:Vector3=board.current
		var year:float=board.year
		app._process(.25)
		var now:Vector3=board.current
		continuous=continuous and eye==board.camera and original==board.region.ground.mesh and board.year>year and board.precinct.active and dorp.visible
		shift=maxf(shift,Vector2(now.x-prev.x,now.z-prev.z).length()/prev.y)
		step=maxf(step,absf(log(now.y/prev.y)))
		match i:
			20:check(board.precinct.new_quays.visible and board.precinct.phase_pair.z>0. and board.precinct.phase_pair.z<1.,"Building the first dams")
			36:check(board.precinct.phase_pair.x==0.,"1819 harbour")
			72:check(board.precinct.phase_pair.x==2.,"1834 enlargement")
			104:check(_shown(dorp.neighbours)>0 and dorp.doorway.visible and not dorp.hall.visible and board.amstel.church.visible,"1836 service precedes the first hall")
			156:check(dorp.old_light.visible and dorp.tower[0].visible and dorp.old_light.position.distance_to(dorp.tower[0].position)>18. and not board.amstel.oil.is_visible_in_tree(),"Square and round towers on distinct sites")
			168:check(not dorp.old_light.visible and dorp.tower[0].visible,"Before the lighting of the lantern")
			180:check(dorp.tower[1].visible and not dorp.old_light.visible and _shown(dorp.tower)==1,"Round lighthouse in use")
			220:check(dorp.hall.visible and not dorp.rear.visible and not dorp.bell.visible,"1851 hall alone")
			248:check(board.precinct.phase_pair.x==3. and board.precinct.phase_pair.z>0. and board.precinct.phase_pair.z<1.,"Construction of Westhaven")
			264:check(board.precinct.phase_pair.x==4.,"Two basins")
			300:
				base=dorp.rear.transform
				check(dorp.rear.visible and dorp.hall.visible and not dorp.bell.visible,"1867 extension")
			320:
				clock=dorp.bell.transform
				check(dorp.bell.visible and not dorp.steeple.visible and dorp.rear.transform==base,"1870 bell")
			344:
				check(not dorp.hall.visible and not dorp.large.visible and dorp.rear.visible and dorp.bell.visible,"1885 only the older hall is demolished")
				saved=_state()
			364:check(dorp.large.visible and dorp.bell.transform==clock and dorp.rear.transform==base and dorp.tower[2].visible,"Same bell and extension with the new hall")
			400:
				low=dorp.tower[2].position.y+dorp.Light.lens_height(2)
				check(dorp.tower[2].visible and not dorp.tower[3].visible,"Original shaft still in 1900")
			424:
				var high:float=dorp.crown.position.y+dorp.Light.lens_height(3)
				check(dorp.tower[3].visible and dorp.crown.visible and high-low>5. and high-low<5.5 and dorp.crown.scale==Vector3.ONE,"Raised lighthouse keeps optic proportions")
	print("Maximum shift per 0.25 s ",shift," log zoom ",step)
	check(continuous and step<.32 and shift<.29,"Same camera and ground through 440 quarter seconds")
	check(floori(board.year)==1901 and not app.work_playing and app.seek.get_parent().get_child(1).text=="1901","Chapter endpoint")
	_at_second(86.)
	check(_state()==saved,"Backward seek reproduces demolition frame")
	app._orient(.92)
	check(eye.transform!=saved[1] and dorp.rear.transform==base,"Orbit without moving the church")
	app._orient(0.)
	board.set_camera("urk",true,0.)
	check(eye.basis.z.y>.999 and dorp.rear.transform==base,"Overhead view")
	board.set_camera("urk",false,0.)
	for id in app.DORP_DATES:
		if id==app.PLAY_DORP:continue
		await work_book(id)
		check(not app.work_playing and dorp.lesson and absf(board.year-app.DORP_DATES[id])<.00001,"Menu date "+str(id))
		check(app.topic.text==dorp.story(board.year)[1] and app.intro.text==dorp.story(board.year)[2],"Side text "+str(id))
	for i in app.DORP_STOPS.size():
		app.bult_buttons[app.bult_buttons.keys()[i]].pressed.emit()
		check(absf(board.year-app.DORP_DATES[app.DORP_STOPS[i]])<.00001,"Shortcut "+str(i))
	app.layers.set_layer("habitation",false)
	check(not _draws(eye,dorp.crown) and not _draws(eye,dorp.large) and _draws(eye,board.precinct.old_quays),"Hide both landmarks while retaining quays")
	await work_book(app.DORP_AFSCHEIDING)
	check(not _draws(eye,dorp.neighbours[0]) and board.surface.get_shader_parameter("hide_habitation"),"Gathering obeys layer")
	app.layers.set_layer("habitation",true)
	check(_draws(eye,dorp.neighbours[0]),"Restore people")
	_at_second(110.)
	app._play()
	check(app.work_playing and board.year==1818. and dorp.lesson,"Replay from the first view")
	await work_book(app.UK_FLEET)
	check(not dorp.lesson and board.fish.lesson and dorp.large.is_visible_in_tree() and dorp.tower[2].is_visible_in_tree(),"Shared buildings in fleet chapter")
	await work_book(app.FIRST_DOCK)
	check(board.amstel.oil.is_visible_in_tree() and not dorp.old_light.visible and _shown(dorp.tower)==0,"Single square beacon on the cadastral view")
	await work_book(1856)
	check(dorp.hall.is_visible_in_tree() and not dorp.lesson and board.port_only and board.precinct.phase_pair.x==4.,"Standard harbour bookmark")
	app._open_urk(1909.,false)
	check(dorp.bell.is_visible_in_tree() and not dorp.steeple.visible and dorp.crown.visible,"Small bell retained after the lighthouse rises")
	app._open_urk(1911.,false)
	check(dorp.steeple.is_visible_in_tree() and not dorp.bell.visible and dorp.large.visible,"Taller turret on the normal timeline")
	app._open_urk(1950.,false)
	check(dorp.large.is_visible_in_tree() and not dorp.window.visible,"Before the round window")
	app._open_urk(1952.,false)
	check(not dorp.large.visible and dorp.window.is_visible_in_tree() and dorp.steeple.visible,"Round window and taller turret")
	await work_book(app.ROWING)
	check(not dorp.visible and not dorp.lesson and board.surface.get_shader_parameter("church_site")==0.,"Reset on prehistoric map")
	print("Dorp 06S: %d passed, %d failed"%[passed,failed])
	quit(0 if failed==0 else 1)
