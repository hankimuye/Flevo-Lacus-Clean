extends "res://scripts/atlas_reader_05H.gd"
## The observation and the time belong to the viewer. Method, source
## comparisons and evidence for the choices belong to the accompanying guide.
const Story=preload("res://scripts/kustverhaal_05H.gd")
const PLAY_RAM:=280001
const PLAY_KETEL:=280002

func _ready()->void:
	super._ready()
	if not unified:return
	# These are place names. The optional line on the historical base maps
	# remains available for pupils following Urk's west coast.
	field.regional.river.text="Naeghel"
	for place in field.regional.labels.values():
		place.text=place.text.trim_suffix("?")
	field.close.fort.get_node("Label").text="Sterkte"
	field.close.extension_label.hide()
	field.close.church_label.text="Oude kerk"

func _create_map()->void:
	super._create_map()
	# No separate methods paragraph, including during a paused close-up.
	fine.hide()
	tilts.custom_minimum_size.x=220.
	tilts.alignment=BoxContainer.ALIGNMENT_END
	# The annotated map of the proposed church sites lives with the sources.
	# The inherited handler resolves the keys by menu index.
	source_choice.remove_item(sources.location)
	sources.erase("location")
	for i in sources.size():sources[sources.keys()[i]]=i
	source_choice.set_item_text(sources["1652"],"Urk rond 1652")
	source_choice.set_item_text(sources["1850"],"Urk rond 1850")
	source_choice.select(0)
	for y in dates:
		if y< -8999:dates[y].tooltip_text=""
		else:dates[y].tooltip_text=DutchDates.year_label(y)
	var periods:={500:"500 n.Chr. · het veenland",1350:"1350 · de Oude Straat",1700:"1700 · Urk",1750:"1750 · Urk",1800:"1800 · Urk",15:"2027 · Urk",16:"1385 · de Sterkte"}
	for id in periods:book.set_item_text(book.get_item_index(id),periods[id])
	atlas_button.tooltip_text="Bekijk deze periode in de atlas."
	to_works.text="Dijken"
	back_1850.text="Naar Urk in 1850"

func _add_works_periods(index:int)->void:
	super._add_works_periods(index)
	if index==12:
		# Keep both complete animated routes one menu away in all periods.
		book.add_item("Speel de bouw van de Ramspolbrug af",PLAY_RAM)
		book.add_item("Speel de bouw van de Ketelbrug af",PLAY_KETEL)

func _book_date(index:int)->void:
	var id:=book.get_item_id(index)
	if id in [PLAY_RAM,PLAY_KETEL]:
		book.select(0)
		show_bridge("ram" if id==PLAY_RAM else "ketel")
		return
	super._book_date(index)

func _feedback()->void:
	if not unified or not canvas.visible:return
	super._feedback()
	if board.visible:return
	shortcuts.visible=selected_date==1850 and field.shown_source=="model" and not traces.visible
	views.cliff.visible=not views.cliff.disabled
	if field.shown_source!="model":
		var maps:Array=Story.maps(field.shown_source)
		interface.date_label.text=maps[0]
		_show_story(["URK",maps[1],maps[2]])
		return
	if selected_date<=800:return
	var t:=int(selected_date)
	interface.date_label.text=DutchDates.year_label(t)
	var near:bool=field.depth>Approach.JOIN_START and t>=1350
	if near:
		field.close.church_label.text="Oude kerk"
		field.close.extension_label.hide()
		_show_story(Story.urk(t,field.close.view_id=="cliff" and not field.new_period,field.late.line if traces.visible else 0))
	else:
		_show_story(Story.region(t,field.area))

func _show_story(copy:Array)->void:
	evidence.text=copy[0]
	topic.text=copy[1]
	intro.text=copy[2]
	_fit_caption()

func _fit_caption()->void:
	# Keep a single, comfortably sized paragraph above the active key or
	# local time slider. Even transient views use the same line spacing.
	fine.text=""
	topic.size.y=1.
	intro.position.y=maxf(180.,topic.position.y+topic.get_minimum_size().y+12.)
	var bottom:=minf(rail.size.y-169.,key_box.position.y-6.)
	for pt in [16,15,14,13]:
		intro.add_theme_font_size_override("font_size",pt)
		intro.size.y=intro.get_minimum_size().y
		if intro.position.y+intro.get_minimum_size().y<=bottom:break
	fine.position.y=intro.position.y+intro.get_minimum_size().y
	fine.size.y=1.
