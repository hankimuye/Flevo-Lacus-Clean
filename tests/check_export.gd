extends SceneTree
## Test a packed project with the editor binary and this external script.
## Example: godot --headless --main-pack /path/viewer.pck --script "$PWD/tests/check_export.gd"

func _initialize() -> void:
    call_deferred("_check")

func _check() -> void:
    for path in ["DATA.md", "LICENSE", "NOTICE.md", "notices/Godot.txt",
                 "data_oost_06X2/LICENSE.md", "data_urk_alignment/LICENSE.md",
                 "data_oost_06X2/kern.b64", "data_oost_06X2/panden.b64"]:
        if FileAccess.get_file_as_bytes("res://" + path).is_empty():
            push_error("Missing packed file: " + path)
            quit(1)
            return
    print("PASS: source and licence notices accompany the exported data")
    # These NumPy inputs are read via FileAccess, even when no scene points to them.
    for year in [-9000, -5500, -3850, -2750, -1500, -500, -250]:
        var filename := "res://data_holocene/source/%d.npy" % year
        if not FileAccess.file_exists(filename):
            push_error("Missing map layer: " + filename)
            quit(1)
            return
    var scene = load(ProjectSettings.get_setting("application/run/main_scene"))
    if not scene is PackedScene:
        push_error("Cannot load the viewer scene")
        quit(1)
        return
    var viewer = scene.instantiate()
    root.add_child(viewer)
    await process_frame
    if viewer.get("unified") != true or not viewer.board.view_ready:
        push_error("The exported viewer could not load its data")
        quit(1)
        return
    var credits = load("res://scripts/source_credits.gd")
    for page in ["PRIVACY.md", "SUPPORT.md"]:
        var url = "https://github.com/hankimuye/Flevo-Lacus-Clean/blob/apple-1.0/" + page
        if not credits.is_credit_link(url) or not viewer.refs_text.text.contains("[url=" + url + "]"):
            push_error("Missing or blocked link in the exported viewer: " + page)
            quit(1)
            return
    print("PASS: privacy and support links are present and allowed")
    viewer.pick_year(viewer.MODERN_DATE)
    await process_frame
    if not viewer.board.visible or viewer.selected_date != viewer.MODERN_DATE:
        push_error("Cannot reach present-day Urk")
        quit(1)
        return
    var town = viewer.board.buurten
    if town.detail or town.counts.kern < 6000 or town.counts.panden < 1500:
        push_error("Incomplete default building layer")
        quit(1)
        return
    town.set_detail(true)
    if viewer.board.urban.mesh != town.original_mesh or (town.groups.panden.visible and not town.meta.bag.east):
        push_error("Independent building modes failed")
        quit(1)
        return
    town.set_detail(false)
    print("PASS: exported viewer opens and reaches present-day Urk")
    quit(0)
