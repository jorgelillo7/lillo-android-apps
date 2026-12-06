extends GutTest

const PATH := "user://test_progress.cfg"


func after_each() -> void:
	DirAccess.remove_absolute(PATH)


func test_a_level_is_the_same_every_time() -> void:
	var a := SummandosLevel.generate(SummandosLevel.Mode.NORMAL, 7)
	var b := SummandosLevel.generate(SummandosLevel.Mode.NORMAL, 7)
	assert_eq(a.rows.size(), b.rows.size())
	for i in a.rows.size():
		assert_eq(_label(a.rows[i].left), _label(b.rows[i].left))
		assert_eq(_label(a.rows[i].right), _label(b.rows[i].right))
		assert_eq(a.rows[i].get("think", false), b.rows[i].get("think", false))
	assert_eq(a.reference, b.reference)


func test_every_level_can_be_won_with_the_best_choices() -> void:
	for mode in SummandosLevel.Mode.values():
		for number in range(1, SummandosLevel.level_count(mode) + 1):
			var level := SummandosLevel.generate(mode, number)
			var run := SummandosRun.simulate(level, SummandosLevel.best_sides(level))
			assert_eq(run.state, SummandosRun.State.WON, "mode %d level %d" % [mode, number])
			assert_eq(run.stars(), 3, "mode %d level %d: best play earns three stars" % [mode, number])
			assert_gte(run.lowest, SummandosLevel.floor_soldiers(level, mode),
				"mode %d level %d: best play never falls below the floor" % [mode, number])
			if mode == SummandosLevel.Mode.EASY:
				assert_gte(run.lowest, level.start_soldiers, "Recruit level %d dips below the start" % number)


func test_later_levels_are_longer() -> void:
	var first := SummandosLevel.generate(SummandosLevel.Mode.EASY, 1)
	var last := SummandosLevel.generate(SummandosLevel.Mode.EASY, SummandosLevel.LEVELS_PER_MODE)
	assert_gt(last.rows.size(), first.rows.size())


func test_easy_gates_are_plain_and_adult_ones_are_puzzles() -> void:
	var Op := LilloGate.Op
	for number in range(1, SummandosLevel.LEVELS_PER_MODE + 1):
		for row in SummandosLevel.generate(SummandosLevel.Mode.EASY, number).rows:
			for side in [row.left, row.right]:
				if side.has("gate"):
					var gate: LilloGate = side.gate
					assert_eq(gate.shown, "", "easy shows plain numbers")
					assert_true(gate.op in [Op.ADD, Op.SUBTRACT] or (gate.op in [Op.MULTIPLY, Op.DIVIDE]
						and gate.value == 2), "recruit level %d: %s is + − ×2 or ÷2" % [number, gate.label()])
	var puzzles := 0
	var thinks := 0
	for row in SummandosLevel.generate(SummandosLevel.Mode.ADULT, 20).rows:
		thinks += 1 if row.get("think", false) else 0
		for side in [row.left, row.right]:
			if side.has("gate") and side.gate.shown != "":
				puzzles += 1
	assert_gt(puzzles, 2, "adult writes operands as puzzles")
	assert_between(thinks, 1, 3, "a few thinking pauses, not every gate")
	for number in range(1, SummandosLevel.LEVELS_PER_MODE + 1):
		var rows := SummandosLevel.generate(SummandosLevel.Mode.ADULT, number).rows
		assert_true(rows.any(func(row: Dictionary) -> bool: return row.get("think", false)),
			"captain level %d pauses at least once" % number)


func test_a_think_row_stops_the_run_for_five_seconds() -> void:
	var level := SummandosLevel.new()
	level.length = 100.0
	level.start_soldiers = 10
	level.rows = [{"z": 30.0, "think": true, "left": SummandosLevel.gate(LilloGate.Op.ADD, 5),
		"right": SummandosLevel.gate(LilloGate.Op.ADD, 6)}]
	var run := SummandosRun.new(level)
	while run.thinking <= 0.0:
		run.step(1.0 / 60.0)
	var stopped_at := run.z
	for i in int(60 * 4.9):
		run.step(1.0 / 60.0)
	assert_eq(run.z, stopped_at, "nothing moves while thinking")
	assert_gt(run.thinking, 0.0, "still thinking after 4.9 s")
	for i in int(60 * 0.3):
		run.step(1.0 / 60.0)
	assert_gt(run.z, stopped_at, "the pause ends by itself after five seconds")
	var early := SummandosRun.new(level)
	while early.thinking <= 0.0:
		early.step(1.0 / 60.0)
	early.done_thinking()
	for i in 60 * 3:
		early.step(1.0 / 60.0)
	assert_eq(early.next_row, 1, "ended early, the row is taken")


func test_progress_keeps_the_best_stars_and_opens_the_next_level() -> void:
	var mode := SummandosLevel.Mode.ADULT
	assert_false(SummandosProgress.unlocked(mode, 2, PATH))
	SummandosProgress.record(mode, 1, 2, PATH)
	SummandosProgress.record(mode, 1, 1, PATH)
	assert_eq(SummandosProgress.stars(mode, 1, PATH), 2)
	assert_true(SummandosProgress.unlocked(mode, 2, PATH))
	assert_false(SummandosProgress.unlocked(mode, 3, PATH))


## A lost run records no stars, so the next level stays shut, and a later win opens it.
func test_a_lost_level_does_not_open_the_next() -> void:
	var mode := SummandosLevel.Mode.EASY
	SummandosProgress.record(mode, 1, 0, PATH)
	assert_eq(SummandosProgress.stars(mode, 1, PATH), 0)
	assert_false(SummandosProgress.unlocked(mode, 2, PATH), "a loss opens nothing")
	SummandosProgress.record(mode, 1, 1, PATH)
	assert_true(SummandosProgress.unlocked(mode, 2, PATH))


func _label(pick: Dictionary) -> String:
	return pick.gate.label() if pick.has("gate") else "weapon %s" % pick.weapon


func test_expert_is_ten_levels_of_two_step_sums_with_a_pause_at_every_gate() -> void:
	assert_eq(SummandosLevel.level_count(SummandosLevel.Mode.EXPERT), 10)
	var level := SummandosLevel.generate(SummandosLevel.Mode.EXPERT, 4)
	assert_true(level.strict)
	assert_eq(level.think_seconds, 5.0)
	for number in range(1, SummandosLevel.EXPERT_LEVELS + 1):
		for row in SummandosLevel.generate(SummandosLevel.Mode.EXPERT, number).rows:
			assert_true(row.get("think", false), "every expert gate pauses")
			assert_true(row.left.has("gate") and row.right.has("gate"), "no weapons in expert")
			for side in [row.left, row.right]:
				assert_eq(_steps(side.gate), 2, "legend level %d: %s %s is a two-step sum" % [number, side.gate.label(),
					side.gate.note])


## How many operations a gate's written operand asks for: "2³−5" and "√144÷3" two, "x" with
## "3x+4=x+18" (x on both sides) two, a plain number none.
func _steps(gate: LilloGate) -> int:
	if gate.shown == "x":
		return 2 if gate.note.count("x") == 2 and gate.note.contains("=") else 1
	var steps := 0
	for symbol in ["+", "−", "×", "÷", "√"] + LilloMathPuzzle.SUPERSCRIPTS.values():
		steps += gate.shown.count(symbol)
	return steps


func test_in_expert_the_worse_gate_loses_at_once() -> void:
	var level := SummandosLevel.generate(SummandosLevel.Mode.EXPERT, 1)
	var sides := SummandosLevel.best_sides(level)
	sides[0] = -sides[0]
	var run := SummandosRun.simulate(level, sides)
	assert_eq(run.state, SummandosRun.State.LOST)
	assert_eq(run.next_row, 1, "lost on the first gate")
	assert_gt(run.failed_gate.other_result, run.failed_gate.taken_result)


func test_the_best_choices_lose_a_share_of_the_squad_and_more_in_harder_modes() -> void:
	var kept := {}
	for mode in [SummandosLevel.Mode.EASY, SummandosLevel.Mode.ADULT]:
		var level := SummandosLevel.generate(mode, 10)
		var gates_only := SummandosLevel.new()
		gates_only.start_soldiers = level.start_soldiers
		gates_only.length = level.length
		gates_only.rows = level.rows
		var sides := SummandosLevel.best_sides(level)
		var untouched := SummandosRun.simulate(gates_only, sides).soldiers
		var fought := SummandosRun.simulate(level, sides)
		assert_eq(fought.state, SummandosRun.State.WON)
		assert_lt(fought.soldiers, untouched, "the waves cost soldiers in mode %d" % mode)
		kept[mode] = fought.soldiers / float(untouched)
	assert_lt(kept[SummandosLevel.Mode.ADULT], kept[SummandosLevel.Mode.EASY], "captain keeps a smaller share")


func test_a_boss_takes_seconds_of_fire() -> void:
	var level := SummandosLevel.generate(SummandosLevel.Mode.EASY, 5)
	var boss: Dictionary = level.waves[-1]
	assert_true(boss.boss)
	assert_gt(boss.hp, level.reference * SummandosRun.SHOTS_PER_SECOND * 3.0, "several seconds of fire")


func test_stars_follow_the_share_of_the_reference() -> void:
	var level := SummandosLevel.new()
	level.reference = 100
	var run := SummandosRun.new(level)
	run.state = SummandosRun.State.WON
	for case in [[75, 3], [74, 2], [40, 2], [39, 1]]:
		run.soldiers = case[0]
		assert_eq(run.stars(), case[1], "%d of 100 left" % case[0])
	run.state = SummandosRun.State.LOST
	assert_eq(run.stars(), 0, "a loss earns nothing")


func test_a_wrong_gate_costs_a_star() -> void:
	var level := SummandosLevel.new()
	level.start_soldiers = 10
	level.length = 20.0
	level.rows = [{"z": 5.0, "left": SummandosLevel.gate(LilloGate.Op.ADD, 10), "right": SummandosLevel.gate(LilloGate.Op.MULTIPLY, 3)}]
	level.waves = []
	level.reference = 20
	var run := SummandosRun.new(level)
	run.steer(-2.0)
	for i in 180:
		run.step(1.0 / 60.0)
	assert_eq(run.state, SummandosRun.State.WON)
	assert_eq(run.mistakes, 1, "+10 left 20 where ×3 would have left 30")
	assert_eq(run.stars(), 2, "all of the reference kept, but one wrong gate")
	run.mistakes = 3
	assert_eq(run.stars(), 1, "a win always earns a star")


func test_one_wrong_gate_is_forgiven_more_in_easier_modes() -> void:
	var averages: Array[float] = []
	for mode in [SummandosLevel.Mode.EASY, SummandosLevel.Mode.NORMAL, SummandosLevel.Mode.ADULT]:
		var total := 0.0
		for number in range(1, SummandosLevel.LEVELS_PER_MODE + 1):
			var level := SummandosLevel.generate(mode, number)
			var forgiven := SummandosLevel.forgiven(level, SummandosLevel.best_sides(level))
			assert_gte(forgiven, SummandosLevel.FORGIVEN[mode], "mode %d level %d" % [mode, number])
			total += forgiven
		averages.append(total / SummandosLevel.LEVELS_PER_MODE)
	assert_gt(averages[0], averages[1], "Recruit forgives more than Soldier")
	assert_gt(averages[1], averages[2], "Soldier forgives more than Captain")


func test_both_gates_of_a_row_go_the_same_way_and_differ() -> void:
	var levels: Array[SummandosLevel] = []
	for mode in SummandosLevel.Mode.values():
		for number in range(1, SummandosLevel.level_count(mode) + 1):
			levels.append(SummandosLevel.generate(mode, number))
	for number in range(1, 40):
		levels.append(SummandosLevel.endless(number))
	var shrinking := 0
	for level in levels:
		for row in level.rows:
			for side in [row.left, row.right]:
				if side.has("gate"):
					assert_false(side.gate.op == LilloGate.Op.PERCENT and side.gate.value == 100, "100 % changes nothing")
			if not (row.left.has("gate") and row.right.has("gate")):
				var gate: LilloGate = row.left.gate if row.left.has("gate") else row.right.gate
				assert_true(_grows(gate), "a weapon beside %s, which only takes soldiers, is a free pick" % gate.label())
				continue
			var left: LilloGate = row.left.gate
			var right: LilloGate = row.right.gate
			assert_eq(_grows(left), _grows(right), "%s against %s: one adds, one takes" % [left.label(), right.label()])
			if left.shown == "" and right.shown == "":
				assert_ne(left.op, right.op, "%s against %s: the bigger number wins at a glance" % [left.label(),
					right.label()])
			shrinking += 0 if _grows(left) else 1
	assert_gt(shrinking, 20, "some rows ask for the lesser loss")


func _grows(gate: LilloGate) -> bool:
	match gate.op:
		LilloGate.Op.ADD, LilloGate.Op.MULTIPLY:
			return true
		LilloGate.Op.PERCENT:
			return gate.value > 100
	return false
