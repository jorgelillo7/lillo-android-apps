extends GutTest
## The screens: where the Android back gesture leads from each one, and a turn of the phone.

const Penalties := preload("res://penalties.tscn")
const Cup := preload("res://game/cup.gd")
const UI := preload("res://view/ui.gd")
const UPRIGHT := Vector2(720, 1280)
const SIDEWAYS := Vector2(1280, 720)

var game: Control
var quit := false


func before_each() -> void:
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
	assert_true(_shown() is VBoxContainer, "upright the home is a column")
	_turn(SIDEWAYS)
	assert_eq(game.screen, "home")
	assert_true(_shown() is HBoxContainer, "sideways it is title left, buttons right")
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
	assert_string_starts_with(game._status(), "Juegas con rubenTodoONada", "the run keeps its manager")
	assert_string_contains(game._status(), "Desde el próximo torneo, Nostrajavi")
	game.p.run = null
	assert_eq(game._status(), "Juegas con Nostrajavi")


func test_two_players_are_told_a_trick_only_works_against_the_ai() -> void:
	game._duo_begin("manu", "fabio")
	var lineup: Array = game.s.lineups[0]
	var at := lineup.map(func(e: Dictionary) -> String: return e.id).find("manu")
	assert_gt(at, -1, "ManuPodcast's audio is in his own hand")
	game._choose(at)
	assert_string_contains(game._help.text, "solo funciona contra la máquina")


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
	game._next()
	assert_eq(game.screen, "result")
	var board := func() -> String:
		var words := []
		for l in game._top.find_children("*", "Label", true, false):
			if not l.is_queued_for_deletion() and not l.get_parent().is_queued_for_deletion():
				words.append(l.text)
		return " ".join(words)
	assert_string_contains(board.call(), "rubenTodoONada  1", "the scoreboard keeps the final score")
	assert_true(game._top.visible)
	_turn(SIDEWAYS)
	assert_eq(game.screen, "result")
	assert_false(game._top.visible, "sideways the card carries the score and hides the scoreboard")
	_turn(UPRIGHT)
	assert_true(game._top.visible)
	assert_string_contains(board.call(), "  4", "and after the turns it still shows it")


func test_card_names_shrink_to_fit_instead_of_breaking() -> void:
	for name in ["rubenTodoONada", "ManuPodcast", "El Suplente"]:
		var size := UI.fit_size(name, 19, 114)
		assert_lte(UI.TITLE_FONT.get_string_size(name, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x + 8, 114.0, name)
