extends GutTest
## The road east before the lists: the children seen on the way, never fought, and the traces of what
## moves the wheat, in places that were already there.

const WON := "league_champion"
const OPEN := "jousts_open"
const HUGGED := "jousts_hugged"
const JOINED := "whale_joined"
const SIDES := [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]
## id -> [map, child, tile, looks, the flag that takes them away].
const SEEN := {
	"arturo_trigo": ["meco", "arturo", [28, 9], "up", "seen_villanueva"],
	"gabriel_resalto": ["tractores", "gabriel", [13, 23], "up", OPEN],
	"bruno_rotonda": ["villanueva", "bruno", [20, 16], "down", OPEN],
	"emma_playa": ["alovera", "emma", [31, 25], "down", OPEN],
	"amaya_observatorio": ["carrizal", "amaya", [14, 25], "left", OPEN],
	"ruben_palacio": ["guadalajara", "ruben", [16, 9], "up", OPEN],
	"adela_puente": ["guadalajara", "adela", [42, 8], "down", OPEN],
	"arturo_badiel": ["campina", "arturo", [18, 12], "up", OPEN],
}
## What a game holds at each stage of the road, in order.
const STAGES := [
	{"rival": true},
	{"rival": true, WON: true},
	{"rival": true, WON: true, "seen_villanueva": true},
	{"rival": true, WON: true, "seen_villanueva": true, OPEN: true},
	{"rival": true, WON: true, "seen_villanueva": true, OPEN: true, HUGGED: true},
	{"rival": true, WON: true, "seen_villanueva": true, OPEN: true, HUGGED: true, JOINED: true},
]
const NINE := ["pano", "chatarra", "maqueta", "cantil", "claustro", "yeso", "hogaza", "carrizo", "barrio"]
## The new words, by who may hear them: none names what parts the wheat, the lists or their town.
const NEW_WORDS := ["arturo_trigo", "gabriel_resalto", "bruno_rotonda", "emma_playa", "amaya_observatorio", "ruben_palacio", "adela_puente",
	"arturo_trigo_2", "gabriel_resalto_2", "bruno_rotonda_2", "emma_playa_2", "amaya_observatorio_2", "ruben_palacio_2", "adela_puente_2",
	"sign_resalto", "jubilado_villanueva", "sign_victoria", "exploradora_alovera_after_2", "sign_hueco_arena", "saw_lomo_carrizal"]


func _at(row: Array) -> Vector2i:
	return Vector2i(row[2][0], row[2][1])


func _words(language: String, key: String) -> String:
	var said: Variant = LillomonTexts.WORDS[language][key]
	return (" ".join(said) if said is Array else str(said)).to_lower()


## Every tile walked to from the exits of `map` with those of `away` not there.
func _reached(map: String, away: Array) -> Dictionary:
	var seen := {}
	var queue: Array = LillomonMaps.MAPS[map].exits.map(func(exit: Dictionary) -> Vector2i: return Vector2i(exit.at[0], exit.at[1]))
	while not queue.is_empty():
		var here: Vector2i = queue.pop_back()
		if seen.has(here):
			continue
		seen[here] = true
		for side: Vector2i in SIDES:
			if LillomonMaps.can_step(map, here, here + side, false, away):
				queue.append(LillomonMaps.landing(map, here + side))
	return seen


func _over(map: String, name: String) -> Dictionary:
	for piece: Dictionary in LillomonMaps.MAPS[map].get("over", []):
		if piece.picture == name:
			return piece
	return {}


func test_each_child_is_seen_on_the_road_from_the_lillostela_until_the_lists_open_and_is_never_fought() -> void:
	var fought := LillomonMaps.trainers()
	for id: String in SEEN:
		var row: Array = SEEN[id]
		var who := LillomonMaps.npc(row[0], id)
		assert_false(who.is_empty(), "%s stands in %s" % [id, row[0]])
		if who.is_empty():
			continue
		assert_eq([who.actor, who.get("name", ""), who.at, who.facing], [row[1], row[1], row[2], row[3]], id)
		assert_eq([who.get("from", ""), who.get("until", "")], [WON, row[4]], id + ": from the Lillostela until they go")
		for key: String in ["team", "stamp", "grade", "pays", "gives", "needs", "walks", "back"]:
			assert_false(who.has(key), "%s is met, never fought: no %s" % [id, key])
		assert_false(LillomonMaps.graded().has(id), id + " is not of the leader's grade here")
		assert_false(str(fought).contains("\"%s\"" % id), id + " is not counted among the trainers")
		var here: Array = STAGES.map(func(flags: Dictionary) -> bool: return LillomonMaps.present(who, flags))
		if id == "arturo_trigo":
			assert_eq(here, [false, true, false, false, false, false], "at Meco's east end until Villanueva is entered")
		else:
			assert_eq(here, [false, true, true, false, false, false], id + ": until the lists open")
		for language: String in ["es", "en"]:
			assert_true(LillomonTexts.WORDS[language].has(who.says), "%s (%s)" % [who.says, language])
			assert_true(LillomonTexts.WORDS[language].has(str(who.says) + "_2"), "%s has more to say a second time (%s)" % [id, language])
	for child: String in ["gabriel", "bruno", "emma", "amaya", "ruben", "adela", "arturo"]:
		var homes := 0
		for map: String in LillomonMaps.MAPS:
			var home := LillomonMaps.npc(map, child)
			if not home.is_empty():
				homes += 1
				assert_true(home.has("team") and home.get("grade", false), child + " still fights at home")
				assert_false(home.has("from") or home.has("until") or home.has("away"), child + " never leaves home")
		assert_eq(homes, 1, child)
	assert_true(LillomonMaps.present(LillomonMaps.npc("hita", "justa_arturo"), STAGES[3]), "he is in the lists once they open")


func test_nobody_reaches_the_road_past_villanueva_without_entering_it() -> void:
	var walked := {"meco": true}
	var queue: Array = ["meco"]
	while not queue.is_empty():
		var here: String = queue.pop_back()
		for exit: Dictionary in LillomonMaps.MAPS[here].exits:
			if exit.to != "villanueva" and not walked.has(exit.to):
				walked[exit.to] = true
				queue.append(exit.to)
	assert_true(walked.has("tractores"))
	for map: String in ["alovera", "azuqueca", "carrizal", "puente_arabe", "guadalajara", "calle_mayor", "sanroque", "patio_leones", "campina", "hita"]:
		assert_false(walked.has(map), "%s is only walked to through Villanueva" % map)
	assert_eq(LillomonMaps.halts({}, "estacion"), [], "and the train only stops where the player has walked")
	assert_true(LillomonMaps.MAPS.meco.exits.any(func(e: Dictionary) -> bool: return e.to == "tractores" and e.get("flag", "") == WON), "the road itself asks for the Lillostela")


func test_what_the_children_say_on_the_way() -> void:
	var es: Dictionary = LillomonTexts.WORDS.es
	assert_eq(es.arturo_trigo, ["El trigo se ha movido. Yo no he sido.", "Todavía no es mío."])
	for home: String in ["arturo", "arturo_after", "arturo_after_2"]:
		for line: String in es[home]:
			assert_false(es.arturo_trigo.has(line), "what he says in the chalet is not said again")
	assert_eq(es.gabriel_resalto, ["El palo casi llega al coche.", "Casi es mucho, para un palo."])
	var gabriel := LillomonMaps.npc("tractores", "gabriel_resalto")
	assert_ne(LillomonMaps.tile("tractores", Vector2i(gabriel.at[0], gabriel.at[1])), "~", "he stands off the one-tile way round the hump")
	assert_eq(LillomonMaps.tile("tractores", Vector2i(gabriel.at[0], gabriel.at[1] - 2)), "B", "under the hump")
	assert_eq(es.bruno_rotonda[-1], "Voy a ciegas, como siempre.")
	assert_eq(es.emma_playa, ["Contenido de playa.", "Hace un momento bailaba aquí un pájaro. Mejor que yo. Esto no lo subo."])
	assert_eq(es.adela_puente[-1], "Yo he pasado seis veces. Voy ganando. Una oveja pasó tres y se fue.")
	assert_eq(LillomonTexts.WORDS.en.emma_playa[-1], "A moment ago a bird was dancing here. Better than I do. I am not posting this.")
	assert_eq(LillomonTexts.WORDS.en.adela_puente[-1], "I have crossed six times. I am winning. A sheep crossed three times and left.")
	for key: String in ["emma_playa_2", "adela_puente_2"]:
		for creature: String in ["pájaro", "oveja", "bird", "sheep"]:
			assert_false(_words("es", key).contains(creature) or _words("en", key).contains(creature), "%s speaks of no creature beside her" % key)
	var bruno := LillomonMaps.npc("villanueva", "bruno_rotonda")
	var skater := LillomonMaps.npc("villanueva", "patinadora_villanueva")
	assert_gte(maxi(absi(int(bruno.at[0]) - int(skater.at[0])), absi(int(bruno.at[1]) - int(skater.at[1]))), 2, "he stands clear of the skater who fights")
	var statue: Array = LillomonMaps.MAPS.villanueva.signs.filter(func(s: Dictionary) -> bool: return s.text == "sign_victoria")
	assert_lte(maxi(absi(int(bruno.at[0]) - int(statue[0].at[0])), absi(int(bruno.at[1]) - int(statue[0].at[1]))), 1, "and still by the statue's sign")
	assert_eq(es.amaya_observatorio[0], "Chss. Han apuntado un chorro.")
	assert_eq(es.ruben_palacio[0], "Tiene como mil pinchos. Llevo cuatro.")
	assert_true(_words("es", "adela_puente").begins_with("dicen que"), "the legend of the bridge is told as a legend")
	assert_true(_words("en", "adela_puente").begins_with("they say"))
	var arturo := LillomonMaps.npc("meco", "arturo_trigo")
	assert_eq(LillomonMaps.tile("meco", Vector2i(arturo.at[0], arturo.at[1]) + Vector2i.UP), "$", "he faces the wheat, his back to whoever comes")
	assert_eq(int(arturo.at[0]), LillomonMaps.size("meco").x - 2, "at the east end")


func test_no_new_word_names_the_whale_the_lists_or_their_town_and_only_the_guard_has_heard_of_ribbons() -> void:
	for language: String in ["es", "en"]:
		for key: String in NEW_WORDS:
			assert_true(LillomonTexts.WORDS[language].has(key), "%s (%s)" % [key, language])
			if not LillomonTexts.WORDS[language].has(key):
				continue
			for said: String in ["ballena", "whale", "hita", "justa", "joust", "cinta", "ribbon", "librada"]:
				assert_false(_words(language, key).contains(said), "%s says %s (%s)" % [key, said, language])
	assert_eq(LillomonTexts.WORDS.es.guardia_paso[-1], "Dicen que allí hay otros sellos. Yo he oído que son cintas.")
	assert_eq(LillomonTexts.WORDS.en.guardia_paso[-1], "They say there are other stamps over there. I have heard they are ribbons.")
	assert_false(_words("es", "guardia_villanueva").contains("cintas"), "before the Lillostela he only knows of stamps")
	var guard := LillomonMaps.npc("meco", "guardia_villanueva")
	assert_eq([guard.with.flag, guard.with.says], [WON, "guardia_paso"])
	assert_true(_words("es", "sign_resalto").contains("«lo otro no avisó»"))
	assert_true(_words("en", "sign_resalto").contains("the other thing gave no warning"))
	assert_true(_words("es", "jubilado_villanueva").contains("«ola en el trigo. sin viento»") and _words("es", "jubilado_villanueva").contains("como ya no había guardia, no pasó"))
	assert_true(_words("es", "sign_victoria").ends_with("algo habrá visto. no tiene con qué decirlo."))
	assert_false(_words("es", "sign_victoria").contains("al este"), "which way the real one looks was never seen")
	assert_eq(LillomonTexts.WORDS.es.exploradora_alovera_after_2[-1], "También he visto un chorro. De paja. Eso lo he apuntado con boli.")
	assert_true(LillomonMaps.npc("alovera", "exploradora_alovera").has("team"), "she still fights first")


func test_a_furrow_crosses_the_track_and_stays_ground() -> void:
	var furrow := _over("tractores", "surco_camino")
	assert_true(furrow.has("floor"), "it lies on the ground, under whoever walks over it")
	assert_false(furrow.has("tiles"))
	assert_true(ResourceLoader.exists("res://assets/buildings/surco_camino.png"))
	var art: Texture2D = load("res://assets/buildings/surco_camino.png")
	assert_eq(art.get_height(), LillomonTiles.SIZE, "one tile wide")
	var y := int(furrow.floor[1])
	var crossed := ""
	for x in range(int(furrow.floor[0]), int(furrow.floor[0]) + art.get_width() / LillomonTiles.SIZE):
		crossed += LillomonMaps.tile("tractores", Vector2i(x, y))
		assert_true(LillomonMaps.npc_at("tractores", Vector2i(x, y)).is_empty() and LillomonMaps.sign_at("tractores", Vector2i(x, y)) == "", "nothing stands on it")
	assert_true(crossed.contains("~~~"), "it crosses the whole track")
	assert_true(crossed.begins_with("$") and "$.~".contains(crossed[-1]), "from the wheat")
	for letter: String in crossed:
		assert_true("$.~".contains(letter), "over wheat, verge and track only: %s" % letter)
	assert_true(_reached("tractores", []).has(Vector2i(23, y)), "the track is walked as before")


func test_the_sand_of_the_beach_works_keeps_the_shape_of_something_that_lay_there() -> void:
	var hollow := _over("alovera", "hueco_arena")
	assert_true(hollow.has("floor"))
	assert_true(ResourceLoader.exists("res://assets/buildings/hueco_arena.png"))
	var art: Texture2D = load("res://assets/buildings/hueco_arena.png")
	for y in range(int(hollow.floor[1]), int(hollow.floor[1]) + art.get_height() / LillomonTiles.SIZE):
		for x in range(int(hollow.floor[0]), int(hollow.floor[0]) + art.get_width() / LillomonTiles.SIZE):
			assert_eq(LillomonMaps.tile("alovera", Vector2i(x, y)), "m", "it lies on the sand of the works: %d,%d" % [x, y])
	var told: Array = LillomonMaps.MAPS.alovera.signs.filter(func(s: Dictionary) -> bool: return s.text == "sign_hueco_arena")
	assert_eq(told.size(), 1)
	var at := Vector2i(told[0].at[0], told[0].at[1])
	assert_eq(LillomonMaps.tile("alovera", at), "s", "it has a post of its own")
	assert_eq(LillomonMaps.tile("alovera", at + Vector2i.DOWN), "f", "outside the fence, right before it")
	var walked := _reached("alovera", [])
	for side: Vector2i in [Vector2i.UP, Vector2i.RIGHT]:
		assert_true(walked.has(at + side), "it is read from %s and the way goes on round it" % (at + side))
	for other: Dictionary in LillomonMaps.MAPS.alovera.npcs + LillomonMaps.finds("alovera"):
		assert_true(SIDES.any(func(side: Vector2i) -> bool: return walked.has(Vector2i(other.at[0], other.at[1]) + side)), "%s is still reached" % other.id)
	var kept := LillomonSave.new()
	kept.party = [LillomonMonster.new("cangrillo", 50)]
	kept.stamps = NINE.duplicate()
	kept.flags = STAGES[1].duplicate()
	kept.map = "alovera"
	kept.at = at
	var again := LillomonSave.from_dict(kept.to_dict())
	assert_true(again.map == "alovera" and again.at != at and walked.has(again.at) and maxi(absi(again.at.x - at.x), absi(again.at.y - at.y)) <= 1, "a game kept where the post now stands wakes beside it")
	assert_true(_words("es", "sign_hueco_arena").contains("como de haberse tumbado algo grande"))
	assert_true(_words("en", "sign_hueco_arena").contains("as if something big had lain down"))


func test_a_back_shows_once_over_the_reeds_of_the_ponds_until_the_whale_has_joined() -> void:
	var place: Dictionary = LillomonMaps.MAPS.carrizal
	assert_eq(place.sightings.size(), 1)
	var sight: Dictionary = place.sightings[0]
	assert_eq([sight.id, sight.picture, sight.text, sight.get("until", "")], ["lomo_carrizal", "lomo_carrizo", "saw_lomo_carrizal", JOINED])
	assert_true(ResourceLoader.exists("res://assets/objects/lomo_carrizo.png"))
	var at := Vector2i(sight.at[0], sight.at[1])
	assert_false(LillomonMaps.walkable("carrizal", at), "where nobody walks")
	var drawn: Image = load("res://assets/objects/lomo_carrizo.png").get_image()
	var painted := drawn.get_used_rect()
	var left := at.x * LillomonTiles.SIZE + (LillomonTiles.SIZE - drawn.get_width()) / 2 + painted.position.x
	for x in range(left / LillomonTiles.SIZE, (left + painted.size.x - 1) / LillomonTiles.SIZE + 1):
		assert_true("wj".contains(LillomonMaps.tile("carrizal", Vector2i(x, at.y))), "all of it lies in the river, none on the bank: column %d" % x)
	var near: Array = _reached("carrizal", []).keys().filter(func(t: Vector2i) -> bool: return maxi(absi(t.x - at.x), absi(t.y - at.y)) <= LillomonMaps.SIGHT_NEAR)
	var north: Array = place.exits.filter(func(exit: Dictionary) -> bool: return exit.to == "puente_arabe")
	assert_eq(north.size(), 2)
	for exit: Dictionary in north:
		var before := Vector2i(exit.at[0], exit.at[1]) + Vector2i.DOWN
		assert_true(near.has(before), "nobody leaves by the north without coming near: %s" % before)
		assert_gt(maxi(absi(int(exit.at[0]) - at.x), absi(int(exit.at[1]) - at.y)), LillomonMaps.SIGHT_NEAR, "and it is not on top of the way out")
		for other: Vector2i in [before + Vector2i.LEFT, before + Vector2i.RIGHT, before + Vector2i.DOWN]:
			assert_true(not _reached("carrizal", []).has(other) or near.has(other) or other.x < before.x, "the step before is near too: %s" % other)
	assert_true(SIDES.any(func(side: Vector2i) -> bool: return LillomonMaps.tile("carrizal", at + side) == LillomonTiles.REEDS), "reeds stand beside it, as its words say")
	assert_true(place.rows.any(func(row: String) -> bool: return row.contains("F")), "and the ponds have their coots")
	for word: String in ["carrizos", "fochas"]:
		assert_true(_words("es", "saw_lomo_carrizal").contains(word))
	assert_eq(LillomonMaps.MAPS.campina.sightings[0].get("until", ""), JOINED, "the one of the two hills too")
	assert_eq(LillomonMaps.homes("ballenares"), [], "no creature comes of it")


func _game(flags: Dictionary, map: String, at: Vector2i) -> Node:
	LilloSettings.redirect = "user://test_sightings.cfg"
	LilloSettings.wipe(LilloSettings.redirect)
	var game: Node = load("res://main.tscn").instantiate()
	game.texts = LillomonTexts.for_language("es")
	add_child_autofree(game)
	await get_tree().process_frame
	game.screens.close()
	game.save.party = [LillomonMonster.new("acequion", 50)]
	game.save.stamps = NINE.duplicate()
	game.save.flags = flags.duplicate()
	game.save.map = map
	game.save.at = at
	game._enter_world()
	return game


func test_what_shows_once_does_not_show_to_a_game_the_whale_has_joined() -> void:
	for map: String in ["carrizal", "campina"]:
		var sight: Dictionary = LillomonMaps.MAPS[map].sightings[0]
		var at := Vector2i(sight.at[0], sight.at[1])
		var stood: Vector2i = _reached(map, []).keys().filter(func(t: Vector2i) -> bool: return maxi(absi(t.x - at.x), absi(t.y - at.y)) <= LillomonMaps.SIGHT_NEAR)[0]
		var after := await _game(STAGES[5], map, stood)
		assert_eq([after.world.map, after.world.player_at], [map, stood])
		assert_false(await after._glimpse(stood), "%s: nothing shows once it has joined" % map)
		assert_false(after.save.flags.has("saw_" + str(sight.id)))
		assert_false(after.dialog.visible)
		var before := await _game(STAGES[4], map, stood)
		before._glimpse(stood)
		await wait_process_frames(3)
		assert_true(before.save.flags.get("saw_" + str(sight.id), false), "%s: it shows while it is still out there, after the hug too" % map)


func test_nobody_new_cuts_a_way_or_stands_where_somebody_arrives() -> void:
	for id: String in SEEN:
		var row: Array = SEEN[id]
		var map: String = row[0]
		var at := _at(row)
		assert_true(LillomonMaps.walkable(map, at, [id]), id + " stands on ground")
		var with_them := _reached(map, [])
		var without := _reached(map, [id])
		assert_eq(with_them.size(), without.size() - 1, "%s shuts nothing but their own tile" % id)
		assert_true(SIDES.any(func(side: Vector2i) -> bool: return with_them.has(at + side)), id + " can be walked up to")
		for other: String in LillomonMaps.MAPS:
			for exit: Dictionary in LillomonMaps.MAPS[other].exits:
				if exit.to == map:
					assert_ne(Vector2i(exit.land[0], exit.land[1]), at, "%s: nobody arrives on them" % id)
		if LillomonMaps.STATIONS.has(map):
			assert_ne(Vector2i(LillomonMaps.STATIONS[map].at[0], LillomonMaps.STATIONS[map].at[1]), at, id + ": nor the train")
		for other: Dictionary in LillomonMaps.MAPS[map].npcs:
			if other.id != id:
				assert_ne(other.at, row[2], "%s and %s share no tile" % [id, other.id])
				if other.has("team"):
					var from := Vector2i(other.at[0], other.at[1])
					assert_false(from.x == at.x and from.y == at.y - 1 and other.facing == "down" or from.y == at.y and absi(from.x - at.x) == 1 and other.facing in ["left", "right"] and signi(at.x - from.x) == (1 if other.facing == "right" else -1), "%s does not stand right before the trainer %s" % [id, other.id])
		assert_eq(LillomonMaps.sign_at(map, at), "", id)
		assert_true(LillomonMaps.finds(map).all(func(f: Dictionary) -> bool: return Vector2i(f.at[0], f.at[1]) != at), id)


func test_a_game_kept_where_somebody_now_stands_wakes_beside_them_and_on_them_never() -> void:
	for id: String in SEEN:
		var row: Array = SEEN[id]
		var who := LillomonMaps.npc(row[0], id)
		for flags: Dictionary in STAGES:
			var kept := LillomonSave.new()
			kept.party = [LillomonMonster.new("cangrillo", 50)]
			kept.stamps = NINE.duplicate()
			kept.flags = flags.duplicate()
			kept.map = row[0]
			kept.at = _at(row)
			var again := LillomonSave.from_dict(kept.to_dict())
			assert_eq(again.map, row[0], id)
			if LillomonMaps.present(who, flags):
				assert_ne(again.at, _at(row), "%s: not inside them" % id)
				assert_lte(maxi(absi(again.at.x - kept.at.x), absi(again.at.y - kept.at.y)), 1, "%s: beside them" % id)
				assert_true(LillomonMaps.stands(again.map, again.at, again.flags) and not LillomonMaps.shut_in(again.map, again.at, again.flags), id)
			else:
				assert_eq(again.at, _at(row), "%s is not there: the game goes on where it was" % id)
