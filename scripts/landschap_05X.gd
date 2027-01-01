extends "res://scripts/landschap_05W.gd"

# Scale only the three time inputs. Navigation, orbit, camera transitions
# requested by the pupil and the rest of the scene run in real time.
# 07C-07: remove the final entry after the Mac test. Both menus use this list.
const SPEEDS:={.25:"0,25×",.5:"0,5×",1.:"1×",2.:"2×",4.:"4×"}
const REPLAY_SECONDS:=10.
var speed:=1.
var speed_buttons:Dictionary={}
var tempo_row:HBoxContainer
var replay_row:HBoxContainer
var rewind_button:Button
var elapsed_label:Label
var _frame_seconds:=-1.
var _paused_year:=NAN

func _ready()->void:
	super._ready()
	if not unified or not board.view_ready:return
	# Reuse the two flexible spaces. The three timeline labels, the
	# slider's keyboard focus and the size of the map stay unchanged.
	tempo_row=_footer_row(interface.endpoint_row.get_child(-2))
	var heading:=Label.new()
	heading.text="Tempo"
	heading.add_theme_color_override("font_color",LIGHT)
	heading.add_theme_font_size_override("font_size",13)
	tempo_row.add_child(heading)
	for rate in SPEEDS:
		var b:=_footer_button(tempo_row,SPEEDS[rate],42,true)
		b.tooltip_text="Tijdelijk testtempo  4×" if rate==4. else "Afspeeltempo  "+SPEEDS[rate]
		b.pressed.connect(_choose_speed.bind(rate))
		speed_buttons[rate]=b
	_choose_speed(1.)
	replay_row=_footer_row(interface.endpoint_row.get_child(1))
	rewind_button=_footer_button(replay_row,"10 s terug",92,false)
	rewind_button.tooltip_text="Ga tien seconden terug in de reis. Je kijkrichting blijft gelijk."
	rewind_button.pressed.connect(_rewind)
	elapsed_label=Label.new()
	elapsed_label.custom_minimum_size.x=58.
	elapsed_label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	elapsed_label.add_theme_font_size_override("font_size",14)
	elapsed_label.add_theme_color_override("font_color",MINT)
	elapsed_label.tooltip_text="Speeltijd bij normaal tempo"
	replay_row.add_child(elapsed_label)
	canvas.visibility_changed.connect(_refresh_transport)
	_refresh_transport()

func _footer_row(gap:Control)->HBoxContainer:
	gap.custom_minimum_size.y=24.
	var row:=HBoxContainer.new()
	row.alignment=BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation",4)
	row.mouse_filter=Control.MOUSE_FILTER_IGNORE
	gap.add_child(row)
	row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	return row

func _footer_button(row:HBoxContainer,title:String,width:int,toggle:bool)->Button:
	var button:=_button(row,title,width,toggle)
	button.custom_minimum_size.y=24.
	button.add_theme_font_size_override("font_size",13)
	button.focus_mode=Control.FOCUS_NONE
	return button

func _choose_speed(rate:float)->void:
	if rate not in SPEEDS:return
	speed=rate
	for key in speed_buttons:speed_buttons[key].set_pressed_no_signal(key==rate)

func _refresh_transport()->void:
	tempo_row.visible=canvas.visible
	replay_row.visible=canvas.visible and journey!=Leg.OFF
	if not replay_row.visible:return
	rewind_button.disabled=travel_seconds<=0.
	var seconds:=floori(travel_seconds+.000001)
	var stamp:="%02d:%02d"%[floori(seconds/60.),seconds%60]
	if elapsed_label.text!=stamp:elapsed_label.text=stamp

func _pause()->void:
	if moving_time and journey==Leg.OFF and not episode_active:_paused_year=counter
	super._pause()

func _play()->void:
	var resume:=_paused_year
	_paused_year=NAN
	super._play()
	if moving_time and journey==Leg.OFF and is_finite(resume) and roundf(resume)==selected_date:
		counter=resume

func _present_date()->void:
	if not self_driven:
		_paused_year=NAN
		_read_title=""
		_read_body=""
	super._present_date()

func _next_counter(delta:float)->float:
	return super._next_counter(_frame_seconds if _frame_seconds>=0. else delta)

func _episode_step(p:float,delta:float)->float:
	return super._episode_step(p,_frame_seconds if _frame_seconds>=0. else delta)

func _work_step(delta:float)->float:
	# The inherited bridge controller clips wall time at its stop. Apply
	# that limit to scaled time instead, also at quarter speed.
	var dt:=_frame_seconds if _frame_seconds>=0. else delta
	if stop_at>=0.:dt=minf(dt,maxf(0.,stop_at-work_clock))
	return super._work_step(dt)

# "Travel seconds" include the time spent reading. Only the landscape
# clock slows down. Keep input, pause, orbit and the speed buttons live.
var _read_title:=""
var _read_body:=""
var _read_elapsed:=0.
var _read_duration:=0.
var _read_rate:=1.

static func reading_seconds(body:String)->float:
	# Four seconds to find the text and look at the map, then 150 words/min.
	var words:=body.replace("\n"," ").replace("\t"," ").split(" ",false).size()
	return maxf(10.,4.+words/2.5)

# Model seconds available before the next change of text. Individual
# chapters can retain their authored pacing by returning zero.
func _reading_span()->float:
	return 0.

func _same_passage()->bool:
	return topic.text==_read_title and intro.text==_read_body

func _start_passage()->void:
	_read_title=topic.text
	_read_body=intro.text
	_read_elapsed=0.
	_read_duration=reading_seconds(_read_body)
	var span:=_reading_span()
	_read_rate=minf(1.,span/_read_duration) if span>0. else 1.

func _paced_seconds(step:float)->float:
	if not _same_passage():_start_passage()
	var elapsed:=_read_elapsed
	_read_elapsed+=step
	if _read_rate>=1. or crossing_time>=0.:return step
	# Ease back to the original speed when a long scene outlasts its text.
	var weight:=smoothstep(_read_duration,_read_duration+1.,elapsed)
	return step*lerpf(_read_rate,1.,weight)

# A continuous itinerary can hold a year while an action runs.
func _tour_step(_seconds:float)->bool:return false
func _tour_position()->float:return -1.
func _tour_restore(_seconds:float,_above:bool)->void:pass

func _process(delta:float)->void:
	if not unified or not canvas.visible or not (moving_time or work_playing) or has_pending:
		super._process(delta)
		return
	var dt:=clampf(delta,0.,.25)*speed
	# Individual chapter clocks cap a step at 0.25 s. Split a slow
	# frame into up to four steps at 4×, preserving real camera time.
	var count:=maxi(1,ceili(dt/.25))
	for i in count:
		var tracking:=journey!=Leg.OFF and (moving_time or work_playing)
		if not tracking or not _tour_step(dt/count):
			_frame_seconds=_paced_seconds(dt/count)
			super._process(delta/count)
		else:
			_advance_orbit(delta/count)
		_frame_seconds=-1.
		if tracking and journey!=Leg.OFF:
			travel_seconds+=dt/count
			_record_moment()
			_refresh_transport()

# A short list of time coordinates, never screenshots or camera poses.
# A phase number is meaningful during ice retreat, a mix time in 1663,
# and the engineering clock distinguishes pauses within a calendar date.
class Moment:
	var seconds:float
	var leg:int
	var clock:float
	var phase:=-1.
	var reading:float
	var itinerary:=-1.

var travel_seconds:=0.
var _trail:Array[Moment]=[]

func _toggle_journey()->void:
	super._toggle_journey()
	if journey!=Leg.OFF:
		travel_seconds=0.
		_trail.clear()
		_record_moment()
	_refresh_transport()

func _release_journey()->void:
	var was_active:=journey!=Leg.OFF
	super._release_journey()
	if was_active:
		_trail.clear()
		_refresh_transport()

func _record_moment()->void:
	if not _trail.is_empty() and travel_seconds-_trail[-1].seconds<.10 and journey==_trail[-1].leg:return
	var m:=Moment.new()
	m.seconds=travel_seconds
	m.reading=_read_elapsed if _same_passage() else 0.
	m.itinerary=_tour_position()
	m.leg=journey
	match journey:
		Leg.ICE:
			m.clock=counter
			if episode_active:m.phase=episode.progress
		Leg.LAKES,Leg.VILLAGE:m.clock=valley_clock
		Leg.BULT,Leg.MODERN:
			m.clock=work_clock
			m.phase=crossing_time
	_trail.append(m)

func _rewind()->void:
	if journey==Leg.OFF or _trail.is_empty():return
	var playing:=moving_time or work_playing
	var above:bool=board.overhead if board.visible else field.angle=="top"
	var target:=maxf(0.,travel_seconds-REPLAY_SECONDS)
	while _trail.size()>1 and _trail[-1].seconds>target+.0000001:_trail.pop_back()
	var m:=_trail[-1]
	_pause()
	_hide_references()
	_end_crossing()
	# Internal date selection restores a position on this journey. It
	# must not run the manual seek handler and discard the earlier trail.
	journey=Leg.OFF
	if m.itinerary>=0.:_tour_restore(m.itinerary,above)
	elif m.leg<=Leg.VILLAGE:_restore_landscape(m,above)
	else:_restore_works(m,above)
	journey=m.leg
	_journey_caption()
	_feedback()
	_start_passage()
	_read_elapsed=m.reading
	travel_seconds=target
	var remainder:=target-m.seconds
	if playing or remainder>.0000001:_play()
	# Replay only the fraction following the saved position. It is
	# already measured in journey seconds, irrespective of today's rate.
	while remainder>.0000001:
		var step:=minf(.25,remainder)
		if not _tour_step(step):
			_frame_seconds=_paced_seconds(step)
			super._process(0.)
		remainder-=step
	_frame_seconds=-1.
	if not playing:_pause()
	_refresh_transport()

func _restore_landscape(m:Moment,above:bool)->void:
	var side:="top" if above else "tilt"
	if m.leg==Leg.ICE and m.phase>=0.:
		_go_stage(m.phase)
		counter=m.clock
		field.move_to("region",side,0.)
		return
	var t:=m.clock
	if m.leg!=Leg.ICE:
		chapter_times=_linked_times()
		t=_between(chapter_times,m.clock)
	pick_year(roundf(t))
	counter=t
	field.move_to("region",side,0.)
	if m.leg!=Leg.ICE:valley_clock=m.clock
	field.regional.follow_passage=t>=PEAT_TIMES[0][1] and t<100.
	field.regional.set_year(t)
	board.past(t)
	if m.leg==Leg.VILLAGE:
		field.church_trip=true
		field.guided=true
		field.track(t)
		field.show_tick(t)
	else:
		field.draw_frame()
		if t>=Polar.FINAL and t<Polar.JOIN:
			interface.slider.set_value_no_signal(11.+field.regional.source_part)

func _restore_works(m:Moment,above:bool)->void:
	# Rewinding into the blend can only come from the same 1668 view,
	# whose local viewport still contains the outgoing 1663 model.
	if m.leg==Leg.BULT and not on_bult:_open_urk(FIRST_YEAR,false)
	on_bult=m.leg==Leg.BULT
	stop_at=-1.
	work_clock=m.clock
	if on_bult and work_clock<LEAD-DURATION_V+81.:board.port_only=false
	board.set_camera("urk",above,0.)
	board.from_village=on_bult
	board.touring=not on_bult
	board.via_dike=board.touring
	_drive_works()
	if m.phase>=0.:
		crossing_time=m.phase
		board.picture.material=_dissolve
		_project_crossing()
	_refresh_camera()
