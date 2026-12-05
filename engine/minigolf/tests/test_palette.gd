extends GutTest
## The palette: what must be told apart stays apart under every kind of colour vision.


func test_course_stripes_stay_apart_from_each_other_and_the_rail() -> void:
	var stripes := MinigolfPalette.STRIPES
	for look in MinigolfPalette.NAMES:
		var c := MinigolfPalette.named(look)
		for i in stripes.size():
			assert_gt(LilloColours.worst_difference(stripes[i], c.rail), MinigolfPalette.MIN_DIFFERENCE)
			for j in range(i + 1, stripes.size()):
				assert_gt(LilloColours.worst_difference(stripes[i], stripes[j]), MinigolfPalette.MIN_DIFFERENCE,
					"stripes %d and %d" % [i, j])


func test_surfaces_and_the_ball_stand_out_from_the_fairway() -> void:
	for look in MinigolfPalette.NAMES:
		var c := MinigolfPalette.named(look)
		for other in ["sand", "ice", "boost", "ball", "cup"]:
			assert_gt(LilloColours.worst_difference(c.fairway, c[other]), MinigolfPalette.MIN_DIFFERENCE,
				"%s against the fairway in %s" % [other, look])
		for i in MinigolfPalette.BALLS.size():
			assert_gt(LilloColours.worst_difference(c.fairway, MinigolfPalette.BALLS[i]), MinigolfPalette.MIN_DIFFERENCE,
				"ball colour %d in %s" % [i, look])


func test_rails_stand_out_from_the_grass_round_the_track() -> void:
	for look in MinigolfPalette.NAMES:
		var c := MinigolfPalette.named(look)
		for ground in ["fairway", "fairway_edge", "grass"]:
			assert_gt(LilloColours.worst_difference(c.rail, c[ground]), MinigolfPalette.MIN_DIFFERENCE,
				"rail against %s in %s" % [ground, look])
			assert_gt(LilloColours.worst_difference(c.rail_side, c[ground]), MinigolfPalette.MIN_DIFFERENCE,
				"rail side against %s in %s" % [ground, look])


func test_the_aim_dots_warm_from_white_to_yellow_to_red_with_power() -> void:
	for name in ["day", "dusk"]:
		var palette := MinigolfPalette.named(name)
		assert_true(MinigolfBallView.power_colour(palette, 0.0).is_equal_approx(palette.aim), name)
		assert_true(MinigolfBallView.power_colour(palette, 0.5).is_equal_approx(palette.boost), name)
		assert_true(MinigolfBallView.power_colour(palette, 1.0).is_equal_approx(palette.flag), name)


func test_the_night_world_keeps_what_must_be_told_apart() -> void:
	var c := MinigolfPalette.night()
	for other in ["sand", "ice", "boost", "ball", "cup", "rail", "glow"]:
		assert_gt(LilloColours.worst_difference(c.fairway, c[other]), MinigolfPalette.MIN_DIFFERENCE,
			"%s against the night fairway" % other)
	for i in MinigolfPalette.BALLS.size():
		assert_gt(LilloColours.worst_difference(c.fairway, MinigolfPalette.BALLS[i]), MinigolfPalette.MIN_DIFFERENCE,
			"ball colour %d at night" % i)


func test_a_balls_pattern_and_a_flags_band_show_on_them() -> void:
	for i in MinigolfPalette.BALLS.size():
		assert_gt(LilloColours.worst_difference(MinigolfPalette.BALLS[i], MinigolfPalette.BALL_TRIMS[i]),
			MinigolfPalette.MIN_DIFFERENCE, "ball %d's pattern" % i)
	assert_eq(MinigolfPalette.FLAG_CLOTHS.size(), MinigolfCosmetics.FLAGS.size())
	assert_eq(MinigolfPalette.FLAG_BANDS.size(), MinigolfCosmetics.FLAGS.size())
	for i in MinigolfPalette.FLAG_CLOTHS.size():
		assert_gt(LilloColours.worst_difference(MinigolfPalette.FLAG_CLOTHS[i], MinigolfPalette.FLAG_BANDS[i]),
			MinigolfPalette.MIN_DIFFERENCE, "flag %d's band" % i)
