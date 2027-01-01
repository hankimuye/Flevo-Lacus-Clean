extends "res://tests/test_works_04Y.gd"
## Real period menu, map layer, active camera and text layout at 1280 x 720.
var pages:Dictionary={}

func _fits(key:String)->bool:
	var chart=app.gewesten
	var ok:bool=chart.is_visible_in_tree() and chart.page==key and not chart.labels.is_empty()
	var big:bool=app.presentation.active
	var area:Rect2=chart.get_global_transform()*chart.bounds
	ok=ok and chart.get_global_rect().encloses(area)
	if big:
		ok=ok and not area.intersects(app.presentation.tools.get_global_rect()) and not area.intersects(app.presentation.card.get_global_rect())
	else:
		ok=ok and chart.bounds.position.y>=58. and chart.bounds.end.y<=chart.size.y-62.
	var previous:Array[Rect2]=[]
	for name in chart.labels:
		var rect:Rect2=chart.labels[name]
		for box in previous:
			if rect.intersects(box):
				print("Overlap ",key," ",name," ",rect," and ",box)
				ok=false
		previous.append(rect)
		ok=ok and Rect2(0,0,486,412).encloses(rect)
	for name in ["Urk","Westergo","Oostergo","Stavoren","Utrecht","Salland","Drenthe","Veluwe"]:
		ok=ok and chart.labels.has(name)
	var early:=key in ["gouwen","gooi"]
	ok=ok and chart.labels.has("Sudergo")==early and chart.labels.has("Middelzee")==early
	if early:ok=ok and chart.labels.has("Naerdinkland") and chart.labels.has("Almere")
	else:
		for name in ["Holland","West-Friesland","Friesland","Oversticht","Nedersticht","Gelre","Zuiderzee"]:
			ok=ok and chart.labels.has(name)
	var legend:Array=chart.PAGES[key]
	for i in 3:
		ok=ok and chart.labels.has(legend[1+2*i])
		var w:float=ThemeDB.fallback_font.get_string_size(legend[2+2*i],HORIZONTAL_ALIGNMENT_LEFT,-1,14).x
		if w>248.:print("Key too wide ",legend[2+2*i]," ",w)
		ok=ok and w<=248.
	return ok

func _menu()->void:
	for id in app.HEREN:
		var date:int=app.HEREN[id]
		var shot
		for candidate in app.reis.shots:
			if candidate.start==date:shot=candidate
		await work_book(id)
		await flush()
		var matches:bool=is_equal_approx(app.selected_date,date) and not (app.work_playing or app.moving_time)
		matches=matches and app.topic.text==shot.copy[1] and app.intro.text==shot.copy[2] and app.intro.is_visible_in_tree() and text_fits()
		if shot.lens=="west":matches=matches and f.local_part==1. and f.islet.active
		if shot.lens=="kust":matches=matches and f.regional.coast.inspect
		if shot.lens=="pilot":matches=matches and board.visible and board.pilot.lesson
		if not matches:print("State ",[app.selected_date,app.topic.text,app.moving_time,app.work_playing,f.local_part,f.islet.active,board.visible,text_fits()])
		check(matches,str(date)+" opens "+shot.copy[1]+" in the correct view")
		if app.Gewesten.PAGES.has(shot.lens):
			pages[shot.lens]=shot
			check(_fits(shot.lens),shot.lens+" has distinct readable labels on the map")
			app.presentation.toggle()
			await flush()
			check(_fits(shot.lens),shot.lens+" clears the enlarged view controls")
			app.presentation.toggle()
			await flush()
		else:check(not app.gewesten.visible,"No chart over "+app.topic.text)
	check(pages.size()==5,"All five regional views have their own date")

func _free_map()->void:
	app._atlas_home()
	app.pick_year(1100.)
	await flush()
	click(app.layers.normal)
	await flush()
	check(app.layers.areas.is_visible_in_tree(),"Medieval atlas offers Gewesten")
	click(app.layers.areas)
	await flush()
	check(_fits("gouwen") and not app.layers.panel.visible,"The optional map opens without hiding the date or controls")
	app.pick_year(1310.)
	await flush()
	check(_fits("westergo"),"Moving to 1310 replaces Sudergo with the later view")
	app.pick_year(980.)
	await flush()
	check(_fits("gooi"),"Rewinding returns to the earlier shore and Gooi")
	app.pick_year(966.)
	await flush()
	check(not app.gewesten.visible and not app.layers.areas.visible and app._kaartje=="otto","The chart gives way to Otto")

func _travel()->void:
	var groups:Array[String]=[]
	for shot in app.reis.shots:
		if shot.start<1000. or shot.start>=1380.:continue
		var view:String="kaart" if app.Gewesten.PAGES.has(shot.lens) else shot.lens
		if groups.is_empty() or groups[-1]!=view:groups.append(view)
	check(groups==["kaart","vaart","erven","keulen_heen","vaart","keulen_terug","kust","kaart","kust","vaart","kust"],
		"One continuous farm visit, maps grouped on either side of the Cologne visit")
	click(app.journey_button)
	for key in ["westergo","sticht","gouwen","holland","gooi"]:
		var shot=pages[key]
		app._render_tour(shot.at+.5)
		await flush()
		check(_fits(key) and shot.seconds>=24. and app.topic.text==shot.copy[1],"Tour, map and reading time agree for "+key)
	app._render_tour(pages.gouwen.at+pages.gouwen.seconds+.1)
	await flush()
	check(not app.gewesten.visible and app.topic.text=="Zilver in Stavoren","Stavoren boat is unobstructed after the map")
	click(app.journey_button)

func _run()->void:
	root.size=Vector2i(1280,720)
	app=load(ProjectSettings.get_setting("application/run/main_scene")).instantiate()
	root.add_child(app)
	app.set_process(false)
	board=app.board
	f=app.field
	await flush()
	app.pick_year(900.)
	f.move_to("region","tilt",0.)
	await _menu()
	await _free_map()
	await _travel()
	print("Gewesten 07C: %d passed, %d failed"%[passed,failed])
	quit(1 if failed else 0)
