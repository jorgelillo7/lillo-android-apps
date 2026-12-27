extends GutTest
## Going back, by Escape, the phone's button or a controller's B, through the real main scene.

var SAVE := "user://test-back-settings-%d.cfg" % OS.get_process_id()
var game: Node
var _left := 0


func before_each() -> void:
	LilloSettings.redirect = SAVE
	LilloSettings.wipe(SAVE)
	_left = 0
	game = load("res://main.tscn").instantiate()
	game.texts = LillomonTexts.for_language("es")
	add_child_autofree(game)
	game.leave = func() -> void: _left += 1
	game.battle_view.pause = 0.01
	await get_tree().process_frame


func after_each() -> void:
	LilloSettings.wipe(SAVE)
	LilloSettings.redirect = ""


func _on_the_map() -> void:
	game.save.party = [LillomonMonster.new("ciguin", 20)]
	game.save.flags["rival"] = true
	game.save.map = "humedal"
	game.save.at = Vector2i(10, 2)
	game.at_title = false
	game.screens.close()
	game._enter_world()
	await get_tree().process_frame


## A key or a controller's button sent the way the system sends it, through the window.
func _send(event: InputEvent, down := true) -> void:
	event.pressed = down
	game.get_viewport().push_input(event)


func _escape() -> void:
	var key := InputEventKey.new()
	key.keycode = KEY_ESCAPE
	_send(key)
	await get_tree().process_frame


func _b() -> InputEventJoypadButton:
	var b := InputEventJoypadButton.new()
	b.button_index = JOY_BUTTON_B
	return b


func _until_the_answers() -> void:
	for i in 600:
		if game.dialog.answers_ready():
			return
		game.dialog._text.visible_ratio = 1.0
		await get_tree().process_frame
	fail_test("no question came")


func test_leaving_the_map_is_asked_and_no_number_of_presses_gets_past_the_question() -> void:
	await _on_the_map()
	await _escape()
	assert_true(game.dialog.at_question(), "the way to the title is a question")
	assert_eq(game.dialog._lines, [game.texts.t("leave_map")])
	assert_true(game.in_world)
	for i in 40:
		await _escape()
	assert_true(game.in_world, "forty more presses leave the player on the map")
	assert_false(game.at_title)
	for i in 6:
		game._backed_at = -1000
		game._notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
		await get_tree().process_frame
	assert_true(game.in_world, "and so does the phone's own button")
	if not game.dialog.asking:
		await _escape()
	await _until_the_answers()
	await _escape()
	assert_false(game.dialog.visible, "back closes the question and nothing else")
	assert_true(game.in_world and not game.world.locked and game.pad.visible, "and the player walks on")
	await _escape()
	await _until_the_answers()
	game.dialog.answer(0)
	assert_true(game.at_title, "a yes goes to the title")
	assert_true(LillomonSave.load_from(LilloSettings.PATH, game.save.slot).started(), "with the game kept")


func test_leaving_the_game_is_asked_at_the_title_and_never_reached_by_pressing_on() -> void:
	assert_true(game.at_title)
	for i in 40:
		await _escape()
	for i in 6:
		game._backed_at = -1000
		game._notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
		await get_tree().process_frame
	assert_eq(_left, 0, "nobody leaves by pressing back")
	if not game.dialog.asking:
		await _escape()
	assert_eq(game.dialog._lines, [game.texts.t("leave_game")])
	assert_false(game.pad.visible or game.team_button.visible, "the title keeps the map's controls away")
	await _until_the_answers()
	game.dialog.answer(1)
	assert_eq(_left, 0)
	assert_true(game.at_title and not game.pad.visible and not game.team_button.visible)
	await _escape()
	await _until_the_answers()
	game.dialog.answer(0)
	assert_eq(_left, 1, "a yes leaves")


func test_back_from_the_games_kept_is_the_title_and_the_next_press_only_asks() -> void:
	game._show_slots()
	await _escape()
	assert_true(game.at_title)
	assert_false(game.dialog.visible, "one press, one thing")
	await _escape()
	assert_true(game.dialog.asking)
	assert_eq(_left, 0)


func test_each_press_of_escape_closes_one_screen() -> void:
	await _on_the_map()
	game._open_team()
	game.screens.show_bag(game.save)
	await _escape()
	assert_true(game.screens.visible, "from the bag to the team")
	assert_true(game.in_world and not game.dialog.visible)
	await _escape()
	assert_false(game.screens.visible, "from the team to the map")
	assert_false(game.dialog.visible, "and nothing is asked by that press")


func test_b_on_the_map_is_taken_to_run_and_reaches_nothing_else() -> void:
	await _on_the_map()
	game.pad.run = false
	game.world.running = false
	var heard: Array = []
	var ear := Listener.new()
	ear.heard = heard
	game.add_child(ear)
	_send(_b())
	assert_true(game._run_held and game.world.running, "held, the player runs")
	assert_false(game.dialog.visible or game.screens.visible, "it does not ask to leave")
	assert_eq(heard.size(), 0, "the press goes no further")
	_send(_b(), false)
	assert_false(game._run_held or game.world.running, "let go, the player walks")
	assert_eq(heard.size(), 0)
	_send(_b())
	game.dialog.say("", "", ["uno", "dos"])
	_send(_b(), false)
	assert_false(game._run_held, "let go under a talk that began meanwhile, it does not stay held")


func test_b_over_a_talk_a_question_or_a_screen_goes_back_and_does_not_run() -> void:
	await _on_the_map()
	game.pad.run = false
	game.world.running = false
	game.dialog.say("", "", ["uno", "dos"])
	game.dialog._text.visible_ratio = 1.0
	_send(_b())
	assert_eq(game.dialog._text.text, "dos", "over a text it reads on")
	assert_false(game._run_held)
	_send(_b(), false)
	game.dialog.visible = false
	game.dialog.ask("", "", ["¿?"], ["sí", "no"], 1)
	_send(_b())
	assert_true(game.dialog.asking, "over a question not yet shown it answers nothing")
	_send(_b(), false)
	await _until_the_answers()
	_send(_b())
	assert_false(game.dialog.asking, "over one shown it is the no")
	assert_false(game._run_held)
	_send(_b(), false)
	game._open_team()
	_send(_b())
	await get_tree().process_frame
	assert_false(game.screens.visible, "over a screen it closes it")
	assert_false(game._run_held)


class Listener:
	extends Node
	var heard: Array

	func _unhandled_input(event: InputEvent) -> void:
		if event is InputEventJoypadButton:
			heard.append(event)


func test_the_list_of_names_has_a_button_that_closes_it() -> void:
	await _on_the_map()
	game.save.flags[LillomonSave.LEAGUE_WON] = true
	game.save.called = "Vera"
	game.screens.show_names(game.save, true)
	await get_tree().process_frame
	var close: Button = game.screens.find_child("CloseNames", true, false)
	assert_not_null(close)
	assert_ne(close.focus_mode, Control.FOCUS_NONE, "a controller reaches it")
	assert_true(game.keys.choices().has(close))
	assert_gte(close.get_combined_minimum_size().y, 60.0, "and a finger")
	close.pressed.emit()
	await get_tree().process_frame
	assert_null(game.screens.find_child("Names", true, false), "it closes")
	assert_eq(game.save.called, "Vera", "and the name stays as it was")


func test_the_names_asked_at_the_end_of_the_way_may_be_closed_by_button_or_by_back() -> void:
	for by: String in ["button", "back"]:
		await _on_the_map()
		game.save.called = ""
		game._cover_world()
		game.screens.show_names(game.save)
		watch_signals(game.screens)
		if by == "button":
			game.screens.find_child("CloseNames", true, false).pressed.emit()
		else:
			await _escape()
		assert_signal_emitted_with_parameters(game.screens, "name_chosen", [""])
		clear_signal_watcher()
		game.screens.close()
		await get_tree().process_frame
