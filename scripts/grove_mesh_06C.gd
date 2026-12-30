extends RefCounted
## Unit-height map silhouettes, shared by every instance of the same form.
## Facets carry baked light from the northwest. Keep the shadow in world axes.
static func build(kind:int,variant:int)->ArrayMesh:
	var s:=Shape.new()
	var v:=posmod(variant,3)
	match kind:
		0,1,2:s.tree(kind,v)
		3:s.sedge(v)
		4:s.deer(v)
		5:s.shade()
		_:return null
	return s.finish(kind==5)

class Shape:
	var points:=PackedVector3Array()
	var colours:=PackedColorArray()
	const SUN:=Vector3(-.55,1.,-.45)

	func face(a:Vector3,b:Vector3,c:Vector3,tint:Color)->void:
		var n:=(b-a).cross(c-a).normalized()
		var sun:=maxf(0.,n.dot(SUN.normalized()))
		var tone:=.61+.14*n.y+.34*sun
		var col:=Color(tint.r*tone+.062*sun,tint.g*tone+.031*sun,tint.b*tone)
		points.append_array([a,b,c])
		colours.append_array([col,col,col])

	func stem(a:Vector3,b:Vector3,r:float,t:float,col:Color,sides:=3)->void:
		var axis:=(b-a).normalized()
		var u:=axis.cross(Vector3.BACK).normalized()
		var w:=u.cross(axis)
		var p:=u
		for i in sides:
			var angle:=(i+1)*TAU/sides
			var q:=u*cos(angle)+w*sin(angle)
			face(a+r*p,b+t*p,a+r*q,col)
			if t>0.:face(a+r*q,b+t*p,b+t*q,col)
			if sides>3:
				face(a,a+r*p,a+r*q,col)
				face(b,b+t*q,b+t*p,col)
			p=q

	func crown(base:Vector3,h:float,r:float,col:Color,phase:float,sides:int)->void:
		# Staggered irregular rings break up both silhouettes and highlights.
		var prev:=PackedVector3Array()
		for j in 3:
			var ring:=PackedVector3Array()
			var radius:=r*Vector3(.68,1.,.65)[j]
			for i in sides:
				var a:=phase+TAU*(i+.43*(j%2))/sides
				var d:=radius*(1.+.10*cos(i*7.3+phase+j))
				var y:=h*(Vector3(.17,.51,.84)[j]+.052*sin(3.9*i+j+phase))
				ring.append(base+Vector3(d*cos(a),y,d*.94*sin(a)))
			for i in sides:
				var k:=(i+1)%sides
				if j==0:face(base,ring[i],ring[k],col)
				else:
					face(prev[i],ring[i],prev[k],col)
					face(prev[k],ring[i],ring[k],col)
				if j==2:face(base+Vector3(.09*r*sin(phase),h,0.),ring[k],ring[i],col)
			prev=ring

	func tree(kind:int,v:int)->void:
		var tint:=Color([["398e59","297e53","509952"],["24795a","257c60","388d57"],["66a567","529969","72a451"]][kind][v])
		var bark:=Color("#ac9971") if kind==2 else Color("#765239")
		var radius:=Vector3(.396,.252,.213)[kind]*(.95+.05*v)
		var foot:=Vector3(.31,.255,.425)[kind]+.018*v
		var phase:=v*2.38+kind*.74
		var lean:=Vector3(cos(phase),0.,sin(phase))
		stem(Vector3.ZERO,Vector3.UP*.57,.054-kind*.009,.023,bark)
		crown(Vector3.UP*foot+.048*lean,1.-foot,radius,tint,phase,6)
		var offset:=Vector3(.175,.124,.193)[kind]
		var b:=Vector3.UP*(foot-.055)-lean*offset
		stem(Vector3.UP*(foot-.118),b+.13*Vector3.UP,.024,.012,bark)
		crown(b,.411-.02*kind,radius*.63,tint.lightened(.043),phase+1.2,5)

	func sedge(v:int)->void:
		for i in 9:
			var a:=i*2.4+v*.71
			var d:=Vector3(cos(a),0.,sin(a))
			var w:=Vector3(-d.z,0.,d.x)*.097
			var h:=1.-.057*i
			var middle:=Vector3.UP*h*.51+d*(.05+i*.035)
			var tip:=Vector3.UP*h+d*(.08+i*.08)
			var col:=Color(["a9ab50","b89d53","809548"][(i+v)%3])
			face(.11*d,middle-w,middle+w,col)
			face(tip,middle+w,middle-w,col.lightened(.11))

	func deer(v:int)->void:
		var fur:=Color(["bc6233","d28a4c","b46b39"][v])
		var dark:=Color("#633d29")
		var cream:=Color("#fff0c1")
		stem(Vector3(-.53,.51,0.),Vector3(.23,.52,0.),.206,.172,fur,6)
		var neck_start:=points.size()
		stem(Vector3(.12,.53,0.),Vector3(.36,.81,0.),.143,.087,fur,4)
		stem(Vector3(.30,.80,0.),Vector3(.572,.744,0.),.107,.065,fur,5)
		stem(Vector3(.567,.744,0.),Vector3(.617,.727,0.),.058,.043,dark,4)
		if v==2:
			# Rotate the neck, head and muzzle as one grazing pose.
			var pivot:=Vector3(.12,.53,0.)
			for i in range(neck_start,points.size()):
				points[i]=pivot+(points[i]-pivot).rotated(Vector3.BACK,-1.21)
		stem(Vector3(-.536,.607,0.),Vector3(-.594,.46,0.),.092,0.,cream)
		for side:float in [-1.,1.]:
			for x:float in [-.405,.142]:
				var hip:=Vector3(x,.51,side*.093)
				var knee:=Vector3(x+.046*side,.23,side*.094)
				stem(hip,knee,.088,.036,fur)
				stem(knee,Vector3(x+.081*side,0.,side*.095),.036,.029,dark)
			var ear:=Vector3(.33,.83,side*.055)
			if v==2:
				var pivot:=Vector3(.12,.53,0.)
				ear=pivot+(ear-pivot).rotated(Vector3.BACK,-1.21)
				stem(ear,ear+Vector3(.08,.15,side*.09),.05,0.,fur)
			else:stem(ear,Vector3(.236,.974,side*.154),.049,0.,fur)
			if v==0:
				var fork:=Vector3(.289,.955,.133*side)
				stem(ear,fork,.023,.017,cream)
				stem(fork,Vector3(.23,1.05,.232*side),.017,0.,cream)
				stem(fork,Vector3(.389,1.038,.153*side),.015,0.,cream)

	func shade()->void:
		var d:=Vector3(.55,0.,.45).normalized()
		var w:=d.cross(Vector3.UP)
		for i in 12:
			var a:=i*TAU/12.
			var b:=(i+1)*TAU/12.
			var u:=d*.72*cos(a)+w*.313*sin(a)
			var v:=d*.72*cos(b)+w*.313*sin(b)
			var p:=d*.453
			points.append_array([p,p+u,p+v])
			colours.append_array([Color("#082b26df"),Color("#102d2700"),Color("#102d2700")])

	func finish(flat:bool)->ArrayMesh:
		if not flat:
			var low:=0.
			var high:=0.
			for p in points:
				low=minf(low,p.y)
				high=maxf(high,p.y)
			for i in points.size():points[i]=(points[i]-Vector3.UP*low)/(high-low)
		var mat:=StandardMaterial3D.new()
		mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.vertex_color_use_as_albedo=true
		mat.vertex_color_is_srgb=true
		mat.cull_mode=BaseMaterial3D.CULL_DISABLED
		if flat:mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
		var arrays:=[]
		arrays.resize(Mesh.ARRAY_MAX)
		arrays[Mesh.ARRAY_VERTEX]=points
		arrays[Mesh.ARRAY_COLOR]=colours
		var mesh:=ArrayMesh.new()
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
		mesh.surface_set_material(0,mat)
		return mesh
