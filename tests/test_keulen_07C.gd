extends "res://tests/test_tijdschuif_07C.gd"
## Play the real production itinerary, including the stationary year,
## the independent clips and the transition to the original 3D scene.
var kaart
const OUT:=["Keulen","Neuss","Binsheim","Lüttingen","Warbeyen","Hengelo (Gld.)","Deventer","Urk"]

func _fits()->bool:
	var rect:Rect2=kaart.get_global_rect()
	if not f.get_global_rect().grow(.1).encloses(rect):return false
	if app.presentation.active and (rect.intersects(app.presentation.tools.get_global_rect()) or rect.intersects(app.presentation.card.get_global_rect())):return false
	if not app.presentation.active and (kaart.position.y<58. or kaart.position.y+kaart.size.y*kaart.scale.y>f.size.y-62.):return false
	if kaart._lines.size()>5 or not kaart.labels.has(kaart.plek):return false
	var seen:Array[Rect2]=[]
	for box in kaart.labels.values():
		for prev in seen:
			if box.intersects(prev):return false
		seen.append(box)
	return true

func _standalone(zutphen:bool)->void:
	await work_book(app.KEULEN_ZUTPHEN if zutphen else app.KEULEN_REIS)
	check(is_equal_approx(app._reisduur(),305.4) and not kaart.overzicht,"Full separate route retains its original running time")
	check(app.moving_time and app.travel_seconds==0. and app.selected_date==1225. and kaart.is_visible_in_tree() and kaart.plaats=="Keulen","Trip starts at the abbey with a local clock")
	var outbound:=[]
	var home:=[]
	var visit:=[]
	var visible:=true
	var evidence:=true
	var timeline:=true
	var before:=0.
	var step:=-1
	app._choose_speed(4.)
	for i in 400:
		if not app.moving_time:break
		app._process(.25)
		timeline=timeline and app.selected_date==1225. and app.interface.slider.ratio>=before
		before=app.interface.slider.ratio
		if app.beeld==step:continue
		step=app.beeld
		visible=visible and text_fits() and app.intro.is_visible_in_tree()
		if kaart.visible:
			var names:Array=home if kaart.terug else outbound
			names.append(kaart.plaats)
			evidence=evidence and kaart.tekst==app.intro.text and (kaart.terug or ("RECONSTRUCTIE" in kaart.kop and app.evidence.text=="RECONSTRUCTIE"))
			if kaart.terug and kaart.halte==7:evidence=evidence and "RECONSTRUCTIE" in kaart.kop
			visible=visible and not app.gewesten.visible and not f.regional.voyage.inspect
		else:
			visit.append(app.topic.text)
			visible=visible and f.regional.voyage.inspect
	var order:=OUT.duplicate()
	if zutphen:order[6]="Zutphen"
	check(outbound==order,"Outbound order "+str(outbound))
	order.reverse()
	check(home==order,"Return order "+str(home))
	check(visit==["Bezoek uit Keulen","Aan land bij de hof","Zeven paar schoenen"],"3D visit plays once between the two map legs")
	check(visible and evidence and timeline,"No skips, misleading labels or colliding captions")
	check(not app.moving_time and kaart.terug and kaart.plaats=="Keulen" and app.interface.slider.ratio>.9999,"Clip ends at the abbey")
	click(app.play)
	check(app.moving_time and app.travel_seconds==0. and not kaart.terug,"Replay starts in Cologne")
	if not zutphen:
		for big in [false,true]:
			if app.presentation.active!=big:app.presentation.toggle()
			await flush()
			var fits:=true
			var found:=0
			for shot in app.reis.shots:
				if shot.lens not in ["keulen_heen","keulen_terug"]:continue
				for time in [8.,15.]:
					app._seek_trip(shot.at+time)
					await flush(2)
					fits=fits and _fits()
				found+=1
			check(fits and found==16,"Every detailed stop, caption and label fits, presentation "+str(big))
		if app.presentation.active:app.presentation.toggle()
	click(app.journey_button)
	check(app.journey==app.Leg.OFF and not kaart.visible,"Stop releases the map")

func _controls()->void:
	await work_book(app.KEULEN_TERUG)
	check(kaart.terug and kaart.plaats=="Urk" and app.travel_seconds==0. and is_equal_approx(app._reisduur(),128.),"Direct journey home starts on Urk and keeps the detailed route")
	await _drag_to(app.interface.slider,.35)
	var t:float=app.travel_seconds
	check(app.moving_time and absf(t-.35*app._reisduur()-1.)<.1,"Scrubbing uses the short journey, then resumes at 4×")
	click(app.play)
	var p:Vector2=kaart.stip
	app._process(.25)
	check(not app.moving_time and kaart.stip==p and t==app.travel_seconds,"Pause freezes map and clock")
	click(app.rewind_button)
	check(absf(app.travel_seconds-t+10.)<.01 and kaart.terug and not app.moving_time,"Rewind stays on the return journey")
	click(app.play)
	app._keyboard_date(KEY_END,false)
	app._process(.25)
	check(not app.moving_time and kaart.terug and kaart.plaats=="Keulen","Seeking the end leaves the last stop visible")
	await work_book(app.AT_PIER)
	check(not kaart.visible and f.regional.voyage.inspect and app._kort_begin<0.,"Older arrival bookmark stays independent")
	if app.presentation.active:app.presentation.toggle()
	app._atlas_home()
	await flush()
	app._choose_speed(1.)
	click(app.journey_button)
	var start:float=app._ijsduur+app.reis.keulen_start
	check(is_equal_approx(app.reis.keulen_eind-app.reis.keulen_start,83.2),"The main trip takes 83.2 seconds including the whole visit")
	await _master(start+5.)
	check(kaart.is_visible_in_tree() and kaart.overzicht and not kaart.terug and not kaart.zutphen,"Hele reis defaults to the short route via Deventer")
	click(app.play)
	var t0:float=app.travel_seconds
	var mark:Vector2=kaart.stip
	app._seek_trip(app._ijsduur+app.reis.keulen_terug+1.)
	click(app.rewind_button)
	check(not kaart.visible and f.regional.voyage.inspect and app.topic.text=="Zeven paar schoenen","Backward seek restores the visit and clears the map")
	app.presentation.toggle()
	app.presentation.toggle()
	await flush()
	check(not app.moving_time and f.regional.voyage.landing.is_visible_in_tree(),"Presentation toggle preserves a paused 3D visit")
	app._seek_trip(t0)
	check(kaart.stip.is_equal_approx(mark) and "RECONSTRUCTIE" in kaart.kop,"Seeking the same moment restores marker and evidence")
	for big in [false,true]:
		if app.presentation.active!=big:app.presentation.toggle()
		await flush()
		var fits:=true
		var found:=0
		for shot in app.reis.shots:
			if shot.lens not in ["keulen_heen","keulen_terug"]:continue
			var names:=[]
			for i in 35:
				app._seek_trip(app._ijsduur+shot.at+clampf(i*.5,.01,shot.seconds-.01))
				await flush(2 if i==0 else 1)
				if names.is_empty() or names[-1]!=kaart.plaats:names.append(kaart.plaats)
				fits=fits and _fits() and kaart.overzicht and kaart.tekst==app.intro.text
			var order:=OUT.duplicate()
			if shot.lens=="keulen_terug":
				order.reverse()
				check("register" in kaart.tekst and "Neuss" in kaart.tekst and "reconstructie" in kaart.tekst,"Return distinguishes the arrangements and the final reconstruction")
			else:
				check("reconstructie" in kaart.tekst and "RECONSTRUCTIE" in kaart.kop,"Outbound is explicitly reconstructed")
			check(names==order,"All eight stops remain visible in order "+str(names))
			found+=1
		check(fits and found==2,"One readable caption per leg, presentation "+str(big))
	if app.presentation.active:app.presentation.toggle()
	app._seek_trip(app._ijsduur+app.reis.keulen_eind+1.)
	check(not kaart.visible and not f.regional.voyage.inspect and app.topic.text=="Een dorp dat opschuift","The main journey continues after the return")
	click(app.journey_button)

func _run()->void:
	root.size=Vector2i(1280,720)
	app=load(ProjectSettings.get_setting("application/run/main_scene")).instantiate()
	root.add_child(app)
	app.set_process(false)
	board=app.board
	f=app.field
	dikes=board.embankments
	kaart=app.keulen
	await flush()
	await _standalone(false)
	await _standalone(true)
	await _controls()
	print("Keulen 07C: %d passed, %d failed"%[passed,failed])
	quit(1 if failed else 0)
