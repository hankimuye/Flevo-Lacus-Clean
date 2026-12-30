extends Node3D
## POC-04C. Schematic staged reclamation, never surveyed dry-fall.
const ROOT := "res://data_regional_engineering/"
const MapShader=preload("res://shaders/regional_engineering_04C.gdshader")
const SIDE:=2501
var manifest:Dictionary
var stage_by_id:Dictionary={}
var dike_nodes:Dictionary={}
var owner_texture:ImageTexture
var bed_texture:ImageTexture
var material:ShaderMaterial
var dike_material:StandardMaterial3D
var base_surface
var source_material:ShaderMaterial
var ready_ok:=false
var active_dikes:Array[String]=[]
var fractions:=Vector4.ZERO
var current_t:=1850.0
var current_pos:=0.0
var modern_reference:=false
var symbol_width:=400.0

func _read_field(spec:Dictionary,expected:int)->PackedByteArray:
	var path:=ROOT+str(spec.name)
	if int(spec.bytes)!=expected or FileAccess.get_sha256(path)!=str(spec.sha256):return PackedByteArray()
	var raw:=FileAccess.get_file_as_bytes(path)
	return raw if raw.size()==expected else PackedByteArray()

func configure(surface)->bool:
	var m=JSON.parse_string(FileAccess.get_file_as_string(ROOT+"manifest.json"))
	if not m is Dictionary or m.get("format")!="flevo-lacus-regional-engineering-v1" or int(m.nodes)!=SIDE or int(m.pitch_m)!=64 or m.polders.size()!=4 or m.dikes.size()!=10 or m.stages.size()!=18:return false
	for path in m.dependencies:
		if FileAccess.get_sha256("res://"+str(path))!=str(m.dependencies[path]):return false
	var owners:=_read_field(m.owner,SIDE*SIDE)
	var beds:=_read_field(m.bed,SIDE*SIDE*4)
	if owners.is_empty() or beds.is_empty():return false
	for p in m.polders:
		if owners.count(int(p.owner))!=int(p.eligible_count):return false
	var oi:=Image.create_from_data(SIDE,SIDE,false,Image.FORMAT_R8,owners)
	var bi:=Image.create_from_data(SIDE,SIDE,false,Image.FORMAT_RF,beds)
	if oi.is_empty() or bi.is_empty():return false
	owner_texture=ImageTexture.create_from_image(oi)
	bed_texture=ImageTexture.create_from_image(bi)
	manifest=m
	base_surface=surface
	source_material=surface.map_material
	material=ShaderMaterial.new()
	material.shader=MapShader
	for key in ["land","coast","upland","water","unknown"]:
		material.set_shader_parameter(key+"_color",Color(str(surface.manifest.palette[key])))
	material.set_shader_parameter("owner_grid",owner_texture)
	material.set_shader_parameter("emergence_grid",bed_texture)
	material.set_shader_parameter("class_grid",surface.class_textures[1850])
	material.set_shader_parameter("height_grid",surface.height_textures[1850])
	var previous:=-INF
	for st in m.stages:
		if float(st.t)<=previous or stage_by_id.has(st.id):return false
		previous=float(st.t)
		stage_by_id[st.id]=st
	dike_material=StandardMaterial3D.new()
	dike_material.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	dike_material.cull_mode=BaseMaterial3D.CULL_DISABLED
	dike_material.albedo_color=Color("#b66c43")
	dike_material.no_depth_test=true
	dike_material.render_priority=1
	for d in m.dikes:
		if not stage_by_id.has(d.activation) or dike_nodes.has(d.id) or d.vertices_xz_m.size()<2:return false
		var node:=MeshInstance3D.new()
		node.name=str(d.id)
		node.material_override=dike_material
		add_child(node)
		dike_nodes[d.id]=node
	ready_ok=true
	set_symbol_width(400.0)
	return select_position(0.0)

func fraction_for(t:float,d:Dictionary)->float:
	var amount:=clampf((t-float(d.start))/(float(d.end)-float(d.start)),0.0,1.0)
	if d.has("flood") and t>=float(d.flood):
		amount=clampf((t-float(d.redrain))/(float(d.restored)-float(d.redrain)),0.0,1.0)
	return amount

func stage_index(id:String)->int:
	for i in range(manifest.stages.size()):
		if manifest.stages[i].id==id:return i
	return -1

func select_position(pos:float)->bool:
	if not ready_ok or not is_finite(pos) or pos<0.0 or pos>float(manifest.stages.size()-1):return false
	current_pos=pos
	var left:=mini(floori(pos),manifest.stages.size()-1)
	var right:=mini(left+1,manifest.stages.size()-1)
	current_t=lerpf(float(manifest.stages[left].t),float(manifest.stages[right].t),pos-float(left))
	modern_reference=left==manifest.stages.size()-1
	fractions=Vector4.ZERO
	for i in range(4):fractions[i]=fraction_for(current_t,manifest.drainage[i])
	active_dikes.clear()
	for d in manifest.dikes:
		var node:MeshInstance3D=dike_nodes[d.id]
		node.visible=not modern_reference and current_t>=float(stage_by_id[d.activation].t)
		if node.visible:active_dikes.append(str(d.id))
	if modern_reference:
		# Independent source reference: never double-render trial engineering.
		base_surface.select_year(2000)
		base_surface.mesh_node.material_override=source_material
	else:
		base_surface.select_year(1850)
		base_surface.mesh_node.material_override=material
		material.set_shader_parameter("dry_progress",fractions)
	return true

func set_symbol_width(width:float)->void:
	if not ready_ok:return
	symbol_width=clampf(width,60.0,600.0)
	for d in manifest.dikes:
		var st:=SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		var points:Array=d.vertices_xz_m
		for i in range(points.size()-1):
			var a:=Vector2(float(points[i][0]),float(points[i][1]))
			var b:=Vector2(float(points[i+1][0]),float(points[i+1][1]))
			if a.distance_squared_to(b)<.00001:continue
			var off:Vector2=(b-a).orthogonal().normalized()*symbol_width*.5
			for v in [a-off,a+off,b+off,a-off,b+off,b-off]:
				st.add_vertex(Vector3(v.x,20.0,v.y))
		dike_nodes[d.id].mesh=st.commit()
