extends GutTest
## Elements, techniques, creatures and battles.


func test_each_element_beats_what_the_chart_says_and_is_weak_the_other_way() -> void:
	assert_eq(LillomonElements.multiplier("agua", "fuego"), LillomonElements.STRONG)
	assert_eq(LillomonElements.multiplier("fuego", "agua"), LillomonElements.WEAK)
	assert_eq(LillomonElements.multiplier("fuego", "fuego"), LillomonElements.WEAK, "its own element resists")
	assert_eq(LillomonElements.multiplier("neutral", "agua"), 1.0)
	assert_eq(LillomonElements.multiplier("luz", "oscuridad"), LillomonElements.STRONG)
	assert_eq(LillomonElements.multiplier("oscuridad", "luz"), LillomonElements.STRONG, "light and shadow hurt each other")


func test_the_wheel_beats_two_and_loses_to_two_and_light_and_darkness_stand_apart() -> void:
	assert_eq(LillomonElements.BEATS.size(), 10)
	for e in LillomonElements.BEATS:
		var losses := 0
		for other in LillomonElements.BEATS:
			losses += 1 if LillomonElements.BEATS[other].has(e) else 0
		for beaten in LillomonElements.BEATS[e]:
			assert_true(LillomonElements.BEATS.has(beaten), beaten)
		var links := 2
		if ["viento", "luz", "oscuridad"].has(e):
			links = 1
		assert_eq(LillomonElements.BEATS[e].size(), links, e)
		assert_eq(losses, links, "%s loses to as many as it beats" % e)
		assert_false(LillomonElements.BEATS[e].has(e))
	for e in ["luz", "oscuridad"]:
		for other in LillomonElements.BEATS:
			if not ["luz", "oscuridad"].has(other):
				assert_eq(LillomonElements.multiplier(e, other), 1.0, "%s on %s" % [e, other])
				assert_eq(LillomonElements.multiplier(other, e), 1.0, "%s on %s" % [other, e])


func test_the_three_starters_beat_each_other_in_a_ring() -> void:
	assert_eq(LillomonDex.STARTERS, ["cangrillo", "lagarroca", "chispin"])
	assert_eq(LillomonDex.rival_of("cangrillo"), "chispin")
	assert_eq(LillomonDex.rival_of("lagarroca"), "cangrillo")
	assert_eq(LillomonDex.rival_of("chispin"), "lagarroca")
	for id in LillomonDex.STARTERS:
		assert_eq(LillomonDex.grown(id, 40), LillomonDex.grown(LillomonDex.grown(id, 20), 40), id)
		assert_ne(LillomonDex.grown(id, 40), LillomonDex.grown(id, 20), "%s has three forms" % id)
	for former in LillomonDex.FORMER_STARTERS:
		var rival := LillomonDex.rival_of(former)
		assert_ne(LillomonElements.multiplier(LillomonDex.species(former).element, LillomonDex.species(rival).element),
			LillomonElements.STRONG, "an older save's rival is not one its starter beats")


func test_a_temperament_adds_a_little_against_the_one_it_beats() -> void:
	assert_eq(LillomonElements.temper("madrugador", "siestero"), 1.1)
	assert_eq(LillomonElements.temper("siestero", "madrugador"), 0.92, "and loses a little the other way")
	assert_eq(LillomonElements.temper("trasnochador", "madrugador"), 1.1)
	assert_lt(LillomonElements.TEMPER / LillomonElements.TEMPER_WEAK, LillomonElements.STRONG, "a temperament weighs less than an element")
	assert_eq(LillomonElements.temper("siestero", "siestero"), 1.0)
	assert_eq(LillomonMonster.from_dict({"species": "ciguin", "temperament": "pillo"}).temperament, "siestero",
		"an older save keeps its place in the wheel")
	var a := LillomonMonster.new("ciguin", 5)
	var b := LillomonMonster.new("ciguin", 5)
	b.temperament = "siestero"
	assert_gt(LillomonBattle.damage(a, b, "picotazo"), LillomonBattle.damage(b, a, "picotazo"))


func test_a_technique_gains_a_rank_with_level() -> void:
	assert_eq(LillomonTechniques.label("ascua", 0, "es"), "Ascua")
	assert_eq(LillomonTechniques.label("ascua", 1, "es"), "Ascua+")
	assert_eq(LillomonTechniques.label("ascua", 2, "es"), "Ascua++")
	assert_eq(LillomonTechniques.label("guardia", 2, "es"), "Guardia", "a technique that does no damage has no ranks")
	assert_gt(LillomonTechniques.power("ascua", 1), LillomonTechniques.power("ascua", 0))
	assert_gt(LillomonTechniques.cost("ascua", 1), LillomonTechniques.cost("ascua", 0))
	assert_eq(LillomonTechniques.rank(11), 0)
	assert_eq(LillomonTechniques.rank(12), 1)
	assert_eq(LillomonTechniques.rank(26), 2)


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
		for next in LillomonDex.nexts(id):
			assert_true(LillomonDex.SPECIES.has(next), id)
		if d.evolves != "":
			assert_true(LillomonDex.SPECIES.has(d.evolves), id)
			assert_gt(d.at, 1)
	assert_eq(LillomonDex.STARTERS.size(), 3)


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
	m.temperament = "trasnochador"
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
	assert_eq(mine.aliento, before - LillomonTechniques.cost("ascua", 0) + LillomonTechniques.BREATH)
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
	assert_between(share, 0.8, 0.99, "the rival has the better element and two levels less: played well, the first fight is nearly always won")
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


func test_a_better_treat_and_a_clean_win_make_a_creature_likelier_to_join() -> void:
	var wild := LillomonMonster.new("liebarro", 3)
	var plain := LillomonBattle.catch_chance(wild)
	assert_gt(LillomonBattle.catch_chance(wild, LillomonItems.PALOMITAS), plain)
	assert_gt(LillomonBattle.catch_chance(wild, LillomonItems.PIPAS, true), plain)
	wild.hp = 1
	assert_eq(LillomonBattle.catch_chance(wild), plain, "its health no longer counts: it has been beaten")
	assert_lte(LillomonBattle.catch_chance(LillomonMonster.new("liebarro", 3), LillomonItems.PALOMITAS, true), 0.95)
	var words := {}
	for id in LillomonDex.SPECIES:
		for treat in LillomonItems.TREATS:
			words[LillomonBattle.catch_ease(LillomonMonster.new(id, 5), treat, false)] = true
	assert_gt(words.size(), 1, "the word the player reads is not the same for every creature")


## Fights with `battle` until the wild creature yields or the fight ends.
func _beat(battle: LillomonBattle) -> void:
	var turns := 0
	while battle.yielded == null and not battle.over() and turns < 60:
		battle.turn(LillomonBattle.best_choice(battle.mine, battle.foe))
		turns += 1


func test_a_beaten_wild_creature_waits_for_a_treat_or_to_be_let_go() -> void:
	var bag := {"pipas": 2}
	var wild := LillomonMonster.new("liebarro", 3)
	var battle := _fight(LillomonMonster.new("cardillo", 12), wild, true, 5, bag)
	assert_eq(battle.turn(LillomonBattle.ITEM + "pipas"), [], "no treat before it is beaten")
	_beat(battle)
	assert_eq(battle.yielded, wild)
	assert_false(battle.over(), "the fight waits for the player")
	assert_false(battle.must_switch)
	assert_eq(battle.turn("embestida"), [], "nothing else can be done")
	var events := battle.turn(LillomonBattle.ITEM + "pipas")
	assert_eq(events[0].type, "capture")
	assert_eq(bag.pipas, 1, "the offer spends a treat")
	assert_true(battle.over(), "one offer: it joins or it goes")
	assert_true(battle.won())
	assert_eq(battle.caught, wild if events[0].caught else null)


func test_letting_a_beaten_creature_go_wins_the_fight_and_keeps_the_treats() -> void:
	var bag := {"pipas": 2}
	var battle := _fight(LillomonMonster.new("cardillo", 12), LillomonMonster.new("liebarro", 3), true, 5, bag)
	_beat(battle)
	assert_eq(battle.turn(LillomonBattle.LEAVE)[0].type, "left")
	assert_true(battle.won())
	assert_null(battle.caught)
	assert_eq(bag.pipas, 2)


func test_without_treats_or_against_a_trainer_a_beaten_creature_just_falls() -> void:
	var empty := _fight(LillomonMonster.new("cardillo", 12), LillomonMonster.new("liebarro", 3), true, 5, {"bocata": 2})
	_beat(empty)
	assert_null(empty.yielded)
	assert_true(empty.won())
	var duel := _fight(LillomonMonster.new("cardillo", 12), LillomonMonster.new("chivasco", 3), false, 5, {"pipas": 3})
	_beat(duel)
	assert_null(duel.yielded)
	assert_true(duel.won())
	assert_eq(duel.turn(LillomonBattle.ITEM + "pipas"), [])


func test_a_creature_that_falls_to_a_burn_yields_too_and_a_lost_fight_offers_nothing() -> void:
	var wild := LillomonMonster.new("liebarro", 3)
	wild.hp = 1
	wild.state = "quemado"
	wild.state_turns = 3
	var battle := _fight(LillomonMonster.new("cardillo", 12), wild, true, 5, {"pipas": 1})
	battle.turn(LillomonTechniques.REST)
	assert_true(battle.yielded == wild or wild.hp > 0, "a tick that drops it makes it yield")
	var weak := LillomonMonster.new("ciguin", 2)
	weak.hp = 1
	var strong := LillomonMonster.new("hornazo", 40)
	var lost := _fight(weak, strong, true, 5, {"pipas": 1})
	var turns := 0
	while not lost.over() and turns < 10:
		lost.turn(LillomonTechniques.REST)
		turns += 1
	assert_null(lost.yielded)
	assert_false(lost.won())


func test_a_fallen_creature_of_the_player_s_spoils_the_clean_win() -> void:
	var first := LillomonMonster.new("ciguin", 2)
	first.hp = 1
	var second := LillomonMonster.new("cardillo", 20)
	var battle := _fight([first, second], LillomonMonster.new("liebarro", 6), true, 5, {"pipas": 1})
	assert_true(battle.clean)
	var turns := 0
	while battle.yielded == null and not battle.over() and turns < 60:
		battle.turn(LillomonBattle.SWITCH + "1" if battle.must_switch else LillomonBattle.best_choice(battle.mine, battle.foe))
		turns += 1
	assert_true(first.fainted())
	assert_false(battle.clean)
	assert_not_null(battle.yielded)


func test_a_shop_sells_at_its_price_and_refuses_without_enough_coins() -> void:
	var save := LillomonSave.new()
	save.money = LillomonItems.PRICES.pipas + 3
	assert_true(save.buy("pipas"))
	assert_eq(save.money, 3)
	assert_eq(save.bag, {"pipas": 1})
	assert_false(save.buy("pipas"), "no discount for the short of coins")
	assert_eq(save.money, 3)
	assert_eq(save.bag, {"pipas": 1})
	for map in LillomonMaps.MAPS:
		for npc in LillomonMaps.MAPS[map].npcs:
			for item in npc.get("shop", []):
				assert_true(LillomonItems.PRICES.has(item), item)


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
	save.give({"pipas": 5})
	save.give({"pipas": 1, "bocata": 2})
	save.lead_with(3)
	assert_eq(save.lead().level, 5)
	save.note_owned()
	var back := LillomonSave.from_dict(save.to_dict())
	assert_eq(back.to_dict(), save.to_dict())
	assert_eq(back.party.size(), 5)
	assert_eq(back.box.size(), 1)
	assert_eq(back.bag, {"pipas": 6, "bocata": 2})
	save.party[0].hp = 0
	assert_false(save.worn_out())


func test_the_box_opens_anywhere_and_never_takes_the_last_fighter() -> void:
	var save := LillomonSave.new()
	save.party = [LillomonMonster.new("ciguin", 5), LillomonMonster.new("liebarro", 3)]
	assert_true(save.store_away(0))
	assert_eq(save.lead().species, "liebarro")
	assert_false(save.store_away(0), "the team keeps one")
	assert_true(save.take_out(0))
	save.party[0].hp = 0
	assert_false(save.store_away(1), "and that one can fight")
	assert_true(save.store_away(0), "a fallen one may rest in the box")
	for i in LillomonSave.PARTY_MAX - 1:
		save.keep(LillomonMonster.new("chispin", 2))
	assert_false(save.take_out(0), "a full team takes no more")


func test_the_bestiary_keeps_what_was_met_and_what_was_had() -> void:
	var save := LillomonSave.new()
	save.party = [LillomonMonster.new("ciguin", 5)]
	save.meet("liebarro")
	save.note_owned()
	assert_true(save.seen.has("liebarro"))
	assert_false(save.caught.has("liebarro"))
	assert_true(save.caught.has("ciguin") and save.seen.has("ciguin"))
	var back := LillomonSave.from_dict(save.to_dict())
	assert_eq(back.seen.keys(), save.seen.keys())
	assert_eq(back.caught.keys(), ["ciguin"])
	var old := LillomonSave.from_dict({"version": 1, "party": [{"species": "cardillo", "level": 6}]})
	assert_true(old.caught.has("cardillo"), "an older save knows what it holds")


func test_every_species_has_a_bestiary_page_in_both_languages() -> void:
	for language in ["es", "en"]:
		var texts := LillomonTexts.new()
		texts.language = language
		for id in LillomonDex.SPECIES:
			assert_ne(texts.t("page_" + id), "page_" + id, "%s in %s" % [id, language])


func test_the_box_swaps_with_the_team_and_keeps_a_fighter_in_it() -> void:
	var save := LillomonSave.new()
	save.party = [LillomonMonster.new("ciguin", 5)]
	save.box = [LillomonMonster.new("liebarro", 3), LillomonMonster.new("chispin", 2)]
	assert_true(save.exchange(0, 1))
	assert_eq(save.lead().species, "chispin")
	assert_eq(save.box[1].species, "ciguin")
	save.box[0].hp = 0
	assert_false(save.exchange(0, 0), "a fallen one cannot be the whole team")
	assert_true(save.take_out(0))
	save.reorder(0, 1)
	assert_eq(save.lead().species, "liebarro")
	assert_eq(save.box_pages(), 1)
	for i in LillomonSave.BOX_PAGE:
		save.box.append(LillomonMonster.new("lucerna", 2))
	assert_eq(save.box_pages(), 2, "a full page opens the next")


func test_the_player_chooses_the_rank_and_never_pays_more_than_they_have() -> void:
	var mine := LillomonMonster.new("hornazo", 30)
	var foe := LillomonMonster.new("latacol", 30)
	assert_eq(LillomonBattle.best_rank(mine, "ascua"), 2)
	assert_eq(LillomonBattle.best_rank(mine, "ascua", 0), 0)
	var battle := _fight(mine, foe)
	var events := battle.turn(LillomonBattle.at("ascua", 1))
	var used: Array = events.filter(func(e: Dictionary) -> bool: return e.type == "technique" and e.who == "mine")
	assert_eq(used[0].rank, 1)
	mine.aliento = LillomonTechniques.cost("ascua", 0)
	assert_eq(LillomonBattle.best_rank(mine, "ascua"), 0, "it falls back to what it can pay for")
	mine.aliento = 0
	assert_eq(LillomonBattle.best_rank(mine, "ascua"), -1)
	assert_gt(LillomonBattle.damage(mine, foe, "ascua", 1.0, 2), LillomonBattle.damage(mine, foe, "ascua", 1.0, 0))
	assert_eq(LillomonBattle.best_rank(LillomonMonster.new("chivasco", 11), "ascua"), 0, "a rank opens with the level")


func test_a_rest_goes_first_softens_the_hit_and_breath_comes_back() -> void:
	var softened := 0
	var plain := 0
	for s in range(1, 60):
		var a := _fight(LillomonMonster.new("latacol", 20), LillomonMonster.new("chispin", 20), false, s)
		var first := a.turn(LillomonTechniques.REST)
		assert_eq(first[0].type, "rest", "the slower one still rests first")
		assert_eq(first[0].who, "mine")
		for e in first:
			if e.type == "technique" and not e.missed and not e.crit:
				softened += e.damage
		var b := _fight(LillomonMonster.new("latacol", 20), LillomonMonster.new("chispin", 20), false, s)
		for e in b.turn("guardia"):
			if e.type == "technique" and e.who == "foe" and not e.missed and not e.crit:
				plain += e.damage
	assert_lt(softened, plain)
	var mine := LillomonMonster.new("ciguin", 9)
	mine.aliento = 0
	var battle := _fight(mine, LillomonMonster.new("liebarro", 2))
	battle.turn(LillomonTechniques.REST)
	assert_eq(mine.aliento, int(ceil(mine.max_aliento() * 0.5)) + LillomonTechniques.BREATH)
	battle.finish()
	assert_eq(mine.aliento, mine.max_aliento(), "a fight over, its breath is back")


func test_the_whole_party_shares_the_reward() -> void:
	var out := LillomonMonster.new("ciguin", 9)
	var bench := LillomonMonster.new("liebarro", 3)
	var down := LillomonMonster.new("chispin", 3)
	down.hp = 0
	var battle := _fight([out, bench, down], LillomonMonster.new("lagarroca", 2))
	var whole := LillomonBattle.reward(battle.foe)
	assert_eq(battle.rewards(), [[out, whole], [bench, whole / 2]], "a fallen one earns nothing")
	battle.turn(LillomonBattle.SWITCH + "1")
	assert_eq(battle.rewards(), [[out, whole], [bench, whole]], "one that came out earns it all")


func test_a_creature_cannot_be_stunned_twice_in_a_row() -> void:
	var foe := LillomonMonster.new("hornazo", 40)
	foe.state = "aturdido"
	foe.state_turns = 1
	var battle := _fight(LillomonMonster.new("campanaria", 40), foe)
	battle.turn(LillomonTechniques.REST)
	assert_eq(foe.state, "")
	for i in LillomonTechniques.STUN_REST:
		assert_gt(foe.stun_rest, 0)
		battle.turn(LillomonTechniques.REST)
	assert_eq(foe.stun_rest, 0, "then it can be again")


func test_people_say_something_new_each_time_and_come_round_again() -> void:
	var texts := LillomonTexts.new()
	assert_eq(texts.saying("pastor", 0), texts.lines("pastor"))
	assert_eq(texts.saying("pastor", 1), texts.lines("pastor_2"))
	assert_eq(texts.saying("pastor", 3), texts.lines("pastor"))
	assert_eq(texts.saying("charo_go", 5), texts.lines("charo_go"), "someone with one saying repeats it")
	for language in ["es", "en"]:
		texts.language = language
		for map in LillomonMaps.MAPS:
			for npc in LillomonMaps.MAPS[map].npcs:
				var name: String = npc.get("name", npc.id)
				var says: String = "vet" if npc.get("vet", false) else ("shop" if npc.has("shop") else npc.get("says", npc.id))
				assert_true(texts.t("name_" + name) != "name_" + name, "%s has a name" % npc.id)
				assert_true(npc.id == "charo" or not texts.lines(says).is_empty(), "%s has something to say" % npc.id)


func test_every_technique_explains_itself() -> void:
	var texts := LillomonTexts.new()
	var who := LillomonMonster.new("hornazo", 30)
	for id in LillomonTechniques.FAMILIES:
		var about := LillomonWidgets.technique_about(id, who, texts)
		assert_false(about.contains("tech_") or about.contains("state_") or about.contains("stat_"), "%s: %s" % [id, about])
	assert_true(LillomonWidgets.technique_about("ascua", who, texts).contains("50 / 75 / 105"))
	assert_true(LillomonWidgets.technique_about("ascua", LillomonMonster.new("chivasco", 5), texts).contains("Potencia 50 ·"))


func test_a_capture_teaches_half_of_what_a_win_does() -> void:
	for s in range(1, 40):
		var mine := LillomonMonster.new("ciguin", 12)
		var wild := LillomonMonster.new("liebarro", 4)
		var battle := LillomonBattle.new(mine, wild, true, s, {LillomonItems.PIPAS: 1})
		_beat(battle)
		battle.turn(LillomonBattle.ITEM + LillomonItems.PIPAS)
		var whole := LillomonBattle.reward(wild)
		assert_eq(battle.rewards(), [[mine, int(whole * LillomonBattle.CAUGHT_SHARE) if battle.caught != null else whole]])


func test_a_stat_that_can_go_no_further_says_so() -> void:
	var mine := LillomonMonster.new("ciguin", 6)
	var foe := LillomonMonster.new("lagarroca", 6)
	var battle := LillomonBattle.new(mine, foe, false, 5)
	var first := battle.turn("brio")
	assert_true(first.any(func(e: Dictionary) -> bool: return e.type == "stage" and e.who == "mine" and e.by == 2))
	assert_eq(mine.stages.attack, LillomonMonster.STAGES, "one Vim takes the attack as far as it goes")
	var second := battle.turn("brio")
	assert_true(second.any(func(e: Dictionary) -> bool: return e.type == "maxed" and e.who == "mine"))


func test_fights_last_about_four_turns_at_every_level() -> void:
	for level in [5, 12, 30, 45]:
		var turns := 0
		var fights := 0
		for s in range(1, 41):
			var a := LillomonMonster.new(LillomonDex.grown("ciguin", level), level)
			var b := LillomonMonster.new(LillomonDex.grown("cangrillo", level), level)
			var battle := LillomonBattle.new(a, b, false, s)
			while not battle.over() and turns < 4000:
				battle.turn(LillomonBattle.best_choice(a, b))
				turns += 1
			fights += 1
		assert_between(float(turns) / fights, 3.0, 8.0, "level %d" % level)


func test_a_line_is_known_by_its_first_form_and_grows_with_level() -> void:
	assert_eq(LillomonDex.base_of("campanaria"), "ciguin")
	assert_eq(LillomonDex.base_of("liebarro"), "liebarro")
	assert_eq(LillomonDex.grown("chivasco", 15), "chivasco")
	assert_eq(LillomonDex.grown("chivasco", 16), "cabrasa")
	assert_eq(LillomonDex.grown("chivasco", 40), "hornazo")


func test_the_goal_follows_the_story() -> void:
	var save := LillomonSave.new()
	assert_eq(save.goal()[0], "goal_charo")
	save.party = [LillomonMonster.new("ciguin", 5)]
	save.flags["rival"] = true
	assert_eq(save.goal(), ["goal_catch", 0, LillomonSave.CAPTURES_FOR_RIVAL])
	assert_false(save.rival_waits())
	save.captures = LillomonSave.CAPTURES_FOR_RIVAL
	assert_true(save.rival_waits(), "with enough captures the rival waits at the station")
	save.flags["rematch"] = true
	assert_eq(save.goal()[0], "goal_sanfer")
	assert_false(save.rival_waits())
	save.flags["sanfer"] = true
	assert_eq(save.goal()[0], "goal_stamp", "once in San Fernando, the stamp")
	save.stamps = ["pano"]
	assert_eq(save.goal()[0], "goal_done")


func test_people_top_the_bag_up_and_no_further() -> void:
	var save := LillomonSave.new()
	save.give({LillomonItems.BOCATA: 1})
	assert_eq(save.top_up(LillomonItems.BOCATA, 3), 2)
	assert_eq(save.bag[LillomonItems.BOCATA], 3)
	assert_eq(save.top_up(LillomonItems.BOCATA, 3), 0)
	save.give({LillomonItems.PIPAS: 9})
	assert_eq(save.top_up(LillomonItems.PIPAS, 5), 0, "more than the top stays")
	assert_eq(save.bag[LillomonItems.PIPAS], 9)


func test_an_older_save_counts_its_captures_and_keeps_its_story() -> void:
	var old := {"version": 2, "hero": "chico", "flags": {"rival": true}, "bag": {"cesta": 2},
		"party": [{"species": "cardillo", "level": 7, "temperament": "siestero"}, {"species": "liebarro", "level": 3}],
		"box": [{"species": "chispin", "level": 3}], "map": "humedal", "x": 12, "y": 4}
	var save := LillomonSave.from_dict(old)
	assert_eq(save.captures, 2, "everything but the first lillomon was caught")
	assert_false(save.fast)
	assert_eq(save.goal(), ["goal_catch", 2, 3])
	assert_eq(save.bag, {"pipas": 2}, "baskets of an old game are seeds now")
	var again := LillomonSave.from_dict(save.to_dict())
	assert_eq(again.captures, 2)
	assert_eq(again.flags, {"rival": true})


func test_the_mascot_grows_into_a_form_of_its_temperament() -> void:
	var forms := {"madrugador": "pregonal", "siestero": "siestal", "trasnochador": "verbenal"}
	for temper in forms:
		var m := LillomonMonster.new("parlotin", 15)
		m.temperament = temper
		var grown := m.gain(m.xp_to_next())
		assert_eq(grown.evolved_to, forms[temper], temper)
		assert_eq(LillomonDex.base_of(forms[temper]), "parlotin")
		assert_eq(m.techniques().size(), LillomonTechniques.KNOWN)
	assert_eq(LillomonDex.nexts("parlotin").size(), 3)
	assert_eq(LillomonDex.nexts("ciguin"), ["cigona"])


func test_the_cover_keeps_its_characters_in_view_on_a_wide_screen() -> void:
	var picture := Vector2(900, 1600)
	var tall := LillomonCover.region(picture, Vector2(540, 1170), Vector2(0.5, 0.66))
	assert_almost_eq(tall.size.y, 1600.0, 0.5, "upright the whole height shows")
	var wide := LillomonCover.region(picture, Vector2(1170, 540), Vector2(0.5, 0.66))
	assert_almost_eq(wide.size.x, 900.0, 0.5, "sideways the whole width shows")
	assert_true(wide.position.y < 1056.0 and wide.end.y > 1056.0, "round the point asked for")
	assert_true(LillomonCover.region(picture, Vector2(1170, 540), Vector2(0.5, 1.0)).end.y <= 1600.0, "never past the picture")
