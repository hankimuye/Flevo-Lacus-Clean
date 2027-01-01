extends SceneTree
## The two neighbouring BAG outlines must produce just one pavilion in
## the normal town mesh. The survey view must still switch as a whole.
const Town=preload("res://scripts/oost_06X2.gd")
const Pavilion=preload("res://scripts/strandpaviljoen_07C.gd")
var failures:=0

func _initialize()->void:
	call_deferred("_run")

func check(ok:bool,label:String)->void:
	if ok:return
	failures+=1
	push_error(label)

func _run()->void:
	var terrain:=FileAccess.get_file_as_bytes("res://data_terrain_05J/modern.rgf").to_float32_array()
	var town:=Town.new()
	var layer:=MeshInstance3D.new()
	layer.mesh=BoxMesh.new()
	var original:=layer.mesh
	if terrain.is_empty() or not town.setup(terrain):
		push_error("Missing modern map")
		town.free()
		layer.free()
		quit(1)
		return
	layer.add_child(town)
	root.add_child(layer)
	check(not town.visible,"The modern map starts hidden")
	town.present(1.,2027.,true)
	check(town.visible and layer.mesh==town.core_mesh,"The present uses the town mesh")
	check(not town.clear_at(Pavilion.ZAAL,0.) and not town.clear_at(Pavilion.DOUCHES,0.),"Both sites reserved")
	var vertices:PackedVector3Array=town.core_mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
	var site:=PackedVector3Array()
	for p in vertices:
		if Vector2(p.x,p.z).distance_squared_to(Vector2(130.,254.))<20.*20.:site.append(p)
	var symbol:=Town.Mason.new()
	town.survey=terrain
	Pavilion.new().append_to(symbol,town._elevation(Pavilion.ZAAL))
	check(site==symbol.points,"One pavilion at Staversekade without either generic tower")
	var dry:=true
	var high:=-INF
	for p in site:
		dry=dry and p.is_finite() and town._dry(Vector2(p.x,p.z))
		high=maxf(high,p.y)
	check(dry and high>22. and high<26.,"Pavilion on land and close to survey height")
	town.set_detail(true)
	check(layer.mesh==original,"Detail mode retains the original survey")
	town.set_detail(false)
	town.present(1.,2040.,true)
	check(layer.mesh==town.core_mesh and town.visible,"Future retains the present pavilion")
	layer.free()
	print("Strandpaviljoen 07C: %d vertices, %d failed"%[site.size(),failures])
	quit(1 if failures else 0)
