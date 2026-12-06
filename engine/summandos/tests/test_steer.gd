extends GutTest
## A drag steers the squad once, whether it comes from a finger or a mouse.


func _touch_drag(dx: float) -> InputEventScreenDrag:
	var event := InputEventScreenDrag.new()
	event.relative = Vector2(dx, 0)
	return event


func _mouse_motion(dx: float, emulated: bool) -> InputEventMouseMotion:
	var event := InputEventMouseMotion.new()
	event.relative = Vector2(dx, 0)
	if emulated:
		event.device = InputEvent.DEVICE_ID_EMULATION
	return event


func test_a_finger_steers_once_not_as_a_touch_and_again_as_its_emulated_mouse() -> void:
	var touch := SummandosSteer.shift(_touch_drag(72.0), true, 720.0, 10.0)
	var echo := SummandosSteer.shift(_mouse_motion(72.0, true), true, 720.0, 10.0)
	assert_gt(touch, 0.0, "the touch drag steers")
	assert_eq(echo, 0.0, "the mouse motion Godot makes from that touch does not steer again")


func test_a_mouse_steers_as_far_as_a_finger() -> void:
	var finger := SummandosSteer.shift(_touch_drag(72.0), true, 720.0, 10.0)
	var mouse := SummandosSteer.shift(_mouse_motion(72.0, false), true, 720.0, 10.0)
	assert_eq(mouse, finger, "the same drag steers the same on a phone and on a desktop")
	assert_eq(SummandosSteer.shift(_mouse_motion(72.0, false), false, 720.0, 10.0), 0.0, "a mouse that is not pressed does not steer")


func test_events_that_are_not_drags_do_not_steer() -> void:
	assert_eq(SummandosSteer.shift(InputEventKey.new(), true, 720.0, 10.0), 0.0)


func test_a_second_finger_steers_by_the_same_reach() -> void:
	var second := _touch_drag(72.0)
	second.index = 1
	assert_almost_eq(SummandosSteer.shift(second, true, 720.0, 10.0), 72.0 / 720.0 * 10.0 * 2.8, 0.0001,
		"Godot emulates the mouse for the first finger only, so a second one steers by the full reach")
