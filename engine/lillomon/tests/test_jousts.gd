extends GutTest
## The lists of Hita: the creature that comes to them and the jousts' rules as data.

const WHALE := "ballenares"


func _sum(id: String) -> int:
	var row: Dictionary = LillomonBestiary.SPECIES[id]
	return int(row.hp) + int(row.attack) + int(row.defence) + int(row.speed)


func test_the_wheat_whale_is_a_legendary_of_water_and_plant_worth_what_a_wayfarer_is() -> void:
	var row: Dictionary = LillomonBestiary.SPECIES[WHALE]
	assert_eq([row.name, row.hp, row.attack, row.defence, row.speed], ["Ballenares", 124, 84, 96, 60])
	assert_eq(_sum(WHALE), 364)
	for id: String in LillomonMaps.legends():
		assert_eq(_sum(WHALE), _sum(id), "worth what %s is" % id)
	for id: String in LillomonBestiary.OLD_ONES:
		assert_lt(_sum(WHALE), _sum(id), "under %s" % id)
	assert_eq(LillomonBestiary.elements(WHALE), ["agua", "planta"])
	for id: String in LillomonBestiary.SPECIES:
		if id != WHALE and LillomonBestiary.towers(id):
			assert_ne(LillomonBestiary.elements(id), ["agua", "planta"], "%s has other elements" % id)
			assert_gt(int(LillomonBestiary.SPECIES[id].speed), int(row.speed), "%s is faster" % id)
	assert_eq([row.don, row.catch, row.evolves, row.at], ["caparazon", 0.4, "", 0])
	assert_true(row.legend and LillomonBestiary.legendary(WHALE) and LillomonBestiary.towers(WHALE))
	assert_eq(LillomonBestiary.line_of(WHALE), [WHALE], "one form for good")
	assert_eq(LillomonBestiary.base_of(WHALE), WHALE)
	assert_true(LillomonBestiary.SINGULAR.has(WHALE))
	assert_eq([row.m, row.across], [18, "length"])
	assert_eq(LillomonSizes.named(WHALE), "XXL")


func test_the_whale_has_its_pictures_and_its_page_in_both_languages() -> void:
	for folder: String in ["", "poses/", "back/", "back/poses/"]:
		assert_true(ResourceLoader.exists("res://assets/creatures/%s%s.png" % [folder, WHALE]), "its picture in creatures/%s" % folder)
	assert_eq((load("res://assets/creatures/%s.png" % WHALE) as Texture2D).get_height(), 96, "on the legendaries' grid")
	assert_eq(LillomonTexts.WORDS.es["page_" + WHALE], "Nadie le ha dicho que esto no es el mar. Con lo bien que lo lleva, nadie se atreve.")
	assert_eq(LillomonTexts.WORDS.en["page_" + WHALE], "Nobody has told it this is not the sea. It is taking it so well that nobody dares.")


func test_the_whale_knows_seven_techniques_that_exist_from_the_start_and_they_are_those_of_a_sturdy_one() -> void:
	var listed: Array = LillomonBestiary.SPECIES[WHALE].techniques
	assert_eq(listed.map(func(t: Array) -> String: return t[0]), ["embestida", "chorro", "pincho", "buche", "guardia", "savia", "rociada"])
	for id: String in LillomonMaps.legends():
		assert_eq(listed.size(), LillomonBestiary.SPECIES[id].techniques.size(), "as many as %s" % id)
	var elements := {}
	for t: Array in listed:
		assert_eq(t[1], 1, "%s is known on joining" % t[0])
		assert_true(LillomonTechniques.FAMILIES.has(t[0]), "%s exists" % t[0])
		assert_false(LillomonTechniques.is_signature(t[0]), "%s is nobody's own" % t[0])
		elements[LillomonTechniques.element(t[0])] = true
	assert_true(elements.has("agua") and elements.has("planta") and elements.has("neutral"))
	assert_true(listed.any(func(t: Array) -> bool: return LillomonTechniques.is_support(t[0])), "one that sets the fight up")
	assert_true(listed.any(func(t: Array) -> bool: return not LillomonTechniques.hits(t[0])), "and one that only steadies it")
	var met := LillomonMonster.new(WHALE, LillomonMaps.LEGEND_LEVEL)
	assert_eq(met.learnt().size(), 8)
	assert_eq(met.learnt()[-1], "abrazo", "its own comes last")
	assert_eq(met.techniques().size(), LillomonTechniques.KNOWN)


func test_the_whale_hug_is_its_own_and_pens_whoever_it_hugs() -> void:
	var hug: Dictionary = LillomonTechniques.FAMILIES.abrazo
	assert_eq([hug.es, hug.en], ["Gran abrazo", "Whale Hug"])
	assert_eq([hug.of, hug.element, hug.power, hug.cost], [WHALE, "agua", [55, 80, 130], [6, 10, 16]])
	assert_eq([hug.state, hug.chance], ["acorralado", [50, 60, 70]])
	assert_eq(LillomonTechniques.signature(WHALE), "abrazo")
	for id: String in LillomonMaps.legends():
		var own: Dictionary = LillomonTechniques.FAMILIES[LillomonTechniques.signature(id)]
		assert_eq(hug.cost, own.cost, "it costs what %s's does" % id)
		if own.has("state"):
			assert_eq(hug.chance, own.chance, "and leaves its state as often as %s's" % id)
	for id: String in LillomonTechniques.FAMILIES:
		if LillomonTechniques.FAMILIES[id].has("state"):
			assert_true(LillomonTechniques.FAMILIES[id].has("chance"), "%s says how often its state is left" % id)


func test_the_wayfarers_stay_three_and_the_whale_is_counted_apart() -> void:
	assert_eq(LillomonMaps.legends(), ["mayriton", "travesierpe", "cantanoche"])
	assert_eq(LillomonBestiary.LEGEND_PAGES, ["mayriton", "travesierpe", "cantanoche", WHALE], "its page goes last")
	assert_eq(LillomonBestiary.pages()[-1], WHALE)
	assert_eq(LillomonScreens.page_numbers()[WHALE], LillomonBestiary.SPECIES.size())
	assert_eq(LillomonBestiary.SPECIES.size(), 134)
	var save := LillomonSave.new()
	save.flags[LillomonSave.WAYFARER + WHALE] = true
	save.caught[WHALE] = true
	assert_eq(save.wayfarers(), [], "it is no Wayfarer, whatever a game holds")
	for species: String in LillomonMaps.legends():
		save.flags[LillomonSave.WAYFARER + species] = true
	assert_eq(save.wayfarers().size(), 3)
	for language: String in ["es", "en"]:
		var words: Dictionary = LillomonTexts.WORDS[language]
		assert_string_contains(str(words.bestiary_andariegos), "/3")
		assert_string_contains(str(words.andariego_all), "tres" if language == "es" else "three")
		assert_false(str(words["page_" + WHALE]).contains("Andariegos") or str(words["page_" + WHALE]).contains("Wayfarers"))


func test_the_whale_is_met_only_through_the_lists() -> void:
	assert_eq(LillomonJousts.GIVES, [WHALE])
	assert_eq(LillomonMaps.homes(WHALE), [], "in no grass")
	assert_false(LillomonMaps.locals().has(WHALE))
	assert_false(LillomonBackRoom.met_wild().has(WHALE) or LillomonBackRoom.given().has(WHALE))
	assert_true(LillomonBackRoom.never(WHALE), "nobody puts it up")
	assert_false(LillomonBackRoom.stock(LillomonMaps.MAPS.keys()).has(WHALE), "the dealer never has one")
	for map: String in LillomonMaps.MAPS:
		for legend: Dictionary in LillomonMaps.MAPS[map].get("legends", []):
			assert_ne(legend.species, WHALE, "%s is no place of its own" % map)
		for n: Dictionary in LillomonMaps.MAPS[map].npcs:
			for member: Array in n.get("team", []):
				assert_ne(member[0], WHALE, "%s does not bring one" % n.id)
	for id: String in LillomonGang.BACK:
		for member: Array in LillomonGang.BACK[id]:
			assert_ne(member[0], WHALE)
	assert_false(LillomonTrials.allowed(LillomonMonster.new(WHALE, 40), {"first": true}), "one form only: no first form")


func test_a_game_saved_before_the_whale_loads_and_one_that_holds_it_is_read_back() -> void:
	var written := {"version": 8, "difficulty": "normal", "money": 12, "stamps": ["pano"], "rest": ["", 0, 0], "hero": "chica", "captures": 2, "fast": false,
		"party": [{"species": "acequion", "level": 50, "hp": 20, "aliento": 10, "xp": 0, "temperament": "madrugador", "chosen": []}],
		"box": [{"species": "mayriton", "level": 52, "hp": 9, "aliento": 10, "xp": 3, "temperament": "siestero", "chosen": []}],
		"seen": ["acequion", "mayriton"], "caught": ["acequion", "mayriton"],
		"map": LillomonMaps.START_MAP, "x": LillomonMaps.START.x, "y": LillomonMaps.START.y,
		"flags": {"rival": true, "league_champion": true, "andariego_mayriton": true}, "played": 60}
	var old := LillomonSave.from_dict(JSON.parse_string(JSON.stringify(written)))
	assert_eq([old.party[0].species, old.box[0].species], ["acequion", "mayriton"])
	assert_eq(old.wayfarers(), ["mayriton"])
	assert_false(old.seen.has(WHALE) or old.caught.has(WHALE))
	old.party.append(LillomonMonster.new(WHALE, LillomonMaps.LEGEND_LEVEL))
	old.meet(WHALE)
	old.caught[WHALE] = true
	var again := LillomonSave.from_dict(JSON.parse_string(JSON.stringify(old.to_dict())))
	assert_eq(again.party[1].species, WHALE)
	assert_eq(again.party[1].level, LillomonMaps.LEGEND_LEVEL)
	assert_true(again.seen.has(WHALE) and again.caught.has(WHALE))
	assert_eq(again.wayfarers(), ["mayriton"])
	assert_eq(LillomonSave.VERSION, 8)


func test_a_creature_keeps_whether_it_rode_last_and_one_saved_before_the_lists_did_not() -> void:
	var m := LillomonMonster.new("acequion", 50)
	assert_false(m.rode, "nobody has ridden before a bout")
	assert_false(LillomonMonster.from_dict(JSON.parse_string(JSON.stringify(m.to_dict()))).rode)
	m.rode = true
	assert_true(m.to_dict().rode)
	assert_true(LillomonMonster.from_dict(JSON.parse_string(JSON.stringify(m.to_dict()))).rode, "kept through a save")
	var old := {"species": "acequion", "level": 50, "hp": 20, "aliento": 10, "xp": 0, "temperament": "madrugador", "chosen": [], "places": []}
	assert_false(LillomonMonster.from_dict(old).rode, "a creature saved without the field has not ridden")
	var save := LillomonSave.new()
	save.party = [m, LillomonMonster.new("murallon", 50)]
	save.box = [LillomonMonster.new("cardonal", 50)]
	save.box[0].rode = true
	var again := LillomonSave.from_dict(JSON.parse_string(JSON.stringify(save.to_dict())))
	assert_eq(again.party.map(func(one: LillomonMonster) -> bool: return one.rode), [true, false])
	assert_true(again.box[0].rode, "in the box too")
	var before: Dictionary = save.to_dict()
	for one: Dictionary in before.party + before.box:
		one.erase("rode")
	var loaded := LillomonSave.from_dict(JSON.parse_string(JSON.stringify(before)))
	assert_eq((loaded.party + loaded.box).filter(func(one: LillomonMonster) -> bool: return one.rode), [], "a game from before the field loads with nobody marked")
	assert_eq(LillomonSave.VERSION, 8, "and the format is the one it was")
