extends "res://scripts/region_04X.gd"
## Three wide 128 m grids connect to the existing regional sequence.
## 800 and 900 each have two storage windows with identical values in their intersection.
const PATH:="res://data_basin_05A/"
const CHECKSUM:="b21ed315ed20c0bdfd5371aef92c9c7f1df1c48b50f0a5cde4da8fcc4f87450b"
const WIDE_GRID:=Vector4(-73728.,-61824.,1024.,864.)
const OLD_GRID:=Vector4(X0,Z0,NX-1,NZ-1)
const LAKES:=Vector3(-13000.,62500.,-3600.)
const URK_BASIN:=Vector3(6050.,28000.,0.)
var broad:Array[Dictionary]=[]
var lock_amount:=0.

func configure()->bool:
	if not super.configure():return false
	if FileAccess.get_sha256(PATH+"manifest.json")!=CHECKSUM:return false
	var meta=JSON.parse_string(FileAccess.get_file_as_string(PATH+"manifest.json"))
	if not meta is Dictionary or meta.format!="flevo-lacus-basin-v1":return false
	if meta.frame_800_sha256!=spec.frames[0].sha256:return false
	if meta.frame_900_sha256!=spec.frames[1].sha256:return false
	var nx:=int(WIDE_GRID.z)+1
	var nz:=int(WIDE_GRID.w)+1
	for info in meta.frames:
		var file:String=PATH+info.file
		var bytes:=FileAccess.get_file_as_bytes(file)
		if bytes.size()!=nx*nz*12 or FileAccess.get_sha256(file)!=info.sha256:return false
		var img:=Image.create_from_data(nx,nz,false,Image.FORMAT_RGBF,bytes)
		if img==null:return false
		if info.year==800 or info.year==900:
			var offset:=Vector2i(meta.region_offset[0],meta.region_offset[1])
			if img.get_region(Rect2i(offset,Vector2i(NX,NZ))).get_data()!=frames[0 if info.year==800 else 1].samples.to_byte_array():return false
		broad.append({"year":float(info.year),"samples":bytes.to_float32_array(),"texture":ImageTexture.create_from_image(img)})
	if broad.size()!=3 or broad[0].year!=100. or broad[1].year!=800. or broad[2].year!=900.:return false
	frames.push_front(broad[0])
	return true

func _bind_frames(k:int)->void:
	if k+1<broad.size():
		paint.set_shader_parameter("shore_grid",WIDE_GRID)
		paint.set_shader_parameter("earlier",broad[k].texture)
		paint.set_shader_parameter("later",broad[k+1].texture)
	else:
		paint.set_shader_parameter("shore_grid",OLD_GRID)
		super._bind_frames(k)

func sample_at(x:float,z:float,channel:int=0)->float:
	if index<0 or index+1>=broad.size():return super.sample_at(x,z,channel)
	return _triangle(x,z,channel,WIDE_GRID.x,WIDE_GRID.y,1025,865,broad[index].samples,broad[index+1].samples)

func project_frame(frame:Vector3,angle:float,depth:float)->void:
	# Override the overview only. The existing camera moves to the same
	# site when a pupil follows Schokland, Kuinre or Urk across years.
	var weight:=smoothstep(13000.,FRAMES.region.y,frame.y)
	if year<900. and weight>0.:
		var pullback:float=(1.-smoothstep(185.,800.,year))*(1.-smoothstep(0.,1.,lock_amount))
		var goal:=_basin_view(pullback)
		var focus:=weight*(1.-smoothstep(800.,900.,year))
		if focus>0.:frame=_interpolate(frame,goal,focus)
	super.project_frame(_regional_view(frame),angle,depth)
	# The medieval label joins gradually while the coastline continues.
	if river.visible:
		var alpha:=smoothstep(900.,922.,year)*(1.-smoothstep(1190.,1210.,year))
		river.modulate.a*=alpha
		river.outline_modulate.a*=alpha

# Final regional crop, including dates on both sides of the grid handover.
func _regional_view(frame:Vector3)->Vector3:
	return frame

func _basin_view(pullback:float)->Vector3:
	return _interpolate(URK_BASIN,LAKES,pullback)

func _interpolate(a:Vector3,b:Vector3,w:float)->Vector3:
	if w<=0.:return a
	if w>=1.:return b
	var size:=exp(lerpf(log(a.y),log(b.y),w))
	return a.lerp(b,inverse_lerp(a.y,b.y,size))
