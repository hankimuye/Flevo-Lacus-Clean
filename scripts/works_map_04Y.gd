extends Control
## A live orthographic view of the existing 04C lattice. The 3D terrain and
## construction profiles are separate from HUD labels and controls.
const Dikes=preload("res://scripts/dike_works_04Y.gd")
const Ground=preload("res://scripts/polder_04Y.gdshader")
const VIEW:=Vector2i(1280,720)
const NOP:=Vector3(10650.,29750.,-7290.)
const NORTH:=Vector3(-19800.,55300.,-22300.)
const WHOLE:=Vector3(-10700.,59200.,-21200.)
const NEAR:=Vector3(600.,4050.,-200.)
const OLD:=Vector3(8192.,22960.,-5760.)
const EAST:=Vector3(21600.,9500.,1840.)
const FRAMES:={"east":EAST,"all":WHOLE,"polder":NOP,"urk":NEAR}
const SEA:=Color("#477e99")
const TAN:=Color("#c8b87b")
const DARK:=Color("#162f3b")
const WHITE:=Color("#fffaeb")
const GOLD:=Color("#ffde8a")
var screen:=SubViewport.new()
var camera:=Camera3D.new()
var embankments:=Dikes.new()
var surface:=ShaderMaterial.new()
var picture:=TextureRect.new()
var names:=Control.new()
var show_distance_scale:=true
var mode:="follow"
var overhead:=false
var current:=NOP
var top:=0.
var _from:=NOP
var _angle_from:=0.
var travel:=0.
var duration:=0.
var moving:=false
var year:=-1.
var water:=Vector2.ZERO
var dates:Array[float]=[]
var muted:=false
var tag_rects:Array[Rect2]=[]
var label_bounds:=Rect2()
var last_size:=0.
var view_ready:=false
var diep:float
var voorst:float
signal camera_changed
func _paths(works)->bool:return embankments.setup(works)
func _land_shader()->Shader:return Ground
func _extra_scale()->float:return 1.16
func setup(base,works)->bool:
	add_child(screen)
	screen.size=VIEW
	screen.own_world_3d=true
	screen.render_target_update_mode=SubViewport.UPDATE_DISABLED
	var background:=WorldEnvironment.new()
	background.environment=Environment.new()
	background.environment.background_mode=Environment.BG_COLOR
	background.environment.background_color=SEA
	screen.add_child(background)
	screen.add_child(camera)
	camera.current=true
	camera.projection=Camera3D.PROJECTION_ORTHOGONAL
	camera.near=100.
	camera.far=235000.
	var floor_node:=MeshInstance3D.new()
	var plane:=PlaneMesh.new()
	plane.size=Vector2(160000.,160000.)
	plane.subdivide_width=624
	plane.subdivide_depth=624
	floor_node.mesh=plane
	surface.shader=_land_shader()
	surface.set_shader_parameter("class_grid",base.class_textures[1850])
	surface.set_shader_parameter("height_grid",base.height_textures[1850])
	surface.set_shader_parameter("owner_grid",works.owner_texture)
	surface.set_shader_parameter("emergence_grid",works.bed_texture)
	for pair in [["land","#b7be84"],["bank","#dac794"],["water","#477e99"],["core","#50745b"],["peat","#8b9b5b"],["emerged","#9eae61"],["mud","#b9a16c"],["unknown","#9b9b94"]]:
		surface.set_shader_parameter(pair[0],Color(pair[1]))
	floor_node.material_override=surface
	floor_node.extra_cull_margin=300.
	screen.add_child(floor_node)
	screen.add_child(embankments)
	if not _paths(works):return false
	diep=embankments.gates.XIII.date
	voorst=embankments.gates.Voorst.date
	for i in 9:dates.append(float(works.manifest.stages[i].t))
	for node in [picture,names]:
		add_child(node)
		node.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		node.mouse_filter=Control.MOUSE_FILTER_IGNORE
	picture.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	picture.texture=screen.get_texture()
	picture.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
	names.draw.connect(_captions)
	clip_contents=true
	view_ready=true
	set_process(false)
	return true

func target()->Vector3:
	if mode!="follow":return FRAMES[mode]
	if year<=1927.0:return OLD.lerp(NORTH,smoothstep(1850.,1927.,year))
	if year<=dates[5]:return NORTH.lerp(NOP,smoothstep(dates[4]+.08,1936.99,year))
	var close_in:=smoothstep(dates[5],1940.40,year)*(1.-smoothstep(voorst,dates[6],year))
	var frame:=NOP.lerp(EAST,close_in)
	frame.y=exp(lerpf(log(NOP.y),log(EAST.y),close_in))
	if close_in==1.:return EAST
	return NOP if close_in==0. else frame

func _valid_view(key:String)->bool:return key=="follow" or FRAMES.has(key)

func set_camera(key:String,above:bool,seconds:float=1.35)->void:
	if not _valid_view(key):return
	_from=current
	_angle_from=top
	mode=key
	overhead=above
	travel=0.
	duration=seconds
	moving=duration>.0001
	set_process(moving)
	if not moving:advance(0.)
	camera_changed.emit()

func advance(delta:float)->void:
	travel+=maxf(delta,0.)
	var u:=smoothstep(0.,duration,travel) if duration>.0001 else 1.
	var goal:=target()
	current=_from.lerp(goal,u)
	current.y=exp(lerpf(log(_from.y),log(goal.y),u))
	top=lerpf(_angle_from,1. if overhead else 0.,u)
	if travel>=duration:
		moving=false
		set_process(false)
		current=goal
	set_projection()

func _process(delta:float)->void:
	if moving:advance(delta)

func set_date(value:float,progress:Vector2)->void:
	year=value
	water=progress
	surface.set_shader_parameter("dry_progress",water)
	if not moving:current=target()
	set_projection()

func _position_camera(pitch:float)->void:
	camera.rotation=Vector3(-pitch,0.,0.)
	camera.position=Vector3(current.x,0,current.z)+camera.basis.z*110000.

func set_projection()->void:
	var inclination:=lerpf(29.,50.4,smoothstep(4050.,22000.,current.y))
	var pitch:=lerpf(deg_to_rad(inclination),PI*.5,top)
	camera.size=current.y*lerpf(1.,_extra_scale(),top)
	_position_camera(pitch)
	embankments.show_at(year,camera.size*.011)
	last_size=camera.size
	screen.render_target_update_mode=SubViewport.UPDATE_ONCE
	names.queue_redraw()

func sleep()->void:
	moving=false
	set_process(false)
	screen.render_target_update_mode=SubViewport.UPDATE_DISABLED

func project(p:Vector3)->Vector2:
	return camera.unproject_position(p)*size/Vector2(VIEW)

func _tag(text:String,v:Vector3,offset:Vector2,point:bool=true,accent:bool=false,pt:int=16)->void:
	var p:=project(v)
	var font:=ThemeDB.fallback_font
	var w:=ceilf(font.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,pt).x)+10.
	var where:=(p+offset).round()
	var rect:=Rect2(where-Vector2(w*.5,13.),Vector2(w,26.))
	var safe:=Rect2(7,55,size.x-14,size.y-112)
	if label_bounds.has_area():safe=safe.intersection(label_bounds)
	if not safe.encloses(rect) or not Rect2(Vector2.ZERO,size).has_point(p):return
	for used in tag_rects:
		if rect.grow(2).intersects(used):return
	tag_rects.append(rect)
	var tint:=GOLD if accent else WHITE
	if point:
		names.draw_circle(p,4.1,DARK,true,-1.,true)
		names.draw_circle(p,2.4,tint,true,-1.,true)
	var pen:=rect.position+Vector2(0,18)
	names.draw_string_outline(font,pen,text,HORIZONTAL_ALIGNMENT_CENTER,w,pt,4,Color("#1a3442e6"))
	names.draw_string(font,pen,text,HORIZONTAL_ALIGNMENT_CENTER,w,pt,tint)

func _gate(where:Vector3,closed:bool)->void:
	var p:=project(where)
	if not Rect2(10,55,size.x-20,size.y-112).has_point(p):return
	names.draw_arc(p,9.,0.,TAU,32,DARK,4.,true)
	names.draw_arc(p,9.,0.,TAU,32,GOLD if closed else WHITE,2.,true)

# Map labels follow the lens. The distance ruler and attribution stay
# in logical screen points, pinned to the lower corners of the visible map.
func fixed_overlay()->Transform2D:
	if scale==Vector2.ONE:return Transform2D.IDENTITY
	return names.get_transform().scaled(scale).affine_inverse()

func _captions()->void:
	if not view_ready:return
	tag_rects.clear()
	if not muted:
		_tag("Urk",Vector3(256,150,-128),Vector2(-56.,-24.) if current.y<9500 else Vector2(-28.,1.),true,false,18)
		_tag("Lemmer",Vector3(8192,20,-20480),Vector2(47.,-3.))
		_tag("Schokland",Vector3(12416,24,2176),Vector2(55.,-6.))
		_tag("Kuinre",Vector3(16900,24,-14100),Vector2(40.,-8.))
		_tag("Den Oever",Vector3(-37340,24,-29977),Vector2(-56.,-6.))
		_tag("Friesland",Vector3(3800,24,-35200),Vector2.ZERO,false,false,17)
		_tag("Wieringermeer",Vector3(-41200,24,-21100),Vector2.ZERO,false,year>=dates[3],15)
		if year>=1927.1:
			_tag("Afsluitdijk",Vector3(-26910,0,-39850),Vector2(-64.,-19.),false,true,17)
		if current.x>15700. and current.y<18000.:
			var spot:=embankments.gates
			_tag("Ramspol",Vector3(16200,0,5710),Vector2(-19.,22.),false,false,16)
			_tag("Kadoelen",Vector3(26950,0,150),Vector2(45.,-8.),true,false,16)
			_tag("Vollenhove",Vector3(25050,0,-3320),Vector2(52.,3.),true,false,15)
			_tag("De Voorst",spot.Voorst.point,Vector2(-72.,-25.),false,year>=voorst and year<dates[6],16)
			_tag("Zwolsche Diep",spot.XIII.point,Vector2(66.,21.),false,year>=diep and year<voorst,15)
			if year>=dates[5] and year<dates[6]:
				_gate(spot.Voorst.point,year>=voorst)
				_gate(spot.XIII.point,year>=diep)
		elif year>=1937. and current.y<39000.:
			_tag("Ramspol",Vector3(16200,0,5710),Vector2(37.,17.),false,false,14)
			_tag("Kadoelen",Vector3(26950,0,150),Vector2(46.,-4.),true,false,14)
		if year>=dates[8]:
			_tag("Noordoostpolder",Vector3(12100,0,-7360),Vector2.ZERO,false,false,20)
		elif year>=dates[6]:
			_tag("Gemaal Buma",Vector3(7986,24,-20060),Vector2(72.,21.),false,year>=dates[7],15)
		if year>=dates[5] and year<dates[6]:
			_tag("Dijk dicht",embankments.point_at("urk_lemmer",.387),Vector2(57.,0.),true,true)
		if year>=dates[6] and year<dates[7]:
			_tag("Laatste sluitgat",embankments.point_at("nop_south",.60),Vector2(-38.,-23.),true,true,15)
	for point in embankments.tips:
		var p:=project(point)
		names.draw_circle(p,5.6,Color("#542e20ce"),true,-1.,true)
		names.draw_circle(p,4.,Color("#ffca65"),true,-1.,true)
		names.draw_circle(p,2.,Color("#fff6d5"),true,-1.,true)
	if not show_distance_scale:return
	# Scale is a rounded indication of map distance. Horizontal projection
	# stays orthogonal when the ground tilts.
	var unit:=1 if current.y<5000 else 2 if current.y<14000 else (5 if current.y<39000 else 10)
	var meters:=100 if current.y<650. else (200 if current.y<2000. else unit*1000)
	# The scale must fit before the scrubber during a continuous zoom.
	var pixels:=size.y/camera.size
	var y:=size.y-24.
	if scale!=Vector2.ONE:
		names.draw_set_transform_matrix(fixed_overlay())
		pixels=size.y*scale.y/screen.get_camera_3d().size
		y=size.y*scale.y-70. # Leave Haven and Wegen free.
	while float(meters)*pixels>174.:
		meters=1000 if meters==2000 else (500 if meters==1000 else meters/2)
	var x:=float(meters)*pixels
	names.draw_line(Vector2(24,y),Vector2(24+x,y),WHITE,2.,true)
	for left in [24.,24.+x]:names.draw_line(Vector2(left,y-5),Vector2(left,y+2),WHITE,2.,true)
	var lab:="%d m"%meters if meters<1000 else "%d km"%int(meters/1000)
	names.draw_string_outline(ThemeDB.fallback_font,Vector2(23,y-9),lab,HORIZONTAL_ALIGNMENT_LEFT,-1,14,3,DARK)
	names.draw_string(ThemeDB.fallback_font,Vector2(23,y-9),lab,HORIZONTAL_ALIGNMENT_LEFT,-1,14,WHITE)
	if scale!=Vector2.ONE:names.draw_set_transform_matrix(Transform2D.IDENTITY)
