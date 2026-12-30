extends "res://tests/test_landscape_05M.gd"
## Exercise the real viewer and geography, in both time directions.
var submitted:Array[Array]=[]

func _record(key:int,index:int,tr:Transform3D)->void:
	if index==submitted[key].size():submitted[key].append(tr)
	else:submitted[key][index]=tr

func _read_transform(e,key:int,index:int)->Transform3D:
	if not submitted.is_empty():return submitted[key][index]
	return e.batches[key].get_instance_transform(index)

func _deer(e)->int:
	return e.count[12]+e.count[13]+e.count[14] if e.visible else 0

func _snapshot(e)->Array:
	var result:=[]
	for i in 16:
		for j in e.count[i]:result.append(_read_transform(e,i,j))
	return result

func _grounded(e,r)->bool:
	if not e.visible or e.count[15]<=0:return false
	var total:=0
	for i in 15:
		var m:MultiMesh=e.batches[i]
		if m.visible_instance_count!=e.count[i]:return false
		for j in e.count[i]:
			var tr:=_read_transform(e,i,j)
			var at:=tr.origin
			if at==Vector3.ZERO or tr.basis.x.length()<1.:return false
			if not tr.is_finite() or at.y<0. or at.y>500.:return false
			if r.sample_at(at.x,at.z)<=(275. if i>=12 else 65.):return false
			total+=1
	return total==e.count[15]

func _run()->void:
	root.size=Vector2i(1280,720)
	app=load(ProjectSettings.get_setting("application/run/main_scene")).instantiate()
	root.add_child(app)
	app.set_process(false)
	f=app.field
	board=app.board
	await flush()
	var r=f.regional
	var original=r.ground.mesh
	var cam=r.camera
	var e=r.ecology
	if DisplayServer.get_name()=="headless":
		for i in 16:submitted.append([])
		e.inspect_instance=_record
		print("Checking transforms submitted to the headless renderer")
	else:
		print("Checking MultiMesh transform readback from the graphics renderer")
	var seq=e.chronology
	check(app.unified and board.view_ready and not e.visible,"The viewer opens with the original ice landscape")
	var valid:bool=seq.regional.size()==12
	for i in seq.regional.size():
		var grid:PackedByteArray=seq.model_grid(i)
		valid=valid and grid.size()==160000
		for value in grid:
			if value>5:valid=false;break
	check(valid and seq.model_grid(12).is_empty(),"All twelve 400 by 400 grids are checked, including valid unknowns")
	check(seq.context(-199999.).left=="ice202" and seq.context(-23550.).right=="ice25","The first model and the Doggerland view use the geological clock")
	check(seq.context(-148050.).mode=="undated" and seq.context(-148050.,.4).mode=="undated" and seq.context(-188050.).right=="ice190","No calendar interpolation across the Saalian episode")
	var dated:=true
	for j in seq.bins.size():
		var t:float=seq.bins[j]
		var at:Dictionary=seq.context(t)
		dated=dated and at.style.is_equal_approx(seq.weights[j]) and int(t)==1-int(seq.anchors[j].bce)
		if j>0 and j<seq.bins.size()-1:
			dated=dated and seq.context(t-.01).style.is_equal_approx(seq.context(t+.01).style)
	check(dated and seq.bins.size()==10,"Civil years resolve to all ten stages with continuous weights")
	var example:Dictionary=seq.context(-5769.)
	check(example.left==6000 and example.right==5500 and example.deer==0.,"5770 BCE is between regional controls, with no Schokland deer")
	check(seq.context(-2499.).style.y<seq.context(-4499.).style.y,"Wet woodland gives way to more open peat")
	check(seq.context(-1498.).mode=="outside" and seq.context(1857.).mode=="outside","No extrapolation beyond the regional series")
	app._book_date(app.book.get_item_index(app.GROVE_EXAMPLE))
	await flush()
	check(app.selected_date==-4399. and f.area=="sch" and app.presentation.active and not app.moving_time,"The 4400 BCE bookmark opens paused on the same map")
	check(e.visible and _deer(e)>0 and _grounded(e,r),"Woodland, marsh and the small deer groups share the dry surface")
	var original_set:=_snapshot(e)
	check(e.count[0]+e.count[1]+e.count[2]>0 and e.count[3]+e.count[4]+e.count[5]>0 and e.count[9]+e.count[10]+e.count[11]>0,"Broad crowns, wet woodland and sedges coexist")
	app._orient(.37)
	check(e.visible and _grounded(e,r) and r.camera==cam,"Rotation keeps the symbols on dry ground")
	f.move_to("sch","top",0.)
	check(e.visible and _grounded(e,r) and is_equal_approx(f.top,1.),"Vertical view keeps the same landscape")
	app._orient(0.)
	var on_land:=true
	var visited:=0
	for year in [-7899.,-5769.,-5499.,-4500.,-4399.,-4199.,-3849.,-3700.,-3399.,-2749.,-2499.,-2100.]:
		app.pick_year(year)
		f.move_to("urk" if year< -5499. else "sch","tilt",0.)
		on_land=on_land and _grounded(e,r)
		if year<= -4899. or year>= -3699.:on_land=on_land and _deer(e)==0
		visited+=e.count[15]
	print("Symbols checked across twelve dates: ",visited)
	check(on_land and visited>0,"Roots and animal positions follow the moving shoreline, with deer restricted to the example period")
	app.pick_year(-4399.)
	f.move_to("region","tilt",0.)
	check(not e.visible and r.paint.get_shader_parameter("woodland").w>0.,"Continental zoom removes individual symbols before the ground tint")
	f.move_to("sch","tilt",0.)
	check(_snapshot(e)==original_set,"Reverse seek and rotation restore identical transforms")
	app._line_changed(false)
	check(e.visible and _snapshot(e)==original_set,"The modern reference coastline does not create vegetation")
	app.pick_year(app.MODERN_DATE)
	check(not e.visible and r.paint.get_shader_parameter("woodland")==Vector4.ZERO,"Direct jump to Heden clears all prehistoric symbols and colours")
	app._book_date(app.book.get_item_index(app.GROVE_EXAMPLE))
	check(e.visible and _deer(e)>0 and r.camera==cam and r.ground.mesh==original,"Return from Heden without replacing the camera or terrain")
	app._go_stage(.5)
	check(not e.visible and r.paint.get_shader_parameter("woodland")==Vector4.ZERO,"Undated glacial phase clears the layer")
	app.pick_year(1100.)
	check(seq.context(1100.).mode=="outside" and e.current.mode=="peat" and _deer(e)==0,"Medieval wetlands use their own interpretation without prehistoric fauna")
	print("Vegetatie 06C: %d passed, %d failed"%[passed,failed])
	quit(0 if failed==0 else 1)
