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
	for i in 2:
		await get_tree().process_frame
	DirAccess.remove_absolute(LilloSettings.redirect)
	LilloSettings.redirect = ""


func _back() -> void:
	game.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)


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
