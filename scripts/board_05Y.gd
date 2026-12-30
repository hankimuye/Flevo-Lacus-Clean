extends "res://scripts/board_05W.gd"

var approach_field

func attach(field)->void:
	super.attach(field)
	approach_field=field
	surface.set_shader_parameter("continuous_urk",true)

func _arriving()->bool:
	return from_village and not port_only and year>=1668. and year<1676. and held_view.y<=0.

func target()->Vector3:
	if _arriving():return _fly(approach_field.ARRIVAL_VIEW,FOCUS,1668.,1676.)
	return super.target()

func _position_camera(pitch:float)->void:
	var match_view:=0.
	if _arriving():
		match_view=1.-smoothstep(1668.,1676.,year)
		pitch=lerpf(pitch,lerpf(deg_to_rad(38.5),PI*.5,top),match_view)
		var span:float=current.y*approach_field.arrival_scale(top,bearing)
		camera.size=lerpf(camera.size,span,match_view)
	super._position_camera(pitch)
	camera.position.y+=40.*(1.-top)*match_view

func _use_island(active:bool)->void:
	# A wider paused camera can see beyond the local survey at Heden.
	# Keep its historic underlay until the survey can fill the frame.
	var margin:=in_works and year>=2000. and current.y>1850. and _near_town()>0.
	super._use_island(active or margin)

func set_projection()->void:
	precinct.survey_reveal=reveal
	super.set_projection()
