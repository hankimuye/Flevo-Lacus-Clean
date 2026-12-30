extends Node3D
## Horizontal dimensions come from the identical RD source crops.
## Elevations in the shader are exaggerated illustration units throughout.
const DATA:="res://data_local_04X/"
const COAST=preload("res://scripts/registered_urk_04X.gdshader")
const NX:=330
const NZ:=240
var camera:=Camera3D.new()
var paint:=ShaderMaterial.new()
var mesh_node:=MeshInstance3D.new()
var phase:=0.
var line:=1652
var images:Array[ImageTexture]=[]

func configure()->bool:
	var info=JSON.parse_string(FileAccess.get_file_as_string(DATA+"manifest.json"))
	if not info is Dictionary or info.get("format")!="flevo-lacus-local-04X-v1":return false
	var grid:Dictionary=info.grid
	if grid.nx!=NX or grid.nz!=NZ or grid.x0!=-1645 or grid.z0!=-1195 or grid.step!=10 or grid.crs!="EPSG:28992":return false
	if grid.centre_rd!=[169650.,520000.] or info.frames.size()!=2:return false
	for i in 2:
		var record:Dictionary=info.frames[i]
		var y:int=[1652,1850][i]
		var path:=DATA+str(y)+".rgbf"
		var original:String=["data_urk_1652/classes.bin","data_urk_1652_1850/1850_classes.bin"][i]
		if record.year!=y or record.source_file!=original or FileAccess.get_sha256("res://"+original)!=record.source_sha256:return false
		var raw:=FileAccess.get_file_as_bytes(path)
		if raw.size()!=NX*NZ*12 or FileAccess.get_sha256(path)!=record.sha256:return false
		var img:=Image.create_from_data(NX,NZ,false,Image.FORMAT_RGBF,raw)
		if img==null:return false
		images.append(ImageTexture.create_from_image(img))
	paint.shader=COAST
	paint.set_shader_parameter("koel",images[0])
	paint.set_shader_parameter("atlas",images[1])
	paint.set_shader_parameter("sea",Color("#477e99"))
	paint.set_shader_parameter("grass",Color("#77975c"))
	paint.set_shader_parameter("mud",Color("#81aa9f"))
	paint.set_shader_parameter("marsh",Color("#bea867"))
	paint.set_shader_parameter("edge",Color("#d6c48c"))
	paint.set_shader_parameter("loam",Color("#af7953"))
	paint.set_shader_parameter("ink",Color("#233940"))
	paint.set_shader_parameter("gold",Color("#ffe397"))
	var world:=WorldEnvironment.new()
	world.environment=Environment.new()
	world.environment.background_mode=Environment.BG_COLOR
	world.environment.background_color=Color("#477e99")
	add_child(world)
	add_child(camera)
	camera.projection=Camera3D.PROJECTION_ORTHOGONAL
	camera.near=10.
	camera.far=80000.
	camera.current=true
	# Vertices coincide with sample centres. The node stays fixed when
	# the time or direction changes. Only shader parameters change.
	var plane:=PlaneMesh.new()
	plane.size=Vector2(3290,2390)
	plane.subdivide_width=NX-2
	plane.subdivide_depth=NZ-2
	mesh_node.mesh=plane
	mesh_node.extra_cull_margin=300.
	mesh_node.material_override=paint
	add_child(mesh_node)
	set_reference(1652)
	return true

func set_reference(value:int)->void:
	if value not in [0,1652,1850]:return
	line=value
	paint.set_shader_parameter("reference",line)

func set_date(value:float)->void:
	# The 1652 compilation relies on Koel 1668 for Urk. We attach this
	# whole map at the 1668 handover and never backdate it to the church.
	phase=clampf((value-1668.)/182.,0.,1.)
	paint.set_shader_parameter("phase",phase)

func project_frame(depth:float,top:float,spin:float)->void:
	var pitch:=lerpf(lerpf(deg_to_rad(38.5),PI*.5,top),deg_to_rad(20.96),spin)
	var focus:=Vector3(80.,38.*(1.-top),247.).lerp(Vector3(-60.,45.,297.),spin)
	camera.rotation=Vector3(-pitch,deg_to_rad(-47.35)*spin,0.)
	camera.position=focus+camera.basis.z*32000.
	camera.size=lerpf(lerpf(1490.,1740.,top),1230.,spin)*exp(3.02*(1.-depth))
	paint.set_shader_parameter("key_alpha",smoothstep(.68,.92,depth))
