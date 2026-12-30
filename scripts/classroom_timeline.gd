extends "res://scripts/full_regional_timeline.gd"
## POC-04E: classroom navigation without replacing the timeline or sources.
const SourceCredits=preload("res://scripts/source_credits.gd")
const MedievalDetail=preload("res://scripts/medieval_urk_inset.gd")
const EasternRegion=preload("res://scripts/eastern_region_panel.gd")
var east_panel
var east_button:=Button.new()
var east_backdrop:=ColorRect.new()
const Archipelago=preload("res://scripts/medieval_archipelago.gd")
const ViewerCamera=preload("res://scripts/viewer_orbit_camera.gd")
const CHAPTERS=[
	["Begin · 200.000 v.Chr.",0.0],
	["Saalien · landijs",2.0],
	["Eemien · tussenijstijd",4.0],
	["Weichselien · landijs",9.0],
	["9.000 v.Chr. · na de ijstijd",12.0],
	["250 v.Chr. · rond Flevo",18.0],
	["100 n.Chr. · Romeinse tijd",19.0],
	["1100 · middeleeuws Urk",22.0],
	["1570 · Espelo en de oude kerk",-1.0],
	["1850 · de Zuiderzee",25.0],
	["1932 · Afsluitdijk",29.0],
	["1942 · Noordoostpolder",33.0],
	["1975 · Houtribdijk",41.0],
	["ca. 2000 · Urk in detail",43.0],
	["2027 · recente gegevens",44.0],
	["Detail · 1385 · Sterkte",-2.0]
]
var chapter_choice:OptionButton
var help_button:Button
var help_dialog:AcceptDialog
var source_credits_button:Button
var source_credits_dialog:AcceptDialog
var source_credits_text:RichTextLabel
var classroom_ready:=false
var archipelago:Node3D
var archipelago_toggle:Button
var archipelago_source_mode:=false
var camera_angle_choice:OptionButton
var fit_depression:=-1.0
var zoom_out_button:Button
var zoom_reset_button:Button
var zoom_in_button:Button
const CAMERA_ANGLES:=[40.0,55.0,80.0]

func _ready()->void:
	super._ready()
	if not regional_ready:return
	var header:VBoxContainer=interface.notice.get_parent()
	var row:=HBoxContainer.new()
	row.name="ClassroomNavigation"
	row.size_flags_horizontal=Control.SIZE_SHRINK_BEGIN
	chapter_choice=OptionButton.new()
	chapter_choice.name="ChapterChoice"
	chapter_choice.fit_to_longest_item=false
	chapter_choice.custom_minimum_size.x=260
	chapter_choice.add_theme_font_size_override("font_size",14)
	chapter_choice.add_item("Ga naar periode…")
	for chapter in CHAPTERS:chapter_choice.add_item(chapter[0])
	chapter_choice.set_item_disabled(0,true)
	chapter_choice.select(0)
	chapter_choice.tooltip_text="Spring naar een belangrijk moment of een bronkaart."
	chapter_choice.item_selected.connect(_choose_chapter)
	row.add_child(chapter_choice)
	help_button=Button.new()
	help_button.text="Kaart lezen"
	help_button.add_theme_font_size_override("font_size",14)
	help_button.tooltip_text="Uitleg over tijdlijn, kaart en bronnen."
	help_button.pressed.connect(_open_classroom_help)
	row.add_child(help_button)
	header.add_child(row)
	header.move_child(row,1)
	help_dialog=AcceptDialog.new()
	help_dialog.title="Zo lees je Flevo Lacus"
	help_dialog.exclusive=true
	help_dialog.transient=true
	help_dialog.get_ok_button().text="Sluiten"
	var help:=RichTextLabel.new()
	help.fit_content=false
	help.scroll_active=true
	help.custom_minimum_size=Vector2(510,310)
	help.add_theme_font_size_override("normal_font_size",16)
	help.text="Verken de geschiedenis rond Urk.\n\n1. Sleep de tijdlijn onderaan of kies een periode. De tijdstappen zijn niet allemaal even groot.\n\n2. Sleep op het landschap: horizontaal om te draaien, verticaal om te kantelen. Kies bij Kijkhoek een vaste stand of herstel Standaard. Zoom met het muiswiel of de knoppen − en + (maximaal 2×). Klik op de zoomfactor voor 1×. Dit is alleen vergroting: de bron wordt niet nauwkeuriger en bij inzoomen valt een deel van de kaart buiten beeld. Het gele punt blijft de huidige geografische plek van Urk aangeven, ook voordat er een dorp was.\n\n3. Lees het kaartbijschrift: een bronkaart is een reconstructie uit onderzoek. De computer berekent de tussenbeelden. Soms blijft de kaart staan en beweegt alleen de camera.\n\n4. Open ‘Bronnen en uitleg’ voor de beperkingen en herkomst. Met ‘Bronvermelding’ vind je alle gebruikte bronnen en licenties. Oude Straat en Espelo hebben een 3D-detail: archeologische aanknopingspunten, maar de voorgestelde kerkplek, kust en bouwvormen zijn niet gemeten. Met Groot vergroot je het detail. Kies Klif voor het uitzicht vanaf zee of Boven om de kust en de Oude Straat te volgen. Kies Ligging om de huidige straat en twee mogelijke richtingen te vergelijken. In de middeleeuwen zie je een bewoond veenlandschap. Kies Bronkaart om het oorspronkelijke kaartmodel te vergelijken. Met Regio 3D zie je ook Schokland, Kuinre en Fenehuysen. Je kunt dichterbij kijken met Schokland of Kuinre. De hoofdtijdlijn blijft werken.\n\n5. Met Home en End ga je naar het begin en einde als de tijdlijn de toetsenbordfocus heeft."
	help_dialog.add_child(help)
	help_dialog.get_label().hide()
	interface.root.add_child(help_dialog)
	help_dialog.confirmed.connect(func():help_button.grab_focus())
	help_dialog.canceled.connect(func():help_button.grab_focus())
	_setup_source_credits()
	_setup_camera_angles()
	_setup_medieval_detail()
	_setup_viewer_zoom()
	_setup_archipelago(row)
	_setup_east()
	classroom_ready=true
	_show_selected_date()
	_sync_viewer_zoom()
	_update_view_feedback()

## POC-04M: one compact control inside the existing timeline header, no new panel.
func _setup_camera_angles()->void:
	# Swap only the classroom camera after all inherited source validation.
	# Retain the original camera script and its pinned source receipts.
	var original:Camera3D=orbit_camera
	var camera=ViewerCamera.new()
	camera.azimuth=original.get("azimuth")
	camera.coverage_radius=original.get("coverage_radius")
	camera.focus_height=original.get("focus_height")
	original.name="OldOrbitCamera"
	orbit_camera=camera
	camera.name="OrbitCamera"
	add_child(camera)
	original.free()
	var controls:=HBoxContainer.new()
	controls.name="CameraAngleControls"
	var label:=Label.new()
	label.text="Kijkhoek:"
	label.add_theme_font_size_override("font_size",14)
	controls.add_child(label)
	camera_angle_choice=OptionButton.new()
	camera_angle_choice.name="CameraAngleChoice"
	camera_angle_choice.add_theme_font_size_override("font_size",14)
	camera_angle_choice.fit_to_longest_item=false
	camera_angle_choice.custom_minimum_size.x=182
	camera_angle_choice.add_item("Laag (40°)")
	camera_angle_choice.add_item("Standaard (55°)")
	camera_angle_choice.add_item("Bijna boven (80°)")
	camera_angle_choice.add_item("Vrij")
	camera_angle_choice.set_item_disabled(3,true)
	camera_angle_choice.select(1)
	camera_angle_choice.tooltip_text="Kantel de camera; jaartal en Urk blijven vast. Standaard herstelt de oorspronkelijke kijkhoek."
	camera_angle_choice.item_selected.connect(_select_camera_angle)
	controls.add_child(camera_angle_choice)
	var row:HBoxContainer=interface.feedback.get_parent()
	row.add_child(controls)
	row.move_child(controls,interface.feedback.get_index())

## POC-04N: compact, keyboard-focusable zoom controls next to Kijkhoek.
func _setup_viewer_zoom()->void:
	var controls:=HBoxContainer.new()
	controls.name="ViewerZoomControls"
	controls.add_theme_constant_override("separation",2)
	zoom_out_button=Button.new()
	zoom_out_button.name="ZoomOut"
	zoom_out_button.text="−"
	zoom_out_button.tooltip_text="Uitzoomen naar het oorspronkelijke overzicht (1×)."
	zoom_out_button.pressed.connect(func():_change_viewer_zoom(-1))
	zoom_reset_button=Button.new()
	zoom_reset_button.name="ZoomReset"
	zoom_reset_button.custom_minimum_size.x=52
	zoom_reset_button.tooltip_text="Herstel 1×. Vergroting verandert de bronprecisie niet."
	zoom_reset_button.pressed.connect(func():_set_viewer_zoom(0))
	zoom_in_button=Button.new()
	zoom_in_button.name="ZoomIn"
	zoom_in_button.text="+"
	zoom_in_button.tooltip_text="Inzoomen (maximaal 2×). De bron wordt niet nauwkeuriger."
	zoom_in_button.pressed.connect(func():_change_viewer_zoom(1))
	for button in [zoom_out_button,zoom_reset_button,zoom_in_button]:
		button.add_theme_font_size_override("font_size",14)
		button.custom_minimum_size.x=maxf(button.custom_minimum_size.x,27.0)
		controls.add_child(button)
	var row:HBoxContainer=interface.feedback.get_parent()
	row.add_child(controls)
	row.move_child(controls,interface.feedback.get_index())
	for panel in [comparison,holocene_comparison,espelo_inset]:
		panel.visibility_changed.connect(_sync_viewer_zoom)

func _zoom_blocked()->bool:
	return comparison.visible or holocene_comparison.visible or espelo_inset.visible or (east_panel!=null and east_panel.visible)

func _sync_viewer_zoom()->void:
	if not classroom_ready:return
	var level:int=orbit_camera.zoom_step
	var factor:float=orbit_camera.zoom_factor()
	zoom_reset_button.text=("%.2f"%factor).trim_suffix("0").trim_suffix("0").trim_suffix(".").replace(".",",")+"×"
	var blocked:=_zoom_blocked()
	zoom_out_button.disabled=blocked or level==0
	zoom_in_button.disabled=blocked or level==orbit_camera.MAX_ZOOM_STEP
	zoom_reset_button.disabled=blocked or level==0

func _change_viewer_zoom(delta:int)->void:
	if classroom_ready:_set_viewer_zoom(orbit_camera.zoom_step+delta)

func _set_viewer_zoom(step:int)->void:
	if not classroom_ready or _zoom_blocked():return
	var old_step:int=orbit_camera.zoom_step
	orbit_camera.set_zoom_step(step)
	if old_step==orbit_camera.zoom_step:return
	dragging=false
	# The cached radius is the unzoomed authored overview. Update the regional
	# outside-source notice for the new actual view without selecting a date.
	if regional_active:
		_apply_regional_camera()
		_show_selected_date()
	else:
		_update_view_feedback()
	_sync_viewer_zoom()

func _select_camera_angle(index:int)->void:
	if not classroom_ready or index<0 or index>=CAMERA_ANGLES.size():return
	dragging=false
	orbit_camera.set_depression(CAMERA_ANGLES[index])
	if regional_active:
		_apply_regional_camera()
	_sync_camera_angle()
	_update_view_feedback()

func _sync_camera_angle()->void:
	if not is_instance_valid(camera_angle_choice):return
	var angle:float=orbit_camera.depression
	for i in range(CAMERA_ANGLES.size()):
		if is_equal_approx(angle,CAMERA_ANGLES[i]):
			camera_angle_choice.select(i)
			return
	camera_angle_choice.set_item_text(3,"Vrij (%d°)"%roundi(angle))
	camera_angle_choice.select(3)

func _wheel_over_controls(pos:Vector2)->bool:
	# Godot can propagate a wheel event through ordinary buttons. Do not
	# interpret a wheel over a notice, dropdown, legend or timeline as map zoom.
	for panel in [interface.notice.get_parent(),learner_panel,legend,interface.slider.get_parent().get_parent()]:
		if panel.is_visible_in_tree() and panel.get_global_rect().has_point(pos):return true
	return false

func _unhandled_input(event:InputEvent)->void:
	if east_panel!=null and east_panel.visible:
		if event is InputEventKey and event.pressed and event.keycode==KEY_ESCAPE:
			east_panel.close_panel()
			east_button.grab_focus()
			get_viewport().set_input_as_handled()
			return
		if event is InputEventMouse:return
	# Unhandled only: wheel events over GUI controls belong to those controls.
	if classroom_ready and event is InputEventMouseButton and event.pressed and event.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
		if not _zoom_blocked() and not _wheel_over_controls(event.position):
			_change_viewer_zoom(1 if event.button_index==MOUSE_BUTTON_WHEEL_UP else -1)
		get_viewport().set_input_as_handled()
		return
	var before:float=orbit_camera.depression if classroom_ready else 55.0
	# Apply vertical orbit before inherited horizontal dispatch so a diagonal
	# gesture refits the regional camera at most once. Never turn the learner
	# comparison panels or an open Espelo illustration into an orbit gesture.
	if classroom_ready and dragging and event is InputEventMouseMotion and (event.button_mask & MOUSE_BUTTON_MASK_LEFT)!=0 and not comparison.visible and not holocene_comparison.visible and not espelo_inset.visible:
		orbit_camera.tilt_pixels(event.relative.y)
	super._unhandled_input(event)
	if classroom_ready and before!=orbit_camera.depression:
		if regional_active and absf(fit_depression-orbit_camera.depression)>.0001:
			_apply_regional_camera()
			_update_view_feedback()
		_sync_camera_angle()

## Invalidate the inherited region fit when the vertical viewing angle changes.
## Preserve the original data-bound base controller and its source hashes.
func _fit_regional_radius()->void:
	var pitch:float=orbit_camera.depression if classroom_ready else 55.0
	if absf(fit_depression-pitch)>.0001:
		fitted_radius=-1.0
		fit_depression=pitch
	# Never let magnification inflate the regional fit radius and accidentally
	# cancel the user zoom. _apply_regional_camera sets the final actual pose.
	if classroom_ready:orbit_camera.fitting_overview=true
	super._fit_regional_radius()
	if classroom_ready:orbit_camera.fitting_overview=false

func _update_view_feedback()->void:
	super._update_view_feedback()
	if east_panel!=null and east_panel.visible:
		interface.feedback.text="Regio 3D"
		interface.feedback.tooltip_text="Gebruik Schuin of Boven in het regiovenster."
		return
	if classroom_ready:
		# The existing fit/transition messages still describe timeline camera
		# motion; the separate zoom factor describes manual magnification.
		interface.feedback.text=interface.feedback.text.replace("Sleep om te draaien","Sleep: draai/kantel").replace("sleep om te draaien","draai/kantel")
		if interface.feedback.text in ["Sleep: draai/kantel","Vergroot · zelfde bron"]:
			interface.feedback.text="Vergroot · zelfde bron" if orbit_camera.zoom_step>0 else "Sleep: draai/kantel"
		if orbit_camera.zoom_step>0:
			interface.feedback.text=interface.feedback.text.replace("Vaste kijkafstand","Vaste basisafstand")
			interface.feedback.tooltip_text="Ingezoomd: een deel van de kaart valt buiten beeld. De bron wordt niet nauwkeuriger."
		else:
			interface.feedback.tooltip_text="Sleep op het landschap om te draaien of te kantelen. Zoom met het muiswiel."

## Keep both source controls on the same row, inside the existing notice panel.
func _setup_source_credits()->void:
	var stack:VBoxContainer=learner_detail_button.get_parent()
	var buttons:=HBoxContainer.new()
	buttons.name="SourceActions"
	stack.add_child(buttons)
	learner_detail_button.reparent(buttons,false)
	source_credits_button=Button.new()
	source_credits_button.name="SourceCredits"
	source_credits_button.text="Bronvermelding"
	source_credits_button.tooltip_text="Alle gebruikte bronnen, bewerkingen en licenties."
	source_credits_button.add_theme_font_size_override("font_size",14)
	source_credits_button.pressed.connect(_open_source_credits)
	buttons.add_child(source_credits_button)
	source_credits_dialog=AcceptDialog.new()
	source_credits_dialog.name="SourceCreditsDialog"
	source_credits_dialog.title="Bronvermelding · Flevo Lacus"
	source_credits_dialog.exclusive=true
	source_credits_dialog.transient=true
	source_credits_dialog.get_ok_button().text="Sluiten"
	source_credits_text=RichTextLabel.new()
	source_credits_text.name="SourceCreditsText"
	source_credits_text.bbcode_enabled=true
	source_credits_text.fit_content=false
	source_credits_text.scroll_active=true
	source_credits_text.selection_enabled=true
	source_credits_text.custom_minimum_size=Vector2(550,340)
	source_credits_text.add_theme_font_size_override("normal_font_size",15)
	source_credits_text.text=SourceCredits.CREDIT_TEXT
	source_credits_text.meta_clicked.connect(_open_credit_link)
	source_credits_dialog.add_child(source_credits_text)
	source_credits_dialog.get_label().hide()
	interface.root.add_child(source_credits_dialog)
	source_credits_dialog.confirmed.connect(_restore_source_credits_focus)
	source_credits_dialog.canceled.connect(_restore_source_credits_focus)

func _open_source_credits()->void:
	dragging=false
	source_credits_dialog.popup_centered(Vector2i(640,480))
	source_credits_text.scroll_to_line(0)
	source_credits_dialog.get_ok_button().grab_focus()

func _restore_source_credits_focus()->void:
	source_credits_button.grab_focus()

func _open_credit_link(meta:Variant)->void:
	var target:=str(meta)
	if SourceCredits.is_credit_link(target):
		OS.shell_open(target)

## POC-04O: keep the pinned main geography and original F6 illustration.
## The classroom detail now has a relative 3D street/settlement hypothesis.
func _setup_medieval_detail()->void:
	var old:PanelContainer=espelo_inset
	var detail:=MedievalDetail.new()
	detail.name="MedievalUrkDetail"
	espelo_inset=detail
	interface.root.add_child(detail)
	detail.configure()
	detail.date_requested.connect(_request_espelo_date)
	detail.dismissed.connect(_close_espelo)
	old.free()

func _in_espelo_range(value:float)->bool:
	return value>=MedievalDetail.FIRST and value<=MedievalDetail.LAST if classroom_ready else super._in_espelo_range(value)

func _request_espelo_date(value:float)->void:
	if not classroom_ready:
		super._request_espelo_date(value)
		return
	if not espelo_inset.visible or not is_finite(value):return
	dragging=false
	pending_episode=-1.0
	pending_date=clampf(roundf(value),MedievalDetail.FIRST,MedievalDetail.LAST)
	has_pending=true

func _show_selected_date()->void:
	super._show_selected_date()
	if not classroom_ready:return
	if not regional_active and _in_espelo_range(selected_date):
		espelo_button.show()
		interface.notice.text=interface.notice.text.replace("Espelo: het eilandje is op deze hoofdkaart niet afzonderlijk zichtbaar.","Oude Straat en Espelo: bekijk het 3D-detail (werkhypothese).")
	_update_espelo_button()
	_update_archipelago()
	_sync_east()

func _update_espelo_button()->void:
	if not classroom_ready:
		super._update_espelo_button()
		return
	if espelo_inset.visible:espelo_button.text="Sluit het 3D-detail"
	elif _in_espelo_range(selected_date):espelo_button.text="Bekijk Oude Straat en Espelo · 3D"
	else:espelo_button.text="Ga naar 1570 · Espelo (3D-detail)"

func _choose_chapter(index:int)->void:
	if not classroom_ready or index<1 or index>CHAPTERS.size():return
	chapter_choice.select(0)
	dragging=false
	has_pending=false
	pending_episode=-1.0
	pending_full_position=-1.0
	if comparison.visible:comparison.close_comparison()
	if holocene_comparison.visible:holocene_comparison.close_comparison()
	if espelo_inset.visible:_close_espelo(false)
	if east_panel.visible:east_panel.close_panel()
	var p:float=CHAPTERS[index-1][1]
	if p<0.0:
		apply_date(1385 if p==-2.0 else 1570)
		_toggle_espelo()
		return
	_request_slider(p)
	interface.slider.grab_focus()

func _open_classroom_help()->void:
	dragging=false
	help_dialog.popup_centered(Vector2i(560,390))
	help_dialog.get_ok_button().grab_focus()

## POC-04F: at the tall desktop aspect the percentage-only safe frame
## can touch the source panel. Keep a small fixed gutter beside classroom UI.
## The underlying map, origin, projection and date logic are unchanged.
func _regional_safe_frame()->Rect2:
	var safe:=super._regional_safe_frame()
	if not is_instance_valid(learner_panel):return safe
	var left:=maxf(safe.position.x,learner_panel.get_global_rect().end.x+12.0)
	var viewport_width:=get_viewport().get_visible_rect().size.x
	# Regional legend uses its 268 px minimum panel width and 26 px edge margin.
	var right:=minf(safe.end.x,viewport_width-26.0-268.0-12.0)
	# At unsupported very narrow layouts do not move the camera centre.
	if right-left<80.0 or left>=viewport_width*0.5 or right<=viewport_width*0.5:return safe
	return Rect2(left,safe.position.y,right-left,safe.size.y)

## POC-04T: same time controller, separable source comparison and model terrain.
func _setup_archipelago(row:HBoxContainer)->void:
	archipelago=Archipelago.new()
	archipelago.name="MedievalArchipelago"
	add_child(archipelago)
	archipelago_toggle=Button.new()
	archipelago_toggle.text="Bronkaart"
	archipelago_toggle.tooltip_text="Vergelijk de oorspronkelijke kaart met het middeleeuwse scenario."
	archipelago_toggle.toggle_mode=true
	archipelago_toggle.add_theme_font_size_override("font_size",14)
	row.add_child(archipelago_toggle)
	archipelago_toggle.hide()
	if not archipelago.configure():
		push_error("POC-04T scenario could not be loaded")
		archipelago.free()
		archipelago=null
		return
	archipelago_toggle.toggled.connect(func(value:bool):
		archipelago_source_mode=value
		_show_selected_date())
	legend.profiles["archipelago"]={"title":"Middeleeuws landschap","entries":[{"label":"Veen / laagland","rgb":[113,149,97]},{"label":"Keileem (globaal)","rgb":[76,116,81]},{"label":"Oever / ondiepte","rgb":[185,175,125]},{"label":"Water","rgb":[71,126,153]}],"note":"Werkhypothese; huizen zijn symbolen. Hoogte overdreven."}

func _update_archipelago()->void:
	if not is_instance_valid(archipelago):return
	var eligible:=not regional_active and selected_date>=800.0 and selected_date<1500.0
	archipelago_toggle.visible=eligible
	archipelago.visible=eligible and not archipelago_source_mode
	if not eligible:
		# Approach the larger medieval view from the same centre.
		if not regional_active and selected_date>=650.0 and selected_date<800.0:
			orbit_camera.set_view(lerpf(5000.0,13500.0,smoothstep(650.0,1000.0,selected_date)),0.0)
		return
	landscape.visible=archipelago_source_mode
	# Same centred camera for model and source; smooth ingress/egress at
	# the edges of the medieval period, no re-registration of geography.
	var weight:=smoothstep(650.0,1000.0,selected_date)*(1.0-smoothstep(1375.0,1500.0,selected_date))
	orbit_camera.set_view(lerpf(5000.0,13500.0,weight),0.0)
	if archipelago_source_mode:
		archipelago_toggle.text="Bronkaart ✓"
		learner_context.text="Oorspronkelijke atlasweergave; scenario verborgen."
		learner_context.show()
		return
	archipelago_toggle.text="Bronkaart"
	archipelago.select_year(selected_date)
	legend.select_profile("archipelago")
	learner_title.text="Urk en het verdwijnende veenland"
	learner_summary.text="Bekijk bewoonde eilanden en het krimpende veenland."
	learner_context.text="Werkhypothese · oevers, dorpen en reliëf bij benadering."
	learner_context.show()
	learner_details.text+="\n\nMiddeleeuws scenario (POC-04T): op basis van de bestaande RCE/Van Popta-kaarten krimpen veeneilanden afzonderlijk tussen 1100 en 1400. De gekozen snelheid en precieze momenten zijn voorbeelden, geen metingen. Naeghel: naam en ligging bij benadering, geen ingemeten rivierloop. De gebouwen zijn vergrote symbolen op plausibele eilanden, geen aangetoonde dorpsplaatsen. Keileemreliëf is schematisch en overdreven. Kies Bronkaart om de oorspronkelijke kaart met dezelfde kijkstand te zien. Onderzoek: Van Popta, Cohen, Vos en Spek (2020), Landscape History 41(2), 27–56. De lokale Oude Straat/Espelo-hypothese blijft afzonderlijk."

# POC-04V. The local atlas and the wide, separately framed region share
# the timeline. Opening this overlay never re-centres the user's own camera.
func _setup_east()->void:
	east_button.text="Regio 3D"
	east_button.add_theme_font_size_override("font_size",14)
	east_button.tooltip_text="Volg Urk, Schokland, Kuinre en Fenehuysen tussen 800 en 1500."
	east_button.hide()
	source_credits_button.get_parent().add_child(east_button)
	east_backdrop.color=Color("#10232d")
	east_backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	east_backdrop.offset_bottom=-146
	east_backdrop.hide()
	interface.root.add_child(east_backdrop)
	east_panel=EasternRegion.new()
	east_panel.name="EasternRegion"
	interface.root.add_child(east_panel)
	east_panel.configure()
	east_button.pressed.connect(_open_east)
	east_panel.date_requested.connect(_east_date)
	east_panel.dismissed.connect(func():east_button.grab_focus())
	east_panel.visibility_changed.connect(_east_controls)
	espelo_inset.visibility_changed.connect(_sync_east)

func _open_east()->void:
	if not east_button.visible or espelo_inset.visible:return
	dragging=false
	has_pending=false
	if not east_panel.open_at(selected_date):
		learner_context.text="De regiokaart kon niet worden geladen."
		learner_context.show()
		return
	east_panel.close_button.grab_focus()

func _east_date(value:float)->void:
	if not east_panel.visible or not is_finite(value):return
	has_pending=false
	pending_episode=-1.0
	pending_full_position=-1.0
	apply_date(clampf(roundf(value),800,1500))

func _east_controls()->void:
	if not classroom_ready:return
	east_backdrop.visible=east_panel.visible
	camera_angle_choice.disabled=east_panel.visible
	if east_panel.visible:
		var published:=selected_date in [800.0,900.0,1100.0,1400.0]
		interface.date_label.text=DutchDates.year_label(selected_date)+(" · regioreconstructie" if published else " · tussenbeeld")
	elif selected_date>=800 and selected_date<=1500:
		interface.date_label.text=DutchDates.selected_label(self)
	_sync_viewer_zoom()
	_update_view_feedback()

func _sync_east()->void:
	if not classroom_ready or east_panel==null:return
	var eligible:=not regional_active and selected_date>=800 and selected_date<=1500 and not espelo_inset.visible
	east_button.visible=eligible
	if not east_panel.visible:return
	if not eligible:
		east_panel.close_panel()
		return
	east_panel.show_year(selected_date)
	_east_controls()
