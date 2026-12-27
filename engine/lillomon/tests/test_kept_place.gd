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


func _water_tile(map: String) -> Vector2i:
	var s := LillomonMaps.size(map)
	for y in s.y:
		for x in s.x:
			var at := Vector2i(x, y)
			if LillomonMaps.tile(map, at) == "w" and LillomonMaps.tile(map, at + Vector2i.DOWN) == "w" and x > 0 and y > 0 and x < s.x - 1 and y < s.y - 1:
				return at
	return Vector2i(-1, -1)


func test_a_game_kept_in_the_boat_reloads_on_the_water() -> void:
	for map: String in ["riosur", "lago"]:
		var at := _water_tile(map)
		assert_ne(at, Vector2i(-1, -1), "there is water in " + map)
		game.save = LillomonSave.new()
		game.save.party = [LillomonMonster.new("ciguin", 30)]
		game.save.flags["rival"] = true
		game.save.flags["has_barca"] = true
		game.save.map = map
		game.save.at = at
		game._enter_world()
		assert_true(game.world.afloat)
		assert_eq(game.world.player_at, at, "the player is drawn on the water")
		game._notification(NOTIFICATION_APPLICATION_PAUSED)
		var again := LillomonSave.load_from()
		assert_eq(again.map, map, "the game closed on the water of %s opens there" % map)
		assert_eq(again.at, at)


func test_a_game_kept_where_a_kayak_is_now_goes_on_beside_it() -> void:
	for id: String in ["piraguista_sur", "remera"]:
		var who := LillomonMaps.npc("riosur", id)
		var at := Vector2i(who.at[0], who.at[1])
		var old := LillomonSave.new()
		old.party = [LillomonMonster.new("ciguin", 30)]
		old.flags = {"rival": true, "has_barca": true}
		old.map = "riosur"
		old.at = at
		old.store()
		var again := LillomonSave.load_from()
		assert_eq(again.map, "riosur", "%s: still on the river" % id)
		assert_eq((again.at - at).length(), 1.0, "one tile off")
		assert_true(LillomonMaps.stands("riosur", again.at, again.flags))
	var landing := LillomonSave.new()
	landing.party = [LillomonMonster.new("ciguin", 30)]
	landing.flags = {"rival": true, "has_barca": true}
	for at: Vector2i in [Vector2i(12, 10), Vector2i(3, 16), Vector2i(12, 11), Vector2i(4, 16)]:
		landing.map = "riosur"
		landing.at = at
		landing.store()
		assert_eq(LillomonSave.load_from().at, at, "the landings are as they were")


func test_a_kayaker_fights_from_the_water_and_the_boat_goes_round_them() -> void:
	game.save.party = [LillomonMonster.new("acequion", 60)]
	game.save.flags["rival"] = true
	game.save.flags["has_barca"] = true
	game.save.map = "riosur"
	var who := LillomonMaps.npc("riosur", "piraguista_sur")
	var at := Vector2i(who.at[0], who.at[1])
	game.save.at = at + Vector2i.LEFT
	game._enter_world()
	var figure: Sprite2D = game.world.people["piraguista_sur"].sprite
	assert_not_null(figure.get_node_or_null("Kayak"), "she is drawn in her kayak")
	assert_null(game.world.people["pescadora_sur"].sprite.get_node_or_null("Kayak"), "and nobody on the bank is")
	assert_true(game.world.marked("piraguista_sur"), "with the mark of a fight")
	game.world._try_step(Vector2i.RIGHT)
	assert_false(game.world.moving, "one does not row over her")
	game.world.interact()
	for i in 600:
		await get_tree().process_frame
		if game.battle_view.visible:
			break
		if game.dialog.asking and game.dialog._index == game.dialog._lines.size() - 1:
			game.dialog.answer(0)
		elif game.dialog.visible:
			game.dialog.advance()
	assert_true(game.battle_view.visible, "and the fight begins on the water")


func test_a_fight_begun_from_the_boat_holds_the_place() -> void:
	var at := _water_tile("riosur")
	game.save.party = [LillomonMonster.new("ciguin", 30)]
	game.save.flags["rival"] = true
	game.save.flags["has_barca"] = true
	game.save.map = "riosur"
	game.save.at = at
	game._enter_world()
	game._hold()
	assert_eq(str(game.save.held.get("map", "")), "riosur", "what is saved during the fight is the river, not the farm")
	game.save.release()


func test_a_game_kept_where_somebody_absent_used_to_stand_reloads_there() -> void:
	game.save.party = [LillomonMonster.new("ciguin", 30)]
	game.save.flags["rival"] = true
	game.save.flags[LillomonSave.DEAL_HELD] = true
	game.save.map = "parque"
	game.save.at = Vector2i(37, 21)
	game._enter_world()
	assert_false(game.world.people.has("negociante"), "the dealer is gone from the park")
	assert_true(LillomonMaps.walkable("parque", Vector2i(37, 21), game.world.away()), "and his tile can be walked")
	game._keep()
	var again := LillomonSave.load_from()
	assert_eq(again.map, "parque", "the game opens in the park")


## Back from the map, and a yes to leaving it.
func _leave() -> void:
	game._back()
	game.dialog.answer(0)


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
	_leave()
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
	_leave()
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
	_leave()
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


func test_a_place_no_longer_good_wakes_at_home_or_where_the_team_rested() -> void:
	var kept := LillomonSave.new()
	kept.party = [LillomonMonster.new("ciguin", 30)]
	kept.flags["rival"] = true
	var d := kept.to_dict()
	d["map"] = "riosur"
	var water := _water_tile("riosur")
	d["x"] = water.x
	d["y"] = water.y
	var again := LillomonSave.from_dict(d)
	assert_eq(again.map, LillomonMaps.HOME[0], "without the boat the water is no place: home, when nowhere was rested")
	assert_eq(again.party.size(), 1, "and the team is all there")
	d["rest"] = ["granja", LillomonMaps.START.x, LillomonMaps.START.y]
	again = LillomonSave.from_dict(d)
	assert_eq([again.map, again.at], ["granja", LillomonMaps.START], "or where the team last rested")


func test_a_game_kept_on_ground_that_is_no_longer_ground_goes_on_at_the_nearest_tile_that_is() -> void:
	var kept := LillomonSave.new()
	kept.party = [LillomonMonster.new("ciguin", 30)]
	kept.flags["rival"] = true
	kept.stamps = ["pano", "chatarra", "maqueta", "cantil", "claustro", "yeso"]
	var d := kept.to_dict()
	for map: String in ["galiana", "apeadero", "llanos", "meco"]:
		var size := LillomonMaps.size(map)
		d["map"] = map
		for y in size.y:
			for x in size.x:
				var at := Vector2i(x, y)
				if LillomonMaps.stands(map, at, kept.flags):
					continue
				d["x"] = x
				d["y"] = y
				var again := LillomonSave.from_dict(d)
				if again.map != map or not LillomonMaps.stands(map, again.at, kept.flags) or Vector2(again.at).distance_to(at) > 8.0:
					fail_test("%s %s goes on at %s %s" % [map, at, again.map, again.at])
					return
	d["map"] = "meco"
	d["x"] = 3
	d["y"] = 33
	d["rest"] = ["meco", 3, 33]
	var woken := LillomonSave.from_dict(d)
	assert_eq([woken.map, woken.at], ["meco", Vector2i(2, 33)], "beside the wash house, not under it")
	assert_eq([woken.rest_map, woken.rest_at], ["meco", woken.at], "and so where the team rested")


func test_a_game_moved_to_free_ground_can_walk_out_of_it() -> void:
	var flags := {"rival": true}
	assert_eq(LillomonMaps.stands("galiana", Vector2i(4, 4), flags), true, "the ground behind the sparrows is open ground")
	var out := LillomonMaps.nearest_free("galiana", Vector2i(4, 3), [], flags)
	assert_false(Rect2i(3, 3, 5, 3).has_point(out), "but shut off by them: nobody is put there")
	flags[LillomonMaps.OPENED + "bandada_galiana"] = true
	flags[LillomonMaps.FOUND + "find_bandada"] = true
	assert_eq(LillomonMaps.nearest_free("galiana", Vector2i(4, 3), [], flags), Vector2i(4, 4), "until they are gone")
