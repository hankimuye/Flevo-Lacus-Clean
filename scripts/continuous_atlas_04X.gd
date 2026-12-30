extends "res://scripts/continuous_atlas_04W.gd"
## POC-04X. A registered map comparison follows the hypothetical Urk scene.
## Exactly 1850 remains the first existing regional-engineering stage.
const NextFlight=preload("res://scripts/approach_04X.gd")
var tags=preload("res://scripts/shore_names_04X.gd").new()
var traces:HBoxContainer
var outlines:Dictionary={}
var year_group:Control
var fine_year:HSlider
var _late_key:=""
var _last_change:=false

func _new_field():return NextFlight.new()
func _opening_year()->int:return 1850
func _last_year()->int:return 1850
func _year_keys()->Array:return [900,1100,1385,1559,1570,1600,1663,1668,1850]
func _inside_range()->bool:
	return selected_date>=800. and selected_date<=1850. and (not regional_active or regional_position==REGION_START)
func _add_late_periods()->void:
	for y in [1668,1700,1750,1800]:
		book.add_item("%s · %s"%[y,"kaart van Urk" if y==1668 else "kaartovergang"],y)
func _rate()->float:
	if counter<1668:return super._rate()
	return 15.
func _restart_year()->int:return 1668
func _map_camera()->Camera3D:
	return field.late.camera if field.new_period else field.close.camera

func _create_map()->void:
	super._create_map()
	field.add_child(tags)
	tags.size=field.size
	tags.configure(field)
	traces=_row(field,388,13)
	traces.hide()
	for y in [1652,1850]:
		var pick:=_button(traces,"Lijn %d"%y,104,true)
		pick.tooltip_text="Toon of verberg de grens van het land op de kaart rond %d."%y
		pick.pressed.connect(_toggle_outline.bind(y))
		outlines[y]=pick
	year_group=Control.new()
	rail.add_child(year_group)
	year_group.position=Vector2(0,390)
	year_group.size=Vector2(242,62)
	year_group.hide()
	_text(year_group,"1350",0,3,13,MINT).size.x=43
	_text(year_group,"Jaar op Urk",77,3,13,LIGHT).size.x=108
	_text(year_group,"1850",206,3,13,MINT).size.x=40
	fine_year=HSlider.new()
	year_group.add_child(fine_year)
	fine_year.position=Vector2(0,25)
	fine_year.size=Vector2(242,31)
	fine_year.min_value=1350
	fine_year.max_value=1850
	fine_year.step=1.
	fine_year.tooltip_text="Sleep om Urk door de tijd te volgen. Met de pijltoetsen kies je een jaar."
	fine_year.value_changed.connect(_pick_local_year)

func _pick_local_year(y:float)->void:
	pick_year(y)

func _toggle_outline(y:int)->void:
	if not field.new_period or field.shown_source!="model":return
	field.set_reference(0 if field.late.line==y else y)
	_feedback()

func _show_selected_date()->void:
	super._show_selected_date()
	if unified and overview_requested and _inside_range() and selected_date>=1668:
		espelo_button.text="Bekijk Urk in 3D"
		espelo_button.show()

func _hide_references()->void:
	var paused:=references.visible
	super._hide_references()
	if paused and field.active and field.switching:field.set_process(true)

func _process(delta:float)->void:
	if unified and moving_time and field.switching:return
	super._process(delta)
	# The readout is in years. Between year ticks the display comparison
	# moves continuously on the same clock, without implying finer dating.
	if unified and moving_time and field.new_period and not field.switching and field.local_part>0.:
		field.late.set_date(counter)
		field.chart.render_target_update_mode=SubViewport.UPDATE_ONCE
		tags.update_positions()

func _pause()->void:
	super._pause()
	if unified and field.active and field.new_period and field.local_part>0.:
		field.late.set_date(field.year)
		field.chart.render_target_update_mode=SubViewport.UPDATE_ONCE
		tags.update_positions()

func _feedback()->void:
	if not unified or not canvas.visible:return
	if _last_change!=field.switching:
		last_caption=""
		_last_change=field.switching
	var previous:=last_caption
	super._feedback()
	tags.update_positions()
	var t:=int(selected_date)
	var nearby:bool=field.depth>Approach.JOIN_START and t>=1350
	var browsing:bool=field.shown_source!="model"
	var using_maps:bool=nearby and field.new_period and not browsing
	year_group.visible=nearby and not browsing
	if year_group.visible:fine_year.set_value_no_signal(t)
	traces.visible=using_maps and field.depth>.72
	for y in outlines:outlines[y].set_pressed_no_signal(y==field.late.line)
	for i in [2,3]:
		key_box.get_child(i).visible=t<1850
	var mode:="regiokaart rond 1850" if t==1850 else ("regiokaart rond 1600" if t==1600 else "tussenbeeld")
	if using_maps:
		mode="kaartvergelijking"
		if t==1668:mode="kaart rond 1652"
		if t==1850:mode="kaart rond 1850"
	if nearby and field.switching:mode="wisseling van model"
	if not browsing and ((t>=1600 and not nearby) or using_maps or (nearby and field.switching)):
		interface.date_label.text="%d n.Chr. · %s"%[t,mode]
	var key:="%s/%s/%d/%s"%[last_caption,field.switching,field.late.line,traces.visible]
	if key==_late_key and previous==last_caption:return
	_late_key=key
	if browsing:return
	if nearby and field.switching:
		evidence.text="URK    /    ANDER MODEL"
		topic.text="Twee modellen"
		intro.text="Hier wisselen de maquette en de historische kaart elkaar af. De gebouwen uit de maquette hebben op de kaart geen vaste plek."
		fine.text="De overgang laat zien dat het type kaart verandert."
	elif using_maps:
		evidence.text="URK    /    KAARTVERGELIJKING"
		if t==1668:
			topic.text="Urk op de oude kaart"
			intro.text="Voor Urk steunt de kaart van rond 1652 op werk van Cornelis Koel uit 1668. Oker geeft kwelders aan, blauwgroen het wad."
		elif t==1850:
			topic.text="De westkant van Urk"
			intro.text="Op de oudere kaart loopt het land verder naar het zuidwesten. De kaart van 1850 is grover en toont minder binnenwater."
		else:
			topic.text="Tussen twee kaarten"
			intro.text="Je ziet een overgang tussen twee kaarten. Verschil in detail kan stukjes land of water laten verdwijnen of verschijnen."
		var note:="Geel volgt de waterkant op de kaart van %d."%field.late.line if field.late.line!=0 else "Kies een lijn om te vergelijken."
		if field.late.line==1850:note="De gele lijn volgt de grove vakken van 70 meter."
		if not traces.visible:note="De twee kaarten verschillen in detail."
		fine.text=note+" Het reliëf is geschat." if t in [1668,1850] else note+" De kust van %d is onzeker."%t
	elif nearby:
		if t>1600:fine.text="De kust en de kerkplek zijn onzeker. De hoogte is uitvergroot."
	elif t>=1600:
		evidence.text="ZUIDERZEE    /    REGIO"
		topic.text={"kuin":"De kust bij Kuinre","sch":"Schokland","urk":"Op weg naar Urk"}.get(field.area,"Van zee naar eiland")
		intro.text="Vergelijk de eilanden Urk en Schokland. Kies Urk om de kust op twee historische kaarten te bekijken."
		if delay>0:intro.text="Je vliegt zo naar Urk. Daar kun je de landgrens van rond 1652 vergelijken met de kaart van 1850."
		elif field.area=="sch":intro.text="Kijk hoe smal Schokland op deze kaart is. Emmeloord ligt in het noorden van het eiland en Ens in het zuiden."
		elif field.area=="kuin":intro.text="Bekijk de kust bij Kuinre. Kies 1400 om het vroegere veenland en de plek van Fenehuysen te zien."
		elif field.area=="urk" and t>=1668:intro.text="Je nadert Urk. Kijk hoe ver de oude kustlijn ten westen van de keileembult ligt."
		fine.text="De oever is een schatting. Hoogte en huizen zijn uitvergroot." if t in [1600,1850] else "Berekend tussen 1600 en 1850. Oevers en dorpsplekken zijn bij benadering getekend."
	_fit_caption()

func _fit_caption()->void:
	super._fit_caption()
	if not is_instance_valid(year_group) or not canvas.visible or field.shown_source!="model" or field.depth<=Approach.JOIN_START or selected_date<1350:return
	# Keep room for the precise year control in the detail mode.
	for font in [15,14,13,12]:
		intro.add_theme_font_size_override("font_size",font)
		fine.add_theme_font_size_override("font_size",mini(font,13))
		intro.size.y=1
		fine.size.y=1
		fine.position.y=intro.position.y+intro.get_minimum_size().y+14.
		if fine.position.y+fine.get_minimum_size().y<385.:break
