extends "res://scripts/basin_region_05A.gd"
## All frames use the regional mesh, one coordinate frame and the old camera.
const ROOT_BCE:="res://data_lakes_05B/"
const DIGEST:="76ef84eb814c1881256dbad3ef112e5ee2e9e6fe1f1870b29064becc171c6f7f"
const LAKE_NAMES:={
	"north_lake":["Noordelijk meer",Vector3(-4864.,10.,-9344.)],
	"south_lake":["Zuidelijk meer",Vector3(-12800.,10.,10240.)]}
func configure()->bool:
	if not super.configure():return false
	if FileAccess.get_sha256(ROOT_BCE+"manifest.json")!=DIGEST:return false
	var meta=JSON.parse_string(FileAccess.get_file_as_string(ROOT_BCE+"manifest.json"))
	if not meta is Dictionary or meta.format!="flevo-lacus-lakes-v1":return false
	if meta.basin_manifest!=CHECKSUM or meta.source_manifest!=FileAccess.get_sha256("res://data_holocene/manifest.json"):return false
	var first:Dictionary=JSON.parse_string(FileAccess.get_file_as_string(PATH+"manifest.json"))
	if meta.grid!=first.grid or meta.join_sha256!=first.frames[0].sha256:return false
	var nx:=int(WIDE_GRID.z)+1
	var nz:=int(WIDE_GRID.w)+1
	# The intermediate -399 control is a timing scenario, not a source.
	var years:=[-1499,-499,-399,-249]
	if meta.frames.size()!=years.size():return false
	for i in range(years.size()-1,-1,-1):
		var row:Dictionary=meta.frames[i]
		if row.year!=years[i] or ((row.epoch==null)!=(i==2)):return false
		var path:String=ROOT_BCE+row.file
		var raw:=FileAccess.get_file_as_bytes(path)
		if raw.size()!=nx*nz*12 or FileAccess.get_sha256(path)!=row.sha256:return false
		var img:=Image.create_from_data(nx,nz,false,Image.FORMAT_RGBF,raw)
		if img==null:return false
		var layer:={"year":float(row.year),"samples":raw.to_float32_array(),"texture":ImageTexture.create_from_image(img)}
		broad.push_front(layer)
		frames.push_front(layer)
	for key in LAKE_NAMES:
		var l:=_label(LAKE_NAMES[key][0],Color("#d3f3f3"),15.)
		l.position=LAKE_NAMES[key][1]
		l.hide()
		labels[key]=l
	return true

func set_year(t:float)->void:
	super.set_year(t)
	if is_finite(t) and paint.shader!=GROUND_SHADER:
		paint.set_shader_parameter("old_peat_cover",1.-smoothstep(-249.,100.,year))

func project_frame(frame:Vector3,angle:float,depth:float)->void:
	super.project_frame(frame,angle,depth)
	var visibility:float=1.-smoothstep(-60.,30.,year)
	for key in LAKE_NAMES:
		var l:Label3D=labels[key]
		l.visible=visibility>0. and _framed(l.position,106.) and sample_at(l.position.x,l.position.z)<-200.
		if not l.visible:continue
		var p:=camera.unproject_position(l.position)
		var fade:=smoothstep(75.,112.,p.y)*(1.-smoothstep(601.,650.,p.y))
		l.pixel_size=14.6*camera.size/22960.
		l.modulate.a*=visibility*fade
		l.outline_modulate.a*=visibility*fade
