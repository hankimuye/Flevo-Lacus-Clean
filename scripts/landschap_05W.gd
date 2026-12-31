extends "res://scripts/landschap_05V.gd"

# The viewer opens in exploration mode. Only the explicit button links
# chapter endings. Neither ordinary playback nor a shortcut opts in.
enum Leg { OFF, ICE, LAKES, VILLAGE, BULT, MODERN }
var journey:=Leg.OFF
var journey_button:Button
var _wide_times:Array
const CROSSING:=3.
var crossing_time:=-1.
var _dissolve:=ShaderMaterial.new()

func _make_board()->WorksMap:return preload("res://scripts/board_05W.gd").new()

func _create_map()->void:
	super._create_map()
	if not board.view_ready:return
	for child in rail.get_children():
		if child is Label and child.text=="FLEVO LACUS":
			child.add_theme_font_size_override("font_size",20)
			child.size.x=151.
			child.position.y=2.
	journey_button=_button(rail,"Hele reis",86,true)
	journey_button.position=Vector2(157.,0.)
	journey_button.pressed.connect(_toggle_journey)
	_journey_caption()

func _ready()->void:
	super._ready()
	if not unified or not board.view_ready:return
	_dissolve.shader=preload("res://scripts/atlas_blend_04X.gdshader")
	_dissolve.set_shader_parameter("closeup",field.detail.viewport.get_texture())
	board.projection_changed.connect(_project_crossing)
	_feedback()
	# Seconds on the extended visit -> original engineering clock. Keep
	# both ends of the 1932 hold. No new dates or construction stages.
	_wide_times=[[0.,_local_clock(33.)],[16.,_local_clock(42.)],
		[28.,11.2],[30.,12.2],[32.,_between(clock_knots,1932.75,1)],
		[48.,_local_clock(48.)]]

func _journey_caption()->void:
	var active:=journey!=Leg.OFF
	journey_button.set_pressed_no_signal(active)
	journey_button.text="Stop reis" if active else "Hele reis"
	journey_button.tooltip_text="Stop bij dit jaar en verken de kaart zelf." if active else "Volg Urk vanaf de ijstijden tot nu. Met de spatiebalk pauzeer je de reis."

func _toggle_journey()->void:
	if journey!=Leg.OFF:
		_pause()
		if journey==Leg.MODERN:
			board.held_view=board.current
			board.touring=false
		_release_journey()
		_refresh_camera()
		_feedback()
		return
	if not board.prepare_early():
		_journey_caption()
		push_error("Urk 1668–1832 kon niet worden geladen.")
		return
	var above:bool=board.overhead if board.visible else field.angle=="top"
	_hide_references()
	overview_requested=false
	lock_target=0.
	field.regional.lock_amount=0.
	steady_view.set_pressed_no_signal(false)
	book.select(0)
	pick_year(_opening_year())
	field.move_to("region","top" if above else "tilt",0.)
	journey=Leg.ICE
	counter=selected_date
	_journey_caption()
	_play()

# Join at 1350, inside the overlap. The independent peat chapter still
# runs to 1400. Nothing in the regional model is removed at this splice.
func _linked_times()->Array:
	var points:=VALLEY_TIMES.duplicate()
	var offset:float=points[-1][0]
	var join_year:float=CHURCH_TIMES[0][1]
	for point in PEAT_TIMES.slice(1):
		if point[1]>=join_year:break
		points.append([offset+point[0],point[1]])
	offset+=_between(PEAT_TIMES,join_year,1)
	for point in CHURCH_TIMES:points.append([offset+point[0],point[1]])
	return points

func _next_counter(delta:float)->float:
	if journey==Leg.ICE and counter>=Polar.FINAL:
		journey=Leg.LAKES
		chapter_times=_linked_times()
		valley_clock=0.
	if journey==Leg.LAKES:
		if counter>=PEAT_TIMES[0][1] and counter<100.:field.regional.follow_passage=true
		if counter>=CHURCH_TIMES[0][1]:
			journey=Leg.VILLAGE
			field.church_trip=true
			field.guided=true
	return super._next_counter(delta)

func _play()->void:
	if board.visible and board.held_view.y>0.:
		board.held_view=Vector3.ZERO
		board.set_camera("urk",board.overhead,3.)
		board._tilt_only=false
	var resume:=journey!=Leg.OFF and not moving_time and not board.visible
	var tick:=counter
	super._play()
	if resume and moving_time:counter=tick

func _process(delta:float)->void:
	var running:=moving_time or work_playing
	super._process(delta)
	if journey==Leg.OFF or not running or not canvas.visible:return
	if journey==Leg.VILLAGE and counter>=CHURCH_TIMES[-1][1]:
		_cross_to_bult()
	elif journey==Leg.BULT and work_clock>=LEAD:
		# The 1832 mesh and camera already belong to both visits.
		journey=Leg.MODERN
		on_bult=false
		board.touring=true
		board.via_dike=true
		_feedback()
		_play()
	elif journey==Leg.MODERN and work_clock>=TODAY_CLOCK:
		board.touring=false
		_release_journey()
		_refresh_camera()
		_feedback()

func _cross_to_bult()->void:
	# Let the existing date selector initialise the shared terrain within
	# this frame. The previous local model keeps its own units and date.
	var above:bool=field.angle=="top"
	var pitch:float=field.top
	journey=Leg.OFF
	_open_urk(FIRST_YEAR,false)
	on_bult=true
	board.from_village=true
	stop_at=-1.
	_visit(1668)
	if above!=board.overhead or pitch!=board.top:
		board.top=pitch
		board.set_camera("urk",above,.74)
		board.set_projection()
	journey=Leg.BULT
	crossing_time=0.
	board.picture.material=_dissolve
	_project_crossing()
	_feedback()
	_play()

func _project_crossing()->void:
	if crossing_time<0.:return
	# Only redraw the outgoing local viewport. The wide camera and mesh
	# are already in use for 1668. Both views respond to the same input.
	var depth:float=field.depth
	var top:float=field.top
	field.depth=1.
	field.top=board.top
	field._draw_local()
	field.depth=depth
	field.top=top
	var amount:=smoothstep(0.,CROSSING,crossing_time)
	_dissolve.set_shader_parameter("local_part",1.-amount)
	board.names.modulate.a=amount

func _end_crossing()->void:
	if crossing_time<0.:return
	crossing_time=-1.
	board.picture.material=null
	board.names.modulate.a=1.

func _work_step(delta:float)->float:
	var dt:=clampf(delta,0.,.25)
	if crossing_time>=0.:
		crossing_time+=dt
		if crossing_time>=CROSSING:_end_crossing()
		return 0.
	if journey==Leg.MODERN and board.touring and work_clock>=_wide_times[0][1] and work_clock<_wide_times[-1][1]:
		var time:=_between(_wide_times,work_clock,1)
		return _between(_wide_times,time+dt)-work_clock
	return super._work_step(delta)

func _on_dike_visit()->bool:
	return ((board.via_dike and board.touring) or board.held_view.y>0.) and not board.port_only and selected_date>=1909. and selected_date<1935.5

func _subject()->String:
	if _on_dike_visit():return ""
	return super._subject()

func _feedback()->void:
	super._feedback()
	if not unified or not canvas.visible or not board.visible:return
	if crossing_time>=0.:
		interface.date_label.text="1663 – 1668"
	elif _on_dike_visit():
		interface.date_label.text=str(floori(selected_date))
		if selected_date<1927.:
			_show_story(["ZUIDERZEE","Van Urk naar de kust","Tussen Noord-Holland en Friesland staat de Zuiderzee in open verbinding met de Waddenzee. Bij storm kan het water ver naar het zuiden worden opgestuwd."])
		elif selected_date<board.dates[4]:
			_show_story(["ZUIDERZEE","De Afsluitdijk","De dijkbouwers werken vanaf verschillende plekken naar elkaar toe. In de geul De Vlieter blijft het laatste gat in de Afsluitdijk over."])
		else:
			_show_story(["IJSSELMEER","De dijk is dicht","De Afsluitdijk sluit de Zuiderzee af van de Waddenzee. Ten zuiden van de dijk ligt nu het IJsselmeer. Zoek het eiland Urk weer op."])

# Direct time or destination choices take priority. Pause, orbit, tilt
# and opening the credits keep the current leg and its fractional time.
func _release_journey()->void:
	if journey==Leg.OFF:return
	journey=Leg.OFF
	_end_crossing()
	valley_clock=-1.
	field.church_trip=false
	field.guided=false
	board.via_dike=false
	_journey_caption()

func _present_date()->void:
	if not self_driven:
		_release_journey()
		board.held_view=Vector3.ZERO
	super._present_date()

func _request_slider(p:float)->void:
	if journey!=Leg.OFF:_pause()
	_release_journey()
	super._request_slider(p)

func _seek_works(value:float)->void:
	board.held_view=Vector3.ZERO
	_release_journey()
	super._seek_works(value)

func _visit(y:int)->void:
	_release_journey()
	super._visit(y)

func _book_date(index:int)->void:
	_release_journey()
	super._book_date(index)

func _show_original()->void:
	_release_journey()
	super._show_original()

func compare(key:String)->void:
	_release_journey()
	super.compare(key)

func _focus_work(key:String)->void:
	board.held_view=Vector3.ZERO
	_release_journey()
	super._focus_work(key)

func _toggle_port()->void:
	board.held_view=Vector3.ZERO
	super._toggle_port()

func _join_tour()->void:
	board.held_view=Vector3.ZERO
	_release_journey()
	super._join_tour()

func go(key:String)->void:
	_release_journey()
	super.go(key)

func look(key:String)->void:
	if key=="cliff":_release_journey()
	super.look(key)

func _scrub_distance(v:float)->void:
	_release_journey()
	super._scrub_distance(v)

func _map_input(event:InputEvent)->void:
	if not board.visible and event is InputEventMouseButton and event.pressed and event.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
		_release_journey()
	super._map_input(event)
