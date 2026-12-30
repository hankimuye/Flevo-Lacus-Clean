extends SceneTree
## Off-device regression test using real SubViewports and a 3D camera.
const IOS_RENDER = preload("res://scripts/ios_render.gd")
var failures := 0
var checks := 0

func check(result: bool, label: String) -> void:
	checks += 1
	if not result:
		failures += 1
		push_error(label)

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var views := [SubViewport.new(), SubViewport.new(), SubViewport.new()]
	var field := {"wide": views[0], "detail": {"viewport": views[1]}, "chart": views[2]}
	for view: SubViewport in views:
		view.size = Vector2i(1280, 720)
		view.msaa_3d = Viewport.MSAA_2X
		view.render_target_update_mode = SubViewport.UPDATE_DISABLED
		root.add_child(view)
	var camera := Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = 50.0
	views[0].add_child(camera)
	var marker := Vector3(8.5, 6.0, -20.0)
	var pin := camera.unproject_position(marker)
	var root_scale := root.scaling_3d_scale
	for case in [[Vector2i(1170, 2532), 3.0, 0.75], [Vector2i(2532, 1170), 3.0, 0.75],
			[Vector2i(1488, 2266), 2.0, 0.875], [Vector2i(2732, 2048), 2.0, 0.875]]:
		IOS_RENDER.configure(field, case[0], case[1])
		for view: SubViewport in views:
			check(view.scaling_3d_scale == case[2], "3D resolution tier")
			check(view.msaa_3d == Viewport.MSAA_DISABLED, "MSAA disabled")
			check(view.size == Vector2i(1280, 720), "Logical projection")
			check(view.render_target_update_mode == SubViewport.UPDATE_DISABLED, "Idle maps stay idle")
		check(camera.unproject_position(marker).is_equal_approx(pin), "Stable label alignment")
		check(root.scaling_3d_scale == root_scale, "Root remains untouched")
	for view: SubViewport in views:
		view.free()
	print("iOS rendering checks: ", checks, ", failures: ", failures)
	quit(1 if failures else 0)
