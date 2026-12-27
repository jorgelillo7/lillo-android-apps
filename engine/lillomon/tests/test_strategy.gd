extends GutTest
## What a fight is played with beyond hitting: the mask, techniques that keep their place, reactions,
## marks, moves called out and the gift of a temperament.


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
	var foe := LillomonMonster.new("ciguin", 30)
	assert_true(foe.choose(["picotazo"]))
	foe.aliento = LillomonTechniques.cost("picotazo", 0)
	assert_gt(foe.fighting("speed"), mine.fighting("speed"), "the foe spends its last breath before the hit lands")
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


func test_every_state_but_the_mark_belongs_to_an_element_and_wears_its_colour() -> void:
	for state: String in LillomonTechniques.STATES:
		var of: String = LillomonTechniques.STATES[state].of
		if state == "fichado":
			assert_eq(of, "")
			continue
		assert_true(LillomonElements.BEATS.has(of), state)
		assert_almost_eq(LillomonPalette.STATE[state].h, LillomonPalette.ELEMENT[of].h, 0.06, "%s reads as %s" % [state, of])


func test_a_hit_that_beats_the_element_of_a_state_reacts() -> void:
	assert_true(LillomonTechniques.reacts("rayo", "empapado"), "lightning on a soaked creature")
	assert_true(LillomonTechniques.reacts("fuego", "enredado"), "fire on a tangle")
	assert_true(LillomonTechniques.reacts("metal", "enredado"))
	assert_false(LillomonTechniques.reacts("agua", "empapado"))
	assert_false(LillomonTechniques.reacts("fuego", ""))
	assert_false(LillomonTechniques.reacts("fuego", "fichado"), "a mark is nobody's")
	var mine := LillomonMonster.new("chispin", 30)
	var foe := LillomonMonster.new("latacol", 30)
	var plain := LillomonBattle.damage(mine, foe, "calambre", 1.0, 1)
	foe.state = "empapado"
	foe.state_turns = 3
	assert_almost_eq(float(LillomonBattle.damage(mine, foe, "calambre", 1.0, 1)), plain * LillomonTechniques.REACTION, 1.0)
	foe.state = "quemado"
	assert_eq(LillomonBattle.damage(mine, foe, "calambre", 1.0, 1), plain, "lightning does not beat fire")


func test_a_reaction_ends_the_state_and_the_turn_says_which() -> void:
	var mine := LillomonMonster.new("chispin", 30)
	mine.choose(["calambre"])
	var foe := LillomonMonster.new("latacol", 60)
	foe.state = "empapado"
	foe.state_turns = 3
	var battle := LillomonBattle.new([mine], foe, false, 5)
	var hit: Array = battle.turn("calambre").filter(func(e: Dictionary) -> bool: return e.type == "technique" and e.who == "mine")
	assert_eq(hit[0].get("reacted", ""), "empapado")
	assert_ne(foe.state, "empapado", "the reaction ended it")
	for language: String in ["es", "en"]:
		var texts := LillomonTexts.for_language(language)
		assert_string_contains(texts.t("reacted"), "%s")
		assert_true(texts.t("tip_reaction").begins_with("Tía Tere siempre dice" if language == "es" else "Aunt Tere always says"))


func test_the_first_technique_that_would_react_brings_its_tip() -> void:
	var mine := LillomonMonster.new("chispin", 30)
	mine.choose(["calambre"])
	var foe := LillomonMonster.new("latacol", 60)
	var battle := LillomonBattle.new([mine], foe, false, 5)
	var told := {"tip_breath": true, "tip_rest": true, "tip_arrow": true, "tip_rank": true, "tip_hour": true}
	assert_ne(LillomonTips.next(battle, {}, told), "tip_reaction")
	foe.state = "empapado"
	assert_eq(LillomonTips.next(battle, {}, told), "tip_reaction")


func _marked_fight(mark: String, foe_species := "latacol") -> LillomonBattle:
	var knows: Array = LillomonBestiary.SPECIES.keys().filter(func(species: String) -> bool:
		return LillomonBestiary.SPECIES[species].techniques.any(func(t: Array) -> bool: return t[0] == mark))
	var mine := LillomonMonster.new(knows[0], 40)
	mine.choose([mark, mine.usual()[0]])
	return LillomonBattle.new([mine, LillomonMonster.new("ciguin", 40)], [LillomonMonster.new(foe_species, 40), LillomonMonster.new("ciguin", 40)], false, 7)


func test_wind_rock_lightning_and_metal_each_have_a_mark_their_lines_learn() -> void:
	for pair: Array in [["viento", "despeine", "despeinado"], ["roca", "corral", "acorralado"], ["rayo", "calambrazo", "aturdido"], ["metal", "abollon", "abollado"]]:
		var family: Dictionary = LillomonTechniques.FAMILIES[pair[1]]
		assert_eq(family.element, pair[0])
		assert_eq(family.state, pair[2])
		assert_eq(LillomonTechniques.STATES[pair[2]].of, pair[0], "the state is its element's")
		for species: String in LillomonBestiary.SPECIES:
			if LillomonBestiary.SPECIES[species].element == pair[0]:
				assert_true(LillomonMonster.new(species, 30).learnt().has(pair[1]), "%s learns %s" % [species, pair[1]])
	for language: String in ["es", "en"]:
		var texts := LillomonTexts.for_language(language)
		for state: String in LillomonTechniques.STATES:
			assert_ne(texts.t("state_" + state), "state_" + state, state)
			assert_ne(texts.t("state_does_" + state), "state_does_" + state, state)


func test_no_creature_left_to_itself_uses_a_new_mark() -> void:
	for species: String in LillomonBestiary.SPECIES:
		for level: int in [5, 14, 20, 40, 60]:
			var m := LillomonMonster.new(species, level)
			if m.learnt().size() > LillomonTechniques.KNOWN:
				for mark: String in ["despeine", "corral", "calambrazo", "abollon"]:
					assert_false(m.techniques().has(mark), "%s at %d" % [species, level])


func test_a_ruffled_creature_s_gift_does_nothing_until_it_gets_over_it() -> void:
	var m := LillomonMonster.new("ciguin", 20)
	assert_eq(m.don(), "fuelle")
	m.state = "despeinado"
	assert_eq(m.don(), "")
	m.state = ""
	assert_eq(m.don(), "fuelle")


func test_a_cornered_creature_cannot_be_changed_for_another() -> void:
	var battle := _marked_fight("corral")
	battle.mine.state = "acorralado"
	battle.mine.state_turns = 3
	assert_true(battle.held_in())
	assert_eq(battle.turn(LillomonBattle.SWITCH + "1"), [], "the change is refused and no turn passes")
	assert_eq(battle.mine, battle.party[0])
	battle.mine.hp = 0
	battle.must_switch = true
	assert_false(battle.held_in())
	assert_ne(battle.turn(LillomonBattle.SWITCH + "1"), [], "one that has fallen is always replaced")
	var foe_cornered := LillomonBattle.new([LillomonMonster.new("cangrillo", 40)], [LillomonMonster.new("chispin", 40), LillomonMonster.new("lagarroca", 40)], false, 7)
	foe_cornered.set_up("normal", true)
	foe_cornered.foe = foe_cornered.foes[0]
	foe_cornered.foe.state = "acorralado"
	foe_cornered.foe.state_turns = 3
	for i in 20:
		assert_ne(foe_cornered._foe_plan(), LillomonBattle.FOE_SWITCH, "a cornered leader's creature stays out")


func test_a_dented_creature_takes_hits_through_its_rest_and_its_raised_defence() -> void:
	var mine := LillomonMonster.new("cangrillo", 40)
	var foe := LillomonMonster.new("latacol", 40)
	var plain := LillomonBattle.damage(mine, foe, "pinza", 1.0, 1)
	foe.shift("defence", 2)
	assert_lt(LillomonBattle.damage(mine, foe, "pinza", 1.0, 1), plain)
	foe.state = "abollado"
	assert_eq(LillomonBattle.damage(mine, foe, "pinza", 1.0, 1), plain, "its raised defence does not count")


func test_the_sure_stun_is_not_worth_using_on_one_that_cannot_be_stunned() -> void:
	var battle := _marked_fight("calambrazo", "murallon")
	assert_false(LillomonBattle.marks(battle.mine, "calambrazo", battle.foe), "a steadfast creature")
	var other := _marked_fight("calambrazo")
	assert_true(LillomonBattle.marks(other.mine, "calambrazo", other.foe))
	other.foe.stun_rest = 2
	assert_false(LillomonBattle.marks(other.mine, "calambrazo", other.foe), "one just stunned")


func _leader_fight(seed_value: int, difficulty := "normal") -> LillomonBattle:
	var party := [LillomonMonster.new("cangrillo", 40), LillomonMonster.new("chispin", 40), LillomonMonster.new("lagarroca", 40)]
	var foes := [LillomonMonster.new("chispin", 40), LillomonMonster.new("lagarroca", 40), LillomonMonster.new("murallon", 42)]
	var battle := LillomonBattle.new(party, foes, false, seed_value)
	battle.set_up(difficulty, true, 3)
	return battle


func test_a_leader_s_creature_does_what_it_called_the_turn_before() -> void:
	var kept := 0
	for seed_value in range(1, 13):
		var battle := _leader_fight(seed_value)
		assert_true(battle.calls)
		assert_ne(battle.called, "", "the first move is called before the first turn")
		for i in 30:
			if battle.over():
				break
			if battle.must_switch:
				battle.turn(LillomonBattle.SWITCH + str(battle.party.find(LillomonBattle._first_up(battle.party))))
				continue
			var called := battle.called
			var could := LillomonTechniques.FAMILIES.has(called) and LillomonBattle.can_use(battle.foe, called)
			var did: Array = battle.turn(LillomonTechniques.REST).filter(func(e: Dictionary) -> bool:
				return e.get("who", "") == "foe" and ["technique", "rest", "switch", "item", "blocked"].has(e.type))
			if did.is_empty() or did[0].type == "blocked":
				continue
			kept += 1
			match called:
				LillomonBattle.FOE_SWITCH:
					assert_eq(did[0].type, "switch", "seed %d" % seed_value)
				LillomonBattle.FOE_ITEM:
					assert_eq(did[0].type, "item", "seed %d" % seed_value)
				LillomonTechniques.REST:
					assert_eq(did[0].type, "rest", "seed %d" % seed_value)
				_:
					if could:
						assert_eq(did[0].get("technique", ""), called, "seed %d" % seed_value)
	assert_gt(kept, 60)


func test_only_a_leader_calls_its_moves_and_the_tip_comes_with_the_first() -> void:
	var plain := LillomonBattle.new([LillomonMonster.new("cangrillo", 40)], [LillomonMonster.new("chispin", 40)], false, 3)
	plain.set_up("normal", false, 3)
	assert_false(plain.calls)
	assert_eq(plain.called, "")
	assert_true(_leader_fight(3, "easy").calls)
	assert_false(_leader_fight(3, "hard").calls, "on tough a leader keeps the play to themselves")
	var told := {"tip_breath": true, "tip_rest": true, "tip_arrow": true, "tip_rank": true, "tip_hour": true}
	assert_ne(LillomonTips.next(plain, {}, told), "tip_called")
	assert_eq(LillomonTips.next(_leader_fight(3), {}, told), "tip_called")
	for language: String in ["es", "en"]:
		var texts := LillomonTexts.for_language(language)
		for key: String in ["calls", "calls_rest", "calls_switch", "calls_item"]:
			assert_ne(texts.t(key), key)
		assert_true(texts.t("tip_called").begins_with("Tía Tere siempre dice" if language == "es" else "Aunt Tere always says"))


func test_a_change_called_by_a_creature_cornered_since_is_not_made() -> void:
	var battle := _leader_fight(3)
	battle.called = LillomonBattle.FOE_SWITCH
	battle._foe_next = battle.foes[2]
	battle.foe.state = "acorralado"
	battle.foe.state_turns = 3
	var out := battle.foe
	var events := battle.turn(LillomonTechniques.REST)
	assert_true(events.filter(func(e: Dictionary) -> bool: return e.type == "switch" and e.who == "foe").is_empty())
	assert_true(battle.foe == out or out.fainted())


func _of(species: String, level: int, temperament: String) -> LillomonMonster:
	var m := LillomonMonster.new(species, level)
	m.temperament = temperament
	return m


func test_an_early_bird_acts_first_on_the_first_turn_and_only_then() -> void:
	var slow := _of("latacol", 30, "madrugador")
	var fast := _of("ciguin", 30, "siestero")
	assert_lt(slow.fighting("speed"), fast.fighting("speed"))
	var battle := LillomonBattle.new([slow], [fast], false, 3)
	var move := _sure_hit(slow)
	var first := battle.turn(move)
	assert_eq(first[0].type, "early", "the turn says who got up early")
	assert_eq(first[0].who, "mine")
	assert_eq(first[1].who, "mine", "and it acts first")
	var second: Array = battle.turn(move).filter(func(e: Dictionary) -> bool: return e.type == "technique" or e.type == "rest")
	assert_eq(second[0].who, "foe", "from the second turn on speed decides again")
	var both := LillomonBattle.new([_of("latacol", 30, "madrugador")], [_of("ciguin", 30, "madrugador")], false, 3)
	assert_eq(both.turn(move)[0].who, "foe", "two early birds go by speed")
	var ruffled := _of("latacol", 30, "madrugador")
	ruffled.state = "despeinado"
	ruffled.state_turns = 3
	assert_eq(LillomonBattle.new([ruffled], [_of("ciguin", 30, "siestero")], false, 3).turn(move)[0].who, "foe", "a ruffled one has no gift")


func test_a_napper_s_first_rest_of_a_fight_gives_health_back() -> void:
	var napper := _of("latacol", 30, "siestero")
	napper.hp = 10
	var battle := LillomonBattle.new([napper], [_of("ciguin", 5, "madrugador")], false, 3)
	var rest: Dictionary = battle.turn(LillomonTechniques.REST).filter(func(e: Dictionary) -> bool: return e.type == "rest" and e.who == "mine")[0]
	assert_eq(rest.napped, int(ceil(napper.max_hp() * LillomonBattle.NAP_HEALS)))
	var again: Dictionary = battle.turn(LillomonTechniques.REST).filter(func(e: Dictionary) -> bool: return e.type == "rest" and e.who == "mine")[0]
	assert_eq(again.napped, 0, "only the first")
	var other := _of("latacol", 30, "madrugador")
	other.hp = 10
	var plain: Dictionary = LillomonBattle.new([other], [_of("ciguin", 5, "madrugador")], false, 3).turn(LillomonTechniques.REST).filter(func(e: Dictionary) -> bool: return e.type == "rest" and e.who == "mine")[0]
	assert_eq(plain.napped, 0)


func test_a_night_owl_left_alone_of_its_team_hits_harder() -> void:
	var owl := _of("cangrillo", 40, "trasnochador")
	var mate := _of("ciguin", 40, "madrugador")
	var battle := LillomonBattle.new([owl, mate], [_of("murallon", 60, "madrugador")], false, 3)
	assert_false(battle.last_awake(owl), "with a teammate standing")
	mate.hp = 0
	assert_true(battle.last_awake(owl))
	assert_false(LillomonBattle.new([owl], [_of("murallon", 60, "madrugador")], false, 3).last_awake(owl), "one that came alone is not left alone")
	assert_false(battle.last_awake(battle.foe))
	for language: String in ["es", "en"]:
		var texts := LillomonTexts.for_language(language)
		for key: String in ["early", "napped", "last_awake"]:
			assert_ne(texts.t(key), key)



func test_a_call_is_made_again_for_the_creature_that_comes_in_for_one_that_fell() -> void:
	var water := LillomonMonster.new("cangrillo", 5)
	var plant := LillomonMonster.new("parlotin", 40)
	var foe := LillomonMonster.new("chispin", 40)
	var battle := LillomonBattle.new([water, plant], [foe], false, 3)
	battle.set_up("normal", true, 3)
	water.hp = 0
	battle.must_switch = true
	battle.called = "nothing it could have called"
	battle.turn(LillomonBattle.SWITCH + "1")
	assert_true(foe.techniques().has(battle.called) or battle.called == LillomonTechniques.REST, "called again: %s" % battle.called)


func _leaders() -> Array:
	var out: Array = []
	for map: String in LillomonMaps.MAPS:
		for who: Dictionary in LillomonMaps.MAPS[map].get("npcs", []):
			if who.has("stamp"):
				out.append(who)
	return out


func test_a_leader_made_harder_is_the_same_on_gentle() -> void:
	var game: GDScript = load("res://main.gd")
	var harder := 0
	for who: Dictionary in _leaders():
		var plain: Dictionary = who.duplicate(true)
		plain.erase("harder")
		harder += int(who.has("harder"))
		for stamps in 10:
			assert_eq(game.challenge_team(who, "chispin", stamps, "easy"), game.challenge_team(plain, "chispin", stamps, "easy"), "%s on gentle with %d" % [who.id, stamps])
	assert_gt(harder, 0, "some leader is made harder")


func test_a_leader_made_harder_brings_more_levels_on_normal_and_tough() -> void:
	var game: GDScript = load("res://main.gd")
	var who := {"id": "somebody", "stamp": "pano", "team": [["vencejin", 19], ["cernillo", 23]],
		"harder": {"normal": {"levels": 2, "ace": 1}, "hard": {"levels": 3}}}
	assert_eq(game.challenge_team(who, "chispin", 3, "easy"), [["vencejin", 18, []], ["planeon", 22, []]])
	assert_eq(game.challenge_team(who, "chispin", 3, "normal"), [["vencejin", 21, []], ["planeon", 26, []]], "two more, and the strongest one more")
	assert_eq(game.challenge_team(who, "chispin", 3, "hard"), [["vencejet", 22, []], ["planeon", 26, []]], "three more, grown into what they are by then")


func test_a_leader_made_harder_can_bring_another_team_and_keeps_the_written_one() -> void:
	var game: GDScript = load("res://main.gd")
	var who := {"id": "somebody", "stamp": "pano", "team": [["vencejin", 9], ["cernillo", 11]],
		"harder": {"team": [["latacol", 9, ["placaje"]], ["cernillo", 11]], "normal": {"levels": 1}}}
	assert_eq(game.challenge_team(who, "chispin", 0, "normal"), [["latacol", 10, ["placaje"]], ["cernillo", 12, []]])
	assert_eq(game.challenge_team(who, "chispin", 0, "hard"), [["vencejin", 9, []], ["cernillo", 11, []]], "only where it is made harder")
	assert_eq(who.team, [["vencejin", 9], ["cernillo", 11]], "the written team is what is fought again")
