extends GutTest
## Games saved by the versions people play, opened by this one.

var SAVE := "user://test-old-games-settings-%d.cfg" % OS.get_process_id()
const WAYS := [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]

var game: Node


func before_each() -> void:
	LilloSettings.redirect = SAVE
	LilloSettings.wipe(SAVE)


func after_each() -> void:
	LilloSettings.wipe(SAVE)
	LilloSettings.redirect = ""


func _written(name: String) -> Variant:
	return JSON.parse_string(FileAccess.get_file_as_string("res://tests/fixtures/%s.json" % name))


## True when somebody who stands on `at` of `map` with the boat can walk to a way out.
func _gets_out(map: String, at: Vector2i, out: Dictionary) -> bool:
	if not out.has(map):
		out[map] = {}
	if out[map].has(at):
		return out[map][at]
	var seen := {at: true}
	var queue := [at]
	var found := false
	while not queue.is_empty() and not found:
		var here: Vector2i = queue.pop_back()
		for d: Vector2i in WAYS:
			var next := here + d
			if seen.has(next) or not LillomonMaps.can_step(map, here, next, true):
				continue
			next = LillomonMaps.landing(map, next)
			if seen.has(next):
				continue
			if not LillomonMaps.exit_at(map, next).is_empty() or out[map].get(next, false):
				found = true
				break
			seen[next] = true
			queue.append(next)
	if found:
		out[map][at] = true
	return found


## The ground of 0.20.1, which 0.21.0 kept: every tile somebody could be standing on.
func test_a_game_saved_on_any_tile_of_an_older_version_opens_on_ground_that_leads_somewhere() -> void:
	var ground: Dictionary = _written("ground_0_20_1")
	var party := [LillomonMonster.new("ciguin", 30).to_dict()]
	var wrong := []
	var out := {}
	for map: String in ground:
		var rows: Array = ground[map]
		for y in rows.size():
			for x in str(rows[y]).length():
				if rows[y][x] != ".":
					continue
				var save := LillomonSave.from_dict({"version": 2, "party": party, "flags": {"rival": true, "has_barca": true, LillomonSave.DEAL_HELD: true}, "map": map, "x": x, "y": y})
				if not LillomonMaps.stands(save.map, save.at, save.flags) or not _gets_out(save.map, save.at, out):
					wrong.append([map, x, y, save.map, save.at])
	assert_eq(wrong, [])


func test_a_game_of_0_20_1_opens_whole_and_walks_on() -> void:
	var old: Dictionary = _written("save_0_20_1")
	LilloSettings.write(LillomonSave.KEY, old)
	game = load("res://main.tscn").instantiate()
	game.texts = LillomonTexts.for_language("es")
	add_child_autofree(game)
	await get_tree().process_frame
	game._open_slot(0)
	assert_true(game.in_world)
	var save: LillomonSave = game.save
	assert_eq(save.party.map(func(m: LillomonMonster) -> Array: return [m.species, m.level]), [["acequion", 44], ["hornazo", 43], ["relampardal", 42], ["murallon", 42]])
	assert_eq(save.party[1].hp, 12)
	assert_eq(save.box.size(), 1)
	assert_eq([save.hero, save.difficulty, save.money], ["chico", "hard", 812])
	assert_eq(save.stamps, Array(old.stamps))
	assert_eq(save.bag, {"pipas": 3, "tortilla": 2})
	for flag: String in old.flags:
		assert_eq(save.flags.get(flag), old.flags[flag], flag)
	assert_eq(save.map, "riosur", "in the boat, where it was left")
	assert_lte((save.at - Vector2i(int(old.x), int(old.y))).length(), 1.0)
	assert_true(game.world.on_water())
	for d: Vector2i in WAYS:
		game.world._try_step(d)
		if game.world.moving:
			break
	assert_true(game.world.moving, "and it rows on")
	while game.world.moving:
		await get_tree().process_frame
	game._keep()
	assert_eq(LillomonSave.load_from().at, game.world.player_at)


func test_a_game_kept_on_a_tile_that_is_now_a_door_or_a_wall_wakes_beside_it() -> void:
	var party := [{"species": "cangrillo", "level": 30}]
	for spot: Array in [["albufera", 1, 1], ["albufera", 1, 2], ["albufera", 1, 3], ["albufera", 1, 4], ["paracuellos", 12, 3], ["rivas", 24, 16]]:
		for stamps: Array in [[], ["pano", "chatarra", "maqueta", "cantil", "claustro", "yeso", "hogaza", "carrizo", "barrio"]]:
			var save := LillomonSave.from_dict({"version": 2, "party": party, "stamps": stamps, "flags": {"rival": true}, "map": spot[0], "x": spot[1], "y": spot[2]})
			assert_eq(save.map, spot[0], "the place is kept")
			assert_true(LillomonMaps.stands(save.map, save.at, save.flags), "%s wakes on ground" % [spot])
			assert_true(LillomonMaps.exit_at(save.map, save.at).is_empty(), "%s does not wake on a way out, open or shut" % [spot])


func test_a_game_kept_in_meco_before_it_grew_at_the_top_wakes_on_the_same_spot() -> void:
	var party := [{"species": "cangrillo", "level": 30}]
	var grew: Vector2i = LillomonSave.GROWN.meco[1]
	for spot: Vector2i in [Vector2i(10, 7), Vector2i(14, 17), Vector2i(3, 28)]:
		var old := LillomonSave.from_dict({"version": 6, "party": party, "flags": {"rival": true}, "map": "meco", "x": spot.x, "y": spot.y, "rest": ["meco", spot.x, spot.y]})
		assert_eq([old.map, old.at], ["meco", spot + grew], "the same paving, as many rows further down as were added")
		assert_eq([old.rest_map, old.rest_at], ["meco", spot + grew], "and where the team rested")
		var again := LillomonSave.from_dict(old.to_dict())
		assert_eq(again.at, spot + grew, "written again, it is not moved twice")


func _stands_by(map: String, at: Vector2i, picture: String) -> bool:
	for building: Dictionary in LillomonTiles.buildings(map):
		if str(building.picture).ends_with("/%s.png" % picture):
			return Rect2i(building.at, building.size).grow(3).has_point(at)
	return false


func test_a_game_kept_in_the_old_town_before_it_grew_wakes_by_the_same_building() -> void:
	var party := [{"species": "cangrillo", "level": 50}]
	var flags := {"rival": true, "beat_sereno": true, "league_champion": true}
	var north := LillomonSave.from_dict({"version": 7, "party": party, "flags": flags, "map": "guadalajara", "x": 8, "y": 9, "rest": ["guadalajara", 8, 17]})
	var door: Dictionary = LillomonMaps.MAPS.guadalajara.exits.filter(func(e: Dictionary) -> bool: return e.to == "patio_leones")[0]
	assert_eq([north.map, north.at], ["guadalajara", Vector2i(door.at[0], door.at[1] + 1)], "before the palace door, as it was")
	assert_eq(north.rest_map, "guadalajara")
	assert_true(_stands_by("guadalajara", north.rest_at, "ayuntamiento_guadalajara_7"), "and the team rested before the town hall")
	var again := LillomonSave.from_dict(north.to_dict())
	assert_eq([again.map, again.at, again.rest_at], [north.map, north.at, north.rest_at], "written again, it is not moved twice")
	for kept: Array in [[Vector2i(18, 5), "alcazar_ruinas_6"], [Vector2i(8, 17), "ayuntamiento_guadalajara_7"], [Vector2i(27, 16), "concatedral_8"], [Vector2i(7, 24), "mercado_abastos_5"],
			[Vector2i(31, 7), "torreon_alamin_3"], [Vector2i(25, 20), "abside_3"], [Vector2i(3, 26), "torreon_cinco_3"]]:
		var save := LillomonSave.from_dict({"version": 7, "party": party, "flags": flags, "map": "guadalajara", "x": kept[0].x, "y": kept[0].y})
		assert_eq(save.map, "guadalajara", "%s stays in the north of the town" % [kept])
		assert_true(_stands_by("guadalajara", save.at, kept[1]), "%s wakes by %s, at %s" % [kept[0], kept[1], save.at])


func test_a_game_kept_in_the_south_of_the_old_town_wakes_on_the_main_street_s_map() -> void:
	var party := [{"species": "cangrillo", "level": 50}]
	var flags := {"rival": true, "beat_sereno": true, "league_champion": true}
	var church := LillomonSave.from_dict({"version": 7, "party": party, "flags": flags, "map": "guadalajara", "x": 11, "y": 29, "rest": ["guadalajara", 27, 26]})
	assert_eq([church.map, church.at], ["calle_mayor", Vector2i(12, 30)], "before the door of the half church, as it was")
	assert_eq(church.rest_map, "calle_mayor", "and where the team rested moved with it")
	assert_true(_stands_by("calle_mayor", church.rest_at, "templete_blanco_3"))
	for kept: Array in [[Vector2i(27, 26), "templete_blanco_3"], [Vector2i(22, 25), "neptuno_3"], [Vector2i(35, 27), "fuente_corona_3"], [Vector2i(35, 20), "puerta_bejanque_3"]]:
		var save := LillomonSave.from_dict({"version": 7, "party": party, "flags": flags, "map": "guadalajara", "x": kept[0].x, "y": kept[0].y})
		assert_eq(save.map, "calle_mayor", "%s is on the main street's map now" % [kept])
		assert_true(_stands_by("calle_mayor", save.at, kept[1]), "%s wakes by %s, at %s" % [kept[0], kept[1], save.at])
	var way := LillomonSave.from_dict({"version": 7, "party": party, "flags": flags, "map": "guadalajara", "x": 38, "y": 29})
	assert_eq(way.map, "calle_mayor")
	assert_lte(absi(way.at.x - LillomonMaps.size("calle_mayor").x), 4, "who stood by the way to the promenade still does")
	for y in range(1, 32):
		for x in 40:
			var save := LillomonSave.from_dict({"version": 7, "party": party, "flags": flags, "map": "guadalajara", "x": x, "y": y})
			assert_true(save.map in ["guadalajara", "calle_mayor"], "%d, %d stays in the town" % [x, y])
			assert_true(LillomonMaps.stands(save.map, save.at, save.flags), "%d, %d wakes on ground: %s %s" % [x, y, save.map, save.at])
			assert_true(LillomonMaps.exit_at(save.map, save.at).is_empty(), "%d, %d wakes on no way out" % [x, y])
			assert_false(LillomonMaps.shut_in(save.map, save.at, save.flags), "%d, %d is not shut in" % [x, y])
	var fresh := LillomonSave.from_dict({"version": LillomonSave.VERSION, "party": party, "flags": flags, "map": "guadalajara", "x": 12, "y": 9})
	assert_eq([fresh.map, fresh.at], ["guadalajara", Vector2i(12, 9)], "a game written now is left where it is")


func test_a_game_kept_in_torrejon_before_it_grew_wakes_on_the_same_spot_of_its_centre() -> void:
	var party := [{"species": "cangrillo", "level": 16}]
	var held := ["pano", "chatarra"]
	var square := LillomonSave.from_dict({"version": 7, "party": party, "flags": {"rival": true}, "stamps": held, "map": "torrejon", "x": 12, "y": 12, "rest": ["torrejon", 4, 20]})
	assert_eq([square.map, square.at], ["torrejon", Vector2i(18, 19)], "under the fountain of the square, as it was")
	assert_eq(LillomonMaps.tile("torrejon", Vector2i(18, 18)), "F")
	assert_eq([square.rest_map, square.rest_at], ["torrejon", Vector2i(11, 27)], "and the team rested beside the vet, who stands where it did")
	assert_true(_stands_by("torrejon", square.rest_at, "vet_4"))
	var again := LillomonSave.from_dict(square.to_dict())
	assert_eq([again.map, again.at, again.rest_at], [square.map, square.at, square.rest_at], "written again, it is not moved twice")
	for version: int in [6, 7]:
		for kept: Array in [[Vector2i(8, 9), "ayuntamiento_torrejon_8"], [Vector2i(21, 9), "iglesia_torrejon_7"], [Vector2i(21, 20), "estacion_torrejon_7"], [Vector2i(9, 20), "shop_4"], [Vector2i(27, 8), "casa_4"]]:
			var save := LillomonSave.from_dict({"version": version, "party": party, "flags": {"rival": true}, "stamps": held, "map": "torrejon", "x": kept[0].x, "y": kept[0].y})
			assert_eq(save.map, "torrejon")
			assert_true(_stands_by("torrejon", save.at, kept[1]), "%s wakes by %s, at %s" % [kept[0], kept[1], save.at])


func test_no_game_kept_in_the_old_torrejon_wakes_past_the_way_that_asks_for_a_stamp() -> void:
	var party := [{"species": "cangrillo", "level": 16}]
	for y in 25:
		for x in 32:
			var save := LillomonSave.from_dict({"version": 7, "party": party, "flags": {"rival": true}, "stamps": ["pano", "chatarra"], "map": "torrejon", "x": x, "y": y, "rest": ["torrejon", x, y]})
			if save.map != "torrejon" or save.rest_map != "torrejon" or not LillomonMaps.walkable("torrejon", save.at) or LillomonMaps.exit_at("torrejon", save.at).has("stamp"):
				fail_test("%d,%d wakes on %s %s, rested on %s" % [x, y, save.map, save.at, save.rest_map])
				return
	pass_test("every tile of the old map wakes in the centre")
	var lane := LillomonSave.from_dict({"version": 7, "party": party, "flags": {"rival": true}, "stamps": ["pano", "chatarra"], "map": "torrejon", "x": 30, "y": 8})
	assert_eq([lane.map, lane.at], ["torrejon", Vector2i(36, 15)], "who stood by the old way to the lane stands on the same road, a map short of the gate")
	assert_false(LillomonMaps.exit_open(LillomonMaps.exit_at("torrejon_este", Vector2i(33, 8)), lane.stamps), "and the gate is still shut to it")



func test_a_game_kept_on_a_way_out_stays_and_one_carried_onto_it_by_a_map_that_grew_wakes_beside_it() -> void:
	var party := [{"species": "cangrillo", "level": 50}]
	var flags := {"rival": true, "has_barca": true, "beat_sereno": true, "league_champion": true}
	for map: String in LillomonMaps.MAPS:
		flags[LillomonAtlas.SEEN + map] = true
	var stamps := ["pano", "chatarra", "maqueta", "cantil", "claustro", "yeso", "hogaza", "carrizo", "barrio"]
	var ways := 0
	for map: String in LillomonMaps.MAPS:
		for exit: Dictionary in LillomonMaps.MAPS[map].exits:
			var at := Vector2i(exit.at[0], exit.at[1])
			var save := LillomonSave.from_dict({"version": LillomonSave.VERSION, "party": party, "flags": flags, "stamps": stamps, "map": map, "x": at.x, "y": at.y})
			if not LillomonMaps.stands(map, at, flags) or LillomonMaps.tile(map, at) == "D" or LillomonMaps.shut_in(map, at, flags):
				continue
			ways += 1
			assert_eq([save.map, save.at], [map, at], "%s %s: who was kept on a way out goes on there" % [map, at])
	assert_gt(ways, 100)
	var carried := 0
	for map: String in LillomonSave.GROWN:
		var before := int(LillomonSave.GROWN[map][0]) - 1
		var size := LillomonMaps.size(map)
		for y in size.y:
			for x in size.x:
				var save := LillomonSave.from_dict({"version": before, "party": party, "flags": flags, "stamps": stamps, "map": map, "x": x, "y": y})
				carried += 1
				assert_true(LillomonMaps.exit_at(save.map, save.at).is_empty(), "%s %d, %d of format %d wakes on no way out: %s %s" % [map, x, y, before, save.map, save.at])
				assert_true(LillomonMaps.stands(save.map, save.at, save.flags), "%s %d, %d wakes on ground" % [map, x, y])
	assert_gt(carried, 1000)
