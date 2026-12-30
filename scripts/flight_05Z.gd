extends "res://scripts/flight_05Y.gd"

func _make_region():return preload("res://scripts/region_05Z.gd").new()

var point:=Control.new()

func setup(inset)->bool:
	village=preload("res://scripts/dorp_06O.gd").new()
	if not super.setup(inset):return false
	# The map's CanvasItem has a texture blend shader of its own.
	# Give the screen-space pin a separate unshaded draw pass.
	point.mouse_filter=Control.MOUSE_FILTER_IGNORE
	add_child(point)
	point.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	point.draw.connect(_mark)
	changed.connect(point.queue_redraw)
	resized.connect(point.queue_redraw)
	return true

func _mark()->void:
	if shown_source!="model" or regional.marker_weight<=0. or not active:return
	var p:Vector2=regional.marker_at*size/Vector2(RES)
	var a:float=regional.marker_weight
	point.draw_circle(p,5.75,Color(Color("#1c383b"),a),true,-1.,true)
	point.draw_circle(p,4.38,Color(Color("#fff6d8"),a),true,-1.,true)
	point.draw_circle(p,3.10,Color(Color("#dd653e"),a),true,-1.,true)

var islet:=preload("res://scripts/kerkeiland_06O.gd").new()

func _draw_local()->void:
	super._draw_local()
	if islet.active and not switching:islet.project(self,islet.moment)

func show_tick(t:float)->void:
	islet.moment=t
	super.show_tick(t)
	if islet.active and not guided and not switching and local_part>0.:
		draw_frame()
