extends "res://tests/test_landbouw_06H.gd"
## Use the actual chapter controls, shared terrain, dike fronts and drainage
## calibration. Headless checks scene state, not pixel coverage.
var chapter
var eye:Camera3D

func _shown(parts:Array)->int:
	var count:=0
	for part in parts:
		if part.is_visible_in_tree():count+=1
	return count

# Check the sailing corridors against both the land polygons and
# the full widths of the breakwaters, including the wide footings.
func _clear_water(boats:Array,stage:Dictionary,radius:float)->bool:
	for ship in boats:
		if not ship.is_visible_in_tree():continue
		var p:=Vector2(ship.position.x,ship.position.z)
		# Include the separate regional dikes once work starts. Guard
		# the entire future line, even when only one end is present.
		if stage.year>=1937.:
			for id in ["nop_south","urk_lemmer"]:
				var route:PackedVector3Array=dikes.paths[id].pts
				for i in range(1,route.size()):
					var start:=Vector2(route[i-1].x,route[i-1].z)
					var end:=Vector2(route[i].x,route[i].z)
					if p.distance_to(Geometry2D.get_closest_point_to_segment(p,start,end))<radius+24.:return false
		for outline in stage.land:
			var ring:=PackedVector2Array()
			for v in outline:ring.append(Vector2(v[0],v[1]))
			if Geometry2D.is_point_in_polygon(p,ring):return false
			for j in ring.size():
				if p.distance_to(Geometry2D.get_closest_point_to_segment(p,ring[j-1],ring[j]))<radius:return false
		for j in stage.walls.size():
			var w:float=stage.widths[j]
			var path:Array=stage.walls[j]
			for k in range(1,path.size()):
				var a:=Vector2(path[k-1][0],path[k-1][1])
				var b:=Vector2(path[k][0],path[k][1])
				if p.distance_to(Geometry2D.get_closest_point_to_segment(p,a,b))<radius+w*(.63 if w>=7. else .46):return false
	return true

func _sample()->Array:
	var result:=[board.current,eye.transform,eye.size,board.water,board.breach_open,
		board.surface.get_shader_parameter("dry_progress"),board.surface.get_shader_parameter("fishing_wake"),
		chapter.station_on,board.precinct.phase_pair if board.precinct.active else null]
	for part in dikes.fronts:
		result.append(part.span)
	for n in chapter.get_children():
		if n is MeshInstance3D:result.append(n.transform if n.is_visible_in_tree() else null)
	return result

func _jump(s:float)->void:
	app._seek_works(s*app.seek.max_value/app.DURATION_V)

func _growth()->int:
	var count:=0
	for date in board.precinct.dates:
		if date<=board.year:count+=1
	return count

# Exercise the real scene nodes between movie frames, even outside the
# camera crop. Test the full breakwater before it is finished too.
func _shipping()->void:
	_jump(0.)
	var waters:Array=board.precinct.stages
	var clear:=[true,true,true,true,true,true]
	var seen:=[0,0,0,0,0]
	var spacing:=true
	for tick in range(0,10*24+1):
		var t:float=app._between(chapter.TIMES,tick/24.)
		board.fish._harbour(board.amstel,t,1.)
		seen[0]=maxi(seen[0],_shown(board.fish.underway))
		clear[0]=clear[0] and _clear_water(board.fish.underway,waters[6],14.)
	for interval in [[13,27],[50,60],[86,93]]:
		for tick in range(interval[0]*24,interval[1]*24+1):
			var s:=tick/24.
			chapter._port(board,app._between(chapter.TIMES,s),1.,s)
			if chapter.tug.is_visible_in_tree():
				var p:Vector3=chapter.tug.position
				var q:Vector3=chapter.lighter.position
				seen[1]+=1
				spacing=spacing and chapter.lighter.is_visible_in_tree() and chapter.towline.is_visible_in_tree() and absf(p.distance_to(q)-29.)<.055
				clear[1]=clear[1] and _clear_water([chapter.tug],waters[8],9.)
				clear[2]=clear[2] and _clear_water([chapter.lighter],waters[8],13.)
				clear[3]=clear[3] and _clear_water([chapter.towline],waters[8],11.)
				seen[2]+=int(chapter.lighter.is_visible_in_tree())
			seen[3]=maxi(seen[3],_shown(chapter.outbound))
			seen[4]=maxi(seen[4],_shown(chapter.sailors))
			clear[4]=clear[4] and _clear_water(chapter.outbound,waters[8],8.)
			clear[5]=clear[5] and _clear_water(chapter.sailors,waters[9],8.)
	print("Visible boats, tow samples, outbound and under sail ",seen)
	check(seen[0]==9 and clear[0],"Early fishing runs clear the old breakwater")
	check(seen[1]>180 and seen[1]==seen[2] and spacing,"Tug keeps the lighter on a short tow throughout the turn")
	check(clear[1] and clear[2] and clear[3],"Tug, lighter and towline clear the extended harbour arms")
	check(seen[3]==7 and clear[4],"All seven departures follow the channel to open water")
	check(seen[4]==4 and clear[5],"All four 1944 sails stay clear")
	_jump(0.)

func _run()->void:
	root.size=Vector2i(1280,720)
	app=load(ProjectSettings.get_setting("application/run/main_scene")).instantiate()
	root.add_child(app)
	app.set_process(false)
	board=app.board
	f=app.field
	await flush()
	chapter=board.polder
	eye=board.camera
	dikes=board.embankments
	measure_beds()
	var original:Mesh=board.region.ground.mesh
	check(not chapter.visible and not chapter.lesson,"No construction chapter on startup")
	await work_book(app.PLAY_POLDER)
	check(chapter.lesson and app.work_playing and app.on_bult and app.presentation.active and app.journey==app.Leg.OFF,"Optional playback from period menu")
	check(absf(board.year-1932.49)<.000001 and board.water==Vector2(1,0) and not chapter.cutter.visible and not chapter.hall.visible,"Start after the Afsluitdijk, before the cutter or pump")
	var initial_view:=eye.transform
	var initial_span:=eye.size
	var houses:Mesh=board.precinct.town.mesh
	var unit:float=board.precinct.town_size
	var start_growth:=_growth()
	var snapshots:={}
	var continuous:=true
	var drains:=true
	var step:=0.
	var shift:=0.
	var school:Transform3D=board.eiland.upper_school.transform
	var tow:Vector3
	var cable:=0.
	var outward_clear:=true
	var sailors_clear:=true
	for i in range(1,441):
		var prev:Vector3=board.current
		var year:float=board.year
		var water:Vector2=board.water
		app._process(.25)
		var now:Vector3=board.current
		continuous=continuous and eye==board.camera and original==board.region.ground.mesh and board.year>year and eye.transform.is_finite()
		drains=drains and board.water.y>=water.y and absf(board.water.y-app._between(app.dry_knots,board.year))<.00001
		shift=maxf(shift,Vector2(now.x-prev.x,now.z-prev.z).length()/prev.y)
		step=maxf(step,absf(log(now.y/prev.y)))
		if i in [24,72,158,164,210,272,284,336,376,424]:snapshots[i]=_sample()
		if i>=200 and i<=238:outward_clear=outward_clear and _clear_water(chapter.outbound,board.precinct.stages[8],8.)
		if i>=348 and i<=372:sailors_clear=sailors_clear and _clear_water(chapter.sailors,board.precinct.stages[9],8.)
		match i:
			24:check(chapter.cutter.is_visible_in_tree() and chapter.quay.visible and not chapter.dredger.visible,"Cutter and quay before work fleet")
			32,36:check(board.precinct.phase_pair.x==6. and board.precinct.phase_pair.z==0. and not board.precinct.new_quays.visible,"No Werkhaven before the spring 1936 contract")
			46:check(board.precinct.phase_pair.x==6. and board.precinct.phase_pair.z>0. and board.precinct.phase_pair.z<1.,"Werkhaven in progress during 1936")
			54:check(board.precinct.phase_pair.x==7. and board.precinct.phase_pair.z==0.,"New basin before the dredger arrives")
			72:
				tow=chapter.tug.position
				check(app.bagger.is_visible_in_tree() and app.bagger.tekst==app.intro.text,"Polder chapter includes the cutaway")
				check(chapter.pit.visible and chapter.dredger.visible and chapter.hopper.visible and chapter.tug.visible and not chapter.hall.visible,"Work harbour, dredger and excavation")
			84:check(chapter.tug.position.z>tow.z and chapter.tug.position.z>chapter.lighter.position.z and board.surface.get_shader_parameter("fishing_wake").w>0.,"Moving tug leads the barge")
			116:check(not chapter.visible and partial("urk_lemmer") and partial("nop_south") and board.water.y==0.,"Regional overview with open dikes")
			148:
				cable=chapter.cable.scale.y
				check(chapter.crane.is_visible_in_tree() and chapter.shut.visible and not chapter.scoop.visible,"Grab arrives closed")
			158:
				check(dikes.fraction("urk_lemmer")<1. and chapter.cable.scale.y>cable and chapter.shut.visible and not chapter.scoop.visible,"39.5 seconds, lowering before closure")
				var faces:=0
				for section in dikes.fronts:
					if section.id=="urk_lemmer" and section.mat.get_shader_parameter("face")!=Vector4.ZERO:faces+=1
				check(faces==2,"Both exposed dike faces follow the open gap")
				var point:Vector3=dikes.point_at("urk_lemmer",.387)
				check(Vector2(chapter.shut.position.x,chapter.shut.position.z).distance_to(Vector2(point.x,point.z))<.05,"Bucket over the two fronts' meeting point")
			164:check(complete("urk_lemmer") and partial("nop_south") and chapter.scoop.visible and not chapter.shut.visible and board.water.y==0.,"41 seconds, bucket opens with southern dike still incomplete")
			200:check(_shown(chapter.outbound)==0,"No fleet departure before the May crossing")
			210:check(_shown(chapter.outbound)>1 and board.surface.get_shader_parameter("fishing_wake").w>0.,"Boats leave the harbour in May 1940")
			240:check(not complete("nop_south") and board.water.y==0.,"Last opening before 13 December")
			246:check(complete("nop_south") and complete("urk_lemmer") and board.water.y==0.,"Ring closes but water remains")
			256:check(board.water.y==0. and absf(board.year-board.dates[7])<.00001,"January pumping starts at zero exposure")
			272,278,284:
				var index:=[272,278,284].find(i)
				var target:float=[10.,31.,70.][index]
				check(absf(board.year-app.SURVEYS[index])<.000001 and absf(displayed_percent()-target)<.05,"Calibrated survey "+str(index+1))
			304:check(board.water.y==1. and absf(board.year-board.dates[8])<.00001 and not chapter.station_on,"9 September 1942, polder dry before the Urk pumps")
			324:check(chapter.floor_slab.is_visible_in_tree() and chapter.hall.visible and not chapter.pit.visible and not chapter.station_on and _shown(chapter.vapour)==0,"Building complete with still outlets before November")
			336:check(chapter.station_on and _shown(chapter.vapour)>0 and chapter.hall.visible and board.water.y==1.,"Water control after the first steam pump starts")
			356:check(_shown(chapter.sailors)>0 and not chapter.cutter.visible,"Wartime fishing under sail")
			376:check(_shown(chapter.men)>0 and board.eiland.upper_school.is_visible_in_tree() and board.eiland.upper_school.transform==school and _shown(chapter.flags)==0,"Men at the existing school in November 1944")
			400:check(_shown(chapter.men+chapter.flags)==0,"Assembly dispersed, no flags yet")
			424:check(_shown(chapter.flags)>0 and board.water.y==1.,"April 1945, harbour flags and NOP still dry")
	check(outward_clear,"1940 departures clear both harbour arms")
	check(sailors_clear,"1944 sails clear the seaward tip")
	print("Maximum shift per 0.25 s ",shift," log zoom ",step)
	check(continuous and step<.32 and shift<.29,"One camera and terrain through 440 quarter seconds")
	check(drains,"Shared drainage curve throughout playback")
	check(absf(board.year-1945.34)<.000001 and not app.work_playing,"Stop at the 1945 overview")
	check(eye.transform.is_equal_approx(initial_view) and is_equal_approx(eye.size,initial_span),"Same angle, centre and scale at both endpoints")
	print("Growth layer at matching scale ",start_growth," -> ",_growth()," strength ",unit," -> ",board.precinct.town_size)
	check(unit>.99 and is_equal_approx(unit,board.precinct.town_size) and houses==board.precinct.town.mesh and board.precinct.town.is_visible_in_tree() and _growth()>start_growth,"Same village mesh and scale, with later additions")
	check(board.dorp.fog_horn.is_visible_in_tree() and not board.dorp.fog_bell.visible,"In 1945 the horn has replaced the fog bell")
	var level:Vector2=board.surface.get_shader_parameter("keeper_site")
	check(level.x>.99 and absf(level.y+.1-board.dorp.tower[3].position.y)<.01 and level==board.precinct.town.material_override.get_shader_parameter("keeper_site"),"Keeper, tower and ground share one footing")
	_shipping()
	for tick in [424,376,336,284,272,210,164,158,72,24]:
		_jump(.25*tick)
		check(_sample()==snapshots[tick],"Rewind restores geometry, growth, camera and water at "+str(tick*.25))
	_jump(39.5)
	var position:Transform3D=chapter.crane.transform
	app._orient(.83)
	check(eye.transform!=snapshots[158][1] and chapter.crane.transform==position,"Player orbit preserves crane position")
	app._orient(0.)
	board.set_camera("urk",true,0.)
	check(eye.basis.z.y>.999 and chapter.crane.transform==position,"Overhead view above the same gap")
	board.set_camera("urk",false,0.)
	for id in app.POLDER_DATES:
		if id==app.PLAY_POLDER:continue
		await work_book(id)
		if id==app.U_MOLEN:
			check(app.work_playing and chapter.lesson and app._deel_id==id and absf(board.year-1937.04)<.00001,"The dredger opens its own animated visit")
		else:
			check(not app.work_playing and chapter.lesson and absf(board.year-app.POLDER_DATES[id])<.00001,"Menu date "+str(id))
		check(app.topic.text==chapter.story(board.year)[1] and app.intro.text==chapter.story(board.year)[2],"Side text "+str(id))
	await work_book(app.U_BEGIN)
	app._orient(.62)
	board.set_camera("urk",true,0.)
	var high_view:=eye.transform
	var high_span:=eye.size
	await work_book(app.U_EIND)
	check(eye.basis.z.y>.999 and eye.transform.is_equal_approx(high_view) and is_equal_approx(eye.size,high_span),"Menu comparison also matches overhead with a rotated bearing")
	board.set_camera("urk",false,0.)
	await work_book(app.U_ROOS)
	check(board.eiland.roos.is_visible_in_tree(),"Roos yard on the harbour edge")
	app.layers.set_layer("habitation",false)
	check(not _draws(eye,board.eiland.roos) and not _draws(eye,board.dorp.fog_horn),"Habitation also hides the new landmarks")
	app.layers.set_layer("habitation",true)
	check(_draws(eye,board.eiland.roos) and _draws(eye,board.dorp.fog_horn),"Roos and horn restored together")
	for i in app.POLDER_STOPS.size():
		app.bult_buttons[app.bult_buttons.keys()[i]].pressed.emit()
		check(absf(board.year-app.POLDER_DATES[app.POLDER_STOPS[i]])<.00001,"Shortcut "+str(i))
	await work_book(app.U_MOLEN)
	app.layers.set_layer("habitation",false)
	check(not _draws(eye,chapter.dredger) and not _draws(eye,chapter.pit) and _draws(eye,board.precinct.old_quays),"Hide the works and retain the quays")
	await work_book(app.U_STOOM)
	check(not _draws(eye,chapter.hall) and not _draws(eye,chapter.vapour[0]) and board.water.y==1.,"Hidden pump leaves polder dry")
	await work_book(app.U_RAZZIA)
	check(not _draws(eye,chapter.men[0]) and not _draws(eye,board.eiland.upper_school),"Assembly and school share the switch")
	app.layers.set_layer("habitation",true)
	check(_draws(eye,chapter.men[0]) and _draws(eye,board.eiland.upper_school),"Restore habitation")
	_jump(110.)
	app._play()
	check(app.work_playing and chapter.lesson and absf(board.year-1932.49)<.000001 and board.water==Vector2(1,0),"Replay resets the two polders")
	await work_book(app.E_BARAK)
	check(not chapter.lesson and not chapter.visible and board.eiland.lesson and board.eiland.hut.is_visible_in_tree(),"Switch back to the camp chapter")
	check(board.dorp.fog_bell.is_visible_in_tree() and not board.dorp.fog_horn.visible,"Fog bell beside the high light in 1915")
	await work_book(app.E_SCHOOL)
	check(not board.dorp.fog_bell.visible and not board.dorp.fog_horn.visible,"No twentieth-century fog signals at the old school date")
	app._open_urk(1942.93,false)
	check(not chapter.lesson and chapter.hall.is_visible_in_tree() and chapter.station_on,"Station on ordinary timeline")
	await work_book(app.ROWING)
	check(not chapter.visible and not chapter.lesson and not chapter.station_on,"Chapter reset on prehistory")
	print("Polder 06U: %d passed, %d failed"%[passed,failed])
	quit(0 if failed==0 else 1)
