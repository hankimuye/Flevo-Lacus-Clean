extends "res://scripts/bridge_map_04ZB.gd"
# A direct jump into the works can bypass set_year(1850).
func display(t:float,first:Vector2,last:Vector2)->void:
	if not in_works:region.end_overview()
	super.display(t,first,last)
