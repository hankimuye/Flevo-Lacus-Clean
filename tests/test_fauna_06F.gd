extends "res://tests/test_landscape_05M.gd"
## Real period items, camera and layer controls. No replacement scene.
const Fauna=preload("res://scripts/fauna_06F.gd")

func _counts()->Vector3i:
	var result:=Vector3i.ZERO
	for a in f.regional.fauna.animals:
		if a.body.visible!=a.shade.visible:return Vector3i(-1,-1,-1)
		if a.body.visible:result[a.kind]+=1
	return result

func _poses()->Array:
	var result:=[]
	for a in f.regional.fauna.animals:
		if a.body.visible:
			result.append([a.body.transform,a.shade.transform,a.body.mesh.get_instance_id()])
	return result

func _goto(t:float,place:String)->void:
	app.pick_year(t)
	if f.switching:f.advance_change(1.)
	f.move_to(place,"tilt",0.)

func _grounded()->bool:
	var r=f.regional
	for a in r.fauna.animals:
		if not a.body.visible:continue
		if not a.body.transform.is_finite() or not a.shade.transform.is_finite():return false
		if a.kind==Fauna.Kind.BEAVER:
			var d:float=r.sample_at(a.place.x,a.place.y)
			if d<=180. or d>=460. or r.ecology._zone(r,a.site.k,1)>=0.:return false
			if not is_equal_approx(a.body.position.y,r.ecology._height(r,a.site)):return false
			for i in 12:
				var p:Vector2=a.place+Vector2.from_angle(i*TAU/12.)*a.body.scale.y*1.86
				if r.sample_at(p.x,p.y)<=0.:return false
		else:
			var room:Vector2=r.ice_clearance(a.distances)
			if minf(room.x,room.y)<=28. or a.body.position.y!=72.:return false
			var grid:Vector2=a.place.rotated(r.ICE_ANGLE)/4000.+Vector2(199.5,199.5)
			if grid.distance_to(Vector2(a.cell))>.001:return false
	return true

func _switches()->void:
	var r=f.regional
	var old:=_poses()
	var date:float=app.selected_date
	var cam:Transform3D=r.camera.transform
	key(KEY_L)
	await flush()
	var l=app.layers
	click(l.rows.vegetation)
	check(not l.enabled.vegetation and old==_poses(),"Removing vegetation retains the exact bodies and shadows")
	click(l.rows.wildlife)
	check(not r.fauna.visible and _counts()==Vector3i.ZERO,"Dieren removes every animal and shadow on pause")
	click(l.rows.vegetation)
	check(not r.fauna.visible and l.enabled.vegetation,"Restoring vegetation leaves animals off")
	click(l.rows.wildlife)
	check(old==_poses() and cam==r.camera.transform and date==app.selected_date,"Restore the same instances, camera and date")
	key(KEY_ESCAPE)
	await flush()

func _run()->void:
	root.size=Vector2i(1280,720)
	app=load(ProjectSettings.get_setting("application/run/main_scene")).instantiate()
	root.add_child(app)
	app.set_process(false)
	board=app.board
	f=app.field
	await flush()
	var r=f.regional
	var wildlife=r.fauna
	var cam:Camera3D=r.camera
	var ground:Mesh=r.ground.mesh
	check(not wildlife.visible and _counts()==Vector3i.ZERO,"No animals on the opening map")
	var geometry:=true
	for a in wildlife.animals:
		var box:AABB=a.body.mesh.get_aabb()
		geometry=geometry and absf(box.position.y)<.001 and is_equal_approx(box.size.y,1.)
		geometry=geometry and box.size.x>1. and box.size.z>.25 and a.body.mesh.get_surface_count()==1
	check(geometry and wildlife.animals.size()==9,"Nine faceted models stand at zero with distinct length and depth")
	var item:int=app.book.get_item_index(app.STEPPE_EXAMPLE)
	check(item>app.book.get_item_index(260070) and item<app.book.get_item_index(260030),"Steppe example in chronological order among Weichselian dates")
	await work_book(app.STEPPE_EXAMPLE)
	var pack:=Vector3i(4,3,0)
	check(app.presentation.active and app.selected_date==-41050. and not app.moving_time and r.climate_index==89.,"Doggerland opens paused at 43 ka BP")
	check(_counts()==pack and _grounded() and r.northern_labels["Doggerland"].modulate.a>.95,"Mammoths and reindeer on ice-free cells with a legible place name")
	var saved:=_poses()
	app._line_changed(false)
	check(not r.coast_on and r.paint.get_shader_parameter("line_alpha")==0. and saved==_poses() and r.northern_labels["Doggerland"].visible,"Hiding the modern coast preserves the prehistoric plain")
	app._line_changed(true)
	var size:float=cam.size
	var stable:=true
	for orientation in ["top","tilt"]:
		f.move_to("region",orientation,0.)
		for i in 12:
			app._orient(i*TAU/12.)
			stable=stable and saved==_poses() and is_equal_approx(cam.size,size)
			for a in wildlife.animals:
				if not a.body.visible:continue
				var hit:=cam.unproject_position(a.body.position)
				stable=stable and Rect2(0.,0.,1280.,720.).has_point(hit)
	check(stable and size<300000.,"Two pitches and twelve bearings retain the same herds in frame")
	app._orient(0.)
	await _switches()
	var safe:=true
	var visits:=0
	var partial:=false
	for bp in range(41000,48001,125):
		_goto(1950.-bp,"region")
		safe=safe and _grounded()
		if wildlife.visible:visits+=1
		var m=wildlife.animals[0]
		if m.body.visible and m.body.scale.y<m.height*.96:partial=true
	check(safe and partial and visits>20,"Crossing both ends of the windows respects ice, shore and soft transitions")
	_goto(-23550.,"region")
	check(not wildlife.visible and _counts()==Vector3i.ZERO and cam.size>700000.,"No herds on the 25.5 ka BP map, ordinary overview restored")
	_goto(-41050.,"region")
	check(saved==_poses() and size==cam.size,"Rewind restores the identical view and mesh transforms")
	await work_book(app.STEPPE_EXAMPLE)
	app._play()
	for i in 64:app._process(.25)
	check(app.moving_time and app.selected_date> -41050. and _counts()==pack and cam.size==size,
		"Starting at the bookmark still gives both herds sixteen seconds in close view")
	app.pick_year(-41050.)
	key(KEY_ESCAPE)
	await flush()
	check(not app.presentation.active and cam.size>700000. and saved==_poses(),"Exit close view without losing the animals")
	# Automatic playback borrows the same camera. The date and animals
	# remain independent of the crop, including while paused.
	click(app.play)
	click(app.play)
	check(not app.moving_time and app.topic.text=="Mammoeten en rendieren","Pause holds the Doggerland story")
	check(wildlife.view==Fauna.View.NORMAL and cam.size==size and saved==_poses(),"Doggerland playback frames both herds without opening the bookmark")
	var legible:=true
	for a in wildlife.animals:
		if not a.body.visible:continue
		var foot:=cam.unproject_position(a.body.global_position)
		var head:=cam.unproject_position(a.body.global_position+a.body.global_basis.y)
		legible=legible and foot.distance_to(head)>32. and cam.is_position_in_frustum(a.body.global_position)
	check(legible and _counts()==pack,"All seven animals are in frame and tall enough to see at 1280 × 720")
	app.layers.set_layer("wildlife",false)
	check(not wildlife.visible and cam.size>700000. and app.selected_date==-41050.,"Dieren off restores the wide map during a paused visit")
	app.layers.set_layer("wildlife",true)
	check(saved==_poses() and cam.size==size and app.selected_date==-41050.,"Dieren on restores the same paused view")
	wildlife.select_view(false,true)
	check(wildlife.plain_lens(-41050.,true)==0.,"A chosen riverbank view takes precedence over automatic framing")
	wildlife.select_view(false,false)
	app.pick_year(-41050.)
	check(not wildlife.follow_plain,"Picking a year leaves automatic framing")
	app.layers.set_layer("wildlife",false)
	await work_book(app.BANK_EXAMPLE)
	check(not wildlife.visible and app.selected_date==-4399. and f.area=="sch","An off preference survives a jump between illustrations")
	app.layers.set_layer("wildlife",true)
	check(_counts()==Vector3i(0,0,2) and _grounded() and cam.size<3000.,"Two beavers at a freshwater edge on the Schokland terrain")
	var bank:=_poses()
	app._orient(.48)
	f.move_to("sch","top",0.)
	check(bank==_poses() and _grounded(),"Rotating and looking down preserves bank placement")
	f.move_to("sch","tilt",0.)
	app._orient(0.)
	await _switches()
	var protected:=true
	var steps:=0
	for t in range(-4999,-3598,25):
		_goto(t,"sch")
		protected=protected and _grounded() and _counts().x==0 and _counts().y==0
		if wildlife.visible:steps+=1
	check(protected and steps>12,"Both beaver silhouettes fit on the changing bank throughout the sampled interval")
	_goto(-4399.,"sch")
	check(_poses()==bank,"Rewind restores bank height and posture")
	await work_book(app.GROVE_EXAMPLE)
	check(cam.size>5000. and _poses()==bank and r.ecology.count[12]+r.ecology.count[13]+r.ecology.count[14]>0,"The wider woodland view retains beavers and red deer")
	_goto(-4399.,"region")
	check(not wildlife.visible and r.paint.get_shader_parameter("bank_detail")==0.,"Small bank symbols yield to the regional view")
	app._go_stage(.5)
	check(not wildlife.visible,"No carryover into the undated ice advance")
	for t in [-5769.,800.,1832.,app.MODERN_DATE]:
		app.pick_year(t)
		check(not wildlife.visible and _counts()==Vector3i.ZERO,"No residual animals at "+str(t))
	await work_book(app.BANK_EXAMPLE)
	app.pick_year(app.MODERN_DATE)
	check(not wildlife.visible and r.paint.get_shader_parameter("bank_detail")==0.,"A direct jump to today clears the close bank view and its fauna")
	await work_book(app.STEPPE_EXAMPLE)
	check(cam==r.camera and ground==r.ground.mesh and saved==_poses(),"Modern map back to Doggerland on the same terrain and camera")
	print("Fauna 06F: %d passed, %d failed"%[passed,failed])
	quit(0 if failed==0 else 1)
