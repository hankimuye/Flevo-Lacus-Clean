extends "res://scripts/landschap_05Z.gd"

const Reis=preload("res://scripts/reis_07C.gd")
const JAGERS:=280224
const BEKER:=280225
const MELA:=280226
const LOTERIJ:=280227
const GRENS:=280230
const GRENSJAREN:=[1950.25,1963.42,1978.34,1992.,2001.,2019.]
const OLD_TIMES:=[[0.,1617.68],[10.,1668.],[DURATION_V,1832.]]
var reis:=Reis.new()
var reis_tijd:=-1.
var _kaart_start:=0.
var _drag_reis:=false
var beeld:=-1
var _kaartje:=""
var _illustratie:=Control.new()
var _illustratie_tijd:=0.

func _ready()->void:
	super._ready()
	if not unified or not board.view_ready:return
	reis.build(board)
	for shot in reis.shots:
		if shot.start==OLD_TIMES[0][1]:
			_kaart_start=shot.at
			break
	_perioden()
	seek.drag_started.connect(_begin_drag)
	seek.drag_ended.connect(_finish_drag)
	field.add_child(_illustratie)
	_illustratie.mouse_filter=Control.MOUSE_FILTER_IGNORE
	_illustratie.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_illustratie.draw.connect(_teken_voorbeeld)

func _tour_position()->float:return reis_tijd

func _restore_landscape(m:Moment,above:bool)->void:
	if reis_tijd>=0.:
		reis_tijd=-1.
		beeld=-1
		_clear_lenses()
	super._restore_landscape(m,above)

func _sync_island_seek()->void:
	super._sync_island_seek()
	if reis_tijd<0. or journey==Leg.OFF or not board.visible:return
	# The short slider has a single domain even when the camera moves
	# between the harbour, a bridge, an island or a ship at sea.
	seek.set_block_signals(true)
	seek.min_value=0.
	seek.set_block_signals(false)
	seek.get_parent().get_child(0).text="1617"
	seek.get_parent().get_child(1).text="Heden"
	seek.tooltip_text="Kies een moment tussen de eerste vuurbaak en het huidige Urk."
	seek.set_value_no_signal(inverse_lerp(_kaart_start,reis.duration,reis_tijd)*seek.max_value)

func _begin_drag()->void:
	_drag_reis=reis_tijd>=0. and journey!=Leg.OFF

func _finish_drag(_changed:bool)->void:
	if not _drag_reis:return
	_drag_reis=false
	_pause()
	_release_journey()
	_feedback()

func _seek_works(value:float)->void:
	if reis_tijd<0. or journey==Leg.OFF:
		super._seek_works(value)
		return
	var u:=clampf(value/seek.max_value,0.,1.)
	# Keep one coordinate system throughout the entire drag. A keyboard
	# seek, unlike a drag, has no later drag_ended notification.
	_render_tour(lerpf(_kaart_start,reis.duration,u))
	_pause()
	if not _drag_reis and not Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		_release_journey()
		_feedback()

func _local_stops()->Array:
	if reis_tijd>=0. and journey!=Leg.OFF:return []
	return super._local_stops()

func _toggle_port()->void:
	if reis_tijd>=0.:
		_pause()
		_release_journey()
	super._toggle_port()

func _play()->void:
	if not _detail_copy.is_empty():
		_detail_copy=[]
		_voorbeeld("",0.)
		board.grenzen.actief=false
		_clear_lenses()
	if reis_tijd<0. or journey==Leg.OFF:
		super._play()
		return
	if moving_time or work_playing:
		_pause()
		return
	_hide_references()
	moving_time=not board.visible
	work_playing=board.visible
	play.text="Pauze"

func _tour_step(seconds:float)->bool:
	if journey==Leg.OFF:return false
	if reis_tijd<0.:
		if journey!=Leg.ICE or counter<Polar.FINAL:return false
		reis_tijd=0.
	if reis_tijd+seconds>=reis.duration:
		_pause()
		_release_journey()
		pick_year(MODERN_DATE)
		board.set_camera("hele_urk",board.overhead,0.)
		_refresh_camera()
		_feedback()
		return true
	_render_tour(reis_tijd+seconds)
	return true

func _tour_restore(seconds:float,above:bool)->void:
	beeld=-1
	if seconds<reis.duration and board.visible:board.overhead=above
	_render_tour(seconds)
	_pause()

# Retain the timing within local visits. A night flight or a departure
# may last a few hours of the calendar but several seconds on screen.
func _shot_year(shot:Reis.Shot,u:float)->float:
	var path:Array=[]
	match shot.lens:
		"polder":path=board.polder.TIMES
		"eiland":path=board.eiland.TIMES
		"leven":path=board.leven.TIMES
		"fish":path=board.fish.TIMES
		"dorp":path=board.dorp.TIMES
		"amstel":path=board.amstel.TIMES
		"pilot":path=board.pilot.TIMES
		"flevo","mela":path=FLEVO_TIMES
		"almere":path=ALMERE_TIMES
		"rug","beker":path=RIDGE_TIMES
	if path.is_empty() or shot.start<path[0][1] or shot.finish>path[-1][1]:
		return lerpf(shot.start,shot.finish,u)
	var begin:=_between(path,shot.start,1)
	var end:=_between(path,shot.finish,1)
	return clampf(_between(path,lerpf(begin,end,u)),shot.start,shot.finish)

func _render_tour(seconds:float)->void:
	reis_tijd=seconds
	if beeld<0 or seconds<reis.shots[beeld].at:beeld=0
	while beeld+1<reis.shots.size() and seconds>=reis.shots[beeld+1].at:beeld+=1
	var shot:=reis.shots[beeld]
	var elapsed:=seconds-shot.at
	var fraction:=clampf(elapsed/shot.seconds,0.,1.)
	var t:=_shot_year(shot,fraction)
	var phase:=lerpf(shot.action.x,shot.action.y,fraction)
	if shot.start<OLD_TIMES[0][1] or shot.lens=="west":
		_landscape_shot(t,shot.lens,phase)
	else:
		_board_shot(t,shot.lens,phase,elapsed)
	_voorbeeld(shot.lens,elapsed)
	_show_story(shot.copy)

func _clear_lenses()->void:
	var r=field.regional
	r.full_map=presentation.active
	r.camps.follow_hunters=false
	r.camps.view=Places.Site.NONE
	r.fauna.select_view(false,false)
	r.p14.inspect=false
	r.travel.inspect=false
	r.early.inspect=false
	r.peat_farms.inspect=false
	r.coast.inspect=false
	r.voyage.inspect=false
	r.follow_passage=false
	field.islet.active=false
	field.guided=false
	field.church_trip=false
	_voorbeeld("",0.)

func _clear_chapters()->void:
	board.amstel.patrol=false
	board.groei.harbour=false
	for node in [board.pilot,board.fish,board.dorp,board.eiland,board.polder,board.groei,board.leven,board.zee]:
		node.lesson=false
	board.grenzen.actief=false
	board.polder.pompseconden=-1.

func _release_journey()->void:
	if journey!=Leg.OFF and reis_tijd>=0.:
		reis_tijd=-1.
		beeld=-1
		_clear_lenses()
		_clear_chapters()
		if board.visible:
			board.touring=false
			board.held_view=board.current
			board.set_projection()
		else:field.draw_frame()
	super._release_journey()

func _landscape_shot(t:float,lens:String,phase:float)->void:
	_end_crossing()
	if board.visible:
		var above:bool=board.overhead
		journey=Leg.OFF
		_clear_chapters()
		pick_year(floorf(t))
		field.move_to("region","top" if above else "tilt",0.)
	journey=Leg.VILLAGE if t>=1350. else Leg.LAKES
	_journey_caption()
	play.text="Pauze"
	var r=field.regional
	r.full_map=true
	r.follow_passage=false
	r.camps.follow_hunters=true
	r.camps.view=Places.Site.DUNE if lens=="duin" else (Places.Site.LEVEE if lens=="akker" else Places.Site.NONE)
	r.fauna.select_view(false,lens=="bevers")
	r.p14.inspect=lens in ["rug","beker"]
	r.travel.inspect=lens in ["flevo","mela"]
	r.early.inspect=lens=="almere"
	r.peat_farms.inspect=lens=="erven"
	r.coast.inspect=lens=="kust"
	r.voyage.inspect=lens=="vaart"
	r.voyage.seconds=phase
	field.islet.active=lens=="west"
	field.islet.moment=t
	field.church_trip=field.islet.active
	field.guided=field.church_trip
	valley_clock=reis_tijd
	counter=t
	var area:="region"
	if lens in ["west","duin","akker"]:area="urk"
	elif lens=="bevers":area="sch"
	if field.area!=area:field.move_to(area,field.angle,0.)
	field.guided=field.church_trip
	moving_time=true
	self_driven=true
	if selected_date!=floorf(t):apply_date(floorf(t))
	self_driven=false
	r.set_year(t)
	board.past(t)
	if field.church_trip:field.show_tick(t)
	field.draw_frame()
	if t<Polar.JOIN:interface.slider.set_value_no_signal(11.+r.source_part)
	_feedback()

func _board_shot(t:float,lens:String,phase:float,elapsed:float)->void:
	if not board.visible:
		var above:bool=field.angle=="top"
		var pitch:float=field.top
		_clear_lenses()
		journey=Leg.OFF
		_open_urk(FIRST_YEAR,false)
		board.top=pitch
		board.set_camera("urk",above,.74 if pitch!=(1. if above else 0.) else 0.)
		valley_clock=-1.
		_journey_caption()
	moving_time=false
	work_playing=true
	play.text="Pauze"
	stop_at=-1.
	on_bult=t<FIRST_YEAR
	journey=Leg.BULT if on_bult else Leg.MODERN
	_journey_caption()
	if reis_tijd<_kaart_start+CROSSING:
		crossing_time=maxf(0.,reis_tijd-_kaart_start)
		board.picture.material=_dissolve
	else:_end_crossing()
	_chapter_view(lens,t,phase,elapsed)
	selected_date=t
	bult_timing=OLD_TIMES if on_bult else BULT_TIMES
	if on_bult:work_clock=LEAD-DURATION_V+_between(OLD_TIMES,t,1)
	elif t<1850.:work_clock=lerpf(LEAD,0.,(t-FIRST_YEAR)/18.)
	else:work_clock=_between(clock_knots,t,1)
	if t<1850.:
		var i:=_shore_stage(t)
		var u:=inverse_lerp(timeline_stages[i].date,timeline_stages[i+1].date,t)
		interface.slider.set_value_no_signal(ICE_OFFSET+EARLY_OFFSET+i+u)
	else:
		regional_position=position_for_date(t)
		interface.slider.set_value_no_signal(regional_position)
	board.approach_urk=clampf((t-1999.)/1.,0.,1.)
	board.present_position=clampf((t-2000.)/27.,0.,1.)
	_display_works_date()
	if lens=="ketel" and t==S.K_OPEN:
		board.bridges.apply_opening(phase)
		board.screen.render_target_update_mode=SubViewport.UPDATE_ONCE
	_sync_island_seek()
	_refresh_camera()

func _chapter_view(lens:String,t:float,phase:float,elapsed:float)->void:
	board.port_only=false
	board.touring=false
	board.via_dike=false
	board.from_village=false
	board.held_view=Vector3.ZERO
	var mode:="urk"
	if lens in ["ketel","ram","routes","follow","wijken","hele_urk"]:mode=lens
	if lens=="noord":
		mode="follow"
		board.held_view=board.NORTH
	elif lens=="ring":
		mode="polder"
		board.held_view=Vector3(12600.,38000.,-8000.)
	elif lens=="grens":
		board.held_view=Vector3(1300.,6200.,200.) if t>=2001. else Vector3(700.,3800.,0.)
	elif lens=="pomp":
		board.held_view=Vector3(669.,80.,548.)
	elif lens=="hele_urk" and t<2027.:
		mode="urk"
		board.held_view=board.DISTRICTS.hele_urk
	board.mode=mode
	board.amstel.patrol=lens=="amstel"
	board.pilot.lesson=lens=="pilot"
	board.fish.lesson=lens=="fish"
	board.dorp.lesson=lens=="dorp"
	board.eiland.lesson=lens=="eiland"
	board.polder.lesson=lens in ["polder","pomp"]
	board.polder.pompseconden=elapsed if lens=="pomp" else -1.
	board.leven.lesson=lens=="leven"
	board.groei.lesson=lens in ["groei","kade"]
	board.groei.harbour=lens=="kade"
	board.zee.lesson=lens=="zee"
	board.zee.seconds=phase
	board.grenzen.actief=lens=="grens"
	board.grenzen.jaar=floori(t)
	board.grenzen.seconden=elapsed

func _feedback()->void:
	super._feedback()
	if not _detail_copy.is_empty() and canvas.visible:
		_show_story(_detail_copy)
	if beeld<0 or journey==Leg.OFF or not canvas.visible:return
	if board.visible:
		interface.date_label.text=str(floori(selected_date)) if selected_date<MODERN_DATE else "Heden"
	_show_story(reis.shots[beeld].copy)

# Sort by the destination, never by the numerical command ID. The
# Saalien bookmarks are phases of a single undated reconstruction.
func _period_key(id:int)->float:
	var fixed:={1:-200000.,2:-148060.,PLAY_TILL:-148059.,270070:-148058.,270080:-148057.,
		270862:-148056.,270089:-148055.,270938:-148054.,260132:-130050.,3:-123050.,
		260115:-113050.,260070:-68050.,STEPPE_EXAMPLE:-41050.,260030:-28050.,260026:-24050.,
		260000:-23550.,250025:-23050.,250023:-21050.,4:-18050.,250017:-15050.,250015:-13050.,
		ALLEROD:-11550.,DRYAS:-10250.,250011:-9050.,PLAY_VALLEY:-9050.,5:-9000.,
		JAGERS:-7000.,DUNE_EXAMPLE:-5900.,MAP_EXAMPLE:-5770.,GROVE_EXAMPLE:-4400.,BANK_EXAMPLE:-4400.,
		PLAY_FARM:-4260.,FARM_EXAMPLE:-4210.,LEVEE_EXAMPLE:-4150.,HUNEBED:-3300.,BEKER:-2400.,
		PLAY_PEAT:-1500.,6:-250.,SILVER:1.,MELA:44.,7:100.,PEAT_EXAMPLE:800.,CHARTER:966.,8:1100.,
		AT_NAGELE:1120.,STRIPS:1140.,MOUNDS:1180.,URBAR:1225.,INVERSION:1315.,HANSE:1340.,NEIGHBOURS:1410.,
		PLAY_CHURCH:1350.,16:1385.,9:1570.,PLAY_BULT:1668.,LOTERIJ:1711.,
		10:1850.,PLAY_TOUR:1832.,280003:1832.,11:board.dates[4],12:board.dates[8],13:board.dates[16],
		14:2000.,15:2027.,HEEL_URK:2027.,OOST_URK:2027.,PLAY_ROADS:1946.,280001:1946.,280002:1964.5,
		19401114:1940.869,19401129:1940.91,19450805:1945.592,19450809:1945.603,
		19671011:1967.775,1967:board.dates[14],1968:board.dates[15],1956:board.dates[12],1957:board.dates[13]}
	if fixed.has(id):return fixed[id]
	if id>=GRENS and id<GRENS+GRENSJAREN.size():return GRENSJAREN[id-GRENS]
	if id>=200000 and id<210000:return 1.-id+200000.
	if id in MENU:return MENU[id][1]
	if id in ROAD_MARKS:return ROAD_MARKS[id][0]
	if id in CALLS:return _between(Voyage.TIMES,CALLS[id])
	if id in VISREIS_SEC:return _between(board.zee.TIMES,VISREIS_SEC[id])
	if id in FUTURE_SEC:return 2030.+FUTURE_SEC[id]
	for marks in [RIDGE_DATES,FLEVO_DATES,ALMERE_DATES,FIELD_DATES,COAST_DATES,WEST_DATES,AMSTERDAM_DATES,
			PILOT_DATES,FLEET_DATES,DORP_DATES,EILAND_DATES,POLDER_DATES,GROEI_DATES,KADE_DATES,LEVEN_DATES]:
		if marks.has(id):return marks[id]-(1. if marks[id]<0. else 0.)
	assert(id>=500 and id<2030,"Ontbrekende datum voor periode "+str(id))
	return _mark(id)

func _perioden()->void:
	book.add_item("7.000 v.Chr. · Jagers en verzamelaars",JAGERS)
	book.add_item("2.400 v.Chr. · De klokbekercultuur",BEKER)
	book.add_item("44 n.Chr. · Mela en het meer Flevo",MELA)
	book.add_item("1711 · De loterij voor de zeewering",LOTERIJ)
	for i in GRENSJAREN.size():book.add_item(str(int(GRENSJAREN[i]))+" · De grens van Urk",GRENS+i)
	var items:=[]
	for i in range(1,book.item_count):
		var id:int=book.get_item_id(i)
		if id<0:continue
		items.append([_period_key(id),i,id,book.get_item_text(i)])
	items.sort_custom(func(a,b):return a[0]<b[0] or (a[0]==b[0] and a[1]<b[1]))
	var prompt:String=book.get_item_text(0)
	book.clear()
	book.add_item(prompt,0)
	for item in items:
		if item[2]==PLAY_TOEKOMST:book.add_separator("Vooruitblik")
		book.add_item(item[3],item[2])
	book.select(0)

var _detail_copy:Array=[]

func _present_date()->void:
	if not self_driven and not _detail_copy.is_empty():
		_detail_copy=[]
		_voorbeeld("",0.)
		board.grenzen.actief=false
		field.regional.full_map=presentation.active
		field.regional.camps.view=Places.Site.NONE
	super._present_date()

func _book_date(index:int)->void:
	var id:=book.get_item_id(index)
	if id not in [JAGERS,BEKER,MELA,LOTERIJ] and not (id>=GRENS and id<GRENS+GRENSJAREN.size()):
		super._book_date(index)
		return
	_pause()
	_release_journey()
	book.select(0)
	if presentation.active:presentation.toggle()
	var t:=_period_key(id)
	if t<0.:t+=1.
	if id==LOTERIJ:
		_amsterdam(PILES)
		if presentation.active:presentation.toggle()
		_visit_lottery(t)
	elif id>=GRENS:
		_open_urk(t,false)
		_chapter_view("grens",t,0.,3.)
		selected_date=t
		_display_works_date()
	else:
		pick_year(t)
		_clear_lenses()
		var r=field.regional
		r.full_map=true
		r.p14.inspect=id==BEKER
		r.travel.inspect=id==MELA
		r.camps.view=Places.Site.HUNTERS if id==JAGERS else Places.Site.NONE
		field.move_to("region",field.angle,0.)
		field.draw_frame()
	for shot in reis.shots:
		if t>=shot.start and t<shot.finish:
			_detail_copy=shot.copy
			_voorbeeld(shot.lens,3.)
			_show_story(_detail_copy)
			break

func _visit_lottery(t:float)->void:
	work_clock=LEAD-DURATION_V+_between(bult_timing,t,1)
	_drive_works()

func _voorbeeld(lens:String,elapsed:float)->void:
	if not is_instance_valid(_illustratie):return
	var key:=lens if lens in ["beker","mela"] else ""
	if _kaartje==key and (key!="mela" or _illustratie_tijd==elapsed):return
	_kaartje=key
	_illustratie_tijd=elapsed
	_illustratie.queue_redraw()

func _teken_voorbeeld()->void:
	if _kaartje.is_empty() or not layers.enabled.habitation:return
	var c:=_illustratie
	var font:=ThemeDB.fallback_font
	var ink:=Color("faf3d8")
	var gold:=Color("efbb60")
	var sea:=Color("102f39ed")
	var origin:=Vector2(12.,c.size.y-162.)
	if _kaartje=="mela":
		var width:=minf(336.,c.size.x-24.)
		var box:=Rect2(Vector2(12.,c.size.y-87.),Vector2(width,74.))
		c.draw_rect(box,sea)
		c.draw_string(font,box.position+Vector2(12,21),"Mela  ·  schematische verbinding",HORIZONTAL_ALIGNMENT_LEFT,width-18.,14,ink)
		var start:=box.position+Vector2(44,40)
		var gap:=(width-88.)/2.
		for i in 3:
			var p:=start+Vector2(i*gap,0.)
			if i<2:
				c.draw_line(p,p+Vector2(gap,0),Color("8abebf"),2.,true)
				c.draw_polyline(PackedVector2Array([p+Vector2(gap-18,-4),p+Vector2(gap-12,0),p+Vector2(gap-18,4)]),ink,2.,true)
			c.draw_circle(p,4.,gold)
			c.draw_string(font,p+Vector2(-42,23),["Rijntak","Flevo","Zee"][i],HORIZONTAL_ALIGNMENT_CENTER,84,14,ink)
		c.draw_circle(start+Vector2(fmod(_illustratie_tijd,6.)*gap/3.,0),4.,ink)
		return
	c.draw_rect(Rect2(origin,Vector2(140,148)),sea)
	c.draw_string(font,origin+Vector2(0,22),"Klokbeker",HORIZONTAL_ALIGNMENT_CENTER,140,16,ink)
	var p:=origin+Vector2(70,38)
	var contour:=PackedVector2Array()
	var widths:=[40.,27.,26.,35.,38.,32.,19.]
	for i in widths.size():contour.append(p+Vector2(-widths[i],i*15.))
	for i in range(widths.size()-1,-1,-1):contour.append(p+Vector2(widths[i],i*15.))
	c.draw_colored_polygon(contour,Color("c58150"))
	for i in range(1,6):
		var dx:float=widths[i]-3.
		for n in [-1,1]:
			var y:=float(i*15+n*4)
			c.draw_line(p+Vector2(-dx,y),p+Vector2(dx,y),gold,1.6,true)
		for j in 10:
			var x:float=-dx+j*dx/5.
			c.draw_line(p+Vector2(x,i*15-4),p+Vector2(x+dx/5.,i*15+4),sea,1.1,true)
	c.draw_line(p-Vector2(40,0),p+Vector2(40,0),ink,3.,true)
