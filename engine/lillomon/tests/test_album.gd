extends GutTest
## The bestiary can be completed in one game: where every species comes from, who hands over what
## the grass does not hold once the Lillostela is won, the clue of a page never met and the diploma
## for having every page, played through the real main scene.

var SAVE := "user://test-album-settings-%d.cfg" % OS.get_process_id()
const DEALER := {"id": "negociante", "actor": "diego"}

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
	game.save.party = [LillomonMonster.new("lagarroca", 40), LillomonMonster.new("liebarro", 40)]
	game.save.note_owned()
	game.save.stamps = ["pano", "chatarra", "maqueta"]
	game.save.flags = {"rival": true, "starter": "lagarroca"}
	game.today = 100
	game._enter_world()


func after_each() -> void:
	LilloSettings.wipe(SAVE)
	LilloSettings.redirect = ""


func _talk_to(map: String, id: String) -> void:
	var n := LillomonMaps.npc(map, id)
	var at := Vector2i(n.at[0], n.at[1])
	for d in [Vector2i.DOWN, Vector2i.UP, Vector2i.LEFT, Vector2i.RIGHT]:
		if LillomonMaps.walkable(map, at + d):
			game.world.show_map(map, at + d, {Vector2i.DOWN: "up", Vector2i.UP: "down", Vector2i.LEFT: "right", Vector2i.RIGHT: "left"}[d])
			game.save.map = map
			game.save.at = at + d
			game.world.interact()
			return
	fail_test("nobody can stand by %s" % id)


## Goes through whatever is said, answering yes, until the world is the player's again. Returns
## every line that was shown. A fight is won, and the back room takes the first of the team.
func _through(yes := true) -> Array:
	var said: Array = []
	var quiet := 0
	for i in 4000:
		var board: Node = game.screens.find_child("BackRoom", true, false)
		if game.dialog.visible:
			quiet = 0
			var line: String = game.dialog._text.text
			if said.is_empty() or said[-1] != line:
				said.append(line)
			if game.dialog.asking and game.dialog._index == game.dialog._lines.size() - 1:
				if game.dialog.answers_ready():
					game.dialog.answer(0 if yes else 1)
				else:
					await get_tree().create_timer(0.05).timeout
			else:
				game.dialog.advance()
		elif game.screens.visible and board != null and not board.is_queued_for_deletion():
			quiet = 0
			game.screens.back_room_picked.emit([game.save.party[0]])
		elif game.battle_view.visible:
			quiet = 0
			if not game.battle_view._busy:
				var battle: LillomonBattle = game.battle_view.battle
				battle.foe.hp = 1
				battle.foe.aliento = 0
				battle.mine.hp = battle.mine.max_hp()
				game.battle_view._choose(LillomonBattle.best_choice(battle.mine, battle.foe))
		elif not game.world.locked:
			quiet += 1
			if quiet > 6:
				return said
		await get_tree().process_frame
	fail_test("the talk did not end")
	return said


func _species() -> Array:
	return (game.save.party + game.save.box).map(func(m: LillomonMonster) -> String: return m.species)


func _has_everything() -> void:
	for species: String in LillomonBestiary.pages():
		if not LillomonBestiary.OLD_ONES.has(species):
			game.save.seen[species] = true
			game.save.caught[species] = true


func test_every_page_can_be_had_in_one_game_whatever_it_began_with() -> void:
	for starter: String in LillomonBestiary.STARTERS + LillomonBestiary.FORMER_STARTERS:
		var had := LillomonAlbum.reachable(starter)
		for species: String in LillomonBestiary.pages():
			assert_true(had.has(species), "%s, in a game begun with %s" % [species, starter])
	for species: String in LillomonBestiary.SPECIES:
		assert_ne(LillomonAlbum.source(species), "", "%s comes from somewhere" % species)


func test_a_species_with_no_source_or_only_one_of_its_branches_is_told_apart() -> void:
	var firsts: Array = LillomonBestiary.SPECIES.keys().filter(func(species: String) -> bool:
		return not ["grown", ""].has(LillomonAlbum.source(species)))
	var again: Array = LillomonAlbum.wild().keys()
	assert_true(LillomonAlbum.reachable("chispin", firsts, again + ["parlotin", "madejo"]).has("verbenal"), "the game's own lists, written out")
	var once := LillomonAlbum.reachable("chispin", firsts, again + ["madejo"])
	for last: String in ["pregonal", "siestal", "verbenal"]:
		assert_false(once.has(last), "one creature had once cannot grow every way: %s" % last)
	var orphan := LillomonAlbum.reachable("chispin", firsts.filter(func(species: String) -> bool: return species != "madejo"), again)
	assert_false(orphan.has("madejo"), "a first form that nothing gives is out of reach")
	assert_true(orphan.has("sedalia"), "though what grows from it lives wild")
	assert_false(LillomonAlbum.reachable("chispin", firsts.filter(func(species: String) -> bool: return species != "lagarroca"), again).has(LillomonBestiary.nexts("lagarroca")[0]), "nor is a line nobody hands over")
	assert_true(LillomonAlbum.reachable("chispin", firsts, again).has(LillomonBestiary.nexts("lagarroca")[0]))


func test_what_the_grass_does_not_hold_is_handed_over_by_somebody_of_a_map() -> void:
	var given := LillomonAlbum.given()
	for species: String in given:
		assert_true(LillomonMaps.MAPS.has(given[species].map), "%s is handed over somewhere" % species)
	for starter: String in LillomonBestiary.STARTERS:
		assert_eq(given[starter].map, "granja")
	assert_eq(LillomonAlbum.back_room_only(), ["madejo"], "the one first form only the back room has")
	for handed: String in [game.MASCOT, game.DEAL_BRINGS, game.DUMMY]:
		assert_true(LillomonAlbum.HANDED.has(handed), "%s is handed over by the story" % handed)
	assert_eq(LillomonAlbum.HANDED.size(), 3)
	assert_true(given.parlotin.again and given.madejo.again, "the two that can be had again")
	assert_false(given.cubitin.again or given.huchin.again)
	assert_true(LillomonBackRoom.never("parlotin"), "the one handed out for ever is never put up in the back room")
	assert_true(LillomonBackRoom.never("pregonal"), "nor what grows from it")
	assert_false(LillomonBackRoom.stock(LillomonMaps.MAPS.keys()).has("parlotin"))


func test_aunt_tere_hands_over_the_first_creatures_never_had_once_the_lillostela_is_won() -> void:
	_talk_to("granja", "tere")
	await _through()
	assert_eq(_species(), ["lagarroca", "liebarro"], "nothing before the Lillostela")
	game.save.flags[LillomonSave.LEAGUE_WON] = true
	_talk_to("granja", "tere")
	var said: Array = await _through()
	assert_true(said.has(game.texts.lines("tere_resto")[0]))
	assert_eq(_species(), ["lagarroca", "liebarro", "cangrillo", "chispin"], "the two not chosen")
	for m: LillomonMonster in game.save.party.slice(2):
		assert_eq(m.level, LillomonAlbum.RAISED_FROM, "small, to be raised")
	assert_true(game.save.caught.has("cangrillo") and game.save.caught.has("chispin"))
	assert_true(LillomonSave.load_from().caught.has("chispin"), "saved")
	_talk_to("granja", "tere")
	said = await _through()
	assert_eq(_species().size(), 4, "once")
	assert_true(said.has(game.texts.lines("tere_campeon")[0]), "and she says her usual again")


func test_a_game_begun_with_a_former_first_creature_gets_all_three() -> void:
	game.save.party = [LillomonMonster.new("ciguin", 40)]
	game.save.caught = {"ciguin": true}
	game.save.seen = {"ciguin": true}
	game.save.flags = {"rival": true, "starter": "ciguin", LillomonSave.LEAGUE_WON: true}
	_talk_to("granja", "tere")
	await _through()
	assert_eq(_species(), ["ciguin", "cangrillo", "lagarroca", "chispin"])


func test_the_scout_hands_over_one_with_the_temperament_still_missing_and_never_stops() -> void:
	game.save.party = [LillomonMonster.new("lagarroca", 60), LillomonMonster.new("liebarro", 60), LillomonMonster.new("acequion", 60), LillomonMonster.new("nocturcio", 60)]
	game.save.flags["met_scout"] = true
	game.save.flags[game.MATCHDAY + "1"] = "manu"
	game.save.flags[game.MATCHDAY + "2"] = "primo_fabio"
	game.save.flags[game.SPY] = 4
	var shown := func(day: int) -> bool:
		var asked := LillomonMaps.scout_request(day, game.save.stamps.size(), LillomonMaps.scouted(LillomonAtlas.known(game.save).keys()))
		return game.can_show(game.save.party, asked.element, asked.level)
	var day := 300
	while not shown.call(day):
		day += 1
	game.today = day
	_talk_to("casco", "manu")
	await _through()
	assert_false(_species().has("parlotin"), "nothing before the Lillostela")
	game.save.flags[LillomonSave.LEAGUE_WON] = true
	game.save.flags[LillomonGang.STAR_GIVEN + "manu"] = true
	game.save.flags.erase(game.SCOUT_DAY)
	var tempers: Array = []
	var got := 0
	for round in 5:
		day += 1
		while not shown.call(day):
			day += 1
		game.today = day
		game.save.flags[LillomonGang.FRIEND_DAY + "manu"] = day
		var wanted: String = LillomonAlbum.signed_temper(game.save, day)
		var money: int = game.save.money
		_talk_to("casco", "manu")
		var said: Array = await _through()
		got += 1
		var signed: Array = (game.save.party + game.save.box).filter(func(m: LillomonMonster) -> bool: return m.species == "parlotin")
		assert_eq(signed.size(), got, "one more on day %d" % day)
		assert_eq(signed[-1].temperament, wanted)
		assert_eq(signed[-1].level, LillomonAlbum.RAISED_FROM)
		assert_true(said.has(game.texts.lines("manu_cede")[-1] % game.texts.t("temper_is_" + wanted)), "its temperament is said before the answer")
		assert_gt(game.save.money, money, "the day's request is paid as ever")
		tempers.append(wanted)
		_talk_to("casco", "manu")
		await _through()
		assert_eq((game.save.party + game.save.box).filter(func(m: LillomonMonster) -> bool: return m.species == "parlotin").size(), got, "once a day")
	day += 1
	while not shown.call(day):
		day += 1
	game.today = day
	game.save.flags[LillomonGang.FRIEND_DAY + "manu"] = day
	var coins: int = game.save.money
	_talk_to("casco", "manu")
	var refused: Array = await _through(false)
	assert_true(refused.has(game.texts.lines("manu_cede_no")[0]))
	assert_eq((game.save.party + game.save.box).filter(func(m: LillomonMonster) -> bool: return m.species == "parlotin").size(), got, "a no takes none")
	assert_gt(game.save.money, coins, "and the request is paid all the same")
	assert_eq(game.MASCOT, LillomonAlbum.SIGNED, "the one he hands over is the one that joined on the road")
	assert_eq(LillomonTexts.for_language("en").lines("manu_cede")[-1] % LillomonTexts.for_language("en").t("temper_is_madrugador"), "This one is an early bird. Do not thank me: it talks for three. Will you take it?")
	assert_eq(tempers.slice(0, 3).map(func(t: String) -> String: return str(LillomonBestiary.SPECIES.parlanchon.branches[t])), ["pregonal", "siestal", "verbenal"], "each last form's first")
	for row: Dictionary in LillomonBackRoom.rows(game.save):
		if row.who.species == "parlotin":
			assert_eq(row.why, LillomonBackRoom.NOT_WILD, "and none of them goes to the back room")


func test_the_scout_s_temperament_is_one_whose_last_form_is_missing_and_not_being_raised() -> void:
	game.save.flags[LillomonSave.LEAGUE_WON] = true
	game.save.caught["pregonal"] = true
	assert_eq(LillomonAlbum.signed_temper(game.save, 7), "siestero")
	var raised := LillomonMonster.new("parlanchon", 20)
	raised.temperament = "siestero"
	game.save.box = [raised]
	assert_eq(LillomonAlbum.signed_temper(game.save, 7), "trasnochador", "one already on its way is not handed again")
	game.save.caught["verbenal"] = true
	game.save.caught["siestal"] = true
	var all: Array = LillomonElements.TEMPERAMENTS.keys()
	assert_eq([7, 8, 9].map(func(day: int) -> String: return LillomonAlbum.signed_temper(game.save, day)), [all[1], all[2], all[0]], "any, by the day, once all three are had")


func test_the_back_room_puts_up_the_one_only_it_has_while_the_game_never_had_it() -> void:
	game.save.party = [LillomonMonster.new("lagarroca", 40), LillomonMonster.new("liebarro", 40), LillomonMonster.new("mapillo", 40)]
	for map: String in LillomonMaps.MAPS:
		game.save.flags[LillomonAtlas.SEEN + map] = true
	assert_eq(LillomonAlbum.back_room_first(game.save), [], "not before the Lillostela")
	game.save.flags[LillomonSave.LEAGUE_WON] = true
	assert_eq(LillomonAlbum.back_room_first(game.save), ["madejo"])
	game.save.party = [game.save.party[2], game.save.party[0], game.save.party[1]]
	var money: int = game.save.money
	var run := func() -> void: await game._back_room(DEALER)
	run.call()
	var said: Array = await _through()
	assert_true(said.has(game.texts.lines("trastienda_unico")[0]), "he says so before anything is put up")
	assert_true(_species().has("madejo"), "won, it joins as its first form")
	assert_eq(game.save.money, money, "and no coin changes hands")
	assert_true(game.save.caught.has("madejo"))
	assert_eq(LillomonAlbum.back_room_first(game.save), [], "after that the back room is as ever")
	assert_false(LillomonBackRoom.never("madejo"), "and it can be put up like what lives wild")


func test_a_page_never_met_opens_on_its_shape_and_a_clue_and_never_names_it() -> void:
	game.save.flags = {"rival": true, "starter": "lagarroca", LillomonAtlas.SEEN + "granja": true, LillomonAtlas.SEEN + "humedal": true}
	game.save.map = "granja"
	var page := func(id: String) -> Node:
		game.screens.show_entry(game.save, id, 1)
		return game.screens.get_child(game.screens.get_child_count() - 1)
	var clue := func(id: String) -> String: return (page.call(id).find_child("Clue", true, false) as Label).text
	var night: String = LillomonMaps.MAPS.humedal.night[0]
	game.save.seen.erase(night)
	assert_eq(clue.call(night), game.texts.t("clue_lives_night") % game.texts.t("map_humedal"), "where it lives, once the player has been there")
	var far: String = LillomonAlbum.wild().keys().filter(func(species: String) -> bool:
		return LillomonMaps.homes(species).all(func(home: Dictionary) -> bool: return not ["granja", "humedal"].has(home.map)) and LillomonAlbum.grows_from(species) == "")[0]
	assert_eq(clue.call(far), game.texts.t("clue_far"), "and no place the player has not been to")
	var grown_far: String = LillomonAlbum.wild().keys().filter(func(species: String) -> bool:
		return LillomonMaps.homes(species).all(func(home: Dictionary) -> bool: return not ["granja", "humedal"].has(home.map)) and LillomonAlbum.grows_from(species) != "" and not game.save.seen.has(LillomonAlbum.grows_from(species)))[0]
	assert_eq(clue.call(grown_far), game.texts.t("clue_far"), "nor is one that lives wild said to be only grown")
	assert_eq(clue.call("chispin"), game.texts.t("clue_given_later") % game.texts.t("map_granja"), "one handed over: somebody of that town, and that it waits for the Lillostela")
	assert_eq(clue.call("galletin"), game.texts.t("clue_given_far"))
	assert_eq(clue.call("pregonal"), game.texts.t("clue_grown"), "a grown one: from another, not named while never met")
	game.save.meet("parlanchon")
	assert_eq(clue.call("pregonal"), game.texts.t("clue_grown_temper") % ["Parlanchón", "madrugador"], "named once met, with the temperament it takes")
	assert_eq(clue.call(LillomonBestiary.nexts("lagarroca")[0]), game.texts.t("clue_grown_of") % LillomonBestiary.SPECIES.lagarroca.name, "from the one the player has")
	assert_eq(LillomonTexts.for_language("en").clue_line(LillomonAlbum.clue(game.save, "pregonal")), "It comes from Parlanchón when it shoots up, if it is an early bird.")
	assert_eq(clue.call(LillomonMaps.legends()[0]), game.texts.t("clue_wayfarer"))
	assert_eq(clue.call(LillomonJousts.GIVES[0]), game.texts.t("clue_whale"))
	assert_eq(clue.call(LillomonBestiary.OLD_ONES[0]), game.texts.t("clue_old"))
	for id: String in LillomonBestiary.pages():
		if game.save.seen.has(id):
			continue
		var shown: Node = page.call(id)
		var mystery: bool = LillomonMaps.legends().has(id) or LillomonJousts.GIVES.has(id) or LillomonBestiary.OLD_ONES.has(id)
		assert_eq(shown.find_child("Shape", true, false) == null, mystery, "%s: a shape, unless it is kept a mystery" % id)
		for label: Label in shown.find_children("*", "Label", true, false):
			assert_false(label.text.contains(LillomonBestiary.SPECIES[id].name), "%s is not named" % id)
		assert_null(shown.find_child("Home", true, false), "nor its page shown")
	for language: String in ["es", "en"]:
		var texts := LillomonTexts.for_language(language)
		for id: String in LillomonBestiary.pages():
			var line: String = texts.clue_line(LillomonAlbum.clue(game.save, id))
			assert_false(line.is_empty() or line.contains("%") or line.begins_with("clue_"), "%s in %s: %s" % [id, language, line])


func test_the_bestiary_counts_what_is_missing_and_aunt_tere_signs_a_diploma_for_all_of_it() -> void:
	var missing := func() -> String:
		game.screens.show_bestiary(game.save)
		return (game.screens.get_child(game.screens.get_child_count() - 1).find_child("Missing", true, false) as Label).text
	var lacking: int = LillomonBestiary.pages().size() - game.save.caught.size()
	assert_eq(LillomonAlbum.missing(game.save).size(), lacking)
	assert_eq(missing.call(), game.texts.t("bestiary_missing") % lacking)
	game.save.flags[LillomonSave.LEAGUE_WON] = true
	_has_everything()
	assert_eq(LillomonAlbum.missing(game.save), LillomonBestiary.OLD_ONES, "the Old Ones count too")
	game.screens.close()
	_talk_to("granja", "tere")
	await _through()
	assert_false(game.save.flags.has(LillomonAlbum.DIPLOMA), "no diploma with a page missing")
	game.save.flags[LillomonSave.OLD_ONES_BEATEN] = true
	assert_eq(missing.call(), game.texts.t("bestiary_whole"), "beaten, they are had")
	game.screens.close()
	_talk_to("granja", "tere")
	var said: Array = await _through()
	assert_true(said.has(game.texts.lines("tere_diploma")[0]))
	assert_true(said.has(game.texts.t("album_diploma")))
	assert_true(game.save.flags.get(LillomonAlbum.DIPLOMA, false))
	assert_true(LillomonSave.load_from().flags.get(LillomonAlbum.DIPLOMA, false), "saved")
	assert_eq(missing.call(), game.texts.t("bestiary_signed"))
	game.screens.show_pass(game.save)
	assert_not_null(game.screens.get_child(game.screens.get_child_count() - 1).find_child("AlbumDiploma", true, false), "and the pass shows it")
	game.screens.close()
	_talk_to("granja", "tere")
	said = await _through()
	assert_false(said.has(game.texts.lines("tere_diploma")[0]), "once")


func test_the_clue_of_a_gift_says_what_it_waits_for_and_whether_its_giver_must_be_beaten() -> void:
	var given := LillomonAlbum.given()
	var stars := {}
	for giver: String in LillomonGang.STARS:
		stars[LillomonGang.STARS[giver]] = giver
	for map: String in LillomonMaps.MAPS:
		game.save.flags[LillomonAtlas.SEEN + map] = true
	game.save.seen = {}
	game.save.caught = {}
	for won: bool in [false, true]:
		game.save.flags[LillomonSave.LEAGUE_WON] = won
		for species: String in given:
			var gift: Dictionary = given[species]
			var clue: Dictionary = LillomonAlbum.clue(game.save, species)
			if LillomonAlbum.source(species) != "given":
				assert_true(str(clue.key).begins_with("clue_lives"), "%s also lives wild, and the clue is of what can be done now" % species)
				continue
			var open := true
			var fought := false
			if LillomonBestiary.STARTERS.has(species):
				open = LillomonAlbum.owed_starters(game.save).has(species)
			elif LillomonAlbum.back_room_only().has(species):
				open = LillomonAlbum.back_room_first(game.save).has(species)
				fought = true
			elif stars.has(species):
				var giver: String = stars[species]
				fought = true
				if LillomonGang.BACK.has(giver):
					open = LillomonGang.back(giver, game.save)
				elif LillomonGang.FRIENDS.has(giver):
					open = game.save.won_league()
				for flag: String in [LillomonGang.WON + giver, LillomonGang.FRIEND_WON + giver, LillomonSave.BIG_MATCH_WON]:
					game.save.flags[flag] = true
				assert_true(LillomonGang.star_due(giver, game.save), "%s comes with its giver beaten" % species)
				for flag: String in [LillomonGang.WON + giver, LillomonGang.FRIEND_WON + giver, LillomonSave.BIG_MATCH_WON]:
					game.save.flags.erase(flag)
			elif species == LillomonJousts.LOST:
				open = bool(game.save.flags.get(LillomonMaps.LEGEND_AFTER, false))
			elif LillomonAlbum.HANDED.has(species):
				pass
			else:
				var keepers: Array = LillomonMaps.MAPS[gift.map].npcs.filter(func(npc: Dictionary) -> bool:
					return npc.get("brings", "") == species or npc.get("offers", []).has(species))
				assert_eq(keepers.size(), 1, "%s has its giver on that map" % species)
				fought = keepers[0].has("team")
			assert_eq(str(clue.key).ends_with("_later"), not open, "%s, Lillostela %s: %s" % [species, won, clue.key])
			assert_eq(str(clue.key).contains("_beat"), fought, "%s: %s" % [species, clue.key])
			assert_eq(clue.map, gift.map)
			for language: String in ["es", "en"]:
				var line: String = LillomonTexts.for_language(language).clue_line(clue)
				assert_false(line.contains(LillomonBestiary.SPECIES[species].name) or line.contains("%") or line.begins_with("clue_"), "%s in %s: %s" % [species, language, line])
				assert_eq(line.contains("Lillostela"), not open, "%s in %s names the Lillostela only while it waits for it" % [species, language])
	game.save.flags.erase(LillomonAtlas.SEEN + given.madejo.map)
	game.save.map = "casco"
	assert_eq(LillomonAlbum.clue(game.save, "madejo").key, "clue_given_far", "a place never visited says no more")
