extends "res://scripts/landschap_05N.gd"

const PLAY_ROADS:=280004
const ROAD_MARKS:={280009:[1954.,"1954 · Domineesweg"],280005:[1959.85,"1959 · Urkerbos"],280006:[1962.,"1962 · Staartweg en Vormtweg"],
	280007:[1970.+195./365.,"1970 · Over de Ketelbrug naar Urk"],280008:[1972.+335./366.,"1972 · A6 naar Emmeloord"],
	280010:[1996.,"1996 · Urk aan de bosrand"]}
const ROAD_YEARS:=[[0.,1946.],[6.,1948.5],[14.,1954.],[27.,1960.],[33.,1963.],[41.,1968.],
	[51.,1970.65],[61.,1973.],[67.,1976.],[81.,2000.]]
const ROAD_FINISH:=[[81.,REGIONAL_CLOCK],[82.,URK_CLOCK],[94.,TODAY_CLOCK]]
var roads_button:Button
var _roads_key:=false

func _make_board()->WorksMap:return preload("res://scripts/board_05O.gd").new()

func _add_works_periods(index:int)->void:
	super._add_works_periods(index)
	if index==10:
		book.add_item("Speel wegen en bos af",PLAY_ROADS)
		for id in ROAD_MARKS:book.add_item(ROAD_MARKS[id][1],id)

func _create_map()->void:
	super._create_map()
	if not board.view_ready:return
	roads_button=_button(board,"Wegen",80,true)
	roads_button.position=Vector2(126.,499.)
	roads_button.pressed.connect(_toggle_roads)
	roads_button.hide()

func _toggle_roads()->void:
	_focus_work("urk" if board.mode=="routes" else "routes")

func _book_date(index:int)->void:
	var id:=book.get_item_id(index)
	if id==PLAY_ROADS or id in ROAD_MARKS:
		book.select(0)
		_open_routes(1946. if id==PLAY_ROADS else ROAD_MARKS[id][0],id==PLAY_ROADS)
		return
	super._book_date(index)

func _open_routes(t:float,autoplay:bool)->void:
	var above:bool=board.overhead if board.visible else field.top>.5
	_wait_for_region=false
	overview_requested=false
	_hide_references()
	pick_year(t)
	board.set_camera("routes",above,0.)
	_refresh_camera()
	_feedback()
	if autoplay:_play()

func _outside_route()->bool:
	return (board.mode=="routes" and selected_date<1946.) or super._outside_route()

# The engineering clock has pauses at individual construction dates.
# Preserve the corresponding year when the camera leaves a bridge.
func _road_clock(s:float)->float:
	if s>=81.:return _between(ROAD_FINISH,s)
	return _between(clock_knots,_between(ROAD_YEARS,s),1)

func _road_seconds(clock:float)->float:
	if clock>=REGIONAL_CLOCK:return _between(ROAD_FINISH,clock,1)
	return _between(ROAD_YEARS,_between(clock_knots,clock),1)

func _work_step(delta:float)->float:
	if board.mode=="routes":return _road_clock(_road_seconds(work_clock)+minf(.25,delta))-work_clock
	return super._work_step(delta)

func _sync_island_seek()->void:
	super._sync_island_seek()
	if not is_instance_valid(roads_button):return
	var roads:bool=board.mode=="routes"
	roads_button.visible=selected_date>=1946.
	roads_button.set_pressed_no_signal(roads)
	roads_button.tooltip_text="Terug naar Urk" if roads else "Volg de aanleg van de wegen en het Urkerbos."
	if roads:
		seek.get_parent().get_child(0).text="1946"
		seek.tooltip_text="Van de eerste polderwegen naar de A6 en het Urkerbos van nu."
		seek.set_value_no_signal(_road_seconds(work_clock)*seek.max_value/94.)

func _seek_works(value:float)->void:
	if board.mode!="routes":
		super._seek_works(value)
		return
	_pause()
	stop_at=-1.
	work_clock=_road_clock(value*94./seek.max_value)
	_drive_works()

func _drive_works()->void:
	super._drive_works()
	if board.visible and board.mode=="routes":_sync_island_seek()

func _update_guide(enabled:bool)->void:
	if board.visible and board.mode=="routes":
		if _roads_key:return
		_roads_key=true
		for i in 4:
			guide.get_child(i*2).color=Color(["#d1a15a","#655d51","#315e37","#2e424b"][i])
			guide.get_child(i*2+1).text=["In aanleg","Weg","Bos","Snelweg"][i]
		return
	if _roads_key:
		_roads_key=false
		_island_key=true
		if _near_island():_island_key=false
	super._update_guide(enabled)

func _road_story(t:float)->Array:
	if t<1950.:return ["NOORDOOSTPOLDER","Een weg naar Emmeloord","De Urkerweg volgt de Urkervaart. Vanaf 1948 kun je over deze weg van het voormalige eiland naar Emmeloord rijden."]
	if t<1954.2:return ["URK","Langs de sluis","Volg de weg vanaf het dorp over de Urkersluis. Aan de zuidkant van de vaart buigt de Domineesweg af naar het oosten, richting Nagele."]
	if t<1958.:return ["URK","Een bos op de zeebodem","Ten noorden van Urk planten mensen een bos. Langs de dijk liggen stenen die het landijs hier ooit achterliet. Daar blijft een stuk grond open."]
	if t<1963.5:return ["URK","Door het jonge bos","De Staartweg loopt langs de zuidrand van het Urkerbos. Volg de bocht van de Vormtweg door het bos. Waar komen beide wegen bij elkaar?"]
	if t<1970.+195./365.:return ["KETELMEER","Van oever naar oever","Aan weerszijden van het Ketelmeer komen wegen naar de nieuwe brug. Zoek de plek waar de weg vanaf de noordelijke oever de Domineesweg bereikt."]
	if t<1972.+335./366.:return ["KETELMEER","Over de Ketelbrug","Vanaf 15 juli 1970 kun je over de Ketelbrug naar Urk. Bij de Domineesweg moet het verkeer nog van de snelweg af."]
	if t<1980.:return ["NOORDOOSTPOLDER","Verder naar het noorden","In december 1972 gaat het wegvak naar Emmeloord open. Later loopt de weg ook langs de oostkant van de stad naar de Muntweg."]
	if t>=1986. and board.present_position<.48:return ["URK","Het bos groeit mee","De bomen zijn nu een stuk hoger. Volg de Vormtweg door het bos naar de Staartweg. Aan welke kant van die weg bouwen de mensen huizen?"]
	return ["URK","Tussen bos en water","De huizen van Urk komen steeds dichter bij het bos te staan. Kun je de oude dorpskern bij de haven nog herkennen?"]

func _feedback()->void:
	super._feedback()
	if not unified or not canvas.visible or not board.visible or not board.view_ready or board.mode!="routes":return
	interface.date_label.text=str(floori(selected_date))
	if board.present_position>.10:interface.date_label.text="2000 – nu"
	if selected_date==MODERN_DATE:
		interface.date_label.text="Heden"
		quick[2027].set_pressed_no_signal(true)
		quick[2000].set_pressed_no_signal(false)
	_show_story(_road_story(selected_date))
