extends "res://scripts/tidal_atlas_05C.gd"
## First Holocene chapters on the shared regional scene.
const FIRST_KEYS:=[-8999,-5499,-3849,-2749,-1499,-499,-249,100]
const MIDDLE_HOLOCENE:=205501
var first_row:=false
var valley_key:Control

func _opening_year()->int:return -8999
func _new_field():return preload("res://scripts/valley_flight_05D.gd").new()
func _year_keys()->Array:return [-8999,-5499]+super._year_keys()
func _early_keys()->Array:return [-8999,-5499]+super._early_keys()
func _visible_keys()->Array:return FIRST_KEYS if first_row else super._early_keys()

func _add_prehistory()->void:
	# The old 9000 BCE chapter stays at its original slider position 12.
	book.add_item("5.500 v.Chr. · opkomend water",MIDDLE_HOLOCENE)
	super._add_prehistory()

func _book_date(i:int)->void:
	if book.get_item_id(i)==MIDDLE_HOLOCENE:
		book.select(0)
		pick_year(-5499.)
		return
	super._book_date(i)

func _rate()->float:
	if counter< -3849.:
		return 310.-165.*smoothstep(-8150.,-7300.,counter)-51.*smoothstep(-5550.,-3850.,counter)
	return super._rate()

func _create_map()->void:
	super._create_map()
	steady_view.tooltip_text="Houd de kijkhoek en de schaal vast. Volg de ring ten westen van Urk van 9.000 tot 1.500 v.Chr."
	valley_key=Control.new()
	key_box.add_child(valley_key)
	valley_key.size=Vector2(240,76)
	valley_key.mouse_filter=Control.MOUSE_FILTER_IGNORE
	for i in 7:
		var dot:=ColorRect.new()
		valley_key.add_child(dot)
		dot.position=Vector2(105*(i%2),5+floori(i/2.)*19)
		dot.size=Vector2(11,11)
		dot.color=Color(["#9e7254","#776887","#bec58b","#8b9b5b","#477e99","#78b5b7","#d4af6d"][i])
		var txt:=_text(valley_key,["Rivierdal","IJstijdgrond","Overig land","Veenland","Water","Wad en geul","Kwelder"][i],int(dot.position.x)+17,int(dot.position.y)-5,13,LIGHT)
		txt.size=Vector2(113.,19.)
	valley_key.hide()

func _feedback()->void:
	if not unified or not canvas.visible:return
	var pre:bool=selected_date< -1499. or (selected_date==-1499. and lock_target>0.)
	if pre!=first_row:
		first_row=pre
		panel_mode=-1
	var display_forms:bool=not board.visible and field.shown_source=="model" and selected_date< -2749.
	key_box.position.y=rail.size.y-(168. if display_forms else 151.)
	super._feedback()
	if not is_instance_valid(valley_key):return
	valley_key.visible=display_forms
	wet_key.visible=not display_forms and not board.visible and field.shown_source=="model" and selected_date<900.
	if display_forms:
		for i in 8:key_box.get_child(i).hide()
	elif selected_date>=900. and not board.visible:
		for i in [0,1,4,5,6,7]:key_box.get_child(i).show()

func _early_caption(t:int)->void:
	if t>= -3849:
		super._early_caption(t)
		if t==-1499 and _study_weight()>=.50:
			intro.text="Rond 5.500 v.Chr. groeide hier al veen. Daarna werd het gebied eerst wad en later kwelder. Rond 1.500 v.Chr. ligt er opnieuw veen."
			_fit_caption()
		return
	interface.date_label.text=DutchDates.year_label(t)
	evidence.text="VROEG HOLOCEEN" if t< -6300 else "HET DAL VAN DE OER-VECHT"
	if t< -7899:
		topic.text="Een breed rivierdal"
		intro.text="De Oer-Vecht stroomde ten zuiden van het huidige Urk door een breed dal. Veel van wat nu Noordzee is, lag toen droog."
	elif t< -6550:
		topic.text="De zee komt dichterbij"
		intro.text="Na de laatste ijstijd smolt veel landijs. De zee steeg. Kijk links op de kaart hoe de zee de lage delen van het land bereikt."
	elif t< -5499:
		topic.text="Ook de grond werd nat"
		intro.text="Als de zee stijgt, kan ook het grondwater verder landinwaarts stijgen. In de natte bodem vergaan plantenresten langzaam. Zo groeit veen."
	else:
		topic.text="Het getij trekt landinwaarts"
		intro.text="In het westen stroomde bij vloed water naar binnen. Bij eb vielen platen droog. Vergelijk het gebied ten westen van Urk met de kaart van 3.850 v.Chr."
	if field.area=="urk":
		topic.text="De bult van Urk"
		intro.text="De paarse grond lag hoger dan het dal. Het landijs liet hier lang geleden keileem achter. Kijk wat er aan de zuidkant van de bult verandert."
	elif field.area=="sch":
		topic.text="Bij het latere Schokland"
		intro.text="Tussen de zandgronden liggen lage delen van het rivierdal. Bij een stijgende zeespiegel bereikt het water die laagten als eerste."
	elif field.area=="kuin":
		topic.text="De oostkant van het dal"
		intro.text="Kijk langs welke laagtes het water naar het westen kon stromen. Kies Regio om te zien waar de zee het land binnendrong."
	elif _study_weight()>=.50:
		topic.text="Volg de ring"
		if t== -8999:
			intro.text="Hier lag waarschijnlijk zandgrond. Rond 5.500 v.Chr. is het veel natter. In de ring liggen dan veen en een begroeide vlakte die soms overstroomt."
		elif t== -5499:
			intro.text="In de ring liggen veen en kwelder naast elkaar. Een kwelder is een begroeide vlakte die bij hoog water kan overstromen. Rond 3.850 v.Chr. ligt hier wad."
		else:
			intro.text="De ring blijft boven hetzelfde gebied. Vergelijk de zandgrond van 9.000 v.Chr. met het natte landschap van 5.500 v.Chr."
	key_box.show()
	_fit_caption()
