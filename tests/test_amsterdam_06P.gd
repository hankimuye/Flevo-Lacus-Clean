extends "res://tests/test_landbouw_06H.gd"
## The scene is shared with the regular village and engineering timeline.
var coast
var visit
var lens:Camera3D
var terrain:Mesh
var quay_gap:=INF
var vessel_gap:=INF
var harbour_count:=0
var direct:Array=[]
var span_change:=0.
var shift:=0.
var continuous:=true
var posts:=0.
var visitors_ground:=INF
var hulls:=-INF
var checked_poses:=0

func _number(items:Array)->int:
	var n:=0
	for item in items:
		if item.is_visible_in_tree():n+=1
	return n

func _state()->Array:
	return [board.year,board.current,lens.transform,lens.size,visit.ship.transform,visit.landing.transform,coast.west.multimesh.visible_instance_count,_number(visit.guests),_number(visit.fleet)]

func _outline(node:MeshInstance3D,length:float,width:float)->void:
	if not node.visible:return
	checked_poses+=1
	for x:float in [-length,0.,length]:
		for z:float in [-width,0.,width]:
			var p:=node.transform*Vector3(x,0.,z)
			var d:float=coast.distance_at(Vector2(p.x,p.z))
			hulls=maxf(hulls,d)

func _harbour()->void:
	# Measure hull edges against the active breakwaters and the narrow
	# pier. During the extension both outlines must stay clear.
	for i in range(17,22):
		var n:MeshInstance3D=visit.fleet[i]
		if not n.visible:continue
		var v:Vector3=n.position
		var centre:=Vector2(v.x,v.z)
		var axis:=Vector2.from_angle(-n.rotation.y)
		var half_length:=n.scale.x*.116
		var beam:=n.scale.x*.046
		for j in range(17,i):
			var other:Vector3=visit.fleet[j].position
			vessel_gap=minf(vessel_gap,centre.distance_to(Vector2(other.x,other.z))-.158*(visit.fleet[j].scale.x+n.scale.x))
		for stage in (board.precinct.stages.slice(0,2) if board.year>=1830. else board.precinct.stages.slice(0,1)):
			for group in ["walls","piers"]:
				for line in stage[group]:
					for j in range(1,line.size()):
						var a:=Vector2(line[j-1][0],line[j-1][1])
						var b:=Vector2(line[j][0],line[j][1])
						var pts:=Geometry2D.get_closest_points_between_segments(centre-axis*half_length,centre+axis*half_length,a,b)
						quay_gap=minf(quay_gap,pts[0].distance_to(pts[1])-beam-(1.05 if group=="piers" else 2.8))
		harbour_count+=1

func _step_to(sec:int)->void:
	var now:float=app.work_clock-app.LEAD+app.DURATION_V
	for i in roundi((sec-now)*4.):
		var before:Vector3=board.current
		var prior:float=board.year
		app._process(.25)
		var centre:Vector3=board.current
		span_change=maxf(span_change,absf(log(centre.y/before.y)))
		shift=maxf(shift,Vector2(centre.x-before.x,centre.z-before.z).length()/before.y)
		continuous=continuous and board.visible and visit.visible and board.year>=prior and board.camera==lens and board.region.ground.mesh==terrain
		posts=maxf(posts,coast.max_error)
		for n in visit.guests:
			if n.visible:
				var p:=Vector2(n.position.x,n.position.z)
				visitors_ground=minf(visitors_ground,coast.distance_at(p))
				continuous=continuous and is_equal_approx(n.position.y,coast.height_at(p))
		_outline(visit.ship,.154,.04)
		_outline(visit.landing,.099,.032)
		_outline(visit.shuttle,.099,.032)
		if board.year>=1819.92:_harbour()
		for j in 17:_outline(visit.fleet[j],.155,.039)

func _run()->void:
	root.size=Vector2i(1280,720)
	app=load(ProjectSettings.get_setting("application/run/main_scene")).instantiate()
	root.add_child(app)
	app.set_process(false)
	board=app.board
	f=app.field
	await flush()
	visit=board.amstel
	coast=visit.banks
	lens=board.camera
	terrain=board.region.ground.mesh
	check(not visit.visible and not visit.patrol,"Chapter off at startup")
	await work_book(1832)
	check(visit.church.is_visible_in_tree() and visit.oil.is_visible_in_tree() and not visit.patrol,"Direct entry from 1832 shows both marks")
	direct=[visit.church.transform,visit.oil.transform]
	await work_book(app.PLAY_AMSTERDAM)
	check(app.work_playing and app.on_bult and visit.patrol and app.presentation.active and app.journey==app.Leg.OFF,"Play from the period menu in the existing works viewer")
	check(board.year==1661. and visit.ship.is_visible_in_tree() and visit.fire.visible and not visit.oil.visible and _number(visit.guests)==0 and coast.west.multimesh.visible_instance_count==0,"Arrival precedes both the people ashore and the screen")
	var initial:Vector3=visit.ship.position
	_step_to(8)
	var greeting:=_state()
	check(visit.landing.visible and visit.ship.position.distance_to(initial)>140. and visit.ship.position.distance_to(visit.landing.position)<52. and _number(visit.guests)==0,"Urk boat greets the delegation offshore")
	_step_to(15)
	check(_number(visit.guests)==5 and not visit.landing.visible and visit.guests[1].visible and not visit.guests[5].visible,"1661 inspection after the meeting at anchor")
	_step_to(21)
	var first:int=coast.west.multimesh.visible_instance_count
	check(first>0 and _number(visit.guests)==0 and not visit.ship.visible,"First protection at the fire beacon")
	_step_to(25)
	var next:int=coast.west.multimesh.visible_instance_count
	check(next>first,"Additional posts and rails")
	_step_to(34)
	check(visit.guests[5].visible and _number(visit.guests)==2 and not visit.ship.visible,"Distinct 1710 inspection")
	_step_to(40)
	check(coast.west.multimesh.visible_instance_count>next,"Screen lengthens after the storm")
	_step_to(50)
	check(_number(visit.fleet)>=12 and coast.head.multimesh.visible_instance_count==0 and not board.precinct.new_quays.visible,"Fishing fleet before the eastern breakwater")
	_step_to(60)
	check(coast.head.multimesh.visible_instance_count==51 and coast.stone.multimesh.visible_instance_count>0 and visit.shuttle.visible,"Timber and eelgrass breakwater, skiff and stone apron")
	_step_to(70)
	check(board.year>1785.9 and board.year<1786. and visit.mark.visible and not visit.church.visible and visit.old.visible,"Daymark before the new church")
	_step_to(76)
	check(visit.church.visible and not visit.old.visible and visit.church.position.distance_to(visit.old.position)<.05 and visit.fire.visible,"1786 replacement on the same site with coal beacon")
	for angle in 12:
		app._orient(angle*TAU/12.)
		var box: AABB=visit.church.mesh.get_aabb()
		for corner in 8:
			var px:Vector2=lens.unproject_position(visit.church.transform*box.get_endpoint(corner))
			continuous=continuous and Rect2(0,6,1280,705).has_point(px)
	app._orient(0.)
	_step_to(86)
	check(visit.oil.visible and not visit.fire.visible,"Oil lantern on a square beacon")
	_step_to(90)
	check(not board.precinct.new_quays.visible and not board.precinct.old_quays.visible,"No premature southern haven")
	_step_to(96)
	check(board.precinct.old_quays.visible and _number(visit.fleet.slice(17))==0,"Breakwaters before sheltered berths")
	_step_to(101)
	check(_number(visit.fleet.slice(17))==5 and _number(visit.fleet.slice(0,12))==0,"Fleet represented at the south harbour")
	_step_to(110)
	print("Camera step ",shift," zoom ",span_change," contour error ",posts," dry ground ",visitors_ground," open water ",hulls," sampled poses ",checked_poses)
	check(continuous and shift<.17 and span_change<.16,"Continuous single terrain, forward dates and bounded camera motion")
	check(posts<.06 and visitors_ground>7. and visitors_ground<INF,"Piles follow model shore and visitors stand on model ground")
	check(hulls<0. and checked_poses>2500,"Offshore craft on water through all sampled poses")
	check(board.current==board.KERN and board.year==1832. and not app.work_playing and not board.showing_early,"Rejoin cadastral chapter and stop")
	print("Harbour samples ",harbour_count,", quay clearance ",quay_gap,", centre separation after lengths ",vessel_gap)
	check(harbour_count>90 and quay_gap>0. and vessel_gap>0.,"Hull clearance at the entrance, alongside the pier and between the boats")
	check([visit.church.transform,visit.oil.transform]==direct,"Landmark positions agree at 1832 from both directions")
	await work_book(app.WELCOME)
	check(not app.work_playing and app.on_bult and visit.landing.visible,"Rewind to greeting")
	app._seek_works(8.*app.seek.max_value/app.DURATION_V)
	check(_state()==greeting,"Seeking restores all transforms at the greeting")
	app.layers.set_layer("habitation",false)
	check(not _draws(lens,visit.ship) and not _draws(lens,visit.landing) and not _draws(lens,visit.church) and _draws(lens,coast.west),"Bewoning isolates ships and people from sea defences")
	app.layers.set_layer("habitation",true)
	check(_state()==greeting and _draws(lens,visit.ship),"Restoring objects retains the still camera")
	app._orient(.5)
	check(lens.transform!=greeting[2] and visit.ship.transform==greeting[4],"Orbit keeps the vessel fixed")
	app._orient(0.)
	board.set_camera("urk",true,0.)
	check(lens.basis.z.y>.999 and visit.landing.visible,"Top view")
	board.set_camera("urk",false,0.)
	for id in [app.ASHORE,app.WITSEN,app.PILES,app.REEDE,app.TOPSHOOFD,app.NEW_CHURCH,app.SCHUITEN]:
		await work_book(id)
		check(not app.work_playing and visit.patrol and is_equal_approx(board.year,app.AMSTERDAM_DATES[id]),"Paused bookmark "+str(id))
	await work_book(app.NEW_CHURCH)
	var then:float=app.work_clock
	app._choose_speed(.5)
	key(KEY_SPACE)
	await flush()
	app._process(.25)
	key(KEY_SPACE)
	await flush()
	check(not app.work_playing and is_equal_approx(app.work_clock-then,.125),"Space and half speed")
	await work_book(1720)
	check(not visit.patrol and app.bult_timing==app.BULT_TIMES and board.year==1720. and board.current==board.FOCUS,"Existing bult chapter keeps its camera")
	await work_book(app.COAL_FIRE)
	check(f.village.coal_light.is_visible_in_tree() and _number(f.village.smacks)==2 and f.close.score(f.village.LOOKOUT,f.close.shore_driver.shown)>0.,"1617 coal fire and fishing boats in the preceding landscape")
	await work_book(app.ROWING)
	check(not f.village.coal_light.visible and _number(f.village.smacks)==0,"Earlier scene has no coal beacon or later fishing symbols")
	check(not visit.visible and not visit.patrol and f.islet.active,"Previous chapter isolated")
	app.pick_year(1950.)
	check(not visit.visible and not visit.patrol and not app.on_bult,"No chapter objects on modern landscape")
	print("Amsterdam 06P: %d passed, %d failed"%[passed,failed])
	quit(0 if failed==0 else 1)
