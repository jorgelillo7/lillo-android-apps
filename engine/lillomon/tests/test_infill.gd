extends GutTest
## The houses built on the empty lots of Alovera, Azuqueca and Mejorada, and who lives in them.

const SIDES := [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]
## town -> its new pictures, by the tile of their top left corner.
const BUILT := {
	"alovera": {"30,1": "bloque_ropa_5", "30,8": "pisos_soportal_torrejon_5", "30,14": "bloque_5", "12,2": "bloque_ropa_5", "24,1": "casa_5", "26,32": "nave_blanca_6"},
	"azuqueca": {"20,1": "adosados_6", "30,24": "adosados_crema_6", "1,12": "casa_5"},
	"mejorada": {"8,31": "adosados_6", "16,31": "casa_5", "23,31": "casa_4"},
}
const NEIGHBOURS := {
	"alovera": ["vecina_pisos_alovera", "jubilado_alovera", "nino_pisos_alovera", "madre_alovera"],
	"azuqueca": ["vecino_adosados_azuqueca", "abuela_azuqueca", "madre_azuqueca", "nina_azuqueca", "jubilado_azuqueca", "estudiante_azuqueca", "repartidor_azuqueca"],
	"mejorada": ["pescador_mejorada", "vecino_rio_mejorada", "madre_mejorada", "nina_mejorada", "jubilada_mejorada"],
	"villanueva": ["vecino_castillo", "abuela_villanueva", "nina_rotonda"],
}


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


func _people(town: String) -> int:
	var count := 0
	for map: String in LillomonMaps.MAPS:
		if LillomonAtlas.outdoors(map) == town:
			count += LillomonMaps.MAPS[map].npcs.size()
	return count


func _built(map: String) -> int:
	var count := 0
	for row: String in LillomonMaps.MAPS[map].rows:
		for letter in row:
			count += int(letter in "RBWD")
	return count


func test_the_new_houses_stand_on_their_lots_with_a_door_that_is_walked_up_to() -> void:
	for map: String in BUILT:
		var free := _reached(map)
		for at: String in BUILT[map]:
			var picture: String = BUILT[map][at]
			assert_eq(LillomonMaps.MAPS[map].pictures.get(at, ""), picture, "%s at %s of %s" % [picture, at, map])
			assert_true(ResourceLoader.exists("res://assets/buildings/%s.png" % picture), picture)
			var corner := Vector2i(int(at.get_slice(",", 0)), int(at.get_slice(",", 1)))
			var wide := int(picture.get_slice("_", picture.get_slice_count("_") - 1))
			var wall := corner.y
			while LillomonMaps.tile(map, Vector2i(corner.x, wall + 1)) in "RBWD":
				wall += 1
			var doors := 0
			for x in range(corner.x, corner.x + wide):
				if LillomonMaps.tile(map, Vector2i(x, wall)) == "D":
					doors += 1
					assert_true(free.has(Vector2i(x, wall + 1)), "the door of %s in %s is walked up to" % [picture, map])
			assert_true(doors > 0 or picture.begins_with("nave"), "%s has a door" % picture)


func test_the_new_neighbours_are_reached_and_speak_twice_in_both_languages() -> void:
	for map: String in NEIGHBOURS:
		var free := _reached(map)
		for id: String in NEIGHBOURS[map]:
			var who: Dictionary = LillomonMaps.MAPS[map].npcs.filter(func(n: Dictionary) -> bool: return n.id == id).front()
			var at := Vector2i(who.at[0], who.at[1])
			assert_true(SIDES.any(func(side: Vector2i) -> bool: return free.has(at + side)), "%s is walked up to" % id)
			assert_false(who.has("team"), "%s only talks" % id)
			for language: String in ["es", "en"]:
				for part: String in ["", "_2"]:
					assert_false(LillomonTexts.for_language(language).lines(who.says + part).is_empty(), "%s%s in %s" % [who.says, part, language])


func test_no_way_person_sign_or_find_of_the_old_towns_is_shut_by_a_new_house() -> void:
	for map: String in BUILT:
		var free := _reached(map)
		var town: Dictionary = LillomonMaps.MAPS[map]
		for e: Dictionary in town.exits:
			assert_true(free.has(Vector2i(e.at[0], e.at[1])), "a way out of %s" % map)
		for thing: Dictionary in town.npcs + town.signs + town.get("finds", []):
			var at := Vector2i(thing.at[0], thing.at[1])
			assert_true(free.has(at) or SIDES.any(func(side: Vector2i) -> bool: return free.has(at + side)), "%s of %s is reached" % [thing.get("id", thing.get("text", "")), map])


func test_the_bigger_town_has_more_houses() -> void:
	assert_gt(_built("azuqueca"), _built("paracuellos"), "Azuqueca over Paracuellos")
	assert_gt(_built("paracuellos"), _built("mejorada"), "Paracuellos over Mejorada")
	assert_gt(_built("mejorada"), _built("meco"), "Mejorada over Meco")
	assert_gt(_built("meco"), _built("alovera"), "Meco over Alovera")
	assert_gt(_built("alovera"), _built("velilla"), "Alovera over Velilla")
	assert_gt(_built("velilla"), _built("villanueva"), "Velilla over Villanueva")
	assert_gte(_people("villanueva"), _people("lossantos"), "Villanueva has as many people as Los Santos, rooms counted")


func test_mejorada_ends_in_a_street_before_the_river_and_the_way_to_it_starts_at_the_new_edge() -> void:
	var size := LillomonMaps.size("mejorada")
	assert_eq(size, Vector2i(32, 37))
	for x: int in [4, 5]:
		var out := LillomonMaps.exit_at("mejorada", Vector2i(x, size.y - 1))
		assert_eq(out.get("to", ""), "riosur")
		assert_eq(out.get("stamp", ""), "hogaza", "the river still asks for the boat")
		assert_true(LillomonMaps.exit_at("mejorada", Vector2i(x, 31)).is_empty(), "the old edge is street now")
	for back: Dictionary in LillomonMaps.MAPS.riosur.exits.filter(func(e: Dictionary) -> bool: return e.to == "mejorada"):
		var land := Vector2i(back.land[0], back.land[1])
		assert_eq(land.y, size.y - 2, "the way back lands beside the way out")
		assert_true(LillomonMaps.walkable("mejorada", land))
	var free := _reached("mejorada")
	for y in 31:
		for x in size.x:
			var save := LillomonSave.new()
			save.party = [LillomonMonster.new("cangrillo", 14)]
			save.flags = {"rival": true, "rematch": true}
			save.stamps = ["pano"]
			save.map = "mejorada"
			save.at = Vector2i(x, y)
			var again := LillomonSave.from_dict(save.to_dict())
			if again.map != "mejorada" or not free.has(again.at):
				fail_test("a game kept at %d,%d wakes on %s %s" % [x, y, again.map, again.at])
				return
	pass_test("a game kept on any tile of the old town wakes on ground with a way out")


func test_nobody_sign_or_find_of_the_road_east_stands_behind_a_tree_or_a_lamp() -> void:
	for map: String in ["villanueva", "alovera", "tractores", "azuqueca", "carrizal", "puente_arabe", "guadalajara", "calle_mayor", "sanroque", "campina", "hita"]:
		var size := LillomonMaps.size(map)
		var things: Array = LillomonMaps.MAPS[map].npcs + LillomonMaps.MAPS[map].signs + LillomonMaps.finds(map)
		if map == LillomonJousts.WAKE_MAP:
			for across: int in [-1, 0, 1]:
				things.append({"id": "the whale's wake", "at": [LillomonJousts.WAKE_AT.x + across, LillomonJousts.WAKE_AT.y]})
		for thing: Dictionary in things:
			var at := Vector2i(thing.at[0], thing.at[1])
			var said := "%s %s" % [map, thing.get("id", thing.get("text", ""))]
			assert_ne(LillomonMaps.tile(map, at + Vector2i.DOWN), "l", said + ": no lamp stands right before it")
			for under: Vector2i in [Vector2i(0, 1), Vector2i(0, 2), Vector2i(-1, 2), Vector2i(1, 2)]:
				assert_ne(LillomonMaps.tile(map, at + under), "A", said + ": no tree's crown is over it")
			if LillomonMaps.look(map, "A", "poplar") == "platano":
				for beside: Vector2i in [Vector2i(-1, 1), Vector2i(1, 1)]:
					assert_ne(LillomonMaps.tile(map, at + beside), "A", said + ": no plane tree's crown reaches it from the side")
			if at.y + 2 == size.y:
				assert_false("T".contains(LillomonMaps.tile(map, at + Vector2i.DOWN)), said + ": not under the wood that closes the map")
