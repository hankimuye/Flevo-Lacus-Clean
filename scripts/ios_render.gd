extends RefCounted
## Set once after the historical and modern views have joined. Keep the
## logical 1280 × 720 projection used by the labels, touch input and cameras.
## Only the 3D buffers use a lower resolution. Keep UI and 2D text intact.
static func configure(field, pixels: Vector2i, display_scale: float) -> void:
	var short_side := mini(pixels.x, pixels.y) / maxf(display_scale, 1.0)
	var ratio := 0.75 if short_side < 600.0 else 0.875
	# field.wide also serves as board.screen. These three targets can
	# contribute to the same transition, so give them the same settings.
	for view: SubViewport in [field.wide, field.detail.viewport, field.chart]:
		view.scaling_3d_mode = Viewport.SCALING_3D_MODE_BILINEAR
		view.scaling_3d_scale = ratio
		view.msaa_3d = Viewport.MSAA_DISABLED
