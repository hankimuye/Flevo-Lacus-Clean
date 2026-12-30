extends "res://scripts/bridge_atlas_04ZB.gd"
## Same time selection and physical scene for the lakes, medieval peat and works.
var steady_view:Button
var ruler:Control
var lock_target:=0.
var _early_active:=false

func _opening_year()->int:return 100
func _new_field():return preload("res://scripts/basin_flight_05A.gd").new()
func _inside_range()->bool:
	return super._inside_range() or (not regional_active and selected_date>=100. and selected_date<800.)

func _rate()->float:
	# Leave more time to see the last stretch at the familiar 04V scale.
	if counter<800.:return lerpf(42.,32.,smoothstep(600.,800.,counter))
	return super._rate()

func _year_keys()->Array:
	return [100,500,800]+super._year_keys()

func _add_early_periods()->void:
	book.add_item("500 n.Chr. · het veenland",500)
	book.add_item("800 n.Chr. · het Almere",800)

func _create_map()->void:
	super._create_map()
	for btn in dates.values():btn.custom_minimum_size.x=49.
	steady_view=_button(rail,"Vaste uitsnede bij Urk",243,true)
	steady_view.position=source_choice.position
	steady_view.tooltip_text="Vergelijk de jaren 100, 500 en 800 met dezelfde schaal en dezelfde kijkhoek."
	steady_view.toggled.connect(_toggle_lock)
	steady_view.hide()
	ruler=Control.new()
	field.add_child(ruler)
	ruler.mouse_filter=Control.MOUSE_FILTER_IGNORE
	ruler.position=Vector2(23.,field.size.y-24.)
	ruler.size=Vector2(160,1)
	ruler.draw.connect(_draw_scale)
	east_button.tooltip_text="Terug naar de regiokaart op hetzelfde jaartal."

func _book_date(index:int)->void:
	if book.get_item_id(index)==500:
		book.select(0)
		pick_year(500.)
		return
	super._book_date(index)

func _present_date()->void:
	super._present_date()
	# A shortcut may select the same printed year as an intermediate
	# animation frame. Manual selection always restores the actual anchor.
	if not self_driven and _early_active and field.regional.year!=selected_date:
		field.regional.set_year(selected_date)
		field.draw_frame()

func _toggle_lock(on:bool)->void:
	lock_target=1. if on else 0.
	if field.area!="region" or field.depth>0.:go("region")

func _process(delta:float)->void:
	super._process(delta)
	if not unified or not canvas.visible or references.visible:return
	var reg=field.regional
	if reg.lock_amount!=lock_target:
		reg.lock_amount=move_toward(reg.lock_amount,lock_target,minf(delta,.1)/1.35)
		if _early_active:field.draw_frame()

func _draw_scale()->void:
	if not unified or not field.active:return
	var h:float=field.regional.camera.size
	if h<=0.:return
	var km:=10 if h>=38000. else (5 if h>=17000. else (2 if h>=6800. else 1))
	var length:float=float(km)*1000.*field.size.y/h
	var ink:=Color("#142d38")
	for style in [[ink,4.],[CREAM,2.]]:
		ruler.draw_line(Vector2.ZERO,Vector2(length,0),style[0],style[1],true)
		for a in [0.,length]:ruler.draw_line(Vector2(a,-5),Vector2(a,2),style[0],style[1],true)
	var title:="%d km"%km
	ruler.draw_string_outline(ThemeDB.fallback_font,Vector2(-1,-10),title,HORIZONTAL_ALIGNMENT_LEFT,-1,14,4,ink)
	ruler.draw_string(ThemeDB.fallback_font,Vector2(-1,-10),title,HORIZONTAL_ALIGNMENT_LEFT,-1,14,CREAM)

func _feedback()->void:
	if not unified or not canvas.visible:return
	super._feedback()
	_early_active=not board.visible and field.shown_source=="model" and selected_date<=800.
	ruler.visible=not board.visible and field.shown_source=="model" and (field.depth<=.40 or selected_date<1350.)
	if ruler.visible:ruler.queue_redraw()
	steady_view.visible=_early_active
	source_choice.visible=not board.visible and not _early_active
	route.region.text="Regio" if selected_date<1100. else "Zuiderzee"
	if not _early_active:
		if not board.visible and field.shown_source=="model" and selected_date>800. and selected_date<900. and field.area=="region":
			evidence.text="ALMERE    /    NA 800"
			topic.text="Eén groot veeneiland"
			intro.text="Urk en Schokland horen mogelijk bij één veeneiland. Kijk naar het land tussen de twee plekken. Wat gebeurt er met die verbinding?"
			_fit_caption()
		return
	_early_caption(int(selected_date))

func _early_caption(t:int)->void:
	interface.date_label.text=DutchDates.year_label(t)
	# Place names locate present-day reference points. Houses, medieval river
	# labels and the local church model have their own later chronologies.
	evidence.text="FLEVOMEREN    /    ROMEINSE TIJD" if t<=300 else ("ALMERE    /    ROND 800" if t==800 else "TUSSEN 100 EN 800")
	if t<300:
		topic.text="Meren tussen het veen"
		intro.text="Zoek Urk en Schokland. Rond het jaar 100 lagen beide plekken in een uitgestrekt veengebied. Volg de oevers met Afspelen."
	elif t<590:
		topic.text="Het water wint terrein"
		intro.text="Veen bestaat uit plantenresten die zich ophopen in natte grond. Golven kunnen stukken van de zachte oever wegslaan. Zo wordt een meer groter."
	elif t<800:
		topic.text="Waar komt water?"
		intro.text="Volg het land van Urk naar Schokland. Kijk dan naar het zuidoosten. Waar zie je een nieuwe doorgang voor het water?"
	else:
		topic.text="Het Almere"
		intro.text="Rond 800 lag hier een groot meer, het Almere. Water stroomde naar het noorden af. Urk en Schokland hoorden mogelijk bij hetzelfde veeneiland."
	if field.area=="urk":
		topic.text="De hoogte van Urk"
		intro.text="Het landijs liet bij Urk een stevige bult van keileem achter. De golven konden het zachte veen eromheen makkelijker wegslaan."
	elif field.area=="sch":
		topic.text="Nog één veengebied"
		intro.text="De plek van het latere Schokland lag in het veen. Ga terug naar Regio en kijk of je over land bij Urk kon komen."
	elif field.area=="kuin":
		topic.text="Aan de oostkant"
		intro.text="Hier ligt nu Kuinre. Kijk waar de geulen door het veen lopen. Kies Regio om de afstand tot de meren bij Urk te zien."
	key_box.show()
	for i in [2,3]:key_box.get_child(i).hide()
	_fit_caption()
