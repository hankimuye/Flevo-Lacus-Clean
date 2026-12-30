extends "res://scripts/saalien_education_timeline.gd"
## POC-03N: contrast and source lineage only; geography and timeline positions are inherited.
const Comparison=preload("res://scripts/ice_age_comparison.gd")
var comparison:Control
var compare_button:Button
var comparison_ready:=false

func _ready()->void:
	super._ready()
	if not episode_ready:return
	comparison=Comparison.new()
	comparison.name="IceAgeComparison"
	interface.root.add_child(comparison)
	if not comparison.configure(ice_age):
		push_error("Could not configure verified ice comparison")
		ready_ok=false
		get_tree().quit(1)
		return
	compare_button=Button.new()
	compare_button.text="Vergelijk de twee ijstijden"
	compare_button.add_theme_font_size_override("font_size",14)
	compare_button.size_flags_horizontal=Control.SIZE_SHRINK_BEGIN
	interface.notice.get_parent().add_child(compare_button)
	compare_button.pressed.connect(func():
		dragging=false
		comparison.open_comparison()
	)
	comparison.dismissed.connect(func():
		if compare_button.visible:compare_button.grab_focus()
	)
	comparison_ready=true
	_show_selected_date()

func _show_selected_date()->void:
	super._show_selected_date()
	if not comparison_ready:return
	compare_button.visible=selected_date<Early.START
	if not compare_button.visible and comparison.visible:comparison.close_comparison()
	if episode_active or selected_date>=Early.START:return
	# Keep the already-qualified Saalien relative episode and its source boundary notices.
	if selected_date<Ice.YEARS[4]:return
	var p:float=interface.slider.value
	if selected_date>Ice.YEARS[-1]:
		interface.notice.text="OVERGANG NAAR HOLOCEEN • 11 KA-BRONKAART BLIJFT STAAN\nGeen nieuwe ijsgrens: alleen de camera komt dichterbij.\nBij 9.000 v.Chr. volgt een RCE-landschapskaart."
		return
	if ice_age.moving_active:
		var k:int=ice_age.motion_left_index
		var source:="Krapp-klimaatmodel" if k<DatedIce.FIRST_INDEX else "DATED-1"
		var period:="EEMIEN → WEICHSELIEN" if k==4 else ("LAAT-WEICHSELIEN → HOLOCEEN" if k==10 else "WEICHSELIEN")
		var age:=roundi(lerpf(Ice.AGES[k],Ice.AGES[k+1],ice_age.motion_fraction))
		interface.show_state("ca. %d.000 jaar geleden"%age,p)
		interface.notice.text=period+" • "+source+"\nUrk buiten het landijs in deze voorstelling.\nIJsrand beweegt schematisch; geen gemeten tussengrens.\nLand, water en vegetatie: Krapp-bronkaart (%d ka)."%Ice.AGES[ice_age.motion_background_index]
		return
	var i:int=ice_age.selected_index
	var age:int=Ice.AGES[i]
	interface.show_state("ca. %d.000 jaar geleden"%age,p)
	match i:
		4:interface.notice.text="EEMIEN • WARMERE PERIODE (KRAPP-KLIMAATMODEL)\nUrk buiten het landijs op deze bronkaart."
		5:interface.notice.text="OVERGANG EEMIEN → WEICHSELIEN • KRAPP-KLIMAATMODEL\nUrk buiten het landijs op deze bronkaart."
		6:interface.notice.text="WEICHSELIEN • KRAPP-KLIMAATMODEL\nUrk buiten het landijs, maar het klimaat was vaak zeer koud."
		7,8:
			var source:="KRAPP-KLIMAATMODEL" if i==7 else "DATED-1 IJSRAND"
			interface.notice.text="WEICHSELIEN • "+source+"\nUrk buiten het landijs op deze bronkaart.\nKaartwissel 30.000 ↔ 25.000 jaar geleden: andere ijsbron.\nGeen beweging tussen deze twee kaarten berekend."
		9,10:interface.notice.text="WEICHSELIEN • DATED-1 IJSRAND\nUrk buiten het landijs, maar het klimaat was vaak zeer koud."
		11:interface.notice.text="OVERGANG NAAR HOLOCEEN • DATED-1 IJSRAND\nUrk buiten het landijs op deze bronkaart."
	interface.notice.text+="\nLand, water en vegetatie: Krapp-model; ijsreliëf schematisch."

func _input(event:InputEvent)->void:
	if comparison_ready and comparison.visible:
		if event is InputEventKey and event.pressed:
			if event.keycode==KEY_ESCAPE:
				comparison.close_comparison()
				get_viewport().set_input_as_handled()
			elif event.keycode in [KEY_TAB,KEY_UP,KEY_DOWN,KEY_LEFT,KEY_RIGHT,KEY_PAGEUP,KEY_PAGEDOWN,KEY_HOME,KEY_END]:
				get_viewport().set_input_as_handled()
		return
	super._input(event)

func _unhandled_input(event:InputEvent)->void:
	if comparison_ready and comparison.visible:return
	super._unhandled_input(event)
