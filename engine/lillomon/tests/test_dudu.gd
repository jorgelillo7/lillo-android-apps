extends GutTest
## Dudú and Dudurrey: a line of two found once, wild nowhere, whose pages close the bestiary.

const Game := preload("res://main.gd")
const SMALL := "dudu"
const KING := "dudurrey"
const OWN := "capaestelar"

var SAVE := "user://test-dudu-settings-%d.cfg" % OS.get_process_id()


func after_each() -> void:
	LilloSettings.wipe(SAVE)
	LilloSettings.redirect = ""


func _sum(id: String) -> int:
	var row: Dictionary = LillomonBestiary.SPECIES[id]
	return int(row.hp) + int(row.attack) + int(row.defence) + int(row.speed)


func test_the_rag_rabbit_grows_into_its_king_at_the_level_of_a_line_of_two() -> void:
	var small: Dictionary = LillomonBestiary.SPECIES[SMALL]
	var king: Dictionary = LillomonBestiary.SPECIES[KING]
	assert_eq([small.name, small.m, small.hp, small.attack, small.defence, small.speed], ["Dudú", 0.25, 52, 40, 54, 44])
	assert_eq([king.name, king.m, king.hp, king.attack, king.defence, king.speed], ["Dudurrey", 1.1, 88, 74, 82, 56])
	assert_eq(LillomonBestiary.elements(SMALL), ["luz"])
	assert_eq(LillomonBestiary.elements(KING), ["luz", "oscuridad"], "the night comes with the cape")
	assert_eq([small.evolves, small.at, king.evolves, king.at], [KING, 32, "", 0])
	assert_eq(LillomonBestiary.line_of(SMALL), [SMALL, KING])
	assert_eq(LillomonBestiary.base_of(KING), SMALL)
	assert_eq([LillomonBestiary.grown(SMALL, 31), LillomonBestiary.grown(SMALL, 32)], [SMALL, KING])
	for given: String in ["mastuelo", "duquin"]:
		assert_eq(small.at, LillomonBestiary.SPECIES[given].at, "it grows when %s does" % given)
	assert_eq([small.don, king.don], ["siesta", "siesta"], "one don for the line")
	assert_true(LillomonBestiary.DONS.has(small.don))
	assert_eq([small.catch, king.catch], [0.3, 0.3])
	assert_eq(small.catch, LillomonBestiary.SPECIES.mastuelo.catch, "as a creature that is handed over")
	assert_eq(small.techniques, king.techniques, "one list for the line")
	assert_false(LillomonBestiary.SINGULAR.has(SMALL) or LillomonBestiary.SINGULAR.has(KING), "a line, not one of a kind")
	assert_false(LillomonBestiary.legendary(SMALL) or LillomonBestiary.legendary(KING) or LillomonBestiary.towers(KING))
	assert_eq([LillomonSizes.named(SMALL), LillomonSizes.named(KING)], ["S", "L"])


func test_the_king_is_worth_what_a_last_form_of_a_line_of_two_is_and_less_than_the_lion() -> void:
	assert_eq([_sum(SMALL), _sum(KING)], [190, 300])
	assert_lt(_sum(KING), _sum("navileon"), "under the lion of the gift box")
	assert_eq(_sum(KING), _sum("granducon"), "what the eagle owl is worth")
	assert_between(_sum(KING), _sum("carlancon"), _sum("mapachorro"))
	assert_between(_sum(SMALL), _sum("mastuelo"), _sum("mapillo"))
	for first: String in LillomonBestiary.STARTERS:
		assert_lt(_sum(KING), _sum(LillomonBestiary.grown(first, LillomonMonster.MAX_LEVEL)), "under %s's last form" % first)


func test_the_line_learns_light_first_and_the_common_ones_of_its_elements() -> void:
	var listed: Array = LillomonBestiary.SPECIES[SMALL].techniques
	assert_eq(listed, [["embestida", 1], ["destello", 1], ["guardia", 5], ["clarear", 11], ["contraluz", 15], ["amago", 20], ["susto", 27]])
	for t: Array in listed:
		assert_true(LillomonTechniques.FAMILIES.has(t[0]) and not LillomonTechniques.is_signature(t[0]), "%s is one others learn" % t[0])
	var small := LillomonMonster.new(SMALL, 30)
	assert_true(small.learnt().has("intermitente"), "the common hit of light, at its level")
	assert_false(small.learnt().has(OWN) or small.learnt().has("relumbron") or small.learnt().has("sombrajo"))
	assert_eq(small.techniques().size(), LillomonTechniques.KNOWN)
	var king := LillomonMonster.new(KING, 50)
	for common: String in ["intermitente", "relumbron", "sombrajo"]:
		assert_true(king.learnt().has(common), "the king has learnt %s by 50" % common)
	assert_false(LillomonMonster.new(SMALL, 50).learnt().has("sombrajo"), "the small one is of light alone")
	assert_eq(king.learnt()[-1], OWN, "its own comes last")


func test_the_cape_of_stars_is_the_king_s_own_and_heals_and_cleans_whoever_wears_it() -> void:
	var cape: Dictionary = LillomonTechniques.FAMILIES[OWN]
	assert_eq([cape.es, cape.en], ["Capa estelar", "Cape of Stars"])
	assert_eq([cape.of, cape.element, cape.power, cape.cost], [KING, "luz", [55, 80, 125], [6, 10, 16]])
	assert_eq([cape.sip, cape.cleanse], [0.3, true])
	assert_eq(LillomonTechniques.signature(KING), OWN)
	assert_eq(LillomonTechniques.signature(SMALL), "")
	for id: String in LillomonTechniques.FAMILIES:
		var other: Dictionary = LillomonTechniques.FAMILIES[id]
		if id != OWN:
			assert_false(other.has("sip") and other.has("cleanse"), "%s does not do both" % id)
			if LillomonTechniques.is_signature(id):
				assert_false(other.has("cleanse"), "no other creature's own cleans it: %s" % id)
	var king := LillomonMonster.new(KING, 40)
	king.choose([OWN])
	king.hp = king.max_hp() / 2
	king.state = "quemado"
	var foe := LillomonMonster.new("murallon", 20)
	var battle := LillomonBattle.new(king, foe, false, 7)
	battle.turn(LillomonBattle.at(OWN, 2))
	assert_eq(king.state, "", "the burn is gone")
	assert_gt(king.hp, king.max_hp() / 2, "and part of the hit comes back as health")
	assert_lt(foe.hp, foe.max_hp())
	var grows := LillomonMonster.new(SMALL, 31)
	grows.xp = grows.xp_to_next() - 1
	grows.gain(5)
	assert_eq(grows.species, KING)
	assert_true(grows.learnt().has(OWN), "learnt on growing")


func test_the_two_have_their_pictures_and_their_pages_in_both_languages() -> void:
	for id: String in [SMALL, KING]:
		for folder: String in ["", "poses/", "back/", "back/poses/"]:
			assert_true(ResourceLoader.exists("res://assets/creatures/%s%s.png" % [folder, id]), "%s in creatures/%s" % [id, folder])
		assert_eq((load("res://assets/creatures/%s.png" % id) as Texture2D).get_size(), Vector2(64, 64), "on everybody's grid")
		for language: String in ["es", "en"]:
			assert_gt(str(LillomonTexts.WORDS[language]["page_" + id]).length(), 20)
	assert_eq(LillomonTexts.WORDS.es["page_" + SMALL], "Duerme abrazado a quien haga falta. Si lo lavas, tarda dos días en perdonarte.")
	assert_eq(LillomonTexts.WORDS.en["page_" + SMALL], "It sleeps hugging whoever needs it. Wash it and it takes two days to forgive you.")
	for language: String in ["es", "en"]:
		for word: String in ["feroz", "fierce", "Andariego", "Wayfarer"]:
			assert_false(str(LillomonTexts.WORDS[language]["page_" + KING]).contains(word))


func test_their_pages_close_the_bestiary_after_the_whale_and_nobody_else_s_number_moves() -> void:
	var order: Array = LillomonBestiary.pages()
	assert_eq(LillomonBestiary.SPECIES.size(), 136)
	assert_eq(order.size(), 136)
	assert_eq(order.slice(133), ["ballenares", SMALL, KING])
	var numbers := LillomonScreens.page_numbers()
	assert_eq([numbers[SMALL], numbers[KING]], [135, 136])
	assert_eq([numbers["cubitin"], numbers["galletin"], numbers["cortadon"], numbers["mayriton"], numbers["ballenares"]], [123, 124, 125, 131, 134])
	assert_eq(LillomonBestiary.LAST_PAGES, [SMALL])
	assert_eq(LillomonBestiary.SPECIES.keys().slice(134), [SMALL, KING], "written last, so nobody's place in the list moves")
	assert_eq(LillomonBestiary.LEGEND_PAGES[-1], "ballenares")


func test_the_line_lives_in_no_grass_and_nobody_puts_it_up_or_brings_it() -> void:
	for id: String in [SMALL, KING]:
		assert_eq(LillomonMaps.homes(id), [], "%s in no grass" % id)
		assert_false(LillomonMaps.locals().has(id))
		assert_false(LillomonBackRoom.met_wild().has(id) or LillomonBackRoom.given().has(id))
		assert_true(LillomonBackRoom.never(id), "nobody puts %s up" % id)
		assert_false(LillomonBackRoom.stock(LillomonMaps.MAPS.keys()).has(id), "the dealer never has one")
		assert_false(LillomonMaps.legends().has(id) or LillomonJousts.GIVES.has(id))
	for map: String in LillomonMaps.MAPS:
		for n: Dictionary in LillomonMaps.MAPS[map].npcs:
			assert_false([SMALL, KING].has(n.get("brings", "")) or n.get("offers", []).has(SMALL) or n.get("offers", []).has(KING), "%s hands none over" % n.id)
			for member: Array in n.get("team", []):
				assert_false([SMALL, KING].has(member[0]), "%s brings none to a fight on the road" % n.id)
	for id: String in LillomonGang.BACK:
		for member: Array in LillomonGang.BACK[id]:
			assert_false([SMALL, KING].has(member[0]), "%s keeps the team written" % id)


func test_a_game_saved_before_the_line_loads_and_one_that_holds_it_is_read_back() -> void:
	var written := {"version": 8, "difficulty": "normal", "money": 12, "stamps": ["pano"], "rest": ["", 0, 0], "hero": "chica", "captures": 2, "fast": false,
		"party": [{"species": "acequion", "level": 50, "hp": 20, "aliento": 10, "xp": 0, "temperament": "madrugador", "chosen": []}],
		"box": [], "seen": ["acequion"], "caught": ["acequion"],
		"map": LillomonMaps.START_MAP, "x": LillomonMaps.START.x, "y": LillomonMaps.START.y,
		"flags": {"rival": true, "league_champion": true, "ribbon_arturo": true, "jousts_won": true, "jousts_hugged": true}, "played": 60}
	var old := LillomonSave.from_dict(JSON.parse_string(JSON.stringify(written)))
	assert_eq(old.party.map(func(m: LillomonMonster) -> String: return m.species), ["acequion"])
	assert_false(old.seen.has(SMALL) or old.caught.has(SMALL) or old.seen.has(KING))
	old.keep(LillomonMonster.new(SMALL, 30))
	old.meet(SMALL)
	old.caught[SMALL] = true
	var again := LillomonSave.from_dict(JSON.parse_string(JSON.stringify(old.to_dict())))
	assert_eq([again.party[1].species, again.party[1].level], [SMALL, 30])
	assert_true(again.seen.has(SMALL) and again.caught.has(SMALL))
	assert_eq(LillomonSave.VERSION, 8)
