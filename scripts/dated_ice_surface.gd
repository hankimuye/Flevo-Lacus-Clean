extends "res://scripts/integrated_ice_surface.gd"
## Adds illustrative motion only between the four compatible DATED-1 states.
const MOTION_ROOT:="res://data_ice_motion/"
const FIRST_INDEX:=8
const MOTION_AGES:=[25,20,15,11]
var motion_surface:=MeshInstance3D.new()
var motion_material:=ShaderMaterial.new()
var cell_fields:Array[ImageTexture]=[]
var vertex_fields:Array[ImageTexture]=[]
var backgrounds:Array[ImageTexture]=[]
var centre_fields:Array[Vector2]=[]
var motion_manifest:Dictionary
var moving_active:=false
var motion_left_index:=-1
var motion_background_index:=-1
var motion_fraction:=0.0
var motion_date:=0.0

func configure()->bool:
	if not super.configure():return false
	ready_ok=false
	var m=JSON.parse_string(FileAccess.get_file_as_string(MOTION_ROOT+"manifest.json"))
	if not m is Dictionary or m.get("format")!="flevo-lacus-dated1-motion-v1" or int(m.cells)!=CELLS or float(m.pitch_m)!=PITCH or m.anchors.size()!=MOTION_AGES.size():
		return false
	if FileAccess.get_sha256(ROOT+"regional.json")!=str(m.regional_sha256) or FileAccess.get_sha256("res://data_weichselien/manifest.json")!=str(m.weichselien_sha256):return false
	if float(m.max_display_height)!=16000.0 or float(m.ramp_distance)!=120000.0 or m.ice_rgb!=manifest.ice_overlay_rgb:return false
	motion_manifest=m
	for i in range(MOTION_AGES.size()):
		var a:Dictionary=m.anchors[i]
		if int(a.age_ka)!=MOTION_AGES[i] or int(a.year)!=YEARS[FIRST_INDEX+i] or a.source_id!="DATED1_MC" or a.source_ice_sha256!=manifest.anchors[FIRST_INDEX+i].fields.ice.sha256:
			return false
		var dc:=_checked(MOTION_ROOT,a.cell_distance,CELLS*CELLS*4)
		var vf:=_checked(MOTION_ROOT,a.vertex_field,(CELLS+1)*(CELLS+1)*16)
		var bg:=_checked(MOTION_ROOT,a.background,CELLS*CELLS*3)
		if dc.is_empty() or vf.is_empty() or bg.is_empty():return false
		cell_fields.append(ImageTexture.create_from_image(Image.create_from_data(CELLS,CELLS,false,Image.FORMAT_RF,dc)))
		vertex_fields.append(ImageTexture.create_from_image(Image.create_from_data(CELLS+1,CELLS+1,false,Image.FORMAT_RGBAF,vf)))
		backgrounds.append(ImageTexture.create_from_image(Image.create_from_data(CELLS,CELLS,false,Image.FORMAT_RGB8,bg)))
		var p:=(200*(CELLS+1)+200)*16
		centre_fields.append(Vector2(vf.decode_float(p),vf.decode_float(p+4)))
	# One immutable 3D mesh for every intermediate date.
	var flat:=positions.duplicate()
	var up:=PackedVector3Array()
	up.resize(flat.size())
	up.fill(Vector3.UP)
	for i in range(flat.size()):
		flat[i].y=0.0
	var arrays:Array=[]
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX]=flat
	arrays[Mesh.ARRAY_NORMAL]=up
	arrays[Mesh.ARRAY_TEX_UV]=uv
	arrays[Mesh.ARRAY_INDEX]=indices
	var mesh:=ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	motion_surface.mesh=mesh
	motion_surface.custom_aabb=AABB(Vector3(-EDGE,0,-EDGE),Vector3(EDGE*2,16000,EDGE*2))
	motion_material.shader=preload("res://shaders/dated_ice_motion.gdshader")
	motion_material.set_shader_parameter("ice_colour",Color8(int(m.ice_rgb[0]),int(m.ice_rgb[1]),int(m.ice_rgb[2])))
	motion_surface.material_override=motion_material
	motion_surface.visible=false
	add_child(motion_surface)
	ready_ok=true
	return true

static func is_intermediate(date:float)->bool:
	return date>YEARS[FIRST_INDEX] and date<YEARS[-1] and not YEARS.has(int(date))

func select_anchor(index:int)->void:
	# Preserve the archived reference mesh and texture exactly at all anchors.
	super.select_anchor(index)
	moving_active=false
	motion_surface.visible=false
	surface.visible=true

func select_motion(date:float)->void:
	if not ready_ok or not is_intermediate(date):return
	var k:=FIRST_INDEX
	while k<YEARS.size()-2 and date>=YEARS[k+1]:k+=1
	var t:float=(date-YEARS[k])/float(YEARS[k+1]-YEARS[k])
	var bg:=k if t<=0.5 else k+1
	var a:=k-FIRST_INDEX
	if motion_left_index!=k:
		motion_material.set_shader_parameter("cell_a",cell_fields[a])
		motion_material.set_shader_parameter("cell_b",cell_fields[a+1])
		motion_material.set_shader_parameter("vertex_a",vertex_fields[a])
		motion_material.set_shader_parameter("vertex_b",vertex_fields[a+1])
		motion_left_index=k
	if motion_background_index!=bg:
		motion_material.set_shader_parameter("background_map",backgrounds[bg-FIRST_INDEX])
		motion_background_index=bg
	motion_fraction=t
	motion_date=date
	motion_material.set_shader_parameter("fraction",t)
	moving_active=true
	surface.visible=false
	motion_surface.visible=true

func centre_height()->float:
	if not moving_active:return super.centre_height()
	var k:=motion_left_index-FIRST_INDEX
	var v:=centre_fields[k].lerp(centre_fields[k+1],motion_fraction)
	return 16000.0*smoothstep(0.0,120000.0,v.x)*smoothstep(0.0,2000.0,v.y)
