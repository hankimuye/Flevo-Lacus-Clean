extends "res://scripts/valley_atlas_05D.gd"
## The opening spans all compatible DATED-1 masks in the retained archive.
const Polar=preload("res://scripts/glacial_region_05E.gd")
const ICE_KEYS:=[-23050,-21050,-18050,-15050,-13050,-9050,-8999]
const ICE_MENU:={250025:-23050,250023:-21050,250017:-15050,250015:-13050,250011:-9050}
var ice_row:=false
var coast_button:Button
var ice_key:Control
var flight_seek:=-1.
var return_flight:=0.
var return_year:=0.

func _opening_year()->int:return -23050
func _make_board()->WorksMap:return preload("res://scripts/glacial_board_05E.gd").new()
func _new_field():return preload("res://scripts/glacial_flight_05E.gd").new()
func _year_keys()->Array:return ICE_KEYS.slice(0,6)+super._year_keys()
func _early_keys()->Array:return ICE_KEYS.slice(0,6)+super._early_keys()
func _visible_keys()->Array:return ICE_KEYS if ice_row else super._visible_keys()
func _key_width(y:int)->float:return 101. if y< -8999 else super._key_width(y)

func _add_glacial_periods(index:int)->void:
	if index==3:
		book.add_item("ca. 23.050 v.Chr. · landijs",250025)
		book.add_item("ca. 21.050 v.Chr. · ijsrand",250023)
		return
	book.add_item("ca. 15.050 v.Chr. · dooi",250017)
	book.add_item("ca. 13.050 v.Chr. · minder ijs",250015)
	book.add_item("ca. 9.050 v.Chr. · overzicht",250011)

func _book_date(i:int)->void:
	var key:=book.get_item_id(i)
	if key in ICE_MENU:
		book.select(0)
		pick_year(ICE_MENU[key])
		return
	super._book_date(i)

func _show_original()->void:
	# The separate archive resolves whole years. Remember the fractional
	# approach when the pupil just looks at the archive and comes back.
	return_flight=field.regional.year
	return_year=selected_date
	super._show_original()

func _open_east()->void:
	super._open_east()
	if return_year==selected_date and return_flight>=Polar.FINAL and return_flight<Polar.JOIN and canvas.visible:
		field.regional.set_year(return_flight)
		field.draw_frame()
		interface.slider.set_value_no_signal(11.+field.regional.source_part)
	return_flight=0.

func _request_slider(p:float)->void:
	super._request_slider(p)
	# 51 civil years only. Keep the exact position for sub-year zooming.
	flight_seek=p if p>11. and p<12. and not overview_requested else -1.
	if flight_seek>0.:pending_date=floorf(lerpf(Polar.FINAL,Polar.JOIN,p-11.))

func pick_year(t:float)->void:
	flight_seek=-1.
	super.pick_year(t)

func _process(delta:float)->void:
	var seek_now:float=flight_seek if has_pending and not overview_requested else -1.
	flight_seek=-1.
	if seek_now>0. and moving_time:_pause()
	super._process(delta)
	if not unified or not canvas.visible or board.visible:return
	if seek_now>0. and selected_date>=Polar.FINAL and selected_date<Polar.JOIN:
		field.regional.set_year(lerpf(Polar.FINAL,Polar.JOIN,seek_now-11.))
		field.draw_frame()
	if field.regional.year>=Polar.FINAL and field.regional.year<Polar.JOIN:
		interface.slider.set_value_no_signal(11.+field.regional.source_part)

func _play()->void:
	var t:float=field.regional.year
	var resume:bool=not moving_time and not board.visible and t>=Polar.FINAL and t<Polar.JOIN
	super._play()
	if resume and moving_time:counter=t

func _next_counter(delta:float)->float:
	# A 51-year bridge between map products needs its own presentation time.
	# Clamp at both ends so a slow rendered frame cannot skip the approach.
	if counter<Polar.FINAL:return minf(Polar.FINAL,counter+minf(delta,.25)*480.)
	if counter<Polar.JOIN:return minf(Polar.JOIN,counter+minf(delta,.25)*5.1)
	return super._next_counter(delta)

func _study_weight()->float:
	if not unified or field.regional.year<Polar.JOIN:return 0.
	return super._study_weight()

func _create_map()->void:
	super._create_map()
	# Reuse the original 20 ka chapter.
	book.set_item_text(book.get_item_index(4),"ca. 18.050 v.Chr. · ijstijd")
	coast_button=_button(rail,"Kust van nu",243,true)
	coast_button.position=steady_view.position
	coast_button.set_pressed_no_signal(true)
	coast_button.tooltip_text="Toon of verberg de huidige kustlijn als oriëntatie."
	coast_button.toggled.connect(_line_changed)
	coast_button.hide()
	ice_key=Control.new()
	key_box.add_child(ice_key)
	ice_key.size=Vector2(242,74)
	ice_key.mouse_filter=Control.MOUSE_FILTER_IGNORE
	for i in 4:
		var dot:=ColorRect.new()
		ice_key.add_child(dot)
		dot.position=Vector2(0,5+i*19)
		dot.size=Vector2(11,11) if i<3 else Vector2(13,2)
		if i==3:dot.position.y+=5
		dot.color=Color(["#e9f5f6","#b7be84","#477e99","#91b4be"][i])
		var txt:=_text(ice_key,["Landijs","Land zonder landijs","Water","Kust van nu"][i],20,i*19,13,LIGHT)
		txt.size=Vector2(207.,19.)
	for y in ICE_KEYS:
		if y!= -8999:
			dates[y].tooltip_text="Ongeveer "+DutchDates.grouped(-y)+" v.Chr. · "+str((1950-y)/1000)+" duizend jaar vóór 1950"
	ice_key.hide()

func _line_changed(on:bool)->void:
	if not unified:return
	field.regional.coast_on=on
	field.draw_frame()

func _map_input(event:InputEvent)->void:
	if selected_date>=Polar.JOIN:super._map_input(event)

func _draw_scale()->void:
	if selected_date>=Polar.JOIN:
		super._draw_scale()
		return
	if not unified or not field.active:return
	var h:float=field.regional.camera.size
	if h<=0.:return
	var km:=100 if h>=400000. else (50 if h>=200000. else (20 if h>=80000. else (10 if h>=38000. else (5 if h>=17000. else 1))))
	var length:float=km*1000.*field.size.y/h
	for style in [[Color("#142d38"),4.],[CREAM,2.]]:
		ruler.draw_line(Vector2.ZERO,Vector2(length,0),style[0],style[1],true)
		for x in [0.,length]:ruler.draw_line(Vector2(x,-5),Vector2(x,2),style[0],style[1],true)
	var title:="%d km"%km
	ruler.draw_string_outline(ThemeDB.fallback_font,Vector2(-1,-10),title,HORIZONTAL_ALIGNMENT_LEFT,-1,14,4,Color("#142d38"))
	ruler.draw_string(ThemeDB.fallback_font,Vector2(-1,-10),title,HORIZONTAL_ALIGNMENT_LEFT,-1,14,CREAM)

func _feedback()->void:
	if not unified or not canvas.visible:return
	var previous:=ice_row
	ice_row=not board.visible and selected_date<Polar.JOIN
	if ice_row!=previous:panel_mode=-1
	super._feedback()
	if not is_instance_valid(ice_key):return
	coast_button.visible=ice_row
	ice_key.visible=ice_row and field.regional.year< -9032.
	if not ice_row:
		if previous:
			for b in route.values():b.show()
		return
	for b in route.values():b.hide()
	gauge.get_parent().hide()
	steady_view.hide()
	valley_key.visible=not ice_key.visible
	study.hide()
	var available:bool=field.regional.camera.size>115000.
	coast_button.disabled=not available
	for i in [6,7]:ice_key.get_child(i).visible=available and field.regional.coast_on
	if not previous:
		for y in ICE_KEYS:
			if y!= -8999:dates[y].text=DutchDates.grouped(-y)+" v.Chr."

func _early_caption(t:int)->void:
	if t>=Polar.JOIN:
		super._early_caption(t)
		return
	var stamp:=DutchDates.grouped(50*roundi(-t/50.))
	interface.date_label.text="ca. "+stamp+" v.Chr."
	evidence.text="LAATSTE IJSTIJD" if t< -9700 else "BEGIN VAN HET HOLOCEEN"
	if t< -19050:
		topic.text="De rand van het landijs"
		intro.text="De witte rand markeert het landijs. De lijn van de huidige kust loopt over land dat toen droog lag. Zo kon je te voet naar Engeland."
		if not field.regional.coast_on:intro.text="Tussen het landijs en de zee lag een uitgestrekte vlakte. Over dat land kon je naar Engeland lopen."
	elif t< -16050:
		topic.text="Een koude vlakte"
		intro.text="Op de drooggevallen Noordzeebodem is het koud en droog. Veel grond blijft kaal. Op beschutte plekken kunnen grassen en kruiden groeien. De wind verplaatst het losse zand."
	elif t< -11900:
		topic.text="Het ijs trekt weg"
		intro.text="Als het warmer wordt, groeit er meer gras en verschijnen struiken. Rendieren vinden voedsel op de open vlakten. Later breiden berken en dennen zich uit."
	elif t< -9700:
		topic.text="De zee stijgt"
		intro.text="Een groot deel van de zuidelijke Noordzee lag droog. Toen het water steeg, werd de landverbinding met Engeland steeds smaller."
	elif t<= -9050:
		topic.text="Een nieuw tijdvak"
		intro.text="Het Holoceen is begonnen. In Nederland breiden bossen zich uit. In het noorden van Europa ligt nog altijd landijs."
	else:
		topic.text="Dichter bij Urk"
		intro.text="Ten zuiden van Urk loopt een breed rivierdal. De grond aan weerszijden ligt hoger. Volg het dal naar het westen."
	key_box.show()
	_fit_caption()
