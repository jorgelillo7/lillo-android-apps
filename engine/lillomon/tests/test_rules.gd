extends GutTest
## Elements, techniques, creatures and battles.

const Scenes := preload("res://tests/scenes.gd")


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
	assert_eq(LillomonBestiary.STARTERS, ["cangrillo", "lagarroca", "chispin"])
	assert_eq(LillomonBestiary.rival_of("cangrillo"), "chispin")
	assert_eq(LillomonBestiary.rival_of("lagarroca"), "cangrillo")
	assert_eq(LillomonBestiary.rival_of("chispin"), "lagarroca")
	for id in LillomonBestiary.STARTERS:
		assert_eq(LillomonBestiary.grown(id, 40), LillomonBestiary.grown(LillomonBestiary.grown(id, 20), 40), id)
		assert_ne(LillomonBestiary.grown(id, 40), LillomonBestiary.grown(id, 20), "%s has three forms" % id)
	for former in LillomonBestiary.FORMER_STARTERS:
		var rival := LillomonBestiary.rival_of(former)
		assert_ne(LillomonElements.multiplier(LillomonBestiary.species(former).element, LillomonBestiary.species(rival).element),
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
	assert_eq(LillomonTechniques.label("ascua", 0, "es"), "Fogata")
	assert_eq(LillomonTechniques.label("ascua", 1, "es"), "Hoguera")
	assert_eq(LillomonTechniques.label("ascua", 2, "es"), "Incendio")
	assert_eq(LillomonTechniques.label("ascua", 2, "en"), "Wildfire")
	assert_eq(LillomonTechniques.label("guardia", 2, "es"), "Guardia", "a technique that does no damage has no ranks")
	assert_eq(LillomonTechniques.label("riada", 0, "es"), LillomonTechniques.label("riada", 2, "es"), "a signature keeps its name")
	assert_gt(LillomonTechniques.power("ascua", 1), LillomonTechniques.power("ascua", 0))
	assert_gt(LillomonTechniques.cost("ascua", 1), LillomonTechniques.cost("ascua", 0))
	assert_eq(LillomonTechniques.rank(7), 0)
	assert_eq(LillomonTechniques.rank(8), 1)
	assert_eq(LillomonTechniques.rank(26), 2)


## How tall the figure drawn in `region` of the picture at `path` is, in its own pixels.
func _drawn_height(path: String, region := Rect2i()) -> int:
	var image: Image = (load(path) as Texture2D).get_image()
	if region.size != Vector2i.ZERO:
		image = image.get_region(region)
	return image.get_used_rect().size.y


func test_a_pose_is_as_big_as_the_picture_it_replaces_from_the_front_and_from_behind() -> void:
	for id: String in LillomonBestiary.SPECIES:
		for side: String in ["", "back/"]:
			var still := "res://assets/creatures/%s%s.png" % [side, id]
			var poses := "res://assets/creatures/%sposes/%s.png" % [side, id]
			if not ResourceLoader.exists(still) or not ResourceLoader.exists(poses):
				continue
			var tall := float(_drawn_height(still))
			var strip: Texture2D = load(poses)
			var wide := strip.get_width() / 3
			for cell in 3:
				var drawn := _drawn_height(poses, Rect2i(cell * wide, 0, wide, strip.get_height()))
				assert_between(drawn / tall, 0.6, 1.4, "%s%s, pose %d: the creature keeps its size when it attacks or is hurt" % [side, id, cell])


func test_every_creature_has_its_fighting_poses() -> void:
	for id in LillomonBestiary.SPECIES:
		var path := "res://assets/creatures/poses/%s.png" % id
		assert_true(ResourceLoader.exists(path), "%s has its poses" % id)
		var strip: Texture2D = load(path)
		assert_eq(strip.get_width() % 3, 0, "%s: three cells in a row" % id)
		var side: int = (load("res://assets/creatures/%s.png" % id) as Texture2D).get_height()
		var drawn := int(_drawn_height("res://assets/creatures/%s.png" % id, Rect2i(0, 0, side, side)))
		assert_between(strip.get_height(), mini(side, drawn) / 2, side + 8, "%s: as tall as its picture, about" % id)
		if LillomonBestiary.towers(id) and not LillomonBestiary.legendary(id):
			assert_has([64, 96], side, "%s: an Old One is drawn on either grid" % id)
		else:
			assert_eq(side, 96 if LillomonBestiary.legendary(id) else 64, "%s: a legendary is drawn on a larger grid, at everybody's pixel" % id)


func test_a_creature_drawn_above_the_foot_of_its_frame_stands_on_the_ground_in_a_fight() -> void:
	for id in LillomonBestiary.SPECIES:
		for folder in ["", "back/"]:
			var path := "res://assets/creatures/%s%s.png" % [folder, id]
			if not ResourceLoader.exists(path):
				continue
			var picture: Texture2D = load(path)
			var feet: int = picture.get_image().get_used_rect().end.y
			var stood := LillomonWidgets.grounded(path)
			assert_eq(stood.get_size(), picture.get_size(), "%s keeps its size" % path)
			if feet == picture.get_height():
				assert_same(stood, picture, "%s already stands on the foot of its frame" % path)
			else:
				assert_eq((stood as AtlasTexture).region.end.y, float(feet), "%s is cut at its feet" % path)
				assert_eq((stood as AtlasTexture).margin.position.y, float(picture.get_height() - feet), "%s is moved down to the foot" % path)
	var raised: Texture2D = load("res://assets/creatures/back/cardillo.png")
	assert_lt(raised.get_image().get_used_rect().end.y, raised.get_height(), "the case this guards is still drawn")


func test_every_creature_is_whole() -> void:
	for id in LillomonBestiary.SPECIES:
		var d: Dictionary = LillomonBestiary.SPECIES[id]
		assert_true(LillomonElements.BEATS.has(d.element), id)
		assert_true(d.catch == 0.0 or (d.catch >= 0.05 and d.catch <= 1.0), "%s joins never, or with a chance worth an offer" % id)
		assert_true(ResourceLoader.exists("res://assets/creatures/%s.png" % id), "%s has a picture" % id)
		for t in d.techniques:
			assert_true(LillomonTechniques.FAMILIES.has(t[0]), "%s knows %s" % [id, t[0]])
		assert_gt(LillomonMonster.new(id, 1).techniques().size(), 0, "%s can fight at level 1" % id)
		assert_lte(LillomonMonster.new(id, 50).techniques().size(), LillomonTechniques.KNOWN)
		for next in LillomonBestiary.nexts(id):
			assert_true(LillomonBestiary.SPECIES.has(next), id)
		if d.evolves != "":
			assert_true(LillomonBestiary.SPECIES.has(d.evolves), id)
			assert_gt(d.at, 1)
	assert_eq(LillomonBestiary.STARTERS.size(), 3)


func test_the_rival_takes_the_starter_that_beats_yours() -> void:
	for id in LillomonBestiary.STARTERS:
		var rival := LillomonBestiary.rival_of(id)
		assert_ne(rival, id)
		assert_eq(LillomonElements.multiplier(LillomonBestiary.species(rival).element, LillomonBestiary.species(id).element),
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
	assert_eq(LillomonMonster.new("chivasco", 10).techniques().size(), LillomonTechniques.KNOWN)


func test_a_technique_spends_aliento_and_rest_gives_it_back() -> void:
	var mine := LillomonMonster.new("cangrillo", 5)
	var foe := LillomonMonster.new("cardillo", 5)
	var battle := LillomonBattle.new(mine, foe, false, 7)
	var before := mine.aliento
	battle.turn("chorro")
	assert_eq(mine.aliento, before - LillomonTechniques.cost("chorro", 0) + LillomonTechniques.BREATH)
	mine.aliento = 0
	assert_false(LillomonBattle.can_use(mine, "chorro"))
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
	for starter in LillomonBestiary.STARTERS:
		for s in range(1, 41):
			var tempers := LillomonElements.TEMPERAMENTS.keys()
			var mine := LillomonMonster.new(starter, 5)
			var rival := LillomonMonster.new(LillomonBestiary.rival_of(starter), 5 - LillomonBattle.RIVAL_HANDICAP)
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
	assert_between(float(missed) / hits, 0.08, 0.25, "Cantazo lands 85 times in 100")
	assert_between(float(crits) / hits, 0.03, 0.15)


func test_a_technique_can_leave_a_state_that_wears_off() -> void:
	for s in range(1, 200):
		var mine := LillomonMonster.new("hornazo", 30)
		mine.choose(["embestida", "ascua", "amago"])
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
	fail_test("the top fire hit never burnt in 200 fights")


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
		var stunner := LillomonMonster.new("campanaria", 40)
		assert_true(stunner.choose(["calambre", stunner.learnt()[0]] if stunner.learnt()[0] != "calambre" else ["calambre"]))
		var battle := _fight(stunner, LillomonMonster.new("hornazo", 40), false, s)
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


func test_a_kind_that_ate_and_left_trusts_the_next_offer_more_and_a_figure_of_none_never_joins() -> void:
	var wild := LillomonMonster.new("liebarro", 3)
	var plain := LillomonBattle.catch_chance(wild)
	assert_almost_eq(LillomonBattle.catch_chance(wild, LillomonItems.PIPAS, false, 1), minf(plain + LillomonBattle.FED_PULL, 0.95), 0.0001)
	assert_eq(LillomonBattle.catch_chance(wild, LillomonItems.PIPAS, false, 40), 0.95, "never a certainty")
	var bag := {"pipas": 60}
	var refusals := 0
	for attempt in 60:
		var battle := _fight(LillomonMonster.new("cardillo", 12), LillomonMonster.new("liebarro", 3), true, attempt, bag)
		assert_false(battle.refused)
		_beat(battle)
		battle.turn(LillomonBattle.ITEM + "pipas")
		assert_eq(battle.refused, battle.caught == null, "a fight knows whether its treat was eaten for nothing")
		refusals += int(battle.refused)
	assert_gt(refusals, 0)
	var save := LillomonSave.new()
	assert_eq(save.fed("liebarro"), 0, "a game saved before knows of none")
	save.feed("liebarro")
	save.feed("liebarro")
	assert_eq([save.fed("liebarro"), save.fed("chivasco")], [2, 0], "kept by kind")
	assert_eq(LillomonBattle.odds_for(0.0, LillomonItems.PALOMITAS, true, 9), 0.0, "no treat, win or memory moves a figure of none")
	assert_gt(LillomonBattle.odds_for(0.01, LillomonItems.PIPAS, false, 0), 0.0)


func test_a_beaten_creature_with_no_treat_to_offer_is_told_so() -> void:
	var empty := _fight(LillomonMonster.new("cardillo", 12), LillomonMonster.new("liebarro", 3), true, 5, {"bocata": 2})
	var told := false
	for turn in 60:
		if empty.over():
			break
		for e: Dictionary in empty.turn(LillomonBattle.best_choice(empty.mine, empty.foe)):
			told = told or e.type == "untreated"
	assert_true(empty.won() and told)
	for language: String in ["es", "en"]:
		for key: String in ["offer_fed", "offer_clean", "offer_fallen", "offer_nothing"]:
			assert_ne(LillomonTexts.for_language(language).t(key), key)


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


func test_a_wedge_of_tortilla_heals_more_than_a_bocata_clears_what_ails_and_is_sold_in_san_fernando() -> void:
	var mine := LillomonMonster.new("cardillo", 9)
	assert_false(LillomonItems.use(LillomonItems.TORTILLA, mine), "nothing to mend, nothing spent")
	mine.hp = 1
	mine.state = "quemado"
	mine.state_turns = 3
	assert_true(LillomonItems.use(LillomonItems.TORTILLA, mine))
	assert_eq(mine.hp, mine.max_hp(), "a small creature is whole again")
	assert_eq(mine.state, "")
	assert_gt(int(LillomonItems.HEALS.tortilla), 2 * int(LillomonItems.HEALS.bocata))
	mine.hp = 0
	assert_false(LillomonItems.use(LillomonItems.TORTILLA, mine), "it does not raise the fallen")
	assert_true(LillomonMaps.npc("realsitio", "tendero_realsitio").shop.has(LillomonItems.TORTILLA))
	assert_gt(LillomonItems.PRICES.tortilla, 2 * LillomonItems.PRICES.bocata, "dearer than two bocatas")
	var save := LillomonSave.new()
	save.keep(mine)
	save.give({LillomonItems.TORTILLA: 2})
	assert_eq(LillomonSave.from_dict(save.to_dict()).bag.get("tortilla", 0), 2, "and a saved game keeps it")
	for item: String in LillomonItems.ORDER:
		assert_not_null(LillomonWidgets.object(item, 32.0).texture, "%s has a picture" % item)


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


func test_food_heals_a_fixed_amount_whatever_the_size_of_the_creature() -> void:
	for item: String in [LillomonItems.BOCATA, LillomonItems.TORTILLA]:
		var heals := int(LillomonItems.HEALS[item])
		for level: int in [12, 50]:
			var big := LillomonMonster.new("murallon", level)
			assert_gt(big.max_hp(), heals + 1)
			big.hp = 1
			assert_true(LillomonItems.use(item, big))
			assert_eq(big.hp, 1 + heals, "%s at level %d" % [item, level])
		var small := LillomonMonster.new("ciguin", 3)
		small.hp = small.max_hp() - 1
		assert_true(LillomonItems.use(item, small))
		assert_eq(small.hp, small.max_hp(), "never over the top")
	var little := LillomonMonster.new("ciguin", 3)
	assert_lt(little.max_hp(), int(LillomonItems.HEALS.bocata))
	little.hp = 1
	LillomonItems.use(LillomonItems.BOCATA, little)
	assert_eq(little.hp, 1 + ceili(little.max_hp() / 2.0), "a bocata gives a small creature half its health, as it always did")
	for item: String in [LillomonItems.BOCATA, LillomonItems.TORTILLA]:
		for language in ["es", "en"]:
			var texts := LillomonTexts.new()
			texts.language = language
			assert_string_contains(texts.t("item_about_" + item), "%d", "its card says how much")
	var fed := LillomonMonster.new("murallon", 50)
	fed.hp = 1
	var battle := _fight(LillomonMonster.new("ciguin", 5), fed)
	battle.set_up("hard", true)
	battle._foe_acts(LillomonBattle.FOE_ITEM, [])
	assert_eq(fed.hp, 1 + int(LillomonItems.HEALS.bocata), "a leader's bocata is the same bocata")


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
		for id in LillomonBestiary.SPECIES:
			assert_ne(texts.t("page_" + id), "page_" + id, "%s in %s" % [id, language])


func test_healing_the_team_heals_the_box_too() -> void:
	var save := LillomonSave.new()
	save.party = [LillomonMonster.new("ciguin", 5)]
	save.box = [LillomonMonster.new("liebarro", 3)]
	for m: LillomonMonster in save.party + save.box:
		m.hp = 0
		m.aliento = 0
	save.rest("casco", Vector2i(1, 1))
	for m: LillomonMonster in save.party + save.box:
		assert_eq(m.hp, m.max_hp(), m.species)
		assert_eq(m.aliento, m.max_aliento(), m.species)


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
	mine.choose(["embestida", "ascua", "amago"])
	mine.opened = true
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
	assert_eq(LillomonBattle.best_rank(LillomonMonster.new("chivasco", 7), "ascua"), 0, "a rank opens with the level")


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
	var mine := LillomonMonster.new("cardillo", 9)
	mine.aliento = 0
	var battle := _fight(mine, LillomonMonster.new("liebarro", 2))
	battle.turn(LillomonTechniques.REST)
	assert_eq(mine.aliento, int(ceil(mine.max_aliento() * 0.5)) + LillomonTechniques.BREATH)
	battle.finish()
	assert_eq(mine.aliento, mine.max_aliento(), "a fight over, its breath is back")


func test_the_party_shares_the_reward_by_who_fought_and_by_the_level_gap() -> void:
	var out := LillomonMonster.new("ciguin", 9)
	var bench := LillomonMonster.new("liebarro", 9)
	var third := LillomonMonster.new("cardillo", 9)
	var down := LillomonMonster.new("chispin", 3)
	down.hp = 0
	var battle := _fight([out, bench, third, down], LillomonMonster.new("lagarroca", 9))
	var whole := LillomonBattle.reward(battle.foe)
	for difficulty: String in LillomonBattle.DIFFICULTY:
		battle.set_up(difficulty)
		assert_eq(battle.rewards(), [[out, whole], [bench, whole / 2], [third, whole / 2]], "whoever watches earns half, however many watch and whatever the difficulty (%s); one down before the fight earns nothing" % difficulty)
	battle.set_up("normal")
	battle.turn(LillomonBattle.SWITCH + "1")
	assert_eq(battle.rewards()[1], [bench, whole], "one that came out earns it all")
	bench.hp = 0
	assert_eq(battle.rewards()[1], [bench, whole / 2], "and half if it fell in the fight")
	var level := bench.level
	bench.gain(bench.xp_to_next() + 1)
	assert_eq(bench.level, level + 1, "a fallen creature still rises a level")
	assert_true(bench.fainted(), "and does not stand up for it")
	bench.hp = bench.max_hp()
	assert_eq(LillomonBattle.gap(9, 9), 1.0)
	assert_gt(LillomonBattle.gap(12, 9), 1.0, "a foe above teaches more")
	assert_eq(LillomonBattle.gap(8, 9), 1.0, "one level below still teaches it all: wild ones are always a level under the best")
	assert_lt(LillomonBattle.gap(6, 9), 1.0, "and one further below, less")
	assert_eq(LillomonBattle.gap(40, 5), LillomonBattle.GAP_MOST)
	assert_eq(LillomonBattle.gap(2, 40), LillomonBattle.GAP_LEAST)
	var high := LillomonMonster.new("ciguin", 12)
	var low := LillomonMonster.new("liebarro", 6)
	var uneven := _fight([high, low], LillomonMonster.new("lagarroca", 9))
	uneven.turn(LillomonBattle.SWITCH + "1")
	var shares := uneven.rewards()
	assert_lt(shares[0][1], whole)
	assert_gt(shares[1][1], whole, "the one behind catches up")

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
	assert_eq(texts.saying("tere_go", 5), texts.lines("tere_go"), "someone with one saying repeats it")
	for language in ["es", "en"]:
		texts.language = language
		for map in LillomonMaps.MAPS:
			for npc in LillomonMaps.MAPS[map].npcs:
				var name: String = npc.get("name", npc.id)
				var says: String = "vet" if npc.get("vet", false) else ("shop" if npc.has("shop") else npc.get("says", npc.id))
				assert_true(texts.t("name_" + name) != "name_" + name, "%s has a name" % npc.id)
				assert_true(npc.id == "tere" or not texts.lines(says).is_empty(), "%s has something to say" % npc.id)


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
		var whole := LillomonBattle.reward(wild) * LillomonBattle.gap(wild.level, mine.level)
		assert_eq(battle.rewards(), [[mine, int(whole * (LillomonBattle.CAUGHT_SHARE if battle.caught != null else 1.0))]])


func test_a_dummy_wins_a_wild_creature_over_at_once_at_level_1_and_teaches_nothing() -> void:
	for s in range(1, 20):
		var mine := LillomonMonster.new("ciguin", 12)
		var wild := LillomonMonster.new("liebarro", 9)
		wild.temperament = "trasnochador"
		var battle := LillomonBattle.new(mine, wild, true, s, {LillomonItems.CHUPETE: 2})
		assert_true(battle.can_collect(), "a dummy can be given as the fight begins")
		var events := battle.turn(LillomonBattle.ITEM + LillomonItems.CHUPETE)
		assert_eq(events, [{"type": "capture", "caught": true, "item": LillomonItems.CHUPETE}], "it takes it at once, and nobody else acts")
		assert_true(battle.over() and battle.won(), "the fight is won")
		assert_eq(battle.caught.species, "liebarro")
		assert_eq(battle.caught.level, 1, "it comes at level 1")
		assert_eq(battle.caught.temperament, "trasnochador", "with its own temperament")
		assert_eq(battle.caught.hp, battle.caught.max_hp(), "and whole")
		assert_eq(battle.bag[LillomonItems.CHUPETE], 1, "one dummy is spent")
		assert_eq(battle.rewards(), [], "a capture without a fight teaches nothing")
		assert_eq(mine.hp, mine.max_hp(), "the wild creature did not strike")


func test_a_dummy_is_not_for_the_rare_one_a_trainer_s_or_a_beaten_one() -> void:
	var rare := LillomonBattle.new(LillomonMonster.new("ciguin", 12), LillomonMonster.new("chivasco", 4), true, 1, {LillomonItems.CHUPETE: 1})
	rare.rare = true
	assert_false(rare.can_collect(), "the map's rare creature does not take it")
	assert_eq(rare.turn(LillomonBattle.ITEM + LillomonItems.CHUPETE), [])
	assert_eq(rare.bag[LillomonItems.CHUPETE], 1, "and nothing is spent")
	var duel := _fight(LillomonMonster.new("cardillo", 12), LillomonMonster.new("chivasco", 3), false, 5, {LillomonItems.CHUPETE: 1})
	assert_false(duel.can_collect(), "a trainer's creature does not take it")
	assert_eq(duel.turn(LillomonBattle.ITEM + LillomonItems.CHUPETE), [])
	var beaten := _fight(LillomonMonster.new("cardillo", 12), LillomonMonster.new("liebarro", 3), true, 5,
		{LillomonItems.CHUPETE: 1, LillomonItems.PIPAS: 1})
	_beat(beaten)
	assert_not_null(beaten.yielded)
	assert_false(beaten.can_collect(), "a beaten one waits for a treat, not a dummy")
	var none := LillomonBattle.new(LillomonMonster.new("ciguin", 12), LillomonMonster.new("liebarro", 4), true, 1, {})
	assert_false(none.can_collect(), "without a dummy there is nothing to give")
	assert_false(LillomonItems.is_treat(LillomonItems.CHUPETE), "it is no treat")
	assert_true(LillomonItems.for_wild(LillomonItems.CHUPETE), "but only for a wild creature")
	assert_gt(LillomonItems.PRICES[LillomonItems.CHUPETE], 4 * LillomonItems.PRICES[LillomonItems.PALOMITAS], "and dear")
	for shop: Array in [["casco", "tendero_casco"], ["realsitio", "tendero_realsitio"]]:
		assert_true(LillomonMaps.npc(shop[0], shop[1]).shop.has(LillomonItems.CHUPETE), "%s sells it" % shop[1])
	var grass := Vector2i(15, 9)
	for pick in [0.1, 0.5, 0.9]:
		assert_true(LillomonMaps.encounter("granja", grass, 0.0, pick, 12, 99, 0.01).rare, "the map's rare one is told as rare")
		assert_false(LillomonMaps.encounter("granja", grass, 0.0, pick, 12, 99, 0.5).rare, "the others are not")


func test_the_towns_have_people_and_whoever_only_talks_has_more_than_one_thing_to_say() -> void:
	var texts := LillomonTexts.new()
	for map: String in ["puerto", "casco", "valleaguado", "estacion", "realsitio"]:
		var talkers := 0
		for npc: Dictionary in LillomonMaps.MAPS[map].npcs:
			if not (npc.has("team") or npc.has("shop") or npc.get("vet", false)):
				talkers += 1
		assert_gte(talkers, 4, "%s has people to talk to" % map)
	for language: String in ["es", "en"]:
		texts.language = language
		for map: String in LillomonMaps.MAPS:
			for npc: Dictionary in LillomonMaps.MAPS[map].npcs:
				# Tere speaks by the story's stage, and the bridge's guard jokes that two lines are all he has.
				if npc.has("team") or npc.has("shop") or npc.get("vet", false) or ["tere", "guardia_puente"].has(npc.id):
					continue
				var says: String = npc.get("says", npc.id)
				assert_ne(texts.saying(says, 1), texts.saying(says, 0), "%s says something else the second time" % npc.id)
		for map: String in LillomonMaps.MAPS:
			for npc: Dictionary in LillomonMaps.MAPS[map].npcs:
				if npc.has("team") and npc.id != "hilaria":
					assert_ne(texts.saying(npc.id + "_after", 1), texts.saying(npc.id + "_after", 0), "%s, beaten, has more than one thing to say" % npc.id)


func test_one_line_caught_early_grows_before_the_first_stamp() -> void:
	assert_true(LillomonMaps.MAPS.humedal.wild.has("ciguin"), "it is caught on the first route")
	assert_eq(LillomonBestiary.grown("ciguin", 9), "ciguin")
	assert_eq(LillomonBestiary.grown("ciguin", 10), "cigona")
	var mine := LillomonMonster.new("ciguin", 9)
	mine.gain(mine.xp_to_next())
	assert_eq(mine.species, "cigona", "one level on, it has grown")
	var early := 0
	for id: String in LillomonBestiary.SPECIES:
		if LillomonBestiary.SPECIES[id].evolves != "" and LillomonBestiary.SPECIES[id].at <= LillomonMaps.LEADER_BASE:
			early += 1
	assert_eq(early, 1, "the rest grow after the first stamp")
	var hilaria: Dictionary = LillomonMaps.npc("realsitio", "hilaria")
	for member: Array in LillomonMaps.leader_team(hilaria.team, 0, LillomonBattle.DIFFICULTY.hard.get("leader", 0)):
		assert_ne(LillomonBestiary.base_of(member[0]), "ciguin", "her team is not made stronger by it")


func test_a_fight_takes_the_tune_of_who_is_fought_and_falls_back_while_one_is_not_composed() -> void:
	const Game := preload("res://main.gd")
	assert_eq(Game.fight_tune(true, false), "combate")
	assert_eq(Game.fight_tune(false, false), "rival")
	var hers: String = Game.fight_tune(false, true)
	assert_true(LillomonSound.has_tune(hers), "the leader's fight always has a tune")
	assert_eq(hers, "lider" if LillomonSound.has_tune("lider") else "rival")
	assert_eq(LillomonSound.first_tune(["not_composed", "campo"]), "campo")
	assert_eq(LillomonSound.first_tune(["not_composed"]), "", "and none at all is silence, not an error")
	for map: String in LillomonMaps.MAPS:
		assert_true(LillomonMaps.MAPS[map].has("tune") and LillomonMaps.MAPS[map].has("scene"), "%s has its tune and the picture behind its fights" % map)
		assert_true(LillomonSound.has_tune(LillomonMaps.tune(map)), "the tune of %s exists" % map)
		assert_true(ResourceLoader.exists("res://assets/battle/%s.png" % Game.fight_scene(map, false)), map)
	assert_eq(Game.fight_scene("realsitio", true), "telar", "the leader is fought in her hall")


func test_every_special_fight_has_a_picture_of_its_place_behind_it() -> void:
	const Game := preload("res://main.gd")
	var roofed := func(map: String) -> bool:
		return str(LillomonMaps.MAPS[map].rows[0]).replace("N", "").replace("Z", "") == ""
	var seen := 0
	for map: String in LillomonMaps.MAPS:
		for who: Dictionary in LillomonMaps.MAPS[map].npcs:
			if not who.has("team"):
				continue
			var special: bool = who.has("stamp") or who.get("grade", false) or who.get("boss", false) or who.has("stage")
			var scene: String = Game.hall_of(who, map) if special else Game.fight_scene(map, false)
			assert_true(ResourceLoader.exists("res://assets/battle/%s.png" % scene), "%s fights before a picture that exists" % who.id)
			if roofed.call(map) and not Scenes.COURTYARDS.has(map):
				assert_false(Scenes.OPEN_AIR.has(scene), "%s fights under a roof, not before %s" % [who.id, scene])
			elif special and not roofed.call(map) and not who.has("stamp"):
				assert_true(Scenes.OPEN_AIR.has(scene), "%s fights in the open, not before %s" % [who.id, scene])
			seen += 1
	assert_gt(seen, 100)
	assert_eq(Game.hall_of(Game.BIG_MATCH, Game.BIG_MATCH_COURT[0]), "pista", "the Big Match is played on a court")
	assert_true(Scenes.OPEN_AIR.has("pista") and ResourceLoader.exists("res://assets/battle/pista.png"))
	for map: String in Scenes.COURTYARDS:
		assert_true(roofed.call(map), "%s is listed because it has a roof" % map)
	assert_true(ResourceLoader.exists("res://assets/battle/telar.png"))


func test_a_stat_that_can_go_no_further_says_so() -> void:
	var mine := LillomonMonster.new("ciguin", 6)
	var foe := LillomonMonster.new("lagarroca", 6)
	var battle := LillomonBattle.new(mine, foe, false, 5)
	var mine_moved := func(events: Array, type: String) -> Array:
		return events.filter(func(e: Dictionary) -> bool: return e.type == type and e.who == "mine" and e.stat == "attack")
	for use in 3:
		mine.hp = mine.max_hp()
		mine.aliento = mine.max_aliento()
		var before := mine.fighting("attack")
		var raised: Array = mine_moved.call(battle.turn("brio"), "stage")
		assert_eq(raised.size(), 1, "Rally number %d still raises the attack" % (use + 1))
		assert_eq(raised[0].by, 2)
		assert_eq(raised[0].limit, use == 2, "only the third takes it as far as it goes")
		assert_gt(mine.fighting("attack"), before)
	mine.hp = mine.max_hp()
	mine.aliento = mine.max_aliento()
	assert_eq(mine_moved.call(battle.turn("brio"), "maxed").size(), 1, "a fourth says it can rise no further")


func test_each_stage_moves_a_stat_less_than_the_one_before() -> void:
	assert_eq(LillomonMonster.STAGE_STEPS.size(), LillomonMonster.STAGES)
	var up := [1.0, 1.4, 1.8, 2.1, 2.4, 2.6, 2.8]
	for n in up.size():
		assert_almost_eq(LillomonMonster.stage_factor(n), up[n], 0.001)
	for n in range(1, 7):
		assert_almost_eq(LillomonMonster.stage_factor(-n) * LillomonMonster.stage_factor(n), 1.0, 0.001, "lowering mirrors raising")
	var m := LillomonMonster.new("cangrillo", 5)
	for use in LillomonMonster.STAGES:
		assert_eq(m.shift("defence", 1), 1, "an ordinary raise works six times")
	assert_eq(m.shift("defence", 1), 0)
	m.stages["attack"] = 5
	assert_eq(m.shift("attack", 2), 1, "a big raise one short of the top moves what is left")


func test_fights_last_about_four_turns_at_every_level() -> void:
	for level in [5, 12, 30, 45]:
		var turns := 0
		var fights := 0
		for s in range(1, 41):
			var a := LillomonMonster.new(LillomonBestiary.grown("ciguin", level), level)
			var b := LillomonMonster.new(LillomonBestiary.grown("cangrillo", level), level)
			var battle := LillomonBattle.new(a, b, false, s)
			while not battle.over() and turns < 4000:
				battle.turn(LillomonBattle.best_choice(a, b))
				turns += 1
			fights += 1
		assert_between(float(turns) / fights, 3.0, 8.0, "level %d" % level)


func test_a_line_is_known_by_its_first_form_and_grows_with_level() -> void:
	assert_eq(LillomonBestiary.base_of("campanaria"), "ciguin")
	assert_eq(LillomonBestiary.base_of("liebarro"), "liebarro")
	var first: int = LillomonBestiary.species("chivasco").at
	assert_eq(LillomonBestiary.grown("chivasco", first - 1), "chivasco")
	assert_eq(LillomonBestiary.grown("chivasco", first), "cabrasa")
	var levels := {}
	for id in LillomonBestiary.SPECIES:
		if LillomonBestiary.SPECIES[id].at > 0:
			levels[LillomonBestiary.SPECIES[id].at] = true
	assert_gt(levels.size(), 4, "lines do not all grow at the same levels")
	assert_eq(LillomonBestiary.grown("chivasco", 40), "hornazo")


func test_the_goal_follows_the_story() -> void:
	var save := LillomonSave.new()
	assert_eq(save.goal()[0], "goal_tere")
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
	assert_eq(save.goal()[0], "goal_mejorada", "the first stamp sends down the river")
	save.flags[LillomonAtlas.SEEN + "mejorada"] = true
	assert_eq(save.goal()[0], "goal_stamp2", "once in Mejorada, its stamp")
	save.stamps = ["pano", "chatarra"]
	assert_eq(save.goal()[0], "goal_torrejon", "the second sends over the iron bridge")
	save.flags[LillomonAtlas.SEEN + "torrejon"] = true
	assert_eq(save.goal()[0], "goal_stamp3")
	save.stamps = ["pano", "chatarra", "maqueta"]
	assert_eq(save.goal()[0], "goal_paracuellos", "the third sends north, up to the cliff")
	save.flags[LillomonAtlas.SEEN + "paracuellos"] = true
	assert_eq(save.goal()[0], "goal_cantil")
	save.stamps.append("cantil")
	assert_eq(save.goal()[0], "goal_viveros", "the fourth sends down the cliff to the bridge")
	save.flags[LillomonAtlas.SEEN + "alcala"] = true
	assert_eq(save.goal()[0], "goal_claustro", "whoever rode to Alcalá another way is not sent back to the bridge")
	save.flags.erase(LillomonAtlas.SEEN + "alcala")
	save.flags[LillomonAtlas.SEEN + "berrocales"] = true
	assert_eq(save.goal()[0], "goal_alcala", "home again, the bike lane to Alcalá is next")
	save.flags[LillomonAtlas.SEEN + "alcala"] = true
	assert_eq(save.goal()[0], "goal_claustro")
	save.stamps.append("claustro")
	assert_eq(save.goal()[0], "goal_galerias", "the fifth sends down with the lantern")
	save.flags[LillomonAtlas.SEEN + "galerias"] = true
	assert_eq(save.goal()[0], "goal_santos", "past the galleries, the hills and the village on top")
	save.flags[LillomonAtlas.SEEN + "lossantos"] = true
	assert_eq(save.goal()[0], "goal_yeso")
	save.stamps.append("yeso")
	assert_eq(save.goal()[0], "goal_meco", "the sixth sends over the bridge to Meco")
	save.flags[LillomonAtlas.SEEN + "meco"] = true
	assert_eq(save.goal()[0], "goal_hogaza")
	save.stamps.append("hogaza")
	assert_eq(save.goal()[0], "goal_rivas", "the seventh brings a boat, and the river goes down to Rivas")
	save.flags[LillomonAtlas.SEEN + "rivas"] = true
	assert_eq(save.goal()[0], "goal_carrizo")
	save.stamps.append("carrizo")
	assert_eq(save.goal()[0], "goal_vallecas", "the eighth brings the shears, and the brush west of the cliffs is cut")
	save.flags[LillomonAtlas.SEEN + "villa"] = true
	assert_eq(save.goal()[0], "goal_barrio")
	save.stamps.append("barrio")
	assert_eq(save.goal()[0], "goal_feria", "the ninth brings the wristband, and the fair by the lake lets its holder in")
	save.flags[LillomonAtlas.SEEN + "lago"] = true
	assert_eq(save.goal()[0], "goal_noria")
	save.flags["beat_sereno"] = true
	assert_eq(save.goal()[0], "goal_sol", "past the watchman the cable car goes down")
	save.flags[LillomonAtlas.SEEN + "sol"] = true
	assert_eq(save.goal()[0], "goal_etapa")
	save.flags[LillomonSave.LEAGUE_WON] = true
	assert_eq(save.goal()[0], "goal_casa_luisin", "with the Last Stage won, Luisín waits at home")
	save.flags[LillomonSave.CHAMPION_BEATEN] = true
	assert_eq(save.goal()[0], "goal_casa_luisin", "a win at his home before the Last Stage does not close it")
	save.flags[LillomonSave.OLD_ONES_BEATEN] = true
	assert_eq(save.goal()[0], "goal_chupete", "after the six he keeps there, the one errand left in Meco is said")
	save.flags[LillomonSave.DUMMY_FOUND] = true
	assert_eq(save.goal()[0], "goal_chupete", "until the dummy is handed back")
	save.flags[LillomonSave.DUMMY_JOINED] = true
	assert_eq(save.goal()[0], "goal_pachanga", "then the friends on the beach")
	save.flags[LillomonPachanga.FINISHED] = 1
	assert_eq(save.goal()[0], "goal_done", "and then the Way is complete")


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
		assert_eq(m.gain(m.xp_to_next()).evolved_to, "parlanchon", "whatever its temperament, the middle form comes first")
		assert_eq(m.level, 16)
		while m.level < 31:
			assert_eq(m.gain(m.xp_to_next()).evolved_to, "", "and stays until level 32")
		var grown := m.gain(m.xp_to_next())
		assert_eq(grown.evolved_to, forms[temper], temper)
		assert_eq(LillomonBestiary.base_of(forms[temper]), "parlotin")
		assert_eq(m.techniques().size(), LillomonTechniques.KNOWN)
	assert_eq(LillomonBestiary.nexts("parlotin"), ["parlanchon"])
	assert_eq(LillomonBestiary.nexts("parlanchon").size(), 3)
	var order: Array = LillomonBestiary.SPECIES.keys()
	assert_eq(order.find("parlanchon"), order.find("parlotin") + 1, "listed right after the mascot")
	var small: Dictionary = LillomonBestiary.SPECIES.parlotin
	var middle: Dictionary = LillomonBestiary.SPECIES.parlanchon
	assert_eq([middle.element, middle.don, middle.catch, middle.name], ["planta", "caracter", small.catch, "Parlanchón"])
	for form: String in forms.values():
		var sum := func(d: Dictionary) -> int: return d.hp + d.attack + d.defence + d.speed
		assert_gt(sum.call(middle), sum.call(small), "stronger than the mascot")
		assert_lt(sum.call(middle), sum.call(LillomonBestiary.SPECIES[form]), "and weaker than %s" % form)
	assert_eq(LillomonBestiary.grown("parlotin", 20), "parlanchon")
	assert_eq(LillomonBestiary.grown("parlotin", 40), "parlanchon", "its last form waits for a temperament")
	assert_eq(LillomonBestiary.SPECIES.verbenal.name, "Chulapal", "the night owl's form keeps its id and takes a new name")
	assert_eq(LillomonBestiary.SPECIES.size(), 147)


func test_a_mascot_saved_before_its_middle_form_existed_still_loads_and_grows() -> void:
	var late := LillomonMonster.from_dict({"species": "parlotin", "level": 15, "xp": 0, "temperament": "siestero"})
	late.level = 20
	var stored := late.to_dict()
	var loaded := LillomonMonster.from_dict(stored)
	assert_eq([loaded.species, loaded.level], ["parlotin", 20], "a Parlotín past 16 loads as it was")
	assert_eq(loaded.gain(loaded.xp_to_next()).evolved_to, "parlanchon", "and grows at its next level")
	assert_eq(loaded.level, 21)
	var grown := LillomonMonster.from_dict({"species": "pregonal", "level": 18, "xp": 0, "temperament": "madrugador"})
	assert_eq([grown.species, grown.level], ["pregonal", 18], "a form grown at 16 under the old rule stays grown")
	assert_eq(grown.gain(grown.xp_to_next()).evolved_to, "")
	assert_eq(grown.species, "pregonal")
	var save := LillomonSave.from_dict({"version": 5, "party": [stored, grown.to_dict()], "caught": ["parlotin", "pregonal"]})
	assert_eq(save.party.map(func(m: LillomonMonster) -> String: return m.species), ["parlotin", "pregonal"])
	var top := LillomonMonster.from_dict({"species": "parlotin", "level": 35, "xp": 0, "temperament": "trasnochador"})
	assert_eq(top.gain(top.xp_to_next()).evolved_to, "parlanchon")
	assert_eq(top.gain(top.xp_to_next()).evolved_to, "verbenal", "one past 32 takes a level for each step")
	assert_eq(LillomonBestiary.nexts("ciguin"), ["cigona"])


func test_the_cover_keeps_its_characters_in_view_on_a_wide_screen() -> void:
	var picture := Vector2(900, 1600)
	var tall := LillomonCover.region(picture, Vector2(540, 1170), Vector2(0.5, 0.66))
	assert_almost_eq(tall.size.y, 1600.0, 0.5, "upright the whole height shows")
	var wide := LillomonCover.region(picture, Vector2(1170, 540), Vector2(0.5, 0.66))
	assert_almost_eq(wide.size.x, 900.0, 0.5, "sideways the whole width shows")
	assert_true(wide.position.y < 1056.0 and wide.end.y > 1056.0, "round the point asked for")
	assert_true(LillomonCover.region(picture, Vector2(1170, 540), Vector2(0.5, 1.0)).end.y <= 1600.0, "never past the picture")


func test_a_creature_learns_more_than_it_uses_and_its_trainer_picks_three() -> void:
	var m := LillomonMonster.new("chisparron", 26)
	assert_gt(m.learnt().size(), LillomonTechniques.KNOWN)
	for id in LillomonBestiary.SPECIES:
		for level in [12, 20, 30, 40]:
			var usual := LillomonMonster.new(id, level).techniques()
			var who := LillomonMonster.new(id, level)
			assert_eq(usual.size(), LillomonTechniques.KNOWN, "%s at %d" % [id, level])
			var own := func(t: String) -> bool: return LillomonTechniques.hits(t) and who.elements().has(LillomonTechniques.element(t))
			if who.learnt().any(own):
				assert_true(usual.any(own), "untouched, %s at %d keeps a hit of its own element" % [id, level])
			assert_gte(usual.filter(func(t: String) -> bool: return LillomonTechniques.hits(t)).size(), 2, "and two hits: %s at %d" % [id, level])
	assert_true(m.techniques().has(m.learnt()[m.learnt().size() - 1]), "and its newest technique")
	assert_true(m.choose(["picotazo", "calambre", "descarga"]))
	assert_eq(m.techniques(), ["picotazo", "calambre", "descarga"])
	assert_false(m.choose(["picotazo", "calambre", "descarga", "soplido", "brio"]), "never more than three")
	assert_false(m.choose(["brio"]), "one of them must hit")
	assert_false(m.choose(["ascua"]), "only what it has learnt")
	assert_false(m.choose([]))
	assert_eq(m.techniques(), ["picotazo", "calambre", "descarga"], "a refused choice changes nothing")
	var back := LillomonMonster.from_dict(m.to_dict())
	assert_eq(back.techniques(), ["picotazo", "calambre", "descarga"], "the choice is saved")
	m.gain(100000)
	assert_eq(m.species, "relampardal")
	assert_eq(m.techniques(), ["picotazo", "calambre", "descarga"], "and it survives growing")
	for id in LillomonBestiary.SPECIES:
		assert_gt(LillomonMonster.new(id, 40).learnt().size(), LillomonTechniques.KNOWN, id)
		for t in LillomonBestiary.SPECIES[id].techniques:
			assert_true(LillomonTechniques.FAMILIES.has(t[0]), "%s: %s" % [id, t[0]])


func test_every_element_has_two_families_with_different_jobs_and_names_in_both_languages() -> void:
	var by_element := {}
	for id in LillomonTechniques.FAMILIES:
		var family: Dictionary = LillomonTechniques.FAMILIES[id]
		if not LillomonTechniques.is_signature(id) and not LillomonTechniques.is_support(id):
			by_element[family.element] = by_element.get(family.element, []) + [id]
		assert_true(str(family.es) != "" and str(family.en) != "", id)
		for r in 3:
			assert_gt(LillomonTechniques.cost(id, r), 0, id)
	for element in LillomonElements.BEATS:
		assert_gte(by_element[element].size(), 2, element)
		var jobs := {}
		for id: String in by_element[element]:
			var what: Dictionary = LillomonTechniques.FAMILIES[id].duplicate(true)
			for key: String in ["es", "en"]:
				what.erase(key)
			jobs[JSON.stringify(what, "", true)] = id
		assert_eq(jobs.size(), by_element[element].size(), "no two families of %s do the same" % element)
	for language in ["es", "en"]:
		var texts := LillomonTexts.new()
		texts.language = language
		for id in LillomonTechniques.FAMILIES:
			assert_false(LillomonWidgets.technique_about(id, LillomonMonster.new("ciguin", 30), texts).contains("tech_"), id)


func test_a_family_that_hits_has_a_name_for_each_rank_and_no_name_is_said_twice() -> void:
	for language in ["es", "en"]:
		var seen := {}
		for id: String in LillomonBestiary.SPECIES:
			seen[str(LillomonBestiary.SPECIES[id].name).to_lower()] = id
		for id: String in LillomonTechniques.FAMILIES:
			var names := {}
			for r in LillomonTechniques.RANK_LEVELS.size():
				names[LillomonTechniques.label(id, r, language)] = true
			var ranked: bool = LillomonTechniques.hits(id) and not LillomonTechniques.is_signature(id) and not LillomonTechniques.is_support(id)
			assert_eq(names.size(), LillomonTechniques.RANK_LEVELS.size() if ranked else 1, "%s in %s" % [id, language])
			for called: String in names:
				assert_false(called.contains("+"), called)
				assert_false(seen.has(called.to_lower()), "%s is %s and %s in %s" % [called, id, seen.get(called.to_lower(), ""), language])
				seen[called.to_lower()] = id


func test_every_technique_name_fits_its_fight_button() -> void:
	for fit in [[LillomonBattleView.TECHNIQUE_FONT, LillomonBattleView.TECHNIQUE_ROOM],
			[LillomonBattleView.TECHNIQUE_FONT_CRAMPED, LillomonBattleView.TECHNIQUE_ROOM_CRAMPED]]:
		var size := roundi(fit[0] * LillomonFonts.BUTTON_SCALE)
		for language in ["es", "en"]:
			for id: String in LillomonTechniques.FAMILIES:
				for r in LillomonTechniques.RANK_LEVELS.size():
					var called := LillomonTechniques.label(id, r, language)
					assert_lte(LillomonFonts.body().get_string_size(called, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x, fit[1], "%s at %d" % [called, fit[0]])


## Every species something grows into and that grows into nothing.
func _last_forms() -> Array:
	var grown := {}
	for id: String in LillomonBestiary.SPECIES:
		var d: Dictionary = LillomonBestiary.SPECIES[id]
		for next: String in (d.branches.values() if d.has("branches") else [d.evolves]):
			if next != "":
				grown[next] = true
	return grown.keys().filter(func(id: String) -> bool:
		return LillomonBestiary.SPECIES[id].evolves == "" and not LillomonBestiary.SPECIES[id].has("branches"))


func test_a_hit_that_puts_coins_aside_pays_them_only_for_a_fight_won_and_up_to_the_most_of_a_day() -> void:
	var mine := LillomonMonster.new("huchin", 30)
	assert_eq(mine.learnt()[-1], "sablazo", "the jar knows it, as a last form knows its own")
	assert_false(LillomonTechniques.FAMILIES.sablazo.has("state"), "it only hits and puts aside")
	var battle := LillomonBattle.new([mine], [LillomonMonster.new("murallon", 60)], false)
	battle.rng.seed = 3
	battle.turn("sablazo")
	assert_true(LillomonTechniques.FAMILIES.sablazo.coins.has(battle.coins), "a hit of the player's puts its coins aside")
	for i in 12:
		mine.hp = mine.max_hp()
		mine.aliento = mine.max_aliento()
		battle.turn("sablazo")
	assert_eq(battle.coins, LillomonBattle.COINS_A_FIGHT, "up to so many a fight")
	var theirs := LillomonBattle.new([LillomonMonster.new("murallon", 60)], [LillomonMonster.new("huchin", 30)], false)
	theirs.rng.seed = 3
	for i in 4:
		theirs.mine.hp = theirs.mine.max_hp()
		theirs.turn("embestida")
	assert_eq(theirs.coins, 0, "a foe's hit puts nothing aside")
	var save := LillomonSave.new()
	save.money = 0
	assert_eq(save.take_coins(18, 5, 40), 18)
	assert_eq(save.take_coins(18, 5, 40), 18)
	assert_eq(save.take_coins(18, 5, 40), 4, "the day's most")
	assert_eq(save.take_coins(18, 5, 40), 0)
	assert_eq(save.take_coins(18, 4, 40), 0, "and a clock set back opens no new day")
	assert_eq(save.take_coins(18, 6, 40), 18, "the next day does")
	assert_eq(save.money, 58)
	for map: String in LillomonMaps.MAPS:
		for list: String in ["wild", "night", "rare"]:
			for entry: Variant in LillomonMaps.MAPS[map].get(list, []):
				for given: String in ["huchin", "cubitin", "galletin"]:
					assert_ne(str(entry[0]) if entry is Array else str(entry), given, "%s is not met in %s" % [given, map])


func test_a_deal_gives_back_a_fixed_share_and_three_lost_running_or_five_in_all_end_them() -> void:
	assert_eq(LillomonSave.deal_returns("sistema", 50), 0, "the system loses it all")
	assert_eq(LillomonSave.deal_returns("libros", 50), 57, "the books give it back with fifteen in a hundred")
	assert_eq(LillomonSave.deal_returns("libros", 3), 4, "which is never less than a coin")
	assert_eq(LillomonSave.deal_returns("entradas", 50), 25, "the tickets give back half")
	var save := LillomonSave.new()
	save.money = 500
	save.deal("sistema", 50, 10)
	assert_eq(save.money, 450)
	assert_false(save.deal_due(10), "the result is told from the next day on")
	assert_false(save.deal_due(9), "and a clock set back tells nothing")
	assert_true(save.deal_due(11))
	assert_eq(save.settle_deal(), 0)
	assert_false(save.deal_due(12), "once")
	save.deal("entradas", 50, 11)
	assert_eq(save.settle_deal(), 25)
	assert_false(save.deals_over(), "two lost running")
	save.deal("libros", 50, 12)
	assert_eq(save.settle_deal(), 57)
	assert_eq(int(save.flags[LillomonSave.DEALS_LOST]), 0, "one that pays breaks the run")
	save.deal("sistema", 50, 13)
	assert_false(save.deals_over(), "four made, one lost")
	save.deal("libros", 50, 14)
	assert_true(save.deals_over(), "the fifth ends them whatever it gives")
	var unlucky := LillomonSave.new()
	unlucky.money = 500
	for day in 3:
		assert_false(unlucky.deals_over())
		unlucky.deal(["sistema", "entradas", "sistema"][day], 30, day)
	assert_true(unlucky.deals_over(), "three lost running end them too")
	assert_false(unlucky.dealers_held(), "being held is something the game notices a day later")
	const Game := preload("res://main.gd")
	assert_eq(Game.deal_stake(0), 20)
	assert_gt(Game.deal_stake(9), Game.deal_stake(3), "the stake grows with the stamps")
	var most: int = LillomonSave.deal_returns("libros", Game.deal_stake(9)) - Game.deal_stake(9)
	assert_lt(most * LillomonSave.DEALS_IN_ALL, 100, "all five on the books, at nine stamps, earn less than a hundred coins")
	for id: String in Game.DEAL_REFUNDS:
		assert_false(LillomonMaps.npc("meco", id).is_empty(), "%s lives in Meco" % id)
	assert_true(LillomonMaps.present({"until": "a"}, {}) and not LillomonMaps.present({"until": "a"}, {"a": true}))
	assert_true(LillomonMaps.present({"until": "a", "back": "b"}, {"a": true, "b": true}))
	assert_true(LillomonMaps.present({"from": "a"}, {"a": true}) and not LillomonMaps.present({"from": "a"}, {}))


func test_the_scout_asks_for_what_lives_where_the_player_has_been_and_the_dart_makes_nothing_sure() -> void:
	const Game := preload("res://main.gd")
	assert_eq(LillomonMaps.scout_request(3, 2, {}), {"element": "", "level": 1}, "with nowhere known any creature will do")
	var around := LillomonMaps.scouted(["canada", "humedal"])
	assert_false(around.is_empty())
	for day in 12:
		for stamps in 10:
			var asked := LillomonMaps.scout_request(day, stamps, around)
			assert_true(around.has(asked.element), "an element that lives there")
			assert_lte(asked.level, int(around[asked.element]), "at a level it is met at")
			assert_lte(asked.level, LillomonMaps.SCOUT_LEVEL[0] + LillomonMaps.SCOUT_LEVEL[1] * stamps)
	assert_eq(LillomonMaps.scout_request(4, 3, around), LillomonMaps.scout_request(4, 3, around), "the same all day")
	var seen := {}
	for day in around.size():
		seen[LillomonMaps.scout_request(day, 9, around).element] = true
	assert_eq(seen.size(), around.size(), "and every element comes round")
	var team := [LillomonMonster.new("cangrillo", 12)]
	assert_true(Game.can_show(team, "agua", 12) and Game.can_show(team, "", 1))
	assert_false(Game.can_show(team, "agua", 13) or Game.can_show(team, "fuego", 2))
	assert_eq(Game.matchday_due({}, ["barrio"]), 0, "no matchday before the line-ups have gone both ways")
	assert_eq(Game.matchday_due({"spy": 4}, []), 0, "nor before the stamp of the bar")
	assert_eq(Game.matchday_due({"spy": 4}, ["barrio"]), 1)
	assert_eq(Game.matchday_due({"spy": 4, "matchday_1": "manu", "signings": 9, "signings_then": 5}, ["barrio"]), 0)
	assert_eq(Game.matchday_due({"spy": 4, "matchday_1": "manu", "signings": 10, "signings_then": 5}, ["barrio"]), 2, "a season is so many more shown")
	assert_eq(Game.matchday_due({"spy": 4, "matchday_1": "manu", "matchday_2": "primo_fabio", "signings": 30}, ["barrio"]), 0, "and there are two")
	assert_lt((Game.SCOUT_PAY[0] + Game.SCOUT_PAY[1] * 9) * 7, 500, "a week of showing at nine stamps pays less than five hundred coins")
	var battle := LillomonBattle.new([LillomonMonster.new("murallon", 40)], [LillomonMonster.new("liebarro", 5)], true)
	battle.yielded = battle.foe
	var plain := battle.offer_chance(LillomonItems.PIPAS)
	assert_false(battle.dart_helps(), "without the dart there is nothing to throw")
	battle.dart = Game.DART_PULL
	battle.bag = {"pipas": 1}
	assert_true(battle.dart_helps())
	assert_almost_eq(battle.offer_chance(LillomonItems.PIPAS), plain, 0.0001, "held and not thrown, it changes nothing")
	battle.throw_dart()
	assert_false(battle.dart_helps(), "thrown once")
	assert_almost_eq(battle.offer_chance(LillomonItems.PIPAS), minf(LillomonBattle.MOST_SURE, plain + Game.DART_PULL), 0.0001, "the dart adds its share")
	battle.fed = 9
	battle.clean = true
	assert_eq(battle.offer_chance(LillomonItems.TORTILLA if LillomonItems.TREATS.has("tortilla") else LillomonItems.PIPAS), LillomonBattle.MOST_SURE, "and never makes an offer sure")
	assert_eq(LillomonBattle.odds_for(0.0, LillomonItems.PIPAS, true, 9), 0.0, "a kind that never joins gets nothing from it")


func test_the_name_of_the_one_who_deals_is_written_in_one_place() -> void:
	for language: String in ["es", "en"]:
		var texts := LillomonTexts.for_language(language)
		var name: String = texts.t("name_negociante")
		for key: String in LillomonTexts.WORDS[language]:
			if key != "name_negociante":
				assert_false(str(LillomonTexts.WORDS[language][key]).contains(name), "%s does not spell the name out (%s)" % [key, language])
		assert_string_contains(texts.t("sign_negocios") % name, name)
		var said := ""
		for key: String in LillomonTexts.WORDS[language]:
			if key.begins_with("deal_") or key.begins_with("negociante") or key.begins_with("socio") or key.begins_with("puesto") or key.begins_with("retenido") or key.begins_with("trastienda") or key == "sign_limonada":
				said += " " + str(LillomonTexts.WORDS[language][key]).to_lower()
		for word: String in ["casino", "apuesta", "apostar", " bet ", " bets", "betting", "wager", "gambl", "stake", "jugarse", "te juegas", "odds", "cuota", "ruleta", "roulette", "naipe", "baraja", "poker", "póker", "lotería", "lottery", "cárcel", "prisión", "prison", "jail", "calabozo", "celda", "preso"]:
			assert_false(said.contains(word), "no word of games of chance or of prisons: %s" % word)


func test_eight_creatures_of_one_form_live_nowhere_and_have_their_pages_among_those_found_once() -> void:
	var eight := ["pelotazo", "derrapon", "encajon", "tumbon", "relaton", "palosaurio", "algodogo", "piruetina"]
	assert_eq(LillomonBestiary.ONCE_PAGES.filter(func(id: String) -> bool: return eight.has(id)), eight, "in this order")
	for id: String in eight:
		assert_true(LillomonBestiary.SINGULAR.has(id), "%s has one form" % id)
		assert_eq(LillomonBestiary.nexts(id), [], id)
		assert_eq(LillomonBestiary.base_of(id), id)
		assert_eq(LillomonMaps.homes(id), [], "%s is in no grass and no water" % id)
		assert_false(LillomonBestiary.legendary(id), id)
		var d: Dictionary = LillomonBestiary.SPECIES[id]
		assert_between(int(d.hp) + int(d.attack) + int(d.defence) + int(d.speed), 320, 336, "%s stands with the last forms of the lines" % id)
		assert_ne(LillomonTechniques.signature(id), "", "%s has a technique of its own" % id)
		for language: String in ["es", "en"]:
			assert_true(LillomonTexts.WORDS[language].has("page_" + id), "the page of %s is written in %s" % [id, language])


func test_every_last_form_of_a_line_has_a_technique_nobody_else_learns() -> void:
	var finals := _last_forms()
	assert_eq(finals.size(), 53)
	var owners := {}
	for id: String in LillomonBestiary.SPECIES:
		var own := LillomonTechniques.signature(id)
		assert_eq(own != "", finals.has(id) or LillomonBestiary.SINGULAR.has(id), id)
		for t: Array in LillomonBestiary.SPECIES[id].techniques:
			assert_false(LillomonTechniques.is_signature(t[0]), "%s is not in %s's list: only its form gives it" % [t[0], id])
		if own == "":
			continue
		assert_false(owners.has(own), own)
		owners[own] = id
		var who := LillomonMonster.new(id, 60)
		assert_true(who.elements().has(LillomonTechniques.element(own)), "%s is of %s's element" % [own, id])
		assert_true(LillomonTechniques.hits(own), own)
		assert_eq(who.learnt()[-1], own, "%s knows it, last" % id)
		assert_true(LillomonMonster.new(id, 1).learnt().has(own), "whatever its level")
		var family: Dictionary = LillomonTechniques.FAMILIES[own]
		assert_true(family.has("state") or family.has("stat") or ["first", "recoil", "sip", "breath", "drain", "pounce", "pierce", "coins"].any(func(job: String) -> bool: return family.has(job)), "%s does something of its own" % own)
		for r in LillomonTechniques.RANK_LEVELS.size():
			for other: String in LillomonTechniques.FAMILIES:
				if not LillomonTechniques.is_signature(other):
					assert_gt(LillomonTechniques.cost(own, r), LillomonTechniques.cost(other, r), "%s costs more than %s" % [own, other])
			for t: Array in LillomonBestiary.SPECIES[id].techniques:
				if LillomonTechniques.element(t[0]) == LillomonTechniques.element(own) and not LillomonTechniques.FAMILIES[t[0]].has("recoil"):
					assert_gt(LillomonTechniques.power(own, r), LillomonTechniques.power(t[0], r), "%s hits harder than %s" % [own, t[0]])
	assert_eq(owners.size(), LillomonTechniques.FAMILIES.keys().filter(LillomonTechniques.is_signature).size())


func test_a_creature_gets_its_signature_on_growing_into_its_last_form_and_an_old_one_has_it_to_choose() -> void:
	var grows := LillomonMonster.new("pinzarro", 33)
	assert_false(grows.learnt().has("riada"))
	grows.xp = grows.xp_to_next() - 1
	grows.gain(5)
	assert_eq(grows.species, "acequion")
	assert_true(grows.learnt().has("riada"))
	assert_true(grows.techniques().has("riada"), "untouched, it uses it")
	var old := LillomonMonster.from_dict({"species": "acequion", "level": 40, "chosen": ["pinza", "chorro", "guardia"]})
	assert_eq(old.techniques(), ["pinza", "chorro", "guardia"], "what was chosen for it stays")
	assert_true(old.choose(["pinza", "riada", "guardia"]), "and its signature is there to choose")
	assert_eq(old.techniques(), ["pinza", "riada", "guardia"])
	assert_true(LillomonMonster.from_dict(old.to_dict()).techniques().has("riada"), "and is kept")


func test_each_signature_does_what_its_card_says() -> void:
	var foe := LillomonMonster.new("murallon", 40)
	var wall := LillomonMonster.new("murallon", 40)
	wall.choose(["derrumbe"])
	var battle := _fight(wall, foe)
	battle.turn(LillomonBattle.at("derrumbe", 2))
	assert_eq(int(wall.stages.get("defence", 0)), 1, "Derrumbe raises its own defence")
	var owl := LillomonMonster.new("trasnochon", 40)
	owl.choose(["trasnochada"])
	owl.stages["speed"] = -2
	var first := _fight(owl, LillomonMonster.new("campanaria", 40))
	var events: Array = first.turn(LillomonBattle.at("trasnochada", 2))
	assert_eq(events.filter(func(e: Dictionary) -> bool: return e.type == "technique")[0].who, "mine", "Trasnochada goes first")
	var sleepy := LillomonMonster.new("siestal", 40)
	sleepy.choose(["sieston"])
	sleepy.hp = sleepy.max_hp() / 2
	_fight(sleepy, LillomonMonster.new("murallon", 20)).turn(LillomonBattle.at("sieston", 2))
	assert_gt(sleepy.hp, sleepy.max_hp() / 2 + 10, "Siestón heals more than a weak foe takes")
	var crier := LillomonMonster.new("pregonal", 40)
	crier.choose(["pregon"])
	var loud := _fight(crier, foe)
	loud.turn(LillomonBattle.at("pregon", 2))
	assert_lt(int(loud.foe.stages.get("attack", 0)), 0, "Pregón lowers the foe's attack")
	assert_ne(LillomonTechniques.FAMILIES.tormenton.get("pounce", 0.0), LillomonTechniques.FAMILIES.campanada.get("pounce", 0.0), "the two that stun are not the same")
	assert_gt(LillomonTechniques.chance("campanada", 2), LillomonTechniques.chance("tormenton", 2))


## A fight where neither side's choice is left to chance: the foe always uses its hardest hit.
func _plain(mine: LillomonMonster, foe: LillomonMonster, seed := 3) -> LillomonBattle:
	var battle := _fight(mine, foe, false, seed)
	battle.rules = {"foe_best": 1.0, "bench": 0.5, "split": true, "leader": 0, "bocatas": 0}
	return battle


func test_a_winded_creature_gets_no_breath_back_and_half_a_rest() -> void:
	var mine := LillomonMonster.new("murallon", 40)
	var battle := _plain(mine, LillomonMonster.new("ciguin", 3))
	mine.aliento = 0
	mine.state = "sofocado"
	mine.state_turns = 3
	battle.turn(LillomonTechniques.REST)
	assert_eq(mine.aliento, ceili(mine.max_aliento() * LillomonTechniques.REST_SHARE * LillomonTechniques.WINDED_REST), "half a rest, and nothing at the end of the turn")
	var well := LillomonMonster.new("murallon", 40)
	well.aliento = 0
	_plain(well, LillomonMonster.new("ciguin", 3)).turn(LillomonTechniques.REST)
	assert_eq(well.aliento, ceili(well.max_aliento() * LillomonTechniques.REST_SHARE) + LillomonTechniques.BREATH)
	battle.turn(LillomonTechniques.REST)
	battle.turn(LillomonTechniques.REST)
	assert_eq(mine.state, "", "it lasts three turns")


func test_a_spooked_creature_cannot_reach_its_highest_rank() -> void:
	var mine := LillomonMonster.new("hornazo", 40)
	mine.choose(["ascua"])
	mine.opened = true
	assert_eq(LillomonBattle.best_rank(mine, "ascua"), 2)
	mine.state = "asustado"
	assert_eq(LillomonBattle.best_rank(mine, "ascua"), 1)
	assert_eq(LillomonBattle.best_rank(mine, "ascua", 0), 0, "a lower strength asked for is still given")
	var events: Array = _plain(mine, LillomonMonster.new("murallon", 40)).turn(LillomonBattle.at("ascua", 2))
	assert_eq(events.filter(func(e: Dictionary) -> bool: return e.type == "technique" and e.who == "mine")[0].rank, 1)
	var small := LillomonMonster.new("chivasco", 5)
	small.state = "asustado"
	assert_eq(LillomonBattle.best_rank(small, "ascua"), 0, "with one strength there is nothing to lose")


func test_a_dazzled_creature_hits_plain_and_never_critical() -> void:
	var mine := LillomonMonster.new("acequion", 40)
	var foe := LillomonMonster.new("hornazo", 40)
	var strong := LillomonBattle.damage(mine, foe, "chorro")
	mine.state = "deslumbrado"
	assert_lt(LillomonBattle.damage(mine, foe, "chorro"), strong)
	assert_eq(LillomonBattle.felt(mine, "agua", foe), 1.0)
	assert_lt(LillomonBattle.felt(mine, "agua", LillomonMonster.new("cardonal", 40)), 1.0, "a weak hit stays weak")
	for s in 60:
		var dazzled := LillomonMonster.new("campanaria", 40)
		dazzled.choose(["picotazo"])
		dazzled.state = "deslumbrado"
		dazzled.state_turns = 9
		for e: Dictionary in _plain(dazzled, LillomonMonster.new("murallon", 40), s).turn("picotazo"):
			if e.type == "technique" and e.who == "mine":
				assert_false(e.crit, "seed %d" % s)


## The first hit of a murallón like `mine` on a creature that is not marked.
func bare_of(mine: LillomonMonster) -> Dictionary:
	var battle := _plain(LillomonMonster.new(mine.species, mine.level), LillomonMonster.new("acequion", 40))
	battle.mine.choose(["embestida"])
	return battle.turn("embestida").filter(func(e: Dictionary) -> bool: return e.type == "technique" and e.who == "mine")[0]


func test_a_marked_creature_takes_one_critical_hit() -> void:
	var mine := LillomonMonster.new("murallon", 40)
	mine.choose(["embestida"])
	var foe := LillomonMonster.new("acequion", 40)
	foe.state = "fichado"
	foe.state_turns = 3
	var battle := _plain(mine, foe)
	var events: Array = battle.turn("embestida")
	var hit: Dictionary = events.filter(func(e: Dictionary) -> bool: return e.type == "technique" and e.who == "mine")[0]
	assert_true(hit.crit)
	assert_true(hit.get("marked", false), "the fight says the mark paid, not a critical hit")
	assert_false(bare_of(mine).get("marked", false))
	var plain := _plain(LillomonMonster.new("murallon", 40), LillomonMonster.new("acequion", 40))
	plain.mine.choose(["embestida"])
	var bare: Dictionary = plain.turn("embestida").filter(func(e: Dictionary) -> bool: return e.type == "technique" and e.who == "mine")[0]
	if not bare.crit:
		assert_gt(float(hit.damage), bare.damage * 1.65, "double, give or take the roll")
	assert_eq(foe.state, "", "and the mark is spent")
	assert_true(events.any(func(e: Dictionary) -> bool: return e.type == "recovered" and e.state == "fichado"))
	var waiting := LillomonMonster.new("acequion", 40)
	waiting.state = "fichado"
	waiting.state_turns = 3
	var quiet := _plain(waiting, LillomonMonster.new("ciguin", 3))
	quiet.foe.choose(["brio"])
	for i in 3:
		quiet.turn(LillomonTechniques.REST)
	assert_eq(waiting.state, "", "unhit, it goes after three turns")


func test_a_sure_mark_always_leaves_its_state() -> void:
	var marks: Array = LillomonTechniques.FAMILIES.keys().filter(LillomonTechniques.is_support)
	assert_eq(marks.size(), 11)
	var given := {}
	for id: String in marks:
		var family: Dictionary = LillomonTechniques.FAMILIES[id]
		given[family.state] = true
		for r in LillomonTechniques.RANK_LEVELS.size():
			assert_eq(LillomonTechniques.chance(id, r), 100, id)
			assert_lt(LillomonTechniques.power(id, r), LillomonTechniques.power("embestida", r), "%s is a soft hit" % id)
		for s in 10:
			var knows: Array = LillomonBestiary.SPECIES.keys().filter(func(species: String) -> bool:
				return LillomonBestiary.SPECIES[species].techniques.any(func(t: Array) -> bool: return t[0] == id))
			var mine := LillomonMonster.new(knows[0], 40)
			assert_true(mine.choose([id]), id)
			var battle := _plain(mine, LillomonMonster.new("latacol", 60) if family.state == "aturdido" else LillomonMonster.new("murallon", 20), s)
			var left: Array = battle.turn(id).filter(func(e: Dictionary) -> bool: return e.type == "state" and e.who == "foe")
			assert_eq(left.size(), 1, "%s, seed %d" % [id, s])
			assert_eq(left[0].state, family.state, "%s, seed %d" % [id, s])
	for state: String in ["sofocado", "asustado", "deslumbrado", "fichado"]:
		assert_true(given.has(state), "something gives %s" % state)


func test_a_support_technique_never_takes_a_main_hit_s_place() -> void:
	for id: String in LillomonBestiary.SPECIES:
		for level: int in [6, 9, 14, 20, 30, 40, 60]:
			var who := LillomonMonster.new(id, level)
			var main: Array = who.learnt().filter(func(t: String) -> bool: return LillomonTechniques.hits(t) and not LillomonTechniques.is_support(t))
			var used: Array = who.techniques()
			if who.learnt().filter(func(t: String) -> bool: return not LillomonTechniques.is_support(t)).size() >= LillomonTechniques.KNOWN:
				assert_eq(used.filter(LillomonTechniques.is_support).size(), 0, "%s at %d picks it only when told" % [id, level])
			assert_gte(used.filter(func(t: String) -> bool: return main.has(t)).size(), mini(2, main.size()), "%s at %d keeps two main hits" % [id, level])
			var others: int = who.learnt().filter(func(t: String) -> bool: return not LillomonTechniques.is_support(t)).size()
			who.train()
			if others >= LillomonTechniques.KNOWN:
				assert_eq(who.techniques().filter(LillomonTechniques.is_support).size(), 0, "%s at %d, trained" % [id, level])
			assert_gte(who.techniques().filter(func(t: String) -> bool: return main.has(t)).size(), mini(2, main.size()), "%s at %d, trained" % [id, level])


func test_each_starter_learns_a_support_technique_at_level_six() -> void:
	for starter: String in LillomonBestiary.STARTERS:
		var before: Array = LillomonMonster.new(starter, 5).learnt()
		var learnt: Array = LillomonMonster.new(starter, 6).learnt().filter(func(t: String) -> bool: return not before.has(t))
		assert_eq(learnt.size(), 1, starter)
		assert_true(LillomonTechniques.is_support(learnt[0]), starter)
		var who := LillomonMonster.new(starter, 6)
		assert_eq(who.techniques(), LillomonMonster.new(starter, 5).techniques(), "%s keeps its three until told" % starter)
		var kit: Array = who.techniques().filter(LillomonMonster._main_hit) + [learnt[0]]
		assert_true(who.choose(kit), "%s can be given it" % starter)
		assert_true(who.techniques().has(learnt[0]))


func test_a_foe_with_its_head_opens_with_a_mark_when_it_pays() -> void:
	var opened := 0
	for s in 40:
		var foe := LillomonMonster.new("cangrillo", 12)
		assert_true(foe.choose(["chorro", "rociada"]))
		var battle := _fight(LillomonMonster.new("murallon", 20), foe, false, s)
		battle.set_up("hard", true)
		if battle.foe_choice() == "rociada":
			opened += 1
		battle.mine.state = "quemado"
		assert_ne(battle.foe_choice(), "rociada", "never on a creature that has a state already")
	assert_gt(opened, 10, "it opens with the mark often")
	var again := _fight(LillomonMonster.new("murallon", 20), LillomonMonster.new("cangrillo", 12), false, 3)
	assert_true(again.foe.choose(["rociada"]))
	again.set_up("hard", true)
	again.turn("guardia")
	assert_eq(again.mine.state, "empapado")
	again.mine.state = ""
	assert_true(again.foe.choose(["chorro", "rociada"]))
	for n in 40:
		assert_ne(again.foe_choice(), "rociada", "nor twice on the same creature")


func test_single_out_goes_first_and_spends_its_mark_on_the_next_hit() -> void:
	var slow := LillomonMonster.new("lagarroca", 10)
	var fast := LillomonMonster.new("chispin", 10)
	assert_lt(slow.fighting("speed"), fast.fighting("speed"))
	var battle := _plain(slow, fast, 2)
	assert_true(slow.choose(["pedrada", "fichar"]))
	var events := battle.turn("fichar")
	var order: Array = events.filter(func(e: Dictionary) -> bool: return e.type == "technique").map(func(e: Dictionary) -> String: return e.who)
	assert_eq(order, ["mine", "foe"])
	assert_eq(fast.state, "fichado")
	assert_true(LillomonBattle.marks(LillomonMonster.new("nocturcio", 20), "coco", LillomonMonster.new("murallon", 20)))
	assert_false(LillomonBattle.marks(LillomonMonster.new("nocturcio", 20), "coco", LillomonMonster.new("ciguin", 5)), "nothing to scare out of one strength")


func test_every_state_has_its_words_and_its_chip() -> void:
	for state: String in LillomonTechniques.STATES:
		assert_true(LillomonPalette.STATE.has(state), state)
		for language in ["es", "en"]:
			var texts := LillomonTexts.new()
			texts.language = language
			for key: String in ["state_" + state, "state_does_" + state]:
				assert_ne(texts.t(key), key, "%s in %s" % [key, language])
	var ailing := LillomonMonster.new("murallon", 40)
	for state: String in ["sofocado", "asustado", "deslumbrado", "fichado"]:
		ailing.hp = 1
		ailing.state = state
		ailing.state_turns = 2
		assert_true(LillomonItems.use(LillomonItems.TORTILLA, ailing))
		assert_eq(ailing.state, "", "a wedge clears %s" % state)


func test_the_new_jobs_do_what_they_say() -> void:
	var slow := LillomonMonster.new("murallon", 40)
	slow.species = "liebarro"
	slow.choose(["soplido"])
	slow.stages["speed"] = -2
	var quick := LillomonMonster.new("campanaria", 40)
	quick.choose([quick.learnt()[0]])
	var order := _fight(slow, quick, false, 3)
	order.rules = {"foe_best": 1.0, "bench": 0.5, "split": true, "leader": 0, "bocatas": 0}
	var went_first := 0
	for i in 6:
		var events := order.turn("soplido")
		if events.is_empty() or order.over():
			break
		var acted: Array = events.filter(func(e: Dictionary) -> bool: return e.type in ["technique", "rest", "blocked"])
		if acted.size() == 2 and acted[0].type == "technique" and acted[1].type == "technique" and not LillomonTechniques.first(acted[1].technique):
			assert_eq(acted[0].who, "mine", "a technique that goes first beats speed")
			went_first += 1
	assert_gt(went_first, 0, "the slow one never got to go first")
	var burner := LillomonMonster.new("hornazo", 30)
	burner.choose(["fogonazo"])
	burner.opened = true
	var hit: Dictionary = _fight(burner, LillomonMonster.new("cardonal", 30), false, 4).turn("fogonazo").filter(
		func(e: Dictionary) -> bool: return e.type == "technique" and e.who == "mine")[0]
	assert_true(hit.missed or burner.hp < burner.max_hp(), "a flare-up costs its user health")
	var drinker := LillomonMonster.new("cardonal", 30)
	drinker.choose(["savia"])
	drinker.hp = 10
	var sipped := _fight(drinker, LillomonMonster.new("acequion", 30), false, 4)
	sipped.rules = {"foe_best": 0.0, "bench": 0.5, "split": true, "leader": 0, "bocatas": 0}
	var sip: Dictionary = sipped.turn("savia").filter(func(e: Dictionary) -> bool: return e.type == "technique" and e.who == "mine")[0] if not drinker.fainted() else {}
	if not sip.is_empty():
		assert_true(sip.has("user_left"), "sap gives health back")
	var tired := LillomonMonster.new("acequion", 30)
	var dust := LillomonMonster.new("liebarro", 30)
	dust.choose(["polvareda"])
	var before := tired.aliento
	var drained := _fight(dust, tired, false, 4).turn("polvareda")
	assert_true(_types(drained).has("drain"))
	assert_lt(tired.aliento, before + LillomonTechniques.BREATH)
	var clear := LillomonMonster.new("lucerna", 30)
	clear.choose(["clarear", "destello"])
	clear.state = "empapado"
	clear.state_turns = 3
	_fight(clear, LillomonMonster.new("latacol", 5), false, 4).turn("clarear")
	assert_eq(clear.state, "", "daybreak ends its user's state")
	var target := LillomonMonster.new("latacol", 30)
	var plain := LillomonBattle.damage(LillomonMonster.new("verbenal", 30), target, "descarga")
	target.state = "quemado"
	assert_gt(LillomonBattle.damage(LillomonMonster.new("verbenal", 30), target, "descarga"), plain, "a discharge hits a foe with a state harder")
	var walled := LillomonMonster.new("latacol", 30)
	var open := LillomonBattle.damage(LillomonMonster.new("nocturcio", 30), walled, "acecho")
	walled.stages["defence"] = 2
	assert_eq(LillomonBattle.damage(LillomonMonster.new("nocturcio", 30), walled, "acecho"), open, "lurk ignores a raised defence")
	assert_lt(LillomonBattle.damage(LillomonMonster.new("nocturcio", 30), walled, "susto"), LillomonBattle.damage(LillomonMonster.new("nocturcio", 30), LillomonMonster.new("latacol", 30), "susto"))


func test_the_faster_creature_lands_more_critical_hits() -> void:
	var quick := LillomonMonster.new("ciguin", 20)
	var slow := LillomonMonster.new("latacol", 20)
	var base := 1.0 / LillomonBattle.CRIT_ONE_IN
	assert_eq(LillomonBattle.crit_chance(slow, quick), base, "the slower one keeps the plain chance")
	assert_gt(LillomonBattle.crit_chance(quick, slow), base)
	assert_lte(LillomonBattle.crit_chance(quick, slow), base + LillomonBattle.CRIT_MOST)
	assert_eq(LillomonBattle.crit_chance(quick, LillomonMonster.new("ciguin", 20)), base)


func test_two_elements_multiply_within_bounds_and_both_count_as_the_user_s_own() -> void:
	assert_eq(LillomonElements.against("agua", ["fuego", "roca"]), LillomonElements.MOST, "never more than double")
	assert_eq(LillomonElements.against("fuego", ["agua", "fuego"]), LillomonElements.LEAST, "never less than half")
	assert_eq(LillomonElements.reads(LillomonElements.against("fuego", ["planta", "agua"])), 0, "one strong and one weak read as neither")
	assert_eq(LillomonElements.against("agua", ["fuego"]), LillomonElements.STRONG)
	assert_eq(LillomonElements.reads(LillomonElements.STRONG), 1)
	assert_eq(LillomonElements.reads(LillomonElements.WEAK), -1)
	for pair: Array in [["agua", ["fuego", "roca"], true], ["fuego", ["agua", "fuego"], true], ["agua", ["fuego"], false], ["fuego", ["agua"], false], ["fuego", ["planta", "agua"], false]]:
		assert_eq(LillomonElements.twice(LillomonElements.against(pair[0], pair[1])), pair[2], "%s against %s" % [pair[0], pair[1]])
	var two := LillomonMonster.new("hornazo", 30)
	assert_eq(two.elements(), ["fuego", "roca"])
	var target := LillomonMonster.new("liebarro", 30)
	var neutral := LillomonMonster.new("liebarro", 30)
	assert_gt(float(LillomonBattle.damage(two, target, "pedrada")) / LillomonTechniques.power("pedrada", 2),
		float(LillomonBattle.damage(two, neutral, "embestida")) / LillomonTechniques.power("embestida", 2), "its second element is its own too")
	for id in LillomonBestiary.STARTERS:
		assert_eq(LillomonBestiary.elements(id).size(), 1, "the three first ones keep one element: the ring holds")
	var twice := 0
	for id in LillomonBestiary.SPECIES:
		twice += 1 if LillomonBestiary.elements(id).size() == 2 else 0
		for element in LillomonBestiary.elements(id):
			assert_true(LillomonElements.BEATS.has(element), id)
	assert_between(twice - LillomonBestiary.OLD_ONES.size(), 6, (LillomonBestiary.SPECIES.size() - LillomonBestiary.OLD_ONES.size()) * 11 / 20, "about half have two elements, no more")


func test_each_don_bends_aliento_rest_states_or_temperament() -> void:
	for id in LillomonBestiary.SPECIES:
		assert_true(LillomonBestiary.DONS.has(LillomonBestiary.SPECIES[id].get("don", "")), id)
		assert_eq(LillomonBestiary.SPECIES[LillomonBestiary.base_of(id)].don, LillomonBestiary.SPECIES[id].don, "a line keeps its don")
	var bellows := LillomonMonster.new("ciguin", 9)
	bellows.aliento = 0
	var plain := LillomonMonster.new("cardillo", 9)
	plain.aliento = 0
	_fight(bellows, plain, false, 3).turn(LillomonTechniques.REST)
	assert_eq(bellows.aliento, int(ceil(bellows.max_aliento() * 0.5)) + LillomonTechniques.BREATH + 1, "bellows: one more a turn")
	var sleeper := LillomonMonster.new("madejo", 9)
	sleeper.aliento = 0
	var nap := _fight(sleeper, LillomonMonster.new("latacol", 2), false, 3)
	nap.turn(LillomonTechniques.REST)
	assert_eq(sleeper.aliento, sleeper.max_aliento(), "siesta: the first rest fills the bar")
	sleeper.aliento = 0
	nap.turn(LillomonTechniques.REST)
	assert_lt(sleeper.aliento, sleeper.max_aliento(), "only the first")
	var starter := LillomonMonster.new("chivasco", 9)
	assert_eq(LillomonBattle.cost(starter, "ascua", 0), 0, "head start: the first technique is free")
	var opened := _fight(starter, LillomonMonster.new("latacol", 9), false, 3)
	opened.turn("ascua")
	assert_eq(LillomonBattle.cost(starter, "ascua", 0), LillomonTechniques.cost("ascua", 0), "and only the first")
	var proud := LillomonMonster.new("parlotin", 9)
	var other := LillomonMonster.new("ciguin", 9)
	proud.temperament = "madrugador"
	other.temperament = "siestero"
	assert_almost_eq(LillomonBattle.temper(proud, other), 1.0 + (LillomonElements.TEMPER - 1.0) * 2.0, 0.001, "character: the edge counts double")
	assert_eq(LillomonBattle.temper(other, proud), LillomonElements.TEMPER_WEAK)
	var same := LillomonMonster.new("latacol", 9)
	same.temperament = "siestero"
	assert_eq(LillomonBattle.temper(other, same), 1.0)
	for s in range(1, 300):
		var jolter := LillomonMonster.new("verbenal", 30)
		jolter.choose(["calambre"])
		var rock := LillomonMonster.new("lagarroca", 30)
		_fight(jolter, rock, false, s).turn("calambre")
		assert_ne(rock.state, "aturdido", "steadfast: never stunned")
	var shaken := 0
	for s in range(1, 300):
		var burner := LillomonMonster.new("hornazo", 30)
		burner.choose(["ascua"])
		var thistle := LillomonMonster.new("cardillo", 30)
		var fight := _fight(burner, thistle, false, s)
		fight.turn("ascua")
		if thistle.state == "quemado":
			assert_lte(thistle.state_turns, LillomonTechniques.STATES.quemado.turns - 1, "shake-off: a turn less")
			shaken += 1
			break
	assert_gt(shaken, 0, "the thistle never burnt")
	var shelled := 0
	var bare := 0
	for s in range(1, 80):
		for pair in [["cangrillo", true], ["cardillo", false]]:
			var resting := LillomonMonster.new(pair[0], 20)
			var fight := _fight(resting, LillomonMonster.new("liebarro", 20), false, s)
			fight.rules = {"foe_best": 1.0, "bench": 0.5, "split": true, "leader": 0, "bocatas": 0}
			for e in fight.turn(LillomonTechniques.REST):
				if e.type == "technique" and e.who == "foe" and not e.missed and not e.crit:
					if pair[1]:
						shelled += e.damage * 100 / resting.max_hp()
					else:
						bare += e.damage * 100 / resting.max_hp()
	assert_lt(shelled, bare, "shell: resting, it takes less of a hit")


func test_a_leader_grows_with_the_stamps_held_and_plays_with_its_head() -> void:
	var team := [["cardillo", 9], ["madejo", 11]]
	assert_eq(LillomonMaps.leader_team(team, 0), [["cardillo", 9], ["madejo", 11]], "with no stamps, as written")
	assert_eq(LillomonMaps.LEADER_BASE, 11, "under the level where technique ranks open")
	var hilaria: Array = LillomonMaps.npc("realsitio", "hilaria").team
	assert_eq(LillomonMaps.leader_team(hilaria, 0), hilaria, "and the first leader is written at her levels")
	var later := LillomonMaps.leader_team(team, 3)
	assert_eq(later[1][1], LillomonMaps.LEADER_BASE + 3 * LillomonMaps.LEADER_STEP)
	assert_eq(later[0], ["erizal", later[1][1] - 2], "the team keeps its steps and grows into its later forms")
	assert_eq(LillomonMaps.leader_team(team, 0, 1)[1][1], 12, "an offset moves the whole team")
	assert_eq(LillomonBattle.DIFFICULTY.hard.leader, 0, "tough is brains, not levels")
	assert_eq(LillomonBattle.DIFFICULTY.easy.leader, -1)
	assert_eq(LillomonMaps.leader_team(team, 20)[1][1], LillomonMonster.MAX_LEVEL)
	var mine := LillomonMonster.new("chivasco", 30)
	var weak_one := LillomonMonster.new("cardillo", 30)
	var answer := LillomonMonster.new("cangrillo", 30)
	var battle := _fight(mine, [weak_one, answer], false, 3)
	battle.set_up("normal", true)
	var events := battle.turn("embestida")
	assert_eq(events[0], {"type": "switch", "who": "foe"}, "badly matched, the leader changes creature first")
	assert_eq(battle.foe, answer)
	assert_false(_types(battle.turn("embestida")).has("switch"), "once")
	var strong := LillomonMonster.new("murallon", 40)
	var ace := LillomonMonster.new("latacol", 30)
	ace.hp = 3
	var fed := _fight(strong, ace, false, 3)
	fed.set_up("normal", true)
	strong.hp = strong.max_hp()
	var fed_events := fed.turn(LillomonTechniques.REST)
	assert_eq(fed_events[0], {"type": "item", "who": "foe", "item": "bocata"}, "its strongest, nearly down, gets a bocata")
	assert_gt(ace.hp, 3)
	assert_false(_types(fed.turn(LillomonTechniques.REST)).has("item"), "one bocata")
	var gentle := _fight(LillomonMonster.new("murallon", 40), LillomonMonster.new("latacol", 30), false, 3)
	gentle.foe.hp = 3
	gentle.set_up("easy", true)
	assert_false(_types(gentle.turn(LillomonTechniques.REST)).has("item"), "none on gentle")
	var first := _fight(LillomonMonster.new("murallon", 40), LillomonMonster.new("latacol", 30), false, 3)
	first.foe.hp = 3
	first.set_up("normal", true, 0)
	assert_false(_types(first.turn(LillomonTechniques.REST)).has("item"), "nor for the first leader a player meets on normal")
	var plain := _fight(LillomonMonster.new("chivasco", 30), [LillomonMonster.new("cardillo", 30), LillomonMonster.new("cangrillo", 30)], false, 3)
	assert_false(_types(plain.turn("embestida")).has("switch"), "a trainer who is no leader never changes")


func test_the_difficulty_is_saved_and_an_unknown_one_is_normal() -> void:
	var save := LillomonSave.new()
	assert_eq(save.difficulty, "normal")
	save.difficulty = "hard"
	assert_eq(LillomonSave.from_dict(save.to_dict()).difficulty, "hard")
	assert_eq(LillomonSave.from_dict({"difficulty": "impossible"}).difficulty, "normal")
	assert_lt(LillomonBattle.DIFFICULTY.easy.foe_best, LillomonBattle.DIFFICULTY.hard.foe_best)


func test_both_languages_have_the_same_texts() -> void:
	var es := LillomonTexts.new()
	es.language = "es"
	var en := LillomonTexts.new()
	en.language = "en"
	for key in ["tech_first", "tech_recoil", "tech_sip", "tech_pounce", "tech_pierce", "tech_cleanse", "tech_breath", "tech_drain",
			"drained", "foe_switch", "foe_item", "don_line", "pick_techniques", "pick_title", "pick_done",
			"difficulty_easy", "difficulty_normal", "difficulty_hard"] \
			+ LillomonBestiary.DONS.keys().map(func(d: String) -> String: return "don_" + d) \
			+ LillomonBestiary.DONS.keys().map(func(d: String) -> String: return "don_about_" + d) \
			+ LillomonBestiary.SPECIES.keys().map(func(id: String) -> String: return "page_" + id):
		assert_ne(es.t(key), key, "es: " + key)
		assert_ne(en.t(key), key, "en: " + key)


func test_the_playthrough_s_road_names_only_places_and_people_the_maps_hold() -> void:
	assert_eq(load("res://tools/playthrough.gd").unknown_places(), [])


func test_nothing_a_player_reads_speaks_of_a_league() -> void:
	var word := RegEx.create_from_string("(?i)\\b(liga|ligas|league|leagues)\\b")
	for language: String in LillomonTexts.WORDS:
		var said: Dictionary = LillomonTexts.WORDS[language]
		for key: String in said:
			assert_null(word.search(str(said[key])), "%s: %s" % [language, key])
	for listed in ["es-ES/full-description.txt", "en-US/full-description.txt", "es-ES/short-description.txt", "en-US/short-description.txt"]:
		assert_null(word.search(FileAccess.get_file_as_string("res://play/src/main/play/listings/" + listed)), listed)
	for noted in ["es-ES", "en-US"]:
		assert_null(word.search(FileAccess.get_file_as_string("res://play/src/main/play/release-notes/%s/default.txt" % noted)), noted)


func test_the_nine_are_stampkeepers_and_the_casa_has_no_president() -> void:
	var word := RegEx.create_from_string("(?i)\\b(l[ií]der|l[ií]deres|leader|leaders|presidente|president)\\b")
	for language: String in LillomonTexts.WORDS:
		var said: Dictionary = LillomonTexts.WORDS[language]
		for key: String in said:
			assert_null(word.search(str(said[key])), "%s: %s" % [language, key])
	for listed in ["es-ES/full-description.txt", "en-US/full-description.txt", "es-ES/short-description.txt", "en-US/short-description.txt"]:
		assert_null(word.search(FileAccess.get_file_as_string("res://play/src/main/play/listings/" + listed)), listed)
	for language: String in ["es", "en"]:
		var texts := LillomonTexts.for_language(language)
		assert_string_contains(" ".join(texts.lines("tere_world")), "guardasellos" if language == "es" else "Stampkeepers", "said once, early")
		assert_string_contains(" ".join(texts.lines("presidente")), "A1")
		assert_string_contains(texts.lines("presidente_lost").back(), "tomates" if language == "es" else "tomatoes")
		assert_false(texts.lines("segismundo_sol").is_empty())
	var him := LillomonMaps.npc("sol", "segismundo_sol")
	assert_false(LillomonMaps.present(him, {}), "he is in his office until the Way is over")
	assert_false(LillomonMaps.present(him, {"league_champion": true, "ending_owed": true}), "and not in the square while the ending is owed")
	assert_true(LillomonMaps.present(him, {"league_champion": true}), "afterwards he is met in the square with his tomatoes")


func test_the_feedback_message_says_how_the_game_went_and_asks_three_questions() -> void:
	var save := LillomonSave.new()
	save.party = [LillomonMonster.new("cangrillo", 10), LillomonMonster.new("parlotin", 8)]
	save.difficulty = "hard"
	save.captures = 4
	for language in ["es", "en"]:
		var texts := LillomonTexts.new()
		texts.language = language
		var message := LillomonFeedback.message(save, texts, "0.9.1")
		for piece in ["0.9.1", texts.t("difficulty_hard"), "Cangrillo", "Parlotín", texts.t("feedback_liked"), texts.t("feedback_change"), texts.t("feedback_stuck")]:
			assert_string_contains(message, piece)
		assert_false(message.contains("demo_") or message.contains("feedback_"), "every text exists in " + language)


func test_a_game_saved_before_the_time_played_was_kept_loads_with_none_and_no_record() -> void:
	var old := {"version": 5, "difficulty": "hard", "money": 42, "stamps": ["pano"], "hero": "chico", "fast": true,
		"flags": {"rival": true, LillomonSave.CHAMPION_BEATEN: true},
		"party": [{"species": "cangrillo", "level": 11, "hp": 20, "aliento": 9, "xp": 5, "temperament": "madrugador"}]}
	var save := LillomonSave.from_dict(old)
	assert_eq(save.played, 0.0)
	assert_eq(save.champion_record, {})
	assert_true(save.beat_champion(), "what it did keep is still there")
	assert_eq([save.difficulty, save.money, save.party[0].level], ["hard", 42, 11])
	var written := save.to_dict()
	assert_eq(written.version, LillomonSave.VERSION)
	assert_eq(LillomonSave.VERSION, 8, "a change to what is written takes a new number and a test like this one")
	assert_eq([written.played, written.champion_record], [0, {}])


func test_a_saved_game_of_the_last_beta_still_loads() -> void:
	var old := {"version": 4, "money": 42, "stamps": ["pano"], "rest": ["realsitio", 5, 14], "hero": "chica", "captures": 3,
		"fast": true, "bag": {"cesta": 2, "bocata": 1}, "seen": ["cangrillo", "madejo", "ciguin"], "caught": ["cangrillo", "madejo"],
		"map": "realsitio", "x": 6, "y": 14, "flags": {"rival": true, "rematch": true, "beat_hilaria": true},
		"party": [{"species": "cangrillo", "level": 11, "hp": 20, "aliento": 9, "xp": 5, "temperament": "madrugador"},
			{"species": "madejo", "level": 8, "hp": 30, "aliento": 12, "xp": 0, "temperament": "siestero"}],
		"box": [{"species": "ciguin", "level": 6, "hp": 10, "aliento": 5, "xp": 3, "temperament": "trasnochador"}]}
	var stood := Vector2i.ZERO
	for y in 30:
		for x in 30:
			if stood == Vector2i.ZERO and LillomonMaps.walkable("realsitio", Vector2i(x, y)):
				stood = Vector2i(x, y)
	old["x"] = stood.x
	old["y"] = stood.y
	var save := LillomonSave.from_dict(old)
	assert_eq(save.at, stood)
	assert_eq(save.difficulty, "normal")
	assert_eq(save.stamps, ["pano"])
	assert_eq(save.money, 42)
	assert_eq(save.party.size(), 2)
	assert_eq(save.box.size(), 1)
	assert_eq(save.map, "realsitio")
	assert_true(save.fast)
	assert_eq(save.party[0].hp, 20)
	assert_eq(save.seen.size(), 3)
	assert_eq(save.party[0].techniques().size(), LillomonTechniques.KNOWN, "no choice saved: its usual techniques")
	assert_gt(save.party[1].max_hp(), 0)
	assert_eq(int(save.bag.get(LillomonItems.PIPAS, 0)), 2, "the old name of the treat is mapped")
	assert_eq(LillomonSave.from_dict(save.to_dict()).party[0].level, 11)


func test_on_tough_every_trainer_plays_with_their_head_and_leads_with_a_counter() -> void:
	var mine := LillomonMonster.new("chivasco", 20)
	var weak_one := LillomonMonster.new("cardillo", 20)
	var counter := LillomonMonster.new("cangrillo", 20)
	var normal := _fight(mine, [weak_one, counter], false, 3)
	normal.set_up("normal")
	assert_false(normal.smart, "on normal a trainer who is no leader just fights")
	assert_eq(normal.foe, weak_one)
	var tough := _fight(mine, [weak_one, counter], false, 3)
	tough.set_up("hard")
	assert_true(tough.smart)
	assert_eq(tough.foe, counter, "the one that beats the player's creature comes out first")
	assert_eq(tough.foe_bocatas, 1, "a trainer carries one bocata, a leader two")
	var leader := _fight(mine, [weak_one, counter], false, 3)
	leader.set_up("hard", true, 1)
	assert_eq(leader.foe_bocatas, 2)
	var wild := _fight(mine, weak_one, true, 3)
	wild.set_up("hard")
	assert_false(wild.smart, "a wild creature never does")
	var twice := _fight(LillomonMonster.new("chivasco", 20), [LillomonMonster.new("cardillo", 20), LillomonMonster.new("cangrillo", 20)], false, 3)
	twice.set_up("hard")
	twice.foe = twice.foes[0]
	assert_eq(twice.turn("embestida")[0], {"type": "switch", "who": "foe"})
	assert_eq(twice.rules.switches, 2)
	var both := LillomonMonster.new("hornazo", 30)
	var danger := _fight(both, [LillomonMonster.new("latacol", 30), LillomonMonster.new("acequion", 30)], false, 3)
	danger.set_up("normal", true)
	assert_eq(LillomonBattle._danger(both, danger.foes[0]), 1, "either of the player's elements counts: fire beats metal")


func test_a_foe_with_its_head_works_on_the_figures_when_it_pays() -> void:
	var raised := 0
	var lowered := 0
	var finished := 0
	for s in range(1, 120):
		var foe := LillomonMonster.new("cardillo", 20)
		assert_true(foe.choose(["embestida", "guardia"]))
		var battle := _fight(LillomonMonster.new("latacol", 20), foe, false, s)
		battle.set_up("hard", true)
		if battle.foe_choice() == "guardia":
			raised += 1
		foe.stages["defence"] = 1
		assert_ne(battle.foe_choice(), "guardia", "never the same figure twice over")
		var feinter := LillomonMonster.new("lucerna", 20)
		assert_true(feinter.choose(["embestida", "amago"]))
		var second := _fight(LillomonMonster.new("latacol", 20), feinter, false, s)
		second.set_up("hard", true)
		if second.foe_choice() == "amago":
			lowered += 1
		second.mine.hp = 1
		if second.foe_choice() == "embestida":
			finished += 1
		feinter.hp = 1
		second.mine.hp = second.mine.max_hp()
		assert_ne(second.foe_choice(), "amago", "nor when it is nearly down itself")
	assert_gt(raised, 60, "it raises its own figures")
	assert_gt(lowered, 60, "and lowers the player's")
	assert_eq(finished, 119, "but finishes a creature it can finish")
	var plain := LillomonMonster.new("cardillo", 20)
	plain.choose(["embestida", "guardia"])
	var easy := _fight(LillomonMonster.new("latacol", 20), plain, false, 5)
	easy.set_up("easy", true)
	assert_eq(easy.rules.tactics, 0.0)


func test_every_element_has_its_attack_its_colours_and_two_sounds() -> void:
	for id in LillomonTechniques.FAMILIES:
		var element: String = LillomonTechniques.element(id)
		assert_true(LillomonEffects.COLOURS.has(element), id)
		for sound in [element, "impact_" + element]:
			assert_true(LillomonSound.EFFECTS.has(sound), sound)
			assert_true(ResourceLoader.exists("res://assets/sounds/%s.wav" % sound), sound)
	assert_lt(LillomonEffects.FLIGHT + LillomonEffects.MARK, 1.0, "an attack never holds the fight up for long")
	assert_lt(LillomonEffects.SWEEP, 1.0, "nor does a signature's wave")


func test_a_fight_never_lifts_a_creature_more_than_three_levels() -> void:
	var lead := LillomonMonster.new("ciguin", 10)
	var behind := LillomonMonster.new("liebarro", 5)
	var foes := LillomonMaps.champion_team(LillomonMaps.npc("luisin", "luisin"))
	var battle := _fight([lead, behind], foes)
	assert_gt(LillomonBattle.reward(foes[0]) * LillomonBattle.GAP_MOST * foes.size(), battle.room_to_grow(lead) * 2.0, "his team is worth far more than that")
	assert_eq(battle.rewards()[0][1], battle.room_to_grow(lead))
	for f: LillomonMonster in foes:
		for share: Array in battle.rewards(f):
			share[0].gain(share[1])
		battle.paid.append(f)
	assert_eq(lead.level, 10 + LillomonBattle.LEVELS_A_FIGHT, "paid foe by foe as they fall, the one that fought stops there")
	assert_eq(behind.level, 5 + LillomonBattle.LEVELS_A_FIGHT, "and so does the one behind")
	assert_eq(LillomonBattle.LEVELS_A_FIGHT, 3)
	assert_eq(battle.room_to_grow(lead), 0)
	var mine := LillomonMonster.new("ciguin", 9)
	var above := LillomonMonster.new("lagarroca", 12)
	var route := _fight(mine, [above, LillomonMonster.new("cardillo", 12)])
	var whole := int(2 * LillomonBattle.reward(above) * LillomonBattle.gap(12, 9))
	assert_eq(route.rewards()[0][1], whole, "a fight of the route, even one above the team, pays all it did")
	assert_lt(whole, route.room_to_grow(mine))


func test_each_foe_pays_as_it_falls_and_never_twice() -> void:
	var mine := LillomonMonster.new("latacol", 19)
	var first := LillomonMonster.new("cardillo", 12)
	var second := LillomonMonster.new("ciguin", 16)
	var battle := _fight(mine, [first, second], false, 4)
	var whole: int = battle.rewards()[0][1]
	var now: int = battle.rewards(first)[0][1]
	battle.paid.append(first)
	var later: int = battle.rewards()[0][1]
	assert_gt(now, 0)
	assert_almost_eq(now + later, whole, 1, "what is paid as a foe falls is not paid again at the end")
	first.hp = 1
	var events := battle.turn("chatarrazo")
	var nexts: Array = events.filter(func(e: Dictionary) -> bool: return e.type == "next")
	if not nexts.is_empty():
		assert_eq(nexts[0].fallen, first, "the event names the foe that fell")


func test_a_new_game_reads_fast_and_an_old_one_keeps_its_speed() -> void:
	assert_true(LillomonSave.new().fast)
	assert_false(LillomonSave.from_dict({"version": 4, "party": [{"species": "cardillo", "level": 5}]}).fast)



func test_a_fight_explains_each_thing_once_when_it_first_shows() -> void:
	var mine := LillomonMonster.new("cangrillo", 5)
	var battle := _fight([mine], [LillomonMonster.new("chivasco", 5)])
	var told := {}
	assert_eq(LillomonTips.next(battle, told), "tip_breath", "breath is the first thing a fight shows")
	told["tip_breath"] = true
	assert_eq(LillomonTips.next(battle, told), "tip_arrow", "water reads strong against a fire foe")
	told["tip_arrow"] = true
	mine.aliento = 0
	assert_eq(LillomonTips.next(battle, told), "tip_rest", "out of breath, the tip is to rest")
	told["tip_rest"] = true
	assert_eq(LillomonTips.next(battle, told), "", "nothing is said twice")
	var grown := _fight([LillomonMonster.new("cangrillo", 12)], [LillomonMonster.new("ciguin", 5)])
	assert_eq(LillomonTips.next(grown, told), "tip_rank", "from the level that opens strengths, they are explained")


func test_three_games_are_kept_apart_and_the_first_is_the_old_one() -> void:
	var path := "user://test_slots.cfg"
	LilloSettings.wipe(path)
	var old := LillomonSave.new()
	old.keep(LillomonMonster.new("cangrillo", 9))
	LilloSettings.write(LillomonSave.KEY, old.to_dict(), path)
	assert_eq(LillomonSave.load_from(path, 0).lead().level, 9, "the only game of an earlier beta is the first one")
	var second := LillomonSave.new()
	second.slot = 1
	second.difficulty = "hard"
	second.keep(LillomonMonster.new("chispin", 5))
	second.store(path)
	assert_eq(LillomonSave.load_from(path, 1).lead().species, "chispin")
	assert_eq(LillomonSave.load_from(path, 1).difficulty, "hard", "each game keeps the difficulty it was started on")
	assert_eq(LillomonSave.load_from(path, 0).lead().species, "cangrillo", "and saving one leaves the others alone")
	assert_false(LillomonSave.load_from(path, 2).started(), "a place never used is empty")
	LillomonSave.erase(path, 1)
	assert_false(LillomonSave.load_from(path, 1).started())
	assert_true(LillomonSave.load_from(path, 0).started(), "erasing one leaves the others alone")
	LillomonSave.remember_slot(2, path)
	assert_eq(LillomonSave.last_slot(path), 2)
	LilloSettings.wipe(path)


func test_the_hit_after_a_rest_lands_half_as_hard_again_and_only_that_one() -> void:
	var rested := 0
	var plain := 0
	for s in range(1, 80):
		var a := _fight(LillomonMonster.new("liebarro", 10), LillomonMonster.new("latacol", 10), false, s)
		a.turn(LillomonTechniques.REST)
		assert_true(a.mine.primed, "a rest winds the next hit up")
		for e: Dictionary in a.turn("embestida:0"):
			if e.type == "technique" and e.who == "mine" and not e.crit:
				assert_true(e.get("primed", false))
				rested += e.damage
		assert_false(a.mine.primed, "and it is spent on that hit")
		var b := _fight(LillomonMonster.new("liebarro", 10), LillomonMonster.new("latacol", 10), false, s)
		for e: Dictionary in b.turn("embestida:0"):
			if e.type == "technique" and e.who == "mine" and not e.crit:
				plain += e.damage
	assert_almost_eq(float(rested) / plain, LillomonTechniques.REST_BOOST, 0.2)


func test_a_creature_that_comes_in_takes_the_hit_as_one_resting() -> void:
	var covered := 0
	var bare := 0
	for s in range(1, 80):
		var a := _fight([LillomonMonster.new("latacol", 20), LillomonMonster.new("liebarro", 20)], LillomonMonster.new("liebarro", 20), false, s)
		for e: Dictionary in a.turn(LillomonBattle.SWITCH + "1"):
			if e.type == "technique" and e.who == "foe" and not e.crit:
				covered += e.damage
		var b := _fight(LillomonMonster.new("liebarro", 20), LillomonMonster.new("liebarro", 20), false, s)
		for e: Dictionary in b.turn(LillomonBattle.at("zancadilla", 0)):
			if e.type == "technique" and e.who == "foe" and LillomonTechniques.hits(e.technique) and not e.crit:
				bare += e.damage
	assert_gt(covered, 0)
	assert_lt(float(covered) / bare, 0.75, "about the share a rest lets through")


func test_every_map_on_the_way_to_the_first_stamp_has_somebody_to_fight() -> void:
	for map: String in ["humedal", "puerto", "casco", "valleaguado", "estacion", "canada", "realsitio"]:
		var trainers: Array = LillomonMaps.MAPS[map].npcs.filter(func(n: Dictionary) -> bool: return n.has("team"))
		assert_gt(trainers.size(), 0, map)
		for n: Dictionary in trainers:
			assert_gt(n.team.size(), 1, "%s brings more than one" % n.id)
	var hilaria: Dictionary = LillomonMaps.npc("realsitio", "hilaria")
	assert_eq(hilaria.team.size(), 3, "the leader brings three")


func test_a_technique_s_page_says_what_its_state_does_in_a_whole_phrase() -> void:
	var texts := LillomonTexts.new()
	var who := LillomonMonster.new("acequion", 40)
	for language: String in ["es", "en"]:
		texts.language = language
		var sure: String = LillomonWidgets.technique_about("rociada", who, texts)
		assert_string_contains(sure, texts.t("tech_state_sure") % [texts.t("state_empapado"), texts.t("state_does_empapado")])
		assert_false(sure.contains("100 %"), "a sure state gives no odds: %s" % sure)
		var maybe: String = LillomonWidgets.technique_about("chorro", who, texts)
		assert_true(maybe.contains("%"), "a chance is still given as one: %s" % maybe)
		for state: String in LillomonTechniques.STATES:
			assert_false((texts.t("tech_state") % ["x", "y", texts.t("state_does_" + state)]).contains(": it it "), state)
	texts.language = "en"
	for state: String in LillomonTechniques.STATES:
		var does: String = texts.t("state_does_" + state)
		assert_true(does.begins_with("it ") or does.begins_with("its ") or does.begins_with("the "), "%s has its own subject: %s" % [state, does])
	for temper: String in LillomonElements.TEMPERAMENTS:
		assert_ne(texts.t("temper_is_" + temper), "temper_is_" + temper)
	assert_string_contains(texts.t("mascot_temper") % ["Parlotín", texts.t("temper_is_madrugador")], "is an early bird")
	var names := {}
	for don: String in ["sacudida"]:
		names[texts.t("don_" + don)] = true
	texts.language = "es"
	for id: String in LillomonTechniques.FAMILIES:
		for r in LillomonTechniques.RANK_LEVELS.size():
			assert_ne(LillomonTechniques.label(id, r, "es"), texts.t("don_sacudida"), "a technique and a don do not share a name")


## A game as phones hold it, past the rival's first fight.
func _kept_game(changes := {}) -> Dictionary:
	var kept := {"version": 6, "hero": "chica", "party": [{"species": "cangrillo", "level": 5, "hp": 9, "aliento": 4, "xp": 12}],
		"bag": {"pipas": 1}, "money": 7, "stamps": [], "captures": 1, "flags": {"starter": "cangrillo", "rival": true},
		"map": "humedal", "x": 10, "y": 2, "rest": ["", 0, 0], "difficulty": "normal"}
	kept.merge(changes, true)
	return kept


func test_a_game_left_in_the_first_scene_gets_what_it_lacked_once() -> void:
	for version in [1, 3, 5, 6]:
		var save := LillomonSave.from_dict(_kept_game({"version": version, "flags": {"starter": "cangrillo"}, "captures": 3}))
		assert_true(save.mend(), "version %d" % version)
		assert_eq(save.goal()[0], "goal_rival", "the story goes on, with the creatures already caught")
		assert_eq(save.bag, {"pipas": 6, "bocata": 3, "cantimplora": 2}, "the first bag on top of what it had")
		assert_eq(save.money, 7 + LillomonSave.POCKET_MONEY)
		assert_eq(save.lead().hp, save.lead().max_hp())
		assert_eq([save.map, save.at], ["humedal", Vector2i(10, 2)], "where it was")
		var again := LillomonSave.from_dict(save.to_dict())
		assert_false(again.mend(), "and only once")
		assert_eq(again.to_dict(), save.to_dict())


func test_a_leader_beaten_without_a_stamp_gives_it_on_opening_the_game_once() -> void:
	var save := LillomonSave.from_dict(_kept_game({"flags": {"rival": true, "rematch": true, "sanfer": true, "beat_hilaria": true}}))
	assert_eq(save.goal()[0], "goal_stamp", "stuck: she does not fight again")
	assert_true(save.mend())
	assert_eq(save.stamps, ["pano"])
	assert_eq(save.money, 7, "coins cannot be told apart from paid ones, so none are given")
	assert_eq(save.goal()[0], "goal_mejorada")
	assert_false(LillomonSave.from_dict(save.to_dict()).mend())


func test_a_game_saved_with_its_whole_team_down_opens_healed_where_it_last_rested() -> void:
	var down := [{"species": "cangrillo", "level": 5, "hp": 0}, {"species": "ciguin", "level": 4, "hp": 0}]
	var save := LillomonSave.from_dict(_kept_game({"party": down}))
	assert_true(save.mend())
	assert_false(save.worn_out())
	assert_eq([save.map, save.at], LillomonMaps.HOME, "at home when it never rested")
	save = LillomonSave.from_dict(_kept_game({"party": down, "rest": ["realsitio", 20, 16]}))
	assert_true(save.mend())
	assert_eq([save.map, save.at], ["realsitio", Vector2i(20, 16)])


func test_a_healthy_game_is_never_mended() -> void:
	var healthy := {
		"nobody yet": _kept_game({"party": [], "flags": {}}),
		"never played": {},
		"an old one": _kept_game({"version": 1}),
		"before the leader": _kept_game({"flags": {"rival": true, "rematch": true, "beat_aprendiz_1": true}}),
		"stamped": _kept_game({"flags": {"rival": true, "beat_hilaria": true}, "stamps": ["pano"]}),
		"champion": _kept_game({"flags": {"rival": true, "beat_luisin": true}}),
		"one down": _kept_game({"party": [{"species": "cangrillo", "level": 5, "hp": 0}, {"species": "ciguin", "level": 4}]}),
	}
	for which: String in healthy:
		var save := LillomonSave.from_dict(healthy[which])
		var before := save.to_dict().duplicate(true)
		assert_false(save.mend(), which)
		assert_eq(save.to_dict(), before, which)


func test_a_game_on_hold_is_stored_as_it_was_until_it_is_released() -> void:
	var path := "user://test_lillomon_hold.cfg"
	var save := LillomonSave.from_dict(_kept_game())
	var before := save.to_dict().duplicate(true)
	save.hold()
	save.lead().gain(500)
	save.give({"bocata": 2})
	save.flags["rematch"] = true
	save.money = 900
	save.hold()
	save.played = 60.0
	save.store(path)
	before.played = 60
	assert_eq(LillomonSave.load_from(path).to_dict(), before, "all but the time played, which goes on")
	save.release()
	save.store(path)
	assert_eq(LillomonSave.load_from(path).to_dict(), save.to_dict())
	LilloSettings.wipe(path)


func test_a_foe_and_the_player_may_change_creature_on_the_same_turn() -> void:
	for seed_value in range(1, 20):
		var party := [LillomonMonster.new("cardillo", 12), LillomonMonster.new("chispin", 12)]
		var foes := [LillomonMonster.new("liebarro", 12), LillomonMonster.new("madejo", 12)]
		var battle := LillomonBattle.new(party, foes, false, seed_value)
		battle.set_up("normal", true, 0)
		assert_not_null(battle._foe_answer(), "it means to change against the plant")
		party.reverse()
		var events := battle.turn(LillomonBattle.SWITCH + "0")
		assert_eq(events.map(func(e: Dictionary) -> String: return e.type + ":" + str(e.get("who", ""))).slice(0, 2), ["switch:mine", "switch:foe"])
		assert_eq(battle.foe, foes[1], "the one it set out to send")
		assert_false(battle.turn(LillomonTechniques.REST).is_empty(), "and the fight goes on")


## Plays fights between random teams with random choices, all from one seed, and returns the
## faults found in the rules: what -> how many times.
func _random_fights(fights: int, seed_value: int) -> Dictionary:
	var dice := RandomNumberGenerator.new()
	dice.seed = seed_value
	var species: Array = LillomonBestiary.SPECIES.keys()
	var faults := {}
	var fault := func(what: String) -> void: faults[what] = int(faults.get(what, 0)) + 1
	var team := func(size: int, top: int) -> Array:
		var out: Array = []
		for i in size:
			var m := LillomonMonster.new(species[dice.randi() % species.size()], dice.randi_range(2, top))
			m.temperament = LillomonElements.TEMPERAMENTS.keys()[dice.randi() % 3]
			if dice.randf() < 0.4:
				m.train()
			out.append(m)
		return out
	for n in fights:
		var wild := dice.randf() < 0.3
		var party: Array = team.call(dice.randi_range(1, 5), 50)
		var foes: Array = team.call(1 if wild else dice.randi_range(1, 6), 60)
		var bag := {}
		for item: String in LillomonItems.ORDER:
			bag[item] = dice.randi_range(0, 2)
		var battle := LillomonBattle.new(party, foes, wild, dice.randi() + 1, bag)
		battle.set_up(LillomonBattle.DIFFICULTY.keys()[dice.randi() % 3], not wild and dice.randf() < 0.5, dice.randi_range(0, 2))
		var turns := 0
		while not battle.over():
			turns += 1
			if turns > 400:
				fault.call("a fight that does not end")
				break
			var choice := _random_choice(battle, dice)
			battle.turn(choice)
			if battle.foe == null or battle.mine == null:
				fault.call("nobody out after " + choice)
				break
			if LillomonBattle._all_down(party) and LillomonBattle._all_down(foes):
				fault.call("both sides down")
			for m: LillomonMonster in party + foes:
				if m.hp < 0 or m.hp > m.max_hp() or m.aliento < 0 or m.aliento > m.max_aliento():
					fault.call("health or breath out of range after " + choice)
			if not battle.over() and battle.yielded == null:
				if battle.mine.fainted() and not battle.must_switch:
					fault.call("a fallen creature out and no change asked")
				if battle.foe.fainted():
					fault.call("a fallen foe still out")
		if battle.over() and battle.rewards().any(func(share: Array) -> bool: return share[1] < 0):
			fault.call("a reward under nothing")
	return faults


func _random_choice(battle: LillomonBattle, dice: RandomNumberGenerator) -> String:
	if battle.yielded != null:
		return LillomonBattle.LEAVE if dice.randf() < 0.3 or battle.treats().is_empty() else LillomonBattle.ITEM + battle.treats()[0]
	if battle.must_switch:
		var able := range(battle.party.size()).filter(func(i: int) -> bool: return not battle.party[i].fainted())
		return LillomonBattle.SWITCH + str(able[dice.randi() % able.size()])
	var roll := dice.randf()
	if roll < 0.6:
		var known: Array = battle.mine.techniques()
		return LillomonBattle.at(known[dice.randi() % known.size()], dice.randi_range(0, 2))
	if roll < 0.72:
		return LillomonTechniques.REST
	if roll < 0.87:
		return LillomonBattle.SWITCH + str(dice.randi() % battle.party.size())
	return LillomonBattle.ITEM + LillomonItems.ORDER[dice.randi() % LillomonItems.ORDER.size()]


func test_random_fights_never_break_the_rules() -> void:
	assert_eq(_random_fights(600, 12345), {})


func test_a_page_reads_both_elements_of_a_creature_together() -> void:
	for element: String in LillomonElements.BEATS:
		assert_eq_deep(LillomonElements.loses_to([element]), LillomonElements.BEATS.keys().filter(
			func(e: String) -> bool: return LillomonElements.BEATS[e].has(element)))
	assert_eq(LillomonBestiary.elements("campanaria"), ["viento", "luz"])
	assert_eq(LillomonElements.beats(["viento", "luz"]), ["tierra", "oscuridad"], "what either of them beats")
	assert_eq(LillomonElements.loses_to(["viento", "luz"]), ["roca", "oscuridad"])
	assert_eq(LillomonElements.loses_to(["agua", "planta"]).has("rayo"), LillomonElements.against("rayo", ["agua", "planta"]) > 1.0 + LillomonElements.EVEN,
		"one element may cover the other")


func test_an_erased_game_does_not_come_back_from_the_backup() -> void:
	var path := "user://test_lillomon_erased.cfg"
	LilloSettings.wipe(path)
	LilloSettings.settled = 0.0
	var save := LillomonSave.from_dict(_kept_game())
	save.store(path)
	save.store(path)
	LillomonSave.erase(path)
	LilloSettings.settled = 30.0
	DirAccess.remove_absolute(path)
	assert_false(LillomonSave.load_from(path).started())
	LilloSettings.wipe(path)


## A fight at its end: one creature a side out, `mine` and `theirs` points of health left.
func _last_blow(species: String, mine: int, foe_species: String, theirs: int) -> LillomonBattle:
	var a := LillomonMonster.new(species, 40)
	var b := LillomonMonster.new(foe_species, 40)
	a.hp = mine
	b.hp = theirs
	return LillomonBattle.new([a], [b], false, 1)


func test_the_recoil_of_the_blow_that_wins_leaves_its_user_standing() -> void:
	var battle := _last_blow("hornazo", 2, "cardonal", 40)
	battle.mine.choose(["fogonazo"])
	var events := []
	while not battle.foe.fainted():
		battle.mine.hp = 2
		battle.mine.aliento = battle.mine.max_aliento()
		battle._act("mine", battle.mine, battle.foe, "fogonazo", events)
	assert_eq(battle.mine.hp, 1, "it holds on")
	assert_false(events[-1].user_fainted)
	assert_true(battle.won())


func test_the_recoil_of_the_foe_s_winning_blow_leaves_it_standing_too() -> void:
	var foe := LillomonMonster.new("hornazo", 40)
	foe.choose(["fogonazo"])
	var mine := LillomonMonster.new("cardonal", 40)
	mine.hp = 40
	foe.hp = 2
	var battle := LillomonBattle.new([mine], [foe], false, 1)
	var events := []
	while not mine.fainted():
		battle._act("foe", foe, mine, "fogonazo", events)
		foe.aliento = foe.max_aliento()
		if not mine.fainted():
			foe.hp = 2
	assert_eq(foe.hp, 1)
	assert_true(battle.over())
	assert_false(battle.won(), "and it is still a loss")


func test_a_burn_never_takes_the_last_one_standing_once_the_fight_is_decided() -> void:
	for side in ["mine", "foe"]:
		var battle := _last_blow("cardonal", 5, "cardonal", 5)
		var stands: LillomonMonster = battle.get(side)
		var fallen: LillomonMonster = battle.foe if side == "mine" else battle.mine
		stands.state = "quemado"
		stands.state_turns = 3
		fallen.hp = 0
		var events := []
		battle._end_of_turn(events)
		assert_eq(stands.hp, 1, side)
		assert_eq(battle.won(), side == "mine", side)
		assert_false(events[0].fainted)


func test_when_both_last_ones_burn_the_foe_falls_first_and_the_player_wins() -> void:
	var battle := _last_blow("cardonal", 1, "cardonal", 1)
	for m: LillomonMonster in [battle.mine, battle.foe]:
		m.state = "quemado"
		m.state_turns = 3
	var events := []
	battle._end_of_turn(events)
	assert_eq(events.filter(func(e: Dictionary) -> bool: return e.type == "tick").map(func(e: Dictionary) -> String: return e.who), ["foe", "mine"])
	assert_true(battle.won())
	assert_eq(battle.mine.hp, 1)


func test_recoil_and_burns_still_knock_out_while_the_fight_goes_on() -> void:
	var tired := LillomonMonster.new("hornazo", 40)
	tired.hp = 2
	tired.choose(["fogonazo"])
	var bench := LillomonMonster.new("cardonal", 40)
	for undecided in [true, false]:
		# With another foe to come, or with somebody on the bench, the blow costs what it costs.
		var foes := [LillomonMonster.new("cardonal", 40), LillomonMonster.new("cardonal", 40)] if undecided else [LillomonMonster.new("cardonal", 40)]
		foes[0].hp = 60
		var battle := LillomonBattle.new([tired] if undecided else [tired, bench], foes, false, 1)
		var events := []
		while not foes[0].fainted():
			tired.hp = 2
			tired.aliento = tired.max_aliento()
			battle._act("mine", tired, foes[0], "fogonazo", events)
		assert_true(tired.fainted())
	var burning := _last_blow("cardonal", 1, "cardonal", 50)
	burning.mine.state = "quemado"
	burning.mine.state_turns = 3
	burning._end_of_turn([])
	assert_true(burning.mine.fainted(), "a burn loses a fight that nobody had won")


func test_a_rematch_a_day_whatever_the_clock_does() -> void:
	var save := LillomonSave.from_dict(_kept_game({"flags": {"rival": true, "beat_pescador": true}}))
	assert_false(save.rematch_due(100), "not before the stamp")
	save.stamps = ["pano"]
	assert_true(save.rematch_due(100))
	save.win_rematch(100)
	assert_false(save.rematch_due(100), "one a day")
	for back in [99, 95, 40]:
		assert_false(save.rematch_due(back), "a clock put back gives none")
	assert_false(save.rematch_due(100), "nor does putting it right the same day")
	assert_true(save.rematch_due(101))
	# Far ahead, a rematch won there, and the clock put right.
	save.win_rematch(9000)
	assert_false(save.rematch_due(101), "the day it is put right")
	save = LillomonSave.from_dict(save.to_dict())
	assert_true(save.rematch_due(102), "the day after they are back")
	save.win_rematch(102)
	assert_false(save.rematch_due(102))
	assert_true(save.rematch_due(103), "and one a day from there")
	assert_false(save.rematch_due(9000), "the day already won ahead is not won again")


func test_a_flag_that_is_not_one_reads_as_no_rematch_yet() -> void:
	for odd in [7, "x", [], null]:
		var save := LillomonSave.from_dict(_kept_game({"stamps": ["pano"], "flags": {"rival": true, "beat_pescador": true, "daily_rematch": odd}}))
		assert_true(save.rematch_due(5))
		assert_eq(save.rematch_with(5), "pescador")


func test_the_beaten_trainers_take_turns_and_today_s_is_the_same_all_day() -> void:
	var save := LillomonSave.from_dict(_kept_game({"stamps": ["pano"]}))
	assert_eq(save.rematch_with(1), "", "nobody beaten")
	save.flags["beat_hilaria"] = true
	save.flags["beat_luisin"] = true
	assert_eq(save.rematch_with(2), "", "neither a leader nor the champion")
	var ids: Array = LillomonMaps.trainers().keys()
	assert_eq(ids.size(), 282)
	assert_false(ids.has("hilaria") or ids.has("luisin") or ids.has("rival"))
	save.flags["beat_revisor"] = true
	for day in range(3, 30):
		assert_eq(save.rematch_with(day), "revisor")
	for id: String in ids:
		save.flags["beat_" + id] = true
	assert_eq(save.rematch_with(29), "revisor", "beating somebody else moves nothing today")
	assert_eq(LillomonSave.from_dict(save.to_dict()).rematch_with(29), "revisor", "nor does opening the game again")


func test_nobody_asks_two_days_running_while_there_is_another() -> void:
	var ids: Array = LillomonMaps.trainers().keys()
	for many in [1, 2, 9, 12]:
		var save := LillomonSave.from_dict(_kept_game({"stamps": ["pano"]}))
		# The last ones by their ids, so the first are the ones missing.
		for id: String in ids.slice(-many):
			save.flags["beat_" + id] = true
		var asked := []
		for day in range(20440, 20470):
			asked.append(save.rematch_with(day))
			save = LillomonSave.from_dict(save.to_dict().duplicate(true))
			assert_eq(save.rematch_with(day), asked[-1], "the same after opening the game again")
		for i in range(1, asked.size()):
			assert_true(many == 1 or asked[i] != asked[i - 1], "%d beaten, day %d: %s" % [many, i, asked[i]])
		for id: String in ids.slice(-many):
			assert_between(asked.count(id), 30 / many, 30 / many + 1, "%d beaten: %s has as many days as the rest" % [many, id])


func test_a_rematch_team_stands_a_level_under_the_player_s_best_and_never_under_its_first() -> void:
	var first := [["ciguin", 4], ["latacol", 3]]
	assert_eq(LillomonMaps.rematch_team(first, 12), [["cigona", 11], ["latacol", 10]], "grown on the way")
	assert_eq(LillomonMaps.rematch_team(first, 5), first)
	assert_eq(LillomonMaps.rematch_team(first, 2), first)
	for id: String in LillomonMaps.trainers():
		var team: Array = LillomonMaps.npc(LillomonMaps.trainers()[id], id).team
		for best in [10, 24, 50]:
			var levels := LillomonMaps.rematch_team(team, best).map(func(m: Array) -> int: return m[1])
			assert_eq(levels.max(), maxi(best - 1, team.map(func(m: Array) -> int: return m[1]).max()), "%s at %d" % [id, best])


func test_the_signatures_of_the_second_and_third_stamps_do_what_their_cards_say() -> void:
	var wall := func() -> LillomonMonster: return LillomonMonster.new("murallon", 40)
	var roast := LillomonMonster.new("castanazo", 40)
	roast.choose(["magosto"])
	roast.hp = roast.max_hp() / 2
	_fight(roast, LillomonMonster.new("cardonal", 20)).turn(LillomonBattle.at("magosto", 2))
	assert_gt(roast.hp, roast.max_hp() / 2, "Magosto heals its user")
	var olive := LillomonMonster.new("olivarro", 40)
	olive.choose(["vareo"])
	var thrash := _fight(olive, wall.call())
	thrash.turn(LillomonBattle.at("vareo", 2))
	assert_lt(int(thrash.foe.stages.get("defence", 0)), 0, "Vareo lowers the foe's defence")
	var duck := LillomonMonster.new("anadon", 40)
	duck.choose(["chapoteo"])
	_fight(duck, wall.call()).turn(LillomonBattle.at("chapoteo", 2))
	assert_gt(int(duck.stages.get("speed", 0)), 0, "Aguadilla raises its own speed")
	var magpie := LillomonMonster.new("urracero", 40)
	magpie.choose(["rapina"])
	var raid := _fight(magpie, wall.call())
	var breath: int = raid.foe.aliento
	raid.turn(LillomonBattle.at("rapina", 2))
	assert_lt(raid.foe.aliento, breath - 5, "Rapiña takes breath from the foe beyond what its own turn cost")
	var swift := LillomonMonster.new("vencejet", 40)
	swift.choose(["rasante"])
	swift.stages["speed"] = -2
	var events: Array = _fight(swift, LillomonMonster.new("campanaria", 40)).turn(LillomonBattle.at("rasante", 2))
	assert_eq(events.filter(func(e: Dictionary) -> bool: return e.type == "technique")[0].who, "mine", "Rasante goes first")
	var cat := LillomonMonster.new("tejagato", 40)
	cat.choose(["gatuperio"])
	var mischief := _fight(cat, wall.call())
	mischief.turn(LillomonBattle.at("gatuperio", 2))
	assert_lt(int(mischief.foe.stages.get("attack", 0)), 0, "Gatuperio lowers the foe's attack")
	assert_eq(LillomonTechniques.FAMILIES.almenazo.get("state", ""), "aturdido", "Almenazo may stun")
	assert_gt(float(LillomonTechniques.FAMILIES.somierazo.get("pounce", 1.0)), 1.0, "Somierazo hits harder what is already in a state")
	for id: String in ["magosto", "vareo", "chapoteo", "rapina", "somierazo", "almenazo", "rasante", "gatuperio"]:
		assert_eq(LillomonTechniques.signature(str(LillomonTechniques.FAMILIES[id].of)), id)


func test_the_gift_box_grows_into_a_lion_no_stronger_than_the_other_last_forms() -> void:
	assert_eq(LillomonBestiary.grown("regalin", 15), "regalin")
	assert_eq(LillomonBestiary.grown("regalin", 16), "lazileo")
	assert_eq(LillomonBestiary.grown("regalin", 34), "navileon")
	var sum := func(id: String) -> int:
		var d: Dictionary = LillomonBestiary.SPECIES[id]
		return d.hp + d.attack + d.defence + d.speed
	assert_lt(sum.call("regalin"), sum.call("lazileo"))
	assert_lt(sum.call("lazileo"), sum.call("navileon"))
	for first: String in LillomonBestiary.STARTERS:
		assert_lte(sum.call("navileon"), sum.call(LillomonBestiary.grown(first, LillomonMonster.MAX_LEVEL)), "no stronger than %s's last form" % first)
	assert_eq(LillomonTechniques.signature("navileon"), "espumillon")
	assert_eq(LillomonTechniques.FAMILIES.espumillon.state, "deslumbrado", "the tinsel dazzles")
	for map: String in LillomonMaps.MAPS:
		for list: String in ["wild", "night", "rare"]:
			for entry: Variant in LillomonMaps.MAPS[map].get(list, []):
				assert_ne(LillomonBestiary.base_of(str(entry[0]) if entry is Array else str(entry)), "regalin", "it is not met in the grass of %s" % map)


func test_whatever_a_map_or_a_team_names_is_a_creature_of_the_game() -> void:
	for map: String in LillomonMaps.MAPS:
		for species: String in LillomonMaps.residents(map) + LillomonMaps.pool(map, 12) + LillomonMaps.pool(map, 23):
			assert_true(LillomonBestiary.SPECIES.has(species), "%s: what lives in the grass exists (%s)" % [map, species])
		for n: Dictionary in LillomonMaps.MAPS[map].npcs:
			if not n.has("team"):
				continue
			var main: GDScript = load("res://main.gd")
			var teams: Array = [LillomonMaps.rematch_team(main.team_of(n, "chispin"), 40)]
			for stamps: int in 9:
				teams.append(main.challenge_team(n, "chispin", stamps, "normal"))
			for team: Array in teams:
				for member: Array in team:
					assert_true(LillomonBestiary.SPECIES.has(member[0]), "%s brings only creatures that exist (%s)" % [n.id, member[0]])
	var beadle: Array = load("res://main.gd").challenge_team(LillomonMaps.npc("claustro", "fulgencio"), "chispin", 4, "normal")
	assert_eq(beadle.map(func(member: Array) -> String: return member[0]), ["estelilla", "cuartillo", "birretin", "incunablo"], "a leader brings the creatures written for him")
	for leader: Array in [["claustro", "fulgencio", 4], ["yeseria", "casimiro", 5]]:
		var who := LillomonMaps.npc(leader[0], leader[1])
		var usual: Array = load("res://main.gd").challenge_team(who, "chispin", leader[2], "normal")
		var gentle: Array = load("res://main.gd").challenge_team(who, "chispin", leader[2], "easy")
		assert_eq(gentle.map(func(member: Array) -> String: return member[0]), usual.map(func(member: Array) -> String: return member[0]), "%s brings the same creatures on easy" % leader[1])
		assert_eq(int(gentle.back()[1]), int(usual.back()[1]) - 1 - int(who.harder.normal.levels), "one level lower, and none of what normal adds")
	var beaten: Array = LillomonMaps.rematch_team(load("res://main.gd").team_of(LillomonMaps.npc("carcavas", "ciclista_carcavas"), "chispin"), 40)
	assert_true(beaten.any(func(member: Array) -> bool: return member[0] == "raposal"), "a beaten trainer's creature grows along its own line by level, whatever the player's own would need")


func test_a_dart_is_worth_more_nearer_the_middle_and_each_rival_has_a_hand() -> void:
	assert_eq(LillomonDarts.points(Vector2.ZERO), 50)
	assert_eq([LillomonDarts.points(Vector2(0.3, 0)), LillomonDarts.points(Vector2(0, 0.5)), LillomonDarts.points(Vector2(-0.7, 0)), LillomonDarts.points(Vector2(0, -0.95))], [25, 10, 5, 2])
	assert_eq(LillomonDarts.points(Vector2(0.8, 0.8)), 0, "off the board")
	assert_eq(LillomonDarts.mark(0.0), Vector2.ZERO, "the mark goes through the middle")
	var furthest := 0.0
	var crossings := 0
	var before := 1.0
	for i in 400:
		var far := LillomonDarts.mark(i * 0.025).length()
		furthest = maxf(furthest, far)
		if far < 0.12 and before >= 0.12:
			crossings += 1
		before = far
	assert_gt(furthest, 1.0, "and past the edge, where a dart is lost")
	assert_gt(crossings, 5, "it comes back to the middle again and again")
	assert_eq(LillomonDarts.rival_points("primo_ruben", 0.0), 50)
	assert_eq(LillomonDarts.rival_points("primo_ruben", 0.999), 0)
	var sums := {}
	var lost := {}
	for rival: String in LillomonDarts.HANDS:
		sums[rival] = 0
		lost[rival] = 0
		for i in 100:
			var worth := LillomonDarts.rival_points(rival, i / 100.0)
			sums[rival] += worth
			lost[rival] += 1 if worth == 0 else 0
	assert_almost_eq(float(sums.primo_ruben), float(sums.primo_fabio), 200.0, "the two are as good as each other")
	assert_gt(lost.primo_ruben, lost.primo_fabio + 10, "one throws without looking")
	assert_lt(float(sums.primo_fabio) / 100.0, 25.0, "and a steady hand on the second ring beats either")
	assert_eq(LillomonDarts.total([50, 25, 0]), 75)


func test_the_trust_a_kind_gained_is_spent_when_one_of_it_joins() -> void:
	var save := LillomonSave.new()
	save.feed("liebarro")
	save.feed("liebarro")
	save.feed("ciguin")
	assert_eq(save.fed("liebarro"), 2)
	save.keep(LillomonMonster.new("liebarro", 3))
	assert_eq([save.fed("liebarro"), save.fed("ciguin")], [0, 1], "the next one of its kind starts from nothing, and no other kind loses any")


func test_a_level_asks_for_more_each_time_up_to_a_point_and_the_same_from_there() -> void:
	var knee := LillomonMonster.XP_KNEE
	for level in range(1, LillomonMonster.MAX_LEVEL):
		var step := LillomonMonster.xp_to_leave(level + 1) - LillomonMonster.xp_to_leave(level)
		assert_gt(step, 0, "level %d asks for more than the one before" % (level + 1))
		if level < knee:
			assert_eq(LillomonMonster.xp_to_leave(level), 10 + 2 * level * level, "below the bend, the square of the level")
		else:
			assert_eq(step, 2 * knee, "from the bend on, the same more each level")
	assert_gt(knee, 0)
	assert_lt(knee, LillomonMonster.MAX_LEVEL)


func test_on_gentle_a_foe_hits_softer_and_the_player_as_hard_as_ever() -> void:
	assert_lt(float(LillomonBattle.DIFFICULTY.easy.foe_hits), 1.0)
	assert_eq([float(LillomonBattle.DIFFICULTY.normal.foe_hits), float(LillomonBattle.DIFFICULTY.hard.foe_hits)], [1.0, 1.0])
	var compared := 0
	for seed in range(1, 40):
		var dealt := {}
		for who: String in ["foe", "mine"]:
			for difficulty: String in ["normal", "easy"]:
				var battle := _fight(LillomonMonster.new("murallon", 40), LillomonMonster.new("murallon", 40), false, seed)
				battle.set_up(difficulty)
				var events := []
				var actor: LillomonMonster = battle.foe if who == "foe" else battle.mine
				var target: LillomonMonster = battle.mine if who == "foe" else battle.foe
				battle._act(who, actor, target, actor.techniques().filter(func(t: String) -> bool: return LillomonTechniques.hits(t))[0], events)
				dealt[who + difficulty] = -1 if events[0].crit or events[0].missed else int(events[0].damage)
		if dealt.values().has(-1):
			continue
		compared += 1
		assert_eq(dealt.foeeasy, maxi(1, int(dealt.foenormal * float(LillomonBattle.DIFFICULTY.easy.foe_hits))), "the foe's hit is softened on gentle (seed %d)" % seed)
		assert_eq(dealt.mineeasy, dealt.minenormal, "the player's is not")
	assert_gt(compared, 10)


func test_the_mascot_s_forms_and_the_wayfarers_stand_where_their_place_in_the_game_puts_them() -> void:
	var sum := func(id: String) -> int:
		var d: Dictionary = LillomonBestiary.SPECIES[id]
		return d.hp + d.attack + d.defence + d.speed
	var starters_least := 9999
	for first: String in LillomonBestiary.STARTERS:
		starters_least = mini(starters_least, sum.call(LillomonBestiary.grown(first, LillomonMonster.MAX_LEVEL)))
	var ordinary_most := 0
	for id: String in LillomonBestiary.SPECIES:
		if not LillomonBestiary.towers(id):
			ordinary_most = maxi(ordinary_most, sum.call(id))
	for id: String in ["pregonal", "siestal", "verbenal"]:
		assert_eq(sum.call(id), sum.call("pregonal"), "the mascot's three last forms are worth the same")
		assert_lt(sum.call(id), starters_least, "%s stays under the first creatures' last forms" % id)
		assert_gt(sum.call(id), sum.call("parlanchon"))
	var legends := LillomonBestiary.SPECIES.keys().filter(func(id: String) -> bool: return LillomonBestiary.legendary(id))
	assert_eq(LillomonMaps.legends().size(), 3)
	assert_eq(legends.size(), LillomonMaps.legends().size() + LillomonJousts.GIVES.size(), "the three Wayfarers and the one of the lists")
	for id: String in legends:
		assert_eq(sum.call(id), sum.call(legends[0]), "every legendary is worth the same")
		assert_gt(sum.call(id), ordinary_most, "and more than any creature met in the grass or in a team")
	assert_gt(sum.call("barbazo"), sum.call("barbillo"))


func test_a_don_wakes_at_level_40_and_does_more_from_then_on() -> void:
	var wakes := LillomonMonster.DON_WAKES
	assert_false(LillomonMonster.new("campanaria", wakes - 1).awake())
	assert_true(LillomonMonster.new("campanaria", wakes).awake())
	for level: int in [wakes - 1, wakes]:
		var awake := level >= wakes
		var bellows := LillomonMonster.new("campanaria", level)
		bellows.aliento = 0
		_fight(bellows, LillomonMonster.new("cardillo", 9), false, 3).turn(LillomonTechniques.REST)
		assert_eq(bellows.aliento, int(ceil(bellows.max_aliento() * LillomonTechniques.REST_SHARE)) + LillomonTechniques.BREATH + (2 if awake else 1), "bellows at %d" % level)
		var sleeper := LillomonMonster.new("sedalia", level)
		var nap := _fight(sleeper, LillomonMonster.new("latacol", 2), false, 3)
		var filled := 0
		for rest in 3:
			sleeper.aliento = 0
			nap.turn(LillomonTechniques.REST)
			filled += int(sleeper.aliento == sleeper.max_aliento())
		assert_eq(filled, 2 if awake else 1, "siesta at %d: that many rests fill the bar" % level)
		var starter := LillomonMonster.new("hornazo", level)
		starter.choose(["ascua"])
		var opened := _fight(starter, LillomonMonster.new("murallon", 60), false, 3)
		var free := 0
		for turn in 3:
			free += int(LillomonBattle.cost(starter, "ascua", 0) == 0)
			opened.turn("ascua:0")
		assert_eq(free, 2 if awake else 1, "head start at %d: that many techniques are free" % level)
		var proud := LillomonMonster.new("pregonal", level)
		var other := LillomonMonster.new("ciguin", 9)
		proud.temperament = "madrugador"
		other.temperament = "siestero"
		assert_almost_eq(LillomonBattle.temper(proud, other), 1.0 + (LillomonElements.TEMPER - 1.0) * (3.0 if awake else 2.0), 0.001, "character at %d" % level)
		var burnt := false
		for seed in range(1, 300):
			var burner := LillomonMonster.new("hornazo", 30)
			burner.choose(["ascua"])
			var thistle := LillomonMonster.new("cardonal", level)
			_fight(burner, thistle, false, seed)._act("mine", burner, thistle, "ascua", [])
			if thistle.state == "quemado":
				assert_eq(thistle.state_turns, maxi(1, LillomonTechniques.STATES.quemado.turns - (2 if awake else 1)), "shake-off at %d" % level)
				burnt = true
				break
		assert_true(burnt, "the thistle never burnt")
		var slowed := LillomonMonster.new("murallon", level)
		var tripper := LillomonMonster.new("sedalia", 30)
		tripper.choose(["zancadilla", "embestida", "pincho"])
		assert_true(tripper.techniques().has("zancadilla"))
		var events := []
		for seed in range(1, 40):
			events = []
			_fight(tripper, slowed, false, seed)._act("mine", tripper, slowed, "zancadilla", events)
			if not events[0].missed:
				break
		assert_eq(int(slowed.stages.get("speed", 0)), 0 if awake else -1, "steadfast at %d: its speed is lowered only while its don sleeps" % level)
		assert_eq(events.any(func(e: Dictionary) -> bool: return e.type == "maxed" and e.get("held", false)), awake, "and the fight says so")
		var told := false
		var muddy := false
		for seed in range(1, 200):
			var muddied := LillomonMonster.new("murallon", level)
			var mud: Array = []
			var slinger := LillomonMonster.new("somierana", 30)
			slinger.choose(["lodazo"])
			_fight(slinger, muddied, false, seed)._act("mine", slinger, muddied, "lodazo", mud)
			told = told or mud.any(func(e: Dictionary) -> bool: return e.type == "maxed" and e.get("held", false))
			muddy = muddy or int(muddied.stages.get("speed", 0)) < 0
		assert_eq(told, awake, "a hit that would slow it says so too at %d" % level)
		assert_eq(muddy, not awake, "and slows it only while its don sleeps")
		var wary := _fight(LillomonMonster.new("murallon", level), tripper, false, 1)
		wary.foe.hp = wary.foe.max_hp()
		var tried := false
		for turn in 60:
			tried = tried or wary._foe_tactic() == "zancadilla"
		assert_eq(tried, not awake, "a foe does not spend a turn tripping one it cannot slow (%d)" % level)
	var let_through := {}
	for level: int in [wakes - 1, wakes]:
		var taken := 0
		for seed in range(1, 60):
			var resting := LillomonMonster.new("acequion", level)
			var fight := _fight(resting, LillomonMonster.new("barrizal", 40), false, seed)
			fight.rules = {"foe_best": 1.0, "leader": 0, "bocatas": 0}
			for e in fight.turn(LillomonTechniques.REST):
				if e.type == "technique" and e.who == "foe" and not e.missed and not e.crit:
					taken += e.damage * 1000 / resting.max_hp()
		let_through[level] = taken
	assert_lt(let_through[wakes], let_through[wakes - 1] * 0.8, "a shell awake lets less of a hit through while it rests")
	for language: String in ["es", "en"]:
		var words := LillomonTexts.for_language(language)
		for don: String in LillomonBestiary.DONS:
			assert_ne(words.t("don_about_%s_awake" % don), words.t("don_about_" + don), "%s says what it does awake (%s)" % [don, language])
			assert_false(words.t("don_about_%s_awake" % don).begins_with("don_about"), don + " " + language)


func test_a_creature_in_its_hour_gets_one_more_breath_a_turn_whoever_s_it_is() -> void:
	assert_eq([0, 5, 6, 13, 14, 19, 20, 23].map(LillomonElements.of_hour),
		["trasnochador", "trasnochador", "madrugador", "madrugador", "siestero", "siestero", "trasnochador", "trasnochador"])
	var early := LillomonMonster.new("cardillo", 20)
	early.temperament = "madrugador"
	var late := LillomonMonster.new("latacol", 20)
	late.temperament = "trasnochador"
	for pair: Array in [[early, late], [late, early]]:
		var battle := _fight(pair[0], pair[1])
		assert_eq(battle.breath_a_turn(early), LillomonTechniques.BREATH, "with no hour told nothing is added")
		battle.in_hour = "madrugador"
		assert_eq(battle.breath_a_turn(early), LillomonTechniques.BREATH + LillomonBattle.HOUR_BREATH, "in its hour, mine or the foe's")
		assert_eq(battle.breath_a_turn(late), LillomonTechniques.BREATH, "and not out of it")
	var battle := _fight(early, late)
	battle.in_hour = "madrugador"
	early.aliento = 0
	late.aliento = 0
	battle.turn(LillomonTechniques.REST)
	assert_eq(early.aliento, int(ceil(early.max_aliento() * LillomonTechniques.REST_SHARE)) + LillomonTechniques.BREATH + LillomonBattle.HOUR_BREATH)
	var told := {"tip_breath": true, "tip_rest": true, "tip_arrow": true, "tip_rank": true}
	assert_eq(LillomonTips.next(battle, told), "tip_hour", "the first fight in its hour says so")
	battle.in_hour = "siestero"
	assert_eq(LillomonTips.next(battle, told), "", "and no other")


func test_the_mask_takes_breath_with_the_first_hit_of_the_creature_that_opens_the_fight_and_no_other() -> void:
	var first := LillomonMonster.new("lagarroca", 30)
	var second := LillomonMonster.new("ciguin", 30)
	var foe := LillomonMonster.new("latacol", 28)
	var battle := _fight([first, second], foe, false, 4)
	battle.mask = true
	var move: String = first.techniques().filter(func(t: String) -> bool: return LillomonTechniques.hits(t))[0]
	var before := foe.aliento
	var masked: Array = []
	for i in 6:
		before = foe.aliento
		masked = battle.turn(move).filter(func(e: Dictionary) -> bool: return e.type == "drain" and e.get("mask", false))
		if not masked.is_empty():
			break
	assert_eq(masked.size(), 1, "the first hit that lands takes breath")
	assert_eq(masked[0].who, "foe")
	assert_eq(masked[0].amount, mini(before, LillomonBattle.mask_takes(foe)))
	assert_eq(LillomonBattle.mask_takes(foe), foe.max_aliento() / 4, "a quarter of the foe's whole breath")
	assert_eq(LillomonBattle.mask_takes(LillomonMonster.new("latacol", 2)), LillomonBattle.MASK_DRAIN, "and never under four")
	var again: Array = battle.turn(move).filter(func(e: Dictionary) -> bool: return e.type == "drain" and e.get("mask", false))
	assert_true(again.is_empty(), "once a fight")
	var plain := _fight(LillomonMonster.new("lagarroca", 30), LillomonMonster.new("latacol", 28), false, 4)
	assert_true(plain.turn(move).filter(func(e: Dictionary) -> bool: return e.type == "drain").is_empty(), "nothing without the mask")
	var late := _fight([LillomonMonster.new("lagarroca", 30), LillomonMonster.new("ciguin", 30)], LillomonMonster.new("latacol", 28), false, 4)
	late.mask = true
	late.turn(LillomonBattle.SWITCH + "1")
	var bench: LillomonMonster = late.mine
	var other: String = bench.techniques().filter(func(t: String) -> bool: return LillomonTechniques.hits(t))[0]
	assert_true(late.turn(other).filter(func(e: Dictionary) -> bool: return e.get("mask", false)).is_empty(), "only the creature that opened the fight")


func test_mangazo_takes_the_foe_s_breath_and_keeps_it() -> void:
	var raccoon := LillomonMonster.new("mapachorro", 40)
	assert_eq(LillomonTechniques.signature("mapachorro"), "mangazo")
	raccoon.choose(["mangazo"])
	var foe := LillomonMonster.new("acequion", 40)
	var battle := _fight(raccoon, foe, false, 4)
	raccoon.aliento = 20
	var took: Array = battle.turn("mangazo").filter(func(e: Dictionary) -> bool: return e.type == "drain" and e.who == "foe")
	assert_eq(took.size(), 1)
	assert_eq(LillomonBestiary.SPECIES.mapillo.evolves, "mapachorro")
	assert_eq(LillomonMaps.MAPS.realsitio.night, ["mapillo"])
	assert_true(LillomonMaps.MAPS.canada.night.has("mapillo"))


func test_the_lines_of_the_drove_road_and_the_wheat_live_grow_and_hit_as_written() -> void:
	for line: Array in [["vellocin", "trashumon", 33, "trashumancia"], ["mastuelo", "carlancon", 32, "carlancazo"], ["duquin", "granducon", 32, "ojosdebrasa"],
			["sisillo", "sisonazo", 28, "pedorreta"], ["taludin", "abejarrayo", 30, "avispero"]]:
		assert_eq(LillomonBestiary.grown(line[0], line[2] - 1), line[0])
		assert_eq(LillomonBestiary.grown(line[0], line[2]), line[1])
		assert_eq(LillomonTechniques.signature(line[1]), line[3])
	for home: Array in [["galiana", "vellocin"], ["avalon", "sisillo"], ["cuesta", "taludin"], ["llanos", "sisonazo"], ["riosur", "abejarrayo"]]:
		assert_true(LillomonMaps.MAPS[home[0]].wild.has(home[1]), "%s lives in %s" % [home[1], home[0]])
	for home: Array in [["galiana", "duquin"], ["cerros", "duquin"], ["carcavas", "duquin"], ["cantiles", "granducon"]]:
		assert_true(LillomonMaps.MAPS[home[0]].night.has(home[1]), "%s comes out by night in %s" % [home[1], home[0]])
	assert_eq(LillomonMaps.npc("galiana", "pastor_galiana").brings, "mastuelo")
	assert_false(LillomonBackRoom.met_wild().has("mastuelo"), "the mastiff is given, never met")
	var wild := LillomonBackRoom.met_wild().keys()
	for species: String in wild:
		assert_lte(int(LillomonBestiary.SPECIES[species].hp), int(LillomonBestiary.SPECIES.trashumon.hp), "nobody of the grass outlasts the ewe")



func test_the_meadow_hare_is_a_third_form_on_the_curve_of_the_lines_of_three() -> void:
	var sum := func(id: String) -> int:
		var d: Dictionary = LillomonBestiary.SPECIES[id]
		return d.hp + d.attack + d.defence + d.speed
	assert_eq(LillomonBestiary.line_of("liebarro"), ["liebarro", "barrizal", "praderon"])
	assert_eq([LillomonBestiary.grown("liebarro", 18), LillomonBestiary.grown("liebarro", 19), LillomonBestiary.grown("liebarro", 35), LillomonBestiary.grown("liebarro", 36)],
		["liebarro", "barrizal", "barrizal", "praderon"])
	var seconds: Array = []
	var lasts: Array = []
	var gaps: Array = []
	for first: String in LillomonBestiary.SPECIES:
		var line: Array = LillomonBestiary.line_of(first)
		if LillomonBestiary.base_of(first) != first or line.size() != 3 or LillomonBestiary.SPECIES[first].has("branches") or LillomonBestiary.STARTERS.has(first) or first == "liebarro":
			continue
		if LillomonBestiary.SPECIES[line[1]].has("branches"):
			continue
		seconds.append(sum.call(line[1]))
		lasts.append(sum.call(line[2]))
		gaps.append(int(LillomonBestiary.SPECIES[line[1]].at) - int(LillomonBestiary.SPECIES[line[0]].at))
	assert_gte(seconds.size(), 8, "the lines it is measured against")
	assert_between(sum.call("barrizal"), seconds.min(), seconds.max() + 2, "a middle form is worth what the other middle forms are")
	assert_between(sum.call("praderon"), lasts.min(), lasts.max(), "and the last what the other last forms are")
	assert_between(int(LillomonBestiary.SPECIES.barrizal.at) - int(LillomonBestiary.SPECIES.liebarro.at), gaps.min(), gaps.max(), "grown as many levels after the first time as they are")
	for figure: String in ["hp", "attack", "defence", "speed", "m"]:
		assert_gt(float(LillomonBestiary.SPECIES.barrizal[figure]), float(LillomonBestiary.SPECIES.liebarro[figure]), figure)
		assert_gt(float(LillomonBestiary.SPECIES.praderon[figure]), float(LillomonBestiary.SPECIES.barrizal[figure]), figure)
	assert_eq(LillomonTechniques.signature("praderon"), "atolladero", "the line's own technique is its last form's")
	assert_eq(LillomonTechniques.signature("barrizal"), "")
	assert_eq(LillomonBestiary.SPECIES.praderon.don, LillomonBestiary.SPECIES.liebarro.don)
	assert_eq(LillomonSizes.named("praderon"), "L")
	for folder: String in ["", "poses/", "back/", "back/poses/"]:
		assert_true(ResourceLoader.exists("res://assets/creatures/%spraderon.png" % folder), "drawn: %s" % folder)


func test_a_barrizal_kept_from_before_grows_at_its_next_level_and_at_the_top_after_its_next_win() -> void:
	var kept := LillomonMonster.from_dict({"species": "barrizal", "level": 44, "hp": 20, "aliento": 10, "xp": 0, "temperament": "madrugador",
		"chosen": ["atolladero", "lodazo", "brio"]})
	assert_eq([kept.species, kept.level], ["barrizal", 44], "it loads as it was")
	assert_eq(kept.techniques(), ["lodazo", "brio"], "without the technique that is now its last form's")
	assert_eq(kept.gain(kept.xp_to_next()).evolved_to, "praderon", "and grows at its next level")
	assert_eq(kept.techniques(), ["lodazo", "brio", "atolladero"], "with all that had been chosen for it, the last form's own at the end")
	var only_hit := LillomonMonster.from_dict({"species": "barrizal", "level": 44, "hp": 20, "aliento": 10, "xp": 0, "temperament": "madrugador",
		"chosen": ["atolladero", "zancadilla", "brio"]})
	assert_eq(only_hit.techniques(), only_hit.usual(), "left with nothing that hits, it fights with its usual ones")
	only_hit = LillomonMonster.from_dict(only_hit.to_dict())
	only_hit.gain(only_hit.xp_to_next())
	assert_eq(only_hit.techniques(), ["brio", "zancadilla", "atolladero"], "and has its choice back, through another save, once it has grown, each where it stood")
	var top := LillomonMonster.from_dict({"species": "barrizal", "level": LillomonMonster.MAX_LEVEL, "hp": 9, "aliento": 10, "xp": 0, "temperament": "madrugador", "chosen": []})
	assert_true(top.owes_a_form())
	var share := float(top.hp) / top.max_hp()
	assert_eq(top.gain(0), {"levels": 0, "evolved_to": "praderon"}, "at the highest level no experience is needed")
	assert_eq([top.species, top.level, top.xp], ["praderon", LillomonMonster.MAX_LEVEL, 0])
	assert_almost_eq(float(top.hp) / top.max_hp(), share, 0.02, "with the share of health it had")
	assert_eq(top.gain(0).evolved_to, "", "once")
	for held: Array in [["praderon", 60], ["barrizal", 35], ["raposin", 60], ["parlanchon", 31]]:
		var m := LillomonMonster.new(held[0], held[1])
		assert_false(m.owes_a_form(), "%s at %d owes nothing" % held)
	assert_eq(LillomonMonster.new("raposin", 60).gain(0).evolved_to, "", "one that grows another way still does not grow by level")
	var young := LillomonMonster.new("barrizal", 30)
	young.gain(0)
	assert_eq(young.species, "barrizal", "and nobody grows before the level")


func test_the_meadow_hare_s_shown_name_is_written_in_one_place() -> void:
	var shown: String = LillomonBestiary.SPECIES.praderon.name
	var hole: Dictionary = LillomonMaps.obstacles("carcavas").filter(func(o: Dictionary) -> bool: return o.id == "socavon_carcavas")[0]
	for language: String in ["es", "en"]:
		var texts := LillomonTexts.for_language(language)
		for key: String in LillomonTexts.WORDS[language]:
			var said: Variant = LillomonTexts.WORDS[language][key]
			assert_false(str(said).contains(shown), "%s spells it in %s" % [key, language])
		assert_false(texts.t("page_praderon").is_empty() or texts.t("page_praderon") == "page_praderon")
		var hint: String = load("res://main.gd").obstacle_hint(texts, hole)
		assert_string_contains(hint, shown, "the hint takes it from the bestiary")
		assert_string_contains(hint, LillomonTechniques.FAMILIES.atolladero[language])
		assert_false(hint.contains("%"))
	assert_eq(LillomonField.openers([LillomonMonster.new("barrizal", 35)], hole), [], "the form before it no longer fills the hole")
	assert_eq(LillomonField.openers([LillomonMonster.new("praderon", 36)], hole).map(func(o: Dictionary) -> String: return o.technique), ["atolladero"])


func test_every_creature_learns_the_common_techniques_of_its_elements_at_their_levels() -> void:
	var levels: Array = []
	for kind: String in LillomonTechniques.BY_ELEMENT:
		assert_true(LillomonElements.BEATS.has(kind), kind)
		for common: Array in LillomonTechniques.BY_ELEMENT[kind]:
			assert_eq(LillomonTechniques.element(common[0]), kind, common[0])
			assert_false(LillomonTechniques.is_signature(common[0]), common[0])
			assert_false(levels.has(common[1]), "no two come at level %d: a creature's two never arrive together" % common[1])
			levels.append(common[1])
	assert_eq(LillomonTechniques.BY_ELEMENT.size(), LillomonElements.BEATS.size(), "every element has its own")
	for id: String in LillomonBestiary.SPECIES:
		var d: Dictionary = LillomonBestiary.SPECIES[id]
		for kind: String in [d.element, d.get("second", "")]:
			for common: Array in LillomonTechniques.BY_ELEMENT.get(kind, []):
				assert_true(LillomonMonster.new(id, int(common[1])).learnt().has(common[0]), "%s learns %s at %d" % [id, common[0], common[1]])
				if not d.techniques.any(func(written: Array) -> bool: return written[0] == common[0]):
					assert_false(LillomonMonster.new(id, int(common[1]) - 1).learnt().has(common[0]), "%s: not before" % id)
		var learns := LillomonBestiary.learns(id)
		for i in range(1, learns.size()):
			assert_lte(int(learns[i - 1][1]), int(learns[i][1]), "%s learns in the order of its levels" % id)
		var own := LillomonTechniques.signature(id)
		for t: Array in learns:
			if own != "" and LillomonTechniques.element(t[0]) == LillomonTechniques.element(own) and not LillomonTechniques.FAMILIES[t[0]].has("recoil"):
				for r in LillomonTechniques.RANK_LEVELS.size():
					assert_gt(LillomonTechniques.power(own, r), LillomonTechniques.power(t[0], r), "%s hits harder than %s" % [own, t[0]])


func test_the_usual_three_keep_the_hardest_hit_and_never_one_that_hurts_its_user() -> void:
	for id: String in LillomonBestiary.SPECIES:
		for level: int in [8, 14, 20, 26, 34, 42, 50]:
			var m := LillomonMonster.new(id, level)
			var most := 0.0
			var hardest := ""
			for t: String in m.learnt():
				if not LillomonTechniques.hits(t) or LillomonTechniques.is_support(t) or LillomonTechniques.FAMILIES[t].has("recoil"):
					continue
				var does := LillomonTechniques.power(t, m.rank()) * LillomonTechniques.accuracy(t) * (LillomonElements.SAME if m.elements().has(LillomonTechniques.element(t)) else 1.0)
				if does >= most:
					most = does
					hardest = t
			if hardest != "":
				var kept: Array = m.techniques()
				assert_true(kept.any(func(t: String) -> bool:
					return LillomonTechniques.power(t, m.rank()) * LillomonTechniques.accuracy(t) * (LillomonElements.SAME if m.elements().has(LillomonTechniques.element(t)) else 1.0) >= most \
						and not LillomonTechniques.FAMILIES[t].has("recoil")), "%s at %d keeps %s" % [id, level, hardest])
	var picked := LillomonMonster.new("campanaria", 50)
	assert_true(picked.choose(["picotazo", "brio", "zancadilla"]))
	assert_eq(picked.techniques(), ["picotazo", "brio", "zancadilla"], "what its trainer picked stands")
	var loaded := LillomonMonster.from_dict({"species": "campanaria", "level": 50, "chosen": ["picotazo", "brio", "zancadilla"]})
	assert_eq(loaded.techniques(), ["picotazo", "brio", "zancadilla"], "and stands in a saved game")
	assert_true(loaded.learnt().has("portazo") and loaded.learnt().has("relumbron"), "which knows what its level has since brought")


func test_a_technique_of_several_hits_deals_its_power_in_them_and_spends_a_mark_once() -> void:
	assert_eq(LillomonTechniques.by_rank("tembleque", "times", 0), 2)
	assert_eq(LillomonTechniques.by_rank("tembleque", "times", 2), 3)
	var mine := LillomonMonster.new("somierana", 40)
	assert_true(mine.choose(["tembleque"]))
	var foe := LillomonMonster.new("acequion", 40)
	var battle := _plain(mine, foe)
	var hit: Dictionary = battle.turn("tembleque").filter(func(e: Dictionary) -> bool: return e.type == "technique" and e.who == "mine")[0]
	assert_eq(hit.times, 3, "it says how many landed")
	assert_eq(hit.damage, foe.max_hp() - hit.left, "one number for all of them")
	var whole := LillomonBattle.damage(mine, foe, "tembleque", 1.0, 2)
	if not hit.crit:
		assert_between(float(hit.damage), whole * 0.8, whole * 1.01, "together they are worth its power")
	var marked := LillomonMonster.new("acequion", 40)
	marked.state = "fichado"
	marked.state_turns = 3
	var again := LillomonMonster.new("somierana", 40)
	again.choose(["tembleque"])
	var events: Array = _plain(again, marked).turn("tembleque")
	assert_eq(events.filter(func(e: Dictionary) -> bool: return e.type == "recovered" and e.state == "fichado").size(), 1, "the first hit spends the mark")
	var weak := LillomonMonster.new("ciguin", 3)
	var strong := LillomonMonster.new("somierana", 50)
	strong.choose(["tembleque"])
	var short: Dictionary = _plain(strong, weak).turn("tembleque").filter(func(e: Dictionary) -> bool: return e.type == "technique" and e.who == "mine")[0]
	assert_false(short.has("times"), "it stops when its target falls, and one hit is not counted")
	assert_true(short.fainted)
	var whole_of_three := LillomonBattle.damage(again, foe, "tembleque", 1.0, 2)
	var seen_two := false
	for i in 60:
		var hurt := LillomonMonster.new("acequion", 40)
		hurt.hp = int(whole_of_three / 3.0 * 1.3)
		var rider := LillomonMonster.new("somierana", 40)
		rider.choose(["tembleque"])
		var told: Dictionary = _plain(rider, hurt, i).turn("tembleque").filter(func(e: Dictionary) -> bool: return e.type == "technique" and e.who == "mine")[0]
		assert_true(not told.has("times") or told.times >= 2, "a count is said from two hits up")
		seen_two = seen_two or (told.get("times", 0) == 2 and told.fainted)
	assert_true(seen_two, "a fall on the second of three says two")


func test_no_two_techniques_of_one_species_do_the_same() -> void:
	var seen := {}
	for id: String in LillomonTechniques.FAMILIES:
		if not LillomonTechniques.is_signature(id):
			continue
		var what: Dictionary = LillomonTechniques.FAMILIES[id].duplicate(true)
		for key: String in ["es", "en", "of", "element"]:
			what.erase(key)
		var does := JSON.stringify(what, "", true)
		assert_false(seen.has(does), "%s does what %s does" % [id, seen.get(does, "")])
		seen[does] = id
	for trio: Array in [["picotazo", "pinza"], ["pinza", "mordisco"], ["picotazo", "mordisco"], ["embestida", "picotazo"]]:
		var a: Dictionary = LillomonTechniques.FAMILIES[trio[0]].duplicate(true)
		var b: Dictionary = LillomonTechniques.FAMILIES[trio[1]].duplicate(true)
		for key: String in ["es", "en"]:
			a.erase(key)
			b.erase(key)
		assert_ne(a, b, "%s and %s differ" % trio)
	assert_gt(LillomonTechniques.cost("buche", 0), LillomonTechniques.by_rank("buche", "breath", 0), "a dip costs more breath than it gives back")
