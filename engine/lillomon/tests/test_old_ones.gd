extends GutTest
## The six Old Ones the champion keeps at home after the Last Stage, played through the real main scene.

const Game := preload("res://main.gd")

var SAVE := "user://test-old-ones-settings-%d.cfg" % OS.get_process_id()

var game: Node
var _asked := 0


func before_each() -> void:
	LilloSettings.redirect = SAVE
	LilloSettings.wipe(SAVE)
	_asked = 0
	game = load("res://main.tscn").instantiate()
	game.texts = LillomonTexts.for_language("es")
	add_child_autofree(game)
	game.battle_view.pause = 0.01
	await get_tree().process_frame
	game.screens.close()
	game.save.party = [LillomonMonster.new("acequion", 50), LillomonMonster.new("murallon", 50), LillomonMonster.new("cardonal", 50)]
	game.save.stamps = ["pano", "chatarra", "maqueta", "cantil", "claustro", "yeso", "hogaza", "carrizo", "barrio"]
	game.save.flags = {"rival": true, "league_champion": true}


func after_each() -> void:
	LilloSettings.wipe(SAVE)
	LilloSettings.redirect = ""


func _free() -> bool:
	return not game.battle_view.visible and not game.dialog.visible and not game.world.locked


func _talk_to_luisin() -> void:
	game.world.show_map("luisin", Vector2i(6, 4), "up")
	game.save.map = "luisin"
	game.save.at = Vector2i(6, 4)
	game.world.interact()


## Plays what is on screen until `until`, saying `answer` to what is asked; with `felled`, every foe of a
## fight is left with one point of life as soon as it is met.
func _play(until: Callable, answer := 0, felled := true) -> Array:
	var met: Array = []
	var fights := {}
	for i in 30000:
		if until.call():
			return met
		if game.dialog.asking and game.dialog._index == game.dialog._lines.size() - 1:
			_asked += 1
			game.dialog.answer(answer)
		elif game.dialog.visible:
			game.dialog.advance()
		elif game.battle_view.visible and game.battle_view.battle != null:
			var battle: LillomonBattle = game.battle_view.battle
			if not fights.has(battle):
				fights[battle] = true
				if not met.is_empty():
					assert_true(battle.party.all(func(m: LillomonMonster) -> bool: return m.hp == m.max_hp()), "after a rest the team is whole")
				met += battle.foes.map(func(m: LillomonMonster) -> Array: return [m.species, m.level])
				assert_eq(battle.foes.size(), LillomonMaps.OLD_ONES_REST if game.save.won_league() else 6)
				assert_null(battle.yielded)
				for foe: LillomonMonster in battle.foes:
					if felled:
						foe.hp = mini(foe.hp, 1)
					else:
						for mine: LillomonMonster in battle.party:
							mine.hp = mini(mine.hp, 1)
			if battle.must_switch and game.battle_view._overlay != null:
				game.battle_view._close_overlay()
				game.battle_view._choose(LillomonBattle.SWITCH + str(battle.party.find(LillomonBattle._first_up(battle.party))), true)
			elif not game.battle_view._busy:
				assert_null(battle.yielded, "none of them waits for a treat")
				game.battle_view._choose(LillomonBattle.best_choice(battle.mine, battle.foe))
		await get_tree().process_frame
	fail_test("the story did not get there")
	return met


func test_the_six_are_drawn_named_and_told_and_nobody_meets_or_catches_them() -> void:
	assert_eq(LillomonBestiary.OLD_ONES.size(), 6)
	var totals := {}
	for id: String in LillomonBestiary.OLD_ONES:
		var row: Dictionary = LillomonBestiary.SPECIES[id]
		assert_eq(float(row.catch), 0.0, "%s joins nobody" % id)
		assert_true(row.get("old", false) and LillomonBestiary.towers(id) and not row.get("legend", false), id)
		assert_eq(str(row.evolves), "")
		totals[int(row.hp) + int(row.attack) + int(row.defence) + int(row.speed)] = true
		for path: String in ["res://assets/creatures/%s.png", "res://assets/creatures/poses/%s.png"]:
			assert_true(ResourceLoader.exists(path % id), path % id)
		var own := LillomonTechniques.signature(id)
		assert_ne(own, "", "%s has a technique of its own" % id)
		var grown := LillomonMonster.new(id, LillomonMaps.CHAMPION_LEVEL)
		grown.train()
		assert_true(grown.techniques().has(own), "%s uses it at the champion's level" % id)
		for language: String in ["es", "en"]:
			var texts := LillomonTexts.for_language(language)
			assert_ne(texts.t("page_" + id), "page_" + id, "%s has its page in %s" % [id, language])
		assert_false(LillomonMaps.locals().has(id), "%s lives wild nowhere" % id)
		assert_false(LillomonMaps.legends().has(id))
	assert_eq(totals.keys(), [372], "the six are as strong as one another, over any last form")
	for map: String in LillomonMaps.MAPS:
		for who: Dictionary in LillomonMaps.MAPS[map].npcs:
			for member: Array in who.get("team", []):
				assert_false(LillomonBestiary.OLD_ONES.has(member[0]), "%s of %s has none of them" % [who.id, map])
	var never := LillomonMonster.new("cortadon", 3)
	assert_eq(LillomonBattle.catch_chance(never, LillomonItems.PALOMITAS, true, 9), 0.0)
	var proud := LillomonBattle.new(LillomonMonster.new("cardillo", 40), never, true, 5, {"pipas": 2})
	for turn in 60:
		if proud.yielded != null or proud.over():
			break
		proud.turn(LillomonBattle.best_choice(proud.mine, proud.foe))
	assert_null(proud.yielded, "a figure of none does not wait for a treat")
	assert_true(proud.won())


func test_the_champion_keeps_his_own_six_at_home_until_the_last_stage_is_won() -> void:
	var luisin := LillomonMaps.npc("luisin", "luisin")
	var before := LillomonMaps.champion_team(luisin).map(func(m: LillomonMonster) -> String: return m.species)
	var after := LillomonMaps.champion_team(luisin, true)
	assert_eq(after.map(func(m: LillomonMonster) -> String: return m.species), LillomonBestiary.OLD_ONES)
	for m: LillomonMonster in after:
		assert_eq(m.level, LillomonMaps.CHAMPION_LEVEL)
		assert_false(before.has(m.species))
	game.save.flags.erase("league_champion")
	game._enter_world()
	game._insisted = game.CHAMPION_INSISTS
	_talk_to_luisin()
	var met: Array = await _play(_free)
	assert_eq(met.map(func(m: Array) -> String: return m[0]), before, "before it, the team he always had")
	assert_true(game.save.beat_champion())
	assert_false(game.save.beat_old_ones())
	assert_false(["goal_casa_luisin", "goal_done"].has(game.save.goal()[0]), "and the goal is still the Last Stage")


func test_beating_the_six_gives_the_cup_once_a_record_and_the_end_of_the_goal() -> void:
	game.save.played = 9000.0
	game._enter_world()
	assert_eq(game.save.goal()[0], "goal_casa_luisin", "after the Last Stage the goal is his home")
	for round in 2:
		if round == 1:
			game._insisted = game.CHAMPION_INSISTS
			game.save.played = 12000.0
		_talk_to_luisin()
		await get_tree().process_frame
		if round == 0:
			assert_eq(game.dialog._text.text, game.texts.lines("luisin_home_after")[0], "the first visit he shows who lives there now")
		var money: int = game.save.money
		var met: Array = await _play(_free)
		assert_eq(met, LillomonBestiary.OLD_ONES.map(func(id: String) -> Array: return [id, LillomonMaps.CHAMPION_LEVEL]), "the six, a few at a time, each once")
		assert_true(game.save.beat_old_ones())
		assert_eq(int(game.save.flags[LillomonSave.OLD_ONES_SECONDS]), 9000, "the time of the first win stays")
		assert_eq(game.save.money - money, game.prize_of(LillomonMaps.champion_team(LillomonMaps.npc("luisin", "luisin"), true)) if round == 0 else 0, "the prize is paid once")
		assert_false(game.save.beat_champion(), "the win at his home before the Last Stage is another matter")
		assert_true(game.save.champion_record.is_empty())
	assert_eq(_asked, 2)
	assert_eq(game.save.goal()[0], "goal_chupete", "what is left is the errand of the house in Meco")
	game.save.flags[LillomonSave.DUMMY_JOINED] = true
	game.save.flags[LillomonPachanga.FINISHED] = 1
	assert_eq(game.save.goal()[0], "goal_done")
	for id: String in LillomonBestiary.OLD_ONES:
		assert_true(game.save.seen.has(id), "%s is in the album once fought" % id)
		assert_false(game.save.caught.has(id))
	var again := LillomonSave.from_dict(game.save.to_dict())
	assert_true(again.beat_old_ones(), "and it is kept in the save")
	assert_eq(int(again.flags[LillomonSave.OLD_ONES_SECONDS]), 9000)
	game.screens.show_pass(game.save)
	var record: Node = game.screens.find_child("OldOnesRecord", true, false)
	assert_not_null(record, "the pass shows the cup")
	assert_string_contains(record.get_child(1).text, game.texts.played(9000))
	game.screens.close()
	game._travel("casa", Vector2i(6, 2), "up")
	await _play(_free)
	assert_true(game.save.flags.get(LillomonSave.CUP_CARRIED, false), "the cup is carried home")
	assert_null(game.world.standing.find_child("Trophy", false, false), "and the shelf is empty until it is set there")
	game.world.interact()
	await get_tree().process_frame
	assert_eq(game.dialog._text.text, game.texts.t("sign_copa_set"))
	assert_not_null(game.world.standing.find_child("Trophy", false, false), "the cup stands on the shelf at home")
	assert_false(LillomonSave.load_from().flags.has(LillomonSave.CUP_CARRIED), "and that is saved")
	await _play(_free)
	game.world.interact()
	await get_tree().process_frame
	assert_eq(game.dialog._text.text, game.texts.t("sign_copa"))
	await _play(_free)


func test_the_cup_can_be_won_by_a_team_at_the_level_a_player_reaches() -> void:
	var won := 0
	var visits := 160
	for visit in visits:
		var party: Array = ["murallon", "cardonal", "travesierpe", "mayriton", "cantanoche"].map(func(id: String) -> LillomonMonster:
			var m := LillomonMonster.new(id, LillomonMonster.MAX_LEVEL)
			m.train()
			return m)
		var six: Array = LillomonMaps.champion_team(LillomonMaps.npc("luisin", "luisin"), true)
		var standing := true
		for first in range(0, six.size(), LillomonMaps.OLD_ONES_REST):
			for m: LillomonMonster in party:
				m.restore()
			var battle := LillomonBattle.new(party, six.slice(first, first + LillomonMaps.OLD_ONES_REST), false, visit * 7 + first, {})
			battle.set_up(LillomonBattle.NORMAL, true, 9)
			for turn in 400:
				if battle.over():
					break
				if battle.must_switch:
					battle.turn(LillomonBattle.SWITCH + str(party.find(LillomonBattle._first_up(party))))
				else:
					battle.turn(LillomonBattle.best_choice(battle.mine, battle.foe))
			standing = battle.won()
			if not standing:
				break
		won += int(standing)
	gut.p("visits won by hitting hardest, with no bag: %d of %d" % [won, visits])
	assert_gt(won, 0, "an ordinary team with the three legendaries, hitting its hardest and eating nothing, wins some visits")
	assert_lt(won, visits, "and loses some")


func test_losing_to_the_six_costs_nothing_and_the_shelf_stays_empty() -> void:
	game.save.flags[game.GUESTS_SHOWN] = true
	game._enter_world()
	game._insisted = game.CHAMPION_INSISTS
	_talk_to_luisin()
	var money: int = game.save.money
	await _play(_free, 0, false)
	assert_false(game.save.beat_old_ones())
	assert_eq(game.save.money, money)
	assert_eq(game.world.map, "luisin", "he heals the team where it stands")
	assert_true(game.save.party.all(func(m: LillomonMonster) -> bool: return m.hp == m.max_hp()))
	assert_eq(game.save.goal()[0], "goal_casa_luisin")
	game._travel("casa", Vector2i(6, 2), "up")
	await _play(_free)
	assert_null(game.world.standing.find_child("Trophy", false, false))
	game.world.interact()
	await get_tree().process_frame
	assert_eq(game.dialog._text.text, game.texts.t("sign_balda"))
	await _play(_free)


func test_a_save_from_before_them_loads_with_no_cup_and_no_record() -> void:
	# What the published version writes for a game with the first stamp and the champion beaten at home.
	var written := {"version": 6, "difficulty": "normal", "money": 812, "stamps": ["pano"], "rest": ["", 0, 0], "hero": "chica", "captures": 3, "fast": false,
		"party": [{"species": "acequion", "level": 50, "hp": 20, "aliento": 10, "xp": 0, "temperament": "madrugador", "chosen": []}],
		"box": [{"species": "liebarro", "level": 4, "hp": 9, "aliento": 10, "xp": 3, "temperament": "siestero", "chosen": []}],
		"seen": ["acequion", "liebarro", "ciguin"], "caught": ["acequion", "liebarro"],
		"map": LillomonMaps.START_MAP, "x": LillomonMaps.START.x, "y": LillomonMaps.START.y,
		"flags": {"rival": true, "rematch": true, "beat_hilaria": true, "beat_luisin": true, "daily_rematch": 3}, "played": 5400,
		"champion_record": {"seconds": 100, "team": [["acequion", 50]]}}
	var loaded := LillomonSave.from_dict(JSON.parse_string(JSON.stringify(written)))
	assert_eq([loaded.party.size(), loaded.box.size(), loaded.money, loaded.stamps], [1, 1, 812, ["pano"]])
	assert_false(loaded.beat_old_ones() or loaded.won_league())
	assert_true(loaded.beat_champion())
	assert_eq(loaded.champion_record.team, [["acequion", 50]])
	assert_false(loaded.flags.has(LillomonSave.ENDING_OWED), "no ending is owed to it")
	assert_true(loaded.wayfarers().is_empty() and loaded.partners() == 0 and loaded.big_match() == -1)
	assert_ne(loaded.goal()[0], "goal_casa_luisin")
	var six: Array = LillomonMaps.champion_team(LillomonMaps.npc("luisin", "luisin"), loaded.won_league()).map(func(m: LillomonMonster) -> String: return m.species)
	assert_false(six.any(func(species: String) -> bool: return LillomonBestiary.OLD_ONES.has(species)), "the champion still has his own six at home")
	game.save = loaded
	game.screens.show_pass(loaded)
	assert_null(game.screens.find_child("OldOnesRecord", true, false))
	assert_not_null(game.screens.find_child("ChampionRecord", true, false))
	game.screens.close()
	game._enter_world()
	assert_eq(game.world.map, LillomonMaps.START_MAP, "and it walks on where it was")
	assert_false(game.world.trophy)


func test_the_album_counts_them_apart_and_only_once_one_is_seen() -> void:
	game.save.seen = {"liebarro": true}
	game.save.caught = {"liebarro": true}
	game.screens.show_bestiary(game.save)
	assert_null(game.screens.find_child("OldOnes", true, false), "no page of theirs before one is met")
	var count: String = game.texts.t("bestiary_count") % [1, 1, LillomonMaps.locals().size()]
	assert_not_null(game.screens.find_children("*", "Label", true, false).filter(func(l: Label) -> bool: return l.text == count).front())
	game.screens.close()
	game.save.seen["cortadon"] = true
	game.save.seen["teselonte"] = true
	game.screens.show_bestiary(game.save)
	var heading: Label = game.screens.find_child("OldOnes", true, false)
	assert_eq(heading.text, game.texts.t("bestiary_antiguos") % 2)
	assert_not_null(game.screens.find_children("*", "Label", true, false).filter(func(l: Label) -> bool: return l.text == count).front(), "and the count of the rest does not move")
	game.screens.close()


func test_in_the_ending_the_six_cross_the_square_in_their_own_pictures() -> void:
	game.world.show_map(game.STAGE_REST[0], game.ENDING_AT, "down")
	await game._gather_in_the_square()
	assert_eq(game._crossing.size(), 6)
	for i in 6:
		var shape: Sprite2D = game._crossing[i]
		assert_eq(shape.texture.resource_path, "res://assets/creatures/%s.png" % LillomonBestiary.OLD_ONES[i])
		assert_eq(shape.texture.get_width() * shape.scale.x, float(game.ENDING_ACROSS), "far larger than anybody in the square, and each as large as the others whatever its grid")
		assert_eq(shape.scale.x, roundf(shape.scale.x), "at a whole number of its pixels")
		assert_eq(shape.modulate.a, 1.0, "awake, in full colour")


func test_the_six_stand_as_large_as_a_wayfarer_whole_on_the_screen_in_their_poses_too() -> void:
	game.save.keep(LillomonMonster.new("cangrillo", 40))
	var window := get_tree().root
	var size := window.size
	window.size = Vector2i(720, 1440)
	await get_tree().process_frame
	for id: String in LillomonBestiary.OLD_ONES:
		var picture: Texture2D = load("res://assets/creatures/%s.png" % id)
		var side := picture.get_width()
		assert_has([Vector2(64, 64), Vector2(96, 96)], picture.get_size(), "%s is drawn on everybody's grid or on the Wayfarers'" % id)
		var drawn := picture.get_image().get_used_rect().size
		if side == 96:
			assert_gt(maxi(drawn.x, drawn.y), 64, "%s: a picture on the larger grid is of a creature drawn larger, not of a small one with room round it" % id)
		var battle := LillomonBattle.new(game.save.party, [LillomonMonster.new(id, 40)], false, 0, game.save.bag)
		game.battle_view.texts = game.texts
		game.battle_view.start(battle, "")
		await get_tree().process_frame
		var view: LillomonBattleView = game.battle_view
		var sprite: TextureRect = view._sides.foe.sprite
		var still := sprite.custom_minimum_size.x / picture.get_width()
		assert_false(view._wide())
		var came := -1.0
		while not is_equal_approx(came, sprite.global_position.x):
			came = sprite.global_position.x
			await get_tree().process_frame
		sprite.get_parent().queue_sort()
		await get_tree().process_frame
		assert_eq(sprite.scale, view._full("foe"), "%s keeps its size when the screen is laid out again" % id)
		var grain: float = still * view._full("foe").x * view._unit()
		assert_almost_eq(grain, roundf(grain), 0.01, "%s: each of its pixels takes a whole number of the screen's" % id)
		var wayfarer: float = LillomonSizes.grain(LillomonSizes.pixels("mayriton", false, 96), view._unit()) * 96.0 / LillomonSizes.GRID
		assert_gte(view._full("foe").x, wayfarer * 0.7, "%s stands nearly as large as a Wayfarer, less what its plate beside it takes" % id)
		assert_lte(sprite.get_global_transform().origin.x + sprite.size.x * sprite.scale.x, view.size.x, "%s is whole on the screen" % id)
		for frame: int in [view.WINDUP, view.STRIKE, view.HURT]:
			view.pose("foe", frame)
			var strip: Texture2D = load("res://assets/creatures/poses/%s.png" % id)
			assert_almost_eq(view._sides.foe.pose.size.y / strip.get_height(), still, 0.001, "%s, pose %d: its pixels do not grow when it moves" % [id, frame])
		view.pose("foe", view.REST)
		game.battle_view.finished.emit()
		await get_tree().process_frame
	window.size = size


func test_a_wayfarers_pixels_do_not_grow_when_it_moves() -> void:
	game.save.keep(LillomonMonster.new("cangrillo", 40))
	var battle := LillomonBattle.new(game.save.party, [LillomonMonster.new("mayriton", 40)], true, 0, game.save.bag)
	game.battle_view.texts = game.texts
	game.battle_view.start(battle, "")
	await get_tree().process_frame
	var view: LillomonBattleView = game.battle_view
	view.pose("foe", view.STRIKE)
	var strip: Texture2D = load("res://assets/creatures/poses/mayriton.png")
	assert_almost_eq(view._sides.foe.pose.size.y / strip.get_height(), view._sides.foe.sprite.custom_minimum_size.x / 96.0, 0.001)
	assert_almost_eq(view._sides.foe.pose.position.y + view._sides.foe.pose.size.y, view._sides.foe.sprite.custom_minimum_size.y, 0.001, "its feet stay on the ground")


func test_sideways_an_old_one_stands_whole_on_the_screen_and_clear_of_the_plates() -> void:
	game.save.keep(LillomonMonster.new("cangrillo", 40))
	var window := get_tree().root
	var size := window.size
	window.size = Vector2i(1440, 720)
	await get_tree().process_frame
	for id: String in ["teselonte", "sietelomas", "martinebla", "cortadon"]:
		var battle := LillomonBattle.new(game.save.party, [LillomonMonster.new(id, 40)], false, 0, game.save.bag)
		game.battle_view.texts = game.texts
		game.battle_view.start(battle, "")
		await get_tree().create_timer(0.5).timeout
		var view: LillomonBattleView = game.battle_view
		assert_true(view._wide())
		var body: Rect2 = view._body("foe")
		assert_true(view.get_global_rect().grow(1.0).encloses(body), "%s is whole on the screen, at %s" % [id, body])
		for who: String in ["mine", "foe"]:
			assert_false(view._sides[who].box.get_global_rect().intersects(body.grow(-1.0)), "%s: no plate is over it" % id)
		game.battle_view.finished.emit()
		await get_tree().process_frame
	window.size = size
