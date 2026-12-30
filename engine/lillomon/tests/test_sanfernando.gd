extends "res://tests/town_test.gd"
## La Cañada and San Fernando: games kept on their older ground, and what has to be seen in them.

const MAPS := ["canada", "realsitio"]


func _old(map: String) -> Array:
	return JSON.parse_string(FileAccess.get_file_as_string("res://tests/fixtures/maps_0_21_sanfernando.json"))[map].rows


func test_a_game_kept_on_the_older_ground_of_san_fernando_goes_on_in_the_same_place() -> void:
	for map: String in MAPS:
		stays_on_the_older_ground(map, _old(map), reached_at_first(map))


func test_a_game_kept_behind_the_opened_bramble_stays_there() -> void:
	var prize := Vector2i(27, 1)
	assert_eq(reopened("canada", prize, {LillomonMaps.OPENED + "zarza_canada": true}).at, prize)


func test_everybody_everything_and_every_sign_of_san_fernando_is_reached_and_seen() -> void:
	for map: String in MAPS:
		reached_and_seen(map, reached_at_first(map), ["find_zarza"])


func _building(map: String, picture: String) -> Dictionary:
	for b: Dictionary in LillomonTiles.buildings(map):
		if b.picture.get_file().begins_with(picture):
			return b
	return {}


func test_the_drove_road_runs_north_to_south_with_the_hospital_south_of_the_street() -> void:
	var size := LillomonMaps.size("canada")
	for y in size.y:
		for x in range(10, 14):
			assert_eq(LillomonTiles.ground("canada", Vector2i(x, y)), "sand", "the drove road goes on at %d,%d" % [x, y])
	assert_gt(int(_building("canada", "hospital").at.y), 7)


func test_the_real_site_goes_from_the_factory_to_the_river() -> void:
	var factory := _building("realsitio", "real_fabrica")
	assert_eq(factory.size.x, 11, "the front is the longest in town")
	var king := Vector2i.ZERO
	var trees: Array = []
	for y in LillomonMaps.size("realsitio").y:
		for x in LillomonMaps.size("realsitio").x:
			if LillomonMaps.tile("realsitio", Vector2i(x, y)) == "S":
				king = Vector2i(x, y)
			elif LillomonMaps.tile("realsitio", Vector2i(x, y)) == "A":
				trees.append(Vector2i(x, y))
	assert_gt(king.x, factory.at.x + factory.size.x)
	assert_gte(trees.size(), 8, "the promenade goes between two rows of trees")
	for tree: Vector2i in trees:
		assert_gt(tree.x, king.x, "past the king")
	for x in range(14, 21):
		assert_true(LillomonMaps.walkable("realsitio", Vector2i(x, 6)), "a street joins the two squares")


func test_the_way_into_the_cave_stays_as_it_was() -> void:
	var rows := _old("realsitio")
	assert_eq(LillomonMaps.tile("realsitio", Vector2i(8, 13)), str(rows[13])[8])
	assert_eq(LillomonMaps.tile("realsitio", Vector2i(8, 12)), str(rows[12])[8])
	assert_eq(LillomonMaps.exit_at("realsitio", Vector2i(8, 13)).to, "subterranea")


func test_the_new_fights_can_be_walked_past() -> void:
	for who: Array in [["canada", "trashumante_novato"], ["canada", "corredor_urgencias"], ["realsitio", "hortelana_huerta"], ["realsitio", "patinadora_libertad"]]:
		var n: Dictionary = LillomonMaps.npc(who[0], who[1])
		assert_false(n.is_empty(), "%s is there" % who[1])
		if n.is_empty():
			continue
		assert_true(LillomonMaps.trainers().has(n.id))
		assert_false(LillomonMaps.npc("realsitio", "hilaria").needs.has(n.id))


func test_the_gardener_and_the_skater_fight_whoever_holds_the_first_stamp() -> void:
	for pair: Array in [["hortelana_espera", "hortelana_huerta"], ["patinadora_espera", "patinadora_libertad"]]:
		var waits: Dictionary = LillomonMaps.npc("realsitio", pair[0])
		var fights: Dictionary = LillomonMaps.npc("realsitio", pair[1])
		assert_eq(waits.at, fights.at, "the same person on the same tile")
		assert_true(LillomonMaps.present(waits, {}))
		assert_false(LillomonMaps.present(fights, {}), "%s only talks before the stamp" % pair[1])
		assert_false(LillomonMaps.present(waits, {"beat_hilaria": true}))
		assert_true(LillomonMaps.present(fights, {"beat_hilaria": true}))


func test_the_ring_road_leads_north_to_the_library_the_theatre_and_the_square_of_the_clover() -> void:
	for x: int in [31, 32]:
		assert_eq(LillomonMaps.exit_at("realsitio", Vector2i(x, 0)).get("to", ""), "trebol", "the ring road goes on north")
		assert_false(LillomonMaps.exit_at("realsitio", Vector2i(x, 0)).has("stamp"), "and asks for nothing")
	var town: Dictionary = LillomonMaps.MAPS.trebol
	var leads := {}
	for e: Dictionary in town.exits:
		leads[e.to] = true
		assert_true(LillomonMaps.walkable("realsitio", Vector2i(e.land[0], e.land[1])), "the way back lands on the road")
	assert_eq(leads.keys(), ["realsitio"], "a dead end")
	for name: String in ["biblioteca_real_7", "teatro_real_8", "tejedores_6"]:
		assert_true(town.pictures.values().has(name), "%s stands there" % name)
	assert_true(ResourceLoader.exists("res://assets/buildings/biblioteca_real_7.png"))
	var fountain := 0
	for row: String in town.rows:
		fountain += row.count("F")
	assert_eq(fountain, 1, "one fountain, in the square")
	for who: Dictionary in town.npcs:
		if who.get("grade", false):
			continue
		for one: Array in who.get("team", []):
			assert_between(int(one[1]), 8, 9, "%s fights at the levels of the town before its stamp" % who.id)
		if who.has("team"):
			assert_eq(who.pays, 0.1, "%s pays a branch's share" % who.id)
	assert_eq(LillomonAtlas.sheet_of("trebol"), LillomonAtlas.sheet_of("realsitio"))
	var save := LillomonSave.new()
	save.party = [LillomonMonster.new("cangrillo", 9)]
	save.flags = {"rival": true, "rematch": true}
	save.map = "realsitio"
	save.at = Vector2i(31, 1)
	var again := LillomonSave.from_dict(save.to_dict())
	assert_eq(again.at, Vector2i(31, 1), "a game kept at the north end of the ring road wakes on the same spot")
