extends "res://tests/test_landscape_05M.gd"
## The time controls may hide, exchange or scale a symbol while the
## habitation layer is off. Re-enabling it must show only the current date.

func _draws(camera:Camera3D,part:VisualInstance3D)->bool:
	return (camera.cull_mask & part.layers)!=0

func _pixels()->PackedByteArray:
	for i in 2:await RenderingServer.frame_post_draw
	return f.wide.get_texture().get_image().get_data()

func _run()->void:
	root.size=Vector2i(1280,720)
	app=load(ProjectSettings.get_setting("application/run/main_scene")).instantiate()
	root.add_child(app)
	app.set_process(false)
	board=app.board
	f=app.field
	await flush()
	var r=f.regional
	var m=f.close
	var dock=board.precinct
	var renderer:=DisplayServer.get_name()!="headless"
	app.pick_year(1250.)
	f.move_to("region","tilt",0.)
	var house=r.symbols.urk.get_child(0)
	check(_draws(r.camera,house) and _draws(r.camera,board.urban),"Regional and modern layers start enabled")
	app.layers.set_layer("habitation",false)
	check(not _draws(r.camera,house) and not _draws(r.camera,r.labels.nag),"Medieval houses and settlement captions are filtered together")
	check(_draws(r.camera,r.ground) and _draws(r.camera,r.labels.urk) and _draws(r.camera,r.labels.sch),"Urk and Schokland geographic anchors stay on the terrain")
	app.pick_year(1385.)
	f.move_to("urk","tilt",0.)
	var chapel=f.village.nave.get_child(0)
	check(f.local_part==1. and not _draws(m.camera,chapel) and not _draws(m.camera,m.church_label) and not _draws(m.camera,f.village.keep.get_child(0)),"Church, belfry and fortified house follow the same switch")
	check(not _draws(m.camera,m.farm_nodes[0].get_node("Boerderij").get_child(0)) and _draws(m.camera,m.street) and _draws(m.camera,m.ground),"Farms disappear, the Oude Straat and cliff remain")
	app.pick_year(1570.)
	app._orient(.25)
	var pose:Transform3D=m.camera.transform
	app.layers.set_layer("habitation",true)
	check(_draws(m.camera,chapel) and m.church.visible and not m.fort.visible and m.camera.transform==pose,"Re-enabling at 1570 restores the church without reviving the fort or rotating the view")
	app.layers.set_layer("habitation",false)
	app._book_date(app.book.get_item_index(1720))
	check(board.showing_early and not _draws(board.camera,dock.town) and board.surface.get_shader_parameter("hide_habitation"),"Earlier island houses and their pigment stay off")
	var older=dock.town.mesh
	app._book_date(app.book.get_item_index(1832))
	check(older!=dock.town.mesh and not _draws(board.camera,dock.town),"Replacing the 1832 village mesh retains the layer choice")
	app._book_date(app.book.get_item_index(1983))
	var docks:=true
	for quay in [dock.old_quays,dock.new_quays]:
		docks=docks and _draws(board.camera,quay) and quay.material_override.get_shader_parameter("hide_habitation")
	check(docks and dock.visible and not _draws(board.camera,dock.town),"Both harbour phases omit sheds while retaining walls and piers")
	app._today()
	check(board.urban.visible and not _draws(board.camera,board.urban) and board.surface.get_shader_parameter("hide_habitation"),"Modern survey and urban tint are filtered, keeping the survey active")
	var state:Vector3=board.current
	var before:=PackedByteArray()
	if renderer:before=await _pixels()
	app.layers.set_layer("habitation",true)
	check(board.current==state and _draws(board.camera,board.urban) and not board.surface.get_shader_parameter("hide_habitation") and app.selected_date==app.MODERN_DATE,"Restore the survey in place without moving time")
	if renderer:
		var after:=await _pixels()
		app.layers.set_layer("habitation",false)
		var rewind:=await _pixels()
		check(before!=after and before==rewind,"A paused survey redraws immediately in both directions")
	print("Bewoning 06E: %d passed, %d failed"%[passed,failed])
	quit(0 if failed==0 else 1)
