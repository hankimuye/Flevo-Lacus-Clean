extends "res://scripts/approach_04W.gd"
## Reuse the flight in both directions. The source change is timed
## independently from the historical clock, with no transfer of coordinates.
const LateRegion=preload("res://scripts/region_04X.gd")
const Registered=preload("res://scripts/registered_urk_04X.gd")
const LateMixer=preload("res://scripts/atlas_blend_04X.gdshader")
const HANDOVER:=1668.
const TRANSITION:=.87
var late=Registered.new()
var chart:=SubViewport.new()
var map_part:=0.
var switching:=false
var _mix_from:=0.
var _mix_to:=0.
var _elapsed_mix:=0.
var new_period:=false

func _make_region():return LateRegion.new()

func setup(inset)->bool:
	if not super.setup(inset):return false
	chart.own_world_3d=true
	chart.size=RES
	chart.render_target_update_mode=SubViewport.UPDATE_DISABLED
	add_child(chart)
	chart.add_child(late)
	if not late.configure():return false
	mixer.shader=LateMixer
	mixer.set_shader_parameter("closeup",detail.viewport.get_texture())
	mixer.set_shader_parameter("registered_terrain",chart.get_texture())
	return true

func update_year(value:float)->void:
	if year==value and active:return
	var previous:=new_period
	new_period=value>=HANDOVER
	if previous!=new_period or not active or value<1350.:
		_mix_to=1. if new_period else 0.
		_mix_from=map_part
		_elapsed_mix=0.
		switching=active and value>=1350. and year>=1350. and depth>JOIN_START and shown_source=="model" and not is_equal_approx(_mix_from,_mix_to)
		if not switching:map_part=_mix_to
		# Keep the departure image until its weight is zero. The destination
		# supplies its own date, including when a transition is reversed.
	if new_period:late.set_date(value)
	super.update_year(value)
	set_process(switching or running)

func _process(delta:float)->void:
	if running:advance(delta)
	if switching:advance_change(delta)

func advance_change(delta:float)->void:
	if not switching:return
	_elapsed_mix=minf(TRANSITION,_elapsed_mix+maxf(0.,delta))
	map_part=lerpf(_mix_from,_mix_to,smoothstep(0.,TRANSITION,_elapsed_mix))
	if _elapsed_mix>=TRANSITION:
		switching=false
		map_part=_mix_to
		set_process(running)
	mixer.set_shader_parameter("map_part",map_part)
	changed.emit()

func advance(delta:float)->void:
	super.advance(delta)
	if switching:set_process(true)

func _draw_local()->void:
	if not new_period or switching:super._draw_local()
	else:detail.viewport.render_target_update_mode=SubViewport.UPDATE_DISABLED
	if new_period or switching:
		late.project_frame(depth,top,turn*smoothstep(.69,1.,depth))
		chart.render_target_update_mode=SubViewport.UPDATE_ONCE
	mixer.set_shader_parameter("map_part",map_part)

func set_reference(value:int)->void:
	late.set_reference(value)
	if new_period and active:draw_frame()

func select_source(key:String)->void:
	if switching:advance_change(TRANSITION)
	super.select_source(key)

func stop()->void:
	switching=false
	chart.render_target_update_mode=SubViewport.UPDATE_DISABLED
	super.stop()
