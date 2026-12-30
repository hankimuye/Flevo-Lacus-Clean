extends "res://scripts/landschap_05K.gd"
func _make_board()->WorksMap:return preload("res://scripts/route_05L.gd").new()
func _new_field():return preload("res://scripts/flight_05L.gd").new()

# Travel time only. Both sliders, dated controls and the bridge mechanisms
# still use the original engineering clock. The three local routes keep
# their own timing and do not enter the long-distance camera journey.
const TRIPS:=[
	[32.6,34.6,.80],
	[47.,51.,.36],
	[60.8,65.4,.38],
	[80.,84.8,.55],
	[123.9,128.3,.55],
	[145.,150.,.61]
]
func _work_step(delta:float)->float:
	if board.mode=="follow":
		for section in TRIPS:
			if work_clock>=section[0] and work_clock<section[1]:
				return minf(delta,.25)*float(section[2])
	return super._work_step(delta)

# Pausing a slow camera move must preserve its fractional position.
# An explicit date choice (even the printed year) starts a new position.
var _held_tick:=-1.
func _pause()->void:
	if moving_time and counter>=1350. and counter<field.HANDOVER:
		_held_tick=counter
	super._pause()

func _play()->void:
	var resume:=_held_tick
	_held_tick=-1.
	super._play()
	if moving_time and resume>=1350. and selected_date==roundf(resume):
		counter=resume

func _next_counter(delta:float)->float:
	var t:=super._next_counter(delta)
	if not field.active or field.shown_source!="model":return t
	if counter<field.ENTER and t>=field.ENTER and field.area=="region" and not field.running and field.depth==0.:
		field.guided=true
	if field.guided or field.local_part>0.:
		# Show the final neck of land before the 1570 change. The return
		# uses the submerged 1663 state, outside the later chart handover.
		if counter<1559.:t=minf(t,1559.)
		elif counter<1568.:t=minf(t,1568.)
		elif counter<1570.:t=minf(1570.,counter+minf(delta,.25)*1.25)
		elif counter<1600.:t=minf(t,1600.)
		elif counter<1662.:t=minf(t,1662.)
		elif counter<field.RETURN and field.guided:
			t=minf(field.RETURN,counter+minf(delta,.25)*.64)
	if field.guided:field.track(t)
	return t

func _process(delta:float)->void:
	var guided_before:bool=unified and field.guided
	super._process(delta)
	if not unified or not canvas.visible or board.visible or not moving_time or field.switching:return
	if guided_before and not field.guided:field.draw_frame()
	if field.year>=1350. and field.year<field.HANDOVER:field.show_tick(counter)

func _pick_local_year(y:float)->void:
	# A local seek should not pull the camera back and remove the
	# slider under the pointer, even across the 1668 chart boundary.
	field.guided=false
	super._pick_local_year(y)

func _present_date()->void:
	if not self_driven:
		_held_tick=-1.
		if field.guided:field.track(selected_date)
	super._present_date()
	if self_driven or not unified or not canvas.visible or board.visible or not field.active:return
	if selected_date<800. or selected_date>1850.:return
	# A manual selection of the printed year after a pause must remove
	# any fractional state, even when the year number hasn't changed.
	if field.regional.year!=selected_date:
		board.past(selected_date)
		field.regional.set_year(selected_date)
	if field.year>=1350. and not field.new_period and not field.switching:
		field.close.sample_shore(field.year)
	field.draw_frame()
