extends "res://tests/test_landbouw_06H.gd"
## Follow the actual menu, clock, terrain and camera in both directions.

func _shown(item)->bool:
	return item.renderer.is_visible_in_tree() and _draws(f.regional.camera,item.renderer)

func _traces()->Array:
	var p=f.regional.p14
	var visible_items:=[]
	for item in p.home+p.field+p.drains+p.visit+p.grazing+[p.oxen,p.implement,p.weir,p.hoofmarks]:
		if _shown(item):visible_items.append(item)
	return visible_items

func _positions()->Array:
	var snapshot:=[]
	for item in _traces():
		snapshot.append([item.renderer.mesh.get_instance_id(),item.renderer.transform,item.shadow.transform])
	return snapshot

func _grounded()->bool:
	var r=f.regional
	var p=r.p14
	for item in _traces():
		if not item.renderer.transform.is_finite() or not item.shadow.transform.is_finite():return false
		if item.samples.size()!=9 or p._clearance(r,item,item==p.weir)<=(12. if item==p.weir else 80.):return false
		var point:Vector3=item.renderer.position
		if Vector2(point.x,point.z)!=item.site.p:return false
		var height:float=r.ecology._height(r,item.site)
		if item==p.weir and absf(point.y-.6)>.15:return false
		if item not in [p.weir,p.oxen,p.implement] and not is_equal_approx(point.y,height):return false
	return not _shown(p.oxen) or p.oxen.renderer.transform==p.implement.renderer.transform

func _ridge_layers()->void:
	var r=f.regional
	var p=r.p14
	var initial:=_positions()
	var camera:Transform3D=r.camera.transform
	var gl:=DisplayServer.get_name()!="headless"
	var on:=PackedByteArray()
	if gl:on=await _pixels()
	key(KEY_L)
	await flush()
	click(app.layers.rows.habitation)
	check(_traces()==[p.oxen] and not _draws(r.camera,p.implement.shadow),"Bewoning leaves the cattle without a suspended harness or driver")
	if gl:check(await _pixels()!=on,"Hiding the field changes the regional viewport")
	click(app.layers.rows.habitation)
	click(app.layers.rows.wildlife)
	check(_traces()==p.field+p.drains and not p.oxen.shadow.visible,"Dieren removes the team and its tackle, keeping the furrows")
	if gl:check(await _pixels()!=on,"Removing the team changes the regional viewport")
	click(app.layers.rows.wildlife)
	click(app.layers.rows.vegetation)
	check(not r.ecology.visible and r.paint.get_shader_parameter("ridge_ink")==Vector4.ZERO and _positions()==initial,"Vegetation hides both the marsh wash and tree symbols independently")
	if gl:check(await _pixels()!=on,"Removing bank plants changes the regional viewport")
	click(app.layers.rows.vegetation)
	key(KEY_ESCAPE)
	await flush()
	check(camera==r.camera.transform and not app.moving_time and _positions()==initial,"All layers restore without moving time or camera")
	if gl:check(await _pixels()==on,"Restored field is byte-identical in the actual viewport")

func _run()->void:
	root.size=Vector2i(1280,720)
	app=load(ProjectSettings.get_setting("application/run/main_scene")).instantiate()
	root.add_child(app)
	app.set_process(false)
	board=app.board
	f=app.field
	await flush()
	var r=f.regional
	var p=r.p14
	var camera:Camera3D=r.camera
	var ground:Mesh=r.ground.mesh
	check(not p.inspect and not p.visible,"The optional trip is off at launch")
	await work_book(app.PLAY_RIDGE)
	check(app.presentation.active and app.journey==app.Leg.OFF and app.moving_time and app.selected_date==-3649.,"Optional chapter starts on the ridge in 3650 BCE")
	_quarter_steps(24)
	var house:=_positions()
	var lens:Vector3=r.framing
	check(app.selected_date==-3599. and _traces()==p.home and _grounded(),"Only the house and its yard in 3600 BCE")
	_quarter_steps(48)
	check(app.selected_date==-3049. and _traces().is_empty() and r.ecology.visible and r.paint.get_shader_parameter("ridge_yard")==Vector4.ZERO,"Wet woodland between occupations, no lingering yard")
	_quarter_steps(52)
	var field_state:=_positions()
	check(app.selected_date==-2399. and r.framing==lens and _traces()==p.field+p.drains+[p.oxen,p.implement] and _grounded(),"The later field, ard, team and ditches share the same view in 2400 BCE")
	key(KEY_SPACE)
	await flush()
	_quarter_steps(4)
	check(not app.moving_time and _positions()==field_state and app.selected_date==-2399.,"Space pauses the field scene")
	key(KEY_SPACE)
	await flush()
	_quarter_steps(32)
	check(app.selected_date==-2199. and _traces()==p.drains,"The western ditches outlast cultivation")
	_quarter_steps(20)
	check(app.selected_date==-1999. and _traces().is_empty(),"No bridge of continuous occupation between examples")
	_quarter_steps(36)
	var bank:=_positions()
	check(app.selected_date==-1799. and _traces()==p.visit+p.grazing+[p.weir,p.hoofmarks] and r.framing==lens and _grounded(),"Low-water visits with cattle and a fishing illustration in 1800 BCE")
	_quarter_steps(24)
	check(app.selected_date==-1699. and _traces().is_empty(),"The visits end before the pullback")
	_quarter_steps(16)
	var size:float=r.camera.size
	var continuous:=true
	for i in 68:
		_quarter_steps(1)
		continuous=continuous and r.camera==camera and r.ground.mesh==ground and r.camera.size>=size and r.camera.size<size*1.14
		size=r.camera.size
	check(continuous and r.framing==r.LAKES,"Gradual return to the original lakes extent on the same terrain and camera")
	check(app.selected_date==-1249. and app.valley_clock<0. and not app.moving_time and r.paint.get_shader_parameter("ridge_ink")==Vector4.ZERO,"After 80 seconds time stops at 1250 BCE without a local colour patch")
	await work_book(app.RIDGE_FIELD)
	check(field_state==_positions() and r.framing==lens and not app.moving_time,"Manual field bookmark matches the moving chapter")
	await _ridge_layers()
	var framed:=true
	for angle in ["tilt","top"]:
		f.move_to("region",angle,0.)
		for i in 12:
			app._orient(i*TAU/12.)
			for item in _traces():
				var pos:Vector2=r.camera.unproject_position(item.renderer.position)
				framed=framed and Rect2(18.,36.,1244.,648.).has_point(pos)
			framed=framed and _positions()==field_state
	check(framed,"Twelve bearings at both inclinations keep every field symbol in view")
	app._orient(0.)
	f.move_to("region","tilt",0.)
	var valid:=true
	var visits:=0
	var fields:=0
	for year in range(-3709,-1688,10):
		app.pick_year(year)
		valid=valid and _grounded()
		if _shown(p.weir):visits+=1
		if _shown(p.oxen):fields+=1
	check(valid and visits>=27 and fields>=32,"All dry symbols and fishing stakes stay on their respective sides of the channel")
	for mark in [app.RIDGE_VISIT,app.RIDGE_HOME,app.RIDGE_FIELD]:
		await work_book(mark)
		var ref:Array={app.RIDGE_VISIT:bank,app.RIDGE_HOME:house,app.RIDGE_FIELD:field_state}[mark]
		check(_positions()==ref and r.framing==lens,"The same transforms return at "+app.interface.date_label.text)
	await work_book(app.RIDGE_VISIT)
	app.layers.set_layer("wildlife",false)
	check(_traces()==p.visit+[p.weir],"Cattle and hoofprints share the animal switch")
	app.layers.set_layer("wildlife",true)
	app.layers.set_layer("habitation",false)
	check(_traces()==p.grazing+[p.hoofmarks],"Hiding low-water visits also hides the fish weir")
	app.layers.set_layer("habitation",true)
	await work_book(app.HUNEBED)
	check(not p.inspect and not p.visible and app.topic.text=="Hunebedden in Drenthe","Earlier Drenthe note remains available without the close-up")
	await work_book(app.PLAY_RIDGE)
	_quarter_steps(24)
	app.pick_year(1832.)
	_quarter_steps(4)
	check(app.selected_date==1832. and app.valley_clock<0. and not app.moving_time and not p.visible and board.surface.get_shader_parameter("ridge_yard")==Vector4.ZERO,"Manual scrubbing leaves no yard or running chapter in 1832")
	await work_book(app.RIDGE_HOME)
	check(house==_positions() and r.camera==camera and r.ground.mesh==ground,"Returning from Urk reuses the house, terrain and camera")
	print("Schokland 06I: %d passed, %d failed"%[passed,failed])
	quit(0 if failed==0 else 1)
