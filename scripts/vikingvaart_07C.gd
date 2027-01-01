extends "res://scripts/vaarwater_06J.gd"
## An imagined passage over open water north of Urk. No landing, marked
## itinerary or date of arrival. As with the cog, the ship is enlarged.
const Shipyard=preload("res://scripts/vikingschip_07C.gd")
const START:=Vector2(-4350.,-3200.)
const FINISH:=Vector2(-900.,-3640.)
const LAKE:=Vector3(-1450.,9800.,-1800.)
const UNIT:=80.
var guided:=false
var progress:=0.

func configure()->void:
	name="VikingschipOpHetAlmere"
	vessel=_boat(Shipyard.build(),6.48,1.51)
	hide()

func focus()->float:
	return smoothstep(0.,.22,progress)*(1.-smoothstep(.77,1.,progress))

func view(r,frame:Vector3)->Vector3:
	# Leave the peat overview gradually, then let the farm lens start from
	# this part of the lake. Avoid a second trip across the regional map.
	var overview:Vector3=r._interpolate(r.early.Bank.OVERVIEW,LAKE,smoothstep(805.,850.,r.year))
	if not inspect:return r.early.view(r,frame,overview)
	var center:=START.lerp(FINISH,.19+.62*progress)
	center-=Vector2(sin(r.bearing),cos(r.bearing))*380.*(1.-top)
	return r._interpolate(LAKE,Vector3(center.x,lerpf(2450.,3100.,top),center.y),focus())

func _extent(_boat_node:Node3D)->Vector2:
	return Vector2(7.,5.15) # Includes the steering oar and the full wake.

func sync(r)->void:
	hide()
	vessel.hide()
	if not inspect or not r.full_map or r.stage>=0. or r.index<0:return
	if r.year<850. or r.year>=900.:return
	_show(r,vessel,START,FINISH,progress,UNIT,1.)
	# Roll the hull, leaving the wake on the water. Use the same clock as
	# the camera so that pausing and seeking also reproduce the same pose.
	var wave:=TAU*progress
	vessel.get_child(0).rotation=Vector3(.022*sin(4.*wave),0.,.009*sin(3.*wave))
