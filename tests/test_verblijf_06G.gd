extends "res://tests/test_bewoning_06E.gd"
## Exercise the same viewer, menu signals, camera and layer controls.
const Places=preload("res://scripts/plek_06G.gd")
const Layer=preload("res://scripts/bewoning_06E.gd")

func _at_year(t:float)->void:
	app.pick_year(t)
	if f.switching:f.advance_change(1.)
	f.move_to("urk","tilt",0.)

func _active_pieces()->Array:
	var c=f.regional.camps
	var active:=[]
	for item in c.dune+c.levee:
		if item.renderer.visible:active.append(item)
	return active

func _snapshot()->Array:
	var state:=[]
	for item in _active_pieces():
		state.append([item.renderer.transform,item.shadow.transform,item.renderer.mesh.get_instance_id()])
	return state

func _permitted(on:bool)->bool:
	var r=f.regional
	if r.paint.get_shader_parameter("hide_habitation")==on:return false
	for item in r.camps.dune+r.camps.levee:
		if item.renderer.visible!=item.shadow.visible:return false
		for part in [item.renderer,item.shadow]:
			if part.layers!=Layer.MASK or _draws(r.camera,part)!=on:return false
	return _draws(r.camera,r.ground) and _draws(r.camera,r.labels.urk)

func _terrain()->bool:
	var r=f.regional
	for item in _active_pieces():
		var marker:Transform3D=item.renderer.transform
		if not marker.is_finite() or not item.shadow.transform.is_finite():return false
		if not is_equal_approx(marker.origin.y,r.ecology._height(r,item.site)):return false
		if Vector2(marker.origin.x,marker.origin.z)!=item.site.p:return false
		if item.samples.size()!=9:return false
		for p in item.samples:
			if r.sample_at(p.x,p.y)<=95.:return false
	return true

func _empty()->bool:
	var r=f.regional
	return not r.camps.visible and _active_pieces().is_empty() and r.paint.get_shader_parameter("camp_ink")==Vector4.ZERO

func _switches()->void:
	var r=f.regional
	var scene:=_snapshot()
	var date:float=app.selected_date
	var camera:Transform3D=r.camera.transform
	var rendered:=DisplayServer.get_name()!="headless"
	var on:=PackedByteArray()
	if rendered:on=await _pixels()
	key(KEY_L)
	await flush()
	click(app.layers.rows.habitation)
	check(_permitted(false) and r.ecology.visible and _snapshot()==scene,"Bewoning alone filters every piece, shadow and ground marking")
	var off:=PackedByteArray()
	if rendered:off=await _pixels()
	click(app.layers.rows.habitation)
	check(_permitted(true) and app.selected_date==date and camera==r.camera.transform and not app.moving_time,"Restore on pause with the same date and viewpoint")
	if rendered:
		var back:=await _pixels()
		check(on!=off and on==back,"Regional viewport changes and returns pixel for pixel")
	click(app.layers.rows.vegetation)
	click(app.layers.rows.wildlife)
	check(_snapshot()==scene and _permitted(true) and not r.ecology.visible and not r.fauna.visible,"People remain as both natural layers are removed")
	key(KEY_ESCAPE)
	await flush()
	_at_year(date+17.)
	var alone:=_snapshot()
	app.layers.set_layer("vegetation",true)
	app.layers.set_layer("wildlife",true)
	f.draw_frame()
	check(alone==_snapshot() and _terrain(),"Ground contact after a date change is independent of plant and animal layers")
	_at_year(date)
	check(_snapshot()==scene,"Reversing time restores every mesh, shadow and local slope")

func _look()->void:
	var r=f.regional
	var before:=_snapshot()
	var stable:=true
	for angle in ["tilt","top"]:
		f.move_to("urk",angle,0.)
		for i in 12:
			app._orient(i*TAU/12.)
			for item in _active_pieces():
				var hit:Vector2=r.camera.unproject_position(item.renderer.position)
				stable=stable and Rect2(48.,64.,1184.,588.).has_point(hit)
			stable=stable and _snapshot()==before and _terrain()
	check(stable,"All symbols stay fixed through twelve bearings and both camera angles")
	app._orient(0.)
	f.move_to("urk","tilt",0.)

func _run()->void:
	root.size=Vector2i(1280,720)
	app=load(ProjectSettings.get_setting("application/run/main_scene")).instantiate()
	root.add_child(app)
	app.set_process(false)
	board=app.board
	f=app.field
	await flush()
	var r=f.regional
	var camps=r.camps
	var camera:Camera3D=r.camera
	var ground:Mesh=r.ground.mesh
	check(_empty() and _permitted(true),"Opening map has no prehistoric habitation or ground marks")
	await work_book(app.DUNE_EXAMPLE)
	check(app.presentation.active and app.selected_date==Places.DUNE_YEAR and not app.moving_time and f.area=="urk" and camera.size<1500.,"Urk-E4 bookmark opens the 5900 BCE map on pause")
	check(_active_pieces()==camps.dune and camps.dune.size()==5 and _terrain(),"Only the Mesolithic group sits on dry terrain")
	var early:=_snapshot()
	_look()
	await _switches()
	var seen:=Vector2i.ZERO
	var safe:=true
	var edges:=0
	for span in [range(-6199,-5528,10),range(-4179,-4028,3)]:
		for t in span:
			_at_year(t)
			if camps.visible:
				if t< -5000:seen.x+=1
				else:seen.y+=1
				safe=safe and _terrain() and _active_pieces()==(camps.dune if t< -5000 else camps.levee)
				var ink:Vector4=r.paint.get_shader_parameter("camp_ink")
				if ink.w>0. and ink.w<.99:edges+=1
	check(seen.x>35 and seen.y>25 and edges>12 and safe,"Both display windows ease in and out on sampled dry footprints")
	_at_year(-4900.)
	check(_empty(),"No implied continuity between archaeological episodes")
	_at_year(Places.DUNE_YEAR)
	check(early==_snapshot(),"Return through the shared timeline recovers Urk-E4")
	key(KEY_ESCAPE)
	await flush()
	check(not app.presentation.active and camera.size>7000. and early==_snapshot(),"Exit close view without losing the world placement")
	app.layers.set_layer("habitation",false)
	await work_book(app.LEVEE_EXAMPLE)
	check(_permitted(false) and app.selected_date==Places.LEVEE_YEAR and not app.moving_time,"Switch preference survives a jump to Swifterbant")
	app.layers.set_layer("habitation",true)
	check(_active_pieces()==camps.levee and camps.levee.size()==6 and _terrain() and camera.size<1600.,"Only the S3 group occupies the dry levee at 4150 BCE")
	var axis:Vector3=camps.levee[0].direction.x
	check(axis.x>0. and is_equal_approx(axis.x,axis.z),"S3 long axis points northwest to southeast")
	check(r.paint.get_shader_parameter("levee_ink").z==1. and r.paint.get_shader_parameter("dune_ink").z==0.,"Local freshwater vegetation at Swifterbant, no earlier bank filter")
	_look()
	await _switches()
	app._book_date(app.book.get_item_index(app.BANK_EXAMPLE))
	check(_empty() and r.fauna.visible and camps.view==Places.Site.NONE,"Original Schokland bookmark still shows beavers alone")
	_at_year(Places.LEVEE_YEAR)
	check(camps.visible and camera.size>7000.,"Seeking to 4150 BCE does not impose a close view")
	app.pick_year(app.MODERN_DATE)
	check(_empty() and r.paint.get_shader_parameter("levee_ink")==Vector3.ZERO,"A direct jump to today clears the habitation and local vegetation")
	await work_book(app.DUNE_EXAMPLE)
	check(r.camera==camera and r.ground.mesh==ground and early==_snapshot(),"Returning from today uses the original terrain and camera")
	app._go_stage(.5)
	check(_empty(),"No prehistoric group on the undated ice advance")
	for t in [-8999.,-6400.,-5499.,-4200.,-3900.,800.,1385.,1832.]:
		app.pick_year(t)
		safe=safe and _empty()
	check(safe,"No lingering prehistoric objects in other periods")
	print("Verblijf 06G: %d passed, %d failed"%[passed,failed])
	quit(0 if failed==0 else 1)
