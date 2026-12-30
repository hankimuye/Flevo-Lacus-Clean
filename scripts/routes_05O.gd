extends Node3D
const DIR:="res://data_routes_05O/"
const Forest=preload("res://scripts/bos_05O.gdshader")
var wood:=ShaderMaterial.new()
var texture:ImageTexture
var previous:Texture2D
var active:=false
var segments:Array=[]
var population:=0
var lod:=0.
var years:=PackedFloat32Array()

func _ring(mesh:SurfaceTool,lower:float,r0:float,upper:float,r1:float,trunk:bool=false)->void:
	for i in 6:
		var p:=Vector2.from_angle(i*TAU/6.)
		var q:=Vector2.from_angle((i+1)*TAU/6.)
		var shade:=clampf(.787-.18*p.x-.068*p.y+.074*upper,.5,1.)
		mesh.set_uv(Vector2(shade,0. if trunk else 1.))
		var a:=Vector3(p.x*r0,lower,p.y*r0)
		var b:=Vector3(q.x*r0,lower,q.y*r0)
		var c:=Vector3(p.x*r1,upper,p.y*r1)
		mesh.add_vertex(a)
		mesh.add_vertex(b)
		mesh.add_vertex(c)
		if r1>0.:
			mesh.add_vertex(c)
			mesh.add_vertex(b)
			mesh.add_vertex(Vector3(q.x*r1,upper,q.y*r1))

func _crown(needle:bool)->ArrayMesh:
	var m:=SurfaceTool.new()
	m.begin(Mesh.PRIMITIVE_TRIANGLES)
	_ring(m,-.52,.102,.45,.08,true)
	if needle:
		_ring(m,.23,.88,.86,0.)
		_ring(m,.49,.72,1.16,0.)
	else:
		_ring(m,.19,.49,.47,1.)
		_ring(m,.47,1.,.84,.64)
		_ring(m,.84,.64,1.,0.)
	return m.commit()

func _grove(points:PackedFloat32Array,needle:bool)->void:
	var group:=MultiMesh.new()
	group.transform_format=MultiMesh.TRANSFORM_3D
	group.use_custom_data=true
	group.mesh=_crown(needle)
	var rows:=PackedInt32Array()
	for i in population:
		var kind:=int(points[i*8+5])
		if (kind==3 or (kind==2 and i%2==0))==needle:rows.append(i)
	group.instance_count=rows.size()
	for n in rows.size():
		var j:=8*rows[n]
		var height:=points[j+3]
		var radius:=points[j+2]
		var basis:=Basis(Vector3.UP,points[j+7]).scaled(Vector3(radius,height,radius))
		var origin:=Vector3(points[j],0.,points[j+1])
		group.set_instance_transform(n,Transform3D(basis,origin))
		group.set_instance_custom_data(n,Color(points[j+4]-1954.,(points[j+5]-1.)*.5,points[j+6],height))
	var trees:=MultiMeshInstance3D.new()
	trees.name="Naaldbomen" if needle else "Loofbomen"
	trees.multimesh=group
	trees.extra_cull_margin=96.
	trees.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	trees.material_override=wood
	add_child(trees)

func setup(survey:Texture2D)->bool:
	name="Urkerbos"
	hide()
	var spec=JSON.parse_string(FileAccess.get_file_as_string(DIR+"manifest.json"))
	if not spec is Dictionary or spec.get("format")!="flevo-routes-05O":return false
	for k in ["network.json","trees.f32","map.rgba32"]:
		if FileAccess.get_sha256(DIR+k)!=spec.files.get(k,""):return false
	var packed:=FileAccess.get_file_as_bytes(DIR+"map.rgba32")
	if packed.size()!=512*608*16:return false
	texture=ImageTexture.create_from_image(Image.create_from_data(512,608,false,Image.FORMAT_RGBAF,packed))
	segments=JSON.parse_string(FileAccess.get_file_as_string(DIR+"network.json")).segments
	var points:=FileAccess.get_file_as_bytes(DIR+"trees.f32").to_float32_array()
	population=int(spec.trees)
	if points.size()!=8*population or population<=0:return false
	for i in population:years.append(points[8*i+4])
	years.sort()
	wood.shader=Forest
	wood.set_shader_parameter("surveyed",survey)
	_grove(points,false)
	_grove(points,true)
	return true

func clear_view(material:ShaderMaterial)->void:
	hide()
	lod=0.
	if not active:return
	material.set_shader_parameter("route_year",0.)
	if material.get_shader_parameter("front_clock")==texture:
		material.set_shader_parameter("front_clock",previous)
	previous=null
	active=false

func show_time(material:ShaderMaterial,t:float,span:float,now:float,forest_enabled:bool=true)->void:
	if t<1946.:
		clear_view(material)
		return
	if not active:
		previous=material.get_shader_parameter("front_clock")
		active=true
	if material.get_shader_parameter("front_clock")!=texture:
		material.set_shader_parameter("front_clock",texture)
	material.set_shader_parameter("route_year",t)
	material.set_shader_parameter("route_span",span)
	lod=1.-smoothstep(3550.,7350.,span)
	visible=forest_enabled and lod>.001 and t>=1954.
	if visible:
		wood.set_shader_parameter("season",t-1954.)
		wood.set_shader_parameter("latest",now)
		wood.set_shader_parameter("lod",lod)
