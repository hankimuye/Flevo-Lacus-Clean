extends Camera3D

const DEPRESSION := 55.0
const HEIGHT_FACTOR := 0.65
const ORBIT_SENSITIVITY := 0.22
const REFERENCE_ASPECT := 16.0 / 9.0
const REFERENCE_VERTICAL_FOV := 40.0
var azimuth := 180.0
var coverage_radius := 7500.0
var focus_height := 0.0

func _ready() -> void:
	keep_aspect = Camera3D.KEEP_HEIGHT
	get_viewport().size_changed.connect(_update_projection)
	_update_projection()
	current = true
	_update_transform()

# The authored 16:9 viewing cone is the maximum visible extent.
# A wider viewport narrows the vertical projection instead of revealing
# more terrain at its sides. A narrower viewport retains the vertical FOV.
# Neither adjustment moves the camera or alters the historical coverage radius.
func _update_projection() -> void:
	var size := get_viewport().get_visible_rect().size
	if size.x <= 0.0 or size.y <= 0.0:
		return
	var aspect := size.x / size.y
	var half_tangent := tan(deg_to_rad(REFERENCE_VERTICAL_FOV * 0.5))
	fov = rad_to_deg(2.0 * atan(half_tangent * minf(1.0, REFERENCE_ASPECT / aspect)))

func set_radius(radius: float) -> void:
	set_view(radius,0.0)

# Developer-authored view; the user controls azimuth only.
func set_view(radius: float, target_y: float) -> void:
	coverage_radius = radius
	focus_height = target_y
	_update_transform()

func rotate_pixels(delta_x: float) -> void:
	set_azimuth(azimuth + delta_x * ORBIT_SENSITIVITY)

func set_azimuth(degrees_clockwise: float) -> void:
	azimuth = fposmod(degrees_clockwise, 360.0)
	_update_transform()

func _update_transform() -> void:
	var h := coverage_radius * HEIGHT_FACTOR
	var r := h / tan(deg_to_rad(DEPRESSION))
	var a := deg_to_rad(azimuth)
	position = Vector3(r * sin(a), h + focus_height, -r * cos(a))
	look_at(Vector3(0.0,focus_height,0.0), Vector3.UP)
	# Keep useful depth precision without clipping the test-map footprint.
	near = maxf(1.0, h * 0.002)
	far = coverage_radius * 4.0
