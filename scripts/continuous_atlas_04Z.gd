extends "res://scripts/continuous_atlas_04Y.gd"
## Regional playback. Manual navigation still uses the original atlas clock.
const Joined=preload("res://scripts/works_map_04Z.gd")
const LATE_STOPS:={1945:9,1956:12,1957:13,1967:14,1968:15,1975:16}
const APRIL:=1945.+109./365.
const FIRST_LAND:=1968.+43./366.
const LAST_SURVEY:=1957.+86./365.
func _make_board()->WorksMap:return Joined.new()
func _new_field():return preload("res://scripts/approach_04Z.gd").new()
func _opening_year()->int:return 800
func _button_years()->Array:return [1927,1932,1939,1942,1945,1957,1968,1975]
func _end_year()->int:return 1975
func _work_end()->float:return board.dates[16]
func _works_range()->bool:
	return is_instance_valid(board) and board.view_ready and regional_active and regional_position>REGION_START and regional_position<REGION_REFERENCE

func _add_works_periods(index:int)->void:
	if index!=12:
		super._add_works_periods(index)
		if index==10:book.add_item("1930 · Wieringermeer droog",1930)
		return
	for p in [[1945,"dijk doorgebroken"],[19450805,"5 aug 1945 · dam dicht"],[19450809,"9 aug 1945 · pompen"],[1956,"dijk om Oostelijk Flevoland"],[1957,"einde afmaling"],[19671011,"11 okt 1967 · Nijkerk"],[1967,"dijk om Zuidelijk Flevoland"],[1968,"Zuidelijk Flevoland droog"]]:
		book.add_item((str(p[0])+" · " if p[0]<10000 else "")+p[1],p[0])

func _mark(y:int)->float:
	return board.dates[LATE_STOPS[y]] if y in LATE_STOPS else super._mark(y)

func _book_date(index:int)->void:
	var y:=book.get_item_id(index)
	if y in LATE_STOPS or y in [19450805,19450809,19671011]:
		book.select(0)
		if y==19450805:pick_year(Joined.REPAIRED)
		elif y==19450809:pick_year(board.dates[10])
		elif y==19671011:pick_year(Joined.NIJKERK)
		else:pick_year(_mark(y))
		return
	super._book_date(index)

func _create_map()->void:
	super._create_map()
	if not board.view_ready:return
	var d:=board.dates
	for i in [10,13]:milestone_choice.set_item_text(i,regional_engineering.manifest.stages[i].label)
	clock_knots.append_array([[47.,d[8]],[51.,d[9]],[52.,d[9]],[54.,APRIL],[55.5,Joined.REPAIRED],
		[56.6,d[10]],[59.6,d[11]],[64.,1950.],[69.,1954.82],[72.,d[12]],[73.,d[12]],
		[76.,LAST_SURVEY],[77.,LAST_SURVEY],[80.,d[13]],[81.,d[13]],[87.,Joined.NIJKERK],[88.4,Joined.NIJKERK],[89.7,d[14]],[90.8,d[14]],
		[92.8,FIRST_LAND],[95.3,d[15]],[96.3,d[15]],[102.8,d[16]]])
	seek.max_value=clock_knots[-1][0]-3.6
	seek.tooltip_text="Volg de aanleg van de dijken en de drooglegging van 1927 tot 1975."

func launch(t:float,opening:bool=false)->void:
	if opening and board.view_ready:
		board.attach(field)
		pick_year(t)
		return
	super.launch(t,opening)

var atlas_stale:=false
func apply_date(date:float)->void:
	# Skip the CPU terrain rebuild for the *hidden* original atlas while
	# auto-playing the regional map. The original slider formula and the
	# authoritative selected_date still drive marker and detail updates.
	if unified and canvas.visible and self_driven and moving_time and not regional_active and date>=_opening_year() and date<1850. and not overview_requested:
		selected_date=floorf(date)
		if selected_date<Early.START:
			var i:=Ice.YEARS.size()-1
			while i>0 and selected_date<Ice.YEARS[i]:i-=1
			var later:float=Ice.YEARS[i+1] if i+1<Ice.YEARS.size() else Early.START
			interface.slider.set_value_no_signal(i+inverse_lerp(Ice.YEARS[i],later,selected_date))
		elif selected_date<Early.END:
			# The older part of the same slider has six unequal intervals.
			var k:=0
			while k<Early.YEARS.size()-2 and selected_date>=Early.YEARS[k+1]:k+=1
			interface.slider.set_value_no_signal(ICE_OFFSET+k+inverse_lerp(Early.YEARS[k],Early.YEARS[k+1],selected_date))
		else:
			selected_stage_index=_shore_stage(selected_date)
			var a:float=timeline_stages[selected_stage_index].date
			var b:float=timeline_stages[selected_stage_index+1].date
			interface.slider.set_value_no_signal(ICE_OFFSET+EARLY_OFFSET+selected_stage_index+inverse_lerp(a,b,selected_date))
		atlas_stale=true
		_present_date()
		return
	atlas_stale=false
	super.apply_date(date)

func _show_original()->void:
	if atlas_stale:
		_pause()
		apply_date(selected_date)
	super._show_original()

func _board_date(amount:float)->void:
	var t:=selected_date
	var d:=board.dates
	var wm:float=regional_engineering.fractions.x
	if t>=d[9] and t<d[10]:
		# Three days stand for the report's 'within days', not an observed flood front.
		# Use a unit interval: Godot smoothstep treats the two close absolute
		# year values as approximately equal, snapping the whole flood in one frame.
		wm=1.-smoothstep(0.,1.,inverse_lerp(d[9],APRIL,t))
	var east:=_between(board.east_knots,t)
	board.display(t,Vector2(wm,amount),Vector2(east,regional_engineering.fractions.w))

func _present_date()->void:
	var works:=_works_range()
	var entering:=works and not board.visible
	var leaving:=not works and board.visible
	var from_above:bool=field.top>.5 if works else board.overhead
	if not works:board.past(selected_date)
	super._present_date()
	if entering and from_above:board.set_camera("follow",true,0.)
	if leaving and from_above:field.move_to("region","top",0.)

func _from_1850()->void:
	if field.depth>.001 or field.running or field.base!=Approach.DEFAULT:
		_pause()
		field.move_to("region","top" if field.top>.5 else "tilt",1.85)
		_wait_for_region=true
		return
	_start_works()

func _play()->void:
	if not board.visible and selected_date==1850 and not moving_time:
		_hide_references()
		if field.shown_source!="model":compare("model")
		_from_1850()
		return
	super._play()

func _process(delta:float)->void:
	var playing:=moving_time
	super._process(delta)
	if not unified or not canvas.visible or board.visible or not playing:return
	if counter>=1850. and selected_date==1850. and not moving_time:
		_from_1850()
	elif moving_time and field.local_part<1. and not field.switching:
		# Keep the integer label, but move the shoreline on the fractional clock.
		field.regional.set_year(counter)
		board.past(counter)
		field.draw_frame()

func _feedback()->void:
	if not unified or not canvas.visible:return
	if not board.visible or not board.view_ready or selected_date<=board.dates[8]:
		super._feedback()
		if not board.visible and selected_date==800. and field.area=="region" and field.shown_source=="model":
			topic.text="Urk in het veenland"
			intro.text="Urk en Schokland lagen mogelijk aan elkaar vast. Het water tastte de strook veen tussen beide plekken aan. Wanneer die verdween, is onzeker."
			fine.text="De kaart laat één mogelijk verloop zien. We weten niet precies wanneer het water Urk en Schokland scheidde."
			_fit_caption()
		return
	if not _works_range():return
	var t:=selected_date
	var d:=board.dates
	for y in quick:quick[y].set_pressed_no_signal(y==floori(t))
	var index:=0
	var text:=str(floori(t))
	var moments:=[[d[9],"17 april 1945"],[Joined.REPAIRED,"5 augustus 1945"],[d[10],"9 augustus 1945"],
		[d[11],"11 december 1945"],[1950.83,""],[d[12],"13 september 1956"],[LAST_SURVEY,"28 maart 1957"],
		[d[13],"29 juni 1957"],[1959.17,""],[d[14],"25 oktober 1967"],[FIRST_LAND,"13 februari 1968"],
		[d[15],"29 mei 1968"],[d[16],"4 september 1975"]]
	for point in moments:
		if t+.0000001>=point[0]:index+=1
		if absf(t-point[0])<.0000001 and point[1]!="":text=point[1]
	if t>d[16]+.000001:text="kaart van 1975"
	var part:String=["Noordoostpolder","overstroming","dam dicht","bemaling","herstel","aanleg","bemaling","5% droog","einde afmaling","aanleg","ringdijk dicht","drooglegging","polder droog","Houtribdijk"][index]
	if t>=Joined.NIJKERK and t<d[14]:
		index=14
		part="Nijkerk"
		if absf(t-Joined.NIJKERK)<.0000001:text="11 oktober 1967"
	if index==7 and t>LAST_SURVEY+.0000001:part="drooglegging"
	interface.date_label.text=text+"   ·   "+part
	if _section==100+index:return
	_section=100+index
	_late_caption(index)

func _late_caption(index:int)->void:
	var cards:=[
		["Van eiland naar polder","Schokland ligt nu in de Noordoostpolder. Aan de overkant van het IJsselmeer ligt de Wieringermeer, al sinds 1930 een polder.","Volg de kaart naar de dijk tussen Medemblik en Den Oever."],
		["Weer onder water","Op 17 april 1945 blaast de Duitse bezetter de dijk op twee plaatsen op. Binnen enkele dagen staat het water even hoog als in het IJsselmeer.","De gaten staan op de oude dijk. Hoe het water precies over de polder stroomde, weten we niet."],
		["Een bocht in de dijk","Op 5 augustus is de dam van keileem dicht. De nieuwe dijk maakt een bocht om de twee diepe gaten heen.","De polder staat nog vol water. Over vier dagen gaan de gemalen weer aan."],
		["Opnieuw pompen","Vanaf 9 augustus pompen de gemalen water uit de Wieringermeer. Ruim vier maanden later komt de bodem weer boven water.","Het verslag geeft waterstanden. De kaart laat een mogelijke volgorde van droogvallen zien."],
		["De polder is terug","Op 11 december 1945 geldt de Wieringermeer weer als droog. De bewoners moeten boerderijen en huizen opnieuw opbouwen.","De twee diepe gaten zijn te klein voor deze kaart. De bocht in de dijk blijft bestaan."],
		["De Knardijk","Ten zuiden van Urk werken mensen aan de dijken om Oostelijk Flevoland. De Knardijk komt straks tussen twee polders te liggen.","De lichte punten geven aan waar aan de dijk wordt gewerkt. Het tempo per vak is een benadering."],
		["Eerst vooral water","Op 13 september 1956 sluit de ringdijk om Oostelijk Flevoland. De gemalen beginnen het water weg te pompen.","Het waterpeil kan flink zakken terwijl bijna de hele bodem nog onder water staat."],
		["Pas een klein deel","Eind maart 1957 ligt zo’n 2.700 hectare droog. De hele polder is 54.000 hectare. Het grootste deel van het land komt pas in de laatste maanden boven water.","De grafiek uit 1957 geeft de oppervlakte. De ligging van de droge stukken is berekend."],
		["Oostelijk Flevoland","Op 29 juni 1957 zakt het waterpeil tot onder het laagste deel van de bodem. De gemalen hoeven nu veel minder te pompen.","Op het nieuwe land staan nog plassen. De kaart toont de polder als geheel."],
		["Een tweede polder","Aan de andere kant van de Knardijk groeit een nieuwe ringdijk. Verder naar het noorden begint in 1963 de aanleg van de Houtribdijk.","Het tempo en de breedte van de dijkvakken zijn vereenvoudigd."],
		["De laatste opening","Op 25 oktober 1967 gaat het laatste gat bij de Knardijk dicht. De gemalen zijn dan al twee dagen aan het werk.","Op de kaart begint de drooglegging bij het sluiten van de dijk."],
		["Langs de zuidkant","Een foto van 13 februari 1968 laat bij Horst al droge stroken zien. Op andere plaatsen staat nog veel water.","De verslagen noemen het watervolume. Dat zegt nog niet hoeveel hectare er droog ligt."],
		["Zuidelijk Flevoland","Op 29 mei 1968 wordt Zuidelijk Flevoland droog verklaard. De Knardijk ligt nu tussen de twee polders.","De drooglegging verloopt plaatselijk anders. Kijk ook naar de dijk die groeit tussen Enkhuizen en Lelystad."],
		["Twee meren","Op 4 september 1975 sluit de Houtribdijk. Aan de ene kant ligt het IJsselmeer en aan de andere kant het Markermeer. De Markerwaard komt er niet.","Hier eindigt het doorlopende model. De kaart rond 2000 is een aparte bron in de atlas."],
		["Nog één opening","Op 11 oktober 1967 vullen de arbeiders het gat bij Nijkerk. Bij de Knardijk is nog een doorgang naar het meer.","Goud betekent dicht. De witte ring bij de Knardijk kleurt twee weken later ook goud. De ringen zijn uitvergroot."]]
	evidence.text="ZUIDERZEEWERKEN"
	topic.text=cards[index][0]
	intro.text=cards[index][1]
	fine.text=cards[index][2]
	key_box.show()
	_fit_caption()
	key_box.hide()
