extends TextureRect
## One visible geographical canvas. Two independent cameras have different units,
## but share one reversible path, look direction, epoch and compositing clock.
const Regional=preload("res://scripts/region_04W.gd")
const Mixer=preload("res://scripts/atlas_blend_04W.gdshader")
const DEFAULT:=Vector3(8192,22960,-5760)
const SPEED:=3.85
const FAR_LIMIT:=.40
const JOIN_START:=.43
const JOIN_END:=.59
const RES:=Vector2i(1280,720)
signal changed
var regional
var wide:=SubViewport.new()
var detail
var close
var mixer:=ShaderMaterial.new()
var year:=-1.
var depth:=0.
var top:=0.
var turn:=0.
var base:=DEFAULT
var area:="region"
var angle:="tilt"
var goal_depth:=0.
var active:=false
var running:=false
var elapsed:=0.
var duration:=0.
var local_part:=0.
var _origin:Vector3
var _target:Vector3
var _from:Vector3
var _to:Vector3
var _prev_key:=""
var shown_source:="model"
var curtain:TextureRect
var local_labels:Array=[]
var _first:=true

func _make_region():return Regional.new()

func setup(inset)->bool:
	regional=_make_region()
	detail=inset
	close=inset.model
	wide.own_world_3d=true
	wide.size=RES
	wide.render_target_update_mode=SubViewport.UPDATE_DISABLED
	add_child(wide)
	wide.add_child(regional)
	if not regional.configure():return false
	detail.viewport.size=RES
	detail.viewport.msaa_3d=Viewport.MSAA_2X
	texture=wide.get_texture()
	expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
	stretch_mode=TextureRect.STRETCH_SCALE
	mixer.shader=Mixer
	mixer.set_shader_parameter("closeup",detail.viewport.get_texture())
	material=mixer
	curtain=TextureRect.new()
	add_child(curtain)
	curtain.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	curtain.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	curtain.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	curtain.mouse_filter=Control.MOUSE_FILTER_IGNORE
	curtain.hide()
	local_labels=[close.church_label,close.fort.get_node("Label"),close.replacement.get_node("Label"),close.street_label,close.extension_label,close.coast_label]
	set_process(false)
	return true

func _process(delta:float)->void:
	if running:advance(delta)

func _need_detail()->bool:return true

func update_year(value:float)->void:
	if year==value and active:return
	active=true
	var had_detail:=year>=1350.
	var old_year:=year
	year=value
	regional.set_year(year)
	if year>=1350.:
		if _need_detail():detail.show_year(year)
		if not had_detail and old_year>=regional.frames[0].year and area=="urk" and depth>0.:
			# Preserve the framing already reached on the pre-1350 map.
			depth*=FAR_LIMIT
			move_to("urk",angle,-1.,goal_depth)
	elif had_detail:
		# Do not display a 1350 church for a year outside its time span.
		if angle=="cliff":angle="tilt"
		turn=0.
		if area=="urk":
			depth=clampf(depth/FAR_LIMIT,0.,1.)
			move_to("urk","",.68,goal_depth)
	draw_frame()
	if _first:
		_first=false
		wide.render_target_update_mode=SubViewport.UPDATE_ONCE

func stop()->void:
	running=false
	set_process(false)
	active=false
	wide.render_target_update_mode=SubViewport.UPDATE_DISABLED
	detail.viewport.render_target_update_mode=SubViewport.UPDATE_DISABLED

func reset()->void:
	running=false
	set_process(false)
	area="region"
	angle="tilt"
	depth=0.
	turn=0.
	top=0.
	base=DEFAULT
	goal_depth=0.
	_first=true
	if shown_source!="model":select_source("model")

func move_to(place:String,new_angle:String="",seconds:float=-1.,fraction:float=-1.)->void:
	if not active or place not in ["region","sch","kuin","urk"]:return
	if shown_source!="model":select_source("model")
	if new_angle in ["tilt","top","cliff"]:angle=new_angle
	if angle=="cliff" and (place!="urk" or year<1350. or (fraction>=0 and fraction<=.69)):angle="tilt"
	area=place
	goal_depth=clampf(fraction,0.,1.) if fraction>=0 else (1. if area=="urk" else 0.)
	_origin=Vector3(depth,top,turn)
	_target=Vector3(goal_depth,1. if angle=="top" else 0.,1. if angle=="cliff" else 0.)
	# Scrubbing is absolute along the path. Keep the current rotation
	# while the user takes over, including during an unfinished turn.
	if fraction>=0. and seconds==0. and new_angle=="":
		_target.y=top
		_target.z=turn if goal_depth>.69 else 0.
	_from=base
	_to=base if area=="urk" else regional.FRAMES[area]
	# During a flight from a close regional view, pulling back towards
	# the shared regional frame keeps the entire journey inside the grid.
	duration=seconds if seconds>=0. else maxf(.74,SPEED*absf(depth-goal_depth))
	if seconds<0. and not _from.is_equal_approx(_to):duration=maxf(duration,1.35)
	if seconds<0. and absf(_target.z-turn)>.15:duration=maxf(duration,1.63)
	elapsed=0.
	running=duration>.0001
	set_process(running)
	if not running:advance(0.)
	else:changed.emit()

func advance(delta:float)->void:
	elapsed=minf(duration,elapsed+maxf(0.,delta))
	var u:=clampf(elapsed/duration,0.,1.) if duration>0. else 1.
	var s:=u*u*(3.-2.*u)
	var path:=_origin.lerp(_target,s)
	depth=path.x
	top=path.y
	turn=path.z
	base=_from.lerp(_to,s)
	if u>=1.:
		if depth==1.:base=DEFAULT
		running=false
		set_process(false)
	draw_frame()

func draw_frame()->void:
	if not active or shown_source!="model":return
	# Match direction and apparent scale, never a purported church coordinate.
	var use_local:=year>=1350.
	var old_part:=local_part
	# Zoom to the regional envelope first. A short change of representation
	# while the island is still small avoids two large mismatched shorelines.
	var d:=depth if use_local else FAR_LIMIT*depth
	local_part=smoothstep(JOIN_START,JOIN_END,d)
	var anchor:Vector3=regional.urk_frame()
	var follow:=1.-pow(maxf(0.,1.-d/.52),2.25)
	# Pan out of the Schokland or Kuinre crop before transferring to
	# the shared zoom path, including during direct slider input.
	var start_size:=lerpf(base.y,DEFAULT.y,smoothstep(0.,.40,d))
	var zoom:=exp(lerpf(log(start_size),log(anchor.y*1.14),d))
	var pos:Vector3=base.lerp(anchor,follow)
	pos.y=zoom
	var inc:=lerpf(deg_to_rad(50.4),deg_to_rad(38.5),smoothstep(.20,.43,d))
	var pitch:=lerpf(inc,PI*.5,top)
	# Keep the regional camera aligned when the local terrain fills the
	# canvas. Its texture is only rendered when it can contribute pixels.
	var label_depth:=d*lerpf(.48,1.,smoothstep(1325.,1350.,year))
	regional.project_frame(pos,pitch,label_depth)
	if local_part<1. or old_part<1. or _first:
		wide.render_target_update_mode=SubViewport.UPDATE_ONCE
	if use_local and (depth>JOIN_START-.09 or old_part>0. or _first):
		_draw_local()
	mixer.set_shader_parameter("local_part",local_part)
	changed.emit()

func _draw_local()->void:
	var spin:=turn*smoothstep(.69,1.,depth)
	var key:="cliff" if spin>.52 else ("top" if top>.52 else "overview")
	if key!=_prev_key:
		close.set_view(key)
		detail.update_model_caption()
		_prev_key=key
	var pitch:=lerpf(lerpf(deg_to_rad(38.5),PI*.5,top),deg_to_rad(20.96),spin)
	var yaw:=deg_to_rad(-47.35)*spin
	var focus:=Vector3(-.2*spin,lerpf(.09*(1.-top),.23,spin),0.)
	var late:=smoothstep(1430.,1590.,year)
	focus.x+=late*.39*(1.-smoothstep(.54,.91,depth))
	var cam:Camera3D=close.camera
	cam.rotation=Vector3(-pitch,yaw,0)
	cam.position=focus+cam.basis.z*9.
	cam.size=lerpf(lerpf(4.05,4.10,top),3.1,spin)*exp(lerpf(2.43,2.95,late)*(1.-depth))
	close.north.hide()
	# The original model uses discrete views. Interpolate the offset of
	# text billboards as the camera tilts. Avoid a sudden label swap.
	close.church_label.position.z=lerpf(-.12,-.32,top)
	close.fort.get_node("Label").position.z=lerpf(.04,.36,top)
	close.replacement.get_node("Label").position.z=lerpf(.06,.47,top)
	var opacity:=smoothstep(.79,.945,depth)
	for l in local_labels:
		var alpha:=opacity
		if l==close.coast_label:alpha*=smoothstep(.54,.87,spin)
		if l==close.street_label or l==close.extension_label:alpha*=1.-smoothstep(.15,.51,spin)
		l.modulate.a=alpha
		l.outline_modulate.a=alpha
		l.pixel_size=cam.size*.00090*lerpf(.72,1.,smoothstep(.78,.97,depth))
	detail.viewport.render_target_update_mode=SubViewport.UPDATE_ONCE

func select_source(key:String)->void:
	if key not in ["model","location","1652","1850","pair","difference"]:return
	if key!="model" and running:advance(duration)
	shown_source=key
	if key=="model":
		if detail.reference_mode:detail.set_reference_mode(false)
		if detail.source_mode:detail.set_source_mode(false)
		curtain.hide()
		_prev_key=""
		draw_frame()
		return
	if key=="location":detail.set_reference_mode(true)
	else:
		detail.set_source_mode(true)
		detail.select_source_variant(key)
	curtain.texture=detail.map.texture
	curtain.show()
	changed.emit()
