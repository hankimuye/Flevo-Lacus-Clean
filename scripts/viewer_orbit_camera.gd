extends "res://scripts/camera_orbit.gd"
## POC-04N: bounded vertical orbit and inward-only viewer magnification.
const MIN_DEPRESSION := 40.0
const MAX_DEPRESSION := 80.0
const TILT_SENSITIVITY := 0.18
var depression := DEPRESSION
var tilt_enabled := true
const MAX_ZOOM_STEP := 4
const ZOOM_INCREMENT := 0.25
var zoom_step := 0
# Fit the authored regional overview without manual magnification. The
# caller reapplies the actual presentation pose after the fit search.
var fitting_overview := false

func zoom_factor()->float:
	return 1.0+zoom_step*ZOOM_INCREMENT

func set_zoom_step(step:int)->void:
	zoom_step=clampi(step,0,MAX_ZOOM_STEP)
	_update_transform()

func tilt_pixels(delta_y:float)->void:
	set_depression(depression-delta_y*TILT_SENSITIVITY)

func set_depression(degrees_down:float)->void:
	if not tilt_enabled or not is_finite(degrees_down):return
	depression=clampf(degrees_down,MIN_DEPRESSION,MAX_DEPRESSION)
	_update_transform()

func _update_projection()->void:
	super._update_projection()
	if depression!=DEPRESSION:_update_transform()

# Radial reach of the far frustum corners on the horizontal target plane
# per unit camera height. This is a framing bound, not historical accuracy.
func _plane_reach_per_height(angle:float)->float:
	var size:=get_viewport().get_visible_rect().size
	var aspect:=size.x/maxf(size.y,1.0)
	var v:=tan(deg_to_rad(fov*0.5))
	var u:=v*aspect
	var p:=deg_to_rad(angle)
	var denom:=sin(p)-v*cos(p)
	var radial:=v/(sin(p)*denom)
	var lateral:=u/denom
	return Vector2(radial,lateral).length()

func _update_transform()->void:
	if depression==DEPRESSION and (zoom_step==0 or fitting_overview):
		# Return to the exact authored default camera, including depth settings.
		super._update_transform()
		return
	var magnification:=1.0 if fitting_overview else zoom_factor()
	var baseline_h:=coverage_radius*HEIGHT_FACTOR/magnification
	# Keep the usual optical distance where safe. Dolly inward for low angles
	# if the far frustum corners would exceed the authored target-plane reach.
	var same_distance_h:=baseline_h*sin(deg_to_rad(depression))/sin(deg_to_rad(DEPRESSION))
	var bounded_h:=baseline_h*_plane_reach_per_height(DEPRESSION)/_plane_reach_per_height(depression)
	var h:=minf(same_distance_h,bounded_h)
	var r:=h/tan(deg_to_rad(depression))
	var a:=deg_to_rad(azimuth)
	position=Vector3(r*sin(a),h+focus_height,-r*cos(a))
	look_at(Vector3(0.0,focus_height,0.0),Vector3.UP)
	near=maxf(1.0,h*.002)
	far=coverage_radius*4.0
