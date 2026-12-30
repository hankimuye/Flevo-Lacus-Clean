extends "res://scripts/dutch_timeline.gd"
## POC-04D: one slider and one camera. Earlier source controllers unchanged.
## Equal-date 2000 regional → detail segment is a camera-only presentation.
const RegionalSource=preload("res://scripts/regional_base_surface.gd")
const RegionalEngineering=preload("res://scripts/regional_engineering_surface.gd")
const REGION_START:=ICE_OFFSET+EARLY_OFFSET+EngineeringStages.SHORE_END # 25
const REGION_REFERENCE:=REGION_START+17.0 # 42
const DETAIL_STOP:=REGION_REFERENCE+1.0 # 43, same approximate source year
const MODERN_STOP:=DETAIL_STOP+1.0 # 44
const PRE_REGION_BACKGROUND:=Color("#aec7d2")
var regional_ready:=false
var regional_active:=false
var regional_group:Node3D
var regional_source
var regional_engineering
var regional_position:=REGION_START
var pending_full_position:=-1.0
var local_hold_position:=-1.0
var milestone_choice:OptionButton
var milestone_row:HBoxContainer
var frame_hull:=PackedVector3Array()
var fitted_radius:=0.0
var fit_size:=Vector2.ZERO
var fit_azimuth:=-1.0
var fit_ok:=false
var fit_rect:=Rect2()
var regional_outside_visible:=false

func _ready()->void:
	super._ready()
	if not dutch_ready:return
	regional_group=Node3D.new()
	regional_group.name="RegionalZuiderzee"
	add_child(regional_group)
	regional_group.hide()
	regional_source=RegionalSource.new()
	regional_source.name="RegionalReferences"
	regional_group.add_child(regional_source)
	if not regional_source.configure():
		_fail_regional("Regional reference fields could not be verified")
		return
	regional_engineering=RegionalEngineering.new()
	regional_engineering.name="RegionalEngineering"
	regional_group.add_child(regional_engineering)
	if not regional_engineering.configure(regional_source):
		_fail_regional("Regional engineering fields could not be verified")
		return
	if regional_engineering.manifest.stages.size()!=18:
		_fail_regional("Unexpected regional stage count")
		return
	var points:=PackedVector2Array()
	for p in regional_source.camera_points:points.append(Vector2(p.x,p.z))
	for p in Geometry2D.convex_hull(points):frame_hull.append(Vector3(p.x,0,p.y))
	_install_region_ui()
	regional_ready=true
	var labels:Array[String]=[DutchDates.year_label(float(Ice.YEARS[0]),true),TIME_HINT,DutchDates.year_label(MODERN_DATE)]
	interface.configure_timeline_range(MODERN_STOP,labels)
	get_viewport().size_changed.connect(_on_regional_resize)
	_show_selected_date()

func _fail_regional(message:String)->void:
	push_error(message)
	ready_ok=false
	get_tree().quit(1)

func _install_region_ui()->void:
	var entries:=[]
	for pair in [["Water",[71,126,153]],["Land",[113,149,97]],["Oever",[185,175,125]],["Onbekend",[155,155,148]],["Dijk (symbool)",[182,108,67]],["Buiten kaartbron",[38,56,69]]]:
		entries.append({"label":pair[0],"rgb":pair[1]})
	legend.profiles["regional_works"]={"title":"Zuiderzeewerken","entries":entries,"note":"Droogval schematisch; dijkbreedte is een kaartsymbool."}
	var ref_entries:Array=entries.duplicate(true)
	ref_entries.remove_at(4)
	legend.profiles["regional_reference"]={"title":"RCE-bronkaart","entries":ref_entries,"note":"Geen gemeten historische hoogte; onbekend blijft onbekend."}
	milestone_row=HBoxContainer.new()
	milestone_row.name="RegionalMilestones"
	milestone_row.size_flags_horizontal=Control.SIZE_SHRINK_BEGIN
	var l:=Label.new()
	l.text="Moment:"
	l.add_theme_font_size_override("font_size",14)
	milestone_row.add_child(l)
	milestone_choice=OptionButton.new()
	milestone_choice.add_theme_font_size_override("font_size",14)
	milestone_choice.fit_to_longest_item=false
	milestone_choice.custom_minimum_size.x=282
	milestone_choice.tooltip_text="Kies een bronkaart of gedocumenteerd moment. Tussen de momenten is de droogval schematisch."
	for i in range(regional_engineering.manifest.stages.size()):
		milestone_choice.add_item(str(regional_engineering.manifest.stages[i].label),i)
	milestone_choice.add_item("ca. 2000 · Urk in detail",18)
	milestone_choice.add_item("2027 · recente gegevens",19)
	milestone_choice.item_selected.connect(func(i:int):_request_slider(REGION_START+float(i)))
	milestone_row.add_child(milestone_choice)
	interface.notice.get_parent().add_child(milestone_row)
	milestone_row.hide()

func position_for_date(t:float)->float:
	if t>=MODERN_DATE:return MODERN_STOP
	if t>=CORRECTED_DATE:return lerpf(DETAIL_STOP,MODERN_STOP,clampf((t-CORRECTED_DATE)/(MODERN_DATE-CORRECTED_DATE),0,1))
	var stages:Array=regional_engineering.manifest.stages
	for i in range(stages.size()-1):
		var a:float=stages[i].t
		var b:float=stages[i+1].t
		if t<=b:
			return REGION_START+float(i)+clampf((t-a)/(b-a),0,1)
	return REGION_REFERENCE

func apply_date(date:float)->void:
	if not regional_ready:
		super.apply_date(date)
		return
	if not is_finite(date):return
	pending_full_position=-1.0
	if date>=1850.0:
		_select_full_position(position_for_date(date))
		return
	_leave_region()
	local_hold_position=-1.0
	super.apply_date(date)

func _request_slider(p:float)->void:
	if regional_ready and p>=REGION_START:
		pending_episode=-1.0
		pending_full_position=clampf(p,REGION_START,MODERN_STOP)
		has_pending=true
		return
	pending_full_position=-1.0
	super._request_slider(p)

func _keyboard_date(key:int,control:bool)->void:
	if not regional_ready:
		super._keyboard_date(key,control)
		return
	if key==KEY_HOME:
		_request_slider(0.0)
		return
	if key==KEY_END:
		_request_slider(MODERN_STOP)
		return
	var p:float=pending_full_position if pending_full_position>=0 else interface.slider.value
	if p>=REGION_START:
		var backward:=key in [KEY_LEFT,KEY_DOWN,KEY_PAGEDOWN]
		var next:=ceilf(p-0.000001)-1.0 if backward else floorf(p+0.000001)+1.0
		_request_slider(clampf(next,0.0,MODERN_STOP))
		return
	super._keyboard_date(key,control)

func _process(delta:float)->void:
	if regional_ready and has_pending and pending_full_position>=0.0:
		var p:=pending_full_position
		pending_full_position=-1.0
		has_pending=false
		# Camera follows the slider continuously; source events remain discrete.
		_select_full_position(p)
		return
	super._process(delta)

func _select_episode(p:float)->void:
	# The inherited relative episode calls its own ancestor apply_date(),
	# bypassing this controller's normal date routing.
	if regional_ready:
		_leave_region()
		local_hold_position=-1.0
	super._select_episode(p)

func _leave_region()->void:
	if not regional_ready:return
	regional_active=false
	regional_group.hide()
	environment.background_color=PRE_REGION_BACKGROUND

func _use_local_atlas(p:float)->bool:return p>=DETAIL_STOP

func _select_full_position(p:float)->void:
	p=clampf(p,REGION_START,MODERN_STOP)
	if _use_local_atlas(p):
		_leave_region()
		# There is no calculated 2000–2027 geographic interpolation.
		local_hold_position=p if p<MODERN_STOP else -1.0
		super.apply_date(MODERN_DATE if p>=MODERN_STOP else CORRECTED_DATE)
		return
	local_hold_position=-1.0
	# Close earlier comparison panels before their source becomes inactive.
	if comparison.visible:comparison.close_comparison()
	if holocene_comparison.visible:holocene_comparison.close_comparison()
	if espelo_inset.visible:_close_espelo(false)
	episode_active=false
	source_peek=false
	episode.hide()
	ice_age.hide()
	early.hide()
	landscape.hide()
	corrected_surface.hide()
	modern_surface.hide()
	corrected_active=false
	modern_active=false
	engineering.clear_stage()
	engineering.hide()
	drainage.set_active(false,1850)
	interface.modern_building_credit.hide()
	_set_relief_lighting(false)
	zoom_active=false
	regional_active=true
	regional_position=p
	regional_group.show()
	environment.background_color=Color(str(regional_source.manifest.palette.outside))
	if not regional_engineering.select_position(minf(p-REGION_START,17.0)):
		_fail_regional("Invalid integrated regional position")
		return
	selected_date=regional_engineering.current_t
	selected_stage_index=EngineeringStages.SHORE_END
	_apply_regional_camera()
	_show_selected_date()

func _regional_safe_frame()->Rect2:
	var dims:=get_viewport().get_visible_rect().size
	# Central reading area avoids the main timeline bar and leaves space
	# beside the source/legend panels at ordinary desktop aspect ratios.
	return Rect2(dims*Vector2(.31,.08),dims*Vector2(.45,.69))

func _fits_frame(radius:float)->bool:
	orbit_camera.set_view(radius,0.0)
	for p in frame_hull:
		if orbit_camera.is_position_behind(p) or not fit_rect.has_point(orbit_camera.unproject_position(p)):return false
	return true

func _fit_regional_radius()->void:
	var dims:=get_viewport().get_visible_rect().size
	var angle:float=orbit_camera.azimuth
	if dims==fit_size and absf(angle-fit_azimuth)<.0001 and fitted_radius>0:return
	fit_size=dims
	fit_azimuth=angle
	fit_rect=_regional_safe_frame()
	orbit_camera._update_projection()
	var lo:=OVERVIEW_RADIUS
	var hi:=600000.0
	fit_ok=_fits_frame(hi)
	if fit_ok:
		for i in range(19):
			var mid:=(lo+hi)*.5
			if _fits_frame(mid):hi=mid
			else:lo=mid
	fitted_radius=hi

func _ease_radius(a:float,b:float,u:float)->float:
	var v:=clampf(u,0,1)
	var smooth:=v*v*(3.0-2.0*v)
	return exp(lerpf(log(a),log(b),smooth))

func _apply_regional_camera()->void:
	if not regional_active:return
	_fit_regional_radius()
	var radius:=fitted_radius
	if regional_position<=REGION_START+1.0:
		radius=_ease_radius(OVERVIEW_RADIUS,fitted_radius,regional_position-REGION_START)
	elif regional_position>=REGION_REFERENCE:
		# Source date remains c.2000 throughout this dedicated camera segment.
		radius=_ease_radius(fitted_radius,_fixed_radius(CORRECTED_CAMERA_RADIUS),regional_position-REGION_REFERENCE)
	orbit_camera.set_view(radius,0)
	var width:=clampf(radius*.0025,60.0,600.0)
	if absf(width-regional_engineering.symbol_width)>5:regional_engineering.set_symbol_width(width)
	regional_outside_visible=false
	var dims:=get_viewport().get_visible_rect().size
	for point in [Vector2.ZERO,Vector2(dims.x,0),Vector2(0,dims.y),dims]:
		var o:Vector3=orbit_camera.project_ray_origin(point)
		var ray:Vector3=orbit_camera.project_ray_normal(point)
		if ray.y>=0.0:
			regional_outside_visible=true
		else:
			var hit:Vector3=o+ray*(-o.y/ray.y)
			if absf(hit.x)>80000.0 or absf(hit.z)>80000.0:regional_outside_visible=true

func _on_regional_resize()->void:
	if regional_active:
		_apply_regional_camera()
		_show_selected_date()

func _unhandled_input(event:InputEvent)->void:
	var old_angle:float=orbit_camera.azimuth if is_instance_valid(orbit_camera) else 0.0
	super._unhandled_input(event)
	if regional_active and old_angle!=orbit_camera.azimuth:
		_apply_regional_camera()
		_update_view_feedback()

func _on_view_mode_selected(index:int)->void:
	if regional_active:
		scale_option.select(view_mode)
		return
	super._on_view_mode_selected(index)

func _update_view_feedback()->void:
	if not regional_active:
		super._update_view_feedback()
		return
	if regional_position>REGION_START and regional_position<REGION_START+1.0:
		interface.feedback.text="Camera zoomt uit"
	elif regional_position>REGION_REFERENCE:
		interface.feedback.text="Camera nadert Urk · zelfde bron"
	else:
		interface.feedback.text="Sleep om te draaien"

func _show_selected_date()->void:
	if not regional_ready or not regional_active:
		super._show_selected_date()
		if regional_ready:
			if corrected_active or modern_active:
				var p:=MODERN_STOP if modern_active else (local_hold_position if local_hold_position>=DETAIL_STOP else DETAIL_STOP)
				interface.slider.set_value_no_signal(p)
				milestone_row.show()
				milestone_choice.select(19 if modern_active else 18)
				if corrected_active and p>DETAIL_STOP:
					interface.date_label.text="ca. 2000 · bronkaart blijft staan"
					learner_context.text="Geen berekende geografische tussenkaart naar 2027."
					learner_context.show()
					var hold_note:="Tussen 2000 en 2027 blijft deze bron staan; geen berekende tussenkaart."
					interface.notice.text+="\n"+hold_note
					var details_break:=learner_details.text.find("\n\n")
					if details_break>=0:learner_details.text="Bij: "+interface.date_label.text+learner_details.text.substr(details_break)
					learner_details.text+="\n\n"+hold_note
			else:
				milestone_row.hide()
		return
	# Never ask the old 14-stop controller to explain a regional engineering event.
	source_button.hide()
	compare_button.hide()
	holocene_button.hide()
	style_button.hide()
	scale_row.hide()
	espelo_button.visible=is_equal_approx(regional_position,REGION_START)
	_update_espelo_button()
	milestone_row.show()
	var stages:Array=regional_engineering.manifest.stages
	var rel:=minf(regional_position-REGION_START,17.0)
	var i:=mini(floori(rel+0.00000001),17)
	var st:Dictionary=stages[i]
	var between:=absf(rel-float(i))>0.00000001
	var approach:=regional_position>REGION_REFERENCE
	var label:String
	var info:String
	if approach:
		label="ca. 2000 · nadering Urk"
		info="De regionale RCE-bronkaart blijft staan; alleen de camera nadert Urk. Daarna volgt het lokale hoogtemodel."
	elif not between:
		label=str(st.label)
		info=str(st.info)
	elif i==0:
		label="1850–ca. 1929 · camera zoomt uit"
		info="De RCE-kaart van 1850 blijft staan; alleen de camera toont een groter gebied."
	elif i==16:
		label="1975–2000 · model blijft staan"
		info="Geen berekende tussenkaart; in 2000 volgt een onafhankelijke RCE-bronkaart."
	else:
		var year_a:=floori(float(st.t))
		var year_b:=floori(float(stages[i+1].t))
		label=("%d · schematische overgang"%year_a if year_a==year_b else "%d–%d · schematische overgang"%[year_a,year_b])
		info="Tussen "+str(st.label)+" en "+str(stages[i+1].label)+". Geen gemeten droogvallijn."
	interface.show_state(label,regional_position)
	milestone_choice.select(i)
	var reference:bool=regional_engineering.modern_reference
	legend.select_profile("regional_reference" if reference or i==0 else "regional_works")
	legend.show()
	learner_profile_id="regional_reference" if reference or i==0 else "regional_engineering"
	learner_title.text="Regionale bronkaart" if reference or i==0 else "Zuiderzeewerken · schematisch"
	learner_summary.text=info
	learner_context.text=("RCE 2000; geen lokaal hoogtemodel." if reference else "Basis: RCE 1850. Droogval is schematisch.")
	if regional_outside_visible:learner_context.text+="\nBuiten kaartbron: geen gegevens."
	learner_context.show()
	interface.notice.text=info+"\n"+learner_context.text+"\nDijkbreedte is een symbool; geen historische hoogte."
	learner_details.text="Bij: "+label+"\n\n"+interface.notice.text+"\n\nBron: RCE-reconstructies (70 m native bronraster), bestaande gegeneraliseerde dijk- en poldercontouren. Oude grond en onbekende broncellen blijven beschermd. Geen gemeten droogval, bathymetrie of zoutgehalte. Tijdstappen verschillen per periode."
	if st.has("evidence"):
		learner_details.text+="\n\nBronvermelding: "+str(st.evidence.source_ref)+"\n"+str(st.evidence.depiction)+" — "+str(st.evidence.confidence_or_limit)
	_update_view_feedback()
