extends RefCounted
## One batched mesh for the village, one per harbour stage. Only the clock
## changes on a normal tick. Each triangle carries its own diffuse shade.
var positions:=PackedVector3Array()
var inks:=PackedColorArray()
var times:=PackedVector2Array()
var options:=PackedVector2Array()
var when:=Vector2(1810.,1.)
var kind:=Vector2.ZERO
var centre_roofs:=false
var failed:=false
var seq:=0

func _triangle(a:Vector3,b:Vector3,c:Vector3,colour:Color)->void:
	positions.append(a)
	positions.append(b)
	positions.append(c)
	for i in 3:
		inks.append(colour)
		times.append(when)
		options.append(kind)

func _at(p:Vector2,y:float)->Vector3:return Vector3(p.x,y,p.y)
func _side(p:Vector2,q:Vector2,y:float,h:float,k:float,paint:Color)->void:
	var a:=_at(p,y)
	var b:=_at(q,y)
	var c:=_at(q,k)
	var d:=_at(p,h)
	_triangle(a,b,c,paint)
	_triangle(c,d,a,paint)

func _box(mid:Vector2,wide:float,deep:float,angle:float)->PackedVector2Array:
	var x:=Vector2.from_angle(angle)*wide*.5
	var z:=Vector2(-sin(angle),cos(angle))*deep*.5
	return PackedVector2Array([mid-x-z,mid+x-z,mid+x+z,mid-x+z])

func _flat(ring:PackedVector2Array,y:float,h:float,c:Color,roof:Color)->void:
	for i in ring.size():
		var a:=ring[i-1]
		var b:=ring[i]
		_side(a,b,y,h,h,c*(.84+.14*(b-a).normalized().x))
		if i>1:_triangle(_at(ring[0],h),_at(a,h),_at(b,h),roof)

func _roof_part(loop:PackedVector2Array,rise:PackedFloat32Array,ink:Color)->void:
	var ix:=Geometry2D.triangulate_polygon(loop)
	if ix.is_empty():
		failed=true
		return
	for i in range(0,ix.size(),3):
		_triangle(_at(loop[ix[i]],rise[ix[i]]),_at(loop[ix[i+1]],rise[ix[i+1]]),_at(loop[ix[i+2]],rise[ix[i+2]]),ink)

func _house(loop:PackedVector2Array,height:float,peak:float,roof:Color)->void:
	# Cut the plan along its longest facade to keep the ridge parallel
	# to the block. Shared edges and narrow gaps do not need buffers.
	if centre_roofs:
		kind=Vector2.ZERO
		for p in loop:kind+=p
		kind/=loop.size()
	var axis:=Vector2.ZERO
	for i in loop.size():
		var e:=loop[i]-loop[i-1]
		if e.length_squared()>axis.length_squared():axis=e
	var n:=axis.orthogonal().normalized()
	if n.y<0.:n=-n
	var low:=INF
	var high:=-INF
	for p in loop:
		low=minf(low,p.dot(n))
		high=maxf(high,p.dot(n))
	var m:=(low+high)*.5
	var half:=(high-low)*.5
	var side:=Color("#ead1a7") if seq%3 else Color("#e0bb86")
	seq+=1
	# An indented block may cut the ridge more than twice. Clip the
	# triangles of such a roof separately instead of bridging a gap.
	var cuts:=0
	for i in loop.size():
		if (loop[i-1].dot(n)<m)!=(loop[i].dot(n)<m):cuts+=1
	if cuts>2:
		var ix:=Geometry2D.triangulate_polygon(loop)
		if ix.is_empty():failed=true
		for i in range(0,ix.size(),3):
			_slice(PackedVector2Array([loop[ix[i]],loop[ix[i+1]],loop[ix[i+2]]]),n,m,half,height,peak,roof,side,false)
		_slice(loop,n,m,half,height,peak,roof,side,true,true)
	else:_slice(loop,n,m,half,height,peak,roof,side,true)

func _slice(loop:PackedVector2Array,n:Vector2,m:float,half:float,height:float,peak:float,roof:Color,side:Color,walls:bool,skip_roof:bool=false)->void:
	for sign_side in [-1.,1.]:
		var part:=PackedVector2Array()
		var rises:=PackedFloat32Array()
		for i in loop.size():
			var a:=loop[i-1]
			var b:=loop[i]
			var x:float=(a.dot(n)-m)*sign_side
			var y:float=(b.dot(n)-m)*sign_side
			if x<0. and y<0.:continue
			if x<0. or y<0.:
				var cross:=a.lerp(b,x/(x-y))
				if x<0.:a=cross;x=0.
				else:b=cross;y=0.
			if a.distance_squared_to(b)<.000001:continue
			var h:=height+peak*(1.-x/half)
			var k:=height+peak*(1.-y/half)
			var ink:=side*(.82+.14*(b-a).normalized().x)
			if walls:_side(a,b,-6.,h,k,ink)
			if part.is_empty() or part[-1].distance_squared_to(a)>.000001:
				part.append(a)
				rises.append(h)
			part.append(b)
			rises.append(k)
		if part.size()>2 and part[0].distance_squared_to(part[-1])<.000001:
			part.resize(part.size()-1)
			rises.resize(rises.size()-1)
		if not skip_roof and part.size()>=3:_roof_part(part,rises,roof*(1.09 if sign_side<0. else .78))

func _home(ring:PackedVector2Array,t:float)->void:
	var tones:=[Color("#c97951"),Color("#b95f41"),Color("#d18655"),Color("#99503b"),Color("#ad5134"),Color("#876053")]
	var ink:Color=tones[seq%6]
	if t>1950. and seq%4==0:ink=Color("#67727a")
	when=Vector2(t,1.1 if t<1945. else .79)
	_house(ring,5.4+.6*(seq%3),2.9,ink)

func _tower(c:Vector2,h:float,r:float,side:Color,cap:Color)->void:
	kind=c
	var loop:=PackedVector2Array()
	for i in 8:loop.append(c+Vector2.from_angle(i*TAU/8.)*r)
	_flat(loop,-8.,h,side,cap)
	for i in 8:
		_triangle(_at(loop[i-1],h),_at(loop[i],h),_at(c,h+r*1.5),cap*(.86+.13*sin(i*TAU/8.)))

func _point(p:Array)->Vector2:return Vector2(p[0],p[1])

# Post-war rows share a ridge along the frontage, perpendicular to
# the long side of the typical plot. Materials follow district groups.
func _postwar(b:Array,loop:PackedVector2Array)->void:
	kind=_point(b)
	when=Vector2(b[5],.38)
	var zone:=int(b[6])
	var tint:=.91+.03*(seq%5)
	seq+=1
	if zone==4:
		var h:=6.4+1.1*(seq%4)
		_flat(loop,-7.,h,Color("#859496"),Color("#bfcbc9")*tint)
		if b[2]>13.:
			_flat(_box(kind,b[2]*.20,b[3]*.83,deg_to_rad(b[4])),h,h+.58,Color("#7a8e96"),Color("#dde2da"))
		return
	var wall:=Color("#cc8861")
	var tile:=Color("#bd5f3c")
	var eave:=5.65
	if zone==1:
		if kind.y> -200.:eave=4.7
	elif zone==2:
		wall=Color("#e2c691")
		tile=Color("#536374")
	else:
		wall=Color("#d39b6f")
		tile=Color("#814d40") if sin(kind.x*.03+kind.y*.019)>.12 else Color("#566577")
		if b[2]>8.:eave=4.5
	var p:=_at((loop[0]+loop[3])*.5,eave+2.8)
	var q:=_at((loop[1]+loop[2])*.5,eave+2.8)
	for j in 4:_side(loop[j-1],loop[j],-6.,eave,eave,wall*(.77 if j%2==0 else .99))
	for i in 2:
		var a:=_at(loop[i],eave)
		var d:=_at(loop[3-i],eave)
		_triangle(a,d,p if i==0 else q,wall*.77)
		var roof:=tile*tint*(1.08 if i==0 else .74)
		var left:=_at(loop[3*i],eave)
		var right:=_at(loop[1+i],eave)
		_triangle(left,right,q,roof)
		_triangle(q,p,left,roof)

func village(core:Dictionary,growth:Array)->ArrayMesh:
	centre_roofs=true
	for block in core.blocks:
		var loop:=PackedVector2Array()
		for p in block:loop.append(_point(p))
		_home(loop,1829.)
	for b in growth:
		var footprint:=_box(_point(b),b[2],b[3],deg_to_rad(b[4]))
		if b.size()==6:_home(footprint,b[5])
		else:_postwar(b,footprint)
	var church:=_point(core.church)
	when=Vector2(1829.,1.)
	_house(_box(church,22.,11.,-.22),9.,5.2,Color("#6b7577"))
	_tower(church+Vector2(-9.,2.),20.,3.9,Color("#f3dfbe"),Color("#536375"))
	when=Vector2(1829.,-1.)
	_tower(_point(core.beacon),17.,3.4,Color("#dbb786"),Color("#5c443b"))
	when=Vector2(1829.,-2.)
	_tower(_point(core.lighthouse),25.,4.1,Color("#fff2d8"),Color("#b64e30"))
	return finish()

func _line(path:Array,width:float,h:float,top:Color,side:Color)->void:
	for i in range(1,path.size()):
		var a:=_point(path[i-1])
		var b:=_point(path[i])
		var d:=b-a
		# The short overlap closes mitres. Nothing joins distinct paths.
		var ring:=_box((a+b)*.5,d.length()+width*.51,width,d.angle())
		_flat(ring,-6.,h+.013*(i%3),side,top)

func docks(info:Dictionary)->ArrayMesh:
	for i in info.walls.size():
		var w:float=info.widths[i]
		if w>=7.:
			_line(info.walls[i],w*1.26,3.2,Color("#957b59"),Color("#675843"))
		_line(info.walls[i],w*.92,4.4,Color("#e8c68b"),Color("#8c6844"))
	for path in info.piers:_line(path,2.1,2.45,Color("#dfb880"),Color("#78563c"))
	kind.y=1.
	for b in info.sheds:
		if int(b[0]) in [316,372,365,413,421]:continue # staged 06W auction site
		_house(_box(_point(b),b[2],b[3],deg_to_rad(b[4])),8.5,4.1,Color("#778994"))
	return finish()

func finish()->ArrayMesh:
	if failed or positions.is_empty():return null
	var arrays:=[]
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX]=positions
	arrays[Mesh.ARRAY_COLOR]=inks
	arrays[Mesh.ARRAY_TEX_UV]=times
	arrays[Mesh.ARRAY_TEX_UV2]=options
	var mesh:=ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	return mesh
