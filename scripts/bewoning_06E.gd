extends RefCounted
## A render filter, independent of the dates, scales and shoreline checks.
## The two cameras keep following the same terrain when the layer is off.
const LAYER:=19
const MASK:=1 << (LAYER-1)
var _cameras:Array[Camera3D]=[]
var _materials:Array[ShaderMaterial]=[]
var _enabled:=true

func _register(site:Node)->void:
	if site is VisualInstance3D:site.layers=MASK
	for part in site.get_children():_register(part)

func install(app)->void:
	var region=app.field.regional
	var village=app.field.close
	var board=app.board
	_cameras.assign([region.camera,village.camera])
	# Urk and Schokland are also geographic references. Hide names that
	# belong only to a settlement with the corresponding group of houses.
	for place in region.spec.places:
		_register(region.symbols[place.id])
		if place.kind not in ["core","region"] and region.labels.has(place.id):
			_register(region.labels[place.id])
	for site in [village.church,village.fort,village.replacement]+village.farm_nodes:
		_register(site)
	# Both historical village meshes share one node, replaced at 1832.
	# Modern buildings have a separate survey. Quays share a mesh with
	# sheds, so select only the shed vertices there in the shader.
	_register(app.field.village.village)
	_register(region.camps)
	_register(region.travel)
	_register(region.viking)
	for bank in region.coast.dikes:_register(bank)
	for item in region.peat_farms.homes+region.coast.homes:
		_register(item.renderer)
		_register(item.shadow)
	_register(region.voyage)
	for tuft in region.voyage.clumps:tuft.layers=1
	for item in region.early.home:
		_register(item.renderer)
		_register(item.shadow)
	# Keep cattle and their shadows on Dieren. Cultivated crops, gear
	# and the paddler belong to Bewoning, independent of wild plants.
	for item in region.farming.fields+region.farming.fishing:
		_register(item.renderer)
		_register(item.shadow)
	var ridge=region.p14
	for item in ridge.home+ridge.field+ridge.drains+ridge.visit+[ridge.implement,ridge.weir]:
		_register(item.renderer)
		_register(item.shadow)
	_register(board.amstel.town)
	_register(board.pilot)
	_register(board.fish)
	_register(board.dorp)
	_register(board.eiland)
	_register(board.polder)
	_register(board.groei)
	_register(board.zee.kotter)
	_register(board.ijstocht)
	_register(board.jachthaven)
	_register(board.koelvervoer)
	_register(board.precinct.town)
	_register(board.urban)
	_materials.assign([village.shore_driver.land,village.shore_driver.sea,board.surface,board.precinct.old_quays.material_override,
		board.precinct.new_quays.material_override])
	sync()

func set_enabled(on:bool)->void:
	if _enabled==on:return
	_enabled=on
	sync()

func sync()->void:
	for camera in _cameras:
		camera.set_cull_mask_value(LAYER,_enabled)
	for mat in _materials:
		mat.set_shader_parameter("hide_habitation",not _enabled)
