extends "res://tests/test_landbouw_06H.gd"
## Use the real menu, control signals and the ordinary map clock.
var q
var a
var camera_q:Camera3D
var river:Mesh
var land_min:=INF
var ton_min:=INF
var shift_max:=0.
var size_max:=0.
var steady:=true
var water:=true
var ground:=true
var seen:=0
var turned:=false
var boat_min:=INF
var at_sea:=false
var at_church:=false
var inspector:=false
var mediation:=false

func _count(group:Array)->int:
	var n:=0
	for item in group:
		if item.is_visible_in_tree():n+=1
	return n

func _place()->Array:
	return [board.year,board.current,camera_q.transform,camera_q.size,q.merchant.transform,q.tender.transform,
		q.marks[1].transform,board.surface.get_shader_parameter("voc_wake"),_count(q.walkers)]

func _measure()->void:
	var eye:Vector3=board.current
	var t:float=board.year
	app._process(.25)
	var next:Vector3=board.current
	shift_max=maxf(shift_max,Vector2(eye.x-next.x,eye.z-next.z).length()/eye.y)
	size_max=maxf(size_max,absf(log(next.y/eye.y)))
	steady=steady and camera_q==board.camera and river==board.region.ground.mesh and board.year>=t and board.showing_early and board.island_focus==1. and board.precinct.active
	for item in [q.keeper,q.store,q.goods]+q.walkers+q.party:
		if not item.is_visible_in_tree():continue
		var p:=Vector2(item.position.x,item.position.z)
		land_min=minf(land_min,a.banks.distance_at(p))
		ground=ground and is_equal_approx(item.position.y,a.banks.height_at(p))
	if q.goods.is_visible_in_tree():mediation=mediation or _count(q.party)==4 and not q.merchant.visible
	if board.year<1630.:at_church=at_church or _count(q.walkers)==4
	if board.year>1661.85 and board.year<1661.95:inspector=inspector or _count(a.guests)==5 and _count(q.walkers)==0
	var wake:Vector4=board.surface.get_shader_parameter("voc_wake")
	if not q.merchant.visible:
		water=water and wake==Vector4.ZERO
		return
	seen+=1
	var s:=Vector2(q.merchant.position.x,q.merchant.position.z)
	var dir:=Vector2.from_angle(-q.merchant.rotation.y)
	water=water and floori(board.year)==1680 and s.distance_to(Vector2(wake.x,wake.y))<.1
	water=water and dir.dot(Vector2.from_angle(wake.z))>.999 and dir.y<0. and wake.w>0.
	water=water and s.x< -3000. and (s.x> -4600. or absf(s.y-400.)>2000.)
	if dir.x>0.:at_sea=true
	if at_sea and dir.x<0.:turned=true
	# A conservative circle around the whole ship, including the bowsprit.
	for mark in q.marks:
		var p:=Vector2(mark.position.x,mark.position.z)
		ton_min=minf(ton_min,p.distance_to(s)-.85*wake.w-.4*mark.scale.x)
	if q.tender.visible:
		var skiff:=Vector2(q.tender.position.x,q.tender.position.z)
		boat_min=minf(boat_min,s.distance_to(skiff)-.85*wake.w-.12*q.tender.scale.x)
		ton_min=minf(ton_min,skiff.distance_to(q.BUOYS[3])-.12*q.tender.scale.x-.4*q.marks[3].scale.x)

func _run()->void:
	root.size=Vector2i(1280,720)
	app=load(ProjectSettings.get_setting("application/run/main_scene")).instantiate()
	root.add_child(app)
	app.set_process(false)
	f=app.field
	board=app.board
	await flush()
	a=board.amstel
	q=board.pilot
	camera_q=board.camera
	river=board.region.ground.mesh
	check(not q.visible and not q.lesson,"No chapter at startup")
	await work_book(app.PLAY_PILOT)
	check(app.work_playing and app.on_bult and q.lesson and app.presentation.active and app.journey==app.Leg.OFF,"Optional passage in same viewer")
	check(a.fire.is_visible_in_tree() and q.keeper.is_visible_in_tree() and not a.ship.visible and not q.merchant.visible,"Keeper precedes both ships")
	var captured:=[]
	for i in 440:
		_measure()
		if i==291:captured=_place()
	print("Camera quarter second shift ",shift_max," log size ",size_max," land margin ",land_min)
	print("Crossing poses ",seen," marker margin ",ton_min," tender to ship ",boat_min)
	check(steady and shift_max<.16 and size_max<.16,"Continuous camera and pinned island for entire journey")
	check(ground and land_min>4. and land_min<INF,"All walkers and cargo supported on land")
	check(at_church and inspector and mediation,"Early group, Amsterdam visit and Samuel dispute")
	check(turned and water and seen>118 and seen<134,"Ship goes northeast then northwest along the channel in one example year")
	check(ton_min>0. and boat_min>0. and boat_min<INF,"Positive clearance to tonnen and tender")
	check(not app.work_playing and is_equal_approx(board.year,1705.9) and _count(q.walkers)==13,"Finish at same hill church")
	check(app.seek.get_parent().get_child(1).text=="1705","Local stop matches the slider")
	app._seek_works(73.*app.seek.max_value/app.DURATION_V)
	check(captured==_place(),"Scrub restores ship, camera, buoys and wake")
	var bearing_before:Transform3D=camera_q.transform
	app._orient(.68)
	check(camera_q.transform!=bearing_before and q.merchant.transform==captured[4],"User orbit independent of ship")
	app._orient(0.)
	board.set_camera("urk",true,0.)
	check(camera_q.basis.z.y>.999 and q.merchant.visible,"Overhead chart")
	board.set_camera("urk",false,0.)
	for id in app.PILOT_STOPS:
		await work_book(id)
		check(not app.work_playing and q.lesson and is_equal_approx(board.year,app.PILOT_DATES[id]),"Menu stop "+str(id))
		match id:
			app.PREACHER:check(a.old.visible and not a.church.visible and _count(q.walkers)==4,"1628 first minister")
			app.SERMON:check(a.old.visible and _count(q.walkers)==9 and not q.goods.visible,"Sermon comes before inspection")
			app.PILOTAGE:check(_count(a.guests)==5 and not q.goods.visible,"1661 inspection")
			app.SAMUEL:check(q.goods.visible and not q.merchant.visible and _count(q.party)==4,"Goods and mediation separate from VOC")
			app.MARKS:check(_count(q.marks)==6 and q.tender.visible and q.merchant.visible,"Service at ton and passing VOC")
	app.bult_buttons[1819].pressed.emit()
	check(q.merchant.visible and is_equal_approx(board.year,app.PILOT_DATES[app.VOC]),"Local VOC button")
	var same:=_place()
	key(KEY_Z)
	await flush()
	check(not q.depths and board.surface.get_shader_parameter("depth_ink")==false and _place()==same,"Z hides depth colours without changing the scene or wake")
	key(KEY_L)
	await flush()
	check(app.layers.depths.is_visible_in_tree() and not app.layers.depths.button_pressed,"Local switch reflects the keyboard")
	click(app.layers.depths)
	await flush()
	check(q.depths and board.surface.get_shader_parameter("depth_ink")==true and _place()==same,"Pointer restores depth colours on the same frame")
	key(KEY_ESCAPE)
	await flush()
	app.layers.set_layer("habitation",false)
	check(not _draws(camera_q,q.merchant) and not _draws(camera_q,q.marks[3]) and board.surface.get_shader_parameter("hide_habitation") and board.surface.get_shader_parameter("vaarwater")==1.,"Hide human activity and keep bathymetric colours")
	app.layers.set_layer("habitation",true)
	check(_draws(camera_q,q.merchant) and not board.surface.get_shader_parameter("hide_habitation"),"Restore human activity")
	var then:float=app.work_clock
	app._choose_speed(.5)
	key(KEY_SPACE)
	await flush()
	app._process(.25)
	key(KEY_SPACE)
	await flush()
	check(not app.work_playing and is_equal_approx(app.work_clock-then,.125),"Space and half speed")
	await work_book(app.PARISH)
	app._play()
	check(q.lesson and app.work_playing and is_equal_approx(board.year,1617.68),"Replay stays in chapter")
	await work_book(app.WITSEN)
	check(not q.lesson and a.patrol and app.bult_buttons[1819].text=="1819" and not q.merchant.visible,"Earlier Amsterdam chapter still independent")
	await work_book(app.ROWING)
	check(not q.visible and not q.lesson and board.surface.get_shader_parameter("vaarwater")==0.,"No offshore tint on earlier ages")
	app.pick_year(1950.)
	check(not q.visible and not a.visible and board.surface.get_shader_parameter("voc_wake")==Vector4.ZERO,"No chapter objects in the polder")
	key(KEY_L)
	await flush()
	check(app.layers.panel.visible and not app.layers.depths.is_visible_in_tree(),"Depth switch only offered in period")
	key(KEY_ESCAPE)
	print("Pilotage 06Q: %d passed, %d failed"%[passed,failed])
	quit(0 if failed==0 else 1)
