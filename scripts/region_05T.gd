extends "res://scripts/region_05S.gd"
const PASSAGE_VIEW:=Vector3(-7410.,36500.,380.)
const WATER_NAME:=Vector3(-4096.,10.,-7168.)
var lake_name:Label3D
var follow_passage:=false

func configure()->bool:
	if not super.configure():return false
	lake_name=_label("Almere",Color("#dbf5f5"),16.)
	lake_name.position=WATER_NAME
	lake_name.hide()
	return true

# Only approach the gap in the dedicated chapter. The fixed crop,
# local targets and both bounding views still use the original camera.
func _basin_view(pullback:float)->Vector3:
	var goal:=super._basin_view(pullback)
	if not follow_passage:return goal
	var focus:=smoothstep(-1200.,-499.,year)*(1.-smoothstep(-249.,100.,year))
	if focus<=0.:return goal
	return _interpolate(URK_BASIN,_interpolate(LAKES,PASSAGE_VIEW,focus),pullback)

func set_year(t:float)->void:
	if not is_finite(t):return
	# Keep the composition if the pupil pauses and scrubs inside the
	# approach. At either end it rejoins the normal wide view exactly.
	if t< -1499. or t>=100.:follow_passage=false
	super.set_year(t)
	if paint.shader==GROUND_SHADER:return
	var bank:=smoothstep(-1499.,-920.,year)*(1.-smoothstep(1400.,1438.,year))
	# Only the regional interpolation loses its peat tint as a cell drowns.
	var remnants:=smoothstep(1100.,1170.,year)*(1.-smoothstep(1325.,1400.,year))
	paint.set_shader_parameter("peat_margin",Vector2(bank,remnants))

func project_frame(frame:Vector3,angle:float,depth:float)->void:
	super.project_frame(frame,angle,depth)
	_water_name(depth)
	if year<=1100. or year>=1400.:return
	# Work after the original visibility/clearance test. No extra period
	# of settlement, and no symbol can be moved onto a new dry cell.
	for place in spec.places:
		var key:String=place.id
		var site:Node3D=symbols[key]
		if not site.visible:continue
		var weight:=1.
		match key:
			"nag","mar","f1":
				var limit:=220. if key=="f1" else 130.
				weight=smoothstep(12.,limit,_clearance(place))*(1.-smoothstep(place.stop-10.,place.stop,year))
			"f2","north","south":
				weight=smoothstep(place.start,place.start+15.,year)
			"f-a","f-b","f-c","f-d":
				weight=1.-smoothstep(place.stop-15.,place.stop,year)
		if weight>=1.:continue
		site.scale*=maxf(.0001,weight)
		if not labels.has(key):continue
		var label:Label3D=labels[key]
		label.modulate.a*=weight
		label.outline_modulate.a*=weight

# A single water name with a quiet interval between periods.
# The point remains submerged throughout the display windows.
func _water_name(depth:float)->void:
	lake_name.hide()
	if year<=30. or year>=1438. or depth>=.4:return
	# A literary name for the lake, not an archaeological place marker.
	var roman:=smoothstep(30.,65.,year)*(1.-smoothstep(390.,490.,year))
	roman*=smoothstep(12400.,19700.,camera.size)
	var early:=smoothstep(540.,750.,year)*(1.-smoothstep(1010.,1110.,year))
	var late:=smoothstep(1180.,1270.,year)*(1.-smoothstep(1400.,1438.,year))
	var alpha:=(roman+early+late)*(1.-smoothstep(.22,.4,depth))
	if alpha<=.001 or sample_at(WATER_NAME.x,WATER_NAME.z)>-1000.:return
	lake_name.text="Lacus Flevo" if roman>0. else ("Almere" if early>0. else "Zuiderzee")
	var pos:=camera.unproject_position(WATER_NAME)
	var edge:=minf(minf(pos.x-83.,1197.-pos.x),minf(pos.y-82.,629.-pos.y))
	alpha*=smoothstep(0.,32.,edge)
	if alpha<=.001:return
	var others:=labels.values()
	others.append(river)
	for other:Label3D in others:
		if not other.visible or other.modulate.a<=.01:continue
		var delta:Vector2=(camera.unproject_position(other.position)-pos).abs()
		var gap:=maxf(delta.x-83.-other.text.length()*6.7,delta.y-27.)
		alpha*=lerpf(1.,smoothstep(0.,18.,gap),other.modulate.a)
	lake_name.pixel_size=16.*camera.size/22960.
	lake_name.modulate.a=alpha
	lake_name.outline_modulate.a=alpha
	lake_name.visible=alpha>.001
