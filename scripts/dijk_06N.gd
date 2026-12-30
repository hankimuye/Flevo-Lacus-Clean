extends MeshInstance3D
## Raised sod bank on the regional mesh. Width and relief are map symbols.
## The historical shore always takes precedence over the drawn alignment.
const Ecology=preload("res://scripts/ecology_06C.gd")
const Hut=preload("res://scripts/hut_06G.gd")
const STEP:=105.
const DRY:=85.
const FULL:=165.
# Fractions of the base width. Bury the outer toes slightly in the terrain.
const PROFILE:=[Vector2(-.50,-.045),Vector2(-.405,.052),Vector2(-.175,.304),
	Vector2(-.096,.34),Vector2(.096,.34),Vector2(.175,.304),
	Vector2(.405,.052),Vector2(.50,-.045)]
const SOD:=[Color("475335"),Color("819341"),Color("abb258"),Color("d6b16d"),
	Color("abb258"),Color("819341"),Color("475335")]

var min_clearance:float=INF
var _axis:=PackedVector2Array()
var _across:=PackedVector2Array()
var _distance:=PackedFloat64Array()
var _start:float
var _complete:float
var _end:float
var _width:float
var _last:float=INF

func configure(path:PackedVector2Array,start:float,complete:float,end:float,width:float)->void:
	hide()
	_axis.clear()
	_across.clear()
	_distance.clear()
	_start=start
	_complete=complete
	_end=end
	_width=width
	_last=INF
	min_clearance=INF
	mesh=ArrayMesh.new()
	cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var mat:=StandardMaterial3D.new()
	mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.vertex_color_use_as_albedo=true
	mat.vertex_color_is_srgb=true
	mat.cull_mode=BaseMaterial3D.CULL_DISABLED
	material_override=mat
	if path.size()<2 or width<=0.:return
	_axis.append(path[0])
	_distance.append(0.)
	for i in range(1,path.size()):
		var a:=path[i-1]
		var b:=path[i]
		var span:=a.distance_to(b)
		if span<.01:continue
		var count:=maxi(1,roundi(span/STEP))
		var normal:=a.direction_to(b).orthogonal()
		var origin:=_distance[-1]
		for j in range(1,count+1):
			var t:=float(j)/count
			var wave:=sin(t*PI)*sin((span*t+origin)*.006+i)
			var p:=a.lerp(b,t)+normal*(.062*width*wave)
			_distance.append(_distance[-1]+_axis[-1].distance_to(p))
			_axis.append(p)
	# Both adjoining faces use the same bisector at every bend.
	for i in _axis.size():
		var u:=_axis[maxi(0,i-1)].direction_to(_axis[i])
		var v:=_axis[i].direction_to(_axis[mini(i+1,_axis.size()-1)])
		var tangent:=(u+v).normalized()
		var miter:=maxf(.76,maxf(u.dot(tangent),v.dot(tangent)))
		_across.append(tangent.orthogonal()*width/miter)

func _margin(r,p:Vector2,across:Vector2)->float:
	var margin:=INF
	for k in range(-2,3):
		var q:=p+across*(k*.25)
		margin=minf(margin,r.sample_at(q.x,q.y))
	return margin

func _section(r,p:Vector2,across:Vector2,lift:float)->PackedVector3Array:
	var row:=PackedVector3Array()
	for point:Vector2 in PROFILE:
		var q:=p+across*point.x
		var ground:float=r.ecology._height(r,Ecology.site_at(q))
		var rise:=_width*lerpf(-.045,point.y,lift)
		row.append(Vector3(q.x,ground+rise,q.y))
	return row

func sync(r)->void:
	var year:float=r.year
	if _last==year:return
	_last=year
	min_clearance=INF
	var surface:=mesh as ArrayMesh
	surface.clear_surfaces()
	hide()
	if _axis.size()<2 or year<=_start or year>=_end:return
	var decay:=smoothstep(0.,12.,_end-year)
	var front:=_distance[-1]*clampf((year-_start)/maxf(.01,_complete-_start),0.,1.)
	var centres:=PackedVector2Array([_axis[0]])
	var spans:=PackedVector2Array([_across[0]])
	var stations:=PackedFloat64Array([0.])
	for i in range(1,_axis.size()):
		var at:=minf(front,_distance[i])
		var t:=inverse_lerp(_distance[i-1],_distance[i],at)
		# Retain the first shoulder once built, even past the first bend.
		if i==1:
			centres.append(_axis[0].lerp(_axis[1],t*.5))
			spans.append(_across[0].lerp(_across[1],t*.5))
			stations.append(at*.5)
		centres.append(_axis[i-1].lerp(_axis[i],t))
		spans.append(_across[i-1].lerp(_across[i],t))
		stations.append(at)
		if at>=front:break

	# Include each foot and the land between consecutive sections. Either
	# neighbouring segment can lower a shared section as the coast recedes.
	var margins:=PackedFloat64Array()
	var edge:=_margin(r,centres[0],spans[0])
	for i in range(1,centres.size()):
		var next:=_margin(r,centres[i],spans[i])
		var margin:=minf(edge,next)
		for t:float in [.25,.5,.75]:
			if margin<=DRY:break
			var p:=centres[i-1].lerp(centres[i],t)
			margin=minf(margin,_margin(r,p,spans[i-1].lerp(spans[i],t)))
		margins.append(margin)
		edge=next

	var s:=Hut.Builder.new()
	var prev:=PackedVector3Array()
	var last_lift:=0.
	for i in centres.size():
		var before:=margins[i-1] if i>0 else DRY
		var after:=margins[i] if i<margins.size() else DRY
		var ramp:=smoothstep(0.,_width*.85,minf(stations[i],front-stations[i]))
		var lift:=decay*ramp*smoothstep(DRY,FULL,minf(before,after))
		var row:=_section(r,centres[i],spans[i],lift)
		if i>0 and maxf(lift,last_lift)>.11:
			min_clearance=minf(min_clearance,before)
			for k in SOD.size():
				var tint:Color=SOD[k].darkened(.024*(1.+sin(i*1.73+k*.3)))
				s.quad(prev[k],prev[k+1],row[k+1],row[k],Vector3.UP,tint)
		prev=row
		last_lift=lift
	if s.points.is_empty():return
	var arrays:=[]
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX]=s.points
	arrays[Mesh.ARRAY_COLOR]=s.colours
	surface.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	show()
