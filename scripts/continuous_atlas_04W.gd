extends "res://scripts/classroom_timeline.gd"
## POC-04W. The inherited atlas clock remains authoritative. The large map,
## moving approach and local view share one visible surface and one timeline.
const Approach=preload("res://scripts/approach_04W.gd")
const CREAM:=Color("#faf7e9")
const GOLD:=Color("#fadb92")
const MINT:=Color("#9dded0")
const LIGHT:=Color("#c1d5da")
const TIMES:=[900,1100,1385,1559,1570,1600,1663]
var field
var canvas:ColorRect
var rail:Control
var ui:Control
var nav:HBoxContainer
var tilts:HBoxContainer
var route:Dictionary={}
var views:Dictionary={}
var dates:Dictionary={}
var sources:Dictionary={}
var date_controls:HBoxContainer
var topic:Label
var intro:Label
var evidence:Label
var fine:Label
var key_box:Control
var gauge:HSlider
var play:Button
var atlas_button:Button
var book:OptionButton
var source_choice:OptionButton
var refs_button:Button
var references:ColorRect
var refs_text:RichTextLabel
var compass:Control
var old_row_items:Array=[]
var old_bar:Control
var unified:=false
var overview_requested:=false
var moving_time:=false
var self_driven:=false
var counter:=0.
var delay:=0.
var last_caption:=""

# Later atlas scenes can supply new evidence without duplicating camera,
# hit testing, navigation, comparison handling or the existing clock.
func _new_field():return Approach.new()
func _opening_year()->int:return 1570
func _last_year()->int:return 1668
func _year_keys()->Array:return TIMES
func _add_late_periods()->void:book.add_item("1668 · einde lokaal model",1668)
func _inside_range()->bool:return not regional_active and selected_date>=800 and selected_date<=_last_year()
func _rate()->float:return 32. if counter<1350 else (16. if counter<1559 else 5.)
func _restart_year()->int:return 1350 if field.area=="urk" else 800
func _map_camera()->Camera3D:return field.close.camera

func _ready()->void:
	super._ready()
	if not classroom_ready:return
	_layer_ready(&"region")
	_create_map()
	_layer_ready(&"works")
	if not field.setup(espelo_inset):
		push_error("The wide terrain for POC-04W could not be validated.")
		return
	_layer_ready(&"landscape")
	unified=true
	# Start the demonstration in its actual year. No simulated time during the approach.
	apply_date(_opening_year())
	launch(_opening_year(),true)

func _add_works_periods(_index:int)->void:pass
func _add_saalien_periods()->void:pass
func _add_glacial_periods(_index:int)->void:pass
func _add_prehistory()->void:pass
func _add_early_periods()->void:book.add_item("800 · begin regiokaart",800)

func _create_map()->void:
	canvas=ColorRect.new()
	canvas.name="ContinuousAtlas"
	canvas.color=Color("#112934")
	interface.root.add_child(canvas)
	canvas.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	canvas.hide()
	old_bar=interface.slider.get_parent().get_parent()
	interface.root.move_child(old_bar,-1)
	ui=Control.new()
	canvas.add_child(ui)
	ui.size=Vector2(1280,570)
	rail=Control.new()
	ui.add_child(rail)
	rail.position=Vector2(24,16)
	rail.size=Vector2(244,544)
	field=_new_field()
	field.name="Geography"
	ui.add_child(field)
	field.position=Vector2(287,9)
	field.size=Vector2(976,549)
	field.gui_input.connect(_map_input)
	field.changed.connect(_feedback)
	_text(rail,"FLEVO LACUS",0,0,24,CREAM)
	book=OptionButton.new()
	book.fit_to_longest_item=false
	book.add_item("Ga naar periode…")
	book.set_item_disabled(0,true)
	# Retain the older shortcuts as precise selections. The long master
	# timeline alone cannot make every medieval date convenient to hit.
	for index in CHAPTERS.size():
		if index==2:_add_saalien_periods()
		if index in [3,4]:_add_glacial_periods(index)
		if index==5:_add_prehistory()
		if index==7:_add_early_periods()
		if index==8:
			for mark in [[1250,"veen en water"],[1350,"eerste lokale model"],[1400,"Schokland en Kuinre"],[1500,"kust van de Zuiderzee"]]:
				book.add_item("%s · %s"%mark,mark[0])
		if index==9:_add_late_periods()
		if index in [10,11,12]:_add_works_periods(index)
		book.add_item(CHAPTERS[index][0],index+1)
	book.select(0)
	book.item_selected.connect(_book_date)
	rail.add_child(book)
	book.position=Vector2(0,43)
	book.size=Vector2(243,33)
	book.add_theme_font_size_override("font_size",14)
	_line(rail,95)
	evidence=_text(rail,"",0,109,13,MINT)
	topic=_text(rail,"",0,136,20,CREAM)
	intro=_text(rail,"",0,201,15,CREAM)
	fine=_text(rail,"",0,324,13,GOLD)
	key_box=Control.new()
	rail.add_child(key_box)
	key_box.position=Vector2(0,393)
	key_box.size=Vector2(240,60)
	for i in 4:
		var sw:=ColorRect.new()
		key_box.add_child(sw)
		sw.size=Vector2(11,11)
		sw.position=Vector2(96*(i%2),6+floori(i/2.)*24)
		sw.color=Color(["#477e99","#629897","#8b9b5b","#bec58b"][i])
		var txt:=_text(key_box,["Water","Verdronken veen","Veenland","Overig land"][i],int(sw.position.x)+17,int(sw.position.y)-5,13,LIGHT)
		txt.size.x=120
	_line(rail,456)
	source_choice=OptionButton.new()
	source_choice.fit_to_longest_item=false
	source_choice.add_theme_font_size_override("font_size",14)
	rail.add_child(source_choice)
	for item in [["model","3D-landschap"],["location","Ligging van de Oude Straat"],["1652","Bronkaart rond 1652"],["1850","Bronkaart rond 1850"],["pair","1652 en 1850 naast elkaar"],["difference","Verschil 1652 en 1850"]]:
		sources[item[0]]=source_choice.item_count
		source_choice.add_item(item[1])
	source_choice.position=Vector2(0,466)
	source_choice.size=Vector2(243,33)
	source_choice.item_selected.connect(func(i:int):compare(sources.keys()[i]))
	var bottom:=_row(rail,0,509)
	atlas_button=_button(bottom,"Atlas",100)
	atlas_button.tooltip_text="Keer terug naar de oorspronkelijke atlas op hetzelfde jaar."
	atlas_button.pressed.connect(_show_original)
	refs_button=_button(bottom,"Bronvermelding",138)
	refs_button.pressed.connect(_references)
	references=ColorRect.new()
	ui.add_child(references)
	references.color=Color("#1a3540")
	references.position=field.position
	references.size=field.size
	references.hide()
	refs_text=RichTextLabel.new()
	references.add_child(refs_text)
	refs_text.position=Vector2(22,18)
	refs_text.size=field.size-Vector2(38,36)
	refs_text.bbcode_enabled=true
	refs_text.selection_enabled=true
	refs_text.add_theme_font_size_override("normal_font_size",16)
	refs_text.add_theme_font_size_override("bold_font_size",18)
	refs_text.text=SourceCredits.CREDIT_TEXT
	refs_text.meta_clicked.connect(_open_credit_link)
	compass=Control.new()
	field.add_child(compass)
	compass.position=Vector2(933,504)
	compass.mouse_filter=Control.MOUSE_FILTER_IGNORE
	compass.draw.connect(_draw_compass)
	nav=_row(field,14,13)
	tilts=_row(field,741,13)
	for pair in [["region","Zuiderzee",104],["sch","Schokland",103],["kuin","Kuinre",78],["urk","Urk",68]]:
		var key:String=pair[0]
		var b:=_button(nav,pair[1],pair[2],true)
		b.pressed.connect(go.bind(key))
		route[key]=b
	for pair in [["tilt","Schuin",78],["top","Boven",74],["cliff","Klif",58]]:
		var key:String=pair[0]
		var b:=_button(tilts,pair[1],pair[2],true)
		b.pressed.connect(look.bind(key))
		views[key]=b
	var scale_row:=_row(field,321,502)
	var back:=_button(scale_row,"−",40)
	back.tooltip_text="Naar de hele Zuiderzee in deze regio"
	back.pressed.connect(go.bind("region"))
	gauge=HSlider.new()
	gauge.max_value=1
	gauge.step=.001
	gauge.custom_minimum_size=Vector2(242,32)
	gauge.tooltip_text="Sleep van het overzicht naar Urk. Ook het muiswiel werkt."
	scale_row.add_child(gauge)
	gauge.value_changed.connect(_scrub_distance)
	gauge.drag_ended.connect(_settle)
	var onward:=_button(scale_row,"+",40)
	onward.tooltip_text="Naar Urk"
	onward.pressed.connect(go.bind("urk"))
	var row:HBoxContainer=interface.date_label.get_parent()
	for n in row.get_children():
		if n==interface.feedback or n.name in ["ViewerZoomControls","ViewerCameraControls"] or n.is_ancestor_of(camera_angle_choice):old_row_items.append(n)
	date_controls=_row(row,0,0)
	date_controls.hide()
	play=_button(date_controls,"Afspelen",100)
	play.pressed.connect(_play)
	var keys:=_year_keys()
	for t in keys:
		var b:=_button(date_controls,str(t),64 if keys.size()<=7 else 54,true)
		b.pressed.connect(pick_year.bind(t))
		dates[t]=b
	interface.root.resized.connect(_fit)
	_fit()

func _draw_compass()->void:
	var c:=compass
	c.draw_circle(Vector2.ZERO,24.,Color("#122932bd"),true,-1.,true)
	c.draw_string(ThemeDB.fallback_font,Vector2(-13,-6),"N",HORIZONTAL_ALIGNMENT_CENTER,26.,13,CREAM)
	var camera:Camera3D=_map_camera()
	var dir:=Vector2.UP
	if field.turn>0. and field.depth>.69:
		var b:=camera.basis
		dir=Vector2(-b.x.z,b.y.z).normalized()
	var wing:=dir.orthogonal()
	var o:=Vector2(0,7)
	c.draw_colored_polygon(PackedVector2Array([o+dir*11.,o-dir*8.+wing*6.,o-dir*4.,o-dir*8.-wing*6.]),MINT)

func _references()->void:
	if references.visible:
		_hide_references()
		return
	delay=0
	_pause()
	field.set_process(false)
	references.show()
	refs_text.scroll_to_line(0)
	refs_button.text="Terug naar kaart"

func _hide_references()->void:
	if not references.visible:return
	references.hide()
	refs_button.text="Bronvermelding"
	field.set_process(field.running and field.active)

func _fit()->void:
	if not is_instance_valid(ui):return
	var room:Vector2=interface.root.size-Vector2(0,146)
	var k:=minf(room.x/1280.,room.y/570.)
	ui.scale=Vector2.ONE*k
	ui.position=((room-ui.size*k)*.5).round()

func _line(p:Control,y:int)->void:
	var line:=ColorRect.new()
	p.add_child(line)
	line.color=Color("#355560")
	line.position=Vector2(0,y)
	line.size=Vector2(242,1)

func _text(p:Control,s:String,x:int,y:int,pt:int,c:Color)->Label:
	var l:=Label.new()
	p.add_child(l)
	l.position=Vector2(x,y)
	l.size=Vector2(242,22)
	l.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_font_size_override("font_size",pt)
	l.add_theme_color_override("font_color",c)
	l.add_theme_constant_override("line_spacing",2)
	l.text=s
	return l

func _row(p:Control,x:int,y:int)->HBoxContainer:
	var h:=HBoxContainer.new()
	p.add_child(h)
	h.position=Vector2(x,y)
	h.add_theme_constant_override("separation",5)
	return h

func _button(p:Control,title:String,w:int,toggle:bool=false)->Button:
	var b:=Button.new()
	b.text=title
	b.toggle_mode=toggle
	b.custom_minimum_size=Vector2(w,33)
	b.add_theme_font_size_override("font_size",14)
	for entry in [["normal","#203d49"],["hover","#375965"],["pressed","#9dded0"],["hover_pressed","#b5eee2"],["disabled","#34525b"]]:
		var style:=StyleBoxFlat.new()
		style.bg_color=Color(entry[1])
		style.set_corner_radius_all(5)
		b.add_theme_stylebox_override(entry[0],style)
	b.add_theme_color_override("font_pressed_color",Color("#122932"))
	b.add_theme_color_override("font_hover_pressed_color",Color("#122932"))
	b.add_theme_color_override("font_color",CREAM)
	p.add_child(b)
	return b

func _show_selected_date()->void:
	super._show_selected_date()
	if not unified:return
	_hide_references()
	var in_range:=_inside_range()
	if not in_range:
		overview_requested=false
		_leave()
		return
	if overview_requested:
		east_button.visible=true
		return
	if not canvas.visible:
		canvas.show()
		date_controls.show()
		for n in old_row_items:n.hide()
		field.reset()
		source_choice.select(0)
		_fit()
	if not self_driven and selected_date!=field.year:delay=0.
	if not self_driven and moving_time:_pause()
	if field.shown_source!="model" and field.year!=selected_date:compare("model")
	_present_date()

func _present_date()->void:
	field.update_year(selected_date)
	_feedback()

func _leave()->void:
	if not canvas.visible:return
	_pause()
	delay=0
	field.stop()
	canvas.hide()
	date_controls.hide()
	for n in old_row_items:n.show()
	_sync_viewer_zoom()
	_update_view_feedback()

func _show_original()->void:
	overview_requested=true
	_leave()
	_show_selected_date()
	east_button.visible=_inside_range()
	if selected_date>=1350:espelo_button.visible=true

func _open_east()->void:
	if not unified:return
	overview_requested=false
	_show_selected_date()
	if canvas.visible:go("region")

func _toggle_espelo()->void:
	if not unified:return
	launch(selected_date if selected_date>=1350 and selected_date<=_last_year() else 1570)

func _book_date(index:int)->void:
	var choice:=book.get_item_id(index)
	book.select(0)
	if choice>=800:pick_year(choice)
	else:_choose_chapter(choice)

func _choose_chapter(i:int)->void:
	if not unified:
		super._choose_chapter(i)
		return
	_pause()
	delay=0.
	overview_requested=false
	if i==9 or i==16:
		chapter_choice.select(0)
		launch(1570 if i==9 else 1385)
		return
	if i==8:
		chapter_choice.select(0)
		pick_year(1100)
		go("region")
		return
	super._choose_chapter(i)

func launch(t:float,opening:bool=false)->void:
	overview_requested=false
	pick_year(t)
	if not canvas.visible:return
	if opening:
		delay=1.65
		_feedback()
	else:go("urk")

func pick_year(t:float)->void:
	_pause()
	delay=0
	if field.shown_source!="model":compare("model")
	dragging=false
	has_pending=false
	pending_episode=-1
	pending_full_position=-1
	apply_date(t)

func go(key:String)->void:
	delay=0
	source_choice.select(0)
	field.move_to(key)
	_feedback()

func look(key:String)->void:
	delay=0
	source_choice.select(0)
	field.move_to("urk" if key=="cliff" else field.area,key,-1.,1. if key=="cliff" else field.goal_depth)
	_feedback()

func _scrub_distance(v:float)->void:
	delay=0
	source_choice.select(0)
	field.move_to("urk" if v>0 else "region","",.0,v)

func _settle(_changed:bool)->void:
	if field.year>=1350 and field.depth>Approach.JOIN_START and field.depth<Approach.JOIN_END:
		field.move_to("urk","",.32,.62 if field.depth>=.51 else .4)

func _map_input(event:InputEvent)->void:
	if field.shown_source!="model":return
	if event is InputEventMouseButton and event.pressed:
		var direction:=0.
		if event.button_index==MOUSE_BUTTON_WHEEL_UP:direction=.15
		if event.button_index==MOUSE_BUTTON_WHEEL_DOWN:direction=-.15
		if direction!=0:
			delay=0
			var current:float=field.depth if field.running and field.duration>.40 else field.goal_depth
			var t:=clampf(current+direction,0.,1.)
			if field.year>=1350 and t>Approach.JOIN_START and t<Approach.JOIN_END:t=.62 if direction>0 else .40
			field.move_to("urk" if t>0 else "region","",.38,t)
			field.accept_event()
		elif event.button_index==MOUSE_BUTTON_LEFT and event.double_click:
			go("region" if field.goal_depth>.75 else "urk")
			field.accept_event()

func compare(key:String)->void:
	_hide_references()
	delay=0
	_pause()
	source_choice.select(sources[key])
	field.select_source(key)
	_feedback()

func _play()->void:
	_hide_references()
	delay=0
	if moving_time:
		_pause()
		return
	if field.shown_source!="model":compare("model")
	if selected_date>=_last_year():pick_year(_restart_year())
	counter=selected_date
	moving_time=true
	play.text="Pauze"

func _pause()->void:
	moving_time=false
	if is_instance_valid(play):play.text="Afspelen"

func _next_counter(delta:float)->float:
	return minf(_last_year(),counter+minf(delta,.25)*_rate())

func _process(delta:float)->void:
	super._process(delta)
	if not unified or not canvas.visible:return
	if delay>0:
		delay=maxf(0.,delay-minf(.10,delta))
		if delay<=0:go("urk")
	if not moving_time:return
	counter=_next_counter(delta)
	var step:=roundf(counter)
	if selected_date!=step:
		self_driven=true
		apply_date(step)
		self_driven=false
	if counter>=_last_year():_pause()

func _input(event:InputEvent)->void:
	if unified and canvas.visible and event is InputEventKey and event.pressed and not event.echo:
		if event.keycode==KEY_ESCAPE:
			_pause()
			if references.visible:_hide_references()
			elif field.shown_source!="model":compare("model")
			else:go("region")
			get_viewport().set_input_as_handled()
			return
	super._input(event)

func _unhandled_input(event:InputEvent)->void:
	if unified and canvas.visible and event is InputEventMouse:return
	super._unhandled_input(event)

func _feedback()->void:
	if not unified or not canvas.visible:return
	var t:=int(selected_date)
	var nearby:bool=field.depth>Approach.JOIN_START and t>=1350
	var browsing:bool=field.shown_source!="model"
	gauge.set_value_no_signal(field.depth)
	gauge.get_parent().visible=not browsing
	nav.visible=not browsing
	tilts.visible=not browsing
	compass.visible=not browsing
	compass.queue_redraw()
	for key in route:route[key].set_pressed_no_signal(key==field.area)
	for key in views:views[key].set_pressed_no_signal(key==field.angle)
	views.cliff.disabled=t<1350
	views.cliff.tooltip_text="Het klifdetail is beschikbaar vanaf 1350." if t<1350 else "Kijk vanaf zee naar de steile westkant van Urk."
	for d in dates:dates[d].set_pressed_no_signal(d==t)
	var local_phase:bool=field.local_part>.001
	var mode:="regioreconstructie" if t in [800,900,1100,1400,1600] else "tussenbeeld"
	if t>1600:mode="regiokaart rond 1600"
	if local_phase:mode="Urk · werkhypothese"
	if browsing:mode="vergelijking"
	interface.date_label.text="%d n.Chr. · %s"%[t,mode]
	var item:="%s/%s/%d/%s/%s/%s/%s/%s/%s"%[field.area,field.angle,t,field.shown_source,nearby,local_phase,delay>0,field.running,field.close.view_id]
	if last_caption==item:return
	last_caption=item
	key_box.visible=not nearby and not browsing
	if browsing:
		evidence.text="VERGELIJKINGSKAART"
		topic.text=espelo_inset.stage_label.text
		intro.text=espelo_inset.caption.text
		fine.text=espelo_inset.limitations.text+"\nKies 3D-landschap om terug te gaan."
		if field.shown_source=="location":
			intro.text="De straat wijst naar het noordwesten. Post (2019) plaatst het eilandje ten zuidwesten van het dorp. Beide richtingen zijn onzeker."
			fine.text="Ligging van nu. De pijlen geven mogelijke richtingen aan.\n© OpenStreetMap contributors (ODbL) · BAG/TOP10NL · A. Post."
		elif field.shown_source=="pair":
			intro.text="Rond 1652 strekt Urk zich verder uit naar het zuidwesten. De kaarten verschillen ook in de weergave van binnenwater."
			fine.text="De kaarten gebruiken dezelfde schaal en uitsnede. De kusten blijven schattingen.\nKies 3D-landschap om terug te gaan."
	elif nearby:
		evidence.text="URK    /    WERKHYPOTHESE"
		topic.text=espelo_inset.stage_label.text
		intro.text=espelo_inset.caption.text
		fine.text="De kust en de kerkplek zijn onzeker. Het model is niet op schaal. De hoogte is uitvergroot."
		if field.close.view_id=="cliff":
			topic.text="De westkant van Urk"
			intro.text="De zee slaat land weg langs de steile rand van de keileembult. Naar het noorden en oosten loopt de bult geleidelijk af."
		elif t>=1570 and t<1600:
			topic.text="Het kerkeilandje"
			intro.text="Rond 1570 kwam de oude kerk mogelijk op een apart eilandje te staan. In dit model ligt dat in het verlengde van de Oude Straat."
		if t>1600:fine.text+="\nDe regiokaart blijft op 1600 staan."
	elif t>=1500:
		evidence.text="ZUIDERZEE    /    REGIO"
		topic.text={"kuin":"De kust bij Kuinre","sch":"Schokland","urk":"Op weg naar Urk"}.get(field.area,"Van zee naar eiland")
		intro.text="Kies Urk en volg de Oude Straat naar het westen. Daar lag mogelijk de oude kerk."
		if field.area=="sch":intro.text="Aan de noordkant van Schokland ligt Emmeloord. In het zuiden zie je Ens. De huizen zijn uitvergrote symbolen."
		if field.area=="kuin":intro.text="Ten noordwesten van Kuinre ligt de tweede woonplek van Fenehuysen. Smalle waterlopen kunnen onderbroken lijken."
		if field.area=="urk" and field.running and t<1663:intro.text="Je nadert de keileembult van Urk. Volg de Oude Straat naar het westen. Daar stond mogelijk de oude kerk."
		if delay>0:intro.text="Je vliegt zo naar Urk. Het jaar blijft gelijk. Met de schuif op de kaart bepaal je zelf de afstand."
		fine.text="Tussen 1500 en 1600 zijn de oevers geschat. Het reliëf is uitvergroot." if t<1600 else "Het regiobeeld blijft op 1600 staan. Het lokale model loopt door tot 1668."
	else:
		east_panel.area=field.area if field.area in ["sch","kuin"] else "region"
		east_panel.year=t
		east_panel._update_caption()
		evidence.text="ZUIDERZEE    /    REGIO" if t>=1300 else "MIDDELEEUWEN    /    REGIO"
		topic.text=east_panel._topic.text
		intro.text=east_panel.caption.text
		fine.text=east_panel.note.text
		if t<1350 and field.area=="urk":
			topic.text="Het land rond Urk"
			intro.text="De veengrond rond de keileembult verdwijnt stukje bij beetje. Kies 1385 of later voor het lokale model met de Oude Straat."
			fine.text="Voor 1350 blijft de camera op de regiokaart. De oevers zijn geschat."
	_fit_caption()

# Allow two lines for longer headings. Check actual wrapped text, including
# the source notes, even at desktop aspect ratios with a tall map area.
func _fit_caption()->void:
	var limit:=key_box.position.y-4. if key_box.visible else 450.
	topic.size.y=1
	intro.position.y=maxf(180.,topic.position.y+topic.get_minimum_size().y+10.)
	for pt in [15,14,13,12]:
		intro.add_theme_font_size_override("font_size",pt)
		fine.add_theme_font_size_override("font_size",mini(pt,13))
		intro.size.y=1
		fine.size.y=1
		var bottom:=intro.position.y+intro.get_minimum_size().y
		var note_height:=fine.get_minimum_size().y
		fine.position.y=maxf(bottom+12.,minf(315.,limit-note_height))
		if fine.position.y+note_height<=limit:break
