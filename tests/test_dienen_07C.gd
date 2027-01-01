extends "res://tests/test_tijdschuif_07C.gd"
## Follow the same two shots both from the period menu and in Hele reis.
var route

func _clip()->void:
	await work_book(app.DIENEN)
	check(route.is_visible_in_tree() and app.work_playing and app.travel_seconds==0. and app.selected_date==1920.,"The short journey starts in the harbour")
	check(app._reisduur()==32. and "RECONSTRUCTIE" in route.kop,"One short, explicitly reconstructed journey")
	var departure:String=route.tekst
	check("vissers" in departure and "weinig betaald werk" in departure and "dertienjarige" in departure and "Joods gezin" in departure,
		"The anonymous departure explains why the girl goes to work in Amsterdam")
	var scenes:=[]
	var captions:=[]
	var fits:=true
	var clocks:=true
	for i in 129:
		if i>0:app._process(.25)
		var u:=float(i)/128.
		clocks=clocks and app.selected_date==1920. and absf(app.interface.slider.ratio-u)<.001 and absf(app.seek.ratio-u)<.001
		if scenes.has(route.fase):continue
		await flush(1)
		scenes.append(route.fase)
		if not captions.has(app.topic.text):captions.append(app.topic.text)
		fits=fits and route._lines.size()<=5 and text_fits() and route.tekst==app.intro.text and route.labels.size()==3 and route.prent.is_visible_in_tree()
		if i==0:fits=fits and route.stip.is_equal_approx(route.URK)
		if i==48:fits=fits and route.stip.is_equal_approx(route.ENK)
	check(scenes==[0,1,2,3] and fits,"Quay, ferry, train and doorstep appear in order and fit")
	check(captions==["Een dienstmeisje naar Amsterdam","In dienst bij een gezin"],"Two captions for four illustrations")
	check("loon naar huis" in route.tekst and "Urker dienstmeisjes" in route.tekst and "tot ze trouwen" in route.tekst
		and "Ongeveer één op de drie" in route.tekst and "buiten Urk wonen" in route.tekst,
		"The arrival explains support for the family and identifies the group behind the estimate")
	check(clocks,"Both sliders follow elapsed time while the year stands still")
	check(not app.work_playing and route.visible and route.stip.is_equal_approx(route.AMS),"Hold the last scene at Amsterdam")
	click(app.play)
	check(app.work_playing and app.travel_seconds==0. and route.fase==0,"Replay starts at Urk")
	app._choose_speed(4.)
	await _drag_to(app.interface.slider,.765625)
	check(app.work_playing and absf(app.travel_seconds-25.5)<.1 and route.fase==3,"The main slider resumes in Amsterdam at 4×")
	click(app.play)
	click(app.rewind_button)
	check(not app.work_playing and absf(app.travel_seconds-15.5)<.1 and route.fase==2,"Rewind while paused returns to the train")
	await _drag_to(app.seek,.25)
	check(not app.work_playing and absf(app.travel_seconds-8.)<.1 and route.fase==1,"Local slider seeks back to the crossing")
	click(app.journey_button)
	check(not route.visible and app.journey==app.Leg.OFF and "Amsterdam" not in app.seek.tooltip_text,"Stop releases the map and its local slider")

func _whole()->void:
	app._atlas_home()
	await flush()
	app._choose_speed(1.)
	click(app.journey_button)
	var start:float=app._ijsduur+app.reis.dienen_start
	app._seek_trip(start-1.)
	check(app.topic.text=="Een noodhospitaal" and not route.visible,"The hospital precedes departure")
	click(app.play)
	for i in 8:app._process(.25)
	check(route.is_visible_in_tree() and route.fase==0 and app.work_playing,"Hele reis enters the trip without a menu selection")
	app.presentation.toggle()
	await flush()
	check(route.expanded and route._lines.size()<=5 and route.tekst==app.intro.text and "weinig betaald werk" in route.tekst,
		"The enlarged map shows the departure caption from the short journey in full")
	app._seek_trip(start+19.)
	await flush()
	var box:Rect2=route.get_global_rect()
	check(route.is_visible_in_tree() and route.expanded and route.fase==3 and board.get_global_rect().grow(.1).encloses(box) and not app.presentation.tools.get_global_rect().intersects(box) and not app.presentation.card.get_global_rect().intersects(box) and route._lines.size()<=5,"The large view preserves the arrival and leaves the controls clear")
	app.presentation.toggle()
	await flush()
	app._seek_trip(start+31.)
	click(app.play)
	for i in 8:app._process(.25)
	check(app.work_playing and not route.visible and app.topic.text=="De kaap verdwijnt","The tour returns to Urk and continues")
	click(app.journey_button)

func _run()->void:
	root.size=Vector2i(1280,720)
	app=load(ProjectSettings.get_setting("application/run/main_scene")).instantiate()
	root.add_child(app)
	app.set_process(false)
	board=app.board
	dikes=board.embankments
	f=app.field
	route=app.dienen
	await flush()
	await _clip()
	await _whole()
	print("Dienen 07C: %d passed, %d failed"%[passed,failed])
	quit(1 if failed else 0)
