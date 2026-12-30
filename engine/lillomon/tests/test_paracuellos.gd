extends "res://tests/town_test.gd"
## The road up to Paracuellos and down to the river: what is where, and games saved when they were other maps.

## map -> the size it had before its present shape.
const BEFORE := {"avalon": Vector2i(26, 18), "paracuellos": Vector2i(30, 20), "control": Vector2i(11, 9), "cuesta": Vector2i(24, 20), "berrocales": Vector2i(28, 16)}
const STAMPS := ["pano", "chatarra", "maqueta", "cantil"]


func test_a_game_saved_on_any_tile_of_the_old_maps_goes_on_where_the_player_can_leave_walking_or_riding() -> void:
	for map: String in BEFORE:
		for riding: bool in [false, true]:
			wakes_within(map, BEFORE[map], Reach.tiles(map), {"has_bici": riding}, STAMPS)


func test_every_way_in_and_out_of_the_road_to_paracuellos_agrees_with_the_one_back() -> void:
	for map: String in BEFORE:
		ways_agree(map)


func test_every_exit_person_find_and_sign_of_the_road_to_paracuellos_is_reached_with_the_obstacles_open() -> void:
	for map: String in BEFORE:
		everything_joined(map)


func test_the_bridge_goes_west_to_the_east_end_of_the_station() -> void:
	for y: int in [13, 14]:
		var bridge := LillomonMaps.exit_at("berrocales", Vector2i(0, y))
		assert_eq(bridge.get("to", ""), "estacion")
		assert_eq(bridge.get("land", []), [20, 4])
		assert_false(LillomonMaps.exit_open(bridge, ["pano", "chatarra", "maqueta"]))
		assert_true(LillomonMaps.exit_open(bridge, STAMPS))
		assert_eq(LillomonMaps.exit_at("estacion", Vector2i(21, 4)).get("land", []), [1, 13])


func test_the_town_has_its_own_buildings_and_looks_over_the_valley() -> void:
	var pictures: Dictionary = LillomonMaps.MAPS.paracuellos.pictures
	for name: String in ["iglesia_sanvicente_7", "ayuntamiento_paracuellos_8", "control_7"]:
		assert_true(pictures.values().has(name), name)
		for map: String in LillomonMaps.MAPS:
			assert_true(map == "paracuellos" or not LillomonMaps.MAPS[map].pictures.values().has(name), "%s is nobody else's" % name)
	assert_eq(LillomonMaps.exit_at("paracuellos", Vector2i(12, 3)).get("to", ""), "control")
	for map: String in BEFORE:
		for picture: String in LillomonMaps.MAPS[map].pictures.values():
			assert_true(ResourceLoader.exists("res://assets/buildings/%s.png" % picture), picture)
		for look: String in LillomonMaps.MAPS[map].get("looks", {}).values():
			assert_true(ResourceLoader.exists("res://assets/objects/%s.png" % look), look)
		var paving: String = LillomonMaps.MAPS[map].get("paving", "")
		assert_true(paving == "" or ResourceLoader.exists("res://assets/tiles/%s.png" % paving), paving)


func test_the_trainers_added_to_the_road_pay_a_tenth_and_speak_both_languages() -> void:
	for id: String in ["patinadora_paracuellos", "deposito_paracuellos", "radarista", "hortelana_avalon", "arqueologa_cuesta", "parapente_cuesta", "repartidor_berrocales", "corredor_berrocales"]:
		var who := LillomonMaps.npc(LillomonMaps.trainers()[id], id)
		assert_eq(who.get("pays", 1.0), 0.1, id)
		for language: String in ["es", "en"]:
			for part: String in ["", "_lost", "_after"]:
				assert_false(LillomonTexts.for_language(language).lines(id + part).is_empty(), "%s%s in %s" % [id, part, language])


func test_at_the_viewpoint_a_tall_screen_looks_out_over_the_valley() -> void:
	assert_eq(LillomonWorld.lean("paracuellos", 20.0), 0.0, "in the square the player is in the middle")
	assert_eq(LillomonWorld.lean("paracuellos", 10.0), 1.25, "and it comes on step by step")
	assert_eq(LillomonWorld.lean("paracuellos", 9.0), 2.5)
	assert_eq(LillomonWorld.lean("paracuellos", 8.0), 2.5)
	assert_eq(LillomonWorld.lean("cuesta", 1.0), 0.0, "no other map leans")


func test_nobody_crosses_the_stone_bridge_unseen() -> void:
	var world := LillomonWorld.new()
	add_child_autofree(world)
	for y: int in [13, 14]:
		world.show_map("berrocales", Vector2i(1, y))
		world._process(0.0)
		assert_eq(world.overhead[0].modulate.a, 1.0, "the near wall stays whole while the player is on the deck")


func test_past_a_slope_of_scrub_there_is_no_wood() -> void:
	assert_eq(LillomonMaps.MAPS.cuesta.get("around", ""), "scrub")
	var bare := 0
	for x in range(-9, 0):
		for y in range(0, 9):
			if LillomonWorld.scrub(Vector2i(x, y)) == "":
				bare += 1
	assert_between(bare, 30, 70, "most of it is bare ground, with a bush here and there")


func test_the_calle_real_goes_on_east_to_miramadrid_and_the_old_town_stays_where_it_was() -> void:
	var size := LillomonMaps.size("paracuellos")
	assert_gt(size.x, 55, "the town reaches its new quarter")
	var free := Reach.tiles("paracuellos")
	assert_true(free.has(Vector2i(20, 5)) and free.has(Vector2i(50, 9)), "one street joins the square and the avenue")
	for e: Dictionary in LillomonMaps.MAPS.paracuellos.exits:
		assert_lt(int(e.at[0]), 33, "the quarter leads nowhere else")
	var built := 0
	var people := 0
	for y in size.y:
		for x in range(34, size.x):
			built += int(LillomonMaps.tile("paracuellos", Vector2i(x, y)) in "RBWD")
	assert_gt(built, 100, "a quarter of flats and houses")
	for name: String in ["library_6", "bloque_arcos_6", "adosados_6"]:
		assert_true(LillomonMaps.MAPS.paracuellos.pictures.values().has(name), "%s stands there" % name)
	for who: Dictionary in LillomonMaps.MAPS.paracuellos.npcs:
		if int(who.at[0]) < 34:
			continue
		people += 1
		var at := Vector2i(who.at[0], who.at[1])
		assert_true(Reach.beside(free, at), "%s is walked up to" % who.id)
		for one: Array in who.get("team", []):
			assert_between(int(one[1]), 18, 19, "%s fights at the town's levels" % who.id)
		if who.has("team"):
			assert_eq(who.pays, 0.1, "%s pays a branch's share" % who.id)
			for language: String in ["es", "en"]:
				for part: String in ["", "_lost", "_after"]:
					assert_false(LillomonTexts.for_language(language).lines(who.id + part).is_empty(), "%s%s in %s" % [who.id, part, language])
	assert_eq(people, 6)
