extends GutTest
## The way on foot from Coslada to Vallecas: who may walk it, what the map of the Corredor makes of it,
## and what has to be seen on it.

const MAPS := ["ambroz", "vicalvaro", "almodovar"]
const RING := ["humedal", "ambroz", "vicalvaro", "almodovar", "valdecarros"]
const TILE := 32
const NINE := ["pano", "chatarra", "maqueta", "cantil", "claustro", "yeso", "hogaza", "carrizo", "barrio"]
const FIGHTS := {
	"ambroz": ["pescador_ambroz", "pajarera_ambroz", "maquinista_ambroz"],
	"vicalvaro": ["opositor_vicalvaro", "portera_vicalvaro", "panadera_vicalvaro"],
	"almodovar": ["aeromodelista", "geologa_almodovar", "ciclista_almodovar"],
}


func _game(stamps: Array, flags := {}) -> LillomonSave:
	var save := LillomonSave.new()
	save.party = [LillomonMonster.new("cangrillo", 40)]
	save.stamps = stamps.duplicate()
	save.flags = {"rival": true, "rematch": true, "sanfer": true}
	save.flags.merge(flags)
	return save


## Every tile that can be walked to from the exits of `map`, past everybody who stands there.
func _reached(map: String) -> Dictionary:
	var seen := {}
	var queue: Array = LillomonMaps.MAPS[map].exits.map(func(exit: Dictionary) -> Vector2i: return Vector2i(exit.at[0], exit.at[1]))
	while not queue.is_empty():
		var here: Vector2i = queue.pop_back()
		if seen.has(here):
			continue
		seen[here] = true
		for side: Vector2i in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
			if LillomonMaps.can_step(map, here, here + side):
				queue.append(LillomonMaps.landing(map, here + side))
	return seen


func test_the_way_on_foot_from_coslada_to_vallecas_opens_with_the_ninth_stamp() -> void:
	var back := RING.duplicate()
	back.reverse()
	assert_eq(LillomonAtlas.way("humedal", "valdecarros", NINE), RING)
	assert_eq(LillomonAtlas.way("valdecarros", "humedal", NINE), back)
	for map: String in MAPS:
		assert_true(LillomonAtlas.way("granja", map, NINE.slice(0, 8)).is_empty(), "nobody walks to %s before" % map)
	for ends: Array in [["humedal", "ambroz"], ["ambroz", "humedal"], ["almodovar", "valdecarros"], ["valdecarros", "almodovar"]]:
		var doors: Array = LillomonMaps.MAPS[ends[0]].exits.filter(func(e: Dictionary) -> bool: return e.to == ends[1])
		assert_eq(doors.size(), 2, "%s to %s" % ends)
		for door: Dictionary in doors:
			assert_eq([door.stamp, door.notice, door.late], ["barrio", "road_needs_ring", true])
			assert_false(LillomonMaps.exit_open(door, NINE.slice(0, 8)))
			assert_true(LillomonMaps.exit_open(door, NINE))


func test_the_ways_in_and_out_land_on_open_ground_and_lead_back() -> void:
	for map: String in RING:
		for exit: Dictionary in LillomonMaps.MAPS[map].exits:
			if not (map in MAPS or exit.to in MAPS):
				continue
			assert_true(LillomonMaps.walkable(exit.to, Vector2i(exit.land[0], exit.land[1])), "%s lets out onto open ground of %s" % [map, exit.to])
			assert_true(LillomonMaps.MAPS[exit.to].exits.any(func(back: Dictionary) -> bool: return back.to == map), "%s leads back to %s" % [exit.to, map])


func test_a_game_from_before_places_were_kept_is_not_given_the_way_it_never_walked() -> void:
	for at: String in ["valdecarros", "villa", "albufera", "bar", "lago"]:
		var old := _game(NINE)
		old.map = at
		var known := LillomonAtlas.known(old)
		for map: String in MAPS:
			assert_false(known.has(map), "at %s it has not been to %s" % [at, map])
		for map: String in ["casco", "realsitio", "mejorada", "rivas", "cantiles", "valdecarros"]:
			assert_true(known.has(map), "at %s it has come through %s" % [at, map])
	var there := _game(NINE)
	there.map = "vicalvaro"
	assert_true(LillomonAtlas.known(there).has("vicalvaro"), "but where it stands is known")


func test_every_goal_after_the_ninth_stamp_is_pointed_at_from_everywhere_by_an_open_way() -> void:
	var seen := LillomonAtlas.SEEN
	var goals := {
		"goal_feria": {}, "goal_noria": {seen + "lago": true}, "goal_sol": {"beat_sereno": true},
		"goal_etapa": {"beat_sereno": true, seen + "sol": true}, "goal_casa_luisin": {"beat_sereno": true, LillomonSave.LEAGUE_WON: true},
	}
	for goal: String in goals:
		var save := _game(NINE, goals[goal])
		assert_eq(save.goal()[0], goal)
		for map: String in LillomonMaps.MAPS:
			var heading := LillomonAtlas.heading(save, map)
			var aim: String = LillomonAtlas.GOALS[goal][0]
			if map == aim or LillomonAtlas.outdoors(map) == aim or LillomonAtlas.way(map, aim, NINE, save.flags).is_empty():
				continue
			assert_gt(heading.exits.size(), 0, "%s from %s" % [goal, map])
			for at: Vector2i in heading.exits:
				assert_true(LillomonMaps.exit_open(LillomonMaps.exit_at(map, at), NINE, save.flags), "%s from %s goes by an open way" % [goal, map])
	assert_eq(LillomonAtlas.heading(_game(NINE), "humedal").exits, [Vector2i(0, 14), Vector2i(0, 15)], "from the wetland the fair is reached through Vicálvaro")


func test_the_invitation_of_the_champion_says_both_ways_to_go() -> void:
	assert_string_contains(LillomonTexts.for_language("es").t("goal_casa_luisin"), "en tren o andando")
	assert_string_contains(LillomonTexts.for_language("en").t("goal_casa_luisin"), "by train or on foot")


func test_the_guard_of_the_wetland_lets_nine_stamps_through() -> void:
	var guard := LillomonMaps.npc("humedal", "guardia_vicalvaro")
	assert_eq(guard.with, {"stamp": "barrio", "says": "guardia_vicalvaro_abierta"})
	for stamps: Array in [NINE.slice(0, 8), NINE]:
		var kept := _game(stamps)
		var d := kept.to_dict()
		d["map"] = "humedal"
		for at: Array in [guard.at, [1, 15], [1, 14], [0, 15]]:
			d["x"] = at[0]
			d["y"] = at[1]
			var save := LillomonSave.from_dict(d)
			assert_eq(save.map, "humedal")
			assert_true(LillomonMaps.stands("humedal", save.at, save.flags), "a game kept on %s stands on open ground" % [at])


func test_everybody_everything_and_every_sign_is_reached_and_seen() -> void:
	for map: String in MAPS:
		var reached := _reached(map)
		var spots := {}
		for n: Dictionary in LillomonMaps.MAPS[map].npcs:
			spots[n.id] = Vector2i(n.at[0], n.at[1])
		for s: Dictionary in LillomonMaps.MAPS[map].signs:
			spots[s.text] = Vector2i(s.at[0], s.at[1])
			assert_eq(LillomonMaps.tile(map, spots[s.text]), "s", s.text)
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


func test_nobody_is_ever_shut_in() -> void:
	for map: String in MAPS:
		var size := LillomonMaps.size(map)
		for y in size.y:
			for x in size.x:
				var at := Vector2i(x, y)
				if LillomonMaps.walkable(map, at) and _reached_from_outside(map, at):
					assert_false(LillomonMaps.shut_in(map, at, {}), "%s %s" % [map, at])


var _by_map := {}


func _reached_from_outside(map: String, at: Vector2i) -> bool:
	if not _by_map.has(map):
		_by_map[map] = _reached(map)
	return _by_map[map].has(at)


func test_each_place_has_what_it_is_known_by() -> void:
	var pictures := func(map: String) -> Array: return LillomonTiles.buildings(map).map(func(b: Dictionary) -> String: return b.picture.get_file().get_basename())
	var over := func(map: String) -> Array: return LillomonMaps.MAPS[map].get("over", []).map(func(piece: Dictionary) -> String: return piece.picture)
	for held: String in ["cuartel_11", "iglesia_vicalvaro_8", "shop_4", "vet_4"]:
		assert_has(pictures.call("vicalvaro"), held)
	assert_true(LillomonTown.is_town("vicalvaro"))
	for held: String in ["cerro_almodovar", "vista_vicalvaro", "tortuga_piedra"]:
		assert_has(over.call("almodovar"), held)
	assert_eq(LillomonMaps.look("almodovar", "S", ""), "vertice", "the survey pillar stands on the top")
	assert_gt(LillomonWorld.lookout("almodovar", 1.0, 19.0), 0.0, "and the screen climbs to the city from it")
	assert_has(over.call("ambroz"), "tolva")
	assert_true(LillomonMaps.fished("ambroz"), "the lagoon has fish")


func test_the_top_of_the_hill_is_climbed_by_its_path() -> void:
	var reached := _reached("almodovar")
	for at: Vector2i in [Vector2i(15, 19), Vector2i(7, 16), Vector2i(15, 14), Vector2i(20, 12), Vector2i(15, 11), Vector2i(9, 8), Vector2i(14, 2)]:
		assert_true(reached.has(at), "%s" % at)
	assert_false(reached.has(Vector2i(15, 17)), "and by nowhere else")
	for y: int in [11, 15, 19]:
		assert_true(reached.has(Vector2i(3, y)) and reached.has(Vector2i(22, y)), "the terrace of row %d runs from side to side" % y)


func test_the_glider_is_a_model_beside_the_man_who_flies_it_and_a_mast_stands_on_the_hill() -> void:
	var pieces: Array = LillomonMaps.MAPS.almodovar.over
	var glider: Dictionary = pieces.filter(func(p: Dictionary) -> bool: return p.picture == "planeador")[0]
	var man := LillomonMaps.npc("almodovar", "aeromodelista")
	assert_lt(Vector2(glider.at[0], glider.at[1]).distance_to(Vector2(man.at[0], man.at[1])), 2.0)
	assert_lt(load("res://assets/buildings/planeador.png").get_width(), 2 * LillomonTiles.SIZE)
	assert_has(pieces.map(func(p: Dictionary) -> String: return p.picture), "antena_almodovar")


func test_the_new_fights_can_be_walked_past_and_pay_a_share_and_a_thing() -> void:
	var lead := LillomonMaps.npc("bar", "primo_ruben")
	for map: String in FIGHTS:
		for id: String in FIGHTS[map]:
			var n := LillomonMaps.npc(map, id)
			assert_true(LillomonMaps.trainers().has(id), "%s fights" % id)
			assert_eq(n.get("pays", 1.0), 0.1, id)
			assert_true(n.has("gives"), "%s hands something over" % id)
			assert_false(lead.needs.has(id))


func test_everything_said_there_is_written_in_both_languages() -> void:
	for language: String in ["es", "en"]:
		var texts := LillomonTexts.for_language(language)
		for map: String in MAPS:
			for key: String in ["map_" + map, "short_" + map]:
				assert_ne(texts.t(key), key)
			for s: Dictionary in LillomonMaps.MAPS[map].signs:
				assert_ne(texts.t(s.text), s.text)
			for id: String in FIGHTS[map]:
				for key: String in [id, id + "_lost", id + "_after"]:
					assert_false(texts.lines(key).is_empty(), "%s in %s" % [key, language])
