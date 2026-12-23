extends GutTest
## Cosmetics: earned by medals, course cups and days played, never lost, never worn before they
## are earned, and carried in the share code with the ball's colour and pattern as one id.

const PATH := "user://test_minigolf_cosmetics.cfg"


func before_each() -> void:
	LilloSettings.wipe(PATH)


func after_all() -> void:
	LilloSettings.wipe(PATH)


## Medals on `count` holes in course order: `gold` decides gold or bronze.
func _medals(count: int, gold: bool) -> void:
	var done := 0
	for c in MinigolfCourses.course_count():
		for n in MinigolfCourses.hole_count(c):
			if done >= count:
				return
			var hole := MinigolfCourses.hole(c, n + 1)
			MinigolfProgress.record(hole.id, hole.medals[0] if gold else hole.medals[2], PATH)
			done += 1


func test_the_first_of_each_is_always_there() -> void:
	var nothing := MinigolfProgress.stats(PATH)
	for kind in ["pattern", "trail", "flag"]:
		assert_true(MinigolfCosmetics.unlocked(kind, 0, nothing), kind)
		for i in range(1, MinigolfCosmetics.rules_of(kind).size()):
			assert_false(MinigolfCosmetics.unlocked(kind, i, nothing), "%s %d needs playing" % [kind, i])
		assert_false(MinigolfCosmetics.unlocked(kind, 99, nothing))
	assert_eq(MinigolfCosmetics.PATTERNS.size(), MinigolfCosmetics.PATTERN_RULES.size())
	assert_eq(MinigolfCosmetics.TRAILS.size(), MinigolfCosmetics.TRAIL_RULES.size())
	assert_eq(MinigolfCosmetics.FLAGS.size(), MinigolfCosmetics.FLAG_RULES.size())


func test_medals_and_cups_unlock_patterns_and_flags() -> void:
	_medals(3, false)
	var s := MinigolfProgress.stats(PATH)
	assert_eq([s.medals, s.golds], [3, 0])
	assert_true(MinigolfCosmetics.unlocked("pattern", 1, s), "three medals: the band")
	assert_false(MinigolfCosmetics.unlocked("pattern", 2, s))
	assert_false(MinigolfCosmetics.unlocked("flag", 1, s))
	_medals(6, false)
	s = MinigolfProgress.stats(PATH)
	assert_eq(s.cups, [true, false, false])
	assert_true(MinigolfCosmetics.unlocked("flag", 1, s), "Meadow's cup: its flag")
	assert_false(MinigolfCosmetics.unlocked("flag", 2, s))
	_medals(6, true)
	s = MinigolfProgress.stats(PATH)
	assert_eq([s.golds, s.gold_courses], [6, 1])
	assert_true(MinigolfCosmetics.unlocked("pattern", 3, s), "gold on a whole course: halves")
	assert_false(MinigolfCosmetics.unlocked("trail", 3, s), "nine golds for the comet")
	_medals(18, true)
	s = MinigolfProgress.stats(PATH)
	assert_eq(s.cups, [true, true, true])
	for i in MinigolfCosmetics.FLAGS.size():
		assert_true(MinigolfCosmetics.unlocked("flag", i, s), "every flag with gold everywhere")
	assert_true(MinigolfCosmetics.unlocked("trail", 3, s))


func test_a_finish_slower_than_bronze_counts_for_no_medal_or_cup() -> void:
	for n in MinigolfCourses.hole_count(0):
		var hole := MinigolfCourses.hole(0, n + 1)
		MinigolfProgress.record(hole.id, hole.medals[2] + 1, PATH)
	var s := MinigolfProgress.stats(PATH)
	assert_eq([s.medals, s.golds, s.course_medals[0]], [0, 0, 0], "no medal shown, none counted")
	assert_false(s.cups[0], "no cup for finishing slowly")
	assert_false(MinigolfCosmetics.unlocked("pattern", 1, s))
	assert_false(MinigolfCosmetics.unlocked("flag", 1, s))
	assert_eq(MinigolfCosmetics.progress(MinigolfCosmetics.PATTERN_RULES[1], s), [0, 3])
	assert_true(MinigolfProgress.course_open(1, PATH), "finishing still opens the next course")


func test_days_in_a_row_unlock_trails_and_the_best_streak_is_kept() -> void:
	var day := 20900
	for d in [day, day + 1, day + 2]:
		MinigolfProgress.count_day(d, PATH)
	MinigolfProgress.count_day(day + 2, PATH)
	assert_eq(MinigolfProgress.streak(day + 2, PATH), 3)
	assert_eq(MinigolfProgress.streak(day + 3, PATH), 3, "still alive until the day is over")
	assert_eq(MinigolfProgress.streak(day + 4, PATH), 0, "a day missed ends it")
	var s := MinigolfProgress.stats(PATH)
	assert_eq([s.days, s.best_streak], [3, 3])
	assert_true(MinigolfCosmetics.unlocked("trail", 1, s), "three days: sparkle")
	assert_false(MinigolfCosmetics.unlocked("trail", 2, s))
	MinigolfProgress.count_day(day + 5, PATH)
	MinigolfProgress.count_day(day + 6, PATH)
	s = MinigolfProgress.stats(PATH)
	assert_eq([s.days, s.best_streak], [5, 3], "a new run does not lower the best")
	for d in range(day + 7, day + 10):
		MinigolfProgress.count_day(d, PATH)
	assert_true(MinigolfCosmetics.unlocked("trail", 2, MinigolfProgress.stats(PATH)), "five in a row: rainbow")


func test_a_date_set_back_keeps_the_streak_and_adds_nothing() -> void:
	var day := 20900
	for d in [day, day + 1, day + 2]:
		MinigolfProgress.count_day(d, PATH)
	for back in [1, 2]:
		assert_eq(MinigolfProgress.streak(day + 2 - back, PATH), 3, "%d back: still shown" % back)
		assert_true(MinigolfProgress.keep_official(day + 2 - back, "PD1x", PATH), "the round played is kept")
		assert_eq(MinigolfProgress.streak(day + 2 - back, PATH), 3, "%d back: playing changes nothing" % back)
	var s := MinigolfProgress.stats(PATH)
	assert_eq([s.days, s.best_streak], [3, 3], "going back and forth builds nothing")
	MinigolfProgress.count_day(day + 3, PATH)
	assert_eq(MinigolfProgress.streak(day + 3, PATH), 4, "the next day goes on from the last one played")
	assert_eq(MinigolfProgress.streak(day, PATH), 0, "three back: the clock had been ahead")
	MinigolfProgress.count_day(day, PATH)
	assert_eq(MinigolfProgress.streak(day, PATH), 1, "and playing starts again")
	assert_eq(MinigolfProgress.stats(PATH).best_streak, 4)


func test_keeping_the_days_official_round_counts_the_day_once() -> void:
	assert_true(MinigolfProgress.keep_official(20900, "PD1x", PATH))
	assert_false(MinigolfProgress.keep_official(20900, "PD1y", PATH))
	assert_eq(MinigolfProgress.stats(PATH).days, 1)
	MinigolfProgress.tidy(20910, PATH)
	assert_eq(MinigolfProgress.stats(PATH).days, 1, "tidying old tables keeps the count")
	assert_eq(MinigolfProgress.streak(20901, PATH), 1)


func test_nothing_unearned_is_worn_or_kept() -> void:
	MinigolfProgress.save_cosmetics(3, 2, 4, PATH)
	var me := MinigolfProgress.profile(PATH)
	assert_eq([me.pattern, me.trail, me.flag], [0, 0, 0])
	LilloSettings.write("trail", 3, PATH)
	assert_eq(MinigolfProgress.profile(PATH).trail, 0, "a stored choice not earned shows the first")
	_medals(3, false)
	MinigolfProgress.save_profile("Lola", 1, 4, PATH)
	MinigolfProgress.save_cosmetics(1, 0, 0, PATH)
	me = MinigolfProgress.profile(PATH)
	assert_eq([me.colour, me.pattern], [4, 1])
	assert_eq(me.ball, MinigolfCosmetics.ball_id(4, 1))


func test_a_ball_id_carries_colour_and_pattern() -> void:
	for colour in MinigolfPalette.BALLS.size():
		assert_eq(MinigolfCosmetics.ball_id(colour, 0), colour, "a plain ball keeps its old id")
		for pattern in MinigolfCosmetics.PATTERNS.size():
			var id := MinigolfCosmetics.ball_id(colour, pattern)
			assert_eq([MinigolfCosmetics.colour_of(id), MinigolfCosmetics.pattern_of(id)], [colour, pattern])
			assert_true(MinigolfCosmetics.ball_known(id, MinigolfPalette.BALLS.size()))
			assert_lt(id, 256, "fits the code's byte")
	assert_false(MinigolfCosmetics.ball_known(MinigolfPalette.BALLS.size(), MinigolfPalette.BALLS.size()))
	assert_false(MinigolfCosmetics.ball_known(MinigolfCosmetics.ball_id(0, MinigolfCosmetics.PATTERNS.size()),
		MinigolfPalette.BALLS.size()))


func test_a_code_carries_the_ball_pattern_trail_and_flag() -> void:
	var hole := MinigolfCourses.by_id("meadow-1")
	var played := MinigolfDemo.play(hole, hole.solution)
	var run := {"day": 20900, "id": 5, "name": "Iker", "avatar": 6, "ball": MinigolfCosmetics.ball_id(3, 2), "trail": 2,
		"flag": 4, "kind": MinigolfShareCode.KIND_CHALLENGE,
		"holes": [{"hole": hole.id, "ticks": played.ticks, "strokes": played.strokes, "ghost": played.ghost}]}
	var back := MinigolfShareCode.read(MinigolfShareCode.encode(run))
	assert_eq([back.ball, back.trail, back.flag], [MinigolfCosmetics.ball_id(3, 2), 2, 4])
	run.ball = MinigolfCosmetics.ball_id(3, MinigolfCosmetics.PATTERNS.size())
	assert_eq(MinigolfShareCode.read(MinigolfShareCode.encode(run)), {}, "an unknown pattern is refused")
	run.ball = 3
	run.trail = MinigolfCosmetics.TRAILS.size()
	assert_eq(MinigolfShareCode.read(MinigolfShareCode.encode(run)), {}, "an unknown trail is refused")
	run.trail = 0
	run.flag = MinigolfCosmetics.FLAGS.size()
	assert_eq(MinigolfShareCode.read(MinigolfShareCode.encode(run)), {}, "an unknown flag is refused")


func test_a_shared_code_wears_the_players_cosmetics() -> void:
	_medals(18, true)
	MinigolfProgress.save_profile("Lola", 2, 5, PATH)
	MinigolfProgress.save_cosmetics(3, 3, 4, PATH)
	var dressed := MinigolfProgress.dressed({"day": 1, "id": 2, "name": "?", "avatar": 0, "ball": 0, "holes": []}, PATH)
	assert_eq([dressed.name, dressed.avatar, dressed.ball, dressed.trail, dressed.flag],
		["Lola", 2, MinigolfCosmetics.ball_id(5, 3), 3, 4])


func test_a_locked_item_says_how_far_the_player_is() -> void:
	_medals(7, true)
	var s := MinigolfProgress.stats(PATH)
	assert_eq(MinigolfCosmetics.progress({"golds": 9}, s), [7, 9])
	assert_eq(MinigolfCosmetics.progress({"medals": 3}, s), [3, 3], "never more than the goal")
	assert_eq(MinigolfCosmetics.progress({"cup": 1}, s), [1, 6], "Coast: one hole of six with a medal")
	assert_eq(MinigolfCosmetics.progress({"gold_course": 1}, s), [6, 6])
	assert_eq(MinigolfCosmetics.progress({"streak": 5}, s), [0, 5])
	assert_eq(MinigolfCosmetics.progress({}, s), [1, 1])


func test_a_result_that_crosses_a_goal_is_news_until_the_locker_is_opened() -> void:
	var before := MinigolfProgress.stats(PATH)
	assert_eq(MinigolfProgress.unlocks_since(before, PATH), [], "nothing new, nothing to tell")
	assert_false(MinigolfProgress.locker_news(PATH))
	_medals(3, false)
	assert_eq(MinigolfProgress.unlocks_since(before, PATH), [["pattern", 1]], "three medals: the band")
	assert_true(MinigolfProgress.locker_news(PATH), "a dot on the gear")
	MinigolfProgress.wear("pattern", 1, PATH)
	assert_eq(MinigolfProgress.profile(PATH).pattern, 1, "\"Wear it\" puts it on")
	MinigolfProgress.wear("trail", 2, PATH)
	assert_eq(MinigolfProgress.profile(PATH).trail, 0, "never something not earned")
	MinigolfProgress.locker_seen(PATH)
	assert_false(MinigolfProgress.locker_news(PATH))
