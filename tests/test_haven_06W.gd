extends "res://tests/test_groei_06V.gd"
## Exercise the optional harbour chapter through the viewer's own clock.
## Coordinates below describe the staged illustration, not a survey.

func _quay_year(t:float)->void:
	_jump(app._between(chapter.HARBOUR_TIMES,t,1))
	check(absf(board.year-t)<.001,"Harbour timeline reaches "+str(t))

func _quay_site(hall:MeshInstance3D,centre:Vector2,yaw:float)->bool:
	var axis:=Vector3(cos(yaw),0.,-sin(yaw))
	return hall.is_visible_in_tree() and Vector2(hall.position.x,hall.position.z).distance_to(centre)<2. and hall.basis.x.normalized().dot(axis)>.995

# Test the four transformed corners of each real mesh against a named
# shoreline from haven.json. Avoid relying on the order of the stages.
func _on_quay(hall:MeshInstance3D,year:int)->bool:
	if not hall.is_visible_in_tree() or not hall.mesh:return false
	var bounds:=hall.mesh.get_aabb()
	for stage in board.precinct.stages:
		if int(stage.year)!=year:continue
		for outline in stage.land:
			var ring:=PackedVector2Array()
			for p in outline:ring.append(Vector2(p[0],p[1]))
			var dry:=true
			for x in [bounds.position.x,bounds.end.x]:
				for z in [bounds.position.z,bounds.end.z]:
					var corner:=hall.transform*Vector3(x,0.,z)
					if not Geometry2D.is_point_in_polygon(Vector2(corner.x,corner.z),ring):dry=false
			if dry:return true
	return false

# Use the actual wall triangles at waist height, so a roof lip or a
# shared foundation cannot make detached halls pass this check.
func _wall_section(node:MeshInstance3D,y:float)->PackedVector2Array:
	var vertices:=node.mesh.get_faces()
	var outline:=PackedVector2Array()
	for i in range(0,vertices.size(),3):
		for j in 3:
			var a:=node.transform*vertices[i+j]
			var b:=node.transform*vertices[i+(j+1)%3]
			if (a.y<y)==(b.y<y):continue
			var hit:=a.lerp(b,inverse_lerp(a.y,b.y,y))
			outline.append(Vector2(hit.x,hit.z))
	# These three bodies are rectangular up to the first canopy.
	return Geometry2D.convex_hull(outline)

func _connected(fish)->bool:
	if not (fish.wing.visible and fish.corner.visible and fish.apron.visible):return false
	for height in [1.4,3.6]:
		var cut:float=fish.corner.position.y+height
		var link:=_wall_section(fish.corner,cut)
		for end in [fish.wing,fish.apron]:
			var overlap:=Geometry2D.intersect_polygons(link,_wall_section(end,cut))
			if overlap.is_empty():return false
			var bounds:=Rect2(overlap[0][0],Vector2.ZERO)
			for p in overlap[0]:bounds=bounds.expand(p)
			if bounds.size.length()<20.:return false
	return true

func _quay_state()->Array:
	var result:=[eye.transform,eye.size,board.precinct.phase_pair]
	for item in chapter.fish.get_children():
		if item is MeshInstance3D:result.append(item.transform if item.is_visible_in_tree() else null)
	return result

# The legacy harbour mesh still includes the sheds on the opposite
# shore. No vertices tagged as sheds should survive on the auction site.
func _has_ghost_shed(index:int)->bool:
	var arrays:Array=board.precinct.phases[index].surface_get_arrays(0)
	var points:PackedVector3Array=arrays[Mesh.ARRAY_VERTEX]
	var kind:PackedVector2Array=arrays[Mesh.ARRAY_TEX_UV2]
	for i in points.size():
		if kind[i].y>.5 and points[i].z>235. and points[i].x<457.:return true
	return false

func _run()->void:
	root.size=Vector2i(1280,720)
	app=load(ProjectSettings.get_setting("application/run/main_scene")).instantiate()
	root.add_child(app)
	app.set_process(false)
	board=app.board
	f=app.field
	await flush()
	eye=board.camera
	chapter=board.groei
	dikes=board.embankments
	var fish=chapter.fish
	var terrain:Mesh=board.region.ground.mesh
	await work_book(app.PLAY_KADE)
	check(app.work_playing and app.on_bult and chapter.lesson and chapter.harbour,"Optional harbour playback")
	check(app.bult_timing==chapter.HARBOUR_TIMES and floori(board.year)==1949,"Dedicated clock starts in 1949")
	check(fish.east.is_visible_in_tree() and not fish.quay.visible,"Oosthavenkade first")
	for i in [10,11,12]:
		check(not _has_ghost_shed(i),"No background sheds overlapping or replacing auction roofs in stage "+str(i))
	var forward:=true
	var before:=Vector3.ZERO
	var speed:=Vector2.ZERO
	var moving:=true
	var linked:=true
	var edges:=Vector2i.ZERO
	for i in range(1,441):
		var last:float=board.year
		before=board.current
		app._process(.25)
		var now:Vector3=board.current
		speed.x=maxf(speed.x,absf(log(now.y/before.y)))
		speed.y=maxf(speed.y,Vector2(now.x-before.x,now.z-before.z).length()/before.y)
		# The permanent walls replace the shoring near the ends of
		# each phase. Check all samples during active reclamation.
		var phase:Vector3=board.precinct.phase_pair
		if phase.x>=9. and phase.x<=10. and phase.z>=.10 and phase.z<=.85:
			edges[int(phase.x)-9]+=1
			moving=moving and _shown(fish.fill)==(1 if board.year<1970. else 2) and not fish.apron.visible
		linked=linked and fish.corner.visible==(fish.wing.visible and fish.apron.visible)
		forward=forward and board.year>last and board.camera==eye and eye.transform.is_finite() and board.region.ground.mesh==terrain
	check(forward and not app.work_playing and absf(board.year-2005.96)<.001,"One landscape through the final frame")
	print("Maximum harbour camera steps ",speed)
	check(speed.x<.32 and speed.y<.29,"Smooth camera at quarter-second intervals")
	check(linked,"The corner exists only while both wings stand, across all 440 updates")
	check(moving and edges.x>5 and edges.y>5,"Work edges advance into the harbour ahead of the new roofs")
	check(not fish.apron.visible and fish.apron_floor.visible and fish.achterhuis.visible and fish.neighbours.visible,"2005 open quay and new southern block")
	_quay_year(1963.1)
	check(board.precinct.phase_pair.z==0. and not fish.quay.visible,"Pre-works outline")
	_quay_year(1964.7)
	check(is_equal_approx(board.precinct.phase_pair.z,.86) and not fish.quay.visible,"The land precedes the auction")
	_quay_year(1966.5)
	check(not fish.east.visible and not fish.wing.visible and not fish.apron.visible,"Only the first southern hall")
	check(_quay_site(fish.quay,Vector2(318.,358.),.05) and _on_quay(fish.quay,1971),"East–west hall fits inside the southern quay")
	var south:=_quay_state()
	_quay_year(1971.5)
	check(board.precinct.phase_pair.x==10. and not fish.wing.visible,"Southern quay complete before 1974")
	_quay_year(1974.7)
	check(fish.wing.visible and not fish.apron.visible,"Only the short east addition")
	_quay_year(1978.)
	var view:Transform3D=eye.transform
	var span:=eye.size
	var join:Vector3=fish.quay.to_local(fish.wing.global_position)
	check(join.x>0. and absf(join.z)<5. and _on_quay(fish.wing,1971) and not fish.apron.visible,"1974 wing joins the east end on dry land")
	check(not fish.corner.visible,"No later corner when the connecting quay is narrow")
	var extension:=_quay_state()
	_quay_year(1980.15)
	check(board.precinct.phase_pair.x==10. and board.precinct.phase_pair.z>.4 and board.precinct.phase_pair.z<.6 and fish.quay.visible and not fish.apron.visible,"Stem widening in progress")
	_quay_year(1981.01)
	check(board.precinct.phase_pair.x==11. and not fish.apron.visible,"Wider quay first")
	_quay_year(1982.8)
	check(_quay_site(fish.apron,Vector2(417.,291.),-PI*.5+.045) and _on_quay(fish.apron,1981),"Perpendicular hall on widened quay")
	check(_on_quay(fish.quay,1981) and _on_quay(fish.wing,1981),"Both southern buildings remain dry")
	check(view.is_equal_approx(eye.transform) and is_equal_approx(span,eye.size),"Same viewpoint before and after widening")
	check(_shown(fish.freight)>0 and not fish.inland.visible,"Loading at the harbour")
	check(_on_quay(fish.corner,1981),"The return is entirely on the widened quay")
	check(_connected(fish),"The walls meet both the 1974 wing and the 1982 hall")
	var renewed:=_quay_state()
	_quay_year(fish.SEA_OPEN-.5)
	check(fish.crates[4].visible and not fish.crates[7].visible,"Before the sea auction opens")
	_quay_year(fish.SEA_OPEN+1.)
	check(fish.inland.visible and fish.crates[7].visible and fish.crates[4].visible,"Westwal and harbour trade overlap")
	check(_shown(fish.freight.slice(0,5))==0 and _shown(fish.freight.slice(5))>0,"Freight moves inland")
	check(_connected(fish),"Moving the sea auction to Westwal leaves the corner intact")
	var split:=_quay_state()
	_quay_year(2000.8)
	check(not fish.quay.visible and not fish.wing.visible and fish.apron.visible,"South site cleared while the perpendicular hall remains")
	check(not fish.corner.visible,"No detached link after the southern block is removed")
	check(fish.achterhuis.visible and not fish.crates[10].visible,"Construction precedes the lake auction move")
	_quay_year(fish.LAKE_MOVE+.8)
	check(_on_quay(fish.achterhuis,1981) and Vector2(fish.achterhuis.position.x,fish.achterhuis.position.z).distance_to(Vector2(281.,356.))<2.,"New lake auction on the south quay")
	check(fish.crates[10].visible and fish.crates[11].visible and fish.inland.visible,"Lake and sea auctions both active")
	_quay_year(2004.)
	check(fish.apron.visible and fish.achterhuis.visible,"Both harbour buildings still present in 2004")
	for pair in [[fish.SEA_OPEN+1.,split],[1982.8,renewed],[1978.,extension],[1966.5,south]]:
		_quay_year(pair[0])
		check(_quay_state()==pair[1],"Rewind restores the whole scene at "+str(pair[0]))
	app._orient(.52)
	_quay_year(1982.8)
	check(absf(board.bearing-.52)<.001,"Turning the camera overrides the guided view across seeks")
	app._orient(0.)
	for i in app.KADE_STOPS.size():
		var id:int=app.KADE_STOPS[i]
		app.bult_buttons[app.bult_buttons.keys()[i]].pressed.emit()
		check(absf(board.year-app.KADE_DATES[id])<.0001 and not app.work_playing,"Harbour stop "+str(i+1))
		check(app.topic.text==chapter.story(board.year)[1] and app.intro.text==chapter.story(board.year)[2],"Harbour text "+str(i+1))
	_quay_year(1982.8)
	app.layers.set_layer("habitation",false)
	check(not _draws(eye,fish.quay) and not _draws(eye,fish.apron) and not _draws(eye,fish.corner),"Hide both halls and their connection")
	app.layers.set_layer("habitation",true)
	check(_draws(eye,fish.quay) and _draws(eye,fish.apron) and _draws(eye,fish.corner),"Show both halls and their connection")
	_jump(110.)
	app._play()
	check(app.work_playing and absf(board.year-1949.)<.001 and not fish.apron.visible,"Replay starts at Oosthavenkade")
	await work_book(app.PLAY_GROEI)
	check(chapter.lesson and not chapter.harbour and app.bult_timing==chapter.TIMES,"Regular growth chapter regains its own clock")
	print("Haven 06W: %d passed, %d failed"%[passed,failed])
	quit(0 if failed==0 else 1)
