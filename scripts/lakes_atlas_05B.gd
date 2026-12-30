extends "res://scripts/basin_atlas_05A.gd"
## Civil dates are display labels only. The timeline stores astronomical years.
const EARLY_KEYS:=[-1499,-499,-249,100,500,800]
const PRE_OPTIONS:={201501:-1499,200501:-499}
var panel_mode:=-1

func _opening_year()->int:return -1499
func _new_field():return preload("res://scripts/lakes_flight_05B.gd").new()
func _inside_range()->bool:
	return super._inside_range() or (not regional_active and selected_date>=_opening_year() and selected_date<100.)

func _early_keys()->Array:return EARLY_KEYS
func _visible_keys()->Array:return _early_keys()
func _key_width(_year:int)->float:return 97.
func _year_keys()->Array:
	return [-1499,-499,-249]+super._year_keys()

func _rate()->float:
	if counter<100.:
		# Slow down through the peat barrier, then rejoin at precisely 42 y/s.
		return 79.-60.*smoothstep(-820.,-499.,counter)+23.*smoothstep(-255.,65.,counter)
	return super._rate()

func _add_prehistory()->void:
	book.add_item("1.500 v.Chr. · bronstijd",201501)
	book.add_item("500 v.Chr. · ijzertijd",200501)

func _book_date(index:int)->void:
	var id:=book.get_item_id(index)
	if PRE_OPTIONS.has(id):
		book.select(0)
		pick_year(PRE_OPTIONS[id])
		return
	super._book_date(index)

func _create_map()->void:
	super._create_map()
	steady_view.tooltip_text="Houd Urk en de doorgang tussen de meren op dezelfde plek van 1.500 v.Chr. tot 800 n.Chr."
	for y in _early_keys():
		dates[y].tooltip_text=DutchDates.year_label(y)
	# The date shortcuts can change before the container's deferred sort.
	# Keep them in a separate column beside Play, even on the switching frame.
	var shortcuts:=_row(date_controls,0,0)
	for b in dates.values()+quick.values():
		b.reparent(shortcuts,false)
		b.hide()

func _feedback()->void:
	if not unified or not canvas.visible:return
	super._feedback()
	# Separate the two years called 500. Keep the historical shortcuts
	# accessible through the same period menu at every date.
	var mode:int=2 if board.visible else (0 if selected_date<=800. else 1)
	if mode==panel_mode:return
	panel_mode=mode
	for y in dates:
		var b:Button=dates[y]
		b.visible=(mode==0 and y in _visible_keys()) or (mode==1 and y>0)
		b.text=DutchDates.year_label(y) if mode==0 or y<0 else str(y)
		b.custom_minimum_size.x=_key_width(y) if mode==0 else 49.

func _early_caption(t:int)->void:
	if t>=100:
		super._early_caption(t)
		return
	interface.date_label.text=DutchDates.year_label(t)
	if t< -820:
		evidence.text="BRONSTIJD    /    VEENLAND"
		topic.text="Twee meren"
		intro.text="Zoek Urk en kijk naar het westen. Een strook veen scheidt het noordelijke en het zuidelijke meer. Wat gebeurt er met die strook als je de tijd laat lopen?"
	elif t< -499:
		evidence.text="VAN BRONSTIJD NAAR IJZERTIJD"
		topic.text="Een nat landschap"
		intro.text="Op natte grond verteren plantenresten langzaam. Zo kan een dikke laag veen ontstaan. Langs een meer kunnen golven stukken van die laag wegslaan."
	elif t< -249:
		evidence.text="IJZERTIJD    /    DE VEENSTROOK"
		topic.text="De doorgang"
		intro.text="Ten westen van Urk scheidt een strook veen twee meren. Rond 400 v.Chr. ontstaat er een doorgang. Waar kan het water nu naartoe?"
	else:
		evidence.text="HET MERENGEBIED    /    AFVOER"
		topic.text="Een weg naar het noorden"
		intro.text="Door de nieuwe verbinding kon ook water uit het zuidelijke meer via het noordelijke meer naar de Waddenzee stromen."
	if field.area=="urk":
		topic.text="Veen op keileem"
		intro.text="Het landijs liet hier een hoogte van keileem achter. Op delen van die hoogte kon veen groeien. De keileem bleef eronder liggen."
	elif field.area=="sch":
		topic.text="Het latere Schokland"
		intro.text="De plek van Schokland lag midden in het veen. Kies Regio en volg het land tussen Schokland en Urk."
	elif field.area=="kuin":
		topic.text="Bij het latere Kuinre"
		intro.text="Vergelijk deze kant van het veengebied met de meren ten westen van Urk. Waar zie je grote watervlakken?"
	key_box.show()
	for i in [2,3]:key_box.get_child(i).hide()
	_fit_caption()
