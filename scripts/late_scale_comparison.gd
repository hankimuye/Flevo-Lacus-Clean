extends "res://scripts/late_camera_continuity.gd"
## POC-03X: fixed viewing distance for the late atlas, not equal data resolution.
enum ViewMode { AUTO, FIXED_OVERVIEW, FIXED_DETAIL }
var view_mode:=ViewMode.AUTO
var comparison_scale_ready:=false
var authored_view_radius:=0.0
var scale_row:HBoxContainer
var scale_option:OptionButton

func _ready()->void:
	super._ready()
	if not continuity_ready:return
	scale_row=HBoxContainer.new()
	scale_row.name="LateViewingDistance"
	scale_row.size_flags_horizontal=Control.SIZE_SHRINK_BEGIN
	var label:=Label.new()
	label.text="Kijkafstand:"
	label.add_theme_font_size_override("font_size",14)
	scale_row.add_child(label)
	scale_option=OptionButton.new()
	scale_option.name="ViewingDistanceMode"
	scale_option.add_theme_font_size_override("font_size",14)
	scale_option.add_item("Automatisch",ViewMode.AUTO)
	scale_option.add_item("Vast overzicht (5 km)",ViewMode.FIXED_OVERVIEW)
	scale_option.add_item("Vast detail (1,8 km)",ViewMode.FIXED_DETAIL)
	scale_option.select(ViewMode.AUTO)
	scale_option.tooltip_text="Vergelijk 1850–2027 bij dezelfde camera-instelling. Bronprecisie, hoogte en perspectief kunnen verschillen."
	scale_option.item_selected.connect(_on_view_mode_selected)
	scale_row.add_child(scale_option)
	interface.notice.get_parent().add_child(scale_row)
	comparison_scale_ready=true
	_show_selected_date()

func _fixed_radius(authored_radius:float)->float:
	if view_mode==ViewMode.FIXED_OVERVIEW:return OVERVIEW_RADIUS
	if view_mode==ViewMode.FIXED_DETAIL:return DETAIL_RADIUS
	return authored_radius

func _view_radius_for_date(authored_radius:float)->float:
	# Capture the source's authored camera setting BEFORE comparison policy.
	authored_view_radius=authored_radius
	if not comparison_scale_ready or not _in_late_context(selected_date):
		return authored_radius
	return _fixed_radius(authored_radius)

func _on_view_mode_selected(index:int)->void:
	# Godot supplies an item index, not an arbitrary radius.
	if not comparison_scale_ready or not _in_late_context(selected_date):
		if is_instance_valid(scale_option):scale_option.select(view_mode)
		return
	if index<ViewMode.AUTO or index>ViewMode.FIXED_DETAIL:
		scale_option.select(view_mode)
		return
	if index==view_mode:return
	view_mode=index
	scale_option.select(view_mode)
	dragging=false
	# A dropdown change never calls apply_date or changes the visible source.
	# Reuse the checked camera animation from the ACTUAL current view.
	var r:float=orbit_camera.coverage_radius
	var f:float=orbit_camera.focus_height
	_retarget_view(r,_fixed_radius(authored_view_radius),f,true)
	_show_selected_date()

func _show_selected_date()->void:
	super._show_selected_date()
	if not comparison_scale_ready:return
	scale_row.visible=_in_late_context(selected_date)
	if scale_row.visible and view_mode!=ViewMode.AUTO:
		interface.notice.text+="\nGelijke kijkafstand; bronprecisie en reliëf verschillen."
	_update_view_feedback()

func _update_view_feedback()->void:
	super._update_view_feedback()
	if comparison_scale_ready and _in_late_context(selected_date) and view_mode!=ViewMode.AUTO and not zoom_active:
		interface.feedback.text="Vaste kijkafstand · sleep om te draaien"
