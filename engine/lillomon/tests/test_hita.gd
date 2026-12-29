extends GutTest
## The last stretch of the road east: the countryside under the two hills, and Hita on its cone.

const WON := "league_champion"
const HEARD := "seen_patio_leones"
const NINE := ["pano", "chatarra", "maqueta", "cantil", "claustro", "yeso", "hogaza", "carrizo", "barrio"]
const FIGHTS := {
	"campina": ["corredor_tortola", "ciclista_campina", "hortelana_burgo", "parapentista_muela"],
	"hita": ["exploradora_cerro", "pescador_pilon", "patinadora_cuesta", "aprendiz_palenque"],
}
const SIDES := [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]


## Every tile that can be walked to from the exits of `map`, past everybody who stands there.
func _reached(map: String) -> Dictionary:
	var seen := {}
	var queue: Array = LillomonMaps.MAPS[map].exits.map(func(exit: Dictionary) -> Vector2i: return Vector2i(exit.at[0], exit.at[1]))
	while not queue.is_empty():
		var here: Vector2i = queue.pop_back()
		if seen.has(here):
			continue
		seen[here] = true
		for side: Vector2i in SIDES:
			if LillomonMaps.can_step(map, here, here + side):
				queue.append(LillomonMaps.landing(map, here + side))
	return seen


func _has(language: String, key: String) -> bool:
	return LillomonTexts.WORDS[language].has(key)


func _words(language: String, key: String) -> String:
	var said: Variant = LillomonTexts.WORDS[language][key]
	return (" ".join(said) if said is Array else str(said)).to_lower()


func _picture_of(map: String, name: String) -> Dictionary:
	for building: Dictionary in LillomonTiles.buildings(map):
		if building.picture.ends_with("/%s.png" % name):
			return building
	return {}


func _over(map: String, name: String) -> Dictionary:
	for piece: Dictionary in LillomonMaps.MAPS[map].get("over", []):
		if piece.picture == name:
			return piece
	return {}


func _count(map: String, letter: String) -> int:
	var found := 0
	for row: String in LillomonMaps.MAPS[map].rows:
		found += row.count(letter)
	return found


func test_the_way_to_the_countryside_opens_once_the_tale_has_been_heard() -> void:
	var town: Dictionary = LillomonMaps.MAPS.guadalajara
	var size := LillomonMaps.size("guadalajara")
	var out: Array = town.exits.filter(func(e: Dictionary) -> bool: return e.to == "campina")
	assert_eq(out.size(), 2, "the street leaves the old town by two tiles")
	for exit: Dictionary in out:
		assert_eq(exit.at[0], size.x - 1, "by the east edge")
		assert_eq([exit.flag, exit.notice], [HEARD, "road_needs_cuento"], "shut until the courtyard has been walked into")
		assert_false(exit.has("stamp"), "and it asks for no stamp")
		assert_false(LillomonMaps.exit_open(exit, NINE, {WON: true}), "the Lillostela alone does not open it")
		assert_true(LillomonMaps.exit_open(exit, NINE, {WON: true, HEARD: true}))
	assert_true(LillomonAtlas.way("meco", "hita", NINE, {WON: true, LillomonAtlas.SEEN + "alovera": true}).is_empty(), "nobody is sent to Hita before the tale")
	assert_eq(LillomonAtlas.way("guadalajara", "hita", NINE, {WON: true, HEARD: true}), ["guadalajara", "campina", "hita"])
	assert_true(LillomonAtlas.way("lago", "hita", [], {HEARD: true}).is_empty(), "nor from an old game that has not ended the Way")
	assert_false(LillomonMaps.STATIONS.has("campina") or LillomonMaps.STATIONS.has("hita"), "no train stops past Guadalajara")
	var stage := _picture_of("guadalajara", "tablado_3")
	assert_false(stage.is_empty(), "the stage is still in the street's sight")
	var reached := _reached("guadalajara")
	for exit: Dictionary in out:
		assert_true(reached.has(Vector2i(exit.at[0] - 1, exit.at[1])), "the street is walked to its end")
		assert_gt(int(exit.at[1]), stage.at.y + stage.size.y - 1, "the stage stands north of the way, off it")
	var director := LillomonMaps.npc("guadalajara", "director_tenorio")
	assert_false(director.has("team"), "the director explains and does not fight")
	assert_true(SIDES.any(func(side: Vector2i) -> bool: return reached.has(Vector2i(director.at[0], director.at[1]) + side)))
	assert_eq(director.get("with", {}), {"flag": HEARD, "says": "director_estreno"}, "he has other words once the way is open")
	for language: String in ["es", "en"]:
		for key: String in ["road_needs_cuento", "director_tenorio", "director_tenorio_2", "director_estreno", "director_estreno_2", "sign_tablado"]:
			assert_true(_has(language, key), "%s in %s" % [key, language])
		for key: String in ["road_needs_cuento", "director_tenorio", "director_tenorio_2"]:
			assert_true(_words(language, key).contains("cuent") or _words(language, key).contains("tale") or _words(language, key).contains("story"), "%s sends to the storyteller (%s)" % [key, language])


func test_the_countryside_lies_between_the_old_town_and_hita_and_leads_to_both() -> void:
	var place: Dictionary = LillomonMaps.MAPS.campina
	var size := LillomonMaps.size("campina")
	assert_eq(place.exits.map(func(e: Dictionary) -> String: return e.to), ["guadalajara", "guadalajara", "hita", "hita"])
	for i in 2:
		assert_eq(place.exits[i].at[0], 0, "the old town is out by the west")
		assert_eq(place.exits[i + 2].at[1], 0, "and Hita by the north")
		assert_false(place.exits[i + 2].has("flag") or place.exits[i + 2].has("stamp"), "the way on asks for nothing")
		assert_gt(int(place.exits[i + 2].at[0]), size.x / 2, "the road leaves high at the right: Hita is north-north-east")
	assert_eq(LillomonMaps.MAPS.hita.exits.filter(func(e: Dictionary) -> bool: return e.to == "campina").size(), 2)
	for map: String in ["campina", "hita", "casa_museo", "bodego"]:
		for exit: Dictionary in LillomonMaps.MAPS[map].exits:
			var land := Vector2i(exit.land[0], exit.land[1])
			assert_true(LillomonMaps.walkable(exit.to, land), "%s lets out onto open ground of %s" % [map, exit.to])
			assert_true(LillomonMaps.exit_at(exit.to, land).is_empty(), "and not onto another way out")
			assert_true(LillomonMaps.MAPS[exit.to].exits.any(func(back: Dictionary) -> bool: return back.to == map), "%s leads back to %s" % [exit.to, map])
		var walked := _reached(map)
		var here := LillomonMaps.size(map)
		for at: Vector2i in walked:
			var rim := at.x == 0 or at.y == 0 or at.x == here.x - 1 or at.y == here.y - 1
			assert_true(not rim or not LillomonMaps.exit_at(map, at).is_empty(), "%s %s is a rim with no way out that can be walked to" % [map, at])
	assert_eq([place.levels, LillomonMaps.MAPS.hita.levels], [[49, 52], [49, 52]])
	for map: String in ["campina", "hita"]:
		var wild: Dictionary = LillomonMaps.MAPS[map]
		for species: String in wild.wild + wild.night + [wild.rare]:
			assert_true(LillomonBestiary.SPECIES.has(species), species)
		assert_false((wild.wild + wild.night + [wild.rare]).has("sisonazo"), "no little bustard is claimed for this road")
		assert_gt(_count(map, ","), 20, "tall grass in %s" % map)
		assert_false(wild.npcs.any(func(n: Dictionary) -> bool: return n.has("stamp")), "nobody gives a stamp")
	assert_true(LillomonMaps.MAPS.casa_museo.wild.is_empty())


func test_the_stream_is_crossed_by_one_bridge_in_the_upper_third_with_the_monastery_beyond_it() -> void:
	var place: Dictionary = LillomonMaps.MAPS.campina
	var rows: Array = place.rows
	var size := LillomonMaps.size("campina")
	var wet: Array = range(size.y).filter(func(y: int) -> bool: return str(rows[y]).contains("w"))
	assert_false(wet.is_empty())
	assert_lt(int(wet.max()), size.y / 2, "the stream is in the upper half: the road's lowest point is near its end")
	var reached := _reached("campina")
	var decks := {}
	for y: int in wet:
		for x in size.x:
			if str(rows[y])[x] == "w":
				assert_false(reached.has(Vector2i(x, y)), "nobody wades")
			elif reached.has(Vector2i(x, y)):
				decks[x] = true
	assert_eq(decks.size(), 2, "one bridge, two tiles wide")
	var bridge: int = decks.keys().min()
	assert_false(_over("campina", "puente_badiel").is_empty(), "with its picture laid under the walkers")
	var monastery := _picture_of("campina", "sopetran_7")
	assert_false(monastery.is_empty())
	assert_lt(monastery.at.x + monastery.size.x, bridge, "the monastery is west of the road")
	assert_lt(monastery.at.y + monastery.size.y - 1, int(wet.min()), "on the north bank")
	assert_true(reached.has(Vector2i(monastery.at.x + 3, monastery.at.y + monastery.size.y)), "and its front is walked up to")
	for y in range(monastery.at.y, monastery.at.y + monastery.size.y):
		for x in range(monastery.at.x, monastery.at.x + monastery.size.x):
			assert_true(LillomonMaps.exit_at("campina", Vector2i(x, y)).is_empty(), "nobody goes in")
	assert_gt(_count("campina", "A"), 18, "poplars along the stream and behind the monastery")
	assert_eq(place.looks.A, "poplar")
	var houses: Array = LillomonTiles.buildings("campina").filter(func(b: Dictionary) -> bool: return b.at.y > int(wet.max()) and b.at.y < int(wet.max()) + 4)
	assert_eq(houses.size(), 2, "a few plain roofs by the bridge")
	for house: Dictionary in houses:
		assert_gt(house.at.x, bridge + 1, "east of the road, on the south bank")
	var church := _picture_of("campina", "iglesia_tortola_5")
	assert_false(church.is_empty())
	assert_gt(church.at.y, size.y * 2 / 3, "the church of the bell-gable stands early on the road")
	assert_eq(_count("campina", "C"), 2, "between two pines")
	var view := _over("campina", "vista_campina")
	assert_eq([view.get("foot", [])[1], view.get("centred", false)], [0, true], "the two hills rise beyond the top of the map")
	assert_gt(int(place.get("lookout", 0)), 0, "and the screen climbs to them")
	assert_gt(_count("campina", "$"), 80, "cereal that nobody walks into")


func test_the_wheat_parts_once_more_between_the_two_hills() -> void:
	var place: Dictionary = LillomonMaps.MAPS.campina
	assert_eq(place.sightings.size(), 1)
	var sight: Dictionary = place.sightings[0]
	assert_eq([sight.id, sight.text], ["estela_badiel", "saw_estela_badiel"])
	assert_true(ResourceLoader.exists("res://assets/objects/%s.png" % sight.picture))
	var at := Vector2i(sight.at[0], sight.at[1])
	assert_eq(LillomonMaps.tile("campina", at), "$", "it shows in wheat that nobody walks")
	var wet: Array = range(place.rows.size()).filter(func(y: int) -> bool: return str(place.rows[y]).contains("w"))
	assert_lt(at.y, int(wet.min()), "past the bridge")
	var reached := _reached("campina")
	assert_true(reached.keys().any(func(t: Vector2i) -> bool: return maxi(absi(t.x - at.x), absi(t.y - at.y)) <= LillomonMaps.SIGHT_NEAR), "and whoever walks the road comes near enough to see it")
	var wake := _over("campina", "estela_campina")
	assert_true(wake.has("floor"), "its wake stays pressed on the wheat")
	assert_eq(LillomonMaps.homes("ballenares"), [], "no creature comes of it in the wheat")
	for language: String in ["es", "en"]:
		assert_true(_has(language, "saw_estela_badiel"), language)
		for said: String in ["ballena", "whale"]:
			assert_false(_words(language, "saw_estela_badiel").contains(said), "what parts the wheat is not named (%s)" % language)
	var arturo := LillomonMaps.npc("campina", "arturo_badiel")
	assert_eq([arturo.actor, arturo.get("name", "")], ["arturo", "arturo"])
	assert_false(arturo.has("team"), "he is met on the way, never fought there")
	assert_between(int(arturo.at[1]) - int(wet.max()), 1, 2, "at the bridge")
	assert_true(LillomonMaps.npc("chalet", "arturo").has("team"), "his fight at home is untouched")
	for language: String in ["es", "en"]:
		assert_true(_has(language, "arturo_badiel") and _has(language, "arturo_badiel_2"), language)
	assert_true(_words("es", "arturo_badiel").contains("ya he ido a guadalajara"))


func test_hita_is_known_by_its_hill_its_gate_its_square_its_ruin_and_its_lists() -> void:
	var town: Dictionary = LillomonMaps.MAPS.hita
	var size := LillomonMaps.size("hita")
	var reached := _reached("hita")
	var hill := _over("hita", "vista_cerro")
	assert_eq([hill.get("foot", [])[1], hill.get("centred", false)], [0, true], "the cone rises beyond the top of the map")
	assert_eq(int(hill.foot[0]), size.x / 2, "over the middle of the map")
	assert_gt(int(town.get("lookout", 0)), 0)
	var gate := _over("hita", "puerta_hita")
	assert_true(gate.has("foot"), "the gate stands among the walkers")
	var feet := 0
	var through := 0
	for x in range(int(gate.foot[0]), int(gate.foot[0]) + 4):
		feet += 1 if LillomonMaps.tile("hita", Vector2i(x, gate.foot[1])) == "@" else 0
		through += 1 if reached.has(Vector2i(x, gate.foot[1])) else 0
	assert_eq([feet, through], [2, 2], "two feet and an opening two tiles wide that is walked through")
	assert_lt(int(gate.foot[0]), size.x / 3, "at the square's low south-west corner")
	var square := Vector2i(14, 20)
	assert_eq(LillomonMaps.tile("hita", square), "F", "a small fountain in the square")
	assert_gt(int(gate.foot[1]), square.y)
	var parapet := 0
	for y in range(square.y - 4, square.y):
		parapet = maxi(parapet, str(town.rows[y]).count("y"))
	assert_gt(parapet, 10, "a parapet divides the square from the upper one")
	assert_eq(town.looks.y, "parapeto")
	assert_true(_count("hita", "Q") >= 2, "with steps between the two")
	var hall := _picture_of("hita", "ayuntamiento_hita_3")
	var museum := _picture_of("hita", "casa_museo_5")
	var ruin := _picture_of("hita", "san_pedro_5")
	var church := _picture_of("hita", "san_juan_7")
	var arcade := _picture_of("hita", "casa_soportal_4")
	var lists := _picture_of("hita", "gradas_palenque_15")
	for seen: Dictionary in [hall, museum, ruin, church, arcade, lists]:
		assert_false(seen.is_empty(), "every landmark has its picture")
	assert_lt(hall.at.x, square.x, "the town hall north-west of the square")
	assert_lt(hall.at.y, square.y)
	assert_true(museum.at.x + museum.size.x > square.x and museum.at.y < square.y, "the house of the book north-east")
	assert_gt(ruin.at.x, museum.at.x + museum.size.x - 1, "the roofless church east of it")
	assert_gt(church.at.x, ruin.at.x + ruin.size.x - 1, "and the church with the tower further east")
	assert_gt(lists.at.y, int(gate.foot[1]), "the lists lie below the wall")
	assert_gt(lists.at.x, int(gate.foot[0]), "to the south-east of the gate")
	var sand := 0
	var standing: Array = town.npcs.map(func(n: Dictionary) -> Vector2i: return Vector2i(n.at[0], n.at[1]))
	for y in range(lists.at.y + lists.size.y, size.y):
		for x in range(lists.at.x, lists.at.x + lists.size.x):
			if LillomonMaps.tile("hita", Vector2i(x, y)) == "a":
				sand += 1
				assert_true(reached.has(Vector2i(x, y)) or standing.has(Vector2i(x, y)), "the sand is walked: %d,%d" % [x, y])
			assert_ne(LillomonMaps.tile("hita", Vector2i(x, lists.at.y - 1)), "a", "the steps are on the north side only")
	assert_gt(sand, 40, "a ring of sand")
	assert_eq(town.looks.f, "valla_palenque")
	assert_gt(_count("hita", "f"), 20, "inside its barrier")
	for thing: String in ["picota", "pilon", "guerrero", "estafermo", "tela_justa"]:
		assert_true(town.looks.values().has(thing), "%s stands there" % thing)
		assert_true(ResourceLoader.exists("res://assets/objects/%s.png" % thing), thing)
	assert_eq(LillomonTiles.buildings("hita").filter(func(b: Dictionary) -> bool: return str(b.picture).ends_with("/bodego_3.png")).size(), 3, "three cave doors in the cut bank")
	for at: Vector2i in reached:
		for b: Dictionary in LillomonTiles.buildings("hita"):
			var top: int = (b.at.y + b.size.y) * LillomonTiles.SIZE - load(b.picture).get_height()
			assert_false(at.x >= b.at.x and at.x < b.at.x + b.size.x and at.y < b.at.y and (at.y + 1) * LillomonTiles.SIZE - top > 13, "nobody walks behind %s at %s" % [b.picture, at])
	for name: String in ["vista_cerro", "vista_campina", "puerta_hita"]:
		assert_true(ResourceLoader.exists("res://assets/buildings/%s.png" % name), name)
	assert_true(town.npcs.any(func(n: Dictionary) -> bool: return n.get("vet", false)) and town.npcs.any(func(n: Dictionary) -> bool: return n.has("shop")), "somebody heals and somebody sells")


func test_the_book_is_read_in_its_house_and_tells_only_the_battle_of_the_kitchen() -> void:
	var door := LillomonMaps.MAPS.hita.exits.filter(func(e: Dictionary) -> bool: return e.to == "casa_museo")
	assert_eq(door.size(), 1)
	var museum := _picture_of("hita", "casa_museo_5")
	assert_true(int(door[0].at[0]) >= museum.at.x and int(door[0].at[0]) < museum.at.x + museum.size.x and int(door[0].at[1]) == museum.at.y + museum.size.y - 1, "its door is the house's own")
	assert_true(LillomonMaps.indoors("casa_museo"))
	assert_eq(LillomonMaps.MAPS.casa_museo.exits.map(func(e: Dictionary) -> String: return e.to), ["hita"])
	assert_eq(LillomonAtlas.PLACES.casa_museo, {"in": "hita"})
	var reached := _reached("casa_museo")
	var signs: Array = LillomonMaps.MAPS.casa_museo.signs
	assert_true(signs.any(func(s: Dictionary) -> bool: return s.text == "sign_libro_hita"))
	for sign: Dictionary in signs:
		assert_true(SIDES.any(func(side: Vector2i) -> bool: return reached.has(Vector2i(sign.at[0], sign.at[1]) + side)), "%s can be read" % sign.text)
	for language: String in ["es", "en"]:
		var told := _words(language, "sign_libro_hita")
		for part: String in (["cocina", "cazuelas", "sartenes", "puerro", "gambas", "henares", "ballena", "abraz"] if language == "es" else ["kitchen", "pots", "pans", "leek", "prawns", "henares", "whale", "hug"]):
			assert_true(told.contains(part), "the last page has its %s (%s)" % [part, language])
		for key: String in LillomonTexts.WORDS[language]:
			if not (key.begins_with("sign_") or key.begins_with("guia_libro") or key.begins_with("librada")):
				continue
			if not (LillomonMaps.MAPS.casa_museo.signs + LillomonMaps.MAPS.hita.signs).any(func(s: Dictionary) -> bool: return s.text == key) and not key.begins_with("guia_libro") and not key.begins_with("librada"):
				continue
			var words := _words(language, key)
			for said: String in ["cuaresma", "lent", "carnal", "vino", "wine", "amor", "love", "endrina", "trotaconventos", "festival", "bodega", "cellar"]:
				assert_false(words.contains(said), "%s says nothing of %s (%s)" % [key, said, language])


func test_the_keeper_of_the_lists_neither_fights_nor_sells_and_every_word_of_hers_reads_as_whole() -> void:
	var keeper := LillomonMaps.npc("hita", "librada")
	assert_false(keeper.is_empty())
	assert_false(keeper.has("team") or keeper.has("shop"), "she keeps the book and explains")
	assert_true(ResourceLoader.exists("res://assets/portraits/librada.png"))
	assert_eq(LillomonMaps.tile("hita", Vector2i(keeper.at[0], keeper.at[1])), "a", "she stands on the sand of the lists")
	for language: String in ["es", "en"]:
		var said := ""
		for key: String in ["name_librada", "librada", "librada_2", "librada_lillostela", "librada_book", "librada_team", "librada_opens", "sign_palenque", "sign_estafermo", "nino_palenque"]:
			assert_true(_has(language, key), "%s in %s" % [key, language])
			said += " " + _words(language, key)
		for broken: String in ["mañana", "tomorrow", "se barre", "swept", "cerrad", "closed", "obras", "próximamente", "coming soon", "todavía no", "not yet"]:
			assert_false(said.contains(broken), "nothing reads as unfinished: %s (%s)" % [broken, language])
	assert_eq(LillomonTexts.WORDS.es.sign_estafermo, "ESTAFERMO. Gira si le das. Si no le das, también: hace aire.")
	assert_false(LillomonMaps.MAPS.hita.has("legends") or LillomonMaps.MAPS.campina.has("legends"), "what is fought for in the lists is no Wayfarer's place")
	assert_eq(LillomonMaps.legends().size(), 3, "the Wayfarers are still three")


func test_everybody_in_the_countryside_and_in_hita_can_be_reached_and_speaks_both_languages() -> void:
	for map: String in ["campina", "hita", "casa_museo"]:
		var reached := _reached(map)
		var place: Dictionary = LillomonMaps.MAPS[map]
		var taken := {}
		for who: Dictionary in place.npcs:
			var at := Vector2i(who.at[0], who.at[1])
			assert_false(taken.has(at), "%s stands alone on its tile" % who.id)
			taken[at] = true
			assert_true(SIDES.any(func(side: Vector2i) -> bool: return reached.has(at + side)), "%s of %s can be spoken to" % [who.id, map])
			assert_true(ResourceLoader.exists("res://assets/actors/%s.png" % who.actor), who.actor)
			assert_ne(LillomonMaps.tile(map, at + Vector2i.DOWN), "R", "%s is not behind a roof" % who.id)
			for language: String in ["es", "en"]:
				assert_true(_has(language, "name_" + str(who.get("name", who.id))), "name of %s (%s)" % [who.id, language])
				if not who.has("team") and not who.has("shop") and not who.get("vet", false):
					assert_true(_has(language, who.get("says", who.id)) and _has(language, str(who.get("says", who.id)) + "_2"), "%s speaks twice (%s)" % [who.id, language])
		for sign: Dictionary in place.signs:
			var at := Vector2i(sign.at[0], sign.at[1])
			assert_false(taken.has(at), "%s is not under somebody" % sign.text)
			assert_true(SIDES.any(func(side: Vector2i) -> bool: return reached.has(at + side)), "%s of %s can be read" % [sign.text, map])
			assert_ne(LillomonMaps.tile(map, at + Vector2i.DOWN), "R", "%s is not behind a roof" % sign.text)
			for language: String in ["es", "en"]:
				assert_true(_has(language, sign.text), "%s in %s" % [sign.text, language])
		for find: Dictionary in place.get("finds", []):
			assert_true(reached.has(Vector2i(find.at[0], find.at[1])), "%s can be picked up" % find.id)
		for language: String in ["es", "en"]:
			assert_true(_has(language, "map_" + map) and _has(language, "short_" + map), "%s is named in %s" % [map, language])
		if FIGHTS.has(map):
			assert_eq(place.npcs.filter(func(n: Dictionary) -> bool: return n.has("team")).map(func(n: Dictionary) -> String: return n.id), FIGHTS[map])
	for map: String in FIGHTS:
		for id: String in FIGHTS[map]:
			var who := LillomonMaps.npc(map, id)
			assert_true(LillomonMaps.trainers().has(id), id)
			assert_eq(who.pays, 0.1, id)
			assert_true(who.has("gives"), "%s gives something" % id)
			for language: String in ["es", "en"]:
				for part: String in ["", "_lost", "_after"]:
					assert_false(LillomonTexts.for_language(language).lines(id + part).is_empty(), "%s%s in %s" % [id, part, language])
			for member: Array in who.team:
				assert_true(LillomonBestiary.SPECIES.has(member[0]), "%s carries a creature that exists: %s" % [id, member[0]])
				assert_between(int(member[1]), 49, 52, "%s %s" % [id, member[0]])


func test_what_has_no_photograph_says_nothing_of_its_look() -> void:
	for language: String in ["es", "en"]:
		for key: String in ["sign_bodegos", "sign_torre_burgo"]:
			var words := _words(language, key)
			for look: String in ["blanc", "white", "encalad", "chimenea", "chimney", "fachada", "front"]:
				assert_false(words.contains(look), "%s says nothing of %s (%s)" % [key, look, language])
	assert_false(LillomonMaps.MAPS.campina.signs.any(func(s: Dictionary) -> bool: return str(s.text).contains("ermita")), "the hermitage, which was not seen, is not there")
	for language: String in ["es", "en"]:
		for sign: Dictionary in LillomonMaps.MAPS.campina.signs + LillomonMaps.MAPS.hita.signs:
			var words := _words(language, sign.text)
			for said: String in ["reserva", "reserve", "avutarda", "bustard", "cigüeña", "stork"]:
				assert_false(words.contains(said), "%s claims no %s (%s)" % [sign.text, said, language])


func test_the_goal_names_the_tale_then_the_countryside_then_hita() -> void:
	assert_eq([LillomonAtlas.PLACES.campina, LillomonAtlas.PLACES.hita], [{"at": [4, 1], "sheet": 8}, {"at": [4, 0], "sheet": 8}], "east of the old town, and Hita north of it")
	var save := LillomonSave.new()
	save.party = [LillomonMonster.new("cangrillo", 50)]
	save.stamps = NINE.duplicate()
	save.flags = {"rival": true, "beat_sereno": true, WON: true}
	for town: String in ["luisin", "villanueva", "alovera", "azuqueca", "carrizal", "puente_arabe", "guadalajara", "calle_mayor", "sanroque"]:
		save.flags[LillomonAtlas.SEEN + town] = true
	assert_eq(save.goal()[0], "goal_patio_leones", "the tale first: it is what sends to Hita")
	save.flags[HEARD] = true
	assert_eq(save.goal()[0], "goal_campina")
	save.flags[LillomonAtlas.SEEN + "campina"] = true
	assert_eq(save.goal()[0], "goal_hita")
	save.flags[LillomonAtlas.SEEN + "hita"] = true
	save.flags[LillomonSave.DUMMY_JOINED] = true
	assert_eq(save.goal()[0], "goal_done" if save.beat_old_ones() else "goal_casa_luisin", "until the road has been walked whole")
	assert_eq([LillomonAtlas.GOALS.goal_patio_leones[0], LillomonAtlas.GOALS.goal_campina[0], LillomonAtlas.GOALS.goal_hita[0]], ["patio_leones", "campina", "hita"])
	for language: String in ["es", "en"]:
		for key: String in ["goal_patio_leones", "goal_campina", "goal_hita"]:
			assert_true(_has(language, key), "%s in %s" % [key, language])


## Every tile of `map` walked to from its exits with its obstacles standing, or `opened`.
func _walked(map: String, opened: bool) -> Dictionary:
	var shut := {}
	for thing: Dictionary in LillomonMaps.MAPS[map].npcs + LillomonMaps.finds(map) + ([] if opened else LillomonMaps.obstacles(map)):
		shut[Vector2i(thing.at[0], thing.at[1])] = true
	var seen := {}
	var queue: Array = LillomonMaps.MAPS[map].exits.map(func(exit: Dictionary) -> Vector2i: return Vector2i(exit.at[0], exit.at[1]))
	while not queue.is_empty():
		var here: Vector2i = queue.pop_back()
		if seen.has(here):
			continue
		seen[here] = true
		for side: Vector2i in SIDES:
			if LillomonMaps.walkable(map, here + side) and not shut.has(here + side):
				queue.append(here + side)
	return seen


func _beside(walked: Dictionary, at: Array) -> bool:
	return SIDES.any(func(side: Vector2i) -> bool: return walked.has(Vector2i(at[0], at[1]) + side))


func test_the_bales_and_the_dark_room_hide_a_small_prize_and_nothing_of_the_story() -> void:
	var bales: Dictionary = LillomonMaps.obstacles("campina")[0]
	var dark: Dictionary = LillomonMaps.obstacles("bodego")[0]
	assert_eq([bales.kind, bales.elements], ["pacas", ["tierra", "fuego"]], "straw bales, moved by earth or fire")
	var crypt: Dictionary = LillomonMaps.obstacles("cripta").filter(func(o: Dictionary) -> bool: return o.id == "oscuro_cripta")[0]
	assert_eq(dark.elements, crypt.elements, "the dark is lit by what lights the crypt's")
	assert_false(bales.has("techniques") or dark.has("techniques"), "no one species' technique is asked for")
	var cave := LillomonMaps.MAPS.hita.exits.filter(func(e: Dictionary) -> bool: return e.to == "bodego")
	assert_eq(cave.size(), 1, "one of the caves is walked into")
	assert_eq(LillomonMaps.tile("hita", Vector2i(cave[0].at[0], cave[0].at[1])), "D")
	assert_eq(LillomonMaps.MAPS.bodego.exits.map(func(e: Dictionary) -> String: return e.to), ["hita"])
	assert_eq(LillomonAtlas.PLACES.bodego, {"in": "hita"})
	for pair: Array in [["campina", bales, "find_campina_2"], ["bodego", dark, "find_bodego"]]:
		var map: String = pair[0]
		var standing := _walked(map, false)
		var open := _walked(map, true)
		var place: Dictionary = LillomonMaps.MAPS[map]
		for thing: Dictionary in place.npcs + place.signs:
			assert_true(_beside(standing, thing.at), "%s is reached with the way still shut" % str(thing.get("id", thing.get("text"))))
		for exit: Dictionary in place.exits:
			assert_true(standing.has(Vector2i(exit.at[0], exit.at[1])), "no way out of %s waits behind it" % map)
		assert_true(_beside(standing, pair[1].at), "%s can be faced" % pair[1].id)
		for find: Dictionary in LillomonMaps.finds(map):
			assert_eq(_beside(standing, find.at), find.id != pair[2], "%s: only the prize is behind" % find.id)
			assert_true(_beside(open, find.at), "%s is reached once it is open" % find.id)
		var caught := {}
		for before: String in ["azuqueca", "guadalajara", "sanroque", "campina"] + (["hita"] if map == "bodego" else []):
			for species: String in LillomonMaps.MAPS[before].wild + LillomonMaps.MAPS[before].night:
				caught[species] = int(LillomonMaps.MAPS[before].levels[0])
		var able: Array = caught.keys().filter(func(species: String) -> bool:
			return not LillomonField.openers([LillomonMonster.new(species, caught[species])], pair[1]).is_empty())
		assert_gt(able.size(), 0, "a creature caught on the way opens %s as it is caught" % pair[1].id)
	for language: String in ["es", "en"]:
		for part: String in ["_face", "_hint", "_strength", "_opened"]:
			assert_true(_has(language, "pacas" + part) and _has(language, "fondo_oscuro" + part))
			for word: String in ["vino", "wine", "bodega", "cellar", "barrel", "tonel", "barril"]:
				assert_false(_words(language, "fondo_oscuro" + part).contains(word), "the cave keeps things cool, nothing more")
	assert_true(ResourceLoader.exists("res://assets/objects/pacas.png") and ResourceLoader.exists("res://assets/objects/fondo_oscuro.png"))
