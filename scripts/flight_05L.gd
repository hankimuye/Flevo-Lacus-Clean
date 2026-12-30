extends "res://scripts/saalien_flight_05G.gd"
func _make_region():return preload("res://scripts/region_05L.gd").new()

func setup(inset)->bool:
	if not super.setup(inset):return false
	preload("res://scripts/shore_05L.gd").new().install(close)
	return true

# Enter a local shot on the regional approach. Manual zoom, changing the
# destination or choosing Klif takes ownership immediately. Tilting does not.
const ENTER:=1438.
const ARRIVE:=1548.
const LEAVE:=1663.
const RETURN:=1667.
var guided:=false

func _need_detail()->bool:
	# Once a handover has begun, the outgoing model retains its own date.
	return not new_period and super._need_detail()

func move_to(place:String,new_angle:String="",seconds:float=-1.,fraction:float=-1.)->void:
	if not (new_angle in ["top","tilt"] and place==area and fraction==goal_depth):
		guided=false
	super.move_to(place,new_angle,seconds,fraction)

func stop()->void:
	guided=false
	super.stop()

func reset()->void:
	guided=false
	super.reset()

func track(t:float)->void:
	depth=smoothstep(ENTER,ARRIVE,t)*(1.-smoothstep(LEAVE,RETURN,t))
	goal_depth=depth
	area="urk" if depth>0. else "region"
	if running:
		_origin.x=depth
		_target.x=depth
	if t>=RETURN or t<ENTER:guided=false

func show_tick(t:float)->void:
	if guided:
		if regional.year!=t:regional.set_year(t)
		draw_frame()
	if local_part>0. and not new_period and not switching:
		close.sample_shore(t)
		detail.viewport.render_target_update_mode=SubViewport.UPDATE_ONCE
