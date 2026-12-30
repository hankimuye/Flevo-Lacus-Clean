extends Node
## The page supplies larger touch targets. Only the Godot clock owns playback.
var _controls
var _last := ""

func _ready() -> void:
	# Autoloads normally run before the scene. Read the date only after
	# the scene has advanced its clock and updated the label for this frame.
	process_priority = 1
	if OS.has_feature("web"):
		_controls = JavaScriptBridge.get_interface("flevoControls")
	set_process(_controls != null)

func _process(_delta: float) -> void:
	if not _controls.active:
		_last = ""
		return
	var app = get_tree().current_scene
	if app == null or not app.unified or not app.board.view_ready:
		return
	var command: String = _controls.action
	var blocked: bool = app.help_dialog.visible or app.source_credits_dialog.visible
	if not command.is_empty():
		_controls.action = ""
		if not blocked:
			match command:
				"play": app._play_here()
				"atlas":
					if app.presentation.active: app.presentation.toggle()
					if app.canvas.visible: app._atlas_home()
				"return":
					if app.comparison.visible: app.comparison.close_comparison()
					if app.holocene_comparison.visible: app.holocene_comparison.close_comparison()
					if not app.canvas.visible: app._open_east()
	var stamp: String = app.interface.date_label.text
	var playing: bool = app.moving_time or app.work_playing
	var maps: bool = not app.canvas.visible
	var state := stamp + str(playing) + str(maps) + str(blocked)
	if state != _last or not command.is_empty():
		_last = state
		_controls.update(stamp, playing, maps, blocked)
