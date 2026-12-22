extends GutTest
## The pull-back through the game's own input handler, and the cards a player can leave or paste
## their way out of.

const Main := preload("res://main.tscn")
const FROM := Vector2(300, 500)

var game: Node3D


func before_each() -> void:
	LilloSettings.redirect = "user://test-input-settings.cfg"
	DirAccess.remove_absolute(LilloSettings.redirect)
	game = Main.instantiate()
	add_child_autofree(game)
	game.mode = "course"
	game._play(MinigolfCourses.hole(0, 1))


func after_each() -> void:
	for i in 2:
		await get_tree().process_frame
	DirAccess.remove_absolute(LilloSettings.redirect)
	LilloSettings.redirect = ""


func _touch(pressed: bool, at: Vector2, canceled := false) -> void:
	var event := InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_LEFT
	event.pressed = pressed
	event.position = at
	event.canceled = canceled
	game._unhandled_input(event)


func _drag(to: Vector2) -> void:
	var event := InputEventMouseMotion.new()
	event.position = to
	game._unhandled_input(event)


func test_a_pull_back_and_a_release_putt_the_ball() -> void:
	_touch(true, FROM)
	_drag(FROM + Vector2(0, 200))
	assert_true(game.aiming)
	_touch(false, FROM + Vector2(0, 200))
	assert_eq(game.sim.strokes, 1)
	assert_false(game.aiming)


func test_a_pull_back_brought_home_is_no_shot() -> void:
	_touch(true, FROM)
	_drag(FROM + Vector2(0, 200))
	_drag(FROM)
	_touch(false, FROM)
	assert_eq(game.sim.strokes, 0)


func test_a_touch_android_takes_away_is_no_shot() -> void:
	_touch(true, FROM)
	_drag(FROM + Vector2(0, 200))
	_touch(false, FROM + Vector2(0, 200), true)
	assert_eq(game.sim.strokes, 0)
	assert_false(game.aiming, "the aim is dropped")
	assert_false(game.pressed)
	assert_false(game.ball_view._dots[0].visible)
	_touch(true, FROM)
	_drag(FROM + Vector2(0, 200))
	_touch(false, FROM + Vector2(0, 200))
	assert_eq(game.sim.strokes, 1, "and the next pull-back putts")


func test_a_release_once_the_ball_is_no_longer_ready_is_no_shot() -> void:
	_touch(true, FROM)
	_drag(FROM + Vector2(0, 200))
	game.sim.shoot(0.0, 0.5)
	_touch(false, FROM + Vector2(0, 200))
	assert_eq(game.sim.strokes, 1, "only the stroke that set it rolling")


func test_the_camera_turns_again_once_the_ball_lies_elsewhere() -> void:
	var rig: MinigolfCameraRig = game.camera
	var ball: Vector3 = game.sim.position
	rig.follow(ball, 0.1, false, true)
	assert_eq(rig._turned_for, ball)
	rig._goal_yaw = 1.0
	rig.follow(ball, 0.1, false, true)
	assert_eq(rig._goal_yaw, 1.0, "the same lie is not searched again")
	rig.follow(ball + Vector3(0, 0, -0.5), 0.1, false, true)
	assert_ne(rig._goal_yaw, 1.0)


func test_the_name_card_goes_back_where_it_was_asked_and_forgets_what_it_was_for() -> void:
	game.ui.show_hole_result(300, 2, game.hole.medals, false, true, true)
	game._send_challenge()
	assert_eq(game.ui.current, "profile", "a challenge needs a name")
	game.ui.profile_closed.emit()
	assert_eq(game.ui.current, "hole_result", "back to the card it was sent from")
	assert_eq(game._after_profile, "")
	game._send_challenge()
	game._show_menu()
	assert_eq(game._after_profile, "", "Android's back forgets it too: a later save sends nothing")
	game._toggle("profile")
	game.ui.profile_closed.emit()
	assert_eq(game.ui.current, "settings")


func test_a_message_with_a_challenge_still_adds_the_day_results_in_it() -> void:
	var today: int = game.today
	var on := MinigolfCourses.by_id("meadow-2")
	var played := MinigolfDemo.play(on, on.solution, 60)
	var challenge := MinigolfShareCode.encode({"day": today, "id": 7, "name": "Paco", "avatar": 2, "ball": 3,
		"kind": MinigolfShareCode.KIND_CHALLENGE,
		"holes": [{"hole": on.id, "ticks": played.ticks, "strokes": played.strokes, "ghost": played.ghost}]})
	game._take_codes("\n".join([MinigolfDemo.friend_code(0, today, game.twist), challenge, MinigolfDemo.friend_code(1, today, game.twist)]), false)
	assert_eq(MinigolfProgress.table(today).size(), 2, "the results before and after it")
	assert_eq(game.ui.current, "challenge_intro")
	assert_eq(game.challenge.name, "Paco")
