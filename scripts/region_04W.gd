extends "res://scripts/eastern_region_04V.gd"
## An additional admitted reconstruction on the exact same regional grid.
## The source does not give a new shore for every displayed year.
const EXTRA:="res://data_regional_04W/"
func configure()->bool:
	if not super.configure():return false
	var meta=JSON.parse_string(FileAccess.get_file_as_string(EXTRA+"manifest.json"))
	if not meta is Dictionary or meta.format!="flevo-lacus-regional-extension-v1":return false
	if meta.grid!=spec.grid or meta.base_manifest_sha256!=FileAccess.get_sha256(DATA+"manifest.json"):return false
	if meta.previous.sha256!=spec.frames.back().sha256:return false
	var f:Dictionary=meta.frames[0]
	var path:String=EXTRA+str(f.file)
	var data:=FileAccess.get_file_as_bytes(path)
	if f.year!=1600 or data.size()!=NX*NZ*12 or FileAccess.get_sha256(path)!=f.sha256:return false
	var raw:=Image.create_from_data(NX,NZ,false,Image.FORMAT_RGBF,data)
	if raw==null:return false
	frames.append({"year":1600.,"samples":data.to_float32_array(),"texture":ImageTexture.create_from_image(raw)})
	for s in spec.places:
		if s.stop==1501:s.stop=1601
	return true

func symbol_scale(s:Dictionary)->float:
	var limit:=float({"urk":.50,"f2":.13,"kuin":.40}.get(s.id,1.))
	return super.symbol_scale(s)*lerpf(1.,limit,clampf((year-1500.)/100.,0.,1.))

func set_year(value:float)->void:
	if not is_finite(value):return
	if value<=1500:
		super.set_year(value)
		return
	var t:=minf(value,1600.)
	if t==year:return
	year=t
	var k:=frames.size()-2
	if index!=k:
		index=k
		paint.set_shader_parameter("earlier",frames[k].texture)
		paint.set_shader_parameter("later",frames[k+1].texture)
	phase=inverse_lerp(1500.,1600.,t)
	paint.set_shader_parameter("phase",phase)
	_update_markers()

# Only anchors on regional Urk are used to frame the move. No conversion
# between these metres and the smaller, unregistered sculpture is defined.
func urk_frame()->Vector3:
	var t:=clampf(inverse_lerp(1400.,1500.,year),0.,1.)
	var u:=clampf(inverse_lerp(1500.,1600.,year),0.,1.)
	return Vector3(lerpf(220.,555.,t),lerpf(lerpf(4240.,2880.,t),1780.,u),-250.)

# Project before placing markers so their clipping uses the actual heading.
func _frame_camera(centre:Vector3,angle:float,distance:float,_northern:bool)->void:
	camera.position=centre+Vector3(0,sin(angle),cos(angle))*distance
	camera.rotation=Vector3(-angle,0,0)

func project_frame(frame:Vector3,angle:float,depth:float)->void:
	framing=frame
	var focus:=Vector3(frame.x,0,frame.z)
	camera.size=frame.y
	_frame_camera(focus,angle,50000.,false)
	_update_markers()
	north.hide()
	var text_alpha:=1.-smoothstep(.24,.40,depth)
	for l in labels.values():
		l.modulate.a=text_alpha
		l.outline_modulate.a=text_alpha
	river.modulate.a=text_alpha
	river.outline_modulate.a=text_alpha
	for node in symbols.values():
		var fade:=smoothstep(.22,.40,depth)
		if fade>=.9999:node.hide()
		else:node.scale*=maxf(.0001,1.-fade)
