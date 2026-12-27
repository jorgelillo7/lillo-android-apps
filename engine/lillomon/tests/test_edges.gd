extends GutTest
## What is seen past the edge of a map tells where the place is.

const FAR := 6


func _around(map: String) -> Dictionary:
	var size := LillomonMaps.size(map)
	return {"north": Vector2i(3, -FAR), "south": Vector2i(3, size.y - 1 + FAR), "west": Vector2i(-FAR, 12), "east": Vector2i(size.x - 1 + FAR, 12)}


func test_torrejon_has_streets_west_and_south_and_country_north_and_east() -> void:
	assert_true(LillomonTown.is_town("torrejon"))
	var at := _around("torrejon")
	for side: String in ["west", "south"]:
		assert_has(["road", "pavement"], LillomonTiles.ground("torrejon", at[side]), side)
	for side: String in ["north", "east"]:
		assert_eq(LillomonTiles.ground("torrejon", at[side]), "grass", side)


func test_the_roads_out_of_an_open_side_go_on() -> void:
	for exit: Dictionary in LillomonMaps.MAPS.torrejon.exits:
		var at := Vector2i(exit.at[0], exit.at[1])
		var out := Vector2i.UP if at.y == 0 else Vector2i.RIGHT if at.x == LillomonMaps.size("torrejon").x - 1 else Vector2i.ZERO
		if out != Vector2i.ZERO:
			assert_eq(LillomonTiles.ground("torrejon", at + out * FAR), LillomonTiles.ground("torrejon", at), "%s" % at)


func test_the_humedal_lies_in_a_pine_wood_with_paths_of_pale_gravel() -> void:
	var map: Dictionary = LillomonMaps.MAPS.humedal
	assert_eq(map.get("around", ""), "pines")
	assert_true(map.get("gravel", false))
	for letter: String in ["T", "A"]:
		assert_true(LillomonMaps.look("humedal", letter, "").begins_with("pino_carrasco"), letter)
	assert_has(map.over.map(func(p: Dictionary) -> String: return p.picture), "orilla_humedal", "the lagoon has a dry rim")
	for words: Dictionary in LillomonTexts.WORDS.values():
		assert_string_contains(words.sign_humedal, "Esparragal")


func test_what_each_place_is_told_by_stands_in_it() -> void:
	assert_eq(LillomonMaps.MAPS.albufera.pictures["22,3"], "grada_estadio_6")
	assert_has(LillomonMaps.MAPS.canada.over.map(func(p: Dictionary) -> String: return p.picture), "roca_hospital")
	assert_true(LillomonMaps.MAPS.isla.pictures.values().has("castillo_juegos_3"))
	var church: Texture2D = load("res://assets/buildings/iglesia_meco_7.png")
	assert_gt(church.get_height(), 1.5 * church.get_width(), "the tower of Meco is seen from afar")
