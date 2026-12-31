extends GutTest
## What the player gets beside the levels: the gate that cost most, the daily's streak and its message,
## practice, the leaders earned with stars and the page of bosses.

const SAVE := "user://test_extras.cfg"
const Main := preload("res://main.tscn")


func before_each() -> void:
	LilloSettings.redirect = "user://test-extras-settings.cfg"
	DirAccess.remove_absolute(LilloSettings.redirect)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE))


func after_each() -> void:
	for i in 2:
		await get_tree().process_frame
	DirAccess.remove_absolute(LilloSettings.redirect)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE))
	LilloSettings.redirect = ""


func _game() -> Node3D:
	var game := Main.instantiate()
	add_child_autofree(game)
	return game


func _row(z: float, left: LilloGate, right: LilloGate) -> Dictionary:
	return {"z": z, "left": {"gate": left}, "right": {"gate": right}}


func test_the_gate_that_cost_the_biggest_share_is_kept() -> void:
	var Op := LilloGate.Op
	var level := SummandosLevel.new()
	level.length = 100.0
	level.start_soldiers = 10
	level.rows = [_row(10.0, LilloGate.new(Op.ADD, 10), LilloGate.new(Op.MULTIPLY, 4)),
		_row(20.0, LilloGate.new(Op.ADD, 100), LilloGate.new(Op.ADD, 150)),
		_row(30.0, LilloGate.new(Op.MULTIPLY, 2), LilloGate.new(Op.ADD, 5))]
	var run := SummandosRun.simulate(level, [-1.0, -1.0, -1.0] as Array[float])
	assert_eq(run.mistakes, 2)
	assert_eq([run.worst_gate.taken_result, run.worst_gate.other_result], [20, 40], "half the squad, though 50 more soldiers later")
	var texts := SummandosTexts.for_language("en")
	assert_eq(SummandosCards.worst_gate(texts, run.worst_gate), "Your costliest gate: +10 left 20, ×4 would have left 40.")
	assert_eq(SummandosRun.simulate(level, [1.0, 1.0, -1.0] as Array[float]).worst_gate, {}, "nothing to say with no mistake")
	assert_eq(SummandosCards.worst_gate(texts, {}), "")
	var x := LilloGate.new(Op.ADD, 7)
	x.shown = "x"
	x.note = "3x+5=26"
	assert_eq(SummandosCards.gate_text(x), "+x (3x+5=26)", "an x with its equation")


func test_a_result_card_shows_the_gate_that_cost_most() -> void:
	var game := _game()
	var worst := {"taken": LilloGate.new(LilloGate.Op.ADD, 20), "other": LilloGate.new(LilloGate.Op.MULTIPLY, 2),
		"taken_result": 54, "other_result": 68}
	game.ui.show_result("", false, 0, 9, 0, false, {}, true, worst)
	assert_string_contains(game.ui.result_gate.text, "54")
	assert_false(game.ui.result_stars.visible, "in the empty stars' place on a lost level")
	game.ui.show_result("", true, 60, 9, 2, true, {}, true, worst)
	assert_true(game.ui.result_gate.visible)
	assert_true(game.ui.result_stars.visible)
	game.ui.show_result("", true, 60, 9, 3, true)
	assert_false(game.ui.result_gate.visible)
	game.ui.show_result("", false, 60, 9, 0, false, worst, true, worst)
	assert_false(game.ui.result_gate.visible, "Legend's lost gate has its own words")


func test_days_in_a_row_count_and_a_released_save_starts_with_one() -> void:
	# A save from before the streak: day 100 won with two stars.
	LilloSettings.write("daily_day", 100, SAVE)
	LilloSettings.write("daily_stars", 2, SAVE)
	LilloSettings.write("daily_wins", 9, SAVE)
	assert_eq(SummandosProgress.daily_streak(100, SAVE), 1)
	SummandosProgress.record_daily(101, 0, SAVE)
	assert_eq(SummandosProgress.daily_streak(101, SAVE), 1, "a loss breaks nothing while the day lasts")
	SummandosProgress.record_daily(101, 1, SAVE)
	assert_eq(SummandosProgress.daily_streak(101, SAVE), 2)
	SummandosProgress.record_daily(101, 3, SAVE)
	assert_eq(SummandosProgress.daily_streak(101, SAVE), 2, "a replay is the same day")
	assert_eq(SummandosProgress.daily_wins(SAVE), 10)
	assert_eq(SummandosProgress.daily_streak(102, SAVE), 2, "still on until tomorrow ends")
	assert_eq(SummandosProgress.daily_streak(103, SAVE), 0)
	SummandosProgress.record_daily(103, 2, SAVE)
	assert_eq(SummandosProgress.daily_streak(103, SAVE), 1, "starts again")


func test_a_clock_that_goes_back_changes_no_streak_and_counts_no_win_twice() -> void:
	for released in [false, true]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE))
		if released:
			LilloSettings.write("daily_day", 100, SAVE)
			LilloSettings.write("daily_stars", 2, SAVE)
			LilloSettings.write("daily_wins", 1, SAVE)
		else:
			for day in [98, 99, 100]:
				SummandosProgress.record_daily(day, 2, SAVE)
		var streak := 1 if released else 3
		var wins := SummandosProgress.daily_wins(SAVE)
		for day in [99, 98, 100]:
			SummandosProgress.record_daily(day, 1, SAVE)
			assert_eq(SummandosProgress.daily_streak(100, SAVE), streak, "day %d again" % day)
			assert_eq(SummandosProgress.daily_wins(SAVE), wins)
		SummandosProgress.record_daily(101, 1, SAVE)
		assert_eq(SummandosProgress.daily_streak(101, SAVE), streak + 1, "and the next day goes on")


func test_the_daily_is_shared_as_text_and_its_line_tells_the_streak() -> void:
	var texts := SummandosTexts.for_language("en")
	var day := LilloDaily.day_of("2026-12-22")
	assert_eq(SummandosCards.daily_share(texts, day, 2, 1234, 4),
		"Summandos · Daily level, 22 Dec: ★★☆ with 1234 soldiers · 4 days in a row\nCan you beat it? " + SummandosCards.STORE)
	assert_false(SummandosCards.daily_share(texts, day, 3, 5, 1).contains("in a row"))
	assert_eq(SummandosCards.daily_line(texts, 0, 9, 3), "new today! · 3 in a row")
	assert_eq(SummandosCards.daily_line(texts, 2, 9, 3), "today 2/3 · 3 in a row")
	assert_eq(SummandosCards.daily_line(texts, 2, 9, 1), "today 2/3 · 9 days")


func test_only_a_won_daily_can_be_sent() -> void:
	var game := _game()
	game._start_daily()
	game.run.state = SummandosRun.State.WON
	game._finish()
	assert_true(game.ui.share_button.visible)
	game._start("play", game.level_number)
	game.run.state = SummandosRun.State.LOST
	game._finish()
	assert_false(game.ui.share_button.visible)
	game._show_menu()
	game._start("play", 1)
	game.run.state = SummandosRun.State.WON
	game._finish()
	assert_false(game.ui.share_button.visible)


func test_practice_draws_only_what_is_asked_and_can_be_won() -> void:
	var Op := LilloGate.Op
	var wanted := [[Op.ADD, Op.SUBTRACT, Op.MULTIPLY, Op.DIVIDE], [Op.ADD, Op.SUBTRACT, Op.PERCENT],
		[Op.ADD, Op.SUBTRACT, Op.MULTIPLY, Op.DIVIDE, Op.PERCENT]]
	for ops in 3:
		for written in 3:
			var asked := 0
			var gates := 0
			var written_out := 0
			for number in [1, 5, 24]:
				var level := SummandosLevel.make(SummandosLevel.PRACTICE, SummandosLevel.practice_code(77, ops, written, number))
				for row in level.rows:
					for side in [row.left, row.right]:
						if side.has("gate"):
							gates += 1
							assert_has(wanted[ops], side.gate.op)
							asked += 1 if not side.gate.op in [Op.ADD, Op.SUBTRACT] else 0
							written_out += 1 if side.gate.shown != "" else 0
				var run := SummandosRun.simulate(level, SummandosLevel.best_sides(level))
				assert_eq(run.state, SummandosRun.State.WON, "ops %d, written %d, level %d" % [ops, written, number])
				assert_eq(level.boss.is_empty(), number % 5 != 0)
			assert_gt(asked * 3, gates, "at least a third of what was asked for (%d of %d)" % [asked, gates])
			assert_eq(written_out > 0, written > 0, "plain numbers only when asked")


func test_a_practice_go_is_its_own_and_keeps_no_stars() -> void:
	var game := _game()
	game.ui.show_practice()
	assert_true(game.ui.practice.visible)
	game.ui.practice_picked.emit(SummandosLevel.Ops.PERCENT, SummandosLevel.Written.SUMS)
	var first: SummandosLevel = game.run.level
	game.run.state = SummandosRun.State.WON
	game._finish()
	assert_true(game.ui.next_button.visible, "level after level")
	assert_eq(SummandosProgress.total_stars(), 0)
	game._start("play", game.level_number + 1)
	assert_eq(game.level_number, 2)
	game.run.state = SummandosRun.State.LOST
	game._finish()
	game._again()
	assert_eq(game.level_number, 2, "a lost level is tried again")
	assert_true(game.practice)
	game.run.state = SummandosRun.State.LOST
	game._finish()
	game._leave_result()
	assert_true(game.ui.menu.visible)
	assert_false(game.practice)
	game._start_practice(SummandosLevel.Ops.PERCENT, SummandosLevel.Written.SUMS)
	assert_not_same(game.run.level, first, "another go, other levels")


func test_the_practice_choice_is_remembered() -> void:
	var game := _game()
	game.ui.show_practice()
	(game.ui.practice.find_child("ops", true, false).get_child(1) as Button).pressed.emit()
	(game.ui.practice.find_child("written", true, false).get_child(2) as Button).pressed.emit()
	assert_eq(LilloSettings.read("practice", []), [1, 2])


func test_leaders_come_with_stars_and_the_first_is_always_there() -> void:
	assert_eq(SummandosLeaders.worn(SAVE), "crossbow")
	LilloSettings.write("leader", "knight", SAVE)
	assert_eq(SummandosLeaders.worn(SAVE), "crossbow", "not earned yet")
	for number in range(1, 31):
		SummandosProgress.record(SummandosLevel.Mode.EASY, number, 3, SAVE)
	assert_eq(SummandosProgress.total_stars(SAVE), 90)
	assert_eq(SummandosLeaders.worn(SAVE), "knight", "a player who already has the stars has the leader")
	assert_eq(SummandosLeaders.just_earned(28, 31), ["barbarian"])
	assert_eq(SummandosLeaders.just_earned(31, 34), [])
	LilloSettings.write("leader", "nobody", SAVE)
	assert_eq(SummandosLeaders.worn(SAVE), "crossbow")
	for language in ["es", "en"]:
		assert_eq(SummandosTexts.for_language(language).leaders.keys(), SummandosLeaders.ALL.keys())


func test_a_locked_leader_says_its_price() -> void:
	var game := _game()
	game.ui.show_leaders()
	watch_signals(game.ui)
	(game.ui.leaders.find_child("mage", true, false) as Button).pressed.emit()
	assert_signal_not_emitted(game.ui, "leader_picked")
	var said: Array = game.ui.leaders.find_children("*", "Label", true, false).map(func(l: Label) -> String: return l.text)
	assert_has(said, game.texts.leader_locked % [game.texts.leaders.mage, 180, 0])


func test_the_boss_page_tells_where_each_fell_or_waits() -> void:
	SummandosProgress.record(SummandosLevel.Mode.NORMAL, 5, 1, SAVE)
	var page := SummandosProgress.bosses(SAVE)
	assert_eq(page.map(func(b: Dictionary) -> String: return b.model), SummandosLevel.BOSS_MODELS)
	assert_true(page[0].beaten)
	assert_eq([page[0].mode, page[0].number], [SummandosLevel.Mode.NORMAL, 5], "where it fell, not where it first waits")
	assert_false(page[1].beaten)
	assert_eq([page[1].mode, page[1].number], [SummandosLevel.Mode.EASY, 10])
	assert_eq([page[6].mode, page[6].number], [SummandosLevel.Mode.ADULT, 30], "the top boss waits at Captain's end")


func test_back_leaves_the_new_cards() -> void:
	var game := _game()
	game.ui.show_leaders()
	game.back.go_back()
	assert_true(game.ui.settings.visible)
	for show in [game.ui.show_bosses, game.ui.show_practice]:
		show.call()
		game.back.go_back()
		assert_true(game.ui.menu.visible)


func test_a_card_follows_a_turn_of_the_phone() -> void:
	var port := SubViewport.new()
	port.size = Vector2i(1280, 720)
	add_child_autofree(port)
	var game := Main.instantiate()
	port.add_child(game)
	for name in ["leaders", "bosses", "practice"]:
		port.size = Vector2i(1280, 720)
		game.ui.call("show_" + name)
		port.size = Vector2i(720, 1280)
		await wait_process_frames(3)
		assert_true(game.ui.get(name).visible, name)
		var card: Control = game.ui.get(name).find_children("*", "PanelContainer", true, false)[0]
		assert_lte(card.get_combined_minimum_size().x, 688.0, name)


func test_every_new_card_fits_both_ways_round() -> void:
	for size in [Vector2i(720, 1280), Vector2i(720, 864), Vector2i(720, 800), Vector2i(1280, 720), Vector2i(800, 720)]:
		var port := SubViewport.new()
		port.size = size
		add_child_autofree(port)
		var game := Main.instantiate()
		port.add_child(game)
		var ui: SummandosUi = game.ui
		var worst := {"taken": LilloGate.new(LilloGate.Op.PERCENT, 150), "other": LilloGate.new(LilloGate.Op.MULTIPLY, 12),
			"taken_result": 54321, "other_result": 98765}
		worst.other.shown = "x"
		worst.other.note = "3x+5=41"
		var shows := {
			"settings": ui.show_screen.bind("settings"), "leaders": ui.show_leaders, "bosses": ui.show_bosses, "practice": ui.show_practice,
			"result": func() -> void:
				ui.show_result("Daily level", true, 12345, 678, 3, false, {}, true, worst)
				ui.result_detail.text += "\n" + ui.texts.daily_record % 120 + "\n" + ui.texts.streak % 12
				ui.share_button.visible = true,
		}
		for name in shows:
			shows[name].call()
			await wait_process_frames(3)
			var card: Control = (ui.get(name) as Control).find_children("*", "PanelContainer", true, false)[0]
			assert_true(Rect2(Vector2.ZERO, size).encloses(card.get_global_rect()), "%s at %s: %s" % [name, size, card.get_global_rect()])
			assert_gt(card.get_global_transform().get_scale().y, 0.75, "%s at %s stays readable" % [name, size])


## What a released build with leaders left on the phone, as it wrote it.
const RELEASED := """[player]

stars_0=[3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 2]
stars_1=[3, 1, 2]
leader="knight"
squad="orange"
night=true
difficulty=1
endless_open=true
endless_best=14
daily_day=20450
daily_stars=2
daily_wins=9
daily_won_day=20450
daily_streak=4
practice=[1, 2]
"""


func test_a_released_save_loads_whole() -> void:
	var file := FileAccess.open(SAVE, FileAccess.WRITE)
	file.store_string(RELEASED)
	file.close()
	assert_eq(SummandosProgress.total_stars(SAVE), 95)
	assert_eq(SummandosProgress.next_to_play(SummandosLevel.Mode.NORMAL, SAVE), 4)
	assert_eq(SummandosLeaders.worn(SAVE), "knight")
	assert_true(SummandosProgress.endless_unlocked(SAVE))
	assert_eq(SummandosProgress.endless_best(SAVE), 14)
	assert_eq([SummandosProgress.daily_wins(SAVE), SummandosProgress.daily_streak(20451, SAVE)], [9, 4])
	assert_true(SummandosPalette.SQUADS.has(LilloSettings.read("squad", "", SAVE)))
	var beaten := SummandosProgress.bosses(SAVE).filter(func(boss: Dictionary) -> bool: return boss.beaten)
	assert_eq(beaten.map(func(boss: Dictionary) -> String: return SummandosCast.BOSSES[boss.model]),
		["Eraser.glb", "Scissors.glb", "Sharpener.glb", "Highlighter.glb", "Stapler.glb", "Glue.glb"])
