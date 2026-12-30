extends "res://scripts/flight_05L.gd"
## Use the same bearing in the regional view, the church model and the
## two historical map layers. The three targets remain in their own units.
func _make_region():return preload("res://scripts/orbit_region_05M.gd").new()

func _turn_local(cam:Camera3D,range_to_target:float,axis:Vector2)->float:
	var focus:=cam.position-cam.basis.z*range_to_target
	cam.basis=cam.basis.rotated(Vector3.UP,regional.bearing)
	cam.position=focus+cam.basis.z*range_to_target
	# For an east-west view allow space above/below for the long axis
	# of the island. Keep the original span if it already suffices.
	var before:=cam.size
	cam.size=_fit_span(before,cam.basis.y,focus,axis,cam==close.camera,top,regional.bearing)
	return cam.size/before

func _fit_span(before:float,up:Vector3,focus:Vector3,axis:Vector2,village_view:bool,tilt:float,yaw:float)->float:
	var half_span:=Vector2(up.x*axis.x,up.z*axis.y).length()
	var span:=maxf(before,2.*half_span)
	if village_view:
		# Leave headroom for the old church even when it passes underneath
		# the navigation row. Fixed support points avoid a jump at 1600.
		var point:=Vector3(close.church_center.x,.78,close.church_center.y)
		var height:=absf(up.dot(point-focus))+.32*tilt
		span=maxf(span,height/.378)
		var rim:=Vector3(2.91,0.,-1.31)
		span=maxf(span,absf(up.dot(rim-focus))/.394)
	return lerpf(before,span,smoothstep(0.,.25,absf(yaw)))

var _placed:=false
func _draw_local()->void:
	# Restore the model offsets even if the bearing returns exactly north.
	if _placed and (not new_period or switching):
		close._update_labels()
		_placed=false
	super._draw_local()
	if regional.bearing==0.:return
	# The inherited method first establishes each unturned pose. Thus a
	# repeated redraw of the same date cannot accumulate rotations.
	if not new_period or switching:
		var ratio:=_turn_local(close.camera,9.,Vector2(3.77,2.04))
		for l in local_labels:l.pixel_size*=ratio
		_place_names()
		_placed=true
	if new_period or switching:
		_turn_local(late.camera,32000.,Vector2(1380.,860.))

func visible_camera()->Camera3D:
	if local_part<=.5:return regional.camera
	return late.camera if map_part>.5 else close.camera

func _place_names()->void:
	# Rotate the offsets around their own landmarks, rather than moving
	# any building, road or coast to make room for the type.
	for l:Label3D in [close.church_label,close.fort.get_node("Label"),close.replacement.get_node("Label")]:
		l.position=l.position.rotated(Vector3.UP,regional.bearing)
	var mid:Vector2=close.road_points[1].lerp(close.road_points[2],.45)
	var label:Label3D=close.street_label
	var road:=Vector3(mid.x,label.position.y,mid.y)
	label.position=road+(label.position-road).rotated(Vector3.UP,regional.bearing)
	# Secondary labels yield gradually where the street or cliff would
	# obscure a building's name. Work in the fixed display frame.
	var boxes:Array[Rect2]=[]
	var cam:Camera3D=close.camera
	var strength:=smoothstep(0.,.12,absf(regional.bearing))
	for l:Label3D in [close.church_label,close.fort.get_node("Label"),close.replacement.get_node("Label"),close.street_label,close.coast_label]:
		if not l.is_visible_in_tree() or l.modulate.a<=.001:continue
		var at:Vector2=cam.unproject_position(l.global_position)*size/detail.viewport.get_visible_rect().size
		var width:=ThemeDB.fallback_font.get_string_size(l.text,HORIZONTAL_ALIGNMENT_LEFT,-1,24).x+12.
		var clearance:=minf(minf(at.x,size.x-at.x)-width*.5,minf(at.y-61.,size.y-69.-at.y))
		var alpha:=smoothstep(-4.,8.,clearance)
		for b in boxes:
			var gap:Vector2=(at-b.get_center()).abs()-Vector2(.5*(b.size.x+width),32.)
			alpha=minf(alpha,smoothstep(-4.,9.,maxf(gap.x,gap.y)))
		var fade:=lerpf(1.,alpha,strength)
		l.modulate.a*=fade
		l.outline_modulate.a*=fade
		if fade>.02:boxes.append(Rect2(at-Vector2(width*.5,16.),Vector2(width,32.)))

# From a manual view, rejoin at the current date. The inherited flight
# interpolates centre, depth and tilt. Only take ownership on arrival.
var joining:=false
func rejoin(t:float)->void:
	if not active or guided or joining or t<ENTER or t>=RETURN:return
	var distance:=smoothstep(ENTER,ARRIVE,t)*(1.-smoothstep(LEAVE,RETURN,t))
	move_to("urk" if distance>0. else "region","top" if angle=="top" else "tilt",-1.,distance)
	_to=DEFAULT
	joining=true
	changed.emit()

func advance(delta:float)->void:
	super.advance(delta)
	if joining and not running:
		joining=false
		guided=true
		changed.emit()

func move_to(place:String,new_angle:String="",seconds:float=-1.,fraction:float=-1.)->void:
	joining=false
	super.move_to(place,new_angle,seconds,fraction)

func stop()->void:
	joining=false
	super.stop()

func reset()->void:
	joining=false
	super.reset()
