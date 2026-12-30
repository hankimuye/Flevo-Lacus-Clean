extends "res://scripts/landschap_05M.gd"
## The Urk route has its own lead-in. The shared engineering clock still
## starts at 1850, including all original pauses at dikes and bridges.
const FIRST_YEAR:=1832.
const LEAD:=-10.
const TRAVEL:=140.
const PICKS:={1832:"Urk op de minuutkaart",1856:"Westhaven",1903:"Nieuwe Haven",1936:"Werkhaven",1983:"Havens van Urk"}
var local_knots:Array=[]
var polder_steps:Array=[]
var harbour_button:Button
var standard_seek_tip:String

func _make_board()->WorksMap:return preload("res://scripts/board_05N.gd").new()

func _add_works_periods(index:int)->void:
	if index==10:book.add_item("1832 · "+PICKS[1832],1832)
	super._add_works_periods(index)
	if index==10:
		for y in [1856,1903,1936,1983]:book.add_item(str(y)+" · "+PICKS[y],y)

func _create_map()->void:
	super._create_map()
	if not board.view_ready:return
	standard_seek_tip=seek.tooltip_text
	island_button.tooltip_text="Volg vanaf 1832 de groei van het dorp en de aanleg van de havens."
	island_start.tooltip_text=island_button.tooltip_text
	harbour_button=_button(board,"Haven",106,true)
	harbour_button.position=Vector2(14,499)
	harbour_button.tooltip_text="Bekijk de havens van dichtbij. Klik nog eens om het dorp te volgen."
	harbour_button.pressed.connect(_toggle_port)
	# local seconds -> master clock. The inverse drives the local scrubber.
	local_knots=[[0.,LEAD],[10.,_between(clock_knots,START_ISLAND,1)]]
	# A short approach leaves time to see each new basin take shape.
	for pair in [[14.,1856.40],[16.,1856.82],[21.,1877.],[23.,1878.],
			[30.5,1902.],[33.,1903.],[42.,1927.],[46.,1935.],[48.,1936.],[51.,1937.]]:
		local_knots.append([pair[0],_between(clock_knots,pair[1],1)])
	polder_steps=[[85.,board.dates[8]],[101.,1970.],[103.,1971.],[108.5,1980.],[110.5,1981.],[124.,2000.]]
	for pair in ISLAND_STEPS:
		if pair[0]>16.:local_knots.append([pair[0]+35.,pair[1]])

func _book_date(index:int)->void:
	var id:=book.get_item_id(index)
	if id in PICKS:
		book.select(0)
		_open_urk(1856.83 if id==1856 else (1936.98 if id==1936 else float(id)),id!=1832)
		return
	super._book_date(index)

func _show_island(play_route:bool=true)->void:
	_open_urk(FIRST_YEAR if play_route else 1924.,false)
	if play_route:_play()

func _open_urk(t:float,detail:bool)->void:
	var above:bool=board.overhead if board.visible else field.top>.5
	_wait_for_region=false
	overview_requested=false
	_hide_references()
	pick_year(maxf(t,START_ISLAND))
	board.port_only=detail
	board.set_camera("urk",above,0.)
	if t<START_ISLAND:
		work_clock=_local_clock((t-FIRST_YEAR)*10./18.)
		_drive_works()
	_refresh_camera()
	_feedback()

func _toggle_port()->void:
	var detail:bool=not (board.mode=="urk" and board.port_only)
	board.port_only=detail
	stop_at=-1.
	board.set_camera("urk",board.overhead,1.65)
	_feedback()

func _focus_work(key:String)->void:
	if board.visible and work_clock<0. and key=="follow":
		var t:=selected_date
		var above:bool=board.overhead
		pick_year(t)
		field.move_to("region","top" if above else "tilt",0.)
		_feedback()
		return
	if board.visible and work_clock<=0. and key!="urk":
		# Leaving the local lead-in returns to the first common map.
		_pause()
		work_clock=_between(clock_knots,START_ISLAND,1)
		_drive_works()
	if board.visible:board.port_only=false
	super._focus_work(key)

func _local_clock(seconds:float)->float:
	if seconds<=85.:return _between(local_knots,seconds)
	if seconds<=124.:
		var t:=_between(polder_steps,seconds)
		return maxf(47.,_between(clock_knots,t,1))
	return _between(AFTER_WAR,seconds-45.)

func _local_seconds(clock:float)->float:
	if clock<=47.:return _between(local_knots,clock,1)
	if clock<REGIONAL_CLOCK:
		return _between(polder_steps,_between(clock_knots,clock),1)
	return _between(AFTER_WAR,clock,1)+45.

func _sync_island_seek()->void:
	if local_knots.is_empty():return
	var local:bool=board.mode=="urk"
	seek.get_parent().get_child(0).text="1832" if local else "1927"
	seek.tooltip_text="Van het dorp in 1832 naar de havens en de wijken van nu." if local else standard_seek_tip
	var val:=_local_seconds(work_clock)*seek.max_value/TRAVEL if local else work_clock-3.6
	seek.set_value_no_signal(clampf(val,0.,seek.max_value))
	harbour_button.set_pressed_no_signal(local and board.port_only)
	harbour_button.text="Terug" if local and board.port_only else ("Dichterbij" if selected_date==MODERN_DATE else "Haven")

func _seek_works(value:float)->void:
	if board.mode!="urk":
		super._seek_works(value)
		return
	_pause()
	stop_at=-1.
	work_clock=_local_clock(value*TRAVEL/seek.max_value)
	_drive_works()

func _drive_works()->void:
	if board.mode!="urk" or work_clock>=_between(clock_knots,START_ISLAND,1):
		super._drive_works()
		return
	# Hold the hidden 1850 regional engineering grid at its origin. No
	# modern work is dated earlier just to obtain an island background.
	if regional_position!=position_for_date(START_ISLAND):
		self_driven=true
		apply_date(START_ISLAND)
		self_driven=false
	selected_date=lerpf(FIRST_YEAR,1850.,_local_seconds(work_clock)/10.)
	var i:=_shore_stage(selected_date)
	var a:float=timeline_stages[i].date
	var b:float=timeline_stages[i+1].date
	interface.slider.set_value_no_signal(ICE_OFFSET+EARLY_OFFSET+i+inverse_lerp(a,b,selected_date))
	board.display(selected_date,Vector2.ZERO,Vector2.ZERO)
	_feedback()

func _show_original()->void:
	if board.visible and work_clock<0.:pick_year(selected_date)
	super._show_original()

func _island_story(t:float)->Array:
	if t<1856.:
		return ["URK","Dorp op de bult","De huizen staan in groepjes op de hoge grond. Aan de zuidkant ligt de eerste haven. Hoeveel open ruimte zie je tussen het dorp en de kade?"]
	if t<1903.:
		return ["URK","Naar de haven","Aan de westkant komt er een haven bij. Tussen de oude dorpskern en het water komen rijen huizen te staan. Langs de kade wordt het drukker."]
	if t<1914.:
		return ["URK","De Nieuwe Haven","Voor de Oosthaven ligt nu een nieuw havenbekken. Volg vanaf het water de doorgang naar de twee oudere havens."]
	if t>=1936. and t<1937.:
		return ["URK","De Werkhaven","Aan de oostkant begint de aanleg van de Werkhaven. Hier komen schepen met materiaal voor de bouw van de polderdijken."]
	if t>=1971. and t<1990.:
		return ["URK","Ruimte aan de kade","Tussen de Nieuwe Haven en de Werkhaven komt er ruimte bij voor bedrijven. Volg de kade van het dorp naar het uiteinde van het haventerrein."]
	return super._island_story(t)
