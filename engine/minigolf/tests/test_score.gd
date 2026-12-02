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
