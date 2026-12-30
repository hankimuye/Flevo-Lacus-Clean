extends "res://scripts/board_05P.gd"
## A lead-in on the same projected grid, before the cadastral close-up.
const COAST=preload("res://scripts/kust_05V.gd")
const Rows=preload("res://scripts/werven_05V.gd")
const FOCUS:=Vector3(133.,498.,29.)
var earlier:ImageTexture
var earlier_town:ArrayMesh
var current_town:ArrayMesh
var roof_order:=PackedFloat32Array()
var showing_early:=false

func prepare_early()->bool:
	if earlier!=null:return true
	var rows:=Rows.new()
	earlier_town=rows.build(precinct._read_json("kern"))
	if earlier_town==null:return false
	roof_order=rows.order
	current_town=precinct.town.mesh
	var coast_grid:=COAST.new()
	earlier=coast_grid.combine(HYDRO)
	_early_grid(coast_grid.combined)
	return earlier!=null

func target()->Vector3:
	if mode!="urk" or year>=1832. or earlier==null:return super.target()
	if port_only:return Vector3(243.,427.,170.)
	var near:=_fly(ISLE,FOCUS,1668.,1676.)
	# Pull back over the meadow as the shore protection is extended.
	near=_flight(near,Vector3(442.,1030.,-86.),smoothstep(1749.,1779.,year))
	return _flight(near,KERN,smoothstep(1780.,1805.,year))

func _replace_grid(active:bool)->void:
	if active==showing_early:return
	showing_early=active
	var map:Texture2D=earlier if active else island_maps.ages
	surface.set_shader_parameter("ages",map)
	precinct.town.mesh=earlier_town if active else current_town
	for piece in [precinct.town,precinct.old_quays,precinct.new_quays]:
		piece.material_override.set_shader_parameter("hydro",map)

func past(t:float)->void:
	if attached:_replace_grid(false)
	super.past(t)

func set_projection()->void:
	var early:=attached and in_works and year<1832. and mode=="urk" and earlier!=null
	# Restore the normal texture before the parent can release its
	# historical samplers for a new chapter or the modern survey.
	if not early and showing_early:_replace_grid(false)
	super.set_projection()
	if not early:return
	_replace_grid(true)
	var blend:=smoothstep(1668.,1818.,year)
	surface.set_shader_parameter("coast_year",blend)
	for piece in [precinct.town,precinct.old_quays,precinct.new_quays]:
		piece.material_override.set_shader_parameter("coast",blend)
	if year>=1830.9:return
	# Empty source stage. Both terrain and masonry advance away from
	# the shore with the construction edge already used in 05N.
	var first:=-1 if year<1819.9 else 0
	var start:=1819. if first<0 else 1830.
	# Only the near end of the shared port atlas is in use in this era.
	var age:=clampf((year-start)/.9,0.,1.)
	var progress:=age*.62 if age<.8 else lerpf(.496,1.,(age-.8)*5.)
	precinct.phase_pair=Vector3(first,first+1,progress)
	surface.set_shader_parameter("dock_pair",precinct.phase_pair)
	precinct.old_quays.visible=first>=0 and progress<1.
	if first>=0:precinct.old_quays.mesh=precinct.phases[first]
	precinct.new_quays.visible=progress>0.
	precinct.new_quays.mesh=precinct.phases[first+1]
	for quay in [precinct.old_quays,precinct.new_quays]:
		var mat:ShaderMaterial=quay.material_override
		mat.set_shader_parameter("strength",1.)
		mat.set_shader_parameter("sheds",1.)
		mat.set_shader_parameter("growth",progress)
		mat.set_shader_parameter("mix_survey",0.)
		mat.set_shader_parameter("drainage",0.)

func _captions()->void:
	if not showing_early or not in_works or muted:
		super._captions()
		return
	tag_rects.clear()
	var hidden:bool=surface.get_shader_parameter("hide_habitation")==true
	if current.y>1130. or hidden:
		_tag("Urk",Vector3(157.,78.,-32.),Vector2(-20.,-26.),false,false,18)
	else:
		_tag("Kerk",Vector3(2.,52.,-1.),Vector2(-26.,-16.),false,false,14)
	if year>=1819.9:_tag("Haven",Vector3(288.,0.,185.),Vector2.ZERO,false,false,13)
	elif current.y<900. and not hidden:
		_tag("Vuurbaak",Vector3(-95.,19.,143.),Vector2(-24.,-19.),false,false,14)
	elif year>=1751.:_tag("Het Top",Vector3(959.,14.,-380.),Vector2.ZERO,false,false,15)
	_tag("Zuiderzee",Vector3(-36.,0.,370.),Vector2.ZERO,false,false,16)

func _early_grid(_data:PackedFloat32Array)->void:pass
