extends GutTest
## The rabbit of the princess of the Port: a line of two that lives nowhere, fights for her from her
## first fight to the Jousts, and is handed over small once she is beaten after the Lillostela.

var SAVE := "user://test-patty-settings-%d.cfg" % OS.get_process_id()
const SMALL := "patty"
const QUEEN := "pattyreina"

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
	game.save.party = [LillomonMonster.new("lagarroca", 50), LillomonMonster.new("acequion", 50)]
	game.save.note_owned()
	game.save.stamps = ["pano"]
	game.save.flags = {"rival": true, "starter": "lagarroca", "beat_adela": true, LillomonSave.LEAGUE_WON: true}
	for map: String in LillomonMaps.MAPS:
		game.save.flags[LillomonAtlas.SEEN + map] = true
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


## Goes through whatever is said, answering yes and winning any fight. Returns every line shown.
func _through() -> Array:
	var said: Array = []
	var quiet := 0
	for i in 6000:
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


func _rabbits() -> Array:
	return (game.save.party + game.save.box).filter(func(m: LillomonMonster) -> bool: return m.species == SMALL)


func test_the_line_is_of_two_and_the_queen_stands_with_the_king_of_blankets() -> void:
	var small: Dictionary = LillomonBestiary.SPECIES[SMALL]
	var queen: Dictionary = LillomonBestiary.SPECIES[QUEEN]
	assert_eq(LillomonBestiary.line_of(SMALL), [SMALL, QUEEN])
	assert_eq(LillomonBestiary.elements(SMALL).size(), 1)
	assert_eq(LillomonBestiary.elements(QUEEN).size(), 2)
	assert_eq(LillomonBestiary.elements(QUEEN)[0], LillomonBestiary.elements(SMALL)[0], "the queen keeps the element she was born with")
	var kings: Array = LillomonBestiary.elements("dudurrey")
	kings.sort()
	var hers: Array = LillomonBestiary.elements(QUEEN)
	hers.sort()
	assert_ne(hers, kings, "and her pair is not the king's")
	var sum := func(d: Dictionary) -> int: return int(d.hp) + int(d.attack) + int(d.defence) + int(d.speed)
	assert_eq(sum.call(queen), sum.call(LillomonBestiary.SPECIES.dudurrey), "figures that add up to the king's")
	assert_lt(sum.call(small), sum.call(queen))
	assert_lte(float(small.m), float(queen.m), "the metres never fall along a line")
	assert_eq(LillomonTechniques.signature(QUEEN), "trebolada")
	assert_eq(LillomonTechniques.signature(SMALL), "", "only the last form has a technique of its own")
	var grown := LillomonMonster.new(SMALL, int(small.at) - 1)
	assert_eq(grown.gain(grown.xp_to_next()).evolved_to, QUEEN, "it grows at its level")
	assert_true(LillomonMonster.new(QUEEN, 40).learnt().has("trebolada"))
	for map: String in LillomonMaps.MAPS:
		assert_false(LillomonMaps.residents(map).has(SMALL) or LillomonMaps.residents(map).has(QUEEN), "neither lives in %s" % map)
	for id: String in [SMALL, QUEEN]:
		assert_true(LillomonBackRoom.never(id), "the dealer never has %s" % id)
		for language: String in ["es", "en"]:
			assert_true(LillomonTexts.WORDS[language].has("page_" + id), "%s has its page in %s" % [id, language])


func test_their_pages_come_after_the_eight_and_nobody_else_s_number_moves() -> void:
	var numbers := LillomonScreens.page_numbers()
	assert_eq([numbers[SMALL], numbers[QUEEN]], [146, 147])
	assert_eq(LillomonBestiary.pages().size(), 147)
	assert_eq([numbers["dudu"], numbers["dudurrey"], numbers["chupetoso"], numbers["piruetina"], numbers["ballenares"]], [135, 136, 137, 145, 134])
	assert_eq(LillomonBestiary.SPECIES.keys().slice(145, 147), [SMALL, QUEEN], "written after everybody before them")


func test_she_fights_with_her_rabbit_from_the_port_to_the_jousts() -> void:
	var first: Dictionary = LillomonMaps.npc("puerto", "adela")
	assert_eq(first.team[-1][0], SMALL, "the small one in her first fight")
	assert_true(LillomonMonster.new(SMALL, int(first.team[-1][1])).choose(first.team[-1][2]), "with a plan it knows at that level")
	assert_eq(LillomonGang.BACK.adela[-1][0], QUEEN, "the queen as her star after the Lillostela")
	for plan: Array in LillomonGang.BACK.adela[-1].slice(2):
		assert_true(LillomonMonster.new(QUEEN, 48).choose(plan), "with plans she knows")
	var knight: Dictionary = LillomonJousts.knight("adela")
	var hers: Array = knight.team.filter(func(member: Array) -> bool: return member[0] == QUEEN)
	assert_eq(hers.size(), 1, "and the queen rides for her at the Jousts")
	assert_true(LillomonMonster.new(QUEEN, int(hers[0][1])).choose(hers[0][2]))
	for map: String in LillomonMaps.MAPS:
		for npc: Dictionary in LillomonMaps.MAPS[map].npcs:
			if npc.get("actor", "") != "adela":
				for member: Array in npc.get("team", []):
					assert_ne(LillomonBestiary.base_of(member[0]), SMALL, "nobody else has one (%s)" % npc.id)
	assert_true(LillomonAlbum.wild().has("liebarro") and LillomonAlbum.reachable("chispin").has("praderon"), "the hare of the fields stays wild")


func test_beaten_after_the_lillostela_she_hands_over_a_small_one_once() -> void:
	assert_eq(LillomonGang.STARS.adela, SMALL)
	assert_lt(LillomonGang.star_level("adela"), int(LillomonBestiary.SPECIES[SMALL].at), "under the level it grows at, so both pages are had")
	assert_eq(LillomonGang.star_level("gabriel"), LillomonGang.STAR_LEVEL, "a star of one form comes as ever")
	assert_false(LillomonGang.star_due("adela", game.save), "not before she is beaten again")
	_talk_to("puerto", "adela")
	var said: Array = await _through()
	assert_true(LillomonGang.won(game.save, "adela"))
	assert_true(said.has(game.texts.lines("adela_estrella")[0]), "she says so in her own words")
	assert_eq(_rabbits().size(), 1)
	assert_eq(_rabbits()[0].level, LillomonGang.star_level("adela"))
	assert_true(game.save.flags.get(LillomonGang.STAR_GIVEN + "adela", false))
	assert_true(game.save.caught.has(SMALL) and not game.save.caught.has(QUEEN))
	assert_true(LillomonSave.load_from().caught.has(SMALL), "saved")
	_talk_to("puerto", "adela")
	await _through()
	assert_eq(_rabbits().size(), 1, "once")
	for language: String in ["es", "en"]:
		assert_eq(LillomonTexts.for_language(language).lines("adela_estrella").size(), 2)


func test_a_game_that_had_already_beaten_her_gets_it_at_the_next_talk() -> void:
	game.save.flags[LillomonGang.WON + "adela"] = true
	assert_true(LillomonGang.star_due("adela", game.save))
	_talk_to("puerto", "adela")
	await _through()
	assert_eq(_rabbits().size(), 1)


func test_the_bestiary_reaches_both_and_a_diploma_already_signed_is_kept() -> void:
	for starter: String in LillomonBestiary.STARTERS + LillomonBestiary.FORMER_STARTERS:
		var had := LillomonAlbum.reachable(starter)
		assert_true(had.has(SMALL) and had.has(QUEEN), "in a game begun with %s" % starter)
	var gift: Dictionary = LillomonAlbum.given()[SMALL]
	assert_eq([gift.map, gift.after, gift.beat, gift.again], ["puerto", true, true, false])
	game.save.flags.erase(LillomonSave.LEAGUE_WON)
	assert_eq(LillomonAlbum.clue(game.save, SMALL).key, "clue_given_beat_later")
	game.save.flags[LillomonSave.LEAGUE_WON] = true
	assert_eq(LillomonAlbum.clue(game.save, SMALL).key, "clue_given_beat")
	assert_eq(LillomonAlbum.clue(game.save, QUEEN).key, "clue_grown")
	game.save.meet(SMALL)
	assert_eq(LillomonAlbum.clue(game.save, QUEEN), {"key": "clue_grown_of", "map": "", "from": SMALL, "temper": ""})
	for species: String in LillomonBestiary.pages():
		if not LillomonBestiary.OLD_ONES.has(species) and LillomonBestiary.base_of(species) != SMALL:
			game.save.caught[species] = true
	game.save.flags[LillomonSave.OLD_ONES_BEATEN] = true
	game.save.flags[LillomonAlbum.DIPLOMA] = true
	assert_eq(LillomonAlbum.missing(game.save), [SMALL, QUEEN], "the diploma now asks for these two as well")
	_talk_to("granja", "tere")
	var said: Array = await _through()
	assert_true(game.save.flags.get(LillomonAlbum.DIPLOMA, false), "one signed before them stays signed")
	assert_false(said.has(game.texts.lines("tere_diploma")[0]), "and is not signed twice")
	game.screens.show_pass(game.save)
	assert_not_null(game.screens.get_child(game.screens.get_child_count() - 1).find_child("AlbumDiploma", true, false))
