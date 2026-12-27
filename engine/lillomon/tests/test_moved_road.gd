extends GutTest
## Games kept on the maps of the road to Mejorada, as they were in 0.20 and 0.21, go on in today's.

const KEPT_MAPS := "res://tests/fixtures/maps_0_21.json"
const SCORES := {
	"with the first stamp": {"stamps": ["pano"], "flags": {}, "goal": "goal_mejorada", "whole": true},
	"in the town": {"stamps": ["pano"], "flags": {"seen_vega": true, "seen_olivar": true, "seen_mejorada": true, "beat_chatarrero": true}, "goal": "goal_stamp2"},
	"in the crypt's puzzle": {"stamps": ["pano"], "flags": {"seen_mejorada": true, "opened_bidon_cripta_1": true, "opened_bidon_cripta_2": true, "crossed_cripta": true, "beat_remachador": true}, "goal": "goal_stamp2"},
	"with the second stamp": {"stamps": ["pano", "chatarra"], "flags": {"seen_mejorada": true, "crossed_cripta": true, "beat_sole": true, "opened_zanja_olivar": true}, "goal": "goal_torrejon"},
	"with the boat": {"stamps": ["pano", "chatarra", "maqueta", "cantil", "claustro", "yeso", "hogaza"], "flags": {"seen_mejorada": true, "seen_meco": true, "has_bici": true, "has_linterna": true, "has_cana": true, "has_barca": true}, "goal": "goal_rivas", "whole": true},
}
## Ground only reached by opening something: whoever was kept there had opened it.
const BEHIND := {"olivar": [Rect2i(1, 11, 7, 3), "opened_zanja_olivar"], "lagunas": [Rect2i(12, 10, 5, 1), "opened_compuerta_lagunas"]}
const GROUND := ".,=-~xpoqkaziQng:D"


func _kept(map: String, at: Vector2i, score: Dictionary) -> Dictionary:
	var save := LillomonSave.new()
	save.party = [LillomonMonster.new("cangrillo", 16), LillomonMonster.new("latacol", 14)]
	save.stamps = score.stamps.duplicate()
	save.flags = {"rival": true, "rematch": true, "sanfer": true}
	save.flags.merge(score.flags)
	save.money = 321
	save.map = map
	save.at = at
	save.rest_map = "realsitio"
	save.rest_at = Vector2i(20, 16)
	save.note_owned()
	return save.to_dict()


## The first way out come to on foot from `at` that `save` may take toward its goal, walking round
## what lies or stands in the way. `good` are tiles already known to walk on.
func _walks_on(save: LillomonSave, good := {}) -> bool:
	var shut := {}
	for o: Dictionary in LillomonMaps.obstacles(save.map):
		if not save.flags.get(LillomonMaps.OPENED + str(o.id), false):
			shut[Vector2i(o.at[0], o.at[1])] = true
	for f: Dictionary in LillomonMaps.finds(save.map):
		if Vector2i(f.at[0], f.at[1]) != save.at:
			shut[Vector2i(f.at[0], f.at[1])] = true
	var ways: Array = LillomonAtlas.heading(save, save.map).exits
	var there: String = LillomonAtlas.heading(save, save.map).map
	if there == save.map:
		return true
	var seen := {save.at: true}
	var queue: Array = [save.at]
	while not queue.is_empty():
		var here: Vector2i = queue.pop_front()
		if ways.has(here) or good.has(here):
			return true
		for side: Vector2i in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
			if LillomonMaps.can_step(save.map, here, here + side):
				var to := LillomonMaps.landing(save.map, here + side)
				if not seen.has(to) and not shut.has(to):
					seen[to] = true
					queue.append(to)
	return false


func test_a_game_kept_on_any_tile_of_the_old_road_goes_on_from_the_same_place() -> void:
	var old: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(KEPT_MAPS))
	assert_eq(old.keys(), ["vega", "olivar", "mejorada", "lagunas"])
	for map: String in old:
		var people := {}
		for who: Array in old[map].people:
			people[Vector2i(int(who[0]), int(who[1]))] = true
		for point: String in SCORES:
			var score: Dictionary = SCORES[point]
			var wrong: Array = []
			var tried := 0
			var went := {}
			for y in old[map].rows.size():
				for x in str(old[map].rows[y]).length():
					var at := Vector2i(x, y)
					if not GROUND.contains(old[map].rows[y][x]) or people.has(at):
						continue
					# What moves the player is the ground, the same at every point of the story: every tile is
					# tried at both ends of it and one in four in between.
					if not score.get("whole", false) and (x + 2 * y) % 4 != 0:
						continue
					tried += 1
					var kept := _kept(map, at, score)
					if BEHIND.has(map) and BEHIND[map][0].has_point(at):
						kept.flags = kept.flags.duplicate()
						kept.flags[BEHIND[map][1]] = true
					var save := LillomonSave.from_dict(kept)
					if save.map != map or not LillomonMaps.stands(map, save.at, save.flags):
						wrong.append([at, "stands", save.map, save.at])
						continue
					var good: Dictionary = went.get_or_add(kept.flags.size(), {})
					if _walks_on(save, good):
						good[save.at] = true
					else:
						wrong.append([at, "shut in", save.at])
					var now := save.to_dict()
					for key: String in kept:
						if key not in ["x", "y"] and kept[key] != now[key]:
							wrong.append([at, key])
					if save.goal()[0] != score.goal:
						wrong.append([at, save.goal()])
			assert_gt(tried, 50, map)
			assert_eq(wrong, [], "%s %s" % [map, point])


func test_the_goal_is_a_walk_away_from_every_place_of_the_road() -> void:
	for point: String in SCORES:
		for map: String in ["realsitio", "vega", "lagunas", "mejorada", "olivar", "catedral", "cripta", "taller"]:
			var save := LillomonSave.from_dict(_kept(map, Vector2i.ZERO, SCORES[point]))
			save.map = map
			var to: Dictionary = LillomonAtlas.heading(save, map)
			assert_true(to.map == map or not to.exits.is_empty(), "%s, %s: a way toward %s" % [map, point, to.map])


func test_a_game_that_rested_in_the_old_town_wakes_in_the_new_one() -> void:
	var kept := _kept("cripta", Vector2i(2, 2), SCORES["in the town"])
	var old: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(KEPT_MAPS))
	for y in old.mejorada.rows.size():
		for x in str(old.mejorada.rows[y]).length():
			if not ".=ax".contains(old.mejorada.rows[y][x]):
				continue
			kept.rest = ["mejorada", x, y]
			var save := LillomonSave.from_dict(kept)
			assert_eq(save.rest_map, "mejorada")
			assert_true(LillomonMaps.walkable("mejorada", save.rest_at), "(%d, %d)" % [x, y])


func test_the_viaduct_hangs_over_the_player_and_is_seen_through() -> void:
	var world := LillomonWorld.new()
	add_child_autofree(world)
	world.show_map("vega", Vector2i(10, 18))
	world._process(0.0)
	var viaduct: Sprite2D = world.overhead[0]
	assert_gt(viaduct.z_index, 0, "over the walkers")
	assert_eq(viaduct.modulate.a, 1.0)
	world.show_map("vega", Vector2i(10, 22))
	world._process(0.0)
	assert_lt(world.overhead[0].modulate.a, 0.6, "and thin while the player is beneath")
