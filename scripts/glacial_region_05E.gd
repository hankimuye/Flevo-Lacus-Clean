extends "res://scripts/valley_region_05D.gd"
## One projected surface from the DATED-1 margin to the RCE relief.
const DIR:="res://data_glacial_05E/"
const HASH:="bf4db46a0eb84ca85027f4a285bd979318a9ce620f589c06839426b6b8d6ac3f"
const FIRST:=-23050.
const FINAL:=-9050.
const JOIN:=-8999.
# The largest DATED-1 distance is 1,725,824 m. In 64 m units it stays
# below 27,000 even when GLES substitutes RG16F for the requested RG32F.
const DATED_UNIT_M:=64.
const OVERVIEW:=Vector3(0.,800000.,-214000.)
var ages:ImageTexture
var modern:ImageTexture
var coast_on:=true
var ice_weight:=0.0
var source_part:=0.
var age_index:=0.
var installed:=false
var northern_labels:Dictionary={}

# Keep the original grid and its digest. Large atlases are stored as four
# row-aligned strips, then joined in memory without changing any sample.
func _grid(path:String, sha:String)->PackedByteArray:
	var data:=PackedByteArray()
	if FileAccess.file_exists(path):
		data=FileAccess.get_file_as_bytes(path)
	else:
		for i in 4:
			var stripe:=FileAccess.get_file_as_bytes(path+".strip"+str(i))
			if stripe.is_empty():return PackedByteArray()
			data.append_array(stripe)
	var digest:=HashingContext.new()
	digest.start(HashingContext.HASH_SHA256)
	digest.update(data)
	return data if digest.finish().hex_encode()==sha else PackedByteArray()

func _asset(item:Dictionary,size:int,format:Image.Format)->ImageTexture:
	var path:String=DIR+item.file
	var data:=_grid(path,item.sha256)
	if data.size()!=item.bytes:return null
	var img:=Image.create_from_data(size,size,false,format,data)
	if not img:return null
	if format==Image.FORMAT_RGF:return _north_texture(img,4)
	return ImageTexture.create_from_image(img)

func _north_texture(img:Image,columns:int)->ImageTexture:
	# The live region has already sampled the original metres for fauna
	# and labels. Scale signed floats in native code before the GPU upload.
	# Tile 15 holds dimensionless valley weights, not dated distances.
	if columns==4 and img.get_format()==Image.FORMAT_RGF:
		var valley:=Rect2i(1200,1200,400,400)
		var weights:=img.get_region(valley)
		img.adjust_bcs(1./DATED_UNIT_M,1.,1.)
		img.blit_rect(weights,Rect2i(Vector2i.ZERO,valley.size),valley.position)
	return ImageTexture.create_from_image(img)

func configure()->bool:
	if not super.configure():return false
	if FileAccess.get_sha256(DIR+"manifest.json")!=HASH:return false
	var meta=JSON.parse_string(FileAccess.get_file_as_string(DIR+"manifest.json"))
	if not meta is Dictionary or meta.format!="flevo-glacial-v1" or meta.valleys!=EARLY_HASH:return false
	if meta.frames.size()!=15 or meta.grid.cells!=400 or meta.grid.extent_m!=1600000:return false
	for i in 15:
		if meta.frames[i].ka_bp!=25-i or meta.frames[i].year!=FIRST+1000.*i:return false
	ages=_asset(meta.atlas,1600,Image.FORMAT_RGF)
	modern=_asset(meta.line,2048,Image.FORMAT_L8)
	if not ages or not modern:return false
	ground.custom_aabb=AABB(Vector3(-1030000.,-1000.,-1030000.),Vector3(2060000.,19000.,2060000.))
	for pair in [["Britse eilanden",Vector3(-471000.,17000.,-113000.)],["Noordzee van nu",Vector3(-183000.,17000.,-311000.)],["Scandinavië",Vector3(510000.,17000.,-465000.)]]:
		var plate:=_label(pair[0],Color("#fff9e9"),15.)
		plate.position=pair[1]
		plate.hide()
		northern_labels[pair[0]]=plate
	return true

func set_year(t:float)->void:
	if not is_finite(t):return
	if t>=JOIN:
		end_overview()
		super.set_year(t)
		return
	# Keep the RCE field at its actual first epoch. An ice mask is not
	# an earlier shoreline observation in the RCE sequence.
	super.set_year(JOIN)
	year=maxf(FIRST,t)
	if paint.shader==GROUND_SHADER:return
	if not installed:
		paint.set_shader_parameter("ages",ages)
		paint.set_shader_parameter("present_line",modern)
		installed=true
	age_index=clampf((year-FIRST)/1000.,0.,14.)
	source_part=clampf((year-FINAL)/(JOIN-FINAL),0.,1.)
	ice_weight=1.-smoothstep(.80,1.,source_part)
	paint.set_shader_parameter("ice_stop",age_index)
	paint.set_shader_parameter("valley_context",smoothstep(.18,.58,source_part))
	paint.set_shader_parameter("north_weight",ice_weight)

func end_overview()->void:
	if not installed or (ice_weight==0. and source_part==0.):return
	ice_weight=0.
	source_part=0.
	camera.far=235000.
	paint.set_shader_parameter("north_weight",0.)
	paint.set_shader_parameter("north_scale",1.)
	paint.set_shader_parameter("line_alpha",0.)
	for plate in northern_labels.values():plate.hide()

func _northern_frame()->Vector3:return OVERVIEW

func project_frame(frame:Vector3,angle:float,depth:float)->void:
	super.project_frame(frame,angle,depth)
	if year>=JOIN or not installed:return
	var target:=framing
	var u:=smoothstep(0.,.80,source_part)
	framing=_interpolate(_northern_frame(),target,u)
	var scale:=framing.y
	var d:=maxf(50000.,scale*1.06)
	var centre:=Vector3(framing.x,0.,framing.z)
	camera.size=scale
	camera.far=maxf(235000.,d*2.)
	_frame_camera(centre,angle,d,true)
	# Stretch the same vertex lattice. All lookups remain in world metres.
	paint.set_shader_parameter("north_scale",maxf(1.,scale/64000.))
	# Keep the mesh independent of heading, measure labels in visible metres.
	scale=camera.size
	paint.set_shader_parameter("map_metres",scale/549.)
	var fade:=smoothstep(115000.,415000.,scale)
	paint.set_shader_parameter("line_alpha",.80*fade if coast_on else 0.)
	for l in northern_labels.values():
		l.visible=fade>0. and _framed(l.position,102.) and (coast_on or l.text!="Noordzee van nu")
		l.pixel_size=14.7*scale/22960.
		var px:=camera.unproject_position(l.position)
		var edge:=minf(minf(px.x,1280.-px.x),minf(px.y+20.,740.-px.y))
		var readable:=fade*smoothstep(103.,170.,edge)
		l.modulate.a=readable
		l.outline_modulate.a=readable
	var label:Label3D=labels.urk
	label.pixel_size=17.4*scale/22960.
	var p:=camera.unproject_position(label.position)
	label.visible=p.x>=50. and p.x<=1230. and p.y>=30. and p.y<=690.
	if ice_weight>=1.:
		labels.sch.hide()
		labels.valley.hide()
	labels.sch.modulate.a*=1.-ice_weight
	labels.sch.outline_modulate.a*=1.-ice_weight
	labels.valley.modulate.a*=1.-ice_weight
	labels.valley.outline_modulate.a*=1.-ice_weight
