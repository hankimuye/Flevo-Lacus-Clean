extends "res://scripts/flight_05U.gd"

const Blend=preload("res://scripts/atlas_blend_05Y.gdshader")
const Coast=preload("res://scripts/kust_05V.gd")
# Camera centre and vertical span on the engineering map. No geographic
# conversion exists for the illustrative village or its church.
const ARRIVAL_VIEW:=Vector3(360.,1940.,-195.)

var passing:=-1.
var _symbols:Array[StandardMaterial3D]=[]
var _opacity:=1.

func setup(inset)->bool:
	if not super.setup(inset):return false
	mixer.shader=Blend
	mixer.set_shader_parameter("wide_view",wide.get_texture())
	mixer.set_shader_parameter("closeup",detail.viewport.get_texture())
	mixer.set_shader_parameter("registered_terrain",chart.get_texture())
	for mat in village._materials.values():_symbols.append(mat)
	_symbols.append(close.street.material_override)
	late.set_reference(0)
	late.paint.set_shader_parameter("mud",Color("#64999f"))
	late.paint.set_shader_parameter("soft_tidal_edge",true)
	return true

# Apply exactly the angular headroom used for the outgoing church view,
# even when scrubbing backwards or turning during the handover.
func arrival_scale(tilt:float,yaw:float)->float:
	var incline:=lerpf(deg_to_rad(38.5),PI*.5,tilt)
	var up:=Vector3(0.,cos(incline),-sin(incline)).rotated(Vector3.UP,yaw)
	var focus:=Vector3(0.,.09*(1.-tilt),0.)
	return _fit_span(lerpf(4.05,4.10,tilt),up,focus,Vector2(3.77,2.04),true,tilt,yaw)/4.05

var _blending_region:=false

func draw_frame()->void:
	# A year change partway through the zoom still shows some of the
	# regional map. Run its existing clock in step with the two lenses.
	if active and switching and depth<JOIN_END and shown_source=="model":
		regional.set_year(lerpf(close.year,HANDOVER+182.*late.phase,map_part))
		_blending_region=true
	elif _blending_region:
		_blending_region=false
		if active:regional.set_year(year)
	super.draw_frame()

func _draw_local()->void:
	# Keep the village lens on its own date when the timeline is moved
	# while the zoom is still in flight. The chart owns its date already.
	var requested:=year
	if switching:year=close.year
	super._draw_local()
	year=requested
	if not new_period or switching:
		# The later regional depiction has a shorter visible shoreline.
		# Match its envelope only during approach, before names appear.
		var approach:=smoothstep(.30,.49,depth)*(1.-smoothstep(.53,.78,depth))
		close.camera.size*=1.+.15*approach*smoothstep(1390.,1490.,close.year)
		# Large village symbols yield to the smaller building footprints
		# before the incoming water and labels become prominent.
		var change:=passing if passing>=0. else map_part
		_ink(smoothstep(.52,.67,depth)*(1.-smoothstep(.025,.43,change)))
		var caption:=1.-smoothstep(.005,.45,change)
		for label in local_labels:
			label.modulate.a*=caption
			label.outline_modulate.a*=caption
	if not new_period and not switching:return
	# Both registered views use the same physical shore. Move the eye,
	# never the grids. The oblique Klif preset retains its original pose.
	var spin:=turn*smoothstep(.69,1.,depth)
	var cam:Camera3D=late.camera
	var original:=cam.position-cam.basis.z*32000.
	var centre:Vector2=Coast.RD*Vector2(ARRIVAL_VIEW.x,ARRIVAL_VIEW.z)
	var focus:=Vector3(centre.x,40.*(1.-top),centre.y)
	var span:=ARRIVAL_VIEW.y*arrival_scale(top,regional.bearing)
	cam.position=focus.lerp(original,spin)+cam.basis.z*32000.
	cam.size=lerpf(span*exp(3.02*(1.-depth)),cam.size,spin)

func _ink(amount:float)->void:
	if amount==_opacity:return
	_opacity=amount
	for mat in _symbols:
		mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA if amount<1. else BaseMaterial3D.TRANSPARENCY_DISABLED
		mat.albedo_color.a=amount

func advance_change(delta:float)->void:
	if not switching:return
	super.advance_change(delta)
	if not active:return
	if _blending_region or depth<JOIN_END:draw_frame()
	elif switching or not new_period:_draw_local()
