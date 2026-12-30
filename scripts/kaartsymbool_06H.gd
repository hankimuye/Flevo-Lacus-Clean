extends Node3D
## Grounded cartographic objects with a common local slope, contact
## shadow and support check. The input mesh retains its native scale.
const Ecology=preload("res://scripts/ecology_06C.gd")
const Grove=preload("res://scripts/grove_mesh_06C.gd")

class Piece:
	var site:Ecology.Site
	var direction:Basis
	var renderer:MeshInstance3D
	var shadow:MeshInstance3D
	var samples:=PackedVector2Array()
	var unit:float

func _piece(model:ArrayMesh)->MeshInstance3D:
	var piece:=MeshInstance3D.new()
	piece.mesh=model
	piece.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(piece)
	piece.hide()
	return piece

static func _patch(s:Grove.Shape,center:Vector3,x:Vector3,z:Vector3,alpha:float)->void:
	var clear:=Color("2b1d1600")
	for i in 16:
		var a:=TAU*i/16.
		var b:=TAU*(i+1)/16.
		s.points.append_array([center,center+x*cos(a)+z*sin(a),center+x*cos(b)+z*sin(b)])
		s.colours.append_array([Color("#241b14",alpha),clear,clear])

func _make_piece(model:ArrayMesh,p:Vector2,turn:float,unit:float)->Piece:
	var item:=Piece.new()
	item.site=Ecology.site_at(p)
	item.unit=unit
	item.direction=Basis(Vector3.UP,turn)
	item.renderer=_piece(model)
	var box:=model.get_aabb()
	var x:=item.direction.x*box.size.x
	var z:=item.direction.z*box.size.z
	var fall:=Vector3(.55,0.,.45)*box.size.y
	var shade:=Grove.Shape.new()
	_patch(shade,Vector3.ZERO,x*.72,z*.72,.76)
	_patch(shade,fall*.55,x*.68+fall*.33*signf(x.dot(fall)),z*.7+fall*.28*signf(z.dot(fall)),.57)
	item.shadow=_piece(shade.finish(true))
	# Test oriented corners, edge midpoints and centre at full display scale.
	for i in range(-1,2):
		for j in range(-1,2):
			var delta:Vector3=item.direction*box.get_center()+.5*(i*x+j*z)
			item.samples.append(item.site.p+Vector2(delta.x,delta.z)*unit)
	return item

func _place(r,item:Piece,weight:float,lift:float=0.)->void:
	var s:=item.site
	var place:=Vector3(s.p.x,r.ecology._height(r,s)+lift,s.p.y)
	var slope:Basis=r.ecology.tangent(r,s)
	var scaled:=slope.scaled(Vector3.ONE*item.unit*weight)
	item.renderer.transform=Transform3D(scaled*item.direction,place)
	item.shadow.transform=Transform3D(scaled,place+Vector3.UP*1.1)

func _clearance(r,item:Piece,water:bool=false)->float:
	var margin:=INF
	for p in item.samples:
		var d:float=r.sample_at(p.x,p.y)
		margin=minf(margin,-d if water else d)
	return margin
