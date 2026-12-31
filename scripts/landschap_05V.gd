extends "res://scripts/landschap_05U.gd"

const PLAY_BULT:=280016
const STOPS_V:={1720:"de huizen op de bult",1789:"het palenscherm",1819:"de eerste haven",1830:"een langere havendam"}
const BULT_TIMES:=[
	[0.,1668.],[12.,1676.],[22.,1711.],[30.,1720.],[41.,1751.],
	[53.,1780.],[60.,1786.],[64.,1789.],[71.,1804.],[81.,1819.],
	[90.,1819.9],[97.,1830.],[104.,1830.9],[110.,1832.]]
const DURATION_V:=110.
var bult_buttons:Dictionary={}
var on_bult:=false
var bult_timing:=BULT_TIMES
var _bult_key:=false

func _make_board()->WorksMap:return preload("res://scripts/board_05V.gd").new()

func _create_map()->void:
	super._create_map()
	if not board.view_ready:return
	for y in [1668,1720,1751,1786,1789,1804,1819,1830,1832]:
		var button:=_button(date_controls,str(y),66,true)
		button.hide()
		button.pressed.connect(_visit.bind(y))
		bult_buttons[y]=button

func _visit(y:int)->void:
	_pause()
	# For the two harbour stops show the completed work in that year.
	var t:=float(y)+(.9 if y==1819 or y==1830 else 0.)
	work_clock=LEAD-DURATION_V+_between(bult_timing,t,1)
	_drive_works()

func _add_late_periods()->void:
	super._add_late_periods()
	book.add_item("Speel Urk van 1668 tot 1832 af",PLAY_BULT)
	for year_v in STOPS_V:
		book.add_item(str(year_v)+" · "+STOPS_V[year_v],year_v)

func _book_date(index:int)->void:
	var id:=book.get_item_id(index)
	if id!=PLAY_BULT and id not in STOPS_V:
		super._book_date(index)
		return
	book.select(0)
	if not board.prepare_early():
		push_error("Urk 1668–1832 kon niet worden geladen.")
		return
	_open_urk(FIRST_YEAR,false)
	on_bult=true
	stop_at=-1.
	_visit(1668 if id==PLAY_BULT else id)
	if id==PLAY_BULT:_play()

func _present_date()->void:
	if not self_driven:
		on_bult=false
		bult_timing=BULT_TIMES
	super._present_date()

func _set_works(on:bool)->void:
	if not on:
		on_bult=false
		for button in bult_buttons.values():button.hide()
	super._set_works(on)

func _work_step(delta:float)->float:
	if on_bult:return minf(LEAD-work_clock,clampf(delta,0.,.25))
	return super._work_step(delta)

func _play()->void:
	if on_bult and work_clock>=LEAD and not work_playing:
		on_bult=false
		_feedback()
	super._play()

func _drive_works()->void:
	if not on_bult:
		super._drive_works()
		return
	if work_clock>=LEAD:
		work_clock=LEAD
		_pause()
	selected_date=_between(bult_timing,work_clock-LEAD+DURATION_V)
	var i:=_shore_stage(selected_date)
	var u:=inverse_lerp(timeline_stages[i].date,timeline_stages[i+1].date,selected_date)
	interface.slider.set_value_no_signal(ICE_OFFSET+EARLY_OFFSET+i+u)
	_display_works_date()

func _display_works_date()->void:
	# Later chapters can reach the Wieringermeer drainage and the
	# Afsluitdijk while using this same local timeline.
	var wm:=0.
	if selected_date>=board.dates[2]:
		wm=regional_engineering.fraction_for(selected_date,regional_engineering.manifest.drainage[0])
	if selected_date>=board.dates[9] and selected_date<board.dates[10]:
		wm=1.-smoothstep(0.,1.,inverse_lerp(board.dates[9],APRIL,selected_date))
	# Use the same three interim observations as the long journey.
	var nop:=_between(dry_knots,selected_date)
	var later:=Vector2.ZERO
	if selected_date>=1945.4:
		later.x=_between(board.east_knots,selected_date)
		later.y=regional_engineering.fraction_for(selected_date,regional_engineering.manifest.drainage[3])
	board.display(selected_date,Vector2(wm,nop),later)
	_feedback()

func _seek_works(value:float)->void:
	if not on_bult:
		super._seek_works(value)
		return
	_pause()
	work_clock=LEAD-DURATION_V*(1.-clampf(value/seek.max_value,0.,1.))
	_drive_works()

func _sync_island_seek()->void:
	super._sync_island_seek()
	if not is_instance_valid(tour_button):return
	seek.get_parent().get_child(1).text="1832" if on_bult else _end_label()
	tour_button.visible=not on_bult
	for key in ["all","east","polder"]:lenses[key].visible=not on_bult
	lenses.follow.text="Regio" if on_bult else "Volgen"
	for key in ["ketel_works","ram_works"]:bridge_buttons[key].visible=not on_bult
	for button in quick.values():button.visible=not on_bult
	for y in bult_buttons:
		bult_buttons[y].visible=on_bult
		bult_buttons[y].set_pressed_no_signal(y==floori(selected_date))
	harbour_button.visible=not on_bult or selected_date>=1819. or board.port_only
	if not on_bult:return
	seek.get_parent().get_child(0).text=str(int(bult_timing[0][1]))
	seek.tooltip_text="Van de vuurbaak en de eerste palen tot de haven op de kaart van 1832."
	seek.set_value_no_signal((work_clock-LEAD+DURATION_V)*seek.max_value/DURATION_V)

func _update_guide(enabled:bool)->void:
	if on_bult:
		if _bult_key:return
		_bult_key=true
		for i in 4:
			guide.get_child(i*2).color=Color(["#92623b","#b96446","#6b884f","#a89881"][i])
			guide.get_child(i*2+1).text=["Paalwerk","Huizen","Grasland","Steen"][i]
		return
	if _bult_key:
		_bult_key=false
		_island_key=false
	super._update_guide(enabled)

func _island_story(t:float)->Array:
	if not on_bult:return super._island_story(t)
	if t<1676.:
		return ["URK","Een licht op de klif","De vuurbaak wijst schippers de weg over de Zuiderzee. De zee slaat ook grond weg. Zoek de rij palen waarmee de Urkers de klif bij het vuur beschermen."]
	if t<1711.:
		return ["URK","Twee rijen huizen","Bij storm loopt het lage land het eerst onder. De huizen staan daarom hoog op de Bult. Op de lagere grond kan het vee grazen."]
	if t<1751.:
		return ["URK","Palen tegen de golven","In 1711 organiseert Amsterdam een loterij. Met de opbrengst betaalt het stadsbestuur mee aan de zeeweringen van Urk en Emmeloord op Schokland."]
	if t<1786.:
		return ["URK","De rand van het eiland","Op het lage land grazen melkkoeien. Een koe geeft melk nadat ze een kalf heeft gekregen. Er is weinig grasland op Urk. Boeren kunnen dus niet alle kalveren houden."]
	if t<1804.:
		return ["URK","Een nieuwe kerk","Op 17 december 1786 nemen de Urkers het Kerkje aan de Zee in gebruik. Ten oosten van de kerk staan rond 1789 ongeveer honderd huizen."]
	if t<1819.:
		return ["URK","Naar het zuiden","Urk heeft nog geen haven. Aan de oostkant liggen de schuiten voor anker op de rede. Dat is een ankerplaats voor de kust. Bij storm zijn de schepen er kwetsbaar."]
	if t<1819.9:
		return ["URK","De eerste havendammen","Eén dam begint aan de wal. De andere ligt los in het water. Aan beide uiteinden van de losse dam blijft een doorgang voor de schepen."]
	if t<1830.:
		return ["URK","Twee ingangen","Vanaf 1819 liggen schuiten beschut aan de zuidkant van Urk. Ze varen de haven in tussen de dammen of tussen de losse dam en het eiland."]
	if t<1832.:
		return ["URK","Meer ruimte voor schepen","In 1830 maken de bouwers de haven langer en dieper. De westelijke dam steekt nu verder in zee en biedt meer schuiten beschutting."]
	return ["URK","Urk op de minuutkaart","In 1832 legt het kadaster de percelen van Urk vast. Vergelijk de dichte bebouwing op de bult met de open strook tussen het dorp en de haven."]
