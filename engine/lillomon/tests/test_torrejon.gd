extends GutTest
## Parque Europa, Torrejón and its iron bridge: what is where, and games saved when they were other maps.

## map -> the size it had before its present shape.
const BEFORE := {"parque": Vector2i(32, 20), "torrejon": Vector2i(30, 18), "puente": Vector2i(22, 20)}
const STAMPS := ["pano", "chatarra", "maqueta", "cantil"]


func test_a_game_saved_on_any_tile_of_the_old_maps_goes_on_where_the_player_can_leave() -> void:
	for map: String in BEFORE:
		var free := _walked(map, {})
		for y in range(BEFORE[map].y):
			for x in range(BEFORE[map].x):
				var save := LillomonSave.new()
				save.party = [LillomonMonster.new("cangrillo", 20)]
				save.flags["rival"] = true
				save.stamps = STAMPS.duplicate()
				save.map = map
				save.at = Vector2i(x, y)
				var again := LillomonSave.from_dict(save.to_dict())
				if again.map != map or not free.has(again.at):
					fail_test("%s %d,%d wakes on %s %s" % [map, x, y, again.map, again.at])
					return
	pass_test("all of them")


func test_a_game_kept_behind_an_obstacle_it_has_opened_stays_there() -> void:
	var save := LillomonSave.new()
	save.party = [LillomonMonster.new("cangrillo", 20)]
	save.flags = {"rival": true, LillomonMaps.OPENED + "parra_parque": true}
	save.map = "parque"
	save.at = Vector2i(4, 12)
	assert_eq(LillomonSave.from_dict(save.to_dict()).at, Vector2i(4, 12))
	save.flags.erase(LillomonMaps.OPENED + "parra_parque")
	assert_ne(LillomonSave.from_dict(save.to_dict()).at, Vector2i(4, 12), "shut in by the vine, it is let out")


func test_the_pigeons_are_the_only_way_to_the_leader() -> void:
	var shut := _walked("parque", {})
	assert_false(_beside(shut, "maximo"), "the hedge closes the avenue")
	for id: String in ["jardinera", "guarda_parque", "quiosquera", "negociante"]:
		assert_true(_beside(shut, id), "%s is met before" % id)
	var open := _walked("parque", {LillomonMaps.OPENED + "palomas_parque": true})
	assert_true(_beside(open, "maximo"))
	assert_true(open.has(Vector2i(5, 28)), "the player walks under the tower")
	assert_false(open.has(Vector2i(3, 13)), "the vine keeps its own corner")


func test_the_way_through_every_monument_is_open() -> void:
	var free := _walked("parque", {})
	for spot: Array in [["the atom", 22, 29], ["the gate of Alcalá", 13, 23], ["the gate of Berlin", 37, 9], ["the bridge of London", 27, 20], ["the drawbridge", 28, 10]]:
		assert_true(free.has(Vector2i(spot[1], spot[2])), spot[0])


func test_every_piece_that_stands_or_hangs_is_drawn_and_its_foot_is_on_the_map() -> void:
	for map: String in LillomonMaps.MAPS:
		for piece: Dictionary in LillomonMaps.MAPS[map].get("over", []):
			assert_true(ResourceLoader.exists("res://assets/buildings/%s.png" % piece.picture), "%s: %s" % [map, piece.picture])
			if piece.has("foot"):
				assert_true(Rect2i(Vector2i.ZERO, LillomonMaps.size(map)).has_point(Vector2i(piece.foot[0], piece.foot[1])), piece.picture)


func test_alcala_is_the_northern_road_east_and_the_park_the_southern() -> void:
	assert_eq(LillomonMaps.exit_at("torrejon_este", Vector2i(33, 8)).get("to", ""), "garena")
	assert_eq(LillomonMaps.exit_at("torrejon_este", Vector2i(33, 17)).get("to", ""), "parque")
	for y: int in [15, 16, 21, 22]:
		assert_eq(LillomonMaps.exit_at("torrejon", Vector2i(43, y)).get("to", ""), "torrejon_este", "both roads east go through the east end")
	for map: String in BEFORE:
		for e: Dictionary in LillomonMaps.MAPS[map].exits:
			var land := Vector2i(e.land[0], e.land[1])
			assert_true(LillomonMaps.walkable(e.to, land), "%s lands on ground in %s" % [map, e.to])
			for back: Dictionary in LillomonMaps.MAPS[e.to].exits.filter(func(b: Dictionary) -> bool: return b.to == map):
				assert_true(LillomonMaps.walkable(map, Vector2i(back.land[0], back.land[1])), "%s comes back to ground in %s" % [e.to, map])


## The tiles of `map` a player reaches from its exits with `flags`, everybody in their place.
func _walked(map: String, flags: Dictionary) -> Dictionary:
	var shut := {}
	for o: Dictionary in LillomonMaps.obstacles(map):
		if not flags.get(LillomonMaps.OPENED + o.id, false):
			shut[Vector2i(o.at[0], o.at[1])] = true
	var seen := {}
	var queue: Array = []
	for e: Dictionary in LillomonMaps.MAPS[map].exits:
		queue.append(Vector2i(e.at[0], e.at[1]))
	while not queue.is_empty():
		var here: Vector2i = queue.pop_back()
		if seen.has(here):
			continue
		seen[here] = true
		for side: Vector2i in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
			if LillomonMaps.can_step(map, here, here + side, false, []) and not shut.has(here + side):
				queue.append(LillomonMaps.landing(map, here + side))
	return seen


func _beside(free: Dictionary, id: String) -> bool:
	var who := LillomonMaps.npc("parque", id)
	return [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT].any(func(side: Vector2i) -> bool: return free.has(Vector2i(who.at[0], who.at[1]) + side))


func test_only_the_east_end_s_way_to_the_bike_lane_asks_for_the_cliff_stamp() -> void:
	var asked: Array = []
	for map: String in ["torrejon", "torrejon_este", "torrejon_oeste"]:
		for e: Dictionary in LillomonMaps.MAPS[map].exits:
			assert_has(["torrejon", "torrejon_este", "torrejon_oeste", "puente", "avalon", "parque", "garena"], e.to, "%s leads nowhere new" % map)
			if e.to == "garena":
				assert_eq(map, "torrejon_este", "only the east end leads to the lane")
				assert_eq([e.get("stamp", ""), e.get("notice", "")], ["cantil", "road_needs_bici"], "%s" % [e.at])
				asked.append(Vector2i(e.at[0], e.at[1]))
			elif e.to == "avalon":
				assert_eq(e.get("stamp", ""), "maqueta")
			else:
				assert_false(e.has("stamp") or e.has("flag"), "%s to %s asks for nothing" % [map, e.to])
	assert_eq(asked, [Vector2i(33, 8), Vector2i(33, 9)])
	for back: Dictionary in LillomonMaps.MAPS.garena.exits:
		assert_ne(back.to, "torrejon", "La Garena opens on the east end, not on the centre")
	var three := ["pano", "chatarra", "maqueta"]
	for from: String in ["torrejon", "torrejon_este", "torrejon_oeste", "parque"]:
		assert_true(LillomonAtlas.way(from, "garena", three).is_empty(), "with three stamps there is no way on foot from %s" % from)
	assert_eq(LillomonAtlas.way("torrejon_oeste", "garena", three + ["cantil"]), ["torrejon_oeste", "torrejon", "torrejon_este", "garena"])
	assert_eq(LillomonAtlas.way("torrejon", "parque", ["pano", "chatarra"]), ["torrejon", "torrejon_este", "parque"], "the park asks for nothing")
	for language: String in ["es", "en"]:
		assert_ne(LillomonTexts.for_language(language).t("road_needs_bici"), "road_needs_bici")


func test_the_train_sells_no_ticket_past_the_lane_to_who_has_not_walked_there() -> void:
	var seen := {}
	for map: String in ["estacion", "casco", "torrejon", "torrejon_este", "torrejon_oeste", "parque"]:
		seen[LillomonAtlas.SEEN + map] = true
	var halts := LillomonMaps.halts(seen, "torrejon")
	assert_false(halts.has("garena") or halts.has("alcala"), "a halt is offered only where the player has walked")
	assert_eq(LillomonMaps.STATIONS.torrejon.at, [31, 28])
	assert_true(LillomonMaps.walkable("torrejon", Vector2i(31, 28)), "the halt of Torrejón is on its platform")
	assert_eq(LillomonMaps.tile("torrejon", Vector2i(31, 27)), "s", "under its sign")
	assert_false(LillomonMaps.STATIONS.has("torrejon_este") or LillomonMaps.STATIONS.has("torrejon_oeste"))


func test_the_three_maps_of_torrejon_lie_side_by_side_on_the_atlas() -> void:
	assert_eq(LillomonAtlas.spot("torrejon_este") - LillomonAtlas.spot("torrejon"), Vector2i.RIGHT)
	assert_eq(LillomonAtlas.spot("torrejon_oeste") - LillomonAtlas.spot("torrejon"), Vector2i.LEFT)
	assert_eq(LillomonAtlas.spot("parque") - LillomonAtlas.spot("torrejon_este"), Vector2i.DOWN, "the park is south of the east end")
	for map: String in ["torrejon_este", "torrejon_oeste"]:
		assert_eq(LillomonAtlas.sheet_of(map), 0)
		assert_eq(LillomonMaps.MAPS[map].levels, [0, 0], "no wild creature in town")
		for language: String in ["es", "en"]:
			var texts := LillomonTexts.for_language(language)
			assert_ne(texts.t("map_" + map), "map_" + map)
			assert_ne(texts.t("short_" + map), "short_" + map)
	var built := 0
	for map: String in ["torrejon", "torrejon_este", "torrejon_oeste"]:
		for row: String in LillomonMaps.MAPS[map].rows:
			for letter: String in row:
				if letter in LillomonTiles.BUILDING:
					built += 1
	assert_between(built, 740, 800, "the town's size, in built tiles")
	var town: Array = LillomonMaps.MAPS.torrejon.npcs.map(func(n: Dictionary) -> String: return n.id)
	for kept: String in ["vet_torrejon", "tendero_torrejon", "concejal", "guardia_alcala", "patinadora_torrejon"]:
		assert_has(town, kept, "who was in the old town is still in its centre")

