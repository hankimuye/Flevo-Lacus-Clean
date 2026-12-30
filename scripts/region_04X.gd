extends "res://scripts/region_04W.gd"
## Same sample geometry and sign convention. There is deliberately no
## intermediate regional observation between 1600 and the RCE 1850 grid.
const LATE:="res://data_regional_04X/"
var prints:Dictionary={}
const ICONS:={"urk":Vector2(256,-128),"sch":Vector2(12416,2176),"north":Vector2(12416,640),"south":Vector2(12160,3584)}
func configure()->bool:
	if not super.configure():return false
	var meta=JSON.parse_string(FileAccess.get_file_as_string(LATE+"manifest.json"))
	if not meta is Dictionary or meta.get("format")!="flevo-lacus-regional-extension-v2":return false
	if meta.grid!=spec.grid or meta.base_manifest_sha256!=FileAccess.get_sha256(EXTRA+"manifest.json"):return false
	if meta.previous.sha256!=FileAccess.get_sha256(EXTRA+"1600.rgbf"):return false
	var info:Dictionary=meta.frames[0]
	var raw:=FileAccess.get_file_as_bytes(LATE+"1850.rgbf")
	if info.year!=1850 or raw.size()!=NX*NZ*12 or info.sha256!=FileAccess.get_sha256(LATE+"1850.rgbf"):return false
	var img:=Image.create_from_data(NX,NZ,false,Image.FORMAT_RGBF,raw)
	if img==null:return false
	frames.append({"year":1850.,"samples":raw.to_float32_array(),"texture":ImageTexture.create_from_image(img)})
	for p in spec.places:
		if p.stop==1601 and p.id!="f2":p.stop=1851
		if p.id in ICONS:prints[p.id]=Vector2(p.x,p.z)
	return true

func set_year(value:float)->void:
	if not is_finite(value):return
	var t:=clampf(value,frames[0].year,1850.)
	if t==year and index>=0:return
	year=t
	var k:=0
	while k<frames.size()-2 and t>frames[k+1].year:k+=1
	if index!=k:
		index=k
		_bind_frames(k)
	phase=inverse_lerp(frames[k].year,frames[k+1].year,t)
	paint.set_shader_parameter("phase",phase)
	# Scale and move icons only to keep the symbols on the drawn land.
	# Restore the original coordinates exactly on returning to an earlier date.
	for p in spec.places:
		if not p.id in ICONS:continue
		var point:Vector2=prints[p.id].lerp(ICONS[p.id],clampf((t-1600.)/250.,0.,1.))
		p.x=point.x
		p.z=point.y
	_update_markers()

func _bind_frames(k:int)->void:
	paint.set_shader_parameter("earlier",frames[k].texture)
	paint.set_shader_parameter("later",frames[k+1].texture)

func symbol_scale(s:Dictionary)->float:
	var limit:=.40 if s.id in ["north","south"] else 1.
	return super.symbol_scale(s)*lerpf(1.,limit,clampf((year-1600.)/250.,0.,1.))

func urk_frame()->Vector3:
	var t:=smoothstep(1600.,1850.,year)
	return super.urk_frame().lerp(Vector3(800.,1650.,-330.),t)
