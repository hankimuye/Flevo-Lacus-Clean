extends SceneTree
## Exercise the Atlas through its public buttons and the shared time controls.
const BANNED := ["werkhypothese","modelmoment","modeljaar","bronkaart","bronprecisie",
	"bronnen en uitleg","technische broninformatie","tussenbeeld","reconstructie","schematisch",
	"uitvergroot","onzeker","geschat","zelfde bron","geen exacte","geen gemeten","bron wordt",
	"bron 160 m","bron 70 m","gedocumenteerd moment","laatste modelkaart"]
var app
var passed:=0
var failed:=0

func _initialize()->void:_run.call_deferred()

func check(ok:bool,message:String)->void:
	if ok:
		passed+=1
		print("PASS ",message)
	else:
		failed+=1
		print("FAIL ",message)

func clear_text(value:String)->bool:
	for word in BANNED:
		if value.to_lower().contains(word):
			print("Unexpected text '",value,"'")
			return false
	return true

func clear_panel(panel:Node)->bool:
	for node in panel.find_children("*","Control",true,false):
		var control:=node as Control
		if not control.is_visible_in_tree():continue
		if not clear_text(control.tooltip_text):return false
		if control is Label or control is Button or control is RichTextLabel:
			if not clear_text(control.text):return false
		if control is OptionButton:
			for j in control.item_count:
				if not clear_text(control.get_item_text(j)):return false
	return true

func atlas_ok()->bool:
	return not app.canvas.visible and not app.interface.notice.visible and not app.learner_context.visible \
		and not app.learner_detail_button.visible and not app.legend.note.visible \
		and not app.learner_title.text.is_empty() and not app.learner_summary.text.is_empty() \
		and not app.interface.date_label.text.is_empty() and app.source_credits_button.is_visible_in_tree() \
		and clear_panel(app.interface.notice.get_parent()) and clear_panel(app.legend) and clear_panel(app.old_bar)

func _run()->void:
	root.size=Vector2i(1280,720)
	app=load("res://landschap_05H.tscn").instantiate()
	root.add_child(app)
	app.set_process(false)
	await process_frame
	if not app.unified:
		check(false,"Viewer initialization")
		quit(1)
		return
	app.atlas_button.pressed.emit()
	await process_frame
	check(atlas_ok() and app.east_button.is_visible_in_tree(),"Atlas opens with licence and return controls")
	app.help_button.pressed.emit()
	await process_frame
	check(app.help_dialog.visible and clear_panel(app.help_dialog),"Help describes the controls")
	app.help_dialog.hide()
	app.source_credits_button.pressed.emit()
	await process_frame
	check(app.source_credits_dialog.visible and app.source_credits_text.text.contains("CC BY"),"Attribution remains available")
	app.source_credits_dialog.hide()
	app._select_episode(.8)
	check(atlas_ok() and app.interface.date_label.text.contains("Saalien") and not app.interface.date_label.text.contains("v.Chr."),"No year invented for the ice episode")
	app.source_button.pressed.emit()
	check(atlas_ok() and app.source_peek,"Compare maximum ice extent")
	app.source_button.pressed.emit()
	check(app.episode_active and is_equal_approx(app.episode.progress,.8),"Same ice phase restored")
	app.compare_button.pressed.emit()
	check(app.comparison.visible and clear_panel(app.comparison),"Compare the two ice ages")
	app.comparison.close_comparison()
	app.apply_date(-24050.)
	check(atlas_ok() and "28.050" in app.interface.date_label.text,"Older Atlas date retained at the ice map gap")
	app.apply_date(-8999.)
	app.holocene_button.pressed.emit()
	var pairs_ok:=true
	for i in range(8):
		pairs_ok=pairs_ok and app.holocene_comparison.visible and app.holocene_comparison.pair_index==i and clear_panel(app.holocene_comparison)
		if i<7:app.holocene_comparison.next.pressed.emit()
	check(pairs_ok,"All eight pairs of maps from 9000 BCE to 800 CE")
	app.holocene_comparison.close_comparison()
	app.apply_date(1100.)
	check(atlas_ok() and app.archipelago.visible and app.archipelago.river.text=="Naeghel","Medieval island and river names")
	app.archipelago_toggle.button_pressed=true
	check(atlas_ok() and not app.archipelago.visible and app.landscape.visible,"Compare the coastline")
	app.archipelago_toggle.button_pressed=false
	app.apply_date(1570.)
	check(atlas_ok() and app.espelo_button.visible,"Old church route remains available")
	app.espelo_button.pressed.emit()
	check(app.canvas.visible and app.field.area=="urk" and app.selected_date==1570.,"Return to the village on the same year")
	app.atlas_button.pressed.emit()
	var works_ok:=true
	for i in range(35):
		app._select_full_position(app.REGION_START+i*.5)
		works_ok=works_ok and atlas_ok()
		if i==10:works_ok=works_ok and app.interface.date_label.text=="3 oktober 1939"
	check(works_ok,"Dike milestones and intervening years retain historical event dates")
	app._select_full_position(app.DETAIL_STOP+.3)
	app.style_button.pressed.emit()
	check(atlas_ok() and app.interface.date_label.text=="ca. 2000","Urk around 2000 in alternate colours")
	app._select_full_position(app.MODERN_STOP)
	app._set_viewer_zoom(1)
	check(atlas_ok() and app.modern_active and app.interface.modern_building_credit.visible,"Modern zoom with 3DBAG credit")
	print("Atlas 05H: %d passed, %d failed"%[passed,failed])
	quit(0 if failed==0 else 1)
