extends GutTest
## Vallecas: games kept on its older ground, and what has to be seen in it.

const MAPS := ["valdecarros", "villa", "albufera", "palomeras", "tiopio"]
const TILE := 32
const FIGHTS := {
	"valdecarros": ["gruista_valdecarros", "visitante_valdecarros"],
	"villa": ["frutera_villa", "muralista_villa", "botanica_villa"],
	"albufera": ["mensajero_albufera", "quiosquero_albufera"],
	"palomeras": ["pescador_palomeras", "remero_palomeras"],
	"tiopio": ["padelista_tiopio", "cometa_tiopio"],
}


func _kept(map: String, at: Vector2i, opened: Array) -> LillomonSave:
	var kept := LillomonSave.new()
	kept.party = [LillomonMonster.new("ciguin", 9)]
	kept.flags["rival"] = true
	for id: String in opened:
		kept.flags[LillomonMaps.OPENED + id] = true
	var d := kept.to_dict()
	d["map"] = map
	d["x"] = at.x
	d["y"] = at.y
	d["rest"] = [map, at.x, at.y]
	return LillomonSave.from_dict(d)


## Every tile that can be walked to from the exits with `opened` open, past everybody who stands there.
func _reached(map: String, opened := []) -> Dictionary:
	var shut: Array = LillomonMaps.obstacles(map).filter(func(o: Dictionary) -> bool: return not opened.has(o.id)).map(func(o: Dictionary) -> Vector2i: return Vector2i(o.at[0], o.at[1]))
	var seen := {}
	var queue: Array = []
	for exit: Dictionary in LillomonMaps.MAPS[map].exits:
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


func _everything_open(map: String) -> Array:
	return LillomonMaps.obstacles(map).map(func(o: Dictionary) -> String: return o.id)


func test_a_game_kept_on_the_older_ground_goes_on_in_the_same_place() -> void:
	var old: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://tests/fixtures/maps_0_21_vallecas.json"))
	for map: String in MAPS:
		var rows: Array = old[map].rows
		var opened := _everything_open(map)
		for shut: bool in [true, false]:
			var reached := _reached(map, [] if shut else opened)
			for y in rows.size():
				for x in str(rows[y]).length():
					if not LillomonMaps.WALKABLE.contains(str(rows[y])[x]):
						continue
					var at := Vector2i(x, y)
					var save := _kept(map, at, [] if shut else opened)
					assert_eq(save.map, map, "%s %s opens in its own map" % [map, at])
					assert_true(LillomonMaps.stands(map, save.at, save.flags), "%s %s stands on open ground" % [map, at])
					assert_eq(save.rest_map, map, "%s %s still rests there" % [map, at])
					if LillomonMaps.walkable(map, at) and not LillomonMaps.shut_in(map, at, save.flags):
						assert_eq(save.at, at, "%s %s does not move" % [map, at])
					else:
						assert_true(reached.has(save.at), "%s %s can walk out from %s" % [map, at, save.at])


func test_everybody_everything_and_every_sign_is_reached_and_seen() -> void:
	for map: String in MAPS:
		var reached := _reached(map, _everything_open(map))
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


func test_the_ways_in_and_out_agree_and_open_onto_ground() -> void:
	for map: String in MAPS:
		for exit: Dictionary in LillomonMaps.MAPS[map].exits:
			var to := Vector2i(exit.land[0], exit.land[1])
			assert_true(LillomonMaps.walkable(exit.to, to), "%s lets out onto open ground of %s at %s" % [map, exit.to, to])
			assert_true(LillomonMaps.MAPS[exit.to].exits.any(func(back: Dictionary) -> bool: return back.to == map), "%s leads back to %s" % [exit.to, map])


func _pictures(map: String) -> Array:
	return LillomonTiles.buildings(map).map(func(b: Dictionary) -> String: return b.picture.get_file().get_basename())


func _over(map: String) -> Array:
	return LillomonMaps.MAPS[map].get("over", []).map(func(piece: Dictionary) -> String: return piece.picture)


func test_each_place_has_what_it_is_known_by() -> void:
	assert_eq(_pictures("tiopio").filter(func(p: String) -> bool: return p.begins_with("loma_")).size(), 7, "the park has its seven hills")
	assert_has(_over("tiopio"), "vista_madrid", "and the city lies past the railing")
	assert_almost_eq(LillomonWorld.lookout("tiopio", 1.0, 19.0), 5.0, 0.01, "which the screen climbs to at the railing")
	assert_almost_eq(LillomonWorld.lookout("tiopio", 1.0, 9.0), 2.7, 0.01, "less of it on a low screen")
	assert_eq(LillomonWorld.lookout("tiopio", 12.0, 19.0), 0.0, "and leaves behind further down")
	assert_has(_pictures("villa"), "iglesia_villa_7")
	assert_has(_over("villa"), "arbol_aire")
	assert_has(_over("albufera"), "puente_r2")
	assert_eq(_pictures("palomeras").count("bloque_arcos_6"), 2)
	assert_has(_over("valdecarros"), "grua")
	assert_has(_pictures("valdecarros"), "esqueleto_6")


func test_it_is_city_and_only_the_avenue_has_stairs_underground() -> void:
	for map: String in ["villa", "albufera", "palomeras", "tiopio"]:
		assert_true(LillomonTown.is_town(map), "%s has streets past its edge" % map)
	for map: String in MAPS:
		assert_eq("boca_metro" in LillomonMaps.MAPS[map].get("looks", {}).values(), map == "albufera", map)


func test_the_new_fights_can_be_walked_past_and_pay_a_share_and_a_thing() -> void:
	var lead := LillomonMaps.npc("bar", "primo_ruben")
	for map: String in FIGHTS:
		for id: String in FIGHTS[map]:
			var n := LillomonMaps.npc(map, id)
			assert_true(LillomonMaps.trainers().has(id), "%s fights" % id)
			assert_eq(n.get("pays", 1.0), 0.1, id)
			assert_true(n.has("gives"), "%s hands something over" % id)
			assert_false(lead.needs.has(id))
			for exit: Dictionary in LillomonMaps.MAPS[map].exits:
				assert_ne(Vector2i(n.at[0], n.at[1]), Vector2i(exit.at[0], exit.at[1]))


func _under(map: String, picture: String) -> String:
	for b: Dictionary in LillomonTiles.buildings(map):
		if b.picture.get_file().get_basename() == picture:
			return LillomonTiles.ground(map, b.at)
	return "no %s in %s" % [picture, map]


func test_a_building_stands_on_the_street_only_with_street_on_both_sides() -> void:
	assert_eq(_under("villa", "medianera_mural_3"), "pavement", "between two pavements")
	assert_eq(_under("albufera", "bloque_ropa_6"), "pavement")
	assert_eq(_under("puerto", "velodromo_8"), "grass", "a hedge on one side and a lawn on the other")
	for map: String in LillomonTown.MAPS:
		for b: Dictionary in LillomonTiles.buildings(map):
			var sides: Array = [b.at + Vector2i.LEFT, b.at + Vector2i(b.size.x, 0)].map(func(at: Vector2i) -> String: return LillomonTiles.ground(map, at))
			if "risco" in sides:
				assert_eq(LillomonTiles.ground(map, b.at), "risco", "%s of %s stands on the terrace it is on" % [b.picture.get_file(), map])
			elif "grass" in sides:
				assert_eq(LillomonTiles.ground(map, b.at), "grass", "%s of %s keeps its lawn" % [b.picture.get_file(), map])
