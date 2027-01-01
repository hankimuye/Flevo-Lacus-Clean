extends Node3D
## General map: public-domain BAG + OSM, shared under ODbL 1.0.
## Detail mode: the original 3DBAG mesh without OSM buildings.
## See design/Oost_06X2.md and data_oost_06X2/manifest.json.
const ROOT:="res://data_oost_06X2/"
const Mason=preload("res://scripts/bakens_06O.gd").Mason
const Paviljoen=preload("res://scripts/strandpaviljoen_07C.gd")
const CREDIT:="© OpenStreetMap contributors  ·  openstreetmap.org/copyright"
const BANKS:=[Color("7f984e"),Color("598245"),Color("507344")]
const HEIGHTS:=[12.,5.8,15.,21.]
const ROOFS:=[Color("a7593d"),Color("8a7870"),Color("738188"),Color("847e70")]
var detail:=false
var core_mesh:ArrayMesh
var original_mesh:Mesh
var original_material:Material
var survey:PackedFloat32Array
var meta:Dictionary
var groups:={}
var sites:={}
var centres:=PackedVector2Array()
var counts:={}
var habitat:=true
var _opacity:=-1.
var _proposal:=-1.

func _data(key:String)->Array:
	var path:=ROOT+key+".b64"
	var expected:Dictionary=meta.files[key]
	if FileAccess.get_sha256(path)!=expected.sha256:return []
	var text:=FileAccess.get_file_as_string(path).replace("\n","").replace("\r","")
	var raw:=Marshalls.base64_to_raw(text).decompress(int(expected.length),FileAccess.COMPRESSION_DEFLATE)
	if raw.size()!=int(expected.length):return []
	var rows=JSON.parse_string(raw.get_string_from_ascii())
	if not rows is Array or rows.size()!=int(expected.count):return []
	return rows

static func _shape(row:Array)->PackedVector2Array:
	var p:=Vector2.ZERO
	var a:=PackedVector2Array()
	for i in range(1,row.size(),2):
		p+=Vector2(row[i],row[i+1])
		a.append(.1*p)
	return a

func _elevation(p:Vector2)->float:
	# Interpolate on the two actual 16 m terrain triangles, including
	# the signed topographic mask at the water's edge.
	var uv:=(p-Vector2(8.,8.))/16.
	var ij:=uv.floor().clamp(Vector2(-255.,-255.),Vector2(254.,254.))
	var i:=((int(ij.y)*2+513)*1025+513+int(ij.x)*2)*2
	var f:=(uv-ij).clamp(Vector2.ZERO,Vector2.ONE)
	var a:=survey[i+1]*smoothstep(0.,4.,survey[i])
	var b:=survey[i+5]*smoothstep(0.,4.,survey[i+4])
	var c:=survey[i+4101]*smoothstep(0.,4.,survey[i+4100])
	var d:=survey[i+4105]*smoothstep(0.,4.,survey[i+4104])
	return 6.*(a+(b-a)*f.x+(c-a)*f.y if f.x+f.y<=1. else d+(c-d)*(1.-f.x)+(b-d)*(1.-f.y))

func _point(p:Vector2,up:float)->Vector3:
	return Vector3(p.x,_elevation(p)+up,p.y)

func _dry(p:Vector2)->bool:
	if maxf(absf(p.x),absf(p.y))>4035.:return false
	return survey[2*((512+roundi(p.y/8.))*1025+512+roundi(p.x/8.))]>.1

# Index the present town for the scenario so a new row cannot replace
# an existing roof. Keep the buffers small enough to retain narrow lots.
func _reserve(poly:PackedVector2Array,record:bool)->void:
	var bounds:=Rect2(poly[0],Vector2.ZERO)
	for p in poly:bounds=bounds.expand(p)
	if record:centres.append(bounds.get_center())
	var lo:=Vector2i((bounds.position/6.).floor())
	var hi:=Vector2i((bounds.end/6.).floor())
	for z in range(lo.y,hi.y+1):
		for x in range(lo.x,hi.x+1):sites[Vector2i(x,z)]=true

func clear_at(p:Vector2,pad:float)->bool:
	var a:=Vector2i(((p-Vector2.ONE*pad)/6.).floor())
	var b:=Vector2i(((p+Vector2.ONE*pad)/6.).floor())
	for z in range(a.y,b.y+1):
		for x in range(a.x,b.x+1):
			if sites.has(Vector2i(x,z)):return false
	return true

func _block(batch:Mason,kind:int,v:PackedVector2Array,east:bool)->void:
	_reserve(v,east)
	var mid:=Vector2.ZERO
	for p in v:mid+=p
	mid/=float(v.size())
	var base:=_elevation(mid)
	# These two footprints on the Staversekade share one deck.
	# Keep both sites reserved and leave the separate 3DBAG survey intact.
	if not east and kind==3 and v.size()==4:
		if mid.distance_squared_to(Paviljoen.DOUCHES)<.01:return
		if mid.distance_squared_to(Paviljoen.ZAAL)<.01:
			Paviljoen.new().append_to(batch,base)
			return
	var eave:float=base+HEIGHTS[kind]
	var roof:Color=ROOFS[kind]
	var brick:=Color("d4b490") if kind<2 else Color("c8c2ad")
	if kind==0 and posmod(floori(mid.x/59.)+floori(mid.y/53.),4)==1:roof=Color("646975")
	var edge:=PackedVector3Array()
	var longest:=0.
	var axis:=Vector2.RIGHT
	for i in v.size():
		var span:=v[i]-v[i-1]
		if span.length_squared()>longest:
			longest=span.length_squared()
			axis=span.normalized()
		edge.append(Vector3(v[i].x,eave,v[i].y))
	for i in edge.size():
		var a:=edge[i-1]
		var b:=edge[i]
		var out:=Vector3(b.z-a.z,0.,a.x-b.x)
		batch.quad(a,b,Vector3(b.x,base-8.,b.z),Vector3(a.x,base-8.,a.z),out,brick)
	var tris:=Geometry2D.triangulate_polygon(v)
	# The roof follows the mapped perimeter even for a stepped façade.
	# Fold the roof triangles on one shared ridge across the dwelling.
	var lo:=INF
	var hi:=-INF
	for p in v:
		lo=minf(lo,p.dot(axis))
		hi=maxf(hi,p.dot(axis))
	var pitch:=minf(.94,10./maxf(hi-lo,.01)) if kind==0 else 0.
	var crease:=.5*(lo+hi)
	for i in range(0,tris.size(),3):
		var face:=PackedVector3Array()
		var side:=PackedFloat32Array()
		for j in 3:
			var k:=tris[i+j]
			var d:=v[k].dot(axis)-crease
			face.append(edge[k]+Vector3.UP*(pitch*(.5*(hi-lo)-absf(d))))
			side.append(d)
		if kind!=0:
			batch.face(face[0],face[1],face[2],Vector3.UP,roof)
			continue
		for polarity:float in [-1.,1.]:
			var part:=PackedVector3Array()
			for j in 3:
				if side[j-1]*side[j]<0.:
					var cut:=face[j-1].lerp(face[j],side[j-1]/(side[j-1]-side[j]))
					cut.y=eave+pitch*.5*(hi-lo)
					part.append(cut)
				if side[j]*polarity>=0.:part.append(face[j])
			for j in range(2,part.size()):batch.face(part[0],part[j-1],part[j],Vector3.UP,roof)

# Four schematic cross-sections from the mapped OSM classes. Use one
# mipmapped strip for both the surveyed and proposed streets. A margin
# on either side keeps the cycle path out of the street at a distance.
static func _paving()->ImageTexture:
	var img:=Image.create(512,128,false,Image.FORMAT_RGB8)
	var colours:=[Color("545a5d"),Color("957e70"),Color("898578"),Color("ac6146")]
	for k in 4:
		var x:=128*k
		img.fill_rect(Rect2i(x,0,128,128),colours[k])
		for side in [0,1]:
			var edge:int=x+16+side*96
			img.fill_rect(Rect2i(edge-4,0,8,128),Color("e5cfa5"))
			img.fill_rect(Rect2i(edge+3-side*8,0,2,128),Color("6d6255"))
			if k==0:img.fill_rect(Rect2i(edge+7-side*16,0,2,128),Color("eee7cf"))
	# Main roads have painted lines. Minor streets use warm paving,
	# service roads a plain surface and cycle paths a red surface.
	img.fill_rect(Rect2i(63,40,2,48),Color("faf4dd"))
	for j in 32:
		img.fill_rect(Rect2i(150,j*4,84,1),Color("877366"))
		for i in 7:img.fill_rect(Rect2i(151+12*i+(j%2)*6,j*4,1,4),Color("867164"))
	img.generate_mipmaps()
	return ImageTexture.create_from_image(img)

class Streets:
	var points:=PackedVector3Array()
	var uv:=PackedVector2Array()
	var faces:=PackedInt32Array()

	func section(a:Vector3,b:Vector3,k:int,station:float,join:bool)->void:
		var j:=points.size()
		points.append(a)
		points.append(b)
		uv.append(Vector2((128.*k+16.)/512.,station*.1))
		uv.append(Vector2((128.*k+112.)/512.,station*.1))
		if join:
			# Short curves can produce one concave corner. Pick the
			# diagonal inside the road to avoid a fold in the texture.
			var left:=points[j-2]
			var right:=points[j-1]
			if (right-left).cross(b-left).y<0. and (b-left).cross(a-left).y<0.:
				faces.append_array([j-2,j-1,j+1,j+1,j,j-2])
			else:
				faces.append_array([j-2,j-1,j,j,j-1,j+1])

	func mesh(paving:ImageTexture)->ArrayMesh:
		var arrays:=[]
		arrays.resize(Mesh.ARRAY_MAX)
		arrays[Mesh.ARRAY_VERTEX]=points
		arrays[Mesh.ARRAY_TEX_UV]=uv
		arrays[Mesh.ARRAY_INDEX]=faces
		var result:=ArrayMesh.new()
		result.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
		var mat:=StandardMaterial3D.new()
		mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.cull_mode=BaseMaterial3D.CULL_DISABLED
		mat.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
		mat.albedo_texture=paving
		result.surface_set_material(0,mat)
		return result

# Keep each end of a bend within its neighbouring piece. Very short
# segments can otherwise fold the inner edge back over itself.
static func _turn_room(d:float)->float:
	var n:=maxi(1,ceili(d/5.))
	return d*(.46 if n==1 else .91/n)

func _street(batch:Streets,kind:int,v:PackedVector2Array)->void:
	var k:=kind%4
	var width:float=[4.15,3.15,2.1,1.28][k]
	var rise:=.80-.065*k
	var station:=0.
	var join:=false
	# Adjacent pieces share their vertices, including the mitred outer
	# edge of a bend. Limit the mitre on very tight, short turns.
	for i in range(1,v.size()):
		var a:=v[i-1]
		var b:=v[i]
		var length_here:=a.distance_to(b)
		if length_here<.01:continue
		var axis:=(b-a)/length_here
		var side:=axis.orthogonal()*width
		var turn:=side
		if i+1<v.size():
			var after:=b.direction_to(v[i+1])
			turn=(axis+after).orthogonal()*width/maxf(.86,1.+axis.dot(after))
			var room:=minf(_turn_room(length_here),_turn_room(b.distance_to(v[i+1])))
			turn*=minf(1.,room/maxf(.01,absf(turn.dot(axis))))
		var n:=maxi(1,ceili(length_here/5.))
		for j in n:
			var p:=a.lerp(b,j/float(n))
			var q:=a.lerp(b,(j+1.)/n)
			if kind<4 and not _dry(.5*(p+q)):
				join=false
				continue
			if not join:
				batch.section(Vector3(p.x-side.x,1.6,p.y-side.y) if kind>=4 else _point(p-side,rise),
					Vector3(p.x+side.x,1.6,p.y+side.y) if kind>=4 else _point(p+side,rise),k,station+length_here*j/n,false)
			var w:=turn if j+1==n else side
			batch.section(Vector3(q.x-w.x,1.6,q.y-w.y) if kind>=4 else _point(q-w,rise),
				Vector3(q.x+w.x,1.6,q.y+w.y) if kind>=4 else _point(q+w,rise),k,station+length_here*(j+1.)/n,true)
			join=true
		station+=length_here

func _green(batch:Mason,kind:int,v:PackedVector2Array)->void:
	var tris:=Geometry2D.triangulate_polygon(v)
	for i in range(0,tris.size(),3):
		var a:=v[tris[i]]
		var b:=v[tris[i+1]]
		var c:=v[tris[i+2]]
		if not _dry((a+b+c)/3.):continue
		var y:=.31 if kind==1 else .18
		batch.face(_point(a,y),_point(b,y),_point(c,y),Vector3.UP,BANKS[kind])

func setup(source:PackedFloat32Array)->bool:
	survey=source
	var data=JSON.parse_string(FileAccess.get_file_as_string(ROOT+"manifest.json"))
	if not data is Dictionary or not data.has("files"):return false
	meta=data
	var paving:=_paving()
	for key in ["groen","wegen","panden","later","kern"]:
		var rows:=_data(key)
		if rows.is_empty():return false
		var batch:=Mason.new()
		var roads:=Streets.new()
		counts[key]=rows.size()
		for row in rows:
			var kind:=int(row[0])
			var verts:=_shape(row)
			match key:
				"panden","kern":_block(batch,kind,verts,key=="panden")
				"groen":_green(batch,kind,verts)
				_:_street(roads,kind,verts)
		if key=="kern":
			core_mesh=batch.mesh()
			continue
		var group:=MeshInstance3D.new()
		group.mesh=roads.mesh(paving) if key in ["wegen","later"] else batch.mesh()
		group.name=key
		group.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		group.layers=1<<18
		groups[key]=group
		add_child(group)
	survey=PackedFloat32Array()
	present(0.,0.,true)
	return true

func _ready()->void:
	var town:=get_parent() as MeshInstance3D
	original_mesh=town.mesh
	original_material=town.material_override
	set_detail(false)

func set_detail(on:bool)->void:
	var town:=get_parent() as MeshInstance3D
	detail=on
	town.mesh=original_mesh if detail else core_mesh
	town.material_override=original_material if detail else null
	_show("panden",_opacity if not detail or meta.bag.east else 0.)

func _opacity_for(mat:StandardMaterial3D,w:float)->void:
	mat.transparency=BaseMaterial3D.TRANSPARENCY_DISABLED if w>.999 else BaseMaterial3D.TRANSPARENCY_ALPHA_DEPTH_PRE_PASS
	mat.albedo_color=Color(1.,1.,1.,w)

func _show(key:String,w:float)->void:
	var node:MeshInstance3D=groups[key]
	node.visible=w>.001
	if not node.visible:return
	_opacity_for(node.mesh.surface_get_material(0),w)

func present(amount:float,year:float,plants:bool)->void:
	var proposal:=smoothstep(2027.25,2029.,year)*amount
	if _opacity==amount and habitat==plants and proposal==_proposal:return
	_opacity=amount
	_proposal=proposal
	habitat=plants
	visible=amount>.001
	_opacity_for(core_mesh.surface_get_material(0),amount)
	_show("panden",amount if not detail or meta.bag.east else 0.)
	_show("wegen",amount)
	_show("groen",amount if plants else 0.)
	_show("later",proposal)

func credit(b)->void:
	if not is_visible_in_tree() or not b.camera.get_cull_mask_value(19):return
	# In the ordinary view the local time slider and compass use the last 57 px.
	var pane:Vector2=b.names.size*b.scale
	b.names.draw_set_transform_matrix(b.fixed_overlay())
	var pos:=Vector2(pane.x-438.,pane.y-(67. if b.show_distance_scale else 9.))
	if detail:
		var caption:="© 3DBAG by tudelft3d and 3DGI"
		var above:=pos-Vector2(0.,18.)
		b.names.draw_string_outline(ThemeDB.fallback_font,above,caption,HORIZONTAL_ALIGNMENT_RIGHT,428.,13,3,Color("163240da"))
		b.names.draw_string(ThemeDB.fallback_font,above,caption,HORIZONTAL_ALIGNMENT_RIGHT,428.,13,Color("fff9e8"))
	b.names.draw_string_outline(ThemeDB.fallback_font,pos,CREDIT,HORIZONTAL_ALIGNMENT_RIGHT,428.,13,3,Color("163240da"))
	b.names.draw_string(ThemeDB.fallback_font,pos,CREDIT,HORIZONTAL_ALIGNMENT_RIGHT,428.,13,Color("fff9e8"))
	b.names.draw_set_transform_matrix(Transform2D.IDENTITY)
