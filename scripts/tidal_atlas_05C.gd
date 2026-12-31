extends "res://scripts/lakes_atlas_05B.gd"
## Keep the learning example on the regional map, even in comparison mode.
const STONE:={203851:-3849,202751:-2749}
const STUDY:=Vector3(-14592.,0.,-2304.)
var wet_key:Control
var study:Control

func _opening_year()->int:return -3849
func _new_field():return preload("res://scripts/tidal_flight_05C.gd").new()
func _year_keys()->Array:return [-3849,-2749]+super._year_keys()
func _early_keys()->Array:return [-3849,-2749]+super._early_keys()
func _key_width(y:int)->float:return 92. if y<= -999 else 79.

func _add_prehistory()->void:
	book.add_item("3.850 v.Chr. · wad en kwelders",203851)
	book.add_item("2.750 v.Chr. · veen en meren",202751)
	super._add_prehistory()

func _book_date(i:int)->void:
	var id:=book.get_item_id(i)
	if STONE.has(id):
		book.select(0)
		pick_year(STONE[id])
		return
	super._book_date(i)

func _rate()->float:
	if counter< -1499.:return lerpf(94.,79.,smoothstep(-2300.,-1499.,counter))
	return super._rate()

func _create_map()->void:
	super._create_map()
	steady_view.tooltip_text="Vergelijk de kaarten vanaf 3.850 v.Chr. tot 800 n.Chr. op dezelfde schaal. In de eerste drie kaarten markeert de ring één gebied ten westen van Urk."
	wet_key=Control.new()
	key_box.add_child(wet_key)
	wet_key.size=key_box.size
	wet_key.mouse_filter=Control.MOUSE_FILTER_IGNORE
	for i in 5:
		var dot:=ColorRect.new()
		wet_key.add_child(dot)
		dot.position=Vector2(103*(i%2),5+floori(i/2.)*20)
		dot.size=Vector2(11,11)
		dot.color=Color(["#477e99","#78b5b7","#d4af6d","#8b9b5b","#bec58b"][i])
		var text:=_text(wet_key,["Water","Wad en geul","Kwelder","Veenland","Overig land"][i],int(dot.position.x)+17,int(dot.position.y)-5,13,LIGHT)
		text.size=Vector2(114.,19.)
	wet_key.hide()
	study=Control.new()
	field.add_child(study)
	study.mouse_filter=Control.MOUSE_FILTER_IGNORE
	study.size=field.size
	study.draw.connect(_draw_study)
	study.hide()

func _study_weight()->float:
	if not unified or board.visible or field.area!="region" or field.shown_source!="model" or field.depth>.001:return 0.
	return smoothstep(.70,1.,field.regional.lock_amount)*(1.-smoothstep(-1499.,-1439.,field.regional.year))

func _study_center()->Vector2:
	return field.regional.camera.unproject_position(STUDY)*field.size/field.wide.get_visible_rect().size

func _draw_study()->void:
	var a:=_study_weight()
	if a<=0.:return
	var p:=_study_center()
	# A broad teaching marker. It does not delimit a site.
	var r:float=768.*field.size.y/field.regional.camera.size
	study.draw_arc(p,r,0.,TAU,64,Color("#142d38",a),4.6,true)
	study.draw_arc(p,r,0.,TAU,64,Color("#fff6d3",a),2.3,true)

func _feedback()->void:
	if not unified or not canvas.visible:return
	super._feedback()
	if not is_instance_valid(wet_key):return
	var active:bool=not board.visible and field.shown_source=="model" and selected_date<900.
	if active!=wet_key.visible:
		for i in [0,1,4,5,6,7]:key_box.get_child(i).visible=not active
		wet_key.visible=active
	if active:
		for i in [2,3]:key_box.get_child(i).hide()
	study.visible=_study_weight()>0.
	if study.visible:study.queue_redraw()

func _early_caption(t:int)->void:
	if t>= -1499:
		super._early_caption(t)
		if t> -1499 or _study_weight()<.50:return
	else:
		interface.date_label.text=DutchDates.year_label(t)
		evidence.text="NIEUWE STEENTIJD" if t< -1999 else "BRONSTIJD"
		if t< -3360:
			topic.text="Eb en vloed"
			intro.text="Zoek de plek waar nu Urk ligt. Ten westen ervan zie je wad en geulen. Bij vloed liep water over de platen. Bij eb vielen delen weer droog."
		elif t< -2749:
			topic.text="Geulen slibben dicht"
			intro.text="De zee en de rivieren voerden zand en klei aan. Geulen werden ondieper. Op plekken die vaker droogvielen, konden planten groeien."
		elif t< -2250:
			topic.text="Water blijft staan"
			intro.text="Water kon moeilijker weg. In de natte grond vergingen dode planten maar langzaam. Zo ontstond veen. Kijk ook naar de meren tussen het veen."
		else:
			topic.text="Meren worden groter"
			intro.text="Kijk ten noorden en ten zuiden van Urk. Op de kaart van 1.500 v.Chr. nemen de meren meer ruimte in. Golven konden veen langs de oevers losmaken."
		if field.area=="urk":
			topic.text="De hoogte van Urk"
			intro.text="Op de eerste kaart ligt hier een kwelder. Zo’n begroeide vlakte kan bij hoogwater overstromen. Op de volgende kaart herken je de hoogte uit de ijstijd."
		elif field.area=="sch":
			topic.text="Bij Schokland"
			intro.text="Waar later Schokland ligt, zie je op de kaart van 3.850 v.Chr. een kwelder. Vergelijk die plek met het veen en de meren in 2.750 v.Chr."
		elif field.area=="kuin":
			topic.text="Richting Kuinre"
			intro.text="Rond het latere Kuinre liggen begroeide kwelders en veen. Het grote wad met zijn geulen ligt verder naar het westen, voorbij Urk."
	if _study_weight()>=.50:
		topic.text="Volg de ring"
		if t== -3849:intro.text="Bij vloed stroomt zeewater door de geulen naar binnen. Bij eb valt het wad droog. Zand en klei hopen zich op en na verloop van tijd gaan er planten groeien."
		elif t== -2749:intro.text="In de ring ligt nu een kwelder. Deze begroeide vlakte stroomt af en toe bij hoogwater over. Kies nu 1.500 v.Chr."
		elif t== -1499:intro.text="Eerst lag hier wad. Zand en klei maakten de bodem hoger. Er gingen planten groeien. Hun resten hoopten zich op in de natte grond en vormden veen."
		else:intro.text="De ring blijft op dezelfde plek. Vergelijk het wad van 3.850 v.Chr., de kwelder van 2.750 v.Chr. en het veen van 1.500 v.Chr."
	key_box.show()
	_fit_caption()
