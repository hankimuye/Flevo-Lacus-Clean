extends "res://scripts/orbit_board_05M.gd"
const Detail=preload("res://scripts/dorp_05N.gd")
const KERN:=Vector3(198.,456.,88.)
const KAAI:=Vector3(265.,620.,145.)
const KOM:=Vector3(306.,747.,327.)
var precinct:=Detail.new()
var port_only:=false
var _last_detail:=false
var _cut:=-1.

func setup(base,works)->bool:
	if not super.setup(base,works):return false
	return precinct.setup(island_maps.ages)

func attach(field)->void:
	if attached:return
	super.attach(field)
	region.add_child(precinct)

func set_camera(key:String,above:bool,seconds:float=1.35)->void:
	if key!="urk":port_only=false
	var before:=camera.size/maxf(1.,current.y)
	var refocus:=port_only!=_last_detail
	if refocus and moving:moving=false
	_last_detail=port_only
	super.set_camera(key,above,seconds)
	if refocus:
		_tilt_only=false
		if top>.999:_start_extra=before

func _goal_scale()->float:
	var standard:=super._goal_scale()
	if mode=="urk" and not port_only and year<1939.:
		return lerpf(1.28,standard,smoothstep(1903.,1939.,year))
	return standard

func target()->Vector3:
	var frame:=super.target()
	if mode!="urk":return frame
	if port_only:
		return Vector3(243.,427.,170.).lerp(KOM,smoothstep(1878.,1937.,year))
	if year<1939.:
		var view:=KERN.lerp(KAAI,smoothstep(1850.,1903.,year))
		view=view.lerp(Vector3(311.,770.,182.),smoothstep(1914.,1936.,year))
		return view.lerp(ISLE,smoothstep(1936.8,1939.,year))
	return frame

func past(t:float)->void:
	if attached:
		in_works=false
		precinct.clear_view(surface,local_edges)
	super.past(t)

func _use_island(active:bool)->void:
	# Retain local dry land under the village as the coarse 2000 grid
	# takes over outside Urk. Release both samplers again at the survey.
	var held:=in_works and year>=2000. and present_phase<1. and _near_town()>0.
	super._use_island(active or held)

func _near_town()->float:
	return (1.-smoothstep(1860.,3100.,current.y))*(1.-smoothstep(1300.,2400.,Vector2(current.x,current.z).length()))

func set_projection()->void:
	super.set_projection()
	if not attached or not in_works:return
	var local:=_near_town()
	var cut:=local*smoothstep(1941.7,1942.,year)
	if _cut!=cut:
		_cut=cut
		for item in embankments.fronts:
			if item.id=="nop_south":item.mat.set_shader_parameter("lock_open",cut)
	if local<=0.:
		precinct.clear_view(surface,local_edges)
		return
	if year>=2000. and not previous_maps.is_empty():_village(2000.)
	precinct.show_year(surface,year,present_position,coast_weight,local)

func _captions()->void:
	if not in_works or muted or _near_town()<.95 or current.y>=990.:
		super._captions()
		return
	tag_rects.clear()
	_tag("Urk",Vector3(157.,78.,-32.),Vector2(-20.,-26.),false,false,18)
	_tag("Oosthaven" if year>=1856. else "Haven",Vector3(288.,0.,185.),Vector2.ZERO,false,false,13)
	if year>=1856.:_tag("Westhaven",Vector3(92.,0.,193.),Vector2.ZERO,false,false,13)
	if year>=1903.:_tag("Nieuwe Haven",Vector3(268.,0.,284.),Vector2.ZERO,false,false,13)
	if year>=1936.:_tag("Werkhaven",Vector3(527.,0.,315.),Vector2.ZERO,false,false,13)
	_tag("Zuiderzee" if year<dates[4] else "IJsselmeer",Vector3(-36.,0.,370.),Vector2.ZERO,false,false,16)
	if year>=dates[8]:_tag("Urkervaart",Vector3(750.,0.,512.),Vector2(5.,-19.),false,false,14)
