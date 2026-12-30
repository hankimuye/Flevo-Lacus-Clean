extends "res://scripts/glacial_board_05E.gd"
## The distance grid defines the shore. Ground elevation in metres affects
## the relief, never the decision whether a point is on dry land.
const LOCAL_GRID:="res://data_relief_05I/height_m.f32"
const LOCAL_HASH:="ea8a7000846fc32a30d17b9302310a4ec0bfcfd10dc6e9d103e6687b9723f88e"
const VISSERING:=Vector3(673.,22.,551.)
const CLOSE_URK:=Vector3(475.,1730.,-100.)
var approach_urk:=0.
var recent_phase:=0.
var reference_fields:Dictionary={}
var saved_fields:Dictionary={}
var close_weight:=0.

func _focus_amount(amount:float)->void:
	if close_weight==amount:return
	close_weight=amount
	surface.set_shader_parameter("local_focus",amount)
	for item in embankments.fronts:
		item.mat.set_shader_parameter("near_urk",amount)

func setup(base,works)->bool:
	if not super.setup(base,works):return false
	var bytes:=FileAccess.get_file_as_bytes(LOCAL_GRID)
	if bytes.size()!=257*257*4 or FileAccess.get_sha256(LOCAL_GRID)!=LOCAL_HASH:return false
	var heights:=Image.create_from_data(257,257,false,Image.FORMAT_RF,bytes)
	var dem:=ImageTexture.create_from_image(heights)
	surface.set_shader_parameter("local_dem",dem)
	for item in embankments.fronts:
		item.mat.set_shader_parameter("local_dem",dem)
	# The two ice-age sampler slots are idle throughout the works.
	reference_fields={"forms_a":base.class_textures[2000],"forms_b":base.height_textures[2000]}
	return true

func _reference(value:float)->void:
	if value>0. and saved_fields.is_empty():
		for key in reference_fields:
			saved_fields[key]=surface.get_shader_parameter(key)
			surface.set_shader_parameter(key,reference_fields[key])
	elif value<=0. and not saved_fields.is_empty():
		for key in saved_fields:surface.set_shader_parameter(key,saved_fields[key])
		saved_fields.clear()
	if value==recent_phase:return
	recent_phase=value
	surface.set_shader_parameter("recent_phase",recent_phase)
	if value<=0.:_focus_amount(0.)

func display(t:float,first:Vector2,last:Vector2)->void:
	_reference(smoothstep(dates[16],dates[17],t))
	super.display(t,first,last)

func past(t:float)->void:
	_reference(0.)
	approach_urk=0.
	super.past(t)

func target()->Vector3:
	if dates.size()<18 or year<=dates[16]:return super.target()
	if mode=="urk":return _flight(NEAR,CLOSE_URK,recent_phase)
	if mode!="follow":return super.target()
	var wide:=_flight(FLEVO,NOP,recent_phase)
	return _flight(wide,CLOSE_URK,smoothstep(0.,1.,approach_urk))

func set_projection()->void:
	super.set_projection()
	if not attached or not in_works or recent_phase<=0.:return
	# Refine at Urk only, independently of tilt and of the year slider.
	var focus:float=(1.-smoothstep(1800.,13500.,current.y))*(1.-smoothstep(1800.,6500.,Vector2(current.x,current.z).length()))
	_focus_amount(focus*recent_phase)

func _tag(text:String,v:Vector3,offset:Vector2,point:bool=true,accent:bool=false,pt:int=16)->void:
	if text=="Urk" and close_weight>0.:
		v=v.lerp(Vector3(0.,56.,0.),close_weight)
		offset=offset.lerp(Vector2(-33.,-14.),close_weight)
	super._tag(text,v,offset,point,accent,pt)

func _captions()->void:
	super._captions()
	if muted or not in_works or recent_phase<=0.:return
	if current.y<4800.:
		_tag("Gemaal Vissering",VISSERING,Vector2(78.,23.),true,false,16)
		_tag("IJsselmeer",Vector3(-550.,0.,-210.),Vector2.ZERO,false,false,17)
		_tag("Noordoostpolder",Vector3(1390.,0.,-940.),Vector2.ZERO,false,false,16)
