extends Node
## Optional observer for the POC-07A test export. Activate with ?probe=1.
## The driver reads JSON.parse(window.flevoProbe) after a rendered frame.
## Writing a finite numeric window.flevoYear requests an ordinary year selection.

var _window
var _draws := 0

func _ready() -> void:
    set_process(false)
    if not OS.has_feature("web"):
        return
    _window = JavaScriptBridge.get_interface("window")
    if not "probe=1" in String(_window.location.search).trim_prefix("?").split("&"):
        return
    _window.flevoYear = null
    _window.flevoProbe = null
    RenderingServer.frame_post_draw.connect(_after_draw)
    set_process(true)

func _process(_delta: float) -> void:
    var year = _window.flevoYear
    if year == null or _draws < 3:
        return
    _window.flevoYear = null
    if typeof(year) in [TYPE_FLOAT, TYPE_INT] and is_finite(year) and -200000 <= year and year <= 2040:
        get_tree().current_scene.pick_year(float(year))

func _area(node: Control) -> Dictionary:
    var rect := node.get_global_rect()
    return {"x": rect.position.x, "y": rect.position.y, "w": rect.size.x,
            "h": rect.size.y, "visible": node.is_visible_in_tree()}

func _after_draw() -> void:
    var app = get_tree().current_scene
    if app == null or not app.unified or not app.board.view_ready:
        return
    _draws += 1
    if _draws >= 3:
        _window.flevoProbe = JSON.stringify(_snapshot(app))

func _snapshot(app) -> Dictionary:
    var size := get_viewport().get_visible_rect().size
    if not app.canvas.visible:
        return {"frame": _draws, "year": app.selected_date, "atlas": true,
                "play": _area(app.play), "label": app.play.text,
                "back": _area(app.east_button), "backLabel": app.east_button.text}
    var expanded: bool = app.presentation.active
    var timeline: HSlider = app.presentation.slider if expanded else app.interface.slider
    var slider := _area(timeline)
    slider.merge({"min": timeline.min_value, "max": timeline.max_value, "value": timeline.value})
    var local: bool = app.board.visible
    var camera: Camera3D = app.board.camera if local else app.field.visible_camera()
    var town = app.board.buurten
    return {
        "frame": _draws, "ticks": Time.get_ticks_msec(), "width": size.x, "height": size.y,
        "atlas": false, "home": _area(app.atlas_button), "openMaps": _area(app.map_archive),
        "year": app.selected_date, "stamp": app.interface.date_label.text, "modern": app.MODERN_DATE, "bearing": app.bearing,
        "play": _area(app.presentation.play if expanded else app.play), "label": app.play.text,
        "board": local, "detail": town.detail, "moving": app.moving_time or app.work_playing, "expanded": expanded,
        "camera": [camera.position.x, camera.position.y, camera.position.z, camera.size],
        "slider": slider, "map": _area(app.board if local else app.field),
        "layers": app.layers.enabled, "kern": town.counts.kern, "panden": town.counts.panden
    }
