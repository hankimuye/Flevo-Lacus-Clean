extends "res://tests/test_atlas_reader_05H.gd"
## Inspect the actual controls of the active F5 scene, not the source
## catalogues retained for archived classroom experiments.
func readable()->bool:
	if not app.canvas.is_visible_in_tree() or app.fine.is_visible_in_tree():return false
	if app.intro.text.is_empty() or app.topic.text.is_empty():return false
	if app.intro.get_rect().end.y>minf(390.,app.key_box.position.y):return false
	if app.topic.get_rect().end.y>app.intro.position.y:return false
	if not clear_panel(app.ui) or not clear_panel(app.old_bar):return false
	var stratum:String=app.evidence.text+" "+app.intro.text+" "+app.interface.date_label.text
	for fragment in ["model","berekend","bronmateriaal","versimpeld","niet op schaal","vereenvoudigd","precieze","twee bronnen","weten we niet","op de kaart een schatting"]:
		if fragment in stratum.to_lower():
			print("Unexpected caption: ",stratum)
			return false
	return true

func _run()->void:
	root.size=Vector2i(1280,720)
	app=load(ProjectSettings.get_setting("application/run/main_scene")).instantiate()
	root.add_child(app)
	app.set_process(false)
	await process_frame
	if not app.unified:
		check(false,"Viewer initialization")
		quit(1)
		return
	var f=app.field
	check(readable() and not app.shortcuts.visible and not app.views.cliff.visible,"Opening frame has the ice-age controls and a single story")
	var ok:=true
	for p in [.2,.35,.5,.6,.76,.83,.92]:
		app._go_stage(p)
		ok=ok and readable() and app.interface.date_label.text.begins_with("Saalien") and not app.interface.date_label.text.contains("v.Chr.")
	check(ok,"Every relative phase has a name without assigning it a date")
	ok=true
	for t in [-130050,-123050,-89000,-64000,-30000,-24050,-23550,-23050,-17890,-12250,-9050,-9010,-8999,-7500,-5499,-4200,-3849,-2749,-1499,-499,-399,-249,0,1,100,500,800,850,966,1100,1250,1350,1500,1600,1668,1800,1850]:
		app.pick_year(t)
		await process_frame
		if not readable():
			print("Check date ",t)
			ok=false
	check(ok,"Date and caption across 37 stops, including both sides of the era boundary")
	for area in ["sch","kuin","urk"]:
		ok=true
		for t in [900,1100,1350,1385,1559,1570,1600,1663,1668,1750,1850]:
			app.pick_year(t)
			f.move_to(area,"tilt",0.)
			f.advance_change(1.)
			await process_frame
			if not readable():ok=false
		check(ok,"One short account at each local stop near "+area)
	app.launch(1570)
	f.move_to("urk","tilt",0.)
	f.advance_change(1.)
	await process_frame
	check(f.close.church.is_visible_in_tree() and f.close.church_label.text=="Oude kerk" and not f.close.extension_label.is_visible_in_tree() and "mogelijk" in app.intro.text,"Church on the islet, proposed date expressed naturally")
	check(not app.sources.has("location") and app.source_choice.item_count==5,"The annotated direction study stays with the documentation")
	ok=true
	for k in ["1652","1850","pair","difference","model"]:
		app.source_choice.item_selected.emit(app.sources[k])
		await process_frame
		ok=ok and readable() and f.shown_source==k and app.source_choice.selected==app.sources[k] and app.selected_date==1570
	check(ok,"The four optional comparison maps and return keep their menu indices and year")
	app.refs_button.pressed.emit()
	await process_frame
	check(app.references.visible and app.refs_text.text.contains("CC BY 4.0") and app.refs_text.text.contains("Van Popta") and not app.refs_text.text.contains("werkhypothese"),"On-demand credits and licences remain available")
	app.refs_button.pressed.emit()
	await process_frame
	check(not app.references.visible and f.area=="urk" and app.selected_date==1570 and readable(),"Return from credits to the same village view")
	for id in [app.PLAY_KETEL,app.PLAY_RAM]:
		app.pick_year(-199999.)
		app.book.item_selected.emit(app.book.get_item_index(id))
		await process_frame
		check(app.board.visible and app.work_playing and app.board.mode==("ketel" if id==app.PLAY_KETEL else "ram") and readable(),"Start a full bridge animation from the period menu "+str(id))
		app._pause()
	ok=true
	for point in [1927.,1932.,1939.,1940.9,1941.5,1942.75,1945.4,1947.,1949.1,1956.8,1957.5,1965.7,1967.85,1968.7,1969.5,1970.1,1970.6,1975.7]:
		app.pick_year(point)
		await process_frame
		if not readable():
			print("Check engineering ",point)
			ok=false
	check(ok,"Dikes, pumping, bridges, winter break and closing of the Houtribdijk")
	app.pick_year(-23550.)
	await process_frame
	check(readable() and not app.board.visible and app.ice_key.get_child(3).text=="IJsvrij land" and not app.guide.visible,"Return to the ice margin removes engineering controls and keeps the ordinary key")
	print("Landschap 05H: %d passed, %d failed"%[passed,failed])
	quit(0 if failed==0 else 1)
