extends "res://scripts/landschap_05T.gd"
func _new_field():return preload("res://scripts/flight_05U.gd").new()

const PLAY_CHURCH:=280015
# Seconds on the existing chapter clock. The last seconds show how
# the land dwindles after the building has disappeared from the map.
const CHURCH_TIMES:=[
	[0.,1350.],[14.,1380.],[18.,1385.],[29.,1450.],[42.,1559.],
	[49.,1568.],[57.,1570.],[69.,1593.],[74.,1598.],[78.,1599.],
	[83.,1600.],[94.,1630.],[101.,1662.],[105.,1663.]]

func _add_late_periods()->void:
	book.add_item("Speel de reis langs de Oude Straat af",PLAY_CHURCH)
	book.add_item("1598 · de gevallen kerktoren",1598)
	super._add_late_periods()

func _book_date(i:int)->void:
	match book.get_item_id(i):
		PLAY_CHURCH:
			# Leave a later map at regional scale before changing sources.
			if field.active and field.new_period:
				field.move_to("region","top" if field.top>.5 else "tilt",0.)
			_begin_chapter(CHURCH_TIMES)
			field.church_trip=true
			field.guided=true
			_feedback()
		1598:
			book.select(0)
			launch(1598.)
		_:super._book_date(i)

func _present_date()->void:
	if not self_driven and field.church_trip:
		field.church_trip=false
		field.guided=false
	super._present_date()

# The ordinary tour previously spent only 0.4 seconds in 1598-99.
# Share the time between the breach and the last remnant differently.
# Invert the table on every tick so pause and seek need no second clock.
const ISLET_TIMES:=[
	[0.,1570.],[3.75,1593.],[6.25,1598.],[10.25,1600.],
	[11.75,1606.],[18.5,1662.]]

func _next_counter(delta:float)->float:
	if field.joining:return counter
	if valley_clock<0. and counter>=1570. and counter<1662. and (field.guided or field.local_part>0.):
		var elapsed:=_between(ISLET_TIMES,counter,1)
		var next:=elapsed+clampf(delta,0.,.25)
		# Do not leave the clock a few trillionths of a year short of a stop.
		for point in ISLET_TIMES:
			if absf(next-point[0])<1.e-9:next=point[0]
		var date:=_between(ISLET_TIMES,next)
		if field.guided:field.track(date)
		return date
	var t:=super._next_counter(delta)
	if field.church_trip and field.guided:field.track(t)
	return t

func _process(delta:float)->void:
	super._process(delta)
	if unified and field.church_trip and valley_clock<0.:
		field.church_trip=false
		_feedback()

func _feedback()->void:
	super._feedback()
	if not unified or not canvas.visible or board.visible or field.shown_source!="model":return
	if field.church_trip and selected_date<field.ENTER:
		resume_view.visible=not field.guided or field.depth>.05
		resume_view.set_pressed_no_signal(field.guided or field.joining)
		if field.guided or field.joining:
			for button in route.values():button.set_pressed_no_signal(false)
	if field.new_period or selected_date<1350. or selected_date>1667.:return
	var mode:=_narration()
	if mode==Narration.PLAY:
		if selected_date<1500.:
			_show_story(["ZUIDERZEE","Urk en Schokland","Waar eerst veen lag, ligt nu open water. Onder Urk bleef een stevige hoogte van keileem liggen. Vergelijk de twee eilanden."])
		elif selected_date<1570.:
			_show_story(["URK","De hoge westkant","De zee slaat grond weg aan de westkant van Urk. Daar staat mogelijk de oude kerk."])
		elif selected_date<1600.:
			_show_story(["URK","Een kerk op een eilandje","Mogelijk sloeg de stormvloed van 1570 het land tussen de kerk en het dorp weg. De Urkers konden dan met een schuit naar de kerk."])
		else:
			_show_story(["URK","Een kerk op de bult","Rond 1600 kreeg Urk een nieuwe kerk op de Bult. Van het oude kerkeilandje bleef een ondiepte over."])
		return
	if field.depth<=Approach.JOIN_START:
		# The first 1350 frame arrives just before the village camera starts.
		if mode==Narration.JOURNEY or (field.church_trip and field.guided):
			_show_story(["MIDDELEEUWEN","Van de Zuiderzee naar Urk","Zoek Urk ten westen van Schokland. Op de hoge kant van Urk loopt een weg langs de boerderijen."])
		return
	var t:=int(selected_date)
	if t<1381:
		_show_story(["URK","De Oude Straat","De Oude Straat loopt langs de boerderijen op de flank van de Bult. In het verlengde van de weg, naar het westen, stond mogelijk de oude kerk."])
	elif t<1450:
		_show_story(["URK","De Sterkte","In 1385 stond op Urk een versterkt huis, het Huze tot Orck. Hier staat de Sterkte bij het begin van de Oude Straat. De precieze plek is onzeker."])
	elif mode==Narration.DETAIL and t>=1461 and t<1500:
		_show_story(["URK","De klok van de oude kerk","In 1461 krijgt de oude kerk een luidklok. Als de klok eeuwen later scheurt, wordt ze in 1936 opnieuw gegoten. Die klok hangt nu in het Kerkje aan de Zee."])
	elif t<1559:
		_show_story(["URK","De hoge westkant","Het water sloeg grond weg aan de westkant van Urk. Daar ontstond een steile rand van keileem. Aan de andere kant loopt het land langzaam af."])
	elif t<1570:
		_show_story(["URK","De weg naar de kerk","Naast het pad naar de vermoedelijke plek van de kerk grazen koeien. De golven slaan steeds meer van de weide weg."])
	elif mode==Narration.JOURNEY and t>=1585 and t<1598:
		_show_story(["URK","Fuiken op het oude land","Waar eerst koeien graasden, staan nu fuiken. Vissers vangen hier vis in lange netten met hoepels."])
	elif t>=1585 and t<1598:
		_show_story(["URK","Fuiken op het oude land","In 1559 konden hier nog koeien grazen. Nu staat er een fuik in het water. Netten leiden de vis een lange zak in die hoepels openhouden."])
	elif t<1598:
		_show_story(["URK","Een kerk op een eilandje","Mogelijk sneed de stormvloed van 1570 de kerk van Urk af. In deze reconstructie ligt de kerk op een eilandje. Bewoners konden er met een schuit heen."])
	elif t<1600:
		_show_story(["URK","Een baken verdwijnt","In 1598 vroeg Urk om hulp bij de herbouw van de omgevallen kerktoren. De toren diende als baken. Schippers konden er hun koers op richten."])
	elif t<1663 or mode==Narration.JOURNEY:
		_show_story(["URK","Een kerk op de bult","Rond 1600 kreeg Urk een nieuwe kerk op de Bult. Het oude kerkeilandje verdween geleidelijk onder water. Er bleef een ondiepte over."])
	else:
		_show_story(["URK","Een ondiepte","Het lichtblauwe water voor de kust is ondiep. Daar lagen in 1663 nog stenen van de oude kerk."])
