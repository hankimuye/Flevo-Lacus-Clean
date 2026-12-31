extends "res://scripts/landschap_05O.gd"
## Long local tour and three slower visits on the regional journey.
const PLAY_TOUR:=280011
const RouteTime=preload("res://scripts/reis_05P.gd")
var tour_time:=RouteTime.new()
var tour_button:Button
var _tour_legend:=""
var _tour_text:=false

func _make_board()->WorksMap:return preload("res://scripts/board_05P.gd").new()

func _create_map()->void:
	super._create_map()
	if not board.view_ready:return
	tour_time.setup(self)
	# Put the new entry above the chronological list without renumbering
	# any chapter, date or shortcut. The original items are plain text.
	book.add_item("",PLAY_TOUR)
	for i in range(book.item_count-1,1,-1):
		book.set_item_text(i,book.get_item_text(i-1))
		book.set_item_id(i,book.get_item_id(i-1))
	book.set_item_text(1,"Speel Urk van 1832 tot nu af")
	book.set_item_id(1,PLAY_TOUR)
	back_1850.custom_minimum_size.x=65.
	back_1850.size.x=65.
	back_1850.text="1850"
	island_button.text="Dorpsgroei"
	island_button.position.x=70.
	island_button.custom_minimum_size.x=98.
	island_button.size.x=98.
	tour_button=_button(rail,"Reis",70,true)
	tour_button.position=Vector2(173.,466.)
	tour_button.pressed.connect(_join_tour)
	tour_button.hide()

func _set_works(on:bool)->void:
	super._set_works(on)
	if is_instance_valid(tour_button):tour_button.visible=on

func _book_date(index:int)->void:
	if book.get_item_id(index)==PLAY_TOUR:
		book.select(0)
		_start_tour()
		return
	board.touring=false
	super._book_date(index)

func _open_urk(t:float,detail:bool)->void:
	board.touring=false
	super._open_urk(t,detail)

func _start_tour()->void:
	_open_urk(FIRST_YEAR,false)
	board.touring=true
	stop_at=-1.
	_feedback()
	_play()

func _join_tour()->void:
	if work_clock>=TODAY_CLOCK:
		_start_tour()
		return
	stop_at=-1.
	board.touring=not board.touring or board.port_only
	board.port_only=false
	# Clicking the same camera preset normally means a change of tilt.
	# Here the geographical goal can be different even in Urk.
	board.set_camera("urk",board.overhead,2.25)
	board._tilt_only=false
	_feedback()

func _focus_work(key:String)->void:
	var leaving:bool=board.touring
	board.touring=false
	super._focus_work(key)
	if leaving:board._tilt_only=false

func _play()->void:
	if board.visible and board.touring and not work_playing and work_clock>=TODAY_CLOCK:
		_start_tour()
		return
	super._play()

func _local_seconds(clock:float)->float:
	if board.touring and clock>47.:return tour_time.seconds(self,clock)
	return super._local_seconds(clock)

func _local_clock(seconds:float)->float:
	if board.touring and seconds>RouteTime.START:return tour_time.clock(self,seconds)
	return super._local_clock(seconds)

func _work_step(delta:float)->float:
	if board.mode=="follow":
		var step:=tour_time.regional_step(self,minf(delta,.25))
		if step>=0.:return step
	return super._work_step(delta)

func _seek_works(value:float)->void:
	# Leave the engineering offsets intact. Positions left of zero are
	# the extra 34 seconds of travel between the harbour and the dikes.
	if board.mode=="follow" and value<0.:
		_pause()
		stop_at=-1.
		var year_here:=maxf(START_ISLAND,_between(RouteTime.PORT,value+RouteTime.PORT[-1][0]))
		work_clock=_between(clock_knots,year_here,1)
		_drive_works()
		_sync_island_seek()
		return
	if not board.touring:
		super._seek_works(value)
		return
	_pause()
	stop_at=-1.
	work_clock=_local_clock(value*RouteTime.LENGTH/seek.max_value)
	_drive_works()

func _sync_island_seek()->void:
	super._sync_island_seek()
	if not is_instance_valid(tour_button):return
	var regional:bool=board.mode=="follow"
	var first:float=-RouteTime.PORT[-1][0] if regional else 0.
	if seek.min_value!=first:
		# A change of domain must not generate a second seek.
		seek.set_block_signals(true)
		seek.min_value=first
		seek.set_block_signals(false)
	if regional:
		seek.get_parent().get_child(0).text="1850"
		seek.tooltip_text="Volg de havens van Urk, de Zuiderzeewerken en de terugkeer naar het dorp."
		if work_clock<3.6:seek.set_value_no_signal(first+_between(RouteTime.PORT,selected_date,1))
	tour_button.set_pressed_no_signal(board.touring)
	tour_button.tooltip_text="Volg vanaf dit jaar de reis langs het dorp, de polder, de brug en het bos."
	if work_clock>=TODAY_CLOCK:tour_button.tooltip_text="Speel de reis opnieuw af vanaf 1832."
	if not board.touring:return
	tour_button.tooltip_text="Volg vanaf hier alleen het dorp." if work_clock<TODAY_CLOCK else "Speel de reis opnieuw af vanaf 1832."
	lenses.urk.set_pressed_no_signal(false)
	seek.tooltip_text="Volg Urk van de eerste kadastrale kaart tot nu."
	seek.set_value_no_signal(clampf(_local_seconds(work_clock)*seek.max_value/RouteTime.LENGTH,0.,seek.max_value))

func _refresh_camera()->void:
	super._refresh_camera()
	if is_instance_valid(tour_button) and board.touring:lenses.urk.set_pressed_no_signal(false)

func _subject()->String:
	var t:=selected_date
	if board.mode=="follow":
		if t>=1850. and t<1927.:return "port"
		if t>=1958. and t<1965.:return "roads"
		if t>=1970.88 and t<1973.65:return "roads"
		if t>=1973.65 and t<board.dates[16]-.0000001:return "houtrib"
	if not board.touring:return ""
	if t<1937.:return "village"
	if board.port_only:return ""
	if t>=1946. and t<1966.4:return "roads"
	if t>=1966.4 and t<1970.69:return "bridge"
	if t>=1970.69 and t<1977.6:return "roads"
	if t>=1977.6 and t<1986.:return "quay"
	if t>=1986. and board.present_position<.48:return "roads"
	if board.present_position>=.48:return "today"
	return ""

func _update_guide(enabled:bool)->void:
	var section:=_subject() if board.visible else ""
	# The dike uses the regional legend.
	if section=="houtrib":section=""
	if section==_tour_legend and section!="":return
	if section=="":
		if _tour_legend!="":
			_tour_legend=""
			_section=-1
			_island_key=false
			_recent_guide=false
			recent_key=false
			bridge_guide=not enabled
			_roads_key=false
		super._update_guide(enabled)
		return
	_tour_legend=section
	var colors:=["#d1a15a","#655d51","#315e37","#2e424b"]
	var labels:=["In aanleg","Weg","Bos","Snelweg"]
	if section=="village":
		colors=["#dcc48b","#b56946","#50745b","#477e99"]
		labels=["Kade","Bebouwing","Hoge grond","Water"]
	elif section=="port" or section=="quay":
		colors=["#dcc48b","#fff6af","#b56946","#477e99"]
		labels=["Kade","Aanleg","Bebouwing","Water"]
	elif section=="bridge":
		colors=["#dcc48b","#e7e1ce","#3b5159","#d97847"]
		labels=["Oprit","Beton","Rijbaan","Brugklep"]
	elif section=="today":
		colors=["#477e99","#b56946","#315e37","#9eae61"]
		labels=["Water","Bebouwing","Bos","Polder"]
	for i in 4:
		guide.get_child(i*2).color=Color(colors[i])
		guide.get_child(i*2+1).text=labels[i]

func _bridge_visit(t:float)->Array:
	if t<S.PIERS:return ["KETELMEER","Twee oevers","Vanaf beide oevers komen de opritten het meer in. Kijk hoeveel water er tussen de twee uiteinden overblijft."]
	if t<1968.9:return ["KETELMEER","Pijlers in het meer","Eerst bouwen de arbeiders de pijlers van de Ketelbrug. Daarop komen de delen van het wegdek te rusten."]
	if t<S.FROST:return ["KETELMEER","In evenwicht","Aan beide kanten van een pijler komt tegelijk een stuk van de rijbaan te liggen. Zo blijft het brugdek tijdens de bouw in evenwicht."]
	if t<S.THAW:return ["KETELMEER","IJs op het meer","De vorst legt de bouw stil. De drijvende kraan kan door het ijs de brug niet bereiken."]
	if t<S.K_OPEN-.000001:return ["KETELMEER","Ruimte voor schepen","De twee brugkleppen liggen naast elkaar bij de zuidelijke oever. Als ze omhooggaan, kunnen ook hoge schepen passeren."]
	if not board.bridges.open_for_traffic:return ["KETELMEER","De brug gaat open","De brugkleppen zakken. Zodra ze aansluiten op het vaste wegdek, kan het verkeer de overkant bereiken."]
	return ["KETELMEER","Naar de overkant","Vanaf 15 juli 1970 kun je van Oostelijk Flevoland naar de Noordoostpolder rijden. De weg naar Urk loopt via de Domineesweg."]

func _feedback()->void:
	if _tour_text and (not board.visible or _subject()==""):
		# Some older chapters cache the caption by stage number. Invalidate
		# it on departure even if the underlying regional stage is unchanged.
		_tour_text=false
		_section=-1
		story=""
	super._feedback()
	if not unified or not canvas.visible or not board.visible or not board.view_ready:return
	var section:=_subject()
	if section=="":return
	_tour_text=true
	var t:=selected_date
	var stamp:=str(floori(t))
	var copy:Array
	match section:
		"village":
			if t>=1934.5:copy=["URK","De Werkhaven","Aan de oostkant van de haven komt een nieuw bekken. Hier meren straks schepen aan met materiaal voor de polderdijken."]
			else:copy=_island_story(t)
		"port":
			if t<1854.:copy=["ZUIDERZEE","Naar het eiland","Urk en Schokland liggen nog in open water. Op Urk staan de huizen dicht bij elkaar op de bult. Aan de zuidkant van het dorp ligt de haven."]
			elif t<1910.:copy=_island_story(t)
			else:copy=["ZUIDERZEE","Van eiland naar zee","Vanaf de haven van Urk kijk je uit over de Zuiderzee. Volg het water naar het noorden. Daar gaan arbeiders straks de Afsluitdijk bouwen."]
		"houtrib":
			stamp+="   ·   aanleg Houtribdijk"
			copy=["IJSSELMEER","De Houtribdijk","Tussen Enkhuizen en Lelystad groeit de dijk het water in. Door de opening kunnen schepen voorlopig nog van de ene kant naar de andere varen."]
		"bridge":
			if absf(t-S.K_OPEN)<.000001:stamp="15 juli 1970"
			elif t>=S.FROST and t<S.THAW:stamp="Winter 1969–1970"
			copy=_bridge_visit(t)
		"quay":
			if t<1981.:copy=["URK","Tussen twee havens","De strook land tussen de Nieuwe Haven en de Werkhaven wordt breder. Aan beide kanten kunnen schepen aanleggen."]
			else:copy=["URK","Een bredere kade","Tussen de Nieuwe Haven en de Werkhaven is meer ruimte voor bedrijven. Kijk langs de kade naar de doorgang voor de schepen."]
		"today":copy=["URK","Tussen bos en water","Vanaf de haven loopt het dorp nu door tot aan de bosrand. De Bult bij de vuurtoren steekt nog steeds boven de vlakke polder uit."]
		_:copy=_road_story(t)
	if t==MODERN_DATE:stamp="Heden"
	elif board.present_position>.1:stamp="2000 – nu"
	interface.date_label.text=stamp
	_show_story(copy)
