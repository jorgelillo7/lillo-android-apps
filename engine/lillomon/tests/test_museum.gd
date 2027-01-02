extends "res://tests/game_test.gd"
## The two errands of Alcalá: the fossil of the museum and its file at the archive. Each is asked for and done once, blocks
## nothing, and leaves a creature that lives nowhere.

const PIECES := {"fosil_pata": "cerros", "fosil_caparazon": "carcavas", "fosil_costilla": "galerias"}
const Reach := preload("res://tests/reach.gd")

var game: Node


func before_each() -> void:
	super()
	game = await playing({"team": [["murallon", 50], ["acequion", 50]], "stamps": ["pano", "chatarra", "maqueta", "claustro"], "flags": {"rival": true, "starter": "lagarroca"}})
	game.save.note_owned()
	game.today = 100
	_at(12, 0)
	game._enter_world()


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


## Goes through whatever is said, answering yes and winning any fight. Returns every line shown.
func _through() -> Array:
	var said: Array = []
	var quiet := 0
	for i in 20000:
		if game.dialog.visible:
			quiet = 0
			var line: String = game.dialog._text.text
			if said.is_empty() or said[-1] != line:
				said.append(line)
			if game.dialog.asking and game.dialog._index == game.dialog._lines.size() - 1:
				if game.dialog.answers_ready():
					game.dialog.answer(0)
				else:
					await get_tree().create_timer(0.05).timeout
			else:
				game.dialog.advance()
		elif game.battle_view.visible:
			quiet = 0
			if not game.battle_view._busy and game.battle_view.battle != null:
				var battle: LillomonBattle = game.battle_view.battle
				battle.foe.hp = 1
				battle.foe.aliento = 0
				battle.mine.hp = battle.mine.max_hp()
				game.battle_view._choose(LillomonBattle.best_choice(battle.mine, battle.foe))
		elif not game.world.locked:
			quiet += 1
			if quiet > 8:
				return said
		await get_tree().process_frame
	fail_test("the talk did not end")
	return said


func _owned(species: String) -> Array:
	return (game.save.party + game.save.box).filter(func(m: LillomonMonster) -> bool: return m.species == species)


func _says(said: Array, key: String) -> bool:
	return game.texts.lines(key).all(func(line: String) -> bool: return said.has(line))


func _read(map: String, sign: String) -> Array:
	for one: Dictionary in LillomonMaps.MAPS[map].signs:
		if one.text == sign:
			game.world.show_map(map, Vector2i(one.at[0], one.at[1]) + Vector2i.DOWN, "up")
			game.save.map = map
			game.save.at = game.world.player_at
			game.world.interact()
	return await _through()


func _pick(piece: String) -> void:
	for find: Dictionary in LillomonMaps.finds(PIECES[piece]):
		if find.get("keeps", "") == piece:
			game._pick_up(find)
			await _through()
			return
	fail_test("no %s in %s" % [piece, PIECES[piece]])


func test_the_fossil_wakes_once_its_three_pieces_and_its_file_are_brought() -> void:
	_talk_to("palacio", "ruth")
	assert_true(_says(await _through(), "ruth_pide"))
	assert_eq([game.save.fossil(), game.save.file()], ["asked", "wanted"])
	_talk_to("palacio", "ruth")
	var said := await _through()
	assert_true(_says(said, "ruth_espera"))
	assert_true(said.has(game.texts.t("fossil_count") % [0, 3, game.texts.t("fossil_file_no")]), "and says what is missing")
	for piece: String in PIECES:
		await _pick(piece)
		assert_true(game.save.flags["has_" + piece])
	assert_eq(game.save.fossil(), "asked", "three pieces and no file are not enough")
	_talk_to("alcala", "archivero")
	assert_true(_says(await _through(), "archivero_pide"))
	_talk_to("alcala", "archivero")
	assert_true(_says(await _through(), "archivero_espera"), "no stamp, no file")
	assert_true(_says(await _read("alcala", "sign_sellos"), "ventanilla_sella"))
	assert_eq(game.save.file(), "stamped")
	assert_true((await _read("alcala", "sign_sellos")).has(game.texts.t("ventanilla_ya")))
	_talk_to("alcala", "archivero")
	said = await _through()
	assert_true(_says(said, "archivero_da") and _says(said, "archivero_legajo"))
	assert_eq(_owned("legajin").map(func(m: LillomonMonster) -> int: return m.level), [game.BUNDLE_LEVEL])
	assert_eq([game.save.fossil(), game.save.file()], ["ready", "given"])
	_talk_to("palacio", "ruth")
	said = await _through()
	assert_true(_says(said, "ruth_monta") and _says(said, "fossil_wakes") and _says(said, "ruth_despierta"))
	assert_eq(_owned("tortugon").map(func(m: LillomonMonster) -> int: return m.level), [game.FOSSIL_LEVEL])
	for thing: String in LillomonSave.FOSSIL_PIECES + [LillomonSave.FOSSIL_FILE]:
		assert_false(game.save.flags.has("has_" + thing), "%s is handed in" % thing)
	var kept := LillomonSave.load_from()
	assert_eq([kept.fossil(), kept.file()], ["joined", "given"], "saved")
	assert_true(kept.caught.has("tortugon") and kept.caught.has("legajin"))
	_talk_to("palacio", "ruth")
	assert_true(_says(await _through(), "ruth"))
	_talk_to("alcala", "archivero")
	assert_true(_says(await _through(), "archivero_despues"))
	assert_true((await _read("alcala", "sign_sellos")).has(game.texts.t("sign_sellos")), "the window is a sign again")
	assert_eq([_owned("tortugon").size(), _owned("legajin").size()], [1, 1], "once each")


## The pieces whose rumour is among `said`.
func _rumours(said: Array) -> Array:
	return PIECES.keys().filter(func(piece: String) -> bool: return _says(said, "rumor_" + piece))


func test_ruth_tells_a_different_rumour_each_time_and_only_of_the_pieces_still_missing() -> void:
	var heard: Array = []
	for i in 4:
		_talk_to("palacio", "ruth")
		var one := _rumours(await _through())
		assert_eq(one.size(), 1, "one rumour a talk")
		if not heard.is_empty():
			assert_ne(one[0], heard[-1], "never the same twice running")
		heard.append(one[0])
	assert_eq(LillomonBestiary.each_once(heard).size(), 3, "all three come round")
	await _pick("fosil_caparazon")
	heard = []
	for i in 4:
		_talk_to("palacio", "ruth")
		heard += _rumours(await _through())
	assert_eq(heard.size(), 4)
	assert_false(heard.has("fosil_caparazon"), "the one carried is talked about no more")
	assert_eq(LillomonBestiary.each_once(heard).size(), 2)
	await _pick("fosil_pata")
	await _pick("fosil_costilla")
	_talk_to("palacio", "ruth")
	var said := await _through()
	assert_eq(_rumours(said), [])
	assert_true(_says(said, "ruth_falta_papel"), "and then it is the paper")


func test_a_rumour_names_the_place_of_its_piece_and_says_when_the_way_to_it_is_shut() -> void:
	var words := {"es": {"fosil_pata": ["Los Cerros", "cerro rojo"], "fosil_caparazon": ["Las Cárcavas", "vallas"], "fosil_costilla": ["galerías romanas", "izquierda"]},
		"en": {"fosil_pata": ["Los Cerros", "red hill"], "fosil_caparazon": ["Gullies", "barriers"], "fosil_costilla": ["Roman galleries", "left"]}}
	for language: String in words:
		var texts := LillomonTexts.for_language(language)
		for piece: String in PIECES:
			var rumour := " ".join(texts.lines("rumor_" + piece))
			for word: String in words[language][piece]:
				assert_string_contains(rumour, word)
			assert_string_contains(rumour.to_lower(), texts.t("map_" + PIECES[piece]).to_lower().trim_prefix("the "))
	assert_true(LillomonMaps.MAPS.cerros.pictures.values().has("cerro_rojo_8"), "the hill is there")
	assert_true(LillomonMaps.MAPS.carcavas.looks.values().has("valla_obras"), "and the barriers")
	game.save.stamps.erase("claustro")
	_talk_to("palacio", "ruth")
	assert_true(_says(await _through(), "rumor_sin_linterna"), "the way goes through the galleries, shut without the lantern")
	game.save.stamps.append("claustro")
	_talk_to("palacio", "ruth")
	assert_false(_says(await _through(), "rumor_sin_linterna"))


func test_somebody_by_each_piece_says_where_it_is_only_while_it_is_asked_for_and_missing() -> void:
	for id: String in game.WITNESSES:
		var piece: String = game.WITNESSES[id]
		var map: String = PIECES[piece]
		game.save.flags["beat_" + id] = true
		_talk_to(map, id)
		assert_false(_says(await _through(), "pista_" + piece), "nothing before she asks")
		game.save.flags[LillomonSave.FOSSIL_ASKED] = true
		_talk_to(map, id)
		var said := await _through()
		assert_true(_says(said, "pista_" + piece), "%s has seen it" % id)
		assert_gt(said.size(), game.texts.lines("pista_" + piece).size(), "and their usual words come after")
		await _pick(piece)
		_talk_to(map, id)
		assert_false(_says(await _through(), "pista_" + piece), "nor once it is picked up")
		game.save.flags.erase(LillomonSave.FOSSIL_ASKED)


func test_the_goal_says_what_is_missing_for_the_fossil_under_the_goal_of_the_way() -> void:
	assert_false(game.screens.goal_line(game.save).contains("\n"), "nothing before she asks")
	var aim: String = game.save.goal()[0]
	game.save.flags[LillomonSave.FOSSIL_ASKED] = true
	game.save.flags["has_fosil_pata"] = true
	var line: String = game.screens.goal_line(game.save)
	assert_eq(game.save.goal()[0], aim, "the goal of the Way is the same")
	for thing: String in ["fosil_caparazon", "fosil_costilla", "expediente"]:
		assert_string_contains(line, game.texts.t("falta_" + thing))
	assert_false(line.contains(game.texts.t("falta_fosil_pata")))
	for thing: String in LillomonScreens.ON_ERRAND:
		game.save.flags["has_" + thing] = true
	assert_string_contains(game.screens.goal_line(game.save), game.texts.t("fossil_goal_ready"))
	game.save.flags[LillomonSave.FOSSIL_JOINED] = true
	assert_false(game.screens.goal_line(game.save).contains("\n"))


func test_before_the_museum_asks_the_archive_and_the_window_say_only_their_own_and_pieces_may_be_found_first() -> void:
	_talk_to("alcala", "archivero")
	assert_true(_says(await _through(), "archivero"))
	assert_true((await _read("alcala", "sign_sellos")).has(game.texts.t("sign_sellos")))
	assert_eq(game.save.file(), "")
	for piece: String in PIECES:
		await _pick(piece)
	_talk_to("palacio", "ruth")
	await _through()
	assert_eq([game.save.fossil(), game.save.fossil_pieces()], ["asked", 3], "what was picked up before counts")


func test_a_full_team_sends_both_to_the_box() -> void:
	while game.save.party.size() < LillomonSave.PARTY_MAX:
		game.save.party.append(LillomonMonster.new("liebarro", 20))
	game.save.flags.merge({LillomonSave.FOSSIL_ASKED: true, LillomonSave.FILE_SENT: true, LillomonSave.FILE_STAMPED: true})
	for piece: String in PIECES:
		game.save.flags["has_" + piece] = true
	_talk_to("alcala", "archivero")
	assert_true((await _through()).has(game.texts.t("boxed") % "Legajín"))
	_talk_to("palacio", "ruth")
	assert_true((await _through()).has(game.texts.t("boxed") % "Tortugón"))
	assert_eq(game.save.box.map(func(m: LillomonMonster) -> String: return m.species), ["legajin", "tortugon"])


func test_the_pieces_lie_where_a_walker_gets_with_no_test_of_others_and_are_gone_once_picked() -> void:
	for piece: String in PIECES:
		var map: String = PIECES[piece]
		var find: Dictionary = LillomonMaps.finds(map).filter(func(f: Dictionary) -> bool: return f.get("keeps", "") == piece)[0]
		assert_true(Reach.tiles(map).has(Vector2i(find.at[0], find.at[1])), "%s can be walked to in %s" % [piece, map])
		assert_eq(find.gives, {}, "it fills no place of the bag")
		game.world.show_map(map, Vector2i(find.at[0], find.at[1]) + Vector2i.LEFT, "right")
		game._people()
		assert_eq(game.world.people[find.id].sprite.texture.resource_path, "res://assets/objects/%s.png" % piece, "it lies there as what it is")


func test_the_bag_shows_what_is_carried_for_the_museum_until_it_is_handed_in() -> void:
	game.save.flags["has_fosil_pata"] = true
	game.screens.show_bag(game.save)
	await get_tree().process_frame
	var shown: Array = game.screens.find_children("*", "Label", true, false).map(func(l: Label) -> String: return l.text)
	assert_true(shown.has(game.texts.t("item_fosil_pata")) and shown.has(game.texts.t("on_errand")))
	game.screens.close()
	for thing: String in LillomonScreens.ON_ERRAND:
		assert_true(ResourceLoader.exists("res://assets/objects/%s.png" % thing))
		for language: String in ["es", "en"]:
			for key: String in ["item_" + thing, "item_about_" + thing]:
				assert_true(LillomonTexts.WORDS[language].has(key), "%s in %s" % [key, language])


func test_with_the_lillostela_won_each_asks_for_a_friendly_and_hands_nothing_over_twice() -> void:
	game.save.flags[LillomonSave.LEAGUE_WON] = true
	game.save.flags.merge({LillomonSave.FOSSIL_ASKED: true, LillomonSave.FOSSIL_JOINED: true, LillomonSave.FILE_GIVEN: true})
	for one: Array in [["palacio", "ruth"], ["alcala", "archivero"]]:
		_talk_to(one[0], one[1])
		var said := await _through()
		assert_true(said.has(game.texts.lines(one[1] + "_reta")[0]), one[1])
		assert_true(game.save.flags.get(LillomonGang.FRIEND_WON + one[1], false))
		assert_false(LillomonGang.star_due(one[1], game.save))
	assert_eq(game.save.party.size() + game.save.box.size(), 2)


func test_an_errand_going_on_comes_before_the_friendly() -> void:
	game.save.flags[LillomonSave.LEAGUE_WON] = true
	_talk_to("palacio", "ruth")
	assert_true(_says(await _through(), "ruth_pide"))
	_talk_to("alcala", "archivero")
	assert_true(_says(await _through(), "archivero_pide"))
	assert_false(game.save.flags.has(LillomonGang.FRIEND_DAY + "archivero"))


func test_the_two_lines_live_nowhere_and_stand_with_their_peers() -> void:
	var sum := func(id: String) -> int:
		var d: Dictionary = LillomonBestiary.SPECIES[id]
		return int(d.hp) + int(d.attack) + int(d.defence) + int(d.speed)
	assert_between(sum.call("tortugon"), 320, 336, "as the other stars of one form")
	assert_eq([sum.call("legajin"), sum.call("legajon")], [sum.call("patty"), sum.call("pattyreina")], "as the other line of two found once")
	assert_eq(LillomonBestiary.elements("tortugon"), ["roca", "tierra"])
	assert_eq(LillomonBestiary.elements("legajon"), ["oscuridad", "luz"])
	assert_eq([LillomonTechniques.signature("tortugon"), LillomonTechniques.signature("legajin"), LillomonTechniques.signature("legajon")], ["huesodemas", "", "papeleo"])
	assert_lt(game.BUNDLE_LEVEL, int(LillomonBestiary.SPECIES.legajin.at), "handed over under the level it grows at, so both pages are had")
	var numbers := LillomonScreens.page_numbers()
	assert_eq([numbers["tortugon"], numbers["legajin"], numbers["legajon"]], [138, 139, 140])
	for id: String in ["tortugon", "legajin", "legajon"]:
		assert_true(LillomonBackRoom.never(id), "the dealer never has %s" % id)
		assert_eq(LillomonMaps.homes(id), [], "%s lives in no grass" % id)
		assert_true(LillomonAlbum.reachable("chispin").has(id))
		for folder: String in ["", "poses/", "back/", "back/poses/"]:
			assert_true(ResourceLoader.exists("res://assets/creatures/%s%s.png" % [folder, id]))


func test_they_are_two_new_people_and_the_one_of_the_blue_car_is_another() -> void:
	assert_eq(LillomonMaps.npc("tractores", "alberto").actor, "alberto")
	assert_eq(LillomonMaps.npc("alcala", "archivero").actor, "archivero")
	assert_ne(game.texts.t("name_archivero"), game.texts.t("name_alberto"))
	assert_eq(LillomonPachanga.FRIENDS.size(), 8, "the Pachanga keeps its eight")


## Sets the phone's clock.
func _at(hour: int, minute: int) -> void:
	game.clock = func() -> int: return hour
	game.clock_minute = func() -> int: return minute


## Puts the player below the keeper of the archive, wherever he is at this hour, and talks to him.
func _talk_to_the_keeper() -> Array:
	game.world.show_map("alcala", Vector2i(20, 9), "up")
	game._people()
	game.save.map = "alcala"
	game.world.player_at = game.world.people["archivero"].at + Vector2i.DOWN
	game.world.facing = "up"
	game.save.at = game.world.player_at
	game.world.interact()
	return await _through()


func test_the_keeper_of_the_archive_has_coffee_from_eleven_to_half_past_by_the_phone_s_clock() -> void:
	var who := LillomonMaps.npc("alcala", "archivero")
	var desk := Vector2i(who.at[0], who.at[1])
	for one: Array in [[10, 59, false], [11, 0, true], [11, 15, true], [11, 29, true], [11, 30, false], [12, 15, false], [23, 10, false]]:
		_at(one[0], one[1])
		var said := await _talk_to_the_keeper()
		assert_eq(game.world.people["archivero"].at, game.COFFEE_AT if one[2] else desk, "at %d:%02d" % [one[0], one[1]])
		assert_eq(said.any(func(line: String) -> bool: return line.contains("once y media")), one[2], "and out he says when he is back")
		var sign := await _sign_on_the_desk()
		assert_true(sign.has(game.texts.t("sign_mesa_nota" if one[2] else "sign_mesa_archivo")), "the desk says it too")
		assert_eq(game.world.things[game.DESK_AT].texture.resource_path, "res://assets/objects/%s.png" % ("mesa_archivo_nota" if one[2] else "mesa_archivo"))


func _sign_on_the_desk() -> Array:
	game.world.player_at = game.DESK_AT + Vector2i.DOWN
	game.world.facing = "up"
	game.world.interact()
	return await _through()


func test_he_says_something_else_each_time_he_is_pressed_over_his_coffee() -> void:
	_at(11, 10)
	for key: String in ["archivero_cafe", "archivero_cafe_2", "archivero_cafe_3", "archivero_cafe_4", "archivero_cafe"]:
		assert_true(_says(await _talk_to_the_keeper(), key), key)


func test_the_errand_of_the_file_waits_through_his_coffee() -> void:
	game.save.flags[LillomonSave.FOSSIL_ASKED] = true
	_at(10, 50)
	assert_true(_says(await _talk_to_the_keeper(), "archivero_pide"))
	_at(11, 5)
	assert_true(_says(await _talk_to_the_keeper(), "archivero_cafe"))
	assert_eq(game.save.file(), "sent", "nothing is lost")
	await _read("alcala", "sign_sellos")
	assert_eq(game.save.file(), "stamped", "the stamp is put meanwhile")
	assert_true(_says(await _talk_to_the_keeper(), "archivero_cafe_2"))
	assert_eq(game.save.file(), "stamped")
	_at(11, 30)
	game.world.interact()
	assert_true(_says(await _through(), "archivero_cafe_fin"), "waited for beside him, he says it is over")
	assert_eq(game.world.people["archivero"].at, Vector2i(49, 8), "and goes to his desk")
	assert_true(_says(await _talk_to_the_keeper(), "archivero_da"))
	assert_eq(game.save.file(), "given")


func test_he_comes_and_goes_with_the_clock_while_the_player_walks_by_and_never_onto_them() -> void:
	_at(10, 59)
	game.world.show_map("alcala", game.COFFEE_AT, "down")
	game._people()
	_at(11, 0)
	game._stepped(game.COFFEE_AT)
	assert_eq(game.world.people["archivero"].at, Vector2i(49, 8), "the player stands on his place: he waits")
	assert_false(game._keeper_is_out(), "and still attends")
	game.world.player_at = game.COFFEE_AT + Vector2i.DOWN
	game._stepped(game.world.player_at)
	assert_eq(game.world.people["archivero"].at, game.COFFEE_AT)
	_at(11, 30)
	game._stepped(game.world.player_at)
	assert_eq(game.world.people["archivero"].at, Vector2i(49, 8))
	for at: Vector2i in [game.COFFEE_AT, game.DESK_AT, Vector2i(49, 8)]:
		assert_true(LillomonMaps.walkable("alcala", at + Vector2i.DOWN), "and both places are reached from below")


func test_his_friendly_keeps_the_same_hours() -> void:
	game.save.flags[LillomonSave.LEAGUE_WON] = true
	_at(11, 20)
	var said := await _talk_to_the_keeper()
	assert_true(_says(said, "archivero_cafe"))
	assert_false(game.save.flags.has(LillomonGang.FRIEND_DAY + "archivero"))
	_at(11, 40)
	assert_true(_says(await _talk_to_the_keeper(), "archivero_reta"))


func test_his_legajin_is_of_his_own_grade() -> void:
	assert_eq(game.BUNDLE_LEVEL, 24)
	for language: String in ["es", "en"]:
		var texts := LillomonTexts.for_language(language)
		for key: String in ["archivero", "archivero_pide", "archivero_legajo"]:
			assert_string_contains(" ".join(texts.lines(key)), str(game.BUNDLE_LEVEL))
		assert_string_contains(texts.t("sign_mesa_archivo"), str(game.BUNDLE_LEVEL))


func test_the_pages_never_met_say_where_to_look_for_each_of_the_three() -> void:
	game.save.seen = {}
	game.save.caught = {}
	game.save.flags.erase(LillomonAtlas.SEEN + "alcala")
	game.save.flags.erase(LillomonAtlas.SEEN + "palacio")
	game.save.map = "granja"
	for id: String in LillomonAlbum.ERRANDS:
		assert_eq(LillomonAlbum.clue(game.save, id).key, "clue_given_far", "no place is named before it is known")
	game.save.flags[LillomonAtlas.SEEN + "alcala"] = true
	game.save.flags[LillomonAtlas.SEEN + "palacio"] = true
	for words: Array in [["es", "museo de Alcalá", "Archivo de Alcalá", "Legajín"], ["en", "museum in Alcalá", "Archive in Alcalá", "Legajín"]]:
		var texts := LillomonTexts.for_language(words[0])
		game.save.seen = {}
		assert_string_contains(texts.clue_line(LillomonAlbum.clue(game.save, "tortugon")), words[1])
		assert_string_contains(texts.clue_line(LillomonAlbum.clue(game.save, "legajin")), words[2])
		assert_eq(LillomonAlbum.clue(game.save, "legajon").key, "clue_grown", "the one it grows from is not named before it is met")
		game.save.seen["legajin"] = true
		assert_string_contains(texts.clue_line(LillomonAlbum.clue(game.save, "legajon")), words[3])


func test_a_bestiary_completed_before_them_keeps_it_all_and_is_signed_no_second_time() -> void:
	var three := ["tortugon", "legajin", "legajon"]
	game.save.flags[LillomonSave.LEAGUE_WON] = true
	game.save.flags[LillomonSave.OLD_ONES_BEATEN] = true
	game.save.flags[LillomonAlbum.DIPLOMA] = true
	for id: String in LillomonBestiary.pages():
		if not three.has(id):
			game.save.seen[id] = true
			game.save.caught[id] = true
	game._keep()
	var save := LillomonSave.load_from()
	save.mend()
	assert_eq(LillomonAlbum.missing(save), three, "only the new ones are missing")
	assert_true(save.flags.get(LillomonAlbum.DIPLOMA, false), "the diploma stays")
	assert_eq(save.caught.size(), LillomonBestiary.SPECIES.size() - three.size() - LillomonBestiary.OLD_ONES.filter(func(id: String) -> bool: return not save.caught.has(id)).size())
	game.save = save
	_talk_to("granja", "tere")
	assert_false(_says(await _through(), "tere_diploma"))
	for id: String in three:
		save.seen[id] = true
		save.caught[id] = true
	assert_eq(LillomonAlbum.missing(save), [])
	_talk_to("granja", "tere")
	assert_false(_says(await _through(), "tere_diploma"), "nor again with the three")
