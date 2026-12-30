extends RefCounted
## Low-poly map solids batched by moving part. X follows the road, Y is up.
## All visible faces, including the underside of each moving leaf, have colour.
var _points:=PackedVector3Array()
var _colours:=PackedColorArray()
var _faces:=PackedInt32Array()
var material:=StandardMaterial3D.new()

func _init()->void:
	material.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	material.vertex_color_use_as_albedo=true
	material.vertex_color_is_srgb=true
	material.cull_mode=BaseMaterial3D.CULL_DISABLED

func _quad(a:Vector3,b:Vector3,c:Vector3,d:Vector3,tint:Color)->void:
	var i:=_points.size()
	_points.append_array(PackedVector3Array([a,b,c,d]))
	_colours.append_array(PackedColorArray([tint,tint,tint,tint]))
	_faces.append_array(PackedInt32Array([i,i+1,i+2,i,i+2,i+3]))

func beam(x:float,end:float,z:float,width:float,b0:float,t0:float,b1:float,t1:float,c:Color,base:float=0.)->void:
	var u:=width*.5
	var v:=base*.5 if base>0. else u
	var a:=Vector3(x,t0,z-u)
	var b:=Vector3(end,t1,z-u)
	var d:=Vector3(x,t0,z+u)
	var e:=Vector3(end,t1,z+u)
	var f:=Vector3(x,b0,z-v)
	var g:=Vector3(end,b1,z-v)
	var h:=Vector3(x,b0,z+v)
	var k:=Vector3(end,b1,z+v)
	_quad(a,b,e,d,c)
	_quad(f,g,k,h,c.darkened(.56))
	_quad(a,b,g,f,c.darkened(.23))
	_quad(d,e,k,h,c.darkened(.37))
	_quad(a,d,h,f,c.darkened(.14))
	_quad(b,e,k,g,c.darkened(.45))

func box(x:float,y:float,z:float,l:float,h:float,w:float,c:Color)->void:
	beam(x,x+l,z,w,y,y+h,y,y+h,c)

func commit(parent:Node3D,title:String,offset:=Vector3.ZERO)->MeshInstance3D:
	var arrays:=[]
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX]=_points
	arrays[Mesh.ARRAY_COLOR]=_colours
	arrays[Mesh.ARRAY_INDEX]=_faces
	var mesh:=ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	var part:=MeshInstance3D.new()
	part.name=title
	part.mesh=mesh
	part.material_override=material
	part.position=offset
	parent.add_child(part,true)
	_points.clear()
	_colours.clear()
	_faces.clear()
	return part
