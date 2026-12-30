extends GutTest
## The hills south of the Henares: Los Cerros, Villalbilla, the gullies, Los Santos and its hermitage.

const HILLS := ["cerros", "villalbilla", "los_hueros", "carcavas", "lossantos", "ermita"]
const NEW := {
	"cerros": ["ciclista_cerros", "pajarera_cerros"], "villalbilla": ["olivarero", "patinadora_villalbilla"],
	"carcavas": ["pintora_carcavas", "fosiles_carcavas"], "lossantos": ["actriz_santos", "parapente_santos"],
	"ermita": ["pastora_ermita", "corredor_ermita"],
}


func test_a_game_saved_on_any_tile_goes_on_where_the_player_can_leave() -> void:
	for map: String in HILLS:
		var free := _walked(map)
		var size := LillomonMaps.size(map)
		for y in range(size.y):
			for x in range(size.x):
				var save := LillomonSave.new()
				save.party = [LillomonMonster.new("cangrillo", 30)]
				save.flags["rival"] = true
				save.map = map
				save.at = Vector2i(x, y)
				var again := LillomonSave.from_dict(save.to_dict())
				if again.map != map or not free.has(again.at):
					fail_test("%s %d,%d wakes on %s %s" % [map, x, y, again.map, again.at])
					return
	pass_test("all of them")


func test_every_way_in_and_out_agrees_with_its_neighbour() -> void:
	for map: String in HILLS:
		for e: Dictionary in LillomonMaps.MAPS[map].exits:
			assert_true(LillomonMaps.walkable(e.to, Vector2i(e.land[0], e.land[1])), "%s to %s" % [map, e.to])
			for back: Dictionary in LillomonMaps.MAPS[e.to].exits.filter(func(b: Dictionary) -> bool: return b.to == map):
				assert_true(LillomonMaps.walkable(map, Vector2i(back.land[0], back.land[1])), "%s to %s" % [e.to, map])


func test_the_road_goes_south_to_the_villages_and_north_to_the_river() -> void:
	assert_eq(LillomonMaps.exit_at("cerros", Vector2i(22, 17)).get("to", ""), "villalbilla")
	assert_eq(LillomonMaps.exit_at("villalbilla", Vector2i(29, 7)).get("to", ""), "carcavas")
	assert_eq(LillomonMaps.exit_at("carcavas", Vector2i(18, 0)).get("to", ""), "lossantos")
	assert_eq(LillomonMaps.exit_at("lossantos", Vector2i(2, 0)).get("to", ""), "ermita")


func test_the_village_is_villalbilla_on_the_maps_and_on_its_sign() -> void:
	for language: String in LillomonTexts.WORDS:
		assert_eq(LillomonTexts.WORDS[language].map_villalbilla, "Villalbilla")
		assert_eq(LillomonTexts.WORDS[language].short_villalbilla, "Villalbilla")
		assert_true(str(LillomonTexts.WORDS[language].sign_hueros).to_upper().begins_with("VILLALBILLA"))


func test_each_place_has_its_landmark() -> void:
	for spot: Array in [["cerros", "barranco_5"], ["cerros", "cerro_rojo_8"], ["villalbilla", "iglesia_hastial_7"], ["villalbilla", "lavadero_6"],
			["carcavas", "carcava_grande_8"], ["carcavas", "pena_bermeja_8"], ["lossantos", "iglesia_santos_7"], ["lossantos", "casa_cultura_6"], ["ermita", "ermita_humosa_7"]]:
		assert_true(LillomonMaps.MAPS[spot[0]].pictures.values().has(spot[1]), "%s: %s" % spot)
	assert_eq(LillomonMaps.MAPS.lossantos.get("over", [{}])[0].get("picture", ""), "vista_henares")
	assert_eq(LillomonMaps.look("cerros", "S", ""), "vertice", "a survey pillar and no statue on the hill")


func test_the_trainers_of_the_hills_can_be_met_and_speak_both_languages() -> void:
	for map: String in NEW:
		var free := _walked(map)
		for id: String in NEW[map]:
			var who := LillomonMaps.npc(map, id)
			if who.is_empty():
				fail_test("%s is not in %s" % [id, map])
				continue
			assert_eq(who.get("pays", 0.0), 0.1, id)
			assert_ne(str(who.get("gives", "")), "", id)
			assert_true([Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT].any(
				func(side: Vector2i) -> bool: return free.has(Vector2i(who.at[0], who.at[1]) + side)), "%s is within reach" % id)
			for language: String in LillomonTexts.WORDS:
				for key: String in ["name_" + id, id, id + "_lost", id + "_after"]:
					assert_true(LillomonTexts.WORDS[language].has(key), "%s %s" % [language, key])


func test_a_face_of_the_badlands_joins_its_neighbours_and_shows_the_ground_at_its_foot() -> void:
	assert_eq(LillomonTiles.face_piece("cerros", Vector2i(12, 5)), Vector2i(8 + 4, 1), "the top of the left end")
	assert_eq(LillomonTiles.face_piece("cerros", Vector2i(13, 6)), Vector2i(5, 3), "the foot of the middle")
	assert_eq(LillomonTiles.face_piece("carcavas", Vector2i(3, 16)), Vector2i(3, 0), "a face alone")
	assert_eq(LillomonTiles.under("carcavas", Vector2i(3, 16)), "sand")
	assert_eq(LillomonTiles.under("cerros", Vector2i(13, 5)), "")


func test_the_gullies_are_walled_in_high_banks_with_their_short_cut_and_their_two_pockets() -> void:
	for at: Vector2i in [Vector2i(9, 4), Vector2i(15, 11)]:
		for down in 3:
			assert_eq(LillomonMaps.tile("carcavas", at + Vector2i(0, down)), "^", "a bank three tiles high shows all its beds at %s" % at)
	var free := _walked("carcavas", LillomonMaps.obstacles("carcavas").map(func(o: Dictionary) -> Vector2i: return Vector2i(o.at[0], o.at[1])))
	for id: String in ["find_carcavas", "find_socavon"]:
		var find: Dictionary = LillomonMaps.MAPS.carcavas.finds.filter(func(f: Dictionary) -> bool: return f.id == id)[0]
		assert_false(free.has(Vector2i(find.at[0], find.at[1])), "%s waits behind its obstacle" % id)
	assert_true(free.has(Vector2i(18, 1)), "the road to the village needs no obstacle cleared")


func test_the_screen_climbs_to_the_view_only_at_the_railing() -> void:
	assert_eq(LillomonWorld.lookout("lossantos", 2.0, 19.0), 5.0, "upright, the valley shows over the railing")
	assert_almost_eq(LillomonWorld.lookout("lossantos", 3.0, 9.0), 2.7, 0.001, "a short screen keeps the player in sight")
	assert_eq(LillomonWorld.lookout("lossantos", 9.0, 19.0), 0.0, "not from the square")
	assert_eq(LillomonWorld.lookout("cerros", 2.0, 19.0), 0.0)


func test_the_tints_of_the_dry_country_keep_the_grain_of_the_ground() -> void:
	var tiles: Image = load("res://assets/tiles/ground.png").get_image()
	var faces: Image = load("res://assets/objects/carcava.png").get_image()
	var lays: Array = []
	for terrain: String in LillomonWorld.GYPSUM:
		lays.append([terrain, LillomonWorld.GYPSUM[terrain]])
	for terrain: String in LillomonWorld.GOLD:
		lays.append([terrain, LillomonWorld.GOLD[terrain]])
		lays.append([terrain, LillomonWorld.STRAW_RAISED if terrain == "risco" else LillomonWorld.STRAW])
	for lay: Array in lays:
		var art := faces if lay[0] == "talud" else tiles
		var top := 0 if lay[0] == "talud" else LillomonTiles.TERRAINS.find(lay[0]) * LillomonTiles.SIZE
		var burnt := 0
		for y in LillomonTiles.SIZE:
			for x in LillomonTiles.SIZE:
				var seen: Color = art.get_pixel(x, top + y) * lay[1]
				burnt += int(seen.r > 1.0 and seen.g > 1.0)
		assert_lt(burnt, 10, "%s is burnt white by %s" % lay)


## The tiles of `map` a player reaches from its exits, everybody in their place and every obstacle open.
func _walked(map: String, shut: Array = []) -> Dictionary:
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


func test_los_hueros_hangs_west_of_villalbilla_and_leads_nowhere_else() -> void:
	var leads := {}
	for e: Dictionary in LillomonMaps.MAPS.los_hueros.exits:
		leads[e.to] = true
		assert_false(e.has("stamp"), "no stamp is asked on the way back")
	assert_eq(leads.keys(), ["villalbilla"], "a dead end")
	for e: Dictionary in LillomonMaps.MAPS.villalbilla.exits.filter(func(x: Dictionary) -> bool: return x.to == "los_hueros"):
		assert_eq(e.at[0], 0, "its way leaves the village by the west")
		assert_false(e.has("stamp"), "and asks for nothing")
	assert_eq(LillomonAtlasSheet.side("villalbilla", "los_hueros"), Vector2i.LEFT)
	assert_eq(LillomonAtlasSheet.side("villalbilla", "carcavas"), Vector2i.RIGHT, "the gullies stay east")
	assert_eq(LillomonAtlas.sheet_of("los_hueros"), LillomonAtlas.sheet_of("villalbilla"))
	var free := _walked("los_hueros")
	for who: Dictionary in LillomonMaps.MAPS.los_hueros.npcs:
		var at := Vector2i(who.at[0], who.at[1])
		assert_true([Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT].any(func(side: Vector2i) -> bool: return free.has(at + side)), "%s is walked up to" % who.id)
	for map: String in ["villalbilla", "los_hueros"]:
		for who: Dictionary in LillomonMaps.MAPS[map].npcs:
			for one: Array in who.get("team", []):
				assert_between(int(one[1]), 25, 26, "%s fights at the hills' levels" % who.id)
	for id: String in ["ciclista_hueros", "exploradora_hueros"]:
		assert_eq(LillomonMaps.npc("los_hueros", id).pays, 0.1, "%s pays a branch's share" % id)


func test_villalbilla_has_a_lower_street_and_a_game_kept_on_its_old_edge_walks_on() -> void:
	var built := 0
	for row: String in LillomonMaps.MAPS.villalbilla.rows:
		for letter in row:
			built += int(letter in "RBWD")
	assert_gt(built, 140, "a village, not a crossing")
	var free := _walked("villalbilla")
	for at: Vector2i in [Vector2i(25, 7), Vector2i(25, 8), Vector2i(24, 7), Vector2i(3, 1)]:
		var save := LillomonSave.new()
		save.party = [LillomonMonster.new("cangrillo", 30)]
		save.flags["rival"] = true
		save.map = "villalbilla"
		save.at = at
		var again := LillomonSave.from_dict(save.to_dict())
		assert_eq(again.at, at, "the same spot")
		assert_true(free.has(again.at), "on ground that is walked")
