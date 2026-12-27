extends GutTest
## Games kept on the river to Rivas, its lagoon and its cliffs, as they were in 0.20 and 0.21, go on in today's.

const KEPT_MAPS := "res://tests/fixtures/rivas_0_21.json"
const SEVEN := ["pano", "chatarra", "maqueta", "cantil", "claustro", "yeso", "hogaza"]
const SCORES := {
	"with the boat": {"stamps": SEVEN, "flags": {"has_barca": true}, "goal": "goal_rivas"},
	"in Rivas": {"stamps": SEVEN, "flags": {"has_barca": true, "seen_riosur": true, "seen_rivas": true, "opened_carrizo_riosur": true, "beat_fotografo": true}, "goal": "goal_carrizo"},
	"with the shears": {"stamps": SEVEN + ["carrizo"], "flags": {"has_barca": true, "seen_rivas": true, "opened_carrizo_riosur": true, "opened_cortado_cantiles": true, "beat_reme": true, "has_tijeras": true}, "goal": "goal_vallecas"},
}
const GROUND := ".,=-~xpoqkaziQng:D"
const WATER := "w"
## Ground only reached by opening something: whoever was kept there had opened it.
const BEHIND := {"riosur": [Rect2i(13, 15, 9, 3), "opened_carrizo_riosur"], "cantiles": [Rect2i(1, 1, 8, 5), "opened_cortado_cantiles"]}


func _kept(map: String, at: Vector2i, score: Dictionary) -> Dictionary:
	var save := LillomonSave.new()
	save.party = [LillomonMonster.new("anadon", 36), LillomonMonster.new("cabrasa", 35)]
	save.stamps = score.stamps.duplicate()
	save.flags = {"rival": true, "rematch": true, "sanfer": true, "has_bici": true, "has_linterna": true, "has_cana": true, "seen_mejorada": true, "seen_meco": true}
	save.flags.merge(score.flags)
	if BEHIND.has(map) and BEHIND[map][0].has_point(at):
		save.flags[BEHIND[map][1]] = true
	save.money = 654
	save.map = map
	save.at = at
	save.rest_map = "meco"
	save.rest_at = Vector2i(12, 12)
	save.note_owned()
	return save.to_dict()


## Everywhere come to from the exits of `map` that `save` may take, by foot and by boat, with what still
## bars the way left alone, walked backwards from none: a set of tiles.
func _in_reach(save: LillomonSave) -> Dictionary:
	var shut := {}
	for o: Dictionary in LillomonMaps.obstacles(save.map):
		if not save.flags.get(LillomonMaps.OPENED + str(o.id), false):
			shut[Vector2i(o.at[0], o.at[1])] = true
	var seen := {}
	var queue: Array = []
	for exit: Dictionary in LillomonMaps.MAPS[save.map].exits:
		if LillomonMaps.exit_open(exit, save.stamps, save.flags):
			queue.append(Vector2i(exit.at[0], exit.at[1]))
			seen[queue.back()] = true
	while not queue.is_empty():
		var here: Vector2i = queue.pop_front()
		for side: Vector2i in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
			var there := here + side
			if not seen.has(there) and not shut.has(there) and LillomonMaps.can_step(save.map, here, there, save.flags.get("has_barca", false)):
				seen[there] = true
				queue.append(there)
	return seen


func test_a_game_kept_on_any_tile_of_the_old_river_goes_on_there_also_afloat() -> void:
	var old: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(KEPT_MAPS))
	assert_eq(old.keys(), ["riosur", "rivas", "cantiles"])
	for map: String in old:
		var people := {}
		for who: Array in old[map].people:
			people[Vector2i(int(who[0]), int(who[1]))] = true
		for point: String in SCORES:
			var reach := {}
			var wrong: Array = []
			var tried := 0
			for y in old[map].rows.size():
				for x in str(old[map].rows[y]).length():
					var at := Vector2i(x, y)
					var tile: String = old[map].rows[y][x]
					if people.has(at) or not (GROUND.contains(tile) or (tile == WATER and map == "riosur")):
						continue
					tried += 1
					var kept := _kept(map, at, SCORES[point])
					var save := LillomonSave.from_dict(kept)
					if save.map != map or not LillomonMaps.stands(map, save.at, save.flags):
						wrong.append([at, "stands", save.map, save.at])
						continue
					if not reach.has(save.flags.size()):
						reach[save.flags.size()] = _in_reach(save)
					if not reach[save.flags.size()].has(save.at):
						wrong.append([at, "shut in", save.at])
					var now := save.to_dict()
					for key: String in kept:
						if key not in ["x", "y"] and kept[key] != now[key]:
							wrong.append([at, key])
					if save.goal()[0] != SCORES[point].goal:
						wrong.append([at, save.goal()])
			assert_gt(tried, 150, map)
			assert_eq(wrong, [], "%s, %s" % [map, point])


func test_a_game_kept_afloat_stays_on_the_water_it_was_on() -> void:
	var old: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(KEPT_MAPS))
	var moved := 0
	for y in range(5, 19):
		for x in range(2, 22):
			var at := Vector2i(x, y)
			if old.riosur.rows[y][x] != WATER or LillomonMaps.tile("riosur", at) != WATER or not LillomonMaps.npc_at("riosur", at).is_empty():
				continue
			var save := LillomonSave.from_dict(_kept("riosur", at, SCORES["in Rivas"]))
			moved += int(save.at != at)
	assert_eq(moved, 0)


func test_a_game_that_rested_by_the_old_lagoon_wakes_by_the_new_one() -> void:
	var old: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(KEPT_MAPS))
	for y in old.rivas.rows.size():
		for x in str(old.rivas.rows[y]).length():
			if not GROUND.contains(old.rivas.rows[y][x]):
				continue
			var kept := _kept("cantiles", Vector2i(10, 9), SCORES["in Rivas"])
			kept.rest = ["rivas", x, y]
			var save := LillomonSave.from_dict(kept)
			assert_eq(save.rest_map, "rivas")
			assert_true(LillomonMaps.walkable("rivas", save.rest_at), "(%d, %d)" % [x, y])


func test_the_goal_is_a_walk_away_from_every_place_of_the_river() -> void:
	for point: String in SCORES:
		for map: String in ["mejorada", "riosur", "rivas", "observatorio", "cantiles"]:
			var save := LillomonSave.from_dict(_kept(map, Vector2i.ZERO, SCORES[point]))
			save.map = map
			var to: Dictionary = LillomonAtlas.heading(save, map)
			assert_true(to.map == map or not to.exits.is_empty(), "%s, %s: a way toward %s" % [map, point, to.map])


func test_the_lagoon_has_its_cliffs_to_the_north_and_the_centre_and_its_elephants_to_the_south() -> void:
	var pictures: Dictionary = LillomonMaps.MAPS.rivas.pictures
	var row := {}
	for at: String in pictures:
		row[pictures[at]] = int(at.split(",")[1])
		assert_true(ResourceLoader.exists("res://assets/buildings/%s.png" % pictures[at]), pictures[at])
	for piece: Dictionary in LillomonMaps.MAPS.rivas.over:
		row[piece.picture] = int(piece.foot[1])
		assert_true(ResourceLoader.exists("res://assets/buildings/%s.png" % piece.picture), piece.picture)
	var jetty := 9
	assert_lt(row.tren_vapor, jetty)
	assert_lt(row.acantilado_13, jetty)
	assert_lt(row.iglesia_rivas_5, jetty)
	for south: String in ["centro_campillo_7", "elefantes_3", "observatorio_5", "puente_arganda_9"]:
		assert_gt(row[south], jetty, south)


func test_the_railway_bridge_hangs_over_the_boat_and_is_seen_through() -> void:
	var world := LillomonWorld.new()
	add_child_autofree(world)
	world.afloat = true
	world.show_map("riosur", Vector2i(10, 15))
	world._process(0.0)
	assert_eq(world.overhead.size(), 1)
	assert_gt(world.overhead[0].z_index, 0, "over whoever rows")
	assert_eq(world.overhead[0].modulate.a, 1.0)
	world.show_map("riosur", Vector2i(10, 20))
	world._process(0.0)
	assert_lt(world.overhead[0].modulate.a, 0.6, "and thin while the boat is beneath")


func test_the_faces_of_the_cliffs_are_gypsum_from_top_to_foot() -> void:
	assert_eq(LillomonMaps.look("cantiles", "^", ""), "cortado_yeso")
	for x in range(1, 27):
		for y in 3:
			var at := Vector2i(x, 5 + y)
			assert_eq(LillomonTiles.ground("cantiles", at), "talud")
			assert_eq(LillomonTiles.face_piece("cantiles", at).y, y + 1, "%s" % at)
	assert_eq(LillomonTiles.face_piece("cantiles", Vector2i(1, 5)).x / LillomonTiles.FACE_ACROSS, 1, "its left end is cut")
	assert_eq(LillomonTiles.face_piece("cantiles", Vector2i(26, 5)).x / LillomonTiles.FACE_ACROSS, 2, "and its right one")
	assert_eq(LillomonTiles.face_piece("cantiles", Vector2i(9, 5)).x / LillomonTiles.FACE_ACROSS, 0)
