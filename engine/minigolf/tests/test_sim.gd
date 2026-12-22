extends GutTest

## The nudges tools/solve.gd checks every reference run against.
const NUDGES := [[0.15, 0.0], [-0.15, 0.0], [0.0, 0.006], [0.0, -0.006]]
## The ball's simulation: repeatable, every reference run holes out within gold even nudged, no
## seams, no stuck or drifting balls, the cup's rule, falling off, movers and the ready rule.


func _lane(rows: Array, extra := {}) -> MinigolfHole:
	var data := {"rows": rows, "tee": [0.5, 0.5], "cup": [0.5, 0.5], "medals": [1, 2, 3], "solution": [[0, 1]]}
	data.merge(extra, true)
	return MinigolfHole.from_data(data)


func _run(sim: MinigolfSim, ticks: int) -> Array:
	var seen := []
	for i in ticks:
		seen.append_array(sim.step())
	return seen


func test_the_same_shot_gives_the_same_result_every_time() -> void:
	var hole := MinigolfCourses.by_id("coast-5")
	var a := MinigolfSim.replay(hole, [[251.0, 0.83], [300.0, 0.4]])
	var b := MinigolfSim.replay(hole, [[251.0, 0.83], [300.0, 0.4]])
	assert_eq(a, b)


func test_the_clock_starts_at_the_first_shot() -> void:
	var hole := MinigolfCourses.by_id("meadow-1")
	var sim := MinigolfSim.new(hole)
	_run(sim, 300)
	assert_eq(sim.clock(), 0, "lining up the first putt costs no time")
	assert_eq(sim.tick, 300, "movers still run from the hole's start")
	sim.shoot(float(hole.solution[0][0]), float(hole.solution[0][1]))
	_run(sim, 90)
	assert_eq(sim.clock(), 90)
	assert_eq(sim.elapsed(), 90)
	var straight := MinigolfSim.replay(hole, hole.solution)
	var waited := MinigolfSim.replay(hole, [[hole.solution[0][0], hole.solution[0][1], 200]])
	assert_true(waited.holed)
	assert_eq(waited.ticks, straight.ticks, "a wait before the first shot leaves the time as it is")


func test_every_reference_run_holes_out_within_its_gold_time() -> void:
	for hole in MinigolfCourses.all_holes():
		var r := MinigolfSim.replay(hole, hole.solution)
		assert_true(r.holed, "%s holes out" % hole.id)
		assert_lt(r.ticks, hole.medals[0], "%s within gold" % hole.id)


func test_every_reference_run_still_holes_out_when_nudged() -> void:
	for hole in MinigolfCourses.all_holes():
		for n in NUDGES:
			var shots := []
			for s in hole.solution:
				shots.append([s[0] + n[0], s[1] + n[1]] + (s.slice(2) if s.size() > 2 else []))
			assert_true(MinigolfSim.replay(hole, shots).holed, "%s nudged by %s" % [hole.id, n])


func test_a_ball_rolled_across_every_kind_of_join_never_hops() -> void:
	# Flat cells, a ramp up, flat on top, sand and ice and a boost strip, side by side.
	var hole := _lane(["0g 0g 0E 1g 1s 1i 1> 1g 1g 1g 1g 1g"], {"tee": [0.5, 0.5], "cup": [11.6, 0.5]})
	for power in [0.35, 0.6, 0.9]:
		var sim := MinigolfSim.new(hole)
		sim.shoot(0.0, power)
		var worst := 0.0
		for i in 600:
			sim.step()
			if sim.grounded:
				var surface := hole.height_at(sim.position.x, sim.position.z) + MinigolfSim.RADIUS
				worst = maxf(worst, absf(sim.position.y - surface))
			assert_true(sim.grounded, "the ball never leaves the ground at power %.2f (tick %d)" % [power, i])
			if not sim.grounded:
				return
		assert_almost_eq(worst, 0.0, 0.001)


func test_a_slow_ball_rolls_back_down_a_slope_it_cannot_climb() -> void:
	var hole := _lane(["0g 0E 1g"], {"tee": [0.5, 0.5], "cup": [2.5, 0.5]})
	var sim := MinigolfSim.new(hole)
	sim.shoot(0.0, 0.22)
	_run(sim, 60 * 8)
	assert_lt(sim.position.x, 2.0, "it came back down to the flat")
	assert_true(sim.at_rest)


func test_a_ball_held_between_a_ramp_and_a_boost_strip_says_so_once_and_rolls_as_before() -> void:
	var sim := MinigolfSim.new(MinigolfCourses.by_id("coast-3"))
	sim.shoot(264.0, 0.55)
	var stalls := _run(sim, 60 * 20).filter(func(e: Dictionary) -> bool: return e.type == "stalled")
	assert_eq(stalls.size(), 1)
	assert_false(sim.at_rest, "the ramp and the strip still push it")
	assert_true(sim.ready(), "so it can be putted again")
	assert_almost_eq(sim.position.z, 6.0, 0.01, "on the seam between them")


func test_every_shot_ends() -> void:
	var random := RandomNumberGenerator.new()
	random.seed = 12345
	for base in MinigolfCourses.all_holes():
		for twist in [MinigolfTwist.NONE, MinigolfTwist.ICY, MinigolfTwist.MIRRORED]:
			var hole := MinigolfTwist.hole(base.id, twist)
			for trial in 8:
				var sim := MinigolfSim.new(hole, MinigolfTwist.rules(twist))
				for stroke in 3:
					var shot := [random.randf() * 360.0, random.randf()]
					sim.shoot(shot[0], shot[1])
					if not _ends(sim, 60 * 40):
						fail_test("%s on twist %d: %s never ends, ball at %s" % [hole.id, twist, shot, sim.position])
						return
					if sim.holed:
						break
	pass_test("every shot comes to rest, drops, falls off or is held in place")


## Steps `sim` until its shot is over, for at most `limit` ticks.
func _ends(sim: MinigolfSim, limit: int) -> bool:
	for i in limit:
		for e in sim.step():
			if e.type in ["rest", "holed", "off", "stalled"]:
				return true
	return false


func test_a_ball_at_rest_on_flat_stays() -> void:
	var sim := MinigolfSim.new(_lane(["0g 0g"], {"cup": [1.5, 0.5]}))
	var start := sim.position
	_run(sim, 300)
	assert_eq(sim.position, start)
	assert_true(sim.ready())


func test_the_cup_takes_a_slow_ball_and_a_fast_one_lips_out() -> void:
	var hole := _lane(["0g 0g 0g 0g 0g 0g"], {"tee": [0.5, 0.5], "cup": [3.5, 0.5]})
	var slow := MinigolfSim.new(hole)
	slow.shoot(0.0, 0.38)
	var events := _run(slow, 600)
	assert_true(slow.holed, "a ball reaching the cup slowly drops")
	assert_true(events.any(func(e: Dictionary) -> bool: return e.type == "holed"))
	var fast := MinigolfSim.new(hole)
	fast.shoot(0.0, 1.0)
	var seen := []
	for i in 50:
		seen.append_array(fast.step())
	assert_false(fast.holed, "a fast ball does not drop")
	assert_true(seen.any(func(e: Dictionary) -> bool: return e.type == "lip"))


func test_off_the_island_the_ball_returns_to_its_last_shot_with_two_seconds_more() -> void:
	var hole := _lane(["0g 0g 0g"], {"open": ["2,0,E"], "tee": [0.5, 0.5], "cup": [1.5, 0.9]})
	var sim := MinigolfSim.new(hole)
	var from := sim.position
	sim.shoot(0.0, 1.0)
	var events := _run(sim, 240)
	assert_true(events.any(func(e: Dictionary) -> bool: return e.type == "off"))
	assert_eq(sim.position, from)
	assert_eq(sim.penalty_ticks, MinigolfSim.PENALTY_TICKS)
	assert_eq(sim.clock(), sim.tick + 120)
	assert_eq(sim.strokes, 1)


func test_movers_stand_where_the_data_says_at_each_tick() -> void:
	var mill := {"kind": "windmill", "at": [1.5, 1.5], "length": 0.5, "blades": 1, "period": 240, "phase": 0.0}
	var at_0: Array = MinigolfSim.mover_segments(mill, 0)[0]
	var at_60: Array = MinigolfSim.mover_segments(mill, 60)[0]
	assert_almost_eq(at_0[1].x, 4.0, 0.001)
	assert_almost_eq(at_0[1].y, 3.0, 0.001)
	assert_almost_eq(at_60[1].x, 3.0, 0.001, "a quarter turn after a quarter period")
	assert_almost_eq(at_60[1].y, 4.0, 0.001)
	var gate := {"kind": "gate", "at": [0.0, 1.0], "to": [2.0, 1.0], "width": 0.2, "period": 100, "phase": 0.0}
	var start: Array = MinigolfSim.mover_segments(gate, 0)[0]
	var half: Array = MinigolfSim.mover_segments(gate, 50)[0]
	assert_almost_eq((start[0] + start[1]).x / 2.0, 0.0, 0.001)
	assert_almost_eq((half[0] + half[1]).x / 2.0, 4.0, 0.001)


func test_the_ball_can_be_shot_again_once_it_is_slow() -> void:
	var sim := MinigolfSim.new(_lane(["0g 0g 0g 0g 0g 0g 0g 0g"], {"cup": [7.5, 0.9]}))
	assert_true(sim.shoot(0.0, 0.3))
	assert_false(sim.ready())
	assert_false(sim.shoot(0.0, 0.3), "not while it is rolling fast")
	var became_ready := -1
	for i in 600:
		sim.step()
		if sim.ready():
			became_ready = i
			break
	assert_gt(became_ready, 0)
	assert_false(sim.at_rest, "ready before it has fully stopped")
	assert_lt(Vector2(sim.velocity.x, sim.velocity.z).length(), MinigolfSim.READY_SPEED)


func test_a_reference_run_simulates_much_faster_than_real_time() -> void:
	var started := Time.get_ticks_usec()
	var ticks := 0
	for hole in MinigolfCourses.all_holes():
		ticks += MinigolfSim.replay(hole, hole.solution).ticks
	var seconds := (Time.get_ticks_usec() - started) / 1000000.0
	assert_lt(seconds, ticks / 60.0 / 10.0, "at least ten times faster than playing it")
