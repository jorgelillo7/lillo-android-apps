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


func test_the_palace_stands_over_its_square_and_a_nest_on_every_tower_of_the_wall() -> void:
	assert_eq(_leads("alcala").has("palacio"), true)
	assert_eq(_leads("palacio"), ["alcala"])
	assert_eq(LillomonAtlasSheet.side("alcala", "palacio"), Vector2i.LEFT)
	var pictures: Array = LillomonTiles.buildings("palacio").map(func(b: Dictionary) -> String: return b.picture.get_file().get_basename())
	pictures.sort()
	assert_eq(pictures, ["bernardas_7", "muralla_este_14", "muralla_oeste_12", "museo_9", "palacio_14"])
	for x: int in [14, 15]:
		for y in range(13, 18):
			assert_true(LillomonMaps.walkable("palacio", Vector2i(x, y)), "through the arch at (%d, %d)" % [x, y])


func test_the_storks_of_the_orchard_are_met_at_the_level_of_the_town() -> void:
	assert_eq(LillomonMaps.MAPS["palacio"].levels, LillomonMaps.MAPS["alcala"].levels)
	for bird: String in ["ciguin", "cigona"]:
		assert_true(LillomonMaps.MAPS["palacio"].wild.has(bird))


func test_velilla_is_reached_by_boat_and_its_lagoon_holds_what_no_other_water_does() -> void:
	assert_eq(_leads("velilla"), ["riosur"])
	assert_true(LillomonMaps.sailed("riosur"))
	assert_eq(LillomonAtlasSheet.side("riosur", "velilla"), Vector2i.RIGHT)
	var elsewhere := {}
	for map: String in LillomonMaps.MAPS:
		if map != "velilla":
			for id: String in LillomonMaps.MAPS[map].get("fish", {}).get("wild", []) + LillomonMaps.MAPS[map].get("wild", []) + LillomonMaps.MAPS[map].get("night", []):
				elsewhere[id] = true
	var own: Array = LillomonMaps.MAPS["velilla"].fish.wild.filter(func(id: String) -> bool: return not elsewhere.has(id))
	assert_eq(own, ["cubillo"], "a bucket")


func test_whoever_was_added_off_the_road_pays_a_tenth_within_the_levels_of_the_place() -> void:
	for map: String in ["elcerro", "palacio", "velilla"]:
		for npc: Dictionary in LillomonMaps.MAPS[map].npcs:
			if npc.has("team"):
				assert_eq(npc.get("pays", 1.0), 0.1, npc.id)
				for member: Array in npc.team:
					assert_between(member[1], LillomonMaps.MAPS[map].levels[0], LillomonMaps.MAPS[map].levels[1], npc.id)


func _follow(save: LillomonSave, from: String) -> Array:
	var walked := [from]
	while walked.size() < 20 and LillomonAtlas.heading(save, walked[-1]).map != walked[-1]:
		var on: Array = LillomonAtlas.heading(save, walked[-1]).exits
		if on.is_empty():
			break
		walked.append(LillomonMaps.exit_at(walked[-1], on[0]).to)
	return walked


func test_with_nine_stamps_the_mark_takes_the_ring_from_the_home_town_and_the_river_from_san_fernando() -> void:
	var save := LillomonSave.new()
	save.party = [LillomonMonster.new("cangrillo", 45)]
	save.stamps = ["pano", "chatarra", "maqueta", "cantil", "claustro", "yeso", "hogaza", "carrizo", "barrio"]
	save.flags = {"rival": true, "rematch": true, "has_barca": true}
	assert_eq(_leads("humedal"), ["granja", "puerto", "ambroz", "elcerro"], "the Humedal goes west and east")
	var goal: String = LillomonAtlas.heading(save, "valleaguado").map
	var ring := _follow(save, "valleaguado")
	assert_eq(ring.slice(0, 7), ["valleaguado", "elcerro", "humedal", "ambroz", "vicalvaro", "almodovar", "valdecarros"])
	assert_eq(ring[-1], goal)
	var river := _follow(save, "realsitio")
	assert_eq(river.slice(0, 8), ["realsitio", "vega", "lagunas", "mejorada", "riosur", "rivas", "cantiles", "valdecarros"], "one map fewer than back over the ring")
	assert_eq(river[-1], goal)


func test_velilla_has_its_streets_east_and_south_of_the_square_and_still_only_the_river_leads_there() -> void:
	var town: Dictionary = LillomonMaps.MAPS.velilla
	assert_eq(LillomonMaps.size("velilla"), Vector2i(36, 28))
	var built := 0
	for row: String in town.rows:
		for letter in row:
			built += int(letter in "RBWD")
	assert_gt(built, 180, "a town of its size")
	assert_eq(_leads("velilla"), ["riosur"], "no new way out")
	for name: String in ["library_6", "casa_cultura_6"]:
		assert_true(town.pictures.values().has(name), "%s stands in it" % name)
	assert_eq(LillomonMaps.look("velilla", "S", ""), "fuente_vigas", "the square has its leaning beams over a basin")
	assert_true(LillomonWorld.LAMPS.has(LillomonMaps.look("velilla", "l", "")), "and its lamp columns light at night")
	for id: String in ["ciclista_velilla", "musica_velilla"]:
		var who: Dictionary = LillomonMaps.npc("velilla", id)
		assert_eq(who.pays, 0.1, "%s pays a branch's share" % id)
		for one: Array in who.team:
			assert_between(int(one[1]), town.levels[0], town.levels[1], "%s fights at the town's levels" % id)
	for at: Vector2i in [Vector2i(1, 9), Vector2i(23, 10), Vector2i(14, 19)]:
		var save := LillomonSave.new()
		save.party = [LillomonMonster.new("cangrillo", 30)]
		save.flags["rival"] = true
		save.map = "velilla"
		save.at = at
		assert_eq(LillomonSave.from_dict(save.to_dict()).at, at, "a game kept in the old town wakes on the same spot")
