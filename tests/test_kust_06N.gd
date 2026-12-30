extends "res://tests/test_landbouw_06H.gd"
## Real period-menu signals. Compare the same island frame twice and
## follow the three embankments through forward and reverse navigation.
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
	var current:=[r.paint.get_shader_parameter("kust_phase")]
	for item in sites._pieces:
		if item.renderer.is_visible_in_tree():
			current.append([item.site.p,item.renderer.transform,item.shadow.transform])
	for bank in sites.dikes:
		if bank.is_visible_in_tree():current.append(bank.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX])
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
		for bank in sites.dikes:
			if bank.is_visible_in_tree():worst_ground=minf(worst_ground,bank.min_clearance)
		for piece in sites._pieces:
			if not piece.renderer.is_visible_in_tree():continue
			worst_ground=minf(worst_ground,sites._clearance(r,piece))
			var foot:Vector3=piece.renderer.position
			supported=supported and piece.shadow.visible and Vector2(foot.x,foot.z)==piece.site.p and is_equal_approx(foot.y,r.ecology._height(r,piece.site))


func _site_count(key:String)->int:
	return _count(sites.groups[key])

func _panels(i:int)->int:
	var bank=sites.dikes[i]
	if not bank.is_visible_in_tree():return 0
	return bank.mesh.surface_get_array_len(0)/42

func _bearings(key:String)->bool:
	var ok:=true
	for view in ["top","tilt"]:
		f.move_to("region",view,0.)
		for i in 12:
			app._orient(TAU*i/12.)
			ok=ok and r.labels[key].visible and r.labels[key].modulate.a>.80
			for piece in sites.groups[key]:
				if not piece.renderer.visible:continue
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
	check(n>=20 and pasture>=2 and trees>0,"Inhabited yards with grazing animals and vegetation")
	key(KEY_L)
	await flush()
	click(app.layers.rows.habitation)
	check(_count(sites.homes)==0 and _count(sites.animals)==pasture and _count(sites.growth)==trees and r.paint.get_shader_parameter("hide_habitation") and not _draws(camera,r.labels.f2) and not _draws(camera,sites.dikes[2]),"Bewoning hides farms, dikes, ditches and village names independently")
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
	sites=r.coast
	camera=r.camera
	ground=r.ground.mesh
	check(not sites.inspect and not sites.visible,"Optional coastal chapter inactive at startup")
	await work_book(app.PLAY_COAST)
	check(app.moving_time and sites.inspect and app.journey==app.Leg.OFF and r.year==1150. and r.framing==r.FRAMES.region,"Start in the existing regional view")
	_advance(20)
	var view:Transform3D=camera.transform
	var scale_before:float=camera.size
	var farms:=_capture()
	var outer:=_panels(0)
	check(r.year==1200. and _site_count("f-a")>0 and _site_count("f-b")>0 and _site_count("f-c")>0 and _site_count("f-d")>0 and _site_count("terpen")==0,"Four scattered farm symbols precede shared mounds")
	check(outer>0 and not _panels(1),"The short local bank is visible first")
	_advance(45)
	check(r.year==1250. and _site_count("f1")>0 and _site_count("f2")==0 and _panels(0)>outer,"Southern yards and extension of the local bank")
	_advance(74)
	var overlap:=_capture()
	check(r.year==1307. and _site_count("f1")>0 and _site_count("f2")>0 and r.labels.f1.visible and r.labels.f2.visible,"Both independent settlement windows can overlap")
	key(KEY_SPACE)
	await flush()
	_quarter_steps(3)
	check(not app.moving_time and _capture()==overlap and app.valley_clock==74.,"Pause holds terrain, dike fronts and settlement transforms")
	key(KEY_SPACE)
	await flush()
	_advance(93)
	var bank:=_panels(1)
	check(r.year==1330. and _site_count("f1")==0 and _site_count("f2")>0 and r.paint.get_shader_parameter("kust_phase")==Vector2(0.,1.),"Only the northwestern fields remain")
	check(bank>0 and _panels(0)>0,"An inland bank grows before the earlier line disappears")
	_advance(121)
	var town:Transform3D=camera.transform
	var line:=_panels(2)
	check(r.year==1360. and _site_count("burcht1")==1 and _site_count("burcht2")==0 and line>0 and _panels(0)==0,"Earlier brick ring wall and houses along the Kuinre bank")
	_advance(145)
	check(r.year==1388. and _site_count("burcht1")==0 and _site_count("burcht2")==1 and _panels(2)>line and camera.transform==town,"Replacement castle across the waterway without a change of viewpoint")
	_advance(174)
	var four:=_capture()
	check(r.year==1410. and _site_count("terpen")==4 and _panels(1)>bank and _site_count("f-a")+_site_count("f-b")+_site_count("f-c")+_site_count("f-d")==0,"Four larger raised settlements replace the isolated farms")
	check(camera.transform==view and camera.size==scale_before,"Compare 1200 and 1410 at the same exact tilt and scale")
	_advance(191)
	check(sites.groups.terpen[3].renderer.visible and r.labels.south.visible,"Chapel on the southern mound")
	_advance(206)
	print("Peak zoom ",max_zoom,", relative pan ",max_pan,", minimum sampled clearance ",worst_ground)
	check(continuous and max_zoom<.18 and max_pan<.18,"Single mesh, viewport, clock and camera with bounded motion")
	check(supported and worst_ground>76. and worst_ground<INF,"Visible building footprints, livestock, trees and bank panels on dry model ground")
	check(r.year==1435. and not app.moving_time and not sites.inspect and r.framing==r.FRAMES.region,"Return to free regional navigation at chapter end")
	await work_book(app.BEFORE_TERPS)
	check(_capture()==farms and not app.moving_time and camera.transform==view,"Rewind to the earlier island")
	await work_book(app.FOUR_TERPS)
	check(_capture()==four and camera.transform==view,"Revisit the later island including the exact dike geometry")
	await work_book(app.TWO_FENS)
	check(_capture()==overlap,"Rewind across both occupation windows")
	await work_book(app.NORTH_FENS)
	check(_bearings("f2"),"Northern yards and label fit at both tilts and twelve bearings")
	await _compare_layers()
	await work_book(app.SOUTH_FENS)
	check(_bearings("f1"),"Southern yards and label fit at both tilts and twelve bearings")
	await work_book(app.EARLY_CASTLE)
	check(camera.transform==town and _site_count("burcht1")==1,"Earlier Kuinre bookmark")
	await work_book(app.NEW_CASTLE)
	check(camera.transform==town and _site_count("burcht2")==1,"Later Kuinre bookmark")
	await work_book(app.ENS_CHAPEL)
	check(sites.groups.terpen[3].renderer.visible and r.year==1420.,"Chapel bookmark")
	for sample in [[app.INVERSION,"Een sloot boven het land"],[app.NEIGHBOURS,"Samen op een terp"]]:
		await work_book(sample[0])
		check(not app.presentation.active and app.topic.text==sample[1] and app.intro.position.y+app.intro.get_minimum_size().y<=app.key_box.position.y,"Reading panel fits — "+sample[1])
	await work_book(app.SOUTH_FENS)
	app._choose_speed(.5)
	key(KEY_SPACE)
	await flush()
	_quarter_steps(8)
	check(app.valley_clock==46. and r.year>1250. and r.year<1255.,"Bookmark resumes with normal speed control")
	app._choose_speed(1.)
	app.pick_year(1832.)
	_quarter_steps(2)
	check(not sites.inspect and not sites.visible and board.surface.get_shader_parameter("kust_phase")==Vector2.ZERO and board.surface.get_shader_parameter("kust_detail")==0. and app.valley_clock<0.,"Manual year releases framing and clears the modern surface")
	await work_book(app.AT_TABLE)
	check(r.voyage.inspect and r.voyage.landing.is_visible_in_tree() and not sites.inspect,"The visit from Cologne keeps its own framing")
	await work_book(app.MARCNESSE)
	check(r.peat_farms.inspect and not sites.inspect and r.year==1155.,"Marcnesse chapter stays independent")
	print("Kust 06N: %d passed, %d failed"%[passed,failed])
	quit(0 if failed==0 else 1)
