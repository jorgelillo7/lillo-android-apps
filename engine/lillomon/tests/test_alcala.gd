extends GutTest
## Alcalá, its road, its cloister, its ruins and its island: what is where, and games saved when they were other maps.

## map -> the size it had before its present shape.
const BEFORE := {"garena": Vector2i(36, 13), "alcala": Vector2i(38, 24), "claustro": Vector2i(13, 11), "complutum": Vector2i(30, 18), "isla": Vector2i(24, 16)}
const STAMPS := ["pano", "chatarra", "maqueta", "cantil"]
const SIDES := [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]
const ADDED := ["tuno", "corredora_laredo", "restauradora", "ornitologo_torote", "mozo_almacen", "restaurador_mosaico", "vecina_ruinas", "estudiante_isla", "monitora_castillo"]


func test_a_game_saved_on_any_tile_of_the_old_maps_goes_on_where_the_player_can_leave() -> void:
	for map: String in BEFORE:
		var free := _walked(map)
		for riding: bool in [false, true]:
			for y in range(BEFORE[map].y):
				for x in range(BEFORE[map].x):
					var save := LillomonSave.new()
					save.party = [LillomonMonster.new("cangrillo", 20)]
					save.flags = {"rival": true, "has_bici": riding}
					save.stamps = STAMPS.duplicate()
					save.map = map
					save.at = Vector2i(x, y)
					var again := LillomonSave.from_dict(save.to_dict())
					if again.map != map or not free.has(again.at):
						fail_test("%s %d,%d wakes on %s %s" % [map, x, y, again.map, again.at])
						return
	pass_test("all of them")


func test_every_way_in_and_out_agrees_with_the_one_back() -> void:
	for map: String in BEFORE:
		for e: Dictionary in LillomonMaps.MAPS[map].exits:
			var land := Vector2i(e.land[0], e.land[1])
			assert_true(LillomonMaps.walkable(e.to, land), "%s lands on ground in %s" % [map, e.to])
			assert_true(LillomonMaps.exit_at(e.to, land).is_empty(), "and not on a way out of %s" % e.to)
			var back: Array = LillomonMaps.MAPS[e.to].exits.filter(func(b: Dictionary) -> bool: return b.to == map)
			assert_true(back.any(func(b: Dictionary) -> bool: return (Vector2i(b.at[0], b.at[1]) - land).length() < 2.0), "%s: the way back is one step from %s" % [e.to, land])


func test_every_exit_person_find_and_sign_is_reached_with_the_obstacles_open() -> void:
	for map: String in BEFORE:
		var places: Dictionary = LillomonMaps.MAPS[map]
		var free := _walked(map, [Vector2i(places.exits[0].at[0], places.exits[0].at[1])], true)
		for e: Dictionary in places.exits:
			assert_true(free.has(Vector2i(e.at[0], e.at[1])), "%s: the way to %s" % [map, e.to])
		for thing: Dictionary in places.npcs + places.signs + LillomonMaps.obstacles(map) + LillomonMaps.finds(map):
			var at := Vector2i(thing.at[0], thing.at[1])
			assert_true(SIDES.any(func(side: Vector2i) -> bool: return free.has(at + side)), "%s: %s" % [map, thing.get("id", thing.get("text", ""))])


func test_the_town_lies_as_it_does_college_east_tower_west_station_north_gate_to_the_ruins() -> void:
	var town: Dictionary = LillomonMaps.MAPS.alcala
	var at := func(name: String) -> Vector2i:
		for piece: Dictionary in town.over:
			if piece.picture == name:
				return Vector2i(piece.foot[0], piece.foot[1])
		var spot: PackedStringArray = str(town.pictures.find_key(name)).split(",")
		return Vector2i(int(spot[0]), int(spot[1]))
	var square: int = at.call("quiosco_musica_3").x
	assert_gt(at.call("colegio_viejo_9").x, square, "the college is east of the square")
	assert_lt(at.call("magistral_9").x, square, "the tower of the storks is west of it")
	assert_lt(at.call("ayuntamiento_6").x, square, "the town hall is on its west side")
	assert_gt(at.call("torre_santamaria_2").y, at.call("quiosco_musica_3").y, "the lone tower closes its south end")
	assert_lt(LillomonMaps.STATIONS.alcala.at[1], at.call("magistral_9").y, "the station is north of all of it")
	assert_true(town.over.any(func(p: Dictionary) -> bool: return p.picture == "puerta_madrid"), "the gate stands over the way to Complutum")
	for e: Dictionary in town.exits:
		if e.to == "complutum":
			assert_lt(e.at[0], at.call("ayuntamiento_6").x, "which leaves by the west")
		if e.to == "isla":
			assert_eq(e.at[0], LillomonMaps.size("alcala").x - 1, "the island is to the east")
	assert_true(LillomonTown.is_town("alcala"), "streets go on past its edge, not woods")


func test_the_colleges_street_is_east_of_the_old_college_and_the_island_s_road_runs_through_it() -> void:
	var town: Dictionary = LillomonMaps.MAPS.alcala
	var college := Vector2i.ZERO
	for name: String in ["biblioteca_cuartel_10", "iglesia_arcos_5", "colegio_portada_8", "ermita_paneles_5", "colegio_torre_9"]:
		var spot: PackedStringArray = str(town.pictures.find_key(name)).split(",")
		var old: PackedStringArray = str(town.pictures.find_key("colegio_viejo_9")).split(",")
		college = Vector2i(int(old[0]), int(old[1]))
		assert_gt(int(spot[0]), college.x + 8, "%s stands east of the old college" % name)
	var free := _walked("alcala")
	for id: String in ["bibliotecario_cuartel", "opositora", "licenciado", "sacristan_arcos", "portero_colegio", "pintora_ermita", "jardinero_ermita", "catedratica", "pescador_isla", "cartero_colegios"]:
		var who: Dictionary = LillomonMaps.npc("alcala", id)
		assert_false(who.is_empty(), "%s is in the town" % id)
		assert_true(SIDES.any(func(side: Vector2i) -> bool: return free.has(Vector2i(who.at[0], who.at[1]) + side)), "%s is walked up to" % id)
	for e: Dictionary in LillomonMaps.MAPS.isla.exits:
		assert_eq(e.land[0], LillomonMaps.size("alcala").x - 2, "the island gives back on the east end of the road")
	var leads := {}
	for y in LillomonMaps.size("alcala").y:
		for x in range(50, LillomonMaps.size("alcala").x):
			var e: Dictionary = LillomonMaps.exit_at("alcala", Vector2i(x, y))
			if not e.is_empty():
				leads[e.to] = true
				assert_false(e.has("needs"), "no way of the new street asks for a stamp")
	assert_eq(leads.keys(), ["isla"], "and the only way out of it is the island's")


func test_the_town_is_the_biggest_of_the_road_and_its_new_trainers_fight_at_its_levels() -> void:
	var built := 0
	for map: String in ["alcala", "palacio"]:
		for row: String in LillomonMaps.MAPS[map].rows:
			for letter in row:
				built += int(letter in "RBWD")
	assert_gt(built, 800, "more built tiles than any other town")
	for id: String in ["opositora", "licenciado", "cartero_colegios", "pescador_isla"]:
		var who: Dictionary = LillomonMaps.npc("alcala", id)
		assert_eq(who.pays, 0.1, "%s pays a branch's share" % id)
		for one: Array in who.team:
			assert_between(int(one[1]), 22, 23, "%s fights at the town's levels" % id)


func test_a_game_kept_on_the_old_east_edge_wakes_on_the_road_and_walks_on() -> void:
	var free := _walked("alcala")
	for at: Vector2i in [Vector2i(49, 29), Vector2i(49, 30), Vector2i(48, 29), Vector2i(47, 15)]:
		var save := LillomonSave.new()
		save.party = [LillomonMonster.new("cangrillo", 20)]
		save.flags = {"rival": true}
		save.stamps = STAMPS.duplicate()
		save.map = "alcala"
		save.at = at
		var again := LillomonSave.from_dict(save.to_dict())
		assert_eq(again.map, "alcala")
		assert_eq(again.at, at, "the same spot")
		assert_true(free.has(again.at), "on ground that is walked")


func test_calle_mayor_is_walked_under_the_arcades_of_both_sides() -> void:
	var free := _walked("alcala")
	for y: int in [17, 20, 23]:
		for x in range(11, 27):
			assert_true(free.has(Vector2i(x, y)) or not LillomonMaps.npc_at("alcala", Vector2i(x, y)).is_empty() or LillomonMaps.tile("alcala", Vector2i(x, y)) == "s", "%d,%d" % [x, y])


func test_the_maps_have_their_own_pictures_all_drawn() -> void:
	for map: String in BEFORE.keys() + ["galerias"]:
		for picture: String in LillomonMaps.MAPS[map].pictures.values() + LillomonMaps.MAPS[map].get("over", []).map(func(p: Dictionary) -> String: return p.picture):
			assert_true(ResourceLoader.exists("res://assets/buildings/%s.png" % picture), picture)
		for look: String in LillomonMaps.MAPS[map].get("looks", {}).values():
			assert_true(ResourceLoader.exists("res://assets/objects/%s.png" % look), look)
		var paving: String = LillomonMaps.MAPS[map].get("paving", "")
		assert_true(paving == "" or ResourceLoader.exists("res://assets/tiles/%s.png" % paving), paving)


func test_a_floor_lies_under_whoever_walks_on_it() -> void:
	var world := LillomonWorld.new()
	add_child_autofree(world)
	world.show_map("complutum", Vector2i(7, 9))
	assert_gt(world.floors.size(), 0, "the mosaic is laid")
	for sprite in world.floors:
		assert_lt(sprite.get_index(), world.standing.get_index(), "under the people")
		assert_eq(sprite.z_index, 0)
	world._process(0.0)
	assert_eq(world.floors[0].modulate.a, 1.0, "and it never thins out")
	world.show_map("casa", Vector2i(7, 3))
	assert_eq(world.floors.size(), 0)


func test_the_trainers_added_pay_a_tenth_and_speak_both_languages() -> void:
	for id: String in ADDED:
		var who := LillomonMaps.npc(LillomonMaps.trainers()[id], id)
		assert_eq(who.get("pays", 1.0), 0.1, id)
		for language: String in ["es", "en"]:
			for part: String in ["", "_lost", "_after", "_after_2"]:
				assert_false(LillomonTexts.for_language(language).lines(id + part).is_empty(), "%s%s in %s" % [id, part, language])


## The tiles of `map` a player reaches from `from` (its exits when empty), everybody in their place.
func _walked(map: String, from: Array = [], open := false) -> Dictionary:
	var shut := {}
	for o: Dictionary in LillomonMaps.obstacles(map):
		if not open:
			shut[Vector2i(o.at[0], o.at[1])] = true
	var seen := {}
	var queue: Array = from.duplicate()
	if queue.is_empty():
		for e: Dictionary in LillomonMaps.MAPS[map].exits:
			queue.append(Vector2i(e.at[0], e.at[1]))
	while not queue.is_empty():
		var here: Vector2i = queue.pop_back()
		if seen.has(here):
			continue
		seen[here] = true
		for side: Vector2i in SIDES:
			if LillomonMaps.can_step(map, here, here + side, false, []) and not shut.has(here + side):
				queue.append(LillomonMaps.landing(map, here + side))
	return seen


func test_the_storks_of_the_old_town_are_met_on_its_lawns() -> void:
	var lawns := 0
	for y in LillomonMaps.size("alcala").y:
		for x in LillomonMaps.size("alcala").x:
			var at := Vector2i(x, y)
			var met := LillomonMaps.encounter("alcala", at, 0.0, 0.0)
			if LillomonMaps.tile("alcala", at) == ".":
				lawns += 1
				assert_eq(met.get("species", ""), "cigona", "a stork on the lawn at %s" % at)
			else:
				assert_true(met.is_empty(), "nothing on %s" % at)
	assert_gt(lawns, 50, "and there is lawn to walk on")
	assert_eq(LillomonMaps.homes("cigona")[0].map, "alcala", "the bestiary sends the player there")
