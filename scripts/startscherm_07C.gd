extends CanvasLayer
## Keep the boot artwork in the game window while the atlas is built.
## A native splash alone may disappear when the editor embeds the game.
const MINIMUM_MS := 2000
# Cumulative weights for completed work, not an estimate of remaining time.
# The large building and landscape layers take longer than the UI.
const STAGES := {
	&"artwork": 0.03, &"sources": 0.06, &"terrain": 0.10, &"buildings": 0.22,
	&"holocene": 0.27, &"ice": 0.33, &"region": 0.45, &"works": 0.60,
	&"ecology": 0.63, &"valleys": 0.70, &"glaciers": 0.80, &"north": 0.86,
	&"climate": 0.89, &"relief": 0.93, &"landscape": 0.96, &"journey": 0.98, &"ready": 1.0,
}
# Artwork coordinates. The subtitle ends at y=810, the white band at y=842.
const BAR := Rect2(290, 821, 1340, 10)
# The top edge contains only the vertical stripes. Share these coordinates
# with the iOS launch storyboard exporter. Never stretch the lettering.
const STRIP := Rect2i(0, 0, 1920, 12)
var _shown_at: int
var _title := TextureRect.new()
var _track := ColorRect.new()
var _fill := ColorRect.new()
var progress := 0.0
signal advanced(stage: StringName, fraction: float)

func _ready() -> void:
	name = "Startscherm"
	layer = 100
	process_mode = Node.PROCESS_MODE_ALWAYS
	var paper := ColorRect.new()
	paper.color = ProjectSettings.get_setting("application/boot_splash/bg_color")
	add_child(paper)
	paper.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_title.texture = load(ProjectSettings.get_setting("application/boot_splash/image"))
	_title.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_title.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_title.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	paper.add_child(_title)
	_title.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var args := OS.get_cmdline_user_args()
	if OS.has_feature("ios") or "--ios-preview" in args:
		_striped_background(paper, "ios")
	elif OS.has_feature("macos") or "--mac-preview" in args:
		_striped_background(paper, "macos")
	_track.name = "Laadbalk"
	_track.color = Color("#d5d5d5")
	_title.add_child(_track)
	_fill.name = "Voortgang"
	_fill.color = Color("#cc001b")
	_track.add_child(_fill)
	_fill.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_title.resized.connect(_place_bar)
	_place_bar()
	_advance(&"artwork")

func _striped_background(paper: ColorRect, platform: String) -> void:
	paper.color = ProjectSettings.get_setting("application/boot_splash/bg_color." + platform)
	var stripe := AtlasTexture.new()
	stripe.atlas = _title.texture
	stripe.region = Rect2(STRIP)
	stripe.filter_clip = true
	var background := TextureRect.new()
	background.name = "Strepen"
	background.texture = stripe
	background.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	background.stretch_mode = TextureRect.STRETCH_SCALE
	background.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	paper.add_child(background)
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_title.z_index = 1

func _place_bar() -> void:
	var image := _title.texture.get_size()
	var factor := minf(_title.size.x / image.x, _title.size.y / image.y)
	var origin := (_title.size - image * factor) * 0.5
	_track.position = (origin + BAR.position * factor).round()
	_track.size = (BAR.size * factor).round().max(Vector2.ONE)

func _advance(stage: StringName) -> void:
	progress = STAGES[stage]
	_fill.scale.x = progress
	advanced.emit(stage, progress)

func layer_ready(stage: StringName) -> void:
	if STAGES[stage] <= progress: return
	_advance(stage)
	# The inherited map builders are synchronous. Update the transform of
	# an already drawn rectangle without waiting for a deferred UI redraw.
	RenderingServer.canvas_item_set_transform(_fill.get_canvas_item(), _fill.get_transform())
	RenderingServer.force_draw()
	# Keep the desktop window responsive while input belongs to the splash.
	if DisplayServer.get_name() in ["macOS", "Windows"]:
		DisplayServer.force_process_and_drop_events()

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
	add_to_group(&"atlas_loading")

func after_build() -> void:
	remove_from_group(&"atlas_loading")
	_advance(&"journey")
	# Let the map's subviewports render before showing a full bar.
	await _present()
	_advance(&"ready")
	await _present()
	var remaining := MINIMUM_MS - (Time.get_ticks_msec() - _shown_at)
	if remaining > 0:
		await get_tree().create_timer(remaining / 1000.0, true, false, true).timeout
	queue_free()
