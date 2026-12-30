extends "res://scripts/espelo_learning_timeline.gd"
## POC-03W: visual camera movement only; each selected source is still discrete.
## Urk's target on the newly selected source is fixed from the first frame.
const LATE_START:=1850.0
const OVERVIEW_RADIUS:=5000.0
const DETAIL_RADIUS:=1800.0
const FULL_ZOOM_SECONDS:=0.75
const MIN_ZOOM_SECONDS:=0.15
var continuity_ready:=false
var interactive_dispatch:=false
var zoom_active:=false
var zoom_from:=0.0
var zoom_to:=0.0
var zoom_focus:=0.0
var zoom_elapsed:=0.0
var zoom_duration:=0.0
var zoom_generation:=0

func _ready()->void:
	super._ready()
	if not espelo_ready:return
	continuity_ready=true
	_show_selected_date()

func _in_late_context(date:float)->bool:
	return date>=LATE_START and date<=MODERN_DATE

func _safe_radius(value:float)->bool:
	return is_finite(value) and value>=DETAIL_RADIUS-0.001 and value<=OVERVIEW_RADIUS+0.001

func apply_date(date:float)->void:
	var old_date:=selected_date
	var from_radius:float=orbit_camera.coverage_radius if is_instance_valid(orbit_camera) else 0.0
	var animate:=continuity_ready and interactive_dispatch and _in_late_context(old_date)
	# A new selection cancels a previous motion. Read its ACTUAL current radius
	# above, not the previous target, so reversal during scrubbing has no snap.
	zoom_active=false
	super.apply_date(date)
	if not continuity_ready:return
	var target_radius:float=_view_radius_for_date(orbit_camera.coverage_radius)
	var target_y:float=orbit_camera.focus_height
	_retarget_view(from_radius,target_radius,target_y,animate and _in_late_context(selected_date))

# The inherited authored radius is unchanged by default. A later view-only
# comparison scene can override this selection without editing data or camera.
func _view_radius_for_date(authored_radius:float)->float:
	return authored_radius

func _retarget_view(from_radius:float,target_radius:float,target_y:float,animate:bool)->void:
	zoom_active=false
	zoom_generation+=1
	if animate and _safe_radius(from_radius) and _safe_radius(target_radius) and not is_equal_approx(from_radius,target_radius):
		zoom_from=from_radius
		zoom_to=target_radius
		zoom_focus=target_y
		zoom_elapsed=0.0
		zoom_duration=clampf(FULL_ZOOM_SECONDS*absf(log(zoom_to/zoom_from))/log(OVERVIEW_RADIUS/DETAIL_RADIUS),MIN_ZOOM_SECONDS,FULL_ZOOM_SECONDS)
		zoom_active=true
		# Geometry, date and target focus already belong to the new source.
		# Only eye distance varies; no artificial vertical datum interpolation.
		orbit_camera.set_view(zoom_from,zoom_focus)
	elif orbit_camera.coverage_radius!=target_radius or orbit_camera.focus_height!=target_y:
		# Snap to the requested exact endpoint when no presentation motion is needed.
		orbit_camera.set_view(target_radius,target_y)
	_update_view_feedback()

func _process(delta:float)->void:
	var generation:=zoom_generation
	interactive_dispatch=has_pending and ready_ok
	super._process(delta)
	interactive_dispatch=false
	# On a newly retargeted frame, retain the starting pose exactly.
	if zoom_active and generation==zoom_generation:
		_advance_zoom(delta)

func _advance_zoom(delta:float)->void:
	zoom_elapsed=minf(zoom_duration,zoom_elapsed+maxf(delta,0.0))
	var u:=clampf(zoom_elapsed/zoom_duration,0.0,1.0)
	if u>=1.0:
		orbit_camera.set_view(zoom_to,zoom_focus)
		zoom_active=false
		_update_view_feedback()
		return
	var eased:=u*u*(3.0-2.0*u)
	# Smoothstep in log radius gives even apparent scaling around the fixed centre.
	var r:=exp(lerpf(log(zoom_from),log(zoom_to),eased))
	orbit_camera.set_view(r,zoom_focus)

func _show_selected_date()->void:
	super._show_selected_date()
	if not continuity_ready:return
	if corrected_active or modern_active:
		interface.notice.text+="\nBronwissel: andere resolutie en reliëf; geen berekende tussenkaart."
	_update_view_feedback()

func _update_view_feedback()->void:
	if not continuity_ready or not _in_late_context(selected_date):return
	interface.feedback.text="Camera zoomt · jaartal staat vast" if zoom_active else "Sleep om te draaien"
