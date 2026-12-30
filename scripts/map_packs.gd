extends Node
## Mount lossless, data-only archives before the main scene or a test starts.
## Never override local project files. A new set of packs needs a matching index.
const CATALOGUE := "res://maps/index.json"

func _enter_tree() -> void:
	var manifest = JSON.parse_string(FileAccess.get_file_as_string(CATALOGUE))
	if not manifest is Dictionary or not manifest.get("packs") is Dictionary or manifest.packs.is_empty():
		_error(CATALOGUE)
		return
	for name: String in manifest.packs:
		var path := "res://maps/" + name
		if name.get_file() != name or not name.ends_with(".zip") or not name.begins_with("data_"):
			_error(name)
			return
		if FileAccess.get_sha256(path) != manifest.packs[name] or not ProjectSettings.load_resource_pack(path, false):
			_error(path)
			return

func _error(path: String) -> void:
	var message := "Kaartbestand ontbreekt of is beschadigd: %s\nPak het volledige project opnieuw uit." % path
	push_error(message)
	if DisplayServer.get_name() != "headless":
		OS.alert(message, "Flevo Lacus")
	get_tree().quit(1)
