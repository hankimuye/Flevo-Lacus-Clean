extends "res://tests/test_works_04Y.gd"
## Verify the visible scene at each landmark, including the holds that
## cannot be located by year alone. Timing at every tick is covered by
## test_leestijd_07C. Run from the project directory with Godot 4.8.

func _menu()->void:
	var seen:={}
	var last:=-INF
	var valid:=true
	for i in range(1,app.book.item_count):
		if app.book.is_item_separator(i):continue
		var id:int=app.book.get_item_id(i)
		var t:float=app._period_key(id)
		valid=valid and t>=last and not seen.has(id) and "?" not in app.book.get_item_text(i)
		seen[id]=i
		last=t
	check(valid and seen.size()>=310 and seen[16]<seen[1400] and seen[16]>seen[1350] and seen[15]<seen[app.PLAY_TOEKOMST],"Every period command is unique and chronological, including 1385 and future scenarios")
	for id in [app.JAGERS,app.BEKER,app.MELA,app.CHARTER,app.ELTEN,app.LOTERIJ]:
		await work_book(id)
		var date:float=app._period_key(id)
		check(app.selected_date==(date+1. if date<0. else date) and app.intro.is_visible_in_tree() and app.intro.text==app._detail_copy[2],"New bookmark has a stationary date and visible text: "+str(id))
		if id==app.CHARTER:check(app._kaartje=="otto" and app.OTTO_BEELD.get_width()>=400 and "Keulen" in app.intro.text,"Otto and the Cologne charter have a dedicated illustration")
		if id==app.ELTEN:check(app._kaartje=="" and "Wichman" in app.intro.text and "Elten" in app.intro.text,"The Elten charter is separate")
		if id==app.BEKER:check(app._kaartje=="beker","Beaker illustration")
		if id==app.MELA:check(app._kaartje=="mela" and _framed(f.regional.travel.vessel,f.regional.camera),"Schematic river, lake and sea, with ship in frame")
	app._atlas_home()

func _framed(node:Node3D,cam:Camera3D)->bool:
	return node.is_visible_in_tree() and cam.is_position_in_frustum(node.global_position)

func _landmarks()->void:
	click(app.journey_button)
	var last:=-INF
	var pos:=-INF
	var local_pos:=-INF
	var order_ok:=true
	var fit:=true
	var texts:=true
	var found:={}
	var r=f.regional
	for shot in app.reis.shots:
		var prior:int=app.beeld
		app._render_tour(shot.at+.55*shot.seconds)
		order_ok=order_ok and _story_order(prior,last) and app.interface.slider.value>=pos
		if board.visible:
			order_ok=order_ok and app.seek.value>=local_pos
			local_pos=app.seek.value
		last=app.selected_date
		pos=app.interface.slider.value
		fit=text_fits() and app.intro.is_visible_in_tree() and fit
		texts=texts and "?" not in app.intro.text+app.topic.text and app.topic.text==shot.copy[1] and app.intro.text==shot.copy[2]
		match shot.copy[1]:
			"Jagers en verzamelaars":found.jagers=_framed(r.camps.hunters[0].renderer,r.camera)
			"De verbinding die Mela beschrijft":found.mela=_framed(r.travel.vessel,r.camera) and app._kaartje=="mela"
			"Urch in de oorkonde":found.otto=app._kaartje=="otto" and app._illustratie.is_visible_in_tree() and app.selected_date>=966. and app.selected_date<968.
			"Aan land bij de hof":found.keulen=_framed(r.voyage.visitor.body,r.camera)
			"Een kogge bij Urk":found.kogge=_framed(r.voyage.cog,r.camera)
			"De Sterkte":found.sterkte=f.local_part==1. and _framed(f.village.keep,f.close.camera)
			"Roeien naar de kerk":found.oversteek=_framed(f.village.boat,f.close.camera)
			"Stenen in het water":found.stenen=f.local_part==1. and f.village._sea.get_shader_parameter("stone_time")>.45
			"Bezoek uit Amsterdam":found.amsterdam=_framed(board.amstel.ship,board.camera)
			"Op de rand van de klif":found.gasten=_framed(board.amstel.guests[1],board.camera)
			"Voor anker op de Reede":found.reede=_framed(board.amstel.fleet[1],board.camera)
			"De bouw van het Kerkje aan de Zee":found.bouw=_framed(board.amstel.church,board.camera) and board.amstel._church_step>0
			"Het interneringskamp op Urk":found.kamp=_framed(board.eiland.hut,board.camera) and _framed(board.eiland.guards[0],board.camera)
			"Boven het verduisterde Urk":found.vliegtuig=_framed(board.polder.planes[1],board.camera)
			"De Ketelbrug gaat open":found.verkeer=board.bridges.open_for_traffic and _framed(board.bridges.traffic[0],board.camera)
			"De boomkorkotter":found.kotter=_framed(board.zee.kotter.cutter,board.camera)
			"Twee netten over de bodem":found.netten=_framed(board.zee.kotter.trawls[0],board.camera) and _framed(board.zee.kotter.trawls[1],board.camera)
		if app.beeld%20==0:await flush(1)
	print("Complete journey ",app.reis.shots.size()," shots after the ice age, ",app.reis.duration," s")
	check(order_ok,"Both sliders advance even across dated cuts")
	check(fit and texts,"Captions are visible, fit and contain no quiz prompts")
	check(found.size()==17,"All landmarks were visited")
	for id in found:check(found[id],"Visible through the active camera: "+str(id))
	click(app.journey_button)

func _replay()->void:
	for name in ["Zeven paar schoenen","Een vuur voor de schippers","Stenen in het water","De boomkorkotter","Twee netten over de bodem"]:
		app._atlas_home()
		click(app.journey_button)
		for shot in app.reis.shots:
			if shot.copy[1]!=name:continue
			app._render_tour(shot.at-3.)
			app.travel_seconds=shot.at-3.
			app._record_moment()
			for i in 16:app._process(.25)
			var date:float=app.selected_date
			var state:float=app.reis_tijd
			var phase:float=board.zee.seconds if board.visible else f.regional.voyage.seconds
			for i in 40:app._process(.25)
			click(app.play)
			click(app.rewind_button)
			app._process(.2)
			var restored:float=board.zee.seconds if board.visible else f.regional.voyage.seconds
			check(not app.moving_time and not app.work_playing and is_equal_approx(app.reis_tijd,state) and app.selected_date==date and app.topic.text==name and absf(phase-restored)<.001,"Replay restores time, phase and caption: "+name)
			click(app.play)
			app._process(.25)
			check(app.reis_tijd>state and app.journey!=app.Leg.OFF,"Resume moves the same scene")
			break

func _run()->void:
	root.size=Vector2i(1280,720)
	app=load(ProjectSettings.get_setting("application/run/main_scene")).instantiate()
	root.add_child(app)
	app.set_process(false)
	board=app.board
	f=app.field
	await flush()
	await _menu()
	await _landmarks()
	_replay()
	print("Reis 07C: %d passed, %d failed"%[passed,failed])
	quit(1 if failed else 0)
