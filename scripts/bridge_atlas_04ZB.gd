extends "res://scripts/continuous_atlas_04Z.gd"
## Two short routes through the same chronological model. Seeking from
## either route or from the full atlas sets a single selected_date.
const Crossing=preload("res://scripts/bridge_map_04ZB.gd")
const S=preload("res://scripts/bridges_04ZB.gd")
const MENU:={1947:["Ramspol · pijlers",1947.],19490308:["8 maart 1949 · eerste deel",S.RAM1],
	19490309:["9 maart 1949 · brugklep",S.RAM2],19490310:["10 maart 1949 · tweede deel",S.RAM3],
	1949:["Ramspolbrug open",S.R_OPEN],1965:["Ketelbrug · opritten",S.WORKS],
	196708:["aug. 1967 · Ketelbrug",S.PIERS],1969:["Ketelbrug · brugdek",1969.45],1970:["Ketelbrug open",S.K_OPEN]}
var bridge_buttons:Dictionary={}
var shortcuts:HBoxContainer
var stop_at:=-1.
var story:=""
const CEREMONY:=140.
const FINISH:=144.3
var bridge_guide:=false

func _make_board()->WorksMap:return Crossing.new()

func _add_works_periods(index:int)->void:
	if index!=12:
		super._add_works_periods(index)
		return
	for p in [[1945,"dijk doorgebroken"],[19450805,"5 aug 1945 · dam dicht"],[19450809,"9 aug 1945 · pompen"],[1947],[19490308],[19490309],[19490310],[1949],
		[1956,"dijk om Oostelijk Flevoland"],[1957,"einde afmaling"],[1965],[196708],[19671011,"11 okt 1967 · Nijkerk"],[1967,"dijk om Zuidelijk Flevoland"],[1968,"Zuidelijk Flevoland droog"],[1969],[1970]]:
		var y:int=p[0]
		var label:String=MENU[y][0] if MENU.has(y) else p[1]
		book.add_item((str(y)+" · " if y<10000 else "")+label,y)

func _book_date(index:int)->void:
	var y:=book.get_item_id(index)
	if MENU.has(y):
		book.select(0)
		var key:="ram" if MENU[y][1]<1950. else "ketel"
		pick_year(MENU[y][1])
		board.set_camera(key,board.overhead,0.)
		_feedback()
		return
	super._book_date(index)

func _create_map()->void:
	super._create_map()
	if not board.view_ready:return
	var d:=board.dates
	# Keep previous source years and the existing Ramspol/Kadoelen chapter.
	# Stretch close dates on the playback clock, never change their dates.
	while clock_knots[-1][1]>d[11]:clock_knots.pop_back()
	clock_knots.append_array([[60.8,1946.],[65.4,1947.],[68.,1948.74],[69.,1948.+335./366.],
		[71.1,1949.],[72.,S.RAM1],[73.,S.RAM1],[73.65,S.RAM2],[74.9,S.RAM2],
		[75.55,S.RAM3],[76.6,S.RAM3],[78.,S.R_OPEN],[79.6,S.R_OPEN],[80.,1949.40],[84.8,1950.],
		[89.8,1954.82],[92.8,d[12]],[93.8,d[12]],[96.8,LAST_SURVEY],[97.8,LAST_SURVEY],
		[100.8,d[13]],[101.8,d[13]],[105.2,1964.5],[106.5,S.WORKS],[108.4,1965.+180./365.],
		[111.,1967.+151./365.],[111.6,S.PIERS],[113.7,Joined.NIJKERK],[115.1,Joined.NIJKERK],
		[116.4,d[14]],[117.5,d[14]],[119.5,FIRST_LAND],[122.,d[15]],[123.,d[15]],[123.9,1968.61],
		[128.3,1968.94],[132.1,1969.45],[134.,S.FROST],[137.9,S.THAW],[138.6,1970.22],
		[CEREMONY,S.K_OPEN],[FINISH,S.K_OPEN],[145.,1970.66],
		[150.,1974.9],[151.4,d[16]]])
	seek.max_value=clock_knots[-1][0]-3.6
	shortcuts=_row(field,414,13)
	for entry in [["ketel","Bouw Ketelbrug",136],["ram","Bouw Ramspolbrug",157]]:
		for row in [shortcuts,lenses.urk.get_parent()]:
			var b:=_button(row,entry[1],entry[2])
			b.tooltip_text="Speel de aanleg af in hetzelfde landschap. De tijd stopt na de opening."
			b.pressed.connect(show_bridge.bind(entry[0]))
			if row==shortcuts:bridge_buttons[entry[0]]=b
			else:bridge_buttons[entry[0]+"_works"]=b

func show_bridge(key:String)->void:
	if not key in ["ketel","ram"]:return
	var top:bool=board.overhead if board.visible else field.top>.5
	pick_year(S.WORKS if key=="ketel" else 1947.)
	board.set_camera(key,top,0.)
	stop_at=FINISH if key=="ketel" else _between(clock_knots,S.R_OPEN,1)
	_feedback()
	_play()

func _focus_work(key:String)->void:
	stop_at=-1.
	super._focus_work(key)
	_feedback()

func _seek_works(value:float)->void:
	stop_at=-1.
	super._seek_works(value)
	if board.visible and _outside_route():
		board.set_camera("follow",board.overhead,0.)
		_feedback()

func _outside_route()->bool:
	if board.mode=="ketel":return selected_date<1964.5 or selected_date>1970.66
	if board.mode=="ram":return selected_date<1946. or selected_date>1949.40
	return false

func _present_date()->void:
	if not self_driven:
		stop_at=-1.
		if board.visible and _outside_route():board.set_camera("follow",board.overhead,0.)
	super._present_date()
	if not self_driven and board.visible and absf(selected_date-S.K_OPEN)<.00000001:
		work_clock=FINISH
		seek.set_value_no_signal(FINISH-3.6)

func _play()->void:
	if board.visible and not work_playing and board.mode in ["ketel","ram"] and stop_at<0.:
		var end:float=S.K_OPEN if board.mode=="ketel" else S.R_OPEN
		if board.mode=="ketel" and work_clock>=CEREMONY and work_clock<FINISH:
			stop_at=FINISH
		elif selected_date>=end-.00000001:
			if board.mode=="ketel" and absf(selected_date-S.K_OPEN)<.000001:work_clock=FINISH
			board.set_camera("follow",board.overhead,1.3)
		else:stop_at=FINISH if board.mode=="ketel" else _between(clock_knots,end,1)
	super._play()

func _drive_works()->void:
	super._drive_works()
	if work_clock>=CEREMONY and work_clock<=FINISH and board.visible:
		board.bridges.apply_opening(work_clock-CEREMONY)
		board.screen.render_target_update_mode=SubViewport.UPDATE_ONCE
		_feedback()

func _process(delta:float)->void:
	var timed:=work_playing and stop_at>=0.
	if timed:delta=minf(delta,maxf(0.,stop_at-work_clock))
	super._process(delta)
	if timed and stop_at>=0. and work_clock>=stop_at-.0000001:
		stop_at=-1.
		_pause()

func _update_guide(enabled:bool)->void:
	if bridge_guide==enabled:return
	bridge_guide=enabled
	var colors:=["#dcc48b","#e7e1ce","#3b5159","#d97847"] if enabled else ["#ffb850","#fff6af","#b9a16c","#9eae61"]
	var names:=["Oprit","Beton","Rijbaan","Brugklep"] if enabled else ["Dijk of kade","Aanleg","Natte bodem","Droog land"]
	for i in 4:
		guide.get_child(i*2).color=Color(colors[i])
		guide.get_child(i*2+1).text=names[i]

func _feedback()->void:
	if not unified or not canvas.visible:return
	if not board.visible:
		super._feedback()
		if is_instance_valid(shortcuts):shortcuts.visible=field.shown_source=="model" and not traces.visible
		story=""
		return
	var t:=selected_date
	var auto:bool=board.mode=="follow"
	# Keep the crossing in view in the story until work starts on the Knardijk.
	var ram:bool=(board.mode=="ram" or auto) and t>=1946.88 and t<(1950.83 if auto else 1949.48)
	var ketel:bool=(board.mode=="ketel" and t>=1964.5 and t<1970.67) or (auto and t>=1968.83 and t<1970.88)
	_update_guide(ram or ketel)
	if not ram and not ketel:
		if story!="":
			story=""
			_section=-1
		super._feedback()
		return
	for y in quick:quick[y].set_pressed_no_signal(y==floori(t))
	var date_text:=str(floori(t))
	var note:="aanleg"
	var caption:=[]
	if ram:
		if t<1948.+335./366.:
			caption=["Twee keer oversteken","Van Kampen naar de polder moest je eerst over de Ramsgeul en daarna over het Ramsdiep. Een tijdelijke brug en een pont hielpen je naar de overkant.","Vanaf 1947 komen er betonnen funderingen voor de vaste verbinding. De hoogte is uitvergroot."]
		elif t<S.RAM1:
			caption=["De lange brug","In december 1948 komen de twee stalen delen op hun plaats boven de Ramsgeul. Voor het Ramsdiep heb je nog steeds de pont nodig.","De smalle brug ernaast is de tijdelijke brug. De plek is bij benadering getekend."]
		elif t<S.RAM2:
			date_text="8 maart 1949"
			caption=["Het eerste deel","Aan de noordkant van de tussendam ontbreekt nog een stuk. Vandaag plaatsen de bouwers het eerste vaste deel boven het Ramsdiep.","Schepen moeten hier ook na de bouw kunnen blijven varen."]
		elif t<S.RAM3:
			date_text="9 maart 1949"
			caption=["Een brug die open kan","Het middelste stuk van de korte brug kan straks omhoog. Zo kunnen ook hoge schepen door het Ramsdiep.","De doorvaart is ongeveer twaalf meter breed. De bouwers plaatsen de klep tussen de twee steunen."]
		elif t<S.R_OPEN:
			if t<S.RAM3+.0027:date_text="10 maart 1949"
			caption=["Het laatste deel","Op 10 maart ligt ook het tweede vaste deel op zijn plaats. De brug is nu compleet, maar de weg gaat pas in mei open.","Kijk naar het verschil tussen de vaste brug over de Ramsgeul en de korte brug met de klep."]
		else:
			if absf(t-S.R_OPEN)<.000001:date_text="11 mei 1949"
			note="open voor verkeer"
			caption=["Ramspolbrug","Vanaf 11 mei 1949 kun je vanuit Kampen zonder pont naar de Noordoostpolder rijden. De weg loopt over twee bruggen met een dam ertussen.","De kaart toont de oude verbinding. De huidige brug ligt op een andere plek."]
	elif t<S.PIERS:
		caption=["Zand in het water","Bij de Kamperhoek en de Zwolse Hoek spuiten arbeiders vanaf het voorjaar van 1965 zand op. Zo maken ze aan beide kanten een oprit.","De oevers liggen zo’n 1.200 meter uit elkaar. Dankzij de opritten kan de brug korter zijn."]
	elif t<1968.9:
		caption=["Voeten in het meer","Vanaf augustus 1967 bouwen arbeiders aan de brug. Op stevige voeten in het meer komen de pijlers die straks het wegdek dragen.","De bouwjaren zijn bekend. De volgorde per pijler is een mogelijke uitwerking."]
	elif t<S.FROST:
		caption=["In evenwicht","Aan beide kanten van een pijler hijsen de bouwers tegelijk een betonnen stuk omhoog. Zo blijven de twee kanten in balans. De delen groeien naar elkaar toe.","Op luchtfoto’s uit 1969 is de noordkant verder gevorderd dan de zuidkant."]
	elif t<S.THAW:
		date_text="Winter 1969–1970"
		note="bouwpauze"
		caption=["IJs op het meer","De drijvende kraan kan door het ijs niet bij de brug komen. Door de vorst kunnen de bouwers ook geen beton storten. Het werk ligt stil.","We weten dat het werk die winter stillag. Hoeveel dagen precies is onbekend."]
	elif t<S.K_OPEN-.00000001:
		caption=["Ruimte voor schepen","Bij de Kamperhoek ligt het beweegbare deel. Twee stalen brugkleppen liggen naast elkaar. Een contragewicht helpt ze omhoog.","De vrije doorvaart is achttien meter breed. De kleppen en de hoogte zijn uitvergroot."]
	elif not board.bridges.open_for_traffic:
		date_text="15 juli 1970"
		note="de kleppen zakken"
		caption=["Klaar voor de opening","De twee brugkleppen draaien om een as aan de kant van de Kamperhoek. Zodra ze neerliggen, sluit de weg aan.","De beweging is vereenvoudigd om te laten zien hoe de brug werkt."]
	else:
		if absf(t-S.K_OPEN)<.000001:date_text="15 juli 1970"
		note="open voor verkeer"
		caption=["De Ketelbrug","Op 15 juli 1970 gaat de Ketelbrug open. Je kunt nu rechtstreeks van de Noordoostpolder naar Oostelijk Flevoland rijden.","De brug is 770 meter lang. De doorgaande snelweg is dan nog in aanleg."]
	interface.date_label.text=date_text+"   ·   "+note
	if story==caption[0]:return
	story=caption[0]
	evidence.text="BRUGGEN    /    "+("RAMSPOL" if ram else "KETELMEER")
	topic.text=caption[0]
	intro.text=caption[1]
	fine.text=caption[2]
	key_box.show()
	_fit_caption()
	key_box.hide()
