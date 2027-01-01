extends Node
## A single set of switches for the ordinary and expanded 3D views.
## Keep choices for this session. A switch never seeks or changes the camera.
const NAMES:={"vegetation":"Begroeiing","wildlife":"Dieren","habitation":"Bewoning"}
var enabled:={"vegetation":true,"wildlife":true,"habitation":true}
var habitation:=preload("res://scripts/bewoning_06E.gd").new()
var app
var normal:Button
var expanded:Button
var areas:Button
var depths:Button
var panel:=PanelContainer.new()
var rows:Dictionary={}

func install(viewer)->void:
	app=viewer
	habitation.install(app)
	var p=app.presentation
	var footer:HBoxContainer=p.expand.get_parent()
	normal=app._footer_button(footer,"Lagen",88,true)
	footer.move_child(normal,0)
	var bar:HBoxContainer=p.play.get_parent()
	expanded=app._button(bar,"Lagen",101,true)
	bar.move_child(expanded,p.angles[true].get_index()+1)
	for b in [normal,expanded]:
		b.tooltip_text="Kaartlagen kiezen (L)"
		b.focus_mode=Control.FOCUS_NONE
		b.pressed.connect(toggle)
	app.interface.root.add_child(panel)
	panel.hide()
	panel.name="Kaartlagen"
	panel.z_index=20
	var box:=StyleBoxFlat.new()
	box.bg_color=Color("#102c36")
	box.set_corner_radius_all(10)
	box.shadow_color=Color("#05141955")
	box.shadow_size=6
	box.set_content_margin_all(9.)
	box.set_border_width_all(1)
	box.border_color=Color("#42616a")
	panel.add_theme_stylebox_override("panel",box)
	var stack:=VBoxContainer.new()
	stack.add_theme_constant_override("separation",4)
	panel.add_child(stack)
	var heading:=HBoxContainer.new()
	stack.add_child(heading)
	var label:=Label.new()
	label.text="  Kaartlagen"
	label.add_theme_font_size_override("font_size",16)
	label.add_theme_color_override("font_color",Color("#fff6e3"))
	label.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	heading.add_child(label)
	var done:Button=app._button(heading,"×",31)
	done.tooltip_text="Sluiten (Esc)"
	done.add_theme_font_size_override("font_size",20)
	done.custom_minimum_size.y=30.
	done.focus_mode=Control.FOCUS_NONE
	done.pressed.connect(close)
	# Only available in the period with a fairway. This local chart
	# setting is separate from the three atlas-wide layers.
	var titles:=NAMES.duplicate()
	titles["areas"]="Gewesten"
	titles["depths"]="Dieptekleuren (Z)"
	for key:String in titles:
		var b:Button=app._button(stack,"   "+titles[key],205,true)
		b.custom_minimum_size.y=40.
		b.alignment=HORIZONTAL_ALIGNMENT_LEFT
		b.add_theme_font_size_override("font_size",15)
		b.focus_mode=Control.FOCUS_NONE
		b.set_pressed_no_signal(true)
		b.draw.connect(_switch.bind(b))
		if key=="areas":
			areas=b
			b.set_pressed_no_signal(false)
			b.hide()
			b.tooltip_text="Toon de streken en gewesten op een schematische kaart met het noorden boven."
		elif key=="depths":
			depths=b
			b.hide()
			b.tooltip_text="Vergelijk het vaarwater met en zonder de kleuren voor diep en ondiep water."
			b.toggled.connect(_colour_depth)
		else:
			b.toggled.connect(_changed.bind(key))
			rows[key]=b
	panel.reset_size()
	app.interface.root.resized.connect(_place.call_deferred)
	app.canvas.visibility_changed.connect(refresh)
	p.hud.visibility_changed.connect(close)
	refresh()

func _switch(b:Button)->void:
	var c:=Vector2(b.size.x-32.,b.size.y*.5)
	var on:=b.button_pressed
	b.draw_line(c-Vector2(9.,0.),c+Vector2(9.,0.),Color("#163d40" if on else "#52707b"),19.)
	for side in [-9.,9.]:
		b.draw_circle(c+Vector2(side,0.),9.5,Color("#163d40" if on else "#52707b"),true,-1.,true)
	b.draw_circle(c+Vector2(9. if on else -9.,0.),6.6,Color("#fff7e2" if on else "#d2dee0"),true,-1.,true)

func _place()->void:
	if not panel.visible:return
	var large:bool=app.presentation.active
	var btn:Button=expanded if large else normal
	var rect:=btn.get_global_rect()
	var pos:=Vector2(rect.get_center().x-panel.size.x/2.,rect.end.y+8. if large else rect.position.y-8.-panel.size.y)
	if not large:
		# Keep the year, the timeline and the current map controls usable.
		pos.x=rect.position.x
		pos.y=minf(pos.y,app.old_bar.get_global_rect().position.y-panel.size.y-6.)
	var room:Vector2=app.interface.root.size
	panel.global_position=pos.clamp(Vector2(6.,6.),(room-panel.size-Vector2(6.,6.)).max(Vector2(6.,6.))).round()

func close()->void:
	panel.hide()
	normal.set_pressed_no_signal(false)
	expanded.set_pressed_no_signal(false)

func _off_urk()->bool:
	return app.board.in_works and app.board.visible and app.board.pilot.visible

func offer_areas(available:bool)->void:
	if areas.visible==available:return
	areas.visible=available
	if not available:areas.set_pressed_no_signal(false)
	panel.reset_size()
	_place.call_deferred()

func _offer_depths()->void:
	var show_now:=_off_urk()
	if depths.visible==show_now:return
	depths.visible=show_now
	panel.reset_size()
	_place.call_deferred()

func _colour_depth(on:bool)->void:
	var b=app.board
	b.pilot.depths=on
	depths.set_pressed_no_signal(on)
	b.surface.set_shader_parameter("depth_ink",on)
	b.screen.render_target_update_mode=SubViewport.UPDATE_ONCE
	b.names.queue_redraw()

func toggle()->void:
	if panel.visible or not app._can_turn():
		close()
		return
	app._cancel_orbit()
	var p=app.presentation
	if p.active:
		p._idle=0.
		p.tick(0.)
	normal.set_pressed_no_signal(true)
	expanded.set_pressed_no_signal(true)
	_offer_depths()
	panel.show()
	_place()
	_place.call_deferred()

func refresh()->void:
	if not is_instance_valid(normal):return
	normal.visible=app._can_turn()
	if not panel.visible:return
	if not normal.visible:
		close()
		return
	_offer_depths()
	app.presentation._idle=0.
	_place()

func capture(event:InputEvent)->bool:
	if not is_instance_valid(normal):return false
	if event is InputEventKey and event.pressed and not event.echo and not (event.ctrl_pressed or event.meta_pressed or event.alt_pressed):
		if event.keycode==KEY_Z and _off_urk() and app._can_turn() and not app.book.get_popup().visible and not app.source_choice.get_popup().visible:
			_colour_depth(not app.board.pilot.depths)
			get_viewport().set_input_as_handled()
			return true
		if event.keycode==KEY_L and app._can_turn() and not app.book.get_popup().visible and not app.source_choice.get_popup().visible:
			toggle()
			get_viewport().set_input_as_handled()
			return true
		if event.keycode==KEY_ESCAPE and panel.visible:
			close()
			get_viewport().set_input_as_handled()
			return true
	if panel.visible and event is InputEventMouseButton and event.pressed:
		var opener:Button=expanded if app.presentation.active else normal
		if not panel.get_global_rect().has_point(event.position) and not opener.get_global_rect().has_point(event.position):close()
	return false

func _changed(on:bool,key:String)->void:
	set_layer(key,on)

func set_layer(key:String,on:bool)->void:
	if not enabled.has(key) or enabled[key]==on:return
	enabled[key]=on
	rows[key].set_pressed_no_signal(on)
	var active:=enabled.values().count(true)
	normal.text="Lagen" if active==3 else "Lagen  %d/3"%active
	expanded.text=normal.text
	var f=app.field
	var r=f.regional
	if key=="habitation":
		habitation.set_enabled(on)
	else:
		if key=="vegetation":
			app.board.set_forest_enabled(on)
			r.north_cover.enabled=on
		f.village.plants.visible=enabled.vegetation
		f.village.animals.visible=enabled.wildlife
		r.ecology.set_layers(enabled.vegetation,enabled.wildlife)
		if key=="wildlife" and r.fauna.follow_plain and r.fauna.plain_lens(r.year,true)>0.:
			# Update the automatic crop immediately even when playback is paused.
			f.draw_frame()
			app._feedback()
		elif not app.board.in_works and r.paint.shader!=r.GROUND_SHADER:
			r.ecology.sync(r)
			r.north_cover.sync(r)
			r.fauna.sync(r)
			r.farming.sync(r)
			r.p14.sync(r)
			r.early.sync(r)
			r.voyage.sync(r)
			r.peat_farms.sync(r,false)
			r.coast.sync(r,false)
	# Some projections are rendered only on demand. A paused date has
	# to repaint too, including a blend between village and chart.
	for viewport in [f.wide,f.detail.viewport,f.chart]:
		if viewport.render_target_update_mode in [SubViewport.UPDATE_DISABLED,SubViewport.UPDATE_ONCE]:
			viewport.render_target_update_mode=SubViewport.UPDATE_ONCE
	app.board.names.queue_redraw()
