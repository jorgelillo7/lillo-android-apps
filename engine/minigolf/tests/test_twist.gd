extends GutTest
## Today's twist: drawn from the date and pinned, the mirrored hole is the same hole flipped (its
## reference run still holes out), ice and the small cup change only the simulation's numbers, a
## twisted time never stands as a course best, and a friend's code must be of the day's twist.

const PATH := "user://test_minigolf_twist.cfg"
## Days and their twists as released: everybody must keep getting the same.
const PINNED := {20801: 0, 20802: 4, 20803: 2, 20804: 0, 20805: 0, 20806: 3, 20807: 0, 20808: 1, 20809: 0,
	20810: 0, 20811: 0, 20812: 1, 20813: 3, 20814: 0, 20815: 4, 20816: 2}


func before_each() -> void:
	DirAccess.remove_absolute(ProjectSettings.globalize_path(PATH))


func after_all() -> void:
	DirAccess.remove_absolute(ProjectSettings.globalize_path(PATH))


## A day from FIRST_DAY on whose twist is `twist`.
func _day_with(twist: int) -> int:
	for day in range(MinigolfTwist.FIRST_DAY, MinigolfTwist.FIRST_DAY + 400):
		if MinigolfTwist.of_day(day) == twist:
			return day
	return -1


func test_twists_are_drawn_from_the_date_and_pinned() -> void:
	for day in PINNED:
		assert_eq(MinigolfTwist.of_day(day), PINNED[day], "day %d" % day)
	for day in range(20700, MinigolfTwist.FIRST_DAY):
		assert_eq(MinigolfTwist.of_day(day), MinigolfTwist.NONE, "no twist before the first day")
	for block in 50:
		var counts := {}
		for k in MinigolfTwist.DRAW.size():
			var day := MinigolfTwist.FIRST_DAY + block * MinigolfTwist.DRAW.size() + k
			var twist := MinigolfTwist.of_day(day)
			assert_eq(MinigolfTwist.of_day(day), twist, "the same every time")
			counts[twist] = counts.get(twist, 0) + 1
		assert_eq(counts.get(MinigolfTwist.NONE, 0), 4, "half of every eight days have none")
		for twist in range(1, MinigolfTwist.count()):
			assert_eq(counts.get(twist, 0), 1, "%s once in every eight days" % MinigolfTwist.NAMES[twist])
	assert_eq(MinigolfTwist.named("icy"), MinigolfTwist.ICY)
	assert_eq(MinigolfTwist.named("nonsense"), MinigolfTwist.NONE)


func test_the_twists_never_repeat_or_pile_up_and_open_gently() -> void:
	var first := MinigolfTwist.NONE
	var run := 0
	var yesterday := MinigolfTwist.NONE
	for day in range(MinigolfTwist.FIRST_DAY, MinigolfTwist.FIRST_DAY + 8 * 120):
		var twist := MinigolfTwist.of_day(day)
		if first == MinigolfTwist.NONE:
			first = twist
		run = run + 1 if twist != MinigolfTwist.NONE else 0
		assert_lte(run, MinigolfTwist.MOST_IN_A_ROW, "day %d: at most two twist days in a row" % day)
		if twist != MinigolfTwist.NONE:
			assert_ne(twist, yesterday, "day %d: not the same twist as yesterday" % day)
		yesterday = twist
	assert_has(MinigolfTwist.FIRST_TWISTS, first, "the first twist is mirrored or night")
	assert_false(MinigolfTwist.fits([MinigolfTwist.NONE, MinigolfTwist.ICY], [MinigolfTwist.ICY]))
	assert_false(MinigolfTwist.fits([], [MinigolfTwist.ICY, MinigolfTwist.NIGHT, MinigolfTwist.MIRRORED]))
	assert_false(MinigolfTwist.fits([], [MinigolfTwist.NONE, MinigolfTwist.ICY], true), "ice never opens")


func test_a_mirrored_hole_is_the_same_hole_flipped() -> void:
	for base: MinigolfHole in MinigolfCourses.all_holes():
		var flipped := MinigolfCourses.mirrored(base.id)
		assert_eq(flipped.id, base.id)
		assert_eq(flipped.problems(), [], base.id)
		assert_eq(flipped.cells.size(), base.cells.size(), base.id)
		assert_eq(flipped.columns, base.columns, base.id)
		assert_eq(flipped.walls.size(), base.walls.size(), base.id)
		var width := float(base.columns)
		assert_almost_eq(flipped.tee, Vector2(width - base.tee.x, base.tee.y), Vector2(0.001, 0.001), base.id)
		assert_almost_eq(flipped.cup, Vector2(width - base.cup.x, base.cup.y), Vector2(0.001, 0.001), base.id)
		for key in base.cells:
			var other: Vector2i = Vector2i(base.columns - 1 - key.x, key.y)
			assert_true(flipped.cells.has(other), "%s cell %s" % [base.id, key])
			var a: Dictionary = base.cells[key]
			var b: Dictionary = flipped.cells[other]
			assert_eq(b.level, a.level)
			assert_eq(b.surface, a.surface)
			var swap := {"E": "W", "W": "E", "N": "N", "S": "S", "": ""}
			assert_eq(b.ramp, swap[a.ramp], "%s ramp" % base.id)
			assert_eq(b.boost, swap[a.boost], "%s boost" % base.id)
		assert_eq(MinigolfHole.mirror_data(MinigolfHole.mirror_data(base.data)).rows,
			Array(base.data.rows).map(func(r: String) -> String:
				var tokens := Array(r.split(" ", false))
				while tokens.size() < base.columns:
					tokens.append("..")
				return " ".join(PackedStringArray(tokens))), "flipped twice is the hole again")
		assert_eq(flipped.height_at(width * MinigolfHole.CELL - 0.3, 0.7), base.height_at(0.3, 0.7), base.id)


func test_a_mirrored_hole_flips_its_bumpers_movers_and_props() -> void:
	var seen := {"bumpers": 0, "movers": 0, "props": 0}
	for base: MinigolfHole in MinigolfCourses.all_holes():
		var flipped := MinigolfCourses.mirrored(base.id)
		var width := float(base.columns)
		assert_eq(flipped.bumpers.size(), base.bumpers.size(), base.id)
		for i in base.bumpers.size():
			var a: Array = base.bumpers[i]
			var b: Array = flipped.bumpers[i]
			assert_almost_eq(float(b[0]), width - float(a[0]), 0.001, "%s bumper %d x" % [base.id, i])
			assert_almost_eq(float(b[1]), float(a[1]), 0.001, "%s bumper %d z" % [base.id, i])
			assert_almost_eq(float(b[2]), float(a[2]), 0.001, "%s bumper %d radius" % [base.id, i])
			seen.bumpers += 1
		assert_eq(flipped.props.size(), base.props.size(), base.id)
		for i in base.props.size():
			var a: Array = base.props[i]
			var b: Array = flipped.props[i]
			assert_eq(b[0], a[0], "%s prop %d kind" % [base.id, i])
			assert_almost_eq(float(b[1]), width - float(a[1]), 0.001, "%s prop %d x" % [base.id, i])
			assert_almost_eq(float(b[2]), float(a[2]), 0.001, "%s prop %d z" % [base.id, i])
			seen.props += 1
		assert_eq(flipped.movers.size(), base.movers.size(), base.id)
		for i in base.movers.size():
			var a: Dictionary = base.movers[i]
			var b: Dictionary = flipped.movers[i]
			assert_eq(b.kind, a.kind, "%s mover %d kind" % [base.id, i])
			assert_almost_eq(float(b.at[0]), width - float(a.at[0]), 0.001, "%s mover %d x" % [base.id, i])
			assert_almost_eq(float(b.at[1]), float(a.at[1]), 0.001, "%s mover %d z" % [base.id, i])
			if a.has("to"):
				assert_almost_eq(float(b.to[0]), width - float(a.to[0]), 0.001, "%s mover %d end x" % [base.id, i])
				assert_almost_eq(float(b.to[1]), float(a.to[1]), 0.001, "%s mover %d end z" % [base.id, i])
			if a.kind == "windmill":
				assert_almost_eq(float(b.get("turn", 1.0)), -float(a.get("turn", 1.0)), 0.001, "%s turns the other way" % base.id)
			seen.movers += 1
	for kind in seen:
		assert_gt(seen[kind], 0, "some hole has %s, so the check is not empty" % kind)


func test_every_mirrored_reference_run_still_holes_out() -> void:
	for base: MinigolfHole in MinigolfCourses.all_holes():
		var flipped := MinigolfCourses.mirrored(base.id)
		var plain := MinigolfSim.replay(base, base.solution)
		var run := MinigolfSim.replay(flipped, flipped.solution)
		assert_true(run.holed, "%s mirrored holes out" % base.id)
		assert_almost_eq(run.ticks, plain.ticks, 12, "%s in about the same time" % base.id)


func test_a_mirrored_windmill_turns_the_other_way() -> void:
	var base := MinigolfCourses.by_id("meadow-6")
	var flipped := MinigolfCourses.mirrored("meadow-6")
	var width := base.columns * MinigolfHole.CELL
	for t in [0.0, 17.0, 63.5, 140.0]:
		var a: Array = MinigolfSim.mover_segments(base.movers[0], t)
		var b: Array = MinigolfSim.mover_segments(flipped.movers[0], t)
		for i in a.size():
			var ends := [Vector2(width - a[i][0].x, a[i][0].y), Vector2(width - a[i][1].x, a[i][1].y)]
			var match_one := false
			for j in b.size():
				for order in [[0, 1], [1, 0]]:
					if (b[j][0] as Vector2).distance_to(ends[order[0]]) < 0.001 and (b[j][1] as Vector2).distance_to(ends[order[1]]) < 0.001:
						match_one = true
			assert_true(match_one, "blade %d at %s is the original's mirror image" % [i, t])
		assert_almost_eq(float(b[0][3]), -float(a[0][3]), 0.0001, "it spins the other way")


func test_ice_lets_the_same_shot_roll_further() -> void:
	var hole := MinigolfCourses.by_id("meadow-1")
	var shot := [[270.0, 0.15]]
	var plain := MinigolfSim.replay(hole, shot)
	var icy := MinigolfSim.replay(hole, shot, 60 * 90, MinigolfTwist.rules(MinigolfTwist.ICY))
	var tee := hole.to_world(hole.tee)
	assert_gt(icy.end.distance_to(tee), plain.end.distance_to(tee) * 1.5)
	assert_eq(MinigolfTwist.rules(MinigolfTwist.NONE), {})
	assert_eq(MinigolfTwist.rules(MinigolfTwist.NIGHT), {}, "night only changes the picture")
	assert_eq(MinigolfTwist.rules(MinigolfTwist.MIRRORED), {}, "mirrored changes the hole, not the ball")


func test_the_small_cup_turns_away_a_ball_the_usual_cup_takes() -> void:
	var hole := MinigolfCourses.by_id("meadow-1")
	var centre := hole.to_world(hole.cup)
	for twist in [MinigolfTwist.NONE, MinigolfTwist.SMALL_CUP]:
		var sim := MinigolfSim.new(hole, MinigolfTwist.rules(twist))
		sim.position = centre + Vector3(0.23, MinigolfSim.RADIUS, 0.0)
		sim.velocity = Vector3(0, 0, 0.3)
		sim.at_rest = false
		sim.step()
		assert_eq(sim.holed, twist == MinigolfTwist.NONE, MinigolfTwist.NAMES[twist])
	assert_lt(MinigolfTwist.SMALL_CUP_RADIUS, MinigolfSim.CUP_RADIUS)
	assert_gt(MinigolfTwist.SMALL_CUP_RADIUS, MinigolfSim.RADIUS, "a ball still fits")


## Plays the reference run under `twist`, then up to four putts straight at the cup from wherever
## the ball stops, each at the power that ends nearest the cup, as a player would find it; true
## when the ball drops.
func _holes_out(hole: MinigolfHole, twist: int) -> bool:
	var rules := MinigolfTwist.rules(twist)
	var cup := hole.to_world(hole.cup)
	var shots: Array = hole.solution.duplicate()
	var run := MinigolfSim.replay(hole, shots, 60 * 90, rules)
	for extra in 4:
		if run.holed:
			return true
		var to := Vector2(cup.x - run.end.x, cup.z - run.end.z)
		var best := {}
		for power in [0.06, 0.1, 0.15, 0.2, 0.3, 0.4, 0.55, 0.75]:
			var tried := MinigolfSim.replay(hole, shots + [[rad_to_deg(to.angle()), power]], 60 * 90, rules)
			var miss: float = 0.0 if tried.holed else Vector2(cup.x - tried.end.x, cup.z - tried.end.z).length()
			if best.is_empty() or miss < best.miss:
				best = {"miss": miss, "power": power, "run": tried}
		shots.append([rad_to_deg(to.angle()), best.power])
		run = best.run
	return run.holed


func test_every_hole_can_still_be_holed_on_every_twist() -> void:
	for twist in MinigolfTwist.count():
		for base: MinigolfHole in MinigolfCourses.all_holes():
			assert_true(_holes_out(MinigolfTwist.hole(base.id, twist), twist),
				"%s on %s" % [base.id, MinigolfTwist.NAMES[twist]])


func test_a_twisted_time_never_stands_as_a_course_best() -> void:
	assert_true(MinigolfTwist.counts_for_bests(MinigolfTwist.NONE))
	assert_true(MinigolfTwist.counts_for_bests(MinigolfTwist.NIGHT))
	for twist in [MinigolfTwist.MIRRORED, MinigolfTwist.ICY, MinigolfTwist.SMALL_CUP]:
		assert_false(MinigolfTwist.counts_for_bests(twist), MinigolfTwist.NAMES[twist])


func test_only_a_course_hole_or_a_round_that_counts_sets_a_best() -> void:
	assert_true(MinigolfProgress.record_hole("course", "meadow-1", 400, MinigolfTwist.NONE, PATH))
	for twist in [MinigolfTwist.MIRRORED, MinigolfTwist.ICY, MinigolfTwist.SMALL_CUP]:
		assert_false(MinigolfProgress.record_hole("daily", "meadow-1", 100, twist, PATH), MinigolfTwist.NAMES[twist])
	for mode in ["challenge", "normal", "ace", "party"]:
		assert_false(MinigolfProgress.record_hole(mode, "meadow-1", 100, MinigolfTwist.NONE, PATH), mode)
	assert_eq(MinigolfProgress.best("meadow-1", PATH), 400, "no twisted round, challenge, Normal, Hole in one or party set it")
	assert_true(MinigolfProgress.record_hole("daily", "meadow-1", 300, MinigolfTwist.NIGHT, PATH), "night counts")
	assert_eq(MinigolfProgress.best("meadow-1", PATH), 300)


func test_a_friends_code_must_be_of_the_days_twist() -> void:
	var day := _day_with(MinigolfTwist.MIRRORED)
	assert_gt(day, 0)
	var plain := MinigolfDemo.friend_code(1, day, MinigolfTwist.NONE)
	assert_eq(MinigolfProgress.receive(MinigolfShareCode.read(plain), plain, day, PATH), "twist",
		"a code from a game without twists is refused on a twisted day")
	var twisted := MinigolfDemo.friend_code(2, day)
	var run := MinigolfShareCode.read(twisted)
	assert_eq(run.twist, MinigolfTwist.MIRRORED)
	assert_eq(MinigolfProgress.receive(run, twisted, day, PATH), "ok")
	assert_eq(MinigolfProgress.ghosts(day, MinigolfDaily.round_of(day)[0], PATH).size(), 1)
	var plain_day := _day_with(MinigolfTwist.NONE)
	var other := MinigolfDemo.friend_code(3, plain_day, MinigolfTwist.ICY)
	assert_eq(MinigolfProgress.receive(MinigolfShareCode.read(other), other, plain_day, PATH), "twist")


func test_the_players_own_twisted_round_stays_on_the_table() -> void:
	var day := _day_with(MinigolfTwist.ICY)
	MinigolfProgress.save_profile("Lola", 2, 3, PATH)
	var code := MinigolfDemo.friend_code(0, day)
	var run := MinigolfShareCode.read(code)
	run.id = MinigolfProgress.player_id(PATH)
	var own := MinigolfShareCode.encode(MinigolfProgress.dressed(run, PATH))
	assert_true(MinigolfProgress.keep_official(day, own, PATH))
	var rows := MinigolfProgress.standings(day, PATH)
	assert_eq(rows.size(), 1)
	assert_true(rows[0].me)
	assert_eq(rows[0].name, "Lola")


func test_a_challenge_is_played_plain_on_a_twisted_day() -> void:
	var day := _day_with(MinigolfTwist.ICY)
	var hole := MinigolfCourses.by_id("meadow-2")
	var played := MinigolfDemo.play(hole, hole.solution, 30)
	MinigolfProgress.save_profile("Paco", 1, 3, PATH)
	var last := {"hole": hole.id, "ticks": played.ticks, "strokes": played.strokes, "ghost": played.ghost}
	var code := MinigolfShareCode.encode(MinigolfProgress.challenge_run(last, day, PATH))
	var run := MinigolfShareCode.read(code)
	assert_eq([run.name, run.kind], ["Paco", MinigolfShareCode.KIND_CHALLENGE])
	run.id = 4242
	assert_false(run.is_empty(), "a challenge decodes on a twisted day")
	assert_eq(run.twist, MinigolfTwist.NONE)
	assert_eq(MinigolfProgress.receive(run, code, day, PATH), "challenge",
		"the table turns it away as a challenge, never for its twist")


func test_a_twisted_round_is_shared_with_its_badge_not_medals() -> void:
	var holes := []
	for id in MinigolfDaily.round_of(20900):
		holes.append({"hole": id, "ticks": 30, "strokes": 1})
	assert_eq(MinigolfTwist.share_marks(holes, MinigolfTwist.NONE), "🥇🥇🥇")
	assert_eq(MinigolfTwist.share_marks(holes, MinigolfTwist.NIGHT), "🥇🥇🥇", "night counts")
	assert_eq(MinigolfTwist.share_marks(holes, MinigolfTwist.ICY), "🧊")
	assert_eq(MinigolfTwist.share_marks(holes, MinigolfTwist.SMALL_CUP), "🎯")
	assert_eq(MinigolfTwist.share_marks(holes, MinigolfTwist.MIRRORED), "🪞")
