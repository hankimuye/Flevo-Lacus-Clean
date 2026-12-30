extends "res://scripts/lakes_region_05B.gd"
## The first two surfaces and the auxiliary landscape types use exactly
## the pre-existing origin, pitch, triangles, camera and timeline phase.
const TIDES:="res://data_tides_05C/"
const VERIFIED:="b267d05ca826516e020b273b714ae36b41f9d1541fad9587a186d090205f68d1"
const ZONE_YEARS:=[-3849,-2749,-1499,-499,-399,-249,100,800]
var zones:Array[ImageTexture]=[]
var timing:Array[Dictionary]=[]

func configure()->bool:
	if not super.configure():return false
	if FileAccess.get_sha256(TIDES+"manifest.json")!=VERIFIED:return false
	var meta=JSON.parse_string(FileAccess.get_file_as_string(TIDES+"manifest.json"))
	var previous=JSON.parse_string(FileAccess.get_file_as_string(ROOT_BCE+"manifest.json"))
	if not meta is Dictionary or meta.format!="flevo-lacus-tides-v1":return false
	if meta.preceding_manifest!=DIGEST or meta.join!=previous.frames[0].sha256 or meta.grid!=previous.grid:return false
	if meta.frames.size()!=ZONE_YEARS.size():return false
	for i in range(meta.frames.size()-1,-1,-1):
		var row:Dictionary=meta.frames[i]
		if row.year!=ZONE_YEARS[i] or (row.epoch==null)!=(row.year==-399):return false
		if row.has("surface")!=(i<2) or not _load_fields(TIDES,row):return false
	for i in ZONE_YEARS.size():
		if frames[i].year!=ZONE_YEARS[i] or broad[i].year!=ZONE_YEARS[i]:return false
	return true

func _bind_frames(k:int)->void:
	super._bind_frames(k)
	if paint.shader==GROUND_SHADER or zones.is_empty():return
	paint.set_shader_parameter("use_timing",k<timing.size())
	if k<timing.size():paint.set_shader_parameter("front_clock",timing[k].texture)
	if k<zones.size():
		paint.set_shader_parameter("types_a",zones[k])
		paint.set_shader_parameter("types_b",zones[mini(k+1,zones.size()-1)])

func set_year(t:float)->void:
	super.set_year(t)
	if paint.shader==GROUND_SHADER or not is_finite(t):return
	# National classes stop at 800. The regional 900 source uses a different key.
	paint.set_shader_parameter("type_amount",1.-smoothstep(800.,900.,year))

func project_frame(frame:Vector3,angle:float,depth:float)->void:
	super.project_frame(frame,angle,depth)
	# Do not call a tidal channel or a small precursor lake a Flevo lake.
	for key in LAKE_NAMES:
		var l:Label3D=labels[key]
		if year<= -1559.:l.hide()
		elif l.visible:
			var alpha:=smoothstep(-1559.,-1499.,year)
			l.modulate.a*=alpha
			l.outline_modulate.a*=alpha

# Match the shader at the vertices before interpolating on a triangle.
func _shore_at(cell:int)->float:
	var a:float=broad[index].samples[cell*3]
	var b:float=broad[index+1].samples[cell*3]
	var s:float=timing[index].raw[cell*4]/255.
	if s==0.:return lerpf(a,b,phase)
	if phase<s:return a*(s-phase)/s
	return b*(phase-s)/(1.-s)

func sample_at(x:float,z:float,channel:int=0)->float:
	if channel!=0 or index<0 or index>=timing.size():return super.sample_at(x,z,channel)
	var xx:=clampf((x-WIDE_GRID.x)/STEP,0.,WIDE_GRID.z-.0001)
	var zz:=clampf((z-WIDE_GRID.y)/STEP,0.,WIDE_GRID.w-.0001)
	var nx:=int(WIDE_GRID.z)+1
	var k:=floori(zz)*nx+floori(xx)
	var u:=xx-floorf(xx)
	var v:=zz-floorf(zz)
	if u+v<=1.:return (1.-u-v)*_shore_at(k)+u*_shore_at(k+1)+v*_shore_at(k+nx)
	return (u+v-1.)*_shore_at(k+nx+1)+(1.-v)*_shore_at(k+1)+(1.-u)*_shore_at(k+nx)


# Additional early intervals use the same format and must be prepended
# in reverse chronological order. A previous field is never overwritten.
func _retain_field(_epoch:int,_bytes:PackedByteArray,_form:bool)->void:
	pass

func _load_fields(directory:String,row:Dictionary)->bool:
	var nx:=int(WIDE_GRID.z)+1
	var nz:=int(WIDE_GRID.w)+1
	var path:String=directory+row.zones.file
	var bytes:=FileAccess.get_file_as_bytes(path)
	if bytes.size()!=nx*nz*3 or FileAccess.get_sha256(path)!=row.zones.sha256:return false
	var map:=Image.create_from_data(nx,nz,false,Image.FORMAT_RGB8,bytes)
	if map==null:return false
	_retain_field(row.year,bytes,false)
	zones.push_front(ImageTexture.create_from_image(map))
	if not row.has("surface"):return true
	path=directory+row.timing.file
	bytes=FileAccess.get_file_as_bytes(path)
	if bytes.size()!=nx*nz*4 or FileAccess.get_sha256(path)!=row.timing.sha256:return false
	var clock:=Image.create_from_data(nx,nz,false,Image.FORMAT_RGBA8,bytes)
	if clock==null:return false
	timing.push_front({"texture":ImageTexture.create_from_image(clock),"raw":bytes})
	path=directory+row.surface.file
	bytes=FileAccess.get_file_as_bytes(path)
	if bytes.size()!=nx*nz*12 or FileAccess.get_sha256(path)!=row.surface.sha256:return false
	var surface:=Image.create_from_data(nx,nz,false,Image.FORMAT_RGBF,bytes)
	if surface==null:return false
	var layer:={"year":float(row.year),"samples":bytes.to_float32_array(),"texture":ImageTexture.create_from_image(surface)}
	broad.push_front(layer)
	frames.push_front(layer)
	return true
