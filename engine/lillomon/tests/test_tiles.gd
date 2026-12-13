extends GutTest
## How the map's characters become pictures.


func test_a_tile_alone_takes_rounded_corners_and_one_in_a_field_is_whole() -> void:
	assert_eq(LillomonTiles.piece(false, false, false), LillomonTiles.OUTER)
	assert_eq(LillomonTiles.piece(true, true, true), -1)


func test_a_tile_on_an_edge_takes_that_edge() -> void:
	assert_eq(LillomonTiles.piece(false, true, true), LillomonTiles.ROWS_EDGE)
	assert_eq(LillomonTiles.piece(true, false, false), LillomonTiles.COLUMNS_EDGE)


func test_a_bend_takes_an_inside_corner() -> void:
	assert_eq(LillomonTiles.piece(true, true, false), LillomonTiles.INNER)


func test_a_path_that_leaves_the_map_carries_on_past_its_edge() -> void:
	assert_eq(LillomonTiles.ground("granja", Vector2i(10, 13)), "dirt")
	assert_eq(LillomonTiles.ground("granja", Vector2i(10, 20)), "dirt")
	assert_eq(LillomonTiles.ground("granja", Vector2i(5, 20)), "grass")
	assert_eq(LillomonTiles.ground("granja", Vector2i(-3, -3)), "grass")


func test_a_lamp_stands_on_the_ground_beside_it() -> void:
	assert_eq(LillomonMaps.tile("valleaguado", Vector2i(9, 7)), "M")
	assert_eq(LillomonTiles.ground("valleaguado", Vector2i(9, 7)), "plaza")
	assert_false(LillomonMaps.walkable("valleaguado", Vector2i(9, 7)), "the sculpture is in the way")


func test_a_fence_joins_the_fences_next_to_it() -> void:
	assert_eq(LillomonTiles.fence("granja", Vector2i(2, 5)), 2 + 8, "a corner: right and down")
	assert_eq(LillomonTiles.fence("granja", Vector2i(4, 5)), 1 + 2)


func test_every_building_and_every_thing_on_a_map_has_its_picture() -> void:
	for map in LillomonMaps.MAPS:
		var found := LillomonTiles.buildings(map)
		for b in found:
			assert_true(ResourceLoader.exists(b.picture), "%s: %s" % [map, b.picture])
		for row in LillomonMaps.rows(map):
			for tile in str(row):
				assert_true(LillomonTiles.GROUND.has(tile) or LillomonTiles.FLAT.has(tile) or LillomonTiles.TALL.has(tile)
					or tile in LillomonTiles.BUILDING or tile == "f", "%s: tile %s has no picture" % [map, tile])
	assert_eq(LillomonTiles.buildings("granja").size(), 1)
	assert_eq(LillomonTiles.buildings("estacion").size(), 2, "the sign on the wall is part of its building")


func test_every_person_has_a_walking_sheet() -> void:
	for id in ["chica", "chico", "rival", "charo", "madre", "abuelo", "nina", "vecino", "revisor"]:
		var sheet: Texture2D = load("res://assets/actors/%s.png" % id)
		assert_eq(sheet.get_size(), Vector2(64, 128), id)


func test_nobody_stands_hidden_behind_a_building_or_under_the_trees() -> void:
	for map: String in LillomonMaps.MAPS:
		for n: Dictionary in LillomonMaps.MAPS[map].npcs:
			var at := Vector2i(n.at[0], n.at[1])
			assert_ne(LillomonMaps.tile(map, at + Vector2i.DOWN), "T", "%s: %s is under a tree's top" % [map, n.id])
			for b: Dictionary in LillomonTiles.buildings(map):
				var rises: int = load(b.picture).get_height() - b.size.y * LillomonTiles.SIZE
				var hidden := Rect2i(b.at.x, b.at.y - ceili(float(rises - LillomonTiles.HALF) / LillomonTiles.SIZE), b.size.x, b.size.y)
				assert_false(at.y < b.at.y and hidden.has_point(at), "%s: %s is behind %s" % [map, n.id, b.picture])
