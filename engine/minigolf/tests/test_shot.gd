extends GutTest
## The pull-back gesture as a model: direction, power curve, cancel zone and haptic steps.


func test_the_shot_goes_opposite_to_the_drag() -> void:
	var shot := MinigolfShot.aim(Vector2(300, 300), Vector2(300, 500), 1000.0)
	assert_eq(shot.direction, Vector2(0, -1))
	assert_false(shot.cancelled)


func test_the_first_half_of_the_drag_gives_a_third_of_the_power() -> void:
	assert_almost_eq(MinigolfShot.power_for(0.5), 1.0 / 3.0, 0.0001)
	assert_almost_eq(MinigolfShot.power_for(0.25), 1.0 / 6.0, 0.0001)
	assert_almost_eq(MinigolfShot.power_for(1.0), 1.0, 0.0001)
	assert_almost_eq(MinigolfShot.power_for(2.0), 1.0, 0.0001)
	assert_gt(MinigolfShot.power_for(0.75), MinigolfShot.power_for(0.5))


func test_dragging_back_to_the_start_cancels() -> void:
	assert_true(MinigolfShot.aim(Vector2(300, 300), Vector2(310, 320), 1000.0).cancelled)
	assert_false(MinigolfShot.aim(Vector2(300, 300), Vector2(300, 380), 1000.0).cancelled)


func test_the_phone_ticks_at_a_third_two_thirds_and_full() -> void:
	var start := Vector2(0, 0)
	var full := (MinigolfShot.FULL_DRAG) * 1000.0
	var cancel := MinigolfShot.CANCEL * 1000.0
	var at := func(f: float) -> int:
		return MinigolfShot.aim(start, Vector2(0, cancel + (full - cancel) * f), 1000.0).step
	assert_eq(at.call(0.2), 0)
	assert_eq(at.call(0.4), 1)
	assert_eq(at.call(0.7), 2)
	assert_eq(at.call(1.0), 3)
	assert_eq(at.call(1.5), 3)
