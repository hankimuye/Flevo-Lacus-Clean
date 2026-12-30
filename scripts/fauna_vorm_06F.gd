extends RefCounted
## Low-poly map symbols, lit from the northwest and normalized to unit height.
class Sculpt:
	var points:=PackedVector3Array()
	var colours:=PackedColorArray()
	var coat:Color
	const SUN:=Vector3(-.55,1.,-.45)

	# Baked facets as in the other regional symbols. Use the outward
	# direction to shade both sides of a mirrored pair consistently.
	func face(a:Vector3,b:Vector3,c:Vector3,out:Vector3,tint:Color)->void:
		var n:=(b-a).cross(c-a).normalized()
		if n.dot(out)<0.:n=-n
		var sun:=maxf(0.,n.dot(SUN.normalized()))
		var light:=.76+.18*n.y+.31*sun
		var tone:=Color(tint.r*light+.048*sun,tint.g*light+.035*sun,tint.b*light+.014*sun)
		points.append_array([a,b,c])
		colours.append_array([tone,tone,tone])

	func join(prev:PackedVector3Array,ring:PackedVector3Array,centre:Vector3,tint:Color)->void:
		for i in ring.size():
			var j:=(i+1)%ring.size()
			var out:=(prev[i]+prev[j]+ring[i]+ring[j])*.25-centre
			face(prev[i],ring[i],prev[j],out,tint)
			face(prev[j],ring[i],ring[j],out,tint)

	# Sections are (x, belly, back, half-width). A fuller lower half
	# distinguishes the long skirt of hair from a bare elephant flank.
	func torso(sections:Array[Vector4],tint:Color)->void:
		var prev:=PackedVector3Array()
		var last:=Vector3.ZERO
		for k in sections.size():
			var h:=sections[k]
			var centre:=Vector3(h.x,(h.y+h.z)*.5,0.)
			var ring:=PackedVector3Array()
			for i in 10:
				var a:=i*TAU/10.
				var z:=sin(a)*h.w*(1.-.13*cos(a))
				ring.append(centre+Vector3(0.,(h.z-h.y)*.5*cos(a),z))
			if k>0:join(prev,ring,(centre+last)*.5,tint)
			if k==0 or k==sections.size()-1:
				for i in ring.size():face(centre,ring[i],ring[(i+1)%ring.size()],Vector3.LEFT if k==0 else Vector3.RIGHT,tint)
			prev=ring
			last=centre

	# Transport a section along a curved path. The path's fourth component
	# is its radius. All segments share rings so the ivory has no gaps.
	func tube(path:Array[Vector4],tint:Color,sides:int=6)->void:
		var prev:=PackedVector3Array()
		var last:=Vector3.ZERO
		var u:=Vector3.BACK
		var spine:=PackedVector3Array()
		for q in path:spine.append(Vector3(q.x,q.y,q.z))
		for k in path.size():
			var centre:=spine[k]
			var tangent:=(spine[mini(path.size()-1,k+1)]-spine[maxi(0,k-1)]).normalized()
			if absf(tangent.dot(u))>.999:u=Vector3.RIGHT
			u=(u-tangent*tangent.dot(u)).normalized()
			var w:=u.cross(tangent)
			var ring:=PackedVector3Array()
			for i in sides:
				var angle:=TAU*i/sides
				ring.append(centre+path[k].w*(u*cos(angle)+w*sin(angle)))
			if k>0:join(prev,ring,(centre+last)*.5,tint)
			if k==0 or k==path.size()-1:
				for i in sides:face(centre,ring[i],ring[(i+1)%sides],-tangent if k==0 else tangent,tint)
			prev=ring
			last=centre

	func finish()->ArrayMesh:
		var box:=AABB(Vector3.ZERO,Vector3.ZERO)
		for i in points.size():
			box=box.expand(points[i])
		var centre:=box.get_center()
		centre.y=box.position.y
		for i in points.size():points[i]=(points[i]-centre)/box.size.y
		return mesh()

	# Habitation pieces share a common scale and retain their relative sizes.
	func mesh()->ArrayMesh:
		var arrays:=[]
		arrays.resize(Mesh.ARRAY_MAX)
		arrays[Mesh.ARRAY_VERTEX]=points
		arrays[Mesh.ARRAY_COLOR]=colours
		var result:=ArrayMesh.new()
		result.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
		var mat:=StandardMaterial3D.new()
		mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.vertex_color_use_as_albedo=true
		mat.vertex_color_is_srgb=true
		mat.cull_mode=BaseMaterial3D.CULL_DISABLED
		result.surface_set_material(0,mat)
		return result
