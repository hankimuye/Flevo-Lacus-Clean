extends "res://scripts/flight_05T.gd"

var village:=preload("res://scripts/dorp_05U.gd").new()
var church_trip:=false
var _local_tick:=-1.

func setup(inset)->bool:
	if not super.setup(inset):return false
	village.install(close)
	return true

# Only this chapter needs to be at the village by 1381. The ordinary
# tour and the exit towards the registered terrain use the 05L track.
func track(t:float)->void:
	if not church_trip or t>=LEAVE:
		super.track(t)
		return
	depth=smoothstep(1350.,1380.,t)
	goal_depth=depth
	area="urk" if depth>0. else "region"
	if running:
		_origin.x=depth
		_target.x=depth

func rejoin(t:float)->void:
	if not church_trip:
		super.rejoin(t)
		return
	if not active or guided or joining:return
	var distance:=smoothstep(1350.,1380.,t)
	move_to("urk","top" if angle=="top" else "tilt",-1.,distance)
	_to=DEFAULT
	joining=true
	changed.emit()

func update_year(value:float)->void:
	_local_tick=value
	super.update_year(value)

func _draw_local()->void:
	super._draw_local()
	if (new_period and not switching) or not village.keep:return
	var t:float=_local_tick if absf(_local_tick-close.year)<=.501 else close.year
	village.projected(close,t)

func show_tick(t:float)->void:
	_local_tick=t
	super.show_tick(t)
	if local_part>0. and not new_period and not switching:
		village.sample(close,t)
