extends GutTest
## The Corredor against the real ground: who lies beside whom, and the places off the main road.


func _leads(map: String) -> Array:
	var out := []
	for exit: Dictionary in LillomonMaps.MAPS[map].exits:
		if not out.has(exit.to):
			out.append(exit.to)
	return out


func test_san_fernando_lies_beside_valleaguado_and_the_station_north_of_the_drove_road() -> void:
	assert_eq(LillomonAtlas.way("valleaguado", "realsitio"), ["valleaguado", "canada", "realsitio"])
	assert_eq(LillomonAtlas.way("estacion", "realsitio"), ["estacion", "canada", "realsitio"])
	for pair: Array in [["valleaguado", "canada", Vector2i.RIGHT], ["canada", "valleaguado", Vector2i.LEFT], ["canada", "estacion", Vector2i.UP], ["canada", "realsitio", Vector2i.RIGHT]]:
		assert_true(_leads(pair[0]).has(pair[1]), "%s leads to %s" % [pair[0], pair[1]])
		assert_eq(LillomonAtlasSheet.side(pair[0], pair[1]), pair[2], "%s lies on its side of %s" % [pair[1], pair[0]])
	assert_eq(LillomonAtlas.spot("canada") - LillomonAtlas.spot("valleaguado"), Vector2i.RIGHT, "and so on the sheet")
	assert_eq(LillomonAtlas.spot("lagunas") - LillomonAtlas.spot("vega"), Vector2i.RIGHT, "the lagoons are east of the crossing")
	assert_eq(LillomonAtlas.spot("lagunas") - LillomonAtlas.spot("puente"), Vector2i.DOWN, "with the iron bridge above them")


func test_the_mark_goes_to_the_station_for_the_rival_and_east_once_he_is_beaten() -> void:
	var save := LillomonSave.new()
	save.party = [LillomonMonster.new("cangrillo", 9)]
	save.flags = {"rival": true}
	save.captures = LillomonSave.CAPTURES_FOR_RIVAL
	for at: Vector2i in LillomonAtlas.heading(save, "valleaguado").exits:
		assert_eq(LillomonMaps.exit_at("valleaguado", at).to, "estacion", "Izan waits in the north")
	save.flags["rematch"] = true
	for from: String in ["valleaguado", "estacion"]:
		var on: Array = LillomonAtlas.heading(save, from).exits
		assert_gt(on.size(), 0, from)
		for at: Vector2i in on:
			assert_eq(LillomonMaps.exit_at(from, at).to, "canada", "%s: over the drove road" % from)


func _signs(map: String) -> Array:
	return LillomonMaps.MAPS[map].signs.map(func(s: Dictionary) -> String: return s.text)


func test_a_signpost_tells_the_way_to_each_neighbour_that_has_no_map_or_no_road() -> void:
	for post: Array in [["alcala", "sign_meco_carretera", "MECO"], ["carcavas", "sign_anchuelo", "ANCHUELO"], ["rivas", "sign_arganda", "ARGANDA"]]:
		assert_true(_signs(post[0]).has(post[1]), "%s: %s" % [post[0], post[1]])
		for lang: String in ["es", "en"]:
			assert_string_contains(LillomonTexts.for_language(lang).t(post[1]), post[2])


func test_the_railway_crosses_over_the_road_where_the_towns_change_side_of_it() -> void:
	for under: Array in [["valleaguado", "puente_tren", Vector2i(0, 8)], ["garena", "puente_tren", Vector2i(3, 8)], ["lagunas", "viaducto", Vector2i(10, 16)]]:
		assert_true(LillomonMaps.walkable(under[0], under[2]), "%s: the road goes on underneath" % under[0])
		var world := LillomonWorld.new()
		add_child_autofree(world)
		world.show_map(under[0], under[2])
		world._process(0.0)
		var over: Array = world.overhead.filter(func(piece: Sprite2D) -> bool: return piece.texture.resource_path.get_file() == "%s.png" % under[1] and piece.modulate.a < 1.0)
		assert_eq(over.size(), 1, "%s: seen through over the player" % under[0])


func test_the_home_town_is_a_round_walk_once_the_first_stamp_is_won() -> void:
	assert_eq(LillomonAtlas.way("valleaguado", "elcerro", []), ["valleaguado", "elcerro"], "the pine hill is open from the start")
	assert_eq(LillomonAtlas.way("elcerro", "humedal", ["pano"]), ["elcerro", "humedal"])
	assert_eq(LillomonAtlas.way("humedal", "elcerro", ["pano"]), ["humedal", "elcerro"])


func test_nobody_new_goes_round_the_first_steps_by_the_pine_hill() -> void:
	assert_eq(LillomonAtlas.way("humedal", "valleaguado", []), ["humedal", "puerto", "casco", "valleaguado"])
	for from: Array in [["humedal", Vector2i(21, 4)], ["humedal", Vector2i(21, 5)], ["elcerro", Vector2i(0, 11)], ["elcerro", Vector2i(0, 12)]]:
		var exit: Dictionary = LillomonMaps.exit_at(from[0], from[1])
		assert_false(LillomonMaps.exit_open(exit, [], {}), str(from))
		assert_true(LillomonMaps.exit_open(exit, ["pano"], {}), str(from))
		assert_ne(LillomonTexts.for_language("es").t(exit.notice), exit.notice)
	var save := LillomonSave.new()
	save.party = [LillomonMonster.new("cangrillo", 6)]
	for at: Vector2i in LillomonAtlas.heading(save, "humedal").exits:
		assert_ne(LillomonMaps.exit_at("humedal", at).to, "elcerro", "and the mark does not point there")
