extends SceneTree
## Offscreen photographs of the released atlas. Run via tools/appstore_screenshots.py.
## Screen size, logical canvas, simulated safe area in physical pixels, display density.
const PROFILES := {
	"Mac": [Vector2i(2880,1800), Vector2i(1280,800), Rect2(), 2.25],
	"iPhone": [Vector2i(2868,1320), Vector2i(1564,720), Rect2(186,0,2496,1257), 3.],
	"iPad": [Vector2i(2752,2064), Vector2i(1280,960), Rect2(0,48,2752,1976), 2.],
	"iPhone-medium": [Vector2i(2622,1206), Vector2i(1565,720), Rect2(186,0,2250,1143), 3.],
}
# The second column is checked against the actual Dutch story after navigation.
const SHOTS := [
	["01-Urk-1832", "Urk op de minuutkaart"],
	["02-Doggerland", "Mammoeten en rendieren"],
	["03-De-Sterkte", "De Sterkte"],
	["04-IJsvlet", "Een eiland in het ijs"],
	["05-Noordoostpolder", "De Noordoostpolder valt droog"],
	["06-Urk-nu", "Urk aan weerszijden van de vaart"],
]
const RenderProfile = preload("res://scripts/ios_render.gd")
var target := SubViewport.new()
var app
var mobile := false
var check_only := false
var profile: String
var destination: String

func _initialize() -> void:
	_run.call_deferred()

func _fail(reason: String) -> void:
	push_error("Opname mislukt · " + profile + " · " + reason)
	quit(1)

func _settle(frames := 6) -> void:
	for i in frames:
		await process_frame

func _build() -> void:
	var p: Array = PROFILES[profile]
	target.size = p[0]
	target.size_2d_override = p[1]
	target.size_2d_override_stretch = true
	target.oversampling_override = p[3]
	target.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	target.transparent_bg = false
	target.gui_disable_input = true
	root.add_child(target)
	# The window only previews the offscreen buffer. Its size, Retina scale and
	# any other windows on the user's display cannot crop or cover a capture.
	if not check_only:
		var preview := TextureRect.new()
		preview.texture = target.get_texture()
		preview.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		preview.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		root.add_child(preview)
		preview.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	app = load(ProjectSettings.get_setting("application/run/main_scene")).instantiate()
	target.add_child(app)
	await _settle()
	if mobile and is_instance_valid(app.ios_viewer):
		RenderProfile.configure(app.field, target.size, p[3])
		app.ios_viewer.layout(Vector2(target.size), p[2], p[3])
		await _settle()

func _navigate(index: int) -> bool:
	if mobile:
		app.ios_viewer._home()
	else:
		app._atlas_home()
	await _settle(2)
	# The tour has the cadastral map and the full 38 km polder camera.
	# Seeking by caption survives adjustments to all earlier reading times.
	if index == 0 or index == 4:
		var found := false
		for shot in app.reis.shots:
			if shot.copy[1] == SHOTS[index][1]:
				app._toggle_journey()
				app._seek_trip(app._ijsduur + shot.at + 3.5)
				found = true
				break
		if not found:
			return false
	else:
		var ids := {1: app.STEPPE_EXAMPLE, 2: app.STRONGHOLD, 3: app.IJSVLET, 5: app.HEEL_URK}
		var item: int = app.book.get_item_index(ids[index])
		if item < 0:
			return false
		app._book_date(item)
		if index == 3:
			app._seek_trip(8.) # Ten men on the ice, just off the Nieuwe Haven.
	app._pause()
	await _settle()
	if mobile:
		var shell = app.ios_viewer
		# Use the app's own "Grotere kaart" mode instead of cutting a paragraph.
		if shell.info.visible and shell.story_scroll.get_v_scroll_bar().visible:
			shell._toggle_wide()
	else:
		# Vary the real Mac presentation: keep the atlas controls and story
		# for the harbour, fortress and polder, give the other maps more room.
		if app.presentation.active != (index in [1,3,5]):
			app.presentation.toggle()
	await _settle()
	return true

func _framed(node: Node3D, camera: Camera3D) -> bool:
	# The mobile view uses a child lens with its own aspect ratio.
	var lens := camera.get_viewport().get_camera_3d()
	return node.is_visible_in_tree() and lens != null and lens.is_position_in_frustum(node.global_position)

func _scene_ok(index: int) -> bool:
	if app.topic.text != SHOTS[index][1] or app.moving_time or app.work_playing:
		return false
	var b = app.board
	match index:
		0: return b.visible and int(app.selected_date) == 1832
		1:
			var fauna = app.field.regional.fauna
			for animal in fauna.animals:
				if animal.kind == fauna.Kind.MAMMOTH and _framed(animal.body, app.field.regional.camera):
					return true
		2: return int(app.selected_date) == 1385 and _framed(app.field.village.keep, app.field.close.camera)
		3:
			var boat = b.ijstocht.vlet
			return _framed(boat.romp, b.camera) and boat.trekzelen.visible_instance_count == 8
		4: return b.visible and b.mode == "polder" and b.current.y >= 37000. and int(app.selected_date) == 1942
		5: return b.visible and b.mode == "hele_urk" and app.selected_date == app.MODERN_DATE
	return false

func _layout_ok() -> bool:
	var view := target.get_visible_rect().grow(.5)
	if not view.encloses(app.field.get_global_rect()):
		return false
	if not mobile:
		if app.presentation.active:
			return app.presentation.tools.visible and view.encloses(app.presentation.card.get_global_rect())
		return app.intro.is_visible_in_tree() and view.encloses(app.intro.get_global_rect())
	var shell = app.ios_viewer
	var limits: Rect2 = shell.content.get_global_rect().grow(.5)
	# Terrain may continue under the camera cutout. Text and controls may not.
	if not app.field.get_global_rect().is_equal_approx(shell.map_rect):
		return false
	var art: Rect2 = shell.map.get_global_transform() * shell.safe_map
	if not limits.encloses(art) or not shell.map_rect.grow(.5).encloses(art):
		return false
	if shell.credit.visible and not art.grow(.5).encloses(shell.credit.get_global_rect()):
		return false
	if not limits.encloses(shell.controls.get_global_rect()) or shell.drawer.visible:
		return false
	if shell.info.visible:
		return limits.encloses(shell.info.get_global_rect()) and not shell.story_scroll.get_v_scroll_bar().visible
	return shell.mini_date.visible and shell.mini_date.text != "" and art.grow(.5).encloses(shell.mini_date.get_global_rect())

func _save_frame(path: String) -> bool:
	await RenderingServer.frame_post_draw
	var image := target.get_texture().get_image()
	return _write_image(image, path)

func _write_image(image: Image, path: String) -> bool:
	if image == null or image.is_empty() or image.get_size() != target.size:
		return false
	# Reject a blank 3D view even if the UI surrounding it has rendered.
	var area: Rect2 = app.field.get_global_rect()
	var ratio := Vector2(target.size) / target.get_visible_rect().size
	var colors := {}
	for y in range(2, 19):
		for x in range(2, 31):
			var pixel := Vector2i((area.position + area.size * Vector2(x/32., y/20.)) * ratio)
			colors[image.get_pixelv(pixel).to_rgba32()] = true
	if colors.size() < 8:
		push_error("Lege of vrijwel effen kaart in " + path)
		return false
	image.convert(Image.FORMAT_RGB8)
	return image.save_png(path) == OK

func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() < 2 or not PROFILES.has(args[0]):
		_fail("Start met python3 tools/appstore_screenshots.py")
		return
	profile = args[0]
	destination = args[1]
	mobile = profile != "Mac"
	check_only = "--check" in args
	if not check_only and DisplayServer.get_name() == "headless":
		_fail("Start de opname vanuit Terminal op een Mac met beeldscherm.")
		return
	await _build()
	if not app.unified or not app.board.view_ready or mobile != is_instance_valid(app.ios_viewer):
		_fail("De atlas of de schermindeling is niet geladen.")
		return
	if Vector2i(target.get_texture().get_size()) != PROFILES[profile][0]:
		_fail("Onjuiste beeldafmetingen.")
		return
	for i in SHOTS.size():
		var stem: String = SHOTS[i][0]
		root.title = "Flevo Lacus · %s · %d/%d · %s" % [profile, i+1, SHOTS.size(), SHOTS[i][1]]
		if not await _navigate(i) or not _scene_ok(i):
			_fail("Verkeerd beeld bij %s (%s)" % [stem, app.topic.text])
			return
		if not _layout_ok():
			_fail("Onvolledige schermindeling bij " + stem)
			return
		var wide: bool = app.ios_viewer._wide_map if mobile else app.presentation.active
		if not check_only and not await _save_frame(destination.path_join(stem + ".png")):
			_fail("Kan " + stem + ".png niet vastleggen.")
			return
		print("FLEVO_SHOT ", JSON.stringify({"file":stem + ".png", "title":app.topic.text,
			"year":app.interface.date_label.text, "wide":wide, "width":target.size.x, "height":target.size.y}))
	quit(0)
