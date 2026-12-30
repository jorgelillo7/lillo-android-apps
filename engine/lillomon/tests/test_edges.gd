extends GutTest
## What is seen past the edge of a map tells where the place is.

const Scenes := preload("res://tests/scenes.gd")
const FAR := 6


func _around(map: String) -> Dictionary:
	var size := LillomonMaps.size(map)
	return {"north": Vector2i(3, -FAR), "south": Vector2i(3, size.y - 1 + FAR), "west": Vector2i(-FAR, 12), "east": Vector2i(size.x - 1 + FAR, 12)}


func test_torrejon_has_streets_on_three_sides_and_country_north_and_its_east_end_has_country_east() -> void:
	for map: String in ["torrejon", "torrejon_este", "torrejon_oeste"]:
		assert_true(LillomonTown.is_town(map), map)
	var at := _around("torrejon")
	for side: String in ["west", "south", "east"]:
		assert_has(["road", "pavement"], LillomonTiles.ground("torrejon", at[side]), side)
	assert_eq(LillomonTiles.ground("torrejon", at["north"]), "grass", "north")
	assert_eq(LillomonTiles.ground("torrejon_este", _around("torrejon_este")["east"]), "grass", "east of the east end")
	assert_has(["road", "pavement"], LillomonTiles.ground("torrejon_oeste", _around("torrejon_oeste")["west"]), "west of the west end")


func test_the_roads_out_of_an_open_side_go_on() -> void:
	for side: Array in [["torrejon", Vector2i.UP], ["torrejon_este", Vector2i.RIGHT]]:
		var map: String = side[0]
		var out: Vector2i = side[1]
		var last := LillomonMaps.size(map) - Vector2i.ONE
		var found := 0
		for exit: Dictionary in LillomonMaps.MAPS[map].exits:
			var at := Vector2i(exit.at[0], exit.at[1])
			if (out == Vector2i.UP and at.y == 0) or (out == Vector2i.RIGHT and at.x == last.x):
				found += 1
				assert_eq(LillomonTiles.ground(map, at + out * FAR), LillomonTiles.ground(map, at), "%s %s" % [map, at])
		assert_gt(found, 0, map)


func test_the_humedal_lies_in_a_pine_wood_with_paths_of_pale_gravel() -> void:
	var map: Dictionary = LillomonMaps.MAPS.humedal
	assert_eq(map.get("around", ""), "pines")
	assert_true(map.get("gravel", false))
	for letter: String in ["T", "A"]:
		assert_true(LillomonMaps.look("humedal", letter, "").begins_with("pino_carrasco"), letter)
	assert_has(map.over.map(func(p: Dictionary) -> String: return p.picture), "orilla_humedal", "the lagoon has a dry rim")
	for words: Dictionary in LillomonTexts.WORDS.values():
		assert_string_contains(words.sign_humedal, "Esparragal")
		assert_string_contains(words.sign_humedal, "Naturalario")


func test_the_humedal_alone_fights_before_its_pine_wood() -> void:
	for map: String in LillomonMaps.MAPS:
		assert_eq(LillomonMaps.MAPS[map].get("scene", "") == "pinar", map == "humedal", map)
	assert_has(Scenes.OPEN_AIR, "pinar", "never behind a fight under a roof")


func test_the_naturalario_stands_past_the_meadow_where_nobody_walks() -> void:
	var over: Array = LillomonMaps.MAPS.humedal.over
	var pieces := over.filter(func(p: Dictionary) -> bool: return p.picture == "naturalario")
	assert_eq(pieces.size(), 1)
	var foot := Vector2i(pieces[0].foot[0], pieces[0].foot[1])
	var wide := int(load("res://assets/buildings/naturalario.png").get_width() / LillomonWorld.TILE)
	assert_eq(foot.y, 0, "on the edge of the map")
	for x in wide:
		assert_eq(LillomonMaps.tile("humedal", foot + Vector2i(x, 0)), "@", "nobody walks through it")
	assert_gt(LillomonWorld.lookout("humedal", 2.0, 19.0), 2.0, "the screen climbs until its roof is in sight")


func test_what_each_place_is_told_by_stands_in_it() -> void:
	assert_eq(LillomonMaps.MAPS.albufera.pictures["22,3"], "grada_estadio_6")
	assert_has(LillomonMaps.MAPS.canada.over.map(func(p: Dictionary) -> String: return p.picture), "roca_hospital")
	assert_true(LillomonMaps.MAPS.isla.pictures.values().has("castillo_juegos_3"))
	var church: Texture2D = load("res://assets/buildings/iglesia_meco_7.png")
	assert_gt(church.get_height(), 1.5 * church.get_width(), "the tower of Meco is seen from afar")
