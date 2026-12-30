extends "res://tests/town_test.gd"
## Vallecas: games kept on its older ground, and what has to be seen in it.

const MAPS := ["valdecarros", "villa", "albufera", "palomeras", "tiopio"]
const FIGHTS := {
	"valdecarros": ["gruista_valdecarros", "visitante_valdecarros"],
	"villa": ["frutera_villa", "muralista_villa", "botanica_villa"],
	"albufera": ["mensajero_albufera", "quiosquero_albufera"],
	"palomeras": ["pescador_palomeras", "remero_palomeras"],
	"tiopio": ["padelista_tiopio", "cometa_tiopio"],
}


func test_a_game_kept_on_the_older_ground_of_vallecas_goes_on_in_the_same_place() -> void:
	var old: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://tests/fixtures/maps_0_21_vallecas.json"))
	for map: String in MAPS:
		for opened: Array in [[], Reach.obstacles(map)]:
			stays_on_the_older_ground(map, old[map].rows, Reach.tiles(map, opened), opened)


func test_everybody_everything_and_every_sign_of_vallecas_is_reached_and_seen() -> void:
	for map: String in MAPS:
		reached_and_seen(map, Reach.opened_up(map))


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


func test_each_place_of_vallecas_has_what_it_is_known_by() -> void:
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


func test_the_new_fights_of_vallecas_can_be_walked_past_and_pay_a_share_and_a_thing() -> void:
	fights_are_optional(FIGHTS)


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
