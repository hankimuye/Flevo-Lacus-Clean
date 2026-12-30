extends "res://scripts/tidal_region_05C.gd"
## Older RCE surfaces on the existing regional mesh.
const EARLY_DIR:="res://data_valleys_05D/"
const EARLY_HASH:="45d6dddfa8df92d23ab12a2a7e9a017ee54deea3f9f313ffb9e8c832b4b8afd2"
const ANCHORS:=[-8999,-5499,-3849]
var forms:Array[ImageTexture]=[]

func configure()->bool:
	if not super.configure():return false
	if FileAccess.get_sha256(EARLY_DIR+"manifest.json")!=EARLY_HASH:return false
	var meta=JSON.parse_string(FileAccess.get_file_as_string(EARLY_DIR+"manifest.json"))
	var old=JSON.parse_string(FileAccess.get_file_as_string(TIDES+"manifest.json"))
	if not meta is Dictionary or meta.format!="flevo-lacus-valleys-v1":return false
	if meta.preceding_manifest!=VERIFIED or meta.source_manifest!=FileAccess.get_sha256("res://data_holocene/manifest.json"):return false
	if meta.grid!=old.grid or meta.surface_join!=old.frames[0].surface.sha256 or meta.zones_join!=old.frames[0].zones.sha256:return false
	if meta.frames.size()!=ANCHORS.size():return false
	for i in range(2,-1,-1):
		var row:Dictionary=meta.frames[i]
		if row.year!=ANCHORS[i] or row.epoch!=row.year-1:return false
		var path:String=EARLY_DIR+row.forms.file
		var bytes:=FileAccess.get_file_as_bytes(path)
		if bytes.size()!=1025*865*4 or FileAccess.get_sha256(path)!=row.forms.sha256:return false
		var img:=Image.create_from_data(1025,865,false,Image.FORMAT_RGBA8,bytes)
		if img==null:return false
		_retain_field(row.year,bytes,true)
		forms.push_front(ImageTexture.create_from_image(img))
		if i<2 and not _load_fields(EARLY_DIR,row):return false
	for i in ANCHORS.size():
		if frames[i].year!=ANCHORS[i] or broad[i].year!=ANCHORS[i]:return false
	for i in ZONE_YEARS.size():
		if frames[i+2].year!=ZONE_YEARS[i]:return false
	# A broad landscape name, without tracing a channel.
	var nameplate:=_label("Dal van de Oer-Vecht",Color("#fff0d3"),15.)
	nameplate.position=Vector3(-23808.,75.,7424.)
	nameplate.hide()
	labels["valley"]=nameplate
	return true

func project_frame(frame:Vector3,angle:float,depth:float)->void:
	super.project_frame(frame,angle,depth)
	var l:Label3D=labels.valley
	var fade:float=(1.-smoothstep(-7300.,-6799.,year))*smoothstep(42500.,55000.,camera.size)
	l.visible=fade>0. and _framed(l.position,130.)
	if l.visible:
		l.pixel_size=15.2*camera.size/22960.
		l.modulate.a*=fade
		l.outline_modulate.a*=fade

func _bind_frames(k:int)->void:
	super._bind_frames(k)
	if paint.shader==GROUND_SHADER:return
	paint.set_shader_parameter("long_clock",k==0)
	if k>=forms.size():return
	paint.set_shader_parameter("forms_a",forms[k])
	paint.set_shader_parameter("forms_b",forms[mini(k+1,forms.size()-1)])

func set_year(t:float)->void:
	super.set_year(t)
	if is_finite(t) and paint.shader!=GROUND_SHADER:
		paint.set_shader_parameter("valley_amount",1.-smoothstep(-3849.,-2749.,year))

# In 9000–5500 BCE R and G store a 16-bit phase for the advancing water.
func _shore_at(cell:int)->float:
	if index!=0:return super._shore_at(cell)
	var raw:PackedByteArray=timing[0].raw
	var threshold:float=(raw[cell*4]*256+raw[cell*4+1])/65535.
	var a:float=broad[0].samples[cell*3]
	var b:float=broad[1].samples[cell*3]
	if threshold==0.:return lerpf(a,b,phase)
	if phase<threshold:return a*(threshold-phase)/threshold
	return b*(phase-threshold)/(1.-threshold)
