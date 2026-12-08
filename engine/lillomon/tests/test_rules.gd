extends GutTest
## Elements, techniques, creatures and battles.


func test_each_element_beats_what_the_chart_says_and_is_weak_the_other_way() -> void:
	assert_eq(LillomonElements.multiplier("rio", "brasa"), LillomonElements.STRONG)
	assert_eq(LillomonElements.multiplier("brasa", "rio"), LillomonElements.WEAK)
	assert_eq(LillomonElements.multiplier("brasa", "brasa"), LillomonElements.WEAK, "its own element resists")
	assert_eq(LillomonElements.multiplier("neutral", "rio"), 1.0)
	for e in LillomonElements.BEATS:
		assert_ne(LillomonElements.counter(e), "", "something beats %s" % e)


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
		for t in d.techniques:
			assert_true(LillomonTechniques.FAMILIES.has(t), "%s knows %s" % [id, t])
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
	var back := LillomonMonster.from_dict(m.to_dict())
	assert_eq(back.to_dict(), m.to_dict())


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
			var mine := LillomonMonster.new(starter, 5)
			var rival := LillomonMonster.new(LillomonDex.rival_of(starter), 5 - LillomonBattle.RIVAL_HANDICAP)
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
