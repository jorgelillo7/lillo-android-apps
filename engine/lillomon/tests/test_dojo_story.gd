extends GutTest
## A master met through the real main scene: the fight, the lesson after it and on every visit, and
## the two screens it goes through.

var SAVE := "user://test-dojo-story-settings-%d.cfg" % OS.get_process_id()
const SHAPES := [Vector2i(720, 1560), Vector2i(720, 1280), Vector2i(1280, 720), Vector2i(1560, 720)]

var game: Node
var _done := false


func before_each() -> void:
	LilloSettings.redirect = SAVE
	LilloSettings.wipe(SAVE)
	game = load("res://main.tscn").instantiate()
	game.texts = LillomonTexts.for_language("es")
	add_child_autofree(game)
	game.battle_view.pause = 0.01
	await get_tree().process_frame
	game.screens.close()
	game.save.party = [LillomonMonster.new("acequion", 30), LillomonMonster.new("birretin", 30)]
	game.save.stamps = ["pano", "chatarra"]
	game.save.flags = {"rival": true}
	game.save.money = 77
	game._enter_world()


func after_each() -> void:
	LilloSettings.wipe(SAVE)
	LilloSettings.redirect = ""


func _master() -> Dictionary:
	return LillomonMaps.npc("torrejon_oeste", "eufrasia")


## Speaks to the master: the fight goes "win" or "lose", and the lesson is what `teach` does with
## the screens when they open.
func _visit(teach: Callable, how := "win") -> void:
	_done = false
	var run := func() -> void:
		await game._challenge(_master())
		_done = true
	run.call()
	for i in 6000:
		if _done:
			return
		if game.dialog.asking and game.dialog._index == game.dialog._lines.size() - 1:
			if game.dialog.answers_ready():
				game.dialog.answer(0)
		elif game.dialog.visible:
			game.dialog.advance()
		elif game.battle_view.visible and not game.battle_view._busy:
			var battle: LillomonBattle = game.battle_view.battle
			var loser: LillomonMonster = battle.foe if how == "win" else battle.mine
			var winner: LillomonMonster = battle.mine if how == "win" else battle.foe
			loser.hp = 1
			loser.aliento = 0
			winner.hp = winner.max_hp()
			game.battle_view._choose(LillomonBattle.best_choice(battle.mine, battle.foe))
		elif game.screens.visible and game.screens.find_child("Pupils", true, false) != null and not game.screens.find_child("Pupils", true, false).is_queued_for_deletion():
			teach.call()
		await get_tree().process_frame
	fail_test("the visit did not end")


func _row(kind: String) -> Button:
	return game.screens.find_child(kind, true, false)


func _pick(index: int, technique: String, place: int) -> void:
	game.screens.find_child("Pupils", true, false).get_child(index).pressed.emit()
	_row("Offer_" + technique).pressed.emit()
	_row("Now_%d" % place).pressed.emit()
	_row("Teach").pressed.emit()


func _leave() -> void:
	game.screens.lesson_picked.emit({})


func test_beating_a_master_opens_the_lesson_and_what_is_picked_is_learnt() -> void:
	var pupil: LillomonMonster = game.save.party[1]
	var before: Array = pupil.techniques().duplicate()
	await _visit(_pick.bind(1, "timbrazo", 1))
	assert_true(game.save.flags.get("beat_eufrasia", false))
	assert_eq(pupil.taught, "timbrazo")
	assert_eq(pupil.techniques(), [before[0], "timbrazo", before[2]])
	assert_true(pupil.learnt().has(before[1]), "the one it leaves is still its own")
	assert_eq(game.save.party[0].taught, "", "nobody else learns")


func test_losing_teaches_nothing() -> void:
	game.save.party = [game.save.party[0]]
	await _visit(func() -> void: fail_test("no lesson after a defeat"), "lose")
	assert_true(game.save.flags.get(game.FOUGHT + "eufrasia", false), "the fight was fought")
	assert_false(game.save.flags.get("beat_eufrasia", false))


func test_a_beaten_master_teaches_again_for_free_and_walking_away_changes_nothing() -> void:
	game.save.flags["beat_eufrasia"] = true
	var pupil: LillomonMonster = game.save.party[1]
	await _visit(_pick.bind(1, "timbrazo", 0))
	var now := pupil.to_dict()
	await _visit(_leave)
	assert_eq(pupil.to_dict(), now)
	await _visit(_pick.bind(1, "bachazo", 0))
	assert_eq(pupil.taught, "bachazo")
	assert_false(pupil.learnt().has("timbrazo"))
	assert_eq(game.save.money, 77)


func test_the_lesson_outlives_closing_the_game() -> void:
	game.save.flags["beat_eufrasia"] = true
	await _visit(_pick.bind(1, "timbrazo", 0))
	assert_eq(LillomonSave.load_from().party[1].taught, "timbrazo")


func test_a_controller_goes_from_the_technique_picked_to_teaching_it() -> void:
	game.screens.show_lesson(game.save, "liarla", 0)
	await get_tree().process_frame
	var offered := _row("Offer_chamusquina")
	assert_true(offered.has_meta(LillomonKeys.LEAD), "the first that can be learnt takes the focus")
	var closed := _row("Offer_rociada")
	assert_true(closed.disabled, "what it learns by itself is not offered")
	assert_false(_row("Teach").disabled)
	game.screens.back()
	assert_not_null(game.screens.find_child("Pupils", true, false), "back goes to the team")


func test_the_screens_hold_their_words_on_every_shape_in_both_languages() -> void:
	for language: String in ["es", "en"]:
		game.screens.texts = LillomonTexts.for_language(language)
		for shape: Vector2i in SHAPES:
			for style: String in LillomonDojos.STYLES:
				var box := SubViewport.new()
				box.size = shape
				add_child(box)
				var screens := LillomonScreens.new()
				screens.texts = game.screens.texts
				screens.size = shape
				box.add_child(screens)
				screens.show_lesson(game.save, style, 0)
				for i in 5:
					await get_tree().process_frame
				var where := "%s %s %s" % [language, shape, style]
				for row: Button in screens.find_children("*", "Button", true, false):
					var inner := row.get_global_rect().grow(-2.0)
					for line: Label in row.find_children("*", "Label", true, false):
						assert_true(inner.encloses(line.get_global_rect()), "%s: \"%s\" is inside %s" % [where, line.text, row.name])
				box.queue_free()
				await get_tree().process_frame
