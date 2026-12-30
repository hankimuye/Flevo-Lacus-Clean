extends "res://scripts/landschap_05X.gd"

func _new_field():return preload("res://scripts/flight_05Y.gd").new()
func _make_board()->WorksMap:return preload("res://scripts/board_05Y.gd").new()

func _ready()->void:
	super._ready()
	if not unified or not board.view_ready:return
	_dissolve.shader=field.Blend
	_dissolve.set_shader_parameter("guided_crossing",true)
	_dissolve.set_shader_parameter("wide_view",board.screen.get_texture())
	_dissolve.set_shader_parameter("closeup",field.detail.viewport.get_texture())

func _project_crossing()->void:
	if crossing_time<0.:return
	var u:=crossing_time/CROSSING
	field.passing=smoothstep(0.,1.,u)
	super._project_crossing()
	field.passing=-1.
	board.names.modulate.a=smoothstep(.52,.96,u)
