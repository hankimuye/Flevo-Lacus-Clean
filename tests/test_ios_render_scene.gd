extends "res://tests/test_atlas_return_07A.gd"
const IOS_RENDER = preload("res://scripts/ios_render.gd")
func run() -> void:
	root.size = Vector2i(1280,720)
	app = load(ProjectSettings.get_setting("application/run/main_scene")).instantiate()
	root.add_child(app)
	await settle()
	var field = app.field
	var views = [field.wide,field.detail.viewport,field.chart]
	check(app.board.screen == field.wide,"Modern and regional targets shared")
	check(field.wide.msaa_3d == Viewport.MSAA_2X and field.detail.viewport.msaa_3d == Viewport.MSAA_2X and field.chart.msaa_3d == Viewport.MSAA_DISABLED, "Non-iOS antialiasing retained")
	for view in views:
		check(view.scaling_3d_scale == 1., "Desktop stays native")
	for tier in [[Vector2i(1170,2532),3.0,0.75],[Vector2i(2048,2732),2.,0.875]]:
		IOS_RENDER.configure(field,tier[0],tier[1])
		for date in [-199999,-5769,1570,1832,1942,2027]:
			if date==1832:
				app._open_urk(date,false)
			else: app.pick_year(date)
			if date==1570: field.move_to("urk","top",0.,1.)
			if date==2027: app._districts("hele_urk",true)
			await settle()
			check(app.selected_date==date,"Date preserved "+str(date))
			for view in views:
				check(view.scaling_3d_scale==tier[2] and view.size==Vector2i(1280,720) and view.msaa_3d == Viewport.MSAA_DISABLED,"Profile at "+str(date))
		app._atlas_home()
		await settle()
		check(home(),"Back to opening")
	print("Scene integration failures: ",failed)
	quit(1 if failed else 0)
