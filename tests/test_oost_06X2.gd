extends "res://tests/test_toekomst_06X1.gd"

func _run()->void:
	root.size=Vector2i(1280,720)
	app=load(ProjectSettings.get_setting("application/run/main_scene")).instantiate()
	root.add_child(app)
	app.set_process(false)
	board=app.board
	f=app.field
	await flush()
	eye=board.camera
	var osm=board.buurten
	var t=board.morgen
	check(not osm.is_visible_in_tree() and not app.districts.visible,"No modern geometry on the prehistoric map")
	check(osm.centres.size()==int(osm.meta.files.panden.count) and osm.centres.size()>1500 and osm.groups.size()==4,"Current eastern outlines")
	check(osm.counts.wegen==2111 and osm.counts.later==13,"Current and proposed roads separate")
	check(osm.counts.groen==876 and osm.meta.license=="ODbL 1.0" and osm.meta.source.size()==9,"Surface features and source receipts")
	await work_book(15)
	check(app.districts.visible and app.entire.visible and app.future_button.visible,"New views available at Heden")
	check(not app.districts.get_rect().intersects(app.entire.get_rect()) and not app.districts.get_rect().intersects(app.future_button.get_rect()),"Three independent actions")
	check(osm.is_visible_in_tree() and osm.groups.panden.visible and not osm.groups.later.visible,"Only existing buildings and roads at Heden")
	check(board.urban.mesh==osm.core_mesh and osm.counts.kern>6000 and not osm.detail,"BAG fills core without the 3DBAG mesh")
	key(KEY_B,true)
	check(not osm.detail,"Modified keys leave map mode unchanged")
	key(KEY_B)
	check(osm.detail and board.urban.mesh==osm.original_mesh and osm.groups.panden.visible==bool(osm.meta.bag.east),"Detailed mesh and OSM buildings remain exclusive")
	check(osm.groups.wegen.visible and osm.groups.groen.visible,"Detail mode retains roads and parks")
	key(KEY_B)
	check(board.urban.mesh==osm.core_mesh and osm.groups.panden.visible and not osm.detail,"Restore the complete town without moving the camera")
	var area:Mesh=osm.groups.panden.mesh
	var ref:=Vector3.ZERO
	for p in osm.centres:
		if p.x>=2630. and p.x<3120. and p.y> -410. and p.y<200.:ref.x+=1.
		if p.x>=2960. and p.x<3550. and p.y>505. and p.y<960.:ref.y+=1.
		if p.x>=2610. and p.x<2730. and p.y>1491. and p.y<1650.:ref.z+=1.
	print("Building checks N, S, port ",ref)
	check(ref.x>150. and ref.y>100. and ref.z>=10.,"Oranjewijk, Het Nieuwe Dorp and Klaverbank populated")
	app._orient(.28)
	app.districts.pressed.emit()
	board.advance(2.)
	check(board.current==board.DISTRICTS.wijken and board.coast_weight==1. and board.urban.amount==1.,"Eastern view keeps the current map")
	check(app.interface.date_label.text=="Heden" and board.surface.get_shader_parameter("future_survey"),"East uses the modern date and terrain extent")
	app._tilt_work(true)
	board.advance(2.)
	check(board.current==board.DISTRICTS.wijken and board.top==1. and is_equal_approx(board.bearing,.28),"Orbit and tilt preserve the district view")
	app.entire.pressed.emit()
	board.advance(2.)
	check(board.current==board.DISTRICTS.hele_urk and board.urban.amount==1. and not t.lesson,"Wide view retains town and does not start scenario")
	app.layers.set_layer("habitation",false)
	check(not _draws(eye,osm.groups.wegen) and not _draws(eye,osm.groups.panden),"Habitation switch hides both sides of the seam")
	app.layers.set_layer("habitation",true)
	app.layers.set_layer("vegetation",false)
	check(not osm.groups.groen.visible and osm.groups.panden.visible,"Vegetation toggle respects streets and buildings")
	app.layers.set_layer("vegetation",true)
	check(osm.groups.groen.visible,"Green spaces restored")
	await work_book(app.OOST_URK)
	check(not app.work_playing and board.current==board.DISTRICTS.wijken and app.selected_date==2027.,"East bookmark")
	await work_book(app.HEEL_URK)
	check(not app.work_playing and board.current==board.DISTRICTS.hele_urk,"Town bookmark")
	check(app.interface.date_label.text=="Heden" and board.surface.get_shader_parameter("future_survey"),"Full town reads Heden")
	await work_book(app.PLAY_TOEKOMST)
	_jump(0.)
	check(osm.groups.panden.mesh==area and not osm.groups.later.visible and osm.is_visible_in_tree(),"Scenario starts on exactly the same mesh")
	_jump(110.)
	check(osm.groups.panden.mesh==area and osm.groups.later.visible and osm.is_visible_in_tree(),"Scenario retains existing mesh and reveals plans")
	var clear:=true
	for p in t.wonen.homes:
		if not osm.clear_at(p,10.):clear=false
	check(clear and not t.wonen.homes.is_empty(),"Candidate housing clear of existing buildings")
	var buffer:=INF
	for p in osm.centres:
		buffer=minf(buffer,p.distance_to(Geometry2D.get_closest_point_to_segment(p,Vector2(3710.,-965.),Vector2(3880.,-495.))))
	print("Modelled basin minimum OSM centroid distance ",buffer)
	check(buffer>93. and t.spui.crossing.position.x>3800.,"Water storage outside the town and bridge at eastern crossing")
	_jump(0.)
	check(not osm.groups.later.visible,"Rewind hides planned roads")
	app._future_toggle()
	await work_book(app.OOST_URK)
	await work_book(1924)
	check(board.year==1924. and not osm.is_visible_in_tree() and not app.districts.visible,"No present-day streets on the historical island")
	await work_book(app.HEEL_URK)
	app._toggle_journey()
	check(not board.visible and not app.districts.visible and app.journey==app.Leg.ICE,"Whole journey still starts with the ice age")
	print("Oost 06X2: %d passed, %d failed"%[passed,failed])
	quit(0 if failed==0 else 1)
