extends PanelContainer
## The main timeline commits every requested date. This panel only advances it.
signal date_requested(value:float)
signal dismissed

const Region=preload("res://scripts/eastern_region_04V.gd")
const YEARS:=[800,900,1100,1250,1400,1500]
const RATE:=26.0
const STEP:=3.0
const INK:=Color("#f6f5eb")
const MUTED:=Color("#bdcfd4")
const GOLD:=Color("#f8d789")
const AQUA:=Color("#9fdacf")

var map:TextureRect
var viewport:SubViewport
var model
var year:float=-1.0
var playing:=false
var view_buttons:Dictionary={}
var phase_buttons:Dictionary={}
var play_button:Button
var close_button:Button
var caption:Label
var note:Label
var _date:Label
var _topic:Label
var _progress:ColorRect
var _angle:="tilt"
var _pending:=0.0
var area_buttons:Dictionary={}
var area:="region"
var approach:Tween

func configure()->void:
	hide()
	set_process(false)
	set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	offset_left=26
	offset_right=1254
	offset_top=20
	offset_bottom=555
	var frame:=_style(Color("#152c36"),12)
	frame.border_color=Color("#5e7f88")
	frame.set_border_width_all(1)
	frame.set_content_margin_all(20)
	add_theme_stylebox_override("panel",frame)
	var layout:=HBoxContainer.new()
	layout.add_theme_constant_override("separation",13)
	add_child(layout)
	map=TextureRect.new()
	map.name="RegionalMap"
	map.custom_minimum_size=Vector2(880,495)
	map.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	map.stretch_mode=TextureRect.STRETCH_SCALE
	map.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
	layout.add_child(map)
	viewport=SubViewport.new()
	viewport.size=Vector2i(1600,900)
	viewport.own_world_3d=true
	viewport.render_target_update_mode=SubViewport.UPDATE_DISABLED
	map.add_child(viewport)
	map.texture=viewport.get_texture()
	var area_box:=HBoxContainer.new()
	map.add_child(area_box)
	area_box.position=Vector2(12,12)
	area_box.add_theme_constant_override("separation",4)
	for pair in [["region","Regio"],["sch","Schokland"],["kuin","Kuinre"]]:
		var key:String=pair[0]
		var b:=_button(area_box,pair[1],Rect2(0,0,85,32),true)
		b.custom_minimum_size=Vector2(101 if key=="sch" else 74,32)
		b.set_pressed_no_signal(key==area)
		b.pressed.connect(select_area.bind(key))
		area_buttons[key]=b

	# The fixed slots keep the controls still as the timeline changes captions.
	var side:=Control.new()
	side.custom_minimum_size=Vector2(295,495)
	layout.add_child(side)
	_label(side,"Urk en Schokland",Rect2(0,0,213,32),21,INK)
	close_button=_button(side,"Sluiten",Rect2(218,0,77,32))
	close_button.pressed.connect(_dismiss)
	_date=_label(side,"",Rect2(0,43,188,34),21,GOLD)
	play_button=_button(side,"Afspelen",Rect2(190,43,105,34))
	play_button.pressed.connect(_toggle_play)
	_fill(side,Rect2(0,87,295,3),Color("#395965"))
	_progress=_fill(side,Rect2(0,87,0,3),GOLD)
	for i in YEARS.size():
		var y:int=YEARS[i]
		var b:=_button(side,str(y),Rect2((i%3)*100,floori(i/3.0)*35+101,95,30),true)
		b.pressed.connect(_select_year.bind(y))
		phase_buttons[y]=b
	_label(side,"Kijkhoek",Rect2(0,178,86,31),15,MUTED)
	for key in ["tilt","top"]:
		var tilt:bool=key=="tilt"
		var b:=_button(side,"Schuin" if tilt else "Boven",Rect2(100 if tilt else 200,178,95,31),true)
		b.pressed.connect(_select_view.bind(key))
		view_buttons[key]=b
	_fill(side,Rect2(0,222,295,1),Color("#395965"))
	_topic=_label(side,"",Rect2(0,233,295,24),17,AQUA)
	caption=_label(side,"",Rect2(0,260,295,94),15,INK)
	caption.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	caption.vertical_alignment=VERTICAL_ALIGNMENT_TOP
	_swatch(side,0,360,"Water","#477e99")
	_swatch(side,118,360,"Verdronken veen","#629897")
	_swatch(side,0,385,"Veenland","#8b9b5b")
	_swatch(side,118,385,"Overig land","#bec58b")
	_fill(side,Rect2(0,419,295,1),Color("#395965"))
	note=_label(side,"Kusten en dorpsplekken zijn geschat.\nDe tussenjaren zijn berekend.\nHoogteverschillen zijn uitvergroot.",Rect2(0,430,295,65),14,MUTED)
	note.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	note.vertical_alignment=VERTICAL_ALIGNMENT_TOP

func open_at(value:float)->bool:
	if value<800.0 or value>1500.0:return false
	_stop()
	if model==null:
		model=Region.new()
		viewport.add_child(model)
		if not model.configure():
			model.free()
			model=null
			return false
	show()
	_select_view(_angle)
	show_year(value)
	return true

func show_year(value:float)->void:
	if not visible or model==null:return
	if value<800.0 or value>1500.0:
		close_panel()
		return
	if value>=1500.0:_stop()
	if year==value:return
	year=value
	_date.text="Modeljaar %d"%int(year)
	_progress.size.x=295.0*(year-800.0)/700.0
	for y in phase_buttons:
		phase_buttons[y].set_pressed_no_signal(year==float(y))
	model.set_year(year)
	_update_caption()
	viewport.render_target_update_mode=SubViewport.UPDATE_ONCE

func _update_caption()->void:
	note.text="Kusten en dorpsplekken zijn geschat.\nDe tussenjaren zijn berekend.\nHoogteverschillen zijn uitvergroot."
	if area=="kuin":
		note.text="Ligging geschat, reliëf uitvergroot.\nSmalle waterlopen kunnen op de kaart onderbroken lijken."
		if year<1050:
			_topic.text="De kust bij het latere Kuinre"
			caption.text="Het veen steekt ver het water in. De huizen verschijnen pas later in dit model. Dat bewijst niet dat dit land toen leeg was."
		elif year<1300:
			_topic.text="Mogelijk Fenehuysen I"
			caption.text="Ten zuidwesten van Kuinre was een bewoond veengebied. Of de mensen hun dorp Fenehuysen noemden, is onzeker."
		elif year<1375:
			_topic.text="Sporen van een tweede woonplek"
			caption.text="Verder naar het noorden zijn ook sporen van bewoning gevonden. We weten niet of dezelfde mensen daarheen trokken."
		else:
			_topic.text="Fenehuysen II"
			caption.text="Bij het huidige Kuinderbos zijn sloten en aardewerk gevonden. Die maken deze tweede woonplek aannemelijker dan de eerste."
	elif area=="sch":
		if year<1050:
			_topic.text="Een eiland in wording"
			caption.text="Dit is het gebied van het latere Schokland. Onderzoekers verschillen van mening over wanneer het een eiland werd."
		elif year<1375:
			_topic.text="Wonen op kleine terpen"
			caption.text="De boerderijen stonden verspreid op kleine verhogingen in het veen. De huisjes laten zien hoe dat eruit kan hebben gezien."
		else:
			_topic.text="Samen op hogere terpen"
			caption.text="Bewoners gingen dichter bij elkaar wonen. In het noorden lag Emmeloord, in het zuiden Ens. De huizen zijn symbolen."
	elif year<1050:
		_topic.text="Veen tussen Urk en Schokland"
		caption.text="Urk en Schokland lagen mogelijk aan elkaar vast. Wanneer het water ze scheidde, is onzeker."
	elif year<1300:
		_topic.text="Wonen op het veen"
		caption.text="Op Schokland woonden mensen in verspreide groepjes. De kaart toont een mogelijke plek voor Fenehuysen I."
	elif year<1375:
		_topic.text="Sporen van een tweede woonplek"
		caption.text="Mogelijk trokken de bewoners van Fenehuysen naar een andere plek. Of en wanneer dat gebeurde, is onzeker."
	else:
		_topic.text="Van Schokland tot Kuinre"
		caption.text="Ens lag in het zuiden van Schokland, Emmeloord in het noorden. Bij het Kuinderbos zijn sporen gevonden van Fenehuysen II."

func select_area(key:String)->void:
	if model==null or key not in area_buttons:return
	for k in area_buttons:area_buttons[k].set_pressed_no_signal(k==key)
	if key==area:return
	area=key
	_update_caption()
	if approach!=null:approach.kill()
	approach=create_tween()
	approach.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	approach.tween_method(_apply_frame,model.framing,model.FRAMES[area],.54)

func _apply_frame(value:Vector3)->void:
	model.frame_at(value)
	viewport.render_target_update_mode=SubViewport.UPDATE_ONCE

func close_panel()->void:
	_stop()
	if approach!=null:approach.kill()
	area="region"
	_update_caption()
	for k in area_buttons:area_buttons[k].set_pressed_no_signal(k==area)
	if model!=null:model.frame_at(model.FRAMES.region)
	hide()
	viewport.render_target_update_mode=SubViewport.UPDATE_DISABLED

func _dismiss()->void:
	close_panel()
	dismissed.emit()

func _select_view(key:String)->void:
	_angle=key
	for k in view_buttons:
		view_buttons[k].set_pressed_no_signal(k==key)
	model.set_view(key)
	viewport.render_target_update_mode=SubViewport.UPDATE_ONCE

func _select_year(value:int)->void:
	_stop()
	phase_buttons[value].set_pressed_no_signal(true)
	date_requested.emit(float(value))

func _toggle_play()->void:
	if playing:
		_stop()
		return
	if year>=1500.0:date_requested.emit(800.0)
	_pending=0.0
	playing=true
	play_button.text="Pauze"
	set_process(true)

func _stop()->void:
	playing=false
	set_process(false)
	play_button.text="Afspelen"
	_pending=0.0

func _process(delta:float)->void:
	if not playing:return
	_pending+=delta*RATE
	if _pending<STEP:return
	# Batch missed steps into one atlas update, never a loop of expensive redraws.
	var jump:=floorf(_pending/STEP)*STEP
	_pending-=jump
	var value:=minf(year+jump,1500.0)
	if value>=1500.0:_stop()
	date_requested.emit(value)

func _style(colour:Color,radius:int)->StyleBoxFlat:
	var box:=StyleBoxFlat.new()
	box.bg_color=colour
	box.set_corner_radius_all(radius)
	return box

func _button(parent:Control,title:String,rect:Rect2,selectable:=false)->Button:
	var b:=Button.new()
	b.text=title
	b.toggle_mode=selectable
	b.add_theme_font_size_override("font_size",15)
	b.add_theme_stylebox_override("normal",_style(Color("#284754"),6))
	b.add_theme_stylebox_override("hover",_style(Color("#375e6a"),6))
	b.add_theme_stylebox_override("pressed",_style(AQUA,6))
	b.add_theme_stylebox_override("hover_pressed",_style(Color("#b2e9dd"),6))
	b.add_theme_color_override("font_color",INK)
	b.add_theme_color_override("font_pressed_color",Color("#102e38"))
	b.add_theme_color_override("font_hover_pressed_color",Color("#102e38"))
	b.position=rect.position
	b.size=rect.size
	parent.add_child(b)
	return b

func _label(parent:Control,message:String,rect:Rect2,pixels:int,colour:Color)->Label:
	var l:=Label.new()
	l.add_theme_font_size_override("font_size",pixels)
	l.add_theme_color_override("font_color",colour)
	l.add_theme_constant_override("line_spacing",2)
	l.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	l.position=rect.position
	l.size=rect.size
	parent.add_child(l)
	l.text=message
	return l

func _fill(parent:Control,rect:Rect2,colour:Color)->ColorRect:
	var c:=ColorRect.new()
	c.position=rect.position
	c.size=rect.size
	c.color=colour
	c.mouse_filter=Control.MOUSE_FILTER_IGNORE
	parent.add_child(c)
	return c

func _swatch(side:Control,x:int,y:int,title:String,colour:String)->void:
	_fill(side,Rect2(x,y+4,16,14),Color(colour))
	_label(side,title,Rect2(x+24,y,94 if x==0 else 153,22),14,INK)
