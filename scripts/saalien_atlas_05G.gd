extends "res://scripts/weichsel_atlas_05F.gd"
## One regional scene from the start of the atlas. Slider positions 1..3
## retain the original relative episode clock, independent of calendar time.
const Saal=preload("res://scripts/saalien_region_05G.gd")
const PHASES:={"advance":[.30,"Opmars",270030],"peak":[.50,"Grootste ijsdek",270050],
	"till":[.80,"Keileembult",270080],"retreat":[.89,"Terugtocht",270089]}
const SAAL_KEYS:=[-199999,-188050,-130050]
var saal_row:=false
var stage_buttons:Dictionary={}

func _opening_year()->int:return -199999
func _new_field():return preload("res://scripts/saalien_flight_05G.gd").new()
func _year_keys()->Array:return SAAL_KEYS.slice(0,2)+super._year_keys()
func _early_keys()->Array:return SAAL_KEYS.slice(0,2)+super._early_keys()
func _visible_keys()->Array:return SAAL_KEYS if saal_row else super._visible_keys()

func _add_saalien_periods()->void:
	book.add_item("Saalien · de ijsrand bij Urk",270070)
	book.add_item("Saalien · vorming van de keileembult",270080)
	_add_retreat_periods()
	super._add_saalien_periods()

func _add_retreat_periods()->void:
	book.add_item("Saalien · het ijs trekt weg",270089)

func _book_date(i:int)->void:
	var id:=book.get_item_id(i)
	if id in [270070,270080,270089]:
		book.select(0)
		_go_stage((id-270000)/100.)
		return
	super._book_date(i)

func _create_map()->void:
	super._create_map()
	book.set_item_text(book.get_item_index(2),"Saalien · grootste ijsuitbreiding")
	var row:Control=dates[-199999].get_parent()
	var next:int=dates[-188050].get_index()+1
	for key in PHASES:
		var info:Array=PHASES[key]
		var b:=_button(row,info[1],88,true)
		b.pressed.connect(_go_stage.bind(info[0]))
		b.tooltip_text="Saalien · "+info[1]
		b.hide()
		row.move_child(b,next)
		stage_buttons[key]=b
		next+=1
	dates[-199999].tooltip_text="Begin van de kaart · ongeveer 202.000 jaar vóór 1950"
	dates[-188050].tooltip_text="Ongeveer 190.000 jaar vóór 1950 · hierna volgt de ijsbeweging zonder jaartallen."

func _go_stage(p:float)->void:
	_pause()
	delay=0.
	overview_requested=false
	dragging=false
	has_pending=false
	pending_episode=-1.
	pending_full_position=-1.
	flight_seek=-1.
	if field.shown_source!="model":compare("model")
	_select_episode(p)

func _select_episode(p:float)->void:
	# The original episode itself supplies the reference for the Atlas button.
	atlas_stale=false
	super._select_episode(p)

func _present_date()->void:
	super._present_date()
	if episode_active and not board.visible and canvas.visible:
		field.regional.set_stage(episode.progress)
		field.draw_frame()
		_feedback()

func _next_counter(delta:float)->float:
	if counter<Saal.LAST_MODEL:return minf(Saal.LAST_MODEL,counter+minf(delta,.25)*950.)
	return super._next_counter(delta)

func _episode_step(p:float,delta:float)->float:
	return p+minf(delta,.25)/78.

func _process(delta:float)->void:
	# Advance the existing non-calendar clock only while the regional
	# playback owns the view. Scrubbing and keyboard input take precedence.
	if unified and canvas.visible and moving_time and not has_pending and not board.visible and (episode_active or selected_date==Saal.LAST_MODEL):
		var p:float=episode.progress if episode_active else 0.
		p=_episode_step(p,delta)
		self_driven=true
		if p>=1.:
			episode_active=false
			episode.hide()
			source_button.hide()
			counter=Saal.MODEL_START
			apply_date(counter)
		else:
			_select_episode(p)
		self_driven=false
		return
	super._process(delta)

func _feedback()->void:
	if not unified or not canvas.visible:return
	var previous:=saal_row
	saal_row=not board.visible and selected_date<Saal.MODEL_START
	if previous!=saal_row:panel_mode=-1
	super._feedback()
	if not is_instance_valid(ice_key):return
	for key in stage_buttons:
		var b:Button=stage_buttons[key]
		b.visible=saal_row
		b.set_pressed_no_signal(episode_active and is_equal_approx(episode.progress,PHASES[key][0]))
	if previous!=saal_row and model_row:
		for y in _visible_keys():
			dates[y].text=DutchDates.grouped(200000 if y==-199999 else -y)+" v.Chr."
	# The water swatch becomes the relief key only during the close view.
	var close:bool=saal_row and episode_active and field.regional.focus>.67
	ice_key.get_child(4).color=Color("#8b7689" if close else "#477e99")
	ice_key.get_child(5).text="Opgestuwde grond" if close else "Water"
	if not saal_row:return
	if close:
		ruler.hide()
		# Keep the teaching view clear of distant construction shortcuts.
		shortcuts.hide()
	coast_button.text="Kust van nu" if not close else "Kust buiten beeld"
	if not close and episode_active and field.regional.focus>.20:ruler.hide()

func _early_caption(t:int)->void:
	if t>=Saal.MODEL_START:
		if is_instance_valid(coast_button):coast_button.text="Kust van nu"
		super._early_caption(t)
		return
	evidence.text="SAALIEN"
	if not episode_active:
		var value:=200000 if t==Saal.BEGIN else 50*roundi(-t/50.)
		interface.date_label.text="ca. "+DutchDates.grouped(value)+" v.Chr."
		topic.text="Vóór de Urker bult"
		intro.text="In het Saalien stroomt landijs vanuit Scandinavië naar het zuiden. De ijskap zal tot ver voorbij de plek van het huidige Urk komen."
		if t> -194050:
			topic.text="Een wisselend klimaat"
			intro.text="In een ijstijd wisselen warmere en koudere perioden elkaar af. De ijskap groeit en krimpt."
	else:
		var p:float=episode.progress
		if p<.32:
			interface.date_label.text="Saalien  ·  opmars"
			topic.text="IJs uit het noorden"
			intro.text="Landijs stroomt langzaam naar het zuiden. Het neemt stenen mee uit Scandinavië en schuurt onderweg ook hier grond los."
		elif p<.45:
			interface.date_label.text="Saalien  ·  landijs"
			topic.text="Onder het ijs"
			intro.text="Een morene bestaat uit grond en stenen die het ijs heeft meegevoerd en achtergelaten. Onder het ijs vormt zich een grondmorene van keileem, een mengsel van klei, zand, grind en stenen."
		elif p<=.54:
			interface.date_label.text="Saalien  ·  grootste ijsdek"
			topic.text="Tot voorbij Urk"
			intro.text="De ijskap reikte tot in Midden-Nederland. De plek waar nu Urk ligt, lag toen onder een dikke laag ijs."
		elif p<.70:
			interface.date_label.text="Saalien  ·  terugtocht"
			topic.text="De rand komt terug"
			intro.text="Aan de voorkant smelt meer ijs dan er van achteren bijkomt. De ijsrand schuift terug naar het noorden. We volgen de rand tot bij Urk."
		elif p<=.80:
			interface.date_label.text="Saalien  ·  opstuwing"
			topic.text="De Urker bult"
			intro.text="De ijsrand blijft een tijd op zijn plaats. Toch stroomt er van achteren ijs naar voren. Het duwt de keileem op tot een lage rug, de Bult van Urk."
		elif p<.90:
			interface.date_label.text="Saalien  ·  de bult blijft"
			topic.text="Het ijs verdwijnt"
			intro.text="Het ijs trekt verder terug. De opgestuwde grond blijft liggen. Pas veel later zal het water de hogere grond bij Urk omringen."
		else:
			interface.date_label.text="Saalien  ·  terugtocht"
			topic.text="Terug naar het noorden"
			intro.text="Als het landijs smelt, stroomt er water naar zee en stijgt de zeespiegel. Op Urk ligt nog altijd keileem uit deze ijstijd."
	key_box.show()
	_fit_caption()
