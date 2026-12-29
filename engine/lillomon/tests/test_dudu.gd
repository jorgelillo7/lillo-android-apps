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
	assert_eq(order.size(), LillomonBestiary.SPECIES.size())
	assert_eq(order.slice(133, 136), ["ballenares", SMALL, KING])
	var numbers := LillomonScreens.page_numbers()
	assert_eq([numbers[SMALL], numbers[KING]], [135, 136])
	assert_eq([numbers["cubitin"], numbers["galletin"], numbers["cortadon"], numbers["mayriton"], numbers["ballenares"]], [123, 124, 125, 131, 134])
	assert_eq(LillomonBestiary.LAST_PAGES[0], SMALL)
	assert_eq(LillomonBestiary.SPECIES.keys().slice(134, 136), [SMALL, KING], "written after everybody before them, so nobody's place in the list moves")
	assert_eq(LillomonBestiary.LEGEND_PAGES[-1], "ballenares")


func test_the_line_lives_in_no_grass_and_nobody_puts_it_up_or_hands_it_over() -> void:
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
				assert_eq([SMALL, KING].has(member[0]), n.id == "arturo" and member[0] == SMALL, "only the one who sleeps with it brings it to a fight (%s)" % n.id)
	for id: String in LillomonGang.BACK:
		for member: Array in LillomonGang.BACK[id]:
			assert_eq([SMALL, KING].has(member[0]), id == "arturo" and member[0] == KING, "and only he comes back with its king (%s)" % id)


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


func _game() -> Node:
	LilloSettings.redirect = SAVE
	LilloSettings.wipe(SAVE)
	var game: Node = load("res://main.tscn").instantiate()
	game.texts = LillomonTexts.for_language("es")
	add_child_autofree(game)
	game.battle_view.pause = 0.01
	await get_tree().process_frame
	game.screens.close()
	game.save.party = [LillomonMonster.new("acequion", 52), LillomonMonster.new("murallon", 52), LillomonMonster.new("cardonal", 52), LillomonMonster.new("relampardal", 52)]
	game.save.stamps = ["pano", "chatarra", "maqueta", "cantil", "claustro", "yeso", "hogaza", "carrizo", "barrio"]
	game.save.flags = {"rival": true, "league_champion": true, Game.MASK: true, LillomonJousts.READ: true, LillomonJousts.OPEN: true, "seen_patio_leones": true}
	game.save.bag = {"bocata": 3}
	_stand(game, LillomonJousts.MAP, Vector2i(15, 28))
	return game


func _stand(game: Node, map: String, at: Vector2i) -> void:
	game.save.map = map
	game.save.at = at
	game._enter_world()
	game.world.show_map(map, at, "right")
	game._people()


## Every ribbon tied on day 1, so that no bout is offered on that day.
func _all_tied(game: Node) -> void:
	game.today = 1
	for k: Dictionary in LillomonJousts.KNIGHTS:
		LillomonJousts.win(game.save, k, 1)


func _free(game: Node) -> bool:
	return not game.dialog.visible and not game.world.locked and not game.screens.visible


## Goes through whatever is said until the player is free, and returns every line that was shown.
func _hear(game: Node) -> Array:
	var heard: Array = []
	for i in 6000:
		if i > 2 and _free(game):
			return heard
		if game.dialog.visible:
			if not heard.has(game.dialog._text.text):
				heard.append(game.dialog._text.text)
			if game.dialog.asking and game.dialog._index == game.dialog._lines.size() - 1:
				game.dialog.answer(1)
			else:
				game.dialog.advance()
		await get_tree().process_frame
	fail_test("the words never ended")
	return heard


func _ask_arturo(game: Node) -> Array:
	game._interacted("person", LillomonJousts.PERSON + LillomonJousts.LOST_OF)
	return await _hear(game)


func _mark_shows(game: Node) -> bool:
	return is_instance_valid(game._lost_shape) and not game._lost_shape.is_queued_for_deletion() and game._lost_shape.get_parent() == game.world.standing


func _wake_lies(game: Node) -> bool:
	return is_instance_valid(game._wake_shape) and not game._wake_shape.is_queued_for_deletion() and game._wake_shape.get_parent() == game.world.standing


## A second at a time, both waits counted as a frame counts them.
func _wait(game: Node, seconds: int) -> void:
	for i in seconds:
		game._wait_for_the_whale(1.0)
		game._wait_for_the_lost_one(1.0)


func _owned(game: Node) -> Array:
	return (game.save.party + game.save.box).filter(func(m: LillomonMonster) -> bool: return m.species == SMALL)


func test_arturo_tells_of_the_lost_brother_only_with_his_ribbon_held_and_at_every_stage_after() -> void:
	var told: Array = LillomonTexts.WORDS.es.justa_arturo_dudu
	assert_eq(LillomonJousts.LOST_OF, "arturo")
	var game: Node = await _game()
	var save: LillomonSave = game.save
	for k: Dictionary in LillomonJousts.KNIGHTS:
		if not k.get("last", false):
			LillomonJousts.win(save, k, 1)
	game.today = 1
	var before: Array = await _ask_arturo(game)
	for line: String in told:
		assert_does_not_have(before, line, "nothing of it before his ribbon")
	assert_false(save.flags.has(LillomonJousts.LOST_TOLD))
	for stage: Array in [[], [LillomonJousts.HUGGED], [LillomonJousts.HUGGED, LillomonJousts.JOINED]]:
		game = await _game()
		save = game.save
		_all_tied(game)
		for flag: String in stage:
			save.flags[flag] = true
		var who := LillomonMaps.npc(LillomonJousts.MAP, LillomonJousts.PERSON + "arturo")
		assert_true(LillomonMaps.present(who, save.flags), "he stands on the sand at stage %s" % [stage])
		assert_false(LillomonJousts.sought(save.flags))
		var heard: Array = await _ask_arturo(game)
		assert_eq(heard.slice(0, told.size()), told, "the whole of it the first time, at stage %s" % [stage])
		assert_has(heard, game.texts.lines("justa_arturo_after" if stage.has(LillomonJousts.HUGGED) else "justa_arturo_tied")[0], "and then what he says of the day")
		assert_true(save.flags[LillomonJousts.LOST_TOLD] and LillomonJousts.sought(save.flags))
		assert_true(LillomonSave.load_from().flags.get(LillomonJousts.LOST_TOLD, false), "kept at once")
		var again: Array = await _ask_arturo(game)
		assert_eq(again[0], game.texts.lines("justa_arturo_dudu_again")[0], "then where, again")
		for line: String in told:
			assert_does_not_have(again, line)
		save.flags[LillomonJousts.LOST_JOINED] = true
		var found: Array = await _ask_arturo(game)
		assert_eq(found[0], game.texts.lines("justa_arturo_dudu_found")[0], "and thanks once it is found")
		var later: Array = await _ask_arturo(game)
		assert_eq(later.size(), 1, "said once: %s" % [later])
		assert_does_not_have(later, found[0])
	for language: String in ["es", "en"]:
		for key: String in ["justa_arturo_dudu", "justa_arturo_dudu_again", "justa_arturo_dudu_found", "dudu_comes", "dudu_joins", "dudu_goal", "arturo_after_3"]:
			assert_true(LillomonTexts.WORDS[language].has(key), "%s in %s" % [key, language])
		assert_string_contains(str(LillomonTexts.WORDS[language].justa_arturo_dudu[1]), str(LillomonTexts.WORDS[language].map_campina).get_slice(" ", 1))
		assert_string_contains(str(LillomonTexts.WORDS[language].arturo_after_3[0]), "Dudú")


func test_the_bout_won_against_arturo_ends_with_his_word_of_the_brother_before_the_whale_comes() -> void:
	var game: Node = await _game()
	var save: LillomonSave = game.save
	save.party.append(LillomonMonster.new("campanaria", 52))
	save.party.append(LillomonMonster.new("hornazo", 52))
	for k: Dictionary in LillomonJousts.KNIGHTS:
		if not k.get("last", false):
			LillomonJousts.win(save, k, 1)
	game._joust(LillomonJousts.knight("arturo"))
	var heard: Array = []
	var marked := false
	var fought := false
	for i in 30000:
		if save.flags.get(LillomonJousts.HUGGED, false):
			break
		if game.dialog.visible:
			if not heard.has(game.dialog._text.text):
				heard.append(game.dialog._text.text)
			game.dialog.advance()
		elif game.screens.visible and game.screens.find_child("Riders", true, false) != null and not marked:
			marked = true
			for at: int in [0, 2, 4]:
				(game.screens.find_child("Riders", true, false).get_child(at) as Button).pressed.emit()
			(game.screens.find_child("Ride", true, false) as Button).pressed.emit()
		elif game.battle_view.visible and game.battle_view.battle != null:
			var battle: LillomonBattle = game.battle_view.battle
			if not fought:
				fought = true
				for m: LillomonMonster in battle.foes:
					m.hp = 1
					m.aliento = 0
			if not game.battle_view._busy:
				game.battle_view._choose(LillomonBattle.best_choice(battle.mine, battle.foe))
		await get_tree().process_frame
	assert_true(save.flags.get(LillomonJousts.HUGGED, false), "the ending came")
	var tied: int = heard.find(game.texts.lines("justa_arturo_tied")[0])
	var brother: int = heard.find(LillomonTexts.WORDS.es.justa_arturo_dudu[1])
	var whale: int = heard.find(game.texts.lines("whale_ends")[0])
	assert_true(tied >= 0 and brother > tied and whale > brother, "his line, then the brother, then the whale: %s" % [[tied, brother, whale]])
	assert_true(save.flags[LillomonJousts.LOST_TOLD])
	assert_eq(_owned(game), [], "nothing is handed over there")
	(game.screens.find_child("LillostelaOn", true, false) as Button).pressed.emit()
	for i in 600:
		if game.dialog.visible:
			game.dialog.advance()
		await get_tree().process_frame


func test_the_mark_stands_at_the_corner_of_the_wheat_only_while_the_lost_one_is_sought() -> void:
	var map := LillomonJousts.LOST_MAP
	var at := LillomonJousts.LOST_AT
	assert_eq([map, at], ["campina", Vector2i(15, 19)])
	assert_eq(LillomonMaps.tile(map, at), "$", "a tile of wheat")
	assert_false(LillomonMaps.walkable(map, at))
	var beside: Array = []
	for dx: int in [-1, 0, 1]:
		for dy: int in [-1, 0, 1]:
			var near := at + Vector2i(dx, dy)
			if LillomonMaps.walkable(map, near):
				beside.append(near)
				assert_true(LillomonMaps.sign_at(map, near) == "" and LillomonMaps.exit_at(map, near).is_empty(), "%s is plain ground" % near)
	assert_gte(beside.size(), 4, "open ground to stand on beside it: %s" % [beside])
	assert_has(beside, at + Vector2i.DOWN)
	assert_has(beside, at + Vector2i.LEFT)
	for thing: Dictionary in LillomonMaps.finds(map) + LillomonMaps.obstacles(map) + LillomonMaps.MAPS[map].npcs + LillomonMaps.MAPS[map].get("sightings", []):
		assert_gt(maxi(absi(int(thing.at[0]) - at.x), absi(int(thing.at[1]) - at.y)), LillomonJousts.LOST_NEAR, "nobody and nothing stands beside it: %s" % thing.id)
	var apart: Vector2i = at - LillomonJousts.WAKE_AT
	assert_gt(maxi(absi(apart.x), absi(apart.y)), LillomonJousts.LOST_NEAR + LillomonJousts.WAKE_NEAR + 3, "far from the whale's wake")
	assert_ne(LillomonJousts.LOST_PICTURE, LillomonJousts.WAKE_PICTURE)
	var picture: Texture2D = load("res://assets/objects/%s.png" % LillomonJousts.LOST_PICTURE)
	assert_lte(picture.get_width(), LillomonTiles.SIZE, "within its tile")
	assert_lt(picture.get_width(), (load("res://assets/objects/%s.png" % LillomonJousts.WAKE_PICTURE) as Texture2D).get_width() / 2, "and far smaller than the wake")
	assert_false(LillomonJousts.sought({}))
	assert_false(LillomonJousts.sought({LillomonJousts.LOST_TOLD: true}), "the word alone is not enough: the ribbon is asked for")
	assert_false(LillomonJousts.sought({"ribbon_arturo": true}), "nor the ribbon without his word")
	assert_true(LillomonJousts.sought({"ribbon_arturo": true, LillomonJousts.LOST_TOLD: true}))
	assert_false(LillomonJousts.sought({"ribbon_arturo": true, LillomonJousts.LOST_TOLD: true, LillomonJousts.LOST_JOINED: true}))
	var game: Node = await _game()
	var save: LillomonSave = game.save
	_all_tied(game)
	save.flags[LillomonJousts.HUGGED] = true
	_stand(game, map, at + Vector2i.DOWN)
	assert_false(_mark_shows(game), "nothing shows before Arturo has spoken")
	_wait(game, 9)
	assert_true(_free(game) and _owned(game).is_empty(), "and waiting there brings nothing")
	save.flags[LillomonJousts.LOST_TOLD] = true
	game._people()
	assert_true(_mark_shows(game))
	assert_eq(game._lost_shape.texture.resource_path.get_file(), LillomonJousts.LOST_PICTURE + ".png")
	var first: Node = game._lost_shape
	game._people()
	assert_eq(game._lost_shape, first, "one mark, however often the map is looked over")
	save.flags[LillomonJousts.LOST_JOINED] = true
	game._people()
	await get_tree().process_frame
	assert_false(_mark_shows(game), "gone once it has joined")


func test_two_seconds_of_standing_still_beside_the_mark_bring_the_lost_one_for_good_and_only_once() -> void:
	var game: Node = await _game()
	var save: LillomonSave = game.save
	_all_tied(game)
	save.flags[LillomonJousts.HUGGED] = true
	save.flags[LillomonJousts.JOINED] = true
	save.flags[LillomonJousts.LOST_TOLD] = true
	save.bag = {}
	save.party[1].hp = 0
	var at := LillomonJousts.LOST_AT
	_stand(game, LillomonJousts.LOST_MAP, at + Vector2i.DOWN + Vector2i.DOWN)
	_wait(game, 9)
	assert_true(_free(game), "a tile further off is not beside it")
	_stand(game, LillomonJousts.LOST_MAP, at + Vector2i.DOWN)
	_wait(game, 1)
	_stand(game, LillomonJousts.LOST_MAP, at + Vector2i(-1, 1))
	_wait(game, 1)
	_stand(game, LillomonJousts.LOST_MAP, at + Vector2i.LEFT)
	_wait(game, 1)
	assert_true(_free(game), "walked past: a second a tile is not waiting")
	game.world.held = Vector2i.LEFT
	_wait(game, 9)
	assert_true(_free(game), "nor is pushing on")
	game.world.held = Vector2i.ZERO
	game.world.locked = true
	_wait(game, 9)
	game.world.locked = false
	assert_false(game.dialog.visible, "nor being held")
	_wait(game, 1)
	assert_true(_free(game), "one second is not two")
	_wait(game, 1)
	var heard: Array = await _hear(game)
	assert_eq(heard, game.texts.lines("dudu_comes") + [game.texts.t("dudu_joins") % "Dudú", game.texts.t("joined") % "Dudú"])
	assert_false(game.battle_view.visible, "no fight: it cannot flee nor be beaten away")
	assert_eq(_owned(game).size(), 1)
	var friend: LillomonMonster = _owned(game)[0]
	assert_eq([friend.species, friend.level, save.party[-1]], [SMALL, LillomonJousts.LOST_LEVEL, friend], "a Dudú at 30, in the team")
	assert_true(save.flags[LillomonJousts.LOST_JOINED] and save.seen.has(SMALL) and save.caught.has(SMALL))
	assert_true(LillomonSave.load_from().flags.get(LillomonJousts.LOST_JOINED, false), "kept at once")
	assert_eq(LillomonSave.load_from().party.filter(func(m: LillomonMonster) -> bool: return m.species == SMALL).size(), 1, "with it in the team")
	assert_false(_mark_shows(game))
	_stand(game, LillomonJousts.LOST_MAP, at + Vector2i.DOWN)
	_wait(game, 9)
	assert_true(_free(game), "one a game")
	assert_eq(_owned(game).size(), 1)
	var full: Node = await _game()
	_all_tied(full)
	while full.save.party.size() < LillomonSave.PARTY_MAX:
		full.save.party.append(LillomonMonster.new("campanaria", 52))
	full.save.flags[LillomonJousts.LOST_TOLD] = true
	_stand(full, LillomonJousts.LOST_MAP, at + Vector2i.LEFT)
	_wait(full, 2)
	var boxed: Array = await _hear(full)
	assert_eq(boxed[-1], full.texts.t("boxed") % "Dudú", "with the team full it goes to the box")
	assert_eq([full.save.party.size(), full.save.box.size(), full.save.box[0].species], [LillomonSave.PARTY_MAX, 1, SMALL])


func test_the_wake_and_the_mark_never_answer_for_each_other() -> void:
	for stage: Array in [[], [LillomonJousts.LOST_TOLD]]:
		var game: Node = await _game()
		var save: LillomonSave = game.save
		_all_tied(game)
		save.flags[LillomonJousts.HUGGED] = true
		save.bag = {"palomitas": 9}
		for flag: String in stage:
			save.flags[flag] = true
		assert_true(LillomonJousts.waits(save.flags), "the whale waits")
		for dx: int in [-1, 0, 1]:
			for dy: int in [-1, 0, 1]:
				var near := LillomonJousts.LOST_AT + Vector2i(dx, dy)
				assert_false(LillomonJousts.by_the_wake(LillomonJousts.LOST_MAP, near), "%s is not beside the wake" % near)
				assert_false(LillomonJousts.by_the_lost(LillomonJousts.WAKE_MAP, LillomonJousts.WAKE_AT + Vector2i(dx, dy)), "nor the wake's side beside the mark")
		_stand(game, LillomonJousts.WAKE_MAP, LillomonJousts.WAKE_AT + Vector2i.LEFT)
		assert_true(_wake_lies(game))
		assert_eq(_mark_shows(game), not stage.is_empty(), "both lie there once Arturo is heard")
		for i in 2:
			game._wait_for_the_whale(1.0)
			game._wait_for_the_lost_one(1.0)
		for i in 9:
			game._wait_for_the_lost_one(1.0)
		assert_true(_free(game) and _owned(game).is_empty(), "by the wake, however long, no Dudú comes (%s)" % [stage])
		assert_false(save.flags.has(LillomonJousts.LOST_JOINED))
		_stand(game, LillomonJousts.LOST_MAP, LillomonJousts.LOST_AT + Vector2i.DOWN)
		for i in 9:
			game._wait_for_the_whale(1.0)
		assert_true(_free(game) and not game.battle_view.visible, "by the mark, however long, no whale comes (%s)" % [stage])
		assert_false(save.seen.has("ballenares"))
		if not stage.is_empty():
			_wait(game, 2)
			var heard: Array = await _hear(game)
			assert_eq(heard[0], game.texts.lines("dudu_comes")[0])
			assert_false(game.battle_view.visible)
			assert_true(LillomonJousts.waits(save.flags), "and the whale still waits")
			game._people()
			assert_true(_wake_lies(game) and not _mark_shows(game))


func test_the_goal_names_the_search_only_between_arturo_s_word_and_the_finding_and_fits_a_phone() -> void:
	var game: Node = await _game()
	var save: LillomonSave = game.save
	var said: String = game.texts.t("dudu_goal")
	assert_false(game.screens.goal_line(save).contains(said))
	_all_tied(game)
	save.flags[LillomonJousts.HUGGED] = true
	assert_false(game.screens.goal_line(save).contains(said), "not before he has spoken")
	save.flags[LillomonJousts.LOST_TOLD] = true
	assert_string_contains(game.screens.goal_line(save), "\n▸ " + said)
	save.flags[LillomonJousts.LOST_JOINED] = true
	assert_false(game.screens.goal_line(save).contains(said), "nor once it is found")
	var face: Font = game.goal.get_theme_font("font")
	var size: int = game.goal.get_theme_font_size("font_size")
	for language: String in ["es", "en"]:
		var words: Dictionary = LillomonTexts.WORDS[language]
		var widest := 0.0
		for key: String in ["deal_goal", "goal_casa_luisin", "goal_campina", "goal_hita"]:
			widest = maxf(widest, face.get_string_size("▸ " + str(words[key]), HORIZONTAL_ALIGNMENT_LEFT, -1, size).x)
		var mine := face.get_string_size("▸ " + str(words.dudu_goal), HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
		gut.p("goal %s: %s wide, the widest of the others %s" % [language, mine, widest])
		assert_lte(mine, widest, "%s: no wider than a goal the phone already shows" % language)


func test_nobody_holds_one_before_arturo_s_ribbon_by_any_flag_an_old_game_carries() -> void:
	var game: Node = await _game()
	var save: LillomonSave = game.save
	for k: Dictionary in LillomonJousts.KNIGHTS:
		if not k.get("last", false):
			LillomonJousts.win(save, k, 1)
	save.flags[LillomonJousts.LOST_TOLD] = true
	_stand(game, LillomonJousts.LOST_MAP, LillomonJousts.LOST_AT + Vector2i.DOWN)
	assert_false(_mark_shows(game), "no mark without his ribbon, whatever else a game holds")
	_wait(game, 9)
	assert_true(_free(game) and _owned(game).is_empty())
	assert_false(game.screens.goal_line(save).contains(game.texts.t("dudu_goal")))
	for id: String in LillomonMaps.MAPS:
		for n: Dictionary in LillomonMaps.MAPS[id].npcs:
			assert_false(str(n.get("from", "")).begins_with("dudu") or str(n.get("until", "")).begins_with("dudu"), "nobody of the maps comes or goes by it: %s" % n.id)


func test_dudurrey_rides_first_in_arturo_s_last_bout_and_the_rabbit_is_in_his_fights_in_meco() -> void:
	var arturo: Dictionary = LillomonJousts.knight("arturo")
	assert_eq(arturo.team, [["dudurrey", 52, ["capaestelar", "embestida", "clarear"]], ["alpargaton", 54, ["alpargatazo", "enredo", "zancadilla"]], ["carlancon", 56, ["carlancazo", "susto", "guardia"]]])
	assert_eq(arturo.team[-1][0], "carlancon", "the mastiff is still his mount")
	var king := LillomonMonster.new(KING, 52)
	for t: String in arturo.team[0][2]:
		assert_has(king.learnt(), t, "learnt by 52")
	assert_eq(Game.with_plan(LillomonMonster.new(KING, 52), arturo.team[0][2]).techniques(), arturo.team[0][2])
	for k: Dictionary in LillomonJousts.KNIGHTS:
		if k.id != "arturo":
			for member: Array in k.team:
				assert_false([SMALL, KING].has(member[0]), "%s rides with none" % k.id)
	assert_eq(LillomonMaps.npc("chalet", "arturo").team[0], [SMALL, 7, ["destello", "guardia", "embestida"]], "the rabbit he sleeps with opens his first fight")
	assert_eq(Game.challenge_team(LillomonMaps.npc("chalet", "arturo"), "cangrillo", 7, "normal")[0][0], KING, "grown by the time a player holds seven stamps")
	assert_eq(LillomonGang.BACK.arturo.map(func(member: Array) -> Array: return [member[0], member[1]]),
		[["torreon", 44], ["carlancon", 45], ["alpargaton", 46], ["escobruja", 47], ["cardonal", 47], [KING, 48]], "and its king closes the six he comes back with")
