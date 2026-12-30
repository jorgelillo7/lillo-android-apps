extends GutTest
## The Pachanga on the beach of Alovera (LillomonPachanga): who comes and with what, what a round
## carries from one fight to the next, the record, and the run played through the real main scene.

const Game := preload("res://main.gd")
const P := preload("res://game/pachanga.gd")
var SAVE := "user://test-pachanga-settings-%d.cfg" % OS.get_process_id()
const SHAPES := [Vector2i(720, 1560), Vector2i(720, 1280), Vector2i(1280, 720), Vector2i(1560, 720)]
const WON := {"rival": true, "league_champion": true, "seen_alovera": true}

var game: Node
var _done := false
## What was seen on the way: the lines said, the questions asked, the creatures met, and the breath and
## health the first of the team came to each fight with.
var _said: Array = []
var _met: Array = []
var _came: Array = []
var _party: Array = []
var _on_sand := 0


func before_each() -> void:
	LilloSettings.redirect = SAVE
	LilloSettings.wipe(SAVE)
	_said.clear()
	_met.clear()
	_came.clear()
	_party.clear()
	_on_sand = 0


func after_each() -> void:
	LilloSettings.wipe(SAVE)
	LilloSettings.redirect = ""


func _rng(from: int) -> RandomNumberGenerator:
	var one := RandomNumberGenerator.new()
	one.seed = from
	return one


# --- who comes and with what

func test_eight_friends_bring_grown_creatures_at_the_top_with_three_techniques_they_can_use() -> void:
	assert_eq(P.FRIENDS.keys(), ["javi", "ruben", "fabio", "luisin", "diego", "manu", "alberto", "pablo"])
	assert_eq(P.ROUND, 8, "a round is one fight with each")
	for id: String in P.FRIENDS:
		var who: Dictionary = P.FRIENDS[id]
		assert_gt(who.team.size(), 2, "%s has another for each of three rounds" % id)
		for member: Array in who.team + who.get("old", []):
			var m := P.made(member)
			assert_eq(m.level, LillomonMonster.MAX_LEVEL)
			assert_eq(LillomonBestiary.next_of(m.species, m.temperament), "", "%s has nothing left to grow into" % m.species)
			assert_true(LillomonElements.TEMPERAMENTS.has(m.temperament), m.species)
			assert_eq(m.techniques().size(), LillomonTechniques.KNOWN, m.species)
			for t: String in member[2]:
				assert_true(m.techniques().has(t), "%s fights with %s" % [m.species, t])
			assert_true(member[2].has(LillomonTechniques.signature(m.species)), "%s brings its own technique" % m.species)
		for path: String in ["portraits/" + who.face, "actors/" + who.actor, "trainers/" + who.figure]:
			assert_true(ResourceLoader.exists("res://assets/%s.png" % path), path)


func test_the_old_ones_belong_to_luisin_alone_and_only_to_who_has_seen_them() -> void:
	for id: String in P.FRIENDS:
		for member: Array in P.FRIENDS[id].team:
			assert_false(LillomonBestiary.legendary(member[0]), "%s: %s" % [id, member[0]])
		assert_eq(P.FRIENDS[id].has("old"), id == "luisin", id)
	var old: Array = P.FRIENDS.luisin.old.map(func(m: Array) -> String: return m[0])
	assert_eq(old.size(), 6)
	var team: Array = [LillomonMonster.new("acequion", 60)]
	for seen: Array in [[], old]:
		for of_round: int in [1, 2, 3, 4]:
			var brought: Array = P.brings("luisin", of_round, [], [], team, seen, _rng(3))
			assert_eq(old.has(brought[0]), of_round >= 3 and not seen.is_empty(), "round %d, %d seen" % [of_round, seen.size()])


func test_a_round_is_every_friend_once_in_an_order_of_its_own() -> void:
	var first := P.order(_rng(1))
	var sorted := first.duplicate()
	sorted.sort()
	var all: Array = P.FRIENDS.keys()
	all.sort()
	assert_eq(sorted, all)
	assert_ne(first, P.order(_rng(2)))


func test_each_round_every_friend_brings_another_and_nobody_repeats_one_of_the_round() -> void:
	var team: Array = [LillomonMonster.new("acequion", 60), LillomonMonster.new("hornazo", 60)]
	for from in range(1, 30):
		var rng := _rng(from)
		var spent := {}
		for of_round: int in [1, 2, 3]:
			var out: Array = []
			for id: String in P.order(rng):
				var brought: Array = P.brings(id, of_round, spent.get(id, []), out, team, [], rng)
				assert_false(brought.is_empty())
				assert_false(out.has(brought[0]), "two of %s in round %d" % [brought[0], of_round])
				if of_round < 3:
					assert_false(spent.get(id, []).has(brought[0]), "%s brings another in round %d" % [id, of_round])
				out.append(brought[0])
				spent[id] = spent.get(id, []) + [brought[0]]


func test_from_the_second_round_they_pick_against_whoever_still_stands() -> void:
	assert_false(P.rule(1).fits, "the first round is as it comes")
	assert_true(P.rule(2).fits)
	assert_eq(P.rule(99), P.ROUNDS[-1], "the last rule holds for good")
	var raised := 0
	for of_round in range(1, P.ROUNDS.size() + 1):
		var now := 0
		for stat: String in P.rule(of_round).raised:
			now += int(P.rule(of_round).raised[stat])
		assert_true(now >= raised, "never easier")
		raised = now
	assert_gt(raised, 0)
	assert_eq(P.raised(1, "easy"), P.raised(1, "normal"))
	assert_eq(P.raised(1, "normal"), {}, "the first round is with nothing raised")
	assert_eq(P.raised(1, "hard"), {"speed": 1}, "but on tough they start faster")
	assert_eq(P.rule(1).raised, {}, "the data is not touched by asking")
	var fire := LillomonMonster.new("hornazo", 60)
	var fallen := LillomonMonster.new("acequion", 60)
	fallen.hp = 0
	var picks := {}
	for from in range(1, 20):
		picks[P.brings("pablo", 2, [], [], [fallen, fire], [], _rng(from))[0]] = true
	assert_eq(picks.keys(), ["pretorion"], "earth against fire and rock, whatever the dice, and the fallen do not count")


# --- what a round carries

func test_a_fight_that_carries_leaves_health_breath_and_states_and_takes_the_figures_back() -> void:
	var m := LillomonMonster.new("acequion", 60)
	m.hp = 40
	m.aliento = 7
	m.state = "quemado"
	m.state_turns = 2
	m.stages = {"attack": 2}
	m.rests = 1
	var plain := LillomonBattle.new(LillomonMonster.from_dict(m.to_dict()), LillomonMonster.new("hornazo", 60))
	plain.party[0].aliento = 7
	plain.finish()
	assert_eq(plain.party[0].aliento, plain.party[0].max_aliento(), "any other fight gives the breath back")
	var battle := LillomonBattle.new(m, LillomonMonster.new("hornazo", 60))
	battle.carries = true
	battle.finish()
	assert_eq([m.hp, m.aliento, m.state, m.state_turns], [40, 7, "quemado", 2])
	assert_eq([m.stages, m.rests], [{}, 0], "what is raised and rested is of each fight")
	assert_eq(battle.foe.state, "")


func test_a_foe_can_start_raised() -> void:
	var battle := LillomonBattle.new(LillomonMonster.new("acequion", 60), LillomonMonster.new("hornazo", 60))
	battle.set_up("normal", true)
	battle.raise_foe({"attack": 1, "defence": 1})
	assert_eq(battle.foe.stages, {"attack": 1, "defence": 1})


# --- the record and the prizes

func test_the_record_and_the_rounds_only_go_up_and_live_in_the_flags() -> void:
	var save := LillomonSave.new()
	assert_eq([P.record(save), P.rounds(save)], [0, 0])
	assert_false(P.note(save, 5))
	assert_eq([P.record(save), P.rounds(save)], [5, 0])
	assert_true(P.note(save, 8), "the first round finished is news")
	assert_eq([P.record(save), P.rounds(save)], [8, 1])
	assert_false(P.note(save, 8))
	assert_false(P.note(save, 3))
	assert_eq(P.record(save), 8)
	assert_true(P.note(save, 24))
	assert_true(P.pennant(save) and P.golden(save))
	var loaded := LillomonSave.from_dict(JSON.parse_string(JSON.stringify(save.to_dict())))
	assert_eq([P.record(loaded), P.rounds(loaded)], [24, 3])
	assert_eq(LillomonSave.from_dict(LillomonSave.new().to_dict()).to_dict().version, LillomonSave.new().to_dict().version)


func test_every_friend_and_the_referee_have_their_words_in_both_languages() -> void:
	for code: String in ["es", "en"]:
		var texts := LillomonTexts.for_language(code)
		for id: String in P.FRIENDS:
			assert_ne(texts.t("name_" + P.FRIENDS[id].name), "name_" + str(P.FRIENDS[id].name))
			for key: String in ["pachanga_" + id, "pachanga_%s_2" % id, "pachanga_%s_won" % id]:
				assert_true(LillomonTexts.WORDS[code].has(key), "%s %s" % [code, key])
		for key: String in ["pachanga_opens", "pachanga_again", "pachanga_ask", "pachanga_no", "pachanga_next", "pachanga_streak", "pachanga_round_won",
				"pachanga_more", "pachanga_rests", "pachanga_stop", "pachanga_over", "pachanga_record_new", "pachanga_pennant", "pachanga_photo",
				"pass_pachanga", "pass_photo", "photo_caption", "goal_pachanga", "name_" + str(LillomonMaps.npc(P.MAP, P.REFEREE).name)]:
			assert_true(LillomonTexts.WORDS[code].has(key), "%s %s" % [code, key])


# --- played through the main scene

func _start(flags := WON, level := 60) -> void:
	game = load("res://main.tscn").instantiate()
	game.texts = LillomonTexts.for_language("es")
	add_child_autofree(game)
	game.battle_view.pause = 0.01
	await get_tree().process_frame
	game.screens.close()
	game.save.party = ["acequion", "hornazo", "relampardal"].map(func(s: String) -> LillomonMonster: return LillomonMonster.new(s, level))
	game.save.stamps = ["pano", "chatarra", "maqueta", "cantil", "claustro", "yeso", "hogaza", "carrizo", "barrio"]
	game.save.flags = flags.duplicate()
	game.save.money = 77
	game.save.bag = {"bocata": 3}
	game.save.map = P.MAP
	game.save.at = Vector2i(P.STANDS[0].x, 25)
	game._enter_world()


## Speaks to the referee and plays: the team wins `wins` fights and then loses, or stops at the first
## question between rounds when `wins` is a whole number of them. `opener` answers who opens.
func _play(wins: int, opener := 0, during := Callable()) -> void:
	_done = false
	var fought := 0
	var last: LillomonBattle = null
	var counted: LillomonBattle = null
	var asked := ""
	var run := func() -> void:
		await game._pachanga_word(LillomonMaps.npc(P.MAP, P.REFEREE))
		_done = true
	run.call()
	for i in 30000:
		if _done:
			return
		if game.dialog.visible and game.dialog._lines[game.dialog._index] != asked:
			asked = game.dialog._lines[game.dialog._index]
			_said.append(asked)
		if game.dialog.at_question():
			if game.dialog.answers_ready():
				var rows: int = game.dialog._answers.find_children("*", "Button", true, false).size()
				if asked == game.texts.t("pachanga_more"):
					game.dialog.answer(0 if fought < wins else 1)
				elif asked == game.texts.t("ask_fight") or asked == game.texts.t("pachanga_ask"):
					game.dialog.answer(0)
				else:
					game.dialog.answer(mini(opener, rows - 1))
				asked = ""
		elif game.dialog.visible:
			game.dialog.advance()
		elif game.battle_view.visible and game.battle_view.battle.must_switch and game.battle_view._overlay != null:
			var side: Array = game.battle_view.battle.party
			for at in side.size():
				if not side[at].fainted():
					game.battle_view._close_overlay()
					game.battle_view._choose(LillomonBattle.SWITCH + str(at), true)
					break
		elif game.battle_view.visible and not game.battle_view._busy:
			var battle: LillomonBattle = game.battle_view.battle
			if battle != last:
				last = battle
				_met.append(battle.foe.species)
				_came.append([battle.mine.species, battle.mine.hp, battle.mine.aliento, battle.foe.stages.duplicate()])
				_party = battle.party
				_on_sand = P.FRIENDS.keys().filter(func(id: String) -> bool: return game.world.people.has(P.PERSON + id)).size()
				if during.is_valid():
					during.call(fought)
			if fought < wins:
				battle.foe.hp = 1
				battle.foe.aliento = 0
				battle.foe.state = "aturdido"
				battle.foe.state_turns = 3
				battle.mine.aliento = battle.mine.max_aliento()
				battle.mine.hp = maxi(battle.mine.hp, 2)
			else:
				for m: LillomonMonster in battle.party:
					m.hp = mini(m.hp, 1)
					m.aliento = 0
				battle.foe.hp = battle.foe.max_hp()
				battle.foe.aliento = battle.foe.max_aliento()
			game.battle_view._choose(LillomonBattle.best_choice(battle.mine, battle.foe))
			if battle.over() and battle.won() and counted != battle:
				counted = battle
				fought += 1
		elif game.screens.visible:
			_said.append("PHOTO")
			game.screens.lillostela_closed.emit()
		await get_tree().process_frame
	fail_test("the run did not end after %d of %d: %s" % [_met.size(), wins, _said.slice(-3)])


func test_the_referee_only_stands_there_with_the_lillostela_won_and_can_be_reached() -> void:
	var who := LillomonMaps.npc(P.MAP, P.REFEREE)
	assert_false(LillomonMaps.present(who, {"rival": true}))
	assert_true(LillomonMaps.present(who, WON))
	await _start({"rival": true, "seen_alovera": true})
	assert_false(game.world.people.has(P.REFEREE))


func test_the_mark_of_a_fight_hangs_over_the_referee_until_the_first_round_is_won() -> void:
	await _start()
	assert_true(game.world.marked(P.REFEREE))
	P.note(game.save, 8)
	game._people()
	assert_false(game.world.marked(P.REFEREE))


func test_a_run_lost_costs_nothing_and_leaves_the_team_the_bag_and_the_place_as_they_were() -> void:
	await _start()
	game.save.party[0].hp = 50
	var team: Array = game.save.party.map(func(m: LillomonMonster) -> Dictionary: return m.to_dict())
	game.save.note_owned()
	var caught: Dictionary = game.save.caught.duplicate()
	await _play(2)
	assert_eq(_met.size(), 3, "two won and the one lost")
	assert_eq(P.record(game.save), 2)
	assert_eq(game.save.party.map(func(m: LillomonMonster) -> Dictionary: return m.to_dict()), team)
	assert_eq([game.save.money, game.save.bag, game.save.map], [77, {"bocata": 3}, P.MAP])
	assert_eq(game.save.caught, caught)
	assert_eq(_on_sand, 8, "the eight were on the sand while it was played")
	assert_false(game.world.people.keys().any(func(id: String) -> bool: return id.begins_with(P.PERSON)), "and are gone after")
	assert_eq(int(LillomonSave.load_from().flags.get(P.RECORD, 0)), 2, "the record is kept")


func test_nothing_heals_between_the_fights_of_a_round_and_who_opens_is_picked() -> void:
	await _start()
	var left: Array = []
	await _play(2, 1, func(fought: int) -> void:
		var battle: LillomonBattle = game.battle_view.battle
		assert_eq(battle.bag, {}, "the bag stays shut")
		assert_eq(battle.mine.species, "hornazo", "whoever was picked opens")
		if fought == 0:
			battle.mine.hp = 90
			battle.party[1].state = "quemado"
			battle.party[1].state_turns = 3
		else:
			left.append([battle.mine.hp, battle.party[1].state]))
	assert_true(left[0][0] <= 90, "health as the last fight left it")
	assert_eq(left[0][1], "quemado", "and what ails one that sat it out")


func test_a_round_won_heals_the_team_gives_the_pennant_once_and_can_be_left_there() -> void:
	await _start()
	await _play(8)
	assert_eq(_met.size(), 8)
	assert_true(P.pennant(game.save))
	assert_false(P.golden(game.save))
	assert_true(_said.has(game.texts.t("pachanga_pennant")))
	assert_true(_party.all(func(m: LillomonMonster) -> bool: return m.hp == m.max_hp() and m.aliento == m.max_aliento()), "healed for the next one")
	_said.clear()
	await _play(8)
	assert_false(_said.has(game.texts.t("pachanga_pennant")), "the pennant is given once")
	assert_eq(P.record(game.save), 8)


func test_the_third_round_gives_the_photo_and_its_foes_start_raised() -> void:
	await _start()
	game.save.meet("cortadon")
	await _play(24)
	assert_eq(_met.size(), 24)
	assert_true(P.golden(game.save))
	assert_eq(_said.count("PHOTO"), 1)
	assert_eq(_came[0][3], P.raised(1, "normal"))
	assert_eq(_came[23][3], P.raised(3, "normal"))
	assert_true(_met.slice(16).has("cortadon"), "one of the Old Ones comes in the third round")
	assert_false(game.save.caught.has("cortadon"), "and is not caught for having been met")
	assert_false(game.save.beat_old_ones())


func test_closing_the_game_half_way_loses_the_run_and_keeps_the_record() -> void:
	await _start()
	await _play(3, 0, func(fought: int) -> void:
		if fought == 2:
			var kept := LillomonSave.load_from()
			assert_eq(P.record(kept), 2, "what was won before is on the phone")
			assert_eq(kept.map, P.MAP)
			assert_eq(kept.party.size(), 3)
			assert_false(kept.to_dict().has("pachanga"), "and nothing of the run is"))


func test_the_friends_keep_their_places_while_it_is_played() -> void:
	for id: String in P.FRIENDS:
		assert_false(LillomonMaps.MAPS[P.MAP].npcs.any(func(n: Dictionary) -> bool: return n.id == P.PERSON + id))
	assert_eq(P.STANDS.size(), 8)
	for at: Vector2i in P.STANDS:
		assert_eq(LillomonMaps.tile(P.MAP, at), "m", "%s is free sand" % at)


func test_the_goal_tells_of_it_once_all_the_rest_is_done() -> void:
	var save := LillomonSave.new()
	save.flags = {"rival": true, "league_champion": true, LillomonSave.OLD_ONES_BEATEN: true}
	save.stamps = ["barrio"]
	assert_eq(save.goal()[0], "goal_pachanga")
	P.note(save, 8)
	assert_eq(save.goal()[0], "goal_done")
	for code: String in ["es", "en"]:
		assert_true(LillomonTexts.WORDS[code].luisin_home_after.any(func(line: String) -> bool: return line.contains("Alovera")), "Luisín tells of it at home")


# --- on the pass

func test_the_pass_shows_the_pennant_and_opens_the_photo() -> void:
	await _start()
	game.screens.show_pass(game.save)
	assert_null(game.screens.find_child("Pachanga", true, false))
	P.note(game.save, 11)
	game.screens.show_pass(game.save)
	await get_tree().process_frame
	assert_not_null(game.screens.find_child("Pachanga", true, false))
	assert_null(game.screens.find_child("SeePhoto", true, false))
	P.note(game.save, 24)
	game.screens.show_pass(game.save)
	await get_tree().process_frame
	game.screens.find_child("SeePhoto", true, false).pressed.emit()
	await get_tree().process_frame
	assert_not_null(game.screens.find_child("Photo", true, false))
	game.screens.back()
	await get_tree().process_frame
	assert_not_null(game.screens.find_child("Pachanga", true, false), "back goes to the pass")


func test_the_photo_and_the_pass_fit_every_shape_in_both_languages() -> void:
	var save := LillomonSave.new()
	save.flags = WON.duplicate()
	save.stamps = ["pano"]
	P.note(save, 24)
	for language: String in ["es", "en"]:
		for shape: Vector2i in SHAPES:
			for photo: bool in [true, false]:
				var box := SubViewport.new()
				box.size = shape
				add_child(box)
				var screens := LillomonScreens.new()
				screens.texts = LillomonTexts.for_language(language)
				screens.size = shape
				box.add_child(screens)
				if photo:
					screens.show_photo(save)
				else:
					screens.show_pass(save)
				for i in 5:
					await get_tree().process_frame
				var where := "%s %s" % [language, shape]
				var whole := Rect2(Vector2.ZERO, shape).grow(1.0)
				var held: Control = screens.find_child("Photo" if photo else "Pachanga", true, false)
				assert_not_null(held, where)
				if photo:
					assert_true(whole.encloses(held.get_global_rect()), "%s: the photo %s" % [where, held.get_global_rect()])
					assert_eq(held.find_children("Of_*", "TextureRect", true, false).size(), 10, "the eight, the player and the referee")
					for figure: Control in held.find_children("Of_*", "TextureRect", true, false):
						assert_true(held.get_global_rect().encloses(figure.get_global_rect()), "%s: %s" % [where, figure.name])
				else:
					assert_true(held.get_global_rect().position.x >= 0.0 and held.get_global_rect().end.x <= shape.x, "%s: the row %s" % [where, held.get_global_rect()])
				box.queue_free()
				await get_tree().process_frame


func test_the_rows_of_who_opens_keep_their_words_off_the_sprite_on_every_shape() -> void:
	for code: String in ["es", "en"]:
		var texts := LillomonTexts.for_language(code)
		for shape: Vector2i in SHAPES:
			var box := SubViewport.new()
			box.size = shape
			add_child(box)
			var dialog := LillomonDialog.new()
			dialog.size = shape
			box.add_child(dialog)
			var row: String = texts.t("pachanga_row") % ["Relampardal", 452, 452, 70] + " · " + texts.t("state_deslumbrado")
			var species: Array = ["relampardal", "relampardal", "relampardal", "relampardal", "relampardal"]
			dialog.ask("", "", ["."], species.map(func(_s: String) -> String: return row), 0, true, species)
			for i in 60:
				dialog.advance()
				await get_tree().process_frame
				if dialog.answers_ready():
					break
			var rows: Array = dialog._answers.find_children("*", "Button", true, false)
			assert_eq(rows.size(), 5)
			for button: Button in rows:
				var style := button.get_theme_stylebox("normal")
				var written := button.get_theme_font("font").get_string_size(button.text, HORIZONTAL_ALIGNMENT_LEFT, -1, button.get_theme_font_size("font_size")).x
				var sprite: Control = button.get_node("Sprite")
				assert_gte(style.content_margin_left, sprite.position.x + sprite.size.x, "%s %s: the words start past the sprite" % [code, shape])
				assert_lte(style.content_margin_left + written, button.size.x, "%s %s: and end inside the row" % [code, shape])
				assert_lte(button.get_global_rect().end.x, float(shape.x), "%s %s: the row is on the screen" % [code, shape])
			box.queue_free()
			await get_tree().process_frame
