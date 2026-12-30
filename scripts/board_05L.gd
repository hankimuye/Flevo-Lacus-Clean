extends "res://scripts/board_05K.gd"
## A change of preset starts at the projection actually on screen.
## The same interpolation is evaluated on a date change and on a camera tick.
var _start_span:=0.
var _start_extra:=1.
var _tilt_only:=false

func _transition_span()->float:return camera.size

func set_camera(key:String,above:bool,seconds:float=1.35)->void:
	if not _valid_view(key):return
	if moving and seconds>.0001 and mode==key and above==overhead:
		# A second click should keep the flight and the toggle state.
		camera_changed.emit()
		return
	_start_span=_transition_span()
	_start_extra=_extra_scale()
	_tilt_only=key==mode and (not moving or _tilt_only)
	super.set_camera(key,above,seconds)

func _goal_scale()->float:return super._extra_scale()

func _extra_scale()->float:
	var goal:=_goal_scale()
	if not moving or _tilt_only:return goal
	return lerpf(_start_extra,goal,smoothstep(0.,duration,travel))

func advance(delta:float)->void:
	travel+=maxf(delta,0.)
	if travel>=duration:
		moving=false
		set_process(false)
		current=target()
		top=1. if overhead else 0.
	set_projection()

func _project_flight()->void:
	var u:=smoothstep(0.,duration,travel)
	var goal:=target()
	var end_top:=1. if overhead else 0.
	top=lerpf(_angle_from,end_top,u)
	if _tilt_only:
		# Keep following the moving target during a change of angle.
		current=goal
		return
	if u<=0.:
		current=_from
		return
	# Interpolate the *visible* vertical span. Overzicht has no extra
	# overhead margin, whereas the regional presets gain up to 16%.
	# Driving pan by this same fraction keeps both horizontal edges in
	# the convex interval between the two framed views.
	var end_span:=goal.y*lerpf(1.,_goal_scale(),end_top)
	var span:=exp(lerpf(log(_start_span),log(end_span),u))
	var pan:=u
	if not is_equal_approx(_start_span,end_span):
		pan=clampf(inverse_lerp(_start_span,end_span,span),0.,1.)
	current=_from.lerp(goal,pan)
	current.y=span/lerpf(1.,_extra_scale(),top)

func set_projection()->void:
	if moving:_project_flight()
	super.set_projection()

func _label_offset(text:String,offset:Vector2)->Vector2:
	if text=="Urk":
		return Vector2(-56.,-24.).lerp(Vector2(-28.,1.),smoothstep(8000.,11000.,current.y))
	if text=="Ramspol" or text=="Kadoelen":
		var east:=smoothstep(14000.,17000.,current.x)*(1.-smoothstep(14500.,20500.,current.y))
		if text=="Ramspol":return Vector2(37.,17.).lerp(Vector2(-19.,22.),east)
		return Vector2(46.,-4.).lerp(Vector2(45.,-8.),east)
	return offset

func _local_anchor(text:String,v:Vector3)->Vector3:
	# Only the local water and polder labels share these anchors. The
	# names at Ketelmeer and in the regional overview keep their own.
	if text=="IJsselmeer" and v.x<0. and v.x> -1000.:
		return Vector3(-385.,0.,-325.).lerp(Vector3(-550.,0.,-210.),recent_phase)
	if text=="Noordoostpolder" and v.x>=1300. and v.x<=1400.:
		return Vector3(1310.,0.,-922.).lerp(Vector3(1390.,0.,-940.),recent_phase)
	if text=="Urkervaart":
		var p:=Vector3(1380.,0.,512.).lerp(Vector3(1280.,0.,511.),recent_phase)
		p.x=lerpf(p.x,915.,1.-smoothstep(970.,1430.,current.y))
		return p
	return v

func _tag(text:String,v:Vector3,offset:Vector2,point:bool=true,accent:bool=false,pt:int=16)->void:
	# Draw the canal and pumping station once, including the years in
	# between the local island map and the modern harbour.
	if text in ["Urkervaart","Gemaal Vissering"]:return
	if text=="Ramspol" or text=="Kadoelen":pt=15
	super._tag(text,_local_anchor(text,v),_label_offset(text,offset),point,accent,pt)

func _captions()->void:
	super._captions()
	if muted or not in_works or year<dates[8]:return
	if island_focus<.9 and not (recent_phase>0. and current.y<4800.):return
	super._tag("Gemaal Vissering",VISSERING,Vector2(78.,23.),true,false,16)
	var offset:=Vector2(0.,-17.).lerp(Vector2(15.,-21.),recent_phase)
	super._tag("Urkervaart",_local_anchor("Urkervaart",Vector3.ZERO),offset,false,false,15)
