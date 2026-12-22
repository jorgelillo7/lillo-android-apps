extends GutTest
## Normal (18 holes against par) and Hole in one (one putt a hole up a ladder): their rules, what
## the phone keeps of them, and that neither touches the courses' progress.

const PATH := "user://test_minigolf_modes.cfg"
## How far a ladder hole's putt may be off and still drop: a thumb is not a solver.
const ROOM := [[1.0, 0.0], [-1.0, 0.0], [0.0, 0.02], [0.0, -0.02], [0.7, 0.015], [-0.7, -0.015]]


func before_each() -> void:
	DirAccess.remove_absolute(ProjectSettings.globalize_path(PATH))


func after_all() -> void:
	DirAccess.remove_absolute(ProjectSettings.globalize_path(PATH))


func test_normal_plays_the_eighteen_holes_in_order() -> void:
	var played := MinigolfNormalRound.new()
	var seen := []
	while not played.finished():
		seen.append(played.current_hole().id)
		played.record(played.current_hole().par)
	assert_eq(seen.size(), 18)
	assert_eq(seen, MinigolfCourses.all_holes().map(func(h: MinigolfHole) -> String: return h.id), "Meadow, Coast, then Sierra")
	assert_eq(played.to_par(), 0)
	assert_eq(played.total(), 39)
	assert_null(played.current_hole())


func test_after_six_strokes_a_hole_scores_seven() -> void:
	assert_false(MinigolfNormalRound.out_of_strokes(5))
	assert_true(MinigolfNormalRound.out_of_strokes(6))
	assert_eq(MinigolfNormalRound.score(6, true), 6, "holed on the sixth")
	assert_eq(MinigolfNormalRound.score(6, false), 7, "not in after six")
	var played := MinigolfNormalRound.new([7, 1])
	assert_eq(played.to_par(), 7 - 2 + 1 - 2)
	assert_eq(MinigolfNormalRound.to_par_text(4, "en"), "+4")
	assert_eq(MinigolfNormalRound.to_par_text(-1, "en"), "−1")
	assert_eq(MinigolfNormalRound.to_par_text(0, "es"), "Par")
	assert_eq(MinigolfNormalRound.to_par_text(0, "en"), "E")


func test_a_normal_round_left_halfway_carries_on() -> void:
	var played := MinigolfProgress.normal_round(PATH)
	assert_eq(played.index(), 0)
	played.record(3)
	played.record(2)
	MinigolfProgress.save_normal_round(played, PATH)
	var again := MinigolfProgress.normal_round(PATH)
	assert_eq(again.index(), 2, "back on the third hole")
	assert_eq(again.current_hole().id, "meadow-3")
	assert_eq(again.total(), 5)


func test_a_finished_normal_round_keeps_the_best_total() -> void:
	assert_eq(MinigolfProgress.normal_best(PATH), 0)
	var first := MinigolfNormalRound.new()
	for i in 18:
		first.record(3)
	assert_true(MinigolfProgress.save_normal_round(first, PATH))
	assert_eq(MinigolfProgress.normal_best(PATH), 54)
	assert_eq(MinigolfProgress.normal_round(PATH).index(), 0, "a finished round leaves none under way")
	var worse := MinigolfNormalRound.new()
	for i in 18:
		worse.record(4)
	assert_false(MinigolfProgress.save_normal_round(worse, PATH))
	assert_eq(MinigolfProgress.normal_best(PATH), 54, "a worse round never takes the best away")


func test_a_round_is_sent_as_a_mark_per_hole() -> void:
	var pars := MinigolfCourses.all_holes().map(func(h: MinigolfHole) -> int: return h.par)
	var played := MinigolfNormalRound.new([1, pars[1], pars[2] + 1, 7] + pars.slice(4))
	var lines := played.marks().split("\n")
	assert_eq(lines.size(), 3, "a line per course")
	assert_eq(lines[0], ("🟢" if pars[0] > 1 else "⚪") + "⚪🟠❌⚪⚪")
	assert_eq(lines[2], "⚪⚪⚪⚪⚪⚪")


func test_every_ladder_hole_holes_in_one_with_room_to_spare() -> void:
	var ids := {}
	for id in MinigolfCourses.ACE_LADDER:
		var hole := MinigolfCourses.by_id(id)
		assert_not_null(hole, id)
		assert_false(ids.has(id), "%s once" % id)
		ids[id] = true
		assert_true(hole.movers.is_empty(), "%s: no movers, which stand where they are when the player putts" % id)
		assert_eq(hole.ace.size(), 2, "%s: its ace shot" % id)
		var shot: Array = hole.ace
		var run := MinigolfSim.replay(hole, [shot])
		assert_true(run.holed and run.strokes == 1, id)
		for nudge in ROOM:
			var power := minf(float(shot[1]) + nudge[1], 1.0)
			var nudged := MinigolfSim.replay(hole, [[float(shot[0]) + nudge[0], power]])
			assert_true(nudged.holed and nudged.strokes == 1, "%s nudged by %s" % [id, nudge])


func test_a_miss_ends_the_hole_in_one_run() -> void:
	var run := MinigolfAceRun.new()
	assert_eq(run.current_hole().id, MinigolfCourses.ACE_LADDER[0])
	run.record(true)
	run.record(true)
	assert_eq(run.current_hole().id, MinigolfCourses.ACE_LADDER[2])
	run.record(false)
	assert_true(run.finished())
	assert_false(run.perfect())
	assert_eq(run.holed, 2)
	assert_null(run.current_hole())
	run.record(true)
	assert_eq(run.holed, 2, "nothing counts after the miss")
	for hole in MinigolfCourses.all_holes():
		assert_eq(hole.ace.is_empty(), not MinigolfCourses.ACE_LADDER.has(hole.id), "%s: an ace shot only on the ladder" % hole.id)
	var perfect := MinigolfAceRun.new()
	for i in MinigolfAceRun.length():
		perfect.record(true)
	assert_true(perfect.perfect())
	assert_true(perfect.finished())


func test_the_best_hole_in_one_run_is_kept() -> void:
	assert_true(MinigolfProgress.record_ace(3, PATH))
	assert_false(MinigolfProgress.record_ace(2, PATH))
	assert_false(MinigolfProgress.record_ace(3, PATH))
	assert_eq(MinigolfProgress.ace_best(PATH), 3)
	assert_true(MinigolfProgress.record_ace(5, PATH))
	assert_eq(MinigolfProgress.ace_best(PATH), 5)


func test_normal_and_hole_in_one_change_no_course_progress() -> void:
	var before := MinigolfProgress.stats(PATH)
	for mode in ["normal", "ace"]:
		assert_false(MinigolfProgress.record_hole(mode, "meadow-1", 100, MinigolfTwist.NONE, PATH), mode)
	var played := MinigolfNormalRound.new()
	for i in 18:
		played.record(1)
	MinigolfProgress.save_normal_round(played, PATH)
	MinigolfProgress.record_ace(11, PATH)
	assert_eq(MinigolfProgress.best("meadow-1", PATH), 0, "no course best")
	assert_false(MinigolfProgress.hole_open(0, 2, PATH), "no hole opened")
	assert_eq(MinigolfProgress.stats(PATH), before, "no medal, cup or day towards unlocks")
