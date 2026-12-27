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

