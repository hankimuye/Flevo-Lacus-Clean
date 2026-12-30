extends Node3D
## Same stitched coordinates and source-date fields throughout the early timeline.
const ROOT := "res://data_integrated/"
const START := -8999
const END := -249
const ZOOM_START := -499
const WIDE := 55500.0
const LOCAL := 5000.0
const EDGE := 59904.0
const YEARS := [-8999,-5499,-3849,-2749,-1499,-499,-249]
var manifest:Dictionary
var material:=ShaderMaterial.new()
var surface:=MeshInstance3D.new()
var water:=MeshInstance3D.new()
var fields:Array[ImageTexture]=[]
var colours:Array[ImageTexture]=[]
var interval_index:=-1
var fraction:=0.0
var selected_year:=START
var ready_ok:=false

func _read(spec:Dictionary,bytes:int)->PackedByteArray:
	var p:=ROOT+str(spec.name)
	var data:=FileAccess.get_file_as_bytes(p)
	if data.size()!=bytes or int(spec.bytes)!=bytes or FileAccess.get_sha256(p)!=str(spec.sha256):
		push_error("Invalid integrated terrain buffer: "+p)
		return PackedByteArray()
	return data

func configure(water_material:Material)->bool:
	var m=JSON.parse_string(FileAccess.get_file_as_string(ROOT+"manifest.json"))
	if not m is Dictionary or m.get("format")!="flevo-lacus-integrated-v1" or m.anchors.size()!=YEARS.size() or float(m.edge)!=EDGE:
		push_error("Invalid integrated terrain manifest")
		return false
	if FileAccess.get_sha256("res://data_historical/manifest.json")!=str(m.historical_manifest_sha256) or FileAccess.get_sha256("res://data_holocene/manifest.json")!=str(m.regional_manifest_sha256):
		push_error("Integrated source manifest mismatch")
		return false
	manifest=m
	var n:=int(m.vertices)
	var w:=int(m.width)
	var h:=int(m.height)
	if w!=1024 or h<=0 or n<=0 or n>w*h:return false
	var p:=_read(m.topology.position,n*12)
	var i:=_read(m.topology.index,int(m.triangles)*12)
	if p.is_empty() or i.is_empty():return false
	var uv:=PackedVector2Array()
	uv.resize(n)
	for j in range(n):
		@warning_ignore("integer_division")
		uv[j]=Vector2((float(j%w)+0.5)/w,(float(j/w)+0.5)/h)
	var normals:=PackedVector3Array()
	normals.resize(n)
	normals.fill(Vector3.UP)
	var arrays:=[]
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX]=p.to_vector3_array()
	arrays[Mesh.ARRAY_NORMAL]=normals
	arrays[Mesh.ARRAY_TEX_UV]=uv
	arrays[Mesh.ARRAY_INDEX]=i.to_int32_array()
	var mesh:=ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	surface.mesh=mesh
	surface.custom_aabb=AABB(Vector3(-EDGE,-8,-EDGE),Vector3(EDGE*2,16,EDGE*2))
	material.shader=preload("res://shaders/integrated_early.gdshader")
	surface.material_override=material
	add_child(surface)
	for j in range(YEARS.size()):
		var a:Dictionary=m.anchors[j]
		if int(a.year)!=YEARS[j] or FileAccess.get_sha256("res://data_holocene/source/%d.npy"%int(a.source_epoch))!=str(a.source_sha256):return false
		var f:=_read(a.data,w*h*16)
		var c:=_read(a.color,w*h*4)
		if f.is_empty() or c.is_empty():return false
		fields.append(ImageTexture.create_from_image(Image.create_from_data(w,h,false,Image.FORMAT_RGBAF,f)))
		colours.append(ImageTexture.create_from_image(Image.create_from_data(w,h,false,Image.FORMAT_RGBA8,c)))
	var plane:=PlaneMesh.new()
	plane.size=Vector2(EDGE*2,EDGE*2)
	water.mesh=plane
	water.material_override=water_material
	add_child(water)
	ready_ok=true
	select_year(START)
	return true

func select_year(t:int)->void:
	selected_year=clampi(t,START,END)
	var k:=0
	while k<YEARS.size()-2 and selected_year>=YEARS[k+1]:k+=1
	if k!=interval_index:
		material.set_shader_parameter("field_a",fields[k])
		material.set_shader_parameter("field_b",fields[k+1])
		material.set_shader_parameter("colour_a",colours[k])
		material.set_shader_parameter("colour_b",colours[k+1])
		interval_index=k
	fraction=float(selected_year-YEARS[k])/float(YEARS[k+1]-YEARS[k])
	material.set_shader_parameter("fraction",fraction)

static func authored_radius(year:float)->float:
	var t:=clampf((year-ZOOM_START)/float(END-ZOOM_START),0.0,1.0)
	var s:=t*t*(3.0-2.0*t)
	return exp(lerpf(log(WIDE),log(LOCAL),s))
