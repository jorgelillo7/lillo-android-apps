extends GutTest
## The five creatures that grow by something done with them, never by level, played through the
## real main scene.

var SAVE := "user://test-ways-settings-%d.cfg" % OS.get_process_id()

var game: Node


func before_each() -> void:
	LilloSettings.redirect = SAVE
	LilloSettings.wipe(SAVE)
	game = load("res://main.tscn").instantiate()
	game.texts = LillomonTexts.for_language("es")
	add_child_autofree(game)
	game.battle_view.pause = 0.01
	await get_tree().process_frame
	game.screens.close()
	game.save.flags = {"rival": true}
	game.today = 100
	game._enter_world()


func after_each() -> void:
	LilloSettings.wipe(SAVE)
	LilloSettings.redirect = ""


func _free() -> bool:
	return not game.dialog.visible and not game.world.locked


## Taps through the talk, answering `answer` to whatever is asked, until the world is free again.
func _through(answer := 0) -> void:
	for i in 3000:
		await get_tree().process_frame
		if game.dialog.asking and game.dialog._index == game.dialog._lines.size() - 1:
			game.dialog.answer(answer)
		elif game.dialog.visible:
			game.dialog.advance()
		elif _free():
			return
	fail_test("the talk never ended")


func _stand_by(map: String, at: Vector2i) -> void:
	for d in [Vector2i.DOWN, Vector2i.UP, Vector2i.LEFT, Vector2i.RIGHT]:
		if LillomonMaps.walkable(map, at + d):
			game.world.show_map(map, at + d, {Vector2i.DOWN: "up", Vector2i.UP: "down", Vector2i.LEFT: "right", Vector2i.RIGHT: "left"}[d])
			game.save.map = map
			game.save.at = at + d
			return
	fail_test("nobody can stand by %s" % at)


func _talk_to(map: String, id: String, answer := 0) -> void:
	var n := LillomonMaps.npc(map, id)
	_stand_by(map, Vector2i(n.at[0], n.at[1]))
	game.world.interact()
	await _through(answer)


func _read(map: String, sign: String, answer := 0) -> void:
	for s: Dictionary in LillomonMaps.MAPS[map].signs:
		if s.text == sign:
			_stand_by(map, Vector2i(s.at[0], s.at[1]))
			game.world.interact()
			await _through(answer)
			return
	fail_test("no sign %s in %s" % [sign, map])


func _party(species: Array, level := 50) -> void:
	game.save.party = species.map(func(id: String) -> LillomonMonster: return LillomonMonster.new(id, level))


func _species() -> Array:
	return game.save.party.map(func(m: LillomonMonster) -> String: return m.species)


func _stored() -> LillomonSave:
	return LillomonSave.load_from()


func test_the_five_never_grow_by_level_and_everybody_else_still_does() -> void:
	assert_eq(LillomonBestiary.WAYS.keys(), ["raposin", "maletin", "cuartillo", "churrin", "garabato"])
	for id: String in LillomonBestiary.WAYS:
		var m := LillomonMonster.new(id, 5)
		m.gain(100000000)
		assert_eq(m.level, LillomonMonster.MAX_LEVEL)
		assert_eq(m.species, id, "%s is still itself at the top level" % id)
		assert_true(m.grow(), "and still can grow")
		assert_eq(m.species, LillomonBestiary.SPECIES[id].evolves)
	var other := LillomonMonster.new("ciguin", 5)
	other.gain(100000000)
	assert_ne(other.species, "ciguin", "a creature of any other line grows by level as before")


func test_each_of_the_five_says_how_on_its_page_in_both_languages() -> void:
	for id: String in LillomonBestiary.WAYS:
		game.save.seen[id] = true
		game.save.caught[id] = true
		for language: String in ["es", "en"]:
			game.screens.texts = LillomonTexts.for_language(language)
			game.screens.show_entry(game.save, id, 1)
			var hint: Label = game.screens.find_child("Way", true, false)
			assert_not_null(hint, "%s: its page says how it grows" % id)
			assert_eq(hint.text, game.screens.texts.t("becomes_" + LillomonBestiary.way(id)))
			assert_string_contains(hint.text, "nivel" if language == "es" else "level")
			game.screens.close()
			await get_tree().process_frame
	game.screens.texts = game.texts


func test_somebody_nearby_tells_how_and_can_be_walked_up_to() -> void:
	var tellers := {"friend": ["cerros", "solitario"], "lost": ["estacion", "taquillera"], "bound": ["alcala", "bibliotecaria"], "cup": ["feria", "nino_chocolate"], "wall": ["palomeras", "vecina_muro"]}
	assert_eq(tellers.keys(), LillomonBestiary.WAYS.values())
	for way: String in tellers:
		var who := LillomonMaps.npc(tellers[way][0], tellers[way][1])
		assert_false(who.is_empty(), "%s is there" % tellers[way][1])
		assert_false(who.has("from") or who.has("until") or who.has("needs"), "at any time of the game")
		_party(["ciguin"])
		await _talk_to(tellers[way][0], tellers[way][1])
		assert_eq(_species(), ["ciguin"], "and with no such creature only talks")
		for language: String in ["es", "en"]:
			var words := LillomonTexts.for_language(language)
			var key: String = who.get("says", way + "_hint")
			assert_false(words.lines(key).is_empty() and words.lines(way + "_hint").is_empty(), "%s has words in %s" % [tellers[way][1], language])
	assert_true(LillomonMaps.npc("alcala", "taquillera_alcala").get("grows", "") == "lost", "the other station's counter takes cases too")
	assert_true(LillomonMaps.npc("feria", "chocolatera").shop.has(LillomonItems.CHOCOLATE), "and the cup is sold at the fair, as often as wanted")


func test_a_raposin_is_swapped_and_swapped_back_and_never_leaves() -> void:
	_party(["ciguin", "raposin", "raposin"])
	var mine: LillomonMonster = game.save.party[1]
	await _talk_to("cerros", "solitario", 1)
	assert_eq(_species(), ["ciguin", "raposin", "raposin"], "a no leaves it as it was")
	await _talk_to("cerros", "solitario")
	assert_eq(_species(), ["ciguin", "raposal", "raposin"], "a yes grows the first one")
	assert_same(game.save.party[1], mine, "which is the same creature: nothing was traded")
	assert_true(game.save.caught.has("raposal"), "and its new form is in the album")
	assert_eq(_stored().party[1].species, "raposal", "saved")
	await _talk_to("cerros", "solitario")
	assert_eq(_species(), ["ciguin", "raposal", "raposal"], "the next one grows the same way: nothing is used up")
	assert_null(game.find_child("Growing", true, false), "the picture of the growth is taken away")


func test_a_maletin_checked_in_is_lost_and_back_grown_the_next_day() -> void:
	_party(["ciguin", "maletin"], 30)
	game.save.party[1].xp = 7
	await _talk_to("estacion", "taquillera", 1)
	assert_eq(_species(), ["ciguin", "maletin"], "a no keeps it")
	await _talk_to("estacion", "taquillera")
	assert_eq(_species(), ["ciguin"], "checked in, it is gone")
	assert_true(_stored().flags.has(LillomonSave.LOST_CASE), "and the save knows where it is at once")
	await _talk_to("alcala", "taquillera_alcala")
	assert_eq(_species(), ["ciguin"], "the same day it has not turned up, at any counter")
	var after_a_kill := LillomonSave.from_dict(JSON.parse_string(JSON.stringify(_stored().to_dict())))
	game.save = after_a_kill
	game.today = 101
	await _talk_to("alcala", "taquillera_alcala")
	assert_eq(_species(), ["ciguin", "extravion"], "a day later it is back, grown, at another counter and after the game was closed")
	assert_eq(game.save.party[1].level, 30)
	assert_eq(game.save.party[1].xp, 7, "the same creature")
	assert_false(game.save.flags.has(LillomonSave.LOST_CASE))
	assert_eq(_stored().party.size(), 2, "saved")


func test_a_clock_set_back_does_not_strand_the_case_and_a_full_team_sends_it_to_the_box() -> void:
	_party(["ciguin", "maletin", "ciguin", "ciguin", "ciguin"], 30)
	await _talk_to("estacion", "taquillera")
	game.save.party.append(LillomonMonster.new("ciguin", 30))
	assert_eq(game.save.party.size(), LillomonSave.PARTY_MAX)
	game.today = 90
	await _talk_to("estacion", "taquillera")
	assert_eq(game.save.party.size(), LillomonSave.PARTY_MAX)
	assert_eq(game.save.box.map(func(m: LillomonMonster) -> String: return m.species), ["extravion"], "any other day brings it back; with the team full it waits in the box")


func test_a_maletin_is_not_taken_from_whoever_would_be_left_with_nobody_standing() -> void:
	_party(["maletin"], 30)
	await _talk_to("estacion", "taquillera")
	assert_eq(_species(), ["maletin"], "the only one of the team is not taken")
	_party(["maletin", "ciguin"], 30)
	game.save.party[1].hp = 0
	await _talk_to("estacion", "taquillera")
	assert_eq(_species(), ["maletin", "ciguin"], "nor the only one on its feet")
	assert_false(game.save.flags.has(LillomonSave.LOST_CASE))
	await _talk_to("estacion", "taquillera")
	_party(["ciguin", "maletin", "maletin"], 30)
	await _talk_to("estacion", "taquillera")
	await _talk_to("estacion", "taquillera")
	assert_eq(_species(), ["ciguin", "maletin"], "one case at a time: the second waits for the first to be back")


func test_a_cuartillo_is_bound_at_the_library_of_alcala() -> void:
	_party(["ciguin", "cuartillo"])
	await _talk_to("alcala", "bibliotecaria", 1)
	assert_eq(_species(), ["ciguin", "cuartillo"])
	await _talk_to("alcala", "bibliotecaria")
	assert_eq(_species(), ["ciguin", "incunablo"])
	assert_eq(_stored().party[1].species, "incunablo", "saved")


func test_a_cup_of_chocolate_grows_a_churrin_and_nobody_else() -> void:
	_party(["ciguin", "churrin"])
	game.save.bag = {LillomonItems.CHOCOLATE: 2}
	assert_false(LillomonItems.use(LillomonItems.CHOCOLATE, game.save.party[0]), "it does nothing for another creature")
	assert_true(LillomonItems.use(LillomonItems.CHOCOLATE, game.save.party[1]))
	assert_eq(_species(), ["ciguin", "porrazo"])
	assert_false(LillomonItems.use(LillomonItems.CHOCOLATE, game.save.party[1]), "nor twice for the same one")
	var battle := LillomonBattle.new([LillomonMonster.new("churrin", 20)], [LillomonMonster.new("ciguin", 5)], false, 1, {LillomonItems.CHOCOLATE: 1})
	assert_false(battle._use(LillomonItems.CHOCOLATE, []), "and it is not drunk in the middle of a fight")
	assert_eq(battle.mine.species, "churrin")
	assert_true(LillomonItems.PRICES.has(LillomonItems.CHOCOLATE), "it has a price")
	for language: String in ["es", "en"]:
		for key: String in ["item_chocolate", "item_a_chocolate", "item_about_chocolate"]:
			assert_ne(LillomonTexts.for_language(language).t(key), key)


func test_the_bag_says_a_churrin_has_grown() -> void:
	_party(["ciguin", "churrin"])
	game.save.bag = {LillomonItems.CHOCOLATE: 1}
	game.screens.show_bag(game.save)
	var row: Button = null
	for b: Node in game.screens.find_children("*", "Button", true, false):
		if (b as Button).text.contains(game.texts.t("item_chocolate")) or b.find_children("*", "Label", true, false).any(func(l: Label) -> bool: return l.text == game.texts.t("item_chocolate")):
			row = b
	assert_not_null(row, "the cup is in the bag")
	row.pressed.emit()
	await get_tree().process_frame
	var members: Array = game.screens.find_children("*", "Button", true, false).filter(func(b: Button) -> bool: return b.find_children("*", "Label", true, false).any(func(l: Label) -> bool: return l.text.contains("Churrín")))
	assert_eq(members.size(), 1)
	(members[0] as Button).pressed.emit()
	await get_tree().process_frame
	assert_eq(_species(), ["ciguin", "porrazo"])
	assert_eq(int(game.save.bag[LillomonItems.CHOCOLATE]), 0)
	assert_true(game.save.caught.has("porrazo"), "its new form is in the album")
	var said: bool = game.screens.find_children("*", "Label", true, false).any(func(l: Label) -> bool: return l.text == game.texts.t("evolved") % "Porrazo")
	assert_true(said, "and the bag says so")


func test_a_garabato_paints_the_free_wall_by_night_only() -> void:
	_party(["ciguin", "garabato"])
	game.clock = func() -> int: return 12
	await _read("palomeras", "sign_muro")
	assert_eq(_species(), ["ciguin", "garabato"], "by day it is too shy")
	game.clock = func() -> int: return 23
	await _read("palomeras", "sign_muro", 1)
	assert_eq(_species(), ["ciguin", "garabato"], "by night a no leaves it")
	await _read("palomeras", "sign_muro")
	assert_eq(_species(), ["ciguin", "grafiton"], "and a yes lets it paint")
	_party(["ciguin"])
	await _read("palomeras", "sign_muro")
	assert_eq(_species(), ["ciguin"], "with none, the wall is only read")
	assert_string_contains(game.texts.t("sign_muro"), "se puede pintar", "the wall is there to be painted")


func test_what_leaders_and_the_wild_bring_grown_is_as_it_was() -> void:
	for grown: String in ["raposal", "extravion", "incunablo", "porrazo", "grafiton"]:
		var met := false
		for map: String in LillomonMaps.MAPS:
			for n: Dictionary in LillomonMaps.MAPS[map].get("npcs", []):
				for member: Array in n.get("team", []):
					met = met or member[0] == grown
			met = met or LillomonMaps.MAPS[map].get("wild", []).has(grown)
		assert_true(met, "%s is still met already grown" % grown)
