extends "res://scripts/continuous_atlas_04X.gd"
## POC-04Y. The master timeline remains the only source of the date.
## This chapter uses a second, finer control for the same selected_date.
const WorksMap=preload("res://scripts/works_map_04Y.gd")
const SURVEYS:=[1941.+180./365.,1941.+272./365.,1942.+89./365.]
const WORK_SECONDS:=42.
const STOPS:=[1927,1930,1932,1937,1939,1940,1941,1942]
const LABELS:=["vóór de aanleg","dijk Wieringermeer","bemaling","Wieringermeer droog","Afsluitdijk dicht","Urk aan de dijk","ringdijk dicht","gemaal Buma","polder droog"]
var board:WorksMap
var work_playing:=false
var work_clock:=0.
var clock_knots:Array=[]
var dry_knots:Array=[]
var quick:Dictionary={}
var lenses:Dictionary={}
var angles:Dictionary={}
var to_works:Button
var back_1850:Button
var seek:=HSlider.new()
var guide:=Control.new()
var _section:=-1

func _opening_year()->int:return 1937
func _works_range()->bool:
	return is_instance_valid(board) and board.view_ready and regional_active and regional_position>REGION_START and regional_position<=REGION_START+8.
func _inside_range()->bool:return super._inside_range() or _works_range()

func _add_works_periods(index:int)->void:
	if index==12:return
	var choices:Array=[[1927,"de eerste dijken"]] if index==10 else [[1937,"de polderdijken"],[1939,"Urk aan de dijk"],[19401114,"Zwolsche Diep"],[19401129,"De Voorst"],[1940,"de ring sluit"],[1941,"het water zakt"]]
	for mark in choices:
		var what:String={19401114:"14 nov 1940",19401129:"29 nov 1940"}.get(mark[0],str(mark[0]))
		book.add_item(what+" · "+mark[1],mark[0])

func _mark(y:int)->float:
	var idx:int={1930:3,1932:4,1939:5,1940:6,1941:7,1942:8}.get(y,-1)
	return board.dates[idx] if idx>=0 else float(y)

func _book_date(index:int)->void:
	var y:=book.get_item_id(index)
	if y in [19401114,19401129]:
		book.select(0)
		pick_year(board.diep if y==19401114 else board.voorst)
		board.set_camera("follow",board.overhead,.0)
		return
	if y in STOPS:
		book.select(0)
		pick_year(_mark(y))
		return
	super._book_date(index)

func _make_board()->WorksMap:return WorksMap.new()
func _button_years()->Array:return STOPS
func _end_year()->int:return 1942
func _end_label()->String:return str(_end_year())
func _work_end()->float:return board.dates[8]
func _board_date(amount:float)->void:
	board.set_date(selected_date,Vector2(regional_engineering.fractions.x,amount))

func _create_map()->void:
	board=_make_board()
	super._create_map()
	# The inherited atlas keeps its validated original palettes. Use the
	# same short terminology here as in the other time labels.
	for key in ["base:relief_2000","base:relief_modern"]:
		if legend.profiles.has(key):
			var profile:Dictionary=legend.profiles[key].duplicate(true)
			profile.entries[3].label="Berekende hoogte"
			profile.note="Hoogte 4×. Bruin geeft de berekende hoogte aan."
			if key=="base:relief_modern":profile.note+=" Gebouwkleuren illustratief."
			legend.profiles[key]=profile
	board.name="Zuiderzeewerken"
	ui.add_child(board)
	ui.move_child(board,references.get_index())
	board.position=field.position
	board.size=field.size
	board.hide()
	if not board.setup(regional_source,regional_engineering):
		push_error("POC-04Y could not validate the regional dikes.")
		return
	var d:=board.dates
	var meta=JSON.parse_string(FileAccess.get_file_as_string(board.embankments.FILE))
	dry_knots=[[d[7],0.]]
	for i in 3:dry_knots.append([SURVEYS[i],float(meta.dry_targets[i][2])])
	dry_knots.append([d[8],1.])
	# Playback in seconds, with a short stop on dated events. A seek back
	# to the same date always goes to the beginning of that stop.
	clock_knots=[[0.,1850.],[3.6,1927.],[6.6,d[1]],[7.3,d[2]],[8.6,d[3]],
		[11.2,d[4]],[12.2,d[4]],[15.,1937.],[21.,d[5]],[22.4,d[5]],
		[24.6,1940.40],[26.8,1940.75],[27.7,board.diep],[29.8,board.diep],
		[30.4,board.voorst],[32.6,board.voorst],[34.6,d[6]],[35.8,d[6]],
		[36.6,d[7]],[37.6,d[7]],[39.6,SURVEYS[0]],[41.2,SURVEYS[1]],
		[43.4,SURVEYS[2]],[45.6,d[8]]]
	to_works=_button(rail,"Dijken  →",97)
	to_works.position=Vector2(146,466)
	to_works.pressed.connect(_from_1850)
	to_works.tooltip_text="Naar de aanleg van de dijken"
	back_1850=_button(rail,"←   Naar Urk in 1850",243)
	back_1850.position=Vector2(0,466)
	back_1850.pressed.connect(func():pick_year(1850))
	rail.add_child(guide)
	guide.position=Vector2(0,393)
	for i in 4:
		var dot:=ColorRect.new()
		guide.add_child(dot)
		dot.color=Color(["#ffb850","#fff6af","#b9a16c","#9eae61"][i])
		dot.position=Vector2(128*(i%2),6+floori(i/2.)*25)
		dot.size=Vector2(11,11)
		var legend:=_text(guide,["Dijk of kade","Aanleg","Natte bodem","Droog land"][i],int(dot.position.x)+17,int(dot.position.y)-5,13,LIGHT)
		legend.size.x=103.
	var row:=_row(board,14,13)
	for entry in [["follow","Volgen",84],["all","Overzicht",98],["polder","Polder",82],["east","Ramspol",95],["urk","Urk",63]]:
		var b:=_button(row,entry[1],entry[2],true)
		lenses[entry[0]]=b
		b.pressed.connect(_focus_work.bind(entry[0]))
	row=_row(board,802,13)
	for h in [false,true]:
		var b:=_button(row,"Boven" if h else "Schuin",77,true)
		angles[h]=b
		b.pressed.connect(_tilt_work.bind(h))
	board.camera_changed.connect(_refresh_camera)
	var plate:=Panel.new()
	var bg:=StyleBoxFlat.new()
	bg.bg_color=Color("#142e39e8")
	bg.set_corner_radius_all(7)
	plate.add_theme_stylebox_override("panel",bg)
	board.add_child(plate)
	plate.position=Vector2(215,496)
	plate.size=Vector2(546,41)
	_text(plate,"1927",12,10,14,LIGHT).size.x=48
	_text(plate,_end_label(),493,10,14,LIGHT).size.x=48
	plate.add_child(seek)
	seek.position=Vector2(62,5)
	seek.size=Vector2(420,31)
	seek.max_value=WORK_SECONDS
	seek.step=.005
	seek.tooltip_text="Sleep van 1927 tot de drooglegging in 1942. Bij een belangrijk moment staat de tijd even stil."
	seek.value_changed.connect(_seek_works)
	var north:=_text(board,"N",935,506,17,CREAM)
	north.size.x=28
	north.add_theme_color_override("font_outline_color",Color("#193b49"))
	north.add_theme_constant_override("outline_size",5)
	for y in _button_years():
		var b:=_button(date_controls,str(y),61,true)
		quick[y]=b
		b.pressed.connect(pick_year.bind(_mark(y)))
	_set_works(false)
	_refresh_camera()

func _from_1850()->void:
	# Leave the registered comparison at the same regional frame as 04X.
	if field.depth>.001 or field.top>.001 or field.running or field.base!=Approach.DEFAULT:
		_pause()
		field.move_to("region","tilt",1.85)
		_wait_for_region=true
		return
	_start_works()

var _wait_for_region:=false
func _start_works()->void:
	pick_year(1850.001)
	_play()

func _set_works(on:bool)->void:
	board.visible=on
	field.visible=not on
	source_choice.visible=not on
	back_1850.visible=on
	guide.visible=on
	to_works.visible=false
	source_choice.size.x=243.
	for b in quick.values():b.visible=on
	for b in dates.values():b.visible=not on
	last_caption=""
	_section=-1
	if on:
		year_group.hide()
		key_box.hide()
		field.stop()
		field.reset()
	else:
		board.sleep()
		field.reset()

func _refresh_camera()->void:
	for k in lenses:lenses[k].set_pressed_no_signal(k==board.mode)
	for h in angles:angles[h].set_pressed_no_signal(h==board.overhead)

func _focus_work(key:String)->void:board.set_camera(key,board.overhead)
func _tilt_work(above:bool)->void:board.set_camera(board.mode,above)

func go(key:String)->void:
	if board.visible and _works_range():
		_focus_work("urk" if key=="urk" else "follow")
		return
	super.go(key)

func _toggle_espelo()->void:
	if _works_range():
		overview_requested=false
		_show_selected_date()
		go("urk")
		return
	super._toggle_espelo()

func _pause()->void:
	work_playing=false
	_wait_for_region=false
	super._pause()

func launch(t:float,opening:bool=false)->void:
	if opening and board.view_ready:
		pick_year(t)
		_play()
		return
	super.launch(t,opening)

func _request_slider(p:float)->void:
	if work_playing:_pause()
	super._request_slider(p)

func _leave()->void:
	if board.visible and board.view_ready:
		_pause()
		_set_works(false)
	super._leave()

func _present_date()->void:
	if not _works_range():
		if board.visible and board.view_ready:
			_pause()
			_set_works(false)
		super._present_date()
		return
	if not board.visible:
		_pause()
		_set_works(true)
		board.mode="follow"
		board.overhead=false
		board.top=0.
		_refresh_camera()
	if not self_driven:
		_pause()
		work_clock=_between(clock_knots,selected_date,1)
	var amount:=_between(dry_knots,selected_date)
	_board_date(amount)
	seek.set_value_no_signal(clampf(work_clock-3.6,0.,seek.max_value))
	_feedback()

func _between(points:Array,v:float,col:int=0)->float:
	var other:=1-col
	if v<=points[0][col]:return points[0][other]
	for i in range(1,points.size()):
		var b:Array=points[i]
		var a:Array=points[i-1]
		if v<=b[col] and b[col]>a[col]:
			return lerpf(a[other],b[other],inverse_lerp(a[col],b[col],v))
	return points[-1][other]

func _seek_works(value:float)->void:
	_pause()
	work_clock=value+3.6
	_drive_works()

func _drive_works()->void:
	var t:=_between(clock_knots,work_clock)
	if selected_date!=t:
		self_driven=true
		apply_date(t)
		self_driven=false
	else:seek.set_value_no_signal(maxf(0.,work_clock-3.6))

func _play()->void:
	if not board.visible:
		super._play()
		return
	_hide_references()
	if work_playing:
		_pause()
		return
	if selected_date>=_work_end():
		pick_year(1927)
		board.set_camera("follow",board.overhead,0.)
	work_playing=true
	play.text="Pauze"

func _work_step(delta:float)->float:return minf(delta,.25)

func _process(delta:float)->void:
	super._process(delta)
	if _wait_for_region and not field.running:
		_wait_for_region=false
		if canvas.visible and selected_date==1850 and field.depth==0. and field.shown_source=="model":_start_works()
	if not unified or not canvas.visible or not board.visible or not work_playing:return
	work_clock=minf(clock_knots[-1][0],work_clock+_work_step(delta))
	_drive_works()
	if work_clock>=clock_knots[-1][0]:_pause()

func _feedback()->void:
	if not unified or not canvas.visible:return
	if not board.visible:
		super._feedback()
		to_works.visible=selected_date==1850 and field.shown_source=="model"
		source_choice.size.x=141. if to_works.visible else 243.
		return
	if not board.view_ready or not _works_range():return
	var t:=selected_date
	var d:=board.dates
	for y in quick:quick[y].set_pressed_no_signal(y==floori(t))
	var date_text:=str(floori(t))
	var label:="aanleg"
	if t<1927.:label="kaart van 1850"
	elif absf(t-board.diep)<.0000001:
		date_text="14 november 1940"
		label="Zwolsche Diep"
	elif absf(t-board.voorst)<.0000001:
		date_text="29 november 1940"
		label="De Voorst"
	elif t>=1940.:
		label="drooglegging" if t>=d[7] else "aanleg"
		var leap:=floori(t)==1940
		var days:=floori((t-floorf(t))*(366. if leap else 365.)+.000001)
		if leap and days>=59:days-=1
		var month:=0
		for start in [31,59,90,120,151,181,212,243,273,304,334]:
			if days>=start:month+=1
		date_text=["jan","feb","mrt","apr","mei","jun","jul","aug","sep","okt","nov","dec"][month]+" "+str(floori(t))
	elif t>d[4] and t<1937.:label="IJsselmeer"
	var fixed:=["1850","1929","1930","1930","28 mei 1932","3 oktober 1939","13 december 1940","7 januari 1941","9 september 1942"]
	for i in range(1,9):
		if absf(t-d[i])<.0000001:
			date_text=fixed[i]
			label=LABELS[i]
			break
	interface.date_label.text=date_text+"   ·   "+label
	var index:=0
	for boundary in [1927.,d[1],d[3],d[4],1937.,d[5],1940.,board.diep,board.voorst,d[6],d[7],SURVEYS[0],SURVEYS[1],SURVEYS[2],d[8]]:
		if t>=boundary:index+=1
	if index==_section:return
	_section=index
	_work_caption(index)

func _work_caption(index:int)->void:
	var copy:=[
		["De Zuiderzee","Urk en Schokland liggen nog in open water. Volg de kaart naar het noorden, waar de eerste grote dijken komen.","De kust blijft die van de kaart uit 1850. Lokale veranderingen zijn hier niet uitgewerkt."],
		["Twee dijken in zee","De Afsluitdijk en de dijk om de Wieringermeer groeien vanaf meerdere plekken tegelijk. Lichtpunten laten zien waar mensen werken.","De dijken zijn breder en hoger getekend. Het tempo per werkvak is geschat."],
		["Eerst de Wieringermeer","De dijk om de Wieringermeer is dicht. In 1930 pompen gemalen het water weg. De Zuiderzee staat dan nog in verbinding met de Waddenzee.","De kleur laat zien waar de bodem in het model droogvalt."],
		["Al land vóór 1932","De Wieringermeer is al droog. Verder naar het noorden zit er nog een gat in de Afsluitdijk. Daar stroomt het zeewater in en uit.","De sluitplek en het tempo van het werk zijn bij benadering getekend."],
		["De zee wordt een meer","Op 28 mei 1932 gaat het laatste gat in de Afsluitdijk dicht. Ten zuiden ervan ligt nu het IJsselmeer. Het water wordt geleidelijk zoeter.","De kust is gebaseerd op de kaart van 1850. De dijken zijn uitvergroot."],
		["Twee kanten op","Bij Lemmer begint de bouw van een dijk naar Urk. Ook vanaf Urk komen er dijken, naar Lemmer en naar het zuiden richting Ramspol.","De lichte punten volgen het werk. De dijken zijn uitvergroot en het bouwtempo is geschat."],
		["Urk vast aan het land","Op 3 oktober 1939 sluit de dijk tussen Urk en Lemmer. Urk is nu verbonden met het vasteland. Rond Schokland staat nog water.","Aan de zuidkant bouwen de arbeiders op verschillende plekken tegelijk."],
		["Bij Ramspol","Bij Kadoelen begon de aanleg al in 1938. In 1940 vullen de arbeiders de openingen tussen de losse stukken dijk.","Kies Ramspol voor de twee doorgangen. De ringen kleuren goud bij de sluiting."],
		["Het Zwolsche Diep","Op 14 november 1940 komt de keileemdam in het Zwolsche Diep boven water. De oude vaarroute is nu dicht.","Schepen kunnen al sinds 24 oktober door een nieuwe vaargeul."],
		["De kade bij De Voorst","Op 29 november 1940 gaat ook de opening in de kade bij De Voorst dicht. Deze doorgang was ongeveer 90 meter breed.","Bij Kadoelen kunnen schepen nu door de nieuwe sluis het kanaal in."],
		["De ring is dicht","Op 13 december 1940 sluit het laatste gat in de dijk tussen Urk en Ramspol. Het water binnen de ring moet nu nog weg.","De werkkaart toont de dijkvakken. De hoogte en breedte zijn uitvergroot."],
		["Het water zakt","Op 7 januari 1941 begint gemaal Buma bij Lemmer te pompen. Het water zakt. De hoogste delen van de bodem komen het eerst boven water.","De volgorde op de kaart is geschat. Het leegpompen duurde ruim anderhalf jaar."],
		["Een tiende droog","Eind juni 1941 ligt ongeveer een tiende van de polder droog. Grote delen van de bodem staan nog onder water.","De verslagen geven aan hoeveel land droog lag. De precieze plekken zijn geschat."],
		["Bijna een derde droog","Eind september 1941 ligt al ongeveer 15.000 hectare droog. Dat is bijna een derde van de nieuwe polder.","Het tempo volgt schattingen uit die tijd. Waar de bodem droogvalt, is berekend."],
		["70% van de polder","Eind maart 1942 ligt ongeveer 70% van de polder droog. In de diepere delen staat nog water.","De kleur van de bodem geeft aan hoe ver de drooglegging is. De grenzen zijn geschat."],
		["Een eiland in de polder","Op 9 september 1942 geldt de Noordoostpolder officieel als droog. Urk ligt aan de rand van de polder. Schokland ligt nu op het land.","Op sommige plekken bleef water staan. Het model toont de grote lijnen van de drooglegging."]]
	evidence.text="ZUIDERZEEWERKEN"
	topic.text=copy[index][0]
	intro.text=copy[index][1]
	fine.text=copy[index][2]
	# Reserve the same two lines for this chapter's legend.
	key_box.show()
	_fit_caption()
	key_box.hide()
