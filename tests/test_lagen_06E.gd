extends "res://tests/test_landscape_05M.gd"
## Real controls, shared timeline, reversible plant/animal drawings.
const Peat=preload("res://scripts/veen_06E.gd")
var submitted:Array[Array]=[]

func _record(key:int,index:int,tr:Transform3D)->void:
	if index==submitted[key].size():submitted[key].append(tr)
	else:submitted[key][index]=tr

func _snapshot(e,first:int,last:int)->Array:
	var snapshot:=[]
	if e.visible:
		for i in range(first,last):
			for j in e.count[i]:snapshot.append(submitted[i][j])
	return snapshot

func _run()->void:
	root.size=Vector2i(1280,720)
	app=load(ProjectSettings.get_setting("application/run/main_scene")).instantiate()
	root.add_child(app)
	app.set_process(false)
	board=app.board
	f=app.field
	await flush()
	var p=app.presentation
	var l=app.layers
	var r=f.regional
	var e=r.ecology
	var n=r.north_cover
	for i in 16:submitted.append([])
	e.inspect_instance=_record
	check(l.normal.is_visible_in_tree() and l.enabled.values().count(true)==3 and not l.panel.visible,"All three layers default to on, menu is closed")
	click(l.normal)
	await flush()
	check(l.panel.is_visible_in_tree() and l.normal.button_pressed and not l.panel.get_global_rect().intersects(app.interface.slider.get_global_rect()),"Footer button opens the layer menu clear of the slider")
	click(l.rows.vegetation)
	check(not n.enabled and not n.visible and n.tiles==Vector4.ZERO and l.enabled.wildlife and l.enabled.habitation,"Hide northern canopy and colour independently")
	app.pick_year(-123050.)
	check(not n.visible and n.tiles==Vector4.ZERO,"A change of date keeps the vegetation preference")
	click(l.rows.vegetation)
	check(n.visible and n.tiles.w==1. and l.panel.visible,"Paused Eemian restores the same layer")
	key(KEY_ESCAPE)
	await flush()
	check(not l.panel.visible and not p.active,"Escape closes just the layer menu")
	app._book_date(app.book.get_item_index(app.GROVE_EXAMPLE))
	await flush()
	var trees:=_snapshot(e,0,12)
	var deer:=_snapshot(e,12,15)
	var position:Transform3D=r.camera.transform
	var time:float=app.selected_date
	check(not trees.is_empty() and not deer.is_empty(),"Schokland has both vegetation and wildlife")
	click(l.expanded)
	await flush()
	check(l.panel.visible and l.expanded.button_pressed,"The enlarged view has the same switches")
	l.refresh()
	p.tick(.1)
	click(l.rows.vegetation)
	check(_snapshot(e,0,12).is_empty() and _snapshot(e,12,15)==deer and e.count[15]==deer.size(),"Deer and their shadows stay in place without vegetation")
	check(r.paint.get_shader_parameter("woodland")==Vector4.ZERO and r.paint.get_shader_parameter("water_paint")>0.,"Vegetation leaves the water colour alone")
	click(l.rows.wildlife)
	check(not e.visible and not l.enabled.wildlife,"Both layers off leaves no ghost shadows")
	click(l.rows.vegetation)
	check(_snapshot(e,0,12)==trees and _snapshot(e,12,15).is_empty() and e.count[15]==trees.size(),"Plants and their shadows stay in place without deer")
	click(l.rows.wildlife)
	check(_snapshot(e,0,12)==trees and _snapshot(e,12,15)==deer and position==r.camera.transform and time==app.selected_date and not app.moving_time,"Restore both layers without changing view or date")
	key(KEY_ESCAPE)
	check(p.active and not l.panel.visible,"First Escape leaves the map enlarged")
	p.tick(4.)
	key(KEY_L)
	await flush()
	check(l.panel.visible and p.tools.visible,"L reveals the controls after the bar has faded")
	key(KEY_L)
	check(not l.panel.visible,"L also closes the menu")
	var a:Dictionary=Peat.sample(e.chronology,-1499.,-1.)
	var b:Dictionary=Peat.sample(e.chronology,-1498.99,-1.)
	check(a.strength==1. and a.style==b.style and b.strength==1. and a.deer==0. and b.deer==0.,"No reset or extra fauna at the end of the Bronze Age source series")
	app.pick_year(-1499.)
	f.move_to("sch","tilt",0.)
	var edge:=_snapshot(e,0,12)
	# The public date picker floors years. Exercise the fractional renderer directly.
	r.set_year(-1498.999)
	e.sync(r)
	var joined:=_snapshot(e,0,12)
	var smooth:=edge.size()==joined.size() and not edge.is_empty()
	for i in mini(edge.size(),joined.size()):
		var first:Transform3D=edge[i]
		var second:Transform3D=joined[i]
		smooth=smooth and first.origin.distance_to(second.origin)<.01 and first.basis.x.distance_to(second.basis.x)<.01
	check(smooth and r.year> -1499.,"Continuous placement and height across the two vegetation periods")
	var valid:=true
	var total:=0
	var occupied:=0
	for t in [-1500.,-1499.,-1498.,-1099.,-499.,-399.,-249.,1.,100.,420.,799.,800.,850.,900.,901.,1000.,1100.,1180.,1250.,1300.,1340.,1375.,1400.]:
		app.pick_year(t)
		f.move_to("sch","tilt",0.)
		var plants:=_snapshot(e,0,12)
		valid=valid and _snapshot(e,12,15).is_empty()
		if not plants.is_empty():occupied+=1
		for tr:Transform3D in plants:
			var at:=tr.origin
			if not tr.is_finite() or at.y<0. or at.y>350. or r.sample_at(at.x,at.z)<=65.:valid=false
		total+=plants.size()
	print("Symbols over 23 dates: ",total," / non-empty views: ",occupied)
	check(valid and total>0 and occupied>=17,"Roots stay on dry terrain through the source and grid changes")
	app._book_date(app.book.get_item_index(app.PEAT_EXAMPLE))
	await flush()
	var before:=_snapshot(e,0,12)
	check(app.selected_date==800. and not app.moving_time and f.area=="urk" and not before.is_empty() and e.count[9]+e.count[10]+e.count[11]>0,"Urk bookmark has wetland margins")
	app.pick_year(1150.)
	f.move_to("sch","tilt",0.)
	check(e.current.clearance>0. and Peat.opening(1150.,Peat.vicinity(Vector2.ZERO,r.spec.places))==1. and Peat.opening(1150.,Vector2.ZERO)==0.,"Medieval opening is local")
	var inhabited:=_snapshot(e,0,12)
	l.set_layer("habitation",false)
	check(_snapshot(e,0,12)==inhabited,"Hiding settlements never undoes their landscape history")
	app._book_date(app.book.get_item_index(app.PEAT_EXAMPLE))
	check(_snapshot(e,0,12)==before,"Rewind restores exactly the same wetland")
	app.pick_year(1450.)
	check(not e.visible and r.paint.get_shader_parameter("woodland")==Vector4.ZERO,"Regional pilot hands over to the historical village")
	app._book_date(app.book.get_item_index(280005))
	var road:float=board.surface.get_shader_parameter("route_year")
	check(board.lanes.visible and road>1959. and road<1960.,"Forest planting is visible while habitation is hidden")
	l.set_layer("vegetation",false)
	check(not board.lanes.visible and not board.surface.get_shader_parameter("forest_enabled") and board.surface.get_shader_parameter("route_year")==road and board.surface.get_shader_parameter("front_clock")==board.lanes.texture,"Urkerbos is hidden without disabling routes or canals")
	app._book_date(app.book.get_item_index(280010))
	check(not board.lanes.visible and not l.enabled.vegetation,"Forward seek keeps Urkerbos hidden")
	l.set_layer("vegetation",true)
	check(board.lanes.visible and board.surface.get_shader_parameter("forest_enabled"),"Urkerbos returns immediately in 1996")
	if p.active:key(KEY_ESCAPE)
	l.set_layer("vegetation",false)
	l.set_layer("wildlife",false)
	app._toggle_journey()
	_step(.05)
	check(app.journey!=app.Leg.OFF and not n.visible and l.enabled.values().count(true)==0,"The guided journey respects all three choices")
	for dim in [Vector2i(1024,768),Vector2i(1536,720),Vector2i(1280,720)]:
		root.size=dim
		await flush()
		key(KEY_L)
		await flush()
		var rect:Rect2=l.normal.get_global_rect()
		var gap:Rect2=app.interface.endpoint_row.get_child(1).get_global_rect()
		check(l.panel.visible and app.interface.root.get_global_rect().encloses(l.panel.get_global_rect()) and not l.panel.get_global_rect().intersects(app.interface.slider.get_global_rect()) and gap.encloses(rect) and not rect.intersects(p.expand.get_global_rect()) and not rect.intersects(app.replay_row.get_global_rect()),"Layer controls fit beside replay at "+str(dim))
		key(KEY_ESCAPE)
	print("Lagen 06E: %d passed, %d failed"%[passed,failed])
	quit(0 if failed==0 else 1)
