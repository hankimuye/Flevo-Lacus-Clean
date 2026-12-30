extends "res://tests/test_verblijf_06G.gd"
## The ordinary viewer, its period menu, both natural layers and the
## existing chapter clock. No artificial terrain or new time source.

func _group_state()->Array:
	var farm=f.regional.farming
	var state:=[]
	for item in farm.fields+farm.herd+farm.fishing:
		if item.renderer.is_visible_in_tree():
			state.append([item.renderer.mesh.get_instance_id(),item.renderer.transform,item.shadow.transform])
	return state

func _supported()->bool:
	var r=f.regional
	var farm=r.farming
	for item in farm.fields+farm.herd+farm.fishing:
		if not item.renderer.is_visible_in_tree():continue
		if not item.shadow.is_visible_in_tree():return false
		var water:bool=item==farm.boat
		if farm._clearance(r,item,water)<=(8. if water else 95.):return false
		var tr:Transform3D=item.renderer.transform
		if not tr.is_finite() or not item.shadow.transform.is_finite():return false
		if water and absf(tr.origin.y-.9)>.15:return false
		if not water and not is_equal_approx(tr.origin.y,r.ecology._height(r,item.site)):return false
	return true

func _all_visible(group:Array,expected:bool)->bool:
	for item in group:
		for part in [item.renderer,item.shadow]:
			var shown:bool=part.is_visible_in_tree() and _draws(f.regional.camera,part)
			if shown!=expected:return false
	return true

func _quarter_steps(count:int)->void:
	for i in count:
		app._process(.25)
		if f.running:f.advance(.25)
		if f.switching:f.advance_change(.25)

func _layer_test()->void:
	var r=f.regional
	var farm=r.farming
	var scene:=_group_state()
	var angle:Transform3D=r.camera.transform
	var gl:=DisplayServer.get_name()!="headless"
	var on:=PackedByteArray()
	if gl:on=await _pixels()
	key(KEY_L)
	await flush()
	click(app.layers.rows.habitation)
	check(_all_visible(farm.fields+farm.fishing+r.camps.levee,false) and _all_visible(farm.herd,true),"Bewoning hides crop, equipment, people, canoe and hut while keeping animals")
	if gl:check(await _pixels()!=on,"Hiding habitation changes the rendered view")
	click(app.layers.rows.habitation)
	click(app.layers.rows.wildlife)
	check(_all_visible(farm.herd,false) and _all_visible(farm.fields+farm.fishing+r.camps.levee,true),"Dieren controls livestock independently of fields and boat")
	if gl:check(await _pixels()!=on,"Hiding animals changes the rendered view")
	click(app.layers.rows.vegetation)
	check(not r.ecology.visible and _all_visible(farm.fields+farm.fishing,true),"Crops remain with wild vegetation turned off")
	click(app.layers.rows.wildlife)
	click(app.layers.rows.vegetation)
	key(KEY_ESCAPE)
	await flush()
	check(scene==_group_state() and angle==r.camera.transform and not app.moving_time,"All three layers restore in place while paused")
	if gl:check(await _pixels()==on,"After all switches the regional viewport is byte-identical")

func _run()->void:
	root.size=Vector2i(1280,720)
	app=load(ProjectSettings.get_setting("application/run/main_scene")).instantiate()
	root.add_child(app)
	app.set_process(false)
	board=app.board
	f=app.field
	await flush()
	var r=f.regional
	var farm=r.farming
	var camera:Camera3D=r.camera
	var ground:Mesh=r.ground.mesh
	check(not farm.visible,"No farming on the opening ice map")
	await work_book(app.PLAY_FARM)
	check(app.presentation.active and app.journey==app.Leg.OFF and app.moving_time and app.selected_date==-4259.,"Optional chapter starts on the levee in 4260 BCE")
	check(_all_visible(farm.fishing,true) and _all_visible(farm.herd+farm.fields,false) and not r.camps.visible,"Water transport and food gathering precede cultivation")
	_quarter_steps(54)
	check(app.selected_date==-4209. and farm.fields[0].renderer.visible and not farm.herd[0].renderer.visible and _supported(),"Crops appear before cattle at 4210 BCE")
	key(KEY_SPACE)
	await flush()
	var date:float=app.selected_date
	_quarter_steps(4)
	check(not app.moving_time and app.selected_date==date,"Space pauses the farming chapter")
	key(KEY_SPACE)
	await flush()
	_quarter_steps(70)
	check(app.selected_date==-4149. and _all_visible(farm.fields+farm.herd+farm.fishing+r.camps.levee,true),"In 4150 BCE the older activities and farming share one bank")
	var active:=_group_state()
	_quarter_steps(20)
	check(not app.moving_time and app.valley_clock<0. and app.selected_date==-4129.,"36 second chapter stops at 4130 BCE")
	await work_book(app.LEVEE_EXAMPLE)
	check(_group_state()==active and _supported(),"Manual bookmark and chapter reach the same terrain and meshes")
	await _layer_test()
	var framed:=true
	for angle in ["tilt","top"]:
		f.move_to("urk",angle,0.)
		for i in 12:
			app._orient(i*TAU/12.)
			for item in farm.fields+farm.fishing+farm.herd:
				var pos:Vector2=r.camera.unproject_position(item.renderer.position)
				framed=framed and Rect2(24.,38.,1232.,644.).has_point(pos)
			framed=framed and _group_state()==active
	check(framed,"Twelve bearings and both camera angles keep the scene in frame")
	app._orient(0.)
	f.move_to("urk","tilt",0.)
	var valid:=true
	var boat_dates:=0
	var simultaneous:=0
	for year in range(-4329,-3977,2):
		_at_year(year)
		valid=valid and _supported()
		if farm.boat.renderer.is_visible_in_tree():boat_dates+=1
		if _all_visible(farm.fields+farm.herd+farm.fishing,true):simultaneous+=1
	check(valid and boat_dates>115 and simultaneous>60,"Hull stays in the channel and all land symbols stay dry throughout the transition")
	check(_group_state().is_empty(),"No lingering objects beyond the example")
	_at_year(-4149.)
	check(active==_group_state(),"Rewinding returns every object to its previous position")
	await work_book(app.FARM_EXAMPLE)
	check(app.selected_date==-4209. and not app.moving_time and _all_visible(farm.herd,false) and _all_visible(farm.fishing,true),"Earlier bookmark pauses before the livestock example")
	await work_book(app.HUNEBED)
	check(not app.presentation.active and not app.moving_time and app.selected_date==-3299. and app.topic.text=="Hunebedden in Drenthe","Drenthe bookmark opens the normal reading panel at 3300 BCE")
	check("trechterbekercultuur" in app.intro.text and "Emmeloord" in app.intro.text and "3.400" in app.evidence.text and "3.000" in app.evidence.text,"Caption connects the building period to fishing at Emmeloord")
	check(app.intro.position.y+app.intro.get_minimum_size().y<=app.key_box.position.y and not farm.visible,"Caption clears the legend and Swifterbant symbols are gone")
	var period:=true
	for t in [-3400.,-3399.,-3050.,-2999.,-2998.,-3849.,-2749.,-3299.]:
		app.pick_year(t)
		period=period and (("Hunebedden" in app.topic.text)==(t>=-3399. and t<=-2999.))
	check(period,"Both directions respect 3400 through 3000 BCE, including astronomical year numbering")
	await work_book(app.PLAY_FARM)
	_quarter_steps(34)
	app.pick_year(1832.)
	_quarter_steps(4)
	check(not farm.visible and app.valley_clock<0. and not app.moving_time and app.selected_date==1832.,"Choosing a different year releases the optional chapter")
	await work_book(app.LEVEE_EXAMPLE)
	check(r.camera==camera and r.ground.mesh==ground and active==_group_state(),"Return from the village reuses the terrain, camera and farming symbols")
	print("Landbouw 06H: %d passed, %d failed"%[passed,failed])
	quit(0 if failed==0 else 1)
