extends "res://scripts/dated_ice_surface.gd"
## Compatible Krapp pairs, including pair-specific fields for the ice-free 125 ka anchor.
const EARLIER_ROOT:="res://data_earlier_ice_motion/"
const EARLIER_INDICES:=[0,1,3,4,5,6,7]
const EARLIER_PAIRS:=[0,3,4,5,6]
var earlier_fields:Dictionary={}
var earlier_backgrounds:Dictionary={}
var earlier_pairs:Dictionary={}
var earlier_motion_manifest:Dictionary

func _load_pair_field(spec:Dictionary)->Dictionary:
	var dc:=_checked(EARLIER_ROOT,spec.cell_distance,CELLS*CELLS*4)
	var vf:=_checked(EARLIER_ROOT,spec.vertex_field,(CELLS+1)*(CELLS+1)*16)
	if dc.is_empty() or vf.is_empty():return {}
	var p:=(200*(CELLS+1)+200)*16
	return {"cell":ImageTexture.create_from_image(Image.create_from_data(CELLS,CELLS,false,Image.FORMAT_RF,dc)),
		"vertex":ImageTexture.create_from_image(Image.create_from_data(CELLS+1,CELLS+1,false,Image.FORMAT_RGBAF,vf)),
		"centre":Vector2(vf.decode_float(p),vf.decode_float(p+4))}

func configure()->bool:
	if not super.configure():return false
	ready_ok=false
	var m=JSON.parse_string(FileAccess.get_file_as_string(EARLIER_ROOT+"manifest.json"))
	if not m is Dictionary or m.get("format")!="flevo-lacus-krapp-motion-v1" or int(m.cells)!=CELLS or float(m.pitch_m)!=PITCH or m.anchors.size()!=EARLIER_INDICES.size() or m.intervals.size()!=EARLIER_PAIRS.size():return false
	if FileAccess.get_sha256(ROOT+"regional.json")!=str(m.regional_sha256):return false
	for source in ["data_saalien","data_weichselien"]:
		if m.source_manifests.get(source)!=manifest.source_manifests.get(source):return false
	if float(m.max_display_height)!=16000.0 or float(m.ramp_distance)!=120000.0 or m.ice_rgb!=manifest.ice_overlay_rgb:return false
	earlier_motion_manifest=m
	for n in range(EARLIER_INDICES.size()):
		var i:int=EARLIER_INDICES[n]
		var a:Dictionary=m.anchors[n]
		if int(a.index)!=i or int(a.age_ka)!=AGES[i] or int(a.year)!=YEARS[i] or a.source_id!="KRAPP_MASK" or a.source_ice_sha256!=manifest.anchors[i].fields.ice.sha256:return false
		if manifest.anchors[i].source!="Krapp et al. 2021 climate mask":return false
		var bg:=_checked(EARLIER_ROOT,a.background,CELLS*CELLS*3)
		if bg.is_empty():return false
		earlier_backgrounds[i]=ImageTexture.create_from_image(Image.create_from_data(CELLS,CELLS,false,Image.FORMAT_RGB8,bg))
		if i!=4:
			var field:=_load_pair_field(a)
			if field.is_empty() or int(a.ice_cells)<=0:return false
			earlier_fields[i]=field
		elif int(a.ice_cells)!=0:return false
	for n in range(EARLIER_PAIRS.size()):
		var k:int=EARLIER_PAIRS[n]
		var pair:Dictionary=m.intervals[n]
		if int(pair.left_index)!=k or int(pair.right_index)!=k+1 or int(pair.from_ka)!=AGES[k] or int(pair.to_ka)!=AGES[k+1]:return false
		var a:Dictionary=earlier_fields.get(k,{})
		var b:Dictionary=earlier_fields.get(k+1,{})
		if k in [3,4]:
			if not pair.empty_policy is Dictionary or int(pair.empty_policy.empty_index)!=4 or float(pair.empty_policy.shift_m)<=0:return false
			var empty_field:=_load_pair_field(pair.empty_policy)
			if k==3:b=empty_field
			else:a=empty_field
		elif pair.empty_policy!=null:return false
		if a.is_empty() or b.is_empty():return false
		earlier_pairs[k]=[a,b]
	ready_ok=true
	return true

static func earlier_interval(date:float)->int:
	for k in EARLIER_PAIRS:
		if date>YEARS[k] and date<YEARS[k+1]:return k
	return -1

func select_motion(date:float)->void:
	var k:=earlier_interval(date)
	if k<0:
		super.select_motion(date)
		return
	if not ready_ok:return
	var t:float=(date-YEARS[k])/float(YEARS[k+1]-YEARS[k])
	var bg:=k if t<=0.5 else k+1
	if motion_left_index!=k:
		var pair:Array=earlier_pairs[k]
		motion_material.set_shader_parameter("cell_a",pair[0].cell)
		motion_material.set_shader_parameter("cell_b",pair[1].cell)
		motion_material.set_shader_parameter("vertex_a",pair[0].vertex)
		motion_material.set_shader_parameter("vertex_b",pair[1].vertex)
		motion_left_index=k
	if motion_background_index!=bg:
		motion_material.set_shader_parameter("background_map",earlier_backgrounds[bg])
		motion_background_index=bg
	motion_fraction=t
	motion_date=date
	motion_material.set_shader_parameter("fraction",t)
	moving_active=true
	surface.visible=false
	motion_surface.visible=true

func centre_height()->float:
	if not moving_active or not earlier_pairs.has(motion_left_index):return super.centre_height()
	var pair:Array=earlier_pairs[motion_left_index]
	var a:Vector2=pair[0].centre
	var b:Vector2=pair[1].centre
	var v:=a.lerp(b,motion_fraction)
	return 16000.0*smoothstep(0.0,120000.0,v.x)*smoothstep(0.0,2000.0,v.y)
