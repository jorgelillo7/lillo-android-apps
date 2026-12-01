extends GutTest

const SAVE := "user://test_daily.cfg"


func before_each() -> void:
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE))


func after_all() -> void:
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE))


## The daily level is the same all day for everybody, another the next day, has a boss, is won by
## the best choices, and comes from the worker thread like the others.
func test_the_daily_level_is_the_same_all_day_and_winnable() -> void:
	var day := SummandosLevel.today()
	var once := SummandosLevel.daily(day)
	var again := SummandosLevel.make(SummandosLevel.DAILY, day)
	assert_eq(_labels(once), _labels(again), "same day, same level")
	assert_ne(_labels(once), _labels(SummandosLevel.daily(day + 1)), "next day, another level")
	for d in range(day, day + 14):
		var level := SummandosLevel.daily(d)
		assert_false(level.boss.is_empty(), "day %d has a boss" % d)
		var run := SummandosRun.simulate(level, SummandosLevel.best_sides(level))
		assert_eq(run.state, SummandosRun.State.WON, "day %d is won by the best choices" % d)
	var ahead := SummandosLevelsAhead.new()
	var taken := ahead.take(SummandosLevel.DAILY, day)
	ahead.finish()
	assert_eq(_labels(taken), _labels(once), "made ahead")
	assert_gt(SummandosLevel.today(), 20000, "today counts days since 1970")


## A day keeps its best stars; the first win of a day counts one more day won, a replay does not,
## and a new day starts with none.
func test_the_daily_level_keeps_its_stars_and_counts_days_won() -> void:
	assert_eq(SummandosProgress.daily_stars(100, SAVE), 0)
	SummandosProgress.record_daily(100, 0, SAVE)
	assert_eq(SummandosProgress.daily_wins(SAVE), 0, "a loss wins no day")
	SummandosProgress.record_daily(100, 2, SAVE)
	SummandosProgress.record_daily(100, 1, SAVE)
	assert_eq(SummandosProgress.daily_stars(100, SAVE), 2, "the best of the day")
	assert_eq(SummandosProgress.daily_wins(SAVE), 1, "a replay is the same day")
	assert_eq(SummandosProgress.daily_stars(101, SAVE), 0, "a new day")
	SummandosProgress.record_daily(101, 3, SAVE)
	assert_eq(SummandosProgress.daily_wins(SAVE), 2)


func _labels(level: SummandosLevel) -> Array:
	var labels := []
	for row in level.rows:
		for side in [row.left, row.right]:
			labels.append(side.gate.label() if side.has("gate") else "w%s" % side.weapon)
	return labels
