extends GutTest
## Elements, techniques, creatures and battles.


func test_each_element_beats_what_the_chart_says_and_is_weak_the_other_way() -> void:
	assert_eq(LillomonElements.multiplier("rio", "brasa"), LillomonElements.STRONG)
	assert_eq(LillomonElements.multiplier("brasa", "rio"), LillomonElements.WEAK)
	assert_eq(LillomonElements.multiplier("brasa", "brasa"), LillomonElements.WEAK, "its own element resists")
	assert_eq(LillomonElements.multiplier("neutral", "rio"), 1.0)
	assert_eq(LillomonElements.multiplier("luz", "sombra"), LillomonElements.STRONG)
	assert_eq(LillomonElements.multiplier("sombra", "luz"), LillomonElements.STRONG, "light and shadow hurt each other")


func test_every_element_beats_three_and_loses_to_three() -> void:
	assert_eq(LillomonElements.BEATS.size(), 10)
	for e in LillomonElements.BEATS:
		assert_eq(LillomonElements.BEATS[e].size(), 3, e)
		var losses := 0
		for other in LillomonElements.BEATS:
			assert_true(LillomonElements.BEATS.has(other))
			losses += 1 if LillomonElements.BEATS[other].has(e) else 0
		assert_eq(losses, 3, "%s loses to three" % e)
		assert_false(LillomonElements.BEATS[e].has(e))


func test_a_temperament_adds_a_quarter_against_the_one_it_beats() -> void:
	assert_eq(LillomonElements.temper("noble", "pillo"), 1.25)
	assert_eq(LillomonElements.temper("pillo", "noble"), 1.0)
	assert_eq(LillomonElements.temper("sabio", "noble"), 1.25)
	var a := LillomonMonster.new("ciguin", 5)
	var b := LillomonMonster.new("ciguin", 5)
	b.temperament = "pillo"
	assert_gt(LillomonBattle.damage(a, b, "picotazo"), LillomonBattle.damage(b, a, "picotazo"))


func test_a_technique_gains_a_rank_with_level() -> void:
	assert_eq(LillomonTechniques.label("ascua", 5, "es"), "Ascua")
	assert_eq(LillomonTechniques.label("ascua", 12, "es"), "Ascua+")
	assert_eq(LillomonTechniques.label("ascua", 30, "es"), "Ascua++")
	assert_gt(LillomonTechniques.power("ascua", 12), LillomonTechniques.power("ascua", 5))
	assert_gt(LillomonTechniques.cost("ascua", 12), LillomonTechniques.cost("ascua", 5))


func test_every_creature_is_whole() -> void:
	for id in LillomonDex.SPECIES:
		var d: Dictionary = LillomonDex.SPECIES[id]
		assert_true(LillomonElements.BEATS.has(d.element), id)
		assert_between(d.catch, 0.05, 1.0, id)
		assert_true(ResourceLoader.exists("res://assets/creatures/%s.png" % id), "%s has a picture" % id)
		for t in d.techniques:
			assert_true(LillomonTechniques.FAMILIES.has(t[0]), "%s knows %s" % [id, t[0]])
		assert_gt(LillomonMonster.new(id, 1).techniques().size(), 0, "%s can fight at level 1" % id)
		assert_lte(LillomonMonster.new(id, 50).techniques().size(), LillomonTechniques.KNOWN)
		if d.evolves != "":
			assert_true(LillomonDex.SPECIES.has(d.evolves), id)
			assert_gt(d.at, 1)
	assert_eq(LillomonDex.STARTERS.size(), 4)


func test_the_rival_takes_the_starter_that_beats_yours() -> void:
	for id in LillomonDex.STARTERS:
		var rival := LillomonDex.rival_of(id)
		assert_ne(rival, id)
		assert_eq(LillomonElements.multiplier(LillomonDex.species(rival).element, LillomonDex.species(id).element),
			LillomonElements.STRONG, "%s against %s" % [rival, id])


func test_a_creature_grows_and_evolves() -> void:
	var m := LillomonMonster.new("ciguin", 15)
	m.hp = 1
	var out := m.gain(m.xp_to_next())
	assert_eq(out.levels, 1)
	assert_eq(out.evolved_to, "cigona")
	assert_eq(m.species, "cigona")
	assert_gt(m.hp, 0)
	m.temperament = "sabio"
	var back := LillomonMonster.from_dict(m.to_dict())
	assert_eq(back.to_dict(), m.to_dict())


func test_a_creature_learns_techniques_as_it_grows() -> void:
	assert_eq(LillomonMonster.new("chivasco", 1).techniques(), ["embestida", "ascua"])
	assert_eq(LillomonMonster.new("chivasco", 5).techniques(), ["embestida", "ascua", "amago"])
	assert_eq(LillomonMonster.new("chivasco", 10).techniques().size(), 4)


func test_a_technique_spends_aliento_and_rest_gives_it_back() -> void:
	var mine := LillomonMonster.new("chivasco", 5)
	var foe := LillomonMonster.new("cardillo", 5)
	var battle := LillomonBattle.new(mine, foe, false, 7)
	var before := mine.aliento
	battle.turn("ascua")
	assert_eq(mine.aliento, before - LillomonTechniques.cost("ascua", 5))
	mine.aliento = 0
	assert_false(LillomonBattle.can_use(mine, "ascua"))
	battle.turn(LillomonTechniques.REST)
	assert_gt(mine.aliento, 0)


func test_the_strong_element_hits_harder() -> void:
	var fire := LillomonMonster.new("chivasco", 5)
	assert_gt(LillomonBattle.damage(fire, LillomonMonster.new("cardillo", 5), "ascua"),
		LillomonBattle.damage(fire, LillomonMonster.new("cangrillo", 5), "ascua") * 2)


func test_the_first_fight_can_be_won_and_lasts_a_few_turns() -> void:
	var wins := 0
	var turns := 0
	var fights := 0
	for starter in LillomonDex.STARTERS:
		for s in range(1, 41):
			var tempers := LillomonElements.TEMPERAMENTS.keys()
			var mine := LillomonMonster.new(starter, 5)
			var rival := LillomonMonster.new(LillomonDex.rival_of(starter), 5 - LillomonBattle.RIVAL_HANDICAP)
			mine.temperament = tempers[s % 3]
			rival.temperament = tempers[(s / 3) % 3]
			var battle := LillomonBattle.new(mine, rival, false, s)
			var n := 0
			while not battle.over() and n < 60:
				battle.turn(LillomonBattle.best_choice(mine, rival))
				n += 1
			assert_true(battle.over(), "a fight ends")
			wins += 1 if battle.won() else 0
			turns += n
			fights += 1
	var share := float(wins) / fights
	gut.p("first fight: won %.0f%%, %.1f turns" % [share * 100, float(turns) / fights])
	assert_between(share, 0.6, 0.95, "the rival has the better element and a level less: played well, the first fight is usually won")
	assert_between(float(turns) / fights, 3.0, 9.0)


## A fight whose dice are fixed by `seed`, so a test finds the turn it needs.
func _fight(mine: Variant, foe: Variant, wild := false, seed := 3, bag := {}) -> LillomonBattle:
	return LillomonBattle.new(mine, foe, wild, seed, bag)


func _types(events: Array) -> Array:
	return events.map(func(e: Dictionary) -> String: return e.type)


func test_a_technique_can_miss_and_can_land_a_critical_hit() -> void:
	var missed := 0
	var crits := 0
	var hits := 0
	for s in range(1, 400):
		var battle := _fight(LillomonMonster.new("lagarroca", 20), LillomonMonster.new("latacol", 20), false, s)
		for e in battle.turn("pedrada"):
			if e.type == "technique" and e.who == "mine":
				hits += 1
				missed += 1 if e.missed else 0
				crits += 1 if e.crit else 0
				assert_true(e.damage > 0 or e.missed)
	assert_between(float(missed) / hits, 0.08, 0.25, "Pedrada lands 85 times in 100")
	assert_between(float(crits) / hits, 0.03, 0.15)


func test_a_technique_can_leave_a_state_that_wears_off() -> void:
	for s in range(1, 200):
		var mine := LillomonMonster.new("hornazo", 30)
		var foe := LillomonMonster.new("acequion", 40)
		var battle := _fight(mine, foe, false, s)
		var events := battle.turn("ascua")
		if foe.state != "quemado":
			continue
		assert_eq(foe.state, "quemado")
		assert_true(_types(events).has("tick"), "a burn hurts at the end of the turn")
		var turns := 0
		while foe.state != "" and not battle.over() and turns < 6:
			battle.turn(LillomonTechniques.REST)
			turns += 1
		assert_true(foe.state == "" or battle.over(), "the burn wears off")
		return
	fail_test("Ascua++ never burnt in 200 fights")


func test_a_stunned_creature_loses_its_turn() -> void:
	var mine := LillomonMonster.new("ciguin", 5)
	var foe := LillomonMonster.new("cardillo", 5)
	foe.state = "aturdido"
	foe.state_turns = 1
	var events := _fight(mine, foe).turn(LillomonTechniques.REST)
	assert_true(_types(events).has("blocked"))
	assert_eq(foe.state, "", "and comes round after it")


func test_guard_raises_defence_for_the_fight_only() -> void:
	var mine := LillomonMonster.new("cangrillo", 5)
	var foe := LillomonMonster.new("chivasco", 5)
	var before := LillomonBattle.damage(foe, mine, "embestida")
	var battle := _fight(mine, foe)
	assert_true(_types(battle.turn("guardia")).has("stage"))
	assert_lt(LillomonBattle.damage(foe, mine, "embestida"), before)
	mine.shift("defence", 5)
	assert_eq(mine.stages.defence, LillomonMonster.STAGES, "a stat only goes so far")
	battle.finish()
	assert_eq(LillomonBattle.damage(foe, mine, "embestida"), before)


func test_a_stun_from_the_slower_side_takes_the_next_turn() -> void:
	for s in range(1, 300):
		var battle := _fight(LillomonMonster.new("campanaria", 40), LillomonMonster.new("hornazo", 40), false, s)
		battle.mine.shift("speed", -2)
		battle.mine.state = "empapado"
		battle.mine.state_turns = 9
		var first := battle.turn("calambre")
		if battle.foe.state != "aturdido" or battle.over():
			continue
		assert_eq(first[0].who, "foe", "the foe had already acted")
		var blocked := battle.turn(LillomonTechniques.REST).filter(func(e: Dictionary) -> bool: return e.type == "blocked")
		assert_eq(blocked.size(), 1, "so it loses the turn after")
		assert_eq(battle.foe.state, "")
		return
	fail_test("Calambre never stunned in 300 fights")


func test_a_save_from_before_the_bag_gets_one_after_the_first_fight() -> void:
	var old := {"version": 1, "hero": "chica", "party": [{"species": "ciguin", "level": 6}], "flags": {"rival": true}}
	assert_eq(LillomonSave.from_dict(old).bag, LillomonItems.FIRST_BAG)
	old.flags = {}
	assert_eq(LillomonSave.from_dict(old).bag, {})


func test_a_soaked_creature_is_slow() -> void:
	var m := LillomonMonster.new("ciguin", 10)
	var quick := m.fighting("speed")
	m.state = "empapado"
	assert_almost_eq(m.fighting("speed"), quick * 0.5, 0.01)


func test_changing_creature_costs_the_turn_and_a_fallen_one_must_be_replaced() -> void:
	var first := LillomonMonster.new("ciguin", 5)
	var second := LillomonMonster.new("cardillo", 5)
	var foe := LillomonMonster.new("chivasco", 8)
	var battle := _fight([first, second], foe)
	var events := battle.turn(LillomonBattle.SWITCH + "1")
	assert_eq(events[0].type, "switch")
	assert_eq(battle.mine, second)
	assert_true(events.size() > 1, "the foe still acts")
	assert_eq(battle.turn(LillomonBattle.SWITCH + "1"), [], "it is already out")
	second.hp = 1
	while not battle.must_switch and not battle.over():
		battle.turn(LillomonTechniques.REST)
	assert_true(battle.must_switch)
	assert_false(battle.over(), "one creature is still standing")
	assert_eq(battle.turn("picotazo"), [], "nothing else can be done first")
	events = battle.turn(LillomonBattle.SWITCH + "0")
	assert_eq(_types(events), ["switch"], "sending one in for a fallen one is free")
	assert_eq(battle.mine, first)


func test_the_fight_is_lost_only_when_the_whole_party_is_down() -> void:
	var first := LillomonMonster.new("ciguin", 2)
	var second := LillomonMonster.new("cardillo", 2)
	var battle := _fight([first, second], LillomonMonster.new("hornazo", 40))
	var turns := 0
	while not battle.over() and turns < 20:
		battle.turn(LillomonBattle.SWITCH + "1" if battle.must_switch else LillomonTechniques.REST)
		turns += 1
	assert_true(first.fainted() and second.fainted())
	assert_false(battle.won())


func test_a_basket_holds_a_weak_creature_more_easily() -> void:
	var wild := LillomonMonster.new("liebarro", 3)
	var whole := LillomonBattle.catch_chance(wild)
	wild.hp = 1
	var weak := LillomonBattle.catch_chance(wild)
	wild.state = "enredado"
	assert_gt(weak, whole * 3)
	assert_gt(LillomonBattle.catch_chance(wild), weak)
	assert_lte(LillomonBattle.catch_chance(wild), 0.95)


func test_a_basket_catches_a_wild_creature_and_never_a_rival_s() -> void:
	var bag := {"cesta": 30}
	var wild := LillomonMonster.new("liebarro", 3)
	wild.hp = 1
	var battle := _fight(LillomonMonster.new("cardillo", 9), wild, true, 5, bag)
	var throws := 0
	while not battle.over() and throws < 30:
		battle.turn(LillomonBattle.ITEM + "cesta")
		throws += 1
	assert_eq(battle.caught, wild)
	assert_true(battle.won())
	assert_eq(bag.cesta, 30 - throws, "each throw spends a basket")
	var duel := _fight(LillomonMonster.new("cardillo", 9), LillomonMonster.new("chivasco", 3), false, 5, bag)
	assert_eq(duel.turn(LillomonBattle.ITEM + "cesta"), [])
	assert_eq(_fight(LillomonMonster.new("cardillo", 9), wild, true, 5, {}).turn(LillomonBattle.ITEM + "cesta"), [], "no baskets, no throw")


func test_food_and_water_restore_and_cost_the_turn() -> void:
	var mine := LillomonMonster.new("cardillo", 9)
	mine.hp = 3
	mine.aliento = 0
	var bag := {"bocata": 1, "cantimplora": 1}
	var battle := _fight(mine, LillomonMonster.new("liebarro", 2), true, 5, bag)
	var events := battle.turn(LillomonBattle.ITEM + "bocata")
	assert_eq(events[0].type, "item")
	assert_gt(mine.hp, 3)
	assert_eq(bag.bocata, 0)
	assert_eq(battle.turn(LillomonBattle.ITEM + "bocata"), [], "none left")
	battle.turn(LillomonBattle.ITEM + "cantimplora")
	assert_gt(mine.aliento, 0)
	mine.hp = mine.max_hp()
	assert_false(LillomonItems.use("bocata", mine), "nothing to heal")


func test_the_save_keeps_the_party_the_box_and_the_bag() -> void:
	var save := LillomonSave.new()
	for i in LillomonSave.PARTY_MAX:
		assert_true(save.keep(LillomonMonster.new("liebarro", 2 + i)))
	assert_false(save.keep(LillomonMonster.new("lucerna", 4)), "a full party sends it to the box")
	save.give({"cesta": 5})
	save.give({"cesta": 1, "bocata": 2})
	save.lead_with(3)
	assert_eq(save.lead().level, 5)
	var back := LillomonSave.from_dict(save.to_dict())
	assert_eq(back.to_dict(), save.to_dict())
	assert_eq(back.party.size(), 5)
	assert_eq(back.box.size(), 1)
	assert_eq(back.bag, {"cesta": 6, "bocata": 2})
	save.party[0].hp = 0
	assert_false(save.worn_out())
