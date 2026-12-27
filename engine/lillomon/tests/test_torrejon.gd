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
	assert_eq(LillomonMaps.exit_at("torrejon", Vector2i(31, 8)).get("to", ""), "garena")
	assert_eq(LillomonMaps.exit_at("torrejon", Vector2i(31, 14)).get("to", ""), "parque")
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
