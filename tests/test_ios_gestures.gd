extends SceneTree

const Gestures = preload("res://scripts/ios_gestures.gd")
const MAP := Rect2(20, 45, 600, 370)
var gestures := Gestures.new()
var checks := 0
var failures := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL ", label)

func touch(id: int, x: float, down := true, cancel := false) -> Dictionary:
	var e := InputEventScreenTouch.new()
	e.index = id
	e.position = Vector2(x, 100)
	e.pressed = down
	e.canceled = cancel
	return gestures.feed(e, MAP)

func move(id: int, x: float, y := 100.0, rect := MAP) -> Dictionary:
	var e := InputEventScreenDrag.new()
	e.index = id
	e.position = Vector2(x, y)
	return gestures.feed(e, rect)

func _initialize() -> void:
	check(not gestures.feed(InputEventMouseMotion.new(), MAP).handled, "Mouse remains available")
	check(not touch(0, 10).handled, "Outside start")
	check(not move(0, 200).handled, "Touch cannot enter from another control")
	check(touch(4, 100).handled, "Nonzero touch index")
	check(move(4, 103).drag == Vector2.ZERO, "Slop")
	check(move(4, 105).drag == Vector2.ZERO, "No wobble")
	check(move(4, 110).drag == Vector2(4, 0), "Continuous onset")
	check(move(4, 120, 115).drag == Vector2(10, 15), "Screen displacement")
	touch(4, 120, false)
	check(not move(4, 150).handled, "Released")
	touch(4, 100)
	touch(7, 200)
	check(move(7, 202).pinch == 1., "Pinch slop")
	var zoom := move(7, 210)
	check(is_equal_approx(zoom.pinch, 110. / 103.) and zoom.drag == Vector2.ZERO, "Pinch out without drag")
	check(is_equal_approx(move(4, 110).pinch, 100. / 110.), "Pinch in")
	check(move(7, 560).pinch == Gestures.MAX_RATIO, "Bounded scale")
	check(touch(7, 560, false).pinch_end, "Settle pinch")
	check(move(4, 111).drag == Vector2.ZERO, "No jump from two to one")
	touch(9, 112)
	check(move(9, 175).pinch == 1., "Tiny initial span ignored")
	check(move(9, 187).pinch > 1., "Rebase tiny span")
	check(touch(3, 300).pinch_end, "Third finger settles")
	check(move(9, 205).pinch == 1., "Three-finger hold")
	touch(3, 300, false)
	check(move(9, 206).pinch == 1., "New two-finger baseline")
	check(move(9, 240).pinch > 1., "Re-enter pinch")
	check(touch(9, 240, false, true).pinch_end, "Cancelled pinch")
	check(move(4, 113).drag == Vector2.ZERO, "After cancellation")
	check(move(4, 630).drag == Vector2.ZERO, "Finger left map")
	check(not move(4, 500).handled, "No re-entry until new press")
	touch(0, 100)
	check(not move(0, 200, 150, Rect2(0, 0, 320, 540)).handled, "Rotation cancels drag")
	touch(3, 200)
	gestures.reset()
	check(not move(3, 210).handled, "Backgrounding cancels drag")
	print("iOS map gestures: ", checks, " checks, ", failures, " failures")
	quit(1 if failures else 0)
