extends GutTest
## What the phone keeps: best times, medals and unlocking, today's official run, and the day's
## table, which a received code joins without ever touching the player's own results.

const PATH := "user://test_minigolf_progress.cfg"
const DAY := 20789


func before_each() -> void:
	DirAccess.remove_absolute(ProjectSettings.globalize_path(PATH))


func after_all() -> void:
	DirAccess.remove_absolute(ProjectSettings.globalize_path(PATH))


func _friend(id: int, day := DAY, pause := 30) -> Array:
	var holes := []
	for hole_id in MinigolfDaily.round_of(day):
		var hole := MinigolfCourses.by_id(hole_id)
		var played := MinigolfDemo.play(hole, hole.solution, pause)
		holes.append({"hole": hole_id, "ticks": played.ticks, "strokes": played.strokes, "ghost": played.ghost})
	var code := MinigolfShareCode.encode({"day": day, "id": id, "name": "F%d" % id, "avatar": 1, "ball": 1, "holes": holes})
	return [MinigolfShareCode.decode(code, 12, 6), code]


func test_a_slower_round_never_takes_a_best_time_away() -> void:
	assert_true(MinigolfProgress.record("meadow-1", 300, PATH))
	assert_false(MinigolfProgress.record("meadow-1", 400, PATH))
	assert_true(MinigolfProgress.record("meadow-1", 250, PATH))
	assert_eq(MinigolfProgress.best("meadow-1", PATH), 250)


func test_the_best_run_keeps_its_path_to_race_against() -> void:
	MinigolfProgress.record("meadow-1", 400, PATH)
	assert_null(MinigolfProgress.best_ghost("meadow-1", PATH), "a best from before paths were kept")
	var ghost := MinigolfGhost.new()
	for i in 4:
		ghost.record(Vector3(1.0 + i, 0.15, 2.0))
	assert_true(MinigolfProgress.record_hole("course", "meadow-1", 300, MinigolfTwist.NONE, PATH, ghost))
	assert_eq(MinigolfProgress.best_ghost("meadow-1", PATH).points.size(), 4)
	assert_false(MinigolfProgress.record_hole("course", "meadow-1", 350, MinigolfTwist.NONE, PATH, MinigolfGhost.new()))
	assert_eq(MinigolfProgress.best_ghost("meadow-1", PATH).points.size(), 4, "a slower run leaves it")
	MinigolfProgress.record("meadow-1", 200, PATH)
	assert_null(MinigolfProgress.best_ghost("meadow-1", PATH), "never the path of another time")
	for broken in [7, [200], [200, "x"], [200, PackedByteArray([9])]]:
		LilloSettings.write("ghost_meadow-1", broken, PATH)
		assert_null(MinigolfProgress.best_ghost("meadow-1", PATH))


func test_holes_and_courses_open_in_order() -> void:
	assert_true(MinigolfProgress.hole_open(0, 1, PATH))
	assert_false(MinigolfProgress.hole_open(0, 2, PATH))
	assert_false(MinigolfProgress.course_open(1, PATH))
	for n in 6:
		MinigolfProgress.record(MinigolfCourses.hole(0, n + 1).id, 5000, PATH)
	assert_true(MinigolfProgress.hole_open(0, 6, PATH))
	assert_true(MinigolfProgress.course_open(1, PATH), "a finished hole is enough, gold is never needed")
	assert_false(MinigolfProgress.course_open(2, PATH))


func test_the_first_round_of_the_day_is_the_official_one() -> void:
	assert_true(MinigolfProgress.keep_official(DAY, "PD1first", PATH))
	assert_false(MinigolfProgress.keep_official(DAY, "PD1second", PATH))
	assert_eq(MinigolfProgress.official_code(DAY, PATH), "PD1first")


func test_a_friends_code_joins_the_table_and_the_standings() -> void:
	var friend := _friend(7)
	assert_eq(MinigolfProgress.receive(friend[0], friend[1], DAY, PATH), "ok")
	var other := _friend(9)
	assert_eq(MinigolfProgress.receive(other[0], other[1], DAY, PATH), "ok")
	var rows := MinigolfProgress.standings(DAY, PATH)
	assert_eq(rows.size(), 2)
	assert_eq(rows[0].name, "F7", "fastest first")
	assert_eq(MinigolfProgress.ghosts(DAY, MinigolfDaily.round_of(DAY)[1], PATH).size(), 2)


func test_a_received_code_never_replaces_the_players_own_results() -> void:
	var own := _friend(MinigolfProgress.player_id(PATH))
	MinigolfProgress.keep_official(DAY, "PD1mine", PATH)
	assert_eq(MinigolfProgress.receive(own[0], own[1], DAY, PATH), "own")
	assert_eq(MinigolfProgress.official_code(DAY, PATH), "PD1mine")
	assert_eq(MinigolfProgress.table(DAY, PATH), {})


func test_codes_from_another_day_or_round_are_refused() -> void:
	var old := _friend(5, DAY - 3)
	assert_eq(MinigolfProgress.receive(old[0], old[1], DAY, PATH), "day")
	var yesterday := _friend(5, DAY - 1)
	assert_eq(MinigolfProgress.receive(yesterday[0], yesterday[1], DAY, PATH), "ok", "yesterday's still counts")
	var wrong: Dictionary = _friend(6)[0]
	wrong.holes = wrong.holes.slice(0, 2)
	assert_eq(MinigolfProgress.receive(wrong, "x", DAY, PATH), "round")
	assert_eq(MinigolfProgress.receive({}, "x", DAY, PATH), "invalid")


## A run on DAY's round with each hole in `ticks`, small enough to make dozens of.
func _quick(id: int, ticks: int) -> Array:
	var ghost := MinigolfGhost.new()
	ghost.record(Vector3(1, 0.17, 1))
	var holes := MinigolfDaily.round_of(DAY).map(func(hole_id: String) -> Dictionary:
		return {"hole": hole_id, "ticks": ticks, "strokes": 1, "ghost": ghost})
	var code := MinigolfShareCode.encode({"day": DAY, "id": id, "name": "F%d" % id, "avatar": 1, "ball": 1, "holes": holes})
	return [MinigolfShareCode.read(code), code]


func test_a_full_table_keeps_the_fastest_and_races_a_few_ghosts() -> void:
	var own := MinigolfProgress.player_id(PATH)
	for i in MinigolfProgress.MAX_ROWS:
		var run := _quick(own + 1 + i, 1000 + i)
		assert_eq(MinigolfProgress.receive(run[0], run[1], DAY, PATH), "ok")
	var slow := _quick(own + 100, 3000)
	assert_eq(MinigolfProgress.receive(slow[0], slow[1], DAY, PATH), "full", "slower than everyone on a full table")
	var tied := _quick(own + 102, 1000 + MinigolfProgress.MAX_ROWS - 1)
	assert_eq(MinigolfProgress.receive(tied[0], tied[1], DAY, PATH), "full", "a tie with the slowest takes no place")
	var fast := _quick(own + 101, 500)
	assert_eq(MinigolfProgress.receive(fast[0], fast[1], DAY, PATH), "ok")
	var day_table := MinigolfProgress.table(DAY, PATH)
	assert_eq(day_table.size(), MinigolfProgress.MAX_ROWS)
	assert_false(day_table.has(own + MinigolfProgress.MAX_ROWS), "the slowest gives its place")
	var again := _quick(own + 1, 2000)
	assert_eq(MinigolfProgress.receive(again[0], again[1], DAY, PATH), "ok", "a friend already on it changes their run")
	var ghosts := MinigolfProgress.ghosts(DAY, MinigolfDaily.round_of(DAY)[0], PATH)
	assert_eq(ghosts.size(), MinigolfProgress.MAX_GHOSTS)
	assert_eq(ghosts[0].name, "F%d" % (own + 101), "the fastest first")


func test_old_tables_are_tidied_away() -> void:
	var friend := _friend(7, DAY - 1)
	MinigolfProgress.receive(friend[0], friend[1], DAY, PATH)
	MinigolfProgress.tidy(DAY + 1, PATH)
	assert_eq(MinigolfProgress.table(DAY - 1, PATH), {})


func test_only_the_very_first_launch_opens_on_the_first_hole() -> void:
	assert_true(MinigolfProgress.first_launch(PATH), "a fresh install")
	MinigolfProgress.mark_welcomed(PATH)
	assert_false(MinigolfProgress.first_launch(PATH), "the first hole left unfinished")


func test_a_player_with_a_time_on_any_hole_opens_on_the_menu() -> void:
	MinigolfProgress.record("coast-6", 400, PATH)
	assert_false(MinigolfProgress.first_launch(PATH))
