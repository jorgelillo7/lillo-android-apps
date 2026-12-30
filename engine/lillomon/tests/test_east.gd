extends GutTest
## The road east of Meco: who may take it, where it ends for now, and what has to be seen on it.

const FURTHER := ["azuqueca", "carrizal", "puente_arabe", "guadalajara", "calle_mayor", "sanroque"]

const MAPS := ["tractores", "villanueva", "alovera"]
const WON := "league_champion"
const FIGHTS := {
	"tractores": ["ciclista_tractores", "tractorista_camino", "caminante_tractores"],
	"villanueva": ["corredor_villanueva", "patinadora_villanueva"],
	"alovera": ["pescador_canal", "exploradora_alovera"],
	"azuqueca": ["vidriero", "viajero_azuqueca", "jardinera_lapices", "pajarero_azuqueca"],
	"carrizal": ["pescador_carrizal", "patinadora_carrizal"],
	"puente_arabe": ["jefe_estacion", "remera_henares", "ciclista_puente_arabe"],
	"guadalajara": ["exploradora_guadalajara", "aprendiz_guadalajara"],
	"calle_mayor": ["viajero_guadalajara", "patinadora_guadalajara", "corredor_calle_mayor", "pescador_jardinillo"],
	"sanroque": ["corredor_sanroque", "hortelana_sanroque", "nela"],
}
const NINE := ["pano", "chatarra", "maqueta", "cantil", "claustro", "yeso", "hogaza", "carrizo", "barrio"]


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


func _has(language: String, key: String) -> bool:
	return LillomonTexts.WORDS[language].has(key)


func _picture_of(map: String, name: String) -> Dictionary:
	for building: Dictionary in LillomonTiles.buildings(map):
		if building.picture.ends_with("/%s.png" % name):
			return building
	return {}


func test_the_road_east_opens_once_the_story_is_won_and_not_a_step_before() -> void:
	var door := LillomonMaps.exit_at("meco", Vector2i(29, 13))
	assert_eq([door.to, door.flag, door.notice], ["tractores", WON, "road_needs_camino"])
	assert_false(LillomonMaps.exit_open(door, NINE, {"beat_sereno": true}), "nine stamps and the night watchman beaten are not the ending")
	assert_true(LillomonMaps.exit_open(door, NINE, {WON: true}))
	assert_true(LillomonAtlas.way("meco", "alovera", NINE, {}).is_empty(), "nobody is sent east before")
	assert_eq(LillomonAtlas.way("meco", "alovera", NINE, {WON: true}), ["meco", "tractores", "villanueva", "alovera"])
	assert_eq(LillomonAtlas.way("alovera", "meco", NINE, {WON: true}), ["alovera", "villanueva", "tractores", "meco"])
	for language: String in ["es", "en"]:
		assert_true(_has(language, "road_needs_camino"), language)


func test_the_guard_of_meco_stands_beside_the_way_and_says_another_thing_once_it_opens() -> void:
	var guard := LillomonMaps.npc("meco", "guardia_villanueva")
	assert_eq(guard.get("with", {}), {"flag": WON, "says": "guardia_paso"})
	assert_false(guard.has("until") or guard.has("from"), "he is always there")
	for side: Vector2i in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
		assert_true(LillomonMaps.exit_at("meco", Vector2i(guard.at[0], guard.at[1]) + side).is_empty(), "and never on the way itself")
	assert_true(LillomonMaps.walkable("meco", Vector2i(28, 13)), "the tile before the way out is free")
	for language: String in ["es", "en"]:
		assert_true(_has(language, "guardia_paso") and _has(language, "guardia_paso_2"), language)


func test_every_way_of_the_road_lands_on_open_ground_and_leads_back() -> void:
	for map: String in MAPS + FURTHER + ["meco"]:
		for exit: Dictionary in LillomonMaps.MAPS[map].exits:
			if not (map in MAPS + FURTHER or exit.to in MAPS + FURTHER):
				continue
			assert_true(LillomonMaps.MAPS.has(exit.to), "%s leads to a map that exists: %s" % [map, exit.to])
			var land := Vector2i(exit.land[0], exit.land[1])
			assert_true(LillomonMaps.walkable(exit.to, land), "%s lets out onto open ground of %s" % [map, exit.to])
			assert_true(LillomonMaps.exit_at(exit.to, land).is_empty(), "and not onto another way out")
			assert_true(LillomonMaps.MAPS[exit.to].exits.any(func(back: Dictionary) -> bool: return back.to == map), "%s leads back to %s" % [exit.to, map])
			assert_true(LillomonMaps.walkable(map, Vector2i(exit.at[0], exit.at[1])), "%s %s is a tile to step on" % [map, exit.at])
	assert_eq(LillomonMaps.MAPS.tractores.exits.map(func(e: Dictionary) -> String: return e.to), ["meco", "meco", "meco", "villanueva", "villanueva", "villanueva"])
	assert_eq(LillomonMaps.MAPS.villanueva.exits.map(func(e: Dictionary) -> String: return e.to), ["tractores", "tractores", "tractores", "alovera", "azuqueca", "azuqueca"])
	assert_eq(LillomonMaps.exit_at("villanueva", Vector2i(33, 9)).to, "alovera", "the way to Alovera leaves east by the avenue, and comes in by the west of it")
	for y in [20, 21]:
		var road := LillomonMaps.exit_at("villanueva", Vector2i(33, y))
		assert_eq([road.to, road.get("flag", ""), road.get("notice", "")], ["azuqueca", LillomonAtlas.SEEN + "alovera", "road_needs_alovera"], "the road east further south is Azuqueca's, shut until Alovera has been walked into")
		assert_false(road.has("stamp"), "and it asks for no stamp")
	assert_true(LillomonMaps.MAPS.villanueva.signs.any(func(s: Dictionary) -> bool: return s.text == "sign_azuqueca_cortada"), "and a sign names it")


func test_alovera_has_its_works_fenced_and_its_lane_open_and_no_rim_of_the_road_can_be_stood_on() -> void:
	assert_eq(LillomonMaps.MAPS.alovera.exits.map(func(e: Dictionary) -> String: return e.to), ["villanueva", "villanueva", "azuqueca", "azuqueca"], "back to Villanueva and on to Azuqueca")
	for exit: Dictionary in LillomonMaps.MAPS.alovera.exits:
		assert_false(exit.has("stamp") or exit.has("flag") or exit.has("after"), "the lane asks for nothing: whoever is here has been to Villanueva")
	for map: String in MAPS + FURTHER:
		var size := LillomonMaps.size(map)
		var walked := _reached(map)
		for at: Vector2i in walked:
			var rim := at.x == 0 or at.y == 0 or at.x == size.x - 1 or at.y == size.y - 1
			assert_true(not rim or not LillomonMaps.exit_at(map, at).is_empty(), "%s %s is a rim with no way out that can be walked to" % [map, at])
	var reached := _reached("alovera")
	var rows: Array = LillomonMaps.MAPS.alovera.rows
	var works := 0
	for y in rows.size():
		for x in str(rows[y]).length():
			works += 1 if rows[y][x] == "m" else 0
			if rows[y][x] == "m":
				assert_false(LillomonMaps.walkable("alovera", Vector2i(x, y)), "nobody stands on the works: %d,%d" % [x, y])
	assert_gt(works, 5, "the sand of the works lies behind its fence")
	assert_eq(LillomonMaps.MAPS.alovera.looks.m, "arena_obra")
	var combine := _picture_of("alovera", "cosechadora_6")
	assert_false(combine.is_empty(), "the combine still stands there")
	for exit: Dictionary in LillomonMaps.MAPS.alovera.exits.filter(func(e: Dictionary) -> bool: return e.to == "azuqueca"):
		assert_true(reached.has(Vector2i(exit.at[0], exit.at[1])), "and the lane goes past it to the map's edge")
		assert_false(Rect2i(combine.at, combine.size).has_point(Vector2i(exit.at[0], combine.at.y)), "the combine is off the lane")
	assert_eq(LillomonMaps.MAPS.alovera.looks.get("f", ""), "valla_playa")
	var church := Vector2i(-1, -1)
	var hall := Vector2i(-1, -1)
	for key: String in LillomonMaps.MAPS.alovera.pictures:
		var at := Vector2i(int(key.get_slice(",", 0)), int(key.get_slice(",", 1)))
		if LillomonMaps.MAPS.alovera.pictures[key] == "iglesia_alovera_7":
			church = at
		elif LillomonMaps.MAPS.alovera.pictures[key] == "ayuntamiento_6":
			hall = at
	assert_gt(hall.y - 2 - (church.y + 3), 4, "the square lies between the church's arcade and the roof of the town hall")
	for y in range(church.y + 3, hall.y - 2):
		assert_eq(str(rows[y]).substr(church.x, 7).replace("S", "x").replace("s", "x"), "xxxxxxx", "paving before the arcade, row %d" % y)
	for id: String in ["obrero_playa", "banista_playa", "cosechero"]:
		var who := LillomonMaps.npc("alovera", id)
		assert_true(reached.keys().any(func(at: Vector2i) -> bool: return absi(at.x - who.at[0]) + absi(at.y - who.at[1]) == 1), "%s can be asked why" % id)
	for sign: String in ["sign_playa_obras", "sign_cosechadora"]:
		assert_true(LillomonMaps.MAPS.alovera.signs.any(func(s: Dictionary) -> bool: return s.text == sign), sign)


func test_the_hump_lies_across_the_track_with_the_car_on_it_and_its_owner_beside() -> void:
	var hump := _picture_of("tractores", "resalto_coche_10")
	assert_false(hump.is_empty())
	assert_eq([hump.at, hump.size], [Vector2i(8, 19), Vector2i(10, 3)], "ten tiles of the track, from verge to verge")
	var art: Vector2 = load(hump.picture).get_size()
	assert_eq(art.x, 320.0)
	assert_gt(art.y, 3 * 32.0 + 64, "it rises two tiles over the track, the car on top of that")
	var reached := _reached("tractores")
	var track: Array = LillomonMaps.MAPS.tractores.rows
	for x in range(8, 18):
		for y in range(19, 22):
			assert_false(reached.has(Vector2i(x, y)), "nobody walks through it: %d,%d" % [x, y])
		assert_eq(track[22][x], "~", "the way round is squeezed along its foot")
		assert_ne(track[23][x], "~", "one tile wide")
	assert_true(reached.has(Vector2i(7, 20)) and reached.has(Vector2i(18, 20)), "the track reaches both of its feet")
	assert_true(reached.has(Vector2i(22, 1)) and reached.has(Vector2i(1, 20)), "and both ends are joined round it")
	for row: String in track:
		for letter: String in ["w", "k", "g"]:
			assert_false(row.contains(letter), "a dry track: no water, no ford, no bridge")
	assert_true(LillomonMaps.MAPS.tractores.signs.any(func(s: Dictionary) -> bool: return s.text == "sign_coche_resalto"))
	assert_true(LillomonTown.OPEN_GROUND.has("resalto_coche_10"), "it is ground, not a wall: it throws no wall's shade")
	var alberto := LillomonMaps.npc("tractores", "alberto")
	assert_eq([alberto.actor, alberto.facing, alberto.has("team")], ["alberto", "down", false], "Alberto stands under his car, turned to whoever comes, and does not fight")
	assert_true(alberto.at[0] > 10 and alberto.at[0] < 16 and alberto.at[1] == 23, "under the crest, off the way round")
	assert_true(reached.has(Vector2i(alberto.at[0], 22)), "and is spoken to from it")


func test_villanueva_has_its_mayor_its_square_and_its_roundabout() -> void:
	var town: Dictionary = LillomonMaps.MAPS.villanueva
	for name: String in ["iglesia_villanueva_7", "ayto_villanueva_6", "chalet_frances_4", "adosados_crema_6"]:
		var building := _picture_of("villanueva", name)
		assert_false(building.is_empty(), name)
		assert_true(ResourceLoader.exists(building.picture), name)
	assert_true(town.over.any(func(piece: Dictionary) -> bool: return piece.picture == "victoria_3"), "the winged statue stands on the roundabout")
	var pablo := LillomonMaps.npc("villanueva", "pablo")
	assert_eq(pablo.actor, "pablo")
	assert_false(pablo.has("team"), "the mayor does not fight")
	var chalet := _picture_of("villanueva", "chalet_frances_4")
	assert_true(pablo.at[0] >= chalet.at.x and pablo.at[0] < chalet.at.x + chalet.size.x and pablo.at[1] > chalet.at.y, "Pablo stands at his own door")
	for id: String in ["alberto", "pablo"]:
		assert_true(ResourceLoader.exists("res://assets/actors/%s.png" % id))
		for language: String in ["es", "en"]:
			assert_true(_has(language, id) and _has(language, id + "_2") and _has(language, "name_" + id), "%s in %s" % [id, language])
	assert_true(town.npcs.any(func(n: Dictionary) -> bool: return n.has("shop")) and town.npcs.any(func(n: Dictionary) -> bool: return n.get("vet", false)), "a shop and a vet after the track")


func test_everybody_on_the_road_can_be_reached_and_speaks_both_languages() -> void:
	for map: String in MAPS + FURTHER:
		var reached := _reached(map)
		var place: Dictionary = LillomonMaps.MAPS[map]
		for who: Dictionary in place.npcs:
			var at := Vector2i(who.at[0], who.at[1])
			assert_true([Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT].any(func(side: Vector2i) -> bool: return reached.has(at + side)), "%s of %s can be spoken to" % [who.id, map])
			assert_true(ResourceLoader.exists("res://assets/actors/%s.png" % who.actor), who.actor)
		for sign: Dictionary in place.signs:
			var at := Vector2i(sign.at[0], sign.at[1])
			assert_true([Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT].any(func(side: Vector2i) -> bool: return reached.has(at + side)), "%s of %s can be read" % [sign.text, map])
			for language: String in ["es", "en"]:
				assert_true(_has(language, sign.text), "%s in %s" % [sign.text, language])
		for find: Dictionary in place.get("finds", []):
			assert_true(reached.has(Vector2i(find.at[0], find.at[1])), "%s can be picked up" % find.id)
		for language: String in ["es", "en"]:
			assert_true(_has(language, "map_" + map) and _has(language, "short_" + map), "%s is named in %s" % [map, language])
		assert_eq(place.npcs.filter(func(n: Dictionary) -> bool: return n.has("team")).map(func(n: Dictionary) -> String: return n.id), FIGHTS[map])


func test_who_fights_on_the_road_is_past_the_league_and_under_the_cap() -> void:
	for map: String in MAPS + FURTHER:
		for id: String in FIGHTS[map]:
			var who := LillomonMaps.npc(map, id)
			assert_true(LillomonMaps.trainers().has(id) or who.has("dojo"), id)
			assert_eq(who.pays, 0.1, id)
			for language: String in ["es", "en"]:
				for part: String in ["", "_lost", "_after"]:
					assert_false(LillomonTexts.for_language(language).lines(id + part).is_empty(), "%s%s in %s" % [id, part, language])
				assert_true(_has(language, "name_" + id), id)
			for member: Array in who.team:
				assert_true(LillomonBestiary.SPECIES.has(member[0]), "%s carries a creature that exists: %s" % [id, member[0]])
				if map in FURTHER:
					assert_between(int(member[1]), 49, 52, "%s %s" % [id, member[0]])
				else:
					assert_between(int(member[1]), 44, 50, "%s %s" % [id, member[0]])
				assert_lte(int(member[1]), LillomonMonster.MAX_LEVEL)
	var wild: Dictionary = LillomonMaps.MAPS.tractores
	assert_eq(wild.levels, [44, 46])
	for species: String in wild.wild + wild.night + [wild.rare]:
		assert_true(LillomonBestiary.SPECIES.has(species), species)
	assert_true(LillomonMaps.MAPS.villanueva.wild.is_empty() and LillomonMaps.MAPS.alovera.wild.is_empty() and LillomonMaps.MAPS.azuqueca.wild.is_empty(), "nothing wild in the towns")
	var ponds: Dictionary = LillomonMaps.MAPS.carrizal
	assert_eq(ponds.levels, [47, 50])
	for species: String in ponds.wild + ponds.night + [ponds.rare]:
		assert_true(LillomonBestiary.SPECIES.has(species), species)
	assert_eq(LillomonMonster.MAX_LEVEL, 60, "the highest level stays where it was")
	for map: String in FURTHER:
		assert_false(LillomonMaps.MAPS[map].npcs.any(func(n: Dictionary) -> bool: return n.has("stamp")), "nobody in %s gives a stamp" % map)


func test_the_road_has_a_sheet_of_its_own_and_a_goal_that_names_it() -> void:
	for map: String in MAPS:
		assert_eq(LillomonAtlas.sheet_of(map), 8, map)
	for language: String in ["es", "en"]:
		assert_true(_has(language, "atlas_sheet_8") and _has(language, "goal_villanueva") and _has(language, "goal_alovera"), language)
	var save := LillomonSave.new()
	save.party = [LillomonMonster.new("cangrillo", 50)]
	save.stamps = NINE.duplicate()
	save.flags = {"rival": true, "beat_sereno": true, WON: true}
	assert_eq(save.goal()[0], "goal_casa_luisin", "first the house that the ending opens")
	save.flags[LillomonAtlas.SEEN + "luisin"] = true
	assert_eq(save.goal()[0], "goal_villanueva", "then the road that has opened")
	save.flags[LillomonAtlas.SEEN + "villanueva"] = true
	assert_eq(save.goal()[0], "goal_alovera", "then the town at the end of the avenue")
	save.flags[LillomonAtlas.SEEN + "alovera"] = true
	assert_eq(save.goal()[0], "goal_azuqueca", "then the town the lane leads to")
	save.flags[LillomonAtlas.SEEN + "azuqueca"] = true
	assert_eq(save.goal()[0], "goal_carrizal", "then its ponds")
	save.flags[LillomonAtlas.SEEN + "carrizal"] = true
	assert_eq(save.goal()[0], "goal_puente_arabe", "then the old bridge up the river")
	save.flags[LillomonAtlas.SEEN + "puente_arabe"] = true
	assert_eq(save.goal()[0], "goal_guadalajara", "then the town on its hill")
	save.flags[LillomonAtlas.SEEN + "guadalajara"] = true
	assert_eq(save.goal()[0], "goal_calle_mayor", "then its main street, on to the south square")
	save.flags[LillomonAtlas.SEEN + "calle_mayor"] = true
	assert_eq(save.goal()[0], "goal_sanroque", "then the promenade at its far end")
	save.flags[LillomonAtlas.SEEN + "sanroque"] = true
	assert_eq(save.goal()[0], "goal_patio_leones", "then the tale that sends further east")
	for town: String in ["villanueva", "alovera", "azuqueca", "carrizal", "puente_arabe", "guadalajara", "calle_mayor", "sanroque"]:
		assert_eq(LillomonAtlas.GOALS["goal_" + town][0], town)
		assert_eq(LillomonAtlas.sheet_of(town), 8, town)
		for language: String in ["es", "en"]:
			assert_true(_has(language, "goal_" + town) and _has(language, "map_" + town) and _has(language, "short_" + town), town)


func test_meco_has_a_street_of_twin_houses_along_its_south_and_one_sign_for_them() -> void:
	var pictures: Dictionary = LillomonMaps.MAPS.meco.pictures
	var twins := pictures.keys().filter(func(at: String) -> bool: return String(pictures[at]).begins_with("adosados"))
	assert_eq(twins.size(), 3, "three pairs of twins")
	for at: String in twins:
		var foot := Vector2i(int(at.get_slice(",", 0)), int(at.get_slice(",", 1)) + 3)
		assert_gt(foot.y, 36, "south of the town that was there")
		for x in 6:
			assert_true(LillomonMaps.walkable("meco", foot + Vector2i(x, 0)), "the street runs before every door")
			assert_true(LillomonMaps.exit_at("meco", foot + Vector2i(x, -1)).is_empty(), "and none of them opens")
	assert_eq(LillomonMaps.MAPS.meco.signs.filter(func(s: Dictionary) -> bool: return s.text == "sign_urbanizacion").size(), 1)
	assert_true(LillomonMaps.walkable("meco", Vector2i(26, 41)), "and the sign is read from the street")


func test_azuqueca_is_known_at_first_sight_and_none_of_it_is_cut_by_the_edge() -> void:
	for name: String in ["iglesia_azuqueca_7", "ayto_azuqueca_7", "santa_teresa_5", "ermita_soledad_3", "estacion_azuqueca_6", "vidriera_12", "quiosco_musica_3"]:
		var building := _picture_of("azuqueca", name)
		assert_false(building.is_empty(), name)
		var art: Texture2D = load(building.picture)
		assert_lte(art.get_height(), (building.at.y + building.size.y) * 32, "%s is whole under the top of the map" % name)
		assert_lte(building.at.x + building.size.x, LillomonMaps.size("azuqueca").x - 1, "%s is whole before the east edge" % name)
	var church := _picture_of("azuqueca", "iglesia_azuqueca_7")
	var hall := _picture_of("azuqueca", "ayto_azuqueca_7")
	var moved := _picture_of("azuqueca", "santa_teresa_5")
	var works := _picture_of("azuqueca", "vidriera_12")
	var station := _picture_of("azuqueca", "estacion_azuqueca_6")
	assert_true(hall.at.x < church.at.x and hall.at.y > church.at.y, "the town hall is south-west of San Miguel")
	assert_true(moved.at.x < hall.at.x and moved.at.y > hall.at.y, "the moved church is on the west side, below the town hall")
	var rows: Array = LillomonMaps.MAPS.azuqueca.rows
	var rails := range(rows.size()).filter(func(y: int) -> bool: return str(rows[y]).count("t") > 30)
	assert_eq(rails.size(), 2, "the railway crosses the whole map")
	assert_true(station.at.y + station.size.y <= rails[0] and works.at.y > rails[1], "the station on the town's side of it, the glassworks beyond")
	assert_eq([LillomonMaps.MAPS.azuqueca.looks.C, LillomonMaps.MAPS.azuqueca.looks.P], ["palmera", "lapices"])
	assert_true(LillomonMaps.MAPS.azuqueca.over.any(func(piece: Dictionary) -> bool: return piece.picture == "bola_piedra" and piece.has("foot")), "the stone ball stands on its roundabout")
	var bridges: Array = LillomonMaps.MAPS.azuqueca.over.filter(func(piece: Dictionary) -> bool: return piece.picture == "pasarela_via")
	assert_eq(bridges.size(), 1, "one footbridge over the railway")
	assert_true(bridges[0].has("floor"), "laid under whoever walks it")
	var deck: Texture2D = load("res://assets/buildings/pasarela_via.png")
	var span := Rect2(Vector2(bridges[0].floor[0], bridges[0].floor[1]) * 32, deck.get_size())
	var crossed := 0
	for y: int in rails:
		for x in str(rows[y]).length():
			if LillomonMaps.walkable("azuqueca", Vector2i(x, y)):
				crossed += 1
				assert_true(span.encloses(Rect2(x * 32, y * 32, 32, 32)), "the rails are crossed on the footbridge only: %d,%d" % [x, y])
	assert_eq(crossed, 4)
	for y in [rails[0] - 1, rails[1] + 1]:
		assert_true(span.has_point(Vector2(15.5, y + 0.5) * 32), "its steps come down on each side of the rails")
	var train: Dictionary = LillomonMaps.MAPS.azuqueca.over.filter(func(piece: Dictionary) -> bool: return piece.picture == "tren_parado")[0]
	assert_gt(train.foot[0] * 32.0, span.end.x, "and the standing train is clear of it")
	assert_eq(LillomonMaps.STATIONS.azuqueca.sign, "sign_estacion_azuqueca", "Lejanías stops here")
	assert_eq(LillomonMaps.halts({LillomonAtlas.SEEN + "meco": true}, "apeadero"), [], "and sells no ticket to it before it has been walked into")
	assert_true(LillomonMaps.halts({LillomonAtlas.SEEN + "azuqueca": true}, "apeadero").has("azuqueca"))


func test_the_road_on_from_azuqueca_is_shut_by_a_float_and_the_river_path_is_open_past_its_nest() -> void:
	assert_eq(LillomonMaps.MAPS.azuqueca.exits.map(func(e: Dictionary) -> String: return e.to), ["villanueva", "villanueva", "alovera", "alovera", "carrizal", "carrizal"])
	assert_eq(LillomonMaps.MAPS.carrizal.exits.map(func(e: Dictionary) -> String: return e.to), ["azuqueca", "azuqueca", "puente_arabe", "puente_arabe"])
	assert_false(LillomonMaps.MAPS.has("playa"), "the beach stays as Alovera's fenced works")
	var town := _reached("azuqueca")
	var float_ := _picture_of("azuqueca", "carroza_2")
	assert_false(float_.is_empty(), "a float of the parade stands in the road east")
	assert_eq(LillomonMaps.tile("azuqueca", float_.at + Vector2i.LEFT), "=", "across the main street")
	assert_eq(float_.at.x + float_.size.x, LillomonMaps.size("azuqueca").x - 1, "from the street's end to the edge")
	for at: Vector2i in town:
		assert_lt(at.x, LillomonMaps.size("azuqueca").x - 1, "nobody leaves by the east: %s" % at)
		assert_false(Rect2i(float_.at, float_.size).has_point(at), "or walks through the float: %s" % at)
	var ponds := _reached("carrizal")
	var nests: Array = []
	var rows: Array = LillomonMaps.MAPS.carrizal.rows
	for y in rows.size():
		for x in str(rows[y]).length():
			if rows[y][x] == "H":
				nests.append(Vector2i(x, y))
	assert_eq(LillomonMaps.MAPS.carrizal.looks.H, "nidos")
	assert_gt(nests.size(), 0, "the nest lies beside the river path now")
	for exit: Dictionary in LillomonMaps.MAPS.carrizal.exits.filter(func(e: Dictionary) -> bool: return e.to == "puente_arabe"):
		assert_true(ponds.has(Vector2i(exit.at[0], exit.at[1])), "and the path is walked past it to the bridge")
		assert_false(exit.has("stamp") or exit.has("flag") or exit.has("after"), "with nothing asked")
		assert_false(nests.has(Vector2i(exit.at[0], exit.at[1])))
	for told: Array in [["azuqueca", "carrocera", "sign_carrozas", town], ["carrizal", "pajarera_carrizal", "sign_camino_rio", ponds]]:
		var who := LillomonMaps.npc(told[0], told[1])
		assert_false(who.has("team"), "%s talks and does not fight" % told[1])
		assert_true(told[3].keys().any(func(at: Vector2i) -> bool: return absi(at.x - who.at[0]) + absi(at.y - who.at[1]) == 1), "%s can be asked why" % told[1])
		assert_true(LillomonMaps.MAPS[told[0]].signs.any(func(s: Dictionary) -> bool: return s.text == told[2]), told[2])
		for language: String in ["es", "en"]:
			assert_gt(LillomonTexts.for_language(language).lines(who.says).size(), 1, "%s in %s" % [who.says, language])
			assert_false(LillomonTexts.for_language(language).lines(who.says + "_2").is_empty())
	for line: String in LillomonTexts.for_language("es").lines("pajarera_carrizal"):
		assert_true(line.begins_with("(") and line.ends_with(")"), "the birdwatcher whispers: %s" % line)


func test_the_ponds_have_straight_banks_round_islets_the_plant_to_the_west_and_the_river_east_and_south() -> void:
	var rows: Array = LillomonMaps.MAPS.carrizal.rows
	var size := LillomonMaps.size("carrizal")
	var looks: Dictionary = LillomonMaps.MAPS.carrizal.looks
	assert_eq([looks.S, looks.F, looks.y, looks.P, looks.M], ["islote", "fochas", "garza_real", "calamon", "patos_laguna"])
	var islets := 0
	var birds := 0
	for y in size.y:
		for x in size.x:
			islets += 1 if rows[y][x] == "S" else 0
			birds += 1 if rows[y][x] in "FyPM" else 0
			if rows[y][x] == "S":
				assert_eq(rows[y][x - 1], "w", "an islet lies in the water")
	assert_gt(islets, 5)
	assert_gt(birds, 8)
	var tanks := LillomonTiles.buildings("carrizal").filter(func(b: Dictionary) -> bool: return b.picture.ends_with("/tanque_redondo.png"))
	assert_eq(tanks.size(), 3, "the plant's round tanks")
	for tank: Dictionary in tanks:
		assert_lt(tank.at.x, 3, "stand on the west side")
		assert_eq(rows[tank.at.y][3], "f", "behind the fence")
	assert_false(_picture_of("carrizal", "observatorio_5").is_empty(), "the hide")
	for y in range(1, 26):
		assert_true(str(rows[y]).substr(25, 4).contains("ww"), "the river runs down the east side, row %d" % y)
	assert_gt(str(rows[28]).count("w"), 24, "and round the south")
	assert_true(LillomonMaps.MAPS.carrizal.signs.any(func(s: Dictionary) -> bool: return s.text == "sign_cuatro_lagunas"), "one sign names the four ponds together")


func test_the_wheat_that_moves_without_wind_leaves_one_wake_a_witness_and_a_line_in_a_logbook() -> void:
	var wakes: Array = LillomonMaps.MAPS.azuqueca.over.filter(func(piece: Dictionary) -> bool: return piece.picture == "estela_trigo")
	assert_eq(wakes.size(), 1)
	assert_true(ResourceLoader.exists("res://assets/buildings/estela_trigo.png"))
	var field := Rect2i(wakes[0].floor[0], wakes[0].floor[1], wakes[0].tiles[0], wakes[0].tiles[1])
	assert_eq(field.position.x, 0, "the wake runs out of the map by its edge")
	for y in range(field.position.y, field.end.y):
		for x in range(field.position.x, field.end.x):
			assert_eq(LillomonMaps.tile("azuqueca", Vector2i(x, y)), "$", "it lies on wheat, where nobody walks: %d,%d" % [x, y])
	var witness := LillomonMaps.npc("azuqueca", "vigia_trigo")
	assert_eq(witness.at[0], field.end.x, "the witness stands at the edge of the field")
	assert_false(witness.has("team"))
	assert_true(LillomonMaps.MAPS.azuqueca.signs.any(func(s: Dictionary) -> bool: return s.text == "sign_estela_trigo"))
	assert_true(LillomonMaps.MAPS.carrizal.signs.any(func(s: Dictionary) -> bool: return s.text == "sign_cuaderno_aves"), "the hide's logbook")
	for language: String in ["es", "en"]:
		assert_true(str(LillomonTexts.WORDS[language].sign_cuaderno_aves).contains("07:40"), language)
		assert_false(LillomonTexts.for_language(language).lines("vigia_trigo").is_empty(), language)
	for map: String in FURTHER:
		assert_eq(LillomonMaps.MAPS[map].has("sightings"), map == "carrizal", "one thing is glimpsed before the city, by the hide: %s" % map)
		for species: String in LillomonMaps.MAPS[map].wild + LillomonMaps.MAPS[map].get("night", []):
			assert_ne(species, "ballenares")
	assert_eq(LillomonMaps.homes("ballenares"), [], "and no creature comes with it")


func test_the_park_of_the_north_has_a_ship_on_dry_land_and_a_lookout_who_has_seen_the_wheat_move() -> void:
	var ship := _picture_of("azuqueca", "barco_juegos_8")
	var church := _picture_of("azuqueca", "iglesia_azuqueca_7")
	assert_false(ship.is_empty())
	assert_eq(ship.size.x, 8, "eight tiles long")
	assert_true(ship.at.y < church.at.y and ship.at.x < church.at.x, "north of the church and a little west, as the park is")
	var art: Texture2D = load(ship.picture)
	assert_lte(art.get_height(), (ship.at.y + ship.size.y) * 32, "whole under the top of the map")
	assert_true(LillomonTown.OPEN_GROUND.has("barco_juegos_8"), "a thing to play on, not a wall: it throws no wall's shade")
	var reached := _reached("azuqueca")
	var lookout := LillomonMaps.npc("azuqueca", "vigia_barco")
	for x in range(ship.at.x - 1, ship.at.x + ship.size.x + 1):
		assert_true(reached.has(Vector2i(x, ship.at.y + ship.size.y)) or x == lookout.at[0], "sand to walk on before it: %d" % x)
		assert_eq(LillomonMaps.tile("azuqueca", Vector2i(x, ship.at.y + ship.size.y)), "a")
	assert_eq(lookout.at[1], ship.at.y + ship.size.y, "the lookout plays at its foot")
	assert_false(lookout.has("team"))
	assert_true(LillomonMaps.MAPS.azuqueca.signs.any(func(s: Dictionary) -> bool: return s.text == "sign_barco_parque"))
	assert_true(str(LillomonTexts.WORDS.es.vigia_barco).contains("¡Trigo a la vista!") and str(LillomonTexts.WORDS.en.vigia_barco).contains("Wheat ahoy!"))
	for language: String in ["es", "en"]:
		for key: String in ["vigia_barco", "vigia_barco_2", "sign_barco_parque"]:
			var words := str(LillomonTexts.WORDS[language][key]).to_lower()
			for said: String in ["ballena", "whale", "ballenares"]:
				assert_false(words.contains(said), "%s does not say what it is (%s)" % [key, language])


func test_the_old_bridge_joins_the_station_bank_to_the_town_bank_over_a_river_nobody_wades() -> void:
	var rows: Array = LillomonMaps.MAPS.puente_arabe.rows
	var size := LillomonMaps.size("puente_arabe")
	var reached := _reached("puente_arabe")
	var station := _picture_of("puente_arabe", "estacion_guadalajara_7")
	var faces: Array = LillomonMaps.MAPS.puente_arabe.over.filter(func(piece: Dictionary) -> bool: return piece.picture == "puente_arabe_cara")
	assert_eq(faces.size(), 1, "the bridge shows one face, under its deck")
	assert_true(faces[0].has("floor"))
	var deck: Array = []
	for y in size.y:
		assert_true(str(rows[y]).contains("ww") or str(rows[y]).contains("--"), "the river runs the whole height of the map, under the deck or in the open, row %d" % y)
		for x in size.x:
			if rows[y][x] == "-":
				deck.append(Vector2i(x, y))
				assert_true(reached.has(Vector2i(x, y)), "the deck is walked")
			assert_false(rows[y][x] == "w" and LillomonMaps.walkable("puente_arabe", Vector2i(x, y)))
	assert_eq(deck.size(), 22, "eleven tiles long and two wide")
	assert_eq(faces[0].floor, [deck[0].x, deck[-1].y + 1], "the face hangs from the deck's south side, end to end")
	for y in range(deck[-1].y + 1, size.y):
		for x in range(deck[0].x, deck[-1].x):
			if y <= deck[-1].y + 5:
				assert_eq(rows[y][x] in "wSMj", true, "the water goes on downstream of every arch (%d, %d)" % [x, y])
	assert_lt(station.at.x + station.size.x, deck[0].x, "the station is on the west bank")
	var zoo: Array = []
	for y in size.y:
		for x in size.x:
			if rows[y][x] in "d23P":
				zoo.append(Vector2i(x, y))
				assert_gt(x, deck[0].x, "the zoo is on the town bank")
				assert_gt(y, deck[-1].y, "downstream of the bridge")
				assert_false(LillomonMaps.walkable("puente_arabe", Vector2i(x, y)))
	assert_eq(zoo.size(), 5, "a buck, a doe, a pair lying down and two mouflons, behind their fences")
	assert_eq([LillomonMaps.MAPS.puente_arabe.looks.d, LillomonMaps.MAPS.puente_arabe.looks["2"], LillomonMaps.MAPS.puente_arabe.looks.P, LillomonMaps.MAPS.puente_arabe.looks.G], ["gamo", "gama", "muflon", "puerta_zoo"])
	assert_eq(LillomonMaps.MAPS.puente_arabe.exits.map(func(e: Dictionary) -> String: return e.to).slice(0, 2), ["carrizal", "carrizal"])
	for at: Vector2i in reached:
		assert_gt(at.x, 0, "the road to Azuqueca leaves nobody out by the west: %s" % at)
	assert_true(LillomonMaps.MAPS.puente_arabe.signs.any(func(s: Dictionary) -> bool: return s.text == "sign_carretera_azuqueca"), "and a sign says why")
	assert_eq(LillomonMaps.STATIONS.keys()[-1], "puente_arabe", "the line ends here")
	assert_eq(LillomonMaps.halts({LillomonAtlas.SEEN + "azuqueca": true}, "azuqueca"), [], "no ticket to it before it has been walked into")
	assert_true(LillomonMaps.halts({LillomonAtlas.SEEN + "puente_arabe": true}, "azuqueca").has("puente_arabe"))
	var train: Dictionary = LillomonMaps.MAPS.puente_arabe.over.filter(func(piece: Dictionary) -> bool: return piece.picture == "tren_parado")[0]
	assert_eq(rows[train.foot[1]][train.foot[0]], "t", "a train stands on the line")
	assert_eq(LillomonMaps.MAPS.puente_arabe.levels, [48, 51])


func test_the_zoo_is_only_looked_at_and_its_people_say_so_without_naming_any_other_game() -> void:
	for id: String in ["cuidador_zoo", "contador_zoo"]:
		var who := LillomonMaps.npc("puente_arabe", id)
		assert_false(who.has("team") or who.has("shop"), "%s only talks" % id)
	assert_false(LillomonMaps.MAPS.puente_arabe.has("finds") and LillomonMaps.MAPS.puente_arabe.finds.any(func(f: Dictionary) -> bool: return f.item == "chupete"), "nothing to catch with is handed out")
	for language: String in ["es", "en"]:
		for key: String in ["cuidador_zoo", "cuidador_zoo_2", "contador_zoo", "contador_zoo_2", "sign_zoo", "sign_zoo_piedras", "sign_zoo_ciervos"]:
			assert_true(_has(language, key), "%s in %s" % [key, language])
			var words := str(LillomonTexts.WORDS[language][key]).to_lower()
			for said: String in ["safari", "pok", "ball", "lobo", "wolf", "oso", "bear", "lince", "lynx"]:
				assert_false(words.contains(said), "%s says nothing of %s (%s)" % [key, said, language])
	assert_true(str(LillomonTexts.WORDS.es.cuidador_zoo).contains("chupetes"), "the keeper speaks of the game's own thing to catch with")
	assert_true(str(LillomonTexts.WORDS.es.sign_zoo_piedras).contains("Es un gamo."))


func test_the_old_town_is_entered_by_the_north_and_shows_the_palace_first_and_the_rest_a_resident_names() -> void:
	var town: Dictionary = LillomonMaps.MAPS.guadalajara
	var size := LillomonMaps.size("guadalajara")
	var palace := _picture_of("guadalajara", "palacio_puntas_11")
	var hall := _picture_of("guadalajara", "ayuntamiento_guadalajara_7")
	var ways: Array = town.exits.filter(func(e: Dictionary) -> bool: return e.to == "puente_arabe")
	assert_eq(ways.size(), 2)
	for way: Dictionary in ways:
		assert_eq(way.at[1], 0, "the way in is at the north edge")
		assert_lt(way.at[0], palace.at.x, "west of the palace, which is the first thing seen")
	assert_lt(palace.at.y + palace.size.y, size.y / 3, "the palace is at the top")
	assert_lt(palace.at.x + palace.size.x, size.x / 2, "and to the left")
	assert_gt(hall.at.y, palace.at.y + palace.size.y, "the town hall is below it")
	assert_lt(absi(hall.at.x - palace.at.x), 2, "under it, joined by one street")
	var door: Dictionary = town.exits.filter(func(e: Dictionary) -> bool: return e.to == "patio_leones")[0]
	assert_eq(Vector2i(door.at[0], door.at[1]), palace.at + Vector2i(3, palace.size.y - 1), "the palace door is the fourth tile of eleven, left of the middle")
	for seen: String in ["concatedral_8", "torreon_alamin_3", "torreon_cinco_3", "alcazar_ruinas_6", "casas_plaza_mayor_10", "mercado_abastos_5", "palacio_cotilla_4", "abside_3", "santiago_6", "palacio_mendoza_5", "palacio_davalos_6"]:
		assert_true(town.pictures.values().has(seen), "%s stands in the town" % seen)
	assert_true(town.over.any(func(piece: Dictionary) -> bool: return piece.picture == "puente_infantas"), "the little bridge is where the street crosses the ravine")
	var church := _picture_of("guadalajara", "concatedral_8")
	var tower := _picture_of("guadalajara", "torreon_alamin_3")
	assert_gt(church.at.x, hall.at.x + hall.size.x, "the brick church in the east")
	assert_between(int(tower.at.x) - int(church.at.x + church.size.x), 0, 3, "a step west of the tower of the wall")
	assert_eq(church.at.y + church.size.y, tower.at.y + tower.size.y, "on the same street, in the north")
	assert_eq(LillomonMaps.tile("guadalajara", Vector2i(church.at.x + 3, church.at.y + church.size.y)), "x", "with its square before its porch")
	var square := _picture_of("guadalajara", "casas_plaza_mayor_10")
	var santiago := _picture_of("guadalajara", "santiago_6")
	var school := _picture_of("guadalajara", "palacio_mendoza_5")
	assert_eq(square.at.y, hall.at.y, "the houses of the main square stand in a line with the town hall")
	assert_gt(santiago.at.x, square.at.x + square.size.x, "Santiago is east of the square")
	assert_lt(santiago.at.y, square.at.y, "and a little north of it")
	assert_eq(school.at.y, santiago.at.y, "with the palace that is a school beside it")
	assert_lte(school.at.x - santiago.at.x - santiago.size.x, 1)
	var ways_south: Array = town.exits.filter(func(e: Dictionary) -> bool: return e.to == "calle_mayor")
	assert_eq(ways_south.map(func(e: Dictionary) -> int: return e.at[1]), [size.y - 1, size.y - 1], "the main street leaves by the south edge")
	assert_gte(size.x * size.y, 1600, "the town is larger than any village of the road")
	var resident := LillomonMaps.npc("guadalajara", "vecina_ocho")
	assert_false(resident.has("team"))
	for language: String in ["es", "en"]:
		var said := " ".join(LillomonTexts.WORDS[language].vecina_ocho)
		for named: String in (["palacio", "ayuntamiento", "ladrillo", "media iglesia", "templete", "torreón", "puente viejo", "panteón"] if language == "es" else ["palace", "town hall", "brick church", "half church", "bandstand", "tower", "old bridge", "pantheon"]):
			assert_true(said.contains(named), "the resident names %s (%s)" % [named, language])
	assert_eq(town.levels, [48, 51])
	assert_false(town.has("stamp"))


func test_the_old_town_is_paved_and_keeps_its_grass_to_the_ravines_the_bank_and_the_park() -> void:
	var town: Dictionary = LillomonMaps.MAPS.guadalajara
	var green := [Rect2i(1, 1, 5, 34), Rect2i(20, 2, 18, 7), Rect2i(43, 9, 2, 8)]
	var tall := 0
	for y in town.rows.size():
		for x in str(town.rows[y]).length():
			var letter := str(town.rows[y])[x]
			if letter == ",":
				tall += 1
				assert_true(x <= 5 or x >= 43, "tall grass only in a ravine: %d, %d" % [x, y])
			if letter in ".,":
				assert_true(green.any(func(box: Rect2i) -> bool: return box.has_point(Vector2i(x, y))), "grass only where the town keeps it: %d, %d" % [x, y])
	assert_gt(tall, 40, "and there is enough of it to meet what is wild")
	assert_true(town.over.any(func(piece: Dictionary) -> bool: return piece.picture == "suelo_guadalajara"), "roofs, steps and ravine walls lie on the ground")
	for x in range(1, 6):
		assert_true(str(town.rows[20])[x] in ".,", "the west ravine is five tiles wide")
	var street: Dictionary = LillomonMaps.MAPS.calle_mayor
	var park := Rect2i(26, 19, 11, 13)
	for y in street.rows.size():
		for x in str(street.rows[y]).length():
			assert_ne(str(street.rows[y])[x], ",", "nothing wild lives on the main street")
			if str(street.rows[y])[x] == ".":
				assert_true(park.has_point(Vector2i(x, y)), "its only grass is the park's: %d, %d" % [x, y])
	assert_true(street.wild.is_empty())


func test_the_main_street_runs_between_house_rows_to_the_south_square_and_its_park() -> void:
	var street: Dictionary = LillomonMaps.MAPS.calle_mayor
	var size := LillomonMaps.size("calle_mayor")
	assert_eq(street.exits.map(func(e: Dictionary) -> String: return e.to), ["guadalajara", "guadalajara", "sanroque", "sanroque"])
	var down: Array = LillomonMaps.MAPS.guadalajara.exits.filter(func(e: Dictionary) -> bool: return e.to == "calle_mayor")
	for i in 2:
		assert_eq(street.exits[i].at, [down[i].at[0], 0], "the street comes in where it left the map above")
		assert_eq(street.exits[i + 2].at[0], size.x - 1, "and San Roque is out by the east")
	var houses: Array = LillomonTiles.buildings("calle_mayor").filter(func(b: Dictionary) -> bool: return str(b.picture).contains("casa_miradores"))
	assert_gte(houses.size(), 8, "rows of houses")
	var way: int = street.exits[0].at[0]
	assert_true(houses.any(func(b: Dictionary) -> bool: return b.at.x + b.size.x <= way) and houses.any(func(b: Dictionary) -> bool: return b.at.x > way + 1), "on both sides of the street")
	var church := _picture_of("calle_mayor", "iglesia_plaza_7")
	var garden := _picture_of("calle_mayor", "neptuno_3")
	var bandstand := _picture_of("calle_mayor", "templete_blanco_3")
	assert_gt(church.at.y, size.y * 2 / 3, "the half church closes the south")
	assert_lt(garden.at.y, church.at.y, "the little garden comes before it")
	assert_gt(_picture_of("calle_mayor", "san_nicolas_6").at.x, garden.at.x, "with its church on the east side")
	assert_gt(bandstand.at.x, church.at.x + church.size.x, "the park is east of the square")
	for seen: String in ["carmen_6", "fuente_seta_3", "fuente_corona_3", "puerta_bejanque_3"]:
		assert_false(_picture_of("calle_mayor", seen).is_empty(), "%s stands there" % seen)
	var rows: Array = street.rows
	var deep := 0
	for y in range(church.at.y - 1, -1, -1):
		if str(rows[y])[church.at.x] == "x":
			deep += 1
		elif deep > 0:
			break
	assert_gte(deep, 5, "the square north of the half church is five rows deep")
	assert_gte(load(church.picture).get_height(), 200, "and the church stands at its height")
	assert_gte(load(_picture_of("guadalajara", "concatedral_8").picture).get_height(), 280, "as the brick church's tower does")
	for at: Vector2i in _reached("calle_mayor"):
		for b: Dictionary in LillomonTiles.buildings("calle_mayor"):
			var top: int = (b.at.y + b.size.y) * LillomonTiles.SIZE - load(b.picture).get_height()
			assert_false(at.x >= b.at.x and at.x < b.at.x + b.size.x and at.y < b.at.y and (at.y + 1) * LillomonTiles.SIZE - top > 13, "nobody walks behind %s at %s" % [b.picture, at])
	for at: Vector2i in _reached("guadalajara"):
		for b: Dictionary in LillomonTiles.buildings("guadalajara"):
			var top: int = (b.at.y + b.size.y) * LillomonTiles.SIZE - load(b.picture).get_height()
			assert_false(at.x >= b.at.x and at.x < b.at.x + b.size.x and at.y < b.at.y and (at.y + 1) * LillomonTiles.SIZE - top > 13, "nobody walks behind %s at %s" % [b.picture, at])
	for language: String in ["es", "en"]:
		for key: String in ["sign_santo_domingo", "sign_carmen", "sign_san_nicolas", "sign_calle_mayor_sur", "goal_calle_mayor"]:
			assert_true(_has(language, key), "%s in %s" % [key, language])


func test_the_storyteller_of_the_courtyard_never_reaches_the_end_and_sends_to_hita() -> void:
	assert_true(LillomonMaps.indoors("patio_leones"))
	assert_eq(LillomonMaps.MAPS.patio_leones.exits.map(func(e: Dictionary) -> String: return e.to), ["guadalajara"])
	var court: Array = LillomonMaps.MAPS.patio_leones.rows
	assert_eq(LillomonMaps.MAPS.patio_leones.looks.y, "columna_patio")
	for x in [2, str(court[0]).length() - 3]:
		var columns := 0
		for y in court.size():
			columns += 1 if str(court[y])[x] == "y" else 0
		assert_eq(columns, 8, "eight columns down each long side carry seven arches")
	assert_gt(court.size(), str(court[0]).length(), "the courtyard is longer than it is wide")
	var teller := LillomonMaps.npc("patio_leones", "cuentacuentos")
	assert_false(teller.has("team") or teller.has("shop"), "he only tells")
	assert_eq(LillomonTexts.WORDS.es.cuentacuentos[-1], "El final está en el libro. El libro está en Hita.")
	assert_eq(LillomonTexts.WORDS.es.cuentacuentos_2[-1], "El final está en el libro. El libro está en Hita.")
	assert_eq(LillomonTexts.WORDS.en.cuentacuentos[-1], "The end is in the book. The book is in Hita.")
	for language: String in ["es", "en"]:
		var told := " ".join(LillomonTexts.WORDS[language].cuentacuentos).to_lower()
		for part: String in (["gallinas", "cazuelas", "puerro", "gambas", "henares"] if language == "es" else ["hens", "pots", "leek", "prawns", "henares"]):
			assert_true(told.contains(part), "the battle of the kitchen has its %s (%s)" % [part, language])
		for key: String in ["cuentacuentos", "cuentacuentos_2", "oyente_patio", "oyente_patio_2", "oyente_dormida", "oyente_dormida_2"]:
			var words := " ".join(LillomonTexts.WORDS[language][key]).to_lower()
			assert_false(words.contains("ballena") or words.contains("whale"), "%s keeps the end to itself (%s)" % [key, language])


func test_the_stage_stands_beside_the_street_that_leaves_for_the_countryside() -> void:
	var town: Dictionary = LillomonMaps.MAPS.guadalajara
	var size := LillomonMaps.size("guadalajara")
	var stage := _picture_of("guadalajara", "tablado_3")
	assert_eq(stage.at.x + stage.size.x, size.x - 1, "the stage reaches the edge of the map")
	for exit: Dictionary in town.exits:
		assert_true(exit.to in ["puente_arabe", "patio_leones", "calle_mayor", "campina"], "no other way out: %s" % exit.to)
	for at: Vector2i in _reached("guadalajara"):
		assert_false(at.x >= stage.at.x and at.y >= stage.at.y and at.y < stage.at.y + stage.size.y, "nobody walks through the stage")
		assert_true(at.x < size.x - 1 or town.exits.any(func(e: Dictionary) -> bool: return Vector2i(e.at[0], e.at[1]) == at), "or out by the east but by a way")
	var director := LillomonMaps.npc("guadalajara", "director_tenorio")
	assert_false(director.has("team"), "the director explains and does not fight")
	assert_lte(absi(int(director.at[0]) - stage.at.x), 1, "he stands by the stage")
	assert_true(town.signs.any(func(sign: Dictionary) -> bool: return sign.text == "sign_tablado"))
	for language: String in ["es", "en"]:
		for key: String in ["director_tenorio", "director_tenorio_2", "sign_tablado"]:
			assert_true(_has(language, key), "%s in %s" % [key, language])


func test_the_promenade_ends_at_the_pantheon_which_is_only_seen_from_its_garden() -> void:
	var place: Dictionary = LillomonMaps.MAPS.sanroque
	assert_eq(place.exits.map(func(e: Dictionary) -> String: return e.to), ["calle_mayor", "calle_mayor"], "a dead end: the only way is back")
	for exit: Dictionary in place.exits:
		assert_eq(exit.at[0], 0, "by the west")
	var pantheon := _picture_of("sanroque", "panteon_7")
	var reached := _reached("sanroque")
	var rows: Array = place.rows
	for y in range(pantheon.at.y, pantheon.at.y + pantheon.size.y):
		for x in range(pantheon.at.x, pantheon.at.x + pantheon.size.x):
			assert_false(reached.has(Vector2i(x, y)), "nobody goes inside")
			assert_true(LillomonMaps.exit_at("sanroque", Vector2i(x, y)).is_empty(), "and it has no door that opens")
	assert_true(reached.has(Vector2i(pantheon.at.x + 2, pantheon.at.y + pantheon.size.y)), "but its steps are walked up to")
	var cypresses := 0
	for y in rows.size():
		cypresses += str(rows[y]).count("C")
	assert_eq(cypresses, 4)
	assert_eq(place.looks.C, "cipres")
	assert_true(place.finds.size() == 1 and reached.has(Vector2i(place.finds[0].at[0], place.finds[0].at[1])), "something is found in the garden")
	assert_gt(int(place.finds[0].at[1]), pantheon.at.y)
	for language: String in ["es", "en"]:
		for key: String in ["sign_panteon", "sign_jardin_panteon", "jardinero_panteon", "jardinero_panteon_2"]:
			var words := (" ".join(LillomonTexts.WORDS[language][key]) if LillomonTexts.WORDS[language][key] is Array else str(LillomonTexts.WORDS[language][key])).to_lower()
			for said: String in ["muert", "dead", "tumba", "tomb", "grave", "cripta", "crypt", "enterr", "buried", "duquesa", "duchess", "condesa", "countess"]:
				assert_false(words.contains(said), "%s says nothing of %s (%s)" % [key, said, language])
	assert_eq(place.levels, [49, 52])
