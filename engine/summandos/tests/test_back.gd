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
	# The boss portrait and the About card lay out over the next frames, with the game still there.
	for i in 2:
		await get_tree().process_frame
	DirAccess.remove_absolute(LilloSettings.redirect)
	LilloSettings.redirect = ""


func _back() -> void:
	game.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)


func test_back_on_the_menu_leaves_the_game() -> void:
	assert_true(game.ui.menu.visible)
	_back()
	assert_true(quit)


func test_back_on_about_and_the_colours_goes_to_settings() -> void:
	for screen in ["about", "colours"]:
		game.ui.show_screen(screen)
		_back()
		assert_true(game.ui.settings.visible, "back on %s shows Settings" % screen)
	assert_false(quit)


func test_back_on_settings_how_to_play_and_the_level_map_goes_to_the_menu() -> void:
	game.ui.show_screen("settings")
	_back()
	assert_true(game.ui.menu.visible, "from Settings")
	game.ui.show_screen("help")
	_back()
	assert_true(game.ui.menu.visible, "from How to play")
	game._open_levels(-1)
	assert_true(game.ui.level_map.visible)
	_back()
	assert_true(game.ui.menu.visible, "from the level map")
	assert_false(quit)


## Pausing stops the scene tree, GUT's runner with it: nothing here waits a frame while paused.
func test_back_pauses_a_run_and_on_the_pause_card_carries_on() -> void:
	game._start("play", 1)
	_back()
	assert_true(get_tree().paused, "back during a run pauses it")
	assert_true(game.ui.paused_card.visible)
	_back()
	assert_false(get_tree().paused, "back on the pause card carries on")
	assert_true(game.ui.pause_button.visible)
	assert_eq(game.run.state, SummandosRun.State.RUNNING)
	assert_false(quit)


func test_back_after_a_rank_level_goes_to_the_level_map() -> void:
	game._start("play", 1)
	game.run.state = SummandosRun.State.LOST
	game._finish()
	assert_true(game.ui.result.visible)
	_back()
	assert_null(game.run)
	assert_true(game.ui.level_map.visible)
	assert_false(quit)


func test_back_after_an_endless_or_daily_level_goes_to_the_menu() -> void:
	for start in [game._start_endless.bind(1), game._start_daily]:
		start.call()
		game.run.state = SummandosRun.State.LOST
		game._finish()
		assert_true(game.ui.result.visible)
		_back()
		assert_null(game.run)
		assert_true(game.ui.menu.visible)
	assert_false(quit)
