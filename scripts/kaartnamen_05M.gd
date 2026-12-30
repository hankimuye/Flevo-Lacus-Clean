extends "res://scripts/shore_names_04X.gd"
## Keep the two captions outside the line joining their anchors as the
## island turns. The two anchors always come from the 04X source model.
func _draw()->void:
	if not visible or alpha<.001:return
	var theta:float=chart.regional.bearing
	if theta==0. or not show_water:
		super._draw()
		return
	boxes.clear()
	var axis:=(water-till).normalized()
	var weight:=smoothstep(0.,.65,absf(theta))
	var rock:=Vector2(-94.,-98.).lerp(-axis*Vector2(126.,102.),weight)
	var pond:=Vector2(103.,101.).lerp(axis*Vector2(178.,110.),weight)
	_tag("Keileembult",till,rock,Color("#c1eee0"))
	_tag("Binnenwater op kaart 1652",water,pond,Color("#ffe397"))
