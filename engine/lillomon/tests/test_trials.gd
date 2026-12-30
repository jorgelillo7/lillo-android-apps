extends GutTest
## The board of trials: what each condition lets into a fight, and that a trial leaves nothing but
## its prize, played through the real main scene.

var SAVE := "user://test-trials-settings-%d.cfg" % OS.get_process_id()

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
	game.save.party = [LillomonMonster.new("acequion", 50), LillomonMonster.new("murallon", 50), LillomonMonster.new("cardonal", 50), LillomonMonster.new("liebarro", 12)]
	game.save.stamps = ["pano", "chatarra", "maqueta", "cantil", "claustro", "yeso", "hogaza", "carrizo", "barrio"]
	game.save.flags = {"rival": true, "league_champion": true}
	game.save.bag = {"bocata": 3, "pipas": 4, "chocolate": 1}
	game.save.money = 77


func after_each() -> void:
	LilloSettings.wipe(SAVE)
	LilloSettings.redirect = ""


func _read_the_counter() -> void:
	game.world.show_map("sol", Vector2i(22, 6), "up")
	game.save.map = "sol"
	game.save.at = Vector2i(22, 6)
	game._interacted("sign", "sign_ventanilla")


func _board() -> Node:
	return game.screens.find_child("Trials", true, false) if game.screens.visible else null


func _snapshot() -> Dictionary:
	var d: Dictionary = game.save.to_dict().duplicate(true)
	for key: String in ["played", "seen"]:
		d.erase(key)
	return d


## Plays what is on screen until `until`. On the board, `pick` (the board) is called. In a fight,
## `met` (the battle) is called once as it starts, then the best technique is used each turn.
func _play(until: Callable, pick: Callable, met := Callable()) -> void:
	var fights := {}
	for i in 30000:
		if until.call():
			return
		if game.dialog.visible:
			game.dialog.advance()
		elif game.battle_view.visible and game.battle_view.battle != null:
			var battle: LillomonBattle = game.battle_view.battle
			if not fights.has(battle):
				fights[battle] = true
				if met.is_valid():
					met.call(battle)
			if battle.must_switch and game.battle_view._overlay != null:
				game.battle_view._close_overlay()
				game.battle_view._choose(LillomonBattle.SWITCH + str(battle.party.find(LillomonBattle._first_up(battle.party))), true)
			elif not game.battle_view._busy:
				game.battle_view._choose(LillomonBattle.best_choice(battle.mine, battle.foe))
		elif _board() != null:
			pick.call(_board())
		await get_tree().process_frame
	fail_test("the story did not get there")


func _fell(battle: LillomonBattle) -> void:
	for foe: LillomonMonster in battle.foes:
		foe.hp = 1


func _doom(battle: LillomonBattle) -> void:
	for mine: LillomonMonster in battle.party:
		mine.hp = 1
		mine.aliento = 0


func test_every_trial_is_a_fight_that_exists_under_one_condition_with_a_prize_and_its_words() -> void:
	var ids := {}
	for t: Dictionary in LillomonTrials.TRIALS:
		assert_false(ids.has(t.id), "%s is on the board once" % t.id)
		ids[t.id] = true
		assert_false(t.foes.is_empty())
		for id: String in t.foes:
			var who := LillomonTrials.person(id)
			assert_false(who.is_empty(), "%s stands somewhere" % id)
			assert_false(who.get("team", []).is_empty(), "%s has a team" % id)
		assert_eq(t.rule.size(), 1 if t.foes.size() == 1 else 0, "%s asks one thing: the row is its own condition" % t.id)
		assert_gt(int(t.coins), 0)
		for item: String in t.get("items", {}):
			assert_true(LillomonItems.ORDER.has(item), item)
	assert_between(LillomonTrials.TRIALS.size(), 10, 12)
	for language: String in ["es", "en"]:
		var texts := LillomonTexts.for_language(language)
		game.screens.texts = texts
		var said := ""
		for key: String in LillomonTexts.WORDS[language]:
			if key.begins_with("trial_"):
				said += " " + str(LillomonTexts.WORDS[language][key]).to_lower()
		for key: String in ["trial_board", "trial_title", "trial_count", "trial_coins", "trial_terms", "trial_rule_bag", "trial_rule_team", "trial_rule_first", "trial_rule_without",
				"trial_rule_turns", "trial_rule_row", "trial_comes", "trial_none", "trial_prize", "trial_diploma", "trial_won", "trial_again", "trial_lost", "trial_turn", "trial_time", "trial_beaten"]:
			assert_ne(texts.t(key), key, "%s is written in %s" % [key, language])
		for word: String in ["casino", "apuesta", "apostar", "aposta", " bet ", " bets", "betting", "odds", "cuota", "stake", "wager", "doble o nada", "double or", "jugarse", "ruleta", "lotería", "lottery", "azar", "chance", "luck", "suerte"]:
			assert_false(said.contains(word), "a trial is not a game of chance: %s (%s)" % [word, language])
		for t: Dictionary in LillomonTrials.TRIALS:
			assert_false(game.screens.trial_name(t).begins_with("name_"), "%s is named in %s" % [t.id, language])
			assert_false(game.screens.trial_rule(t.rule).begins_with("trial_"))


func test_the_counter_opens_with_the_lillostela_and_not_before() -> void:
	assert_true(LillomonTrials.open(game.save))
	game.save.flags.erase("league_champion")
	assert_false(LillomonTrials.open(game.save))
	_read_the_counter()
	for i in 30:
		if not game.dialog.visible:
			await get_tree().process_frame
	assert_true(game.dialog.visible)
	assert_string_contains(game.dialog._lines[0], "Cerrada")
	await _play(func() -> bool: return not game.dialog.visible and not game.world.locked, Callable())
	assert_null(_board(), "a closed counter shows no board")


func test_first_forms_are_those_that_can_grow_and_have_not() -> void:
	var rule := {"first": true}
	assert_true(LillomonTrials.allowed(LillomonMonster.new("liebarro", 40), rule), "a first form of any level")
	assert_false(LillomonTrials.allowed(LillomonMonster.new("acequion", 40), rule), "a last form")
	assert_false(LillomonTrials.allowed(LillomonMonster.new(LillomonBestiary.nexts("cangrillo")[0], 20), rule), "a middle form")
	for id: String in LillomonBestiary.SINGULAR:
		assert_false(LillomonTrials.allowed(LillomonMonster.new(id, 40), rule), "%s has one form only" % id)
	for id: String in LillomonMaps.legends():
		assert_false(LillomonTrials.allowed(LillomonMonster.new(id, 40), rule), "%s is a Wayfarer" % id)
	var some := 0
	for id: String in LillomonBestiary.SPECIES:
		if LillomonTrials.allowed(LillomonMonster.new(id, 5), rule):
			some += 1
			assert_eq(LillomonBestiary.base_of(id), id)
			assert_false(LillomonBestiary.nexts(id).is_empty())
	assert_gt(some, 30)


func test_an_element_stays_at_home_three_come_in_the_teams_order_and_the_rest_come_whole() -> void:
	var party: Array = game.save.party
	assert_eq(LillomonTrials.comers(party, {"without": "agua"}).map(func(m: LillomonMonster) -> String: return m.species), ["murallon", "cardonal", "liebarro"])
	var two := LillomonMonster.new("acequion", 30)
	for id: String in LillomonBestiary.SPECIES:
		if LillomonBestiary.SPECIES[id].has("second"):
			two = LillomonMonster.new(id, 30)
			break
	assert_false(LillomonTrials.allowed(two, {"without": two.elements()[1]}), "its second element counts too")
	assert_eq(LillomonTrials.comers(party, {"team": 3}).map(func(m: LillomonMonster) -> String: return m.species), ["acequion", "murallon", "cardonal"])
	assert_eq(LillomonTrials.comers(party, {"first": true}).map(func(m: LillomonMonster) -> String: return m.species), ["liebarro"])
	assert_eq(LillomonTrials.comers(party, {"bag": false}).size(), 4)
	assert_eq(LillomonTrials.comers(party, {"turns": 9}).size(), 4)


func test_a_trial_is_fought_with_rested_copies_and_a_bag_of_its_own() -> void:
	var party: Array = game.save.party
	party[0].hp = 3
	party[1].hp = 0
	var team: Array = LillomonTrials.team(party, {"team": 3})
	assert_eq(team.size(), 3)
	for i in 3:
		assert_ne(team[i], party[i], "a copy")
		assert_eq(team[i].species, party[i].species)
		assert_eq(team[i].level, party[i].level)
		assert_eq(team[i].hp, team[i].max_hp(), "rested")
	team[0].hp = 1
	team[0].gain(5000)
	assert_eq(party[0].hp, 3, "what happens to the copy happens to nobody")
	assert_eq(party[0].level, 50)
	var carried: Dictionary = game.save.bag
	assert_eq(LillomonTrials.bag(carried, {"bag": false}), {}, "a shut bag is empty")
	var lent: Dictionary = LillomonTrials.bag(carried, {"team": 3})
	assert_eq(lent, {"bocata": 3}, "treats and what is only for the road stay out")
	lent["bocata"] = 0
	assert_eq(carried, {"bocata": 3, "pipas": 4, "chocolate": 1})


func test_a_fight_with_a_turn_limit_is_lost_when_the_turns_run_out() -> void:
	var mine := LillomonMonster.new("liebarro", 5)
	var wall := LillomonMonster.new("murallon", 50)
	var battle := LillomonBattle.new([mine, LillomonMonster.new("liebarro", 5)], [wall], false, 7)
	battle.turn_limit = 3
	for i in 2:
		battle.turn(LillomonTechniques.REST)
		if battle.must_switch:
			var before := battle.turns
			battle.turn(LillomonBattle.SWITCH + "1")
			assert_eq(battle.turns, before, "sending one in for a fallen one is not a turn")
	if not battle.over():
		assert_false(battle.out_of_time())
		battle.turn(LillomonTechniques.REST)
	assert_true(battle.over())
	assert_false(battle.won())
	var quick := LillomonBattle.new([LillomonMonster.new("murallon", 50)], [LillomonMonster.new("liebarro", 5)], false, 7)
	quick.turn_limit = 1
	quick.turn(LillomonBattle.best_choice(quick.mine, quick.foe))
	assert_true(quick.over() and quick.won(), "a fight won on its last turn is won")
	assert_false(quick.out_of_time())
	var free := LillomonBattle.new([LillomonMonster.new("murallon", 50)], [LillomonMonster.new("murallon", 50)], false, 7)
	for i in 3:
		free.turn(LillomonTechniques.REST)
	assert_false(free.over(), "no limit unless one is set")


func test_a_fight_that_teaches_nothing_gives_no_experience() -> void:
	var battle := LillomonBattle.new([LillomonMonster.new("murallon", 50)], [LillomonMonster.new("liebarro", 5)], false, 7)
	battle.teaches = false
	battle.foe.hp = 0
	assert_eq(battle.rewards(), [])
	assert_eq(battle.rewards(battle.foe), [])


func test_a_trainer_who_pays_a_share_gives_that_share_of_coins_and_experience() -> void:
	var foe := LillomonMonster.new("liebarro", 30)
	var mine := LillomonMonster.new("murallon", 30)
	var battle := LillomonBattle.new([mine], [foe], false, 7)
	battle.foe.hp = 0
	var whole: int = LillomonBattle.reward(foe)
	var prize: int = preload("res://main.gd").prize_of([foe])
	foe.pays = 0.25
	assert_eq(battle.rewards(foe), [[mine, int(whole * 0.25)]])
	assert_eq(preload("res://main.gd").prize_of([foe]), int(prize * 0.25))


func test_a_trainer_who_pays_a_share_still_gives_a_thing_or_teaches() -> void:
	for map: String in LillomonMaps.MAPS:
		for person: Dictionary in LillomonMaps.MAPS[map].get("npcs", []):
			if person.has("pays"):
				assert_true(LillomonItems.ORDER.has(person.get("gives", "")) or person.has("dojo"), "%s gives something, or teaches" % person.id)


func test_the_foes_stand_one_under_the_best_that_comes_and_never_under_what_is_written() -> void:
	for t: Dictionary in LillomonTrials.TRIALS:
		if t.foes.size() > 1:
			continue
		var written: Array = LillomonTrials.person(t.foes[0]).team
		var low: Array = LillomonTrials.teams(t, 1)[0]
		var high: Array = LillomonTrials.teams(t, 60)[0]
		var top := 0
		for i in written.size():
			assert_eq(int(low[i][1]), int(written[i][1]), "%s as written for a small team" % t.id)
			assert_eq(low[i][2], written[i][2] if written[i].size() > 2 else [], "with its plan")
			top = maxi(top, int(high[i][1]))
		assert_eq(top, 60 - LillomonTrials.UNDER, t.id)


func test_a_prize_is_given_once() -> void:
	var t := LillomonTrials.trial("casimiro")
	assert_true(LillomonTrials.pay(game.save, t))
	assert_eq(game.save.money, 77 + int(t.coins))
	assert_eq(int(game.save.bag.get("tortilla", 0)), 1)
	assert_false(LillomonTrials.pay(game.save, t))
	assert_eq(game.save.money, 77 + int(t.coins))
	assert_eq(LillomonTrials.diplomas(game.save), ["casimiro"])


func test_the_board_says_who_would_come_and_a_trial_nobody_can_come_to_cannot_be_picked() -> void:
	game.save.party = [LillomonMonster.new("acequion", 50), LillomonMonster.new("murallon", 50)]
	_read_the_counter()
	await _play(func() -> bool: return _board() != null, Callable())
	var board := _board()
	assert_eq(board.get_child_count(), LillomonTrials.TRIALS.size())
	var first: Button = board.get_node("Trial_maximo")
	assert_true(first.has_meta(LillomonScreens.CLOSED), "nobody of the team is a first form")
	assert_false(first.disabled, "and the focus of a controller still passes over it")
	assert_true(_said(first).contains(game.texts.t("trial_none")))
	var water: Button = board.get_node("Trial_amparo")
	assert_false(water.has_meta(LillomonScreens.CLOSED))
	assert_true(_said(water).contains("Acequión") and not _said(water).contains("Murallón"), "the rock one stays at home and the row says who comes")
	assert_true(_said(water).contains(game.texts.t("element_roca")), "and why")
	var three: Button = board.get_node("Trial_sole")
	assert_true(_said(three).contains("2"))
	game.screens.trial_picked.emit("")
	await _play(func() -> bool: return not game.world.locked, Callable())
	assert_null(_board())


func _said(row: Control) -> String:
	var words := ""
	for label: Node in row.find_children("*", "Label", true, false):
		words += " " + (label as Label).text
	return words


func test_a_trial_won_gives_its_prize_once_and_changes_nothing_else() -> void:
	game.save.party[0].hp = 5
	game.save.party[0].xp = 11
	game.save.flags["has_antifaz"] = true
	game.save.store()
	var before := _snapshot()
	var seen := {"fights": 0, "picked": 0}
	var pick := func(board: Node) -> void:
		seen.picked += 1
		if seen.picked <= 2:
			(board.get_node("Trial_hilaria") as Button).pressed.emit()
		else:
			game.screens.trial_picked.emit("")
	var met := func(battle: LillomonBattle) -> void:
		seen.fights += 1
		assert_eq(battle.bag, {}, "the bag is shut")
		assert_eq(battle.party.size(), 4)
		assert_false(battle.party.has(game.save.party[0]), "copies fight")
		assert_eq(battle.party[0].hp, battle.party[0].max_hp(), "rested")
		assert_true(battle.smart, "a leader's fight")
		assert_eq(battle.foes.map(func(m: LillomonMonster) -> int: return m.level).max(), 49)
		assert_false(battle.mask, "the den's mask stays out of a fight with a lent team")
		var held := LillomonSave.load_from()
		if seen.fights == 1:
			assert_eq(held.money, 77, "a game closed here has no prize")
		assert_eq(held.party[0].hp, 5)
		_fell(battle)
	_read_the_counter()
	await _play(func() -> bool: return seen.picked == 3 and not game.world.locked, pick, met)
	assert_eq(seen.fights, 2)
	var t := LillomonTrials.trial("hilaria")
	var after := _snapshot()
	assert_eq(after.money, 77 + int(t.coins), "paid once")
	assert_true(after.flags.get("trial_hilaria", false))
	after.money = 77
	after.flags.erase("trial_hilaria")
	assert_eq(after.party, before.party, "the team is as it was: no experience, no healing, no harm")
	assert_eq(after.bag, before.bag)
	assert_eq(after.map, "sol")
	var kept := LillomonSave.load_from()
	assert_eq(kept.money, 77 + int(t.coins), "and it is on disk")
	assert_true(LillomonTrials.won(kept, "hilaria"))
	assert_eq(kept.party[0].hp, 5)
	assert_eq(kept.party[0].xp, 11)


func test_a_trial_lost_leaves_the_game_as_it_was() -> void:
	game.save.map = "sol"
	game.save.at = Vector2i(22, 6)
	game.save.note_owned()
	game.save.store()
	var before := _snapshot()
	var seen := {"picked": 0}
	var pick := func(board: Node) -> void:
		seen.picked += 1
		if seen.picked == 1:
			(board.get_node("Trial_luisin_etapa") as Button).pressed.emit()
		else:
			game.screens.trial_picked.emit("")
	_read_the_counter()
	await _play(func() -> bool: return seen.picked == 2 and not game.world.locked, pick, _doom)
	var after := _snapshot()
	for key: String in before:
		if key != "flags":
			assert_eq(after[key], before[key], "nothing given, nothing taken: %s" % key)
	for flag: String in after.flags:
		assert_true(before.flags.has(flag) or LillomonTips.ORDER.has(flag) or flag == LillomonSave.DAILY, "the only things left are a tip told and whose rematch the day has: %s" % flag)
	assert_false(game._waking, "nobody is sent to wake")
	assert_eq(game.world.map, "sol")
	assert_eq(LillomonSave.load_from().to_dict().money, 77)
	assert_eq(LillomonTrials.diplomas(game.save), [])


func test_a_trial_with_a_turn_limit_ends_when_they_run_out() -> void:
	game.save.party = [LillomonMonster.new("liebarro", 12)]
	game.save.store()
	var seen := {"picked": 0, "limit": 0}
	var pick := func(board: Node) -> void:
		seen.picked += 1
		if seen.picked == 1:
			(board.get_node("Trial_fulgencio") as Button).pressed.emit()
		else:
			game.screens.trial_picked.emit("")
	var met := func(battle: LillomonBattle) -> void:
		seen.limit = battle.turn_limit
		battle.turn_limit = 2
		for m: LillomonMonster in battle.party:
			m.hp = 99999
	_read_the_counter()
	await _play(func() -> bool: return seen.picked == 2 and not game.world.locked, pick, met)
	assert_eq(seen.limit, int(LillomonTrials.trial("fulgencio").rule.turns))
	assert_eq(LillomonTrials.diplomas(game.save), [], "out of turns is not a win")


func test_the_names_for_the_lillostela_are_a_list_nobody_in_the_game_bears() -> void:
	assert_between(LillomonSave.NAMES.size(), 12, 24)
	for language: String in ["es", "en"]:
		var all := ""
		for key: String in LillomonTexts.WORDS[language]:
			var said: Variant = LillomonTexts.WORDS[language][key]
			all += " " + (" ".join(said) if said is Array else str(said))
		for called: String in LillomonSave.NAMES:
			assert_false(RegEx.create_from_string("(?<![\\p{L}])%s(?![\\p{L}])" % called).search(all) != null, "%s is nobody's name and no word of the game (%s)" % [called, language])
	game.save.called = "Vera"
	assert_eq(LillomonSave.from_dict(game.save.to_dict()).called, "Vera", "the name is kept")
	var typed: Dictionary = game.save.to_dict()
	typed["called"] = "Anything typed"
	assert_eq(LillomonSave.from_dict(typed).called, "", "only a name of the list is taken")
	var old: Dictionary = game.save.to_dict()
	old.erase("called")
	var loaded := LillomonSave.from_dict(old)
	assert_eq(loaded.called, "", "a game saved before there were names opens with none")
	assert_eq(loaded.party.size(), 4)
	assert_eq(loaded.money, 77)


func test_the_lillostela_is_made_out_to_the_name_picked_and_the_longest_fits() -> void:
	game.screens.show_lillostela(game.save)
	var plain := _said(game.screens.find_child("Lillostela", true, false))
	assert_true(plain.contains(game.texts.t("lillostela_of_chica")), "with no name it says what it said")
	var longest := ""
	for called: String in LillomonSave.NAMES:
		longest = called if called.length() > longest.length() else longest
	for hero: String in ["chica", "chico"]:
		game.save.hero = hero
		game.save.called = longest
		game.screens.close()
		await get_tree().process_frame
		game.screens.show_lillostela(game.save)
		await get_tree().process_frame
		var sheet: Control = game.screens.find_child("Lillostela", true, false)
		var found := false
		for label: Node in sheet.find_children("*", "Label", true, false):
			var words := label as Label
			if words.text.contains(longest):
				found = true
				assert_lte(LillomonWidgets.written(words).x, words.size.x + 1.0, "%s fits its band" % words.text)
		assert_true(found, "the name is on the sheet")
	game.screens.close()


func test_a_name_is_picked_from_the_pass_and_never_typed() -> void:
	game.screens.show_pass(game.save)
	var pick: Button = game.screens.find_child("PickName", true, false)
	assert_not_null(pick, "the holder of the Lillostela can name it")
	pick.pressed.emit()
	await get_tree().process_frame
	var names: Node = game.screens.find_child("Names", true, false)
	assert_eq(names.get_child_count(), LillomonSave.NAMES.size())
	assert_eq(game.screens.find_children("*", "LineEdit", true, false).size() + game.screens.find_children("*", "TextEdit", true, false).size(), 0, "nothing to type in")
	(names.get_node("Name_Olmo") as Button).pressed.emit()
	await get_tree().process_frame
	assert_eq(game.save.called, "Olmo")
	assert_true((game.screens.find_child("PickName", true, false) as Button).text.contains("Olmo"), "and the pass says so")
	game.save.flags.erase("league_champion")
	game.screens.close()
	await get_tree().process_frame
	game.screens.show_pass(game.save)
	assert_null(game.screens.find_child("PickName", true, false), "nobody names a Lillostela they have not won")
	game.screens.close()


func test_the_pass_counts_the_diplomas() -> void:
	game.screens.show_pass(game.save)
	assert_null(game.screens.find_child("Diplomas", true, false), "none before the first")
	LillomonTrials.pay(game.save, LillomonTrials.trial("sole"))
	LillomonTrials.pay(game.save, LillomonTrials.trial("reme"))
	game.screens.close()
	await get_tree().process_frame
	game.screens.show_pass(game.save)
	await get_tree().process_frame
	var row: Node = game.screens.find_child("Diplomas", true, false)
	assert_not_null(row)
	assert_true(_said(row).contains(game.texts.t("pass_diplomas") % [2, LillomonTrials.TRIALS.size()]))
	assert_true(ResourceLoader.exists("res://assets/stamps/diploma.png"))
	game.screens.close()


func test_the_shelf_shows_what_has_been_won_and_set_on_it() -> void:
	var s: LillomonSave = game.save
	assert_eq(game.shelf_picture(s), "")
	s.flags[LillomonSave.OLD_ONES_BEATEN] = true
	assert_eq(game.shelf_picture(s), "copa_balda", "a cup won before it was carried is on the shelf already")
	s.flags[LillomonSave.CUP_CARRIED] = true
	assert_eq(game.shelf_picture(s), "", "a cup still carried is not")
	s.flags["has_trofeo"] = true
	assert_eq(game.shelf_picture(s), "partido_balda")
	s.flags.erase(LillomonSave.CUP_CARRIED)
	assert_eq(game.shelf_picture(s), "todo_balda")
	for picture: String in ["copa_balda", "partido_balda", "todo_balda", "trofeo", "raqueta"]:
		assert_true(ResourceLoader.exists("res://assets/objects/%s.png" % picture), picture)
	game.world.show_map("casa", Vector2i(6, 2), "up")
	game.save.map = "casa"
	game.world.dress_shelf(game.shelf_picture(s))
	var stood: Sprite2D = game.world.standing.find_child("Trophy", false, false)
	assert_not_null(stood)
	assert_eq(stood.texture.resource_path, "res://assets/objects/todo_balda.png")
	game._interacted("sign", "sign_balda")
	await get_tree().process_frame
	assert_eq(game.dialog._lines[0], game.texts.t("sign_balda_todo"))


func test_the_champions_door_gets_a_note_once_the_old_ones_live_there() -> void:
	game.world.show_map("casco", Vector2i(10, 5), "up")
	game.save.map = "casco"
	game._interacted("sign", "sign_luisin")
	await get_tree().process_frame
	assert_string_contains(game.dialog._lines[0], game.texts.t("sign_luisin_note"))
	await _play(func() -> bool: return not game.dialog.visible, Callable())
	game.save.flags.erase("league_champion")
	game._interacted("sign", "sign_luisin")
	await get_tree().process_frame
	assert_eq(game.dialog._lines[0], game.texts.t("sign_luisin"), "and none before")


func test_the_row_brings_the_whole_gang_one_after_another_with_no_rest() -> void:
	var t := LillomonTrials.trial("pandilla")
	assert_eq(t.foes, LillomonGang.BACK.keys(), "the whole gang, whoever has joined it")
	assert_eq(t.foes, LillomonMaps.graded())
	var teams: Array = LillomonTrials.teams(t, 50)
	assert_eq(teams.size(), t.foes.size())
	for language: String in ["es", "en"]:
		var rule: String = LillomonTexts.for_language(language).t("trial_rule_row")
		for count: String in ["seis", "siete", "six", "seven", "6", "7"]:
			assert_false(rule.to_lower().contains(count), "the board's card says no number: %s" % rule)
	for i in teams.size():
		assert_eq(teams[i].size(), int(t.each))
		assert_eq(teams[i][-1][0], LillomonGang.BACK[t.foes[i]][-1][0], "each with their star")
	var seen := {"fights": 0, "picked": 0, "hurt": 0}
	var pick := func(board: Node) -> void:
		seen.picked += 1
		if seen.picked == 1:
			(board.get_node("Trial_pandilla") as Button).pressed.emit()
		else:
			game.screens.trial_picked.emit("")
	var met := func(battle: LillomonBattle) -> void:
		seen.fights += 1
		if seen.fights == 1:
			battle.party[1].hp = 7
		else:
			assert_eq(battle.party[1].hp, 7, "nobody rests between two of them")
		_fell(battle)
	_read_the_counter()
	await _play(func() -> bool: return seen.picked == 2 and not game.world.locked, pick, met)
	assert_eq(seen.fights, teams.size())
	assert_true(LillomonTrials.won(game.save, "pandilla"))
	assert_eq(game.save.party[1].hp, game.save.party[1].max_hp(), "and the player's own are as they were")
	assert_eq(LillomonGang.polished(game.save), [], "the row polishes nobody's pin")


func test_the_gang_come_back_with_six_their_star_in_its_last_form_and_two_plans() -> void:
	assert_eq(LillomonGang.BACK.keys(), LillomonMaps.graded(), "the special trainers, all of them, in the maps' order")
	assert_eq(LillomonGang.BACK.keys().find("adela"), LillomonGang.BACK.keys().find("gabriel") + 1, "the fourth of Coslada comes back right after the first")
	var stars := {}
	for id: String in LillomonGang.BACK:
		var written: Array = LillomonGang.BACK[id]
		assert_eq(written.size(), 6, id)
		var star: Array = written[-1]
		assert_eq(LillomonBestiary.nexts(star[0]), [], "%s is a last form" % star[0])
		var line: String = LillomonBestiary.base_of(LillomonTrials.person(id).team[0 if id == "arturo" else -1][0])
		assert_eq(LillomonBestiary.base_of(star[0]), line, "of the line %s always had" % id)
		assert_false(stars.has(star[0]), "nobody shares a star")
		stars[star[0]] = true
		var own := LillomonTechniques.signature(star[0])
		assert_ne(own, "")
		assert_eq(star.size(), 4, "two plans")
		assert_ne(star[2], star[3])
		for second: bool in [false, true]:
			var team: Array = LillomonGang.team(id, 1, second)
			assert_eq(team.size(), 6)
			for i in 6:
				assert_eq(int(team[i][1]), int(written[i][1]), "never under what is written")
				var m: LillomonMonster = game.with_plan(LillomonMonster.new(team[i][0], team[i][1]), team[i][2])
				if not team[i][2].is_empty():
					assert_eq(m.techniques(), team[i][2], "%s can fight with the plan written for it at its lowest level" % team[i][0])
			var top: LillomonMonster = game.with_plan(LillomonMonster.new(team[-1][0], team[-1][1]), team[-1][2])
			assert_true(top.techniques().has(own), "%s uses its own technique in either plan" % star[0])
		var high: Array = LillomonGang.team(id, 60)
		assert_eq(int(high[-1][1]), 59, "the star one under the player's best")
		for member: Array in high:
			assert_lte(int(member[1]), 59)
		for language: String in ["es", "en"]:
			var texts := LillomonTexts.for_language(language)
			for key: String in ["_back", "_back_lost", "_back_won", "_back_after"]:
				assert_false(texts.lines(id + key).is_empty(), "%s%s is written in %s" % [id, key, language])


func _talk_to(map: String, id: String) -> void:
	var who := LillomonMaps.npc(map, id)
	var at := Vector2i(who.at[0], who.at[1])
	game.world.show_map(map, at + Vector2i.DOWN, "up")
	game.save.map = map
	game.save.at = at + Vector2i.DOWN
	game._interacted("person", id)


func _answer(until: Callable, met := Callable()) -> void:
	var fights := {}
	for i in 30000:
		if until.call():
			return
		if game.dialog.asking and game.dialog._index == game.dialog._lines.size() - 1:
			game.dialog.answer(0)
		elif game.dialog.visible:
			game.dialog.advance()
		elif game.battle_view.visible and game.battle_view.battle != null:
			var battle: LillomonBattle = game.battle_view.battle
			if not fights.has(battle):
				fights[battle] = true
				met.call(battle)
			if battle.must_switch and game.battle_view._overlay != null:
				game.battle_view._close_overlay()
				game.battle_view._choose(LillomonBattle.SWITCH + str(battle.party.find(LillomonBattle._first_up(battle.party))), true)
			elif not game.battle_view._busy:
				game.battle_view._choose(LillomonBattle.best_choice(battle.mine, battle.foe))
		await get_tree().process_frame
	fail_test("the story did not get there")


## Waits for what was started to end, and for a screen closed to be gone.
func _settled() -> void:
	for i in 3:
		await get_tree().process_frame
	await _answer(_idle)
	for i in 3:
		await get_tree().process_frame


func _idle() -> bool:
	return not game.battle_view.visible and not game.dialog.visible and not game.world.locked


func test_the_rabbit_is_one_child_s_star_and_on_nobody_else_s_bench() -> void:
	var stars: Array = LillomonGang.BACK.values().map(func(written: Array) -> String: return written[-1][0])
	assert_eq(LillomonGang.BACK.adela[-1][0], "pattyreina", "her rabbit in its last form")
	assert_eq(stars.count("pattyreina"), 1)
	for id: String in LillomonGang.BACK:
		var of_the_line: Array = LillomonGang.team(id, 50).filter(func(member: Array) -> bool: return LillomonBestiary.base_of(member[0]) == "patty")
		assert_eq(of_the_line.size(), int(id == "adela"), "nobody else carries one of the rabbit's line (%s)" % id)
		assert_true(LillomonGang.team(id, 50).all(func(member: Array) -> bool: return LillomonBestiary.base_of(member[0]) != "liebarro"), "and the hare of the fields is nobody's (%s)" % id)


func test_four_friends_have_four_of_their_own_and_their_star_for_a_friendly_at_the_player_s_height() -> void:
	assert_eq(LillomonGang.FRIENDS.keys(), ["manu", "alberto", "pablo", "diego"])
	var whose := {}
	for id: String in LillomonGang.FRIENDS:
		var written: Array = LillomonGang.FRIENDS[id]
		assert_eq(written.size(), 5, id)
		assert_eq(written[-1][0], LillomonGang.STARS[id], "their star last")
		assert_has(written[-1][2], LillomonTechniques.signature(written[-1][0]), "with its own technique")
		for member: Array in written:
			assert_eq(LillomonBestiary.nexts(member[0]), [], "%s is a last form" % member[0])
			var line: String = LillomonBestiary.base_of(member[0])
			assert_eq(whose.get(line, id), id, "the line of %s is one friend's alone" % member[0])
			whose[line] = id
		var low: Array = LillomonGang.friend_team(id, 1)
		var high: Array = LillomonGang.friend_team(id, 60)
		for i in 5:
			assert_eq([low[i][0], low[i][1]], [written[i][0], int(written[i][1])], "as written, and never under it")
			assert_eq(high[i][0], written[i][0], "the same creature at any height")
			assert_eq(int(high[i][1]), 60, "nobody past the highest level")
		var mid: Array = LillomonGang.friend_team(id, 52)
		assert_eq(mid.map(func(member: Array) -> int: return member[1]), [54, 54, 54, 54, 54], "all five two over the player's best")
		for member: Array in written:
			assert_eq(member.size(), 3, "%s fights to a plan" % member[0])
			assert_true(LillomonMonster.new(member[0], int(member[1])).choose(member[2]), "that it knows as written")
		for language: String in ["es", "en"]:
			var texts := LillomonTexts.for_language(language)
			for key: String in ["_reta", "_reta_2", "_reta_lost", "_reta_won"]:
				assert_false(texts.lines(id + key).is_empty(), "%s%s is written in %s" % [id, key, language])


func test_a_friend_asks_for_a_friendly_a_day_that_pays_no_coin_and_costs_nothing_lost() -> void:
	var seen := {"foes": []}
	var met := func(battle: LillomonBattle) -> void:
		seen.foes = battle.foes.map(func(m: LillomonMonster) -> Array: return [m.species, m.level])
		assert_true(battle.smart, "as a leader's fight")
		_fell(battle)
	var coins: int = game.save.money
	_talk_to("tractores", "alberto")
	await _answer(_idle, met)
	assert_eq(seen.foes, [["paradon", 52], ["retrason", 52], ["adelanton", 52], ["bidoncol", 52], ["derrapon", 52]], "his four and his star, two over the player's best")
	assert_true(game.save.flags.get(LillomonGang.STAR_GIVEN + "alberto", false), "the first one won, he hands his star over")
	assert_eq([game.save.party[-1].species, game.save.party[-1].level], ["derrapon", LillomonGang.STAR_LEVEL])
	assert_eq(game.save.party.size(), 5)
	assert_eq(int(game.save.flags.get(LillomonGang.FRIEND_DAY + "alberto", -1)), game._day(), "the day is kept")
	assert_true(game.save.flags.get(LillomonGang.FRIEND_WON + "alberto", false))
	assert_eq(game.save.money, coins, "no coin changes hands")
	seen.foes = []
	_talk_to("tractores", "alberto")
	await _answer(_idle, met)
	assert_eq(seen.foes, [], "one a day: he goes on with his usual lines")
	game.today = game._day() + 1
	_talk_to("tractores", "alberto")
	await _answer(_idle, met)
	assert_eq(seen.foes.size(), 5, "and another the day after")
	assert_eq(game.save.party.size() + game.save.box.size(), 5, "the star is handed over once")
	_talk_to("villanueva", "pablo")
	await _answer(_idle, _doom)
	assert_false(game.save.flags.has(LillomonGang.FRIEND_DAY + "pablo"), "lost, the day is not spent")
	assert_false(game.save.worn_out(), "and the team is healed where it stood")
	assert_eq(game.save.map, "villanueva")
	assert_eq(game.save.money, coins)


func test_a_star_is_handed_over_once_by_whoever_was_already_beaten_and_goes_to_the_box_of_a_full_team() -> void:
	assert_eq(LillomonGang.STARS.keys(), ["gabriel", "bruno", "emma", "manu", "alberto", "pablo", "diego", "javi", "adela"])
	for giver: String in LillomonGang.STARS:
		if LillomonGang.STAR_FIRST.has(LillomonGang.STARS[giver]):
			assert_eq(LillomonBestiary.base_of(LillomonGang.STARS[giver]), LillomonGang.STARS[giver], "%s gives the first form of a line" % giver)
			assert_lt(LillomonGang.star_level(giver), int(LillomonBestiary.SPECIES[LillomonGang.STARS[giver]].at), "under the level it grows at")
		else:
			assert_true(LillomonBestiary.SINGULAR.has(LillomonGang.STARS[giver]), "%s gives one of one form" % giver)
			assert_eq(LillomonGang.star_level(giver), LillomonGang.STAR_LEVEL)
		assert_true(LillomonBestiary.LAST_PAGES.has(LillomonGang.STARS[giver]), "with its page among the last")
		for language: String in ["es", "en"]:
			assert_false(LillomonTexts.for_language(language).lines(giver + "_estrella").is_empty(), "%s has words for it in %s" % [giver, language])
	var save := LillomonSave.new()
	assert_false(LillomonGang.star_due("emma", save))
	save.flags[LillomonGang.WON + "emma"] = true
	assert_true(LillomonGang.star_due("emma", save), "a child beaten since coming back")
	save.flags[LillomonGang.FRIEND_WON + "diego"] = true
	assert_true(LillomonGang.star_due("diego", save), "a friend beaten in a friendly")
	assert_false(LillomonGang.star_due("javi", save))
	save.flags[LillomonSave.BIG_MATCH_WON] = true
	assert_true(LillomonGang.star_due("javi", save), "the captain with the Big Match won")
	assert_false(LillomonGang.star_due("amaya", save), "nobody else has one")
	game.save.party.append(LillomonMonster.new("hornazo", 50))
	game.save.flags[LillomonGang.WON + "emma"] = true
	game.save.flags["beat_emma"] = true
	var owned: int = game.save.box.size()
	_talk_to("valleaguado", "emma")
	await _answer(_idle)
	assert_true(game.save.flags.get(LillomonGang.STAR_GIVEN + "emma", false), "a game that had already beaten her gets it the next time she is spoken to")
	assert_eq(game.save.party.size(), 5)
	assert_eq(game.save.box.size(), owned + 1, "a full team sends it to the box")
	assert_eq([game.save.box[-1].species, game.save.box[-1].level], ["piruetina", LillomonGang.STAR_LEVEL])
	assert_true(game.save.caught.has("piruetina"))
	_talk_to("valleaguado", "emma")
	await _answer(_idle, func(_battle: LillomonBattle) -> void: pass)
	assert_eq(game.save.box.size(), owned + 1, "once, whatever comes of fighting her again")


func test_no_friendly_is_asked_before_the_lillostela_nor_of_the_one_held_in_meco() -> void:
	var fought := {"any": false}
	var met := func(_battle: LillomonBattle) -> void:
		fought.any = true
	game.save.flags[LillomonSave.DEAL_HELD] = true
	_talk_to("meco", "negociante_meco")
	await _answer(_idle, met)
	game.save.flags.erase(LillomonSave.DEAL_HELD)
	game.save.flags.erase(LillomonSave.LEAGUE_WON)
	for where: Array in [["tractores", "alberto"], ["villanueva", "pablo"]]:
		_talk_to(where[0], where[1])
		await _answer(_idle, met)
	assert_false(fought.any)
	assert_eq(game.save.flags.keys().filter(func(flag: String) -> bool: return flag.begins_with(LillomonGang.FRIEND_DAY)), [])


func test_a_diploma_of_the_row_won_before_the_gang_grew_is_kept() -> void:
	var save := LillomonSave.new()
	save.flags[LillomonTrials.WON + "pandilla"] = true
	save.flags["beat_gabriel"] = true
	var again := LillomonSave.from_dict(save.to_dict())
	assert_true(LillomonTrials.won(again, "pandilla"))
	assert_true(LillomonTrials.diplomas(again).has("pandilla"))
	var money: int = again.money
	assert_false(LillomonTrials.pay(again, LillomonTrials.trial("pandilla")), "and its prize is not paid again")
	assert_eq(again.money, money)
	assert_false(again.flags.get("beat_adela", false), "the one who joined is one more to meet")


func test_after_the_lillostela_one_of_the_gang_fights_with_six_and_polishes_the_pin() -> void:
	game.save.flags["beat_bruno"] = true
	game.save.store()
	var seen := {"foes": []}
	var met := func(battle: LillomonBattle) -> void:
		seen.foes = battle.foes.map(func(m: LillomonMonster) -> Array: return [m.species, m.level])
		assert_true(battle.smart, "as a leader's fight")
		assert_true(battle.foes[-1].techniques().has("derrumbe"), "the star uses its own technique")
		_fell(battle)
	_talk_to("casco", "bruno")
	await _answer(_idle, met)
	assert_eq(seen.foes.size(), 6)
	assert_eq(seen.foes[-1], ["murallon", 49], "the star one under the player's best")
	assert_true(LillomonGang.won(game.save, "bruno"))
	assert_true(LillomonSave.load_from().flags.get("back_bruno", false), "saved")
	assert_gt(game.save.money, 77, "and paid")
	assert_eq(int(game.save.bag.get("tortilla", 0)), 0, "what the first win gave is not given twice")
	game.screens.show_pass(game.save)
	assert_not_null(game.screens.find_child("Polished", true, false), "the pass counts the polished pin")
	game.screens.close()
	_talk_to("casco", "bruno")
	await get_tree().process_frame
	assert_true(game.dialog._lines == game.texts.lines("bruno_back_after") or game.dialog.asking or game.dialog._lines == game.texts.lines("bruno_rematch"), "then he talks, or asks for the day's rematch")


func test_the_fourth_of_coslada_comes_back_with_six_and_her_rabbit_in_its_last_form() -> void:
	var seen := {"foes": []}
	var met := func(battle: LillomonBattle) -> void:
		seen.foes = battle.foes.map(func(m: LillomonMonster) -> Array: return [m.species, m.level])
		assert_true(battle.smart, "as a leader's fight")
		assert_true(battle.foes[-1].techniques().has(LillomonTechniques.signature("pattyreina")), "the star uses its own technique")
		_fell(battle)
	_talk_to("puerto", "adela")
	await _answer(_idle, met)
	assert_eq(seen.foes.size(), 6)
	assert_eq(seen.foes[-1], ["pattyreina", 49], "the star one under the player's best")
	assert_true(game.save.flags.get("beat_adela", false), "the first pin")
	assert_true(LillomonGang.won(game.save, "adela"), "and the polished one")
	assert_eq(int(game.save.bag.get("bocata", 0)), 4, "and the thing a first win gives")
	game.screens.show_pass(game.save)
	await get_tree().process_frame
	var pins: Label = game.screens.find_child("Pins", true, false)
	assert_string_contains(pins.text, game.texts.t("name_adela"))
	assert_string_contains(pins.text, str(LillomonMaps.graded().size()), "the pass counts her among those to meet")
	game.screens.close()


func test_whoever_never_beat_one_of_the_gang_still_gets_the_first_win_s_gifts() -> void:
	var boxed: int = game.save.box.size() + game.save.party.size()
	_talk_to("trebol", "amaya")
	await _answer(_idle, _fell)
	assert_true(game.save.flags.get("beat_amaya", false), "the first pin")
	assert_true(LillomonGang.won(game.save, "amaya"), "and the polished one")
	assert_true(game.save.flags.get("brought_amaya", false), "her gift box is handed over")
	assert_eq(game.save.box.size() + game.save.party.size(), boxed + 1)
	_talk_to("valleaguado", "emma")
	await _answer(_idle, _fell)
	assert_eq(int(game.save.bag.get("bocata", 0)), 4, "and the thing a first win gives")


func test_losing_to_one_of_the_gang_come_back_costs_nothing_and_before_the_lillostela_nothing_changes() -> void:
	game.save.store()
	_talk_to("casco", "bruno")
	await _answer(_idle, _doom)
	assert_false(LillomonGang.won(game.save, "bruno"))
	assert_false(game.save.flags.get("beat_bruno", false))
	assert_eq(game.save.money, 77)
	assert_false(game._waking)
	assert_eq(game.world.map, "casco")
	assert_true(game.save.party.all(func(m: LillomonMonster) -> bool: return m.hp == m.max_hp()), "healed where they stand")
	game.save.flags.erase("league_champion")
	var seen := {"foes": 0}
	_talk_to("casco", "bruno")
	await _answer(_idle, func(battle: LillomonBattle) -> void:
		seen.foes = battle.foes.size()
		_fell(battle))
	assert_eq(seen.foes, 4, "before the Lillostela he brings the team he always had")
	assert_false(LillomonGang.won(game.save, "bruno"))


func test_every_halt_of_the_train_has_its_panel_and_a_square_to_stand_on_before_it() -> void:
	var line := ["lago", "villa", "vicalvaro", "casco", "estacion", "torrejon", "garena", "alcala", "apeadero", "azuqueca", "puente_arabe"]
	assert_eq(LillomonMaps.STATIONS.keys(), line.filter(func(map: String) -> bool: return LillomonMaps.STATIONS.has(map)), "from Madrid to Guadalajara, as the line runs")
	for town: String in ["casco", "estacion", "alcala", "apeadero", "villa", "vicalvaro", "lago"]:
		assert_true(LillomonMaps.STATIONS.has(town), town)
	assert_false(LillomonMaps.STATIONS.has("rivas"), "no train goes there")
	for map: String in LillomonMaps.STATIONS:
		var stop: Dictionary = LillomonMaps.STATIONS[map]
		var at := Vector2i(stop.at[0], stop.at[1])
		assert_true(LillomonMaps.walkable(map, at), "the train leaves the player on ground in %s" % map)
		var step: Vector2i = {"up": Vector2i.UP, "down": Vector2i.DOWN}[stop.look]
		var panel: Array = LillomonMaps.MAPS[map].signs.filter(func(sign: Dictionary) -> bool: return sign.text == stop.sign)
		assert_eq(panel.size(), 1, "%s has its panel" % map)
		assert_eq(Vector2i(panel[0].at[0], panel[0].at[1]), at + step, "and the player faces it in %s" % map)
		assert_eq(LillomonMaps.halt_of(map, stop.sign), map)
		for language: String in ["es", "en"]:
			assert_ne(LillomonTexts.for_language(language).halt(map), "map_" + map)
	assert_string_contains(LillomonTexts.for_language("es").halt("estacion"), "San Fernando", "a ticket says the name on the panel")
	assert_eq(LillomonMaps.halt_of("estacion", "sign_ventanilla"), "")
	assert_true(game.STAMPS.has(LillomonMaps.TRAINS_FROM))


func test_a_ticket_is_sold_only_with_the_trains_running_and_only_to_halts_already_walked() -> void:
	game.save.flags = {"seen_estacion": true, "seen_apeadero": true, "seen_tahona": true}
	assert_eq(LillomonMaps.halts(game.save.flags, "estacion"), ["apeadero"], "only halts, only walked, never the one it leaves from")
	assert_eq(LillomonMaps.halts(game.save.flags, "alcala"), ["estacion", "apeadero"])
	assert_eq(LillomonMaps.halts({"seen_estacion": true, "seen_villa": true, "seen_casco": true, "seen_apeadero": true}, "estacion"), ["villa", "casco", "apeadero"], "in the order the train meets them")
	game.save.stamps = ["pano"]
	game.world.show_map("estacion", Vector2i(6, 8), "up")
	game.save.map = "estacion"
	for stamps: Array in [["pano"], game.STAMPS.duplicate()]:
		game.save.stamps = stamps
		if stamps.size() > 1:
			game.save.flags = {"seen_estacion": true}
		game._interacted("sign", "sign_estacion")
		await _answer(func() -> bool: return game.screens.find_child("Halts", true, false) != null)
		for map: String in LillomonMaps.STATIONS:
			assert_null(game.screens.find_child("Halt_" + map, true, false), "with the trains stopped, or nowhere walked, the line is only looked at")
		(game.screens.find_child("NoHalt", true, false) as Button).pressed.emit()
		await _settled()
		assert_eq(game.world.map, "estacion")


func test_the_train_takes_the_player_to_the_panel_of_a_halt_walked_and_staying_costs_nothing() -> void:
	game.save.flags["seen_estacion"] = true
	game.save.flags["seen_apeadero"] = true
	game.save.flags["seen_lago"] = true
	game.save.store()
	var coins: int = game.save.money
	game.world.show_map("estacion", Vector2i(6, 8), "up")
	game.save.map = "estacion"
	game._interacted("sign", "sign_estacion")
	await _answer(func() -> bool: return game.screens.find_child("Halts", true, false) != null)
	assert_null(game.screens.find_child("Halt_alcala", true, false), "a halt never walked is not offered")
	assert_null(game.screens.find_child("Halt_estacion", true, false))
	(game.screens.find_child("NoHalt", true, false) as Button).pressed.emit()
	await _settled()
	assert_eq(game.world.map, "estacion", "staying stays")
	game._interacted("sign", "sign_estacion")
	await _answer(func() -> bool: return game.screens.find_child("Halts", true, false) != null)
	(game.screens.find_child("Halt_lago", true, false) as Button).pressed.emit()
	await _settled()
	assert_eq(game.world.map, "lago")
	assert_eq(game.world.player_at, Vector2i(12, 21))
	assert_eq(game.save.money, coins, "the ticket is free")
	var kept := LillomonSave.load_from()
	assert_eq(kept.map, "lago", "and the game is kept there")
	assert_eq(kept.at, Vector2i(12, 21))
	game._interacted("sign", "sign_casa_campo")
	await _answer(func() -> bool: return game.screens.find_child("Halts", true, false) != null)
	(game.screens.find_child("Halt_apeadero", true, false) as Button).pressed.emit()
	await _settled()
	assert_eq(game.world.map, "apeadero", "and back from any halt")


func test_the_station_of_the_old_town_sells_its_ticket_too() -> void:
	game.save.flags["seen_casco"] = true
	game.save.flags["seen_estacion"] = true
	game.save.store()
	game.save.map = "casco"
	game.save.at = Vector2i(16, 20)
	game.screens.close()
	game._enter_world()
	game.world.face("up")
	game.world.interact()
	await _answer(func() -> bool: return game.screens.find_child("Halts", true, false) != null)
	(game.screens.find_child("Halt_estacion", true, false) as Button).pressed.emit()
	await _settled()
	assert_eq(game.world.map, "estacion")
	game.world.interact()
	await _answer(func() -> bool: return game.screens.find_child("Halts", true, false) != null)
	(game.screens.find_child("Halt_casco", true, false) as Button).pressed.emit()
	await _settled()
	assert_eq(game.world.map, "casco")
	assert_eq(game.world.player_at, Vector2i(16, 20), "and it brings the player back to it")


func test_every_row_of_the_board_holds_its_lines_whole_in_both_languages() -> void:
	game.save.party = [LillomonMonster.new("relampardal", 50), LillomonMonster.new("campanaria", 50), LillomonMonster.new("mangaviento", 50), LillomonMonster.new("bocarriega", 50), LillomonMonster.new("garrapinon", 50)]
	game.save.flags["trial_sole"] = true
	for language: String in ["es", "en"]:
		game.screens.texts = LillomonTexts.for_language(language)
		game.screens.show_trials(game.save)
		for i in 6:
			await get_tree().process_frame
		var board: Node = game.screens.find_child("Trials", true, false)
		assert_eq(board.get_child_count(), LillomonTrials.TRIALS.size())
		for row: Button in board.get_children():
			var inner := row.get_global_rect().grow(-8.0)
			var wrapped := 0
			for line: Label in row.find_children("", "Label", true, false):
				var rect := line.get_global_rect()
				assert_true(inner.encloses(rect), "%s: \"%s\" is inside its row (%s)" % [row.name, line.text, language])
				assert_almost_eq(rect.size.y, line.get_line_count() * line.get_line_height() + 4.0, 1.5, "%s: no empty line under \"%s\" (%s)" % [row.name, line.text, language])
				assert_lte(line.get_minimum_size().x, rect.size.x + 0.5, "no word is cut")
				wrapped += int(line.get_line_count() > 1)
			if row.name == "Trial_hilaria":
				assert_gt(wrapped, 0, "a team with long names wraps the line of who comes")
		game.screens.close()
		await get_tree().process_frame
	game.screens.texts = game.texts


func _owned(species: String) -> Array:
	return (game.save.party + game.save.box).filter(func(m: LillomonMonster) -> bool: return m.species == species)


func test_the_keepers_of_the_bar_fight_with_their_two_and_neither_is_met_in_the_grass() -> void:
	var keeper := LillomonTrials.person("primo_ruben")
	assert_eq(keeper.offers, ["cubitin", "galletin"])
	assert_eq(keeper.team.size(), 5)
	assert_eq([keeper.team[3][0], keeper.team[4][0]], keeper.offers, "theirs are the last two out")
	assert_eq([keeper.turns[3], keeper.turns[4]], ["primo_fabio", "primo_ruben"], "each sends his own")
	for species: String in keeper.offers:
		assert_true(LillomonBestiary.SINGULAR.has(species))
		assert_eq(LillomonBestiary.nexts(species), [], "one form for good")
		assert_eq(LillomonBestiary.base_of(species), species)
		assert_ne(LillomonTechniques.signature(species), "")
		assert_eq(LillomonMaps.homes(species), [], "%s lives nowhere" % species)
		for language: String in ["es", "en"]:
			assert_ne(LillomonTexts.for_language(language).t("page_" + species), "page_" + species)
		for view: String in ["", "poses/", "back/", "back/poses/"]:
			assert_true(ResourceLoader.exists("res://assets/creatures/%s%s.png" % [view, species]), "%s%s is drawn" % [view, species])


func test_a_game_with_the_ninth_stamp_picks_one_of_the_two_and_the_other_comes_with_their_trial() -> void:
	game.save.flags["beat_primo_ruben"] = true
	game.save.store()
	_talk_to("bar", "primo_ruben")
	await _answer(_idle)
	assert_eq(game.save.flags.get("picked_primo_ruben"), "cubitin", "the one picked is kept")
	assert_eq(_owned("cubitin").size(), 1)
	assert_eq(_owned("cubitin")[0].level, 46, "a few levels under the player's best")
	assert_eq(_owned("galletin").size(), 0, "the other waits")
	assert_true(game.save.caught.has("cubitin"), "and it is in the album")
	assert_eq(LillomonSave.load_from().flags.get("picked_primo_ruben"), "cubitin", "saved")
	_talk_to("bar", "primo_ruben")
	await _settled()
	assert_eq(_owned("cubitin").size(), 1, "asked once")
	assert_eq(_owned("galletin").size(), 0)
	game.save.flags["trial_primo_ruben"] = true
	_talk_to("bar", "primo_ruben")
	await _settled()
	assert_eq(_owned("galletin").size(), 1, "their trial won, the other comes")
	assert_true(game.save.flags.get("both_primo_ruben", false))
	_talk_to("bar", "primo_ruben")
	await _settled()
	assert_eq(_owned("galletin").size(), 1, "once")
	assert_eq(_owned("cubitin").size(), 1)


func test_whoever_won_their_trial_before_picking_gets_both_at_once() -> void:
	game.save.flags["beat_primo_ruben"] = true
	game.save.flags["trial_primo_ruben"] = true
	_talk_to("bar", "primo_ruben")
	await _settled()
	assert_eq(_owned("cubitin").size(), 1)
	assert_eq(_owned("galletin").size(), 1)


func test_the_pages_of_the_bestiary_go_starters_ordinary_old_ones_and_legendaries() -> void:
	var order: Array = LillomonBestiary.pages()
	assert_eq(order.size(), LillomonBestiary.SPECIES.size())
	assert_eq(LillomonBestiary.each_once(order), order, "each species has one page")
	assert_eq(order.slice(0, 9), ["cangrillo", "pinzarro", "acequion", "lagarroca", "lagarrisco", "murallon", "chispin", "chisparron", "relampardal"])
	var numbers := LillomonScreens.page_numbers()
	assert_eq([numbers["mapillo"], numbers["mapachorro"]], [111, 112])
	assert_eq([numbers["vellocin"], numbers["abejarrayo"]], [113, 122])
	assert_eq([numbers["cubitin"], numbers["galletin"]], [123, 124], "the two of the bar close the ordinary ones")
	assert_eq(order.slice(124, 130), LillomonBestiary.OLD_ONES)
	assert_eq(order.slice(130, 134), ["mayriton", "travesierpe", "cantanoche", "ballenares"], "the three Wayfarers, then the one of the lists")
	assert_eq(order.slice(134), ["dudu", "dudurrey", "chupetoso", "pelotazo", "derrapon", "encajon", "tumbon", "relaton", "palosaurio", "algodogo", "piruetina", "patty", "pattyreina"], "and those found last close it")
	assert_eq(numbers["praderon"], numbers["barrizal"] + 1, "a form added to a line takes the page after it, and the later ones move")
	var legends: Array = LillomonMaps.legends() + LillomonJousts.GIVES
	legends.sort()
	var written: Array = LillomonBestiary.LEGEND_PAGES.duplicate()
	written.sort()
	assert_eq(written, legends, "every legendary, of the maps or of the lists, has its page")
	var marked: Array = LillomonBestiary.SPECIES.keys().filter(func(id: String) -> bool: return LillomonBestiary.legendary(id))
	marked.sort()
	assert_eq(written, marked, "and nobody else has one among theirs")


func test_every_grown_form_stands_beside_its_line_in_the_bestiary() -> void:
	var order: Array = LillomonBestiary.pages()
	for id: String in order:
		for grown: String in LillomonBestiary.nexts(id):
			assert_gt(order.find(grown), order.find(id), "%s comes after %s" % [grown, id])
			for other: String in order.slice(order.find(id) + 1, order.find(grown)):
				assert_eq(LillomonBestiary.base_of(other), LillomonBestiary.base_of(id), "%s stands between %s and %s" % [other, id, grown])
	assert_eq(order.find("urracero"), order.find("chatarraca") + 1)
	assert_eq(order.find("somierana"), order.find("muellin") + 1)


func test_a_game_saved_before_the_pages_moved_keeps_what_it_saw_and_caught() -> void:
	var save := LillomonSave.new()
	save.seen = {"chatarraca": true, "urracero": true, "muellin": true, "castasca": true}
	save.caught = {"urracero": true, "muellin": true}
	var again := LillomonSave.from_dict(save.to_dict())
	assert_eq(again.seen.keys(), ["chatarraca", "urracero", "muellin", "castasca"])
	assert_eq(again.caught.keys(), ["urracero", "muellin"])


func test_going_back_from_the_choice_of_the_two_picks_neither_and_it_is_asked_again() -> void:
	game.save.flags["beat_primo_ruben"] = true
	_talk_to("bar", "primo_ruben")
	for i in 3000:
		if game.dialog.asking and game.dialog._index == game.dialog._lines.size() - 1:
			break
		if game.dialog.visible:
			game.dialog.advance()
		await get_tree().process_frame
	assert_true(game.dialog.asking, "the question is on the screen")
	game.dialog._answers_for = 99.0
	game.dialog.refuse()
	await _settled()
	assert_false(game.save.flags.has("picked_primo_ruben"), "nothing was picked")
	assert_eq(_owned("cubitin").size() + _owned("galletin").size(), 0)
	_talk_to("bar", "primo_ruben")
	await _answer(_idle)
	assert_eq(_owned("cubitin").size(), 1, "asked again on the next visit")


func test_a_fight_mark_thins_out_while_the_hero_stands_behind_it() -> void:
	var bruno := LillomonMaps.npc("casco", "bruno")
	var at := Vector2i(bruno.at[0], bruno.at[1])
	game.world.show_map("casco", at + Vector2i.UP, "down")
	game.world.mark("bruno", true)
	game.world._process(0.0)
	assert_almost_eq(game.world.people["bruno"].mark.modulate.a, LillomonWorld.MARK_OVER_HERO, 0.01, "the hero shows through it")
	game.world.show_map("casco", at + Vector2i.DOWN, "up")
	game.world.mark("bruno", true)
	game.world._process(0.0)
	assert_almost_eq(game.world.people["bruno"].mark.modulate.a, 1.0, 0.01)


func test_a_fight_says_when_the_one_out_has_no_breath_for_anything() -> void:
	var view: Variant = game.battle_view
	var mine: LillomonMonster = game.save.party[0]
	view.battle = LillomonBattle.new(game.save.party, [LillomonMonster.new("ciguin", 5)], true, 1, game.save.bag)
	assert_eq(view._breathless(), "", "with breath, nothing is said")
	mine.aliento = 0
	assert_string_contains(view._breathless(), mine.name())
	view.battle = null
