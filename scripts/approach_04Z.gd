extends "res://scripts/approach_04X.gd"
## The local cliff is expensive to rebuild and not visible on the regional
## map. Populate it just before the first local pixels can enter the view.
func _need_detail()->bool:
	return depth>JOIN_START-.09 or shown_source!="model"

func _draw_local()->void:
	if not new_period and _need_detail():detail.show_year(year)
	super._draw_local()

func select_source(key:String)->void:
	if key!="model" and year>=1350.:detail.show_year(minf(year,HANDOVER))
	super.select_source(key)
