extends SceneTree
## Render at one pixel per point with the real scene and native 3D budgets.
## No UIKit, status bar or device frame. Run with a graphical Godot editor:
## godot --path . --script tests/preview_ios.gd -- --ios-preview

const Profile = preload("res://scripts/ios_render.gd")
const OUT := "res://docs/poc-07b/"
var app

func _initialize() -> void:
	run.call_deferred()

func settle() -> void:
	for i in 5: await process_frame

func layout(points: Vector2i, safe: Rect2, density: int) -> void:
	root.size = points
	await settle()
	Profile.configure(app.field, points * density, density)
	app.ios_viewer.layout(Vector2(points), safe, 1.)

func capture(stem: String) -> void:
	await settle()
	await RenderingServer.frame_post_draw
	var frame := root.get_texture().get_image()
	var result := frame.save_png(OUT + stem + ".png")
	if result != OK:
		push_error(error_string(result))
		quit(1)
	print(stem, " ", frame.get_size())

func run() -> void:
	if DisplayServer.get_name() == "headless" or not "--ios-preview" in OS.get_cmdline_user_args():
		push_error("Use a graphical display and pass -- --ios-preview.")
		quit(1)
		return
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
	root.size = Vector2i(390, 844)
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	app = load(ProjectSettings.get_setting("application/run/main_scene")).instantiate()
	root.add_child(app)
	current_scene = app
	await layout(Vector2i(390,844), Rect2(0,47,390,763), 3)
	await capture("telefoon")
	await layout(Vector2i(844,390), Rect2(47,0,750,369), 3)
	app.pick_year(1570)
	await capture("liggend")
	await layout(Vector2i(1024,768), Rect2(0,24,1024,724), 2)
	app._districts("hele_urk", true)
	await capture("tablet")
	app.ios_viewer._toggle_wide()
	await capture("grote-kaart")
	quit()
