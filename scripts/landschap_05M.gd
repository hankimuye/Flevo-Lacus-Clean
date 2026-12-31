extends "res://scripts/landschap_05L.gd"
func _make_board()->WorksMap:return preload("res://scripts/orbit_board_05M.gd").new()
func _new_field():return preload("res://scripts/flight_05M.gd").new()
var bearing:=0.

func _orient(value:float)->void:
	if not unified or not is_finite(value):return
	bearing=wrapf(value,-PI,PI)
	if absf(bearing)<.0000001:bearing=0.
	board.bearing=bearing
	field.regional.bearing=bearing
	if not canvas.visible:return
	if board.visible:board.set_projection()
	elif field.active and field.shown_source=="model":field.draw_frame()
	_sync_dial()

const Dial=preload("res://scripts/kompas_05M.gd")
const TURN_STEP:=PI/6.
const ARC_PER_PIXEL:=TAU/960.
var dial:=Dial.new()
var resume_view:Button
var _pressed_map:Control
var _grab_x:=0.
var _grab_angle:=0.
var _start_angle:=0.
var _end_angle:=0.
var _spin_time:=0.
var _spin_length:=0.

func _ready()->void:
	tags.free()
	tags=preload("res://scripts/kaartnamen_05M.gd").new()
	super._ready()
	if not unified:return
	resume_view=_button(field,"Volgen",84,true)
	resume_view.position=Vector2(398.,13.)
	resume_view.tooltip_text="Sluit bij dit jaar weer aan op de camerabeweging rond Urk."
	resume_view.pressed.connect(_follow_here)
	ui.add_child(dial)
	dial.position=field.position+Vector2(782.,492.)
	dial.step_requested.connect(_step_orbit)
	dial.north_requested.connect(_north_up)
	# One compass covers both map layers. Retire the two older, static
	# north signs, keeping all geometry and children of older scenes intact.
	compass.draw.disconnect(_draw_compass)
	compass.queue_redraw()
	for node in board.get_children():
		if node is Label and node.text=="N":node.hide()
	board.gui_input.connect(_map_input)
	field.changed.connect(_sync_dial)
	board.projection_changed.connect(_sync_dial)
	board.visibility_changed.connect(_sync_dial)
	references.visibility_changed.connect(_sync_dial)
	canvas.visibility_changed.connect(_sync_dial)
	for surface in [field,board]:surface.mouse_default_cursor_shape=Control.CURSOR_DRAG
	get_window().focus_exited.connect(_cancel_orbit)
	play.tooltip_text="Afspelen of pauzeren (spatiebalk)"
	_sync_dial()

func _can_turn()->bool:
	return unified and canvas.visible and not references.visible and (board.visible or (field.visible and field.shown_source=="model"))

func _sync_dial()->void:
	if not dial.is_inside_tree():return
	dial.visible=_can_turn()
	if not dial.visible:
		_cancel_orbit()
		return
	if is_instance_valid(_pressed_map) and not _pressed_map.is_visible_in_tree():_release_map()
	dial.refresh(board.camera if board.visible else field.visible_camera())

func _feedback()->void:
	super._feedback()
	if not is_instance_valid(resume_view):return
	resume_view.visible=not board.visible and field.shown_source=="model" and selected_date>=field.ENTER and selected_date<field.RETURN
	if not resume_view.visible:return
	var on:bool=field.guided or field.joining
	resume_view.set_pressed_no_signal(on)
	if on:
		for b in route.values():b.set_pressed_no_signal(false)

func _follow_here()->void:
	var year_here:float=counter if moving_time else (_held_tick if _held_tick>=0. else selected_date)
	field.rejoin(year_here)
	_feedback()

func _present_date()->void:
	if not self_driven and field.joining:
		field.joining=false
		field.running=false
		field.goal_depth=field.depth
		field.set_process(field.switching)
	super._present_date()

func _next_counter(delta:float)->float:
	if field.joining:return counter
	return super._next_counter(delta)

func _release_map()->void:
	if is_instance_valid(_pressed_map):_pressed_map.mouse_default_cursor_shape=Control.CURSOR_DRAG
	_pressed_map=null

func _cancel_orbit()->void:
	_release_map()
	_spin_length=0.

func _animate_bearing(target:float)->void:
	_release_map()
	_start_angle=bearing
	_end_angle=bearing+angle_difference(bearing,target)
	_spin_time=0.
	_spin_length=clampf(.18+absf(_end_angle-bearing)*.18,.18,.74)

func _step_orbit(direction:int)->void:
	if not _can_turn():return
	var pending:=0.
	if _spin_length>0.:
		pending=(_end_angle-_start_angle)*(1.-smoothstep(0.,_spin_length,_spin_time))
	# Retain the direction of rapid repeated clicks across the ±180° seam.
	_animate_bearing(bearing+pending+direction*TURN_STEP)
	_end_angle=bearing+pending+direction*TURN_STEP

func _north_up()->void:
	if not _can_turn():return
	if not board.visible and (field.angle=="cliff" or field.turn>0.):look("tilt")
	_animate_bearing(0.)

func look(key:String)->void:
	# The cliff preset is deliberately aimed at the exposed shore.
	if key=="cliff" and _can_turn():_animate_bearing(0.)
	super.look(key)

func _process(delta:float)->void:
	super._process(delta)
	_advance_orbit(delta)

func _advance_orbit(delta:float)->void:
	if not unified or not _can_turn():return
	if _spin_length>0.:
		_spin_time=minf(_spin_length,_spin_time+maxf(0.,delta))
		_orient(lerpf(_start_angle,_end_angle,smoothstep(0.,_spin_length,_spin_time)))
		if _spin_time>=_spin_length:_spin_length=0.

func _map_input(event:InputEvent)->void:
	if not _can_turn():return
	var plane:Control=board if board.visible else field
	if event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT:
		if not event.pressed:
			_release_map()
		elif event.double_click:
			_cancel_orbit()
			if not board.visible:super._map_input(event)
		else:
			_cancel_orbit()
			_pressed_map=plane
			_grab_x=event.position.x
			_grab_angle=bearing
			plane.mouse_default_cursor_shape=Control.CURSOR_MOVE
		plane.accept_event()
		return
	if event is InputEventMouseMotion and _pressed_map==plane:
		if not (event.button_mask & MOUSE_BUTTON_MASK_LEFT):
			_release_map()
			return
		# Use local points so resizing the window and coalescing input
		# events cannot change the result. Vertical motion is ignored.
		_orient(_grab_angle-(event.position.x-_grab_x)*ARC_PER_PIXEL)
		plane.accept_event()
		return
	if event is InputEventPanGesture and absf(event.delta.x)>absf(event.delta.y):
		_cancel_orbit()
		_orient(bearing+event.delta.x*.025)
		plane.accept_event()
		return
	if not board.visible:super._map_input(event)

func _input(event:InputEvent)->void:
	if unified and event is InputEventKey and event.pressed and _can_turn() and not (event.alt_pressed or event.ctrl_pressed or event.meta_pressed):
		if event.keycode in [KEY_A,KEY_D,KEY_N,KEY_SPACE] and not book.get_popup().visible and not source_choice.get_popup().visible:
			if not event.echo:
				match event.keycode:
					KEY_A:_step_orbit(-1)
					KEY_D:_step_orbit(1)
					KEY_N:_north_up()
					KEY_SPACE:_play()
			get_viewport().set_input_as_handled()
			return
		if event.keycode==KEY_ESCAPE:_cancel_orbit()
	super._input(event)
