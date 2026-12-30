extends RefCounted
## Screen coordinates and map_rect must use the same viewport units.
## Only touches that start on the map are captured. A new combination of
## fingers always gets a fresh baseline, including after a cancelled touch.

const DRAG_SLOP := 6.0
const MIN_SPAN := 18.0
const PINCH_SLOP := 3.0
const MAX_RATIO := 1.25

var _points: Dictionary = {}
var _bounds := Rect2()
var _anchor := Vector2.ZERO
var _span := 0.0
var _started := false

func reset() -> void:
	_points.clear()
	_started = false
	_span = 0.0

func _distance() -> float:
	var p := _points.values()
	return p[0].distance_to(p[1])

func _rebase() -> void:
	_started = false
	_span = 0.0
	if _points.size() == 1:
		_anchor = _points.values()[0]
	elif _points.size() == 2:
		_span = _distance()

func feed(event: InputEvent, map_rect: Rect2) -> Dictionary:
	var result := {"handled": false, "drag": Vector2.ZERO, "pinch": 1.0, "pinch_end": false}
	if map_rect != _bounds:
		reset()
		_bounds = map_rect
	if not (event is InputEventScreenTouch or event is InputEventScreenDrag):
		return result
	var id: int = event.index
	var pos: Vector2 = event.position
	var inside := pos.is_finite() and map_rect.has_area() and map_rect.has_point(pos)
	var began: bool = event is InputEventScreenTouch and event.pressed and not event.canceled
	if not _points.has(id) and not (began and inside):
		return result
	result.handled = true
	if event is InputEventScreenTouch or not inside:
		result.pinch_end = _points.size() == 2 and _started
		if began and inside:
			_points[id] = pos
		else:
			_points.erase(id)
		_rebase()
		return result

	_points[id] = pos
	if _points.size() == 1:
		var motion := pos - _anchor
		if not _started:
			# Accumulate slow motion while the finger stays inside the dead zone.
			if motion.length() <= DRAG_SLOP:
				return result
			motion -= motion.normalized() * DRAG_SLOP
			_started = true
		result.drag = motion
		_anchor = pos
	elif _points.size() == 2:
		var span := _distance()
		# A near-zero baseline can turn a tiny movement into a large zoom.
		if minf(span, _span) < MIN_SPAN:
			result.pinch_end = _started
			_rebase()
			return result
		if not _started:
			if absf(span - _span) <= PINCH_SLOP:
				return result
			_span += signf(span - _span) * PINCH_SLOP
			_started = true
		result.pinch = clampf(span / _span, 1.0 / MAX_RATIO, MAX_RATIO)
		_span = span
	# Three or more fingers suspend both gestures until one is lifted.
	return result
