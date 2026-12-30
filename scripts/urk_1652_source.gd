extends Node3D
## Published RCE geography in RD metres, displayed on a flat 3D source surface.
## The source contains landscape classes, NOT measured elevation or church sites.
const DATA:="res://data_urk_1652/"
const COMPARISON:="res://data_urk_1652_1850/"
const W:=3.3 # 1 world unit = 1000 m
const H:=2.4
const WATER:=Color("#477e99")
const INK:=Color("#fff5d8")
var camera:Camera3D
var surface:MeshInstance3D
var manifest:Dictionary
var ready_ok:=false
var comparison_ready:=false
var comparison_manifest:Dictionary
var textures:Dictionary={}
var pair_texture:Texture2D
var variant:="1652"

func configure()->void:
	manifest=JSON.parse_string(FileAccess.get_file_as_string(DATA+"manifest.json"))
	var texture:=load(DATA+"landscape.png") as Texture2D
	if texture==null or manifest.is_empty():return
	textures["1652"]=texture
	comparison_manifest=JSON.parse_string(FileAccess.get_file_as_string(COMPARISON+"manifest.json"))
	textures["1850"]=load(COMPARISON+"1850.png") as Texture2D
	textures["difference"]=load(COMPARISON+"difference.png") as Texture2D
	pair_texture=load(COMPARISON+"pair.png") as Texture2D
	comparison_ready=not comparison_manifest.is_empty() and textures["1850"]!=null and textures["difference"]!=null and pair_texture!=null
	if comparison_ready:
		comparison_ready=comparison_manifest.extent_rd==manifest.extent_rd and comparison_manifest.crs==manifest.crs
	var env:=WorldEnvironment.new()
	var environment:=Environment.new()
	environment.background_mode=Environment.BG_COLOR
	environment.background_color=WATER
	env.environment=environment
	add_child(env)
	surface=MeshInstance3D.new()
	surface.name="PublishedLandscapeClasses"
	var mesh:=PlaneMesh.new()
	mesh.size=Vector2(W,H)
	surface.mesh=mesh
	var mat:=StandardMaterial3D.new()
	mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_texture=texture
	mat.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
	mat.cull_mode=BaseMaterial3D.CULL_DISABLED
	surface.material_override=mat
	add_child(surface)
	# Scale marker: 0.5 scene units = 500 metres in the RD source plane.
	# Orthographic oblique view has foreshortening N-S; bar is E-W.
	bar(Vector3(-1.32,.006,.98),Vector3(-.82,.006,.98),.016)
	bar(Vector3(-1.32,.006,.95),Vector3(-1.32,.006,1.01),.012)
	bar(Vector3(-.82,.006,.95),Vector3(-.82,.006,1.01),.012)
	label_at("500 m",Vector3(-1.07,.06,1.06))
	# North is negative Z (increasing RD northing).
	bar(Vector3(1.34,.007,-.72),Vector3(1.34,.007,-1.02),.013)
	bar(Vector3(1.34,.007,-1.02),Vector3(1.27,.007,-.92),.013)
	bar(Vector3(1.34,.007,-1.02),Vector3(1.41,.007,-.92),.013)
	label_at("N",Vector3(1.34,.07,-1.12))
	camera=Camera3D.new()
	camera.projection=Camera3D.PROJECTION_ORTHOGONAL
	camera.size=2.2
	camera.near=.01
	camera.far=30
	add_child(camera)
	camera.position=Vector3(0,5.6,3.8)
	camera.look_at(Vector3.ZERO,Vector3.UP)
	camera.current=true
	ready_ok=true

# Neither the plane, camera, scale bar nor world position changes between
# registered source textures. Paired north-up comparison is a separate texture.
func set_variant(value:String)->bool:
	if not textures.has(value) or textures[value]==null:return false
	if value!="1652" and not comparison_ready:return false
	var mat:=surface.material_override as StandardMaterial3D
	mat.albedo_texture=textures[value]
	variant=value
	return true

func bar(a:Vector3,b:Vector3,width:float)->void:
	var line:=MeshInstance3D.new()
	var mesh:=BoxMesh.new()
	mesh.size=Vector3(width,.004,(b-a).length())
	line.mesh=mesh
	var mat:=StandardMaterial3D.new()
	mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color=INK
	line.material_override=mat
	add_child(line)
	line.position=(a+b)*.5
	line.look_at(b,Vector3.UP)

func label_at(value:String,p:Vector3)->void:
	var l:=Label3D.new()
	l.text=value
	l.font_size=42
	l.pixel_size=.0024
	l.outline_size=8
	l.modulate=INK
	l.outline_modulate=Color("#243945")
	l.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	l.no_depth_test=true
	add_child(l)
	l.position=p
