extends GutTest
## The three legendaries met after the ending, played through the real main scene.

const Game := preload("res://main.gd")

var SAVE := "user://test-wayfarers-settings-%d.cfg" % OS.get_process_id()

var game: Node


func before_each() -> void:
	LilloSettings.redirect = SAVE
	LilloSettings.wipe(SAVE)
	game = load("res://main.tscn").instantiate()
	game.texts = LillomonTexts.for_language("es")
	add_child_autofree(game)
	game.battle_view.pause = 0.01
	await get_tree().process_frame
	game.screens.close()
	game.save.party = []
	for species: String in ["acequion", "murallon", "relampardal", "campanaria", "trasnochon"]:
		game.save.party.append(LillomonMonster.new(species, 60))
	game.save.stamps = ["pano", "chatarra", "maqueta", "cantil", "claustro", "yeso", "hogaza", "carrizo", "barrio"]
	game.save.flags = {"rival": true, "league_champion": true, "has_cana": true, "has_tijeras": true}
	game.save.bag = {"palomitas": 20}
	game.today = 700


func after_each() -> void:
	LilloSettings.wipe(SAVE)
	LilloSettings.redirect = ""


## Stands the player beside the sign of the legendary of `map` at `hour` and acts on it.
func _act(map: String, hour: int) -> Dictionary:
	var legend: Dictionary = LillomonMaps.MAPS[map].legends[0]
	var at := Vector2i(-1, -1)
	for s: Dictionary in LillomonMaps.MAPS[map].signs:
		if s.text == legend.sign:
			at = Vector2i(s.at[0], s.at[1])
	game.clock = func() -> int: return hour
	game.save.map = map
	for d in [Vector2i.DOWN, Vector2i.UP, Vector2i.LEFT, Vector2i.RIGHT]:
		if LillomonMaps.walkable(map, at + d):
			game.save.at = at + d
			game._enter_world()
			game.world.show_map(map, at + d, {Vector2i.DOWN: "up", Vector2i.UP: "down", Vector2i.LEFT: "right", Vector2i.RIGHT: "left"}[d])
			game.world.set_hour(hour)
			game._people()
			game.world.interact()
			return legend
	fail_test("nobody can stand by the sign of %s" % map)
	return legend


func _free() -> bool:
	return not game.battle_view.visible and not game.dialog.visible and not game.world.locked


## Reads on until the fight starts or the player is free again. True for a fight.
func _read() -> bool:
	for i in 3000:
		if game.battle_view.visible:
			return true
		if _free() and i > 2:
			return false
		if game.dialog.asking and game.dialog._index == game.dialog._lines.size() - 1:
			game.dialog.answer(0)
		elif game.dialog.visible:
			game.dialog.advance()
		await get_tree().process_frame
	fail_test("the place never answered")
	return false


## A seed whose first roll is under `under`, or at least `over` when that is given.
func _seed(under: float, over := -1.0) -> int:
	var probe := RandomNumberGenerator.new()
	for n in 5000:
		probe.seed = n
		var roll := probe.randf()
		if (over < 0.0 and roll < under) or (over >= 0.0 and roll >= over):
			return n
	return 0


## Wins the fight on screen and offers palomitas, which are taken when `taken`; with `offer`
## false the creature is let go instead. Reads on until the player is free.
func _win(taken: bool, offer := true) -> void:
	for i in 30000:
		if not game.battle_view.visible:
			break
		var battle: LillomonBattle = game.battle_view.battle
		if battle.must_switch and game.battle_view._overlay != null:
			game.battle_view._close_overlay()
			game.battle_view._choose(LillomonBattle.SWITCH + str(battle.party.find(LillomonBattle._first_up(battle.party))), true)
		elif not game.battle_view._busy:
			if battle.yielded != null:
				assert_null(game.battle_view._menu.find_child("Dart", true, false), "the dart has no button before a legendary")
				battle.rng.seed = _seed(0.2) if taken else _seed(0.0, 0.99)
				game.battle_view._choose(LillomonBattle.ITEM + "palomitas" if offer else LillomonBattle.LEAVE)
			else:
				game.battle_view._choose(LillomonBattle.best_choice(battle.mine, battle.foe))
		await get_tree().process_frame
	var stored := LillomonSave.load_from()
	for species: String in LillomonMaps.legends():
		if stored.caught.has(species):
			assert_true(stored.flags.get(LillomonSave.WAYFARER + species, false), "one that joined is stored as joined before a word is said of it")
	for i in 3000:
		if _free():
			return
		if game.dialog.asking and game.dialog._index == game.dialog._lines.size() - 1:
			game.dialog.answer(1)
		elif game.dialog.visible:
			game.dialog.advance()
		await get_tree().process_frame
	fail_test("the fight never ended")


func test_every_legendary_has_a_place_its_words_and_its_pictures() -> void:
	var seen: Array = []
	for map: String in LillomonMaps.MAPS:
		for legend: Dictionary in LillomonMaps.MAPS[map].get("legends", []):
			var species: String = legend.species
			seen.append(species)
			var row: Dictionary = LillomonBestiary.SPECIES[species]
			assert_true(row.get("legend", false) and float(row.catch) > 0.0 and LillomonBestiary.SINGULAR.has(species), "%s is a legendary that joins" % species)
			assert_eq(LillomonMaps.homes(species), [], "%s is in no grass" % species)
			var signs: Array = LillomonMaps.MAPS[map].signs.filter(func(s: Dictionary) -> bool: return s.text == legend.sign)
			assert_eq(signs.size(), 1, "%s has one sign for %s" % [map, species])
			var at := Vector2i(signs[0].at[0], signs[0].at[1])
			assert_false(LillomonMaps.walkable(map, at), "the sign of %s stands in the way" % map)
			assert_true([Vector2i.DOWN, Vector2i.UP, Vector2i.LEFT, Vector2i.RIGHT].any(func(d: Vector2i) -> bool: return LillomonMaps.walkable(map, at + d)))
			var size := LillomonMaps.size(map)
			if legend.has("body"):
				assert_true(ResourceLoader.exists("res://assets/objects/%s.png" % legend.body.picture))
			for tile: Array in [legend.shown] + legend.get("embers", []):
				assert_true(tile[0] >= 0 and tile[1] >= 0 and tile[0] < size.x and tile[1] < size.y, "%s shows itself on the map" % species)
			var keys: Array = ["_before", "_rite", "_meets", "_joined", "_fed", "_gone"]
			if legend.get("night", false):
				keys.append("_day")
			if legend.has("late"):
				keys.append("_late")
			if legend.has("casts"):
				keys.append("_no_rod")
				for n in range(1, int(legend.casts)):
					keys.append("_cast_%d" % n)
			if legend.has("elements"):
				keys += ["_hint", "_strength", "_face", "_dark"]
			for language: String in ["es", "en"]:
				var words := LillomonTexts.for_language(language)
				for key: String in keys + [""]:
					var full: String = str(legend.rite) + key if key != "" else "paso_" + species
					assert_true(LillomonTexts.WORDS[language].has(full), "%s is written in %s" % [full, language])
				assert_gt(words.lines(str(legend.rite) + "_rite").size(), 2, "the scene of %s has its lines" % species)
				assert_true(LillomonTexts.WORDS[language].has("page_" + species))
			assert_true(ResourceLoader.exists("res://assets/stamps/paso_%s.png" % species), "%s has a way stamp" % species)
			var scene: String = Game.fight_scene(map, false)
			assert_true(ResourceLoader.exists("res://assets/battle/%s.png" % scene), "%s is fought before a picture that exists" % species)
			if LillomonMaps.dark(map):
				assert_false(Game.OPEN_AIR.has(scene), "%s is fought under a roof" % species)
	assert_eq(LillomonMaps.legends(), ["mayriton", "travesierpe", "cantanoche"])
	assert_eq(seen.size(), 4, "the snake has two platforms")
	for id: String in LillomonBestiary.SPECIES:
		assert_eq(bool(LillomonBestiary.SPECIES[id].get("legend", false)), seen.has(id) or LillomonJousts.GIVES.has(id), "%s is a legendary only with a place to be met, or the lists to bring it" % id)
	for id: String in LillomonJousts.GIVES:
		assert_false(seen.has(id), "%s has no place of its own: the lists bring it" % id)


func test_before_the_ending_the_place_is_only_a_sign() -> void:
	game.save.flags.erase("league_champion")
	for map: String in ["apeadero", "galerias", "valdecarros"]:
		var legend := _act(map, 22)
		await get_tree().process_frame
		assert_eq(game.dialog._lines, [game.texts.lines(str(legend.rite) + ("_late" if legend.has("late") else "_before"))[0]], map)
		assert_false(await _read(), "nothing comes at %s" % map)
	game.save.stamps = ["pano"]
	_act("galerias", 22)
	await get_tree().process_frame
	assert_eq(game.dialog._lines, [game.texts.lines("pozo_before")[0]], "the well drips only once the ninth stamp is in")
	await _read()


func test_a_bag_without_treats_or_a_team_worn_out_stops_the_rite() -> void:
	game.save.bag = {"cantimplora": 3}
	_act("apeadero", 22)
	await get_tree().process_frame
	assert_eq(game.dialog._lines, [game.texts.t("andariego_no_treats")])
	assert_false(await _read())
	game.save.bag = {"pipas": 1}
	for m: LillomonMonster in game.save.party:
		m.hp = 0
	_act("apeadero", 22)
	await get_tree().process_frame
	assert_eq(game.dialog._lines, [game.texts.t("tired")])
	assert_false(await _read())


func test_the_snake_stops_by_night_and_at_the_lake_at_any_hour_until_it_joins() -> void:
	game.save.flags["has_dardo"] = true
	_act("apeadero", 12)
	await get_tree().process_frame
	assert_eq(game.dialog._lines, [game.texts.lines("parada_day")[0]])
	assert_false(await _read(), "by day nothing stops at the halt")
	_act("apeadero", 22)
	await get_tree().process_frame
	assert_eq(game.dialog._lines, [game.texts.lines("parada_rite")[0]])
	assert_true(await _read(), "by night it does")
	assert_eq(game.world.facing, "down", "and the player turns round to the tracks behind them")
	var battle: LillomonBattle = game.battle_view.battle
	assert_eq([battle.foe.species, battle.foe.level, battle.wild, battle.rare], ["travesierpe", LillomonMaps.LEGEND_LEVEL, true, true])
	var stage_most := 0
	for map: String in LillomonMaps.MAPS:
		for who: Dictionary in LillomonMaps.MAPS[map].get("npcs", []):
			if who.has("stage"):
				for member: Array in who.team:
					stage_most = maxi(stage_most, int(member[1]))
	assert_eq(stage_most, 50, "the Last Stage's strongest is Luisín's last")
	assert_gt(LillomonMaps.LEGEND_LEVEL, stage_most, "a Wayfarer stands over every creature of the Last Stage")
	assert_eq(battle.dart, 0.0, "the dart does nothing for a legendary")
	assert_true(game.battle_view.night, "it is fought under the night")
	assert_eq(game.battle_view._backdrop.modulate, game.battle_view.DEEP_NIGHT_TINT, "and its place is shown by night")
	assert_null(game.battle_view.find_child("Stars", true, false))
	assert_eq(game.battle_view._message.text, game.texts.t("parada_meets"), "it is announced in words of its own")
	assert_gt(game.battle_view._full("foe").x, 1.0, "and drawn larger than any other")
	assert_almost_eq(float(game.battle_view._sides.foe.sprite.material.get_shader_parameter("glow")), game.battle_view.LEGEND_GLOW, 0.001, "its bright parts breathe")
	assert_eq(Game.fight_tune(true, false, true), Game.fight_tune(false, true), "and it is fought to a Stampkeeper's tune")
	assert_lt(game.battle_view._drawn("mine").y, game.battle_view._drawn("foe").y)
	assert_true(game._staged, "the scene and its fight hide the goal and the pad")
	assert_false(game.goal.visible)
	assert_true(battle.foe.learnt().has("enpunto"), "with its own technique")
	await _win(false)
	assert_false(game.save.flags.has(LillomonSave.WAYFARER + "travesierpe"), "a treat refused leaves it on its road")
	assert_false(game._staged)
	assert_true(game.goal.visible and game.pad.visible, "and the map is the player's again")
	assert_eq(game.world.standing.get_children().filter(func(c: Node) -> bool: return c.z_index >= game.world.OVER_THE_DARK - 1 and not c.is_queued_for_deletion()).size(), 0, "with nothing of the scene left on it")
	assert_eq(game.save.fed("travesierpe"), 1, "and it remembers who fed it")
	assert_false(game.save.flags.has(Game.DART_DAY))
	_act("lago", 12)
	await get_tree().process_frame
	assert_true(await _read(), "at the lake, where it is always night, it stops at noon, and again after leaving")
	assert_eq(game.battle_view.battle.fed, 1)
	await _win(true)
	assert_true(game.save.flags.get(LillomonSave.WAYFARER + "travesierpe", false), "it joins with a treat")
	assert_true(game.save.caught.has("travesierpe"))
	assert_eq(game.save.party.size(), LillomonSave.PARTY_MAX)
	assert_true(game.save.box.any(func(m: LillomonMonster) -> bool: return m.species == "travesierpe"), "with the team full it waits in the box")
	assert_eq(game.save.wayfarers(), ["travesierpe"])
	for map: String in ["lago", "apeadero"]:
		_act(map, 22)
		await get_tree().process_frame
		assert_eq(game.dialog._lines, [game.texts.t("parada_joined")], "%s is quiet once it has joined" % map)
		assert_false(await _read())


func test_the_newt_takes_a_rod_and_three_casts_and_comes_back_after_three_more() -> void:
	game.save.flags.erase("has_cana")
	_act("galerias", 12)
	await get_tree().process_frame
	assert_eq(game.dialog._lines, [game.texts.t("pozo_no_rod")])
	assert_false(await _read())
	game.save.flags["has_cana"] = true
	for cast in [1, 2]:
		_act("galerias", 12) if cast == 1 else game.world.interact()
		await get_tree().process_frame
		assert_eq(game.dialog._lines, [game.texts.t("pozo_cast_%d" % cast)])
		assert_false(await _read())
	game.world.interact()
	await get_tree().process_frame
	assert_eq(game.dialog._lines, [game.texts.lines("pozo_rite")[0]])
	assert_true(await _read(), "the third cast brings it")
	var battle: LillomonBattle = game.battle_view.battle
	assert_eq([battle.foe.species, battle.foe.level, battle.rare], ["mayriton", LillomonMaps.LEGEND_LEVEL, true])
	assert_false(game.battle_view.night)
	assert_eq(game.battle_view._backdrop.modulate, Color.WHITE, "the gallery is dark as it is")
	assert_false(Game.OPEN_AIR.has(game.battle_view.scene))
	await _win(false, false)
	assert_false(game.save.flags.has(LillomonSave.WAYFARER + "mayriton"))
	assert_eq(game.save.fed("mayriton"), 0, "let go without a treat, it was not fed")
	game.world.interact()
	await get_tree().process_frame
	assert_eq(game.dialog._lines, [game.texts.t("pozo_cast_1")], "the casts start again")
	assert_false(await _read())
	_act("apeadero", 12)
	await _read()
	_act("galerias", 12)
	await get_tree().process_frame
	assert_eq(game.dialog._lines, [game.texts.t("pozo_cast_1")], "and are not kept from one visit to the next")
	await _read()


func test_the_toad_comes_by_night_or_when_a_technique_brings_the_night() -> void:
	var dark: LillomonMonster = game.save.party.pop_back()
	_act("valdecarros", 12)
	await get_tree().process_frame
	assert_eq(game.dialog._lines, [game.texts.lines("charca_day")[0]])
	assert_false(await _read(), "by day, with nobody of the dark, it sleeps")
	game.save.party.append(dark)
	var breath := dark.aliento
	_act("valdecarros", 12)
	await get_tree().process_frame
	assert_true(await _read(), "a technique of the dark brings the night and the toad with it")
	assert_lt(dark.aliento, breath, "which costs its breath")
	assert_eq(game.battle_view.battle.foe.species, "cantanoche")
	assert_true(game.battle_view.night, "at noon too, the night the technique brought is over the fight")
	assert_eq(game.battle_view._backdrop.modulate, game.battle_view.DEEP_NIGHT_TINT)
	assert_not_null(game.battle_view.find_child("Stars", true, false), "with its stars")
	assert_false(game.save.flags.keys().any(func(key: String) -> bool: return key.begins_with(LillomonMaps.OPENED)), "nothing is opened for good")
	await _win(false)
	game.save.heal()
	game.save.party.pop_back()
	_act("valdecarros", 23)
	await get_tree().process_frame
	assert_eq(game.dialog._lines, [game.texts.lines("charca_rite")[0]])
	assert_true(await _read(), "by night it is there by itself")
	await _win(true)
	assert_eq(game.save.wayfarers(), ["cantanoche"])


func test_those_that_joined_show_in_the_album_on_the_pass_and_in_the_goal() -> void:
	assert_string_contains(game.screens.goal_line(game.save), game.texts.t("andariegos_goal") % 0)
	game.save.flags.erase("league_champion")
	assert_false(game.screens.goal_line(game.save).contains(game.texts.t("andariegos_goal") % 0), "nothing is said of them before the ending")
	game.save.flags["league_champion"] = true
	game.screens.show_pass(game.save)
	assert_null(game.screens.find_child("WayStamps", true, false))
	assert_not_null(game.screens.find_child("SeeLillostela", true, false))
	game.screens.show_lillostela(game.save, true)
	await get_tree().process_frame
	assert_null(game.screens.find_child("Mention", true, false))
	for species: String in LillomonMaps.legends():
		game.save.flags[LillomonSave.WAYFARER + species] = true
		game.save.seen[species] = true
		game.save.caught[species] = true
	assert_false(game.screens.goal_line(game.save).contains("Andariegos"), "with the three in, the goal says no more")
	game.screens.show_pass(game.save)
	await get_tree().process_frame
	var way: Node = game.screens.find_child("WayStamps", true, false)
	assert_eq(way.get_children().filter(func(c: Node) -> bool: return c is TextureRect).size(), 3)
	assert_string_contains(way.get_child(0).text, game.texts.t("lillostela_mention"))
	game.screens.show_lillostela(game.save, true)
	await get_tree().process_frame
	assert_eq(game.screens.find_child("Mention", true, false).text, game.texts.t("lillostela_mention"))
	game.screens.show_bestiary(game.save)
	await get_tree().process_frame
	var apart: Label = game.screens.find_child("Wayfarers", true, false)
	assert_eq(apart.text, game.texts.t("bestiary_andariegos") % 3)
	var groups: Array = apart.get_parent().get_children().filter(func(c: Node) -> bool: return c is GridContainer)
	assert_eq(groups[1].get_child_count(), 3, "the three have a group of their own")
	assert_eq(groups[0].get_child_count(), LillomonBestiary.SPECIES.size() - 3 - LillomonBestiary.OLD_ONES.size())
	assert_string_contains(game.texts.home_line("mayriton"), game.texts.t("lives_wayfarer"))
