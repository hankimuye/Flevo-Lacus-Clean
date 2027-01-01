extends "res://scripts/landschap_05Z.gd"

const Reis=preload("res://scripts/reis_07C.gd")
const Startscherm=preload("res://scripts/startscherm_07C.gd")
const Gewesten=preload("res://scripts/gewesten_07C.gd")
# Map and story bookmarks share a shot with the tour, including its text,
# lens and reading time. These dates each identify a single shot start.
const HEREN:={280240:1000,280241:1080,280242:1280,280243:1300,280244:1328,
	280245:1331,280246:1315,280247:1364,280248:1381,280249:1412,280250:1415,
	280251:1439,280252:1476,280253:1479,280254:1567,280255:1599,280256:1600,
	280257:1616,280258:1644,280259:1660,
	280271:970,280272:1339,280273:1386,280274:1559}
const VIKINGEN:=280270
const KEULEN_REIS:=280260
const KEULEN_ZUTPHEN:=280261
const KEULEN_TERUG:=280262
const KEULEN_MENU:=[KEULEN_REIS,KEULEN_ZUTPHEN,KEULEN_TERUG]
var keulen:=preload("res://scripts/keulen_kaart_07C.gd").new()
const IJSVLET:=280275
const DIENEN:=280263
const RAMPJAAR:=280264
const MONUMENT:=280265
const KORT_OVERZICHT:=280266
var vissersleed:=preload("res://scripts/vissersleed_07C.gd").new()
var _deelreizen:={}
var _deel_id:=-1
var bagger:=preload("res://scripts/baggermolen_07C.gd").new()
var dienen:=preload("res://scripts/dienen_kaart_07C.gd").new()
var _kort_begin:=-1.
var _kort_eind:=-1.
var _via_zutphen:=false
var gewesten:=Gewesten.new()
var _vrije_kaart:=false

const JAGERS:=280224
const BEKER:=280225
const MELA:=280226
const LOTERIJ:=280227
const BOEK:=280269
const BOEK_BEGIN:=1711.5
var trouwboek:=preload("res://scripts/trouwboek_07C.gd").new()
const ELTEN:=280228
const OTTO_BEELD=preload("res://assets/otto_966.webp")
const GRENS:=280230
const GRENSJAREN:=[1950.25,1963.42,1978.34,1992.,2001.,2019.]
const OLD_TIMES:=[[0.,1617.68],[10.,1668.],[DURATION_V,1832.]]
var _hoofdroute:=Reis.new()
var reis:=_hoofdroute
var reis_tijd:=-1.
var _kaart_start:=0.
var _sleep_actief:=false
var _hervat:=false
var _ijsduur:=Reis.INTRO
var _kaartwaarde:=0.
var beeld:=-1
var _kaartje:=""
var _illustratie:=Control.new()
var _illustratie_tijd:=0.
var mac_viewer

func _ruler_pixels_per_metre()->float:
	if not is_instance_valid(mac_viewer):return super._ruler_pixels_per_metre()
	# A bookmark can change the camera before the next render tick.
	return mac_viewer.pane.y/mac_viewer.surface._wide_span(field.regional.camera)

func _fit()->void:
	if is_instance_valid(mac_viewer):
		if not presentation.active:mac_viewer.layout()
	else:
		super._fit()

func _ready()->void:
	# Only the application launch owns the window. An atlas instantiated
	# inside a different scene must not take over its host's display.
	var title:Startscherm
	if get_tree().current_scene==self:
		title=Startscherm.new()
		var mode:=process_mode
		process_mode=Node.PROCESS_MODE_DISABLED
		add_child(title)
		await title.before_build()
		process_mode=mode
	super._ready()
	if not unified or not board.view_ready:
		if title:title.queue_free()
		return
	reis.build(board)
	_deelreizen={
		RAMPJAAR:{"date":Reis.STORM,"start":reis.ramp_start,"end":reis.ramp_eind,
			"title":"1883 · De storm op de Noordzee","left":"Storm","right":"Op Urk"},
		IJSVLET:{"date":1903.1,"start":reis.vlet_start,"end":reis.vlet_eind,
			"title":"Rond 1900 · Met de ijsvlet naar Kampen","left":"Urk","right":"Kampen"},
		DIENEN:{"date":1920.,"start":reis.dienen_start,"end":reis.dienen_eind,
			"title":"1920 · Een dienstmeisje naar Amsterdam","left":"Urk","right":"Amsterdam"},
		MONUMENT:{"date":Reis.ONTHULLING,"start":reis.monument_start,"end":reis.monument_eind,
			"title":"1968 · Het Vissersmonument","left":"Namen","right":"Beeld"}
	}
	for shot in reis.shots:
		if shot.lens=="vikingen":
			_deelreizen[VIKINGEN]={"date":shot.start,"start":shot.at,"end":shot.at+shot.seconds,
				"title":"9e eeuw · Een Vikingschip op het Almere","left":"Begin","right":"Einde"}
		if shot.start==OLD_TIMES[0][1]:_kaart_start=shot.at
		if shot.lens=="bagger":
			_deelreizen[U_MOLEN]={"date":shot.start,"start":shot.at,"end":shot.at+shot.seconds,
				"title":"1937 · De baggermolen in werking","left":"Werkhaven","right":"Dijk"}
			break
	_perioden()
	# Range.share propagates the value but not the start/end of a drag.
	var controls:Array=[interface.slider,presentation.slider,fine_year,seek]
	if is_instance_valid(ios_viewer):controls.append(ios_viewer.clock)
	for control in controls:
		control.drag_started.connect(_begin_drag)
		control.drag_ended.connect(_finish_drag)
	# The mobile camera changes aspect ratio, but the atlas field still
	# uses a stretched 16:9 canvas. Draw the insets in screen points.
	var illustration_parent:Control=ios_viewer.map if is_instance_valid(ios_viewer) else field
	illustration_parent.add_child(_illustratie)
	_illustratie.mouse_filter=Control.MOUSE_FILTER_IGNORE
	_illustratie.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_illustratie.draw.connect(_teken_voorbeeld)
	_illustratie.resized.connect(_illustratie.queue_redraw)
	field.add_child(gewesten)
	field.add_child(keulen)
	board.add_child(dienen)
	board.add_child(bagger)
	board.add_child(vissersleed)
	if is_instance_valid(ios_viewer):
		# Rotating can move the safe bounds without resizing the full map.
		ios_viewer.map_layout_changed.connect(_illustratie.queue_redraw)
		trouwboek.mobiel=ios_viewer
	board.add_child(trouwboek)
	layers.areas.toggled.connect(_kies_gewesten)
	presentation.hud.visibility_changed.connect(_gewesten_formaat)
	if not is_instance_valid(ios_viewer) and (OS.has_feature("macos") or "--mac-preview" in OS.get_cmdline_user_args()):
		mac_viewer=preload("res://scripts/mac_viewer.gd").new()
		add_child(mac_viewer)
		mac_viewer.install(self)
	_feedback()
	if title:
		move_child(title,-1)
		await title.after_build()

func _gewesten_formaat()->void:
	for kaart in [keulen,dienen,vissersleed,bagger]:
		kaart.expanded=presentation.active
		kaart.formaat()
	gewesten.expanded=presentation.active
	gewesten.queue_redraw()

func _map_style(on:bool)->void:
	super._map_style(on)
	# Leaving presentation mode normally clears temporary camera views.
	# During a pause no playback tick would restore the camera.
	if not on and journey!=Leg.OFF and beeld>=0:
		var r=field.regional
		match reis.shots[beeld].lens:
			"vaart":r.voyage.inspect=true
			"vikingen","almere","otto":r.early.inspect=true
			_:return
		r.full_map=true
		field.draw_frame()

func _kies_gewesten(on:bool)->void:
	_vrije_kaart=on
	layers.areas.set_pressed_no_signal(on)
	gewesten.select(Gewesten.at(selected_date) if on else "")
	layers.close()

func _vrije_gewesten()->void:
	if not is_instance_valid(layers.areas):return
	var available:bool=journey==Leg.OFF and not board.visible and field.shown_source=="model" and not Gewesten.at(selected_date).is_empty()
	layers.offer_areas(available)
	if not _vrije_kaart:return
	if not available:
		_vrije_kaart=false
		gewesten.select("")
	else:gewesten.select(Gewesten.at(selected_date))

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
	if _deelreizen.has(_deel_id):
		var clip:Dictionary=_deelreizen[_deel_id]
		seek.get_parent().get_child(0).text=clip.left
		seek.get_parent().get_child(1).text=clip.right
		seek.tooltip_text=clip.title
		seek.set_value_no_signal(inverse_lerp(_kort_begin,_kort_eind,reis_tijd)*seek.max_value)
		return
	seek.get_parent().get_child(0).text="1617"
	seek.get_parent().get_child(1).text="2040"
	seek.tooltip_text="Van de eerste vuurbaak tot een mogelijk Urk in 2040."
	seek.set_value_no_signal(inverse_lerp(_kaart_start,reis.duration,reis_tijd)*seek.max_value)

# Godot may emit value_changed before drag_started on a track click.
# Remember the running state only once, including for a drag across maps.
func _hold_seek()->void:
	if moving_time or work_playing or _wait_for_region:
		_hervat=true
		_pause()

func _begin_drag()->void:
	_sleep_actief=true
	_hold_seek()

func _finish_drag(_changed:bool)->void:
	_sleep_actief=false
	_resume_seek()

func _resume_seek()->void:
	if not _hervat or _sleep_actief or has_pending:return
	_hervat=false
	if moving_time or work_playing or not canvas.visible:return
	if journey==Leg.OFF and selected_date>=MODERN_DATE and not on_bult:return
	if _kort_begin>=0. and travel_seconds>=_reisduur():return
	_play()

func _process(delta:float)->void:
	super._process(delta)
	# Keyboard / wheel changes have no drag_ended. Ordinary timeline
	# requests also need the underlying pending date to be applied first.
	_resume_seek()
	if is_instance_valid(_illustratie):
		_illustratie.visible=layers.enabled.habitation and not _kaartje.is_empty()
		bagger.visible=bagger.actief and layers.enabled.habitation

func _journey_caption()->void:
	super._journey_caption()
	if journey==Leg.OFF:
		journey_button.tooltip_text="Van de ijstijden tot nu, met een vooruitblik op 2040. Pauzeer met de spatiebalk."

func _toggle_journey()->void:
	if journey==Leg.OFF:
		_ijsduur=Reis.INTRO
		_vrije_kaart=false
		_detail_copy=[]
		_voorbeeld("",0.)
	super._toggle_journey()

# A standalone visit has its own slider and clock origin. The longer
# Cologne route also uses its own set of shots, one for each stop.
func _reisduur()->float:
	return _kort_eind-_kort_begin if _kort_begin>=0. else _ijsduur+reis.duration

func _open_deelreis(id:int)->void:
	_pause()
	_release_journey()
	_hide_references()
	_cancel_orbit()
	overview_requested=false
	lock_target=0.
	field.regional.lock_amount=0.
	steady_view.set_pressed_no_signal(false)
	book.select(0)
	if _deelreizen.has(id):
		var clip:Dictionary=_deelreizen[id]
		if id==VIKINGEN:
			var above:bool=board.overhead if board.visible else field.angle=="top"
			pick_year(clip.date)
			field.move_to("region","top" if above else "tilt",0.)
		else:
			_open_urk(clip.date,false)
		_deel_id=id
		_kort_begin=clip.start
		_kort_eind=clip.end
	else:
		var above:bool=board.overhead if board.visible else field.angle=="top"
		pick_year(1225.)
		field.move_to("region","top" if above else "tilt",0.)
		reis=Reis.new()
		reis.bouw_keulen()
		_kort_begin=reis.keulen_terug if id==KEULEN_TERUG else reis.keulen_start
		_kort_eind=reis.keulen_eind
		_via_zutphen=id==KEULEN_ZUTPHEN
	_kaartwaarde=interface.slider.value
	_seek_trip(0.)
	_play()

func _refresh_transport()->void:
	if _kort_begin>=0.:travel_seconds=minf(travel_seconds,_reisduur())
	super._refresh_transport()
	interface.endpoint_row.get_child(-1).text="2040" if journey!=Leg.OFF and _kort_begin<0. else "Heden"
	if journey!=Leg.OFF and reis.duration>0.:
		_sync_reis()

func _sync_reis()->void:
	# Several animations share a date. Only elapsed time gives each one
	# its own place on the slider, including the holds at 1225 and 1975.
	var seconds:=travel_seconds if reis_tijd<0. else _ijsduur+reis_tijd
	if _kort_begin>=0.:seconds=reis_tijd-_kort_begin
	interface.slider.set_value_no_signal(interface.slider.max_value*seconds/_reisduur())

func _request_slider(p:float)->void:
	_hold_seek()
	if journey==Leg.OFF:
		super._request_slider(p)
		return
	_seek_trip((p/interface.slider.max_value)*_reisduur())

func _keyboard_date(key:int,control:bool)->void:
	if journey==Leg.OFF:
		super._keyboard_date(key,control)
		return
	var delta:=60. if control or key in [KEY_PAGEUP,KEY_PAGEDOWN] else 5.
	if key in [KEY_LEFT,KEY_DOWN,KEY_PAGEDOWN]:delta*= -1.
	var target:=travel_seconds+delta
	if key==KEY_HOME:target=0.
	if key==KEY_END:target=_reisduur()
	_hold_seek()
	_seek_trip(target)

func _seek_works(value:float)->void:
	_hold_seek()
	if journey==Leg.OFF or reis_tijd<0.:
		super._seek_works(value)
		return
	var u:=clampf(value/seek.max_value,0.,1.)
	_seek_trip(u*_reisduur() if _kort_begin>=0. else _ijsduur+lerpf(_kaart_start,reis.duration,u))

func _pick_local_year(y:float)->void:
	_hold_seek()
	if journey==Leg.OFF:
		super._pick_local_year(y)
		return
	# This particular slider is labelled in years. Some shots use the
	# non-linear calendars of the individual chapters.
	for shot in reis.shots:
		if y<shot.start or y>=shot.finish:continue
		var lo:=0.
		var hi:=1.
		for i in 20:
			var mid:=(lo+hi)*.5
			if _shot_year(shot,mid)<y:lo=mid
			else:hi=mid
		_seek_trip(_ijsduur+shot.at+hi*shot.seconds)
		return

func _seek_trip(seconds:float)->void:
	var above:bool=board.overhead if board.visible else field.angle=="top"
	_pause()
	_end_crossing()
	has_pending=false
	_trail.clear()
	travel_seconds=clampf(seconds,0.,_reisduur())
	if _kort_begin>=0.:
		_tour_restore(minf(_kort_begin+travel_seconds,_kort_eind-.001),above)
	elif travel_seconds>=_ijsduur:
		# A direct jump bypasses the normal end of the ice demonstration.
		if episode_active:
			episode_active=false
			episode.hide()
			source_button.hide()
		_tour_restore(travel_seconds-_ijsduur,above)
	else:
		# Reset both models when dragging backwards across the handover.
		_clear_chapters()
		_clear_lenses()
		journey=Leg.OFF
		field.church_trip=false
		field.guided=false
		valley_clock=-1.
		var m:=Moment.new()
		m.leg=Leg.ICE
		var intro:=travel_seconds*Reis.INTRO/_ijsduur
		m.clock=_between(Reis.ICE_DATES,intro)
		if intro>=Reis.ICE_PHASES[0][0] and intro<Reis.ICE_PHASES[-1][0]:
			m.phase=_between(Reis.ICE_PHASES,intro)
		_restore_landscape(m,above)
		journey=Leg.ICE
		_journey_caption()
		_feedback()
		_start_passage()
		_kaartwaarde=interface.slider.value
	_pause()
	_record_moment()
	_refresh_transport()

func _rewind()->void:
	# Just after a seek the previous ten seconds need not be in the trail.
	if journey!=Leg.OFF and (_trail.is_empty() or _trail[0].seconds>maxf(0.,travel_seconds-REPLAY_SECONDS)):
		_hold_seek()
		_seek_trip(travel_seconds-REPLAY_SECONDS)
		_resume_seek()
		return
	super._rewind()

func _local_stops()->Array:
	if reis_tijd>=0. and journey!=Leg.OFF and not board.morgen.lesson:return []
	return super._local_stops()

func _visit(y:int)->void:
	if journey==Leg.OFF or not board.morgen.lesson:
		super._visit(y)
		return
	# Scenario shortcuts refer to the short animation. Map its seconds
	# back to the full itinerary, which also includes time for reading.
	var index:=bult_buttons.keys().find(y)
	if index<0:return
	var target:float=FUTURE_SEC[FUTURE_STOPS[index]]
	for shot in reis.shots:
		if shot.lens!="toekomst" or target>shot.action.y:continue
		var u:=inverse_lerp(shot.action.x,shot.action.y,target)
		_seek_trip(_ijsduur+shot.at+u*shot.seconds)
		return

func _toggle_port()->void:
	if reis_tijd>=0.:
		_pause()
		_release_journey()
	super._toggle_port()

# The main button, Space and the enlarged map share this entry point.
# _toggle_journey sets Leg.ICE before asking _play to run the clock.
func _start_volledige_reis()->bool:
	return journey==Leg.OFF and selected_date==_opening_year() and not _ordinary_story \
		and not (moving_time or work_playing or episode_active or has_pending or _wait_for_region)

func _play()->void:
	if _start_volledige_reis():
		_toggle_journey()
		return
	if _kort_begin>=0. and not moving_time and travel_seconds>=_reisduur():_seek_trip(0.)
	if journey==Leg.OFF and _vrije_kaart:_kies_gewesten(false)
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
		_ijsduur=travel_seconds
		reis_tijd=0.
	if _kort_begin>=0. and reis_tijd+seconds>=_kort_eind:
		_render_tour(_kort_eind-.001)
		_pause()
		return true
	if reis_tijd+seconds>=reis.duration:
		# Hold the 1924/2040 comparison. From here the independent
		# scenario can be explored again, or the viewer can return to now.
		travel_seconds=_reisduur()
		_render_tour(reis.duration)
		_pause()
		_release_journey()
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
		"ijsvlet":
			# The route is a reconstruction, not a two-year voyage.
			if _deel_id==IJSVLET:return shot.start
			return lerpf(shot.start,shot.finish,smoothstep(39.6,44.,lerpf(shot.action.x,shot.action.y,u)))
		"bagger":
			# Stay at the vessel during the cutaway. Recover the tow and
			# the original end of the harbour shot before the dike scene.
			path=board.polder.TIMES
			u=.28*smoothstep(0.,.26,u)+.72*smoothstep(.71,1.,u)
		"polder":path=board.polder.TIMES
		"eiland":path=board.eiland.TIMES
		"leven":path=board.leven.TIMES
		"fish":path=board.fish.TIMES
		"dorp":path=board.dorp.TIMES
		"amstel":path=board.amstel.TIMES
		"pilot":path=board.pilot.TIMES
		"flevo","mela":path=FLEVO_TIMES
		"almere","otto":path=ALMERE_TIMES
		"rug","beker":path=RIDGE_TIMES
	if path.is_empty() or shot.start<path[0][1] or shot.finish>path[-1][1]:
		return lerpf(shot.start,shot.finish,u)
	var begin:=_between(path,shot.start,1)
	var end:=_between(path,shot.finish,1)
	return clampf(_between(path,lerpf(begin,end,u)),shot.start,shot.finish)

func _render_tour(seconds:float)->void:
	reis_tijd=seconds
	var previous:=beeld
	if beeld<0 or seconds<reis.shots[beeld].at:beeld=0
	while beeld+1<reis.shots.size() and seconds>=reis.shots[beeld+1].at:beeld+=1
	var shot:=reis.shots[beeld]
	var elapsed:=seconds-shot.at
	# Avoid rounding the last 110-second marker down by a fraction of a
	# tick. The local replay controller checks that exact endpoint.
	var fraction:=1. if seconds>=reis.duration else clampf(elapsed/shot.seconds,0.,1.)
	var t:=_shot_year(shot,fraction)
	var phase:=lerpf(shot.action.x,shot.action.y,fraction)
	if shot.start<OLD_TIMES[0][1] or shot.lens=="west":
		_landscape_shot(t,shot.lens,phase,beeld!=previous)
	else:
		_board_shot(t,shot.lens,phase,elapsed)
	_voorbeeld(shot.lens,elapsed,shot.start)
	if shot.lens in ["keulen_heen","keulen_terug"]:
		var terug:=shot.lens=="keulen_terug"
		var leg_time:=seconds-(reis.keulen_terug if terug else reis.keulen_start)
		keulen.toon(terug,int(shot.action.x),elapsed,shot.copy[2],_via_zutphen,leg_time,fraction if _kort_begin<0. else -1.)
	elif shot.lens=="bagger":
		bagger.toon(elapsed,shot.copy[2],layers.enabled.habitation)
	elif shot.lens=="dienen":
		dienen.toon(seconds-reis.dienen_start,shot.copy[2])
	elif shot.lens in vissersleed.SCENES:
		vissersleed.toon(shot.lens,elapsed,shot.seconds,shot.copy[2],seconds-reis.monument_start)
	_show_shot(shot)
	_kaartwaarde=interface.slider.value
	_sync_reis()

func _show_shot(shot:Reis.Shot)->void:
	# A standalone visit has no previous scene to refer back to.
	if shot.terugblik and _kort_begin<0.:
		_show_story(["INTUSSEN · "+str(floori(shot.start)),shot.copy[1],shot.copy[2]])
	else:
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
	r.viking.inspect=false
	r.viking.guided=false
	r.peat_farms.inspect=false
	r.coast.inspect=false
	r.voyage.inspect=false
	r.follow_passage=false
	field.islet.active=false
	field.guided=false
	field.church_trip=false
	_voorbeeld("",0.)

func _clear_chapters()->void:
	board.reisbeeld=Vector4.ZERO
	board.ijstocht.clear(board)
	board.amstel.patrol=false
	board.groei.harbour=false
	for node in [board.pilot,board.fish,board.dorp,board.eiland,board.polder,board.groei,board.leven,board.zee]:
		node.lesson=false
	board.grenzen.actief=false
	board.polder.pompseconden=-1.
	board.polder.baggerseconden=-1.

func _release_journey()->void:
	if journey!=Leg.OFF:
		_deel_id=-1
		_kort_begin=-1.
		_kort_eind=-1.
		_via_zutphen=false
		reis=_hoofdroute
		interface.slider.set_value_no_signal(_kaartwaarde)
	if journey!=Leg.OFF and reis_tijd>=0.:
		reis_tijd=-1.
		beeld=-1
		_clear_lenses()
		var winter:bool=board.ijstocht.lesson
		_clear_chapters()
		if board.visible:
			# Stopping in a close view of the lead would leave only water.
			if winter:
				board.held_view=Vector3.ZERO
				board.current=board.target()
			board.touring=false
			board.held_view=Vector3.ZERO if board.morgen.lesson else board.current
			board.set_projection()
			if board.morgen.lesson:_sync_island_seek()
		else:field.draw_frame()
	super._release_journey()

func _landscape_shot(t:float,lens:String,phase:float,new_shot:bool)->void:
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
	r.early.inspect=lens in ["almere","otto","vikingen"]
	r.viking.inspect=lens=="vikingen"
	r.viking.guided=r.early.inspect and t>=800. and t<960.
	r.viking.progress=phase
	r.peat_farms.inspect=lens=="erven"
	r.coast.inspect=lens=="kust"
	r.voyage.inspect=lens=="vaart"
	r.voyage.seconds=phase
	field.islet.active=lens=="west"
	field.islet.moment=t
	field.church_trip=field.islet.active
	field.guided=field.church_trip
	# The independent short chapter must not expire during a guided pause.
	valley_clock=-1.
	counter=t
	# All prehistoric sites share one regional camera. Its position follows
	# the date across chapter boundaries, including after a backward seek.
	var area:="urk" if lens=="west" else "region"
	# Keep manual zoom until the next shot. Its subject may be elsewhere.
	if new_shot and (field.area!=area or field.goal_depth!=(1. if area=="urk" else 0.)):
		field.move_to(area,field.angle,0.)
	field.guided=field.church_trip
	moving_time=true
	self_driven=true
	if selected_date!=floorf(t):apply_date(floorf(t))
	else:interface.slider.set_value_no_signal(_kaartwaarde)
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
	on_bult=t<FIRST_YEAR or lens=="toekomst"
	journey=Leg.BULT if t<FIRST_YEAR else Leg.MODERN
	_journey_caption()
	if reis_tijd<_kaart_start+CROSSING:
		crossing_time=maxf(0.,reis_tijd-_kaart_start)
		board.picture.material=_dissolve
	else:_end_crossing()
	_chapter_view(lens,t,phase,elapsed)
	reis.camera.apply(board,reis_tijd)
	selected_date=t
	bult_timing=OLD_TIMES if on_bult else BULT_TIMES
	if board.morgen.lesson:
		# The survey stays at its last real date. The scenario has a
		# separate calendar and a local clock for replay after the end.
		bult_timing=[[0.,MODERN_DATE],[DURATION_V,MODERN_DATE]]
		work_clock=LEAD-DURATION_V+phase
	elif on_bult:work_clock=LEAD-DURATION_V+_between(OLD_TIMES,t,1)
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
	board.reisbeeld=Vector4.ZERO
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
	# Prepare hidden assets in small batches as the view settles over Urk.
	if lens=="wijken" and elapsed>=9.6:board.morgen.prepare(board)
	if lens=="toekomst":
		board.morgen.lesson=true
		board.morgen.seek(phase)
	elif board.morgen.lesson:
		board.morgen.reset(board)
	board.amstel.patrol=lens=="amstel"
	board.pilot.lesson=lens=="pilot"
	board.fish.lesson=lens=="fish"
	board.dorp.lesson=lens=="dorp"
	board.eiland.lesson=lens=="eiland"
	board.polder.lesson=lens in ["polder","pomp","bagger"]
	board.polder.baggerseconden=elapsed if lens=="bagger" else -1.
	board.polder.pompseconden=elapsed if lens=="pomp" else -1.
	board.leven.lesson=lens=="leven"
	board.ijstocht.lesson=lens=="ijsvlet"
	board.ijstocht.seconds=phase if board.ijstocht.lesson else 0.
	# In the standalone version the clock ends on the completed route.
	if lens=="ijsvlet" and _deel_id==IJSVLET:
		board.ijstocht.seconds=minf(phase,board.ijstocht.TERUG)
	board.groei.lesson=lens in ["groei","kade"]
	board.groei.harbour=lens=="kade"
	board.zee.lesson=lens=="zee"
	board.zee.seconds=phase
	board.grenzen.actief=lens=="grens"
	board.grenzen.jaar=floori(t)
	board.grenzen.seconden=elapsed

# The overview also stops at the two charters. A single ordinary tick can
# otherwise step over 966 and 968. The guided route has its own shot clock.
func _next_counter(delta:float)->float:
	var overview:bool=journey==Leg.OFF and valley_clock<0. and field.area=="region" and not field.joining
	if overview and counter>=966. and counter<1000.:
		var step:=clampf(_frame_seconds if _frame_seconds>=0. else delta,0.,.25)
		if counter<968.:return minf(968.,counter+step*2./26.)
		return minf(1000.,counter+step*32./20.)
	var value:=super._next_counter(delta)
	if overview and counter<966. and value>=965.5:return 966.
	return value

func _reading_span()->float:
	if journey==Leg.OFF and valley_clock<0. and selected_date>=966. and selected_date<1000.:return 0.
	return super._reading_span()

func _feedback()->void:
	super._feedback()
	# The original polder chapter and its Bagger shortcut have a shorter
	# clock. Show the same mechanism there, including after a local seek.
	if journey==Leg.OFF and bagger.is_inside_tree():
		if board.visible and on_bult and board.polder.lesson and board.year>=1937.04 and board.year<1938.16:
			var u:=inverse_lerp(board.polder.clock(1937.04),board.polder.clock(1938.16),board.polder.clock(board.year))
			bagger.toon(u*Reis.BAGGER_DUUR,board.polder.story(board.year)[2],layers.enabled.habitation)
		elif bagger.actief:bagger.sluit()
	if unified and is_instance_valid(presentation.play):
		var tip:="Afspelen of pauzeren bij het gekozen jaar (spatiebalk)"
		if journey!=Leg.OFF:tip="Pauzeer of vervolg de reis (spatiebalk)"
		elif _start_volledige_reis():
			tip="Start de hele reis · %d min bij 1× (spatiebalk)"%roundi((Reis.INTRO+reis.duration)/60.)
		elif _ordinary_story:tip="Pauzeer of vervolg het overzicht (spatiebalk)"
		if play.tooltip_text!=tip:
			play.tooltip_text=tip
			presentation.play.tooltip_text=tip
	if unified and is_instance_valid(gewesten) and gewesten.is_inside_tree():_vrije_gewesten()
	if journey==Leg.OFF and _detail_copy.is_empty() and unified and canvas.visible:
		var ledger:bool=not board.visible and field.area=="region" and field.shown_source=="model" and not field.regional.early.inspect
		if ledger and selected_date>=966. and selected_date<(1000. if _ordinary_story else 985.):
			_show_story(Reis.KEULEN if selected_date<968. else Reis.ELTEN)
			_voorbeeld("otto" if selected_date<968. else "",0.)
		elif _kaartje=="otto":_voorbeeld("",0.)
	if journey==Leg.ICE and reis_tijd<0. and canvas.visible:
		_kaartwaarde=interface.slider.value
	if not _detail_copy.is_empty() and canvas.visible:
		_show_story(_detail_copy)
	if beeld<0 or journey==Leg.OFF or not canvas.visible:return
	if board.visible and not board.morgen.lesson:
		interface.date_label.text=str(floori(selected_date)) if selected_date<MODERN_DATE else "Heden"
		if board.ijstocht.lesson and board.ijstocht.seconds<=board.ijstocht.TERUG:
			interface.date_label.text="Rond 1900"
	_show_shot(reis.shots[beeld])

# Sort by the destination, never by the numerical command ID. The
# Saalien bookmarks are phases of a single undated reconstruction.
func _period_key(id:int)->float:
	var fixed:={KORT_OVERZICHT:-200000.,1:-200000.,2:-148060.,PLAY_TILL:-148059.,270070:-148058.,270080:-148057.,
		270862:-148056.,270089:-148055.,270938:-148054.,260132:-130050.,3:-123050.,
		260115:-113050.,260070:-68050.,STEPPE_EXAMPLE:-41050.,260030:-28050.,260026:-24050.,
		260000:-23550.,250025:-23050.,250023:-21050.,4:-18050.,250017:-15050.,250015:-13050.,
		ALLEROD:-11550.,DRYAS:-10250.,250011:-9050.,PLAY_VALLEY:-9050.,5:-9000.,
		JAGERS:-7000.,DUNE_EXAMPLE:-5900.,MAP_EXAMPLE:-5770.,GROVE_EXAMPLE:-4400.,BANK_EXAMPLE:-4400.,
		PLAY_FARM:-4260.,FARM_EXAMPLE:-4210.,LEVEE_EXAMPLE:-4150.,HUNEBED:-3300.,BEKER:-2400.,
		PLAY_PEAT:-1500.,6:-250.,SILVER:1.,MELA:44.,7:100.,PEAT_EXAMPLE:800.,CHARTER:966.,ELTEN:968.,8:1100.,
		AT_NAGELE:1120.,STRIPS:1140.,MOUNDS:1180.,URBAR:1225.,INVERSION:1315.,HANSE:1340.,NEIGHBOURS:1410.,
		PLAY_CHURCH:1350.,16:1385.,9:1570.,PLAY_BULT:1668.,LOTERIJ:1711.,BOEK:BOEK_BEGIN,
		10:1850.,PLAY_TOUR:1832.,280003:1832.,11:board.dates[4],12:board.dates[8],13:board.dates[16],
		14:2000.,15:2027.,HEEL_URK:2027.,OOST_URK:2027.,PLAY_ROADS:1946.,280001:1946.,280002:1964.5,
		19401114:1940.869,19401129:1940.91,19450805:1945.592,19450809:1945.603,
		19671011:1967.775,1967:board.dates[14],1968:board.dates[15],1956:board.dates[12],1957:board.dates[13]}
	if _deelreizen.has(id):return _deelreizen[id].date
	if id in KEULEN_MENU or id==PLAY_VISIT:return 1225.
	if HEREN.has(id):return HEREN[id]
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
	book.add_item("968 · Wichman en het klooster in Elten",ELTEN)
	book.add_item("1711 · De loterij voor de zeewering",LOTERIJ)
	book.add_item("1711 · Het boek van Van Diepen",BOEK)
	for i in GRENSJAREN.size():book.add_item(str(int(GRENSJAREN[i]))+" · De grens van Urk",GRENS+i)
	for id:int in HEREN:
		for shot in reis.shots:
			if shot.start!=HEREN[id]:continue
			var prefix:="Gewesten · " if Gewesten.PAGES.has(shot.lens) else ""
			book.add_item(str(HEREN[id])+" · "+prefix+shot.copy[1],id)
			break
	book.set_item_text(book.get_item_index(PLAY_VISIT),"Rond 1225 · Speel de aankomst op Urk af")
	book.add_item("1225 · Keulen – Urk en terug via Deventer",KEULEN_REIS)
	book.add_item("1225 · Keulen – Urk en terug via Zutphen",KEULEN_ZUTPHEN)
	book.add_item("1225 · Terugreis van Urk naar Keulen",KEULEN_TERUG)
	for id:int in _deelreizen:
		var existing:=book.get_item_index(id)
		if existing>=0:book.set_item_text(existing,_deelreizen[id].title)
		else:book.add_item(_deelreizen[id].title,id)
	var items:=[]
	for i in range(1,book.item_count):
		var id:int=book.get_item_id(i)
		if id<0:continue
		# Group the two starts before the arrival, the return after it.
		var rank:=KEULEN_MENU.find(id)-2 if id in [KEULEN_REIS,KEULEN_ZUTPHEN] else i
		items.append([_period_key(id),rank,id,book.get_item_text(i)])
	items.sort_custom(func(a,b):return a[0]<b[0] or (a[0]==b[0] and a[1]<b[1]))
	var prompt:String=book.get_item_text(0)
	book.clear()
	book.add_item(prompt,0)
	book.add_item("Kort overzicht · 27 min",KORT_OVERZICHT)
	for item in items:
		if item[2]==PLAY_TOEKOMST:book.add_separator("Vooruitblik")
		book.add_item(item[3],item[2])
	book.select(0)

var _detail_copy:Array=[]

func _on_regional_resize()->void:
	# Een nieuw vensterformaat is geen keuze voor een ander jaar.
	if regional_active and (journey!=Leg.OFF or not _detail_copy.is_empty()):
		_apply_regional_camera()
		return
	super._on_regional_resize()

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
	if _vrije_kaart:_kies_gewesten(false)
	if not _detail_copy.is_empty():
		_detail_copy=[]
		_voorbeeld("",0.)
	if id==KORT_OVERZICHT:
		_atlas_home()
		# Preserve the explicit choice even when paused on the very first frame.
		_ordinary_story=true
		_play()
		_feedback()
		return
	if _deelreizen.has(id) or id in KEULEN_MENU:
		_open_deelreis(id)
		return
	if not HEREN.has(id) and id not in [JAGERS,BEKER,MELA,LOTERIJ,BOEK,ELTEN,CHARTER] and not (id>=GRENS and id<GRENS+GRENSJAREN.size()):
		super._book_date(index)
		return
	_pause()
	_release_journey()
	book.select(0)
	if presentation.active:presentation.toggle()
	var t:=_period_key(id)
	if t<0.:t+=1.
	if id in [LOTERIJ,BOEK]:
		_amsterdam(PILES)
		if presentation.active:presentation.toggle()
		_visit_1711(t)
	elif HEREN.has(id) and t>=OLD_TIMES[0][1]:
		_amsterdam(FIREKEEPER)
		if presentation.active:presentation.toggle()
		work_clock=LEAD-DURATION_V+_between(bult_timing,t,1)
		_drive_works()
	elif id>=GRENS and id<GRENS+GRENSJAREN.size():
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
			if HEREN.has(id) and not board.visible:
				if shot.lens=="west":
					field.move_to("urk",field.angle,0.)
					field.islet.moment=t
					field.islet.active=true
					field.show_tick(t)
				elif shot.lens=="almere":
					field.regional.early.inspect=true
				elif shot.lens=="vaart":
					field.regional.voyage.inspect=true
					field.regional.voyage.seconds=shot.action.x
				elif shot.lens=="kust":
					field.regional.coast.inspect=true
				field.draw_frame()
			_voorbeeld(shot.lens,3.,shot.start)
			_show_story(_detail_copy)
			break

func _visit_1711(t:float)->void:
	work_clock=LEAD-DURATION_V+_between(bult_timing,t,1)
	_drive_works()

func _voorbeeld(lens:String,elapsed:float,begin:=0.)->void:
	if not is_instance_valid(_illustratie):return
	trouwboek.visible=lens=="amstel" and begin==BOEK_BEGIN
	if lens not in ["keulen_heen","keulen_terug"]:keulen.hide()
	if lens!="dienen":dienen.hide()
	if lens!="bagger" and bagger.actief:bagger.sluit()
	if lens not in vissersleed.SCENES:vissersleed.hide()
	var show_map:=Gewesten.PAGES.has(lens)
	if journey==Leg.OFF and show_map:_vrije_kaart=true
	gewesten.select(lens if show_map else (Gewesten.at(selected_date) if _vrije_kaart else ""))
	if is_instance_valid(layers.areas):layers.areas.set_pressed_no_signal(_vrije_kaart)
	var key:=lens if lens in ["beker","mela","otto"] else ""
	if _kaartje==key and (key!="mela" or _illustratie_tijd==elapsed):return
	_kaartje=key
	_illustratie.visible=layers.enabled.habitation and not key.is_empty()
	_illustratie_tijd=elapsed
	_illustratie.queue_redraw()

const OTTO_CAPTION:="Otto I · reconstructie"

func _voorbeeld_kader()->Rect2:
	var mobile:=is_instance_valid(ios_viewer)
	var safe:Rect2=ios_viewer.safe_map if mobile else Rect2(Vector2.ZERO,_illustratie.size)
	var pane:=safe.size
	# Keep desktop controls free below the map. On iOS the transport
	# lives outside the map, and the wide-view date is at top left.
	var bottom:=safe.end.y-(8. if mobile else 62.)
	if is_instance_valid(mac_viewer) and presentation.active:bottom=safe.end.y-108.
	if _kaartje=="mela":
		var width:=minf(336.,pane.x-24.)
		var left:=safe.position.x+floorf((pane.x-width)*.5) if mobile else 12.
		return Rect2(left,bottom-74.,width,74.)
	var extent:=Vector2(140.,148.)
	if _kaartje=="otto":
		var side:=floorf(minf(212.,minf(pane.y*.42,pane.x*.34)))
		if mobile:side=clampf(floorf(minf(pane.y*.32,pane.x*.35)),84.,192.)
		var caption_width:=ThemeDB.fallback_font.get_string_size(OTTO_CAPTION,HORIZONTAL_ALIGNMENT_LEFT,-1,13).x
		extent=Vector2(side+8.,side+(44. if side<caption_width else 30.))
	elif mobile:
		extent*=clampf(minf(pane.y*.4/148.,pane.x*.32/140.),.72,1.)
	if mobile:
		var frame:=Rect2(Vector2(safe.end.x-8.-extent.x,safe.position.y+8.),extent)
		var stamp:Label=ios_viewer.mini_date
		if stamp.visible and frame.intersects(stamp.get_rect()):
			frame.position.y=stamp.get_rect().end.y+6.
		return frame
	return Rect2(Vector2(12.,bottom-extent.y),extent)

func _teken_voorbeeld()->void:
	if _kaartje.is_empty():return
	var c:=_illustratie
	var font:=ThemeDB.fallback_font
	var ink:=Color("faf3d8")
	var gold:=Color("efbb60")
	var sea:=Color("102f39ed")
	var frame:=_voorbeeld_kader()
	c.draw_rect(frame,sea)
	if _kaartje=="otto":
		var side:=frame.size.x-8.
		c.draw_texture_rect(OTTO_BEELD,Rect2(frame.position+Vector2(4,4),Vector2(side,side)),false)
		if frame.size.y>side+30.:
			c.draw_string(font,frame.position+Vector2(4,side+19.),"Otto I",HORIZONTAL_ALIGNMENT_CENTER,side,13,ink)
			c.draw_string(font,frame.position+Vector2(4,side+35.),"reconstructie",HORIZONTAL_ALIGNMENT_CENTER,side,12,ink)
		else:
			c.draw_string(font,frame.position+Vector2(4,side+21.),OTTO_CAPTION,HORIZONTAL_ALIGNMENT_CENTER,side,13,ink)
		return
	if _kaartje=="mela":
		var width:=frame.size.x
		c.draw_string(font,frame.position+Vector2(12,21),"Mela  ·  schematische verbinding",HORIZONTAL_ALIGNMENT_LEFT,width-18.,14,ink)
		var start:=frame.position+Vector2(44,40)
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
	c.draw_set_transform(frame.position,0.,frame.size/Vector2(140.,148.))
	c.draw_string(font,Vector2(0,22),"Klokbeker",HORIZONTAL_ALIGNMENT_CENTER,140,16,ink)
	var p:=Vector2(70,38)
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
