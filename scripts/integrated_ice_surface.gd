extends Node3D
## Verified regional source snapshots; no independent camera or controls.
const ROOT:="res://data_layers/"
const AGES:=[202,190,150,132,125,115,70,30,25,20,15,11]
# Astronomical numbering. The first stop is the requested 200,000 BCE;
# its nearest available source represents approximately 200,051 BCE.
const YEARS:=[-199999,-188050,-148050,-130050,-123050,-113050,-68050,-28050,-23050,-18050,-13050,-9050]
const PERIODS:=["Saalien","Saalien","Saalien","Saalien","Eemian","Eemian / Weichselien transition","Weichselien","Late Weichselien","Late Weichselien","Late Weichselien","Deglaciation","Early Holocene transition"]
const CELLS:=400
const PITCH:=4000.0
const EDGE:=800000.0
const WIDE:=740000.0
const BRIDGE_END:=-8999
var manifest:Dictionary
var surface:=MeshInstance3D.new()
var material:=StandardMaterial3D.new()
var heights:Array[PackedFloat32Array]=[]
var textures:Array[ImageTexture]=[]
var positions:=PackedVector3Array()
var normals:=PackedVector3Array()
var uv:=PackedVector2Array()
var indices:=PackedInt32Array()
var selected_index:=-1
var ready_ok:=false

func _checked(root:String,spec:Dictionary,expected:int)->PackedByteArray:
	var path:=root+str(spec.name)
	var data:=FileAccess.get_file_as_bytes(path)
	if data.size()!=expected or int(spec.bytes)!=expected or FileAccess.get_sha256(path)!=str(spec.sha256):
		push_error("Invalid ice-age integration field "+path)
		return PackedByteArray()
	return data

func configure()->bool:
	var m=JSON.parse_string(FileAccess.get_file_as_string(ROOT+"regional.json"))
	if not m is Dictionary or m.get("format")!="flevo-lacus-reconciled-layers-v1" or m.scope!="regional" or m.anchors.size()!=AGES.size():
		return false
	if int(m.grid.cells)!=CELLS or int(m.grid.texture_cells)!=CELLS or float(m.grid.extent_m)!=2*EDGE or float(m.camera_radius_m)!=WIDE:
		return false
	for source in m.source_manifests:
		if FileAccess.get_sha256("res://"+source+"/manifest.json")!=str(m.source_manifests[source]):return false
	manifest=m
	for i in range(AGES.size()):
		var a:Dictionary=m.anchors[i]
		if a.id!="ice%d"%AGES[i] or a.date!="%d ka BP"%AGES[i]:return false
		for k in ["geography","vegetation","landform","ice"]:
			if _checked(ROOT,a.fields[k],CELLS*CELLS).is_empty():return false
		var hb:=_checked("res://"+str(a.height.root)+"/",a.height,(CELLS+1)*(CELLS+1)*4)
		var cb:=_checked(ROOT,a.views.Landscape,CELLS*CELLS*3)
		if hb.is_empty() or cb.is_empty():return false
		var h:=hb.to_float32_array()
		for y in h:
			if not is_finite(y) or y<0 or y>16000:return false
		heights.append(h)
		textures.append(ImageTexture.create_from_image(Image.create_from_data(CELLS,CELLS,false,Image.FORMAT_RGB8,cb)))
	# The source grid is east/south EPSG:3035. Convert it into the local
	# coordinates once, without changing the shared camera's geographic bearing.
	rotation.y=asin(0.060922688058304024)
	_create_topology()
	material.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
	material.roughness=1.0
	surface.material_override=material
	add_child(surface)
	select_anchor(0)
	ready_ok=selected_index==0
	return ready_ok

func _create_topology()->void:
	var n:=CELLS+1
	positions.resize(n*n)
	normals.resize(n*n)
	uv.resize(n*n)
	indices.resize(CELLS*CELLS*6)
	for z in range(n):
		for x in range(n):
			var k:=z*n+x
			positions[k]=Vector3(x*PITCH-EDGE,0,z*PITCH-EDGE)
			uv[k]=Vector2(float(x)/CELLS,float(z)/CELLS)
			if x<CELLS and z<CELLS:
				var i:=(z*CELLS+x)*6
				indices[i]=k
				indices[i+1]=k+1
				indices[i+2]=k+n
				indices[i+3]=k+1
				indices[i+4]=k+n+1
				indices[i+5]=k+n

func select_anchor(index:int)->void:
	if index<0 or index>=heights.size() or index==selected_index:return
	var n:=CELLS+1
	var h:=heights[index]
	for z in range(n):
		for x in range(n):
			var k:=z*n+x
			positions[k].y=h[k]
			var dx:float=(h[z*n+mini(x+1,CELLS)]-h[z*n+maxi(x-1,0)])/(PITCH*(mini(x+1,CELLS)-maxi(x-1,0)))
			var dz:float=(h[mini(z+1,CELLS)*n+x]-h[maxi(z-1,0)*n+x])/(PITCH*(mini(z+1,CELLS)-maxi(z-1,0)))
			normals[k]=Vector3(-dx,1,-dz).normalized()
	var arrays:Array=[]
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX]=positions
	arrays[Mesh.ARRAY_NORMAL]=normals
	arrays[Mesh.ARRAY_TEX_UV]=uv
	arrays[Mesh.ARRAY_INDEX]=indices
	var mesh:=ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	surface.mesh=mesh
	material.albedo_texture=textures[index]
	selected_index=index

func centre_height()->float:
	return heights[selected_index][200*(CELLS+1)+200]

static func nearest_anchor(date:float)->int:
	var best:=0
	for i in range(1,YEARS.size()):
		if absf(YEARS[i]-date)<absf(YEARS[best]-date):
			best=i
	return best

static func bridge_fraction(date:float)->float:
	return clampf((date-YEARS[-1])/float(BRIDGE_END-YEARS[-1]),0,1)

static func authored_radius(date:float)->float:
	var t:=bridge_fraction(date)
	var s:=t*t*(3.0-2.0*t)
	return exp(lerpf(log(WIDE),log(55500.0),s))
