extends SceneTree
## Generate the offline engine and bundled library notices with the editor
## matching the export templates. Check template changes before distribution.
func _initialize() -> void:
	var file := FileAccess.open("res://notices/Godot.txt", FileAccess.WRITE)
	if not file:
		quit(1)
		return
	file.store_line("Godot Engine " + str(Engine.get_version_info().string))
	file.store_line("https://godotengine.org/license/\n")
	file.store_line(Engine.get_license_text())
	file.store_line("\nComponents and copyright notices")
	for item in Engine.get_copyright_info():
		file.store_line("\n" + str(item.name))
		for part in item.parts:
			for holder in part.copyright:
				file.store_line("  " + str(holder))
			file.store_line("  License: " + str(part.license))
	file.store_line("\nLicence texts")
	var licenses := Engine.get_license_info()
	for key in licenses:
		file.store_line("\n" + str(key) + "\n" + str(licenses[key]))
	file.close()
	quit(0)
