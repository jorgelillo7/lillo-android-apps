extends GutTest
## The lists of Hita: the creature that comes to them and the jousts' rules as data.

const Game := preload("res://main.gd")
const WHALE := "ballenares"

var SAVE := "user://test-jousts-settings-%d.cfg" % OS.get_process_id()


func after_each() -> void:
	LilloSettings.wipe(SAVE)
	LilloSettings.redirect = ""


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
	assert_eq(met.learnt().size(), 10)
	assert_true(met.learnt().has("goteron") and met.learnt().has("pelusilla"), "with the late ones of its two elements")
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
	assert_eq(LillomonBestiary.pages()[133], WHALE)
	assert_eq(LillomonScreens.page_numbers()[WHALE], 134)
	assert_eq(LillomonBestiary.SPECIES.size(), 147)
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


func _champion(size := 6) -> LillomonSave:
	var save := LillomonSave.new()
	save.flags = {"league_champion": true, LillomonJousts.READ: true}
	save.stamps = ["pano", "chatarra", "maqueta", "cantil", "claustro", "yeso", "hogaza", "carrizo", "barrio"]
	for species: String in ["acequion", "murallon", "cardonal", "relampardal", "campanaria", "hornazo"].slice(0, size):
		save.party.append(LillomonMonster.new(species, 52))
	return save


func _others() -> Array:
	return LillomonJousts.KNIGHTS.filter(func(k: Dictionary) -> bool: return not k.get("last", false))


func test_every_knight_is_one_of_the_children_with_two_inks_a_device_and_a_team_that_exists() -> void:
	var ids := {}
	var children: Array = LillomonMaps.graded()
	for k: Dictionary in LillomonJousts.KNIGHTS:
		assert_false(ids.has(k.id), "%s rides once" % k.id)
		ids[k.id] = true
		assert_has(children, k.id, "%s is one of the children who fight at home" % k.id)
		assert_eq(LillomonJousts.knight(k.id), k)
		assert_eq(k.inks.size(), 2, "%s: two inks" % k.id)
		for ink: String in k.inks:
			assert_true(ink.length() == 6 and ink.is_valid_hex_number(), "%s: %s is a colour" % [k.id, ink])
		assert_ne(k.inks[0], k.inks[1])
		assert_eq(k.device.size(), LillomonJousts.SIDE, "%s: the device's rows" % k.id)
		var drawn := 0
		for row: String in k.device:
			assert_eq(row.length(), LillomonJousts.SIDE, "%s: %s" % [k.id, row])
			for dot: String in row:
				assert_has([".", "#", "o"], dot, "%s: a dot is cloth or one of the two inks" % k.id)
				drawn += 0 if dot == "." else 1
		assert_gt(drawn, 0, "%s: something is drawn on it" % k.id)
		assert_eq(k.team.size(), LillomonJousts.riders(k), "%s brings as many as ride" % k.id)
		for member: Array in k.team:
			assert_true(LillomonBestiary.SPECIES.has(member[0]), "%s exists" % member[0])
			assert_false(LillomonBestiary.towers(member[0]) or LillomonJousts.GIVES.has(member[0]), "%s is an ordinary creature" % member[0])
			assert_eq(LillomonBestiary.nexts(member[0]), [], "%s is a last form" % member[0])
			for folder: String in ["", "poses/"]:
				assert_true(ResourceLoader.exists("res://assets/creatures/%s%s.png" % [folder, member[0]]), "%s is drawn" % member[0])
	assert_eq(LillomonJousts.knight("nobody"), {})
	var devices: Array = LillomonJousts.KNIGHTS.map(func(k: Dictionary) -> Array: return k.device)
	assert_eq(LillomonBestiary.each_once(devices.map(func(d: Array) -> String: return "".join(d))).size(), devices.size(), "no two devices are the same")


func test_one_knight_closes_the_lists_with_three_and_the_others_ride_in_pairs_at_the_levels_written() -> void:
	var last: Array = LillomonJousts.KNIGHTS.filter(func(k: Dictionary) -> bool: return k.get("last", false))
	assert_eq(last.size(), 1, "exactly one closes")
	assert_eq(LillomonJousts.KNIGHTS[-1], last[0], "and is the last of the list")
	assert_eq(LillomonJousts.riders(last[0]), LillomonJousts.LAST)
	assert_eq(last[0].team.map(func(member: Array) -> int: return member[1]), [52, 54, 56])
	assert_false(_others().is_empty())
	for k: Dictionary in _others():
		assert_eq(LillomonJousts.riders(k), LillomonJousts.PAIR)
		assert_eq(k.team[1][1] - k.team[0][1], 2, "%s: the mount two levels over the squire" % k.id)
		assert_between(k.team[1][1], LillomonMaps.LEGEND_LEVEL - 1, LillomonMaps.LEGEND_LEVEL + 1, "%s: the mount within a level of the one the legendaries are met at" % k.id)
	assert_gt(LillomonJousts.LAST, LillomonJousts.PAIR)
	assert_gte(LillomonJousts.TEAM, LillomonJousts.LAST + 1, "a team that enters can always rest whoever rode")


func test_no_two_knights_ride_the_same_creature() -> void:
	var ridden := {}
	for k: Dictionary in LillomonJousts.KNIGHTS:
		for member: Array in k.team:
			assert_false(ridden.has(member[0]), "%s rides with %s and with %s" % [member[0], ridden.get(member[0], ""), k.id])
			ridden[member[0]] = k.id
	assert_eq(LillomonJousts.knight("gabriel").team[-1][0], "acequion", "Gabriel's mount is the one he leads with when he comes back")
	assert_eq(LillomonGang.BACK.gabriel[-1][0], "acequion")


func test_every_knight_s_creature_fights_with_a_plan_it_has_learnt_by_its_level() -> void:
	for k: Dictionary in LillomonJousts.KNIGHTS:
		for i in k.team.size():
			var member: Array = k.team[i]
			assert_eq(member.size(), 3, "%s: species, level and plan" % member[0])
			var m := LillomonMonster.new(member[0], member[1])
			var plan: Array = member[2]
			assert_eq(plan.size(), LillomonTechniques.KNOWN, "%s of %s" % [member[0], k.id])
			for t: String in plan:
				assert_has(m.learnt(), t, "%s has learnt %s by %d" % [member[0], t, member[1]])
			assert_true(m.choose(plan), "%s can fight with its plan" % member[0])
			var planned: LillomonMonster = Game.with_plan(LillomonMonster.new(member[0], member[1]), plan)
			assert_eq(planned.techniques(), plan, "and it is the plan it brings")
			if i == k.team.size() - 1:
				assert_has(plan, LillomonTechniques.signature(member[0]), "the mount of %s brings its own technique" % k.id)


func test_a_knight_s_team_comes_one_under_the_player_s_best_and_never_under_what_is_written() -> void:
	for k: Dictionary in LillomonJousts.KNIGHTS:
		var written: Array = k.team
		for best: int in [1, 40, 52]:
			var low: Array = LillomonJousts.team(k, best)
			assert_eq(low, written, "%s at %d: as written, species, levels and plans" % [k.id, best])
		var top: int = written[-1][1]
		for best: int in [top + 1, top + 3, LillomonMonster.MAX_LEVEL]:
			var moved: Array = LillomonJousts.team(k, best)
			assert_eq(moved.size(), written.size())
			assert_eq(moved[-1][1], maxi(top, best - LillomonJousts.UNDER), "%s at %d: the mount one under" % [k.id, best])
			for i in moved.size():
				assert_eq(moved[i].size(), 3)
				assert_eq([moved[i][0], moved[i][2]], [written[i][0], written[i][2]], "the same creature with the same plan")
				assert_eq(moved[i][1] - written[i][1], moved[-1][1] - top, "every one moved by the same levels")
				assert_lte(moved[i][1], LillomonMonster.MAX_LEVEL)


func test_the_lists_ask_for_the_lillostela_then_the_book_then_a_team_of_four() -> void:
	var save := _champion(3)
	save.flags = {}
	assert_eq(LillomonJousts.missing(save), "lillostela", "asked first, whatever else is missing")
	save.flags["league_champion"] = true
	assert_eq(LillomonJousts.missing(save), "book")
	save.flags[LillomonJousts.READ] = true
	assert_eq(LillomonJousts.missing(save), "team")
	save.party.append(LillomonMonster.new("relampardal", 50))
	assert_eq(save.party.size(), LillomonJousts.TEAM)
	assert_eq(LillomonJousts.missing(save), "")
	save.flags.erase(LillomonJousts.READ)
	assert_eq(LillomonJousts.missing(save), "book", "a full team does not stand for the book")


func test_a_ribbon_stays_and_whoever_closes_waits_for_every_other() -> void:
	var save := _champion()
	var last: Dictionary = LillomonJousts.KNIGHTS[-1]
	assert_eq(LillomonJousts.ribbons(save), [])
	assert_false(LillomonJousts.offered(save, last), "shut with no ribbon held")
	var held: Array = []
	var others := _others()
	others.reverse()
	for k: Dictionary in others:
		assert_true(LillomonJousts.offered(save, k), "%s rides in any order" % k.id)
		assert_false(LillomonJousts.offered(save, last), "shut while %s is unbeaten" % k.id)
		assert_false(LillomonJousts.tied(save, k.id))
		assert_eq(LillomonJousts.win(save, k, 7), LillomonJousts.PRIZE, "the first win pays, with the ribbon")
		assert_true(LillomonJousts.tied(save, k.id) and save.flags[LillomonJousts.RIBBON + k.id])
		held.append(k.id)
		assert_false(save.flags.has(LillomonJousts.WON))
	assert_true(LillomonJousts.offered(save, last), "open with every other ribbon held")
	assert_false(LillomonJousts.whole(save))
	LillomonJousts.win(save, last, 7)
	assert_true(LillomonJousts.whole(save) and save.flags[LillomonJousts.WON], "the lists are won with the one who closes them")
	assert_eq(LillomonJousts.ribbons(save), LillomonJousts.KNIGHTS.map(func(k: Dictionary) -> String: return k.id), "in the list's order, whatever the order won")
	var again := LillomonSave.from_dict(JSON.parse_string(JSON.stringify(save.to_dict())))
	assert_eq(LillomonJousts.ribbons(again), LillomonJousts.ribbons(save), "kept in the saved game")
	again.flags.erase(LillomonJousts.RIBBON + str(others[0].id))
	assert_false(LillomonJousts.whole(again) or LillomonJousts.offered(again, last), "a knight whose ribbon a game lacks is a challenger before the last")


func test_a_knight_beaten_offers_the_bout_again_once_on_each_later_day() -> void:
	var save := _champion()
	var k: Dictionary = LillomonJousts.KNIGHTS[0]
	assert_true(LillomonJousts.due(save, k, 3), "until beaten, as often as wanted")
	LillomonJousts.win(save, k, 3)
	assert_false(LillomonJousts.due(save, k, 3), "not twice the day of the ribbon")
	assert_true(LillomonJousts.due(save, LillomonJousts.KNIGHTS[1], 3), "each knight has a day of their own")
	assert_true(LillomonJousts.due(save, k, 4))
	assert_eq(LillomonJousts.win(save, k, 4), 0, "no ribbon and no coins twice")
	assert_false(LillomonJousts.due(save, k, 4))
	assert_true(LillomonJousts.tied(save, k.id))


func test_whoever_rode_last_sits_the_next_bout_out_unless_too_few_would_be_left() -> void:
	var save := _champion(4)
	save.box = [LillomonMonster.new("praderon", 50)]
	var party: Array = save.party
	assert_eq(LillomonJousts.resting(party, LillomonJousts.PAIR), [], "nobody has ridden yet")
	LillomonJousts.ride(save, [party[0], party[2]])
	assert_eq(party.map(func(m: LillomonMonster) -> bool: return m.rode), [true, false, true, false], "exactly the ones who rode")
	assert_eq(LillomonJousts.resting(party, LillomonJousts.PAIR), [party[0], party[2]])
	assert_eq(LillomonJousts.resting(party, LillomonJousts.LAST), [], "two free cannot ride as three: nobody rests")
	LillomonJousts.ride(save, [party[1], party[3]])
	assert_eq(party.map(func(m: LillomonMonster) -> bool: return m.rode), [false, true, false, true], "the mark moves to the new pair")
	save.box[0].rode = true
	LillomonJousts.ride(save, [party[0], party[1], party[2]])
	assert_false(save.box[0].rode, "and nobody in the box keeps an old one")
	assert_eq(LillomonJousts.resting(party, LillomonJousts.PAIR), [], "one free cannot ride as a pair: nobody rests")
	save.party.append_array([LillomonMonster.new("hornazo", 50), LillomonMonster.new("campanaria", 50)])
	assert_eq(LillomonJousts.resting(save.party, LillomonJousts.LAST), [party[0], party[1], party[2]], "with six, three rest and three ride")
	for size: int in [LillomonJousts.PAIR, LillomonJousts.LAST]:
		for count in range(LillomonJousts.TEAM, 7):
			for rode in range(0, count + 1):
				var team: Array = []
				for i in count:
					var m := LillomonMonster.new("acequion", 50)
					m.rode = i < rode
					team.append(m)
				assert_gte(count - LillomonJousts.resting(team, size).size(), size, "a team that entered can always ride (%d of %d rode, %d ride)" % [rode, count, size])


func test_when_the_sitting_ends_nobody_is_left_marked() -> void:
	var save := _champion()
	save.box = [LillomonMonster.new("praderon", 50), LillomonMonster.new("liebarro", 5)]
	LillomonJousts.ride(save, [save.party[0], save.party[1]])
	save.box[1].rode = true
	LillomonJousts.win(save, LillomonJousts.KNIGHTS[0], 2)
	LillomonJousts.rise(save)
	assert_eq((save.party + save.box).filter(func(m: LillomonMonster) -> bool: return m.rode), [], "in the team and in the box")
	assert_true(LillomonJousts.tied(save, LillomonJousts.KNIGHTS[0].id), "the ribbon is not a mark: it stays")
	assert_eq(LillomonJousts.resting(save.party, LillomonJousts.PAIR), [])


func test_a_day_of_bouts_fought_again_is_worth_no_more_than_a_daily_rematch() -> void:
	var save := _champion()
	assert_lte(LillomonJousts.PRIZE, Game.REMATCH_PRIZE, "a ribbon pays no more than a rematch")
	for k: Dictionary in LillomonJousts.KNIGHTS:
		assert_eq(LillomonJousts.prize(save, k), LillomonJousts.PRIZE)
		assert_eq(LillomonJousts.teaches(save, k), 1.0, "the bout for the ribbon teaches as any fight")
	for k: Dictionary in LillomonJousts.KNIGHTS:
		LillomonJousts.win(save, k, 1)
	var coins := 0
	var taught := 0.0
	for k: Dictionary in LillomonJousts.KNIGHTS:
		coins += LillomonJousts.prize(save, k)
		assert_between(LillomonJousts.teaches(save, k), 0.05, 1.0, "fought again it still teaches something")
		taught += LillomonJousts.teaches(save, k) * k.team.size()
	assert_lte(coins, Game.REMATCH_PRIZE, "every knight again in a day pays no more than the day's rematch")
	var most := 0
	for id: String in LillomonGang.BACK:
		most = maxi(most, LillomonGang.BACK[id].size())
	assert_eq(LillomonJousts.REMATCH_FOES, most, "a rematch brings six at most")
	assert_lte(taught, float(LillomonJousts.REMATCH_FOES) + 0.001, "and teaches no more than the creatures of one")


## The game on a map, past the ending, with a team of four final forms and the mask.
func _game() -> Node:
	LilloSettings.redirect = SAVE
	LilloSettings.wipe(SAVE)
	var game: Node = load("res://main.tscn").instantiate()
	game.texts = LillomonTexts.for_language("es")
	add_child_autofree(game)
	game.battle_view.pause = 0.01
	await get_tree().process_frame
	game.screens.close()
	game.save.party = [LillomonMonster.new("acequion", 50), LillomonMonster.new("murallon", 50), LillomonMonster.new("cardonal", 50), LillomonMonster.new("relampardal", 50)]
	game.save.stamps = ["pano", "chatarra", "maqueta", "cantil", "claustro", "yeso", "hogaza", "carrizo", "barrio"]
	game.save.flags = {"rival": true, "league_champion": true, Game.MASK: true}
	game.save.bag = {"bocata": 3}
	game.save.money = 77
	game.world.show_map("sol", Vector2i(22, 6), "up")
	game.save.map = "sol"
	game.save.at = Vector2i(22, 6)
	return game


## Fights two weak creatures with `lent` in place of the team, the first out one point from its next level,
## and returns the battle as it was fought.
func _fight_lent(game: Node, lent: Dictionary) -> LillomonBattle:
	var first: LillomonMonster = lent.party[0]
	first.xp = first.xp_to_next() - 1
	game._lent = lent
	game._stays = true
	var foes: Array = [LillomonMonster.new("pinzarro", 48), LillomonMonster.new("pinzarro", 48)]
	var over := [false]
	var fight := func() -> void:
		await game._fight(foes, false, "%s", false, LillomonTrials.person("gabriel").actor)
		over[0] = true
	fight.call()
	var fought: LillomonBattle = null
	for i in 30000:
		if over[0]:
			break
		if game.dialog.visible:
			game.dialog.advance()
		elif game.battle_view.visible and game.battle_view.battle != null:
			var battle: LillomonBattle = game.battle_view.battle
			if fought == null:
				fought = battle
				battle.coins = 5
				for foe: LillomonMonster in battle.foes:
					foe.hp = 1
			if battle.must_switch and game.battle_view._overlay != null:
				game.battle_view._close_overlay()
				game.battle_view._choose(LillomonBattle.SWITCH + str(battle.party.find(LillomonBattle._first_up(battle.party))), true)
			elif not game.battle_view._busy:
				game.battle_view._choose(LillomonBattle.best_choice(battle.mine, battle.foe))
		await get_tree().process_frame
	assert_true(over[0], "the fight ended")
	game._lent = {}
	game._stays = false
	return fought


func test_a_lent_fight_with_the_player_s_own_creatures_teaches_them_and_pays_as_any_fight() -> void:
	var game: Node = await _game()
	var pair: Array = [game.save.party[2], game.save.party[0]]
	var battle: LillomonBattle = await _fight_lent(game, {"party": pair, "bag": {}, "own": true})
	assert_true(battle.won())
	assert_eq(battle.party, pair, "the pair picked fights, and nobody else of the team")
	assert_true(battle.party[0] == game.save.party[2] and battle.party[1] == game.save.party[0], "they are the creatures of the team, not copies")
	assert_eq(battle.bag, {}, "with the bag it was lent")
	assert_true(battle.teaches, "its own creatures learn")
	assert_true(battle.mask, "and the mask counts as in any fight")
	assert_gt(game.save.party[2].level, 50, "the one that grew in the fight is the one in the team")
	assert_eq(game.save.party.map(func(m: LillomonMonster) -> String: return m.species), ["acequion", "murallon", "cardonal", "relampardal"], "the team is as it was")
	assert_eq([game.save.party[1].level, game.save.party[1].xp, game.save.party[3].xp], [50, 0, 0], "whoever stayed out learnt nothing")
	assert_eq(game.save.money, 77 + 5, "the coins put aside are paid")
	assert_eq(game.save.bag, {"bocata": 3}, "the player's bag is not touched")
	var stored := LillomonSave.load_from()
	assert_eq(stored.party[2].level, game.save.party[2].level, "and the game is saved with it grown")


func test_a_lent_fight_without_own_teaches_nothing_and_pays_nothing() -> void:
	var game: Node = await _game()
	var copies: Array = [LillomonMonster.from_dict(game.save.party[2].to_dict()), LillomonMonster.from_dict(game.save.party[0].to_dict())]
	var battle: LillomonBattle = await _fight_lent(game, {"party": copies, "bag": {}})
	assert_true(battle.won())
	assert_false(battle.teaches or battle.mask, "a lent team learns nothing and wears no mask")
	assert_eq([copies[0].level, copies[0].xp], [50, copies[0].xp_to_next() - 1], "the copy is as it came")
	assert_eq(game.save.party.map(func(m: LillomonMonster) -> Array: return [m.level, m.xp]), [[50, 0], [50, 0], [50, 0], [50, 0]], "and the team too")
	assert_eq(game.save.money, 77, "no coins put aside are paid")


## The game in Hita beside the keeper, past the ending, the book read, with `size` final forms.
func _in_the_lists(size := 4) -> Node:
	var game: Node = await _game()
	game.save.party = _champion(size).party
	game.save.flags[LillomonJousts.READ] = true
	game.save.flags["seen_patio_leones"] = true
	game.world.show_map("hita", Vector2i(15, 28), "up")
	game.save.map = "hita"
	game.save.at = Vector2i(15, 28)
	game._people()
	return game


## Goes through whatever is said until `until`, and returns every line that was shown.
func _hear(game: Node, until: Callable) -> Array:
	var heard: Array = []
	for i in 6000:
		if until.call():
			return heard
		if game.dialog.visible:
			if not heard.has(game.dialog._text.text):
				heard.append(game.dialog._text.text)
			if game.dialog.asking and game.dialog._index == game.dialog._lines.size() - 1:
				game.dialog.answer(0)
			else:
				game.dialog.advance()
		await get_tree().process_frame
	fail_test("the words never ended")
	return heard


func _board(game: Node) -> Node:
	return game.screens.find_child("Jousts", true, false) if game.screens.visible else null


func _riders(game: Node) -> Node:
	return game.screens.find_child("Riders", true, false) if game.screens.visible else null


## Rides against knight `id` from the board that is open with the creatures of `picks` (places in the
## team), until the board is back. `doomed` loses it. Returns the battle fought.
func _ride(game: Node, id: String, picks: Array, doomed := false, until := Callable(), heard: Array = []) -> LillomonBattle:
	game.screens.joust_picked.emit(id)
	var fought: LillomonBattle = null
	var marked := false
	for i in 30000:
		if fought != null and not game.battle_view.visible and (until.call() if until.is_valid() else _board(game) != null):
			return fought
		if game.dialog.visible:
			if not heard.has(game.dialog._text.text):
				heard.append(game.dialog._text.text)
			game.dialog.advance()
		elif _riders(game) != null and not marked:
			marked = true
			for at: int in picks:
				(_riders(game).get_child(at) as Button).pressed.emit()
			(game.screens.find_child("Ride", true, false) as Button).pressed.emit()
		elif game.battle_view.visible and game.battle_view.battle != null:
			var battle: LillomonBattle = game.battle_view.battle
			if fought == null:
				fought = battle
				for m: LillomonMonster in (battle.party if doomed else battle.foes):
					m.hp = 1
					m.aliento = 0
				if doomed:
					for foe: LillomonMonster in battle.foes:
						foe.level = LillomonMonster.MAX_LEVEL
			if battle.must_switch and game.battle_view._overlay != null:
				game.battle_view._close_overlay()
				game.battle_view._choose(LillomonBattle.SWITCH + str(battle.party.find(LillomonBattle._first_up(battle.party))), true)
			elif not game.battle_view._busy:
				game.battle_view._choose(LillomonTechniques.REST if doomed else LillomonBattle.best_choice(battle.mine, battle.foe))
		await get_tree().process_frame
	fail_test("the bout never came back to the board")
	return fought


func test_the_knights_and_the_judge_stand_on_the_sand_once_the_lists_are_open_and_are_nobody_s_fight() -> void:
	var town: Dictionary = LillomonMaps.MAPS[LillomonJousts.MAP]
	var taken := {}
	for n: Dictionary in town.npcs:
		taken[Vector2i(n.at[0], n.at[1])] = n.id
	for k: Dictionary in LillomonJousts.KNIGHTS:
		var who := LillomonMaps.npc(LillomonJousts.MAP, LillomonJousts.PERSON + k.id)
		assert_false(who.is_empty(), "%s stands in the lists" % k.id)
		assert_eq([who.actor, who.name, who.from], [LillomonMaps.npc(LillomonTrials.home(k.id), k.id).actor, k.id, LillomonJousts.OPEN], "%s comes as at home, once the lists are open" % k.id)
		assert_false(who.has("team") or who.has("grade") or who.has("stamp") or who.has("gives"), "%s keeps the fight of home at home" % k.id)
		assert_eq(LillomonMaps.tile(LillomonJousts.MAP, Vector2i(who.at[0], who.at[1])), "a", "%s stands on the sand" % k.id)
		assert_false(LillomonMaps.present(who, {"league_champion": true}), "nobody before the keeper opens them")
		assert_true(LillomonMaps.present(who, {LillomonJousts.OPEN: true}))
		for language: String in ["es", "en"]:
			for key: String in [who.id, who.id + "_2", who.id + "_tied", "joust_title_" + k.id, "name_" + k.id]:
				assert_true(LillomonTexts.WORDS[language].has(key), "%s in %s" % [key, language])
	assert_eq(LillomonTexts.WORDS.es.justa_gabriel, ["El palo ya era una lanza. Solo había que decírselo."])
	assert_eq(LillomonTexts.WORDS.es.joust_title_arturo, "El Caballero de la Capa Más Larga")
	var judge := LillomonMaps.npc(LillomonJousts.MAP, LillomonJousts.JUDGE)
	assert_eq([judge.actor, judge.from], ["carrito", LillomonJousts.OPEN])
	assert_false(judge.has("team") or judge.has("plays") or judge.has("name"), "he only sleeps")
	assert_eq(LillomonTexts.WORDS.es.juez_justas, ["EL JUEZ. Duerme. Nadie le discute."])
	assert_eq(LillomonTexts.WORDS.en.juez_justas, ["THE JUDGE. Asleep. Nobody argues with him."])
	assert_eq(LillomonTexts.WORDS.es.juez_justas_2, ["EL JUEZ. Sigue dormido. La sentencia es firme."])
	assert_eq(LillomonTexts.WORDS.en.juez_justas_2, ["THE JUDGE. Still asleep. The ruling stands."])
	assert_eq([LillomonTexts.WORDS.es.name_juez_justas, LillomonTexts.WORDS.en.name_juez_justas], ["El juez", "The judge"], "he has no other name")
	assert_eq(taken.size(), town.npcs.size(), "everybody stands alone on a tile")
	assert_eq(LillomonMaps.trainers().size(), 282, "nobody of the sand is a trainer of the road")
	for id: String in LillomonMaps.trainers().keys() + LillomonMaps.graded():
		assert_false(id.begins_with(LillomonJousts.PERSON) or id == LillomonJousts.JUDGE)
	assert_eq(LillomonGang.BACK.keys(), LillomonMaps.graded())


func test_the_last_page_read_in_its_house_is_what_the_lists_ask_for() -> void:
	var game: Node = await _game()
	game.world.show_map("casa_museo", Vector2i(5, 2), "up")
	game.save.map = "casa_museo"
	assert_eq(LillomonJousts.missing(game.save), "book")
	game._interacted("sign", "sign_libro_hita")
	var heard: Array = await _hear(game, func() -> bool: return not game.dialog.visible and not game.world.locked)
	assert_eq(heard.size(), 1, "the page reads as it did")
	assert_true(game.save.flags[LillomonJousts.READ])
	assert_eq(LillomonJousts.missing(game.save), "")
	assert_true(LillomonSave.load_from().flags.get(LillomonJousts.READ, false), "and it is saved as read")


func test_the_keeper_says_what_is_missing_and_opens_the_lists_only_with_all_of_it() -> void:
	var game: Node = await _in_the_lists(3)
	var free := func() -> bool: return not game.dialog.visible and not game.world.locked
	var asks := func(key: String) -> void:
		game._interacted("person", "librada")
		var heard: Array = await _hear(game, free)
		assert_eq(heard, game.texts.lines(key), key)
		assert_false(game.screens.visible or game.save.flags.has(LillomonJousts.OPEN), "no board with something missing")
	game.save.flags.erase("league_champion")
	await asks.call("librada_lillostela")
	game.save.flags["league_champion"] = true
	game.save.flags.erase(LillomonJousts.READ)
	await asks.call("librada_book")
	game.save.flags[LillomonJousts.READ] = true
	await asks.call("librada_team")
	assert_false(game.world.people.has("justa_arturo"), "and nobody on the sand yet")
	game.save.party.append(LillomonMonster.new("relampardal", 52))
	game._interacted("person", "librada")
	var first: Array = await _hear(game, func() -> bool: return _board(game) != null)
	assert_eq(first, game.texts.lines("librada_opens"), "the pot and the rules, once")
	assert_true(first.any(func(line: String) -> bool: return line.contains("Pesa. Así no se te sube nada a la cabeza.")))
	assert_true(game.save.flags[LillomonJousts.OPEN])
	for k: Dictionary in LillomonJousts.KNIGHTS:
		assert_true(game.world.people.has(LillomonJousts.PERSON + k.id), "%s has come to the sand" % k.id)
	assert_true(game.world.people.has(LillomonJousts.JUDGE))
	game.screens.joust_picked.emit("")
	await _hear(game, free)
	assert_false(game.screens.visible, "the board is left")
	game._interacted("person", "librada")
	var again: Array = await _hear(game, func() -> bool: return _board(game) != null)
	assert_eq(again, game.texts.lines("librada"), "the rules are read once")
	game.screens.joust_picked.emit("")
	await _hear(game, free)


func test_the_board_has_a_row_a_knight_with_device_title_mount_and_ribbon_and_says_no_number() -> void:
	var game: Node = await _in_the_lists()
	var save: LillomonSave = game.save
	game.screens.show_jousts(save, 5)
	await get_tree().process_frame
	var rows := _board(game)
	assert_eq(rows.get_child_count(), LillomonJousts.KNIGHTS.size())
	for k: Dictionary in LillomonJousts.KNIGHTS:
		var row: Button = rows.find_child("Joust_" + k.id, false, false)
		assert_eq((row.find_child("Title", true, false) as Label).text, game.texts.t("joust_title_" + k.id))
		var mount: Node = row.find_child("Mount", true, false)
		assert_eq(mount.get_child_count(), 1 + LillomonBestiary.elements(k.team[-1][0]).size(), "%s: the mount and its elements" % k.id)
		assert_eq(row.has_meta(LillomonScreens.CLOSED), k.get("last", false), "only whoever closes is shut")
		assert_null(row.find_child("Ribbon_" + k.id, true, false), "no ribbon before it is won")
		var art: TextureRect = row.find_children("*", "TextureRect", true, false)[0]
		assert_eq(art.texture.get_width(), LillomonJousts.SIDE, "the device, dot by dot")
		assert_eq(art.texture.get_image().get_pixel(5, 5), Color(str(k.inks[0])) if k.device[5][5] == "#" else Color(str(k.inks[1])) if k.device[5][5] == "o" else LillomonScreens.DEVICE_CLOTH)
	var last: Dictionary = LillomonJousts.KNIGHTS[-1]
	assert_eq((rows.find_child("Joust_" + last.id, false, false).find_child("Note", true, false) as Label).text, game.texts.t("joust_shut"))
	var said := [game.texts.t("joust_board"), game.texts.t("joust_terms")]
	for label: Label in game.screens.find_children("*", "Label", true, false):
		said.append(label.text)
	for line: String in said:
		for number: String in [str(LillomonJousts.KNIGHTS.size()), "siete", "seven", "seis", " six"]:
			assert_false(line.to_lower().contains(number), "no line counts the knights: %s" % line)
	for k: Dictionary in _others():
		LillomonJousts.win(save, k, 5)
	game.screens.show_jousts(save, 5)
	await get_tree().process_frame
	rows = _board(game)
	for k: Dictionary in _others():
		var row: Button = rows.find_child("Joust_" + k.id, false, false)
		assert_true(row.has_meta(LillomonScreens.CLOSED), "%s has jousted today" % k.id)
		assert_not_null(row.find_child("Ribbon_" + k.id, true, false), "the ribbon is tied")
		assert_eq((row.find_child("Note", true, false) as Label).text, game.texts.t("joust_today"))
	assert_false(rows.find_child("Joust_" + last.id, false, false).has_meta(LillomonScreens.CLOSED), "with every other ribbon the last opens")
	game.screens.show_jousts(save, 6)
	await get_tree().process_frame
	assert_false(_board(game).get_child(0).has_meta(LillomonScreens.CLOSED), "and a knight beaten gives a bout the day after")
	var picked := [null]
	game.screens.joust_picked.connect(func(id: String) -> void: picked[0] = id)
	(_board(game).find_child("Joust_" + last.id, false, false) as Button).pressed.emit()
	assert_eq(picked[0], last.id)


func test_the_riders_are_marked_at_a_touch_and_whoever_rests_is_shown_and_cannot_go() -> void:
	var game: Node = await _in_the_lists(5)
	var save: LillomonSave = game.save
	var picked := [null]
	game.screens.riders_picked.connect(func(group: Array) -> void: picked[0] = group)
	game.screens.show_riders(save, LillomonJousts.PAIR, [])
	await get_tree().process_frame
	assert_eq(_riders(game).get_child_count(), save.party.size())
	assert_eq((game.screens.find_child("Terms", true, false) as Label).text, game.texts.t("riders_first"))
	var go: Button = game.screens.find_child("Ride", true, false)
	assert_false(go.visible, "nothing to confirm with nobody marked")
	(_riders(game).get_child(3) as Button).pressed.emit()
	assert_false(go.visible)
	(_riders(game).get_child(1) as Button).pressed.emit()
	assert_true(go.visible, "two marked: they can ride")
	(_riders(game).get_child(0) as Button).pressed.emit()
	(_riders(game).get_child(1) as Button).pressed.emit()
	assert_false(go.visible, "one taken off the pair")
	(_riders(game).get_child(0) as Button).pressed.emit()
	go.pressed.emit()
	assert_eq(picked[0], [save.party[3], save.party[0]], "a third is never marked, and they go in the order marked")
	LillomonJousts.ride(save, picked[0])
	game.screens.show_riders(save, LillomonJousts.PAIR, LillomonJousts.resting(save.party, LillomonJousts.PAIR))
	await get_tree().process_frame
	assert_eq((game.screens.find_child("Terms", true, false) as Label).text, game.texts.t("riders_rest"), "one line says who rests")
	for at in save.party.size():
		var row: Button = _riders(game).get_child(at)
		assert_eq(row.has_meta(LillomonScreens.CLOSED), save.party[at].rode)
		assert_eq((row.find_child("Note", true, false) as Label).text, game.texts.t("riders_resting" if save.party[at].rode else "riders_free"))
	go = game.screens.find_child("Ride", true, false)
	(_riders(game).get_child(0) as Button).pressed.emit()
	(_riders(game).get_child(1) as Button).pressed.emit()
	assert_false(go.visible, "whoever rests cannot be marked")
	(_riders(game).get_child(2) as Button).pressed.emit()
	assert_true(go.visible)
	game.screens.show_riders(save, LillomonJousts.LAST, LillomonJousts.resting(save.party, LillomonJousts.LAST))
	await get_tree().process_frame
	assert_eq((game.screens.find_child("Terms", true, false) as Label).text, game.texts.t("riders_rest"), "five with two resting leave three")
	save.party.pop_back()
	game.screens.show_riders(save, LillomonJousts.LAST, LillomonJousts.resting(save.party, LillomonJousts.LAST))
	await get_tree().process_frame
	assert_eq((game.screens.find_child("Terms", true, false) as Label).text, game.texts.t("riders_nobody_rests"), "and one line says when nobody has to")
	assert_eq(_riders(game).get_children().filter(func(row: Button) -> bool: return row.has_meta(LillomonScreens.CLOSED)), [])
	picked[0] = null
	game.screens._up.call()
	assert_eq(picked[0], [], "going back picks nobody")


func test_a_bout_won_ties_the_ribbon_pays_once_and_rests_the_pair_and_one_lost_takes_nothing() -> void:
	var game: Node = await _in_the_lists(5)
	var save: LillomonSave = game.save
	save.flags[LillomonJousts.OPEN] = true
	save.box = [LillomonMonster.new("praderon", 50)]
	save.party[4].hp = 1
	save.box[0].hp = 1
	var k: Dictionary = LillomonJousts.KNIGHTS[0]
	game._joust_board()
	await _hear(game, func() -> bool: return _board(game) != null)
	var lost: LillomonBattle = await _ride(game, k.id, [0, 1], true)
	assert_false(lost.won())
	assert_eq(game.world.map, "hita", "nobody wakes anywhere else")
	assert_false(LillomonJousts.tied(save, k.id))
	assert_eq([save.money, save.bag], [77, {"bocata": 3}], "a bout lost takes nothing")
	assert_eq((save.party + save.box).filter(func(m: LillomonMonster) -> bool: return m.hp < m.max_hp()), [], "everybody stands healed, in the team and in the box")
	assert_eq(save.party.map(func(m: LillomonMonster) -> bool: return m.rode), [true, true, false, false, false], "whoever rode rests, lost too")
	var rows := _riders(game)
	assert_null(rows)
	var won: LillomonBattle = await _ride(game, k.id, [2, 3])
	assert_true(won.won())
	assert_eq(game.battle_view.scene, LillomonJousts.SCENE, "fought before the lists")
	assert_eq(won.party, [save.party[2], save.party[3]], "the pair picked, the player's own creatures")
	assert_eq(won.bag, {}, "the bag stays shut")
	assert_true(won.teaches and not won.wild)
	assert_eq(won.foes.map(func(m: LillomonMonster) -> String: return m.species), k.team.map(func(member: Array) -> String: return member[0]))
	assert_eq(won.foes[-1].level, maxi(k.team[-1][1], save.best_level() - LillomonJousts.UNDER))
	assert_true(LillomonJousts.tied(save, k.id))
	assert_eq(save.money, 77 + LillomonJousts.PRIZE)
	assert_eq(save.party.map(func(m: LillomonMonster) -> bool: return m.rode), [false, false, true, true, false], "the mark moves to the new pair")
	assert_eq((save.party + save.box).filter(func(m: LillomonMonster) -> bool: return m.hp < m.max_hp()), [])
	assert_gt(save.party[2].xp + save.party[2].level * 1000, 52000, "they learn")
	assert_true((_board(game).find_child("Joust_" + k.id, false, false) as Button).has_meta(LillomonScreens.CLOSED), "one bout a day once beaten")
	var stored := LillomonSave.load_from()
	assert_true(LillomonJousts.tied(stored, k.id) and stored.party[2].rode, "the ribbon and who rests are saved")
	game.screens.joust_picked.emit("")
	await _hear(game, func() -> bool: return not game.dialog.visible and not game.world.locked and not game.screens.visible)
	game.today = game._day() + 1
	game._interacted("person", LillomonJousts.PERSON + k.id)
	await _hear(game, func() -> bool: return _riders(game) != null)
	assert_eq(_riders(game).get_children().filter(func(row: Button) -> bool: return row.has_meta(LillomonScreens.CLOSED)).size(), 2, "a knight on the sand offers the day's bout, and the pair that rode rests")
	game.screens.riders_picked.emit([])
	await _hear(game, func() -> bool: return not game.dialog.visible and not game.world.locked and not game.screens.visible)
	await game._travel("campina", Vector2i(24, 2), "down")
	assert_eq((save.party + save.box).filter(func(m: LillomonMonster) -> bool: return m.rode), [], "leaving Hita ends the sitting: nobody is left marked")
	assert_true(LillomonJousts.tied(save, k.id), "and the ribbon stays")


func _rural(game: Node) -> Node:
	return game.screens.find_child("Rural", true, false) if game.screens.visible else null


func test_when_the_last_knight_falls_the_whale_ends_the_jousts_once_and_the_rural_lillostela_is_shown() -> void:
	var game: Node = await _in_the_lists(6)
	var save: LillomonSave = game.save
	save.flags[LillomonJousts.OPEN] = true
	save.box = [LillomonMonster.new("praderon", 50)]
	for k: Dictionary in _others():
		LillomonJousts.win(save, k, 1)
	var last: Dictionary = LillomonJousts.KNIGHTS[-1]
	var free := func() -> bool: return not game.dialog.visible and not game.world.locked and not game.screens.visible
	game._joust_board()
	await _hear(game, func() -> bool: return _board(game) != null)
	var heard: Array = []
	var bout: LillomonBattle = await _ride(game, last.id, [0, 2, 4], false, func() -> bool: return _rural(game) != null, heard)
	assert_true(bout.won())
	assert_eq(bout.party.size(), LillomonJousts.LAST, "three ride against whoever closes")
	assert_eq(bout.foes.size(), LillomonJousts.LAST)
	for line: String in game.texts.lines("whale_ends"):
		assert_has(heard, line)
	assert_has(heard, "Ha abrazado a todos. A la grada también.")
	assert_true(save.flags[LillomonJousts.WON] and save.flags[LillomonJousts.HUGGED])
	assert_true(LillomonSave.load_from().flags.get(LillomonJousts.HUGGED, false), "saved as seen before the sheet is closed")
	assert_eq(game.battle_view.battle, bout, "the whale is not fought")
	assert_true(save.seen.has(WHALE) and not save.caught.has(WHALE), "seen, and not had")
	assert_eq((save.party + save.box).filter(func(m: LillomonMonster) -> bool: return m.hp < m.max_hp() or m.aliento < m.max_aliento()), [], "everybody is healed")
	assert_eq((_rural(game).find_child("RuralRibbons", true, false) as Control).get_child_count(), LillomonJousts.KNIGHTS.size(), "every ribbon hangs on it")
	(game.screens.find_child("LillostelaOn", true, false) as Button).pressed.emit()
	await _hear(game, free)
	assert_null(_board(game), "the board is not brought back over the ending")
	assert_eq(game.world.get_children().filter(func(c: Node) -> bool: return c is ColorRect and c.visible and (c as ColorRect).size.x > 2000.0), [], "the lists are lit again")
	game._interacted("person", "librada")
	var after: Array = await _hear(game, func() -> bool: return _board(game) != null)
	assert_eq(after, game.texts.lines("librada_won"), "the day after she speaks of it, and it does not come twice")
	game.screens.joust_picked.emit("")
	await _hear(game, free)
	game._whale_came = true
	game._interacted("person", LillomonJousts.PERSON + last.id)
	var later: Array = await _hear(game, free)
	assert_eq(later, game.texts.lines(LillomonJousts.PERSON + last.id + "_dudu_again") + game.texts.lines(LillomonJousts.PERSON + last.id + "_after"), "a knight speaks of the ending afterwards, the last one after his own errand")
	game._joust_board()
	await _hear(game, func() -> bool: return _board(game) != null)
	assert_false(game._whale_came, "an ending seen from the sand does not shut the board the next time")
	game.screens.joust_picked.emit("")
	await _hear(game, free)
	save.flags[LillomonJousts.JOINED] = true
	game._interacted("person", "librada")
	assert_eq(await _hear(game, func() -> bool: return _board(game) != null), game.texts.lines("librada_whole"), "and with the whale joined she no longer sends anybody to the bridge")
	game.screens.joust_picked.emit("")
	await _hear(game, free)
	for k: Dictionary in LillomonJousts.KNIGHTS:
		for language: String in ["es", "en"]:
			assert_true(LillomonTexts.WORDS[language].has(LillomonJousts.PERSON + k.id + "_after"), "%s speaks of it in %s" % [k.id, language])
	save.party[0].rode = true
	for m: LillomonMonster in save.party:
		m.hp = 0
	game._fall()
	assert_eq(save.party.filter(func(m: LillomonMonster) -> bool: return m.rode), [], "a fight lost that wakes the player elsewhere ends the sitting")
	game._waking = false


func test_a_game_closed_before_the_whale_was_seen_sees_it_from_the_keeper() -> void:
	var game: Node = await _in_the_lists(4)
	var save: LillomonSave = game.save
	save.flags[LillomonJousts.OPEN] = true
	for k: Dictionary in LillomonJousts.KNIGHTS:
		LillomonJousts.win(save, k, 1)
	assert_false(save.flags.has(LillomonJousts.HUGGED))
	save.party[1].hp = 1
	game._interacted("person", "librada")
	var heard: Array = await _hear(game, func() -> bool: return _rural(game) != null)
	assert_eq(heard, game.texts.lines("whale_ends"), "it cannot be missed")
	assert_eq(save.party[1].hp, save.party[1].max_hp())
	assert_true(save.flags[LillomonJousts.HUGGED])
	(game.screens.find_child("LillostelaOn", true, false) as Button).pressed.emit()
	await _hear(game, func() -> bool: return not game.dialog.visible and not game.world.locked and not game.screens.visible)


func test_the_rural_lillostela_holds_the_ribbons_in_a_grid_sized_from_the_list_and_who_signs() -> void:
	var game: Node = await _in_the_lists(4)
	var save: LillomonSave = game.save
	assert_true(ResourceLoader.exists("res://assets/ui/lillostela_rural.png"))
	var art: Texture2D = load("res://assets/ui/lillostela_rural.png")
	assert_eq(Vector2(art.get_size()), LillomonScreens.LILLOSTELA, "the gold one's size")
	assert_eq([LillomonScreens.rural_columns(7), LillomonScreens.rural_columns(9), LillomonScreens.rural_columns(10), LillomonScreens.rural_columns(1)], [3, 3, 4, 1])
	assert_eq([LillomonScreens.rural_slot(0, 7), LillomonScreens.rural_slot(5, 7)], [Vector2(0.5, 0.5), Vector2(2.5, 1.5)], "a full row hangs from the left")
	assert_eq(LillomonScreens.rural_slot(6, 7), Vector2(1.5, 2.5), "one alone in the last row hangs in the middle")
	assert_eq([LillomonScreens.rural_slot(8, 10), LillomonScreens.rural_slot(9, 10)], [Vector2(1.5, 2.5), Vector2(2.5, 2.5)], "and two of four as well")
	assert_eq(LillomonScreens.rural_slot(8, 9), Vector2(2.5, 2.5), "a full last row is left as it is")
	var tied := LillomonScreens.ribbon(LillomonJousts.KNIGHTS[0], 40.0)
	assert_true(tied is LillomonWidgets.Ribbon, "a ribbon is drawn as one: a pin, two bands and a swallowtail")
	assert_eq((tied as LillomonWidgets.Ribbon).inks, LillomonJousts.KNIGHTS[0].inks)
	assert_gt(tied.custom_minimum_size.y, tied.custom_minimum_size.x, "taller than wide")
	tied.free()
	LillomonJousts.win(save, LillomonJousts.KNIGHTS[1], 1)
	LillomonJousts.win(save, LillomonJousts.KNIGHTS[-1], 1)
	var closed := [false]
	game.screens.lillostela_closed.connect(func() -> void: closed[0] = true)
	game.screens.show_lillostela(save, false, true)
	await get_tree().process_frame
	var sheet: TextureRect = _rural(game)
	assert_null(game.screens.find_child("Lillostela", true, false), "not the gold one")
	var said := func(part: String) -> String: return (sheet.find_child(part, true, false) as Label).text
	assert_eq(said.call("RuralTitle"), "Lillostela Rural")
	assert_eq(said.call("RuralDry"), "de secano")
	assert_eq(said.call("RuralName"), game.screens.lillostela_line(save))
	assert_string_contains(said.call("RuralWhale"), "Ballenares")
	assert_eq(said.call("RuralSigned"), "Por el autor del libro, que no ha podido venir, firma Librada.")
	assert_eq([LillomonTexts.WORDS.en.rural_title, LillomonTexts.WORDS.en.rural_dry], ["Rural Lillostela", "dryland"])
	var hung: Control = sheet.find_child("RuralRibbons", true, false)
	assert_eq(hung.get_children().map(func(c: Node) -> String: return c.name), ["Ribbon_" + LillomonJousts.KNIGHTS[1].id, "Ribbon_" + LillomonJousts.KNIGHTS[-1].id])
	var scale: float = sheet.size.x / LillomonScreens.LILLOSTELA.x
	var paper := Rect2(LillomonScreens.RURAL_RIBBONS.position * scale, LillomonScreens.RURAL_RIBBONS.size * scale)
	for one: Control in hung.get_children():
		assert_true(paper.encloses(Rect2(one.position, one.get_combined_minimum_size())), "%s hangs inside the paper kept for the ribbons" % one.name)
	assert_ne((hung.get_child(0) as Control).position, (hung.get_child(1) as Control).position)
	for label: Label in sheet.find_children("*", "Label", true, false):
		assert_false(label.text.contains(str(LillomonJousts.KNIGHTS.size())), "the sheet counts nothing")
	(game.screens.find_child("LillostelaOn", true, false) as Button).pressed.emit()
	assert_true(closed[0])
	game.screens.show_lillostela(save, false)
	await get_tree().process_frame
	assert_not_null(game.screens.find_child("Lillostela", true, false), "the gold one is as it was")
	assert_null(game.screens.find_child("RuralTitle", true, false))


func test_the_pass_shows_the_ribbons_from_the_first_and_the_rural_lillostela_once_the_lists_are_won() -> void:
	var game: Node = await _in_the_lists(4)
	var save: LillomonSave = game.save
	game.screens.show_pass(save)
	await get_tree().process_frame
	assert_null(game.screens.find_child("Ribbons", true, false), "a game with no ribbon shows none")
	assert_null(game.screens.find_child("SeeRural", true, false))
	assert_not_null(game.screens.find_child("SeeLillostela", true, false))
	LillomonJousts.win(save, LillomonJousts.KNIGHTS[2], 1)
	game.screens.show_pass(save)
	await get_tree().process_frame
	var row: Node = game.screens.find_child("Ribbons", true, false)
	assert_eq(row.get_child_count(), 2, "its words and the ribbon held")
	assert_eq((row.get_child(0) as Label).text, game.texts.t("pass_ribbons"))
	assert_eq(row.get_child(1).name, "Ribbon_" + LillomonJousts.KNIGHTS[2].id)
	assert_null(game.screens.find_child("SeeRural", true, false), "no sheet before the lists are won")
	for k: Dictionary in LillomonJousts.KNIGHTS:
		LillomonJousts.win(save, k, 1)
	game.screens.show_pass(save)
	await get_tree().process_frame
	assert_eq(game.screens.find_child("Ribbons", true, false).get_child_count(), 1 + LillomonJousts.KNIGHTS.size())
	(game.screens.find_child("SeeRural", true, false) as Button).pressed.emit()
	await get_tree().process_frame
	assert_not_null(_rural(game))
	(game.screens.find_child("LillostelaOn", true, false) as Button).pressed.emit()
	await get_tree().process_frame
	assert_not_null(game.screens.find_child("SeeLillostela", true, false), "and back to the pass")


## The game on the campiña beside the wake, the lists won and the ending seen, with treats.
func _by_the_wake(beside := Vector2i.LEFT) -> Node:
	var game: Node = await _in_the_lists(4)
	for k: Dictionary in LillomonJousts.KNIGHTS:
		LillomonJousts.win(game.save, k, 1)
	game.save.flags[LillomonJousts.HUGGED] = true
	game.save.bag = {"palomitas": 9}
	_stand(game, LillomonJousts.WAKE_AT + beside)
	return game


func _stand(game: Node, at: Vector2i) -> void:
	game.save.map = LillomonJousts.WAKE_MAP
	game.save.at = at
	game._enter_world()
	game.world.show_map(LillomonJousts.WAKE_MAP, at, "right")
	game._people()


## Waits `seconds` standing where the player is, a second at a time.
func _wait(game: Node, seconds: int) -> void:
	for i in seconds:
		game._wait_for_the_whale(1.0)


## A seed whose first roll is under `under`, or at least `over` when that is given.
func _seed(under: float, over := -1.0) -> int:
	var probe := RandomNumberGenerator.new()
	for n in 5000:
		probe.seed = n
		var roll := probe.randf()
		if (over < 0.0 and roll < under) or (over >= 0.0 and roll >= over):
			return n
	return 0


## Goes through the whale's coming until the player is free. `ending` is "joins", "fed", "gone" or
## "lost". Returns the fight and fills `heard`.
func _meet(game: Node, ending: String, heard: Array) -> LillomonBattle:
	var fought: LillomonBattle = null
	for i in 30000:
		if fought != null and not game.battle_view.visible and not game.dialog.visible and not game.world.locked:
			return fought
		if game.dialog.visible:
			if not heard.has(game.dialog._text.text):
				heard.append(game.dialog._text.text)
			game.dialog.advance()
		elif game.battle_view.visible and game.battle_view.battle != null:
			var battle: LillomonBattle = game.battle_view.battle
			if fought == null:
				fought = battle
				for m: LillomonMonster in (battle.party if ending == "lost" else battle.foes):
					m.hp = 1
					m.aliento = 0
			if battle.must_switch and game.battle_view._overlay != null:
				game.battle_view._close_overlay()
				game.battle_view._choose(LillomonBattle.SWITCH + str(battle.party.find(LillomonBattle._first_up(battle.party))), true)
			elif not game.battle_view._busy:
				if battle.yielded != null:
					battle.rng.seed = _seed(0.2) if ending == "joins" else _seed(0.0, 0.99)
					game.battle_view._choose(LillomonBattle.LEAVE if ending == "gone" else LillomonBattle.ITEM + "palomitas")
				else:
					game.battle_view._choose(LillomonTechniques.REST if ending == "lost" else LillomonBattle.best_choice(battle.mine, battle.foe))
		elif fought == null and i > 600:
			break
		await get_tree().process_frame
	fail_test("the whale's coming never ended")
	return fought


func _wake_lies(game: Node) -> bool:
	return is_instance_valid(game._wake_shape) and not game._wake_shape.is_queued_for_deletion() and game._wake_shape.get_parent() == game.world.standing


func test_the_wake_rests_on_open_ground_by_the_bridge_from_the_lists_won_until_the_whale_joins() -> void:
	var map := LillomonJousts.WAKE_MAP
	var at := LillomonJousts.WAKE_AT
	assert_true(LillomonMaps.walkable(map, at), "on ground that is walked")
	assert_eq(LillomonMaps.tile(map, at), ".", "open ground: no grass, path or roof")
	assert_true(LillomonMaps.npc_at(map, at).is_empty() and LillomonMaps.sign_at(map, at) == "" and LillomonMaps.exit_at(map, at).is_empty())
	for thing: Dictionary in LillomonMaps.finds(map) + LillomonMaps.obstacles(map) + LillomonMaps.MAPS[map].npcs:
		assert_gt(maxi(absi(int(thing.at[0]) - at.x), absi(int(thing.at[1]) - at.y)), 0, "nothing stands on it: %s" % thing.id)
	for side: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.DOWN]:
		assert_true(LillomonMaps.walkable(map, at + side), "and it can be stood beside")
	assert_true(LillomonMaps.MAPS[map].over.any(func(o: Dictionary) -> bool: return o.picture == "puente_badiel" and absf(float(o.floor[0]) - at.x) <= 6.0 and absf(float(o.floor[1]) - at.y) <= 4.0), "by the bridge")
	assert_true(ResourceLoader.exists("res://assets/objects/%s.png" % LillomonJousts.WAKE_PICTURE))
	assert_false(LillomonJousts.waits({}))
	assert_false(LillomonJousts.waits({LillomonJousts.WON: true}), "not before the ending has been seen")
	assert_true(LillomonJousts.waits({LillomonJousts.HUGGED: true}))
	assert_false(LillomonJousts.waits({LillomonJousts.HUGGED: true, LillomonJousts.JOINED: true}))
	assert_false(LillomonJousts.JOINED.begins_with(LillomonSave.WAYFARER), "it is no Wayfarer")
	var game: Node = await _in_the_lists(4)
	_stand(game, at + Vector2i.LEFT)
	assert_false(_wake_lies(game), "no wake before the lists are won")
	_wait(game, 9)
	assert_false(game.dialog.visible or game.battle_view.visible, "and nothing to wait for")
	game.save.flags[LillomonJousts.WON] = true
	game._people()
	assert_false(_wake_lies(game), "nor before their ending has been seen")
	game.save.flags[LillomonJousts.HUGGED] = true
	game._people()
	assert_true(_wake_lies(game))
	var first: Node = game._wake_shape
	game._people()
	assert_eq(game._wake_shape, first, "one wake, however often the map is looked over")
	game.save.flags[LillomonJousts.JOINED] = true
	game._people()
	await get_tree().process_frame
	assert_false(_wake_lies(game), "gone once the whale has joined")
	_wait(game, 9)
	assert_false(game.dialog.visible or game.battle_view.visible)


func test_walking_past_the_wake_brings_nothing_and_three_seconds_of_standing_still_bring_the_whale() -> void:
	var game: Node = await _by_the_wake()
	var save: LillomonSave = game.save
	var beside := LillomonJousts.WAKE_AT + Vector2i.LEFT
	_wait(game, 2)
	_stand(game, LillomonJousts.WAKE_AT + Vector2i.DOWN)
	_wait(game, 2)
	_stand(game, LillomonJousts.WAKE_AT + Vector2i.RIGHT)
	_wait(game, 2)
	assert_false(game.dialog.visible, "walked past: two seconds a tile is not waiting")
	game.world.held = Vector2i.LEFT
	_wait(game, 9)
	assert_false(game.dialog.visible, "nor is pushing on")
	game.world.held = Vector2i.ZERO
	_stand(game, LillomonJousts.WAKE_AT + Vector2i.LEFT * 2)
	_wait(game, 9)
	assert_false(game.dialog.visible, "nor standing a tile further off")
	_stand(game, beside)
	_wait(game, 3)
	assert_true(game.dialog.visible, "three seconds beside it")
	var heard: Array = []
	var fight: LillomonBattle = await _meet(game, "gone", heard)
	assert_eq(heard.slice(0, 2), game.texts.lines("whale_waited"))
	assert_has(heard, "No se la busca. Se la espera.")
	for language: String in ["es", "en"]:
		for key: String in ["whale_waited", "whale_meets", "whale_fed", "whale_gone", "whale_joined"]:
			assert_true(LillomonTexts.WORDS[language].has(key), "%s in %s" % [key, language])
	assert_eq([fight.foes.size(), fight.foes[0].species, fight.foes[0].level], [1, WHALE, LillomonMaps.LEGEND_LEVEL])
	assert_true(fight.wild and fight.rare, "met as a Wayfarer is: the dart has nothing to say")
	assert_eq(heard[-1], game.texts.t("whale_gone"))
	assert_false(save.flags.has(LillomonJousts.JOINED) or save.caught.has(WHALE))
	assert_true(_wake_lies(game), "the wake stays for the next time")
	_wait(game, 9)
	assert_false(game.dialog.visible or game.battle_view.visible, "it does not come again to whoever has not moved")
	_stand(game, LillomonJousts.WAKE_AT + Vector2i.DOWN)
	_wait(game, 1)
	_stand(game, beside)
	_wait(game, 3)
	heard = []
	await _meet(game, "fed", heard)
	assert_eq(heard[-1], game.texts.t("whale_fed"), "a treat eaten is remembered")
	assert_eq(save.fed(WHALE), 1)
	_stand(game, LillomonJousts.WAKE_AT + Vector2i.DOWN)
	_wait(game, 1)
	_stand(game, beside)
	_wait(game, 3)
	heard = []
	await _meet(game, "joins", heard)
	assert_true(save.caught.has(WHALE) and save.flags[LillomonJousts.JOINED], "it joins by being won over")
	assert_true(LillomonSave.load_from().flags.get(LillomonJousts.JOINED, false), "stored as joined")
	assert_eq(heard[-1], game.texts.t("whale_joined") % "Ballenares")
	assert_eq(save.wayfarers().size(), 0, "and the Wayfarers are who they were")
	await get_tree().process_frame
	assert_false(_wake_lies(game), "the wake is gone")
	_stand(game, LillomonJousts.WAKE_AT + Vector2i.DOWN)
	_stand(game, beside)
	_wait(game, 9)
	assert_false(game.dialog.visible or game.battle_view.visible)


func test_a_bag_without_treats_a_team_worn_out_or_a_fight_lost_leave_the_whale_waiting() -> void:
	var game: Node = await _by_the_wake()
	var save: LillomonSave = game.save
	var free := func() -> bool: return not game.dialog.visible and not game.world.locked
	save.bag = {"cantimplora": 3}
	_wait(game, 3)
	assert_eq(await _hear(game, free), [game.texts.t("andariego_no_treats")])
	assert_false(game.battle_view.visible)
	save.bag = {"palomitas": 2}
	for m: LillomonMonster in save.party:
		m.hp = 0
	_stand(game, LillomonJousts.WAKE_AT + Vector2i.DOWN)
	_wait(game, 3)
	assert_eq(await _hear(game, free), [game.texts.t("tired")])
	save.heal()
	_stand(game, LillomonJousts.WAKE_AT + Vector2i.LEFT)
	_wait(game, 3)
	var heard: Array = []
	var fight: LillomonBattle = await _meet(game, "lost", heard)
	assert_false(fight.won())
	assert_ne(game.world.map, LillomonJousts.WAKE_MAP, "a fight lost wakes the player as any other")
	assert_false(save.flags.has(LillomonJousts.JOINED))
	_stand(game, LillomonJousts.WAKE_AT + Vector2i.LEFT)
	assert_true(_wake_lies(game), "and the wake is there on coming back")


func test_the_album_counts_the_whale_like_any_other_and_says_it_is_waited_for() -> void:
	var game: Node = await _in_the_lists(4)
	var save: LillomonSave = game.save
	assert_eq(game.texts.home_line(WHALE), game.texts.t("lives_whale"))
	assert_string_contains(LillomonTexts.WORDS.en.lives_whale, "wait")
	assert_eq(LillomonBestiary.pages()[133], WHALE, "the last page of the legendaries")
	save.seen = {"acequion": true}
	save.caught = {"acequion": true}
	var said := func() -> String:
		game.screens.show_bestiary(save)
		await get_tree().process_frame
		for label: Label in game.screens.find_children("*", "Label", true, false):
			if label.text.begins_with(game.texts.t("bestiary_count").get_slice("%", 0)):
				return label.text
		return ""
	assert_eq(await said.call(), game.texts.t("bestiary_count") % [1, 1, LillomonMaps.locals().size()])
	save.meet(WHALE)
	assert_eq(await said.call(), game.texts.t("bestiary_count") % [2, 1, LillomonMaps.locals().size()], "seen in the ending, it counts as seen")
	save.caught[WHALE] = true
	assert_eq(await said.call(), game.texts.t("bestiary_count") % [2, 2, LillomonMaps.locals().size()], "and as the player's once it joins")


func test_the_knights_come_to_the_sand_at_once_and_nobody_lands_on_the_player_or_beside_the_keeper() -> void:
	var game: Node = await _in_the_lists(4)
	var town: Dictionary = LillomonMaps.MAPS[LillomonJousts.MAP]
	var keeper := LillomonMaps.npc(LillomonJousts.MAP, "librada")
	var beside: Array = [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT].map(func(d: Vector2i) -> Vector2i: return Vector2i(keeper.at[0], keeper.at[1]) + d)
	var late: Array = town.npcs.filter(func(n: Dictionary) -> bool: return n.get("from", "") == LillomonJousts.OPEN)
	assert_eq(late.size(), LillomonJousts.KNIGHTS.size() + 1, "the knights and the judge")
	for n: Dictionary in late:
		assert_false(beside.has(Vector2i(n.at[0], n.at[1])), "%s does not appear where the keeper is spoken to from, which is where the player stands" % n.id)
		assert_false(game.world.people.has(n.id), "%s is not there before" % n.id)
	for from: Vector2i in beside:
		if not LillomonMaps.walkable(LillomonJousts.MAP, from):
			continue
		game.save.flags.erase(LillomonJousts.OPEN)
		game.world.show_map(LillomonJousts.MAP, from, "up")
		game._people()
		game._interacted("person", "librada")
		await _hear(game, func() -> bool: return _board(game) != null)
		for n: Dictionary in late:
			assert_true(game.world.people.has(n.id), "%s is on the sand at once" % n.id)
			assert_true(is_instance_valid(game.world.people[n.id].sprite) and game.world.people[n.id].sprite.visible, "%s is drawn" % n.id)
			assert_eq(game.world.people[n.id].at, Vector2i(n.at[0], n.at[1]))
			assert_ne(game.world.people[n.id].at, game.world.player_at, "nobody on the player")
			assert_eq(game.world.person_at(Vector2i(n.at[0], n.at[1])), n.id, "%s can be walked up to and spoken to" % n.id)
		game.screens.joust_picked.emit("")
		await _hear(game, func() -> bool: return not game.dialog.visible and not game.world.locked and not game.screens.visible)
	assert_eq(game.world.map, LillomonJousts.MAP, "all without leaving Hita")
	game._interacted("person", LillomonJousts.JUDGE)
	assert_eq(await _hear(game, func() -> bool: return not game.dialog.visible and not game.world.locked), game.texts.lines(LillomonJousts.JUDGE))
	var stood: Array = game.world.people.keys()
	for k: Dictionary in LillomonJousts.KNIGHTS:
		LillomonJousts.win(game.save, k, 1)
	game._interacted("person", "librada")
	await _hear(game, func() -> bool: return _rural(game) != null)
	(game.screens.find_child("LillostelaOn", true, false) as Button).pressed.emit()
	await _hear(game, func() -> bool: return not game.dialog.visible and not game.world.locked and not game.screens.visible)
	assert_eq(game.world.people.keys(), stood, "the ending brings nobody to Hita and takes nobody away")
	for id: String in stood:
		assert_true(is_instance_valid(game.world.people[id].sprite), "%s still stands" % id)


func test_the_wait_beside_the_wake_does_not_count_under_a_menu_a_dialog_or_a_fight_and_starts_again_after() -> void:
	var game: Node = await _by_the_wake()
	var quiet := func() -> bool: return not game.dialog.visible and not game.battle_view.visible
	_wait(game, 2)
	game.screens.show_pass(game.save)
	_wait(game, 9)
	assert_true(quiet.call(), "no count under a menu")
	game.screens.close()
	_wait(game, 2)
	assert_true(quiet.call(), "and from nothing once it is shut")
	game.dialog.say("", "", ["…"])
	_wait(game, 9)
	assert_eq(game.dialog._lines, ["…"], "no count under a dialog")
	game.dialog.advance()
	game.dialog.advance()
	assert_false(game.dialog.visible)
	_wait(game, 2)
	assert_true(quiet.call(), "and from nothing once it is read")
	game.battle_view.visible = true
	_wait(game, 9)
	game.battle_view.visible = false
	_wait(game, 2)
	assert_true(quiet.call(), "nor under a fight, and from nothing after it")
	game.world.locked = true
	_wait(game, 9)
	game.world.locked = false
	_wait(game, 2)
	assert_true(quiet.call(), "nor while the player is held")
	_stand(game, LillomonJousts.WAKE_AT + Vector2i.RIGHT)
	_wait(game, 2)
	assert_true(quiet.call(), "a step starts it again")
	_wait(game, 1)
	assert_true(game.dialog.visible, "three whole seconds bring it")
	await _meet(game, "gone", [])


func test_who_signs_the_rural_lillostela_is_written_inside_the_sheet() -> void:
	var game: Node = await _in_the_lists(4)
	game.screens.show_lillostela(game.save, false, true)
	await get_tree().process_frame
	await get_tree().process_frame
	var sheet: TextureRect = _rural(game)
	var signed: Label = sheet.find_child("RuralSigned", true, false)
	assert_true(Rect2(Vector2.ZERO, sheet.size).encloses(Rect2(signed.position, signed.size)), "the line of who signs lies on the sheet: %s" % Rect2(signed.position, signed.size))
	assert_between(signed.get_line_count(), 1, 4, "in a few lines")
