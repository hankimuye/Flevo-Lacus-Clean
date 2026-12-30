extends "res://scripts/board_05V.gd"

# This wider arc belongs only to the complete itinerary. Keep the two
# endpoints on the existing village flight, including the user's angle.
var via_dike:=false
# Frame the bult on the same side of the screen in both source models.
# This is a camera position, never a transformation of the coastline.
const BULT_VIEW:=Vector3(270.,1760.,-155.)
var from_village:=false

func _tour_frame()->Vector3:
	if not via_dike or year<=1903. or year>=1936.:return super._tour_frame()
	if year<1927.:return _fly(_village_frame(),NORTH,1903.,1927.)
	return _fly(NORTH,_village_frame(),1932.75,1936.)

func past(t:float)->void:
	via_dike=false
	from_village=false
	held_view=Vector3.ZERO
	super.past(t)

func set_camera(key:String,above:bool,seconds:float=1.35)->void:
	if key!="urk":via_dike=false
	if key!="urk" or seconds<=0.:from_village=false
	if key!=mode or seconds<=0.:held_view=Vector3.ZERO
	super.set_camera(key,above,seconds)

# Leaving the journey while looking at a bridge or the Afsluitdijk must
# also leave its camera still. Orbit and tilt around that point until the
# next playback, date, or destination choice.
var held_view:=Vector3.ZERO

func target()->Vector3:
	if held_view.y>0.:return held_view
	if from_village and not port_only and year>=1668. and year<1676.:
		return _fly(BULT_VIEW,FOCUS,1668.,1676.)
	return super.target()
