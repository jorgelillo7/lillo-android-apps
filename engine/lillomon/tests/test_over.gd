extends GutTest
## What stands or hangs over the heads of the walkers, and the ground under what is in the way.

const BIG := "ayuntamiento_6"
var world: LillomonWorld


func before_each() -> void:
	world = LillomonWorld.new()
	add_child_autofree(world)
	world.show_map("granja", Vector2i(11, 12), "down")
	await get_tree().process_frame


func test_a_tall_piece_stands_among_the_people_with_its_foot_on_its_tile() -> void:
	world._raise({"foot": [5, 11], "picture": BIG})
	var sprite: Sprite2D = world.raised[0].sprite
	assert_eq(sprite.get_parent(), world.standing, "sorted by its foot with whoever walks")
	assert_eq(sprite.position, Vector2(5, 12) * LillomonTiles.SIZE)
	assert_eq(sprite.offset.y, -float(sprite.texture.get_height()), "it rises from there")


func test_a_piece_centred_on_its_tile() -> void:
	world._raise({"foot": [5, 11], "picture": BIG, "centred": true})
	var sprite: Sprite2D = world.raised[0].sprite
	assert_eq(sprite.position.x + sprite.offset.x + sprite.texture.get_width() / 2.0, 5.5 * LillomonTiles.SIZE)


func test_it_thins_out_only_while_it_hides_the_player() -> void:
	world._raise({"foot": [5, 11], "picture": BIG})
	var sprite: Sprite2D = world.raised[0].sprite
	for spot: Array in [[Vector2i(7, 12), 1.0, "in front"], [Vector2i(13, 9), 1.0, "beside"], [Vector2i(7, 8), world.OVER_HERO, "behind"]]:
		world.player.position = world._spot(spot[0])
		world.player_at = spot[0]
		world._process(0.0)
		assert_almost_eq(sprite.modulate.a, float(spot[1]), 0.01, spot[2])


func test_it_stays_whole_while_the_player_shows_through_its_openings() -> void:
	var picture := Image.create_empty(96, 192, false, Image.FORMAT_RGBA8)
	picture.fill(Color.WHITE)
	picture.fill_rect(Rect2i(32, 96, 32, 96), Color.TRANSPARENT)
	world.pictures["res://assets/buildings/gate.png"] = ImageTexture.create_from_image(picture)
	world._raise({"foot": [5, 11], "picture": "gate"})
	world.player.position = world._spot(Vector2i(6, 10))
	world._process(0.0)
	assert_eq(world.raised[0].sprite.modulate.a, 1.0, "under the arch")
	world.player.position = world._spot(Vector2i(5, 10))
	world._process(0.0)
	assert_almost_eq(world.raised[0].sprite.modulate.a, float(world.OVER_HERO), 0.01, "behind a pier")


func test_the_foot_of_a_piece_is_in_the_way_and_lies_on_the_ground_beside_it() -> void:
	assert_false(LillomonMaps.WALKABLE.contains("@"))
	assert_true(LillomonTiles.ON_NEIGHBOUR.contains("@"))


func test_reeds_beside_a_bridge_grow_on_the_bank() -> void:
	var beside := 0
	for map: String in LillomonMaps.MAPS:
		var size := LillomonMaps.size(map)
		for y in size.y:
			for x in size.x:
				var at := Vector2i(x, y)
				if LillomonMaps.tile(map, at) == "j":
					beside += int(x > 0 and LillomonTiles.ground(map, at + Vector2i.LEFT) == "boards")
					assert_ne(LillomonTiles.ground(map, at), "boards", "%s %s: no planks under the reeds" % [map, at])
	assert_gt(beside, 0, "some do stand beside planks")
