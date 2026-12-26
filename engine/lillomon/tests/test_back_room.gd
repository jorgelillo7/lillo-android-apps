extends GutTest
## The back room of the lemonade stall: who can be put up, what the dealer puts up, the fight on a
## rush and what winning, losing and winning back leave in the game, played through the real main
## scene.

var SAVE := "user://test-back-room-settings-%d.cfg" % OS.get_process_id()
const DEALER := {"id": "negociante", "actor": "diego"}
const LEVEL := 24

var game: Node
var _done := false


func before_each() -> void:
	LilloSettings.redirect = SAVE
	LilloSettings.wipe(SAVE)
	game = load("res://main.tscn").instantiate()
	game.texts = LillomonTexts.for_language("es")
	add_child_autofree(game)
	game.battle_view.pause = 0.01
	await get_tree().process_frame
	game.screens.close()
	game.save.party = [_of(LillomonBackRoom.UNCOMMON, 0), _of(LillomonBackRoom.COMMON, 0), _of(LillomonBackRoom.COMMON, 1), _of(LillomonBackRoom.COMMON, 2)]
	game.save.stamps = ["pano", "chatarra", "maqueta"]
	game.save.flags = {"rival": true, LillomonSave.DEAL_FREED: true}
	for map: String in LillomonMaps.MAPS:
		game.save.flags[LillomonAtlas.SEEN + map] = true
		for obstacle: Dictionary in LillomonMaps.obstacles(map):
			game.save.flags[LillomonMaps.OPENED + str(obstacle.id)] = true
	game.save.money = 77
	game.today = 100
	game._enter_world()
	_done = false


func after_each() -> void:
	LilloSettings.wipe(SAVE)
	LilloSettings.redirect = ""


## The `n`th line of `rarity`, in the order of the names, as a creature at LEVEL.
func _of(rarity: String, n: int) -> LillomonMonster:
	var lines: Array = LillomonBackRoom.commonness().keys().filter(func(id: String) -> bool:
		return not LillomonBackRoom.never(id) and LillomonBackRoom.rarity(id) == rarity)
	lines.sort()
	return LillomonMonster.new(LillomonBestiary.grown(lines[n], LEVEL), LEVEL)


## Talks to the dealer about the back room: each question takes the next of `answers` (the one
## that changes nothing when none is left), the choice takes the next of `groups`, and the fight
## goes `how` ("win", "lose").
func _back_room(answers: Array, groups: Array, how := "win") -> void:
	_done = false
	var run := func() -> void:
		await game._back_room(DEALER)
		_done = true
	run.call()
	await _through(answers, groups, how)


func _through(answers: Array, groups: Array, how: String) -> void:
	var fixed := false
	for i in 4000:
		if _done:
			return
		var board: Node = game.screens.find_child("BackRoom", true, false)
		if game.dialog.asking and game.dialog._index == game.dialog._lines.size() - 1:
			game.dialog.answer(answers.pop_front() if not answers.is_empty() else game.dialog._refusal)
		elif game.dialog.visible:
			game.dialog.advance()
		elif game.screens.visible and board != null and not board.is_queued_for_deletion():
			game.screens.back_room_picked.emit(groups.pop_front() if not groups.is_empty() else [])
		elif game.battle_view.visible and not game.battle_view._busy:
			var battle: LillomonBattle = game.battle_view.battle
			if not fixed:
				fixed = true
				var loser: LillomonMonster = battle.foe if how == "win" else battle.mine
				loser.hp = 1
				loser.aliento = 0
			game.battle_view._choose(LillomonBattle.best_choice(battle.mine, battle.foe))
		await get_tree().process_frame
	fail_test("the back room did not end")


func _all() -> Array:
	return game.save.party + game.save.box


func test_only_what_lives_wild_and_was_not_given_is_ever_put_up() -> void:
	var wild := LillomonBackRoom.met_wild()
	for species: String in LillomonBestiary.SPECIES:
		var never := LillomonBackRoom.never(species)
		if LillomonBestiary.SINGULAR.has(species) or LillomonBestiary.OLD_ONES.has(species) or LillomonBestiary.legendary(species):
			assert_true(never, "%s is one of a kind" % species)
		if LillomonBestiary.STARTERS.has(LillomonBestiary.base_of(species)):
			assert_true(never, "%s is of a starter's line" % species)
		if not wild.has(species):
			assert_true(never, "%s lives wild nowhere" % species)
	for gift: String in ["parlotin", "huchin", "regalin", "cubillo", "cubitin", "galletin"]:
		assert_true(LillomonBackRoom.never(gift), "%s was given" % gift)
	assert_false(LillomonBackRoom.never("mapillo"), "what the grass holds can go")
	assert_false(LillomonBackRoom.never("mapachorro"), "and what grows from it")
	assert_true(wild.has("barbazo"), "what a rod brings up lives wild too")


func test_what_the_dealer_puts_up_is_rare_of_the_places_reached_and_never_forbidden() -> void:
	var everywhere := LillomonBackRoom.stock(LillomonMaps.MAPS.keys())
	assert_gt(everywhere.size(), 5)
	for base: String in everywhere:
		assert_eq(LillomonBackRoom.rarity(base), LillomonBackRoom.RARE, base)
		assert_false(LillomonBackRoom.never(base), base)
	var near := LillomonBackRoom.stock(["granja", "canada"])
	assert_false(near.is_empty(), "a game that has seen little still gets what comes up least there")
	for base: String in near:
		assert_true(LillomonMaps.residents("granja").has(base) or LillomonMaps.residents("canada").has(base), "%s lives where the player has been" % base)
		assert_false(LillomonBackRoom.never(base))


func test_what_he_puts_up_is_settled_by_the_day_and_never_beats_the_player_s_by_element() -> void:
	var stock := LillomonBackRoom.stock(LillomonMaps.MAPS.keys())
	var found := 0
	for base: String in LillomonBackRoom.commonness():
		if LillomonBackRoom.never(base):
			continue
		for level: int in [12, 25, 40]:
			var mine := LillomonMonster.new(LillomonBestiary.grown(base, level), level)
			for day in 3:
				var his := LillomonBackRoom.rival(stock, mine, day)
				assert_eq(his, LillomonBackRoom.rival(stock, mine, day), "the same day gives the same one")
				if his == "":
					continue
				found += 1
				var comes := LillomonBackRoom.fighter(his, mine)
				assert_eq(comes.level, mine.level, "at the level of the player's")
				assert_ne(LillomonBestiary.base_of(comes.species), base)
				assert_lte(LillomonBackRoom.danger(comes.elements(), mine.species), 0, "%s does not beat %s by element" % [comes.species, mine.species])
				assert_gte(LillomonBackRoom.standing(mine, comes), LillomonBackRoom.HARDEST - LillomonBackRoom.LONGER, "%s v %s is not lost before it starts" % [mine.species, comes.species])
	assert_gt(found, 100)


func test_a_rush_raises_attack_and_speed_for_the_whole_fight() -> void:
	var mine := LillomonMonster.new("mapachorro", 30)
	var his := LillomonMonster.new("mapachorro", 30)
	var battle := LillomonBattle.new([mine], [his], false, 7, {})
	battle.set_up("normal")
	battle.start_rush()
	assert_eq(his.stages, {"attack": LillomonBattle.RUSH_AT_TOP, "speed": LillomonBattle.RUSH.speed})
	assert_gt(his.fighting("speed"), mine.fighting("speed"))
	for turn in 4:
		if battle.over():
			break
		battle.turn(LillomonTechniques.REST)
		assert_gte(int(his.stages.get("attack", 0)), LillomonBattle.RUSH_AT_TOP, "nothing takes the rush away")
	assert_true(battle.rush)
	assert_eq(LillomonBattle.rush_of(LillomonMonster.new("mapillo", 12)).attack, LillomonBattle.RUSH.attack, "under the highest strength it raises less")


func test_a_common_one_goes_in_threes_and_the_rest_alone() -> void:
	var rows := LillomonBackRoom.rows(game.save)
	assert_eq(rows.map(func(r: Dictionary) -> int: return r.together), [1, 3, 3, 3])
	assert_eq(rows.map(func(r: Dictionary) -> String: return r.why), ["", "", "", ""])
	game.save.party.pop_back()
	rows = LillomonBackRoom.rows(game.save)
	assert_eq(rows.map(func(r: Dictionary) -> String: return r.why), ["", LillomonBackRoom.TOO_FEW, LillomonBackRoom.TOO_FEW], "two common ones are not enough")


func test_the_last_fighter_a_gift_and_the_only_opener_stay_out() -> void:
	game.save.party = [_of(LillomonBackRoom.RARE, 0), LillomonMonster.new("huchin", LEVEL)]
	game.save.party[1].hp = 0
	var rows := LillomonBackRoom.rows(game.save)
	assert_eq(rows[0].why, LillomonBackRoom.LAST_FIGHTER, "nobody else of the team can fight")
	assert_eq(rows[1].why, LillomonBackRoom.NOT_WILD)
	game.save.party[1].hp = 5
	assert_eq(LillomonBackRoom.rows(game.save)[0].why, "")
	var closed: Dictionary = {}
	for map: String in LillomonMaps.MAPS:
		for obstacle: Dictionary in LillomonMaps.obstacles(map):
			if not obstacle.has("item") and closed.is_empty():
				closed = obstacle
	game.save.flags.erase(LillomonMaps.OPENED + str(closed.id))
	var opener: LillomonMonster = null
	for base: String in LillomonBackRoom.commonness():
		var m := LillomonMonster.new(LillomonBestiary.grown(base, 50), 50)
		if opener == null and not LillomonBackRoom.never(m.species) and not LillomonField.openers([m], closed).is_empty():
			opener = m
	assert_not_null(opener)
	game.save.party = [LillomonMonster.new("huchin", LEVEL)]
	game.save.box = [opener]
	assert_eq(LillomonBackRoom.group_blocked(game.save, [opener]), LillomonBackRoom.OPENS_A_WAY, "the only one that opens what is still closed")
	game.save.flags[LillomonMaps.OPENED + str(closed.id)] = true
	assert_eq(LillomonBackRoom.group_blocked(game.save, [opener]), "")


func test_saying_no_leaves_everything_and_the_offer_for_later() -> void:
	var before: Dictionary = game.save.to_dict().duplicate(true)
	await _back_room([], [])
	assert_eq(game.save.to_dict(), before, "the question waits on the no")
	await _back_room([0], [])
	assert_eq(game.save.to_dict(), before, "and walking away from the choice costs nothing")
	await _back_room([0], [[game.save.party[0]]])
	assert_eq(game.save.to_dict(), before, "nor does the no to what can be lost")


func test_winning_brings_his_rare_one_and_costs_nothing() -> void:
	var mine: LillomonMonster = game.save.party[0]
	mine.hp = 3
	var xp := mine.xp
	await _back_room([0, 0], [[mine]], "win")
	assert_eq(_all().size(), 5, "his joins")
	var his: LillomonMonster = _all()[-1]
	assert_eq(LillomonBackRoom.rarity(his.species), LillomonBackRoom.RARE)
	assert_true(game.save.caught.has(his.species), "and it is noted as owned")
	assert_true(LillomonSave.load_from().caught.has(his.species), "in the file too")
	assert_true(game.save.seen.has(his.species))
	assert_eq(his.level, LEVEL, "at the level it fought at")
	var stock := LillomonBackRoom.stock(LillomonAtlas.known(game.save).keys())
	var shown := LillomonBackRoom.fighter(LillomonBackRoom.rival(stock, mine, 100), mine, 100)
	assert_eq([his.species, his.temperament], [shown.species, shown.temperament], "the one that was shown and fought, temperament and all")
	assert_eq(his.hp, his.max_hp(), "and whole")
	assert_eq([mine.hp, mine.xp, mine.level], [3, xp, LEVEL], "the one that fought is as it was: a rested copy went in")
	assert_eq(game.save.money, 77)
	assert_true(LillomonBackRoom.kept(game.save).is_empty())
	assert_eq(int(game.save.flags.get(LillomonBackRoom.DAY, -1)), 100)
	var before: Dictionary = game.save.to_dict().duplicate(true)
	await _back_room([0, 0], [[mine]], "win")
	assert_eq(game.save.to_dict(), before, "once a day")
	game.today = 101
	await _back_room([0, 0], [[mine]], "win")
	assert_eq(_all().size(), 6, "and again the day after")


func test_losing_leaves_it_whole_with_him_and_it_survives_the_file() -> void:
	var mine: LillomonMonster = game.save.party[0]
	mine.xp = 13
	mine.temperament = "siestero"
	var written: Dictionary = mine.to_dict()
	await _back_room([0, 0], [[mine]], "lose")
	assert_false(_all().has(mine), "he keeps it")
	assert_eq(_all().size(), 3)
	assert_eq(game.save.flags[LillomonBackRoom.KEPT], [written], "whole: level, experience, temperament, techniques")
	var offered := str(game.save.flags[LillomonBackRoom.HIS])
	assert_eq(LillomonBackRoom.rarity(offered), LillomonBackRoom.RARE)
	assert_eq(game.save.flags[LillomonBackRoom.TEMPER], LillomonBackRoom.temper(offered, 100), "his temperament is kept with the offer")
	assert_eq(LillomonBackRoom.his(LillomonSave.load_from(), 9).temperament, LillomonBackRoom.temper(offered, 100), "and read back from the file")
	var read := LillomonSave.load_from()
	assert_eq(LillomonBackRoom.kept(read).map(func(m: LillomonMonster) -> Dictionary: return m.to_dict()), [written], "the file holds it")
	assert_false(read.mend(), "and a game read back needs no mending")
	assert_eq(LillomonSave.from_dict(read.to_dict()).to_dict(), read.to_dict())
	var before: Dictionary = game.save.to_dict().duplicate(true)
	await _back_room([0], [[game.save.party[0]]], "lose")
	assert_eq(game.save.to_dict(), before, "not twice in a day")


func test_while_he_keeps_some_the_only_fight_is_for_them_and_his_offer_stays() -> void:
	var mine: LillomonMonster = game.save.party[0]
	await _back_room([0, 0], [[mine]], "lose")
	var offered := str(game.save.flags[LillomonBackRoom.HIS])
	game.today = 101
	var lender: LillomonMonster = game.save.party[0]
	await _back_room([0], [[lender]], "lose")
	assert_true(_all().has(lender), "the one that fights for them is never put up")
	assert_eq(LillomonBackRoom.kept(game.save).size(), 1)
	assert_eq(str(game.save.flags[LillomonBackRoom.HIS]), offered, "the same rare one waits")
	assert_false(game.save.flags.has(LillomonBackRoom.WON))
	game.today = 102
	await _back_room([0, 0], [[lender]], "win")
	assert_eq(_all().size(), 4, "getting them back is the first answer")
	assert_eq(_all()[-1].to_dict(), mine.to_dict())
	for flag: String in [LillomonBackRoom.KEPT, LillomonBackRoom.HIS, LillomonBackRoom.WON]:
		assert_false(game.save.flags.has(flag))


func test_taking_his_closes_the_deal_after_asking_twice() -> void:
	var mine: LillomonMonster = game.save.party[0]
	await _back_room([0, 0], [[mine]], "lose")
	var offered := str(game.save.flags[LillomonBackRoom.HIS])
	game.today = 101
	var temper := str(game.save.flags[LillomonBackRoom.TEMPER])
	game.save.party[0].level = 31
	await _back_room([0, 1, 1, 1, 0], [[game.save.party[0]]], "win")
	assert_eq(_all().size(), 4)
	assert_eq([_all()[-1].species, _all()[-1].level, _all()[-1].temperament], [offered, 31, temper], "his rare one joins as it fought that fight")
	assert_true(game.save.caught.has(_all()[-1].species))
	assert_false(_all().any(func(m: LillomonMonster) -> bool: return m.to_dict() == mine.to_dict()), "and the one he kept is his for good")
	assert_true(LillomonBackRoom.kept(game.save).is_empty())
	assert_false(game.save.flags.has(LillomonBackRoom.HIS))


func test_the_second_question_names_them_and_waits_on_the_no() -> void:
	var mine: LillomonMonster = game.save.party[0]
	await _back_room([0, 0], [[mine]], "lose")
	game.today = 101
	_done = false
	var run := func() -> void:
		await game._back_room(DEALER)
		_done = true
	run.call()
	var asked: Array = []
	var fixed := false
	for i in 4000:
		if game.dialog.asking and game.dialog._index == game.dialog._lines.size() - 1:
			asked.append([game.dialog._lines[-1], game.dialog._refusal])
			if asked.size() == 3:
				break
			game.dialog.answer([0, 1][asked.size() - 1])
		elif game.dialog.visible:
			game.dialog.advance()
		elif game.screens.visible and game.screens.find_child("BackRoom", true, false) != null:
			game.screens.back_room_picked.emit([game.save.party[0]])
		elif game.battle_view.visible and not game.battle_view._busy:
			if not fixed:
				fixed = true
				game.battle_view.battle.foe.hp = 1
				game.battle_view.battle.foe.aliento = 0
			game.battle_view._choose(LillomonBattle.best_choice(game.battle_view.battle.mine, game.battle_view.battle.foe))
		await get_tree().process_frame
	assert_eq(asked.size(), 3)
	assert_eq(asked[1][1], 0, "the choice waits on getting them back")
	assert_string_contains(asked[2][0], mine.name(), "the second question names what stays for good")
	assert_eq(asked[2][1], 1, "and waits on the no")
	game.dialog.answer(1)
	await get_tree().process_frame
	await _through([0], [], "win")
	assert_eq(_all()[-1].to_dict(), mine.to_dict(), "a no goes back to the choice")


func test_closed_half_way_the_game_is_as_before_the_fight() -> void:
	var mine: LillomonMonster = game.save.party[0]
	game._keep()
	var before: Dictionary = LillomonSave.load_from().to_dict()
	var run := func() -> void:
		await game._back_room(DEALER)
	run.call()
	for i in 2000:
		if game.battle_view.visible and not game.battle_view._busy:
			break
		if game.dialog.asking and game.dialog._index == game.dialog._lines.size() - 1:
			game.dialog.answer(0)
		elif game.dialog.visible:
			game.dialog.advance()
		elif game.screens.visible and game.screens.find_child("BackRoom", true, false) != null:
			game.screens.back_room_picked.emit([mine])
		await get_tree().process_frame
	assert_true(game.battle_view.visible)
	var read := LillomonSave.load_from()
	assert_eq(read.to_dict(), before, "nothing is lost, nothing is kept and the day is not spent")
	assert_true(game.battle_view.battle.rush)
	assert_eq(game.battle_view.battle.party.size(), 1, "one against one")
	assert_true(game.battle_view.battle.bag.is_empty(), "with the bag shut")
	game.battle_view.battle.foe.hp = 1
	game.battle_view.battle.foe.aliento = 0
	_done = false
	for i in 3000:
		if not game.battle_view.visible and not game.dialog.visible and not game.world.locked:
			break
		if game.dialog.visible:
			game.dialog.advance()
		elif game.battle_view.visible and not game.battle_view._busy:
			game.battle_view._choose(LillomonBattle.best_choice(game.battle_view.battle.mine, game.battle_view.battle.foe))
		await get_tree().process_frame


func test_closed_at_the_choice_the_win_is_kept_and_asked_again() -> void:
	var mine: LillomonMonster = game.save.party[0]
	await _back_room([0, 0], [[mine]], "lose")
	game.today = 101
	_done = false
	var run := func() -> void:
		await game._back_room(DEALER)
		_done = true
	run.call()
	var fixed := false
	var questions := 0
	for i in 4000:
		if game.dialog.asking and game.dialog._index == game.dialog._lines.size() - 1:
			questions += 1
			if questions == 2:
				break
			game.dialog.answer(0)
		elif game.dialog.visible:
			game.dialog.advance()
		elif game.screens.visible and game.screens.find_child("BackRoom", true, false) != null:
			game.screens.back_room_picked.emit([game.save.party[0]])
		elif game.battle_view.visible and not game.battle_view._busy:
			if not fixed:
				fixed = true
				game.battle_view.battle.foe.hp = 1
				game.battle_view.battle.foe.aliento = 0
			game.battle_view._choose(LillomonBattle.best_choice(game.battle_view.battle.mine, game.battle_view.battle.foe))
		await get_tree().process_frame
	var read := LillomonSave.load_from()
	assert_eq(int(read.flags.get(LillomonBackRoom.WON, 0)), LEVEL, "the file knows the fight was won, and at what level")
	assert_eq(LillomonBackRoom.kept(read).size(), 1, "and he still keeps them")
	game.dialog.answer(0)
	await get_tree().process_frame
	await _through([], [], "win")
	assert_eq(_all()[-1].to_dict(), mine.to_dict())
	game.save.flags[LillomonBackRoom.WON] = LEVEL
	LillomonBackRoom.put_up(game.save, [game.save.party[-1]], "caballitin")
	game._keep()
	await _back_room([], [])
	assert_eq(_all()[-1].to_dict(), mine.to_dict(), "a win waiting is asked again on the same day, and its first answer gives them back")


func test_three_common_ones_go_together_and_come_back_together() -> void:
	var group: Array = game.save.party.slice(1)
	var written: Array = group.map(func(m: LillomonMonster) -> Dictionary: return m.to_dict())
	await _back_room([0, 0], [group], "lose")
	assert_eq(_all().size(), 1, "he keeps the three")
	assert_eq(game.save.flags[LillomonBackRoom.KEPT], written)
	game.today = 101
	await _back_room([0, 0], [[game.save.party[0]]], "win")
	assert_eq(_all().slice(1).map(func(m: LillomonMonster) -> Dictionary: return m.to_dict()), written, "and all three come back at once")


func test_the_board_marks_three_common_ones_and_picks_a_lone_one_at_a_touch() -> void:
	game.screens.show_back_room(game.save, false)
	await get_tree().process_frame
	var board: Node = game.screens.find_child("BackRoom", true, false)
	var picked: Array = []
	game.screens.back_room_picked.connect(func(group: Array) -> void: picked.append(group))
	(board.get_child(1) as Button).pressed.emit()
	(board.get_child(3) as Button).pressed.emit()
	assert_true(picked.is_empty(), "two marked are not three")
	assert_string_contains((game.screens.find_child("Terms", true, false) as Label).text, "1")
	(board.get_child(0) as Button).pressed.emit()
	assert_true(picked.is_empty(), "one that goes alone does not join a group")
	(board.get_child(2) as Button).pressed.emit()
	assert_eq(picked, [[game.save.party[1], game.save.party[3], game.save.party[2]]], "the first marked fights")
	game.screens.close()
	await get_tree().process_frame
	game.screens.show_back_room(game.save, false)
	await get_tree().process_frame
	picked.clear()
	(game.screens.find_child("BackRoom", true, false).get_child(0) as Button).pressed.emit()
	assert_eq(picked, [[game.save.party[0]]])
	game.screens.close()


func test_every_row_of_the_choice_holds_its_lines_in_both_languages_and_dims_what_cannot_go() -> void:
	game.save.party.append(LillomonMonster.new("huchin", LEVEL))
	game.save.box = [LillomonMonster.new("mangaviento", 50), LillomonMonster.new("cantanoche", 40)]
	game.save.flags[LillomonBackRoom.HIS] = "tiovivon"
	for language: String in ["es", "en"]:
		for lent: bool in [false, true]:
			game.screens.texts = LillomonTexts.for_language(language)
			game.screens.show_back_room(game.save, lent)
			for i in 6:
				await get_tree().process_frame
			var board: Node = game.screens.find_child("BackRoom", true, false)
			assert_eq(board.get_child_count(), 7)
			for row: Button in board.get_children():
				var inner := row.get_global_rect().grow(-6.0)
				for line: Label in row.find_children("", "Label", true, false):
					assert_true(inner.encloses(line.get_global_rect()), "%s: \"%s\" is inside its row (%s)" % [row.name, line.text, language])
					assert_lte(line.get_minimum_size().x, line.get_global_rect().size.x + 0.5, "no word is cut")
			if not lent:
				assert_true((board.get_child(4) as Button).has_meta(LillomonScreens.CLOSED), "a gift cannot be put up")
			game.screens.close()
			await get_tree().process_frame
	game.screens.texts = game.texts


func test_a_game_from_before_the_back_room_and_a_broken_one_are_safe() -> void:
	var old := LillomonSave.from_dict(JSON.parse_string(FileAccess.get_file_as_string("res://tests/fixtures/save_0_15.json")))
	assert_true(LillomonBackRoom.kept(old).is_empty())
	var owned := old.party.size() + old.box.size()
	old.mend()
	assert_eq(old.party.size() + old.box.size(), owned)
	var broken := LillomonSave.from_dict(game.save.to_dict().duplicate(true))
	broken.flags[LillomonBackRoom.KEPT] = [{"species": "nobody", "level": 3}, LillomonMonster.new("mapillo", 9).to_dict(), "x"]
	broken.flags[LillomonBackRoom.HIS] = "nobody"
	assert_true(broken.mend())
	assert_eq(broken.party.size() + broken.box.size(), 5, "with nothing on the table what can be read comes back")
	assert_false(broken.flags.has(LillomonBackRoom.KEPT))
	broken.flags[LillomonBackRoom.KEPT] = "x"
	broken.flags[LillomonBackRoom.WON] = true
	assert_true(broken.mend())
	assert_false(broken.flags.has(LillomonBackRoom.WON))


func test_the_fight_to_have_them_back_takes_only_who_stands_inside_the_band_or_the_nearest() -> void:
	game.save.box = [LillomonMonster.new("mangaviento", 60), LillomonMonster.new("mapillo", 2)]
	LillomonBackRoom.put_up(game.save, [game.save.party.pop_back()], "tiovivon", "siestero")
	var rows := LillomonBackRoom.lend_rows(game.save)
	assert_eq(rows.size(), 5)
	var open := 0
	for row: Dictionary in rows:
		var by := LillomonBackRoom.outside(row.who, LillomonBackRoom.his(game.save, row.who.level))
		assert_eq(row.why, "" if by == 0 else (LillomonBackRoom.TOO_STRONG if by > 0 else LillomonBackRoom.TOO_WEAK), row.who.species)
		open += int(row.why == "")
	assert_gt(open, 0)
	game.save.party = [LillomonMonster.new("mapillo", 2)]
	game.save.box = [LillomonMonster.new("mapillo", 3)]
	var lone := LillomonBackRoom.lend_rows(game.save)
	if LillomonBackRoom.outside(lone[0].who, LillomonBackRoom.his(game.save, 2)) != 0 and LillomonBackRoom.outside(lone[1].who, LillomonBackRoom.his(game.save, 3)) != 0:
		assert_eq(lone.filter(func(row: Dictionary) -> bool: return row.why == "").size(), 1, "with nobody inside it the nearest fights")
	for kind: String in ["tiovivon"]:
		for base: String in LillomonBackRoom.commonness():
			game.save.party = [LillomonMonster.new(base, 30)]
			game.save.box = []
			assert_eq(LillomonBackRoom.lend_rows(game.save)[0].why, "", "one alone can always fight for them (%s)" % base)


func test_one_kept_is_spoken_of_as_one_and_three_as_three() -> void:
	for language: String in ["es", "en"]:
		for key: String in LillomonTexts.WORDS[language]:
			if key.ends_with("_varios"):
				assert_true(LillomonTexts.WORDS[language].has(key.trim_suffix("_varios")), "%s has its form for one (%s)" % [key, language])
	var one: Array = [game.save.party[0]]
	var three: Array = game.save.party.slice(1)
	assert_eq(game._one_or_more("trastienda_seguro", one), "trastienda_seguro")
	assert_eq(game._one_or_more("trastienda_seguro", three), "trastienda_seguro_varios")
	for group: Array in [one, three]:
		LillomonBackRoom.put_up(game.save, group, "caballitin", "siestero")
		_done = false
		var run := func() -> void:
			await game._back_room(DEALER)
			_done = true
		run.call()
		for i in 400:
			if game.dialog.asking and game.dialog._index == game.dialog._lines.size() - 1:
				break
			game.dialog.advance()
			await get_tree().process_frame
		var many := group.size() > 1
		assert_eq(game.dialog._lines[-1].contains("ganarlos"), many, "the question speaks of %d" % group.size())
		assert_eq(game.dialog._lines[-1].contains("ganarlo de"), not many)
		assert_eq((game.dialog._answers.get_child(0) as Button).text, "Pelear por ellos" if many else "Pelear por él")
		game.dialog.answer(1)
		await get_tree().process_frame
		await _through([], [], "win")
		LillomonBackRoom.give_back(game.save)


func test_the_stall_stands_with_its_sign_once_the_three_are_free() -> void:
	game.world.show_map("parque", Vector2i(13, 18), "up")
	game.save.map = "parque"
	game._announce()
	assert_eq(game.world.things[game.DEAL_TABLE_AT].texture.resource_path, "res://assets/objects/%s.png" % game.DEAL_STALL)
	game._deal_table()
	await get_tree().process_frame
	assert_string_contains(" ".join(game.dialog._lines), "«Si la vida te da limones, haz negocios con lillomones»")
	for i in 200:
		if not game.dialog.visible:
			break
		game.dialog.advance()
		await get_tree().process_frame


func test_the_stall_s_sign_and_the_back_room_speak_both_languages_without_a_forbidden_word() -> void:
	assert_string_contains(LillomonTexts.for_language("es").t("sign_limonada"), "«Si la vida te da limones, haz negocios con lillomones»")
	for language: String in ["es", "en"]:
		for key: String in LillomonTexts.WORDS["es"]:
			if not key.begins_with("trastienda"):
				continue
			assert_true(LillomonTexts.WORDS[language].has(key), "%s in %s" % [key, language])
			var said := str(LillomonTexts.WORDS[language][key]).to_lower()
			for banned: String in ["dop", "droga", "drug", "medic", "poción", "pocion", "potion", "jarabe", "pastilla", "pill"]:
				assert_false(said.contains(banned), "%s says \"%s\" (%s)" % [key, banned, language])
