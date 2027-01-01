extends Node
## A larger view of the same two live canvas controls. The timeline and
## camera remain owned by the atlas, including during a chapter handover.
const Dates=preload("res://scripts/dutch_date_labels.gd")
var app
var active:=false
var expand:Button
var hud:=Control.new()
var card:=Panel.new()
var date:=Label.new()
var era:=Label.new()
var elapsed:=Label.new()
var tools:=PanelContainer.new()
var play:Button
var journey:Button
var angles:Dictionary={}
var slider:=HSlider.new()
var scenario:=HSlider.new()
var future:Button
var line:=ColorRect.new()
var _hidden:Dictionary={}
var _idle:=0.
var _stamp:=""

func install(viewer)->void:
	app=viewer
	var row:=HBoxContainer.new()
	row.alignment=BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation",10)
	app.replay_row.get_parent().add_child(row)
	row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	expand=app._footer_button(row,"Kaartvullend",110,false)
	expand.tooltip_text="Vergroot de kaart (M). Druk op Esc om terug te gaan."
	expand.pressed.connect(toggle)
	app.replay_row.reparent(row,false)
	app.canvas.add_child(hud)
	hud.mouse_filter=Control.MOUSE_FILTER_IGNORE
	hud.size=Vector2(1280,720)
	hud.hide()
	_build_card()
	_build_tools()
	app.interface.root.resized.connect(_fit)
	app.canvas.visibility_changed.connect(_refresh)
	_refresh()

func _panel(box:Control)->void:
	var style:=StyleBoxFlat.new()
	style.bg_color=Color("#102e38ed")
	style.set_corner_radius_all(10)
	style.shadow_color=Color("#071b2240")
	style.shadow_size=4
	box.add_theme_stylebox_override("panel",style)
	hud.add_child(box)

func _build_card()->void:
	_panel(card)
	card.position=Vector2(28,608)
	card.custom_minimum_size.x=222.
	card.mouse_filter=Control.MOUSE_FILTER_IGNORE
	line.color=Color("#e8bf72")
	line.mouse_filter=Control.MOUSE_FILTER_IGNORE
	card.add_child(line)
	line.position=Vector2(13,15)
	line.size=Vector2(3,53)
	for item in [[date,25,4,32,"#fffdf3"],[era,0,20,17,"#e1edeb"],[elapsed,26,48,15,"#bed5d6"]]:
		var label:Label=item[0]
		card.add_child(label)
		label.position=Vector2(item[1],item[2])
		label.add_theme_font_size_override("font_size",item[3])
		label.add_theme_color_override("font_color",Color(item[4]))

func _build_tools()->void:
	_panel(tools)
	tools.position=Vector2(28,22)
	tools.size=Vector2(1224,53)
	var row:=HBoxContainer.new()
	row.add_theme_constant_override("separation",8)
	tools.add_child(row)
	var style:StyleBoxFlat=tools.get_theme_stylebox("panel")
	style.set_content_margin_all(10.)
	journey=app._button(row,"Hele reis",99)
	journey.pressed.connect(app._toggle_journey)
	play=app._button(row,"Afspelen",94)
	play.pressed.connect(app._play)
	row.add_child(slider)
	slider.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	slider.size_flags_vertical=Control.SIZE_SHRINK_CENTER
	slider.custom_minimum_size.y=24.
	slider.tooltip_text="Kies een jaar"
	app.interface.link_timeline(slider)
	row.add_child(scenario)
	scenario.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	scenario.size_flags_vertical=Control.SIZE_SHRINK_CENTER
	scenario.custom_minimum_size.y=24.
	scenario.max_value=app.DURATION_V
	scenario.step=.01
	scenario.tooltip_text="Verken de plannen voor 2027 tot 2040"
	scenario.value_changed.connect(_future_seek)
	scenario.hide()
	future=app._button(row,"Een blik in de toekomst",199)
	future.pressed.connect(app._future_toggle)
	future.hide()
	for above in [false,true]:
		var b:Button=app._button(row,"Boven" if above else "Schuin",78,true)
		b.pressed.connect(_look.bind(above))
		angles[above]=b
	var leave:Button=app._button(row,"Terug  ·  Esc",110)
	leave.pressed.connect(toggle)
	for child in row.get_children():
		if child is Button:child.focus_mode=Control.FOCUS_NONE

func _future_seek(value:float)->void:
	if app.board.morgen.lesson:app._seek_works(value*app.seek.max_value/app.DURATION_V)

func _look(above:bool)->void:
	if app.board.visible:app._tilt_work(above)
	else:app.look("top" if above else "tilt")

func _fit()->void:
	if not active:return
	if is_instance_valid(app.get("mac_viewer")):
		app.mac_viewer.layout()
		return
	var room:Vector2=app.interface.root.size
	var k:=minf(room.x/hud.size.x,room.y/hud.size.y)
	hud.scale=Vector2.ONE*k
	hud.position=(room-hud.size*k)*.5
	app.ui.scale=hud.scale*(hud.size.x/app.field.size.x)
	app.ui.position=hud.position-app.field.position*app.ui.scale

func _refresh()->void:
	expand.visible=app._can_turn()
	if active and not expand.visible:toggle()

func _mute(node:Control)->void:
	_hidden[node]=[node.modulate,node.mouse_behavior_recursive,node.focus_behavior_recursive]
	node.modulate.a=0.
	node.mouse_behavior_recursive=Control.MOUSE_BEHAVIOR_DISABLED
	node.focus_behavior_recursive=Control.FOCUS_BEHAVIOR_DISABLED

func toggle()->void:
	if not active and not app._can_turn():return
	app._cancel_orbit()
	active=not active
	if active:
		for node in [app.old_bar,app.rail,app.dial,app.ruler]:_mute(node)
		for parent in [app.field,app.board]:
			for node in parent.get_children():
				if node is Container or node is Button or node is Panel:_mute(node)
		_fit()
		_idle=0.
		_stamp=""
	else:
		for node in _hidden:
			var state:Array=_hidden[node]
			node.modulate=state[0]
			node.mouse_behavior_recursive=state[1]
			node.focus_behavior_recursive=state[2]
		_hidden.clear()
		app._fit()
	hud.visible=active
	if app.has_method("_map_style"):app._map_style(active)
	tick(0.)

func capture(event:InputEvent)->bool:
	if not is_instance_valid(app):return false
	if event is InputEventKey and event.pressed and not event.echo and not (event.ctrl_pressed or event.alt_pressed or event.meta_pressed):
		if (active and event.keycode==KEY_ESCAPE) or (event.keycode==KEY_M and app._can_turn() and not app.book.get_popup().visible and not app.source_choice.get_popup().visible):
			toggle()
			get_viewport().set_input_as_handled()
			return true
	if active and (event is InputEventMouse or event is InputEventScreenTouch or event is InputEventScreenDrag or (event is InputEventKey and event.pressed and (slider.has_focus() or scenario.has_focus()))):_idle=0.
	return false

func _update_card()->void:
	var stamp:String=app.interface.date_label.text
	var plans:bool=app.board.morgen.lesson and app.on_bult
	var ring:bool=plans and app.board.morgen.seconds>=99.
	var parallel:bool=app.journey!=app.Leg.OFF and app.evidence.text.begins_with("INTUSSEN · ")
	var cache:=stamp+str(plans)+str(ring)+str(parallel)
	if cache==_stamp:return
	_stamp=cache
	line.color=Color("#69dfd1") if plans else Color("#e8bf72")
	date.add_theme_color_override("font_color",Color("#8ae5dc") if plans else Color("#fffdf3"))
	var suffix:=" v.Chr." if stamp.ends_with(" v.Chr.") else (" n.Chr." if stamp.ends_with(" n.Chr.") else "")
	date.text=stamp.trim_suffix(suffix)
	era.text=suffix
	# Astronomical years have zero at 1 BCE. The phase-only section has
	# no calendar interpolation and Heden is an undated survey endpoint.
	var years:=floori(app.selected_date)-int(app._opening_year())
	if plans:
		era.text="Toekomstbeeld"
		elapsed.text="Kustlijn van 1924" if ring else "Urk  ·  2027 – 2040"
	elif parallel:elapsed.text="Intussen"
	elif app.episode_active:elapsed.text=app.ICE_WINDOW
	elif stamp=="Heden":elapsed.text="Ruim 202.000 jaar verstreken"
	elif stamp=="ca. 2000" or stamp.ends_with("– nu"):elapsed.text="ca. 202.000 jaar verstreken"
	elif app.crossing_time>=0.:elapsed.text="201.662 – 201.667 jaar verstreken"
	elif stamp.begins_with("ca. ") and suffix==" v.Chr.":
		var rounded:=1-int(app._opening_year())-int(date.text.trim_prefix("ca. ").replace(".",""))
		elapsed.text=("ca. " if rounded>0 else "")+Dates.grouped(rounded)+" jaar verstreken"
	else:elapsed.text=Dates.grouped(years)+" jaar verstreken"
	date.add_theme_font_size_override("font_size",23 if date.text.length()>12 else 32)
	date.position.y=10. if date.text.length()>12 else 4.
	era.position.x=date.position.x+date.get_minimum_size().x+(11. if plans else 2.)
	card.size=Vector2(ceilf(maxf(era.position.x+era.get_minimum_size().x,elapsed.position.x+elapsed.get_minimum_size().x))+23.,83.)

func tick(delta:float)->void:
	if not is_instance_valid(app):return
	_refresh()
	if not active:return
	_update_card()
	# Keep the itinerary slider through the automatic finale.
	var plans:bool=app.board.morgen.lesson and app.on_bult and app.journey==app.Leg.OFF
	future.visible=app.future_button.visible
	future.text=app.future_button.text
	scenario.visible=plans
	slider.visible=not plans
	if plans:scenario.set_value_no_signal(app.board.morgen.seconds)
	play.text=app.play.text
	journey.text=app.journey_button.text
	var top:bool=app.board.overhead if app.board.visible else app.field.angle=="top"
	for above in angles:angles[above].set_pressed_no_signal(above==top)
	# A paused map should always explain how to continue.
	if not (app.moving_time or app.work_playing) or tools.get_global_rect().has_point(hud.get_global_mouse_position()) or Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):_idle=0.
	else:_idle+=delta
	tools.modulate.a=1.-smoothstep(2.4,2.85,_idle)
	tools.visible=tools.modulate.a>.001
