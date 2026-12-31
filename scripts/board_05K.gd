extends "res://scripts/board_05J.gd"
## The same terrain, material and geographic origin from the island to the town.
const ISLE:=Vector3(620.,1510.,-176.)
const HYDRO:="res://data_polder_05K/polder.rgbaf"
const GROWTH:="res://data_growth_05K/growth.rgba"
const HYDRO_HASH:="c8839b6c2cf126f17ab8d3c3ac35d60c04bfc5e9ef7381a2541c5ceaecabcef9"
const GROWTH_HASH:="d93d4516aa0257987fd03b2c00f347771dfcc0775ef6124e999423c74b308fcd"
const YEARS:=[1850.,1924.,1942.,1950.,1960.,1975.,1990.,2000.]
var island_maps:Dictionary={}
var previous_maps:Dictionary={}
var island_focus:=0.
var _dyke_focus:=0.
var weights:=PackedFloat32Array()

# Locally align the polder with the last reach of the Westermeerdijk.
# Extend the signed inside field to that crest, ending beneath the
# 1924 shore. The dated coasts and 04C emergence order stay intact.
static func meet_urk(hydro:PackedByteArray,route:PackedVector3Array)->void:
	var head:=route[0]
	var bend:=route[1]
	for row in range(ceili(bend.z/8.),ceili(head.z/8.)):
		var z:=row*8.
		var crest:=lerpf(bend.x,head.x,inverse_lerp(bend.z,head.z,z))
		for col in range(-4,31):
			var offset:=((288+row)*513+168+col)*16+8
			var land:=minf(col*8.-crest,head.z-z)
			if land>hydro.decode_float(offset):hydro.encode_float(offset,land)

func setup(base,works)->bool:
	if not super.setup(base,works):return false
	var hydro:=FileAccess.get_file_as_bytes(HYDRO)
	var village:=FileAccess.get_file_as_bytes(GROWTH)
	if hydro.size()!=513*513*16 or FileAccess.get_sha256(HYDRO)!=HYDRO_HASH:return false
	if village.size()!=513*1026*4 or FileAccess.get_sha256(GROWTH)!=GROWTH_HASH:return false
	meet_urk(hydro,embankments.paths.urk_lemmer.pts)
	island_maps.ages=ImageTexture.create_from_image(Image.create_from_data(513,513,false,Image.FORMAT_RGBAF,hydro))
	island_maps.present_line=ImageTexture.create_from_image(Image.create_from_data(513,1026,false,Image.FORMAT_RGBA8,village))
	weights.resize(8)
	return true

func _use_island(active:bool)->void:
	if active==(not previous_maps.is_empty()):return
	if active:
		for key in island_maps:
			previous_maps[key]=surface.get_shader_parameter(key)
			surface.set_shader_parameter(key,island_maps[key])
	else:
		for key in previous_maps:
			# A direct time jump can already have rebound an ice texture.
			if surface.get_shader_parameter(key)==island_maps[key]:
				surface.set_shader_parameter(key,previous_maps[key])
		previous_maps.clear()
		island_focus=0.
		_lower_dikes(0.)
		surface.set_shader_parameter("island_mix",0.)
		surface.set_shader_parameter("island_focus",0.)

func past(t:float)->void:
	_use_island(false)
	super.past(t)

func _village(t:float)->void:
	var i:=0
	while i<6 and t>=YEARS[i+1]:i+=1
	var start:float=YEARS[i]
	# Hold the 1924 settlement until the closure of the Afsluitdijk.
	# Keep the newly drained land open through the war years.
	if i==1:start=dates[4]
	if i==2:start=1945.
	var a:=smoothstep(start,YEARS[i+1],t)
	weights.fill(0.)
	weights[i]=1.-a
	weights[i+1]=a
	surface.set_shader_parameter("early_growth",Vector4(weights[0],weights[1],weights[2],weights[3]))
	surface.set_shader_parameter("late_growth",Vector4(weights[4],weights[5],weights[6],weights[7]))
	surface.set_shader_parameter("island_year",t)
	surface.set_shader_parameter("coast_year",smoothstep(1850.,1924.,t))

func display(t:float,first:Vector2,last:Vector2)->void:
	if t<2000.:_village(t)
	super.display(t,first,last)

func _lower_dikes(amount:float)->void:
	if _dyke_focus==amount:return
	_dyke_focus=amount
	for item in embankments.fronts:
		if item.id in ["urk_lemmer","nop_south"]:
			item.mat.set_shader_parameter("old_urk",amount)

func _frame_island()->void:
	# Match the exact regional 1850 handover at wide scale. A visit to
	# the local frame uses the historical shoreline from its first year.
	island_focus=(1.-smoothstep(2200.,12500.,current.y))*(1.-smoothstep(2000.,6000.,Vector2(current.x,current.z).length()))
	surface.set_shader_parameter("island_mix",maxf(smoothstep(1850.,1860.,year),island_focus))
	surface.set_shader_parameter("island_focus",island_focus)
	_lower_dikes(island_focus*(1.-recent_phase))

func set_projection()->void:
	super.set_projection()
	if not attached or not in_works:return
	# The entire local patch lies outside the frame at either bridge.
	# Rebind only when the camera can actually see part of the patch.
	var in_frame:=absf(current.x-704.)<2112.+1.3*current.y and absf(current.z+256.)<2112.+1.3*current.y
	_use_island(year<2000. and in_frame)
	if not previous_maps.is_empty():_frame_island()

func target()->Vector3:
	var frame:=super.target()
	if year<=1850. or year>=2000. or dates.size()<18:return frame
	if mode=="urk":
		return _flight(ISLE,CLOSE_URK,smoothstep(1945.,2000.,year))
	if mode!="follow" or year<=dates[6] or year>=dates[9]:return frame
	# Rejoin the Wieringermeer before the breach. The original route to
	# the final gap in the eastern ring dike ends at NOP on 13 Dec 1940.
	if year<1941.65:return _flight(NOP,ISLE,smoothstep(dates[6],1941.65,year))
	return _flight(ISLE,WIER,smoothstep(1942.95,dates[9],year))

func _tag(text:String,v:Vector3,offset:Vector2,point:bool=true,accent:bool=false,pt:int=16)->void:
	if text=="Urk" and island_focus>0.:
		v=v.lerp(Vector3(204.,67.,-18.),island_focus)
		offset=offset.lerp(Vector2(-49.,-23.),island_focus)
	super._tag(text,v,offset,point,accent,pt)

func _captions()->void:
	super._captions()
	if muted or not in_works or year>=2000. or island_focus<.9:return
	if recent_phase>0.:return
	_tag("Zuiderzee" if year<dates[4] else "IJsselmeer",Vector3(-385.,0.,-325.),Vector2.ZERO,false,false,17)
	if year>=dates[8]:
		_tag("Noordoostpolder",Vector3(1310.,0.,-922.),Vector2.ZERO,false,false,16)
		_tag("Urkervaart",Vector3(1380.,0.,512.),Vector2(0.,-17.),false,false,15)
