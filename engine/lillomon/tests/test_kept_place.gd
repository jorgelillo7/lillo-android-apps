extends GutTest
## The world behind the title screen stands still, and a game reopens where it was left.

var SAVE := "user://kept-place-settings-%d.cfg" % OS.get_process_id()
var game: Node


func before_each() -> void:
	LilloSettings.redirect = SAVE
	LilloSettings.wipe(SAVE)
	game = load("res://main.tscn").instantiate()
	game.texts = LillomonTexts.for_language("es")
	add_child_autofree(game)
	game.battle_view.pause = 0.01
	await get_tree().process_frame


func after_each() -> void:
	LilloSettings.wipe(SAVE)
	LilloSettings.redirect = ""


func test_nobody_walks_under_the_title() -> void:
	game.save.party = [LillomonMonster.new("ciguin", 30)]
	game.save.flags["rival"] = true
	game.save.map = "humedal"
	game.save.at = Vector2i(10, 2)
	game._keep()
	game._open_slot(0)
	await get_tree().process_frame
	assert_false(game.screens.visible, "the game goes on, on the map")
	# A thumb on the pad, pointing somewhere the player can go.
	var way := Vector2i.ZERO
	for d: Vector2i in [Vector2i.DOWN, Vector2i.RIGHT, Vector2i.LEFT, Vector2i.UP]:
		if LillomonMaps.can_step("humedal", game.world.player_at, game.world.player_at + d):
			way = d
			break
	game.pad._finger = 0
	game.pad._point(way)
	var from: Vector2i = game.world.player_at
	game._back()
	assert_true(game.at_title, "back from the map shows the title")
	assert_false(game.pad.visible)
	# The thumb lifts: the pad is hidden and does not hear it.
	var lift := InputEventScreenTouch.new()
	lift.index = 0
	lift.pressed = false
	game.pad._input(lift)
	var fought := false
	for i in 900:
		await get_tree().process_frame
		if game.battle_view.visible:
			fought = true
			break
	assert_eq(game.world.player_at, from, "the player stays where the game was left")
	assert_false(fought, "and no fight begins behind the title")


func test_keys_do_not_walk_under_the_title() -> void:
	game.save.party = [LillomonMonster.new("ciguin", 30)]
	game.save.flags["rival"] = true
	game.save.map = "humedal"
	game.save.at = Vector2i(10, 2)
	game._keep()
	game._open_slot(0)
	await get_tree().process_frame
	assert_false(game.screens.visible, "the game goes on, on the map")
	game._back()
	assert_true(game.at_title, "back from the map shows the title")
	assert_false(game.in_world)
	var from: Vector2i = game.world.player_at
	Input.action_press("ui_down")
	for i in 60:
		await get_tree().process_frame
	Input.action_release("ui_down")
	assert_eq(game.world.player_at, from, "the title's own keys do not move the player behind it")


func test_no_fight_begins_under_the_title() -> void:
	# The longest run of tall grass along a row of the wetland.
	var best := Vector2i.ZERO
	var long := 0
	var s := LillomonMaps.size("humedal")
	for y in s.y:
		var run := 0
		for x in s.x:
			run = run + 1 if LillomonMaps.tile("humedal", Vector2i(x, y)) == "," and LillomonMaps.walkable("humedal", Vector2i(x, y)) else 0
			if run > long:
				long = run
				best = Vector2i(x - run + 1, y)
	game.save.party = [LillomonMonster.new("ciguin", 30)]
	game.save.flags["rival"] = true
	game.save.map = "humedal"
	game.save.at = best
	game._keep()
	game._open_slot(0)
	await get_tree().process_frame
	game._back()
	assert_true(game.at_title and not game.in_world, "the title is up")
	var key := "ui_right"
	Input.action_press(key)
	var fought := false
	for i in 1500:
		await get_tree().process_frame
		if game.battle_view.visible:
			fought = true
			break
		if not game.world.moving and i % 20 == 19:
			Input.action_release(key)
			key = "ui_left" if key == "ui_right" else "ui_right"
			Input.action_press(key)
	Input.action_release(key)
	assert_false(fought, "walking the title's keys never starts a fight")

