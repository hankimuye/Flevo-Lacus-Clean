extends RefCounted
## The atlas calculates label positions, camera paths and level of detail
## in a 1280 × 720 reference frame. Keep that coordinate system intact.
## Each existing viewport renders once through a child of its logical
## camera. Only the render lens has a different orthographic extent.
const REFERENCE := Vector2i(1280, 720)
const ASPECT := 16. / 9.
var app
var lenses: Array[Camera3D] = []
var _names: Dictionary = {}
var aspect := ASPECT
var wide_scale := 1.
var local_scale := 1.
var _caption_uv := Rect2(0., 0., 1., 1.)

func install(viewer) -> void:
	app = viewer
	var f = app.field
	f.close.shore_driver.sea.set_shader_parameter("expanded_sea",true)
	for label: Label3D in f.regional.northern_labels.values() + f.regional.labels.values() + [f.regional.river]:
		_names[label] = label.layers
	for camera: Camera3D in [f.regional.camera, f.close.camera, f.late.camera]:
		var lens := Camera3D.new()
		lens.name = "MobileLens"
		lens.projection = Camera3D.PROJECTION_ORTHOGONAL
		camera.add_child(lens)
		lens.make_current()
		lenses.append(lens)

func resize(pane: Vector2, safe: Rect2) -> void:
	if pane.x < 1. or pane.y < 1.: return
	aspect = pane.aspect()
	_caption_uv = Rect2(safe.position / pane, safe.size / pane)
	# Redistribute the existing pixel budget across the new shape.
	var height := sqrt(float(REFERENCE.x * REFERENCE.y) / aspect)
	var target := Vector2i(roundi(height * aspect), roundi(height))
	var f = app.field
	for view: SubViewport in [f.wide, f.detail.viewport, f.chart]:
		if view.size == target and view.size_2d_override == REFERENCE: continue
		view.size_2d_override = REFERENCE
		view.size = target
		view.render_target_update_mode = SubViewport.UPDATE_ONCE
	f.mixer.set_shader_parameter("map_aspect", aspect)
	sync()

func _limits(frame: Vector3, grid: Vector4, pitch: float, yaw: float) -> float:
	var r = app.field.regional
	var bounds := Rect2(grid.x, grid.y, grid.z * r.STEP, grid.w * r.STEP)
	return r._span(Vector2(frame.x, frame.z), pitch, yaw, bounds, 500., aspect * .5)

func _wide_span(camera: Camera3D) -> float:
	var r = app.field.regional
	var b = app.board
	var pitch := asin(clampf(camera.basis.z.y, .01, 1.))
	var yaw: float = r.bearing
	var desired := camera.size * maxf(1., ASPECT / aspect)
	var limit: float
	if b.in_works:
		var frame: Vector3 = b.current
		var radius: float = b.MAP_LIMIT
		limit = r._span(Vector2(frame.x,frame.z), pitch, yaw, Rect2(-radius,-radius,2.*radius,2.*radius), 500., aspect*.5)
		# Keep the 1850 frame identical on both sides of the handover.
		if b.mode == "follow" and b.year < 1894.:
			var before := _limits(b.OLD, r.OLD_GRID, pitch, yaw)
			limit = minf(limit, lerpf(before, desired, smoothstep(1850.,1894.,b.year)))
	elif r.year < r.JOIN:
		var at := Vector2(r.framing.x, r.framing.z)
		var radius: float = r.ICE_LIMIT
		var ice := Rect2(-radius,-radius,2.*radius,2.*radius)
		limit = r._span(at.rotated(r.ICE_ANGLE), pitch, yaw-r.ICE_ANGLE, ice, 16072., aspect*.5)
		var extent := 80000.*maxf(1.,r.framing.y / 64000.)
		limit = minf(limit, r._span(at, pitch, yaw, Rect2(-extent,-extent,2.*extent,2.*extent), 16072., aspect*.5))
		if r.source_part > .8:
			var basin := _limits(r.framing, r.WIDE_GRID, pitch, yaw)
			limit = minf(limit, lerpf(desired, basin, smoothstep(.8, 1., r.source_part)))
	else:
		limit = _limits(r.framing, r.WIDE_GRID if r.year < 900. else r.OLD_GRID, pitch, yaw)
		if r.year > 800. and r.year < 900.:
			var old := _limits(r._at_900, r.OLD_GRID, pitch, yaw)
			limit = minf(limit, lerpf(desired, old, smoothstep(800.,900.,r.year)))
	# Never present a larger footprint outside the source than the
	# original atlas, even if a close-up temporarily moves off the grid.
	var baseline := camera.size * minf(1., ASPECT / aspect)
	return clampf(limit, baseline, desired)

func _project(lens: Camera3D, factor: float) -> void:
	var camera := lens.get_parent() as Camera3D
	if lens.near != camera.near: lens.near = camera.near
	if lens.far != camera.far: lens.far = camera.far
	if lens.cull_mask != camera.cull_mask: lens.cull_mask = camera.cull_mask
	var span := camera.size * factor
	if not is_equal_approx(lens.size, span): lens.size = span

func _fit_names(camera: Camera3D) -> void:
	# Leave the historical visibility flags and anchor positions intact.
	# Suppress a partial word if the source bounds force a tighter crop.
	var span := Vector2(aspect, 1.) * lenses[0].size
	var frame := Rect2((_caption_uv.position - Vector2(.5,.5)) * span, _caption_uv.size * span)
	for label: Label3D in _names:
		if not label.is_visible_in_tree(): continue
		var point := camera.to_local(label.global_position)
		var unit := label.pixel_size * label.font_size
		var margin := Vector2(.34 * label.text.length() + .25, .75) * unit
		var inside := frame.encloses(Rect2(Vector2(point.x, -point.y) - margin, margin * 2.))
		var mask: int = _names[label] if inside else 0
		if label.layers != mask: label.layers = mask

func _overlay(node: Control, factor: float) -> void:
	# A marker at the centre stays fixed. All other offsets use the same
	# metres per point on both axes as the resized render lens.
	node.pivot_offset = node.size * .5
	node.scale = Vector2(ASPECT / aspect, 1.) / factor

func sync() -> void:
	var f = app.field
	wide_scale = _wide_span(f.regional.camera) / f.regional.camera.size
	local_scale = maxf(1., ASPECT / aspect)
	_project(lenses[0], wide_scale)
	_project(lenses[1], local_scale)
	_project(lenses[2], local_scale)
	if f.wide.render_target_update_mode != SubViewport.UPDATE_DISABLED:
		_fit_names(f.regional.camera)
	_overlay(app.board.names, wide_scale)
	# Modern place names are painted in the original atlas coordinates.
	# Convert the same visible area back through the marker transform.
	var names: Control = app.board.names
	var visible := Rect2(_caption_uv.position * names.size, _caption_uv.size * names.size)
	var bounds := names.get_transform().affine_inverse() * visible
	if not app.board.label_bounds.is_equal_approx(bounds):
		app.board.label_bounds = bounds
		names.queue_redraw()
	_overlay(f.point, wide_scale)
	_overlay(app.study, wide_scale)
	_overlay(app.tags, local_scale)
