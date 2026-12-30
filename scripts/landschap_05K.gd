extends "res://scripts/landschap_05J.gd"
const IslandBoard=preload("res://scripts/board_05K.gd")
func _make_board()->WorksMap:return IslandBoard.new()

const PLAY_ISLAND:=280003
const START_ISLAND:=1850.001
# Seconds of local viewing vs the existing engineering clock. Allocate
# extra time where the regional water front passes the west of the basin.
const ISLAND_STEPS:=[[0.,0.],[9.,3.6],[13.,11.2],[16.,15.],[16.7,16.24],[18.8,17.1],[19.3,17.52],[21.9,18.4],[23.,21.],[24.3,22.4],
	[29.,34.6],[32.,37.6],[37.,41.2],[45.,43.4],[49.,45.6],[50.,47.]]
const AFTER_WAR:=[[50.,47.],[79.,REGIONAL_CLOCK],[80.,URK_CLOCK],[95.,TODAY_CLOCK]]
var island_button:Button
var island_start:Button
var _island_key:=false

func _create_map()->void:
	super._create_map()
	if not board.view_ready:return
	back_1850.text="Urk 1850"
	back_1850.custom_minimum_size.x=99.
	back_1850.size.x=99.
	island_button=_button(rail,"Groei van Urk",138)
	island_button.position=Vector2(105.,466.)
	island_button.tooltip_text="Speel de ontwikkeling van het eiland tot het Urk van nu af."
	island_button.pressed.connect(_show_island)
	island_button.hide()
	# Put the three local playback routes together on the map of 1850.
	# Keep space for both camera groups and for the historical outlines.
	shortcuts.position.x=398.
	bridge_buttons.ketel.text="Ketelbrug"
	bridge_buttons.ketel.custom_minimum_size.x=95.
	bridge_buttons.ram.text="Ramspolbrug"
	bridge_buttons.ram.custom_minimum_size.x=114.
	island_start=_button(shortcuts,"Groei van Urk",117)
	shortcuts.move_child(island_start,0)
	island_start.pressed.connect(_show_island)
	island_start.tooltip_text=island_button.tooltip_text

func _set_works(on:bool)->void:
	super._set_works(on)
	if is_instance_valid(island_button):island_button.visible=on

func _add_works_periods(index:int)->void:
	if index==10:
		book.add_item("Speel de groei van Urk af",PLAY_ISLAND)
		book.add_item("1924 · Urk als eiland",1924)
	super._add_works_periods(index)

func _book_date(index:int)->void:
	var id:=book.get_item_id(index)
	if id in [PLAY_ISLAND,1924]:
		book.select(0)
		_show_island(id==PLAY_ISLAND)
		return
	super._book_date(index)

func _show_island(play_route:bool=true)->void:
	var above:bool=board.overhead if board.visible else field.top>.5
	_wait_for_region=false
	overview_requested=false
	pick_year(START_ISLAND if play_route else 1924.)
	board.set_camera("urk",above,0.)
	_refresh_camera()
	_feedback()
	if play_route:_play()

func _local_clock(seconds:float)->float:
	if seconds<50.:
		return maxf(_between(clock_knots,START_ISLAND,1),_between(ISLAND_STEPS,seconds))
	if seconds<=79.:
		# Skip pauses for remote bridge works while retaining their dates.
		var t:=lerpf(board.dates[8],2000.,(seconds-50.)/29.)
		return maxf(47.,_between(clock_knots,t,1))
	return _between(AFTER_WAR,seconds)

func _local_seconds(clock:float)->float:
	if clock<47.:return _between(ISLAND_STEPS,clock,1)
	if clock<REGIONAL_CLOCK:
		return 50.+29.*inverse_lerp(board.dates[8],2000.,_between(clock_knots,clock))
	return _between(AFTER_WAR,clock,1)

func _work_step(delta:float)->float:
	var dt:=super._work_step(delta)
	if board.mode=="urk":
		return _local_clock(_local_seconds(work_clock)+dt)-work_clock
	if board.mode=="follow" and work_clock>=34.6 and work_clock<51.:
		# More time for both the camera journey and the moving waterline.
		if work_clock<41.2 or work_clock>=47.:return .52*dt
		return .63*dt
	return dt

func _sync_island_seek()->void:
	var local:bool=board.mode=="urk"
	var origin:Label=seek.get_parent().get_child(0)
	origin.text="1850" if local else "1927"
	var val:=_local_seconds(work_clock)*seek.max_value/95. if local else work_clock-3.6
	seek.set_value_no_signal(clampf(val,0.,seek.max_value))

func _seek_works(value:float)->void:
	if board.mode!="urk":
		super._seek_works(value)
		return
	_pause()
	stop_at=-1.
	work_clock=_local_clock(value*95./seek.max_value)
	_drive_works()

func _drive_works()->void:
	super._drive_works()
	if board.visible and board.mode=="urk":_sync_island_seek()

func _near_island()->bool:
	if not board.visible or selected_date>=2000.:return false
	return board.mode=="urk" or (board.mode=="follow" and selected_date>=1941.45 and selected_date<1943.55)

func _update_guide(enabled:bool)->void:
	if _near_island():
		if _island_key:return
		_island_key=true
		var colors:=["#ffb850","#b56946","#50745b","#9eae61"]
		var names:=["Dijk of kade","Bebouwing","Hoge grond","Polder"]
		for i in 4:
			guide.get_child(i*2).color=Color(colors[i])
			guide.get_child(i*2+1).text=names[i]
		return
	if _island_key:
		_island_key=false
		_section=-1
		bridge_guide=not enabled
		recent_key=false
		_recent_guide=false
	super._update_guide(enabled)

func _island_story(t:float)->Array:
	var d:=board.dates
	if t<1914.:
		return ["URK","Hoog en droog","De huizen staan dicht bij elkaar op de keileembult. Ten oosten van het dorp ligt laag weiland. Aan de noordoostkant loopt het eiland uit in een smalle zandwal, de Staart."]
	if t<d[4]:
		return ["URK","De bult raakt vol","Bij de vuurtoren komen steeds meer huizen te staan. Op het lage deel van het eiland kan bij storm nog water uit de Zuiderzee binnenstromen."]
	if t<1937.:
		return ["URK","Ruimte op het eiland","De Afsluitdijk houdt de zee buiten. Op de helling naar het lage deel van Urk komen Wijk 7 en Wijk 8. De polder moet dan nog worden aangelegd."]
	if t<1938.17:
		return ["URK","Aanleg van de dijken","Ten zuiden van het dorp komt een lange dijk. Verderop werken andere ploegen aan de dijk die Lemmer met Urk zal verbinden."]
	if t<d[5]:
		return ["URK","Een dijk naar Lemmer","Aan de noordkant van Urk bouwen arbeiders aan de dijk naar Lemmer. Vanuit het noorden komt het andere stuk van de dijk steeds dichterbij."]
	if t<d[6]:
		return ["URK","Urk aan de dijk","De dijk naar Lemmer is dicht. Aan de oostkant van het dorp ligt nog altijd water. Daar komt de Noordoostpolder."]
	if t<d[7]:
		return ["URK","De ring is dicht","De dijken sluiten het water ten oosten van Urk af van het IJsselmeer. Aan weerszijden van de dijk staat het water nu nog bijna even hoog."]
	if t<d[8]:
		return ["URK","Het water zakt","Gemalen pompen water uit de polder. De bodem komt stukje bij beetje boven water. Kijk naar de oostpunt van Urk. Wanneer raakt die het nieuwe land?"]
	if t<1946.:
		return ["URK","De polder valt droog","Je kunt nu vanaf Urk de polder in lopen. De Urkervaart ligt ten zuiden van het oude eiland. Aan de westkant van Urk klotsen nog steeds de golven van het IJsselmeer."]
	if t<1961.:
		return ["URK","Voorbij de oude kust","Na de oorlog komen er huizen tussen de Singel en De Akkers. Het dorp groeit over de lage kant van het eiland en de polder in. Waar liep de kust vroeger?"]
	if t<1980.:
		return ["URK","Nieuwe buurten","Aan de noordkant en langs de Staartweg komen nieuwe woonbuurten. Ten zuiden van de Urkervaart vestigen zich steeds meer bedrijven."]
	return ["URK","Van hoog naar laag","Het dorp groeit steeds verder de polder in. De oude kern bij het IJsselmeer ligt hoger dan de nieuwe wijken. Vanuit de polder is de bult nog altijd te herkennen."]

func _feedback()->void:
	super._feedback()
	if not unified or not canvas.visible or not board.visible or not board.view_ready:return
	_sync_island_seek()
	if not _near_island():return
	var t:=selected_date
	var stamp:=str(floori(t))
	if t>=1939. and t<=board.dates[8]:
		stamp=interface.date_label.text.split("   ·   ")[0]
	interface.date_label.text=stamp
	_show_story(_island_story(t))
