extends "res://scripts/landschap_05R.gd"
func _new_field():return preload("res://scripts/flight_05S.gd").new()
func _ready()->void:
	super._ready()
	if unified and board.attached:
		board.surface.set_shader_parameter("valley_shading",true)

# Optional 100-second journey. Display time addresses the original dated
# frames, including the 05E camera flight. No new shoreline observations.
const PLAY_VALLEY:=280013
const VALLEY_TIMES:=[[0.,-9050.],[10.,-8999.],[45.,-5499.],[65.,-3849.],[80.,-2749.],[100.,-1499.]]
var valley_clock:=-1.
var chapter_times:=VALLEY_TIMES

func _add_prehistory()->void:
	book.add_item("Speel de reis van dal naar meren af",PLAY_VALLEY)
	super._add_prehistory()

func _book_date(index:int)->void:
	if book.get_item_id(index)!=PLAY_VALLEY:
		super._book_date(index)
		return
	_begin_chapter(VALLEY_TIMES)

# Chapters share the master clock, pause behaviour and navigation.
func _begin_chapter(points:Array)->void:
	chapter_times=points
	book.select(0)
	var above:bool=board.overhead if board.visible else field.top>.5
	overview_requested=false
	lock_target=0.
	field.regional.lock_amount=0.
	steady_view.set_pressed_no_signal(false)
	pick_year(chapter_times[0][1])
	field.move_to("region","top" if above else "tilt",0.)
	valley_clock=0.
	_play()

func _present_date()->void:
	if not self_driven:valley_clock=-1.
	super._present_date()

func _next_counter(delta:float)->float:
	if valley_clock<0.:return super._next_counter(delta)
	valley_clock=minf(chapter_times[-1][0],valley_clock+clampf(delta,0.,.25))
	return _between(chapter_times,valley_clock)

func _process(delta:float)->void:
	super._process(delta)
	if valley_clock>=chapter_times[-1][0]:
		valley_clock=-1.
		_pause()

func _early_caption(t:int)->void:
	super._early_caption(t)
	if t< -8999 or t> -1499 or field.area!="region" or _study_weight()>=.50:return
	if t< -7899:
		_show_story(["VROEG HOLOCEEN","Het dal van de Oer-Vecht","Zoek Urk bij de paarse hoogte. Ten zuiden ervan ligt een breed, bruin rivierdal. Volg het dal naar het westen."])
	elif t< -6550:
		_show_story(["VROEG HOLOCEEN","De zee komt dichterbij","Na de laatste ijstijd smolt veel landijs en steeg de zeespiegel. Vanuit het westen bereikte het water de lage delen van het dal."])
	elif t< -5499:
		_show_story(["VROEG HOLOCEEN","Hoe ontstaat veen?","Ook verder landinwaarts steeg het grondwater. In de natte bodem vergingen plantenresten maar langzaam. Zo groeide er veen."])
	elif t< -3849:
		_show_story(["HET DAL VAN DE OER-VECHT","Het getij trekt landinwaarts","Rond 5.500 v.Chr. lagen er in het dal wadden en geulen. Volg het donkergroene veen ten noordwesten van Urk. Wat komt ervoor in de plaats?"])
	elif t< -3360:
		_show_story(["NIEUWE STEENTIJD","Water over het veen","Ten noordwesten van Urk strekt het wad zich nu uit over een deel van het vroegere veen. Bij eb vallen de platen droog."])
	elif t< -2749:
		_show_story(["NIEUWE STEENTIJD","Geulen slibben dicht","De zee en de rivieren voerden zand en klei aan. Geulen werden ondieper en planten kregen op steeds meer plekken voet aan de grond."])
	elif t< -2250:
		_show_story(["NIEUWE STEENTIJD","Veen tussen de meren","Zoek het donkergroen ten zuidwesten van Urk. Rond 2.750 v.Chr. lag hier veen op de plek van het vroegere wad. Wat komt er daarna?"])
	elif t< -1499:
		_show_story(["BRONSTIJD","De meren groeien","Het meer ten zuiden van Urk breidt zich uit. Golven kunnen stukken veen van de oevers losmaken. Blijft er tussen de meren nog land over?"])
	else:
		_show_story(["BRONSTIJD    /    VEENLAND","Twee meren","Ten zuidwesten van Urk ligt nu een meer. Ten noordwesten ligt weer veen. Volg de strook land die de twee meren nog van elkaar scheidt."])
