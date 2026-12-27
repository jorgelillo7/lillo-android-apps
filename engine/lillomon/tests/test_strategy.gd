extends GutTest
## What a fight is played with beyond hitting: the mask, techniques that keep their place, reactions,
## marks, moves called out, the second gift and the Jaleo.


func _sure_hit(m: LillomonMonster) -> String:
	return m.techniques().filter(func(t: String) -> bool: return LillomonTechniques.hits(t) and LillomonTechniques.accuracy(t) == 100)[0]


func _masked(events: Array) -> Array:
	return events.filter(func(e: Dictionary) -> bool: return e.type == "drain" and e.get("mask", false))


func test_the_mask_is_spent_by_the_hit_that_knocks_the_first_foe_out() -> void:
	var mine := LillomonMonster.new("lagarroca", 50)
	var foes := [LillomonMonster.new("latacol", 2), LillomonMonster.new("latacol", 45)]
	var battle := LillomonBattle.new([mine], foes, false, 4)
	battle.mask = true
	var move := _sure_hit(mine)
	var seen: Array = []
	for i in 8:
		if battle.over():
			break
		mine.aliento = mine.max_aliento()
		seen.append_array(_masked(battle.turn(move)))
	assert_true(foes[0].fainted(), "the first foe fell")
	assert_eq(seen, [], "the mask went with the hit that felled the first foe: the second keeps its breath")


func test_the_mask_says_so_when_the_foe_has_no_breath_to_take() -> void:
	var mine := LillomonMonster.new("lagarroca", 30)
	var foe := LillomonMonster.new("latacol", 30)
	foe.aliento = 0
	var battle := LillomonBattle.new([mine], foe, false, 4)
	battle.mask = true
	var move := _sure_hit(mine)
	var first := _masked(battle.turn(move))
	assert_eq(first.size(), 1, "the hit that spends the mask is told")
	assert_eq(first[0].amount, 0, "and it took nothing")
	assert_eq(_masked(battle.turn(move)), [], "it is spent")
	for language: String in ["es", "en"]:
		assert_string_contains(LillomonTexts.for_language(language).t("mask_nothing"), "%s")


func test_a_technique_keeps_its_place_when_a_creature_grows() -> void:
	var moved := 0
	for species: String in LillomonBestiary.SPECIES:
		var m := LillomonMonster.new(species, 1)
		while m.level < LillomonMonster.MAX_LEVEL:
			var before := m.techniques()
			m.gain(m.xp_to_next() - m.xp)
			var after := m.techniques()
			for i in before.size():
				if after.has(before[i]) and after.find(before[i]) != i:
					moved += 1
					assert_eq(after.find(before[i]), i, "%s at %d: %s" % [m.species, m.level, before[i]])
			if moved > 5:
				return
	assert_eq(moved, 0)


func test_a_technique_keeps_its_place_through_a_growth_by_deed_and_a_saved_game() -> void:
	for species: String in LillomonBestiary.SPECIES:
		if LillomonBestiary.way(species) == "":
			continue
		var m := LillomonMonster.new(species, 45)
		var before := m.techniques()
		if not m.grow():
			continue
		var after := m.techniques()
		for i in before.size():
			if after.has(before[i]):
				assert_eq(after.find(before[i]), i, "%s: %s" % [species, before[i]])
		assert_eq(LillomonMonster.from_dict(m.to_dict()).techniques(), after, "%s, saved and loaded" % species)


func test_a_creature_saved_before_places_were_kept_uses_its_usual_order() -> void:
	var m := LillomonMonster.new("cangrillo", 30)
	var old := m.to_dict()
	old.erase("places")
	assert_eq(LillomonMonster.from_dict(old).techniques(), m.usual())
	var picked := m.learnt().slice(0, 3)
	picked.reverse()
	m.choose(picked)
	assert_eq(m.techniques(), picked, "what the player picks stands in the order picked")
