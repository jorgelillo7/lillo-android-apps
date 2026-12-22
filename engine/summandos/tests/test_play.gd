extends GutTest
## The game itself in play: what it draws once a run is over, a huge squad, the thinking pause and
## the steering through its own input handler, a level tapped before it is made, and the settings
## card sideways.

const Main := preload("res://main.tscn")

var game: Node3D


func before_each() -> void:
	LilloSettings.redirect = "user://test-play-settings.cfg"
	DirAccess.remove_absolute(LilloSettings.redirect)
	game = Main.instantiate()
	add_child_autofree(game)


func after_each() -> void:
	for i in 2:
		await get_tree().process_frame
	DirAccess.remove_absolute(LilloSettings.redirect)
	LilloSettings.redirect = ""


func test_a_run_that_is_over_fires_no_more() -> void:
	game.difficulty = SummandosLevel.Mode.EXPERT
	game._start("play", 1)
	var run: SummandosRun = game.run
	run.waves[0].z = run.z + 5.0
	assert_true(run.shooting(), "a wave in range")
	game.world.draw_run(run, 0.0)
	assert_gt(game.world.bullets.size(), 0)
	game.world.bullets.clear()
	game.world.bullet_ends.clear()
	game.world.bullet_drift.clear()
	# Legend's wrong gate: lost with the squad whole and the wave still there.
	run.state = SummandosRun.State.LOST
	assert_false(run.target().is_empty())
	assert_gt(run.soldiers, 0)
	assert_false(run.shooting())
	game.world.draw_run(run, 0.0)
	assert_eq(game.world.bullets.size(), 0)


func test_a_squad_of_thousands_places_only_the_soldiers_it_draws() -> void:
	game._start("play", 1)
	game.run.soldiers = 56560
	game.world.draw_run(game.run, 1.0)
	var drawn := 0
	for view in game.world.soldiers_view.poses():
		drawn += view.multimesh.visible_instance_count
	assert_eq(drawn, SummandosWorld.SOLDIER_CAPACITY)
	assert_eq(game.world.count_label.text, "56560", "the count is the real one")
	for count in game.world.formation_cache:
		assert_lte(count, SummandosWorld.SOLDIER_CAPACITY)
	# The block is the one drawn before: every full row stands where it stood.
	var width := SummandosWorld.TRACK_WIDTH - 1.0
	var few := LilloFormation.offsets(SummandosWorld.SOLDIER_CAPACITY, SummandosWorld.SPACING, width)
	var many := LilloFormation.offsets(56560, SummandosWorld.SPACING, width)
	var columns := int(width / SummandosWorld.SPACING)
	@warning_ignore("integer_division")
	var full := few.size() / columns * columns
	assert_eq(few.slice(0, full), many.slice(0, full))


func _touch(pressed: bool, canceled := false) -> void:
	var event := InputEventScreenTouch.new()
	event.pressed = pressed
	event.canceled = canceled
	game._unhandled_input(event)


func test_a_lift_ends_the_thinking_pause_and_a_cancelled_touch_does_not() -> void:
	game._start("play", 1)
	game.run.thinking = 4.0
	_touch(true)
	assert_eq(game.run.thinking, 4.0)
	_touch(false, true)
	assert_eq(game.run.thinking, 4.0, "Android took the touch away: still thinking")
	assert_false(game.dragging)
	_touch(true)
	_touch(false)
	assert_eq(game.run.thinking, 0.0)


func test_any_finger_steers_the_squad() -> void:
	game._start("play", 1)
	for finger in 2:
		game.target_x = 0.0
		var drag := InputEventScreenDrag.new()
		drag.index = finger
		drag.relative = Vector2(40, 0)
		game._unhandled_input(drag)
		assert_gt(game.target_x, 0.0, "finger %d" % finger)


func test_a_level_tapped_before_it_is_made_starts_once_it_is() -> void:
	game._open_levels(SummandosLevel.Mode.NORMAL)
	assert_false(game.levels.ready(SummandosLevel.Mode.NORMAL, 9))
	game.ui.level_picked.emit(9)
	assert_null(game.run, "the tap does not wait for it")
	assert_eq(game.waiting_level, 9)
	await wait_until(func() -> bool: return game.run != null, 20.0)
	assert_not_null(game.run)
	assert_eq(game.level_number, 9)
	game._open_levels(-1)
	game.ui.level_picked.emit(9)
	assert_not_null(game.run, "one made already starts at once")


func test_only_the_level_tapped_last_beats() -> void:
	game._open_levels(SummandosLevel.Mode.NORMAL)
	await wait_process_frames(2)
	var tiles: Dictionary = game.ui._tiles
	var pulse: Tween = tiles[1].get_meta("beat")
	assert_true(pulse.is_valid(), "the next one to play pulses")
	game.ui.show_waiting(9)
	var first: Tween = tiles[9].get_meta("beat")
	game.ui.show_waiting(9)
	assert_false(first.is_valid(), "a second tap replaces the beat")
	tiles[9].scale = Vector2.ONE * 0.95
	game.ui.show_waiting(1)
	assert_false(tiles[9].has_meta("beat"))
	assert_eq(tiles[9].scale, Vector2.ONE, "the one before is still and at its size")
	assert_false(pulse.is_valid(), "one beat on the next to play too")
	var waiting: Tween = tiles[1].get_meta("beat")
	game.ui.show_waiting(10)
	assert_false(waiting.is_valid())
	assert_true((tiles[1].get_meta("beat") as Tween).is_valid(), "and it pulses again afterwards")
	assert_true(tiles[10].has_meta("beat"))


func test_leaving_the_map_drops_the_level_waited_for() -> void:
	game._open_levels(SummandosLevel.Mode.NORMAL)
	game.ui.level_picked.emit(8)
	game._show_menu()
	await wait_until(func() -> bool: return game.levels.ready(SummandosLevel.Mode.NORMAL, 8), 20.0)
	await wait_process_frames(2)
	assert_null(game.run)
	assert_true(game.ui.menu.visible)


func test_the_settings_card_fits_with_room_both_ways_round() -> void:
	for size in [Vector2i(720, 1280), Vector2i(1280, 720), Vector2i(1600, 720), Vector2i(800, 720)]:
		var port := SubViewport.new()
		port.size = size
		add_child_autofree(port)
		var shown := Main.instantiate()
		port.add_child(shown)
		shown.ui.show_screen("settings")
		await wait_process_frames(3)
		var card: Control = shown.ui.settings.find_children("*", "PanelContainer", true, false)[0]
		var need := card.get_combined_minimum_size()
		assert_lte(need.y, size.y - 160.0, "%s: %d tall" % [size, need.y])
		assert_lte(need.x, size.x - 32.0, "%s: %d wide" % [size, need.x])
