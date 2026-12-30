extends GutTest
## The masters: what each teaches and to whom, how a taught technique lives in a creature and in a
## saved game, and that none of it opens the road before its time.

var SAVE := "user://test-dojos-settings-%d.cfg" % OS.get_process_id()


func after_each() -> void:
	LilloSettings.wipe(SAVE)
	LilloSettings.redirect = ""


## A creature that can be taught `t` by a master.
func _pupil(t: String, level := 30) -> LillomonMonster:
	for id: String in LillomonBestiary.SPECIES:
		var m := LillomonMonster.new(id, level)
		if LillomonDojos.can_learn(m, t):
			return m
	return null


func _all_taught() -> Array:
	var out: Array = []
	for style: String in LillomonDojos.STYLES:
		out.append_array(LillomonDojos.STYLES[style].teaches)
	return out


func test_each_master_teaches_a_short_list_that_no_other_does() -> void:
	assert_between(LillomonDojos.STYLES.size(), 3, 4, "three or four masters")
	var seen := {}
	for style: String in LillomonDojos.STYLES:
		var teaches: Array = LillomonDojos.STYLES[style].teaches
		assert_between(teaches.size(), 3, 5, "%s is read at a glance" % style)
		for t: String in teaches:
			assert_true(LillomonTechniques.FAMILIES.has(t), "%s exists" % t)
			assert_false(LillomonTechniques.is_signature(t), "%s is nobody's own technique" % t)
			assert_true(LillomonTechniques.hits(t), "%s hits, so a creature is never left without one" % t)
			assert_false(seen.has(t), "%s is taught in one place" % t)
			seen[t] = true
			assert_eq(LillomonDojos.style_of(t), style)
		assert_gt(teaches.map(LillomonTechniques.element).reduce(func(kinds: Dictionary, e: String) -> Dictionary: return kinds.merged({e: true}), {}).size(), 2, "%s crosses elements" % style)
	assert_eq(LillomonDojos.style_of("chorro"), "", "what nobody teaches has no style")


func test_every_style_has_its_master_on_a_map() -> void:
	var found := {}
	for map: String in LillomonMaps.MAPS:
		for n: Dictionary in LillomonMaps.MAPS[map].npcs:
			if n.has("dojo"):
				assert_false(found.has(n.dojo), "one master a style")
				found[n.dojo] = n.id
				assert_true(n.has("team"), "%s is beaten first" % n.id)
				assert_false(LillomonMaps.trainers().has(n.id), "%s teaches, and asks for no daily rematch" % n.id)
	for style: String in LillomonDojos.STYLES:
		assert_eq(found.get(style, ""), LillomonDojos.STYLES[style].master, style)


func test_a_master_s_own_creatures_show_what_they_teach() -> void:
	for map: String in LillomonMaps.MAPS:
		for n: Dictionary in LillomonMaps.MAPS[map].npcs:
			for member: Array in n.get("team", []):
				var m := LillomonMonster.new(member[0], member[1])
				load("res://main.gd").with_plan(m, member[2] if member.size() > 2 else [])
				if n.has("dojo"):
					assert_eq(LillomonDojos.style_of(m.taught), n.dojo, "%s's %s shows the style" % [n.id, member[0]])
					assert_true(m.techniques().has(m.taught), "and uses it")
					assert_eq(m.techniques().size(), LillomonTechniques.KNOWN)
				else:
					assert_eq(m.taught, "", "%s's %s was taught nothing" % [n.id, member[0]])


func test_no_plan_of_the_gang_or_the_lists_teaches_by_accident() -> void:
	for id: String in LillomonGang.BACK:
		for second: bool in [false, true]:
			for member: Array in LillomonGang.team(id, 50, second):
				assert_eq(load("res://main.gd").with_plan(LillomonMonster.new(member[0], member[1]), member[2]).taught, "", id)
	for k: Dictionary in LillomonJousts.KNIGHTS:
		for member: Array in LillomonJousts.team(k, 50):
			assert_eq(load("res://main.gd").with_plan(LillomonMonster.new(member[0], member[1]), member[2]).taught, "", k.id)


func test_a_plan_can_carry_a_master_s_technique() -> void:
	var m: LillomonMonster = load("res://main.gd").with_plan(LillomonMonster.new("acequion", 50), ["riada", "timbrazo", "guardia"])
	assert_eq(m.techniques(), ["riada", "timbrazo", "guardia"])
	assert_eq(m.taught, "timbrazo")


func test_a_creature_is_not_taught_what_it_learns_by_itself_now_or_later() -> void:
	var crab := LillomonMonster.new("cangrillo", 10)
	assert_eq(LillomonDojos.learns_at(LillomonMonster.new("cangrillo", 5), "rociada"), LillomonDojos.learns_at(crab, "rociada"))
	assert_gt(LillomonDojos.learns_at(crab, "rociada"), 0)
	assert_false(LillomonDojos.can_learn(crab, "rociada"))
	assert_eq(LillomonDojos.learns_at(crab, "timbrazo"), 0)
	assert_true(LillomonDojos.can_learn(crab, "timbrazo"))
	assert_false(LillomonDojos.can_learn(crab, "chorro"), "nobody teaches it")
	assert_false(LillomonDojos.can_learn(crab, "riada"), "nor anybody's own technique")
	var parrot := LillomonMonster.new("parlanchon", 20)
	parrot.temperament = "siestero"
	assert_gt(LillomonDojos.learns_at(parrot, "soplido"), 0)
	for id: String in LillomonBestiary.SPECIES:
		for style: String in LillomonDojos.STYLES:
			var m := LillomonMonster.new(id, 20)
			var free: Array = LillomonDojos.STYLES[style].teaches.filter(func(t: String) -> bool: return LillomonDojos.can_learn(m, t))
			assert_gte(free.size(), 2, "%s has a choice with %s" % [id, style])


func test_teaching_puts_it_in_the_place_picked_and_keeps_the_others() -> void:
	var m := LillomonMonster.new("acequion", 40)
	var before := m.techniques()
	assert_eq(before.size(), 3)
	assert_true(m.teach("timbrazo", 1))
	assert_eq(m.techniques(), [before[0], "timbrazo", before[2]])
	assert_eq(m.taught, "timbrazo")
	assert_true(m.learnt().has("timbrazo"))
	assert_true(m.learnt().has(before[1]), "what it leaves is still known")


func test_one_taught_technique_at_a_time_and_the_new_one_takes_its_place() -> void:
	var m := LillomonMonster.new("acequion", 40)
	m.teach("timbrazo", 1)
	var before := m.techniques()
	assert_eq(LillomonDojos.place_for(m, 0), 1, "the place of the one it had, whichever is asked for")
	assert_true(m.teach("savia", 0))
	assert_eq(m.techniques(), [before[0], "savia", before[2]])
	assert_false(m.learnt().has("timbrazo"), "the first is forgotten")
	assert_false(m.teach("savia", 0), "it is not taught the one it has")


func test_a_taught_one_left_out_by_its_trainer_stays_known_and_a_new_one_takes_any_place() -> void:
	var m := LillomonMonster.new("acequion", 40)
	var own := m.techniques()
	m.teach("timbrazo", 1)
	assert_true(m.choose(own))
	assert_false(m.techniques().has("timbrazo"))
	assert_true(m.learnt().has("timbrazo"), "and can be picked again")
	assert_eq(LillomonDojos.place_for(m, 2), 2)
	assert_true(m.teach("savia", 2))
	assert_eq(m.techniques(), [own[0], own[1], "savia"])


func test_with_a_place_free_nothing_is_left() -> void:
	var m := LillomonMonster.new("chivasco", 1)
	var own := m.techniques()
	assert_eq(own.size(), 2)
	assert_true(m.teach("timbrazo", 0))
	assert_eq(m.techniques(), own + ["timbrazo"])


func test_growing_and_learning_never_drop_it() -> void:
	for id: String in ["cangrillo", "chispin", "parlotin", "liebarro", "lucerna", "yesin", "madejo"]:
		var m := LillomonMonster.new(id, 12)
		var t: String = _all_taught().filter(func(t: String) -> bool: return LillomonDojos.can_learn(m, t))[0]
		assert_true(m.teach(t, 0))
		var most := 0
		while m.level < LillomonMonster.MAX_LEVEL:
			m.gain(m.xp_to_next())
			most += 1
			assert_true(m.techniques().has(t), "%s at %d" % [m.species, m.level])
			assert_eq(m.taught, t)
		assert_gt(most, 40)


func test_left_to_itself_or_trained_it_keeps_the_taught_one_beside_its_hits() -> void:
	for id: String in LillomonBestiary.SPECIES:
		for t: String in _all_taught():
			var m := LillomonMonster.new(id, 45)
			if not LillomonDojos.can_learn(m, t):
				continue
			m.taught = t
			for used: Array in [m.usual(), m.techniques()]:
				assert_true(used.has(t), "%s with %s" % [id, t])
				assert_eq(used.size(), LillomonTechniques.KNOWN)
			m.train()
			assert_true(m.techniques().has(t), "%s trained with %s" % [id, t])
			assert_eq(m.techniques().size(), LillomonTechniques.KNOWN)
			assert_true(m.techniques().any(func(own: String) -> bool: return own != t and LillomonMonster._main_hit(own)), "%s keeps a hit of its own" % id)


func test_the_saved_game_keeps_it_in_one_field_only_when_there_is_one() -> void:
	var m := LillomonMonster.new("acequion", 40)
	assert_false(m.to_dict().has("taught"), "a creature nobody taught is written as it always was")
	m.teach("timbrazo", 2)
	var back := LillomonMonster.from_dict(JSON.parse_string(JSON.stringify(m.to_dict())))
	assert_eq(back.taught, "timbrazo")
	assert_eq(back.techniques(), m.techniques())
	assert_eq(back.to_dict(), m.to_dict())


func test_a_field_that_makes_no_sense_leaves_the_creature_whole() -> void:
	for wrong: Variant in ["riada", "nonsense", 7, null, ["timbrazo"], "rociada"]:
		var d := LillomonMonster.new("acequion", 40).to_dict()
		d["taught"] = wrong
		d["chosen"] = ["chorro", "timbrazo", "guardia"]
		var m := LillomonMonster.from_dict(d)
		assert_eq(m.taught, "", str(wrong))
		assert_eq(m.techniques().size(), 3)
		assert_false(m.learnt().has("riada") and m.species != "acequion")


func test_what_a_master_teaches_opens_no_place_before_its_stage() -> void:
	# A game with every obstacle that yields to a taught technique open from the first step reaches,
	# stamp by stamp, the same Stampkeepers as one that never met a master.
	var opened := 0
	for map: String in LillomonMaps.MAPS:
		for o: Dictionary in LillomonMaps.obstacles(map):
			if o.has("techniques"):
				for t: String in _all_taught():
					assert_false(LillomonField.fits(o, t), "%s yields to a last form's own, not to %s" % [o.id, t])
			elif not o.has("item"):
				opened += int(_all_taught().any(func(t: String) -> bool: return LillomonField.fits(o, t)))
	assert_gt(opened, 10, "there are obstacles they do open")
	var order: Array = load("res://main.gd").STAMPS
	for held in order.size() + 1:
		var places := _places(order.slice(0, held))
		for i in order.size():
			for map: String in LillomonMaps.MAPS:
				for n: Dictionary in LillomonMaps.MAPS[map].npcs:
					if n.get("stamp", "") == order[i] and places.has(map):
						assert_lte(i, held, "with %d stamps nobody stands before the keeper of the %dth" % [held, i + 1])
	for style: String in LillomonDojos.STYLES:
		var after: int = LillomonDojos.STYLES[style].after
		var where := ""
		for map: String in LillomonMaps.MAPS:
			if not LillomonMaps.npc(map, LillomonDojos.STYLES[style].master).is_empty():
				where = map
		var waits_for := ""
		for map: String in LillomonMaps.MAPS:
			for n: Dictionary in LillomonMaps.MAPS[map].npcs:
				if n.has("stamp") and LillomonMaps.npc(where, LillomonDojos.STYLES[style].master).get("needs", []).has(n.id):
					waits_for = n.stamp
		if after > 0:
			assert_true(waits_for == order[after - 1] or not _places(order.slice(0, after - 1)).has(where), "%s is not met before stamp %d" % [style, after])
		assert_true(_places(order.slice(0, after), after >= order.size()).has(where), "%s is met with stamp %d" % [style, after])


## The maps a game with `stamps` walks to from home with every obstacle but a key's open.
func _places(stamps: Array, won := false) -> Dictionary:
	var flags := {"rematch": true}
	if won:
		for map: String in LillomonMaps.MAPS:
			for n: Dictionary in LillomonMaps.MAPS[map].npcs:
				flags["beat_" + str(n.id)] = true
		flags[LillomonSave.LEAGUE_WON] = true
		flags["seen_patio_leones"] = true
	var seen := {LillomonMaps.HOME[0]: true}
	var queue := [LillomonMaps.HOME[0]]
	while not queue.is_empty():
		for exit: Dictionary in LillomonMaps.MAPS[queue.pop_front()].exits:
			if not seen.has(exit.to) and LillomonMaps.exit_open(exit, stamps, flags):
				seen[exit.to] = true
				queue.append(exit.to)
	return seen


func test_a_taught_technique_opens_what_yields_to_its_element_and_asks_the_same_strength() -> void:
	var obstacle: Dictionary = LillomonMaps.obstacles("lagunas")[0]
	assert_true(obstacle.elements.has("rayo"))
	var strong := LillomonMonster.new("acequion", 20)
	assert_eq(LillomonField.openers([strong], obstacle), [])
	strong.teach("timbrazo", 0)
	assert_eq(LillomonField.openers([strong], obstacle).size(), 1)
	var young := LillomonMonster.new("cangrillo", 7)
	young.teach("timbrazo", 0)
	assert_eq(LillomonField.openers([young], obstacle), [], "the strength is still its level's")


func test_two_of_a_kind_are_told_apart_when_only_one_was_taught_what_opens_a_way() -> void:
	var save := LillomonSave.new()
	save.party = [LillomonMonster.new("acequion", 20), LillomonMonster.new("acequion", 20)]
	save.party[0].teach("timbrazo", 0)
	save.flags[LillomonAtlas.SEEN + "lagunas"] = true
	for way: Array in LillomonBackRoom.closed_ways(save):
		if way[0].id == "compuerta_lagunas":
			assert_eq(way[1], [save.party[0]])
			return
	fail_test("the sluice is known and closed")


func test_it_goes_wherever_the_creature_goes() -> void:
	var save := LillomonSave.new()
	save.party = [LillomonMonster.new("liebarro", 20), LillomonMonster.new("cangrillo", 20)]
	var lent: LillomonMonster = save.party[0]
	lent.teach("timbrazo", 0)
	LillomonBackRoom.put_up(save, [lent], "caballitin")
	assert_eq(LillomonBackRoom.kept(save)[0].taught, "timbrazo", "the dealer keeps it as it is")
	LillomonBackRoom.give_back(save)
	assert_true(save.party.any(func(m: LillomonMonster) -> bool: return m.taught == "timbrazo"), "and gives it back so")
	var rows: Array = LillomonTrials.team(save.party, {})
	assert_true(rows.any(func(m: LillomonMonster) -> bool: return m.techniques().has("timbrazo")), "the copies of a trial know it")


func test_the_card_says_who_taught_it() -> void:
	for language: String in ["es", "en"]:
		var texts := LillomonTexts.for_language(language)
		var m := LillomonMonster.new("acequion", 40)
		m.teach("timbrazo", 1)
		var master: String = texts.t("name_" + LillomonDojos.STYLES[LillomonDojos.style_of("timbrazo")].master)
		assert_string_contains(LillomonWidgets.technique_about("timbrazo", m, texts), master)
		assert_false(LillomonWidgets.technique_about("chorro", m, texts).contains(master))
		assert_false(LillomonWidgets.technique_about("timbrazo", LillomonMonster.new("chispin", 41), texts).contains(master), "one that learnt it alone owes nobody")
