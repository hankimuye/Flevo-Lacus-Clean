extends "res://scripts/glacial_atlas_05E.gd"
## Late Saalian, Eemian and Weichselian on one continuous regional canvas.
const MODEL_KEYS:=[-130050,-123050,-113050,-68050,-28050,-24050,-23050]
const MODEL_MENU:={260132:-130050,260115:-113050,260070:-68050,260030:-28050,260026:-24050,260000:-23550}
var model_row:=false

func _opening_year()->int:return -130050
func _new_field():return preload("res://scripts/weichsel_flight_05F.gd").new()
func _has_climate_series()->bool:return unified
func _year_keys()->Array:return MODEL_KEYS.slice(0,6)+super._year_keys()
func _early_keys()->Array:return MODEL_KEYS.slice(0,6)+super._early_keys()
func _visible_keys()->Array:return MODEL_KEYS if model_row else super._visible_keys()

func _add_saalien_periods()->void:
	book.add_item("ca. 130.050 v.Chr. · einde Saalien",260132)

func _add_steppe_periods()->void:pass

func _add_glacial_periods(index:int)->void:
	if index==3:
		book.add_item("ca. 113.050 v.Chr. · afkoeling",260115)
		book.add_item("ca. 68.050 v.Chr. · land en zee",260070)
		_add_steppe_periods()
		book.add_item("ca. 28.050 v.Chr. · Noordzee",260030)
		book.add_item("ca. 24.050 v.Chr. · de Noordzee",260026)
		book.add_item("ca. 23.550 v.Chr. · de ijsrand",260000)
	super._add_glacial_periods(index)

func _book_date(i:int)->void:
	var id:=book.get_item_id(i)
	if id in MODEL_MENU:
		book.select(0)
		pick_year(MODEL_MENU[id])
		return
	super._book_date(i)

func _create_map()->void:
	super._create_map()
	book.set_item_text(book.get_item_index(3),"ca. 123.050 v.Chr. · Eemien")
	for y in MODEL_KEYS:
		dates[y].tooltip_text="Ongeveer "+DutchDates.grouped(-y)+" v.Chr. · "+str((1950-y)/1000)+" duizend jaar vóór 1950"

func _show_selected_date()->void:
	super._show_selected_date()
	if not unified or selected_date<=Ice.YEARS[7] or selected_date>=Ice.YEARS[8]:return
	interface.slider.set_value_no_signal(7.+inverse_lerp(Ice.YEARS[7],Ice.YEARS[8],selected_date))
	if overview_requested:
		interface.date_label.text="Atlas · kaart van ca. 28.050 v.Chr."
		learner_context.text="De atlas houdt de oudere kaart vast. Regio 3D volgt de tijdschuif."
		learner_context.show()

func _next_counter(delta:float)->float:
	# Give the warming, cooling and the final moving margin time to unfold.
	if counter>=Polar.FIRST:return super._next_counter(delta)
	var dt:=minf(delta,.25)
	if counter< -113050.:return minf(-113050.,counter+dt*1040.)
	if counter< -28050.:return minf(-28050.,counter+dt*1800.)
	if counter< -24050.:return minf(-24050.,counter+dt*700.)
	return minf(Polar.FIRST,counter+dt*100.)

func _leave()->void:
	if unified:interface.date_label.custom_minimum_size.x=0.
	super._leave()

func _feedback()->void:
	if not unified or not canvas.visible:return
	var previous:=model_row
	model_row=not board.visible and selected_date<Polar.FIRST
	if model_row!=previous:panel_mode=-1
	super._feedback()
	# A steady Play position while the stamp changes between map years.
	interface.date_label.custom_minimum_size.x=360. if ice_row else 0.
	if is_instance_valid(shortcuts):shortcuts.position.y=494. if ice_row else 13.
	if not ice_row or not is_instance_valid(ice_key):return
	if previous!=model_row:
		for y in _visible_keys():
			if y< -8999:dates[y].text=DutchDates.grouped(-y)+" v.Chr."

func _early_caption(t:int)->void:
	if t>=Polar.FIRST:
		super._early_caption(t)
		return
	var stamp:=DutchDates.grouped(50*roundi(-t/50.))
	interface.date_label.text="ca. "+stamp+" v.Chr."
	evidence.text="WEICHSELIEN    /    LAATSTE IJSTIJD"
	if t< -126050:
		evidence.text="EINDE VAN HET SAALIEN"
		topic.text="Waar bleef het ijs?"
		intro.text="Zoek Urk. Hier lag eerder een dikke laag landijs. Het ijs liet leem, zand en stenen achter. Samen vormen die de keileem van de Urker bult."
	elif t< -113050:
		evidence.text="EEMIEN    /    TUSSENIJSTIJD"
		topic.text="De zee komt terug"
		intro.text="Het werd warmer. In het oude dal van de Vecht drong de invloed van de zee ver door. Ook bij het huidige Rutten liet de zee sporen achter."
	elif t< -78050:
		topic.text="Opnieuw kouder"
		intro.text="In het noorden groeiden weer ijskappen. Het bleef niet de hele ijstijd even koud. Soms smolt een deel van het ijs weer."
	elif t< -53050:
		topic.text="Land onder de zee"
		intro.text="Een deel van de Noordzee van nu lag droog. Zoek de Britse eilanden en volg de kust. Wanneer kun je vanuit deze streek over land naar Engeland?"
	elif t< -28050:
		topic.text="Kou zonder landijs"
		intro.text="Ook toen het landijs ver naar het zuiden kwam, bereikte het Nederland in deze ijstijd niet. De bodem kon wel lange tijd bevroren blijven."
	else:
		topic.text="De rand van het ijs"
		intro.text="Het ijs bedekt een groot deel van de Britse eilanden. Tussen Engeland en Nederland ligt een uitgestrekte vlakte. Waar ligt Urk ten opzichte van het ijs?"
	key_box.show()
	_fit_caption()
