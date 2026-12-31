extends "res://tests/test_landbouw_06H.gd"
## Verify the actual church meshes used on the shared terrain. Dates between
## demolition and the first service are illustrative construction stages.
const ChurchArt=preload("res://scripts/kerkbaak_06P.gd")

func _run()->void:
	root.size=Vector2i(1280,720)
	app=load(ProjectSettings.get_setting("application/run/main_scene")).instantiate()
	root.add_child(app)
	app.set_process(false)
	board=app.board
	f=app.field
	await flush()
	await work_book(app.ROWING)
	if f.switching:f.advance_change(1.)
	var outer:MeshInstance3D
	for child in f.close.get_children():
		if child is MeshInstance3D and child.material_override==app.village_sea:
			outer=child
	var surface:ShaderMaterial=f.close.near_water.material_override
	check(outer!=null and outer.mesh is PlaneMesh and outer.position.y<0.,"Wide sea continues underneath the moving shoreline")
	check(is_equal_approx(app.village_sea.get_shader_parameter("wavelength"),.85) and surface.get_shader_parameter("local_village"),"Both water surfaces use the village wave pattern")
	for large in [false,true]:
		app._map_style(large)
		check(app.village_sea.get_shader_parameter("map_style")==surface.get_shader_parameter("map_style"),"Matching ink strength in both map sizes")
	app._map_style(false)
	await work_book(app.NEW_CHURCH)
	var visit=board.amstel
	var finished:Mesh=visit.church.mesh
	check(visit.church.is_visible_in_tree() and visit._church_step==ChurchArt.LAST_STEP,"The bookmark opens on the completed church")
	var fixed:Transform3D=visit.church.transform
	var stages:Array[Mesh]=[]
	var highest:=-INF
	var position_fixed:=true
	var rising:=true
	var advancing:=true
	var minimum_length:=INF
	for step in range(ChurchArt.LAST_STEP+1):
		board.year=lerpf(ChurchArt.FIRST,ChurchArt.FINISHED,step/float(ChurchArt.LAST_STEP))
		visit.update(board)
		var art:Mesh=visit.church.mesh
		var bounds:=art.get_aabb()
		stages.append(art)
		advancing=advancing and visit._church_step==step and visit.church.visible and not visit.old.visible
		position_fixed=position_fixed and visit.church.transform.is_equal_approx(fixed)
		rising=rising and bounds.end.y>=highest-.0001
		highest=bounds.end.y
		minimum_length=minf(minimum_length,bounds.size.x)
	check(advancing and position_fixed and minimum_length>.395,"The foundation, nave, roof and tower stay at the final location and scale")
	check(rising and stages[0].get_aabb().end.y<.03 and stages[5].get_aabb().end.y<.16 and stages[9].get_aabb().end.y<.24 and highest>.39,"Low footings precede the walls, pitched roof and tower cap")
	check(stages[0]!=stages[5] and stages[5]!=stages[9] and stages.back()==finished,"Construction uses different geometry and ends on the original mesh")
	board.year=1786.2
	visit.update(board)
	check(visit.old.visible and not visit.church.visible,"The earlier church is still present before the spring rebuilding")
	board.year=1786.55
	visit.update(board)
	check(visit.church.mesh==stages[ChurchArt.church_step(board.year)],"Seeking backwards and forwards restores the right stage")
	print("Kerk 07C: %d passed, %d failed"%[passed,failed])
	quit(0 if failed==0 else 1)
