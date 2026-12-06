extends GutTest

const SAVE := "user://test_tutorial.cfg"


func before_each() -> void:
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE))


func after_all() -> void:
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE))


## Recruit level 1 opens on an obvious pair: the better gate leaves at least half as many soldiers
## again as the other.
func test_the_first_gate_pair_is_obvious() -> void:
	var level := SummandosLevel.generate(SummandosLevel.Mode.EASY, 1)
	var row: Dictionary = level.rows[0]
	var left: int = row.left.gate.apply(level.start_soldiers)
	var right: int = row.right.gate.apply(level.start_soldiers)
	assert_gte(float(maxi(left, right)), float(mini(left, right)) * 1.5, "%d against %d" % [left, right])


## Hints are only for the first play of Recruit level 1, and never once it is over or for a player
## who already has stars on it.
func test_hints_show_only_on_the_first_play_of_recruit_level_one() -> void:
	var EASY := SummandosLevel.Mode.EASY
	assert_true(SummandosTutorial.wanted(EASY, 1, SAVE))
	assert_false(SummandosTutorial.wanted(EASY, 2, SAVE))
	assert_false(SummandosTutorial.wanted(SummandosLevel.Mode.NORMAL, 1, SAVE))
	SummandosProgress.record(EASY, 1, 2, SAVE)
	assert_false(SummandosTutorial.wanted(EASY, 1, SAVE), "stars from before the hints")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE))
	SummandosTutorial.finish(SAVE)
	assert_false(SummandosTutorial.wanted(EASY, 1, SAVE), "remembered in the save")


## Level 1 teaches one verb at a time: steer to the better gate until the first row is taken, then
## aim at the first wave's lane while it stands with no row before it, then nothing.
func test_level_one_teaches_steering_then_aiming() -> void:
	var level := SummandosLevel.generate(SummandosLevel.Mode.EASY, 1)
	var run := SummandosRun.new(level)
	run.think_enabled = false
	var first := SummandosTutorial.hint(run)
	assert_eq(first.hint, SummandosTutorial.Hint.STEER)
	var row: Dictionary = level.rows[0]
	var better := LilloGate.better(row.left.gate, row.right.gate, level.start_soldiers)
	assert_eq(signf(first.x), -1.0 if better == 0 else 1.0, "points at the better gate")
	var seen := []
	for i in 30 * 60:
		if run.state != SummandosRun.State.RUNNING:
			break
		var now := SummandosTutorial.hint(run)
		if seen.is_empty() or seen[-1] != now.hint:
			seen.append(now.hint)
		if now.hint == SummandosTutorial.Hint.AIM:
			assert_eq(now.x, float(run.waves[0].x), "points at the wave's lane")
			if run.next_row < level.rows.size():
				assert_gt(level.rows[run.next_row].z, run.waves[0].z, "no row between the squad and the wave")
		run.steer(run.steer_hint(first.x if run.next_row == 0 else 2.0 * SummandosLevel.best_sides(level)[mini(run.next_row, level.rows.size() - 1)]))
		run.step(1.0 / 30.0)
	assert_eq(seen[0], SummandosTutorial.Hint.STEER)
	assert_true(SummandosTutorial.Hint.AIM in seen, "aims at the first wave")
	assert_eq(seen[-1], SummandosTutorial.Hint.NONE, "then lets the player play")
	assert_lt(seen.rfind(SummandosTutorial.Hint.STEER), seen.find(SummandosTutorial.Hint.AIM), "never steers again")
