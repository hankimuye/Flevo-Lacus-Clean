extends "res://tests/test_landbouw_06H.gd"
## Compare the chapter, bookmarks and ordinary timeline on the native grids.
var sea
var travel
var terrain
var lens
var continuity:=true
var wet:=true
var widest:=0.
var pan:=0.

func _afloat(boat:Node3D)->bool:
	if not boat.is_visible_in_tree() or not boat.transform.is_finite():return false
	if travel.clearance(sea,boat)<80. or absf(boat.position.y-1.3)>.01:return false
	# Include the bow, oar tips and wake, independently of the runtime test.
	for piece:MeshInstance3D in boat.get_children():
		var box:=piece.mesh.get_aabb()
		for i in 8:
			var p:Vector3=boat.transform*box.get_endpoint(i)
			if sea.sample_at(p.x,p.z)>=-65.:return false
	return true

func _clock(steps:int)->void:
	for i in steps:
		var old:Vector3=sea.framing
		var year:float=app.selected_date
		_quarter_steps(1)
		var frame:Vector3=sea.framing
		widest=maxf(widest,absf(log(frame.y/old.y)))
		pan=maxf(pan,Vector2(frame.x-old.x,frame.z-old.z).length()/old.y)
		continuity=continuity and sea.camera==lens and sea.ground.mesh==terrain and app.selected_date>=year and one_canvas()
		if travel.dugout.is_visible_in_tree():wet=wet and _afloat(travel.dugout)
		if travel.vessel.is_visible_in_tree():wet=wet and _afloat(travel.vessel)

func _filtered(boat:Node3D,shown:bool)->bool:
	for child in boat.get_children():
		if (child.is_visible_in_tree() and _draws(lens,child))!=shown:return false
	return true

func _vessel_layers()->void:
	var gl:=DisplayServer.get_name()!="headless"
	var on:=PackedByteArray()
	if gl:on=await _pixels()
	var frame:Transform3D=lens.transform
	var pose:Transform3D=travel.vessel.transform
	key(KEY_L)
	await flush()
	click(app.layers.rows.habitation)
	check(_filtered(travel.vessel,false) and sea.ecology.visible and _draws(lens,sea.ground),"Bewoning hides ship, crew and wake, leaving wetland and terrain")
	if gl:check(await _pixels()!=on,"Ship and wake disappear from the rendered viewport")
	click(app.layers.rows.habitation)
	click(app.layers.rows.wildlife)
	check(_filtered(travel.vessel,true),"Dieren does not hide the crew")
	click(app.layers.rows.vegetation)
	check(_filtered(travel.vessel,true) and not sea.ecology.visible and sea.paint.get_shader_parameter("lake_detail")>0.,"Begroeiing hides reeds and wet woodland but retains surface detail")
	if gl:check(await _pixels()!=on,"Hiding the wet woodland changes the actual viewport")
	click(app.layers.rows.vegetation)
	click(app.layers.rows.wildlife)
	key(KEY_ESCAPE)
	await flush()
	check(frame==lens.transform and pose==travel.vessel.transform and app.selected_date==100. and not app.moving_time,"Restoring the three layers preserves the paused view")
	if gl:check(await _pixels()==on,"All layers restored byte for byte")

func _rotate(boat:Node3D)->bool:
	var place:=boat.transform
	var valid:=true
	for side in ["tilt","top"]:
		f.move_to("region",side,0.)
		for i in 12:
			app._orient(i*TAU/12.)
			for piece:MeshInstance3D in boat.get_children():
				var box:=piece.mesh.get_aabb()
				for j in 8:
					var v:Vector3=boat.transform*box.get_endpoint(j)
					var px:Vector2=lens.unproject_position(v)
					valid=valid and Rect2(24.,62.,1232.,576.).has_point(px)
			valid=valid and boat.transform==place and _afloat(boat)
	app._orient(0.)
	f.move_to("region","tilt",0.)
	return valid

func _run()->void:
	root.size=Vector2i(1280,720)
	app=load(ProjectSettings.get_setting("application/run/main_scene")).instantiate()
	root.add_child(app)
	app.set_process(false)
	board=app.board
	f=app.field
	await flush()
	sea=f.regional
	travel=sea.travel
	terrain=sea.ground.mesh
	lens=sea.camera
	check(not travel.inspect and not travel.visible,"No vessel on the opening ice map")
	await work_book(app.RIDGE_LAKES)
	var start:Vector3=sea.framing
	await work_book(app.PLAY_FLEVO)
	check(start==sea.framing and app.selected_date==-1249. and app.moving_time and app.journey==app.Leg.OFF,"Optional chapter joins the 1250 BCE lakes overview without a cut")
	_clock(80)
	var canoe:Transform3D=travel.dugout.transform
	check(app.selected_date==-599. and _afloat(travel.dugout) and not travel.vessel.visible and sea.ecology.visible,"At 600 BCE the oak dugout is on open water in the east")
	key(KEY_SPACE)
	await flush()
	_quarter_steps(4)
	check(not app.moving_time and travel.dugout.transform==canoe and app.selected_date==-599.,"Pausing also stops the paddler")
	key(KEY_SPACE)
	await flush()
	_clock(76)
	var divide:Vector3=sea.framing
	var land:=true
	for x in range(-17300,-2800,128):
		land=land and sea.sample_at(x,0.)>0.
	check(land and app.selected_date==-499. and sea.labels.north_lake.visible and sea.labels.south_lake.visible,"A dry peat divide separates the two named basins at 500 BCE")
	_clock(60)
	check(app.selected_date==-399. and sea.framing==divide and sea.sample_at(-9728.,896.)<0.,"The illustrated opening reaches the narrow point around 400 BCE")
	_clock(52)
	var water:=true
	for z in range(-7100,7000,64):
		water=water and sea.sample_at(-9728.,z)<0.
	check(water and app.selected_date==-249. and sea.framing==divide,"By 250 BCE a continuous wet transect crosses the former divide in the same frame")
	_clock(92)
	var ship:Transform3D=travel.vessel.transform
	check(app.selected_date==100. and _afloat(travel.vessel) and not travel.dugout.visible,"A single Roman-era boat on the western channel at 100 CE")
	_clock(80)
	check(app.selected_date==350. and not app.moving_time and app.valley_clock<0. and not travel.visible,"The 110-second chapter ends on the regional map")
	check(sea.lake_name.visible and sea.lake_name.text=="Lacus Flevo" and not sea.labels.north_lake.visible and not sea.labels.south_lake.visible,"One name for the connected waters, with no overlapping earlier names")
	check(wet,"The illustrated boats and wakes stay on water throughout playback")
	print("Maximum quarter-second camera changes, logarithmic zoom ",widest,", relative pan ",pan)
	check(continuity and widest<.19 and pan<.19,"One camera, ground mesh and canvas with continuous time and bounded camera changes")
	await work_book(app.ROMAN_SHIP)
	check(ship==travel.vessel.transform and not app.moving_time,"Rewinding via the Roman bookmark restores the same hull transform")
	await _vessel_layers()
	check(_rotate(travel.vessel),"Twelve angles and the overhead view retain the whole Roman vessel")
	await work_book(app.DUGOUT)
	check(_rotate(travel.dugout) and canoe==travel.dugout.transform,"The dugout also remains in frame under full rotation and tilt")
	app.layers.set_layer("habitation",false)
	check(_filtered(travel.dugout,false),"The dugout and its wake share the habitation switch")
	await work_book(app.ROMAN_SHIP)
	check(_filtered(travel.vessel,false) and ship==travel.vessel.transform,"Changing dates with Bewoning off leaves the vessel hidden")
	app.layers.set_layer("habitation",true)
	await work_book(app.DIVIDE)
	check(divide==sea.framing and app.selected_date==-499.,"500 BCE shortcut matches the chapter")
	await work_book(app.CHANNEL)
	check(divide==sea.framing and app.selected_date==-249.,"250 BCE shortcut keeps exactly the same view")
	await work_book(app.SILVER)
	check(not travel.inspect and not app.presentation.active and app.topic.text=="Zilver in het Urkerbos" and "elf" in app.intro.text,"Urk coin report opens only in the reading panel")
	check(app.intro.position.y+app.intro.get_minimum_size().y<=app.key_box.position.y,"Coin caption clears the legend")
	var names:=true
	for pair in [[100.,"Lacus Flevo"],[30.,""],[420.,"Lacus Flevo"],[520.,""],[800.,"Almere"],[1250.,"Zuiderzee"],[-499.,""],[100.,"Lacus Flevo"]]:
		app.pick_year(pair[0])
		var actual:String=sea.lake_name.text if sea.lake_name.visible else ""
		names=names and actual==pair[1]
		if actual!="":names=names and sea.sample_at(sea.WATER_NAME.x,sea.WATER_NAME.z)<-1000.
	check(names,"Roman, early medieval and later names follow their own periods and a submerged anchor")
	await work_book(app.PLAY_FLEVO)
	_clock(80)
	app.pick_year(1832.)
	_quarter_steps(4)
	check(not app.moving_time and app.selected_date==1832. and not travel.visible and app.valley_clock<0. and board.surface.get_shader_parameter("lake_detail")==0.,"Manual navigation leaves the chapter, boats and close-up water behind")
	await work_book(app.RIDGE_HOME)
	check(sea.p14.visible and not travel.inspect and not travel.visible and sea.ground.mesh==terrain and sea.camera==lens,"The Schokland chapter still opens independently on the same terrain")
	print("Vaarwater 06J: %d passed, %d failed"%[passed,failed])
	quit(0 if failed==0 else 1)
