extends GutTest
## Coslada, from the wetland to the station: games kept on its older ground, and what has to be seen in it.

const MAPS := ["humedal", "puerto", "casco", "valleaguado", "estacion"]
const TILE := 32


func _old(map: String) -> Array:
	return JSON.parse_string(FileAccess.get_file_as_string("res://tests/fixtures/maps_0_21_coslada.json"))[map].rows


func _kept(map: String, at: Vector2i) -> LillomonSave:
	var kept := LillomonSave.new()
	kept.party = [LillomonMonster.new("ciguin", 9)]
	kept.flags["rival"] = true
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
				if LillomonMaps.walkable(map, at):
					assert_eq(save.at, at, "%s %s does not move" % [map, at])
				else:
					assert_true(reached.has(save.at), "%s %s can walk out from %s" % [map, at, save.at])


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


func test_the_square_has_its_round_town_hall_and_its_own_paving() -> void:
	var hall := _building("casco", "ayuntamiento_coslada")
	assert_eq(hall.size.x, 7)
	for map: String in LillomonMaps.MAPS:
		if map != "casco":
			assert_true(_building(map, "ayuntamiento_coslada").is_empty(), "nobody else has it: %s" % map)
		var paving: String = LillomonMaps.MAPS[map].get("paving", "")
		assert_true(paving == "" or load("res://assets/tiles/%s.png" % paving).get_size() == Vector2.ONE * LillomonWorld.PAVING_TILES * TILE, "%s lays a whole pattern" % map)
	assert_eq(LillomonMaps.MAPS.casco.get("paving", ""), "losas")


func test_the_woman_looks_up_from_her_roundabout_west_of_the_library() -> void:
	var pieces: Array = LillomonMaps.MAPS.valleaguado.over
	var statue: Dictionary = pieces.filter(func(p: Dictionary) -> bool: return p.picture == "mujer_coslada")[0]
	var ring: Dictionary = pieces.filter(func(p: Dictionary) -> bool: return p.picture == "rotonda_mujer")[0]
	var woman := Vector2i(statue.foot[0], statue.foot[1])
	assert_true(Rect2i(ring.floor[0], ring.floor[1], 8, 4).has_point(woman), "in the middle of the road that goes round her")
	assert_lt(woman.x, _building("valleaguado", "biblioteca").at.x + 6)
	for y in range(5, 9):
		for x in range(1, 9):
			var at := Vector2i(x, y)
			assert_eq(LillomonMaps.walkable("valleaguado", at), at not in [woman, woman + Vector2i.RIGHT, Vector2i(7, 8)], "%s" % at)
	for exit: Dictionary in LillomonMaps.MAPS.valleaguado.exits:
		if exit.to == "casco":
			assert_eq(int(exit.at[0]), 0, "she is the first thing met on leaving the old town")
	assert_eq(LillomonMaps.sign_at("valleaguado", Vector2i(7, 8)), "sign_mujer")


func test_the_lake_lies_between_the_library_and_the_shopping_centre_and_is_crossed_by_its_deck() -> void:
	var library := _building("valleaguado", "biblioteca")
	var shops := _building("valleaguado", "rambla")
	for y in range(10, 16):
		for x: int in [13, 14]:
			assert_eq(LillomonTiles.ground("valleaguado", Vector2i(x, y)), "boards")
			assert_true(LillomonMaps.walkable("valleaguado", Vector2i(x, y)), "the deck is a way across at %d,%d" % [x, y])
	assert_eq(LillomonTiles.ground("valleaguado", Vector2i(12, 12)), "water")
	assert_eq(LillomonTiles.ground("valleaguado", Vector2i(15, 12)), "water")
	assert_true(library.at.x + library.size.x < 13 and shops.at.x > 14)


func test_the_station_is_shared_by_two_towns_and_the_bridge_leaves_to_the_east() -> void:
	assert_false(_building("estacion", "estacion_sanfernando").is_empty())
	assert_false(_building("estacion", "estacion_vieja").is_empty())
	var bridge := LillomonMaps.exit_at("estacion", Vector2i(21, 4))
	assert_eq(bridge.to, "berrocales")
	for x in [18, 19, 20]:
		assert_true(LillomonMaps.walkable("estacion", Vector2i(x, 4)), "along the platform")


func test_the_wetland_is_a_dry_meadow_with_a_pool_and_rows_of_pines() -> void:
	assert_true(LillomonMaps.MAPS.humedal.get("dry", false))
	var world := LillomonWorld.new()
	add_child_autofree(world)
	world.show_map("humedal", Vector2i(12, 9))
	assert_eq(world._straw("grass"), LillomonWorld.STRAW)
	assert_eq(world._straw("water"), Color.WHITE)
	world.show_map("granja", Vector2i(11, 12))
	assert_eq(world._straw("grass"), Color.WHITE, "the farm next door stays green")


func test_the_lagoon_of_the_humedal_is_crossed_on_boards_past_the_hide_and_the_storks() -> void:
	var rows := LillomonMaps.rows("humedal")
	var water := 0
	for y in rows.size():
		for x in str(rows[y]).length():
			water += int(LillomonTiles.ground("humedal", Vector2i(x, y)) == "water")
	assert_gt(water, 50, "a lagoon, not a puddle")
	for y in range(6, 14):
		for x: int in [10, 11]:
			assert_eq(LillomonTiles.ground("humedal", Vector2i(x, y)), "boards", "the way from the farm goes over it")
	assert_false(_building("humedal", "observatorio_aves").is_empty())
	assert_eq(LillomonTiles.ground("humedal", Vector2i(15, 8)), "water", "the hide stands in the water")
	assert_eq(LillomonMaps.look("humedal", LillomonMaps.tile("humedal", Vector2i(9, 6)), ""), "nido_ciguena")
	for spot: Array in [[Vector2i(9, 6), "look_nido"], [Vector2i(15, 8), "look_observatorio"], [Vector2i(15, 17), "look_cometa"], [Vector2i(5, 4), "look_porteria"]]:
		assert_eq(LillomonMaps.sign_at("humedal", spot[0]), spot[1])


func test_the_dry_rim_of_the_lagoon_lies_round_its_water() -> void:
	var laid: Dictionary = LillomonMaps.MAPS.humedal.over.filter(func(p: Dictionary) -> bool: return p.picture == "orilla_humedal")[0]
	var rim: Image = load("res://assets/buildings/orilla_humedal.png").get_image()
	for y in range(6, 13):
		for x in range(4, 18):
			var middle := (Vector2i(x, y) - Vector2i(laid.floor[0], laid.floor[1])) * TILE + Vector2i.ONE * TILE / 2
			if LillomonTiles.ground("humedal", Vector2i(x, y)) in ["water", "boards"]:
				assert_lt(rim.get_pixelv(middle).a, 0.5, "no mud over the water or the boards at %d,%d" % [x, y])


func test_the_new_fights_can_be_walked_past_and_stay_under_the_first_leader() -> void:
	var leader := LillomonMaps.LEADER_BASE
	for who: Array in [["humedal", "pinera", 5], ["humedal", "cometa", 5], ["puerto", "petanca", 6], ["puerto", "ciclista_puerto", 6], ["casco", "musico", 7],
			["casco", "repartidor_casco", 7], ["valleaguado", "patos", 8], ["valleaguado", "cinefila", 8], ["estacion", "mozo_nave", 8], ["estacion", "jardinera_estacion", 8]]:
		var n: Dictionary = LillomonMaps.npc(who[0], who[1])
		assert_false(n.is_empty(), "%s is there" % who[1])
		if n.is_empty():
			continue
		assert_true(LillomonMaps.trainers().has(n.id))
		assert_false(LillomonMaps.npc("realsitio", "hilaria").needs.has(n.id), "nobody asks for %s" % n.id)
		for one: Array in n.team:
			assert_lte(int(one[1]), int(who[2]))
			assert_lt(int(one[1]), leader)


func test_the_fourth_child_stands_on_the_paving_by_the_pond_in_nobody_s_way() -> void:
	var adela := LillomonMaps.npc("puerto", "adela")
	var at := Vector2i(adela.at[0], adela.at[1])
	assert_eq(at, Vector2i(9, 14))
	assert_eq(LillomonMaps.tile("puerto", at), "x", "the paved corner south-east of the pond")
	assert_eq(LillomonMaps.MAPS.puerto.npcs.filter(func(n: Dictionary) -> bool: return n.at == adela.at or n.get("walks", []) == adela.at).size(), 1, "nobody else's tile")
	assert_eq(LillomonMaps.MAPS.puerto.npcs.filter(func(n: Dictionary) -> bool: return n.get("grade", false)).map(func(n: Dictionary) -> String: return n.id), ["adela"], "the pond is hers alone")
	assert_false(LillomonMaps.MAPS.puerto.has("over"), "nothing hangs over her")
	assert_eq(LillomonMaps.tile("puerto", at + Vector2i.DOWN), "x", "nothing tall stands in front of her")
	var reached := _reached("puerto")
	var size := LillomonMaps.size("puerto")
	for y in size.y:
		for x in size.x:
			if LillomonMaps.walkable("puerto", Vector2i(x, y)):
				assert_true(reached.has(Vector2i(x, y)), "%d,%d is still walked to with her there" % [x, y])
	for side: Vector2i in [Vector2i.RIGHT, Vector2i.DOWN, Vector2i.UP]:
		assert_true(reached.has(at + side), "she is walked up to from the paving")
	assert_true(ResourceLoader.exists("res://assets/actors/adela.png") and ResourceLoader.exists("res://assets/portraits/adela.png"))
	var sheet: Texture2D = load("res://assets/actors/adela.png")
	var arturo: Texture2D = load("res://assets/actors/arturo.png")
	assert_eq(sheet.get_size(), arturo.get_size())
	var stands := sheet.get_image().get_region(Rect2i(0, 0, 32, 64)).get_used_rect()
	assert_eq(stands.size.y, arturo.get_image().get_region(Rect2i(0, 0, 32, 64)).get_used_rect().size.y, "as small as the smallest of them")



func test_the_children_are_spread_one_to_a_place_and_each_is_walked_up_to() -> void:
	var gabriel := LillomonMaps.npc("estacion", "gabriel")
	var amaya := LillomonMaps.npc("trebol", "amaya")
	assert_eq(LillomonMaps.tile("estacion", Vector2i(gabriel.at[0], gabriel.at[1])), ".", "on the green before the station")
	var library := Vector2i.ZERO
	for at: String in LillomonMaps.MAPS.trebol.pictures:
		if LillomonMaps.MAPS.trebol.pictures[at] == "biblioteca_real_7":
			library = Vector2i(int(at.get_slice(",", 0)), int(at.get_slice(",", 1)))
	var door := Vector2i.ZERO
	for x in range(library.x, library.x + 7):
		if LillomonMaps.tile("trebol", Vector2i(x, library.y + 4)) == "D":
			door = Vector2i(x, library.y + 4)
	assert_eq(Vector2i(amaya.at[0], amaya.at[1]), door + Vector2i(-1, 1), "beside the library's door, not before it")
	for place: Array in [["estacion", gabriel], ["trebol", amaya]]:
		var map: String = place[0]
		var who: Dictionary = place[1]
		var at := Vector2i(who.at[0], who.at[1])
		var reached := _reached(map)
		for side: Vector2i in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
			if LillomonMaps.walkable(map, at + side):
				assert_true(reached.has(at + side), "%s is walked round in %s" % [who.id, map])
		assert_eq(LillomonMaps.MAPS[map].npcs.filter(func(n: Dictionary) -> bool: return n.at == who.at).size(), 1, "nobody else's tile")
		assert_eq(LillomonMaps.MAPS[map].npcs.filter(func(n: Dictionary) -> bool: return n.get("grade", false)).size(), 1, "the only one of them in %s" % map)
		for thing: Dictionary in LillomonMaps.MAPS[map].npcs + LillomonMaps.MAPS[map].signs:
			var spot := Vector2i(thing.at[0], thing.at[1])
			assert_true([Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT].any(func(side: Vector2i) -> bool: return reached.has(spot + side)), "%s of %s is still reached" % [thing.get("id", thing.get("text", "")), map])
	assert_true(LillomonMaps.npc("realsitio", "amaya").is_empty() and LillomonMaps.npc("puerto", "gabriel").is_empty(), "and nobody is in two places")
