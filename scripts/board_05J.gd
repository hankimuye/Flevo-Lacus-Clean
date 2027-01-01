extends "res://scripts/board_05I.gd"
## Modern Urk occupies only the measured local footprint. All dates keep
## the same PlaneMesh, camera, viewport, material and projected coordinates.
const Urban=preload("res://scripts/urban_05J.gd")
const TODAY_URK:=Vector3(525.,1480.,75.)
const HARBOUR:=Vector3(280.,957.,273.)
const WATER_FILE:="res://data_terrain_05J/modern.rgf"
const WATER_SHA:="570151f877af5336388e0c1576ec05b7b76b4fe55d2f321a5c557b8236f5fb68"
const TOWN_FILE:="res://data_wijken_05J/wijken.rgba"
const TOWN_SHA:="c7026117f79610de5385a333bc9d2ee1c7275ea49c7ac04adbf24ed1f3af7939"
const ARRIVAL:=.68
var urban:=Urban.new()
var present_phase:=0.
var reveal:=0.
var present_position:=0.
var coast_weight:=0.
var local_textures:Dictionary={}
var prior_textures:Dictionary={}

func setup(base,works)->bool:
	if not super.setup(base,works):return false
	var coast:=FileAccess.get_file_as_bytes(WATER_FILE)
	var neighbourhood:=FileAccess.get_file_as_bytes(TOWN_FILE)
	if coast.size()!=1025*1025*8 or FileAccess.get_sha256(WATER_FILE)!=WATER_SHA:return false
	if neighbourhood.size()!=2049*2049*4 or FileAccess.get_sha256(TOWN_FILE)!=TOWN_SHA:return false
	# These samplers normally hold two early tidal maps. The gl_compatibility
	# path therefore keeps the same sixteen texture units on the ground.
	local_textures.types_a=ImageTexture.create_from_image(Image.create_from_data(1025,1025,false,Image.FORMAT_RGF,coast))
	local_textures.types_b=ImageTexture.create_from_image(Image.create_from_data(2049,2049,false,Image.FORMAT_RGBA8,neighbourhood))
	if not urban.setup():return false
	urban.present(0.)
	return true

func attach(field)->void:
	if attached:return
	super.attach(field)
	# One anti-aliased target throughout the route, including roof edges.
	screen.msaa_3d=Viewport.MSAA_2X
	region.add_child(urban)

func _recent_layers(coast:float,buildings:float)->void:
	if coast!=coast_weight:
		if coast>0. and prior_textures.is_empty():
			for key in local_textures:
				prior_textures[key]=surface.get_shader_parameter(key)
				surface.set_shader_parameter(key,local_textures[key])
		elif coast==0.:
			for key in prior_textures:surface.set_shader_parameter(key,prior_textures[key])
			prior_textures.clear()
		coast_weight=coast
		surface.set_shader_parameter("modern_coast",coast)
		for item in embankments.fronts:item.mat.set_shader_parameter("modern_coast",coast)
	if buildings!=urban.amount:
		surface.set_shader_parameter("modern_buildings",buildings)
		urban.present(buildings)

func past(t:float)->void:
	present_position=0.
	present_phase=0.
	reveal=0.
	_recent_layers(0.,0.)
	super.past(t)

func display(t:float,first:Vector2,last:Vector2)->void:
	# A pause on the 2000 source, then a continuous change of map detail.
	# All building geometry belongs to the single present-day endpoint.
	present_phase=smoothstep(.10,ARRIVAL,present_position)
	reveal=smoothstep(ARRIVAL,.965,present_position)
	if present_phase==0.:_recent_layers(0.,0.)
	super.display(t,first,last)

func target()->Vector3:
	var source:=super.target()
	if present_position<=0. or mode not in ["follow","urk"]:return source
	return _flight(source,HARBOUR if mode=="urk" else TODAY_URK,smoothstep(.10,.97,present_position))

func _keep_survey()->bool:return false

func _survey_frame()->bool:
	return _keep_survey() or mode in ["wijken","hele_urk"]

func set_projection()->void:
	super.set_projection()
	if not attached or not in_works:return
	# Prevent the edges of the local survey from appearing at a wider scale.
	# Camera overrides keep the c.2000 regional context.
	if _survey_frame():
		_recent_layers(present_phase,reveal)
		return
	var local:=1.-smoothstep(1850.,6000.,current.y)
	var urban_frame:=1.-smoothstep(1570.,1840.,current.y)
	_recent_layers(present_phase*local,reveal*urban_frame)

func _tag(text:String,v:Vector3,offset:Vector2,point:bool=true,accent:bool=false,pt:int=16)->void:
	if text=="IJsselmeer" and coast_weight>0. and v.x> -1000.:
		v=v.lerp(Vector3(-310.,0.,63.),coast_weight*(1.-smoothstep(970.,1430.,current.y)))
	super._tag(text,v,offset,point,accent,pt)

func _captions()->void:
	super._captions()
	if muted or not in_works or coast_weight<.94:return
	var close:=1.-smoothstep(970.,1430.,current.y)
	_tag("Urkervaart",Vector3(lerpf(1280.,915.,close),0.,511.),Vector2(15.,-21.),false,false,16)
	_tag("Haven",Vector3(318.,0.,451.),Vector2.ZERO,false,false,16)
	if close>.78:_tag("Urkersluis",Vector3(661.,0.,495.),Vector2(-46.,-24.),true,false,15)
