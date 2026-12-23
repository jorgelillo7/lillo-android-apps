extends GutTest
## The screens: where the Android back gesture leads from each one, and a turn of the phone.

const Penalties := preload("res://penalties.tscn")
const Cup := preload("res://game/cup.gd")
const Shootout := preload("res://game/shootout.gd")
const UI := preload("res://view/ui.gd")
const Cards := preload("res://game/pen_cards.gd")
const UPRIGHT := Vector2(720, 1280)
const SIDEWAYS := Vector2(1280, 720)

var game: Control
var quit := false


func before_each() -> void:
	LilloSettings.redirect = "user://test-screens-settings.cfg"
	LilloSettings.wipe(LilloSettings.redirect)
	quit = false
	game = Penalties.instantiate()
	# demo: nothing is saved over the Mac's own game.
	game.demo = true
	add_child_autofree(game)
	game.back.on_first_screen = func() -> void: quit = true
	game.p.seat = "ruben"
	game.p.run = null
	_turn(UPRIGHT)
	game._home()


func after_each() -> void:
	get_tree().paused = false
	LilloSettings.wipe(LilloSettings.redirect)
	LilloSettings.redirect = ""


func _turn(size: Vector2) -> void:
	game.set_anchors_preset(Control.PRESET_TOP_LEFT)
	game.size = size


## The newest child of the HUD, the screen just built (the old one is still being freed).
func _shown() -> Control:
	return game.hud.get_child(game.hud.get_child_count() - 1)


func test_back_on_the_home_leaves_the_game() -> void:
	game.back.go_back()
	assert_true(quit)


func test_back_steps_up_one_screen() -> void:
	game._cup_begin()
	assert_eq(game.screen, "bracket")
	game._team()
	game.back.go_back()
	assert_eq(game.screen, "bracket")
	game._pack()
	game.back.go_back()
	assert_eq(game.screen, "bracket")
	game.back.go_back()
	assert_eq(game.screen, "home")
	game._pick_seat("¿QUIÉN ERES?", "", func(_seat: String) -> void: pass)
	game.back.go_back()
	assert_eq(game.screen, "home")
	assert_false(quit)


func test_back_in_a_shootout_asks_before_leaving_it() -> void:
	game._cup_begin()
	game._cup_match()
	game.back.go_back()
	assert_not_null(game._asking, "the question is on screen")
	assert_true(get_tree().paused, "the shootout waits under it")
	game.back.go_back()
	assert_null(game._asking, "back again closes the question")
	assert_false(get_tree().paused)
	assert_not_null(game.s, "and the shootout goes on")


func test_leaving_a_tournament_shootout_counts_as_a_lost_try() -> void:
	game._cup_begin()
	var tries: int = game.p.run.tries
	game._cup_match()
	game.back.go_back()
	game._leave()
	assert_null(game.s)
	assert_eq(game.screen, "bracket")
	assert_eq(int(game.p.run.tries), tries + 1, "the retry is a different shootout")
	assert_false(get_tree().paused)


func test_leaving_a_two_player_shootout_goes_home() -> void:
	game._duo_begin("manu", "fabio")
	game._curtain(Vector2(0.5, 0.5))
	game.back.go_back()
	game._leave()
	assert_eq(game.screen, "home")
	assert_null(game.s)
	var curtain: Node = game.get_node_or_null("Curtain")
	assert_true(curtain == null or curtain.is_queued_for_deletion(), "the curtain goes with it")


func test_leaving_mid_kick_leaves_nothing_behind() -> void:
	game._cup_begin()
	game._cup_match()
	# demo: the player's side shoots by itself 0.6 s in; the run-up is under way at 1 s.
	await wait_seconds(1.0)
	game.back.go_back()
	game._leave()
	assert_eq(game.view.ball.position, Vector3(0, 0.11, game.view.SPOT_Z), "the ball is back on the spot")
	game._cup_match()
	var fresh = game.s
	await wait_seconds(3.5)
	assert_eq(game.s, fresh, "the new shootout goes on")
	assert_eq(fresh.kicks.size(), 1, "with its own first kick only")
	assert_eq(game.screen, "shootout")


func test_leaving_after_a_kick_drops_its_pending_turn() -> void:
	game._cup_begin()
	game._cup_match()
	var first = game.s
	# The kick lands about 1.8 s in; the next turn waits 1.6 s more.
	await wait_seconds(2.4)
	assert_eq(first.kicks.size(), 1)
	game.back.go_back()
	game._leave()
	await wait_seconds(2.0)
	assert_eq(game.screen, "bracket", "the old shootout's next turn never comes")
	assert_null(game.s)


func test_a_turn_of_the_phone_lays_the_screen_out_again() -> void:
	assert_true(_shown().get_child(0) is VBoxContainer, "upright the home is a column")
	_turn(SIDEWAYS)
	assert_eq(game.screen, "home")
	assert_true(_shown().get_child(0) is HBoxContainer, "sideways it is title left, buttons right")
	game._cup_begin()
	game._pack()
	game._pack_buttons[1].pressed.emit()
	_turn(UPRIGHT)
	assert_eq(game.screen, "pack", "the pack stays on show")
	await wait_seconds(0.1)
	var texts := []
	for b in _shown().find_children("*", "Button", true, false):
		texts.append(b.text)
	assert_has(texts, "ME QUEDO ESTA", "and the card marked before the turn is still marked")


func test_a_manager_changed_during_a_tournament_plays_from_the_next_one() -> void:
	game._cup_begin()
	game.p.seat = "javi"
	assert_string_starts_with(game._status(), "Juegas con RubenTodoONada", "the run keeps its manager")
	assert_string_contains(game._status(), "Desde el próximo torneo, NostraJavi")
	game.p.run = null
	assert_eq(game._status(), "Juegas con NostraJavi")


func test_two_players_are_told_a_trick_only_works_against_the_ai() -> void:
	game._duo_begin("manu", "fabio")
	var lineup: Array = game.s.lineups[0]
	var at := lineup.map(func(e: Dictionary) -> String: return e.id).find("manu")
	assert_gt(at, -1, "ManuPodcast's audio is in his own hand")
	game._choose(at)
	assert_string_contains(game._help.text, "solo funciona contra la máquina")


func test_the_pillo_is_told_where_the_keeper_goes_and_another_card_brings_him_back() -> void:
	game.demo = false
	game._cup_begin()
	game.p.run.cards["bisonte"] = 1
	for tries in 12:
		game.p.run.tries = tries
		game._cup_match()
		var lineup: Array = game.s.lineups[0]
		var bisonte := lineup.map(func(e: Dictionary) -> String: return e.id).find("bisonte")
		var dive: int = game.s.ai_dive(bisonte)
		game._choose(bisonte)
		assert_string_contains(game._help.text, game.T.TELL[dive + 1] % "El Bisonte")
		await wait_seconds(0.4)
		assert_almost_eq(game.view.keeper.position.x, -dive * 0.22, 0.01, "and he steps that way")
		game._choose(1 if bisonte == 0 else 0)
		await wait_seconds(0.4)
		assert_almost_eq(game.view.keeper.position.x, 0.0, 0.01, "no other shooter sees it")
		assert_false(game._help.text.contains("pillado"))
		if tries > 3 and dive != Shootout.CENTRE:
			break
	game.s = null
	game.demo = true


func test_the_last_card_left_says_its_own_line_though_nobody_tapped_it() -> void:
	game.demo = false
	game._cup_begin()
	game.p.run.cards["bisonte"] = 1
	game._cup_match()
	var last := func(id: String) -> void:
		var lineup: Array = game.s.lineups[game.s.turn()]
		var at := lineup.map(func(e: Dictionary) -> String: return e.id).find(id)
		game.s.used[game.s.turn()] = range(lineup.size()).filter(func(i: int) -> bool: return i != at)
		game._next()
		assert_eq(game.chosen, at)
	last.call("bisonte")
	assert_string_contains(game._help.text, "El Bisonte le ha pillado")
	game._duo_begin("manu", "fabio")
	last.call("manu")
	assert_string_contains(game._help.text, "solo funciona contra la máquina")
	game.s = null
	game.demo = true


func test_the_sound_switch_is_kept_between_launches() -> void:
	game.demo = false
	game._toggle_sound()
	assert_false(game.audio.sound_on)
	assert_false(LilloSettings.read("sound", true), "saved, in the test's own settings file")
	game._toggle_sound()
	assert_true(LilloSettings.read("sound", false))
	game.demo = true


func test_the_home_has_a_sound_switch_and_an_about_card() -> void:
	var was: bool = game.audio.sound_on
	game._toggle_sound()
	assert_ne(game.audio.sound_on, was, "the switch flips the sound")
	var texts := []
	for b in _shown().find_children("*", "Button", true, false):
		texts.append(b.text)
	assert_has(texts, game._sound_text(), "and the home says which way it is")
	game._toggle_sound()
	assert_eq(game.audio.sound_on, was)
	game._about()
	assert_eq(game.screen, "about")
	assert_true(_shown() is LilloAbout)
	game.back.go_back()
	assert_eq(game.screen, "home")


## Ends the shootout on screen with the player 3-0 up after three kicks each.
func _win_now() -> void:
	for i in 3:
		game.s.kicks.append({"side": 0, "result": "goal"})
		game.s.kicks.append({"side": 1, "result": "miss"})
	game.s.goals = [3, 0]
	game._finish()


func test_winning_the_final_adds_a_cup_and_the_next_tournament_starts_from_scratch() -> void:
	game._cup_begin()
	game.p.cups = 1
	Cup.take(game.p.run, Cup.BOOST_SHOOTERS)
	Cup.win(game.p.run)
	Cup.win(game.p.run)
	game._cup_match()
	_win_now()
	assert_eq(game.p.cups, 2, "one more cup")
	assert_null(game.p.run, "the tournament is over")
	assert_string_contains(game._status(), "🏆 × 2")
	game._cup_begin()
	assert_eq(game.p.run.cards, Cup.team("ruben"), "only the youth team and the legend")
	assert_eq(int(game.p.run.round), 0)


## The text of the scoreboard's rows on screen.
func _board() -> String:
	var words := []
	for l in game._top.find_children("*", "Label", true, false):
		if not l.is_queued_for_deletion() and not l.get_parent().is_queued_for_deletion():
			words.append(l.text)
	return " ".join(words)


func test_winning_the_final_with_a_kick_keeps_both_managers_on_the_scoreboard() -> void:
	# Out of demo, so nothing shoots by itself and the run is saved, in the test's own file.
	game.demo = false
	game._cup_begin()
	Cup.take(game.p.run, Cup.BOOST_SHOOTERS)
	Cup.win(game.p.run)
	Cup.win(game.p.run)
	game._cup_match()
	var rival: String = game.P.manager_name(game.s.rival).to_upper()
	for i in 3:
		game.s.kicks.append({"side": 0, "result": "goal" if i < 2 else "miss"})
		game.s.kicks.append({"side": 1, "result": "miss"})
	game.s.goals = [2, 0]
	# A shootout in which the kick aimed there goes in.
	var shooter: int = game.s.available(0)[0]
	var aim := Vector2(0.6, 0.4)
	for n in 100:
		game.s.seed_value = n
		var probe := Shootout.new(game.s.lineups[0], game.s.keepers[0], game.s.lineups[1], game.s.keepers[1], game.s.rival, n)
		probe.kicks = game.s.kicks.duplicate()
		if probe.kick(0, shooter, aim, probe.ai_dive(shooter)).result == "goal":
			break
	game._choose(shooter)
	game._shoot(aim)
	await wait_seconds(4.5)
	assert_eq(game.screen, "result")
	assert_eq(game.p.cups, 1)
	assert_null(game.p.run, "the tournament is over")
	assert_string_contains(_board(), "RUBENTODOONADA  3", "the champion by name")
	assert_string_contains(_board(), rival + "  0")
	assert_eq(int(JSON.parse_string(LilloSettings.read(game.SAVE_KEY, "{}")).cups), 1, "and the cup is saved")
	game.demo = true


func test_every_screen_fits_a_short_one_and_a_foldable() -> void:
	game._cup_begin()
	game.p.run.tries = 1
	var screens := {
		"home": game._home,
		"managers": func() -> void: game._pick_seat("¿QUIÉN ERES?", "", func(_seat: String) -> void: pass),
		"bracket": game._bracket,
		"team": game._team,
		"pack": func() -> void:
			game._pack()
			game._pack_buttons[0].pressed.emit(),
		"result": func() -> void: game._result({"kind": "lost", "score": "RubenTodoONada 1 - 4 PabloChanchus",
			"line": game.T.LOSE_LINES[0]}),
	}
	for size in [Vector2(720, 1152), Vector2(720, 1080), Vector2(720, 960), Vector2(720, 900), Vector2(720, 760), Vector2(720, 720),
			Vector2(800, 720), Vector2(960, 720), Vector2(1152, 720), SIDEWAYS]:
		_turn(size)
		for name in screens:
			screens[name].call()
			await wait_process_frames(4)
			var content: Control = _shown().get_child(0)
			# The card is still popping in: its place comes from the holder, which carries the fit.
			var holder: Control = content.get_parent()
			var bottom: float = (content.offset_top + content.get_combined_minimum_size().y) * holder.scale.y
			assert_lte(bottom, game.hud.size.y, "%s at %s" % [name, size])
			assert_gt(holder.scale.y, 0.6, "%s at %s stays readable" % [name, size])
			var middle: float = game.hud.size.x / 2.0
			var left: float = middle + (content.offset_left - middle) * holder.scale.x
			var right: float = left + maxf(content.size.x, content.get_combined_minimum_size().x) * holder.scale.x
			assert_between(left, 0.0, middle, "%s at %s: whole at the left" % [name, size])
			assert_lte(right, game.hud.size.x + 0.5, "%s at %s: whole at the right" % [name, size])


func test_a_new_tournament_asks_before_dropping_the_one_under_way() -> void:
	game._cup_begin()
	var run: Dictionary = game.p.run
	game._home()
	var press := func(root: Node, text: String) -> void:
		for b in root.find_children("*", "Button", true, false):
			if b.text == text:
				b.pressed.emit()
				return
		fail_test("no button " + text)
	press.call(_shown(), "Nuevo torneo")
	assert_not_null(game._asking)
	assert_same(game.p.run, run, "one press keeps it")
	game.back.go_back()
	assert_null(game._asking, "back keeps it too")
	assert_eq(game.screen, "home")
	press.call(_shown(), "Nuevo torneo")
	press.call(game._asking, "EMPEZAR OTRO")
	assert_not_same(game.p.run, run)
	assert_eq(game.screen, "bracket")
	assert_false(get_tree().paused)


func _touch(finger: int, pressed: bool, at: Vector2, canceled := false) -> void:
	var event := InputEventScreenTouch.new()
	event.index = finger
	event.pressed = pressed
	event.position = at
	event.canceled = canceled
	game._handle(event)


func _slide(finger: int, at: Vector2) -> void:
	var event := InputEventScreenDrag.new()
	event.index = finger
	event.position = at
	game._handle(event)


## A finger down on the goal's `from`, dragged to `to` and lifted there.
func _drag(from: Vector2, to: Vector2) -> void:
	_touch(0, true, game.view.goal_to_screen(from))
	_slide(0, game.view.goal_to_screen(to))
	_touch(0, false, game.view.goal_to_screen(to))


func test_only_the_finger_that_aims_shoots_and_a_cancelled_touch_does_not() -> void:
	game.demo = false
	game._cup_begin()
	game._cup_match()
	game._choose(game.s.available(0)[0])
	game._calm_until = 0
	var left: Vector2 = game.view.goal_to_screen(Vector2(-0.6, 0.4))
	var right: Vector2 = game.view.goal_to_screen(Vector2(0.6, 0.4))
	_touch(0, true, left)
	var aim: Vector2 = game._aim
	_touch(1, true, right)
	_slide(1, right + Vector2(5, 0))
	_touch(1, false, right)
	assert_eq(game._aim, aim, "a second finger moves nothing")
	assert_false(game.busy, "and its lift shoots nothing")
	_touch(0, false, left, true)
	assert_false(game.busy, "a touch Android takes away is no shot")
	assert_false(game.view.marker.visible)
	_touch(0, false, left)
	assert_false(game.busy, "nor is its late lift")
	_touch(1, true, left)
	_slide(1, right)
	_touch(1, false, right)
	assert_true(game.busy, "the next drag shoots, whichever finger")
	assert_gt((game._aim as Vector2).x, 0.0)
	game.demo = true


func test_only_the_stands_the_camera_sees_are_filled() -> void:
	assert_gt(game.view.fan_points.size(), 100)
	for at in game.view.fan_points:
		assert_gt(at.z, 0.0)


func test_giving_up_ends_the_tournament() -> void:
	game._cup_begin()
	game._cup_match()
	game.s.goals = [0, 3]
	for i in 3:
		game.s.kicks.append({"side": 0, "result": "miss"})
		game.s.kicks.append({"side": 1, "result": "goal"})
	game._finish()
	assert_eq(game.screen, "result")
	game._give_up()
	assert_null(game.p.run)
	assert_eq(game.screen, "home")


func test_two_players_pass_the_phone_behind_a_curtain() -> void:
	game._duo_begin("manu", "fabio")
	game._choose(game.s.available(0)[0])
	game._curtain(Vector2(0.6, 0.4))
	var curtain: Control = game.get_node("Curtain")
	assert_true(game.busy, "the shot is hidden and waits")
	var face := curtain.find_children("*", "Button", true, false)
	assert_eq(face.size(), 1)
	assert_string_contains(face[0].text, "LLOROSFABIO", "the keeper takes the phone")
	face[0].pressed.emit()
	await wait_seconds(0.3)
	assert_true(game._keeping, "now the keeper picks a side")
	game._pick_dive(Vector2(10, 300))
	await wait_seconds(2.0)
	assert_eq(game.s.kicks.size(), 1)
	assert_eq(game.s.kicks[0].side, 0, "the hidden shot is the one taken")


func test_back_after_the_deciding_kick_waits_for_the_end_screen() -> void:
	game._cup_begin()
	game._cup_match()
	for i in 3:
		game.s.kicks.append({"side": 0, "result": "goal"})
		game.s.kicks.append({"side": 1, "result": "miss"})
	game.s.goals = [3, 0]
	game.back.go_back()
	assert_null(game._asking, "no question over a decided shootout")
	assert_false(quit)


func test_a_long_sudden_death_keeps_the_scoreboard_on_screen() -> void:
	game._cup_begin()
	game._cup_match()
	for i in 20:
		game.s.kicks.append({"side": 0, "result": "goal"})
		game.s.kicks.append({"side": 1, "result": "goal"})
	game._scoreboard()
	var row: HBoxContainer = game._top.get_child(game._top.get_child_count() - 1)
	assert_eq(row.get_children().filter(func(c: Node) -> bool: return c is ColorRect).size(), game.DOTS)


func test_the_end_screen_keeps_the_final_score_and_follows_a_turn() -> void:
	game._cup_begin()
	game._cup_match()
	for i in 4:
		game.s.kicks.append({"side": 0, "result": "goal" if i < 1 else "miss"})
		game.s.kicks.append({"side": 1, "result": "goal"})
	game.s.goals = [1, 4]
	var rival: String = game.P.manager_name(game._seat_of(1)).to_upper()
	game._next()
	assert_eq(game.screen, "result")
	var card := func() -> String:
		var words := []
		for l in game.hud.get_node("Result").find_children("*", "Label", true, false):
			words.append(l.text)
		return " ".join(words)
	assert_string_contains(card.call(), "1 - 4 " + rival, "the card names the rival")
	var board := func() -> String:
		var words := []
		for l in game._top.find_children("*", "Label", true, false):
			if not l.is_queued_for_deletion() and not l.get_parent().is_queued_for_deletion():
				words.append(l.text)
		return " ".join(words)
	assert_string_contains(board.call(), "RUBENTODOONADA  1", "the scoreboard keeps the final score")
	assert_true(game._top.visible)
	_turn(SIDEWAYS)
	assert_eq(game.screen, "result")
	assert_string_contains(card.call(), "1 - 4 " + rival, "a turn keeps the rival's name")
	assert_false(game._top.visible, "sideways the card carries the score and hides the scoreboard")
	_turn(UPRIGHT)
	assert_true(game._top.visible)
	assert_string_contains(board.call(), "  4", "and after the turns it still shows it")
	assert_string_contains(card.call(), "1 - 4 " + rival)


func test_card_names_shrink_to_fit_instead_of_breaking() -> void:
	for c in Cards.CARDS:
		var size := UI.fit_size(c.name, 19, 114)
		assert_lte(UI.widest_word(c.name, size), 114.0, c.name)


## Every place a name is drawn, by face: the title face in capitals, the body face as stored.
func test_a_name_shows_in_capitals_in_the_title_face_and_as_stored_in_sentences() -> void:
	var made: Array[Control] = [UI.label("ExcelLucen", true, 20, Color.WHITE),
		UI.label("Juegas con ExcelLucen", false, 20, Color.WHITE),
		UI.button("ExcelLucen", Color.WHITE, func() -> void: pass, UI.BUTTON_MAIN),
		UI.button("ExcelLucen", Color.WHITE, func() -> void: pass)]
	assert_eq(made[0].text, "EXCELLUCEN", "cards, scoreboard, headings")
	assert_eq(made[1].text, "Juegas con ExcelLucen", "sentences")
	assert_eq(made[2].text, "EXCELLUCEN", "big buttons")
	assert_eq(made[3].text, "ExcelLucen", "small buttons")
	for c in made:
		c.free()


func test_the_scoreboard_shows_names_in_capitals() -> void:
	game._cup_begin()
	game._cup_match()
	var rival: String = game.P.manager_name(game.s.rival)
	var top := []
	for l in game._top.find_children("*", "Label", true, false):
		top.append(l.text)
	assert_has(top, "%s  0" % rival.to_upper(), "the scoreboard")
	assert_has(top, "RUBENTODOONADA  0")

func test_a_tournament_shootout_is_flagged_while_on_and_leaving_clears_it() -> void:
	game._cup_begin()
	game._cup_match()
	assert_true(game.p.run.playing, "saved as on when it starts")
	game._ask_to_leave()
	game._leave()
	assert_false(game.p.run.playing)
	assert_eq(game.p.run.tries, 1)


func test_the_deciding_kick_settles_the_result_before_the_end_screen() -> void:
	game._cup_begin()
	game._cup_match()
	for i in 5:
		game.s.kicks.append({"side": 0, "result": "goal"})
		game.s.kicks.append({"side": 1, "result": "miss"})
	game.s.goals = [5, 0]
	game._after_kick({"side": 1, "result": "miss", "why": ""})
	assert_eq(game.p.run.round, 1, "won and saved at the kick")
	assert_false(game.p.run.playing)
	game._finish()
	assert_eq(game.p.run.round, 1, "the end screen never counts it twice")
	assert_eq(game.screen, "result")


func test_a_try_spent_by_closing_the_app_is_explained_once() -> void:
	game._cup_begin()
	game.p.left_midway = true
	game._home()
	var says := func() -> bool:
		for l in _shown().find_children("*", "Label", true, false):
			if l.text == game.T.LEFT_MIDWAY:
				assert_eq(l.get_parent().name, "Notice", "on its own dark panel")
				return true
		return false
	assert_true(says.call(), "the home says why")
	assert_false(game.p.left_midway, "and only once")
	game._bracket()
	assert_true(says.call(), "the bracket too, beside the try count")
	game._home()
	assert_true(says.call(), "until the next shootout")
	_turn(SIDEWAYS)
	assert_true(says.call(), "a turn keeps it")
	_turn(UPRIGHT)
	game._cup_match()
	game._leave()
	assert_false(says.call(), "gone once a shootout has started")
	game._home()
	assert_false(says.call(), "and it stays gone")


func test_a_two_player_game_is_also_the_next_shootout_for_the_notice() -> void:
	game._cup_begin()
	game.p.left_midway = true
	game._home()
	assert_eq(game._notice, game.T.LEFT_MIDWAY)
	game._duo_begin("manu", "fabio")
	game._leave()
	assert_eq(game._notice, "", "gone after any shootout")
	for l in _shown().find_children("*", "Label", true, false):
		assert_ne(l.text, game.T.LEFT_MIDWAY)


func _words(root: Node, kind: String) -> Array:
	return root.find_children("*", kind, true, false).filter(func(c: Node) -> bool: return not c.is_queued_for_deletion()) \
		.map(func(c: Node) -> String: return c.text)


## A tournament shootout with nothing playing by itself, the run saved in the test's own file.
func _shootout() -> void:
	game.demo = false
	game._cup_begin()
	game._cup_match()


func test_the_strongest_shooter_is_chosen_already_and_another_tap_changes_it() -> void:
	_shootout()
	assert_eq(game.chosen, game.s.available(0)[0])
	assert_string_contains(game._help.text, game.T.SHOOT_HELP, "the first thing asked is the drag")
	game._choose(game.chosen)
	assert_eq(game.chosen, game.s.available(0)[0], "a tap on the chosen one changes nothing")
	game._choose(2)
	assert_eq(game.chosen, 2)
	game.demo = true


func test_the_circle_is_as_wide_as_the_chosen_shooter_s_shots_spread_and_the_ball_leaves_its_mark() -> void:
	_shootout()
	game._calm_until = 0
	var at: Vector2 = game.view.goal_to_screen(Vector2(0.5, 0.5))
	for i in game.s.lineups[0].size():
		game._choose(i)
		_touch(0, true, at)
		_slide(0, at)
		assert_true(game.view.marker.visible)
		assert_almost_eq(game.view.aim_radius, 2.0 * Shootout.scatter(game.s.lineups[0][i]), 0.0001)
		_touch(0, false, at, true)
	game._choose(1)
	_drag(Vector2.ZERO, Vector2(0.5, 0.5))
	assert_true(game.view.marker.visible, "it stays on during the kick")
	assert_null(game.view.landed_at)
	await wait_seconds(2.2)
	assert_eq(game.view.landed_at, game.s.kicks[0].at, "the mark is where the ball went, not where it was aimed")
	await wait_seconds(1.8)
	assert_false(game.view.marker.visible, "gone with the ball back on the spot")
	game.demo = true


func test_the_rival_waits_until_the_player_picks_a_side() -> void:
	_shootout()
	game._shoot(Vector2(0.5, 0.5))
	await wait_seconds(4.2)
	if game.s.kicks[0].result == "retake":
		game._shoot(Vector2(0.5, 0.5))
		await wait_seconds(4.2)
	var taken: int = game.s.kicks.size()
	assert_true(game._keeping)
	await wait_seconds(4.0)
	assert_eq(game.s.kicks.size(), taken, "no clock")
	game._pick_dive(Vector2(10, 300))
	assert_false(game._keeping, "picked once")
	assert_true(game.busy)
	await wait_seconds(2.0)
	assert_eq(game.s.kicks.size(), taken + 1)
	assert_eq(game.s.kicks[-1].dive, Shootout.LEFT)
	assert_false(game.view.marker.visible, "the rival's aim is not shown")
	game.demo = true


func test_the_pack_leads_straight_to_the_shootout() -> void:
	game._cup_begin()
	assert_eq(_shown().find_children("*", "ProgressBar", true, false).size(), 0)
	assert_false(_words(_shown(), "Label").has("POTENCIA"), "the bracket has no chart")
	game._pack()
	assert_true(_words(_shown(), "Label").has("POTENCIA"), "the pack does")
	game._pack_buttons[0].pressed.emit()
	for b in _shown().find_children("*", "Button", true, false):
		if b.text == "ME QUEDO ESTA":
			b.pressed.emit()
	await wait_seconds(1.1)
	assert_eq(game.screen, "shootout")
	assert_true(game.p.run.playing)


func test_the_marked_card_says_its_trick_and_every_manager_shows_theirs() -> void:
	game._cup_begin()
	game.p.run.offer = ["tanque", "ariete", Cup.BOOST_KEEPER]
	game._pack()
	var says: Label = _shown().find_child("Says", true, false)
	assert_eq(says.text, "")
	game._pack_buttons[0].pressed.emit()
	assert_eq(says.text, Cards.TRICKS.canon)
	game._pack_buttons[1].pressed.emit()
	assert_eq(says.text, "", "a card with no trick says nothing")
	game._pick_seat("¿QUIÉN ERES?", "", func(_seat: String) -> void: pass)
	var words := _words(_shown(), "Label")
	for seat in game.P.SEATS:
		assert_has(words, game.P.manager_name(seat))
		assert_has(words, game.T.TRICKS_SHORT[Cards.by_id(seat).trick], seat)
	for b in _shown().find_children("*", "Button", true, false):
		assert_eq(b.tooltip_text, "", "no phone shows a tooltip")


func test_the_shot_and_the_save_each_have_their_half_of_the_tip() -> void:
	for rival in Shootout.HABITS:
		var aim: Array = Shootout.HABITS[rival].aim
		var told: String = game.T.SHOTS_TIP.get(rival, "")
		if aim[0] != aim[2]:
			assert_string_contains(told, "izquierda" if aim[0] > aim[2] else "derecha", rival)
		assert_true(game.T.HABIT_TIP.has(rival))
		var dive: Array = Shootout.HABITS[rival].dive
		if dive[0] != dive[2]:
			assert_string_contains(game.T.DIVES_TIP.get(rival, game.T.HABIT_TIP[rival]), "izquierda" if dive[0] > dive[2] else "derecha", rival)
	_shootout()
	game.s.rival = "pablo"
	game._shooter = 1
	game._keep()
	assert_string_contains(game._help.text, "chuta casi siempre a la derecha")
	assert_string_contains(game._help.text, game.T.KEEP_HELP)
	game.demo = true


func test_a_trick_is_said_from_the_second_kick_on_or_once_tapped() -> void:
	_shootout()
	var ruben: int = game.s.lineups[0].map(func(e: Dictionary) -> String: return e.id).find("ruben")
	game._choose(ruben)
	assert_string_contains(game._help.text, Cards.TRICKS.todo_o_nada)
	assert_false(game._help.text.contains(game.T.SHOOT_HELP))
	game.demo = true


func test_a_goal_a_save_and_a_miss_sound_different() -> void:
	var heard := []
	game.view.sound.connect(func(name: String, pitch: float) -> void: heard.append([name, pitch]))
	for ended in ["goal", "save", "miss", "post"]:
		game.view._after({"result": ended, "ended": ended}, Vector3.ZERO, Vector3.ONE)
	assert_eq(heard.size(), 4)
	for i in 4:
		assert_eq(heard.count(heard[i]), 1)
	game.view.stop_kick()


func test_the_band_behind_the_scoreboard_is_there_in_every_shootout() -> void:
	_shootout()
	for retry in 2:
		game._cup_match()
		assert_false(game._band.is_queued_for_deletion())
		assert_eq(game._band.offset_bottom, 236.0, "retry %d" % retry)
		await wait_process_frames(2)
		assert_gt(game._band.size.y, 200.0)
	game._duo_begin("manu", "fabio")
	game._duo_match()
	assert_eq(game._band.offset_bottom, 236.0, "and in a rematch")
	game.demo = true


## Waits by the clock on the wall, the one the touches are timed with: a long frame moves the scene's
## own time ahead of it.
func _by_the_clock(milliseconds: int) -> void:
	var until := Time.get_ticks_msec() + milliseconds
	while Time.get_ticks_msec() < until:
		await get_tree().process_frame


func test_a_stray_tap_takes_no_shot() -> void:
	_shootout()
	var on_goal: Vector2 = game.view.goal_to_screen(Vector2(0.4, 0.4))
	_drag(Vector2.ZERO, Vector2(0.4, 0.4))
	assert_false(game.busy, "the second tap of a double one, as the turn starts")
	assert_false(game.view.marker.visible)
	game._calm_until = 0
	game._choose(0)
	var said: String = game._help.text
	for tap in 2:
		_touch(0, true, on_goal)
		_touch(0, false, on_goal)
		assert_false(game.busy, "a tap on the goal")
		assert_eq(game._help.text, said + "\n" + game.T.SHOOT_HELP, "it adds what to do, once, to what was there")
	_drag(Vector2(0, -0.6), Vector2(0.2, -0.5))
	assert_false(game.busy, "a drag that never reached the goal")
	_touch(0, true, on_goal)
	await _by_the_clock(350)
	_touch(0, false, on_goal)
	assert_true(game.busy, "a finger held on the goal and lifted shoots")
	game.demo = true


func test_a_touch_taken_away_picks_no_dive() -> void:
	_shootout()
	game._shooter = 1
	game._keep()
	await wait_seconds(0.3)
	var dive := func(pressed: bool, canceled := false) -> void:
		var event := InputEventScreenTouch.new()
		event.pressed = pressed
		event.canceled = canceled
		event.position = Vector2(10, 300)
		game._input(event)
	dive.call(false)
	assert_true(game._keeping, "a lift of a touch that began before")
	dive.call(true)
	assert_true(game._keeping, "nothing is picked until the lift")
	dive.call(false, true)
	assert_true(game._keeping, "taken away")
	dive.call(true)
	dive.call(false)
	assert_false(game._keeping, "lifted")
	game.demo = true


## The ball's places over a kick that ends as asked.
func _flight(ended: String, at: Vector2) -> Array:
	var path := []
	game.view.reset_ball()
	game.view.play_kick(Vector2(0.5, 0.5), Shootout.LEFT, func(_dive: int) -> Dictionary:
		return {"result": "retake", "ended": ended, "at": at})
	var over := [false]
	game.view.landed.connect(func(_result: String) -> void: over[0] = true, CONNECT_ONE_SHOT)
	while not over[0]:
		path.append(game.view.ball.position)
		await get_tree().process_frame
	return path


func test_the_ball_crosses_the_goal_s_face_where_the_kick_went_and_a_wide_one_stays_out() -> void:
	game.s = null
	for wide in [Vector2(1.2, 0.5), Vector2(-1.15, 0.2), Vector2(0.2, 1.35)]:
		var out: Vector3 = game.view.goal_point(wide)
		var beyond := 0
		for at: Vector3 in await _flight("miss", wide):
			if at.z < game.view.GOAL_Z:
				continue
			beyond += 1
			if absf(wide.x) > 1.0:
				assert_gt(absf(at.x), game.view.GOAL_HALF, "outside the post all the way")
			elif at.z < game.view.GOAL_Z + 1.5:
				assert_gt(at.y, game.view.GOAL_TOP, "over the bar")
		assert_gt(beyond, 3, "it goes on past the goal")
	for at: Vector3 in await _flight("save", Vector2(-0.6, 0.3)):
		assert_lte(at.z, game.view.GOAL_Z + 0.01, "a save repeated by the rules never goes through the keeper")


func test_a_repeated_kick_remembers_how_the_ball_ended() -> void:
	var s := Shootout.new([{"id": "lucen", "level": 1}], {"id": "candado", "level": 1}, [{"id": "ariete", "level": 1}], {"id": "pulpo", "level": 1}, "manu", 3)
	var k := s.kick(0, 0, Vector2(0.6, 0.15), Shootout.RIGHT)
	assert_eq([k.result, k.ended], ["retake", "save"])


func test_with_a_finger_under_the_goal_line_the_circle_stays_a_circle_on_the_ground() -> void:
	_shootout()
	game.view.show_aim(Vector2(0, -0.8), 0.185)
	var box: AABB = game.view.marker.mesh.get_aabb()
	assert_almost_eq(box.get_center().y, 0.0, 0.01)
	assert_gt(box.size.y, 2.0 * 0.37 * game.view.GOAL_TOP)
	game.demo = true


func test_the_lines_over_the_shootout_fit_the_band_whoever_plays() -> void:
	_shootout()
	for rival in Shootout.HABITS:
		game.s.rival = rival
		for trick in Cards.TRICKS:
			for tapped in [true, false]:
				game._say(game._shot_help({"trick": trick}, "", tapped))
				# Both ways round, and back: the phone turns with the lines on.
				for way in [SIDEWAYS, UPRIGHT]:
					_turn(way)
					await wait_process_frames(2)
					var about := "%s with %s at %s" % [rival, trick, way]
					assert_lte(game._help.offset_top + game._help.get_minimum_size().y, game._band.offset_bottom + 1.0, about)
					assert_string_contains(game._help.text, Cards.TRICKS[trick] if tapped else game.T.SHOOT_HELP)
					if way == SIDEWAYS:
						assert_true(game._help.text.begins_with(str(game._help_lines[0])), "there is width for the tip: " + about)
	game._duo_begin("manu", "fabio")
	assert_string_contains(game._help.text, "solo funciona contra la máquina")
	assert_string_contains(game._help.text, game.T.SHOOT_HELP, "two players are told both on the first kick")
	game.demo = true


func test_a_card_that_can_be_chosen_never_looks_like_a_spent_one() -> void:
	_shootout()
	game.s.used[0] = [4]
	game._show_hand()
	for i in 5:
		var card: Button = game._hand.get_child(i)
		assert_eq(card.disabled, i == 4)
		assert_eq(card.modulate.a < 0.5, i == 4, "only the spent one is faded")
	game.demo = true


func test_a_finger_down_as_the_turn_starts_aims_once_it_is_calm() -> void:
	_shootout()
	_touch(0, true, game.view.goal_to_screen(Vector2(0.4, 0.4)))
	assert_false(game.view.marker.visible)
	await _by_the_clock(500)
	assert_true(game.view.marker.visible, "it never lifted")
	_slide(0, game.view.goal_to_screen(Vector2(0.7, 0.5)))
	_touch(0, false, game.view.goal_to_screen(Vector2(0.7, 0.5)))
	assert_true(game.busy, "and its drag shoots")
	game.demo = true


func test_a_lift_lost_under_a_question_or_in_the_background_blocks_nothing() -> void:
	_shootout()
	game._shooter = 1
	game._keep()
	await wait_seconds(0.3)
	var touch := func(finger: int, pressed: bool) -> void:
		var event := InputEventScreenTouch.new()
		event.index = finger
		event.pressed = pressed
		event.position = Vector2(10, 300)
		game._input(event)
	touch.call(1, true)
	game._ask_to_leave()
	game._keep_playing()
	assert_eq(game._diving, -1)
	touch.call(1, true)
	game._notification(Node.NOTIFICATION_APPLICATION_PAUSED)
	touch.call(1, true)
	game._notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	touch.call(0, true)
	touch.call(0, false)
	assert_false(game._keeping, "the next tap dives")
	game.demo = true


func test_a_turn_on_the_result_brings_no_old_line_back() -> void:
	_shootout()
	_win_now()
	assert_eq(game.screen, "result")
	_turn(SIDEWAYS)
	await wait_process_frames(2)
	_turn(UPRIGHT)
	await wait_process_frames(2)
	assert_eq(game._help.text, "")
	game.demo = true
