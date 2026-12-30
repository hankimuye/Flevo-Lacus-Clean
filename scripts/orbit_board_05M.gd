extends "res://scripts/route_05L.gd"
## Rotation changes the projection only. All presets retain their centre,
## relative scale, transition clock and original construction dates.
signal projection_changed
var bearing:=0.
var _nominal_span:=0.
const MAP_LIMIT:=79800. # 80 km to the edge, with room for the terrain relief.

func _transition_span()->float:
	# Recompute the angular corrections at each point on a preset flight.
	# Reusing a cropped span would apply the correction twice at its start.
	return _nominal_span if _nominal_span>0. and in_works else camera.size

func _position_camera(pitch:float)->void:
	_nominal_span=camera.size
	var yaw:=wrapf(bearing,-PI,PI) if is_finite(bearing) else 0.
	if is_zero_approx(yaw):
		super._position_camera(pitch)
		return
	camera.rotation=Vector3(-pitch,yaw,0.)
	camera.position=Vector3(current.x,0.,current.z)+camera.basis.z*110000.

	# At 1850 the same regional image is handed across. Ease out of its
	# tighter crop with the first flight, including manual redirections.
	var span:=_nominal_span
	if attached and in_works and year<1894.:
		var path:=OLD.lerp(NORTH,smoothstep(1850.,1927.,year))
		var overlap:=(1.-smoothstep(1850.,1894.,year))*(1.-smoothstep(0.,6000.,current.distance_to(path)))
		if overlap>0.:
			span*=lerpf(1.,region.handover_span(pitch,yaw)/OLD.y,overlap)

	# Turning the long crossing towards the short viewport axis should
	# keep both bridgeheads in view. Only adjust near the Ketelbrug.
	var distance:=Vector2(current.x-KETEL.x,current.z-KETEL.z).length()
	if distance<800.:
		var projected:=absf(camera.basis.y.dot(Structure.K_NORTH-Structure.K_SOUTH))
		var fraction:=lerpf(.94,.81,smoothstep(0.,.52,absf(sin(yaw))))
		span=lerpf(maxf(span,projected/fraction),span,smoothstep(0.,800.,distance))

	# Project the four ground corners, including the extra depth of the
	# tilted view. The oblique footprint can exceed the 160 km terrain.
	var half_width:=float(VIEW.x)/(2.*VIEW.y)
	var half_depth:=.5/sin(pitch)
	var c:=absf(cos(yaw))
	var s:=absf(sin(yaw))
	var span_x:=(MAP_LIMIT-absf(current.x))/(half_width*c+half_depth*s)
	var span_z:=(MAP_LIMIT-absf(current.z))/(half_width*s+half_depth*c)
	camera.size=minf(span,minf(span_x,span_z))

func set_projection()->void:
	super.set_projection()
	# The works layer reprojects the outgoing 3D labels before their fade.
	# Keep the same label exclusions on both sides of the 1850 handover.
	if attached and in_works and mode=="follow" and year<1894. and bearing!=0.:
		region._clear_controls()
	projection_changed.emit()
