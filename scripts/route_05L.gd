extends "res://scripts/board_05L.gd"
## Hold a common overview while crossing the lake. Both coasts are then
## visible in the same frame before the next local view fills the screen.
const LAKE_LINK:=Vector3(-11750.,51200.,-10200.)

func _via_lake(a:Vector3,b:Vector3,u:float,split:float)->Vector3:
	if u<split:return _flight(a,LAKE_LINK,smoothstep(0.,split,u))
	return _flight(LAKE_LINK,b,smoothstep(split,1.,u))

func target()->Vector3:
	var frame:=super.target()
	if mode!="follow" or dates.size()<18:return frame
	if year>1942.95 and year<dates[9]:
		return _via_lake(ISLE,WIER,inverse_lerp(1942.95,dates[9],year),.71)
	if year>=1946. and year<1947.:
		var start:=WIER.lerp(FLEVO,smoothstep(dates[11],1950.,1946.))
		return _via_lake(start,RAM,year-1946.,.25)
	if year>1949.40 and year<1950.:
		return _flight(RAM,FLEVO,smoothstep(1949.40,1950.,year))
	return frame
