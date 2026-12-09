extends GutTest
## The beta's story played through the real main scene.

const SAVE := "user://settings.cfg"

var game: Node


func before_each() -> void:
	LillomonSave.erase()
	game = load("res://main.tscn").instantiate()
	add_child_autofree(game)
	game.battle_view.pause = 0.01
	await get_tree().process_frame


func after_each() -> void:
	LillomonSave.erase()


## Taps through whatever is on screen until `until` says stop.
func _play(until: Callable, starter := "lagarroca", frames := 3000) -> void:
	for i in frames:
		if until.call():
			return
		if game.dialog.visible:
			game.dialog.advance()
		elif game.screens.visible and game.screens.get_child_count() > 0 and not game.save.started():
			game.screens.starter_chosen.emit(starter)
		elif game.battle_view.visible and game.battle_view.battle.must_switch and game.battle_view._overlay != null:
			var party: Array = game.battle_view.battle.party
			game.battle_view._close_overlay()
			game.battle_view._choose(LillomonBattle.SWITCH + str(party.find(LillomonBattle._first_up(party))), true)
		elif game.battle_view.visible and not game.battle_view._busy:
			game.battle_view._choose(LillomonBattle.best_choice(game.battle_view.battle.mine, game.battle_view.battle.foe))
		await get_tree().process_frame
	fail_test("the story did not get there")


func test_a_new_game_starts_at_the_farm_with_the_letter() -> void:
	game._new_game()
	await get_tree().process_frame
	assert_true(game.screens.visible, "who are you?")
	game.screens.hero_chosen.emit("chico")
	await get_tree().process_frame
	assert_eq(game.world.map, "granja")
	assert_eq(game.world.hero, "chico")
	assert_true(game.dialog.visible, "the letter")
	assert_false(game.save.started())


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
	game.save.at = Vector2i(3, 5)
	game._enter_world()
	game.world.face("up")
	game.world.interact()
	await _play(func() -> bool: return not game.dialog.visible and not game.world.locked)
	assert_eq(game.save.lead().hp, game.save.lead().max_hp())


func test_a_basket_adds_a_wild_creature_to_the_team() -> void:
	game.save.party = [LillomonMonster.new("ciguin", 9)]
	game.save.bag = {"cesta": 40}
	game.save.flags["rival"] = true
	game._enter_world()
	var wild := LillomonMonster.new("liebarro", 2)
	wild.hp = 1
	game._fight(wild, true, "")
	await get_tree().process_frame
	for i in 3000:
		if not game.battle_view.visible:
			break
		if not game.battle_view._busy:
			game.battle_view._choose(LillomonBattle.ITEM + "cesta")
		await get_tree().process_frame
	await _play(func() -> bool: return not game.dialog.visible and not game.world.locked)
	assert_eq(game.save.party.size(), 2)
	assert_eq(game.save.party[1].species, "liebarro")
	assert_lt(game.save.bag.cesta, 40)
	assert_eq(LillomonSave.load_from().party.size(), 2, "and the game is saved with it")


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


func test_after_three_captures_the_rival_waits_at_the_station_and_beating_him_ends_the_beta() -> void:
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
	assert_false(game.world.people.has("rival"), "he leaves")
	assert_string_contains(game.goal.text, game.texts.t("goal_done"))
	assert_true(LillomonSave.load_from().flags.get("rematch", false), "and it is saved")


func test_losing_to_the_rival_at_the_station_sends_the_player_home_and_he_waits() -> void:
	var weak := LillomonMonster.new("cardillo", 4)
	weak.hp = 1
	_at_the_station([weak])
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
	game.save.at = Vector2i(3, 5)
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
