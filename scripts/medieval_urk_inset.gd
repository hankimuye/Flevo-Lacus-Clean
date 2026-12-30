extends PanelContainer
## POC-04U. Three views of one hypothesis, distinct from the source maps.
signal date_requested(value:float)
signal dismissed
const Model=preload("res://scripts/medieval_urk_model.gd")
const Source1652=preload("res://scripts/urk_1652_source.gd")
const REFERENCE_PATH:="res://data_urk_alignment/modern_alignment.png"
const FIRST:=1350
const LAST:=1668
const PHASES:=[1350,1385,1559,1570,1600,1663]
const MODEL_NOTICE:="De kerkplek is onzeker, de kustvorm globaal. De hoogteverschillen zijn uitvergroot."
const MODEL_SOURCES:="Van der Meer e.a. (2010), Post en Van Geel (2024), archeologienota en RCE. Bij Ligging zie je ook de zuidwestelijke kerkplek van Post (2019)."
var view_choices:=HBoxContainer.new()
var enlarge_button:=Button.new()
var content:=HBoxContainer.new()
var stack:=VBoxContainer.new()
var aspect:=AspectRatioContainer.new()
var view_buttons:Dictionary={}
var model:Node3D
var viewport:SubViewport
var map:TextureRect
var year:float=-1
var date_label:Label
var stage_label:Label
var warning:Label
var limitations:Label
var caption:Label
var source_note:Label
var slider:=HSlider.new()
var close_button:=Button.new()
var play_button:=Button.new()
var reference_button:=Button.new()
var reference_texture:Texture2D
var reference_mode:=false
var source_mode:=false
var source_button:=Button.new()
var source_viewport:SubViewport
var source_view:Node3D
var phase_buttons:Dictionary={}
var phase_row:HBoxContainer
var source_options:=HBoxContainer.new()
var source_option_buttons:Dictionary={}
var source_variant:="1652"
var render_count:=0
var playing:=false
var play_clock:=0.0
var requested_year:=-1.0

func configure()->void:
	var style:=StyleBoxFlat.new()
	style.bg_color=Color("#192c36")
	style.border_color=Color("#7f9aa5")
	style.set_border_width_all(1)
	style.set_corner_radius_all(10)
	for side in [SIDE_LEFT,SIDE_RIGHT,SIDE_TOP,SIDE_BOTTOM]:style.set_content_margin(side,10)
	add_theme_stylebox_override("panel",style)
	add_child(content)
	content.add_theme_constant_override("separation",16)
	stack.add_theme_constant_override("separation",3)
	stack.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	content.add_child(stack)
	var title_row:=HBoxContainer.new()
	stack.add_child(title_row)
	var title:=label(title_row,"Oude Straat · Espelo",19)
	title.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	reference_button.text="Ligging"
	reference_button.toggle_mode=true
	reference_button.add_theme_font_size_override("font_size",13)
	reference_button.tooltip_text="Vergelijk de huidige Oude Straat met de twee mogelijke richtingen naar Espelo."
	reference_button.toggled.connect(set_reference_mode)
	title_row.add_child(reference_button)
	source_button.text="1652"
	source_button.toggle_mode=true
	source_button.add_theme_font_size_override("font_size",13)
	source_button.tooltip_text="Vergelijk de RCE-bronkaarten rond 1652 (Koel, 1668) en 1850; geen gemeten hoogtes."
	source_button.toggled.connect(set_source_mode)
	title_row.add_child(source_button)
	play_button.text="Afspelen"
	play_button.add_theme_font_size_override("font_size",13)
	play_button.pressed.connect(toggle_play)
	title_row.add_child(play_button)
	close_button.text="Sluiten"
	close_button.add_theme_font_size_override("font_size",13)
	close_button.pressed.connect(func():stop_play();dismissed.emit())
	title_row.add_child(close_button)
	var view_row:=HBoxContainer.new()
	stack.add_child(view_row)
	warning=label(view_row,"3D-werkhypothese · niet op schaal",13,Color("#f5d88a"))
	warning.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	view_row.add_child(view_choices)
	view_choices.add_theme_constant_override("separation",3)
	for entry in [["overview","Overzicht","Bekijk de bult en het lagere land erachter."],["cliff","Klif","Kijk vanaf zee naar de steile rand van de keileembult."],["top","Boven","Bekijk de Oude Straat en het eiland van boven. Noord is boven."]]:
		var b:=Button.new()
		var id:String=entry[0]
		b.text=entry[1]
		b.tooltip_text=entry[2]
		b.add_theme_font_size_override("font_size",13)
		b.toggle_mode=true
		b.set_pressed_no_signal(id=="overview")
		b.pressed.connect(select_model_view.bind(id))
		view_choices.add_child(b)
		view_buttons[id]=b
	limitations=label(stack,MODEL_NOTICE,13,Color("#e4d8ac"))
	limitations.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	enlarge_button.text="Groot"
	enlarge_button.toggle_mode=true
	enlarge_button.add_theme_font_size_override("font_size",13)
	enlarge_button.tooltip_text="Geef de afbeelding meer ruimte of ga terug naar het kleine venster."
	enlarge_button.toggled.connect(set_enlarged)
	view_row.add_child(enlarge_button)
	aspect.ratio=16.0/9.0
	aspect.custom_minimum_size=Vector2(430,242)
	aspect.size_flags_horizontal=Control.SIZE_SHRINK_CENTER
	stack.add_child(aspect)
	map=TextureRect.new()
	map.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	map.stretch_mode=TextureRect.STRETCH_SCALE
	map.mouse_filter=Control.MOUSE_FILTER_IGNORE
	aspect.add_child(map)
	viewport=SubViewport.new()
	viewport.size=Vector2i(960,540)
	viewport.msaa_3d=Viewport.MSAA_2X
	viewport.own_world_3d=true
	viewport.render_target_update_mode=SubViewport.UPDATE_DISABLED
	add_child(viewport)
	model=Model.new()
	viewport.add_child(model)
	model.configure()
	map.texture=viewport.get_texture()
	reference_texture=load(REFERENCE_PATH) as Texture2D
	reference_button.disabled=reference_texture==null
	var date_row:=HBoxContainer.new()
	stack.add_child(date_row)
	date_label=label(date_row,"Modeljaar",15)
	stage_label=label(date_row,"",14)
	stage_label.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	stage_label.horizontal_alignment=HORIZONTAL_ALIGNMENT_RIGHT
	caption=label(stack,"",14)
	caption.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	caption.custom_minimum_size.y=57
	slider.min_value=FIRST
	slider.max_value=LAST
	slider.step=1
	slider.custom_minimum_size.y=22
	stack.add_child(slider)
	slider.value_changed.connect(scrub)
	phase_row=HBoxContainer.new()
	stack.add_child(phase_row)
	for p in PHASES:
		var b:=Button.new()
		b.text=str(p)
		b.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		b.add_theme_font_size_override("font_size",13)
		b.tooltip_text="Selecteer dit modeljaar op de hoofdtijdlijn."
		var selected:=float(p)
		b.pressed.connect(func():scrub(selected))
		phase_row.add_child(b)
		phase_buttons[p]=b
	stack.add_child(source_options)
	for entry in [["1652","1652"],["1850","1850"],["pair","Naast elkaar"],["difference","Verschil"]]:
		var b:=Button.new()
		var value:String=entry[0]
		b.text=entry[1]
		b.toggle_mode=true
		b.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		b.add_theme_font_size_override("font_size",13)
		b.pressed.connect(func():select_source_variant(value))
		source_options.add_child(b)
		source_option_buttons[value]=b
	source_options.hide()
	source_note=label(stack,MODEL_SOURCES,12,Color("#b7c8ce"))
	source_note.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	offset_left=-500
	offset_right=-26
	offset_top=20
	offset_bottom=555
	visibility_changed.connect(_on_visibility)
	hide()

func label(parent:Control,value:String,font_size:int,tint:Color=Color("#f8f6e8"))->Label:
	var node:=Label.new()
	node.text=value
	node.add_theme_font_size_override("font_size",font_size)
	node.add_theme_color_override("font_color",tint)
	parent.add_child(node)
	return node

func show_year(value:float)->void:
	if value<FIRST or value>LAST:return
	if playing and value!=requested_year and value!=year:stop_play()
	slider.set_value_no_signal(value)
	if value==year:return
	year=value
	model.set_year(year)
	if not reference_mode and not source_mode:
		viewport.render_target_update_mode=SubViewport.UPDATE_ONCE
		render_count+=1
		update_model_caption()

# Only the TextureRect container moves. Keep the same camera, SubViewport,
# timeline, source selection and playback state in both layouts.
func set_enlarged(enabled:bool)->void:
	enlarge_button.set_pressed_no_signal(enabled)
	enlarge_button.text="Klein" if enabled else "Groot"
	if enabled:
		if aspect.get_parent()!=content:aspect.reparent(content,false)
		content.move_child(aspect,0)
		aspect.custom_minimum_size=Vector2(736,414)
		aspect.size_flags_vertical=Control.SIZE_SHRINK_CENTER
		stack.size_flags_vertical=Control.SIZE_SHRINK_CENTER
		offset_left=-1254
	else:
		if aspect.get_parent()!=stack:aspect.reparent(stack,false)
		stack.move_child(aspect,3)
		aspect.custom_minimum_size=Vector2(430,242)
		aspect.size_flags_vertical=Control.SIZE_FILL
		stack.size_flags_vertical=Control.SIZE_FILL
		offset_left=-500
	# Reset both right and bottom edges after the child minimum size changes.
	offset_right=-26
	offset_bottom=555

func select_model_view(id:String)->void:
	if reference_mode or source_mode or id not in view_buttons:return
	for key in view_buttons:view_buttons[key].set_pressed_no_signal(key==id)
	if model.view_id==id:return
	model.set_view(id)
	if year<FIRST:return
	update_model_caption()
	if visible:
		viewport.render_target_update_mode=SubViewport.UPDATE_ONCE
		render_count+=1

func update_model_caption()->void:
	limitations.text=MODEL_NOTICE
	date_label.text="Modeljaar %d"%int(year)
	if year<1381:
		stage_label.text="Middeleeuwse nederzetting"
		caption.text="Boerderijen lagen langs de noordflank van de bult (hier voorbeelden). De Oude Straat volgt een deel van die route. De kerkplek is een voorstel."
	elif year<1450:
		stage_label.text="Huze tot Orck"
		caption.text="De Sterkte stond bij Wijk 6-6. Hoe die eruitzag, weten we niet. De stippellijn volgt een mogelijke route naar de kerk."
	elif year<1570:
		stage_label.text="Verbonden land"
		caption.text="De Sterkte verdwijnt uit het model na het midden van de 15e eeuw. De oude kerk staat op het voorgestelde uiteinde van de route."
	elif year<1600:
		stage_label.text="Afgescheiden eilandje"
		caption.text="Rond de vloed van 1570 raakt de kerk afgescheiden. De ligging, vorm van het eilandje en duur van het kerkgebouw zijn onzeker."
	elif year<1663:
		stage_label.text="Afkalving en verplaatsing"
		caption.text="Rond 1600 staat een andere kerk op hoger land. Wanneer de oude kerk precies instortte, weten we niet."
	else:
		stage_label.text="Verdronken land"
		caption.text="Volgens de archeologienota is de oude kerkplek in 1663 verdwenen onder water. De getoonde ligging is een hypothese."

	if model.view_id=="cliff":
		stage_label.text="Westkust vanaf zee"
		if year<1559:
			caption.text="Bruin markeert het klif. De bult is steil in het westen en zuidwesten en loopt naar het noorden en oosten geleidelijk af."
		elif year<1570:
			caption.text="De golven slaan stukken van de kust weg. Kijk links van het klif hoe de strook land naar de oude kerk smaller wordt."
		elif year<1600:
			caption.text="Rond 1570 raakt het land met de oude kerk los van Urk. Hoe lang de kerk daarna nog op het eilandje stond, is onzeker."
		elif year<1649:
			caption.text="Rond 1600 staat een nieuwe kerk hoger op de bult. Links ervan zie je nog een stukje van het oude eilandje."
		elif year<1663:
			caption.text="Tussen 1649 en 1661 kwam de zee dichter bij de vuurbaak. Hoe snel de kust op andere plekken afbrokkelde, weten we niet."
		else:
			caption.text="De oude kerkplek is onder water verdwenen. De steile rand van de keileembult ligt in het model nu dichter bij de nieuwe kerk."

# Modern geography and historic reconstruction are deliberately distinct:
# the former has metric scale; the latter remains an unregistered example.
func set_reference_mode(enabled:bool)->void:
	if enabled and source_mode:set_source_mode(false)
	if enabled and reference_texture==null:
		reference_button.set_pressed_no_signal(false)
		return
	stop_play()
	reference_mode=enabled
	view_choices.visible=not enabled and not source_mode
	source_options.hide()
	phase_row.show()
	slider.show()
	reference_button.set_pressed_no_signal(enabled)
	reference_button.text="3D-model" if enabled else "Ligging"
	play_button.disabled=enabled
	slider.editable=not enabled
	for p in PHASES:phase_buttons[p].disabled=enabled
	if enabled:
		viewport.render_target_update_mode=SubViewport.UPDATE_DISABLED
		map.texture=reference_texture
		warning.text="Huidige ligging · kaart op schaal"
		limitations.text="Oude Straat: kaarttracé. Pijlen: twee mogelijke richtingen, geen gevonden kerkplek."
		date_label.text="Heden"
		stage_label.text="Vergelijk de richtingen"
		caption.text="De straat loopt naar het noordwesten. Post (2019) plaatst het eilandje juist ten zuidwesten van het huidige dorp. De Sterkte is bekend van onderzoek bij Wijk 6-6."
		source_note.text="© OpenStreetMap contributors (ODbL); BAG/TOP10NL (PDOK); A. Post (2019, 2020)."
	else:
		map.texture=viewport.get_texture()
		warning.text="3D-werkhypothese · niet op schaal"
		limitations.text=MODEL_NOTICE
		source_note.text=MODEL_SOURCES
		if year>=FIRST:update_model_caption()
		if visible:
			viewport.render_target_update_mode=SubViewport.UPDATE_ONCE
			render_count+=1

# Separate source view: never registered to or blended into the speculative
# 1350–1668 geometry. The label states the reconstruction date and source date.
func set_source_mode(enabled:bool)->void:
	if enabled and source_viewport==null:
		source_viewport=SubViewport.new()
		source_viewport.size=Vector2i(640,360)
		source_viewport.own_world_3d=true
		source_viewport.render_target_update_mode=SubViewport.UPDATE_DISABLED
		add_child(source_viewport)
		source_view=Source1652.new()
		source_viewport.add_child(source_view)
		source_view.configure()
	if enabled and not source_view.ready_ok:
		source_button.set_pressed_no_signal(false)
		return
	if enabled and reference_mode:set_reference_mode(false)
	stop_play()
	source_mode=enabled
	view_choices.visible=not enabled and not reference_mode
	source_button.set_pressed_no_signal(enabled)
	source_button.text="3D-model" if enabled else "1652"
	if enabled:
		viewport.render_target_update_mode=SubViewport.UPDATE_DISABLED
		source_viewport.render_target_update_mode=SubViewport.UPDATE_ONCE
		map.texture=source_viewport.get_texture()
		play_button.disabled=true
		slider.editable=false
		for p in PHASES:phase_buttons[p].disabled=true
		phase_row.hide()
		slider.hide()
		source_options.show()
		for value in source_option_buttons:
			source_option_buttons[value].disabled=value!="1652" and not source_view.comparison_ready
		select_source_variant("1652")
	else:
		if source_viewport!=null:source_viewport.render_target_update_mode=SubViewport.UPDATE_DISABLED
		set_reference_mode(false)

# 1652/1850/difference use the same actual 3D plane and fixed camera.
# The paired source image is north-up with identical map footprints.
func select_source_variant(value:String)->void:
	if not source_mode:return
	if value=="pair":
		if not source_view.comparison_ready:return
		map.texture=source_view.pair_texture
		source_viewport.render_target_update_mode=SubViewport.UPDATE_DISABLED
	else:
		if not source_view.set_variant(value):return
		map.texture=source_viewport.get_texture()
		source_viewport.render_target_update_mode=SubViewport.UPDATE_ONCE
	source_variant=value
	for item in source_option_buttons:source_option_buttons[item].set_pressed_no_signal(item==value)
	match value:
		"1652":
			warning.text="Bronkaart · landschap rond 1652"
			limitations.text="Op schaal in RD; vereenvoudigd. Geen hoogtegegevens of bewezen oude kerkplek."
			date_label.text="Rond 1652"
			stage_label.text="Koel (1668) als bron"
			caption.text="Het land van Urk is langgerekt. Groen: landbouwgrond. Oker: kwelders. Lichtblauwgroen: wadden. Blauw: water. De kaart toont geen exacte vloedgrens."
			source_note.text="RCE · Het Nederland van Blaeu (1652), gebaseerd op Koel 1668, Vos 2019 en Dou 1729."
		"1850":
			warning.text="Bronkaart · landschap rond 1850"
			limitations.text="Zelfde RD-uitsnede en kijkhoek. Bronraster 70 m; geen gemeten hoogte."
			date_label.text="Rond 1850"
			stage_label.text="RCE · Holoceen"
			caption.text="Groen: land (ijstijdlandschap in de bron). Blauw: water. De bron is grover dan de kaart rond 1652, dus kleine kustdetails ontbreken."
			source_note.text="RCE · Atlas van Nederland in het Holoceen (GIS 2021)."
		"pair":
			warning.text="1652 en 1850 · dezelfde schaal"
			limitations.text="Twee bronkaarten, geen exacte kustmetingen. Noord boven; geen hoogtes."
			date_label.text="Rond 1652 en 1850"
			stage_label.text="Naast elkaar"
			caption.text="De globale vorm is herkenbaar in beide kaarten. In 1652 loopt het land verder naar het zuidwesten. De kaarten verschillen ook in de weergave van binnenwater."
			source_note.text="RCE · Het Nederland van Blaeu en Atlas van Nederland in het Holoceen (GIS 2021)."
		"difference":
			warning.text="Verschillen tussen bronkaarten"
			limitations.text="Vakken van 100 m; gemengd is grijs. Verschil is geen bewezen erosie."
			date_label.text="1652 en 1850"
			stage_label.text="Grove vergelijking"
			caption.text="Groen: in beide vooral land/kwelder. Oker: vooral in 1652. Lichtblauw: vooral in 1850. Donkerblauw: in geen van beide vooral land."
			source_note.text="RCE · kaartklassen vergeleken; geen gemeten kustverplaatsing of datering."

func scrub(value:float)->void:
	if reference_mode or source_mode:return
	stop_play()
	date_requested.emit(value)

func stop_play()->void:
	playing=false
	requested_year=-1
	play_button.text="Afspelen"

func toggle_play()->void:
	if playing:
		stop_play()
		return
	if year<0 or reference_mode or source_mode:return
	var start:=float(FIRST) if year>=LAST else year
	play_clock=start
	requested_year=start
	playing=true
	play_button.text="Pauze"
	if year!=start:date_requested.emit(start)

func _on_visibility()->void:
	if not visible:
		stop_play()
		if enlarge_button.button_pressed:set_enlarged(false)
		if source_mode:set_source_mode(false)
		if reference_mode:set_reference_mode(false)
	elif source_mode and source_variant!="pair":source_viewport.render_target_update_mode=SubViewport.UPDATE_ONCE
	elif not reference_mode and not source_mode:viewport.render_target_update_mode=SubViewport.UPDATE_ONCE

func _process(delta:float)->void:
	if not playing or not visible:return
	play_clock=minf(float(LAST),play_clock+delta*(15.0 if play_clock<1559 else 6.0))
	var next:=roundf(play_clock)
	if next!=requested_year:
		requested_year=next
		date_requested.emit(next)
	if play_clock>=LAST:stop_play()
