extends GutTest
## Medal times from a reference run, the medal a time earns, and today's round.


func test_medals_add_aiming_time_and_rise() -> void:
	var medals := MinigolfScore.medals_for(100, 1)
	assert_eq(medals, [210, 330, 480])
	assert_true(medals[0] < medals[1] and medals[1] < medals[2])


func test_a_time_earns_the_best_medal_it_beats() -> void:
	var medals := [300, 450, 660]
	assert_eq(MinigolfScore.medal(300, medals), MinigolfScore.Medal.GOLD)
	assert_eq(MinigolfScore.medal(301, medals), MinigolfScore.Medal.SILVER)
	assert_eq(MinigolfScore.medal(660, medals), MinigolfScore.Medal.BRONZE)
	assert_eq(MinigolfScore.medal(661, medals), MinigolfScore.Medal.NONE)
	assert_eq(MinigolfScore.stars(661, medals), 1, "finishing a hole earns a star")
	assert_eq(MinigolfScore.stars(0, medals), 0)
	assert_eq(MinigolfScore.seconds(743), "12.4")


func test_a_run_says_how_far_the_next_medal_was() -> void:
	var medals := [300, 450, 660]
	assert_eq(MinigolfScore.to_next_medal(300, medals), {}, "gold is the last")
	assert_eq(MinigolfScore.to_next_medal(301, medals), {"medal": 3, "ticks": 6}, "never 0.0 s away")
	assert_eq(MinigolfScore.to_next_medal(480, medals), {"medal": 2, "ticks": 30})
	assert_eq(MinigolfScore.to_next_medal(700, medals), {"medal": 1, "ticks": 42})


func test_times_read_with_a_comma_in_spanish_and_a_point_in_english() -> void:
	assert_eq(MinigolfScore.time(108, "es"), "1,8 s")
	assert_eq(MinigolfScore.time(108, "en"), "1.8 s")
	assert_eq(MinigolfScore.time(743, "es"), "12,4 s")
	assert_eq(MinigolfScore.seconds(743, "es"), "12,4")
	assert_eq(MinigolfScore.seconds(743, "en"), "12.4")
	var es := MinigolfTexts.for_language("es")
	assert_eq(es.share_text % ["5 dic", "Lola", MinigolfScore.time(1044, "es"), "🥇", "x"],
		"⛳ ¿Hoyo en uno? · Ronda del 5 dic · Lola: 17,4 s 🥇\nCompite con mi fantasma: x")
	assert_eq(es.medal_times % [MinigolfScore.time(210, "es"), MinigolfScore.time(330, "es"), MinigolfScore.time(480, "es")],
		"Oro 3,5 s · Plata 5,5 s · Bronce 8,0 s")


func test_the_clock_warns_only_as_a_medal_is_about_to_slip() -> void:
	var medals := [300, 450, 660]
	assert_false(MinigolfScore.medal_slipping(100, medals))
	assert_true(MinigolfScore.medal_slipping(250, medals), "gold about to go")
	assert_false(MinigolfScore.medal_slipping(320, medals))
	assert_true(MinigolfScore.medal_slipping(640, medals), "bronze about to go")
	assert_false(MinigolfScore.medal_slipping(700, medals), "nothing left to lose")


func test_todays_round_is_the_same_for_everybody_and_pinned() -> void:
	var day := LilloDaily.day_of("2026-12-02")
	assert_eq(MinigolfDaily.round_of(day), MinigolfDaily.round_of(day))
	assert_eq(MinigolfDaily.round_of(day), PINNED_2026_12_02)
	assert_eq(MinigolfDaily.round_of(day + 1), PINNED_2026_12_03)


func test_a_round_is_three_different_holes_in_course_order() -> void:
	var all := MinigolfCourses.all_holes().map(func(h: MinigolfHole) -> String: return h.id)
	for day in range(20000, 20060):
		var ids := MinigolfDaily.round_of(day)
		assert_eq(ids.size(), 3)
		assert_ne(ids[0], ids[1])
		assert_ne(ids[1], ids[2])
		assert_true(all.find(ids[0]) < all.find(ids[1]) and all.find(ids[1]) < all.find(ids[2]))


const PINNED_2026_12_02 := ["meadow-4", "meadow-6", "sierra-5"]
const PINNED_2026_12_03 := ["meadow-2", "coast-1", "coast-4"]
