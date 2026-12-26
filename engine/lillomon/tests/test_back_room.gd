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
			if not game.dialog.answers_ready():
				await get_tree().create_timer(0.05).timeout
			elif answers.is_empty():
				game.dialog.refuse()
			else:
				game.dialog.answer(answers.pop_front())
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


## What the back room can change of the game: who is owned, the flags and the coins.
func _state() -> Array:
	var plain := func(m: LillomonMonster) -> Dictionary: return m.to_dict()
	return [game.save.party.map(plain), game.save.box.map(plain), game.save.flags.duplicate(true), game.save.money]


func _all() -> Array:
	return game.save.party + game.save.box


func test_only_what_lives_wild_and_was_not_given_is_ever_put_up() -> void:
	var wild := LillomonBackRoom.met_wild()
	for species: String in LillomonBestiary.SPECIES:
		var never := LillomonBackRoom.never(species)
		if LillomonBestiary.SINGULAR.has(species) or LillomonBestiary.OLD_ONES.has(species) or LillomonBestiary.legendary(species):
			assert_true(never, "%s is one of a kind" % species)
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


func test_a_rush_raises_attack_and_speed_and_no_turn_wears_it_off() -> void:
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
		assert_gte(int(his.stages.get("attack", 0)), LillomonBattle.RUSH_AT_TOP, "no turn wears the rush off")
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
	var before := _state()
	await _back_room([], [])
	assert_eq(_state(), before, "the question waits on the no")
	await _back_room([0], [])
	assert_eq(_state(), before, "and walking away from the choice costs nothing")
	await _back_room([0], [[game.save.party[0]]])
	assert_eq(_state(), before, "nor does the no to what can be lost")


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
	var before := _state()
	await _back_room([0, 0], [[mine]], "win")
	assert_eq(_state(), before, "once a day")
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
	var before := _state()
	await _back_room([0], [[game.save.party[0]]], "lose")
	assert_eq(_state(), before, "not twice in a day")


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
	assert_eq(asked[1][1], -1, "going back from the choice takes neither answer")
	assert_string_contains(asked[2][0], mine.name(), "the second question names what stays for good")
	assert_eq(asked[2][1], 1, "and waits on the no")
	game.dialog.answer(1)
	await get_tree().process_frame
	await _through([0], [], "win")
	assert_eq(_all()[-1].to_dict(), mine.to_dict(), "a no goes back to the choice")


func test_closed_half_way_costs_the_day_s_try_and_nothing_else() -> void:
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
	assert_eq(int(read.flags.get(LillomonBackRoom.DAY, -1)), 100, "the day's try is spent before the fight")
	read.flags.erase(LillomonBackRoom.DAY)
	assert_eq(read.to_dict(), before, "and nothing else: nothing is lost and nothing is kept")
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
	assert_eq(int(game.save.flags.get(LillomonBackRoom.WON, 0)), LEVEL, "going back from the choice leaves the win waiting")
	assert_eq(LillomonBackRoom.kept(game.save).size(), 1, "and gives up nothing")
	await _back_room([0], [])
	assert_eq(_all()[-1].to_dict(), mine.to_dict(), "asked again on the same day, the first answer gives them back")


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
	var outsiders: Array = []
	for base: String in LillomonBackRoom.commonness():
		for level: int in [8, 30, 55]:
			var m := LillomonMonster.new(LillomonBestiary.grown(base, level), level)
			if LillomonBackRoom.outside(m, LillomonBackRoom.his(game.save, level)) != 0:
				outsiders.append(m)
	assert_gt(outsiders.size(), 2, "some creatures stand outside the band")
	game.save.party = outsiders.slice(0, 3)
	game.save.box = []
	var far: Array = game.save.party.map(func(m: LillomonMonster) -> int: return absi(LillomonBackRoom.outside(m, LillomonBackRoom.his(game.save, m.level))))
	var lone := LillomonBackRoom.lend_rows(game.save)
	var let_in: Array = lone.filter(func(row: Dictionary) -> bool: return row.why == "")
	assert_eq(let_in.size(), 1, "with nobody inside it one fights")
	assert_eq(far[game.save.party.find(let_in[0].who)], far.min(), "the nearest to the band")


func test_a_full_box_does_not_hold_the_choice_up() -> void:
	var bases: Array = LillomonBackRoom.commonness().keys()
	game.save.box = []
	for i in 300:
		game.save.box.append(LillomonMonster.new(LillomonBestiary.grown(bases[i % bases.size()], 40), 40))
	for map: String in LillomonMaps.MAPS:
		for obstacle: Dictionary in LillomonMaps.obstacles(map):
			game.save.flags.erase(LillomonMaps.OPENED + str(obstacle.id))
	var ways := LillomonBackRoom.closed_ways(game.save)
	assert_gt(ways.size(), 20)
	var all: Array = game.save.party + game.save.box
	for way: Array in ways:
		var by_the_field: Array = LillomonField.openers(all, way[0]).map(func(found: Dictionary) -> LillomonMonster: return found.who)
		assert_eq(way[1].size(), by_the_field.size(), "%s is opened by whoever the field says" % str(way[0].id))
		assert_true(way[1].all(func(m: LillomonMonster) -> bool: return by_the_field.has(m)))
	LillomonBackRoom.rows(game.save)
	var began := Time.get_ticks_msec()
	var rows := LillomonBackRoom.rows(game.save)
	assert_lt(Time.get_ticks_msec() - began, 250, "three hundred creatures and every way closed")
	assert_eq(rows.size(), 304)
	LillomonBackRoom.put_up(game.save, [game.save.party[-1]], "caballitin", "siestero")
	began = Time.get_ticks_msec()
	assert_eq(LillomonBackRoom.lend_rows(game.save).size(), 303)
	assert_lt(Time.get_ticks_msec() - began, 1000, "and the choice of who fights for them back")


func test_a_clock_moved_ahead_and_back_does_not_lock_the_back_room() -> void:
	assert_true(LillomonBackRoom.played(100, 100))
	assert_true(LillomonBackRoom.played(101, 100), "a day written one ahead still counts for today")
	assert_false(LillomonBackRoom.played(130, 100), "one written far ahead closes nothing")
	assert_false(LillomonBackRoom.played(99, 100))
	var mine: LillomonMonster = game.save.party[0]
	await _back_room([0, 0], [[mine]], "lose")
	game.save.flags[LillomonBackRoom.DAY] = 400
	await _back_room([0, 0], [[game.save.party[0]]], "win")
	assert_eq(_all()[-1].to_dict(), mine.to_dict(), "what he keeps is in reach whatever day the save holds")


func test_spoken_to_again_the_same_day_he_says_who_he_keeps() -> void:
	var mine: LillomonMonster = game.save.party[0]
	await _back_room([0, 0], [[mine]], "lose")
	_done = false
	var run := func() -> void:
		await game._back_room(DEALER)
		_done = true
	run.call()
	await get_tree().process_frame
	assert_true(game.dialog.visible, "he always says something")
	assert_false(game.dialog.asking)
	assert_string_contains(game.dialog._lines[0], mine.name())
	assert_string_contains(game.dialog._lines[0], "mañana")
	await _through([], [], "win")
	assert_eq(LillomonBackRoom.kept(game.save).size(), 1)


func test_the_choice_after_winning_takes_no_press_meant_for_the_fight() -> void:
	LillomonBackRoom.put_up(game.save, [game.save.party[0]], "caballitin", "siestero")
	game.save.flags[LillomonBackRoom.WON] = LEVEL
	_done = false
	var run := func() -> void:
		await game._back_room(DEALER)
		_done = true
	run.call()
	for i in 400:
		if game.dialog._answers.visible:
			break
		await get_tree().create_timer(0.02).timeout
	assert_true(game.dialog._answers.visible)
	game.dialog.answer(0)
	game.dialog.answer(1)
	assert_true(game.dialog.asking, "an answer pressed as the question appears is not taken")
	assert_true(game.dialog.at_question())
	game._back()
	await _through([], [], "win")
	assert_eq(int(game.save.flags.get(LillomonBackRoom.WON, 0)), LEVEL, "and Back leaves the choice for later")
	assert_eq(LillomonBackRoom.kept(game.save).size(), 1)
	assert_eq(_all().size(), 3)


func test_closed_during_the_fight_to_have_them_back_costs_the_try_and_nothing_else() -> void:
	var mine: LillomonMonster = game.save.party[0]
	await _back_room([0, 0], [[mine]], "lose")
	game.today = 101
	var run := func() -> void:
		await game._back_room(DEALER)
	run.call()
	for i in 3000:
		if game.battle_view.visible and not game.battle_view._busy:
			break
		if game.dialog.asking and game.dialog._index == game.dialog._lines.size() - 1:
			if game.dialog.answers_ready():
				game.dialog.answer(0)
		elif game.dialog.visible:
			game.dialog.advance()
		elif game.screens.visible and game.screens.find_child("BackRoom", true, false) != null:
			game.screens.back_room_picked.emit([game.save.party[0]])
		await get_tree().process_frame
	assert_true(game.battle_view.visible)
	var read := LillomonSave.load_from()
	assert_eq(int(read.flags.get(LillomonBackRoom.DAY, -1)), 101, "the try is spent")
	assert_eq(LillomonBackRoom.kept(read).size(), 1, "he still keeps it")
	assert_false(read.flags.has(LillomonBackRoom.WON))
	assert_eq(read.party.size() + read.box.size(), 3)
	game.battle_view.battle.mine.hp = 1
	game.battle_view.battle.mine.aliento = 0
	for i in 3000:
		if not game.battle_view.visible and not game.dialog.visible and not game.world.locked:
			break
		if game.dialog.visible:
			game.dialog.advance()
		elif game.battle_view.visible and not game.battle_view._busy:
			game.battle_view._choose(LillomonBattle.best_choice(game.battle_view.battle.mine, game.battle_view.battle.foe))
		await get_tree().process_frame


func test_lowering_what_the_rush_raised_ends_it_and_on_hard_he_carries_no_food() -> void:
	var mine := LillomonMonster.new("mapachorro", 30)
	var his := LillomonMonster.new("mapachorro", 30)
	var battle := LillomonBattle.new([mine], [his], false, 7, {})
	battle.set_up("hard", true)
	assert_gt(battle.foe_bocatas, 0, "on hard a trainer carries food")
	battle.start_rush()
	assert_eq(battle.foe_bocatas, 0, "the lemonade is the only cheat")
	his.stages["attack"] = 0
	var events: Array = battle.turn(LillomonTechniques.REST)
	assert_true(battle.rush, "with one of the two still raised the rush goes on")
	assert_false(events.any(func(e: Dictionary) -> bool: return e.type == "rush_over"))
	his.stages["speed"] = -1
	events = battle.turn(LillomonTechniques.REST)
	assert_false(battle.rush, "with neither raised it is over")
	assert_eq(events.filter(func(e: Dictionary) -> bool: return e.type == "rush_over").size(), 1, "and it is said once")
	assert_true(game.battle_view.has_method("_on_rush_over"))
	for language: String in ["es", "en"]:
		assert_true(LillomonTexts.WORDS[language].has("trastienda_sin_subidon"))


func test_only_the_line_the_player_started_with_stays_out_of_the_starters() -> void:
	var wild := LillomonBackRoom.met_wild()
	var firsts: Array = LillomonBestiary.FORMER_STARTERS.filter(func(id: String) -> bool: return wild.has(id) and not LillomonBackRoom.never(id))
	assert_gt(firsts.size(), 1, "some lines a player started with also live wild")
	game.save.flags["starter"] = firsts[0]
	game.save.party = [LillomonMonster.new(LillomonBestiary.grown(firsts[0], 40), 40), LillomonMonster.new(firsts[1], 40), _of(LillomonBackRoom.UNCOMMON, 0)]
	var rows := LillomonBackRoom.rows(game.save)
	assert_eq(rows[0].why, LillomonBackRoom.NOT_WILD, "the one the player started with, grown or not")
	assert_ne(rows[1].why, LillomonBackRoom.NOT_WILD, "another caught in the grass can go")
	game.save.flags.erase("starter")
	rows = LillomonBackRoom.rows(game.save)
	assert_eq([rows[0].why, rows[1].why], [LillomonBackRoom.NOT_WILD, LillomonBackRoom.NOT_WILD], "a game that does not say which it started with keeps them all")
	for id: String in LillomonBestiary.STARTERS:
		assert_true(LillomonBackRoom.never(id), "%s lives wild nowhere" % id)


func test_a_third_common_one_that_would_leave_nobody_to_fight_is_not_taken() -> void:
	var gift := LillomonMonster.new("huchin", LEVEL)
	gift.hp = 0
	game.save.party = [game.save.party[1], game.save.party[2], game.save.party[3], gift]
	game.screens.show_back_room(game.save, false)
	await get_tree().process_frame
	var board: Node = game.screens.find_child("BackRoom", true, false)
	var picked: Array = []
	game.screens.back_room_picked.connect(func(group: Array) -> void: picked.append(group))
	for n in 3:
		(board.get_child(n) as Button).pressed.emit()
	assert_true(picked.is_empty(), "the three together would leave nobody able to fight")
	assert_eq((game.screens.find_child("Terms", true, false) as Label).text, game.texts.t(LillomonBackRoom.LAST_FIGHTER), "and the reason is said")
	game.screens.close()


func test_with_a_full_team_what_is_won_or_comes_back_goes_to_the_box() -> void:
	game.save.party.append(LillomonMonster.new("huchin", LEVEL))
	var mine: LillomonMonster = game.save.party[0]
	await _back_room([0, 0], [[mine]], "win")
	assert_eq([game.save.party.size(), game.save.box.size()], [5, 1], "his goes to the box")
	game.today = 101
	await _back_room([0, 0], [[mine]], "lose")
	game.save.party.append(game.save.box.pop_back())
	assert_eq(game.save.party.size(), 5)
	game.today = 102
	await _back_room([0, 0], [[game.save.party[0]]], "win")
	assert_eq([game.save.party.size(), game.save.box.size()], [5, 1], "and so does the one that comes back")
	assert_eq(game.save.box[0].to_dict(), mine.to_dict())


func test_every_reason_is_drawn_inside_its_row_in_both_languages() -> void:
	var gift := LillomonMonster.new("huchin", LEVEL)
	for language: String in ["es", "en"]:
		game.screens.texts = LillomonTexts.for_language(language)
		for reason: String in [LillomonBackRoom.LAST_FIGHTER, LillomonBackRoom.OPENS_A_WAY, LillomonBackRoom.TOO_FEW, LillomonBackRoom.TOO_STRONG, LillomonBackRoom.TOO_WEAK]:
			var lent := [LillomonBackRoom.TOO_STRONG, LillomonBackRoom.TOO_WEAK].has(reason)
			var restore := ""
			game.save.box = []
			game.save.flags.erase(LillomonBackRoom.HIS)
			if reason == LillomonBackRoom.LAST_FIGHTER:
				game.save.party = [_of(LillomonBackRoom.RARE, 0)]
			elif reason == LillomonBackRoom.TOO_FEW:
				game.save.party = [_of(LillomonBackRoom.COMMON, 0), _of(LillomonBackRoom.RARE, 0)]
			elif reason == LillomonBackRoom.OPENS_A_WAY:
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
				game.save.party = [opener, gift]
				restore = LillomonMaps.OPENED + str(closed.id)
			else:
				game.save.flags[LillomonBackRoom.HIS] = "tiovivon"
				var weak := LillomonMonster.new("mapillo", 30)
				var strong := LillomonMonster.new("mangaviento", 30)
				for base: String in LillomonBackRoom.commonness():
					var m := LillomonMonster.new(LillomonBestiary.grown(base, 30), 30)
					var by := LillomonBackRoom.outside(m, LillomonBackRoom.his(game.save, 30))
					if by < 0:
						weak = m
					elif by > 0:
						strong = m
				var inside := LillomonMonster.new("olivarro", 30)
				for base: String in LillomonBackRoom.commonness():
					var m := LillomonMonster.new(LillomonBestiary.grown(base, 30), 30)
					if LillomonBackRoom.outside(m, LillomonBackRoom.his(game.save, 30)) == 0:
						inside = m
				game.save.party = [inside, weak, strong]
			game.screens.show_back_room(game.save, lent)
			var board: Control = game.screens.find_child("BackRoom", true, false)
			var said := false
			# As wide as the screen gives, then as narrow as a row is at any shape.
			for narrowest: bool in [false, true]:
				if narrowest:
					board.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
				for i in 6:
					await get_tree().process_frame
				for row: Button in board.get_children():
					if narrowest:
						assert_almost_eq(row.size.x, 528.0, 1.0)
					var inner := row.get_global_rect().grow(-6.0)
					for line: Label in row.find_children("", "Label", true, false):
						said = said or line.text == game.screens.texts.t(reason)
						assert_true(inner.encloses(line.get_global_rect()), "%s: \"%s\" is inside its row (%s)" % [row.name, line.text, language])
						assert_almost_eq(line.get_global_rect().size.y, line.get_line_count() * line.get_line_height() + 4.0, 12.0, "\"%s\" has the height of its lines (%s)" % [line.text, language])
			assert_true(said, "%s is drawn (%s)" % [reason, language])
			if restore != "":
				game.save.flags[restore] = true
			game.screens.close()
			await get_tree().process_frame
		for map: String in LillomonMaps.MAPS:
			for obstacle: Dictionary in LillomonMaps.obstacles(map):
				game.save.flags[LillomonMaps.OPENED + str(obstacle.id)] = true
	game.screens.texts = game.texts


func test_the_words_fit_anybody_and_say_what_they_mean() -> void:
	var es: Dictionary = LillomonTexts.WORDS["es"]
	for key: String in es:
		if key.begins_with("trastienda"):
			assert_false(str(es[key]).contains("Tranquilo"), "%s speaks to a hero and to a heroine alike" % key)
			assert_false(str(es[key]).contains("Pasa"), "%s does not say going in with a word for declining" % key)
	var en: Dictionary = LillomonTexts.WORDS["en"]
	assert_string_contains(str(es.get("trastienda")), "¿Entras?")
	assert_string_contains(str(en.get("trastienda_elige")), "yours stays")
	assert_string_contains(str(en.get("trastienda_elige_varios")), "yours stay ")
	assert_true(es.has("trastienda_pone_poco"), "one that is not rare has its own words")
	assert_false(str(es.get("trastienda_pone_poco")).contains("raros"), "and is not called one of the rare ones")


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
