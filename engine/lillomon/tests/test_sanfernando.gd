extends GutTest
## La Cañada and San Fernando: games kept on their older ground, and what has to be seen in them.

const MAPS := ["canada", "realsitio"]
const TILE := 32


func _old(map: String) -> Array:
	return JSON.parse_string(FileAccess.get_file_as_string("res://tests/fixtures/maps_0_21_sanfernando.json"))[map].rows


func _kept(map: String, at: Vector2i, opened := "") -> LillomonSave:
	var kept := LillomonSave.new()
	kept.party = [LillomonMonster.new("ciguin", 9)]
	kept.flags["rival"] = true
	if opened != "":
		kept.flags[LillomonMaps.OPENED + opened] = true
	var d := kept.to_dict()
	d["map"] = map
	d["x"] = at.x
	d["y"] = at.y
	d["rest"] = [map, at.x, at.y]
	return LillomonSave.from_dict(d)


## Every tile that can be walked to from the exits, with the obstacles closed.
func _reached(map: String) -> Dictionary:
	var shut: Array = LillomonMaps.obstacles(map).map(func(o: Dictionary) -> Vector2i: return Vector2i(o.at[0], o.at[1]))
	var seen := {}
	var queue: Array = []
	for exit: Dictionary in LillomonMaps.MAPS[map].exits:
		if LillomonMaps.exit_open(exit, []):
			queue.append(Vector2i(exit.at[0], exit.at[1]))
	while not queue.is_empty():
		var here: Vector2i = queue.pop_back()
		if seen.has(here) or shut.has(here):
			continue
		seen[here] = true
		for side: Vector2i in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
			if LillomonMaps.can_step(map, here, here + side):
				queue.append(LillomonMaps.landing(map, here + side))
	return seen


func test_a_game_kept_on_the_older_ground_goes_on_in_the_same_place() -> void:
	for map: String in MAPS:
		var rows := _old(map)
		var reached := _reached(map)
		for y in rows.size():
			for x in str(rows[y]).length():
				if not LillomonMaps.WALKABLE.contains(str(rows[y])[x]):
					continue
				var at := Vector2i(x, y)
				var save := _kept(map, at)
				assert_eq(save.map, map, "%s %s opens in its own map" % [map, at])
				assert_true(LillomonMaps.stands(map, save.at, save.flags), "%s %s stands on open ground" % [map, at])
				assert_eq(save.rest_map, map, "%s %s still rests there" % [map, at])
				if LillomonMaps.walkable(map, at) and not LillomonMaps.shut_in(map, at, save.flags):
					assert_eq(save.at, at, "%s %s does not move" % [map, at])
				else:
					assert_true(reached.has(save.at), "%s %s can walk out from %s" % [map, at, save.at])


func test_a_game_kept_behind_the_opened_bramble_stays_there() -> void:
	var prize := Vector2i(27, 1)
	assert_eq(_kept("canada", prize, "zarza_canada").at, prize)


func test_everybody_everything_and_every_sign_is_reached_and_seen() -> void:
	for map: String in MAPS:
		var reached := _reached(map)
		var spots := {}
		for n: Dictionary in LillomonMaps.MAPS[map].npcs:
			spots[n.id] = Vector2i(n.at[0], n.at[1])
			if n.has("walks"):
				spots[n.id + " far"] = Vector2i(n.walks[0], n.walks[1])
		for s: Dictionary in LillomonMaps.MAPS[map].signs:
			spots[s.text] = Vector2i(s.at[0], s.at[1])
		for f: Dictionary in LillomonMaps.finds(map):
			if f.id != "find_zarza":
				spots[f.id] = Vector2i(f.at[0], f.at[1])
		for id: String in spots:
			var at: Vector2i = spots[id]
			assert_true([Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT, Vector2i.ZERO].any(func(d: Vector2i) -> bool: return reached.has(at + d)), "%s of %s is reached" % [id, map])
			for b: Dictionary in LillomonTiles.buildings(map):
				var art: Texture2D = load(b.picture)
				var foot: int = (b.at.y + b.size.y) * TILE
				var box := Rect2(b.at.x * TILE, foot - art.get_height(), art.get_width(), art.get_height())
				assert_false((at.y + 1) * TILE < foot and box.has_point(Vector2(at) * TILE + Vector2(TILE / 2.0, TILE / 2.0)), "%s of %s is not behind %s" % [id, map, b.picture.get_file()])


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
	for name: String in ["biblioteca_real_7", "casa_cultura_torrejon_8", "tejedores_6"]:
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
