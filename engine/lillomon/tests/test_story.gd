extends "res://tests/game_test.gd"
## The beta's story played through the real main scene.

## Where the story's games are kept while the tests run, so the player's own are left alone.
## One file per run: two checkouts testing at once share the user folder.

var game: Node
## Questions the helper has said yes to.
var _asked := 0


func before_each() -> void:
	super()
	_asked = 0
	game = await opened()


func test_the_tests_keep_their_games_away_from_the_player_s() -> void:
	game.save.party = [LillomonMonster.new("ciguin", 5)]
	game._keep()
	assert_true(FileAccess.file_exists(SAVE), "the game is kept in the tests' own file")
	assert_true(LillomonSave.load_from().started())
	assert_eq(LilloSettings.target(), SAVE)


## Taps through whatever is on screen until `until` says stop.
func _play(until: Callable, starter := "lagarroca", frames := 3000) -> void:
	for i in frames:
		if until.call():
			return
		if game.dialog.asking and game.dialog._index == game.dialog._lines.size() - 1:
			_asked += 1
			game.dialog.answer(0)
		elif game.dialog.visible:
			game.dialog.advance()
		elif game.screens.visible and game.screens.get_child_count() > 0 and not game.save.started():
			game.screens.starter_chosen.emit(starter)
		elif game.screens.visible and game.screens.find_child("Names", true, false) != null and not game.screens.find_child("Names", true, false).is_queued_for_deletion():
			game.screens.name_chosen.emit("Vera")
		elif game.battle_view.visible and game.battle_view.battle.must_switch and game.battle_view._overlay != null:
			var party: Array = game.battle_view.battle.party
			game.battle_view._close_overlay()
			game.battle_view._choose(LillomonBattle.SWITCH + str(party.find(LillomonBattle._first_up(party))), true)
		elif game.battle_view.visible and not game.battle_view._busy:
			game.battle_view._choose(LillomonBattle.best_choice(game.battle_view.battle.mine, game.battle_view.battle.foe))
		await get_tree().process_frame
	fail_test("the story did not get there")


func test_a_new_game_starts_at_home_with_the_letter() -> void:
	game._new_game()
	await get_tree().process_frame
	assert_true(game.screens.visible, "who are you?")
	game.screens.hero_chosen.emit("chico")
	await get_tree().process_frame
	assert_true(game.screens.visible, "normal or tough?")
	game.screens.difficulty_chosen.emit("hard")
	await get_tree().process_frame
	assert_eq(game.save.difficulty, "hard")
	assert_eq(game.world.map, "casa")
	assert_eq(game.world.hero, "chico")
	assert_true(game.world.people.has("madre"), "their mother is in the room")
	assert_eq(game.dialog._lines, game.texts.lines("mum_letter"), "she brings the letter")
	assert_false(game.save.started())
	await _play(func() -> bool: return game.dialog.visible and game.dialog._lines == game.texts.lines("intro"))
	await _play(func() -> bool: return not game.dialog.visible and not game.world.locked)
	assert_eq(game.screens.goal_line(game.save), game.texts.t("goal_tere"), "and the farm is the goal")
	game._interacted("person", "madre")
	assert_eq(game.dialog._lines, game.texts.lines("mum_go"), "she sends them off to the farm")


## At home with no lillomon, on the way out of the door.
func _leave_home(hero: String) -> void:
	game.save.hero = hero
	game.save.map = LillomonMaps.OPENING_MAP
	game.save.at = LillomonMaps.OPENING
	game._enter_world()
	game._stepped(Vector2i(4, 7))


func test_leaving_home_the_first_time_goes_to_the_farm() -> void:
	_leave_home("chica")
	await get_tree().process_frame
	assert_eq(game.world.map, "granja")
	assert_eq(game.world.player_at, LillomonMaps.FARM_ARRIVAL)
	assert_true(game.dialog.visible, "Aunt Tere speaks first")
	await _play(func() -> bool: return game.save.flags.get("rival", false) and not game.dialog.visible and not game.world.locked)
	game.world.show_map("casa", Vector2i(4, 6))
	game._people()
	assert_false(game.world.people.has("madre"), "with a lillomon, she is out in the street again")
	game._stepped(Vector2i(4, 7))
	await get_tree().process_frame
	assert_eq(game.world.map, "valleaguado", "and the door opens on the street")


func test_aunt_tere_introduces_the_lillomon_once() -> void:
	for hero: String in ["chico", "chica"]:
		game.save = LillomonSave.new()
		_leave_home(hero)
		var scenes := func() -> Array: return game.ui.get_children().filter(func(c: Node) -> bool:
			return c is LillomonWelcome and not c.is_queued_for_deletion())
		await _play(func() -> bool: return not scenes.call().is_empty())
		assert_string_contains(game.dialog._lines[0], game.texts.t("welcome_" + hero))
		for i in 3:
			await get_tree().process_frame
		assert_almost_eq(scenes.call()[0].box_top, game.dialog.box_top(), 1.0, "she stands on the box")
		await _play(func() -> bool: return scenes.call().is_empty())
		await _play(func() -> bool: return game.save.flags.get("rival", false) and not game.dialog.visible and not game.world.locked)
	game._interacted("person", "tere")
	await get_tree().process_frame
	assert_eq(game.ui.get_children().filter(func(c: Node) -> bool: return c is LillomonWelcome).size(), 0, "she does not tell it twice")


func test_a_saved_game_skips_the_opening() -> void:
	game.save.party = [LillomonMonster.new("ciguin", 5)]
	game.save.flags["rival"] = true
	game.save.map = "humedal"
	game.save.at = Vector2i(10, 2)
	game._keep()
	game.save = LillomonSave.load_from()
	game._continue()
	await get_tree().process_frame
	assert_eq(game.world.map, "humedal")
	assert_eq(game.world.player_at, Vector2i(10, 2))
	assert_false(game.dialog.visible, "no letter, no introduction")


func test_a_game_saved_before_the_common_techniques_is_told_of_them_once() -> void:
	game.save.party = [LillomonMonster.new("campanaria", 50), LillomonMonster.new("murallon", 48)]
	game.save.party[1].choose(["pedrada", "parapeto", "brio"])
	game.save.flags["rival"] = true
	game.save.map = "humedal"
	game.save.at = Vector2i(10, 2)
	game._keep()
	game.save = LillomonSave.load_from()
	assert_false(game.save.flags.has(LillomonSave.TOLD_TECHNIQUES), "a game saved before them holds no word of them")
	game._continue()
	await get_tree().process_frame
	assert_true(game.dialog.visible, "it is told on coming back")
	assert_string_contains(game.dialog._lines[0], game.texts.t("new_techniques"))
	assert_string_contains(game.dialog._lines[0], game.texts.t("new_techniques_moved"), "one of them uses its usual three, which have changed")
	assert_eq(game.save.party[1].techniques(), ["pedrada", "parapeto", "brio"], "what was picked stands")
	await _play(func() -> bool: return not game.dialog.visible and not game.world.locked)
	game.save = LillomonSave.load_from()
	assert_true(game.save.flags.get(LillomonSave.TOLD_TECHNIQUES, false), "and the game remembers")
	game._continue()
	await get_tree().process_frame
	assert_false(game.dialog.visible, "once")
	var young := LillomonSave.new()
	young.party = [LillomonMonster.new("ciguin", 5)]
	young.map = "humedal"
	young.at = Vector2i(10, 2)
	game.save = young
	game._continue()
	await get_tree().process_frame
	assert_false(game.dialog.visible, "a game whose creatures know none of them is told nothing")


func test_the_farm_cannot_be_left_without_a_lillomon() -> void:
	game.save.hero = "chica"
	game._enter_world()
	game.world.show_map("granja", Vector2i(10, 13))
	game._stepped(Vector2i(10, 13))
	await _play(func() -> bool: return not game.dialog.visible and not game.world.locked)
	assert_eq(game.world.map, "granja")
	assert_eq(game.world.player_at, Vector2i(10, 12))


func test_choosing_a_lillomon_brings_the_rival_and_a_fight_then_coslada_opens() -> void:
	game.save.hero = "chica"
	game._enter_world()
	game.world.show_map("granja", Vector2i(14, 5), "up")
	game.world.interact()
	await _play(func() -> bool: return game.battle_view.visible)
	assert_eq(game.save.lead().species, "lagarroca")
	assert_eq(LillomonElements.multiplier(game.battle_view.battle.foe.element(), "roca"), LillomonElements.STRONG,
		"the rival takes what beats yours")
	assert_true(game.world.people.has("rival"))
	assert_eq(_asked, 0, "the first fight is not asked for")
	await _play(func() -> bool: return game.save.flags.get("rival", false) and not game.dialog.visible and not game.world.locked)
	assert_false(game.world.people.has("rival"), "the rival leaves")
	assert_eq(game.save.lead().hp, game.save.lead().max_hp(), "healed after the first fight, won or lost")
	assert_true(LillomonSave.load_from().started(), "and the game is saved")
	game._stepped(Vector2i(10, 13))
	await get_tree().process_frame
	assert_eq(game.world.map, "humedal", "now the farm can be left")


func test_tall_grass_starts_a_wild_fight_that_can_be_run_from() -> void:
	game.save.party = [LillomonMonster.new("ciguin", 5)]
	game.save.flags["rival"] = true
	game._enter_world()
	game._fight(LillomonMonster.new("cangrillo", 3), true, "")
	await get_tree().process_frame
	assert_true(game.battle_view.visible)
	assert_false(game.pad.visible)
	game.battle_view._run()
	await _play(func() -> bool: return not game.battle_view.visible)
	assert_true(game.pad.visible)


func test_mum_heals() -> void:
	game.save.party = [LillomonMonster.new("ciguin", 5)]
	game.save.party[0].hp = 1
	game.save.map = "valleaguado"
	game.save.at = game.HOME[1]
	game._enter_world()
	game.world.face("up")
	game.world.interact()
	await _play(func() -> bool: return not game.dialog.visible and not game.world.locked)
	assert_eq(game.save.lead().hp, game.save.lead().max_hp())


func test_a_beaten_wild_creature_takes_a_treat_and_joins_the_team() -> void:
	game.save.party = [LillomonMonster.new("ciguin", 12)]
	game.save.flags["rival"] = true
	game._enter_world()
	var tries := 0
	while game.save.party.size() < 2 and tries < 12:
		tries += 1
		game.save.bag = {"pipas": 3}
		game.save.party[0].restore()
		var wild := LillomonMonster.new("liebarro", 2)
		wild.hp = 1
		game._fight(wild, true, "")
		await get_tree().process_frame
		for i in 3000:
			if not game.battle_view.visible:
				break
			if not game.battle_view._busy:
				var battle: LillomonBattle = game.battle_view.battle
				game.battle_view._choose(LillomonBattle.ITEM + "pipas" if battle.yielded != null else LillomonBattle.best_choice(battle.mine, battle.foe))
			await get_tree().process_frame
		await _play(func() -> bool: return not game.dialog.visible and not game.world.locked)
		var left: int = game.save.bag.pipas
		assert_true(left == 2 or (left == 3 and game.save.party.size() < 2),
			"each offer spends one treat; one that did not join may leave a treat behind (%d left)" % left)
	assert_eq(game.save.party.size(), 2)
	assert_eq(game.save.party[1].species, "liebarro")
	assert_eq(LillomonSave.load_from().party.size(), 2, "and the game is saved with it")


func _bag_row(item: String) -> Button:
	for b: Node in game.battle_view.find_children("*", "Button", true, false):
		if b is Button and b.is_visible_in_tree() and b.find_children("*", "Label", true, false).any(
				func(l: Label) -> bool: return l.text == game.texts.t("item_" + item)):
			return b
	return null


func test_the_one_who_deals_takes_a_stake_a_day_and_tells_the_result_the_next() -> void:
	game.screens.close()
	game.save.party = _strong()
	game.save.stamps = NINE.slice(0, 3)
	game.save.flags = {"rival": true, "rematch": true, "sanfer": true}
	var stake: int = game.deal_stake(3)
	game.save.money = stake + game.VET_FEE - 1
	game.today = 100
	game._enter_world()
	_talk_to("parque", "negociante")
	await _play(_free)
	assert_eq([_asked, game.save.money], [0, stake + game.VET_FEE - 1], "he takes no stake that would leave nothing for the vet")
	game.save.money = 500
	_talk_to("parque", "negociante")
	await _play(func() -> bool: return game.dialog.asking)
	var answers: Array = game.dialog._answers.get_children().map(func(b: Button) -> String: return b.text)
	assert_eq(answers, [game.texts.t("deal_sistema"), game.texts.t("deal_libros"), game.texts.t("deal_entradas"), game.texts.t("not_now")])
	assert_string_contains(str(game.dialog._lines[-1]), str(stake), "the stake is told before paying")
	game.dialog._answers.get_child(3).pressed.emit()
	await _play(_free)
	assert_eq(game.save.money, 500, "not now costs nothing")
	_talk_to("parque", "negociante")
	await _play(func() -> bool: return game.dialog.asking)
	game.dialog._answers.get_child(1).pressed.emit()
	await _play(_free)
	assert_eq(game.save.money, 500 - stake)
	_talk_to("parque", "negociante")
	await _play(_free)
	assert_eq([_asked, game.save.money], [0, 500 - stake], "one deal a day, and its result waits for the next")
	game.today = 101
	_talk_to("parque", "negociante")
	await _play(func() -> bool: return game.dialog.visible)
	assert_eq(game.dialog._lines, game.texts.lines("deal_result_libros"), "the next day he tells how it went")
	await _play(func() -> bool: return game.dialog.asking)
	assert_eq(game.save.money, 500 - stake + LillomonSave.deal_returns("libros", stake), "and pays")
	game.dialog._answers.get_child(3).pressed.emit()
	await _play(_free)
	assert_eq(LillomonSave.load_from().flags.get(LillomonSave.DEALS_MADE), 1)


func test_the_three_of_the_deals_are_held_at_meco_and_got_out_by_settling_with_three_neighbours() -> void:
	game.screens.close()
	game.save.party = _strong()
	game.save.party[0].hp = 1
	game.save.stamps = NINE.slice(0, 3)
	game.save.flags = {"rival": true, "rematch": true, "sanfer": true}
	game.save.money = 500
	for day in 3:
		game.save.deal("sistema", 30, 200 + day)
		if day < 2:
			game.save.settle_deal()
	game.today = 202
	game._enter_world()
	game.world.show_map("parque", Vector2i(38, 20), "down")
	game.save.map = "parque"
	game._announce()
	assert_true(game.world.people.has("negociante"), "the day of the last deal they are still at their table")
	assert_eq(LillomonMaps.tile("parque", game.DEAL_TABLE_AT), "9", "which stands where the game says")
	assert_string_contains(game.world.things[game.DEAL_TABLE_AT].texture.resource_path, "mesa_negocios")
	game.world.show_map("meco", Vector2i(9, 25), "up")
	game.save.map = "meco"
	game._announce()
	assert_false(game.world.people.has("negociante_meco"), "and nobody is held at Meco")
	assert_false(await game._refund_word(LillomonMaps.npc("meco", "vecina_meco")), "nor has a neighbour a ticket to speak of")
	game.today = 203
	game.world.show_map("parque", Vector2i(38, 20), "down")
	game.save.map = "parque"
	game._announce()
	assert_true(game.save.dealers_held(), "a day later they have been taken")
	for id: String in ["negociante", "socio_1", "socio_2"]:
		assert_false(game.world.people.has(id), "%s is gone from the park" % id)
	assert_string_contains(game.goal.text, game.texts.t("deal_goal"))
	var before: int = game.save.money
	game.world.interact()
	await _play(_free)
	assert_eq(str(game.save.flags[LillomonSave.DEAL_KIND]), "", "the note on the table settles the deal that waited")
	assert_eq(game.save.money, before, "which gave nothing back")
	game.world.show_map("meco", Vector2i(9, 25), "up")
	game.save.map = "meco"
	game._announce()
	for id: String in ["negociante_meco", "socio_meco_1", "socio_meco_2", "guardia_cuartelillo"]:
		assert_true(game.world.people.has(id), "%s is at the Cuartelillo" % id)
	_talk_to("meco", "guardia_cuartelillo")
	await _play(func() -> bool: return game.dialog.visible)
	assert_eq(game.dialog._lines, game.texts.lines("guardia_retenidos"), "the guard says who wants what")
	await _play(_free)
	_talk_to("meco", "vecina_meco")
	await _play(_free)
	_talk_to("meco", "jugadora_padel")
	await _play(_free)
	assert_eq(game.save.money, before - game.DEAL_REFUNDS.vecina_meco - game.DEAL_REFUNDS.jugadora_padel, "two get their money back")
	_talk_to("meco", "jubilado_meco")
	await _play(_free)
	assert_eq(game.refunds_left(game.save.flags), ["jubilado_meco"], "the third wants an apology in writing")
	_talk_to("meco", "guardia_cuartelillo")
	await _play(_free)
	assert_true(game.save.dealers_held(), "and until he has it nobody goes")
	_talk_to("meco", "negociante_meco")
	await _play(_free)
	assert_true(game.save.flags.get(game.APOLOGY_GIVEN, false), "the one who deals writes it")
	_talk_to("meco", "jubilado_meco")
	await _play(_free)
	assert_true(game.refunds_left(game.save.flags).is_empty())
	_talk_to("meco", "vecina_meco")
	await _play(func() -> bool: return game.dialog.visible)
	assert_eq(game.dialog._lines, game.texts.lines("vecina_meco"), "a neighbour settled with says her usual lines again")
	await _play(_free)
	var owned: int = game.save.party.size() + game.save.box.size()
	_talk_to("meco", "guardia_cuartelillo")
	await _play(_free)
	assert_true(game.save.flags.get(LillomonSave.DEAL_FREED, false) and not game.save.dealers_held())
	var all: Array = game.save.party + game.save.box
	assert_eq(all.size(), owned + 1)
	assert_true(all.any(func(m: LillomonMonster) -> bool: return m.species == "huchin"), "the jar is handed over")
	assert_false(game.world.people.has("negociante_meco"), "and the three leave Meco")
	assert_false(game.goal.text.contains(game.texts.t("deal_goal")))
	game.world.show_map("parque", Vector2i(38, 20), "down")
	game.save.map = "parque"
	game._announce()
	assert_true(game.world.people.has("negociante"), "back at the park")
	assert_eq(game.world.things[game.DEAL_TABLE_AT].texture.resource_path, "res://assets/objects/%s.png" % game.DEAL_STALL, "at a table that is now a lemonade stall")
	game.today = 204
	game.save.flags[LillomonBackRoom.DAY] = 204
	_talk_to("parque", "negociante")
	await _play(_free)
	assert_eq(_asked, 2, "with the back room played for the day nothing is asked at the stall: two refunds and no more")
	assert_eq(game.save.party[0].hp, game.save.party[0].max_hp(), "a glass a day heals whoever is worst off")
	assert_eq(game.save.flags.get(game.STALL_DAY), 204)
	game.save.party[1].hp = 1
	_talk_to("parque", "negociante")
	await _play(_free)
	assert_eq(game.save.party[1].hp, 1, "one a day")
	assert_eq(game.save.money, before - 80, "and no more deals")


func test_the_scout_is_shown_a_creature_a_day_and_two_rivals_trade_line_ups_through_the_player() -> void:
	game.screens.close()
	game.save.party = _strong()
	game.save.stamps = NINE.slice(0, 3)
	game.save.flags = {"rival": true, "rematch": true, "sanfer": true}
	game.save.money = 0
	game.today = 300
	game.save.map = "casco"
	game._enter_world()
	_talk_to("casco", "manu")
	await _play(_free)
	var asked := LillomonMaps.scout_request(300, 3, LillomonMaps.scouted(LillomonAtlas.known(game.save).keys()))
	var shown: bool = game.can_show(game.save.party, asked.element, asked.level)
	var pay: int = game.SCOUT_PAY[0] + game.SCOUT_PAY[1] * 3
	assert_eq(game.save.money, pay if shown else 0, "showing one that fits is paid")
	var team: int = game.save.party.size()
	game.save.party = [LillomonMonster.new(LillomonMaps.residents("casco")[0] if not LillomonMaps.residents("casco").is_empty() else "liebarro", 60)]
	game.save.flags.erase(game.SCOUT_DAY)
	game.save.flags[LillomonAtlas.SEEN + "canada"] = true
	game.save.money = 0
	for day in range(301, 301 + 12):
		game.today = day
		var wanted := LillomonMaps.scout_request(day, 3, LillomonMaps.scouted(LillomonAtlas.known(game.save).keys()))
		var fits: bool = game.can_show(game.save.party, wanted.element, wanted.level)
		var before: int = game.save.money
		_talk_to("casco", "manu")
		await _play(_free)
		assert_eq(game.save.money - before, pay if fits else 0, "day %d" % day)
		assert_eq(game.save.party.size(), 1, "and the creature stays with the player")
		_talk_to("casco", "manu")
		await _play(_free)
		assert_eq(game.save.money - before, pay if fits else 0, "once a day")
	assert_gt(int(game.save.flags.get(game.SIGNINGS, 0)), 0)
	assert_eq(int(game.save.flags.get(game.SPY, 0)), 0, "he sends nobody to spy before Vallecas is open")
	assert_gt(team, 0)
	game.save.stamps = NINE.slice(0, 8)
	game.today = 400
	_talk_to("casco", "manu")
	await _play(func() -> bool: return game.dialog.visible)
	assert_eq(game.dialog._lines, game.texts.lines("manu_espia"))
	await _play(_free)
	assert_eq(game.save.flags[game.SPY], 1)
	var money: int = game.save.money
	_talk_to("bar", "primo_fabio")
	await _play(_free)
	assert_eq([game.save.flags[game.SPY], game.save.money, _asked], [2, money, 0], "his rival hands his over and asks for the other, and starts no fight")
	game.save.flags[game.SCOUT_DAY] = 400
	_talk_to("casco", "manu")
	await _play(_free)
	assert_eq([game.save.flags[game.SPY], game.save.money], [3, money + game.SPY_PAY], "the scout pays for it and hands over his")
	_talk_to("bar", "primo_fabio")
	await _play(_free)
	assert_eq([game.save.flags[game.SPY], game.save.money], [4, money + 2 * game.SPY_PAY], "and so does his rival")
	_talk_to("casco", "manu")
	await _play(_free)
	assert_false(game.save.flags.has("matchday_1"), "the last matchday waits for the stamp of the bar")
	game.save.stamps = NINE.duplicate()
	_talk_to("casco", "manu")
	await _play(func() -> bool: return game.dialog.asking)
	var answers: Array = game.dialog._answers.get_children().map(func(b: Button) -> String: return b.text)
	assert_eq(answers, [game.texts.t("help_manu"), game.texts.t("help_fabio"), game.texts.t("not_now")])
	assert_string_contains(str(game.dialog._lines[-1]), str(game.SEASON_SIGNINGS), "what the other choice costs is told before choosing")
	game.dialog._answers.get_child(1).pressed.emit()
	await _play(_free)
	assert_eq(game.save.flags.get("matchday_1"), "primo_fabio")
	assert_true(game.save.flags.get("has_dardo", false) and not game.save.flags.get("has_silbato", false), "who is helped gives his prize")
	_talk_to("bar", "primo_fabio")
	await _play(func() -> bool: return game.dialog.visible)
	assert_eq(game.dialog._lines, game.texts.lines("fabio_gana"))
	await _play(_free)
	game.save.flags[game.SIGNINGS] = int(game.save.flags[game.SIGNINGS]) + game.SEASON_SIGNINGS
	_talk_to("casco", "manu")
	await _play(_free)
	assert_true(game.save.flags.get("has_silbato", false), "and a season later the other's comes too")
	assert_eq(LillomonSave.load_from().flags.get("matchday_2"), "manu")


## Fights the wild fight on screen to its end, offering a basket of seeds when the creature yields.
func _win_and_offer(with_dart: bool) -> void:
	game.save.bag["pipas"] = 3
	for i in 20000:
		if not game.battle_view.visible:
			break
		if not game.battle_view._busy:
			var battle: LillomonBattle = game.battle_view.battle
			if battle.yielded != null:
				var button := game.battle_view._menu.find_child("Dart", true, false) as Button
				assert_eq(button != null, battle.dart_helps(), "the dart has a button of its own while it would help")
				if with_dart and button != null:
					button.pressed.emit()
					assert_eq(battle.lucky, battle.dart, "pressing it throws it")
					await get_tree().process_frame
			game.battle_view._choose(LillomonBattle.ITEM + "pipas" if battle.yielded != null else LillomonBattle.best_choice(battle.mine, battle.foe))
		await get_tree().process_frame
	await _play(_free)


func test_the_whistle_brings_the_rare_one_once_a_day_and_the_dart_goes_with_the_first_offer() -> void:
	game.screens.close()
	game.save.party = _strong()
	game.save.flags = {"rival": true, "has_silbato": true, "has_dardo": true}
	game.today = 500
	var map := "canada"
	var grass := Vector2i(-1, -1)
	for y in LillomonMaps.size(map).y:
		for x in LillomonMaps.size(map).x:
			if grass.x < 0 and LillomonMaps.lair(map).contains(LillomonMaps.tile(map, Vector2i(x, y))):
				grass = Vector2i(x, y)
	game.save.map = map
	game._enter_world()
	game.world.show_map(map, grass)
	for i in 400:
		if game.battle_view.visible or game.dialog.visible:
			break
		game._calm = 0
		game._stepped(grass)
		await get_tree().process_frame
	assert_eq(game.dialog._lines, [game.texts.t("silbato_suena")], "the whistle says that it has acted")
	await _play(func() -> bool: return game.battle_view.visible)
	assert_eq(game.battle_view.battle.foe.species, LillomonMaps.MAPS[map].rare, "the first meeting of the day is the rare one")
	assert_eq(game.save.flags.get(game.WHISTLE_DAY), 500)
	assert_eq([game.battle_view.battle.dart, game.battle_view.battle.lucky], [game.DART_PULL, 0.0], "and the dart is there to throw, not thrown")
	await _win_and_offer(false)
	assert_false(game.save.flags.has(game.DART_DAY), "an offer without it leaves it for another")
	game.save.heal()
	var wild := LillomonMonster.new("liebarro", 2)
	wild.hp = 1
	game._fight(wild, true, "")
	await get_tree().process_frame
	await _win_and_offer(true)
	assert_eq(game.save.flags.get(game.DART_DAY), 500, "the offer it goes with spends it")
	game.save.heal()
	for i in 600:
		if game.battle_view.visible:
			break
		game._calm = 0
		game._stepped(grass)
		await get_tree().process_frame
	assert_true(game.battle_view.visible)
	assert_eq(game.battle_view.battle.dart, 0.0, "one offer a day has it")
	await _win_and_offer(false)


## True when the person `id` of `map`, spoken to about the Big Match, joined it.
func _said_yes(map: String, id: String) -> bool:
	var before: int = game.save.partners()
	_talk_to(map, id)
	await _play(_free)
	return game.save.partners() == before + 1


func test_a_lost_fight_is_remembered_as_fought() -> void:
	game.screens.close()
	game.save.party = [LillomonMonster.new("lucerna", 2)]
	game.save.flags = {"rival": true}
	game._enter_world()
	_talk_to("canada", "entrenador_1")
	await _play(func() -> bool: return game.battle_view.visible)
	await _play(_free, "lagarroca", 20000)
	assert_false(game.save.flags.has("beat_entrenador_1"))
	assert_true(game.save.flags.get(game.FOUGHT + "entrenador_1", false), "lost, and fought")
	assert_true(LillomonSave.load_from().flags.get(game.FOUGHT + "entrenador_1", false), "and saved")


func test_javi_gets_up_a_big_match_with_one_partner_from_each_zone() -> void:
	game.screens.close()
	game.save.party = [LillomonMonster.new("murallon", 60), LillomonMonster.new("acequion", 60)]
	game.save.stamps = NINE.slice(0, 5)
	game.save.flags = {"rival": true, "rematch": true, "sanfer": true, "beat_gabriel": true, "beat_bruno": true, "beat_corredor_mejorada": true}
	game.save.money = 0
	game._enter_world()
	assert_eq(game.save.big_match(), -1)
	assert_false(await game._big_match_word(LillomonMaps.npc("estacion", "gabriel")), "nobody speaks of a match nobody has asked for")
	_talk_to("alcala", "javi")
	await _play(_free)
	assert_false(game.battle_view.visible, "he asks for partners before he fights")
	assert_eq(game.save.big_match(), 0)
	assert_string_contains(game.goal.text, game.texts.t("partido_goal") % 0)
	assert_string_contains(game.goal.text, game.texts.t(game.save.goal()[0]).substr(0, 12), "under the goal of the road, which stays")
	_talk_to("estacion", "gabriel")
	await _play(func() -> bool: return game.dialog.visible)
	assert_eq(game.dialog._lines, game.texts.lines("gabriel_partido"), "a trainer beaten in a published game says yes")
	await _play(_free)
	assert_eq([game.save.flags.get("partner_coslada"), game.save.partners()], ["gabriel", 1])
	_talk_to("casco", "bruno")
	await _play(func() -> bool: return game.dialog.visible)
	assert_eq(game.dialog._lines, game.texts.lines("partido_cheer"), "another of the same zone comes to cheer")
	await _play(_free)
	assert_eq(game.save.partners(), 1)
	assert_false(await game._big_match_word(LillomonMaps.npc("casco", "bruno")), "and says it once")
	assert_false(await game._big_match_word(LillomonMaps.npc("valleaguado", "emma")), "one never fought has a fight to offer first")
	assert_false(await game._big_match_word(LillomonMaps.npc("trebol", "amaya")))
	game.save.flags[game.FOUGHT + "amaya"] = true
	assert_true(await _said_yes("trebol", "amaya"), "one fought and never beaten says yes too")
	game.save.flags.erase("partner_sanfer")
	assert_false(await game._big_match_word(LillomonMaps.npc("alcala", "jubilado_alcala")), "and most people are not asked")
	_talk_to("mejorada", "corredor_mejorada")
	await _play(_free)
	game.save.flags["partner_rivas"] = "fotografo"
	assert_eq(game.save.partners(), 3)
	_talk_to("alcala", "javi")
	await _play(_free)
	assert_eq(game.save.money, game.BIG_MATCH_LOTS[3][0], "three partners are paid for")
	assert_eq(int(game.save.bag.get("palomitas", 0)), 3)
	_talk_to("alcala", "javi")
	await _play(_free)
	assert_eq(game.save.money, game.BIG_MATCH_LOTS[3][0], "once")
	assert_eq(LillomonSave.load_from().partners(), 3, "and it is all saved")
	assert_false(game.battle_view.visible)


func test_the_big_match_is_played_at_meco_against_javi_alone_and_pays_once() -> void:
	game.screens.close()
	game.save.party = ["murallon", "acequion", "hornazo", "cardonal", "relampardal", "trasnochon"].map(func(id: String) -> LillomonMonster: return LillomonMonster.new(id, 60))
	game.save.stamps = NINE.duplicate()
	game.save.flags = {"rival": true, "rematch": true, "sanfer": true, "partido": true, "partido_paid_3": true, "partido_paid_6": true}
	for zone: String in game.BIG_MATCH_ZONES:
		game.save.flags[LillomonSave.PARTNER + zone] = game.BIG_MATCH_ZONES[zone][0]
	game.save.money = 0
	game._enter_world()
	assert_eq(game.save.partners(), LillomonSave.PARTNERS)
	assert_string_contains(game.goal.text, game.texts.t("partido_goal_ready"))
	game.world.show_map("alcala", Vector2i(35, 7), "up")
	game._mark_fights()
	assert_true(game.world.marked("javi"), "a mark hangs over him with the eight in")
	game.today = 399
	_talk_to("alcala", "javi")
	await _play(func() -> bool: return game.battle_view.visible)
	assert_eq(_asked, 1, "asked once, at his court")
	assert_eq(game.world.map, game.BIG_MATCH_COURT[0], "the match is at the courts of Meco")
	assert_true(game.world.people.has(game.BIG_MATCH.id), "where he stands")
	assert_eq(game.battle_view.trainer, "javi", "he plays it alone")
	assert_eq(game.battle_view.callers.values().filter(func(who: String) -> bool: return who == "javi").size(), 6, "he calls out all six")
	var top: int = game.battle_view.battle.foes.map(func(m: LillomonMonster) -> int: return m.level).max()
	assert_eq(top, LillomonMaps.LEADER_BASE + LillomonMaps.LEADER_STEP * 9 + int(game.BIG_MATCH.over), "four under the leader of the moment for the stamps held")
	await _play(_free, "lagarroca", 20000)
	assert_true(game.save.flags.get("beat_partidazo", false) and game.save.flags.get("has_trofeo", false) and game.save.flags.get("has_raqueta", false))
	assert_gte(game.save.money, game.BIG_MATCH_PRIZE)
	assert_false(game.world.people.has(game.BIG_MATCH.id), "he goes back to his court")
	assert_eq(game.save.big_match(), -1, "and the goal says no more of it")
	assert_eq(game.save.flags.get(game.JAVI_DAY), 399, "and the day of the match has no rematch")
	assert_eq(game.save.box.map(func(m: LillomonMonster) -> String: return m.species), ["tumbon"], "and he hands his own over, to the box of a full team")
	assert_true(LillomonSave.load_from().flags.get("has_trofeo", false), "all of it stored with the fight")
	var held: int = game.save.money
	game.today = 400
	game.save.heal()
	_talk_to("alcala", "javi")
	await _play(func() -> bool: return game.battle_view.visible)
	await _play(_free, "lagarroca", 20000)
	assert_eq([game.save.flags.get(game.JAVI_DAY), game.save.money], [400, held + game.REMATCH_PRIZE], "a rematch a day, paid")
	_talk_to("alcala", "javi")
	await _play(func() -> bool: return game.dialog.visible)
	assert_false(game.dialog.asking)
	await _play(_free)
	assert_false(game.battle_view.visible, "one a day")
	for language: String in ["es", "en"]:
		for key: String in ["partidazo", "partidazo_lost", "partidazo_won", "javi_sends", "got_trofeo", "got_raqueta", "javi_ready", "javi_go", "javi_3", "javi_6", "arturo_partido"]:
			assert_ne(LillomonTexts.for_language(language).t(key), key)
		for zone: String in game.BIG_MATCH_ZONES:
			for id: String in game.BIG_MATCH_ZONES[zone]:
				assert_false(LillomonTexts.for_language(language).lines(id + "_partido").is_empty(), "%s has a yes to give" % id)


func test_a_treat_eaten_for_nothing_is_remembered_and_said_at_the_next_offer() -> void:
	game.save.party = [LillomonMonster.new("cardillo", 20)]
	game.save.box = []
	game.save.flags = {"rival": true}
	game._enter_world()
	var said := []
	var ate := false
	for attempt in 40:
		game.save.bag = {"pipas": 3}
		game.save.party[0].restore()
		var before: int = game.save.fed("liebarro")
		var wild := LillomonMonster.new("liebarro", 2)
		wild.hp = 1
		game._fight(wild, true, "")
		await get_tree().process_frame
		assert_eq(game.battle_view.battle.fed, before, "the fight knows what its kind has eaten")
		for i in 3000:
			if not game.battle_view.visible:
				break
			var line: String = game.battle_view._message.text
			if not said.has(line):
				said.append(line)
			if not game.battle_view._busy:
				var battle: LillomonBattle = game.battle_view.battle
				game.battle_view._choose(LillomonBattle.ITEM + "pipas" if battle.yielded != null else LillomonBattle.best_choice(battle.mine, battle.foe))
			await get_tree().process_frame
		await _play(func() -> bool: return not game.dialog.visible and not game.world.locked)
		var joined: bool = game.save.party.size() + game.save.box.size() > 1
		assert_eq(game.save.fed("liebarro"), 0 if joined else before + 1, "eaten and gone is one more; joining spends them all")
		ate = ate or before > 0
		if joined:
			break
		assert_eq(LillomonSave.load_from().fed("liebarro"), before + 1, "and it is saved")
	assert_true(said.has(game.texts.t("offer_clean")), "the screen says a clean win helps")
	if ate:
		assert_true(said.has(game.texts.t("offer_fed")), "and that this kind has eaten from the player before")


func test_a_dummy_from_the_bag_brings_a_wild_creature_home_at_level_1() -> void:
	game.save.party = [LillomonMonster.new("ciguin", 12)]
	game.save.flags["rival"] = true
	game.save.bag = {LillomonItems.CHUPETE: 1, LillomonItems.PIPAS: 1}
	game._enter_world()
	game._fight(LillomonMonster.new("barbillo", 9), true, "")
	await _play(func() -> bool: return game.battle_view.visible and not game.battle_view._busy)
	game.battle_view._open_bag()
	var dummy := _bag_row(LillomonItems.CHUPETE)
	assert_not_null(dummy, "the dummy is in the fight's bag")
	assert_false(dummy.disabled, "and can be given as the fight begins")
	assert_true(_bag_row(LillomonItems.PIPAS).disabled, "the seeds wait for a beaten creature")
	dummy.pressed.emit()
	await _play(func() -> bool: return not game.battle_view.visible and not game.dialog.visible and not game.world.locked)
	assert_eq(game.save.party.size(), 2)
	assert_eq(game.save.party[1].species, "barbillo")
	assert_eq(game.save.party[1].level, 1, "it comes at level 1")
	assert_eq(game.save.party[0].level, 12, "and the team learnt nothing")
	assert_false(game.save.bag.has(LillomonItems.CHUPETE) and game.save.bag[LillomonItems.CHUPETE] > 0, "the dummy is spent")
	assert_true(game.save.caught.has("barbillo"), "it counts in the bestiary")
	assert_eq(LillomonSave.load_from().party[1].level, 1, "and the game is saved with it")


func test_the_rare_one_does_not_take_a_dummy() -> void:
	game.save.party = [LillomonMonster.new("ciguin", 12)]
	game.save.flags["rival"] = true
	game.save.bag = {LillomonItems.CHUPETE: 1}
	game._enter_world()
	game._fight(LillomonMonster.new("chivasco", 4), true, "", false, "", false, true)
	await _play(func() -> bool: return game.battle_view.visible and not game.battle_view._busy)
	game.battle_view._open_bag()
	assert_true(_bag_row(LillomonItems.CHUPETE).disabled, "the map's rare creature is won over the usual way")


func test_a_shopkeeper_opens_the_counter_and_buying_is_saved() -> void:
	game.save.party = [LillomonMonster.new("ciguin", 9)]
	game.save.flags["rival"] = true
	game.save.money = 50
	game._enter_world()
	_talk_to("casco", "tendero_casco")
	await _play(func() -> bool: return game.dialog.visible)
	await _play(func() -> bool: return game.screens.visible and not game.dialog.visible)
	assert_true(game.save.buy("pipas"))
	game.screens.shop_closed.emit()
	await _play(func() -> bool: return not game.screens.visible and not game.world.locked)
	assert_eq(LillomonSave.load_from().bag.get("pipas", 0), 1)
	assert_eq(LillomonSave.load_from().money, 50 - LillomonItems.PRICES.pipas)


func test_the_first_bag_comes_after_the_first_fight() -> void:
	game.save.hero = "chica"
	game._enter_world()
	game.world.show_map("granja", Vector2i(14, 5), "up")
	game.world.interact()
	await _play(func() -> bool: return game.save.flags.get("rival", false) and not game.dialog.visible and not game.world.locked)
	assert_eq(game.save.bag, LillomonItems.FIRST_BAG)


func _at_the_station(party: Array) -> void:
	game.save.party = party
	game.save.flags["rival"] = true
	game.save.captures = LillomonSave.CAPTURES_FOR_RIVAL
	game.save.map = "estacion"
	game.save.at = game.RIVAL_WAITS_AT + Vector2i.DOWN
	game._enter_world()


func test_after_three_captures_the_rival_waits_at_the_station_and_beating_him_opens_the_road() -> void:
	_at_the_station([LillomonMonster.new("campanaria", 40), LillomonMonster.new("hornazo", 40),
		LillomonMonster.new("acequion", 40), LillomonMonster.new("cardonal", 40)])
	assert_eq(game.world.person_at(game.RIVAL_WAITS_AT), "rival")
	assert_string_contains(game.goal.text, game.texts.t("goal_rival"))
	game._interacted("person", "rival")
	await _play(func() -> bool: return game.battle_view.visible)
	assert_eq(game.battle_view.battle.foes.size(), 2, "he brings two")
	for foe in game.battle_view.battle.foes:
		assert_lt(foe.level, 40, "under the player's best")
	await _play(func() -> bool: return not game.battle_view.visible and not game.dialog.visible and not game.world.locked)
	assert_true(game.save.flags.get("rematch", false))
	assert_eq(game.save.money, game.PRIZE_PER_LEVEL * game.RIVAL_SECOND_MOST, "he pays as any trainer does")
	assert_false(game.world.people.has("rival"), "he leaves")
	assert_string_contains(game.goal.text, game.texts.t("goal_sanfer"))
	assert_true(LillomonSave.load_from().flags.get("rematch", false), "and it is saved")


func test_losing_to_the_rival_at_the_station_sends_the_player_home_and_he_waits() -> void:
	var weak := LillomonMonster.new("cardillo", 4)
	weak.hp = 1
	_at_the_station([weak])
	# With one point of health the Cardillo still wins about one fight in forty: these dice lose it.
	game.rng.seed = 1
	game._interacted("person", "rival")
	await _play(func() -> bool: return not game.battle_view.visible and not game.dialog.visible and not game.world.locked and game.world.map == "valleaguado")
	assert_false(game.save.flags.get("rematch", false))
	assert_eq(game.save.lead().hp, game.save.lead().max_hp(), "healed at home")
	assert_true(game.save.rival_waits(), "he is still there to be beaten")


func test_the_rival_never_stands_on_the_player() -> void:
	game.save.party = [LillomonMonster.new("ciguin", 9)]
	game.save.flags["rival"] = true
	game.save.captures = LillomonSave.CAPTURES_FOR_RIVAL
	game.save.map = "estacion"
	game.save.at = game.RIVAL_WAITS_AT
	game._enter_world()
	assert_true(game.world.people.has("rival"))
	assert_ne(game.world.people["rival"].at, game.world.player_at)


func test_mum_packs_sandwiches_once_the_bag_is_given() -> void:
	game.save.party = [LillomonMonster.new("ciguin", 5)]
	game.save.flags["rival"] = true
	game.save.bag = {"bocata": 1}
	game.save.map = "valleaguado"
	game.save.at = game.HOME[1]
	game._enter_world()
	game.world.face("up")
	game.world.interact()
	await _play(func() -> bool: return not game.dialog.visible and not game.world.locked)
	assert_eq(game.save.bag.bocata, game.MUM_BOCATAS)


func test_the_mascot_waits_in_the_square_and_joins_the_player_once() -> void:
	game.save.party = [LillomonMonster.new("ciguin", 5)]
	game.save.flags["rival"] = true
	game.save.map = "valleaguado"
	game.save.at = game.MASCOT_AT + Vector2i.DOWN
	game._enter_world()
	assert_eq(game.world.person_at(game.MASCOT_AT), game.MASCOT)
	game.world.face("up")
	game.world.interact()
	await _play(func() -> bool: return not game.dialog.visible and not game.world.locked)
	assert_eq(game.save.party.size(), 2)
	assert_eq(game.save.party[1].species, "parlotin")
	assert_true(game.save.caught.has("parlotin"))
	assert_false(game.world.people.has(game.MASCOT), "it has left the square")
	assert_eq(game.save.captures, 0, "a friend is not a capture")
	game._enter_world()
	assert_false(game.world.people.has(game.MASCOT), "and it does not come back")


func _strong() -> Array:
	return [LillomonMonster.new("acequion", 40), LillomonMonster.new("murallon", 40)]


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


func test_the_road_to_san_fernando_waits_for_the_rematch() -> void:
	for from: Array in [["estacion", Vector2i(21, 10)], ["valleaguado", Vector2i(31, 6)]]:
		game.save.party = _strong()
		game.save.flags["rival"] = true
		game.save.flags.erase("rematch")
		game.save.map = from[0]
		game.save.at = from[1] + Vector2i.LEFT
		game._enter_world()
		game.world.show_map(from[0], from[1] + Vector2i.LEFT, "right")
		game._stepped(from[1])
		await _play(func() -> bool: return not game.dialog.visible and not game.world.locked)
		assert_eq([game.world.map, game.world.player_at], [from[0], from[1] + Vector2i.LEFT], "not yet from %s" % from[0])
		game.save.flags["rematch"] = true
		game._stepped(from[1])
		await _play(func() -> bool: return game.world.map == "canada" and not game.world.locked)
		assert_eq(game.world.map, "canada")


func test_the_vet_heals_at_once_and_is_where_the_player_wakes() -> void:
	game.save.party = [LillomonMonster.new("cangrillo", 5)]
	game.save.party[0].hp = 1
	game.save.flags["rival"] = true
	game.save.money = game.VET_FEE + 3
	game._enter_world()
	_talk_to("casco", "vet_casco")
	assert_eq(game.save.lead().hp, game.save.lead().max_hp(), "healed before a word is read")
	assert_eq(game.save.money, 3, "and paid for")
	await _play(func() -> bool: return not game.dialog.visible and not game.world.locked)
	assert_eq(game.save.rest_map, "casco")
	game.save.party[0].hp = 1
	_talk_to("casco", "vet_casco")
	await _play(func() -> bool: return not game.dialog.visible and not game.world.locked)
	assert_eq(game.save.lead().hp, game.save.lead().max_hp(), "without enough coins she heals all the same")
	assert_eq(game.save.money, 0)
	game.save.party[0].hp = 0
	game._wake()
	await _play(func() -> bool: return not game.dialog.visible and not game.world.locked)
	assert_eq(game.world.map, "casco")
	assert_eq(game.save.lead().hp, game.save.lead().max_hp())


func test_reading_the_board_brings_an_incident_and_the_count_goes_to_nought() -> void:
	game.save.party = [LillomonMonster.new("cangrillo", 5)]
	game._enter_world()
	game.today = 100
	game._interacted("sign", "sign_incidents")
	await get_tree().process_frame
	assert_string_contains(game.dialog._lines[0], "2")
	await _play(func() -> bool: return not game.dialog.visible and not game.world.locked)
	assert_eq(int(game.save.flags.incident_day), 100)
	game._interacted("sign", "sign_incidents")
	await get_tree().process_frame
	assert_string_contains(game.dialog._lines[0], "0")
	await _play(func() -> bool: return not game.dialog.visible and not game.world.locked)
	game.today = 101
	game._interacted("sign", "sign_incidents")
	await get_tree().process_frame
	assert_string_contains(game.dialog._lines[0], "1")
	await _play(func() -> bool: return not game.dialog.visible and not game.world.locked)
	assert_eq(int(game.save.flags.incident_day), 101, "and it starts again")


func test_a_trainer_fights_once_and_gives_something() -> void:
	game.save.party = _strong()
	game.save.flags["rival"] = true
	game._enter_world()
	_talk_to("canada", "entrenador_1")
	await _play(func() -> bool: return game.battle_view.visible)
	assert_eq(game.battle_view.battle.foes.size(), 2)
	await _play(func() -> bool: return not game.battle_view.visible and not game.dialog.visible and not game.world.locked)
	assert_true(game.save.flags.get("beat_entrenador_1", false))
	assert_eq(game.save.bag.get("bocata", 0), 1)
	assert_eq(game.save.money, game.PRIZE_PER_LEVEL * 8, "and pays for losing")
	_talk_to("canada", "entrenador_1")
	await _play(func() -> bool: return not game.dialog.visible and not game.world.locked)
	assert_false(game.battle_view.visible, "no second fight")


func test_the_leader_wants_her_apprentices_beaten_and_then_gives_the_stamp() -> void:
	game.save.party = _strong()
	game.save.flags["rival"] = true
	game.save.flags["rematch"] = true
	game._enter_world()
	_talk_to("realsitio", "hilaria")
	await _play(func() -> bool: return not game.dialog.visible and not game.world.locked)
	assert_false(game.battle_view.visible, "apprentices first")
	assert_eq(game.save.stamps, [])
	for id in ["aprendiz_1", "aprendiza_2"]:
		_talk_to("realsitio", id)
		await _play(func() -> bool: return game.battle_view.visible)
		await _play(func() -> bool: return not game.battle_view.visible and not game.dialog.visible and not game.world.locked)
	_talk_to("realsitio", "hilaria")
	await _play(func() -> bool: return game.battle_view.visible)
	game.screens.close()
	await _play(func() -> bool: return not game.battle_view.visible and not game.dialog.visible and not game.world.locked)
	assert_eq(game.save.stamps, ["pano"])
	assert_false(game.screens.visible, "the story goes on: no closing screen after the first stamp")
	_talk_to("realsitio", "hilaria")
	assert_eq(game.dialog._lines, game.texts.saying("hilaria_after", 0), "beaten, she points down the river and does not fight")
	await _play(func() -> bool: return not game.dialog.visible and not game.world.locked)
	assert_false(game.battle_view.visible)
	assert_string_contains(game.goal.text, game.texts.t("goal_mejorada"))
	assert_eq(LillomonSave.load_from().stamps, ["pano"], "and it is saved")
	game.screens.show_pass(game.save)
	await get_tree().process_frame
	assert_true(game.screens.visible)


func test_losing_to_the_leader_wakes_the_player_where_they_last_rested() -> void:
	var weak := LillomonMonster.new("cangrillo", 3)
	weak.hp = 1
	game.save.party = [weak]
	game.save.flags = {"rival": true, "rematch": true, "beat_aprendiz_1": true, "beat_aprendiza_2": true}
	game.save.rest_map = "realsitio"
	game.save.rest_at = Vector2i(20, 16)
	game._enter_world()
	_talk_to("realsitio", "hilaria")
	await _play(func() -> bool: return game.battle_view.visible)
	await _play(func() -> bool: return not game.battle_view.visible and not game.dialog.visible and not game.world.locked and game.world.player_at == Vector2i(20, 16))
	assert_eq(game.save.stamps, [])
	assert_eq(game.save.lead().hp, game.save.lead().max_hp())


func test_a_leader_s_change_bocata_and_a_drained_breath_play_on_screen() -> void:
	var mine := LillomonMonster.new("chivasco", 16)
	mine.choose(["ascua", "embestida", "pedrada"])
	game.save.party = [mine]
	game.save.flags["rival"] = true
	game.save.stamps = ["pano"]
	game._enter_world()
	var foes := [LillomonMonster.new("cardillo", 12), LillomonMonster.new("cangrillo", 12)]
	foes[1].choose(["pinza", "chorro"])
	var seen := {}
	game._fight(foes, false, "", true)
	await get_tree().process_frame
	var battle: LillomonBattle = game.battle_view.battle
	assert_true(battle.smart)
	assert_eq(battle.foe_bocatas, 1)
	for i in 6000:
		if not game.battle_view.visible:
			break
		if not game.battle_view._busy and not battle.must_switch:
			for e in battle.turn(LillomonBattle.best_choice(battle.mine, battle.foe)):
				seen[e.type + ":" + str(e.get("who", ""))] = true
				await game.battle_view.call("_on_" + e.type, e)
			if battle.over():
				await game.battle_view._finish()
		await get_tree().process_frame
	assert_true(seen.has("switch:foe"), "the leader changed creature")
	await game.battle_view._on_drain({"type": "drain", "who": "mine", "amount": 2})
	await game.battle_view._on_drain({"type": "drain", "who": "foe", "amount": 2})
	await game.battle_view._on_item({"type": "item", "who": "foe", "item": "bocata"})
	pass_test("every new event has its scene")


func test_the_phone_s_back_button_closes_the_team_screen() -> void:
	game.save.party = _strong()
	game.save.flags["rival"] = true
	game._enter_world()
	game.screens.close()
	game._open_team()
	await get_tree().process_frame
	assert_true(game.screens.visible)
	game.screens.show_summary(game.save, 0)
	game.notification(NOTIFICATION_WM_GO_BACK_REQUEST)
	assert_true(game.screens.visible, "back from a creature's page is the team")
	game.notification(NOTIFICATION_WM_GO_BACK_REQUEST)
	await _play(func() -> bool: return not game.screens.visible and not game.world.locked)
	assert_true(game.in_world, "and the game stays in the world")


func test_a_creature_grows_and_evolves_as_a_foe_falls_not_after_the_fight() -> void:
	var mine := LillomonMonster.new("chispin", 14)
	mine.xp = mine.xp_to_next() - 1
	mine.choose(["picotazo", "calambre"])
	game.save.party = [mine]
	game.save.flags["rival"] = true
	game._enter_world()
	var foes := [LillomonMonster.new("cardillo", 5), LillomonMonster.new("ciguin", 5)]
	foes[0].hp = 1
	game._fight(foes, false, "")
	await get_tree().process_frame
	var battle: LillomonBattle = game.battle_view.battle
	var grown_mid_fight := false
	for i in 3000:
		if not game.battle_view.visible or battle.over():
			break
		if not game.battle_view._busy and not battle.must_switch:
			for e in battle.turn("picotazo"):
				await game.battle_view.call("_on_" + e.type, e)
			if not battle.over() and foes[0].fainted():
				grown_mid_fight = mine.species == "chisparron" and mine.level == 15
				break
		await get_tree().process_frame
	assert_true(grown_mid_fight, "level 15 and the new form with the second foe still standing")
	assert_eq(battle.paid, [foes[0]])
	assert_eq(game.battle_view._sides["mine"].name.text, mine.name(), "and the fight box says so")


func test_a_tune_loops_at_its_end_and_not_before() -> void:
	var tune: AudioStreamWAV = load("res://assets/sounds/music_campo.wav")
	var looped := LilloAudio.looping(tune)
	assert_eq(looped.loop_mode, AudioStreamWAV.LOOP_FORWARD)
	assert_almost_eq(float(looped.loop_end) / tune.mix_rate, tune.get_length(), 0.01, "the loop is the whole tune")
	assert_gt(tune.get_length(), 60.0, "and a tune lasts over a minute")


func test_a_fight_is_laid_out_again_when_the_phone_turns() -> void:
	var window := get_tree().root
	var size := window.size
	window.size = Vector2i(720, 1440)
	await get_tree().process_frame
	game.save.keep(LillomonMonster.new("cangrillo", 14))
	var battle := LillomonBattle.new(game.save.party, [LillomonMonster.new("ciguin", 3)], true, 0, game.save.bag)
	game.battle_view.texts = game.texts
	game.battle_view.start(battle, "")
	await get_tree().process_frame
	assert_false(game.battle_view._built_wide)
	await _assert_buttons_fit("upright")
	window.size = Vector2i(1440, 720)
	await get_tree().process_frame
	await get_tree().process_frame
	assert_true(game.battle_view._built_staged, "the fight is built for the new shape")
	await _assert_buttons_fit("turned")
	window.size = Vector2i(720, 1440)
	await get_tree().process_frame
	await get_tree().process_frame
	assert_false(game.battle_view._built_staged, "and again when it turns back")
	await _assert_buttons_fit("turned back")
	window.size = size
	await get_tree().process_frame
	game.battle_view.visible = false


func test_back_from_a_new_game_goes_to_the_title_and_does_not_leave_it_half_started() -> void:
	game._new_game(1)
	await get_tree().process_frame
	assert_false(game.at_title)
	game._notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	assert_true(game.at_title, "back from the hero choice is the title, not the way out")
	var cover: Control
	for child in game.screens.get_children():
		if child is LillomonCover and not child.is_queued_for_deletion():
			cover = child
	assert_eq(cover.get_index(), game.screens._holder.get_index() - 1, "with its picture over the backdrop")
	game.screens.hero_chosen.emit("chico")
	await get_tree().process_frame
	assert_true(game.at_title, "and the start that was left does not go on")


## Every button of the fight is whole on screen and none lies on another.
func _assert_buttons_fit(when: String) -> void:
	await get_tree().process_frame
	var view := Rect2(Vector2.ZERO, game.battle_view.get_viewport_rect().size).grow(1.0)
	var seen: Array[Rect2] = []
	for button: Button in game.battle_view._menu.find_children("*", "Button", true, false):
		if button.is_queued_for_deletion() or not button.is_visible_in_tree():
			continue
		var rect := button.get_global_rect()
		assert_true(view.encloses(rect), "%s: %s is on screen (%s in %s)" % [when, button.text, rect, view])
		for other in seen:
			assert_false(rect.grow(-1.0).intersects(other), "%s: %s lies on another button" % [when, button.text])
		seen.append(rect)
	assert_gt(seen.size(), 3, "%s: the fight has its buttons" % when)


func test_a_status_card_full_of_chips_wraps_and_stays_in_its_half() -> void:
	var mine := LillomonMonster.new("cangrillo", 10)
	var foe := LillomonMonster.new("nocturcio", 11)
	for m: LillomonMonster in [mine, foe]:
		m.temperament = "trasnochador" if m == foe else "madrugador"
		m.state = "deslumbrado"
		m.state_turns = 3
		m.primed = true
		m.stages = {"attack": 6, "defence": -6, "speed": 6}
	game.save.party = [mine]
	var battle := LillomonBattle.new(game.save.party, [foe], false, 0, game.save.bag)
	game.battle_view.texts = game.texts
	game.battle_view.start(battle, "")
	await get_tree().process_frame
	await get_tree().process_frame
	var screen: Vector2 = game.battle_view.get_viewport_rect().size
	var root: MarginContainer
	for child in game.battle_view.get_children():
		if child is MarginContainer and not child.is_queued_for_deletion():
			root = child
	assert_lte(root.get_combined_minimum_size().x, 720.0, "the fight asks for no more width than the screen has")
	assert_lte(root.size.x, screen.x + 1.0)
	for who: String in ["mine", "foe"]:
		var chips: Control = game.battle_view._sides[who].chips
		assert_true(chips is HFlowContainer, "the chips wrap")
		var said: Array = chips.get_children().filter(func(c: Node) -> bool: return c is Label).map(func(l: Label) -> String: return l.text)
		assert_has(said, game.texts.t("state_deslumbrado").capitalize())
		assert_has(said, game.texts.t("primed"))
		var card: Control = chips
		while not card is PanelContainer:
			card = card.get_parent()
		assert_lte(card.size.x, screen.x / 2.0, who + ": the card keeps to its half")
		assert_true(card.clip_contents)
		assert_true(Rect2(Vector2.ZERO, screen).grow(1.0).encloses(card.get_global_rect()), who + ": and is whole on screen")
		for chip: Control in chips.get_children():
			assert_true(card.get_global_rect().grow(1.0).encloses(chip.get_global_rect()), who + ": every chip inside its card")
	for button: Button in game.battle_view._menu.find_children("*", "Button", true, false):
		assert_lte(button.get_global_rect().end.x, screen.x + 1.0, button.text + " is not pushed off the side")
	game.battle_view.visible = false


func test_a_technique_button_gone_before_its_hold_ends_logs_no_error() -> void:
	game.save.party = [LillomonMonster.new("hornazo", 30)]
	var battle := LillomonBattle.new(game.save.party, [LillomonMonster.new("ciguin", 30)], true, 0, game.save.bag)
	game.battle_view.texts = game.texts
	game.battle_view.start(battle, "")
	await get_tree().process_frame
	var view: LillomonBattleView = game.battle_view
	var button: Button = view._menu.find_children("*", "Button", true, false).filter(func(b: Button) -> bool: return b.has_meta(view.HELD) or b.gui_input.get_connections().size() > 0)[0]
	var press := InputEventMouseButton.new()
	press.button_index = MOUSE_BUTTON_LEFT
	press.pressed = true
	button.gui_input.emit(press)
	button.free()
	await get_tree().create_timer(view.HOLD + 0.1).timeout
	assert_null(view._overlay, "a button freed by the tap it got opens nothing later")


func test_a_technique_held_down_opens_its_card_and_a_tap_anywhere_on_it_attacks() -> void:
	var mine := LillomonMonster.new("hornazo", 30)
	game.save.party = [mine]
	var battle := LillomonBattle.new(game.save.party, [LillomonMonster.new("ciguin", 30)], true, 0, game.save.bag)
	game.battle_view.texts = game.texts
	game.battle_view.start(battle, "")
	await get_tree().process_frame
	var view: LillomonBattleView = game.battle_view
	var buttons: Array = view._menu.find_children("*", "Button", true, false).filter(func(b: Button) -> bool: return not b.is_queued_for_deletion())
	var picks: Array = buttons.filter(func(b: Button) -> bool: return b.text in ["1", "2", "3"])
	assert_eq(picks.map(func(b: Button) -> String: return b.text), ["1", "2", "3"], "strengths are numbered")
	assert_eq(picks.filter(func(b: Button) -> bool: return b.has_meta(view.PICKED)).map(func(b: Button) -> String: return b.text), ["3"], "and the one chosen is marked")
	for b: Button in buttons:
		if not b in picks:
			assert_gte(b.custom_minimum_size.y, float(view.ROW_WIDE if view._wide() else view.ROW), b.text + " is a whole finger tall")
	var technique: String = mine.techniques()[0]
	var button: Button = buttons.filter(func(b: Button) -> bool: return b.text == LillomonTechniques.label(technique, LillomonBattle.best_rank(mine, technique, 2), "es"))[0]
	var press := InputEventMouseButton.new()
	press.button_index = MOUSE_BUTTON_LEFT
	press.pressed = true
	var release := press.duplicate()
	release.pressed = false
	button.gui_input.emit(press)
	button.gui_input.emit(release)
	await get_tree().create_timer(view.HOLD + 0.1).timeout
	assert_null(view._overlay, "a tap opens nothing")
	button.gui_input.emit(press)
	await get_tree().create_timer(view.HOLD + 0.1).timeout
	assert_not_null(view._overlay, "held, it opens its card")
	assert_null(view._overlay.find_child("TemperKey", true, false), "the card alone")
	assert_eq(view._overlay.find_children("*", "PanelContainer", true, false).size(), 2, "the list and one card")
	button.gui_input.emit(release)
	button.pressed.emit()
	assert_false(view._busy, "letting go after a hold attacks nothing")
	view._close_overlay()
	view._open_help()
	assert_eq((view._overlay.find_child("HoldKey", true, false) as Label).text, game.texts.t("help_hold"), "the help says so")
	view._close_overlay()
	button.gui_input.emit(press)
	button.gui_input.emit(release)
	button.pressed.emit()
	assert_true(view._busy, "a tap attacks")
	await _play(func() -> bool: return not view._busy or battle.over())
	game.battle_view.visible = false


func test_the_fight_s_help_says_what_the_marks_beside_the_temperament_mean() -> void:
	game.save.party = [LillomonMonster.new("cangrillo", 6)]
	var battle := LillomonBattle.new(game.save.party, [LillomonMonster.new("ciguin", 3)], true, 0, game.save.bag)
	game.battle_view.texts = game.texts
	game.battle_view.start(battle, "")
	await get_tree().process_frame
	game.battle_view._open_help()
	var key: Control = game.battle_view._overlay.find_child("TemperKey", true, false)
	assert_not_null(key, "under the techniques")
	var said: Array = key.find_children("*", "Label", true, false).map(func(l: Label) -> String: return l.text)
	assert_eq(said, [game.texts.t("help_temper"), game.texts.t("help_temper_up"), game.texts.t("help_temper_down")])
	assert_eq(key.find_children("Arrow", "TextureRect", true, false).size(), 2, "with the two marks drawn as the chips draw them")
	for language: String in ["es", "en"]:
		game.texts.language = language
		for tip: String in LillomonTips.ORDER:
			assert_true(game.texts.t(tip).begins_with(game.texts.t("name_tere") + (" siempre dice: " if language == "es" else " always says: ")), tip + " in " + language)
		assert_false(game.texts.t("same_element").begins_with("It is"), "help lines with no dangling 'it'")
	game.texts.language = "es"
	game.battle_view._close_overlay()
	game.battle_view.visible = false


func test_a_win_that_can_teach_no_more_says_so_instead_of_giving_nothing() -> void:
	var mine := LillomonMonster.new("cangrillo", 6)
	var behind := LillomonMonster.new("ciguin", 6)
	game.save.party = [mine, behind]
	var battle := LillomonBattle.new(game.save.party, [LillomonMonster.new("ciguin", 3)], false, 0, game.save.bag)
	game.battle_view.texts = game.texts
	game.battle_view.start(battle, "")
	await get_tree().process_frame
	var before: String = game.battle_view._message.text
	await game.battle_view._pay([[mine, 0], [behind, 0]], "gains")
	assert_eq(game.battle_view._message.text, before, "nobody is told they gain nothing as a foe falls")
	await game.battle_view._pay([[mine, 0], [behind, 0]], "won")
	assert_eq(game.battle_view._message.text, game.texts.t("won_full") % mine.name(), "the win is told, and nothing after it")
	game.battle_view.visible = false


func test_a_creature_at_the_highest_level_takes_no_experience_and_keeps_none() -> void:
	var top := LillomonMonster.new("acequion", LillomonMonster.MAX_LEVEL)
	var nearly := LillomonMonster.new("ciguin", LillomonMonster.MAX_LEVEL - 1)
	var foes := LillomonMaps.champion_team(LillomonMaps.npc("luisin", "luisin"))
	game.save.party = [top, nearly]
	var battle := LillomonBattle.new(game.save.party, foes, false, 0, game.save.bag)
	nearly.xp = nearly.xp_to_next() - 100
	assert_eq(battle.room_to_grow(top), 0)
	assert_eq(battle.room_to_grow(nearly), 100, "the rest of its last level is all that is left to it")
	for share: Array in battle.rewards():
		share[0].gain(share[1])
	assert_eq([top.level, top.xp], [LillomonMonster.MAX_LEVEL, 0])
	assert_eq([nearly.level, nearly.xp], [LillomonMonster.MAX_LEVEL, 0], "it gets there with nothing left over")
	top.gain(5000)
	assert_eq(top.xp, 0, "experience given past the top is not kept for a higher one")
	var stored := top.to_dict()
	stored["xp"] = 3091
	assert_eq(LillomonMonster.from_dict(stored).xp, 0, "nor is what an older game kept")
	game.battle_view.texts = game.texts
	game.battle_view.start(battle, "")
	await get_tree().process_frame
	await game.battle_view._pay([[top, 0]], "won")
	assert_eq(game.battle_view._message.text, game.texts.t("won_top") % top.name())
	game.battle_view.visible = false


func test_a_new_technique_is_announced_and_the_page_is_named_once_it_knows_too_many() -> void:
	var mine := LillomonMonster.new("cangrillo", 6)
	mine.xp = mine.xp_to_next() - 1
	game.save.party = [mine]
	var battle := LillomonBattle.new(game.save.party, [LillomonMonster.new("ciguin", 3)], false, 0, game.save.bag)
	game.battle_view.texts = game.texts
	game.battle_view.start(battle, "")
	await get_tree().process_frame
	var said: Array[String] = []
	var listen := func() -> void:
		while mine.level < 7 or game.battle_view._busy:
			var words: String = game.battle_view._message.text
			if said.is_empty() or said[-1] != words:
				said.append(words)
			await get_tree().process_frame
	game.battle_view._busy = true
	listen.call()
	await game.battle_view._pay([[mine, 5]], "gains")
	game.battle_view._busy = false
	await get_tree().process_frame
	assert_eq(mine.level, 7)
	assert_true(said.any(func(w: String) -> bool: return w == game.texts.t("learns") % ["Cangrillo", "Chatarrazo"]), "the new technique is named: %s" % [said])
	assert_true(said.any(func(w: String) -> bool: return w == game.texts.t("learns_leaves") % ["Cangrillo", 3, "Pinza"]), "what it leaves and where to choose: %s" % [said])
	game.battle_view.visible = false


func test_a_controller_keeps_a_button_in_focus_goes_back_and_a_touch_puts_it_away() -> void:
	await wait_process_frames(2)
	var press := InputEventJoypadButton.new()
	press.button_index = JOY_BUTTON_DPAD_DOWN
	press.pressed = true
	game._input(press)
	assert_true(game.keys.active, "a controller wakes the focus")
	await wait_process_frames(2)
	var held := game.get_viewport().gui_get_focus_owner()
	assert_true(held is BaseButton and game.screens.is_ancestor_of(held), "on a button of the title")
	game.save.party = _strong()
	game.save.flags["rival"] = true
	game.screens.close()
	game._enter_world()
	await _play(func() -> bool: return not game.screens.visible)
	await wait_process_frames(2)
	assert_null(game.get_viewport().gui_get_focus_owner(), "on the map nothing holds it: A talks, it does not open the team")
	var start := InputEventJoypadButton.new()
	start.button_index = JOY_BUTTON_START
	start.pressed = true
	game._input(start)
	await wait_process_frames(2)
	assert_true(game.screens.visible, "Start opens the team")
	assert_true(game.screens.is_ancestor_of(game.get_viewport().gui_get_focus_owner()))
	var b := InputEventAction.new()
	b.action = "ui_cancel"
	b.pressed = true
	game._input(b)
	assert_true(game.keys.active)
	var key := InputEventKey.new()
	key.keycode = KEY_ESCAPE
	key.pressed = true
	game._input(key)
	await wait_process_frames(2)
	var touch := InputEventScreenTouch.new()
	touch.pressed = true
	game._input(touch)
	assert_false(game.keys.active, "a touch puts it away")
	await wait_process_frames(1)
	assert_null(game.get_viewport().gui_get_focus_owner())


func test_a_controller_s_a_talks_and_presses_and_its_b_goes_back() -> void:
	for device in [0, 1, 3]:
		for pair in [["ui_accept", JOY_BUTTON_A], ["ui_cancel", JOY_BUTTON_B]]:
			var press := InputEventJoypadButton.new()
			press.button_index = pair[1]
			press.pressed = true
			press.device = device
			assert_true(press.is_action_pressed(pair[0]), "%s from controller %d" % [pair[0], device])
	game.save.party = _strong()
	game.save.flags["rival"] = true
	game.screens.close()
	game._enter_world()
	await _play(func() -> bool: return not game.screens.visible)
	game._open_team()
	assert_true(game.screens.visible)
	var b := InputEventJoypadButton.new()
	b.button_index = JOY_BUTTON_B
	b.pressed = true
	game._input(b)
	await wait_process_frames(2)
	assert_false(game.screens.visible, "B closes the team")
	game.dialog.say("", "", ["…"])
	var a := InputEventJoypadButton.new()
	a.button_index = JOY_BUTTON_A
	a.pressed = true
	game._unhandled_input(a)
	game._unhandled_input(a)
	assert_false(game.dialog.visible, "A finishes the line and closes it")


## The button of the team screen on show that says `words`, null for none.
func _team_button_saying(words: String) -> Button:
	for b: Node in game.screens.find_children("*", "Button", true, false):
		if not b.is_queued_for_deletion() and (b as Button).text == words:
			return b
	return null


func _team_rows() -> Array:
	return game.screens.find_children("*", "Button", true, false).filter(func(b: Button) -> bool:
		return not b.is_queued_for_deletion() and b.text == "" and b.custom_minimum_size.y == 92.0)


func test_the_team_is_put_in_order_from_its_own_screen() -> void:
	game.save.party = ["cangrillo", "chispin", "ciguin"].map(func(id: String) -> LillomonMonster: return LillomonMonster.new(id, 5))
	var order := func() -> Array: return game.save.party.map(func(m: LillomonMonster) -> String: return m.species)
	game.screens.show_team(game.save)
	_team_button_saying(game.texts.t("sort")).pressed.emit()
	await get_tree().process_frame
	_team_rows()[2].pressed.emit()
	assert_eq(order.call(), ["cangrillo", "chispin", "ciguin"], "the first tap only picks one up")
	await get_tree().process_frame
	_team_rows()[0].pressed.emit()
	assert_eq(order.call(), ["ciguin", "chispin", "cangrillo"], "the second changes their places")
	assert_eq(game.save.lead().species, "ciguin")
	await get_tree().process_frame
	for i in [1, 1]:
		_team_rows()[i].pressed.emit()
		await get_tree().process_frame
	assert_eq(order.call(), ["ciguin", "chispin", "cangrillo"], "the same one twice is put down")
	for i in [1, 2]:
		_team_rows()[i].pressed.emit()
		await get_tree().process_frame
	assert_eq(order.call(), ["ciguin", "cangrillo", "chispin"])
	assert_true(_team_rows()[2].has_meta(LilloKeys.LEAD), "a controller stays where it left the creature")
	await get_tree().process_frame
	game.screens.back()
	await get_tree().process_frame
	assert_true(game.screens.visible, "the way back leaves the order, not the team")
	assert_not_null(_team_button_saying(game.texts.t("sort")))
	_team_rows()[1].pressed.emit()
	await get_tree().process_frame
	assert_not_null(_team_button_saying(game.texts.t("make_lead")), "and a tap opens a page again")
	game.save.party = [LillomonMonster.new("cangrillo", 5)]
	game.screens.show_team(game.save)
	await get_tree().process_frame
	assert_null(_team_button_saying(game.texts.t("sort")), "one alone has no order")
	game.screens.close()


func test_the_sound_switch_takes_no_press_meant_for_the_team_button() -> void:
	game.save.party = _strong()
	for what: String in ["effects", "music"]:
		game.screens.close()
		LillomonSound.switch(what, true)
		game.screens.show_team(game.save)
		_team_button_saying(game.texts.t(what + "_on")).pressed.emit()
		assert_true(LillomonSound.on(what), "the second tap on Team leaves the %s on" % what)
		await wait_seconds(0.5)
		_team_button_saying(game.texts.t(what + "_on")).pressed.emit()
		assert_false(LillomonSound.on(what), "and a press of its own turns it off")
		LillomonSound.switch(what, true)
	game.screens.close()


func test_waking_at_home_the_first_time_the_mother_tells_the_way_back() -> void:
	game.save.party = _strong()
	game.save.flags["rival"] = true
	game.screens.close()
	game.save.map = "humedal"
	game.save.at = Vector2i(10, 3)
	game._enter_world()
	for time in 2:
		for m in game.save.party:
			m.hp = 0
		var said := []
		game._wake()
		for i in 2000:
			if game.dialog.visible and not said.has(game.dialog._text.text):
				said.append(game.dialog._text.text)
			game.dialog.advance()
			await get_tree().process_frame
			if game.world.map == "valleaguado" and _free.call() and not said.is_empty():
				break
		assert_eq(said.has(game.texts.lines("mum_way")[0]), time == 0, "told once")


func test_the_street_east_of_meco_sends_back_until_the_lillostela_and_then_leads_on() -> void:
	game.save.party = _strong()
	game.save.flags["rival"] = true
	game.save.flags["rematch"] = true
	game.save.stamps = ["pano", "chatarra", "maqueta", "cantil", "claustro", "yeso", "hogaza", "carrizo", "barrio"]
	game.save.flags[LillomonAtlas.SEEN + "luisin"] = true
	game.screens.close()
	var way := Vector2i(29, 13)
	game.save.map = "meco"
	game.save.at = way + Vector2i.LEFT
	game._enter_world()
	await _play(func() -> bool: return not game.screens.visible)
	game.world.show_map("meco", way + Vector2i.LEFT, "right")
	game._stepped(way)
	await _play(func() -> bool: return game.dialog.visible)
	assert_eq(game.dialog._lines, [game.texts.t("road_needs_camino")], "the shut way says why")
	await _play(_free)
	assert_eq([game.world.map, game.world.player_at], ["meco", way + Vector2i.LEFT], "and sends the player back")
	game.save.flags[LillomonSave.LEAGUE_WON] = true
	assert_eq(game.save.goal()[0], "goal_villanueva", "with the Lillostela the goal names the town past it")
	game.world.show_map("meco", way + Vector2i.LEFT, "right")
	game._stepped(way)
	await _play(func() -> bool: return game.world.map == "tractores" and _free())
	assert_eq(game.world.map, "tractores", "and the way leads on")
	for hop: Array in [["tractores", Vector2i(23, 0), "villanueva"], ["villanueva", Vector2i(33, 9), "alovera"]]:
		var door := LillomonMaps.exit_at(hop[0], hop[1])
		game.world.show_map(hop[0], hop[1] + (Vector2i.DOWN if hop[1].y == 0 else Vector2i.LEFT), "up" if hop[1].y == 0 else "right")
		game._stepped(hop[1])
		await _play(func() -> bool: return game.world.map == hop[2] and _free())
		assert_eq([game.world.map, game.world.player_at], [hop[2], Vector2i(door.land[0], door.land[1])], "%s leads to %s" % [hop[0], hop[2]])
	assert_true(game.save.flags.get(LillomonAtlas.SEEN + "villanueva", false), "walking into Villanueva is kept")
	assert_false(game.save.goal()[0] in ["goal_villanueva", "goal_alovera"], "and the goal moves on past both towns")


func test_the_road_toward_mejorada_opens_with_the_first_stamp() -> void:
	game.save.party = _strong()
	game.save.flags["rival"] = true
	game.screens.close()
	var way := Vector2i(11, 18)
	game.save.map = "realsitio"
	game.save.at = way + Vector2i.UP
	game._enter_world()
	await _play(func() -> bool: return not game.screens.visible)
	game.world.show_map("realsitio", way + Vector2i.UP, "down")
	assert_false(LillomonMaps.exit_open(LillomonMaps.exit_at("realsitio", way), game.save.stamps))
	game._stepped(way)
	await _play(_free)
	assert_eq(game.world.map, "realsitio", "without the stamp the road sends the player back")
	assert_eq(game.world.player_at, way + Vector2i.UP)
	game.save.stamps.append("pano")
	game.world.show_map("realsitio", way + Vector2i.UP, "down")
	game._stepped(way)
	await _play(func() -> bool: return game.world.map == "vega" and _free())
	assert_eq(game.world.map, "vega", "and with it the road goes on")


func test_a_thing_found_goes_in_the_bag_once_and_is_gone_for_good() -> void:
	game.save.party = _strong()
	game.save.flags["rival"] = true
	game.screens.close()
	var find: Dictionary = LillomonMaps.finds("puerto")[0]
	var at := Vector2i(find.at[0], find.at[1])
	var beside := at + Vector2i.LEFT
	game.save.map = "puerto"
	game.save.at = beside
	game._enter_world()
	await _play(func() -> bool: return not game.screens.visible)
	game.world.show_map("puerto", beside, "right")
	game._announce()
	assert_eq(game.world.person_at(at), find.id, "it lies there, in the way")
	var had := int(game.save.bag.get(find.item, 0))
	game.world.interact()
	await _play(_free)
	assert_eq(int(game.save.bag.get(find.item, 0)), had + 1)
	assert_true(game.save.flags.get(LillomonMaps.FOUND + find.id, false))
	assert_eq(game.world.person_at(at), "", "taken, the ground is clear")
	assert_true(LillomonSave.load_from().flags.get(LillomonMaps.FOUND + find.id, false), "and the save knows")
	game.world.show_map("puerto", beside, "right")
	game._announce()
	assert_eq(game.world.person_at(at), "", "coming back, it is not there again")


func test_the_goal_s_two_lines_are_whole_at_home_on_near_square_screens() -> void:
	# 960x720, and 1240x1080 in the units of the 720 base.
	for size: Vector2i in [Vector2i(960, 720), Vector2i(827, 720), Vector2i(1560, 720), Vector2i(720, 1560)]:
		for language: String in ["es", "en"]:
			var port := screen_of(size)
			var there: Node = await opened(language, port)
			there.today = 100
			there.save.party = _strong()
			there.save.stamps = ["pano"]
			there.save.flags = {"rival": true, "beat_hilaria": true, "beat_chatarrero": true}
			there.save.map = "casa"
			there.save.at = Vector2i(4, 6)
			there.screens.close()
			there._enter_world()
			await wait_process_frames(3)
			assert_string_contains(there.goal.text, "\n")
			var pill: Rect2 = (there.goal.get_node("Pill") as Panel).get_global_rect()
			assert_true(Rect2(Vector2.ZERO, size).encloses(pill), "%s at %s: whole on screen, %s" % [language, size, pill])
			assert_false(pill.intersects(there.minimap.get_global_rect()), "%s at %s: off the small map" % [language, size])
			for control: Rect2 in [there.team_button.get_global_rect(), Rect2(there.pad.pad_centre(), Vector2.ZERO).grow(LillomonPad.RADIUS)]:
				assert_false(pill.intersects(control), "%s at %s: off the controls" % [language, size])
			var ends: float = there.goal.global_position.y + there.goal.get_line_count() * there.goal.get_line_height()
			assert_lte(ends, pill.end.y + 1.0, "%s at %s: every line in its pill" % [language, size])


func test_the_goal_is_written_beside_or_under_a_room_that_reaches_the_top_of_the_screen() -> void:
	var line := Rect2(500, 32, 420, 40)
	var high := func(wide: float) -> float: return 40.0 if wide >= 420.0 else 80.0
	var beside: Rect2 = game.goal_seat(Vector2(1560, 720), Rect2(396, 40, 768, 640), line, 400.0, high)
	assert_eq(beside.position.y, line.position.y, "as far down the screen as anywhere")
	assert_lte(beside.end.x, 396.0, "in the band beside the room")
	var under: Rect2 = game.goal_seat(Vector2(960, 1200), Rect2(96, 40, 768, 512), line, 900.0, high)
	assert_gte(under.position.y, 552.0, "under the room when the band is too thin")
	assert_false(game.goal_seat(Vector2(960, 720), Rect2(96, 40, 768, 640), line, 400.0, high).has_area(), "and it stays when nothing has room for it")
	assert_false(game.goal_seat(Vector2(720, 1560), Rect2(-24, 524, 768, 512), line, 1240.0, high).has_area(), "a room that starts lower leaves it alone")
	assert_false(game.goal_seat(Vector2(1560, 720), Rect2(), line, 400.0, high).has_area(), "and so does the open air")
	game.save.party = _strong()
	game.screens.close()
	game._enter_world()
	assert_false(game.goal.top_level, "on the map it is laid out with the top of the screen")


func test_b_held_on_the_map_runs_and_the_touch_switch_stays_on() -> void:
	game.save.party = _strong()
	game.save.flags["rival"] = true
	game.screens.close()
	game._enter_world()
	await _play(func() -> bool: return not game.screens.visible)
	assert_true(game.pad.run and game.world.running, "a game nobody has set runs")
	game.pad.run = false
	game.pad.run_switched.emit(false)
	var walking: float = game.world.step_seconds()
	var b := InputEventJoypadButton.new()
	b.button_index = JOY_BUTTON_B
	b.pressed = true
	game._input(b)
	assert_true(game.world.running)
	assert_lt(game.world.step_seconds(), walking * 0.7, "a running step is well under a walking one")
	assert_true(game.in_world and not game.screens.visible, "and B on the map no longer leaves it")
	b.pressed = false
	game._input(b)
	assert_false(game.world.running, "let go, the player walks")
	assert_false(LilloSettings.read("run", true), "the switch turned off is kept")
	game.pad.run = true
	game.pad.run_switched.emit(true)
	assert_true(game.world.running, "the switch on the screen needs no holding")
	assert_true(LilloSettings.read("run", false), "and is kept")
	game._open_team()
	b.pressed = true
	game._input(b)
	assert_false(game._run_held, "with a screen open B is still the way back")
	game.pad.run = false
	game.pad.run_switched.emit(false)
	assert_false(game.world.running)


func test_inside_a_building_the_player_walks_even_with_the_run_switch_on() -> void:
	game.save.party = _strong()
	game.save.flags["rival"] = true
	game.screens.close()
	game._enter_world()
	await _play(func() -> bool: return not game.screens.visible)
	game.pad.run = true
	game.pad.run_switched.emit(true)
	var outside: float = game.world.step_seconds()
	for map in ["casa", "luisin", "catedral"]:
		assert_true(LillomonMaps.indoors(map), "%s is inside a building" % map)
		game.world.show_map(map, Vector2i(4, 4))
		assert_true(game.world.running, "the switch stays on")
		assert_almost_eq(game.world.step_seconds(), LillomonWorld.STEP_SECONDS, 0.0001, "in %s a step is a walking one" % map)
		assert_gt(game.world.step_seconds(), outside * 1.5, "well over a running one")
	for map in ["granja", "casco", "vega"]:
		assert_false(LillomonMaps.indoors(map), "%s is out in the open" % map)
	game.world.show_map("casco", Vector2i(4, 4))
	assert_almost_eq(game.world.step_seconds(), outside, 0.0001, "out in the open the player runs again")

## Taps through somebody's lines until their question waits for its answer.
func _until_asked() -> void:
	for i in 3000:
		if game.dialog._answers.visible:
			return
		game.dialog.advance()
		await get_tree().process_frame
	fail_test("nobody asked")


## True while a signature's wave is over the fight.
func _sweeping() -> bool:
	return LillomonEffects._onto(game.battle_view)[0].get_children().any(func(c: Node) -> bool:
		return c is LillomonEffects.Sweep and not c.is_queued_for_deletion())


func test_a_foe_that_acts_and_falls_in_the_same_turn_is_named_itself_not_the_next_one() -> void:
	var mine := LillomonMonster.new("cangrillo", 6)
	var first := LillomonMonster.new("liebarro", 8)
	first.hp = 1
	game.save.party = [mine]
	var battle := LillomonBattle.new(game.save.party, [first, LillomonMonster.new("madejo", 8)], false, 0, game.save.bag)
	battle.foe_bocatas = 0
	var view: LillomonBattleView = game.battle_view
	view.texts = game.texts
	view.start(battle, "")
	await get_tree().process_frame
	var told: Array = []
	var chips_early := false
	view._choose("pinza")
	var next_line: String = game.texts.t("foe_next") % "Madejo"
	for i in 3000:
		if told.is_empty() or told[-1] != view._message.text:
			told.append(view._message.text)
		if not told.has(next_line) and view._sides.foe.name.text != "Liebarro":
			chips_early = true
		if not told.has(next_line) and view._monster("foe") != first:
			chips_early = true
		if not view._busy:
			break
		await get_tree().process_frame
	assert_eq(battle.foe.species, "madejo", "the first fell and the second is in")
	var went: String = game.texts.t("used").split("%s")[1]
	var acted: Array = told.filter(func(line: String) -> bool: return line.contains("Liebarro" + went))
	assert_eq(acted.size(), 1, "Liebarro acted before it fell, under its own name: %s" % [told])
	assert_true(told.has(next_line), "then Madejo comes out")
	for line: String in told.slice(0, told.find(next_line)):
		assert_false(line.contains("Madejo"), "nothing names Madejo before it is out: " + line)
	assert_false(chips_early, "and its card waits for it")
	view.visible = false


func test_a_panel_too_tall_for_the_screen_scrolls_at_its_own_size() -> void:
	game.save.party = [LillomonMonster.new("hornazo", 40)]
	game.screens.show_techniques(game.save, 0)
	for i in 8:
		await get_tree().process_frame
	var sheet: Control = game.screens._sheet
	assert_eq(sheet.scale, Vector2.ONE, "nine techniques are not made smaller")
	assert_true(sheet.has_meta(game.screens.SCROLLED), "they scroll")
	var screen := Rect2(Vector2.ZERO, game.screens.get_viewport_rect().size).grow(1.0)
	var done: Array = sheet.find_children("*", "Button", true, false).filter(func(b: Button) -> bool: return b.text == game.texts.t("pick_done"))
	assert_eq(done.size(), 1)
	assert_true(screen.encloses(done[0].get_global_rect()), "with the way out under the list, on screen")
	var scroll: ScrollContainer = sheet.get_meta(game.screens.SCROLLED)
	var rows: Array = scroll.find_children("*", "Button", true, false)
	assert_eq(rows.size(), game.save.party[0].learnt().size())
	var tall: float = rows[0].custom_minimum_size.y
	for row: Button in rows:
		assert_eq(row.custom_minimum_size.y, tall, "every row as tall as the next")
	game.screens.close()


func test_the_team_and_creature_pages_say_what_a_new_player_looks_for() -> void:
	var mine := LillomonMonster.new("cangrillo", 9)
	mine.aliento = 7
	game.save.party = [mine, LillomonMonster.new("chispin", 5)]
	game.screens.show_team(game.save)
	await get_tree().process_frame
	await get_tree().process_frame
	var labels: Array = game.screens.find_children("*", "Label", true, false).map(func(l: Label) -> String: return l.text)
	assert_has(labels, game.texts.t("saves_itself"))
	var back: Array = game.screens.find_children("*", "Button", true, false).filter(func(b: Button) -> bool: return b.text == game.texts.t("back"))
	var bag: Array = game.screens.find_children("*", "Button", true, false).filter(func(b: Button) -> bool: return b.text == game.texts.t("bag"))
	assert_gt(back[0].size.x, bag[0].size.x * 1.8, "the way back runs the whole width")
	game.screens.show_summary(game.save, 0)
	await get_tree().process_frame
	labels = game.screens.find_children("*", "Label", true, false).map(func(l: Label) -> String: return l.text)
	assert_has(labels, game.texts.t("stat_name_breath"))
	assert_has(labels, "7/%d" % mine.max_aliento(), "breath as it stands, out of its top")
	assert_has(labels, game.texts.t("leads"), "the one in front says so")
	assert_false(game.screens.find_children("*", "Button", true, false).any(func(b: Button) -> bool: return b.disabled), "with no dead button")
	game.screens.show_box(game.save)
	await get_tree().process_frame
	for arrow: Button in game.screens.find_children("*", "Button", true, false).filter(func(b: Button) -> bool: return b.text in ["<", ">"]):
		assert_gte(arrow.custom_minimum_size.x, 96.0, "a whole finger across")
	game.screens.close()
	assert_not_null(game.goal.get_node_or_null("Pill"), "the goal line has its backing")


func test_fight_lines_read_as_somebody_would_say_them_in_both_languages() -> void:
	var raised := {"stat": "", "who": "Cangrillo"}
	game.texts.language = "en"
	raised.stat = game.texts.t("stat_attack")
	assert_eq(game.texts.t("stage_up").format(raised), "Cangrillo's attack rises!")
	assert_eq(game.texts.t("maxed_down").format(raised), "Cangrillo's attack cannot fall any further.")
	assert_eq(game.texts.t("used") % ["Cangrillo", "Pinch"], "Cangrillo uses Pinch!")
	assert_eq(game.texts.t("used_item") % [game.texts.t("item_a_bocata"), "Cangrillo"], "You give the sandwich to Cangrillo.")
	game.texts.language = "es"
	raised.stat = game.texts.t("stat_attack")
	assert_eq(game.texts.t("stage_up").format(raised), "¡El ataque de Cangrillo sube!")
	assert_eq(game.texts.t("used_item") % [game.texts.t("item_a_bocata"), "Cangrillo"], "Le das un bocata a Cangrillo.")
	assert_eq(game.texts.t("use_on") % game.texts.t("item_a_tortilla"), "¿A quién le das un pincho de tortilla?")
	assert_eq(game.texts.t("throw") % game.texts.t("item_a_pipas"), "Le ofreces una bolsa de pipas…")
	for language: String in ["es", "en"]:
		game.texts.language = language
		for item: String in LillomonItems.ORDER:
			assert_ne(game.texts.t("item_a_" + item), "item_a_" + item, item + " has its article in " + language)
		for line: String in game.texts.lines("luisin"):
			assert_lt(line.length(), 190, "none of Luisín's first lines fills the box")
	game.texts.language = "es"


func test_an_attack_s_arc_stays_under_the_status_boxes_when_told_a_ceiling() -> void:
	var free := LillomonEffects.strike(game.battle_view, "agua", Vector2(100, 400), Vector2(600, 380))
	var kept := LillomonEffects.strike(game.battle_view, "agua", Vector2(100, 400), Vector2(600, 380), 160.0, 340.0)
	assert_lt(free._along(0.5, 110.0).y, kept._along(0.5, 110.0).y, "a ceiling lowers the top of the arc")
	for at: float in [0.0, 0.25, 0.5, 0.75, 1.0]:
		assert_gte(kept._along(at, 110.0).y * LillomonEffects.SIZE, 340.0 - 0.01, "and nothing rises over it")
	assert_eq(kept._along(0.0, 110.0), kept.from, "from the same start")
	assert_eq(game.battle_view.arc_ceiling(), -INF, "upright there is room: no ceiling")
	free.free()
	kept.free()


func test_only_a_signature_sends_its_wave_across_the_fight_and_a_hurried_one_only_flashes() -> void:
	for case: Array in [["hornada", 0.06, true], ["ascua", 0.06, false], ["hornada", 0.01, false]]:
		var mine := LillomonMonster.new("hornazo", 40)
		mine.choose([case[0]])
		game.save.party = [mine]
		var battle := LillomonBattle.new(game.save.party, [LillomonMonster.new("lagarrisco", 60)], false, 0, game.save.bag)
		game.battle_view.texts = game.texts
		game.battle_view.pause = case[1]
		game.battle_view.start(battle, "")
		await get_tree().process_frame
		var seen := false
		var carried: Texture2D
		game.battle_view._choose(LillomonBattle.at(case[0], 2))
		for i in 600:
			seen = seen or _sweeping()
			for wave in LillomonEffects._onto(game.battle_view)[0].get_children():
				if wave is LillomonEffects.Sweep:
					carried = wave.portrait
			if not game.battle_view._busy:
				break
			await get_tree().process_frame
		assert_eq(seen, case[2], "%s at pause %s" % [case[0], case[1]])
		if case[2]:
			assert_eq(carried, LillomonBattleView.face("hornazo"), "with the creature's front picture in it")
		assert_false(_sweeping(), "and it is gone once the turn is over")
		game.battle_view.visible = false
	game.battle_view.pause = 0.01


func test_growing_into_a_last_form_is_told_with_its_own_technique_and_a_new_rank_with_its_names() -> void:
	var mine := LillomonMonster.new("pinzarro", 33)
	mine.choose(["pinza", "chorro", "guardia"])
	mine.xp = mine.xp_to_next() - 1
	var young := LillomonMonster.new("liebarro", 7)
	young.xp = young.xp_to_next() - 1
	game.save.party = [mine, young]
	var battle := LillomonBattle.new(game.save.party, [LillomonMonster.new("ciguin", 3)], false, 0, game.save.bag)
	game.battle_view.texts = game.texts
	game.battle_view.start(battle, "")
	await get_tree().process_frame
	var said: Array[String] = []
	var listen := func() -> void:
		while young.level < 8 or game.battle_view._busy:
			var words: String = game.battle_view._message.text
			if said.is_empty() or said[-1] != words:
				said.append(words)
			await get_tree().process_frame
	game.battle_view._busy = true
	listen.call()
	await game.battle_view._pay([[mine, 5], [young, 5]], "gains")
	game.battle_view._busy = false
	await get_tree().process_frame
	assert_eq(mine.species, "acequion")
	assert_true(said.any(func(w: String) -> bool: return w == game.texts.t("learns_signature") % ["Acequión", "Crecida"]), "its own technique is named: %s" % [said])
	assert_eq(mine.techniques(), ["pinza", "chorro", "guardia"], "and what was chosen for it stays")
	var names := ", ".join(young.techniques().filter(LillomonTechniques.hits).map(func(t: String) -> String: return LillomonTechniques.label(t, 1, "es")))
	assert_true(said.any(func(w: String) -> bool: return w == game.texts.t("learns_rank") % [young.name(), names]), "the new rank's names: %s" % [said])
	game.battle_view.visible = false


func _free() -> bool:
	return not game.battle_view.visible and not game.dialog.visible and not game.world.locked


func test_a_trainer_asks_first_and_a_no_leaves_them_to_be_asked_again() -> void:
	game.save.party = _strong()
	game.save.flags["rival"] = true
	game._enter_world()
	_talk_to("canada", "entrenador_1")
	await _until_asked()
	assert_true(game.dialog.asking)
	assert_eq(game.dialog._text.text, game.texts.t("ask_fight"))
	var answers: Array = game.dialog._answers.get_children().map(func(b: Button) -> String: return b.text)
	assert_eq(answers, [game.texts.t("yes"), game.texts.t("not_now")])
	game.dialog.advance()
	assert_true(game.dialog.asking, "a tap on the text answers nothing")
	game.dialog._answers.get_child(1).pressed.emit()
	assert_true(game.dialog.visible, "the trainer says a line about it")
	await _play(_free)
	assert_eq(_asked, 0)
	assert_false(game.save.flags.has("beat_entrenador_1"), "a no sets nothing")
	assert_eq(game.save.money, 0)
	_talk_to("canada", "entrenador_1")
	await _play(func() -> bool: return game.battle_view.visible)
	assert_eq(_asked, 1, "asked again, and a yes is the fight")


func test_the_champion_gives_a_different_tip_each_time_and_offers_a_fight_to_whoever_insists() -> void:
	game.save.party = _strong()
	game.save.flags["rival"] = true
	game._enter_world()
	var tips: int = game.texts.count("luisin")
	assert_gte(tips, 3)
	var said: Array = []
	for i in 2:
		_talk_to("luisin", "luisin")
		await get_tree().process_frame
		assert_true(game.dialog.visible)
		said.append(game.dialog._lines)
		await _play(_free)
	assert_ne(said[0], said[1], "a different tip the second time")
	assert_eq(said[0], game.texts.lines("luisin"))
	assert_eq(_asked, 0, "no fight is asked for yet")
	_talk_to("luisin", "luisin")
	await _until_asked()
	assert_eq(game.dialog._text.text, game.texts.t("ask_fight"), "the third time in a row he offers one")
	game.dialog._answers.get_child(1).pressed.emit()
	await _play(_free)
	assert_eq(game.save.money, 0, "a no costs nothing")
	assert_eq(int(game.save.flags.champion_tips), 2)
	for i in tips - 2:
		_talk_to("luisin", "luisin")
		await _play(_free)
		game._insisted = 0
	assert_eq(int(game.save.flags.champion_tips), tips, "every tip heard")
	_talk_to("luisin", "luisin")
	await get_tree().process_frame
	assert_eq(game.dialog._lines, game.texts.lines("luisin"), "the tips come round again")
	await _play(_free)
	_talk_to("luisin", "luisin")
	await _until_asked()
	assert_true(game.dialog.asking, "with every tip heard, the second time in a row is enough")
	game.dialog._answers.get_child(1).pressed.emit()
	await _play(_free)
	for lang: String in ["es", "en"]:
		for key: String in ["luisin", "luisin_2", "luisin_3", "luisin_4", "luisin_offer", "luisin_again", "luisin_no", "luisin_won", "luisin_lost"]:
			assert_true(LillomonTexts.WORDS[lang].has(key), "%s in %s" % [key, lang])


func test_losing_to_the_champion_costs_nothing_and_leaves_the_player_on_their_feet_in_his_room() -> void:
	game.save.party = [LillomonMonster.new("cangrillo", 8), LillomonMonster.new("liebarro", 7)]
	game.save.flags["rival"] = true
	game.save.money = 120
	game.save.difficulty = "easy"
	game.save.rest("casco", Vector2i(22, 5))
	game._enter_world()
	game._insisted = game.CHAMPION_INSISTS
	_talk_to("luisin", "luisin")
	var seen := {"smart": false, "levels": []}
	await _play(func() -> bool:
		if game.battle_view.visible and game.battle_view.battle != null:
			seen.smart = game.battle_view.battle.smart and bool(game.battle_view.battle.rules.counter)
			seen.levels = game.battle_view.battle.foes.map(func(m: LillomonMonster) -> int: return m.level)
		return seen.levels.size() > 0 and _free(), "lagarroca", 20000)
	assert_eq(_asked, 1)
	assert_eq(seen.levels, [60, 60, 60, 60, 60, 60], "his six at level 60")
	assert_true(seen.smart, "he plays as on hard whatever the difficulty")
	assert_false(game.save.beat_champion())
	assert_eq(game.world.map, "luisin", "the player wakes nowhere else")
	assert_false(game.save.worn_out(), "healed by him")
	for m: LillomonMonster in game.save.party:
		assert_eq(m.hp, m.max_hp(), m.species)
	assert_eq(game.save.money, 120, "not a coin lost")
	assert_eq(game.save.rest_map, "casco", "and the last rest is where it was")
	assert_true(_free())
	assert_true(LillomonMaps.can_step("luisin", game.world.player_at, game.world.player_at + Vector2i.DOWN), "free to walk away")
	game._insisted = game.CHAMPION_INSISTS
	_talk_to("luisin", "luisin")
	await _until_asked()
	assert_true(game.dialog.asking, "and he can be asked again")
	game.dialog._answers.get_child(1).pressed.emit()
	await _play(_free)


func test_beating_the_champion_sets_a_flag_pays_once_and_he_fights_again() -> void:
	game.save.flags["rival"] = true
	game._enter_world()
	var levels := [0, 0]
	game.save.played = 4000.0
	for round in 2:
		game.save.party = [LillomonMonster.new("acequion", 50), LillomonMonster.new("murallon", 50), LillomonMonster.new("cardonal", 50)]
		if round == 1:
			game.save.party.reverse()
			assert_string_contains(str(game.texts.t("luisin_record")), "%s")
		game._insisted = game.CHAMPION_INSISTS
		_talk_to("luisin", "luisin")
		var fought := [false]
		await _play(func() -> bool:
			if game.battle_view.visible and game.battle_view.battle != null:
				fought[0] = true
				levels[round] = game.battle_view.battle.foes[0].level
				for foe: LillomonMonster in game.battle_view.battle.foes:
					foe.hp = mini(foe.hp, 1)
			return fought[0] and _free(), "lagarroca", 20000)
		assert_true(game.save.flags.get("beat_luisin", false), "the flag of having beaten him")
		assert_eq(game.save.money, game.prize_of(LillomonMaps.champion_team(LillomonMaps.npc("luisin", "luisin"))), "the prize is paid the first time only")
		assert_eq(game.world.map, "luisin")
		assert_true(game.world.scarf, "and the hero walks out in the champion's scarf")
		assert_eq(game.world.player.texture.resource_path, "res://assets/actors/chica_bufanda.png")
		assert_eq(levels[round], LillomonMaps.CHAMPION_LEVEL, "he is as strong the second time as the first")
		assert_true(game.save.stamps.is_empty(), "no stamp comes of it")
		assert_eq(game.save.champion_record.team, [["acequion", 50], ["murallon", 50], ["cardonal", 50]], "the team of the first win is on record, in its order")
		assert_between(int(game.save.champion_record.seconds), 4000, 4100, "with the time played by then")
		assert_false(game.save.won_league(), "and the Last Stage is not won at his house")
	assert_eq(_asked, 2, "he was fought twice")


func test_the_champion_s_stamp_is_for_winning_the_league_and_apart_from_the_leaders() -> void:
	game.save.party = _strong()
	game.save.stamps = ["pano"]
	game.save.flags[LillomonSave.CHAMPION_BEATEN] = true
	game.screens.show_pass(game.save)
	await get_tree().process_frame
	assert_null(game.screens.find_child("ChampionStamp", true, false), "beating him at home does not give it")
	game.save.flags[LillomonSave.LEAGUE_WON] = true
	game.screens.show_pass(game.save)
	await get_tree().process_frame
	var apart: Node = game.screens.find_child("ChampionStamp", true, false)
	assert_not_null(apart, "winning the Last Stage puts it on the pass")
	var words: Array = game.screens.find_children("", "Label", true, false).map(func(l: Label) -> String: return l.text)
	assert_has(words, game.texts.t("stamp_campeon"))
	assert_has(words, game.texts.t("pass_count") % [1, 9], "and the leaders' stamps are counted without it")
	assert_false(apart.get_parent() is GridContainer, "it has no box among theirs")
	assert_true(ResourceLoader.exists("res://assets/stamps/%s.png" % LillomonSave.CHAMPION_STAMP))
	assert_eq(game.save.stamps, ["pano"])
	for language in ["es", "en"]:
		for line: String in LillomonTexts.for_language(language).saying("luisin_lost", 0):
			assert_false(line.to_lower().contains("credencial") or line.to_lower().contains("pass") or line.to_lower().contains("sello") or line.to_lower().contains("stamp"), "at home he gives no stamp (%s)" % language)
	game.screens.close()


func test_the_time_played_is_counted_on_the_map_and_the_first_win_is_shown_on_the_pass() -> void:
	game.save.party = _strong()
	game._process(5.0)
	assert_eq(game.save.played, 0.0, "the title does not count")
	game.screens.close()
	game._enter_world()
	var before: float = game.save.played
	for frame in 10:
		game._process(0.5)
	assert_almost_eq(game.save.played - before, 5.0, 0.001, "the seconds in the world add up")
	game._process(3600.0)
	assert_almost_eq(game.save.played - before, 5.0 + game.PLAYED_FRAME_MOST, 0.001, "a frame as long as a pause in the background counts as one second at most")
	game._keep()
	assert_almost_eq(LillomonSave.load_from().played, floorf(game.save.played), 1.0, "and are saved with the game")
	game.screens.show_pass(game.save)
	await get_tree().process_frame
	assert_null(game.screens.find_child("ChampionRecord", true, false), "no record before beating him")
	var six := [["cangrillo", 50], ["acequion", 48], ["relampardal", 50], ["cardonal", 47], ["hornazo", 50], ["trasnochon", 49]]
	game.save.champion_record = {"seconds": 11530, "team": six}
	game.screens.show_pass(game.save)
	await wait_process_frames(3)
	var record: Control = game.screens.find_child("ChampionRecord", true, false)
	assert_not_null(record, "once he is beaten the pass has a section for it")
	var words: Array = record.find_children("", "Label", true, false).map(func(l: Label) -> String: return l.text)
	assert_eq(words[0], game.texts.t("champion_record") % "3 h 12 min", "headed by the time played")
	assert_eq(words.slice(1), six.map(func(m: Array) -> String: return game.texts.t("level") % m[1]), "a level under each creature, in the team's order")
	var pictures: Array = record.find_children("", "TextureRect", true, false)
	assert_eq(pictures.map(func(p: TextureRect) -> String: return p.texture.resource_path),
		six.map(func(m: Array) -> String: return "res://assets/creatures/%s.png" % m[0]), "each as its own picture")
	for picture: TextureRect in pictures:
		assert_eq(picture.texture_filter, CanvasItem.TEXTURE_FILTER_NEAREST, "pixels kept sharp")
	assert_lte(record.get_combined_minimum_size().x, 560.0, "six fit across the pass")
	assert_null(game.screens.find_child("ChampionStamp", true, false), "without the stamp, which is the Last Stage's")
	game.screens.close()


func test_a_game_that_beat_the_champion_before_records_were_kept_gets_one_from_its_next_win() -> void:
	game.save.party = _strong()
	game.save.flags[LillomonSave.CHAMPION_BEATEN] = true
	game.save.played = 7200.0
	var team: Array = game.save.lineup()
	assert_false(game._note_champion_beaten(team), "not his first defeat")
	assert_eq(game.save.champion_record, {"seconds": 7200, "team": team}, "but the first one with a record")
	game.save.played = 9000.0
	game._note_champion_beaten([["ciguin", 50]])
	assert_eq(game.save.champion_record, {"seconds": 7200, "team": team}, "which no later win replaces")
	var fresh := LillomonSave.new()
	game.save = fresh
	fresh.party = _strong()
	assert_true(game._note_champion_beaten(fresh.lineup()), "a first win says so")
	assert_false(fresh.champion_record.is_empty())


func test_the_hero_wears_the_champion_s_scarf_once_luisin_is_beaten() -> void:
	for who: String in ["chica", "chico"]:
		assert_eq(LillomonWorld.hero_sheet(who, false), who)
		var worn := LillomonWorld.hero_sheet(who, true)
		assert_eq(worn, who + LillomonWorld.SCARF, "%s has a sheet with the scarf" % who)
		var plain: Texture2D = load("res://assets/actors/%s.png" % who)
		var dressed: Texture2D = load("res://assets/actors/%s.png" % worn)
		assert_eq(dressed.get_size(), plain.get_size(), "laid out as the plain one")
	assert_eq(LillomonWorld.hero_sheet("nobody", true), "nobody", "a sheet not drawn yet falls back to the plain one")
	game.save.party = _strong()
	game.save.hero = "chico"
	game.screens.close()
	game._enter_world()
	assert_eq(game.world.player.texture.resource_path, "res://assets/actors/chico.png", "not before beating him")
	game.world.wear_scarf()
	assert_eq(game.world.player.texture.resource_path, "res://assets/actors/chico_bufanda.png", "put on where they stand")
	game.save.flags[LillomonSave.CHAMPION_BEATEN] = true
	game._enter_world()
	game.world.show_map("casco", Vector2i(11, 5))
	assert_eq(game.world.player.texture.resource_path, "res://assets/actors/chico_bufanda.png", "and kept from map to map and from one day to the next")
	for language in ["es", "en"]:
		var lost: Array = LillomonTexts.for_language(language).saying("luisin_lost", 0)
		assert_true(lost.any(func(line: String) -> bool: return line.contains("bufanda") or line.contains("scarf")), "he says he gives it (%s)" % language)


func test_the_question_waits_on_no_and_going_back_means_no() -> void:
	game.save.party = _strong()
	game.save.flags["rival"] = true
	game._enter_world()
	_talk_to("canada", "entrenadora_2")
	await _until_asked()
	game.keys.active = true
	await wait_process_frames(2)
	var held := game.get_viewport().gui_get_focus_owner()
	assert_eq(held, game.dialog._answers.get_child(1), "the focus waits on no")
	var titles: int = game._starting
	game.dialog._answers_for = 1.0
	game._back("button")
	assert_false(game.dialog.asking)
	await _play(_free)
	assert_true(game.in_world, "back answers the question and goes no further")
	assert_eq(game._starting, titles, "not to the title")
	assert_false(game.save.flags.has("beat_entrenadora_2"))
	game.keys.active = false


func test_the_rematch_and_the_leader_may_be_declined_and_the_road_stays_shut() -> void:
	_at_the_station(_strong())
	game._interacted("person", "rival")
	await _until_asked()
	game.dialog.refuse()
	await _play(_free)
	assert_false(game.save.flags.get("rematch", false))
	assert_true(game.world.people.has("rival"), "he waits")
	game._stepped(Vector2i(21, 10))
	await _play(_free)
	assert_eq(game.world.map, "estacion", "and the road is shut until he is beaten")
	game.save.flags["rematch"] = true
	game.save.flags["beat_aprendiz_1"] = true
	game.save.flags["beat_aprendiza_2"] = true
	_talk_to("realsitio", "hilaria")
	await _until_asked()
	game.dialog.refuse()
	await _play(_free)
	assert_eq(game.save.stamps, [], "the leader takes a no")
	assert_false(game.save.flags.has("beat_hilaria"))
	_talk_to("realsitio", "hilaria")
	await _play(func() -> bool: return game.battle_view.visible)
	assert_eq(game.battle_view.battle.foes.size(), 3, "and fights when asked again")


func test_a_mark_hangs_over_whoever_would_fight_if_asked() -> void:
	game.save.party = _strong()
	game.save.flags["rival"] = true
	game.save.flags["rematch"] = true
	game.save.map = "realsitio"
	game.save.at = Vector2i(4, 8)
	game._enter_world()
	assert_true(game.world.marked("aprendiz_1"))
	assert_false(game.world.marked("hilaria"), "the leader does not fight before her apprentices")
	assert_false(game.world.marked("abuela_tortilla"))
	for id in ["aprendiz_1", "aprendiza_2"]:
		_talk_to("realsitio", id)
		await _play(func() -> bool: return game.battle_view.visible)
		await _play(_free)
		assert_false(game.world.marked(id), "beaten, the mark goes")
	assert_true(game.world.marked("hilaria"))
	game.save.flags.erase("rematch")
	_at_the_station(_strong())
	assert_true(game.world.marked("rival"))


func test_a_trainer_stands_behind_their_creature_with_their_team_counted() -> void:
	game.save.party = _strong()
	game.save.flags["rival"] = true
	game._enter_world()
	_talk_to("canada", "entrenador_1")
	await _play(func() -> bool: return game.battle_view.visible)
	assert_eq(game.battle_view.trainer, "ciclista", "the figure they walk the map with")
	await get_tree().process_frame
	var squares: Array = game.battle_view._team_count.get_children().filter(func(c: Node) -> bool: return not c.is_queued_for_deletion())
	assert_true(game.battle_view._team_count.visible)
	assert_eq(squares.size(), 2, "one square for each creature they bring")
	await _play(_free)
	game._fight(LillomonMonster.new("liebarro", 3), true, "")
	await get_tree().process_frame
	assert_eq(game.battle_view.trainer, "", "nobody stands behind a wild creature")
	assert_false(game.battle_view._team_count.visible)
	game.battle_view._run()
	await _play(_free)


func test_somebody_speaks_with_their_face_when_one_is_drawn_and_without_it_when_not() -> void:
	assert_eq(game._face({"id": "tere", "actor": "tere"}), "tere")
	assert_eq(game._face({"id": "nobody_1", "name": "rival", "actor": "vecino"}), "rival", "a face may be shared by a trade")
	assert_eq(game._face({"id": "nobody_1", "name": "nobody", "actor": "no_figure"}), "", "no picture, no face")
	game.dialog.say("X", "no_such_face", ["…"])
	assert_false(game.dialog._portrait.visible)
	game.dialog.advance()
	game.dialog.advance()


func test_every_face_in_a_talk_is_drawn_sharp() -> void:
	var faces := Array(ResourceLoader.list_directory("res://assets/portraits")).filter(func(f: String) -> bool:
		return f.ends_with(".png") and f != "lejanias.png")
	assert_gt(faces.size(), 20)
	for file: String in faces:
		game.dialog.say("X", file.get_basename(), ["…"])
		var face: TextureRect = game.dialog._portrait
		assert_gte(face.texture.get_width(), int(face.custom_minimum_size.x * 2), "%s has two pixels a unit" % file)
		assert_eq(face.texture_filter, CanvasItem.TEXTURE_FILTER_LINEAR, "%s is smooth" % file)
	game.dialog.say("X", "lejanias", ["…"])
	assert_eq(game.dialog._portrait.texture_filter, CanvasItem.TEXTURE_FILTER_NEAREST, "a mark in pixels keeps its edges")
	game.dialog.advance()
	game.dialog.advance()


func test_the_rival_s_second_team_follows_the_player_s_best_and_stops_under_the_first_leader() -> void:
	assert_eq(game.rival_second("cangrillo", 7), [["nocturcio", 5], ["chispin", 6]], "a level under the player's best")
	var most: Array = game.rival_second("cangrillo", 30)
	assert_eq(most[1][1], LillomonMaps.LEADER_BASE - 2, "however far one creature has been trained")
	assert_eq(game.rival_second("cangrillo", 12), most)
	assert_eq(game.rival_second("lagarroca", 2)[1][1], 3, "and never under level 3")


## Stands the player under the bramble of La Cañada, looking at it, and presses the action.
func _face_the_bramble(party: Array) -> Dictionary:
	var bramble: Dictionary = LillomonMaps.obstacles("canada")[0]
	game.save.party = party
	game.save.flags["rival"] = true
	game.save.map = "canada"
	game.save.at = Vector2i(bramble.at[0], bramble.at[1]) + Vector2i.DOWN
	game._enter_world()
	game.world.show_map("canada", game.save.at, "up")
	game._people()
	assert_true(game.world.people.has(bramble.id), "the bramble stands in the way")
	game.world.interact()
	return bramble


func test_the_bramble_lists_only_what_can_open_it() -> void:
	var tired := LillomonMonster.new("chivasco", 6)
	tired.aliento = 1
	var out := LillomonMonster.new("latacol", 9)
	out.hp = 0
	var cutter := LillomonMonster.new("cangrillo", 7)
	var grown := LillomonMonster.new("hornazo", 30)
	var fires: Array = grown.learnt().filter(func(t: String) -> bool: return LillomonTechniques.element(t) == "fuego")
	assert_gt(fires.size(), 1, "it knows more than one way")
	var cheapest: String = fires[0]
	for t: String in fires:
		if LillomonTechniques.cost(t, 0) < LillomonTechniques.cost(cheapest, 0):
			cheapest = t
	await _face_the_bramble([cutter, LillomonMonster.new("chispin", 7), tired, out, grown])
	await _until_asked()
	assert_eq(game.dialog._text.text, game.texts.t("zarza_face"))
	var rows: Array = game.dialog._answers.get_children()
	var spent := LillomonTechniques.cost(cheapest, 0)
	assert_eq(rows.map(func(b: Button) -> String: return b.text), [
		LillomonTechniques.label("chatarrazo", 0, "es"), LillomonTechniques.label("ascua", 0, "es"),
		LillomonTechniques.label(cheapest, grown.rank(), "es"), game.texts.t("field_leave")],
		"fire and metal only, one row a creature with its cheapest and nothing else, none from the one that is down")
	var faces: Array = ["cangrillo", "chivasco", "hornazo"]
	for i in faces.size():
		var sprite: TextureRect = rows[i].get_node("Sprite")
		assert_eq(sprite.texture.resource_path, "res://assets/creatures/%s.png" % faces[i], "%s is on its row" % faces[i])
		assert_false(rows[i].disabled, "short of breath or not, the row is pressed")
		assert_lte(sprite.position.x + sprite.size.x, rows[i].size.x / 2.0 - rows[i].get_theme_font("font").get_string_size(rows[i].text, HORIZONTAL_ALIGNMENT_LEFT, -1, rows[i].get_theme_font_size("font_size")).x / 2.0, "the sprite stands clear of the words")
	assert_false(rows[3].has_node("Sprite"))
	assert_true(game.dialog._answers.vertical)
	rows[3].pressed.emit()
	await _play(_free)
	assert_false(game.save.flags.get(LillomonMaps.OPENED + "zarza_canada", false), "leaving it changes nothing")
	assert_eq(cutter.aliento, cutter.max_aliento())
	game.world.interact()
	await _until_asked()
	game.dialog._answers_for = 1.0
	game.dialog._answers.get_child(2).pressed.emit()
	await _play(_free)
	assert_true(game.save.flags.get(LillomonMaps.OPENED + "zarza_canada", false))
	assert_eq(cutter.aliento, cutter.max_aliento())
	assert_eq(grown.aliento, grown.max_aliento() - spent, "what the row said is what it costs")


func test_nobody_able_gets_a_hint_and_the_bramble_stays() -> void:
	var bramble := await _face_the_bramble([LillomonMonster.new("chispin", 7), LillomonMonster.new("ciguin", 6)])
	await get_tree().process_frame
	assert_true(game.dialog.visible)
	assert_false(game.dialog.asking, "a line, no menu")
	assert_eq(game.dialog._text.text, game.texts.t("zarza_hint"))
	await _play(_free)
	assert_true(game.world.people.has(bramble.id))
	assert_false(game.save.flags.get(LillomonMaps.OPENED + bramble.id, false))
	assert_true(LillomonField.openers([LillomonMonster.new("chispin", 7)], bramble).is_empty())
	var strong: Dictionary = bramble.duplicate()
	strong.rank = 1
	assert_true(LillomonField.openers([LillomonMonster.new("chivasco", 6)], strong).is_empty(), "not before the strength it asks")
	assert_true(LillomonField.lacks_strength([LillomonMonster.new("chivasco", 6)], strong))
	assert_eq(LillomonField.openers([LillomonMonster.new("chivasco", 9)], strong)[0].cost, LillomonTechniques.cost("ascua", 1))
	for language: String in ["es", "en"]:
		game.texts.language = language
		for key: String in ["zarza_face", "zarza_hint", "zarza_strength", "zarza_opened", "found_zarza", "field_winded", "field_breath", "field_leave", "bench", "name_celadora"]:
			assert_ne(game.texts.t(key), key, "%s in %s" % [key, language])
	game.texts.language = "es"


func test_opening_the_bramble_costs_breath_and_is_kept() -> void:
	var tired := LillomonMonster.new("chivasco", 6)
	tired.aliento = 0
	var cutter := LillomonMonster.new("cangrillo", 7)
	var bramble := await _face_the_bramble([cutter, tired])
	await _until_asked()
	game.dialog._answers_for = 1.0
	game.dialog._answers.get_child(1).pressed.emit()
	await get_tree().process_frame
	assert_false(game.dialog.asking)
	assert_eq(game.dialog._text.text, "¡Chivasco está sin aliento! " + game.texts.t("field_breath"), "out of breath: one line and how it comes back")
	await _play(_free)
	assert_true(game.world.people.has(bramble.id), "and the bramble stays")
	assert_false(game.save.flags.get(LillomonMaps.OPENED + bramble.id, false))
	assert_eq(tired.aliento, 0)
	game.world.interact()
	await _until_asked()
	game.dialog._answers_for = 1.0
	game.dialog._answers.get_child(0).pressed.emit()
	await get_tree().process_frame
	assert_eq(cutter.aliento, cutter.max_aliento() - LillomonTechniques.cost("chatarrazo", 0))
	assert_true(game.save.flags.get(LillomonMaps.OPENED + bramble.id, false))
	assert_false(game.world.people.has(bramble.id), "the way is open")
	assert_eq(game.dialog._text.text, game.texts.t("zarza_opened") % ["Cangrillo", LillomonTechniques.label("chatarrazo", 0, "es")])
	await _play(_free)
	var kept := LillomonSave.load_from()
	assert_true(kept.flags.get(LillomonMaps.OPENED + bramble.id, false), "kept in the saved game")
	assert_eq(kept.party[0].aliento, cutter.aliento, "and so is the breath it cost")
	game._enter_world()
	game._people()
	assert_false(game.world.people.has(bramble.id), "it stays gone")
	assert_true(game.world.people.has("find_zarza"))
	var popcorn := int(game.save.bag.get(LillomonItems.PALOMITAS, 0))
	var canteens := int(game.save.bag.get(LillomonItems.CANTIMPLORA, 0))
	game._interacted("person", "find_zarza")
	await _play(_free)
	assert_eq(int(game.save.bag.get(LillomonItems.PALOMITAS, 0)), popcorn + 2)
	assert_eq(int(game.save.bag.get(LillomonItems.CANTIMPLORA, 0)), canteens + 1)
	assert_true(game.save.flags.get(LillomonMaps.FOUND + "find_zarza", false))


func test_breath_spent_on_the_map_comes_back_walking_and_on_a_bench() -> void:
	var one := LillomonMonster.new("cangrillo", 7)
	var down := LillomonMonster.new("chivasco", 6)
	one.aliento = one.max_aliento() - 2
	down.hp = 0
	down.aliento = 0
	game.save.party = [one, down]
	for step in LillomonField.STEPS_A_BREATH - 1:
		LillomonField.walked(game.save)
	assert_eq(one.aliento, one.max_aliento() - 2, "not before four steps")
	LillomonField.walked(game.save)
	assert_eq(one.aliento, one.max_aliento() - 1)
	assert_eq(down.aliento, 0, "nothing for one that is down")
	for step in LillomonField.STEPS_A_BREATH * 5:
		LillomonField.walked(game.save)
	assert_eq(one.aliento, one.max_aliento(), "never over its top")
	one.aliento = 0
	game.save.map = "granja"
	game.save.at = Vector2i(11, 9)
	game._enter_world()
	game._stepped(game.save.at)
	game._stepped(game.save.at)
	game._stepped(game.save.at)
	game._stepped(game.save.at)
	assert_eq(one.aliento, 1, "the game counts the steps")
	assert_true(LillomonField.sat(game.save))
	assert_eq(one.aliento, one.max_aliento(), "a bench fills it")
	assert_false(LillomonField.sat(game.save), "and has nothing to give a rested team")
	one.aliento = 0
	var sat := false
	for map: String in LillomonMaps.MAPS:
		var size := LillomonMaps.size(map)
		for y in size.y:
			for x in size.x:
				var bench := Vector2i(x, y)
				if not sat and LillomonMaps.tile(map, bench) == "b" and LillomonMaps.walkable(map, bench + Vector2i.DOWN):
					sat = true
					game.world.show_map(map, bench + Vector2i.DOWN, "up")
					game.save.map = map
					game.world.interact()
	assert_true(sat, "a bench can be faced somewhere")
	assert_eq(game.dialog._text.text, game.texts.t("bench"), "the action button facing a bench sits on it")
	await _play(_free)
	assert_eq(one.aliento, one.max_aliento())
	one.aliento = 0
	assert_true(LillomonItems.use(LillomonItems.CANTIMPLORA, one))
	assert_eq(one.aliento, one.max_aliento(), "a canteen fills it")
	one.aliento = 0
	game.save.heal()
	assert_eq(one.aliento, one.max_aliento(), "the vet fills it")
	one.aliento = 0
	var battle := LillomonBattle.new([one], [LillomonMonster.new("ciguin", 2)], true, 1)
	battle.finish()
	assert_eq(one.aliento, one.max_aliento(), "and the end of a fight, as ever")


func test_every_starter_can_open_the_bramble_with_what_the_road_gives() -> void:
	var bramble: Dictionary = LillomonMaps.obstacles("canada")[0]
	var at := Vector2i(bramble.at[0], bramble.at[1])
	assert_true(LillomonMaps.walkable("canada", at))
	var prize: Dictionary = LillomonMaps.finds("canada").filter(func(f: Dictionary) -> bool: return f.id == "find_zarza")[0]
	var ways: Array = [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN].map(func(d: Vector2i) -> Vector2i: return Vector2i(prize.at[0], prize.at[1]) + d).filter(func(to: Vector2i) -> bool: return LillomonMaps.walkable("canada", to))
	assert_eq(ways, [at], "the bramble is the only way to what lies behind it")
	assert_true(LillomonMaps.MAPS.canada.wild.has("chivasco"), "fire lives in the grass beside it")
	assert_true(LillomonMaps.MAPS.canada.rows.any(func(row: String) -> bool: return row.contains("b")), "a bench to get the breath back")
	for language: String in ["es", "en"]:
		game.texts.language = language
		var said: String = " ".join(game.texts.lines("celadora"))
		assert_true(said.contains("zarza") or said.contains("bramble"), "the warden points at it")
		assert_true(said.contains("fuego") or said.contains("Fire"), "and says what clears it")
	game.texts.language = "es"
	for find: Dictionary in LillomonMaps.finds("canada"):
		if find.id != prize.id:
			assert_gt(absi(int(find.at[0]) - at.x), 3, "nothing else to find stands beside the bramble")
	assert_lte(int(LillomonMaps.MAPS.canada.levels[0]), 7)
	for starter: String in LillomonBestiary.STARTERS:
		var with_fire: Array = LillomonField.openers([LillomonMonster.new(starter, 7), LillomonMonster.new("chivasco", int(LillomonMaps.MAPS.canada.levels[0]))], bramble)
		assert_false(with_fire.is_empty(), starter)
		assert_true(with_fire.all(func(o: Dictionary) -> bool: return o.able), "%s: a rested team can pay" % starter)
	assert_false(LillomonField.openers([LillomonMonster.new("cangrillo", 7)], bramble).is_empty(), "Cangrillo cuts it by itself")
	assert_false(LillomonField.openers([LillomonMonster.new("lagarroca", 7)], bramble).is_empty(), "Lagarroca burns it by itself")


## A foldable's inner screens, 1:1, 10:9 and 4:3 both ways round, on the 720 base.
const FOLDABLES: Array[Vector2i] = [Vector2i(720, 720), Vector2i(800, 720), Vector2i(720, 800), Vector2i(960, 720), Vector2i(720, 960)]


func test_every_choice_of_a_fight_is_on_a_foldable_s_screens() -> void:
	var screen := SubViewport.new()
	add_child_autofree(screen)
	game.reparent(screen)
	for language in ["es", "en"]:
		for shape: Vector2i in FOLDABLES + [Vector2i(720, 1152), Vector2i(1152, 720)]:
			screen.size = shape
			var view: LillomonBattleView = game.battle_view
			game.texts.language = language
			view.texts = game.texts
			# Every rank to choose from, and the way out of a wild fight.
			var team: Array[LillomonMonster] = [LillomonMonster.new("murallon", 40), LillomonMonster.new("ciguin", 5)]
			view.start(LillomonBattle.new(team, [LillomonMonster.new("chivasco", 40)], true, 0, game.save.bag), "")
			for frame in 3:
				await get_tree().process_frame
			for button: Button in view._menu.find_children("*", "Button", true, false):
				assert_lte(button.get_combined_minimum_size().x, button.size.x + 0.5, "%s at %s: %s fits its button" % [language, shape, button.text])
			await _assert_buttons_fit("%s at %s" % [language, shape])
	game.battle_view.visible = false


func test_the_trainer_never_covers_the_foe_s_box() -> void:
	var screen := SubViewport.new()
	add_child_autofree(screen)
	game.reparent(screen)
	var foe := LillomonMonster.new("nocturcio", 7)
	for full: bool in [false, true]:
		if full:
			foe.state = "deslumbrado"
			foe.state_turns = 3
			foe.stages = {"attack": 6, "defence": -6, "speed": 6}
		for shape: Vector2i in [Vector2i(720, 1152), Vector2i(720, 1280), Vector2i(720, 1560)]:
			screen.size = shape
			var view: LillomonBattleView = game.battle_view
			view.texts = game.texts
			view.trainer = "rival"
			view.start(LillomonBattle.new([LillomonMonster.new("pinzarro", 9)] as Array[LillomonMonster], [foe], false, 0, game.save.bag), "")
			for frame in 4:
				await get_tree().process_frame
			var side: Dictionary = view._sides.foe
			var figure: TextureRect = side.spot.get_children().filter(func(c: Node) -> bool: return c is TextureRect and c.size == view._trainer_size())[0]
			assert_false(figure.get_global_rect().intersects(side.box.get_global_rect()), "%s, chips %s: clear of the foe's plate" % [shape, full])
			assert_gte(figure.global_position.y, 0.0, "%s, chips %s: whole on the screen" % [shape, full])
			assert_lte(figure.get_global_rect().end.y, view._message.global_position.y, "%s, chips %s: over the words" % [shape, full])
	game.battle_view.visible = false


func test_the_buttons_of_a_fight_stay_on_every_sideways_screen_with_every_chip_up() -> void:
	game.save.party = [LillomonMonster.new("chispin", 15)]
	var foe := LillomonMonster.new("sedalia", 23)
	var screen := SubViewport.new()
	add_child_autofree(screen)
	game.reparent(screen)
	for shape: Vector2i in FOLDABLES + [Vector2i(827, 720), Vector2i(1280, 720), Vector2i(1560, 720)]:
		screen.size = shape
		for m: LillomonMonster in [game.save.party[0], foe]:
			m.state = "deslumbrado"
			m.state_turns = 3
			m.stages = {"attack": 6, "defence": -6, "speed": 6}
		var view: LillomonBattleView = game.battle_view
		view.texts = game.texts
		view.trainer = "lider"
		view.start(LillomonBattle.new(game.save.party, [foe], false, 0, game.save.bag), "")
		view._message.text = game.texts.t("tip_breath") + " " + game.texts.t("tip_breath")
		for frame in 4:
			await get_tree().process_frame
		assert_lte(view._menu.get_global_rect().end.y, float(shape.y), "the buttons are whole on %s" % shape)
		var boxes: Array = ["mine", "foe"].map(func(who: String) -> Rect2: return view._sides[who].box.get_global_rect())
		assert_lte(boxes[0].end.x, boxes[1].position.x, "the status boxes do not cover each other on %s" % shape)


func test_the_offer_to_a_beaten_wild_one_fits_every_sideways_screen() -> void:
	game.save.party = [LillomonMonster.new("chispin", 15)]
	game.save.bag = {LillomonItems.PIPAS: 99, LillomonItems.PALOMITAS: 99}
	var screen := SubViewport.new()
	add_child_autofree(screen)
	game.reparent(screen)
	var view: LillomonBattleView = game.battle_view
	view.texts = game.texts
	for shape: Vector2i in [Vector2i(827, 720), Vector2i(1024, 720), Vector2i(1280, 720), Vector2i(1560, 720)]:
		screen.size = shape
		var foe := LillomonMonster.new("sedalia", 23)
		var battle := LillomonBattle.new(game.save.party, [foe], true, 0, game.save.bag)
		view.start(battle, "")
		battle.yielded = foe
		battle.dart = 0.15
		assert_true(battle.dart_helps(), "the four buttons are there")
		for child in view._menu.get_children():
			child.free()
		view._fill_offer()
		for frame in 4:
			await get_tree().process_frame
		var row: Control = view._menu.get_child(view._menu.get_child_count() - 1)
		assert_eq(row.get_child_count(), 4)
		assert_true(Rect2(Vector2.ZERO, shape).encloses(row.get_global_rect()), "whole on %s: %s" % [shape, row.get_global_rect()])
	view.visible = false


func test_the_team_in_order_mode_stays_scrolled_where_it_was() -> void:
	var screen := SubViewport.new()
	screen.size = Vector2i(827, 720)
	add_child_autofree(screen)
	var screens := LillomonScreens.new()
	screens.texts = game.texts
	screen.add_child(screens)
	screens.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var save := LillomonSave.new()
	save.party = ["cangrillo", "chispin", "ciguin", "liebarro", "lucerna"].map(func(id: String) -> LillomonMonster: return LillomonMonster.new(id, 5))
	screens.show_team(save, true)
	for frame in 8:
		await get_tree().process_frame
	(screens._sheet.get_meta(screens.SCROLLED) as ScrollContainer).scroll_vertical = 150
	screens.show_team(save, true, 4, 4)
	for frame in 8:
		await get_tree().process_frame
	assert_eq(screens._scrolled_by(), 150)


func test_the_title_offers_the_store_page_and_a_controller_starts_on_play() -> void:
	game.screens.show_title()
	await get_tree().process_frame
	assert_not_null(_team_button_saying(game.texts.t("look_for_update")))
	assert_true(_team_button_saying(game.texts.t("play")).has_meta(LilloKeys.LEAD))
	var presets := ConfigFile.new()
	assert_eq(presets.load("res://export_presets.cfg"), OK)
	assert_true(LillomonScreens.STORE.ends_with("?id=" + str(presets.get_value("preset.0.options", "package/unique_name"))), "this game's own page")
	game.screens.close()


func test_the_pad_is_big_and_clear_of_the_hero_and_the_buttons() -> void:
	for shape: Vector2i in [Vector2i(720, 1616), Vector2i(1616, 720), Vector2i(826, 720)]:
		var screen := SubViewport.new()
		screen.size = shape
		add_child_autofree(screen)
		var pad := LillomonPad.new()
		screen.add_child(pad)
		await get_tree().process_frame
		var centre := pad.pad_centre()
		var reach := LillomonPad.RADIUS
		assert_gte(reach * 2.0, 720.0 * 0.4, "two fifths of the short side")
		assert_true(Rect2(Vector2.ZERO, shape).encloses(Rect2(centre - Vector2.ONE * reach, Vector2.ONE * reach * 2.0)),
			"whole on a %s screen" % shape)
		assert_gt(centre.distance_to(Vector2(shape) / 2.0), reach + 48.0, "clear of the hero on %s" % shape)
		assert_gt(centre.distance_to(pad.run_centre()), reach * 1.5 + LillomonPad.RUN_RADIUS * 1.3,
			"no touch is both the pad's and the run switch's on %s" % shape)


func test_the_pad_gives_way_to_a_line_and_comes_back() -> void:
	game.save.party = _strong()
	game.save.flags["rival"] = true
	game._enter_world()
	assert_true(game.pad.visible)
	game._tell("…")
	await get_tree().process_frame
	assert_true(game.dialog.visible)
	assert_false(game.pad.visible, "no pad over a line")
	assert_false(game.team_button.visible, "nor the Team button")
	await _play(_free)
	assert_true(game.pad.visible, "and back with the world")
	_talk_to("canada", "entrenador_1")
	await _until_asked()
	assert_false(game.pad.visible, "nor over a question")
	game.dialog._answers.get_child(1).pressed.emit()
	await _play(_free)
	assert_true(game.pad.visible)
	assert_true(game.team_button.visible, "the Team button comes back with it")
	assert_gte(game.team_button.size.y, 72.0, "the Team button is a full finger tall")
	_talk_to("casco", "tendero_casco")
	await _play(func() -> bool: return game.dialog.visible)
	await _play(func() -> bool: return game.screens.visible and not game.dialog.visible)
	await get_tree().process_frame
	assert_true(game.world.locked, "the counter is open")
	assert_false(game.pad.visible, "a line that ends in the shop leaves the pad away")
	assert_false(game.team_button.visible)
	game.screens.shop_closed.emit()
	await _play(_free)
	assert_true(game.pad.visible)
	_talk_to("canada", "entrenador_1")
	await _until_asked()
	assert_false(game.team_button.visible, "nor the Team button over a question")
	game.dialog._answers.get_child(0).pressed.emit()
	await _play(func() -> bool: return game.battle_view.visible and not game.dialog.visible)
	await get_tree().process_frame
	assert_false(game.pad.visible, "a line that ends in a fight leaves the pad away")
	assert_false(game.team_button.visible)


func test_effects_and_music_are_switched_apart_from_the_team_screen_and_kept() -> void:
	game.save.party = _strong()
	for pair: Array in [["effects", "sound", "music"], ["music", "music", "effects"]]:
		game.screens.show_team(game.save)
		_team_button_saying(game.texts.t(pair[0] + "_on")).pressed.emit()
		assert_false(LillomonSound.on(pair[0]))
		assert_true(LillomonSound.on(pair[2]), "the other goes on")
		assert_false(LilloSettings.read(pair[1], true), "kept, where a released game kept it")
		await get_tree().process_frame
		var again := _team_button_saying(game.texts.t(pair[0] + "_off"))
		assert_not_null(again, "the button says it is off")
		again.pressed.emit()
		assert_true(LillomonSound.on(pair[0]))
		assert_true(LilloSettings.read(pair[1], false))


func test_a_tap_that_closes_the_talk_does_not_start_it_again() -> void:
	# On a screen of its own: the test runner's window lies over the game and takes the taps.
	var screen := SubViewport.new()
	screen.size = Vector2i(720, 1440)
	add_child_autofree(screen)
	game.reparent(screen)
	game.screens.close()
	game.save.party = [LillomonMonster.new("ciguin", 5)]
	game.save.hero = "chica"
	game._enter_world()
	game.world.show_map("granja", Vector2i(14, 5), "up")
	game._tell("Uno")
	await get_tree().process_frame
	game.dialog._text.visible_ratio = 1.0
	var at: Vector2 = game.pad.get_global_transform() * game.pad.action_centre()
	var mouse := InputEventMouseButton.new()
	mouse.button_index = MOUSE_BUTTON_LEFT
	mouse.pressed = true
	mouse.position = at
	mouse.device = InputEvent.DEVICE_ID_EMULATION
	var touch := InputEventScreenTouch.new()
	touch.pressed = true
	touch.position = at
	for event: InputEvent in [mouse, touch]:
		game.get_viewport().push_input(event, true)
	await get_tree().process_frame
	assert_false(game.dialog.visible, "the talk is over, and the A button under the finger was not pressed")


func _touch(at: Vector2, pressed: bool, finger := 0) -> void:
	var touch := InputEventScreenTouch.new()
	touch.index = finger
	touch.pressed = pressed
	touch.position = at
	game.pad._input(touch)


func test_a_touch_anywhere_on_the_map_steers_towards_its_side_of_the_player() -> void:
	var screen := SubViewport.new()
	screen.size = Vector2i(720, 1440)
	add_child_autofree(screen)
	game.reparent(screen)
	game.screens.close()
	game.save.party = [LillomonMonster.new("ciguin", 5)]
	game.save.hero = "chica"
	game._enter_world()
	game.world.show_map("casco", Vector2i(12, 10), "down")
	await get_tree().process_frame
	var me: Vector2 = game.world.player_on_screen()
	for case: Array in [[Vector2(220, 30), Vector2i.RIGHT], [Vector2(-220, -30), Vector2i.LEFT],
			[Vector2(20, -300), Vector2i.UP], [Vector2(-30, 260), Vector2i.DOWN]]:
		_touch(me + case[0], true)
		assert_eq(game.pad.direction, case[1], "a touch at %s of the player" % case[0])
		assert_eq(game.world.held, case[1], "and the player goes that way")
		_touch(me + case[0], false)
		assert_eq(game.pad.direction, Vector2i.ZERO, "let go, the player stops")
	_touch(me + Vector2(5, 5), true)
	assert_eq(game.pad.direction, Vector2i.ZERO, "a touch on the player does not steer")
	_touch(me + Vector2(5, 5), false)
	var drag := InputEventScreenDrag.new()
	_touch(me + Vector2(200, 0), true)
	drag.position = me + Vector2(0, -200)
	game.pad._input(drag)
	assert_eq(game.pad.direction, Vector2i.UP, "the finger dragged round turns the player")
	_touch(drag.position, false)
	game.team_button.visible = true
	_touch(game.team_button.get_global_rect().get_center(), true)
	assert_eq(game.pad.direction, Vector2i.ZERO, "a touch on the team button is the button's")
	_touch(game.team_button.get_global_rect().get_center(), false)
	var pad_at: Vector2 = game.pad.get_global_transform() * (game.pad.pad_centre() + Vector2(60, 0))
	_touch(pad_at, true)
	assert_eq(game.pad.direction, Vector2i.RIGHT, "the pad still steers from its own centre")
	_touch(pad_at, false)


func test_back_waits_for_a_fade_to_end() -> void:
	game.battle_view.pause = 0.1
	game.save.hero = "chica"
	game._enter_world()
	game.screens.close()
	game.at_title = false
	game._introduce()
	assert_false(game.dialog.visible, "the screen is going dark")
	game._notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	assert_false(game.at_title, "back does not leave in the middle of it")
	for i in 600:
		if game.dialog.visible:
			break
		await get_tree().process_frame
	assert_true(game.dialog.visible, "and Aunt Tere goes on")


## The game sent to the background now, as the phone then holds it.
func _put_away() -> LillomonSave:
	game._notification(Node.NOTIFICATION_APPLICATION_PAUSED)
	return LillomonSave.load_from()


## The process killed after that, and the game opened again and continued.
func _killed_and_continued() -> void:
	game._notification(Node.NOTIFICATION_APPLICATION_PAUSED)
	game.free()
	game = await opened()
	game._open_slot(0)
	await get_tree().process_frame


func _at_tere() -> void:
	LilloSettings.wipe(SAVE)
	game.save = LillomonSave.new()
	game.screens.close()
	game.save.map = "granja"
	game.save.at = LillomonMaps.FARM_ARRIVAL
	game._enter_world()
	game._first_lillomon()


func test_a_game_put_away_at_any_moment_of_the_first_scene_goes_on_after_it() -> void:
	_at_tere()
	var prize: int = game.prize_of([LillomonMonster.new("ciguin", 5 - LillomonBattle.RIVAL_HANDICAP)])
	var wrong := []
	var moments := [0, 0]
	await _play(func() -> bool:
		var kept := _put_away()
		if not game.save.started():
			if kept.started():
				wrong.append("a game kept before the choice")
			return false
		moments[1 if game.battle_view.visible else 0] += 1
		if kept.goal()[0] != "goal_catch" or kept.bag != LillomonItems.FIRST_BAG or not kept.money in [30, 30 + prize] \
				or kept.lead().hp != kept.lead().max_hp() or kept.flags.get("starter", "") != "lagarroca" or kept.mend():
			wrong.append(kept.to_dict())
		return game.save.flags.get("rival", false) and _free())
	assert_eq(wrong, [])
	assert_gt(moments[0], 5, "the talk was watched")
	assert_gt(moments[1], 5, "and the fight")


func test_a_game_killed_in_the_first_fight_reaches_the_rematch() -> void:
	_at_tere()
	await _play(func() -> bool: return game.battle_view.visible)
	assert_eq(game.save.bag, {}, "the first bag is no help in that fight")
	await _killed_and_continued()
	assert_eq(game.world.map, "granja")
	assert_eq(game.save.lead().species, "lagarroca")
	assert_eq([game.save.lead().level, game.save.lead().xp], [5, 0], "no experience from a fight left half-way")
	assert_eq(game.save.money, LillomonSave.POCKET_MONEY, "nor its prize")
	assert_eq(game.save.goal()[0], "goal_catch")
	await _killed_and_continued()
	assert_eq(game.save.money, LillomonSave.POCKET_MONEY, "opened again, nothing is given twice")
	assert_eq(game.save.bag, LillomonItems.FIRST_BAG)
	game.save.captures = LillomonSave.CAPTURES_FOR_RIVAL
	game._travel("estacion", game.RIVAL_WAITS_AT + Vector2i.DOWN, "up")
	await get_tree().process_frame
	assert_true(game.world.people.has("rival"), "the rival waits at the station")


func test_a_game_stuck_after_the_first_fight_is_put_right_when_continued() -> void:
	game.save.party = [LillomonMonster.new("cangrillo", 6)]
	game.save.flags = {"starter": "cangrillo"}
	game.save.captures = LillomonSave.CAPTURES_FOR_RIVAL
	game.save.map = "estacion"
	game.save.at = game.RIVAL_WAITS_AT + Vector2i.DOWN
	game.save.store()
	game._open_slot(0)
	await get_tree().process_frame
	assert_true(game.world.people.has("rival"), "he is there at once")
	assert_eq(LillomonSave.load_from().bag, LillomonItems.FIRST_BAG, "and it is saved")
	assert_eq(LillomonSave.load_from().at, game.RIVAL_WAITS_AT + Vector2i.DOWN)


func _before_the_leader(party: Array) -> void:
	game.screens.close()
	game.save.party = party
	game.save.flags = {"rival": true, "rematch": true, "sanfer": true, "beat_aprendiz_1": true, "beat_aprendiza_2": true}
	game.save.map = "realsitio"
	game.save.at = Vector2i(7, 5)
	game._enter_world()
	game._keep()


func test_a_game_put_away_at_any_moment_of_the_leader_s_defeat_has_all_of_it_or_none() -> void:
	_before_the_leader(_strong())
	var before := LillomonSave.load_from()
	_talk_to("realsitio", "hilaria")
	var wrong := []
	var moments := [0, 0]
	await _play(func() -> bool:
		var kept := _put_away()
		var beaten: bool = kept.flags.get("beat_hilaria", false)
		moments[1 if beaten else 0] += 1
		if kept.stamps != (["pano"] if beaten else []) or kept.money != (game.PRIZE_PER_LEVEL * 11 if beaten else 0) or kept.mend() \
				or (not beaten and (kept.lead().xp != before.lead().xp or kept.lead().hp != before.lead().hp)):
			wrong.append(kept.to_dict())
		return beaten and _free())
	assert_eq(wrong, [])
	assert_gt(moments[0], 5, "the fight was watched")
	assert_gt(moments[1], 5, "and her words after it")


func test_a_game_killed_on_the_leader_s_last_words_opens_the_road_south() -> void:
	_before_the_leader(_strong())
	_talk_to("realsitio", "hilaria")
	await _play(func() -> bool: return game.dialog.visible and game.dialog._lines == game.texts.saying("hilaria_lost", 0))
	await _killed_and_continued()
	assert_eq(game.save.stamps, ["pano"])
	assert_true(LillomonMaps.exit_open(LillomonMaps.exit_at("realsitio", Vector2i(11, 18)), game.save.stamps))
	assert_eq(game.save.goal()[0], "goal_mejorada")


func test_the_rematch_is_won_and_paid_in_one_go_however_it_is_cut() -> void:
	_at_the_station([LillomonMonster.new("campanaria", 40), LillomonMonster.new("hornazo", 40), LillomonMonster.new("acequion", 40)])
	game._interacted("person", "rival")
	var wrong := []
	var paid := [0]
	await _play(func() -> bool:
		var kept := _put_away()
		var beaten: bool = kept.flags.get("rematch", false)
		paid[0] += int(beaten)
		if kept.money != (game.PRIZE_PER_LEVEL * game.RIVAL_SECOND_MOST if beaten else 0) or kept.rival_waits() == beaten:
			wrong.append(kept.to_dict())
		return game.save.flags.get("rematch", false) and _free())
	assert_eq(wrong, [])
	assert_gt(paid[0], 3, "his words after it were watched")


func test_the_champion_is_beaten_and_pays_in_one_go_however_it_is_cut() -> void:
	game.save.flags["rival"] = true
	game.save.party = [LillomonMonster.new("acequion", 50), LillomonMonster.new("murallon", 50), LillomonMonster.new("cardonal", 50)]
	game._enter_world()
	game._insisted = game.CHAMPION_INSISTS
	_talk_to("luisin", "luisin")
	var prize: int = game.PRIZE_PER_LEVEL * LillomonMaps.CHAMPION_LEVEL
	var wrong := []
	await _play(func() -> bool:
		if game.battle_view.visible:
			for foe: LillomonMonster in game.battle_view.battle.foes:
				foe.hp = mini(foe.hp, 1)
		var kept := _put_away()
		if kept.money != (prize if kept.beat_champion() else 0) or kept.beat_champion() == kept.champion_record.is_empty() or kept.worn_out():
			wrong.append(kept.to_dict())
		return game.save.beat_champion() and _free(), "lagarroca", 20000)
	assert_eq(wrong, [])


func test_a_game_closed_in_a_fight_goes_back_to_before_it() -> void:
	game.save.party = [LillomonMonster.new("lagarroca", 12), LillomonMonster.new("ciguin", 9)]
	game.save.party[0].hp = 20
	game.save.flags["rival"] = true
	game.save.give({"bocata": 2})
	game._enter_world()
	_talk_to("canada", "entrenador_1")
	game._keep()
	var before := LillomonSave.load_from().to_dict()
	await _play(func() -> bool: return game.battle_view.visible and not game.battle_view._busy)
	game.battle_view._choose(LillomonBattle.ITEM + "bocata")
	await _play(func() -> bool: return game.battle_view.battle.paid.size() == 1 and not game.battle_view._busy)
	assert_ne(game.save.to_dict().party, before.party, "a foe has fallen and paid")
	assert_eq(game.save.bag.bocata, 1, "and food has been eaten")
	var kept := _put_away().to_dict()
	for part in ["party", "bag", "money", "captures", "seen", "map", "x", "y"]:
		assert_eq(kept[part], before[part], part)
	await _killed_and_continued()
	assert_false(game.save.flags.has("beat_entrenador_1"), "he is still to be beaten")
	assert_eq(game.save.bag.bocata, 2)


func test_a_caught_creature_is_kept_with_what_the_fight_cost_and_not_before() -> void:
	game.save.party = [LillomonMonster.new("ciguin", 12)]
	game.save.flags["rival"] = true
	game.save.bag = {"chupete": 1}
	game._enter_world()
	game._fight(LillomonMonster.new("cangrillo", 3), true, "")
	await _play(func() -> bool: return game.battle_view.visible and not game.battle_view._busy)
	game.battle_view._choose(LillomonBattle.ITEM + LillomonItems.CHUPETE)
	var wrong := []
	await _play(func() -> bool:
		var kept := _put_away()
		var got := kept.party.size() == 2
		if got != (kept.captures == 1) or got == (int(kept.bag.get("chupete", 0)) == 1) or got != (int(kept.bag.get("bocata", 0)) == 1):
			wrong.append(kept.to_dict())
		return game.save.party.size() == 2 and _free())
	assert_eq(wrong, [])
	assert_eq(LillomonSave.load_from().party.size(), 2)


func test_a_lost_fight_is_never_saved_with_the_team_down() -> void:
	for wild in [true, false]:
		var weak := LillomonMonster.new("cardillo", 4)
		weak.hp = 1
		_at_the_station([weak])
		game.save.rest("casco", Vector2i(22, 5))
		weak.hp = 1
		if wild:
			game._fight(LillomonMonster.new("murallon", 40), true, "")
		else:
			game._interacted("person", "rival")
		await _play(func() -> bool: return game.battle_view.visible)
		# Out of reach: the rival's own team loses to this one now and then.
		for foe: LillomonMonster in game.battle_view.battle.foes:
			foe.level = 40
			foe.restore()
		var wrong := []
		var woke := [false]
		await _play(func() -> bool:
			var kept := _put_away()
			woke[0] = woke[0] or kept.map == "casco"
			if kept.worn_out() or (woke[0] and (kept.map != "casco" or kept.at != Vector2i(22, 5))):
				wrong.append(kept.to_dict())
			return not game.battle_view.visible and _free())
		assert_eq(wrong, [])
		assert_true(woke[0], "the game kept is already where the team rested")
		game._wake()
		await _play(_free)
		assert_eq(game.world.map, "casco", "and that is where the player wakes")


func test_every_kind_of_street_lamp_gives_light_after_dark() -> void:
	for file: String in DirAccess.get_files_at("res://assets/objects"):
		if file.begins_with("farola_") and file.ends_with(".png"):
			assert_true(game.world.LAMPS.has(file.get_basename()), "%s has a place for its glow" % file)
	game.clock = func() -> int: return 23
	game.save.party = _strong()
	for town: String in ["casco", "realsitio", "alcala", "sol", "torrejon"]:
		var lamps := 0
		var looks: Dictionary = LillomonMaps.MAPS[town].get("looks", {})
		for row: String in LillomonMaps.MAPS[town].rows:
			for letter in row:
				lamps += int((letter == "l" and not looks.has("l")) or str(looks.get(letter, "")).begins_with("farola_"))
		assert_gt(lamps, 0, town)
		game.save.map = town
		game.save.at = LillomonMaps.nearest_free(town, LillomonMaps.size(town) / 2, [], {})
		game._enter_world()
		assert_eq(game.world._lamps.size(), lamps, "%s lights every lamp it draws" % town)


func test_the_hour_is_read_while_the_game_is_played() -> void:
	var now := [12]
	game.clock = func() -> int: return now[0]
	game.save.party = _strong()
	game.save.flags["rival"] = true
	game.save.map = "casco"
	game.save.at = Vector2i(22, 5)
	game._enter_world()
	assert_eq(game.world._tint.color, Color.WHITE)
	assert_eq(game.world._lamps.size(), 0)
	now[0] = 20
	game._notification(Node.NOTIFICATION_APPLICATION_RESUMED)
	assert_eq(game.world.hour, 20, "back from the background")
	assert_lt(game.world._tint.color.r, 0.8, "dark while the creatures of the night are out")
	assert_gt(game.world._lamps.size(), 0, "with the lamps lit")
	now[0] = 12
	game._stepped(game.world.player_at)
	assert_eq(game.world._tint.color, Color.WHITE, "a step at another hour")
	assert_eq(game.world._lamps.size(), 0)
	now[0] = 23
	game._travel("humedal", Vector2i(10, 2), "down")
	await _play(_free)
	assert_eq(game.world.hour, 23, "another map")
	assert_true(LillomonMaps.pool(game.world.map, game.world.hour).has("nocturcio"))


func test_back_closes_a_list_open_over_a_fight_and_never_the_forced_change() -> void:
	game.save.party = _strong()
	game.save.flags["rival"] = true
	game._enter_world()
	game._fight(LillomonMonster.new("cangrillo", 3), false, "")
	await _play(func() -> bool: return game.battle_view.visible and not game.battle_view._busy)
	var view: LillomonBattleView = game.battle_view
	var b := InputEventJoypadButton.new()
	b.button_index = JOY_BUTTON_B
	b.pressed = true
	for open: Callable in [view._open_team.bind(false), view._open_bag, view._open_help]:
		open.call()
		assert_not_null(view._overlay)
		game._input(b)
		assert_null(view._overlay, "B closes it")
		open.call()
		game._backed_at = -1000
		game._notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
		assert_null(view._overlay, "and so does the phone's back")
		game._backed_at = -1000
	assert_false(view._busy, "the turn is still to be chosen")
	game._back()
	assert_true(view.visible, "with nothing open the fight stays")
	view.battle.must_switch = true
	view._open_team(true)
	game._backed_at = -1000
	game._back()
	assert_not_null(view._overlay, "somebody has to be sent in")


func test_a_bestiary_page_shows_what_both_elements_say() -> void:
	game.save.party = [LillomonMonster.new("campanaria", 30)]
	game.save.note_owned()
	game.screens.show_entry(game.save, "campanaria", 1)
	for row: String in ["beats", "loses_to"]:
		var shown: Node = game.screens.find_child(row, true, false)
		assert_eq(shown.get_child_count(), 3, "%s: its words and two elements" % row)


func test_a_bestiary_page_says_where_a_creature_lives_and_only_for_one_met() -> void:
	game.save.party = [LillomonMonster.new("ciguin", 5)]
	game.save.meet("nocturcio")
	game.save.meet("chivasco")
	game.save.meet("murallon")
	var says := func(id: String) -> String:
		game.screens.show_entry(game.save, id, 1)
		return (game.screens.get_child(game.screens.get_child_count() - 1).find_child("Home", true, false) as Label).text
	assert_string_contains(says.call("nocturcio"), game.texts.t("map_humedal") + " (de noche)", "met, though never had")
	assert_string_contains(says.call("chivasco"), game.texts.t("map_granja") + " (rara vez)")
	assert_eq(says.call("murallon"), game.texts.t("lives_nowhere"), "one that only grows into it")
	game.screens.show_bestiary(game.save)
	var unnamed: Array = game.screens.get_child(game.screens.get_child_count() - 1).find_children("*", "Label", true, false).filter(
		func(l: Label) -> bool: return l.text == game.texts.t("unknown"))
	assert_eq(unnamed.size(), LillomonBestiary.SPECIES.size() - LillomonBestiary.OLD_ONES.size() - game.save.seen.size(), "a page never met has no name")
	game.screens.show_entry(game.save, "sedalia", 1)
	assert_null(game.screens.get_child(game.screens.get_child_count() - 1).find_child("Home", true, false), "and it opens on a clue, not on where every one of them lives")


func test_the_chart_and_the_help_fit_every_screen_over_a_fight() -> void:
	for size: Vector2i in [Vector2i(720, 1560), Vector2i(1560, 720), Vector2i(827, 720), Vector2i(720, 800)]:
		var port := SubViewport.new()
		port.size = size
		add_child_autofree(port)
		var view := LillomonBattleView.new()
		view.texts = game.texts
		port.add_child(view)
		view.start(LillomonBattle.new([LillomonMonster.new("acequion", 40)], [LillomonMonster.new("campanaria", 30)], true, 0, {}), "")
		for open: Callable in [view._open_elements, view._open_help]:
			open.call()
			await wait_process_frames(4)
			var panel: Control = view._overlay.find_children("*", "PanelContainer", true, false)[0]
			assert_true(Rect2(Vector2.ZERO, size).encloses(panel.get_global_rect()), "%s at %s" % [open.get_method(), size])
			assert_gt(panel.get_global_transform().get_scale().y, 0.7, "%s at %s stays readable" % [open.get_method(), size])


func test_a_touch_on_the_foe_s_plate_opens_the_chart_with_its_elements_marked() -> void:
	var view: LillomonBattleView = game.battle_view
	view.texts = game.texts
	view.start(LillomonBattle.new(_strong(), [LillomonMonster.new("campanaria", 30)], true, 0, {}), "")
	await wait_process_frames(2)
	var touch := InputEventMouseButton.new()
	touch.button_index = MOUSE_BUTTON_LEFT
	touch.pressed = true
	view._sides.foe.box.gui_input.emit(touch)
	assert_null(view._overlay, "nothing on the press: its release would land on the list")
	touch.pressed = false
	view._sides.foe.box.gui_input.emit(touch)
	var chart: Control = view._overlay.find_child("ElementChart", true, false)
	var marked: Array = LillomonElements.BEATS.keys().filter(func(e: String) -> bool: return chart.find_child(e, true, false).has_meta("marked"))
	marked.sort()
	assert_eq(marked, ["luz", "viento"])
	var hurts: Node = view._overlay.find_child("HurtsFoe", true, false)
	assert_not_null(hurts, "and what hits it hard over it")
	assert_eq(hurts.get_child_count(), 1 + LillomonElements.loses_to(["viento", "luz"]).size())
	view.back()
	view._busy = true
	view._open_elements()
	assert_null(view._overlay, "not while a turn is told")
	view._busy = false
	view.visible = false


func test_a_place_says_how_many_of_its_lillomon_have_been_met() -> void:
	game.save.party = [LillomonMonster.new("ciguin", 5)]
	game.save.flags["rival"] = true
	game.save.map = "humedal"
	game.save.at = Vector2i(10, 2)
	game.save.note_owned()
	game.save.meet("nocturcio")
	game.save.meet("murallon")
	game._enter_world()
	assert_eq(game.banner.lines(), [game.texts.t("map_humedal"), "Coslada", game.texts.t("place_met") % [2, 5]],
		"the night's and the rare one are counted, never named")
	game.save.map = "casco"
	game.save.at = Vector2i(22, 5)
	game._enter_world()
	assert_eq(game.banner.lines(), [game.texts.t("map_casco"), "Coslada"], "a place with no grass has no count")


func test_the_chart_of_elements_opens_from_the_team_and_from_a_fight() -> void:
	game.save.party = _strong()
	game.screens.show_team(game.save)
	_team_button_saying(game.texts.t("elements")).pressed.emit()
	var chart: Control = game.screens.get_child(game.screens.get_child_count() - 1).find_child("ElementChart", true, false)
	for element: String in LillomonElements.BEATS:
		for half: Array in [["Beats", LillomonElements.beats([element])], ["LosesTo", LillomonElements.loses_to([element])]]:
			var said: Array = chart.find_child(element, true, false).get_node(NodePath(half[0])).find_children("*", "Label", true, false).map(
				func(l: Label) -> String: return l.text)
			assert_eq(said, half[1].map(func(e: String) -> String: return game.texts.t("element_" + e)), "%s %s" % [element, half[0]])
	var ring: Control = chart.find_child("Tempers", true, false)
	for one: String in LillomonElements.TEMPERAMENTS:
		var badge: Control = ring.find_child(one, true, false)
		var beaten: Control = ring.find_child(LillomonElements.TEMPERAMENTS[one], true, false)
		var said: Control = ring.find_child(one + "Beats", true, false)
		assert_almost_eq(said.position + said.size / 2.0, (badge.position + badge.size / 2.0 + beaten.position + beaten.size / 2.0) / 2.0, Vector2(4, 4), "%s beats is said between the two" % one)
	game._enter_world()
	game._back()
	assert_not_null(_team_button_saying(game.texts.t("elements")), "back to the team")
	game.screens.close()
	var battle := LillomonBattle.new(game.save.party, [LillomonMonster.new("ciguin", 3)], true, 0, game.save.bag)
	game.battle_view.texts = game.texts
	game.battle_view.start(battle, "")
	await get_tree().process_frame
	game.battle_view._open_help()
	for b: Button in game.battle_view._overlay.find_children("*", "Button", true, false):
		if b.text == game.texts.t("elements"):
			b.pressed.emit()
			break
	assert_not_null(game.battle_view._overlay.find_child("ElementChart", true, false))
	game.battle_view.back()
	assert_null(game.battle_view._overlay, "and back closes it")
	game.battle_view.visible = false


## A wild `species` at `level` caught with the team full, all at level 12 but one at 9, and the box
## holding a lucerna. Ends with the fight over and everything told, or asked.
func _catch(species: String, level: int) -> LillomonMonster:
	game.save.party = ["ciguin", "liebarro", "latacol", "cardillo", "chispin"].map(func(id: String) -> LillomonMonster:
		return LillomonMonster.new(id, 12))
	game.save.party[3].level = 9
	game.save.party[3].hp = game.save.party[3].max_hp()
	game.save.box = [LillomonMonster.new("lucerna", 4)]
	game.save.note_owned()
	game.save.captures = 5
	game.save.flags["rival"] = true
	game.save.flags["rematch"] = true
	game.screens.close()
	game._enter_world()
	game._fight(LillomonMonster.new(species, level), true, "")
	await _play(func() -> bool: return game.battle_view.visible and not game.battle_view._busy)
	var battle: LillomonBattle = game.battle_view.battle
	battle.caught = battle.foe
	battle.caught.hp = 0
	game.battle_view._end(true, false)
	await _play(func() -> bool: return _free() or (game.dialog.asking and game.dialog._index == game.dialog._lines.size() - 1))
	assert_eq(_put_away().box.size(), 2, "the capture is kept before any question")
	return battle.caught


## A cangrillo, which the player never had, caught with the team full, and the question answered.
func _catch_with_a_full_team(answer: int) -> LillomonMonster:
	var caught: LillomonMonster = await _catch("cangrillo", 3)
	assert_eq(game.dialog._lines, ["%s %s" % [game.texts.t("swap_ask") % caught.name(), game.texts.t("swap_worn")]],
		"it comes at no health, and the question says so")
	game.dialog.answer(answer)
	await get_tree().process_frame
	return caught


func test_the_swap_is_offered_only_for_a_new_species_or_a_stronger_creature() -> void:
	for case: Array in [["cangrillo", 3, true, "a species never had"], ["ciguin", 10, true, "above the lowest of the team"],
			["ciguin", 9, false, "one more, no better than the lowest"]]:
		await _catch(case[0], case[1])
		assert_eq(game.dialog.asking, case[2], case[3])
		if game.dialog.asking:
			game.dialog.answer(1)
			await _play(_free)


func test_a_controller_starts_on_the_team_with_a_newcomer_in_hand() -> void:
	game.keys.active = true
	var newcomer: LillomonMonster = await _catch_with_a_full_team(0)
	await wait_process_frames(3)
	var held := get_viewport().gui_get_focus_owner() as Button
	assert_not_null(held)
	held.pressed.emit()
	assert_eq(game.save.party[0], newcomer, "A swaps it with the first of the team")
	assert_eq(game.save.box[0].species, "lucerna", "and no two places of the box")
	game._back()
	await _play(_free)
	game.keys.active = false


func test_a_capture_with_the_team_full_may_be_swapped_in_at_once() -> void:
	var newcomer: LillomonMonster = await _catch_with_a_full_team(0)
	assert_true(game.screens.visible, "the box, with the newcomer picked up")
	assert_false(game.pad.visible)
	var out: LillomonMonster = game.save.party[2]
	game.screens._move(game.save, ["box", 1], ["team", 2])
	game._back()
	await _play(_free)
	assert_false(game.screens.visible, "back goes to the world, not to the team")
	assert_true(game.pad.visible)
	assert_eq(game.save.party[2], newcomer)
	assert_eq(game.save.box[1], out)
	var kept := LillomonSave.load_from()
	assert_eq(kept.party[2].species, "cangrillo", "and it is saved")
	assert_eq(kept.party.size() + kept.box.size(), 7, "nobody lost, nobody twice")


func test_a_no_leaves_the_capture_in_the_box() -> void:
	var newcomer: LillomonMonster = await _catch_with_a_full_team(1)
	await _play(_free)
	assert_false(game.screens.visible)
	assert_eq(game.save.box[1], newcomer)
	assert_true(game.pad.visible)


func test_the_list_of_games_tells_them_apart() -> void:
	var played := LillomonSave.new()
	played.party = [LillomonMonster.new("ciguin", 9)]
	played.map = "realsitio"
	played.played = 11520.0
	game.screens.show_slots([played, LillomonSave.new(), LillomonSave.new()])
	var said: Array = game.screens.find_children("*", "Label", true, false).map(func(l: Label) -> String: return l.text)
	assert_has(said, game.texts.t("map_realsitio"))
	assert_has(said, "3 h 12 min · " + game.texts.t("difficulty_normal"))
	assert_eq(LillomonSave.from_dict({"party": [LillomonMonster.new("ciguin", 9).to_dict()]}).played, 0.0, "a game from before the time was kept reads 0")


## Past the first stamp on day `day`, with only the trainer of the Humedal and the first of La Cañada beaten.
func _past_the_stamp(day: int) -> void:
	game.screens.close()
	game.today = day
	game.save.party = _strong()
	game.save.stamps = ["pano"]
	game.save.flags = {"rival": true, "rematch": true, "sanfer": true, "beat_pescador": true, "beat_entrenador_1": true, "beat_hilaria": true}
	game.save.map = "humedal"
	game.save.at = Vector2i(10, 2)
	game._enter_world()


## Speaks to today's trainer and plays the fight, made easy to win or impossible, until it is all said.
func _rematch(win: bool, watch := Callable()) -> void:
	var id: String = game._rematch_today()
	_talk_to(LillomonMaps.trainers()[id], id)
	var ready := [false]
	await _play(func() -> bool:
		if game.battle_view.visible and game.battle_view.battle != null and not ready[0]:
			ready[0] = true
			for m: LillomonMonster in game.battle_view.battle.foes if win else game.save.party:
				m.hp = 1
			if not win:
				for m: LillomonMonster in game.battle_view.battle.foes:
					m.level = 50
					m.restore()
		if watch.is_valid():
			watch.call()
		return ready[0] and _free(), "lagarroca", 20000)


func test_a_beaten_trainer_asks_for_a_rematch_once_a_day() -> void:
	_past_the_stamp(100)
	var first: String = game._rematch_today()
	assert_true(first in ["pescador", "entrenador_1"])
	var where: String = LillomonMaps.trainers()[first]
	assert_string_contains(game.goal.text, game.texts.t("goal_mejorada"), "the road goes on")
	assert_string_contains(game.goal.text, game.texts.t("goal_rematch") % [game.texts.t("name_" + first), game.texts.t("map_" + where)])
	game._travel(where, Vector2i(10, 2), "down")
	await _play(_free)
	assert_true(game.world.marked(first))
	await _rematch(true)
	assert_eq(_asked, 1, "they ask, as always")
	assert_eq(game.save.money, game.REMATCH_PRIZE)
	assert_false(game.world.marked(first))
	assert_false(game.goal.text.contains("\n"), "the line goes with it")
	_talk_to(where, first)
	assert_eq(game.dialog._lines, game.texts.saying(first + "_after", 0), "again only somebody who talks")
	await _play(_free)
	assert_eq(game.save.money, game.REMATCH_PRIZE)
	# The day turns with the game open.
	game.today = 101
	game._stepped(game.world.player_at)
	assert_ne(game._rematch_today(), "")
	assert_string_contains(game.goal.text, "\n")
	game.save.stamps = []
	assert_eq(game._rematch_today(), "", "without the stamp nobody asks")


func test_a_lost_or_declined_rematch_leaves_them_waiting() -> void:
	_past_the_stamp(200)
	var id: String = game._rematch_today()
	_talk_to(LillomonMaps.trainers()[id], id)
	await _until_asked()
	game.dialog._answers.get_child(1).pressed.emit()
	await _play(_free)
	assert_eq(game._rematch_today(), id, "not now spends nothing")
	await _rematch(false)
	assert_eq(game._rematch_today(), id, "nor does a loss")
	assert_eq(game.save.money, 0)
	assert_false(game.save.worn_out())
	await _rematch(true)
	assert_eq(game._rematch_today(), "", "it can be won the same day")


func test_a_rematch_is_won_paid_and_spent_in_one_save_however_it_is_cut() -> void:
	_past_the_stamp(300)
	game.save.party[0].xp = 0
	game._keep()
	var wrong := []
	var moments := [0, 0]
	await _rematch(true, func() -> void:
		var kept := _put_away()
		var spent := not kept.rematch_due(300)
		moments[int(spent)] += 1
		var taught: bool = kept.lead().xp > 0 or kept.party[1].xp > 0 or kept.lead().level > 40
		if kept.money != (game.REMATCH_PRIZE if spent else 0) or taught != spent:
			wrong.append(kept.to_dict()))
	assert_eq(wrong, [])
	assert_gt(moments[0], 5, "the fight was watched")
	assert_gt(moments[1], 2, "and the words after it")


## A game as version 0.15 wrote it: the first stamp held, standing on the Vega at its south fence.
func _game_of_0_15() -> LillomonSave:
	var written: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://tests/fixtures/save_0_15.json"))
	return LillomonSave.from_dict(written)


func test_a_game_saved_by_0_15_with_the_first_stamp_loads_whole() -> void:
	var save := _game_of_0_15()
	assert_eq(save.map, "vega")
	assert_eq(save.at, Vector2i(10, 22), "where it was left")
	assert_eq(save.stamps, ["pano"])
	assert_eq(save.party.map(func(m: LillomonMonster) -> String: return m.species), ["pinzarro", "parlanchon", "cabrasa", "cigona", "latacol"])
	assert_eq(save.party[0].techniques(), ["chorro", "chatarrazo", "rociada"], "the techniques picked for it")
	assert_eq(save.box.size(), 6)
	assert_eq(save.money, 345)
	assert_eq(save.difficulty, "hard")
	assert_eq(int(save.bag[LillomonItems.TORTILLA]), 2)
	assert_eq([save.rest_map, save.rest_at], ["realsitio", Vector2i(20, 16)])
	assert_true(save.flags.get("beat_hilaria", false) and save.flags.get("opened_zarza_canada", false))
	assert_eq(save.seen.size(), 17)
	assert_false(save.mend(), "nothing to put right")


func test_the_minimap_follows_the_player_and_opens_the_map_of_the_corredor() -> void:
	game.save = _game_of_0_15()
	game._continue()
	await _play(_free)
	await get_tree().process_frame
	assert_true(game.minimap.visible, "the minimap is up on the map")
	assert_eq(game.minimap.map, "vega")
	assert_eq(game.minimap.player, game.world.player_at)
	assert_true(game.save.flags.get(LillomonAtlas.SEEN + "vega", false), "the place is kept as seen")
	game._tell("…")
	await get_tree().process_frame
	await get_tree().process_frame
	assert_false(game.minimap.visible, "and out of the way of whoever speaks")
	await _play(_free)
	game.minimap.pressed.emit()
	await get_tree().process_frame
	assert_true(game.screens.visible, "a tap on it opens the map of the Corredor")
	var sheet: LillomonAtlasSheet = game.screens.find_child("Sheet", true, false)
	assert_not_null(sheet)
	assert_eq(sheet.here, "vega")
	assert_true(sheet.seen.has("realsitio") and sheet.seen.has("granja"))
	assert_false(game.minimap.visible)
	game.screens.back()
	await _play(_free)
	await get_tree().process_frame
	assert_false(game.screens.visible, "and back closes it")
	assert_true(game.minimap.visible)
	game.screens.show_pass(game.save)
	game.screens.show_atlas(game.save)
	game.screens.back()
	assert_true(game.screens.visible, "from the pass, back goes to the pass and the screens stay up")


## The leader whose stamp is the last this version holds, and the map she or he stands on.
func _last_leader() -> Array:
	for map: String in LillomonMaps.MAPS:
		for n: Dictionary in LillomonMaps.MAPS[map].npcs:
			if n.get("stamp", "") == game.STAMPS[-1]:
				return [map, n]
	return []


func test_a_game_of_0_15_walks_on_to_the_second_stamp() -> void:
	game.screens.close()
	game.save = _game_of_0_15()
	game._enter_world()
	await _play(_free)
	assert_string_contains(game.goal.text, game.texts.t("goal_mejorada"), "the first stamp now sends down the river")
	assert_true(LillomonMaps.walkable("vega", game.save.at) and LillomonMaps.npc_at("vega", game.save.at + Vector2i.DOWN).is_empty(), "nobody stands in its way any more")
	var out := LillomonMaps.exit_at("vega", Vector2i(31, 13))
	assert_true(LillomonMaps.exit_open(out, game.save.stamps))
	game._travel(out.to, Vector2i(out.land[0], out.land[1]), "down")
	await _play(_free)
	assert_eq(game.save.map, "lagunas")
	game._travel("mejorada", Vector2i(10, 1), "down")
	await _play(_free)
	assert_string_contains(game.goal.text, game.texts.t("goal_stamp2"), "in town, the goal is its stamp")
	assert_true(game.save.flags.get(LillomonAtlas.SEEN + "lagunas", false) and game.save.flags.get(LillomonAtlas.SEEN + "mejorada", false))
	assert_eq(LillomonAtlas.way("mejorada", "taller"), ["mejorada", "catedral", "cripta", "taller"])
	game.save.stamps.append("chatarra")
	game._show_goal()
	assert_string_contains(game.goal.text, game.texts.t("goal_torrejon"), "the second stamp sends over the iron bridge")
	game._travel("torrejon", Vector2i(21, 22), "up")
	await _play(_free)
	assert_string_contains(game.goal.text, game.texts.t("goal_stamp3"))


func test_the_crypt_puts_its_drums_back_until_it_is_crossed() -> void:
	game.screens.close()
	game.save.party = [LillomonMonster.new("cangrillo", 13)]
	game.save.stamps = ["pano"]
	game.save.flags = {"rival": true, "rematch": true, "sanfer": true}
	game.save.map = "catedral"
	game.save.at = Vector2i(9, 8)
	game._enter_world()
	await _play(_free)
	game._travel("cripta", Vector2i(2, 2), "right")
	await _play(func() -> bool: return game.dialog.visible)
	assert_eq(game.dialog._lines, [game.texts.t("closed_no_air")], "the first time down, the room says what it does")
	await _play(_free)
	var drum: Dictionary = LillomonMaps.obstacles("cripta")[0]
	var mine: LillomonMonster = game.save.party[0]
	assert_true(LillomonField.open(game.save, drum, LillomonField.openers(game.save.party, drum)[0]))
	var left: int = mine.aliento
	assert_lt(left, mine.max_aliento())
	for i in 12:
		game._stepped(game.world.player_at)
	assert_eq(mine.aliento, left, "walking down here gives no breath back")
	game._travel("catedral", Vector2i(9, 8), "left")
	await _play(func() -> bool: return game.dialog.visible)
	assert_eq(game.dialog._lines, [game.texts.t("closed_put_back")])
	await _play(_free)
	assert_false(game.save.flags.has(LillomonMaps.OPENED + str(drum.id)), "left by the way in, the drum is back")
	game._travel("cripta", Vector2i(2, 2), "right")
	await _play(_free)
	assert_false(game.dialog.visible, "told once")
	assert_true(game.world.people.has(str(drum.id)), "and it is seen in its place again")
	for o: Dictionary in LillomonMaps.obstacles("cripta"):
		game.save.flags[LillomonMaps.OPENED + str(o.id)] = true
	game._travel("taller", Vector2i(2, 7), "right")
	await _play(_free)
	game._travel("cripta", Vector2i(10, 6), "left")
	await _play(_free)
	game._travel("catedral", Vector2i(9, 8), "left")
	await _play(_free)
	assert_true(game.save.flags.get(LillomonMaps.OPENED + str(drum.id), false), "crossed once, it stays open")
	assert_true(LillomonSave.load_from().flags.get(LillomonMaps.CROSSED + "cripta", false), "and that is saved")


func test_no_leader_closes_the_story_and_every_stamp_has_its_mark() -> void:
	var last := _last_leader()
	var map: String = last[0]
	var leader: Dictionary = last[1]
	game.screens.close()
	game.save.party = [LillomonMonster.new("murallon", 58), LillomonMonster.new("cardonal", 58)]
	game.save.stamps = game.STAMPS.filter(func(s: String) -> bool: return s != "" and s != leader.stamp)
	game.save.flags = {"rival": true, "rematch": true, "sanfer": true}
	for id: String in leader.get("needs", []):
		game.save.flags["beat_" + id] = true
	game._enter_world()
	_talk_to(map, leader.id)
	await _play(func() -> bool: return game.battle_view.visible)
	assert_eq(game.battle_view.scene, leader.get("scene", game.LEADER_SCENE), "the leader fights in her or his own hall")
	game.screens.close()
	await _play(func() -> bool: return game.save.stamps.has(leader.stamp) and _free(), "lagarroca", 12000)
	assert_false(game.screens.visible, "no leader closes the story: it ends under the clock")
	assert_eq(game.save.stamps.back(), leader.stamp)
	assert_eq(game.save.stamps.size(), game.STAMPS.filter(func(s: String) -> bool: return s != "").size())
	_talk_to(map, leader.id)
	await _play(func() -> bool: return game.dialog.visible)
	assert_false(game.battle_view.visible or game.screens.visible, "beaten, the leader has a line and does not fight")
	await _play(_free)
	assert_eq(LillomonSave.load_from().stamps.back(), leader.stamp, "and it is saved")
	for stamp: String in game.STAMPS:
		if stamp != "":
			assert_true(ResourceLoader.exists("res://assets/stamps/%s.png" % stamp), "%s has its mark for the pass" % stamp)
			assert_ne(game.texts.t("stamp_" + stamp), "stamp_" + stamp)


func test_a_trainer_of_a_leader_s_grade_warns_first_and_a_loss_costs_nothing() -> void:
	game.screens.close()
	game.save = _game_of_0_15()
	game.save.party = [LillomonMonster.new("ciguin", 3)]
	game.save.box = []
	game._enter_world()
	await _play(_free)
	var money: int = game.save.money
	var asked_before := _asked
	_talk_to("trebol", "amaya")
	await _play(func() -> bool: return game.dialog.asking and game.dialog._index == game.dialog._lines.size() - 1)
	assert_true(game.dialog._lines.has(game.texts.t("grade_warning")), "the warning comes before the question")
	var stood: Vector2i = game.save.at
	game.dialog.answer(1)
	await _play(_free)
	assert_false(game.battle_view.visible, "said no, there is no fight")
	assert_eq(_asked, asked_before)
	_talk_to("trebol", "amaya")
	await _play(func() -> bool: return game.battle_view.visible)
	assert_true(game.battle_view.battle.smart, "she plays with her head, as a leader does")
	assert_eq(game.battle_view.battle.foes.size(), 4)
	assert_eq(game.battle_view.battle.foes.back().level, LillomonMaps.LEADER_BASE + LillomonMaps.LEADER_STEP + game.GRADE_OVER, "with one stamp held she stands with the second leader")
	assert_eq(game.battle_view.scene, LillomonMaps.scene("realsitio"), "in the street, not in a hall")
	await _play(func() -> bool: return not game.battle_view.visible and game.dialog.visible)
	assert_eq(game.dialog._lines, game.texts.saying("amaya_won", 0), "she won")
	await _play(_free)
	assert_eq([game.save.map, game.save.at], ["trebol", stood], "the game stays where it stood")
	assert_eq(game.save.party[0].hp, game.save.party[0].max_hp(), "with its team healed")
	assert_eq(game.save.money, money)
	assert_false(game.save.flags.get("beat_amaya", false))
	assert_eq(LillomonSave.load_from().party[0].hp, game.save.party[0].max_hp(), "and that is saved")
	game.save.party = [LillomonMonster.new("murallon", 60), LillomonMonster.new("acequion", 60)]
	_talk_to("trebol", "amaya")
	await _play(func() -> bool: return game.battle_view.visible)
	await _play(_free)
	assert_true(game.save.flags.get("beat_amaya", false))
	assert_gt(game.save.money, money)
	game.screens.show_pass(game.save)
	await get_tree().process_frame
	var pins: Label = game.screens.find_child("Pins", true, false)
	assert_not_null(pins, "the pass counts the gang's pins")
	assert_string_contains(pins.text, "Amaya")
	assert_string_contains(pins.text, "1")


func test_amaya_hands_over_the_gift_box_once_and_a_game_that_had_beaten_her_gets_it_at_the_next_talk() -> void:
	game.screens.close()
	game.save = _game_of_0_15()
	game.save.party = [LillomonMonster.new("murallon", 60), LillomonMonster.new("acequion", 60)]
	game.save.box = []
	game._enter_world()
	await _play(_free)
	_talk_to("trebol", "amaya")
	await _play(func() -> bool: return game.battle_view.visible)
	assert_true(game.battle_view.battle.foes.any(func(m: LillomonMonster) -> bool: return LillomonBestiary.base_of(m.species) == "regalin"), "she fights with one herself")
	await _play(_free)
	assert_true(game.save.flags.get("brought_amaya", false))
	assert_eq(game.save.party.size(), 3)
	assert_eq(game.save.party[2].species, "regalin")
	assert_eq(game.save.party[2].level, game.BROUGHT_LEVEL)
	assert_true(game.save.caught.has("regalin"), "and it counts as owned")
	assert_eq(LillomonSave.load_from().party.size(), 3, "saved with it")
	_talk_to("trebol", "amaya")
	await _play(_free)
	assert_eq(game.save.party.size() + game.save.box.size(), 3, "once in a game")
	game.save.party = []
	for i in LillomonSave.PARTY_MAX:
		game.save.party.append(LillomonMonster.new("murallon", 60))
	game.save.box = []
	game.save.flags.erase("brought_amaya")
	_talk_to("trebol", "amaya")
	await _play(func() -> bool: return game.dialog.visible)
	assert_eq(game.dialog._lines, game.texts.lines("amaya_brings"), "beaten before the box existed, she has it ready")
	await _play(_free)
	assert_false(game.battle_view.visible)
	assert_eq(game.save.party.size(), LillomonSave.PARTY_MAX)
	assert_eq(game.save.box.map(func(m: LillomonMonster) -> String: return m.species), ["regalin"], "with a full team it goes to the box")


func test_a_step_of_one_fight_s_attack_does_nothing_in_the_next_fight() -> void:
	game.save.party = [LillomonMonster.new("ciguin", 12)]
	game.save.flags["rival"] = true
	game._enter_world()
	game._fight(LillomonMonster.new("liebarro", 2), true, "")
	await get_tree().process_frame
	var view: LillomonBattleView = game.battle_view
	var old: Control = view._sides.mine.sprite
	view._act("mine", [[view.WINDUP, 0.2], [view._lunge.bind("mine", 1.0), 0.0], [view.STRIKE, 0.2]])
	view._build("")
	await get_tree().process_frame
	assert_false(is_instance_valid(old), "the first fight's picture is gone")
	var rest: Texture2D = view._sides.mine.sprite.texture
	await get_tree().create_timer(0.6).timeout
	assert_eq(view._sides.mine.sprite.texture, rest, "the new fight's creature is not put into the old one's poses")
	view._lunge("nobody", 1.0)
	assert_engine_error_count(0)


func test_a_rematch_lost_to_a_trainer_of_a_leader_s_grade_costs_nothing_either() -> void:
	game.screens.close()
	game.save = _game_of_0_15()
	for flag: String in game.save.flags.keys():
		if flag.begins_with("beat_"):
			game.save.flags.erase(flag)
	game.save.flags["beat_amaya"] = true
	game.save.flags["brought_amaya"] = true
	game.save.party = [LillomonMonster.new("ciguin", 3)]
	game.save.box = []
	game._enter_world()
	await _play(_free)
	assert_eq(game._rematch_today(), "amaya", "the only one beaten asks today")
	var money: int = game.save.money
	_talk_to("trebol", "amaya")
	await _play(func() -> bool: return game.battle_view.visible)
	var stood: Vector2i = game.save.at
	await _play(func() -> bool: return not game.battle_view.visible and game.dialog.visible)
	assert_eq(game.dialog._lines, game.texts.lines("rematch_won"), "she won again")
	await _play(_free)
	assert_eq([game.save.map, game.save.at], ["trebol", stood], "the game stays where it stood")
	assert_eq(game.save.party[0].hp, game.save.party[0].max_hp(), "with its team healed")
	assert_eq(game.save.money, money)
	assert_eq(game._rematch_today(), "amaya", "and she still asks today")


func test_the_fourth_leader_gives_the_bike_and_under_the_sky_a_step_takes_half_the_time() -> void:
	game.screens.close()
	game.save.party = [LillomonMonster.new("acequion", 45), LillomonMonster.new("hornazo", 45)]
	game.save.stamps = ["pano", "chatarra", "maqueta"]
	game.save.flags = {"rival": true, "rematch": true, "sanfer": true, "beat_becario": true, "beat_senalera": true}
	game._enter_world()
	assert_false(game.world.riding)
	game.world.show_map("paracuellos", Vector2i(10, 6), "down")
	var on_foot: float = game.world.step_seconds()
	_talk_to("control", "amparo")
	await _play(func() -> bool: return game.save.flags.get("has_bici", false) and not game.battle_view.visible and not game.dialog.visible and not game.world.locked)
	assert_true(game.save.stamps.has("cantil"))
	assert_true(game.save.flags.get("has_bici", false), "the stamp comes with the bike")
	assert_true(game.world.riding)
	assert_eq(game.world.step_seconds(), game.world.STEP_SECONDS, "indoors a step is a walking one, bike or not")
	game.world.show_map("paracuellos", Vector2i(10, 6), "down")
	assert_almost_eq(game.world.step_seconds(), on_foot * game.world.BIKE_PACE, 0.0001, "under the sky it takes half the time")
	assert_true(LillomonSave.load_from().flags.get("has_bici", false), "and the bike is saved")
	game.world.riding = false
	game._enter_world()
	assert_true(game.world.riding, "a game continued rides at once")


func test_the_fifth_leader_gives_the_lantern_and_the_archaeologist_lets_its_holder_down() -> void:
	game.screens.close()
	game.save.party = [LillomonMonster.new("acequion", 50), LillomonMonster.new("hornazo", 50)]
	game.save.stamps = ["pano", "chatarra", "maqueta", "cantil"]
	game.save.flags = {"rival": true, "rematch": true, "sanfer": true, "has_bici": true, "beat_opositor": true, "beat_doctoranda": true}
	game._enter_world()
	var mouth := LillomonMaps.exit_at("complutum", Vector2i(14, 15))
	assert_eq(mouth.to, "galerias")
	assert_false(LillomonMaps.exit_open(mouth, game.save.stamps), "nobody goes down without a light")
	var marga := LillomonMaps.npc("complutum", "arqueologa")
	assert_eq(game.says(marga, game.save.stamps), "arqueologa")
	_talk_to("claustro", "fulgencio")
	await _play(func() -> bool: return game.save.flags.get("has_linterna", false) and not game.battle_view.visible and not game.dialog.visible and not game.world.locked)
	assert_true(game.save.stamps.has("claustro"))
	assert_true(game.save.flags.get("has_linterna", false), "the stamp comes with the lantern")
	assert_true(LillomonMaps.exit_open(mouth, game.save.stamps))
	assert_eq(game.says(marga, game.save.stamps), "arqueologa_luz", "and she says so")
	for language: String in ["es", "en"]:
		for key: String in ["arqueologa", "arqueologa_2", "arqueologa_luz", "arqueologa_luz_2", "got_linterna", "road_needs_linterna", "road_needs_bici"]:
			assert_ne(LillomonTexts.for_language(language).t(key), key)
	game.world.show_map("galerias", Vector2i(3, 2), "down")
	assert_true(LillomonMaps.dark("galerias"))
	assert_not_null(game.world.player.get_node_or_null("Shade"), "in the galleries only the round of the lantern is seen")
	game.world.show_map("complutum", Vector2i(14, 14), "up")
	assert_null(game.world.player.get_node_or_null("Shade"), "and under the sky there is no dark to light")


func test_the_map_of_the_corredor_turns_its_sheets() -> void:
	game.screens.close()
	game.save.party = [LillomonMonster.new("acequion", 30)]
	game.save.stamps = ["pano", "chatarra", "maqueta", "cantil"]
	game.save.flags = {"rival": true, "rematch": true, "sanfer": true, "has_bici": true}
	for map: String in ["granja", "casa", "valleaguado", "torrejon", "garena", "alcala"]:
		game.save.flags[LillomonAtlas.SEEN + map] = true
	game.save.map = "valleaguado"
	game.screens.show_atlas(game.save)
	await wait_process_frames(2)
	var sheet: LillomonAtlasSheet = game.screens.find_child("Sheet", true, false)
	assert_eq(sheet.page, 0, "the sheet opened is the one the player is on")
	var tabs: Node = game.screens.find_child("Sheets", true, false)
	assert_not_null(tabs, "another sheet is offered once the game has been to a place on it")
	assert_eq(tabs.get_child_count(), 2)
	assert_true(tabs.get_child(0).disabled, "the one on show cannot be chosen again")
	tabs.get_child(1).pressed.emit()
	await wait_process_frames(2)
	sheet = game.screens.find_child("Sheet", true, false)
	assert_eq(sheet.page, 1, "choosing the other draws the places of Alcalá")
	game.screens.close()
	game.save.flags.erase(LillomonAtlas.SEEN + "garena")
	game.save.flags.erase(LillomonAtlas.SEEN + "alcala")
	game.save.stamps = ["pano"]
	game.screens.show_atlas(game.save)
	await wait_process_frames(2)
	assert_null(game.screens.find_child("Sheets", true, false), "a game that has only seen one sheet is offered no other")
	game.screens.close()


func test_water_is_fished_only_with_the_rod_and_by_somebody_on_their_feet() -> void:
	game.screens.close()
	game.save.party = [LillomonMonster.new("acequion", 50), LillomonMonster.new("hornazo", 50)]
	game.save.stamps = ["pano", "chatarra", "maqueta", "cantil", "claustro", "yeso"]
	game.save.flags = {"rival": true, "rematch": true, "sanfer": true, "has_bici": true, "has_linterna": true}
	game._enter_world()
	game._travel("ermita", Vector2i(11, 4), "left")
	await _play(_free)
	assert_eq(LillomonMaps.tile("ermita", Vector2i(10, 4)), "w", "from the bridge the player faces the river")
	game.world.interact()
	await _play(func() -> bool: return game.dialog.visible)
	assert_eq(game.dialog._lines, [game.texts.t("fish_no_rod")], "without the rod, water is only water")
	await _play(_free)
	game.save.flags["has_cana"] = true
	for m: LillomonMonster in game.save.party:
		m.hp = 0
	game.world.interact()
	await _play(func() -> bool: return game.dialog.visible)
	assert_eq(game.dialog._lines, [game.texts.t("tired")], "nobody worn out casts")
	await _play(_free)
	assert_false(game.battle_view.visible)
	for m: LillomonMonster in game.save.party:
		m.hp = m.max_hp()
	game.world.interact()
	await _play(func() -> bool: return game.dialog.visible)
	assert_true(game.dialog._lines[0].begins_with(game.texts.t("fish_cast")), "with it, a cast")
	await _play(func() -> bool: return game.battle_view.visible or _free.call())
	for language: String in ["es", "en"]:
		for key: String in ["fish_no_rod", "fish_cast", "fish_none", "fish_bite", "fish_nothing", "got_cana", "road_needs_yeso"]:
			assert_ne(LillomonTexts.for_language(language).t(key), key)


func test_the_baby_s_fight_hurts_rewards_and_traps_nobody() -> void:
	game.screens.close()
	game.save.party = [LillomonMonster.new("acequion", 36), LillomonMonster.new("hornazo", 35)]
	game.save.party[1].hp = 7
	game.save.stamps = ["pano", "chatarra", "maqueta", "cantil", "claustro", "yeso"]
	game.save.flags = {"rival": true, "rematch": true, "sanfer": true, "has_bici": true, "has_linterna": true, "has_cana": true}
	game._enter_world()
	game._travel("chalet", Vector2i(7, 7), "up")
	await _play(_free)
	var baby := LillomonMaps.npc("chalet", "bebe")
	assert_false(baby.has("team"), "the baby has no team to beat")
	assert_false(LillomonMaps.trainers().has("bebe"), "and is nobody's rematch")
	var before := JSON.stringify(game.save.to_dict())
	for answer: int in [0, 1, 0]:
		game.world.interact()
		await _play(func() -> bool: return game.dialog.asking and game.dialog._index == game.dialog._lines.size() - 1)
		assert_true(game.dialog._portrait.texture.resource_path.ends_with("portraits/parlotin.png"), "its Parlotín is shown")
		game.dialog.answer(answer)
		await get_tree().process_frame
		assert_eq(game.dialog._lines, game.texts.lines("bebe_plays" if answer == 0 else "bebe_no"))
		assert_false(game.battle_view.visible, "no fight screen opens")
		await _play(_free)
		assert_false(game.world.locked, "the player walks on")
		assert_eq(JSON.stringify(game.save.to_dict()), before, "nothing of the game has changed: no hurt, no experience, no money, no flag")
	for language: String in ["es", "en"]:
		var texts := LillomonTexts.for_language(language)
		for key: String in ["bebe", "bebe_ask", "bebe_no", "bebe_plays", "name_bebe", "parlotin_chalet", "map_chalet", "sign_chalet", "sign_pan_era", "sign_padel"]:
			assert_ne(texts.t(key), key)
		assert_eq(texts.t("map_chalet"), "Chalet Lillomon")


## Plays until the player walks again and gives every line said on the way.
func _heard() -> Array:
	var said: Array = []
	var last: Array = []
	for i in 3000:
		if _free():
			break
		if game.dialog.visible:
			if game.dialog._lines != last:
				last = game.dialog._lines.duplicate()
				said.append_array(last)
			if game.dialog.asking and game.dialog._index == game.dialog._lines.size() - 1:
				game.dialog.answer(1)
			else:
				game.dialog.advance()
		await get_tree().process_frame
	return said


func _in_the_chalet(stamps: Array, party: Array, at: Vector2i, facing: String) -> void:
	game.screens.close()
	game.save.party = party
	game.save.stamps = stamps
	game.save.flags = {"rival": true, "rematch": true, "sanfer": true, "has_bici": true, "has_linterna": true, "has_cana": true}
	game._enter_world()
	game._travel("chalet", at, facing)
	await _play(_free)


func test_the_dummy_of_the_house_goes_missing_with_the_stamp_of_meco_and_comes_along_once_handed_back() -> void:
	var six := ["pano", "chatarra", "maqueta", "cantil", "claustro", "yeso"]
	await _in_the_chalet(six, [LillomonMonster.new("acequion", 36)], Vector2i(2, 4), "up")
	assert_eq(game.save.dummy(), "", "before the stamp nothing is missing")
	var before := JSON.stringify(game.save.to_dict())
	game.world.interact()
	assert_eq(await _heard(), [], "and the sofa has nothing to say")
	assert_eq(JSON.stringify(game.save.to_dict()), before)
	for behind: Vector2i in game.BEHIND_SOFA:
		game._stepped(behind)
		assert_eq(await _heard(), [])
	assert_false(game.save.flags.has(LillomonSave.DUMMY_FOUND), "nor has standing behind it found anything")
	# A game that had already played with the baby meets the crying the next time it holds the stamp.
	game._spoken["bebe"] = 3
	await _in_the_chalet(six + ["hogaza"], [LillomonMonster.new("acequion", 36)], Vector2i(7, 7), "up")
	assert_eq(game.save.dummy(), "missing")
	game.world.interact()
	assert_eq(await _heard(), game.texts.lines("bebe_llora"))
	assert_eq(game.save.party.size(), 1, "crying gives nothing")
	game.world.interact()
	assert_eq(await _heard(), game.texts.lines("bebe_llora"), "and it cries until the dummy is back")
	game._travel("chalet", Vector2i(2, 4), "up")
	await _play(_free)
	game.world.interact()
	assert_eq(await _heard(), game.texts.lines("sofa_chupete"))
	assert_eq(game.save.dummy(), "found")
	game.world.interact()
	assert_eq(await _heard(), [game.texts.t("sofa_cogido")], "it is found once")
	game._travel("chalet", Vector2i(7, 7), "up")
	await _play(_free)
	game.world.interact()
	var said: Array = await _heard()
	assert_eq(said.slice(0, 4), game.texts.lines("bebe_vuelve"))
	assert_eq(said.slice(4), [game.texts.t("chupetoso_joins"), game.texts.t("joined") % "Chupetoso"])
	assert_eq(game.save.dummy(), "joined")
	assert_eq(game.save.party.size(), 2)
	assert_eq([game.save.party[1].species, game.save.party[1].level], ["chupetoso", 25], "it joins with no fight")
	assert_false(game.battle_view.visible)
	var kept := LillomonSave.from_dict(JSON.parse_string(JSON.stringify(game.save.to_dict())))
	assert_eq(kept.dummy(), "joined", "and it is kept")
	game.world.interact()
	said = await _heard()
	assert_eq(said.slice(0, 1), game.texts.lines("bebe_despues"), "afterwards the baby has another")
	assert_eq(said.slice(-1), game.texts.lines("bebe_no"), "and still offers its fight that is none")
	assert_eq(game.save.party.size(), 2, "one dummy comes along, not two")
	game._travel("chalet", Vector2i(2, 4), "up")
	await _play(_free)
	game.world.interact()
	assert_eq(await _heard(), [game.texts.t("sofa_pelusa")])


func test_the_dummy_is_found_by_standing_behind_the_sofa_and_goes_to_the_box_of_a_full_team() -> void:
	var full: Array = []
	for i in LillomonSave.PARTY_MAX:
		full.append(LillomonMonster.new("acequion", 36))
	await _in_the_chalet(["pano", "chatarra", "maqueta", "cantil", "claustro", "yeso", "hogaza"], full, Vector2i(1, 4), "up")
	for behind: Vector2i in game.BEHIND_SOFA:
		assert_true(LillomonMaps.walkable(game.SOFA_MAP, behind), "there is room behind the sofa")
		assert_eq(absi(behind.x - 2) + absi(behind.y - 3), 1, "right by it")
		game.save.flags.erase(LillomonSave.DUMMY_FOUND)
		game._stepped(behind)
		assert_eq(await _heard(), game.texts.lines("sofa_chupete"))
		assert_eq(game.save.dummy(), "found")
		game._stepped(behind)
		assert_eq(await _heard(), [], "standing there again says nothing")
	game._travel("chalet", Vector2i(7, 7), "up")
	await _play(_free)
	game.world.interact()
	var said: Array = await _heard()
	assert_eq(said.slice(-1), [game.texts.t("boxed") % "Chupetoso"])
	assert_eq(game.save.party.size(), LillomonSave.PARTY_MAX)
	assert_eq(game.save.box.map(func(m: LillomonMonster) -> String: return m.species), ["chupetoso"])


func test_chupetoso_is_a_gentle_dark_one_of_one_form_with_its_own_hush_and_a_dummy_it_will_not_take() -> void:
	var data: Dictionary = LillomonBestiary.SPECIES.chupetoso
	assert_eq([data.element, data.has("second"), data.evolves, data.don, data.m], ["oscuridad", false, "", "siesta", 0.1])
	assert_eq(int(data.hp) + int(data.attack) + int(data.defence) + int(data.speed), 296, "what a final form of a short line is worth")
	assert_true(LillomonBestiary.SINGULAR.has("chupetoso"))
	assert_eq(LillomonMaps.homes("chupetoso"), [], "it lives in no grass")
	for map: String in LillomonMaps.MAPS:
		for person: Dictionary in LillomonMaps.MAPS[map].npcs:
			for member: Array in person.get("team", []):
				assert_ne(member[0], "chupetoso", "nobody carries one (%s)" % person.id)
	var hush: Dictionary = LillomonTechniques.FAMILIES.chiton
	assert_eq([hush.es, hush.en, hush.of, hush.element], ["Chitón", "Hush", "chupetoso", "oscuridad"])
	assert_eq([hush.state, hush.chance], ["sofocado", [60, 70, 80]], "whoever is hushed gets no breath back")
	var grown := LillomonMonster.new("chupetoso", 50)
	assert_true(grown.learnt().has("chiton") and grown.learnt().has("sombrajo"), "its own, and the late one of its element")
	assert_false(LillomonMonster.new("chupetoso", 45).learnt().has("sombrajo"))
	var order: Array = LillomonBestiary.pages()
	assert_eq(order.find("chupetoso"), order.find("dudurrey") + 1, "its page comes after the line found before it")
	for language: String in ["es", "en"]:
		var texts := LillomonTexts.for_language(language)
		for key: String in ["page_chupetoso", "bebe_llora", "bebe_vuelve", "bebe_despues", "chupetoso_joins", "sofa_chupete", "sofa_cogido", "sofa_pelusa", "goal_chupete", "chupete_propio", "sign_chalet_sofa"]:
			assert_true(LillomonTexts.WORDS[language].has(key), "%s in %s" % [key, language])
		for key: String in ["bebe_llora", "bebe_vuelve", "bebe_despues", "page_chupetoso", "sofa_chupete"]:
			var said := " ".join(texts.lines(key)) if LillomonTexts.WORDS[language][key] is Array else texts.t(key)
			for word: String in ["hermano", "brother", "pipas", "seeds"]:
				assert_false(said.to_lower().contains(word), "%s does not say %s" % [key, word])
	var save := LillomonSave.new()
	save.stamps = ["pano", "chatarra", "maqueta", "cantil", "claustro", "yeso", "hogaza"]
	assert_ne(save.goal()[0], "goal_chupete", "the goal of the Way comes first")
	game.screens.close()
	game.save.party = [LillomonMonster.new("chupetoso", 25), LillomonMonster.new("acequion", 30)]
	game.save.bag = {"chupete": 2}
	game.screens.show_bag(game.save)
	var row: Button = null
	for b: Node in game.screens.find_children("*", "Button", true, false):
		if b is Button and b.find_children("*", "Label", true, false).any(func(l: Label) -> bool: return l.text == game.texts.t("item_chupete")):
			row = b
	assert_not_null(row)
	row.pressed.emit()
	await get_tree().process_frame
	assert_true(game.screens.find_children("*", "Label", true, false).any(func(l: Label) -> bool: return l.text == game.texts.t("chupete_propio")), "offered a dummy, it wears its own")
	game.save.party.reverse()
	game.screens.show_bag(game.save)
	for b: Node in game.screens.find_children("*", "Button", true, false):
		if b is Button and not b.is_queued_for_deletion() and b.find_children("*", "Label", true, false).any(func(l: Label) -> bool: return l.text == game.texts.t("item_chupete")):
			row = b
	row.pressed.emit()
	await get_tree().process_frame
	assert_true(game.screens.find_children("*", "Label", true, false).any(func(l: Label) -> bool: return not l.is_queued_for_deletion() and l.text == game.texts.t("only_wild_chupete")), "with another in front the dummy says what it is for")
	game.screens.close()


func test_the_cafe_s_doughnut_heals_once_a_day_and_is_no_place_to_wake() -> void:
	game.screens.close()
	game.save.party = [LillomonMonster.new("acequion", 36), LillomonMonster.new("hornazo", 35)]
	game.save.stamps = ["pano", "chatarra", "maqueta", "cantil", "claustro", "yeso"]
	game.save.flags = {"rival": true, "rematch": true, "sanfer": true, "has_bici": true, "has_linterna": true, "has_cana": true}
	game.save.rest("lossantos", Vector2i(5, 9))
	game.today = 100
	game._enter_world()
	game._travel("pan_era", Vector2i(8, 4), "up")
	await _play(_free)
	var money: int = game.save.money
	game.save.party[0].hp = 3
	game.save.party[1].hp = 0
	game.world.interact()
	await _play(func() -> bool: return game.dialog.visible)
	await _play(_free)
	assert_eq(game.save.party.map(func(m: LillomonMonster) -> int: return m.hp), game.save.party.map(func(m: LillomonMonster) -> int: return m.max_hp()), "the doughnut heals the whole team")
	assert_eq(game.save.money, money, "it is on the house")
	assert_eq([game.save.rest_map, game.save.rest_at], ["lossantos", Vector2i(5, 9)], "and the café is no place to wake at")
	game.save.party[0].hp = 3
	game.world.interact()
	await _play(func() -> bool: return game.dialog.visible)
	await _play(_free)
	assert_eq(game.save.party[0].hp, 3, "there is one a day")
	game.today = 101
	game.world.interact()
	await _play(func() -> bool: return game.dialog.visible)
	await _play(_free)
	assert_eq(game.save.party[0].hp, game.save.party[0].max_hp(), "and another the day after")
	game.save.party[0].hp = 3
	game.today = 100
	game.world.interact()
	await _play(func() -> bool: return game.dialog.visible)
	await _play(_free)
	assert_eq(game.save.party[0].hp, 3, "a clock put back brings no doughnut")
	assert_true(LillomonMaps.MAPS.pan_era.npcs.all(func(n: Dictionary) -> bool: return not n.has("shop") and not n.has("vet") and not n.has("team")), "nobody serves or fights in the café")
	for language: String in ["es", "en"]:
		for key: String in ["sign_rosquillas", "rosquilla_eaten", "rosquilla_gone", "sign_pizarra", "sign_pan_era_pan", "map_pan_era"]:
			assert_ne(LillomonTexts.for_language(language).t(key), key)


func test_the_boat_goes_on_the_river_and_a_heron_of_mist_is_seen_once() -> void:
	game.screens.close()
	game.save.party = [LillomonMonster.new("acequion", 50), LillomonMonster.new("hornazo", 50)]
	game.save.stamps = ["pano", "chatarra", "maqueta", "cantil", "claustro", "yeso", "hogaza"]
	game.save.flags = {"rival": true, "rematch": true, "sanfer": true, "has_bici": true, "has_linterna": true, "has_cana": true}
	game._enter_world()
	game._travel("riosur", Vector2i(11, 4), "down")
	await _play(_free)
	assert_false(game.world.afloat, "without the boat")
	game.world._try_step(Vector2i.DOWN)
	assert_false(game.world.moving, "the jetty ends at the water")
	game.save.flags["has_barca"] = true
	game._enter_world()
	game._travel("riosur", Vector2i(11, 4), "down")
	await _play(_free)
	assert_true(game.world.afloat)
	game.world._try_step(Vector2i.DOWN)
	assert_true(game.world.moving, "with it, onto the river")
	await _play(func() -> bool: return not game.world.moving)
	assert_eq(game.world.player_at, Vector2i(11, 5))
	assert_true(game.world.on_water() and game.world._boat.visible, "and the boat is under the player")
	assert_false(game.battle_view.visible, "nothing comes out of open water")
	game._travel("rivas", Vector2i(13, 6), "down")
	await _play(_free)
	assert_false(game.save.flags.get("saw_martinebla", false), "far from the jetty nothing shows")
	game.world._try_step(Vector2i.DOWN)
	await _play(func() -> bool: return not game.world.moving)
	game.world._try_step(Vector2i.DOWN)
	await _play(func() -> bool: return game.dialog.visible)
	assert_eq(game.dialog._lines, [game.texts.lines("saw_martinebla")[0]], "near it, the mist has a leg and an eye")
	assert_true(game.save.flags.get("saw_martinebla", false))
	await _play(_free)
	assert_eq(game.save.party.map(func(m: LillomonMonster) -> int: return m.hp), game.save.party.map(func(m: LillomonMonster) -> int: return m.max_hp()), "it is seen, and nothing else happens")
	game._travel("rivas", Vector2i(13, 7), "down")
	await _play(_free)
	game.world._try_step(Vector2i.DOWN)
	await _play(func() -> bool: return not game.world.moving)
	assert_true(_free.call(), "and it is not seen twice")
	for language: String in ["es", "en"]:
		for key: String in ["road_needs_barca", "got_tijeras", "saw_martinebla", "goal_rivas", "goal_carrizo", "stamp_carrizo", "item_tijeras", "map_riosur", "map_rivas", "map_cantiles", "map_observatorio"]:
			assert_ne(LillomonTexts.for_language(language).t(key), key)


func _at_the_last_stage(party: Array, beaten: Array) -> void:
	game.screens.close()
	game.save.party = party
	game.save.stamps = NINE.duplicate()
	game.save.flags = {"rival": true, "rematch": true, "sanfer": true, "beat_sereno": true}
	for id: String in beaten:
		game.save.flags["beat_" + id] = true
	game._enter_world()


func test_losing_in_the_last_stage_starts_it_again_from_the_square() -> void:
	_at_the_last_stage([LillomonMonster.new("chispin", 2)], ["izan_etapa", "fermin"])
	assert_eq(game.save.goal()[0], "goal_sol")
	var door := LillomonMaps.exit_at("sala_3", Vector2i(7, 1))
	assert_false(LillomonMaps.exit_open(door, game.save.stamps, game.save.flags), "her door waits for her")
	_talk_to("sala_3", "marga")
	await _play(func() -> bool: return game.world.map == "sol" and _free(), "lagarroca", 12000)
	assert_eq([game.world.map, game.world.player_at], [game.STAGE_REST[0], game.STAGE_REST[1]], "the player wakes before the medic of the square")
	for id: String in LillomonMaps.stage_fighters():
		assert_false(game.save.flags.has("beat_" + id), "%s waits again" % id)
	assert_true(game.save.flags.get("beat_sereno", false), "and nobody else's fight is undone")
	assert_false(LillomonSave.load_from().flags.has("beat_fermin"), "saved so")


func test_each_of_the_six_has_the_team_healed_and_opens_a_door() -> void:
	_at_the_last_stage([LillomonMonster.new("murallon", 80), LillomonMonster.new("acequion", 80)], ["izan_etapa", "fermin", "marga", "elvira"])
	game.save.party[1].hp = 1
	_talk_to("despacho", "presidente")
	await _play(func() -> bool: return game.save.flags.get("beat_presidente", false) and _free(), "lagarroca", 12000)
	assert_eq(game.save.party[1].hp, game.save.party[1].max_hp(), "the team is as good as new")
	assert_true(LillomonMaps.exit_open(LillomonMaps.exit_at("despacho", Vector2i(9, 1)), game.save.stamps, game.save.flags))
	assert_eq([game.save.rest_map, game.save.won_league()], ["", false], "his heal is no rest point, and the Way is not over")
	var held: int = game.save.money
	assert_gt(held, 0, "and he pays")
	game.save.flags.erase("beat_presidente")
	_talk_to("despacho", "presidente")
	await _play(func() -> bool: return game.save.flags.get("beat_presidente", false) and _free(), "lagarroca", 12000)
	assert_eq(game.save.money, held, "but only the first time: the Stage done again pays nothing")


func test_whoever_is_not_there_holds_no_tile() -> void:
	game.screens.close()
	game.save.party = _strong()
	game.save.stamps = NINE.slice(0, 7)
	game.save.flags = {"rival": true, "rematch": true, "sanfer": true}
	for place: Array in [["meco", "negociante_meco"], ["meco", "socio_meco_1"], [game.DEAL_MAP, "socio_1"]]:
		var who := LillomonMaps.npc(place[0], place[1])
		var at := Vector2i(who.at[0], who.at[1])
		game.save.flags[LillomonSave.DEAL_HELD] = place[0] != "meco"
		game.world.show_map(place[0], at + Vector2i.DOWN, "up")
		game.save.map = place[0]
		game._announce()
		assert_false(game.world.people.has(place[1]), "%s is not there" % place[1])
		assert_true(LillomonMaps.can_step(place[0], at + Vector2i.DOWN, at, false, game.world.away()), "so the tile of %s can be walked" % place[1])
		assert_false(LillomonMaps.can_step(place[0], at + Vector2i.DOWN, at), "which it could not with them on it")


func test_a_game_closed_while_the_ending_is_told_tells_it_again() -> void:
	_at_the_last_stage([LillomonMonster.new("murallon", 90)], ["izan_etapa", "fermin", "marga", "elvira", "presidente", "luisin_etapa"])
	game.save.flags[LillomonSave.LEAGUE_WON] = true
	game.save.flags[LillomonSave.ENDING_OWED] = true
	game._continue()
	await _play(func() -> bool: return game.screens.find_child("Lillostela", true, false) != null, "lagarroca", 20000)
	assert_true(game.world.people.has(game.ENDING_PERSON + "0"), "the neighbours gather again")
	assert_string_contains(_clock_house(), "doce", "and the clock strikes again")
	game.screens.lillostela_closed.emit()
	await _play(func() -> bool: return not game.save.flags.has(LillomonSave.ENDING_OWED), "lagarroca", 20000)
	assert_false(LillomonSave.load_from().flags.has(LillomonSave.ENDING_OWED), "and once told to the end it is owed no more")


func test_the_clock_of_the_square_stands_at_twelve_once_it_has_struck() -> void:
	var stopped := "res://assets/buildings/casa_sellos_9.png"
	var struck := "res://assets/buildings/casa_sellos_doce_9.png"
	for flags: Array in [[[], stopped], [[LillomonSave.LEAGUE_WON, LillomonSave.ENDING_OWED], stopped], [[LillomonSave.LEAGUE_WON], struck]]:
		game.screens.close()
		game.save.party = _strong()
		game.save.stamps = NINE.duplicate()
		game.save.flags = {"rival": true, "rematch": true, "sanfer": true, "beat_sereno": true}
		for flag: String in flags[0]:
			game.save.flags[flag] = true
		game.save.map = "sol"
		game.save.at = Vector2i(15, 7)
		game.save = LillomonSave.from_dict(game.save.to_dict())
		game._enter_world()
		assert_eq(_clock_house(), flags[1], "a game kept with %s" % [flags[0]])


## The picture of the building with the clock, as the square shows it.
func _clock_house() -> String:
	return game.world.built[Vector2i(11, 1)].texture.resource_path


func test_a_deal_still_waiting_is_paid_when_the_three_are_let_go() -> void:
	game.screens.close()
	game.save.party = _strong()
	game.save.stamps = NINE.slice(0, 7)
	game.save.flags = {"rival": true, "rematch": true, "sanfer": true}
	game.save.money = 100
	game.save.deal("libros", 100, 200)
	game.world.show_map("meco", Vector2i(9, 25), "up")
	game.save.map = "meco"
	game._free_dealers(LillomonMaps.npc("meco", "guardia_cuartelillo"))
	await _play(_free)
	assert_eq(str(game.save.flags[LillomonSave.DEAL_KIND]), "", "nothing is left waiting")
	assert_eq(game.save.money, game.save.deal_returns("libros", 100), "and it is paid")
	assert_gt(game.save.money, 100)


func test_the_way_ends_under_the_clock_with_the_lillostela() -> void:
	_at_the_last_stage([LillomonMonster.new("murallon", 90), LillomonMonster.new("acequion", 90)], ["izan_etapa", "fermin", "marga", "elvira", "presidente"])
	game.save.flags[LillomonAtlas.SEEN + "sol"] = true
	assert_eq(game.save.goal()[0], "goal_etapa")
	game.save.played = 7260.0
	_talk_to("reloj", "luisin_etapa")
	await _play(func() -> bool: return game.screens.visible and game.screens.find_child("Lillostela", true, false) != null and not game.dialog.visible and not game.battle_view.visible, "lagarroca", 20000)
	assert_true(game.save.won_league(), "the Lillostela is won")
	assert_eq(game.save.called, "Vera", "a name is picked for it before it is shown")
	assert_eq(game.world.map, game.STAGE_REST[0], "the end is told down in the square")
	assert_true(game.world.people.has(game.ENDING_PERSON + "0"), "with the neighbours of the Way gathered there")
	assert_string_contains(_clock_house(), "doce", "under a clock that has just struck twelve")
	assert_false(game.goal.visible or game.minimap.visible or game.pad.visible or game.team_button.visible, "and nothing drawn over the scene")
	var sheet: TextureRect = game.screens.find_child("Lillostela", true, false)
	assert_not_null(sheet, "the Lillostela is shown over the whole screen")
	assert_not_null(game.screens.find_child("LillostelaStamp8", true, false), "with the nine stamps on it")
	game.screens.lillostela_closed.emit()
	await _play(func() -> bool: return game.screens.visible and game.screens.find_child("Lillostela", true, false) == null and not game.dialog.visible, "lagarroca", 20000)
	assert_false(game.world.people.has(game.ENDING_PERSON + "0"), "and they go home")
	assert_true(game.world.locked, "the closing screen waits for the player")
	assert_true(game.world.scarf, "and Luisín's scarf is worn")
	assert_eq(game.save.stamps.size(), 9, "the nine boxes stay nine")
	game.screens.demo_closed.emit()
	await _play(_free)
	assert_eq(game.save.goal()[0], "goal_casa_luisin", "and the goal says what is left: Luisín, at home")
	assert_true(game.goal.visible and game.pad.visible, "the goal and the pad are back after the scene")
	game.screens.show_pass(game.save)
	assert_not_null(game.screens.find_child("ChampionStamp", true, false))
	var when: Label = game.screens.find_child("StageRecord", true, false)
	assert_eq(when.text, game.texts.t("stage_record") % game.texts.played(7260))
	game.screens.close()
	assert_true(LillomonSave.load_from().won_league(), "saved")
	assert_eq(game.says(LillomonMaps.npc("sol", "ujier"), game.save.stamps, game.save.flags), "ujier_campeon", "and people have heard")


func test_the_watchman_of_the_fair_is_fought_before_the_wheel_and_opens_the_staff_gate() -> void:
	game.screens.close()
	game.save.party = [LillomonMonster.new("murallon", 70), LillomonMonster.new("acequion", 70)]
	game.save.stamps = NINE.duplicate()
	game.save.flags = {"rival": true, "rematch": true, "sanfer": true, "has_bici": true, "has_barca": true, "has_tijeras": true, "has_pulsera": true}
	game._enter_world()
	assert_eq(game.save.goal()[0], "goal_feria")
	var gate := Vector2i(11, 17)
	game.world.show_map("noria", gate + Vector2i.UP, "down")
	game.save.map = "noria"
	game._stepped(gate)
	await _play(func() -> bool: return game.dialog.visible)
	assert_eq(game.dialog._lines, [game.texts.t("road_needs_sereno")])
	await _play(_free)
	assert_eq([game.world.map, game.world.player_at], ["noria", gate + Vector2i.UP], "the staff gate sends the player back while he keeps the key")
	_talk_to("noria", "sereno")
	await _play(func() -> bool: return game.save.flags.get("beat_sereno", false) and not game.battle_view.visible and not game.dialog.visible and not game.world.locked, "lagarroca", 12000)
	assert_eq(game.save.stamps.size(), 9, "he gives no stamp")
	assert_false(game.screens.visible, "and the story does not close on him twice")
	assert_eq(game.save.goal()[0], "goal_sol")
	game.world.show_map("noria", gate + Vector2i.UP, "down")
	game._stepped(gate)
	await _play(func() -> bool: return game.world.map == "feria")
	assert_eq(game.world.map, "feria", "beaten, the gate is a short way back")


func test_the_brush_is_cut_with_the_shears_and_by_no_creature() -> void:
	game.screens.close()
	game.save.party = [LillomonMonster.new("murallon", 60), LillomonMonster.new("hornazo", 60)]
	game.save.stamps = ["pano", "chatarra", "maqueta", "cantil", "claustro", "yeso", "hogaza"]
	game.save.flags = {"rival": true, "rematch": true, "sanfer": true}
	game._enter_world()
	var brush: Dictionary = LillomonMaps.obstacles("valdecarros").filter(func(o: Dictionary) -> bool: return o.has("item"))[0]
	var opened: String = LillomonMaps.OPENED + str(brush.id)
	game.world.show_map("valdecarros", Vector2i(brush.at[0] + 1, brush.at[1]), "left")
	game._people()
	game._face_obstacle(brush)
	await _play(func() -> bool: return game.dialog.visible)
	assert_eq(game.dialog._lines, [game.texts.t("maleza_hint")], "without the shears there is only a hint, whoever is in the team")
	await _play(_free)
	assert_false(game.save.flags.get(opened, false))
	assert_true(game.world.people.has(brush.id), "and the brush stays")
	game.save.flags["has_tijeras"] = true
	game._face_obstacle(brush)
	await _play(func() -> bool: return game.dialog.visible)
	assert_eq(game.dialog._lines, [game.texts.t("maleza_opened")])
	await _play(_free)
	assert_true(game.save.flags.get(opened, false), "the shears open it, and it stays open")
	assert_false(game.world.people.has(brush.id))


func test_the_bar_has_darts_and_an_errand_and_either_stands_for_a_helper() -> void:
	game.screens.close()
	game.save.party = [LillomonMonster.new("murallon", 60), LillomonMonster.new("cardonal", 60)]
	game.save.stamps = ["pano", "chatarra", "maqueta", "cantil", "claustro", "yeso", "hogaza", "carrizo"]
	game.save.flags = {"rival": true, "rematch": true, "sanfer": true, "has_bici": true, "has_barca": true, "has_tijeras": true}
	game._enter_world()
	var lead := LillomonMaps.npc("bar", "primo_ruben")
	_talk_to("bar", "primo_fabio")
	await _play(func() -> bool: return game.dialog.visible)
	assert_eq(game.dialog._lines, game.texts.lines("primo_ruben_wait"), "whoever is spoken to, it is the one fight, and it waits for the helpers")
	await _play(_free)
	var popcorn: int = game.save.bag.get("palomitas", 0)
	game._darts_played("primo_fabio", 10, 60)
	await _play(_free)
	assert_false(game.save.flags.get(game.DARTS_WON, false), "a game lost is only a game")
	game._darts_played("primo_ruben", 30, 30)
	await _play(_free)
	assert_false(game.save.flags.get(game.DARTS_WON, false), "and so is a tie")
	game._darts_played("primo_ruben", 60, 10)
	await _play(_free)
	assert_true(game.save.flags.get(game.DARTS_WON, false))
	assert_eq(game.save.bag.get("palomitas", 0), popcorn + 3, "the first win has its prize")
	game._darts_played("primo_fabio", 60, 10)
	await _play(_free)
	assert_eq(game.save.bag.get("palomitas", 0), popcorn + 3, "and only the first")
	assert_false(game.ready_for(lead, game.save.flags), "the first helper is still to be fought")
	game.save.flags.erase(game.DARTS_WON)
	_talk_to("bar", "tabernero")
	await _play(func() -> bool: return game.dialog.visible)
	assert_eq(game.dialog._lines, game.texts.lines("tabernero_cola"), "the barman hands over the glass")
	await _play(_free)
	assert_true(game.save.flags.get(game.COLA_CARRIED, false))
	_talk_to("bar", "tabernero")
	await _play(func() -> bool: return game.dialog.visible)
	assert_ne(game.dialog._lines, game.texts.lines("tabernero_cola"), "once")
	await _play(_free)
	_talk_to("bar", "primo_fabio")
	await _play(func() -> bool: return game.dialog.visible)
	assert_eq(game.dialog._lines, game.texts.lines("primo_fabio_cola"), "it has to be the regular one")
	await _play(_free)
	assert_true(game.save.flags.get(game.COLA_DONE, false) and not game.save.flags.has(game.COLA_CARRIED))
	game.save.flags["beat_apuntadora"] = true
	assert_true(game.ready_for(lead, game.save.flags))
	_talk_to("bar", "primo_fabio")
	await _play(func() -> bool: return game.battle_view.visible)
	assert_eq(game.battle_view.trainer, "primos", "the two stand behind their creatures")
	assert_eq(game.battle_view.callers.size(), lead.team.size())
	var called: Array = game.battle_view.battle.foes.map(func(foe: LillomonMonster) -> String: return game.battle_view.callers[foe])
	assert_eq(called, lead.turns, "each creature is called out by its own")
	game.screens.close()
	await _play(func() -> bool: return game.save.stamps.has("barrio") and _free(), "lagarroca", 12000)
	assert_eq(game.save.stamps.back(), "barrio")
	assert_true(game.save.flags.get("has_pulsera", false) and game.save.flags.get("has_figura", false), "with the wristband and the printed keepsake")
	assert_true(game.battle_view.callers.is_empty(), "and the next fight has nobody calling")
	_talk_to("bar", "primo_fabio")
	await _play(func() -> bool: return game.dialog.visible)
	assert_eq(game.dialog._lines, game.texts.lines("primo_fabio"), "beaten, each has his own words")
	await _play(_free)


func test_back_leaves_the_dartboard_without_a_game_played() -> void:
	game.screens.close()
	game.save.party = _strong()
	game.save.stamps = ["pano", "chatarra", "maqueta", "cantil", "claustro", "yeso", "hogaza", "carrizo"]
	game.save.flags = {"rival": true, "rematch": true, "sanfer": true}
	game._enter_world()
	game._travel("bar", Vector2i(2, 2), "up")
	await _play(_free)
	game.world.interact()
	await _play(func() -> bool: return game.darts.visible)
	game._action()
	game._back()
	await _play(_free)
	assert_true(game.pad.visible and not game.darts.visible and not game.world.locked, "the bar is walked again")
	assert_false(game.save.flags.get(game.DARTS_WON, false), "and nothing was won")
	assert_true(game.in_world, "nor was the game left")


func test_three_darts_are_thrown_at_the_board_with_the_action_button() -> void:
	game.screens.close()
	game.save.party = _strong()
	game.save.stamps = ["pano", "chatarra", "maqueta", "cantil", "claustro", "yeso", "hogaza", "carrizo"]
	game.save.flags = {"rival": true, "rematch": true, "sanfer": true}
	game._enter_world()
	game._travel("bar", Vector2i(2, 2), "up")
	await _play(_free)
	game.world.interact()
	await _play(func() -> bool: return game.darts.visible)
	assert_true(game.world.locked and not game.pad.visible, "the board has the screen")
	for dart in LillomonDarts.THROWS:
		assert_eq(game.darts._landed.size(), dart)
		game._action()
		assert_eq(game.darts._landed.size(), dart + 1, "the action button throws")
		game._action()
		assert_eq(game.darts._landed.size(), dart + 1, "one dart at a time")
		await _play(func() -> bool: return game.darts._wait <= 0.0 or not game.darts.visible)
	await _play(func() -> bool: return not game.darts.visible, "lagarroca", 6000)
	await _play(_free)
	assert_true(game.pad.visible and not game.world.locked, "and the bar is walked again")
	for language: String in ["es", "en"]:
		for key: String in ["darts_ask", "darts_help", "darts_prize", "got_cola", "got_pulsera", "got_figura", "goal_vallecas", "goal_barrio", "stamp_barrio", "item_pulsera", "map_bar", "road_needs_carrizo", "maleza_opened"]:
			assert_ne(LillomonTexts.for_language(language).t(key), key)


func test_a_day_turns_at_the_phone_s_midnight_and_a_stamp_of_the_other_count_never_strands() -> void:
	game.today = -1
	assert_eq(game._day(), LilloDaily.today(), "the day is the one of the phone's own date")
	assert_lt(absi(LilloDaily.today() - int(Time.get_unix_time_from_system() / 86400.0)), 2, "which is never more than one away from the count by universal time that older games stamped")
	game.screens.close()
	game.save.party = _strong()
	game.save.party[0].hp = 1
	game.save.flags = {"rival": true}
	game.today = 500
	# A stamp one day ahead of today, the furthest the other count can leave.
	game.save.flags[game.DOUGHNUT_DAY] = 501
	for day: int in [500, 501]:
		game.today = day
		game._doughnut()
		await _through_talk()
		assert_eq(game.save.party[0].hp, 1, "a doughnut stamped ahead is still eaten on day %d" % day)
	game.today = 502
	game._doughnut()
	await _through_talk()
	assert_eq(game.save.party[0].hp, game.save.party[0].max_hp(), "and the day after it is there again: nothing waits for ever")
	game.save.party[0].hp = 1
	game.save.flags[game.DOUGHNUT_DAY] = 501
	game._doughnut()
	await _through_talk()
	assert_eq(game.save.party[0].hp, game.save.party[0].max_hp(), "a stamp one day behind opens at once, as any yesterday does")


func _through_talk() -> void:
	for i in 600:
		await get_tree().process_frame
		if game.dialog.visible:
			game.dialog.advance()
		elif i > 3:
			return


func test_a_fight_is_in_the_hour_of_the_clock_and_always_the_night_s_under_a_night_sky() -> void:
	var now := [9]
	game.clock = func() -> int: return now[0]
	game.screens.close()
	game.save.party = _strong()
	game.save.flags["rival"] = true
	game.save.map = "casco"
	game.save.at = Vector2i(22, 5)
	game._enter_world()
	for hour: Array in [[9, "madrugador"], [16, "siestero"], [22, "trasnochador"], [3, "trasnochador"]]:
		now[0] = hour[0]
		assert_eq(game._hour_of_the_fight(), hour[1], "at %d" % hour[0])
	now[0] = 9
	game.world.show_map("feria", Vector2i(9, 13), "down")
	assert_eq(game._hour_of_the_fight(), "trasnochador", "the fair by the lake is night at any hour")
	game._fight([LillomonMonster.new("ciguin", 3)], true, "")
	await get_tree().process_frame
	assert_eq(game.battle_view.battle.in_hour, "trasnochador", "and the fight is told")
	game.battle_view.visible = false


func test_the_grass_is_calm_for_a_few_steps_after_a_wild_fight() -> void:
	game.screens.close()
	game.save.party = _strong()
	game.save.flags = {"rival": true}
	var map := "canada"
	var grass := Vector2i(-1, -1)
	for y in LillomonMaps.size(map).y:
		for x in LillomonMaps.size(map).x:
			if grass.x < 0 and LillomonMaps.lair(map).contains(LillomonMaps.tile(map, Vector2i(x, y))):
				grass = Vector2i(x, y)
	game.save.map = map
	game._enter_world()
	game.world.show_map(map, grass)
	assert_gt(LillomonMaps.CALM_STEPS, 0)
	for seed in range(1, 31):
		game.rng.seed = seed
		game._calm = 0
		var wild := LillomonMonster.new("liebarro", 2)
		wild.hp = 1
		if seed == 1:
			game._fight(wild, true, "")
			await get_tree().process_frame
			await _win_and_offer(false)
			assert_eq(game._calm, LillomonMaps.CALM_STEPS, "a wild fight leaves the grass calm")
		else:
			game._calm = LillomonMaps.CALM_STEPS
		game.save.heal()
		for step in LillomonMaps.CALM_STEPS:
			game._stepped(grass)
			await get_tree().process_frame
			assert_false(game.battle_view.visible or game.dialog.visible, "nothing comes out at calm step %d (seed %d)" % [step + 1, seed])
		assert_eq(game._calm, 0, "and the calm is spent step by step")
	var met := false
	for i in 600:
		game._stepped(grass)
		await get_tree().process_frame
		if game.battle_view.visible:
			met = true
			break
	assert_true(met, "after it the grass is the grass again")
	game.battle_view.visible = false


func test_the_pad_and_the_team_button_keep_clear_of_a_cutout_on_any_side() -> void:
	var plain := [game.pad.pad_centre(), game.pad.action_centre(), game.team_button.offset_right, game.team_button.offset_bottom]
	assert_eq([game.pad.room("left"), game.pad.room("right"), game.pad.room("bottom")], [0.0, 0.0, 0.0], "a plain screen pushes nothing in")
	var cut := {"margin_left": 96, "margin_right": 120, "margin_bottom": 60}
	for side: String in cut:
		game.pad.safe.add_theme_constant_override(side, cut[side])
	game._place_team_button()
	var size: Vector2 = game.pad.size
	assert_gte(game.pad.pad_centre().x - LillomonPad.RADIUS, float(cut.margin_left), "the pad is inside the left cutout")
	assert_lte(game.pad.action_centre().x + LillomonPad.ACTION_RADIUS, size.x - cut.margin_right, "the action button inside the right one")
	assert_lte(game.pad.action_centre().y + LillomonPad.ACTION_RADIUS, size.y - cut.margin_bottom, "and over the bar at the foot")
	assert_lte(game.pad.pad_centre().y + LillomonPad.RADIUS, size.y - cut.margin_bottom)
	assert_lte(game.pad.run_centre().x + LillomonPad.RUN_RADIUS, size.x - cut.margin_right, "the run switch with it")
	assert_lte(game.team_button.offset_right, -float(cut.margin_right), "the Team button is inside the right cutout")
	assert_lte(game.team_button.offset_bottom, -float(cut.margin_bottom))
	assert_eq(game.team_button.offset_right - game.team_button.offset_left, 156.0, "at its own size")
	assert_lt(game.team_button.offset_bottom, plain[3], "and it moved up with the action button under it")
	for side: String in cut:
		game.pad.safe.add_theme_constant_override(side, LilloSafeArea.MINIMUM)
	game._place_team_button()
	assert_eq([game.pad.pad_centre(), game.pad.action_centre(), game.team_button.offset_right, game.team_button.offset_bottom], plain, "with the cutout gone everything is back")


func test_a_hurt_first_creature_is_told_where_to_heal_once_a_trainer_and_only_before_the_first_stamp() -> void:
	game.save.party = _strong()
	game.save.flags["rival"] = true
	game._enter_world()
	var first: LillomonMonster = game.save.party[0]
	first.hp = first.max_hp() / 3
	var hint: String = game.texts.t("hint_hurt") % first.name()
	_talk_to("canada", "entrenador_1")
	await _until_asked()
	assert_true(game.dialog._lines.has(hint), "said before the question")
	assert_eq(game.dialog._text.text, game.texts.t("ask_fight"), "and the question still comes last")
	game.dialog._answers.get_child(1).pressed.emit()
	await _play(_free)
	_talk_to("canada", "entrenador_1")
	await _until_asked()
	assert_false(game.dialog._lines.has(hint), "once for each trainer")
	game.dialog._answers.get_child(1).pressed.emit()
	await _play(_free)
	first.hp = first.max_hp()
	_talk_to("canada", "entrenadora_2")
	await _until_asked()
	assert_false(game.dialog._lines.has(hint), "nothing to say to a healthy team")
	game.dialog._answers.get_child(1).pressed.emit()
	await _play(_free)
	first.hp = 1
	game.save.stamps = ["pano"]
	_talk_to("canada", "entrenadora_2")
	await _until_asked()
	assert_false(game.dialog._lines.has(hint), "not after the first stamp")
	game.dialog._answers.get_child(1).pressed.emit()
	await _play(_free)
	game.save.stamps = []
	var second: LillomonMonster = game.save.party[1]
	first.hp = 0
	second.hp = second.max_hp()
	assert_eq(game._hurt_hint("somebody"), "", "it speaks of the creature that will open the fight")
	second.hp = 1
	assert_eq(game._hurt_hint("somebody"), game.texts.t("hint_hurt") % second.name())
	for language: String in ["es", "en"]:
		assert_ne(LillomonTexts.for_language(language).t("hint_hurt"), "hint_hurt")


func test_b_moves_a_read_text_on_and_refuses_only_a_question_on_screen() -> void:
	game.save.party = _strong()
	game.save.flags["rival"] = true
	game._enter_world()
	game.dialog.say("", "", ["uno", "dos"])
	game.dialog._text.visible_ratio = 1.0
	game._back("button")
	assert_eq(game.dialog._text.text, "dos", "B reads on")
	game.dialog._text.visible_ratio = 1.0
	game._backed_at = 0
	game._back("button")
	assert_false(game.dialog.visible, "and closes the last line")
	assert_true(game.in_world, "without leaving the map")
	_talk_to("canada", "entrenador_1")
	await get_tree().process_frame
	assert_true(game.dialog.asking)
	assert_false(game.dialog.at_question(), "the trainer is still talking")
	game._backed_at = 0
	game._back("button")
	assert_true(game.dialog.asking, "B answers nothing before the question is shown")
	await _until_asked()
	game._backed_at = 0
	game.dialog._answers_for = 0.0
	game._back("button")
	assert_true(game.dialog.asking, "nor the instant it appears, as a finger cannot either")
	game._backed_at = 0
	game.dialog._answers_for = 1.0
	game._back("button")
	assert_false(game.dialog.asking, "on the question, B is the no")
	await _play(_free)
	assert_false(game.battle_view.visible)


func test_the_team_opens_from_the_map_by_keyboard() -> void:
	game.save.party = _strong()
	game.save.flags["rival"] = true
	game._enter_world()
	await get_tree().process_frame
	var key := InputEventKey.new()
	key.keycode = KEY_E
	key.pressed = true
	game._input(key)
	await wait_process_frames(2)
	assert_true(game.screens.visible, "E opens the team")


func test_the_mask_found_in_the_den_is_kept_for_good_and_shown_in_the_bag() -> void:
	game.save.party = _strong()
	game.save.flags["rival"] = true
	game.save.stamps = ["pano"]
	game._enter_world()
	var find: Dictionary = LillomonMaps.finds("guarida")[0]
	game.world.show_map("guarida", Vector2i(find.at[0], find.at[1] + 1), "up")
	game.save.map = "guarida"
	game.save.at = Vector2i(find.at[0], find.at[1] + 1)
	game._people()
	game.world.interact()
	await get_tree().process_frame
	assert_eq(game.dialog._text.text, game.texts.t("found_antifaz"))
	await _play(_free)
	assert_true(game.save.flags.get("has_antifaz", false))
	assert_true(LillomonSave.load_from().flags.get("has_antifaz", false), "kept with the game")
	assert_true(LillomonMaps.finds("guarida").size() == 1 and game.save.flags.get(LillomonMaps.FOUND + find.id, false))
	game.screens.show_bag(game.save)
	await get_tree().process_frame
	var rows: Array = game.screens.find_children("*", "Label", true, false).map(func(l: Label) -> String: return l.text)
	assert_true(rows.has(game.texts.t("item_antifaz")), "the bag shows it")
	assert_true(rows.has(game.texts.t("kept")))
	for language: String in ["es", "en"]:
		for key: String in ["item_antifaz", "item_about_antifaz", "kept", "kept_note", "found_antifaz", "mask_took"]:
			assert_ne(LillomonTexts.for_language(language).t(key), key, "%s in %s" % [key, language])


func test_the_fight_shows_a_called_move_a_spark_and_what_a_new_state_means() -> void:
	var mine := LillomonMonster.new("chispin", 40)
	mine.choose(["calambre", "embestida"])
	game.save.party = [mine, LillomonMonster.new("cangrillo", 40)]
	var foes := [LillomonMonster.new("latacol", 60), LillomonMonster.new("ciguin", 40)]
	var battle := LillomonBattle.new(game.save.party, foes, false, 4, game.save.bag)
	battle.set_up("normal", true, 3)
	game.battle_view.texts = game.texts
	game.battle_view.told = {}
	game.battle_view.start(battle, "")
	await get_tree().process_frame
	var view: LillomonBattleView = game.battle_view
	var called: Node = view._sides["foe"].chips.find_child("Called", false, false)
	assert_not_null(called, "the leader's call is a chip on its side")
	assert_string_contains(called.text, view.called_label())
	assert_null(view._menu.find_child("Spark", true, false), "no spark while nothing would react")
	battle.foe.state = "empapado"
	battle.foe.state_turns = 3
	view._fill_menu()
	await get_tree().process_frame
	assert_not_null(view._menu.find_child("Spark", true, false), "lightning would react with a soaked foe")
	battle.mine.state = "acorralado"
	battle.mine.state_turns = 3
	await view._on_state({"type": "state", "who": "mine", "state": "acorralado"})
	assert_string_contains(view._message.text, game.texts.t("state_does_acorralado"), "the first time, what it means")
	await view._on_state({"type": "state", "who": "mine", "state": "acorralado"})
	assert_false(view._message.text.contains(game.texts.t("state_does_acorralado")), "and only the first")
	view._open_team_or_say_why()
	assert_string_contains(view._message.text, "acorralado", "a cornered creature's team button says why it stays")
	assert_false(is_instance_valid(view._overlay) and view._overlay.visible, "and the team does not open")


func test_a_fight_with_a_called_move_and_a_night_owl_up_late_fits_every_sideways_screen() -> void:
	var owl := LillomonMonster.new("chispin", 15)
	owl.temperament = "trasnochador"
	var fallen := LillomonMonster.new("cangrillo", 15)
	fallen.hp = 0
	game.save.party = [owl, fallen]
	var foe := LillomonMonster.new("sedalia", 23)
	var screen := SubViewport.new()
	add_child_autofree(screen)
	game.reparent(screen)
	for shape: Vector2i in FOLDABLES + [Vector2i(827, 720), Vector2i(1280, 720), Vector2i(1560, 720)]:
		screen.size = shape
		for m: LillomonMonster in [owl, foe]:
			m.state = "acorralado"
			m.state_turns = 3
			m.stages = {"attack": 6, "defence": -6, "speed": 6}
		owl.primed = true
		var view: LillomonBattleView = game.battle_view
		view.texts = game.texts
		view.trainer = "lider"
		var battle := LillomonBattle.new(game.save.party, [foe], false, 0, game.save.bag)
		battle.set_up("normal", true, 3)
		battle.called = "ultimavuelta"
		view.start(battle, "")
		view._message.text = game.texts.t("tip_called") + " " + game.texts.t("tip_reaction")
		for frame in 4:
			await get_tree().process_frame
		assert_true(battle.last_awake(owl))
		assert_not_null(view._sides["foe"].chips.find_child("Called", false, false), "the call is up on %s" % shape)
		assert_lte(view._menu.get_global_rect().end.y, float(shape.y), "the buttons are whole on %s" % shape)
		var boxes: Array = ["mine", "foe"].map(func(who: String) -> Rect2: return view._sides[who].box.get_global_rect())
		assert_lte(boxes[0].end.x, boxes[1].position.x, "the status boxes do not cover each other on %s" % shape)
		assert_lte(boxes[1].end.x, float(shape.x), "the foe's box is whole on %s" % shape)


func test_an_optional_trainer_met_on_the_road_pays_the_share_written_for_them() -> void:
	_at_the_station([LillomonMonster.new("murallon", 45)])
	var who: Dictionary = LillomonMaps.npc("cerros", "ciclista_cerros").duplicate(true)
	who["agreed"] = true
	game.save.flags["rival"] = true
	var held: int = game.save.money
	game._challenge(who)
	await _play(func() -> bool: return game.battle_view.visible)
	for foe: LillomonMonster in game.battle_view.battle.foes:
		assert_eq(foe.pays, 0.1)
	await _play(func() -> bool: return not game.battle_view.visible and not game.dialog.visible and not game.world.locked)
	assert_eq(game.save.money - held, int(game.PRIZE_PER_LEVEL * 25 * 0.1))


func test_one_that_only_bites_is_sent_to_its_water() -> void:
	assert_eq(LillomonMaps.homes("cubillo"), [{"map": "velilla", "when": "fish"}])
	for language: String in LillomonTexts.WORDS:
		var texts := LillomonTexts.new()
		texts.language = language
		assert_string_contains(texts.home_line("cubillo"), texts.t("lives_fish") % texts.t("map_velilla"))
