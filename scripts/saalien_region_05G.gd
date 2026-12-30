extends "res://scripts/weichsel_region_05F.gd"
## Dated climate snapshots, undated glacial episode and a single return
## to the younger model. No conversion from the episode clock to years.
const SAAL_DIR:="res://data_saalien_05G/"
const SAAL_SHA:="b399602927ca7f748c683ba3815c5eebdf104dece8ba3a5893c9a575bba7be98"
const BEGIN:=-199999.
const LAST_MODEL:=-188050.
const URK_VIEW:=Vector3(830.,13800.,-1650.)
var saal_atlas:ImageTexture
var saal_index:=-1.
var stage:=-1.
var focus:=0.
var ridge:=0.
var margin:=-1200.

func configure()->bool:
	if not super.configure():return false
	var path:=SAAL_DIR+"manifest.json"
	if FileAccess.get_sha256(path)!=SAAL_SHA:return false
	var meta=JSON.parse_string(FileAccess.get_file_as_string(path))
	if not meta is Dictionary or meta.format!="flevo-saalien-v1" or meta.following!=MODEL_HASH:return false
	if meta.grid.cells!=400 or meta.grid.extent_m!=1600000 or meta.frames.size()!=14:return false
	for i in 14:
		if meta.frames[i].tile!=i or meta.frames[i].ka_bp!=(202-i if i<13 else 132):return false
	if meta.envelope.tile!=14 or meta.envelope.ice_samples!=87116 or meta.phase.auxiliary_tile!=15:return false
	path=SAAL_DIR+meta.atlas.file
	if FileAccess.get_sha256(path)!=meta.atlas.sha256:return false
	var data:=FileAccess.get_file_as_bytes(path)
	if data.size()!=1600*1600*4:return false
	var img:=Image.create_from_data(1600,1600,false,Image.FORMAT_RGH,data)
	if not img:return false
	saal_atlas=ImageTexture.create_from_image(img)
	return saal_atlas!=null

func _leave_saalien()->void:
	if saal_index<0. and stage<0.:return
	stage=-1.
	saal_index=-1.
	focus=0.
	ridge=0.
	margin=-1200.
	paint.set_shader_parameter("saale",Vector4(-1.,0.,0.,0.))
	paint.set_shader_parameter("climate_pair",Vector4(-1.,0.,0.,0.))
	paint.set_shader_parameter("ages",ages)

func end_overview()->void:
	_leave_saalien()
	super.end_overview()

func _start_saalien()->bool:
	if saal_index>=0. or stage>=0.:return true
	super.set_year(MODEL_START)
	if not installed:return false
	_release_climate()
	paint.set_shader_parameter("ages",saal_atlas)
	return true

func set_year(t:float)->void:
	if not is_finite(t):return
	if t>=MODEL_START:
		_leave_saalien()
		super.set_year(t)
		return
	if t>LAST_MODEL:
		# Legacy navigation has one slot for the MIS 6 composite envelope.
		# The live episode uses set_stage, never years within this gap.
		set_stage(.5)
		return
	if not _start_saalien():return
	year=maxf(t,BEGIN)
	stage=-1.
	focus=0.
	ridge=0.
	margin=-1200.
	# The first atlas entry rounds the archived 202 ka age to 200,000 BCE.
	saal_index=inverse_lerp(BEGIN,-199050.,year) if year< -199050. else 12.+(year-LAST_MODEL)/1000.
	var i:=mini(11,floori(saal_index))
	paint.set_shader_parameter("saale",Vector4(0.,0.,0.,0.))
	paint.set_shader_parameter("climate_pair",Vector4(i,i+1,saal_index-i,0.))
	paint.set_shader_parameter("climate_outer",Vector2(maxi(0,i-1),mini(12,i+2)))

static func front(p:float)->float:
	# Values are the old north-fed sweep costs relative to the central
	# four cells. Vary the playback pace to see the standstill at Urk.
	if p<.46:return lerpf(-1200.,340.,smoothstep(0.,.46,p))
	if p<.54:return 340.
	# Keep the front in view throughout the logarithmic camera flight.
	if p<.70:return -2.7+342.7*pow(1.-smoothstep(.54,.70,p),5.)
	if p<=.80:return -2.7
	if p<.84:return lerpf(-2.7,-6.,smoothstep(.80,.84,p))
	var v:=smoothstep(.84,.999,p)
	return -6.-55.*v-1139.*pow(v,5.8)

func set_stage(p:float)->void:
	if not is_finite(p) or not _start_saalien():return
	saal_index=-1.
	stage=clampf(p,0.,1.)
	year=-148050. # Fixed compatibility slot. No interpolated calendar value.
	margin=front(stage)
	focus=smoothstep(.54,.70,stage)*(1.-smoothstep(.84,.999,stage))
	ridge=smoothstep(.70,.80,stage)
	var anchor:=12. if stage<=.5 else 13.
	paint.set_shader_parameter("climate_pair",Vector4(anchor,anchor,0.,0.))
	paint.set_shader_parameter("saale",Vector4(1.,margin,focus,ridge))

func _northern_frame()->Vector3:
	return _interpolate(OVERVIEW,URK_VIEW,focus)

func project_frame(frame:Vector3,angle:float,depth:float)->void:
	super.project_frame(frame,angle,depth)
	if stage<0.:return
	# Move the text off the relief while preserving the geographic centre.
	labels.urk.position=Vector3(0.,400.,0.).lerp(Vector3(-1750.,380.,260.),focus)
