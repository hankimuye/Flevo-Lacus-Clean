extends "res://scripts/glacial_region_05E.gd"
## Keep the same material, surface, camera and number of GL samplers.
const MODEL_START:=-130050.
const MODEL_DIR:="res://data_weichsel_05F/"
const MODEL_HASH:="63fdf500b09f2a9f268ea16bcfd9c26ac1b60ba5e914859c4c7c9ed4a4b5d769"
var climate:ImageTexture
var climate_index:=-1.
var tile_ids:=PackedInt32Array()

func configure()->bool:
	if not super.configure():return false
	var path:=MODEL_DIR+"manifest.json"
	if FileAccess.get_sha256(path)!=MODEL_HASH:return false
	var meta=JSON.parse_string(FileAccess.get_file_as_string(path))
	if not meta is Dictionary or meta.format!="flevo-weichsel-v1" or meta.glacial!=HASH:return false
	if meta.frames.size()!=108 or meta.grid.cells!=400 or meta.grid.extent_m!=1600000:return false
	for i in 108:
		var frame:Dictionary=meta.frames[i]
		if frame.ka_bp!=132-i or frame.year!=MODEL_START+1000.*i or frame.tile<0 or frame.tile>99:return false
		if frame.ice_source!=("Krapp" if i<107 else "DATED-1"):return false
		tile_ids.append(int(frame.tile))
	path=MODEL_DIR+meta.atlas.file
	var data:=_grid(path,meta.atlas.sha256)
	if data.size()!=4000*4000*4:return false
	var img:=Image.create_from_data(4000,4000,false,Image.FORMAT_RGH,data)
	if not img:return false
	climate=_north_texture(img,10)
	return climate!=null

func _release_climate()->void:
	if climate_index<0.:return
	climate_index=-1.
	paint.set_shader_parameter("climate_pair",Vector4(-1.,0.,0.,0.))
	paint.set_shader_parameter("ages",ages)

func end_overview()->void:
	_release_climate()
	super.end_overview()

func set_year(t:float)->void:
	if not is_finite(t):return
	if t>=FIRST:_release_climate()
	super.set_year(t)
	if t>=FIRST or not installed:return
	year=maxf(t,MODEL_START)
	if climate_index<0.:paint.set_shader_parameter("ages",climate)
	climate_index=(year-MODEL_START)/1000.
	var i:=mini(106,floori(climate_index))
	# Ease the final signed-distance transition between the two sources.
	var part:=climate_index-i
	if i==106:
		part=smoothstep(0.,1.,part)
	else:
		# Neighbours come only from the Krapp sequence. Duplicate the
		# endpoints so that the slope vanishes at the source change.
		paint.set_shader_parameter("climate_outer",Vector2(tile_ids[maxi(0,i-1)],tile_ids[mini(106,i+2)]))
	paint.set_shader_parameter("climate_pair",Vector4(tile_ids[i],tile_ids[i+1],part,1. if i==106 else 0.))
