extends "res://tests/test_tijdschuif_07C.gd"
## Play order is independent of the year shown in the atlas. A sequence
## of dates alone would miss the automatic bridge camera in follow mode.
const KETEL:=["Zand voor de opritten","Pijlers in het Ketelmeer","Een brug vanaf beide oevers","In evenwicht","IJs op het meer","Ruimte voor schepen","De Ketelbrug gaat open"]
const RAM:=["Pijlers in het water","Twee bruggen","Een brug met een klep","De weg naar Kampen"]

func _blocks()->void:
	var names:Array=[]
	var last:=-INF
	var visits:={"ketel":[],"ram":[]}
	var clear:=true
	var continuous:=true
	var cues:=0
	var framed:=true
	for shot in app.reis.shots:
		names.append(shot.copy[1])
		continuous=continuous and shot.start<=shot.finish and shot.terugblik==(shot.start<last) and last-shot.start<=6.
		last=shot.finish
		if shot.start<1900.:continue
		if shot.terugblik:cues+=1
		for fraction in [.05,.55,.95]:
			app._render_tour(shot.at+fraction*shot.seconds)
			clear=clear and app.evidence.text.begins_with("INTUSSEN · ")==shot.terugblik
			var bridge:="ketel" if board.current==board.KETEL else ("ram" if board.current==board.RAM else "")
			if not bridge.is_empty():
				if fraction==.55:visits[bridge].append(app.topic.text)
				framed=framed and board.bridges.get(bridge).is_visible_in_tree()
			framed=framed and (bridge==shot.lens if shot.lens in ["ketel","ram"] else bridge.is_empty())
	check(clear and cues>0 and continuous,"Only dated cuts between stories can move the calendar back, at most six years")
	check(framed and visits.ketel==KETEL and visits.ram==RAM,"The real camera visits each bridge only for its own construction sequence")
	for block in [
		KETEL,RAM,
		["Van twee kanten","De laatste meters","3 oktober 1939","Een schiereiland","De laatste openingen","Het tweede gat","De ring is dicht","Het peil zakt","Het laatste water","De Noordoostpolder valt droog","Gemaal Vissering"],
		["De putten vallen droog","De vloot moet weg","Over de nieuwe dijk","Het gezin Kropveld","Boven het verduisterde Urk"],
		["De Wieringermeer loopt vol","Opnieuw droog"],
		["Meer land in de haven","Twee lange daken","Een nieuwe hal"],
		["De eerste stroken land","De laatste grote polder","De namen op de muur","Het Vissersmonument"],
		["Kotters in de haven","Naar de visgronden","De boomkorkotter","Twee netten over de bodem","Terug naar de haven"],
		["Meer ruimte voor de veiling","Een bredere kade","Aan beide kanten nieuw land","De vangst komt over de weg","De kotter blijft aan zee"],
		["Van de haven naar de polder","De zeevis verhuist","Twee afslagen","De zoetwatervis blijft","De IJsselmeerafslag","De hal verdwijnt, de kade blijft"]
	]:
		var begin:=names.find(block[0])
		check(begin>=0 and names.slice(begin,begin+block.size())==block,"Uninterrupted from "+block[0]+" to "+block[-1])

func _play_bridge()->void:
	var start:float=app._ijsduur+_shot(KETEL[0])
	var cut:float=app._ijsduur+_shot("De eerste stroken land")
	app._seek_trip(start+.1)
	click(app.speed_buttons[4.])
	click(app.play)
	var seen:Array=[]
	var view:=true
	var time_ok:=true
	var movement:=false
	var date:=0.
	var primary:=0.
	var local_pos:=0.
	for i in 160:
		if app.travel_seconds>=cut:break
		if seen.is_empty() or app.topic.text!=seen[-1]:seen.append(app.topic.text)
		view=view and board.current==board.KETEL and app.selected_date>=date
		if board.bridges.open_for_traffic and board.bridges.traffic[0].is_visible_in_tree():movement=true
		date=app.selected_date
		primary=app.interface.slider.value
		local_pos=app.seek.value
		var clock:float=app.travel_seconds
		app._process(.25)
		time_ok=time_ok and absf(app.travel_seconds-clock-1.)<.001 and app.interface.slider.value>primary and app.seek.value>local_pos
	check(view and movement and seen==KETEL,"Approaches, piers, winter pause and moving traffic in one shot at 4×")
	check(time_ok and date==board.bridges.K_OPEN and floori(app.selected_date)==1967 and app.evidence.text=="INTUSSEN · 1967","After the 1970 opening both sliders advance to the 1967 polder scene")
	click(app.play)
	click(app.presentation.expand)
	await flush()
	check(app.presentation.active and app.presentation.elapsed.text=="Intussen","The date cue is visible in the expanded view")
	app.presentation.toggle()
	await flush()
	click(app.rewind_button)
	check(not app.work_playing and board.current==board.KETEL and app.topic.text==KETEL[-1] and app.selected_date==board.bridges.K_OPEN,"Rewind across the cut restores the paused opening")
	click(app.play)
	for i in 11:app._process(.25)
	check(app.work_playing and app.topic.text=="De eerste stroken land" and floori(board.year)==1967,"Resume repeats the transition once")
	await work_book(app.MONUMENT)
	check(app.topic.text=="De namen op de muur" and app.evidence.text=="URK","A standalone visit does not announce a return in time")

func _run()->void:
	root.size=Vector2i(1280,720)
	app=load(ProjectSettings.get_setting("application/run/main_scene")).instantiate()
	root.add_child(app)
	app.set_process(false)
	board=app.board
	f=app.field
	dikes=board.embankments
	await flush()
	click(app.play)
	_blocks()
	await _play_bridge()
	print("Montage 07C: %d passed, %d failed"%[passed,failed])
	quit(1 if failed else 0)
