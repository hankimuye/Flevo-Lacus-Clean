extends "res://tests/test_tijdschuif_07C.gd"
## Run normally and with -- --ios-preview for portrait and landscape.
const TITEL:="Het boek van Van Diepen"

func _past()->bool:
	var blad=app.trouwboek
	var vak:Rect2=blad.get_global_rect()
	var kaart:Rect2=board.get_global_rect()
	if not blad.is_visible_in_tree() or not kaart.encloses(vak) or app.topic.text!=TITEL:return false
	if blad.mouse_filter!=Control.MOUSE_FILTER_IGNORE or vak.get_area()>kaart.get_area()*.135:return false
	for tag in board.tag_rects:
		if vak.intersects(board.names.get_global_transform()*tag):return false
	var ios=app.ios_viewer
	if is_instance_valid(ios):
		var punten:Vector2=vak.size/ios.content.scale
		if not ios.map_rect.encloses(vak) or absf(punten.aspect()-blad.size.aspect())>.005:return false
		if not ios.content.get_global_rect().grow(.1).encloses(vak):return false
		return punten.x>=90. and not (ios.mini_date.visible and vak.intersects(ios.mini_date.get_global_rect()))
	if vak.size.x<190. or not vak.size.is_equal_approx(blad.size*vak.size.x/blad.size.x):return false
	if app.presentation.active:return not (vak.intersects(app.presentation.tools.get_global_rect()) or vak.intersects(app.presentation.card.get_global_rect()))
	return text_fits() and not vak.intersects(app.seek.get_global_rect()) and not vak.intersects(app.intro.get_global_rect())

func _run()->void:
	root.size=Vector2i(1280,720)
	if "--ios-preview" in OS.get_cmdline_user_args():root.content_scale_mode=Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	app=load(ProjectSettings.get_setting("application/run/main_scene")).instantiate()
	root.add_child(app)
	app.set_process(false)
	board=app.board
	f=app.field
	dikes=board.embankments
	await flush()
	check(app.book.get_item_index(app.BOEK)==app.book.get_item_index(app.LOTERIJ)+1,"Twee opeenvolgende ingangen in 1711")
	await work_book(app.BOEK)
	if is_instance_valid(app.ios_viewer):
		var ios=app.ios_viewer
		for maat in [Vector2i(320,568),Vector2i(568,320),Vector2i(390,844),Vector2i(844,390),Vector2i(768,1024),Vector2i(1024,768)]:
			if maat==Vector2i(390,844):
				ios._home()
				app._toggle_journey()
				app._seek_trip(app._ijsduur+_shot(TITEL)+2.)
				app._play()
			var tijd:float=app.travel_seconds
			root.size=maat*2
			await flush()
			var veilig:=Rect2(Vector2.ZERO,Vector2(maat))
			if maat.x==390:veilig=Rect2(0,47,390,763)
			if maat.x==844:veilig=Rect2(47,0,750,369)
			ios.layout(Vector2(root.size),Rect2(veilig.position*2.,veilig.size*2.),2.)
			await flush()
			check(_past(),"Inzet op het mobiele kaartvlak "+str(maat))
			if maat.x>=390 and maat.y>=390:
				check(app.work_playing and app.travel_seconds==tijd,"Draaien bewaart de lopende reis "+str(maat))
			if maat.x>maat.y:
				ios._toggle_wide()
				await flush()
				check(_past(),"Datum vrij bij brede kaart "+str(maat))
				if maat.x==844:
					var rechts:float=app.trouwboek.get_global_rect().end.x
					ios.layout(Vector2(root.size),Rect2(94,0,1594,738),2.)
					await flush()
					check(_past() and app.trouwboek.get_global_rect().end.x>rechts,"Titelblad volgt gewijzigde schermrand")
				ios._toggle_wide()
		print("Trouwboek mobiel 07C: %d passed, %d failed"%[passed,failed])
		quit(1 if failed else 0)
		return
	check(_past() and floori(app.selected_date)==1711,"Losse scène met titelblad en leesbaar bijschrift")
	await work_book(app.LOTERIJ)
	check(not app.trouwboek.visible and app.topic.text=="Een loterij voor de zeewering","De loterij heeft een eigen beeld")
	await work_book(app.BOEK)
	app._atlas_home()
	await flush()
	check(not app.trouwboek.visible,"Van het boek terug naar de atlas")
	click(app.journey_button)
	var begin:float=app._ijsduur+_shot(TITEL)
	var eind:float=app._ijsduur+_shot("Palen tegen de golven")
	app._seek_trip(begin-.5)
	check(not app.trouwboek.visible,"Geen titelblad vóór de scène")
	click(app.play)
	_step(1.)
	await flush()
	check(_past() and app.work_playing,"Het titelblad verschijnt bij doorlopend afspelen")
	var tijd:float=app.travel_seconds
	root.size=Vector2i(1664,936)
	await flush()
	check(_past() and app.work_playing and app.travel_seconds==tijd,"Venster vergroten bewaart de lopende reis")
	app._seek_trip(eind+.5)
	check(not app.trouwboek.visible,"Geen titelblad na de scène")
	app.presentation.toggle()
	for moment in [begin+.1,(begin+eind)*.5,eind-.1]:
		app._seek_trip(moment)
		await flush()
		check(_past(),"Terugzoeken en kaartvullend beeld "+str(moment))
	app._seek_trip(begin-1.)
	check(not app.trouwboek.visible,"Terug naar de loterij")
	print("Trouwboek 07C: %d passed, %d failed"%[passed,failed])
	quit(1 if failed else 0)
