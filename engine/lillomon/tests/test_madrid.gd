extends GutTest
## The lake of the Casa de Campo, the fair beside it and the Puerta del Sol: what is where, and games
## saved when they were other maps.

const NINE := ["pano", "chatarra", "maqueta", "cantil", "claustro", "yeso", "hogaza", "carrizo", "barrio"]
## map -> the size it had before its present shape.
const BEFORE := {"lago": Vector2i(26, 17), "sol": Vector2i(30, 18), "noria": Vector2i(24, 18), "rusa": Vector2i(30, 20), "feria": Vector2i(34, 22)}
const SCORES := {
	"at the fair": {},
	"past the watchman": {"beat_sereno": true, "seen_lago": true},
	"the ending still owed": {"beat_sereno": true, "seen_lago": true, "seen_sol": true, "league_champion": true, "ending_owed": true},
	"the Way complete": {"beat_sereno": true, "seen_lago": true, "seen_sol": true, "league_champion": true, "beat_luisin": true, "beat_antiguos": true},
}


func test_a_game_saved_on_any_tile_of_the_old_maps_goes_on_from_there_whatever_it_had_won() -> void:
	for map: String in BEFORE:
		var free := _walked(map, [], false, true)
		for score: String in SCORES:
			for y in range(BEFORE[map].y):
				for x in range(BEFORE[map].x):
					var save := LillomonSave.new()
					save.party = [LillomonMonster.new("cangrillo", 45)]
					save.stamps = NINE.duplicate()
					save.flags = {"rival": true, "has_barca": true}
					save.flags.merge(SCORES[score])
					save.map = map
					save.at = Vector2i(x, y)
					var again := LillomonSave.from_dict(save.to_dict())
					if again.map != map or not (free.has(again.at) or _behind_an_obstacle(map, again.at) or (_beside(free, again.at) and LillomonMaps.stands(map, again.at, again.flags))):
						fail_test("%s %d,%d (%s) wakes on %s %s" % [map, x, y, score, again.map, again.at])
						return
	pass_test("all of them")


func test_every_way_to_the_end_is_open_from_every_door() -> void:
	for map: String in BEFORE:
		var exits: Array = LillomonMaps.MAPS[map].exits
		for from: Dictionary in exits:
			var free := _walked(map, [Vector2i(from.at[0], from.at[1])])
			for to: Dictionary in exits:
				assert_true(free.has(Vector2i(to.at[0], to.at[1])), "%s: %s to %s" % [map, from.to, to.to])
		for from_map: String in LillomonMaps.MAPS:
			for e: Dictionary in LillomonMaps.MAPS[from_map].exits:
				if e.to == map:
					assert_true(_walked(map).has(Vector2i(e.land[0], e.land[1])), "%s lands in %s on ground that leads out" % [from_map, map])
	var square := _walked("sol")
	assert_true(square.has(Vector2i(6, 13)), "where the player wakes after the last fights")


func test_everybody_and_everything_to_read_can_be_reached() -> void:
	for map: String in BEFORE:
		var free := _walked(map)
		for who: Dictionary in LillomonMaps.MAPS[map].npcs:
			var at := Vector2i(who.at[0], who.at[1])
			var afloat := LillomonMaps.tile(map, at) == "w"
			assert_true(afloat or _beside(free, at), "%s: %s" % [map, who.id])
		for sign: Dictionary in LillomonMaps.MAPS[map].signs:
			var at := Vector2i(sign.at[0], sign.at[1])
			if sign.text.begins_with("sign_"):
				assert_true(LillomonMaps.tile(map, at) == "s", "%s: %s has its board" % [map, sign.text])
			else:
				assert_false(LillomonMaps.walkable(map, at), "%s: %s is a thing to look at" % [map, sign.text])
			assert_true(_beside(free, at), "%s: %s" % [map, sign.text])


func test_the_avenue_of_the_fair_has_its_gate_its_rides_and_their_lights() -> void:
	var free := _walked("feria")
	for x in [27, 28]:
		for y in [7, 8, 9]:
			assert_true(free.has(Vector2i(x, y)), "the gate is walked through at %d,%d" % [x, y])
	for x in [26, 29]:
		assert_false(LillomonMaps.walkable("feria", Vector2i(x, 8)), "its panels are not")
	var fair: Dictionary = LillomonMaps.MAPS.feria
	for ride: String in ["coches_choque_8", "pesca_patos_5"]:
		assert_true(fair.pictures.values().has(ride), ride)
	var read: Array = fair.signs.map(func(s: Dictionary) -> String: return s.text)
	for text: String in ["look_portada", "look_coches", "look_patos", "look_martillo", "look_algodon"]:
		assert_true(read.has(text), text)
	var ground := Rect2(Vector2.ZERO, LillomonMaps.size("feria")).grow(6)
	assert_gt(fair.lights.size(), 3)
	for light: Dictionary in fair.lights:
		assert_true(ground.has_point(Vector2(light.at[0], light.at[1])), "a light by the avenue")
		assert_true(Color.html_is_valid(light.tint), light.tint)


func test_the_station_is_by_the_line_and_the_lake_away_from_it() -> void:
	var halt: Dictionary = LillomonMaps.STATIONS.lago
	assert_true(_walked("lago").has(Vector2i(halt.at[0], halt.at[1])))
	assert_eq(LillomonMaps.tile("lago", Vector2i(halt.at[0], halt.at[1] + 1)), "t", "the train stops at the platform")
	for y in range(15, LillomonMaps.size("lago").y):
		assert_false(LillomonMaps.MAPS.lago.rows[y].contains("w"), "the water is all north of the road")


func test_the_picnic_in_the_reeds_is_only_reached_by_boat() -> void:
	var picnic: Dictionary = LillomonMaps.finds("lago").filter(func(f: Dictionary) -> bool: return f.id == "find_islote")[0]
	var at := Vector2i(picnic.at[0], picnic.at[1])
	assert_false(_beside(_walked("lago"), at))
	assert_true([Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT].any(func(side: Vector2i) -> bool: return LillomonMaps.tile("lago", at + side) == "w"))


func test_the_square_is_closed_by_houses_with_no_grass_in_sight() -> void:
	var size := LillomonMaps.size("sol")
	for y in range(-8, size.y + 8):
		for x in range(-8, size.x + 8):
			assert_ne(LillomonTiles.ground("sol", Vector2i(x, y)), "grass", "%d,%d" % [x, y])
	assert_eq(LillomonMinimap.ink("sol", Vector2i(1, 8)), LillomonPalette.MAP_BUILDING, "and the little map shows them")


func test_the_optional_fights_pay_a_tenth_and_leave_something() -> void:
	for id: String in ["pescador_lago", "piraguista_lago", "montador_feria", "estatua_humana", "guitarrista_sol", "opositora_sol"]:
		var who := {}
		for map: String in BEFORE:
			who.merge(LillomonMaps.npc(map, id))
		assert_eq(who.pays, 0.1, id)
		assert_true(who.has("gives"), id)


## Ground shut in by a thing the player opens: whoever was kept there had opened it, or walks out to it.
func _behind_an_obstacle(map: String, at: Vector2i) -> bool:
	return _walked(map, [], true, true).has(at)


func _beside(free: Dictionary, at: Vector2i) -> bool:
	return [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT].any(func(side: Vector2i) -> bool: return free.has(at + side))


## The tiles of `map` reached on foot from `starts` (its exits when empty), `afloat` by boat too, everybody in their place.
func _walked(map: String, starts: Array = [], opened := false, afloat := false) -> Dictionary:
	var shut := {}
	if not opened:
		for o: Dictionary in LillomonMaps.obstacles(map):
			shut[Vector2i(o.at[0], o.at[1])] = true
	var seen := {}
	var queue := starts.duplicate()
	if queue.is_empty():
		for e: Dictionary in LillomonMaps.MAPS[map].exits:
			queue.append(Vector2i(e.at[0], e.at[1]))
	while not queue.is_empty():
		var here: Vector2i = queue.pop_back()
		if seen.has(here):
			continue
		seen[here] = true
		for side: Vector2i in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
			if LillomonMaps.can_step(map, here, here + side, afloat, []) and not shut.has(here + side):
				queue.append(LillomonMaps.landing(map, here + side))
	return seen
