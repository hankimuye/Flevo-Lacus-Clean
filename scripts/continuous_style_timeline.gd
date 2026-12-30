extends "res://scripts/unified_style_timeline.gd"
## POC-03S: identical palette/material/lighting family for late relief stops.
## Original checked meshes and materials are retained for the optional prior view.
const COMMON_LAND:=Color("#719561")
const COMMON_COAST:=Color("#b9af7d")
# Not a fourth landscape type: retain the exact pre-existing estimated-height vertices.
const COMMON_ESTIMATE:=Color("#ad855d")
const COMMON_WATER:=Color("#477e99")
const PALETTES:=[["#70965b","#99a477","#b4a57a"],["#76965e","#9aab7a","#aea176"]]
const EXPECTED_COUNTS:=[[47522,1958,1393],[48575,18732,359]]
var late_style_ready:=false
var relief_nodes:Array[Node3D]=[]
var source_land:Array[Mesh]=[]
var base_land:Array[Mesh]=[]
var source_water_materials:Array[Material]=[]
var relief_colour_counts:Array=[]
var common_water_material:Material

func _ready()->void:
	super._ready()
	if not style_ready:return
	relief_nodes.assign([corrected_surface,modern_surface])
	common_water_material=landscape.water.material_override
	for i in range(relief_nodes.size()):
		var surface=relief_nodes[i]
		var original:Mesh=surface.land_mesh.mesh
		var shared:=_make_base_land(original,i)
		if shared==null or not _check_water(surface.water_mesh.mesh):
			push_error("Late relief palette check failed: "+str(i))
			ready_ok=false
			get_tree().quit(1)
			return
		source_land.append(original)
		base_land.append(shared)
		source_water_materials.append(surface.water_mesh.material_override)
	for key in ["relief_2000","relief_modern"]:
		var profile:Dictionary=legend.profiles[key].duplicate(true)
		profile.entries=[
			{"label":"Water","rgb":[71,126,153]},
			{"label":"Land (algemeen)","rgb":[113,149,97]},
			{"label":"Oever","rgb":[185,175,125]},
			{"label":"Geschatte hoogte","rgb":[173,133,93]}
		]
		profile.note="Hoogte 4×; bruine plekken: geschatte hoogte."
		if key=="relief_modern":profile.note+=" Gebouwkleuren illustratief."
		legend.profiles["base:"+key]=profile
	late_style_ready=true
	_show_selected_date()

func _rgb_key(c:Color)->String:
	return "#%02x%02x%02x"%[c.r8,c.g8,c.b8]

func _make_base_land(original:Mesh,index:int)->ArrayMesh:
	if original.get_surface_count()!=1 or original.surface_get_primitive_type(0)!=Mesh.PRIMITIVE_TRIANGLES:return null
	var arrays:=original.surface_get_arrays(0)
	var colours:PackedColorArray=arrays[Mesh.ARRAY_COLOR]
	if colours.size()!=arrays[Mesh.ARRAY_VERTEX].size():return null
	var palette:Array=PALETTES[index]
	var colours_out:=PackedColorArray()
	colours_out.resize(colours.size())
	var counts:=[0,0,0]
	var target:=[COMMON_LAND,COMMON_COAST,COMMON_ESTIMATE]
	for j in range(colours.size()):
		var k:int=palette.find(_rgb_key(colours[j]))
		if k<0 or colours[j].a8!=255:return null
		counts[k]+=1
		colours_out[j]=target[k]
	if counts!=EXPECTED_COUNTS[index]:return null
	relief_colour_counts.append(counts)
	# The original arrays are never edited; positions, normals, triangle indices
	# and all non-colour data are reused without any geometric transformation.
	arrays[Mesh.ARRAY_COLOR]=colours_out
	var shared:=ArrayMesh.new()
	shared.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	return shared

func _check_water(mesh:Mesh)->bool:
	if mesh.get_surface_count()!=1:return false
	var arrays:=mesh.surface_get_arrays(0)
	var colours:PackedColorArray=arrays[Mesh.ARRAY_COLOR]
	if colours.size()!=arrays[Mesh.ARRAY_VERTEX].size():return false
	for c in colours:
		if _rgb_key(c)!="#477e99" or c.a8!=255:return false
	return true

func _show_selected_date()->void:
	super._show_selected_date()
	if not late_style_ready:return
	# Layer selection persists across chronology, even in intervals with one palette.
	for i in range(relief_nodes.size()):
		var surface=relief_nodes[i]
		var desired_mesh:Mesh=base_land[i] if base_map else source_land[i]
		var desired_water:Material=common_water_material if base_map else source_water_materials[i]
		if surface.land_mesh.mesh!=desired_mesh:surface.land_mesh.mesh=desired_mesh
		if surface.water_mesh.material_override!=desired_water:surface.water_mesh.material_override=desired_water
	if not (corrected_active or modern_active):return
	style_button.visible=true
	style_button.text="Bronkleuren tonen" if base_map else "Basiskaart tonen"
	# Restore exact former lighting in source mode. Base mode uses the established
	# chronology lighting; keep the two detailed scenes' original shadow capability.
	_set_relief_lighting(not base_map)
	sunlight.shadow_enabled=true
	if base_map:
		var key:="relief_modern" if modern_active else "relief_2000"
		legend.select_profile("base:"+key)
		# Preserve the inherited evidence notices including the terrain scale;
		# update only the estimated-height colour label.
		interface.notice.text=interface.notice.text.replace("OCHRE:","BROWN:").replace("OKER:","BRUIN:").replace("Oker:","Bruin:").replace("oker:","bruin:")
	legend._fit.call_deferred()
