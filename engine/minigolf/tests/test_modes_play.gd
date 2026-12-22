extends GutTest
## Normal and Hole in one played through the game itself: a putt that stops short or falls off ends
## a Hole in one run, no second putt is allowed, and Normal's sixth stroke ends the hole at 7 and the
## round carries on from the next hole.

const Main := preload("res://main.tscn")

var game: Node3D


func before_each() -> void:
	LilloSettings.redirect = "user://test-modes-play-settings.cfg"
	DirAccess.remove_absolute(LilloSettings.redirect)
	game = Main.instantiate()
	add_child_autofree(game)


func after_each() -> void:
	for i in 2:
		await get_tree().process_frame
	DirAccess.remove_absolute(LilloSettings.redirect)
	LilloSettings.redirect = ""


## Steps the hole as the physics frames would until play stops or the ball rests, at most `limit`.
func _play_out(limit := 60 * 30) -> void:
	for i in limit:
		if not game.playing or (game.sim.at_rest and game.sim.strokes > 0 and game.sim.ready()):
			return
		game._physics_process(1.0 / 60.0)


## Lets the beat between the ball stopping and the card run out.
func _beat() -> void:
	await get_tree().create_timer(1.1).timeout


func test_a_hole_in_one_putt_that_stops_short_ends_the_run() -> void:
	game._start_ace()
	assert_eq(game.ui.current, "hud")
	assert_true(game._can_shoot())
	game.sim.shoot(0.0, MinigolfSim.MIN_POWER)
	for i in 60 * 10:
		if not game.playing:
			break
		game._physics_process(1.0 / 60.0)
		if game.playing and game.sim.strokes == 1:
			assert_false(game._can_shoot(), "no second putt")
	assert_false(game.playing, "play stops when the ball rests outside the cup")
	await _beat()
	assert_eq(game.ui.current, "ace_result")
	assert_true(game.ace.over)
	assert_eq(game.ace.holed, 0)


func test_a_hole_in_one_putt_off_the_island_ends_the_run() -> void:
	game._start_ace()
	game._play(MinigolfCourses.by_id("coast-2"))
	var hole: MinigolfHole = game.hole
	# On the boardwalk, which has no rail, putting sideways.
	game.sim.position = hole.to_world(Vector2(1.5, 2.5)) + Vector3(0, MinigolfSim.RADIUS, 0)
	game.sim.last_rest = game.sim.position
	game.sim.shoot(0.0, 0.6)
	for i in 60 * 10:
		if not game.playing:
			break
		game._physics_process(1.0 / 60.0)
	assert_eq(game.sim.falls, 1)
	assert_false(game.playing)
	await _beat()
	assert_eq(game.ui.current, "ace_result")
	assert_true(game.ace.over)


## Putts coast-3 so the ball rolls back off the ramp and is held at the boost strip under it, and
## plays on until the hole ends.
func _putt_onto_the_seam() -> void:
	game.sim.shoot(264.0, 0.55)
	for i in 60 * 20:
		if not game.playing:
			return
		game._physics_process(1.0 / 60.0)


func test_a_hole_in_one_putt_held_between_a_ramp_and_a_boost_strip_ends_the_run() -> void:
	game._start_ace()
	game._play(MinigolfCourses.by_id("coast-3"))
	_putt_onto_the_seam()
	assert_false(game.playing, "the run does not wait for a rest that never comes")
	await _beat()
	assert_eq(game.ui.current, "ace_result")
	assert_true(game.ace.over)


func test_a_last_stroke_held_between_a_ramp_and_a_boost_strip_ends_the_hole() -> void:
	game._start_normal()
	game._play(MinigolfCourses.by_id("coast-3"))
	game.sim.strokes = MinigolfCourses.MAX_STROKES - 1
	_putt_onto_the_seam()
	assert_false(game.playing)
	assert_eq(game.normal.scores, [7])


func test_normal_ends_a_hole_at_seven_after_six_strokes_and_carries_on() -> void:
	game._start_normal()
	assert_eq(game.hole.id, "meadow-1")
	for stroke in MinigolfCourses.MAX_STROKES:
		assert_true(game._can_shoot(), "stroke %d" % (stroke + 1))
		game.sim.shoot(90.0, MinigolfSim.MIN_POWER)
		_play_out()
	assert_false(game._can_shoot(), "no seventh stroke")
	for i in 60:
		if not game.playing:
			break
		game._physics_process(1.0 / 60.0)
	assert_false(game.playing)
	await _beat()
	assert_eq(game.ui.current, "normal_hole")
	assert_eq(game.normal.scores, [7])
	assert_eq(MinigolfProgress.normal_round().scores, [7], "kept as it was played")
	game._show_menu()
	game._start_normal()
	assert_eq(game.hole.id, "meadow-2", "the round carries on from the next hole")


## Plays the hole's reference shots until it is holed, as autoplay does.
func _hole_it() -> void:
	game.autoplay = true
	for i in 60 * 30:
		if not game.playing:
			break
		game._physics_process(1.0 / 60.0)
	game.autoplay = false


func test_a_hole_made_in_one_is_kept_as_the_best_run_even_if_the_player_leaves() -> void:
	game._start_ace()
	_hole_it()
	assert_eq(game.ace.holed, 1)
	game._show_menu()
	assert_eq(MinigolfProgress.ace_best(), 1, "leaving before the card keeps the run")
	game._start_ace()
	assert_eq(game.ace_best_before, 1)


func test_leaving_a_normal_hole_keeps_its_strokes_its_ball_and_its_score() -> void:
	game._start_normal()
	game.sim.shoot(90.0, MinigolfSim.MIN_POWER)
	game._stroke_taken()
	_play_out()
	var rested: Vector3 = game.sim.position
	assert_ne(rested, game.hole.to_world(game.hole.tee) + Vector3(0, MinigolfSim.RADIUS, 0))
	game._show_menu()
	game._pick_normal()
	assert_eq(game.ui.current, "normal_start", "a round under way asks to carry on or start again")
	game._start_normal()
	assert_eq(game.hole.id, "meadow-1")
	assert_eq(game.sim.strokes, 1, "the stroke played before leaving still counts")
	assert_almost_eq(game.sim.position, rested, Vector3.ONE * 0.001, "and the ball is where it stopped")
	game.sim.strokes = 0
	_hole_it()
	game._show_menu()
	assert_eq(MinigolfProgress.normal_round().scores.size(), 1, "a hole holed and left before its card is kept")
	assert_eq(MinigolfProgress.normal_strokes(), 0)
	game._new_normal()
	assert_eq(game.hole.id, "meadow-1", "a new round starts on the first hole")
	assert_eq(MinigolfProgress.normal_round().index(), 0)


func test_a_course_hole_left_before_its_card_keeps_its_time_and_its_news() -> void:
	game.mode = "course"
	game._play(MinigolfCourses.hole(0, 1))
	_hole_it()
	var ticks: int = game.sim.clock()
	game._show_map(0)
	assert_eq(MinigolfProgress.best("meadow-1"), ticks, "kept as the ball drops")
	assert_true(MinigolfProgress.hole_open(0, 2), "and the next hole is open")
	assert_false(game._round_stats.is_empty(), "what it unlocked is still to be told")
	game._show_menu()
	assert_true(game._round_stats.is_empty(), "told on the menu")


func test_against_the_clock_the_best_run_races_along() -> void:
	game.mode = "course"
	game._play(MinigolfCourses.hole(0, 1))
	assert_eq(game.ball_view._ghosts.size(), 0, "no run yet")
	_hole_it()
	game._play(MinigolfCourses.hole(0, 1))
	assert_eq(game.ball_view._ghosts.size(), 1)
	assert_eq(game.ball_view._ghosts[0].label.text, game.texts.best_ghost)
	game._start_normal()
	assert_eq(game.ball_view._ghosts.size(), 0, "only against the clock")


func test_a_fall_puts_the_player_two_seconds_behind_the_best_run() -> void:
	game.mode = "course"
	game._play(MinigolfCourses.by_id("coast-2"))
	var ghost := MinigolfGhost.new()
	for i in 200:
		ghost.record(Vector3(i * 0.1, 0.2, 1.0))
	game.ball_view.set_ghosts([{"name": "x", "ball": 0, "ghost": ghost}], MinigolfUi.FONT)
	game.sim.position = game.hole.to_world(Vector2(1.5, 2.5)) + Vector3(0, MinigolfSim.RADIUS, 0)
	game.sim.last_rest = game.sim.position
	game.sim.shoot(0.0, 0.6)
	for i in 60 * 10:
		game._physics_process(1.0 / 60.0)
		if game.sim.falls > 0:
			break
	assert_eq(game.sim.clock(), game.sim.elapsed() + MinigolfSim.PENALTY_TICKS)
	assert_almost_eq(game.ball_view._ghosts[0].node.position, ghost.at(game.sim.clock()), Vector3.ONE * 0.001)


func test_a_course_hole_shows_its_card_with_the_new_best() -> void:
	game.mode = "course"
	game._play(MinigolfCourses.hole(0, 1))
	_hole_it()
	assert_true(game.new_best)
	await _beat()
	assert_eq(game.ui.current, "hole_result")
	assert_true(game._round_stats.is_empty())


func _button_named(root: Node, text: String) -> Button:
	for b in root.find_children("*", "Button", true, false):
		if (b as Button).text == text:
			return b
	return null


func test_local_play_without_the_clock_counts_strokes() -> void:
	game._show_party()
	var screen: Control = game.ui.screens["party"]
	var switch: Button = screen.find_child("ClockSwitch", true, false)
	assert_eq(switch.text, game.texts.party_clock_on, "the clock is on at first")
	switch.pressed.emit()
	assert_eq(switch.text, game.texts.party_clock_off)
	_button_named(screen, game.texts.course_round % MinigolfCourses.course_name(0, game.texts.language)).pressed.emit()
	assert_true(game.party.strokes_only, "the switch reaches the party")
	assert_true(LilloSettings.read("party_strokes", false), "and is remembered")
	game._play(MinigolfCourses.by_id(game.party.current_hole()))
	assert_false(game._clocked())
	assert_false(game.ui.clock_plate_node.get_parent().visible, "no clock on the HUD")
	for stroke in MinigolfCourses.MAX_STROKES:
		game.sim.shoot(90.0, MinigolfSim.MIN_POWER)
		_play_out()
	assert_false(game._can_shoot(), "the same limit as Normal")
	await _beat()
	assert_eq(game.ui.current, "party_turn")
	assert_eq(game.party.results[0][0].strokes, 7)


func test_a_normal_hole_left_after_its_sixth_stroke_ends_at_seven_on_return() -> void:
	game._start_normal()
	MinigolfProgress.keep_normal_strokes(MinigolfCourses.MAX_STROKES)
	game._show_menu()
	game._start_normal()
	assert_false(game.playing, "no stroke is left on that hole")
	await _beat()
	assert_eq(game.ui.current, "normal_hole")
	assert_eq(game.normal.scores, [7])
	assert_eq(MinigolfProgress.normal_strokes(), 0)


func test_a_normal_hole_left_while_the_ball_rolls_comes_back_where_it_was_putted() -> void:
	game._start_normal()
	var tee: Vector3 = game.sim.position
	game.sim.shoot(90.0, 0.5)
	game._stroke_taken()
	for i in 10:
		game._physics_process(1.0 / 60.0)
	game._show_menu()
	game._start_normal()
	assert_eq(game.sim.strokes, 1)
	assert_almost_eq(game.sim.position, tee, Vector3.ONE * 0.001)
