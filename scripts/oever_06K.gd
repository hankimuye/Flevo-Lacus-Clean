extends RefCounted
## Cartographic layout in the Urk frame. No surveyed parcel or find spot.
const Places=preload("res://scripts/plek_06G.gd")
const HOUSE:=Vector2(-600.,-1560.)
const CENTER:=HOUSE+Vector2(174.,166.)
const OVERVIEW:=Vector3(5380.,16300.,-940.)

static func activity(t:float)->float:
	return Places.window(t,920.,950.,1015.,1050.)

static func lens(t:float)->float:
	return Places.window(t,925.,960.,973.,988.)

static func clearing(p:Vector2)->float:
	var q:=p-HOUSE
	var yard:=((q-Vector2(24.,84.))/Vector2(465.,376.)).length()
	var meadow:=((q-Vector2(558.,226.))/Vector2(453.,336.)).length()
	return 1.-smoothstep(1.,1.38,minf(yard,meadow))
