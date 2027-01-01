extends SceneTree
## UIKit has no AtlasTexture. Give the Xcode asset catalog the same narrow
## strip that Godot draws behind the unmodified title and progress bar.
const Splash = preload("res://scripts/startscherm_07C.gd")

func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	var image := Image.new()
	var path: String = ProjectSettings.get_setting("application/boot_splash/image")
	if args.size() != 1 or image.load_png_from_buffer(FileAccess.get_file_as_bytes(path)) != OK \
			or image.get_size() != Vector2i(1920, 1080):
		push_error("Controleer het originele opstartbeeld en de uitvoermap.")
		quit(1)
		return
	var strip := image.get_region(Splash.STRIP)
	if strip.save_png(args[0]) != OK:
		push_error("Kan de achtergrond voor het iOS-opstartscherm niet opslaan.")
		quit(1)
		return
	quit(0)
