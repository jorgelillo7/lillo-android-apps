extends GutTest
## Where the Android back button leads from each screen, through the game's own `back` ladder.

const Main := preload("res://main.tscn")

var game: Node3D
var quit := false


func before_each() -> void:
	LilloSettings.redirect = "user://test-back-settings.cfg"
	DirAccess.remove_absolute(LilloSettings.redirect)
	quit = false
	game = Main.instantiate()
	add_child_autofree(game)
	game.back.on_first_screen = func() -> void: quit = true


func after_each() -> void:
	get_tree().paused = false
	for i in 2:
		await get_tree().process_frame
	DirAccess.remove_absolute(LilloSettings.redirect)
	LilloSettings.redirect = ""


func _back() -> void:
	game.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)


func _press(text: String) -> void:
	for b in game.ui.screens["leave"].find_children("*", "Button", true, false):
		if b.text == text:
			b.pressed.emit()
			return
	fail_test("no button " + text)


## Nothing here waits a frame while the question is up: the paused tree would stop GUT with it.
func test_leaving_local_play_or_todays_round_asks_once_something_is_played() -> void:
	game._start_party(["Lola", "Paco"], false)
	_back()
	assert_eq(game.ui.current, "menu", "nothing played, nothing to lose")
	game._start_party(["Lola", "Paco"], false)
	game.party.record(300, 2)
	game.ui.show_party_turn(game.party)
	_back()
	assert_eq(game.ui.current, "leave", "a scorecard would be lost")
	assert_true(get_tree().paused)
	_back()
	assert_eq(game.ui.current, "party_turn", "back again carries on")
	assert_false(get_tree().paused)
	game._play(MinigolfCourses.by_id(game.party.current_hole()))
	game.ui.hud_back.pressed.emit()
	assert_eq(game.ui.current, "leave", "the arrow on the hole asks too")
	_press(game.texts.keep_playing)
	assert_eq(game.ui.current, "hud")
	assert_true(game.playing, "the hole goes on where it was")
	_back()
	_press(game.texts.leave)
	assert_eq(game.ui.current, "menu")
	assert_false(get_tree().paused)
	game._begin_daily(false)
	_back()
	assert_eq(game.ui.current, "menu", "today's round before its first putt")
	game._begin_daily(false)
	game.sim.shoot(90.0, 0.1)
	_back()
	assert_eq(game.ui.current, "leave", "today's round would start over")
	assert_true(game._busy(), "a link still waits under the question")
	_press(game.texts.leave)
	assert_eq(game.ui.current, "menu")


func test_leaving_hole_in_one_asks_once_a_hole_is_made() -> void:
	game._start_ace()
	game.sim.shoot(90.0, 0.1)
	_back()
	assert_eq(game.ui.current, "menu", "no hole made yet, nothing to lose")
	game._start_ace()
	game.ace.record(true)
	game.ui.show_ace_result(game.ace, 1, false)
	game.ui.menu_picked.emit()
	assert_eq(game.ui.current, "leave", "the card's Menu asks too")
	_press(game.texts.keep_playing)
	assert_eq(game.ui.current, "ace_result")
	game._play(game.ace.current_hole())
	_back()
	assert_eq(game.ui.current, "leave")
	_press(game.texts.leave)
	assert_eq(game.ui.current, "menu")
	game._start_ace()
	game.ace.record(true)
	game.ace.record(false)
	game.ui.show_ace_result(game.ace, 1, false)
	_back()
	assert_eq(game.ui.current, "menu", "a run that is over is left at once")


func test_a_finished_local_game_is_left_at_once() -> void:
	game._start_party(["Lola", "Paco"], false)
	while not game.party.finished():
		game.party.record(300, 2)
	game.ui.show_party_turn(game.party)
	_back()
	assert_eq(game.ui.current, "menu")


func test_back_on_the_menu_leaves_the_game() -> void:
	game._show_menu()
	_back()
	assert_true(quit)


func test_back_from_a_hole_of_a_course_goes_to_its_map_and_from_the_map_to_the_courses() -> void:
	game.mode = "course"
	game._show_map(1)
	game._play(MinigolfCourses.hole(1, 1))
	assert_eq(game.ui.current, "hud")
	_back()
	assert_eq(game.ui.current, "map", "back on a course's hole shows its map")
	_back()
	assert_eq(game.ui.current, "courses", "back on the map shows the courses")
	assert_false(quit)


func test_back_from_the_courses_a_daily_hole_and_other_screens_goes_to_the_menu() -> void:
	game._show_courses()
	_back()
	assert_eq(game.ui.current, "menu", "from the courses")
	game._start_normal()
	assert_eq(game.ui.current, "hud")
	_back()
	assert_eq(game.ui.current, "menu", "from a hole of Normal")
	game._start_ace()
	_back()
	assert_eq(game.ui.current, "menu", "from a hole of Hole in one")
	game.mode = "daily"
	game._play(MinigolfCourses.hole(0, 1))
	assert_eq(game.ui.current, "hud")
	_back()
	assert_eq(game.ui.current, "menu", "from a hole outside a course")
	game.ui.show_screen("settings")
	_back()
	assert_eq(game.ui.current, "menu", "from Settings")
	assert_false(quit)
