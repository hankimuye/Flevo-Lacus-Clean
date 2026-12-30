extends "res://tests/test_landbouw_06H.gd"
## Exercise the menu, the public timeline and the actual local mesh.
var local
var scene_village
var peak_size:=0.
var peak_shift:=0.
var worst_water:=-INF
var least_ground:=INF
var dry:=true
var path_continuous:=true
var crossing_samples:=0
var model_mesh:Mesh
var lens:Camera3D

func _advance_west(sec:int)->void:
	for i in roundi((sec-app.valley_clock)*4.):
		var p:Vector3=lens.position
		var size:=lens.size
		var stamp:float=app.counter
		_quarter_steps(1)
		peak_size=maxf(peak_size,absf(log(lens.size/size)))
		peak_shift=maxf(peak_shift,p.distance_to(lens.position)/size)
		path_continuous=path_continuous and one_canvas() and lens==local.camera and model_mesh==local.ground.mesh and app.counter>=stamp and f.local_part>.999
		var v:Vector3=local.shore_driver.shown
		for node in scene_village._furniture:
			if not node.visible:continue
			var pos:=Vector2(node.position.x,node.position.z)
			var h:float=scene_village._height(local,pos,v)
			least_ground=minf(least_ground,h)
			dry=dry and h>0. and is_equal_approx(h+(.021 if node in scene_village.houses else 0.),node.position.y)
		if scene_village.boat.visible:
			crossing_samples+=1
			for x:float in [-.101,0.,.101]:
				for z:float in [-.034,0.,.034]:
					var q:Vector3=scene_village.boat.transform*Vector3(x,0.,z)
					worst_water=maxf(worst_water,local.score(Vector2(q.x,q.z),v))

func _homes()->int:
	var n:=0
	for house in scene_village.houses:
		if house.is_visible_in_tree():n+=1
	return n

func _crossing_state()->Array:
	return [lens.transform,lens.size,scene_village.boat.transform,local.shore_driver.shown,local.shore_driver.sea.get_shader_parameter("crossing"),_homes()]

func _run()->void:
	root.size=Vector2i(1280,720)
	app=load(ProjectSettings.get_setting("application/run/main_scene")).instantiate()
	root.add_child(app)
	app.set_process(false)
	board=app.board
	f=app.field
	await flush()
	local=f.close
	scene_village=f.village
	model_mesh=local.ground.mesh
	lens=local.camera
	check(not f.islet.active,"Optional chapter off at startup")
	await work_book(app.PLAY_WEST)
	if f.switching:f.advance_change(1.)
	check(app.moving_time and f.islet.active and app.journey==app.Leg.OFF and app.selected_date==1385. and app.presentation.active,"Start from the period menu in presentation mode")
	check(scene_village.keep.is_visible_in_tree() and scene_village.nave.is_visible_in_tree() and scene_village.tower.is_visible_in_tree() and not scene_village.successor.is_visible_in_tree(),"Sterkte and the earlier church")
	var homes:=_homes()
	_advance_west(17)
	check(not scene_village.keep.visible and app.selected_date==1450.,"Keep disappears independently of the church")
	_advance_west(28)
	var neck:=Vector2(-1.62,-.28)
	check(_homes()>homes and local.score(neck,local.shore_driver.shown)>0. and local.shore_driver.land.get_shader_parameter("yard_time").y>.99,"Village growth and a dry track in 1559")
	_advance_west(36)
	var fixed:Transform3D=lens.transform
	_advance_west(52)
	check(lens.transform==fixed and app.selected_date==1570. and local.score(neck,local.shore_driver.shown)<0. and local.score(local.church_center,local.shore_driver.shown)>0.,"The neck floods while the church remains on dry land")
	check(not local.extension.visible and local.shore_driver.land.get_shader_parameter("yard_time").y==0.,"No floating path across the channel")
	_advance_west(62)
	var state:=_crossing_state()
	check(lens.transform==fixed and scene_village.boat.is_visible_in_tree() and local.shore_driver.sea.get_shader_parameter("wake")>.99,"Boat and wake in 1581, same viewpoint as before the breach")
	_advance_west(78)
	check(not scene_village.boat.visible and not scene_village.tower.visible and scene_village.nave.is_visible_in_tree() and not scene_village.successor.is_visible_in_tree(),"Tower gone by 1598")
	_advance_west(88)
	check(not scene_village.nave.visible and scene_village.successor.is_visible_in_tree() and local.score(local.replacement_center,local.shore_driver.shown)>0.,"Church on higher ground in 1600")
	_advance_west(115)
	print("Peak relative shift ",peak_shift,", zoom ",peak_size,", boat samples ",crossing_samples,", worst water ",worst_water,", least ground ",least_ground)
	check(path_continuous and peak_size<.1 and peak_shift<.13,"One camera, ground, time direction and canvas, bounded motion")
	check(dry and least_ground<INF,"Individual farmyards, figures and pasture follow the rendered mesh")
	check(crossing_samples>35 and worst_water<0.,"Nine hull samples remain in the channel throughout the crossing")
	check(app.selected_date==1663. and not app.moving_time and not f.islet.active and local.score(local.church_center,local.shore_driver.shown)<0. and local.shore_driver.sea.get_shader_parameter("stone_time")==1.,"Dry islet gone, submerged remains and normal navigation")
	await work_book(app.ROWING)
	check(state==_crossing_state() and not app.moving_time,"Rewind to the exact crossing")
	app.layers.set_layer("habitation",false)
	check(not _draws(lens,scene_village.boat) and not _draws(lens,local.church_label) and local.shore_driver.sea.get_shader_parameter("hide_habitation") and local.shore_driver.land.get_shader_parameter("hide_habitation") and scene_village.animals.visible,"Bewoning hides crossing, wake, buildings and labels")
	app.layers.set_layer("habitation",true)
	app.layers.set_layer("vegetation",false)
	check(not scene_village.plants.visible and scene_village.animals.visible and _draws(lens,scene_village.boat),"Begroeiing independent")
	app.layers.set_layer("vegetation",true)
	app.layers.set_layer("wildlife",false)
	check(scene_village.plants.visible and not scene_village.animals.visible,"Dieren independent")
	app.layers.set_layer("wildlife",true)
	check(state==_crossing_state(),"All layers restored in place")
	app._orient(-.48)
	check(lens.transform!=state[0] and scene_village.boat.transform==state[2],"Rotation moves the view, preserving the crossing")
	app._orient(0.)
	f.move_to("urk","top",0.,1.)
	check(lens.basis.z.y>.999 and app.selected_date==1581.,"Top-down view remains available")
	f.move_to("urk","tilt",0.,1.)
	for item in [app.STRONGHOLD,app.WEST_ROAD,app.BREAKTHROUGH,app.LOST_TOWER,app.HIGH_CHURCH,app.OLD_STONES]:
		await work_book(item)
		check(not app.moving_time and f.islet.active and app.selected_date==app.WEST_DATES[item] and one_canvas(),"Paused bookmark "+str(int(app.selected_date)))
	await work_book(app.BREAKTHROUGH)
	key(KEY_SPACE)
	await flush()
	_quarter_steps(8)
	key(KEY_SPACE)
	await flush()
	check(not app.moving_time and app.valley_clock==54. and f.islet.moment>1570. and f.islet.moment<1572.,"Resume and pause using the space bar")
	app.pick_year(1832.)
	_quarter_steps(2)
	check(not f.islet.active and not f.church_trip and app.valley_clock<0. and app.selected_date==1832.,"Manual date exits the chapter")
	await work_book(app.FOUR_TERPS)
	check(f.regional.coast.inspect and not f.islet.active and app.selected_date==1410.,"Schokland still uses its own chapter")
	print("Kerkeiland 06O: %d passed, %d failed"%[passed,failed])
	quit(0 if failed==0 else 1)
