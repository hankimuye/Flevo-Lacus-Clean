extends MeshInstance3D
## The survey inventory is shown together only at the modern stop.
## It is registered to the final terrain before import. No growth animation.
const ROOT:="res://data_urban_05J/"
const Paint=preload("res://scripts/urban_05J.gdshader")
var count:=0
var amount:=0.
var paint:=ShaderMaterial.new()
var manifest:Dictionary={}

func _init()->void:
	name="UrkGebouwen"
	hide()

func _bytes(file:String)->PackedByteArray:
	var entry:Dictionary=manifest.get("files",{}).get(file,{})
	if not entry.has("sha256") or FileAccess.get_sha256(ROOT+file)!=entry.sha256:
		return PackedByteArray()
	return FileAccess.get_file_as_bytes(ROOT+file)

func setup()->bool:
	if mesh!=null:return true
	var spec=JSON.parse_string(FileAccess.get_file_as_string(ROOT+"manifest.json"))
	if not spec is Dictionary or spec.get("format")!="flevo-urban-05J-v1":return false
	if spec.get("terrain_sha256")!=FileAccess.get_sha256("res://data_terrain_05J/modern.rgf"):return false
	manifest=spec
	var rows:=int(spec.vertices)
	var values:=_bytes("vertices.f32").to_float32_array()
	var indices:=_bytes("indices.i32").to_int32_array()
	if rows<=0 or values.size()!=5*rows or indices.size()!=3*int(spec.triangles) or indices.is_empty():return false
	var positions:=PackedVector3Array()
	var palette:=PackedVector2Array()
	positions.resize(rows)
	palette.resize(rows)
	for i in rows:
		var k:=5*i
		positions[i]=Vector3(values[k],values[k+1],values[k+2])
		palette[i]=Vector2(values[k+3],values[k+4])
	var arrays:=[]
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX]=positions
	arrays[Mesh.ARRAY_TEX_UV]=palette
	arrays[Mesh.ARRAY_INDEX]=indices
	var batch:=ArrayMesh.new()
	batch.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	if batch.get_surface_count()!=1:return false
	mesh=batch
	count=int(spec.placed)
	paint.shader=Paint
	material_override=paint
	cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	present(0.)
	return true

func present(value:float)->void:
	amount=clampf(value,0.,1.) if count>0 and is_finite(value) else 0.
	visible=amount>0.
	paint.set_shader_parameter("opacity",amount)
