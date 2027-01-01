extends CanvasLayer
## Keep the boot artwork in the game window while the atlas is built.
## A native splash alone may disappear when the editor embeds the game.
const MINIMUM_MS := 2000
var _shown_at: int

func _ready() -> void:
	name = "Startscherm"
	layer = 100
	process_mode = Node.PROCESS_MODE_ALWAYS
	var paper := ColorRect.new()
	paper.color = ProjectSettings.get_setting("application/boot_splash/bg_color")
	add_child(paper)
	paper.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var title := TextureRect.new()
	title.texture = load(ProjectSettings.get_setting("application/boot_splash/image"))
	title.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	title.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	title.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	paper.add_child(title)
	title.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

func _input(_event: InputEvent) -> void:
	# Don't let a key or click during loading start the journey underneath.
	get_viewport().set_input_as_handled()

func _present() -> void:
	# The dummy display has no post-draw signal. Still run the same startup
	# sequence in a headless launch, including a complete idle frame.
	if DisplayServer.get_name() == "headless":
		await get_tree().process_frame
	else:
		await RenderingServer.frame_post_draw
	await get_tree().process_frame

func before_build() -> void:
	await _present()
	_shown_at = Time.get_ticks_msec()

func after_build() -> void:
	# Let the map's subviewports render behind the title. Time spent loading
	# counts toward the minimum, even when building a frame takes seconds.
	await _present()
	var remaining := MINIMUM_MS - (Time.get_ticks_msec() - _shown_at)
	if remaining > 0:
		await get_tree().create_timer(remaining / 1000.0, true, false, true).timeout
	queue_free()
