extends "res://tests/test_visreis_06X.gd"
## Check the boundary between the real chronology and the scenario.
func _neighbourhoods()->int:
	var n:=0
	for row in board.morgen.wonen.phases:
		if row[0].is_visible_in_tree():n+=1
	return n

func _state()->Array:
	var t=board.morgen
	return [t.year,t.seconds,eye.transform,eye.size,t.kade.pontoon.transform,t.kade.opening,
		t.haven.quay.transform,t.haven.dredger.visible,_neighbourhoods(),t.spui.leaf.transform,
		t.spui.age,t.haven.cranes[2].rotation.y,_traffic()]

# Check both halves of every serviced lot against the very same
# 8 m sign field used by the terrain. Include the four corner cells.
func _dry_sites(t)->bool:
	var mask:=FileAccess.get_file_as_bytes(board.WATER_FILE).to_float32_array()
	if t.haven.sheds.is_empty() or t.wonen.homes.is_empty():return false
	for hall in t.haven.sheds:
		var p:Vector3=hall.position
		for z in range(floori((p.z-33.)/8.),ceili((p.z+33.)/8.)+1):
			for x in range(floori((p.x-31.)/8.),ceili((p.x+31.)/8.)+1):
				if mask[2*((512+z)*1025+512+x)]<=0.:return false
	for p in t.wonen.homes:
		var index:=2*((512+roundi(p.y/8.))*1025+512+roundi(p.x/8.))
		if mask[index]<=16.:return false
	return true

func _run()->void:
	root.size=Vector2i(1280,720)
	app=load(ProjectSettings.get_setting("application/run/main_scene")).instantiate()
	root.add_child(app)
	app.set_process(false)
	board=app.board
	f=app.field
	await flush()
	eye=board.camera
	var t=board.morgen
	var p=app.presentation
	var mesh:Mesh=board.region.ground.mesh
	var limit:float=app.interface.slider.max_value
	await work_book(15)
	check(not t.visible and not t.lesson and t.haven==null and app.future_button.visible,"Heden offers the scenario without loading it")
	var survey:Vector3=board.current
	app.future_button.pressed.emit()
	check(app.work_playing and t.lesson and app.on_bult and p.active and t.is_visible_in_tree(),"Explicit start from Heden")
	if t.haven==null:
		quit(1)
		return
	check(t.year==2027. and t.seconds==0. and survey==board.current,"Start from current camera and town")
	check(_dry_sites(t),"All modelled homes and Port of Urk halls respect the local water mask")
	check(t.ring.size()>300 and t.ring[0]==t.ring[-1],"Closed 1924 ring")
	var area:=0.
	for i in range(1,t.ring.size()):area+=t.ring[i-1].cross(t.ring[i]).y*.5
	print("1924 outline ",t.ring.size()," points, area ",absf(area))
	check(absf(absf(area)-874880.)<3200.,"Contour follows signed 1924 grid within one percent")
	var historical:=true
	var phases:=true
	var stages:=_neighbourhoods()
	var n0:=stages
	var continuous:=true
	var steps:=[0.,0.]
	for i in range(1,441):
		var y:float=t.year
		var before:Vector3=board.current
		app._process(.25)
		var now:Vector3=board.current
		steps[0]=maxf(steps[0],absf(log(now.y/before.y)))
		steps[1]=maxf(steps[1],Vector2(now.x-before.x,now.z-before.z).length()/before.y)
		continuous=continuous and y<=t.year and absf(t.seconds-.25*i)<.001 and eye==board.camera and mesh==board.region.ground.mesh and board.coast_weight==1. and board.urban.visible
		historical=historical and app.selected_date==2027. and app.interface.slider.max_value==limit and board.year==2027.
		var count:=_neighbourhoods()
		phases=phases and count>=stages
		stages=count
		if i in [4,52,84,126,185,228,292,332,396,440]:
			print(t.seconds,"s ",t.year," ",p.date.text," ",board.current," ",count," ",app.work_playing)
	print("Quarter-second max log scale, displacement/span ",steps)
	check(historical and app.journey==app.Leg.OFF,"Scenario never extends the master calendar or full journey")
	check(continuous and steps[0]<.6 and steps[1]<.65,"One terrain and camera, 440 steps, no jump")
	check(phases and n0>0 and n0<stages and stages==t.wonen.phases.size(),"Building phases accumulate")
	check(not app.work_playing and t.year==2040. and t.seconds==110.,"Stop at the comparison")
	check(p.date.text=="2040" and p.era.text=="Toekomstbeeld" and p.elapsed.text.contains("1924"),"Counter distinguishes scenario and identifies old coast")
	check(t.haven.quay.visible and not t.haven.dredger.visible and t.spui.leaf.visible and absf(t.spui.leaf.rotation.x)<.001,"Completed harbour and bridge in this scenario")
	check(p.scenario.visible and not p.slider.visible and p.future.visible,"Independent full-screen scrubber")
	p.scenario.value=21.
	app._process(0.)
	check(t.kade.pontoon.visible and t.kade.opening>.95 and _shown(board.jachthaven.get_children())<80,"Berths vacated before quay work")
	check(not t.haven.quay.visible and not t.spui.crossing.visible,"No future quay or crossing in 2029")
	var quay:=_state()
	_jump(32.)
	check(t.haven.dredger.visible and t.haven.quay.visible and not t.kade.pontoon.visible,"Barge advances with the new quay")
	check(_shown(board.jachthaven.get_children())==80,"Moorings restored")
	_jump(46.)
	check(t.spui.crossing.visible and t.spui.leaf.visible and t.spui.leaf.rotation.x<-.05,"Opening span in motion")
	var bridge:=_state()
	app._process(.25)
	check(bridge==_state(),"Paused scenario is stable")
	app._play()
	app._process(.25)
	check(t.seconds>46. and t.seconds<47.,"Resume inside scenario")
	app._play()
	var paused:=_state()
	app._process(.25)
	check(not app.work_playing and _state()==paused,"Pause button freezes time and the entire view")
	p.tick(0.)
	p.tools.show()
	p.scenario.grab_focus()
	var press:=InputEventKey.new()
	press.pressed=true
	press.keycode=KEY_RIGHT
	p._idle=2.99
	p.capture(press)
	p.tick(.10)
	check(p.tools.visible and p._idle<.2,"Keyboard slider input keeps controls visible")
	p.scenario.release_focus()
	_jump(21.)
	check(quay==_state(),"Rewind recovers camera, vehicles and works")
	_jump(46.)
	check(bridge==_state(),"Seek returns to identical bridge pose")
	_jump(104.)
	app.layers.set_layer("vegetation",false)
	check(_shown(t.spui.groves)==0 and _shown(t.wonen.plantings)==0 and _neighbourhoods()==stages,"Paused map removes planted trees but retains homes")
	app.layers.set_layer("vegetation",true)
	check(_shown(t.spui.groves)>0 and _shown(t.wonen.plantings)>0,"Tree lines return independently")
	app.layers.set_layer("habitation",false)
	check(not _draws(eye,t.spui.leaf) and not _draws(eye,t.haven.quay) and not _draws(eye,t.wonen.phases[0][0]),"Future features obey habitation control")
	app.layers.set_layer("habitation",true)
	app._orient(.39)
	for i in app.FUTURE_STOPS.size():
		var id:int=app.FUTURE_STOPS[i]
		app.bult_buttons[app.bult_buttons.keys()[i]].pressed.emit()
		check(absf(t.seconds-app.FUTURE_SEC[id])<.001 and not app.work_playing and app.topic.text==t.story()[1],"Future bookmark "+str(i+1))
	check(absf(board.bearing-.39)<.001 and t.seconds==110.,"Camera choice retained at panorama")
	app._play()
	check(app.work_playing and t.seconds==0. and t.year==2027. and not t.haven.quay.visible,"Replay only this optional chapter")
	_jump(110.)
	p.future.pressed.emit()
	app._process(0.)
	check(not app.on_bult and not t.lesson and not t.visible and not app.work_playing and p.date.text=="Heden","Back to Heden")
	check(p.slider.visible and not p.scenario.visible and p.era.text=="" and app.interface.slider.max_value==limit,"Ordinary date and slider restored")
	check(not board.surface.get_shader_parameter("future_survey") and is_zero_approx(board.surface.get_shader_parameter("spui_age")),"No future shader state")
	await work_book(app.FUTURE_STOPS[2])
	await work_book(app.X_WEST)
	check(board.zee.lesson and not t.lesson and _shown(board.jachthaven.get_children())==80,"Direct return restores all yachts")
	await work_book(app.FUTURE_STOPS[8])
	await work_book(app.W_BREED)
	check(not t.visible and board.groei.harbour and _connected(board.groei.fish),"1982 remains unchanged")
	await work_book(app.PLAY_TOEKOMST)
	_jump(110.)
	app._toggle_journey()
	check(app.journey==app.Leg.ICE and not t.lesson and not board.visible,"Hele reis still opens in the ice age")
	print("Toekomst 06X1: %d passed, %d failed"%[passed,failed])
	quit(0 if failed==0 else 1)
