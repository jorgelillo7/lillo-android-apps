extends GutTest
## What a phone shows and feels: the pad in odd window sizes, a shape glimpsed sideways, the small map
## of a long place.

var SAVE := "user://test-on-a-phone-settings-%d.cfg" % OS.get_process_id()


func before_each() -> void:
	LilloSettings.redirect = SAVE
	LilloSettings.wipe(SAVE)


func after_each() -> void:
	LilloSettings.wipe(SAVE)
	LilloSettings.redirect = ""


func _game(size: Vector2i, map: String, at: Vector2i) -> Node:
	var port := SubViewport.new()
	port.size = size
	add_child_autofree(port)
	var game: Node = load("res://main.tscn").instantiate()
	game.texts = LillomonTexts.for_language("es")
	port.add_child(game)
	await get_tree().process_frame
	game.screens.close()
	game.save.party = [LillomonMonster.new("acequion", 50)]
	game.save.flags = {"rival": true, "has_linterna": true}
	game.save.map = map
	game.save.at = at
	game._enter_world()
	await wait_process_frames(3)
	return game


func _touch(pad: LillomonPad, at: Vector2, pressed: bool) -> void:
	var event := InputEventScreenTouch.new()
	event.position = at
	event.pressed = pressed
	pad._input(event)


func test_a_touch_a_pad_and_a_half_from_its_centre_steers_in_any_window() -> void:
	for size: Vector2i in [Vector2i(720, 720), Vector2i(720, 780), Vector2i(780, 720), Vector2i(960, 720), Vector2i(1110, 720), Vector2i(1680, 720), Vector2i(720, 1760)]:
		var game := await _game(size, "llanos", Vector2i(15, 8))
		var pad: LillomonPad = game.pad
		var centre := pad.pad_centre()
		var far := LillomonPad.RADIUS * 1.5 - 3.0
		for way: Array in [[Vector2.RIGHT, Vector2i.RIGHT], [Vector2.UP, Vector2i.UP], [Vector2.LEFT, Vector2i.LEFT], [Vector2.DOWN, Vector2i.DOWN]]:
			var at: Vector2 = centre + way[0] * far
			if not Rect2(Vector2.ZERO, size).has_point(at):
				at = centre + way[0] * 100.0
			_touch(pad, at, true)
			assert_eq(pad.direction, way[1], "%s: %s" % [size, way[1]])
			_touch(pad, at, false)
			assert_eq(pad.direction, Vector2i.ZERO)
		for button: Control in [game.team_button, game.minimap]:
			var rect := button.get_global_rect()
			var near := centre.clamp(rect.position, rect.end)
			assert_gt(centre.distance_to(near), LillomonPad.RADIUS * 1.5, "%s: the pad's catch leaves %s alone" % [size, button.get_class()])
		watch_signals(pad)
		_touch(pad, pad.action_centre(), true)
		assert_signal_emitted(pad, "action", "%s: the action button is still its own" % size)
		assert_eq(pad.direction, Vector2i.ZERO)


func test_what_shows_itself_once_stands_clear_of_the_words_and_the_goal() -> void:
	for size: Vector2i in [Vector2i(1560, 720), Vector2i(1280, 720), Vector2i(720, 1560)]:
		for place: Array in [["rivas", Vector2i(13, 8)], ["tiopio", Vector2i(15, 12)], ["carrizal", Vector2i(14, 24)]]:
			var game := await _game(size, place[0], place[1])
			game._glimpse(place[1])
			await wait_process_frames(4)
			var shape: Sprite2D = null
			for child: Node in game.world.standing.get_children() + game.world.get_children():
				if child is Sprite2D and child.texture != null and child.texture.resource_path.get_file() == "%s.png" % LillomonMaps.MAPS[place[0]].sightings[0].picture:
					shape = child
			assert_not_null(shape)
			var rect: Rect2 = shape.get_global_transform() * shape.get_rect()
			var words: Rect2 = game.dialog._panel.get_global_rect()
			assert_false(rect.intersects(words), "%s %s: %s over the words %s" % [size, place[0], rect, words])
			assert_true(Rect2(Vector2.ZERO, size).encloses(rect), "%s %s: whole on screen %s" % [size, place[0], rect])
			assert_false(game.goal.visible, "and the goal's line does not cross it")


func test_the_small_map_of_a_long_place_is_read_and_so_are_its_marks() -> void:
	var game := await _game(Vector2i(720, 1560), "llanos", Vector2i(15, 8))
	var map: LillomonMinimap = game.minimap
	assert_true(map.visible)
	assert_eq(map.map, "llanos")
	assert_gte(map.cell(), LillomonMinimap.CELL_LEAST)
	var tiles := Vector2(LillomonMaps.size("llanos"))
	assert_gte(map.size.y - LillomonMinimap.FRAME * 2.0, LillomonMinimap.DOT * 4.0, "tall enough for the player's dot and the goal's mark: %s for %s tiles" % [map.size, tiles])
	assert_true(Rect2(Vector2.ZERO, Vector2(720, 1560)).encloses(map.get_global_rect()))
