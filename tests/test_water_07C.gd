extends "res://tests/test_works_04Y.gd"
## Registered map coordinates, recorded areas and the direction of pumping.
const Pump=preload("res://scripts/gemaal_06U.gd")

func _shore()->void:
	var path:PackedVector3Array=board.embankments.paths.urk_lemmer.pts
	var before:=FileAccess.get_file_as_bytes(board.HYDRO)
	var now:=before.duplicate()
	board.meet_urk(now,path)
	var attached:=true
	var changed:=0
	var preserved:=true
	for row in range(-80,-19):
		var x:=lerpf(path[0].x,path[1].x,inverse_lerp(path[0].z,path[1].z,row*8.))
		for col in range(-6,35):
			var i:=((288+row)*513+168+col)*16
			for c in [0,4,12]:
				if before.decode_float(i+c)!=now.decode_float(i+c):preserved=false
			var land:=maxf(now.decode_float(i+4),now.decode_float(i+8))
			if col*8.>x+7. and land<=0.:attached=false
			if col*8.<x-30. and land>=0.:attached=false
			if now.decode_float(i+8)>before.decode_float(i+8):changed+=1
	check(changed>0 and attached,"Westermeerdijk meets the island without an inlet on its east")
	check(preserved,"1850 and 1924 shorelines and the emergence order survive")
	check(path[0]==Vector3(0.,0.,-160.) and path[1].is_equal_approx(Vector3(-9.303,0.,-668.914)),"Crest follows the surveyed north shore")
	check(board.embankments.point_at("urk_lemmer",.387).distance_to(Vector3(106.,0.,-9490.))<4.,"1939 construction still meets the closure crane")

func _bridge()->void:
	var model=board.bridges
	model.update_year(1970.7)
	var cabin:MeshInstance3D=model.ketel.get_node("Brugwachter")
	var x:Vector3=model.ketel.transform*cabin.position
	var line:Vector3=Geometry3D.get_closest_point_to_segment(x,model.K_SOUTH,model.K_NORTH)
	check(cabin.visible and x.x>line.x and x.z>line.z and x.distance_to(model.K_SOUTH)<300.,"Tower stands on the Ketelmeer side by the southern movable span")
	model.update_year(1969.)
	check(not cabin.visible,"No cabin before the deck is ready")

func _pump()->void:
	var west:=true
	var last:=Pump.water_at(0.)
	for i in range(1,121):
		var now:=Pump.water_at(i/120.)
		west=west and now.x<=last.x and now.y<=last.y
		last=now
	check(west and last.x+200.<Pump.water_at(0.).x and last.y+42.<Pump.water_at(0.).y,"Flow is uphill from the Urkervaart to the IJsselmeer")
	await work_book(app.U_DROOG)
	check(board.water.y==1. and not board.polder.station_on,"Urk was not pumping during drainage")
	await work_book(app.U_STOOM)
	check(board.polder.station_on and board.polder.lesson and board.current.y<220.,"The working 1942 pump is visible at its bookmark")
	check(board.tag_rects.size()==1 and board.tag_rects[0].size.y>110.,"Section diagram is drawn over the working pump")
	board.polder.pompseconden=.4
	board.set_projection()
	var place:Vector3=board.polder.vapour[0].position
	board.polder.pompseconden=.9
	board.set_projection()
	check(board.polder.vapour[0].position.x<place.x,"Discharge flows west as the action advances")
	board.polder.pompseconden=.4
	board.set_projection()
	check(board.polder.vapour[0].position==place,"Rewinding restores the pump effect")
	board.polder.pompseconden=-1.

func _boundaries()->void:
	var g=board.grenzen
	check(g.OVERDRACHT=={1950:101,1963:371,1978:37,1992:103,2001:483,2019:164},"Changes match CBS GM0184")
	for year:int in g.OVERDRACHT:
		await work_book(app.GRENS+g.OVERDRACHT.keys().find(year))
		check(g.actief and g.jaar==year and floori(board.year)==year,"Actual bookmark year "+str(year))
		check(board.tag_rects.size()>0 and board.tag_rects[0].size.y>55.,"Boundary panel at "+str(year))
	for routes in [[g.BOS_OUD,g.BOS_NIEUW],[g.ZUID_OUD,g.ZUID_NIEUW]]:
		check(routes[0][0]==routes[1][0] and routes[0][-1]==routes[1][-1],"2019 outline joins the unchanged boundary")
	app.pick_year(1800.)
	check(not g.actief,"No modern boundary over the island after rewinding")

func _in_view(outline:Array)->bool:
	var rect:=Rect2(Vector2.ZERO,board.size).grow(-3.)
	for point in outline:
		if not rect.has_point(board.project(Vector3(point[0],0.,point[1]))):return false
	return true

func _tour()->void:
	var seen:Array[int]=[]
	var outline:Array=[]
	var shapes=JSON.parse_string(FileAccess.get_file_as_string(board.embankments.OUTLINE))
	for feature in shapes.features:
		if feature.id=="nop":outline=feature.vertices_xz_m
	for shot in app.reis.shots:
		if shot.lens not in ["pomp","grens","ring"]:continue
		app._render_tour(shot.at+.5*shot.seconds)
		await flush()
		if shot.lens=="grens":
			if board.grenzen.actief and board.tag_rects.size()>0 and board.tag_rects[0].size.y>55.:
				seen.append(board.grenzen.jaar)
			if board.grenzen.jaar==2019:
				check(_in_view(board.grenzen.BOS_NIEUW) and _in_view(board.grenzen.ZUID_NIEUW),"Both changed areas are in frame")
		elif shot.lens=="ring":
			check(not outline.is_empty() and _in_view(outline),"Whole ring in frame at "+str(board.year))
		else:
			check(board.polder.station_on and board.polder.pompseconden>0. and board.tag_rects.size()==1 and board.tag_rects[0].size.y>110.,"Pump cutaway during continuous journey")
	check(seen==board.grenzen.OVERDRACHT.keys(),"All six dates have a land transfer chart on the continuous journey")

func _run()->void:
	root.size=Vector2i(1280,720)
	app=load(ProjectSettings.get_setting("application/run/main_scene")).instantiate()
	root.add_child(app)
	app.set_process(false)
	board=app.board
	await flush()
	_shore()
	_bridge()
	await _pump()
	await _boundaries()
	await _tour()
	print("Water 07C: %d passed, %d failed"%[passed,failed])
	quit(0 if failed==0 else 1)
