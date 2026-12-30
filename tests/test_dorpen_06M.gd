extends "res://tests/test_landbouw_06H.gd"
## One shared map and real period-menu signals, including the two points
## of comparison when the island sites are almost completely underwater.
var r
var sites
var camera
var ground
var worst_ground:=INF
var max_zoom:=0.
var max_pan:=0.
var supported:=true
var continuous:=true
var records:={}

func _count(group:Array)->int:
	var n:=0
	for item in group:
		if item.renderer.is_visible_in_tree() and _draws(camera,item.renderer):n+=1
	return n

func _capture()->Array:
	var current:=[r.paint.get_shader_parameter("strip_phase")]
	for item in sites._pieces:
		if item.renderer.is_visible_in_tree():
			current.append([item.site.p,item.renderer.transform,item.shadow.transform])
	return current

func _advance(second:int)->void:
	for k in roundi((second-app.valley_clock)*4.):
		var earlier:Vector3=r.framing
		var date:float=r.year
		_quarter_steps(1)
		var frame:Vector3=r.framing
		max_zoom=maxf(max_zoom,absf(log(frame.y/earlier.y)))
		max_pan=maxf(max_pan,Vector2(frame.x-earlier.x,frame.z-earlier.z).length()/earlier.y)
		continuous=continuous and r.year>=date and camera==r.camera and r.ground.mesh==ground and one_canvas()
		for piece in sites._pieces:
			if not piece.renderer.is_visible_in_tree():continue
			worst_ground=minf(worst_ground,sites._clearance(r,piece))
			var foot:Vector3=piece.renderer.position
			supported=supported and piece.shadow.visible and Vector2(foot.x,foot.z)==piece.site.p and is_equal_approx(foot.y,r.ecology._height(r,piece.site))

func _bearings(key:String)->bool:
	var ok:=true
	for view in ["top","tilt"]:
		f.move_to("region",view,0.)
		for i in 12:
			app._orient(TAU*i/12.)
			ok=ok and r.labels[key].visible and r.labels[key].modulate.a>.8
			for piece in sites.homes:
				if not piece.renderer.visible or piece.site.p.distance_to(Vector2(r.symbols[key].position.x,r.symbols[key].position.z))>320.:continue
				var p:Vector2=camera.unproject_position(piece.renderer.position)
				ok=ok and Rect2(27.,39.,1226.,640.).has_point(p)
	app._orient(0.)
	return ok

func _compare_layers()->void:
	var graphics:=DisplayServer.get_name()!="headless"
	var before:=PackedByteArray()
	if graphics:before=await _pixels()
	var state:=_capture()
	var view:Transform3D=camera.transform
	var n:=_count(sites.homes)
	var pasture:=_count(sites.animals)
	var trees:=_count(sites.growth)
	check(n>=22 and pasture>=4 and trees>0,"Inhabited yards with grazing animals and vegetation")
	key(KEY_L)
	await flush()
	click(app.layers.rows.habitation)
	check(_count(sites.homes)==0 and _count(sites.animals)==pasture and _count(sites.growth)==trees and r.paint.get_shader_parameter("hide_habitation") and not _draws(camera,r.labels.nag),"Bewoning hides farms, ditches and village names independently")
	if graphics:check(before!=await _pixels(),"Actual frame changes without dwellings")
	click(app.layers.rows.habitation)
	click(app.layers.rows.vegetation)
	check(_count(sites.growth)==0 and _count(sites.animals)==pasture and _count(sites.homes)==n,"Begroeiing controls only trees and sedges")
	click(app.layers.rows.vegetation)
	click(app.layers.rows.wildlife)
	check(_count(sites.growth)==trees and _count(sites.animals)==0 and _count(sites.homes)==n,"Dieren removes the grazing animals")
	click(app.layers.rows.wildlife)
	key(KEY_ESCAPE)
	await flush()
	check(state==_capture() and camera.transform==view and not app.moving_time,"Restoring layers preserves all positions, date and pause")
	if graphics:check(await _pixels()==before,"All pixels restored after switching layers")

func _run()->void:
	root.size=Vector2i(1280,720)
	app=load(ProjectSettings.get_setting("application/run/main_scene")).instantiate()
	root.add_child(app)
	app.set_process(false)
	board=app.board
	f=app.field
	await flush()
	r=f.regional
	sites=r.peat_farms
	camera=r.camera
	ground=r.ground.mesh
	check(not sites.inspect and not sites.visible,"Optional scene inactive at opening")
	await work_book(app.PLAY_FIELDS)
	check(app.moving_time and sites.inspect and app.journey==app.Leg.OFF and r.year==1000. and r.framing==r.FRAMES.region,"Begin from the existing regional camera")
	_advance(11)
	check(_count(sites.homes)==0 and _count(sites.animals)==0,"Open peat before the farm symbols")
	_advance(33)
	var first:=_capture()
	check(app.selected_date==1100. and _count(sites.homes)>=22 and sites._centres[0]==Vector2(4800.,-2368.),"The old Nagele anchor remains fixed")
	key(KEY_SPACE)
	await flush()
	_quarter_steps(3)
	check(not app.moving_time and _capture()==first and app.valley_clock==33.,"Paused date holds the fields")
	key(KEY_SPACE)
	await flush()
	_advance(55)
	check(app.selected_date==1150. and sites._centres[1]==Vector2(5504.,-4544.) and sites.homes[18].renderer.visible,"Individual farm mounds appear at the Marcnesse anchor")
	_advance(73)
	var pair:Transform3D=camera.transform
	var scale_before:float=camera.size
	var full:=_count(sites.homes)
	var fields:=_capture()
	_advance(86)
	var fewer:=_count(sites.homes)
	check(r.year==1240. and full>fewer and fewer>0,"Working plots retreat separately as the peat is lost")
	_advance(111)
	print("Houses and gear ",full," -> ",fewer," -> ",_count(sites.homes)," / water ",r.sample_at(4800.,-2368.)," ",r.sample_at(5504.,-4544.))
	check(camera.transform==pair and camera.size==scale_before and _count(sites.homes)==0 and _count(sites.animals)==0,"Compare the same view in 1200 and 1315")
	_advance(123)
	print("Peak zoom ",max_zoom,", relative pan ",max_pan,", minimum model clearance ",worst_ground)
	check(continuous and max_zoom<.18 and max_pan<.18,"One shared terrain and bounded camera motion over the entire chapter")
	check(supported and worst_ground>76. and worst_ground<INF,"All oriented footprints on dry model ground and all bases at terrain height")
	check(r.year==1350. and not app.moving_time and not sites.inspect and not sites.visible and r.framing==r.FRAMES.region,"Chapter ends and releases the camera")
	await work_book(app.NAGELE)
	check(_capture()==first and not app.moving_time,"Rewinding restores the exact farms and fields")
	check(_bearings("nag"),"Nagele houses and label fit at twelve bearings and both angles")
	await _compare_layers()
	await work_book(app.MARCNESSE)
	check(_bearings("mar"),"Marcnesse houses and label fit at twelve bearings and both angles")
	await work_book(app.BOTH_ISLANDS)
	check(_capture()==fields and camera.transform==pair,"Comparison bookmark restores the exact terrain and framing")
	await work_book(app.RETREAT)
	check(camera.transform==pair and r.year==1250. and _count(sites.homes)>0 and _count(sites.homes)<full,"Intermediate bookmark retains the framing")
	await work_book(app.OPEN_WATER)
	check(camera.transform==pair and _count(sites.homes)==0 and r.year==1315.,"Last bookmark retains the same framing")
	for sample in [[app.MOUNDS,"Wonen op een terp"],[app.STRIPS,"Sloten in het veen"]]:
		await work_book(sample[0])
		check(not app.presentation.active and app.topic.text==sample[1] and app.intro.position.y+app.intro.get_minimum_size().y<=app.key_box.position.y,"Reading panel fits — "+sample[1])
	await work_book(app.NAGELE)
	app._choose_speed(.5)
	key(KEY_SPACE)
	await flush()
	_quarter_steps(8)
	check(app.valley_clock==34. and r.year>1100. and r.year<1104.,"Bookmarks resume on the existing speed control")
	app._choose_speed(1.)
	app.pick_year(1832.)
	_quarter_steps(2)
	check(not sites.inspect and not sites.visible and board.surface.get_shader_parameter("strip_phase")==Vector3.ZERO and app.valley_clock<0.,"A manual year releases the chapter and clears the fields from the modern surface")
	await work_book(app.AT_TABLE)
	check(r.voyage.inspect and r.voyage.landing.is_visible_in_tree() and not sites.inspect,"Cologne visit keeps its own framing")
	await work_book(app.URCH)
	check(r.early.visible and not sites.visible and not r.voyage.visible,"The farm around 966 remains independent")
	print("Dorpen 06M: %d passed, %d failed"%[passed,failed])
	quit(0 if failed==0 else 1)
