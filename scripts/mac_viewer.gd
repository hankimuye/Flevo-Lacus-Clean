extends Node
## Desktop controls stay in logical points. The existing camera paths and
## pointer coordinates keep their 976 × 549 reference frame on both maps.
var app
var surface := preload("res://scripts/ios_map.gd").new()
var pane := Vector2.ZERO
var _zoom := Vector2.ONE

func install(viewer) -> void:
	app = viewer
	process_priority = 5
	surface.install(app)
	app.field.clip_contents = true
	for item in [app._illustratie, app.field.curtain]:
		item.set_anchors_preset(Control.PRESET_TOP_LEFT)
	app.ui.position = Vector2.ZERO
	app.ui.scale = Vector2.ONE
	# Leave the heading, story and legend together and pin the lower actions.
	for item in app.rail.get_children():
		if item is Control and item.position.y >= 376.:
			item.set_anchor(SIDE_TOP, 1.)
			item.set_anchor(SIDE_BOTTOM, 1.)
	var bar: PanelContainer = app.old_bar
	var style := bar.get_theme_stylebox("panel").duplicate() as StyleBoxFlat
	style.set_corner_radius_all(0)
	for side in [SIDE_LEFT, SIDE_RIGHT]: style.set_content_margin(side, 14.)
	for side in [SIDE_TOP, SIDE_BOTTOM]: style.set_content_margin(side, 6.)
	bar.add_theme_stylebox_override("panel", style)
	app.interface.slider.get_parent().add_theme_constant_override("separation", 3)
	bar.grow_vertical = Control.GROW_DIRECTION_BEGIN
	bar.offset_left = 0.
	bar.offset_right = 0.
	bar.offset_top = -110.
	bar.offset_bottom = 0.
	bar.resized.connect(layout)
	layout()

# Invert the map stretch around a fixed edge or centre. This also keeps
# the original local button coordinates for scripts that swap toolbar rows.
func _pin(item: Control, anchor: Vector2) -> void:
	item.pivot_offset = anchor - item.position
	item.scale = Vector2.ONE / _zoom

func _toolbar() -> void:
	var basis: Vector2 = app.field.size
	for host in [app.field, app.board]:
		for item in host.get_children():
			if not (item is Button or item is Container or item is Panel): continue
			var edge := Vector2.ZERO
			if item == app.tilts or item == app.angles[false].get_parent():
				edge.x = basis.x
			elif item == app.gauge.get_parent() or item == app.seek.get_parent():
				edge = basis * Vector2(.5, 1.)
			elif item == app.harbour_button or item == app.roads_button:
				edge.y = basis.y
			_pin(item, edge)
	_pin(app.ruler, Vector2(0., basis.y))
	_shortcuts()

func _shortcuts() -> void:
	# The ice and medieval views use opposite edges of the map.
	var row: Control = app.shortcuts
	_pin(row, Vector2(0., app.field.size.y if row.position.y > app.field.size.y * .5 else 0.))

func layout() -> void:
	var room: Vector2 = app.interface.root.size
	if room.x < 1. or room.y < 1.: return
	var p = app.presentation
	var expanded: bool = p.active
	app.ui.size = room
	var left: float = app.rail.size.x + 24.
	var height: float = room.y - app.old_bar.size.y
	app.rail.position = Vector2(12., 12.)
	app.rail.size.y = height - 24.
	app._fit_caption()
	var origin := Vector2.ZERO if expanded else Vector2(left, 0.)
	pane = room if expanded else Vector2(room.x - left, height)
	if pane.x < 1. or pane.y < 1.: return
	_zoom = pane / app.field.size
	for host in [app.field, app.board]:
		host.position = origin
		host.scale = _zoom
	app.references.position = origin
	app.references.size = pane
	app.refs_text.size = pane - Vector2(38., 36.)
	app.dial.position = origin + pane - app.dial.size - Vector2(14., 11.)
	p.hud.size = room
	p.tools.position = Vector2(14., 12.)
	p.tools.size.x = room.x - 28.
	p.card.position = Vector2(14., room.y - 95.)
	_toolbar()
	# Illustrations and scanned sources use square pixels. Insets reserve
	# space for controls, including the date card in presentation mode.
	for item in [app._illustratie, app.field.curtain]:
		item.size = pane
		item.scale = Vector2.ONE / _zoom
	app._illustratie.queue_redraw()
	app.trouwboek.formaat()
	var top := 72. if expanded else 54.
	var bottom := 102. if expanded else 59.
	var safe := Rect2(0., top, pane.x, pane.y - top - bottom)
	for chart in [app.gewesten, app.keulen, app.dienen, app.bagger, app.vissersleed]:
		chart.fit_mobile(pane, false, safe)
	surface.resize(pane, Rect2(Vector2.ZERO, pane))
	app.ruler.queue_redraw()
	app.board.names.queue_redraw()

func _process(_delta: float) -> void:
	if not is_instance_valid(app) or not app.canvas.visible: return
	surface.sync()
	if app.shortcuts.visible: _shortcuts()
