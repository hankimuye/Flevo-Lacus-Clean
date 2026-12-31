extends Node3D
## Each mesh starts at its own construction site. The earthwork profiles
## are enlarged map symbols, never historical measurements.
const Profile=preload("res://scripts/dike_04Y.gdshader")
const OUTLINE:="res://data_regional_base/camera_fixture.json"
# Use the crest by the old island on the registered 8 m survey (05J).
# The coarse engineering polygon otherwise bends 90 m into the village.
const URK_HEAD:=Vector3(0.,0.,-160.)
var gates:Dictionary={}
const FILE:="res://data_works_04Y/sections.json"
var paths:Dictionary={}
var fronts:Array[Dictionary]=[]
var tips:Array[Vector3]=[]
var year:=-1.
var width:=-1.
var profile_color:=Color("#e79b4d")
var highlight:=Color("#fff6af")

func setup(model,file_path:String=FILE,version:String="flevo-works-04Y-v2",sections:int=34,lines:int=6)->bool:
	var meta=JSON.parse_string(FileAccess.get_file_as_string(file_path))
	if not meta is Dictionary or meta.get("format")!=version:return false
	if meta.geometry_sha256!=FileAccess.get_sha256("res://data_regional_engineering/manifest.json"):return false
	# Trace the additional sections along the original, registered 04B
	# polder outline. Do not edit the older engineering model or hash.
	if not meta.has("east") or meta.east.fixture_sha256!=FileAccess.get_sha256(OUTLINE):return false
	var fixture=JSON.parse_string(FileAccess.get_file_as_string(OUTLINE))
	var ring:Array=[]
	for feature in fixture.features:
		if feature.id=="nop":ring=feature.vertices_xz_m
	var specs:Array=model.manifest.dikes.duplicate()
	for segment in meta.east.routes:
		var vertices:Array=[]
		var start:=int(segment.indices[0])
		var stop:=int(segment.indices[1])
		if start>=ring.size() or start<=stop or stop<0:return false
		for i in range(start,stop-1,-1):vertices.append(ring[i])
		if segment.phases.size()!=meta.fronts[segment.id].size():return false
		specs.append({"id":segment.id,"vertices_xz_m":vertices,"closed":segment.closed,"phases":segment.phases})
	for spec in specs:
		if not meta.fronts.has(spec.id):continue
		var pts:=PackedVector3Array()
		var chain:=PackedFloat64Array()
		var length:=0.
		for point in spec.vertices_xz_m:
			var v:=Vector3(point[0],0.,point[1])
			if pts.size()>0:length+=pts[-1].distance_to(v)
			pts.append(v)
			chain.append(length)
		if length<=0.:return false
		for i in chain.size():chain[i]/=length
		# Keep the original chainage so that the two construction tips,
		# the crane and the 1939 closure still meet at the same station.
		if spec.id=="urk_lemmer":pts[0]=URK_HEAD
		paths[spec.id]={"pts":pts,"chain":chain,"length":length}
		var last:float=spec.closed if spec.has("closed") else model.stage_by_id[spec.activation].t
		for idx in meta.fronts[spec.id].size():
			var rule:Array=meta.fronts[spec.id][idx]
			var a:float=rule[0]
			var b:float=rule[1]
			if a<0. or a>1. or b<0. or b>1. or a==b or rule[3]<=rule[2] or rule[3]>last+.000001:return false
			_make_section(spec.id,a,b,rule[2],rule[3])
			if spec.has("phases") and spec.phases[idx] in ["XIII","Voorst"]:
				gates[spec.phases[idx]]={"point":point_at(spec.id,(a+b)*.5),"date":float(rule[3])}
	return fronts.size()==sections and paths.size()==lines and gates.size()==2

func point_at(id:String,q:float)->Vector3:
	var road:Dictionary=paths[id]
	var chain:PackedFloat64Array=road.chain
	var pts:PackedVector3Array=road.pts
	for j in range(1,chain.size()):
		if q<=chain[j]:
			return pts[j-1].lerp(pts[j],clampf(inverse_lerp(chain[j-1],chain[j],q),0.,1.))
	return pts[-1]

func _make_section(id:String,a:float,b:float,start:float,end:float)->void:
	var steps:Array[float]=[a]
	for q in paths[id].chain:
		if q>minf(a,b) and q<maxf(a,b):steps.append(q)
	steps.append(b)
	steps.sort()
	if b<a:steps.reverse()
	var locations:=PackedVector3Array()
	for q in steps:locations.append(point_at(id,q))
	var vertices:=PackedVector3Array()
	var tex:=PackedVector2Array()
	var normal:=PackedVector2Array()
	var indices:=PackedInt32Array()
	# Tapered cross-section. Average the two tangents at each bend,
	# bounding the joint on very small doglegs in the source line.
	for i in steps.size():
		var p:=locations[i]
		var before:=p-locations[maxi(i-1,0)]
		var after:=locations[mini(i+1,steps.size()-1)]-p
		var tangent:=before.normalized()+after.normalized()
		var side:=Vector2(tangent.x,tangent.z).normalized().orthogonal()
		for offset in [-.5,-.4,-.17,.17,.4,.5]:
			var h:float=.29 if absf(offset)<.2 else (.05 if absf(offset)<.5 else .0)
			vertices.append(Vector3(p.x,h,p.z))
			tex.append(Vector2(inverse_lerp(a,b,steps[i]),offset+.5))
			normal.append(side*offset)
		if i<steps.size()-1:
			for u in 5:
				var k:=i*6+u
				indices.append_array(PackedInt32Array([k,k+6,k+7,k,k+7,k+1]))
	# The fragment cut in the long ribbon leaves the fill hollow when
	# viewed toward the gap. Give each advancing end a sloped face
	# following the same crest and shoulders. Negative U marks its rows.
	if id=="urk_lemmer":
		var first:=vertices.size()
		for row in 2:
			for j in 6:
				var v:=vertices[j]
				vertices.append(Vector3(v.x,v.y if row==0 else -.018,v.z))
				tex.append(Vector2(-1.-row,tex[j].y))
				normal.append(Vector2.ZERO)
		for j in 5:
			var k:=first+j
			indices.append_array(PackedInt32Array([k,k+6,k+7,k,k+7,k+1]))
	var arrays:=[]
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX]=vertices
	arrays[Mesh.ARRAY_TEX_UV]=tex
	arrays[Mesh.ARRAY_TEX_UV2]=normal
	arrays[Mesh.ARRAY_INDEX]=indices
	var mesh:=ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	var node:=MeshInstance3D.new()
	node.mesh=mesh
	node.extra_cull_margin=1200.
	var mat:=ShaderMaterial.new()
	mat.shader=Profile
	mat.set_shader_parameter("western_work",id=="urk_lemmer")
	mat.set_shader_parameter("ring_edge",id in ["urk_lemmer","nop_south","of_north","of_east"])
	mat.set_shader_parameter("crest",Color("#ffde94") if id=="randkanaal" else Color("#ffcc72"))
	mat.set_shader_parameter("berm",Color("#583e2a"))
	mat.set_shader_parameter("flank",profile_color)
	mat.set_shader_parameter("tip",highlight)
	node.material_override=mat
	add_child(node)
	fronts.append({"id":id,"a":a,"b":b,"start":start,"end":end,"node":node,"mat":mat,"span":0.})

func show_at(t:float,span_m:float)->void:
	tips.clear()
	var resize:=not is_equal_approx(width,span_m)
	width=span_m
	year=t
	for item in fronts:
		var u:=clampf(inverse_lerp(item.start,item.end,t),0.,1.)
		var length:=lerpf(u,smoothstep(0.,1.,u),.25)
		item.span=length
		item.node.visible=length>0.
		item.mat.set_shader_parameter("span",length)
		if resize:
			# The low canal embankment borders a narrow waterway.
			var visible_width:=minf(width*.66,134.) if item.id=="randkanaal" else width
			if item.id=="ramspol_kadoelen" and minf(item.a,item.b)>.80:visible_width=minf(width,200.)
			item.mat.set_shader_parameter("width",visible_width)
		if item.id=="urk_lemmer" and span_m<17.:
			var face:=Vector4.ZERO
			var remaining:float=absf(item.b-item.a)*(1.-length)*paths[item.id].length
			if remaining>0. and remaining<1000.:
				# Both ends are on the last straight kilometre here.
				var finish:=point_at(item.id,item.b)
				var p:=point_at(item.id,lerpf(item.a,item.b,length))
				var advance:=(finish-p).limit_length(2.7)
				face=Vector4(p.x,p.z,advance.x,advance.z)
			item.mat.set_shader_parameter("face",face)
		if length>0. and length<1.:
			tips.append(point_at(item.id,lerpf(item.a,item.b,length))+Vector3.UP*(34.+float(item.mat.get_shader_parameter("width"))*.29))

func fraction(id:String)->float:
	var sum:=0.
	for item in fronts:
		if item.id==id:sum+=absf(item.b-item.a)*item.span
	return clampf(sum,0.,1.)
