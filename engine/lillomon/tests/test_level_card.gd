extends GutTest
## The card of what a level or a new form raises, and the scene of a creature that grows without being out.

const SHAPES := [Vector2i(540, 1170), Vector2i(720, 1280), Vector2i(1920, 1080), Vector2i(1170, 540)]

var SAVE := "user://test-level-card-settings-%d.cfg" % OS.get_process_id()
var game: Node
## What each card that came up said: {title, gains}.
var cards: Array = []
## The scenes of a creature growing that came up.
var scenes := 0
var _window: Vector2i


func before_each() -> void:
	_window = get_tree().root.size
	LilloSettings.redirect = SAVE
	LilloSettings.wipe(SAVE)
	game = load("res://main.tscn").instantiate()
	game.texts = LillomonTexts.for_language("es")
	add_child_autofree(game)
	game.battle_view.pause = 0.01
	cards = []
	scenes = 0
	await get_tree().process_frame


func after_each() -> void:
	get_tree().root.size = _window
	LilloSettings.wipe(SAVE)
	LilloSettings.redirect = ""


func _watch(node: Node) -> void:
	node.child_entered_tree.connect(func(child: Node) -> void:
		if child is LillomonRiseCard:
			var said: Array = child.find_child("Head", true, false).find_children("*", "Label", true, false).map(func(l: Label) -> String: return l.text)
			var gains := {}
			for which: String in LillomonRiseCard.ORDER:
				gains[which] = (child.find_child("Gain_" + which, true, false) as Label).text
			cards.append({"title": said, "gains": gains})
		elif child is LillomonGrowing:
			scenes += 1
			_watch(child))


func _start(party: Array, foe := "ciguin", trainer := "") -> void:
	game.save.party = party
	var battle := LillomonBattle.new(party, [LillomonMonster.new(foe, 5)], trainer == "", 0, game.save.bag)
	game.battle_view.texts = game.texts
	game.battle_view.trainer = trainer
	game.battle_view.start(battle, "")
	game.battle_view._busy = true
	await get_tree().process_frame
	_watch(game.battle_view)


func _rise(before: Dictionary, after: Dictionary) -> Dictionary:
	var out := {}
	for which: String in before:
		out[which] = LillomonRiseCard.gained(after[which] - before[which])
	return out


## The experience that takes `m` up `levels`, and no further.
func _worth(m: LillomonMonster, levels: int) -> int:
	var all := 0
	for i in levels:
		all += LillomonMonster.xp_to_leave(m.level + i)
	return all - m.xp


func test_the_figures_of_a_creature_are_those_of_its_form_and_level() -> void:
	var m := LillomonMonster.new("chispin", 14)
	assert_eq(m.figures(), {"hp": m.max_hp(), "breath": m.max_aliento(), "attack": m.stat("attack"), "defence": m.stat("defence"), "speed": m.stat("speed")})
	assert_eq(LillomonMonster.figures_of("chispin", 14), m.figures())
	assert_ne(LillomonMonster.figures_of("chisparron", 14), m.figures())


func test_a_level_shows_one_card_of_what_it_raised() -> void:
	var mine := LillomonMonster.new("cangrillo", 8)
	await _start([mine])
	var before := mine.figures()
	await game.battle_view._pay([[mine, _worth(mine, 1)]], "gains")
	assert_eq(cards.size(), 1)
	assert_eq(cards[0], {"title": ["Nv8", "Nv9"], "gains": _rise(before, mine.figures())})
	assert_eq(cards[0].gains.hp.left(1), "+")
	assert_null(game.battle_view._card, "and it goes with its line")
	await game.battle_view._pay([[mine, 1]], "gains")
	assert_eq(cards.size(), 1, "experience with no level shows none")


func test_the_line_of_a_card_waits_to_be_read_and_a_press_sends_it_on() -> void:
	var mine := LillomonMonster.new("cangrillo", 8)
	await _start([mine])
	var view: LillomonBattleView = game.battle_view
	view.pause = LillomonBattleView.FAST_PAUSE
	for pressed: bool in [false, true]:
		var gone := [false]
		var say := func() -> void:
			await view._say_rise("x", "a", "b", mine.figures(), mine.figures())
			gone[0] = true
		say.call()
		await get_tree().create_timer(LillomonBattleView.FAST_PAUSE + 0.2).timeout
		assert_false(gone[0], "it outlasts a plain line of the fast setting")
		assert_not_null(view._card)
		if pressed:
			view._tapped = true
			await get_tree().process_frame
			await get_tree().process_frame
			assert_true(gone[0], "one press is enough")
		else:
			await get_tree().create_timer(LillomonBattleView.CARD_LEAST).timeout
			assert_true(gone[0], "with no press it goes by itself")
	view.pause = 0.01


func test_several_levels_at_once_show_one_card_from_the_first_to_the_last() -> void:
	var mine := LillomonMonster.new("cangrillo", 5)
	await _start([mine])
	var before := mine.figures()
	await game.battle_view._pay([[mine, _worth(mine, 3)]], "won")
	assert_eq(mine.level, 8)
	assert_eq(cards, [{"title": ["Nv5", "Nv8"], "gains": _rise(before, mine.figures())}])


func test_a_new_form_tells_its_own_rise_after_the_level_s() -> void:
	var mine := LillomonMonster.new("chispin", 14)
	await _start([mine])
	var before := mine.figures()
	await game.battle_view._pay([[mine, _worth(mine, 1)]], "gains")
	assert_eq(mine.species, "chisparron")
	var between := LillomonMonster.figures_of("chispin", 15)
	assert_eq(cards, [{"title": ["Nv14", "Nv15"], "gains": _rise(before, between)},
		{"title": [LillomonBestiary.species("chispin").name, mine.name()], "gains": _rise(between, mine.figures())}])
	assert_eq(int(game.battle_view._sides.mine.bar.max_value), mine.max_hp(), "and the plate ends with the health of the new form")
	assert_eq(int(game.battle_view._sides.mine.bar.value), mine.hp)
	assert_eq(scenes, 0, "it grows where it stands")


func test_a_figure_that_falls_or_stays_is_said_so() -> void:
	assert_eq([LillomonRiseCard.gained(3), LillomonRiseCard.gained(0), LillomonRiseCard.gained(-2)], ["+3", "", "−2"])
	var card := LillomonRiseCard.made("a", "b", {"hp": 20, "breath": 20, "attack": 9, "defence": 9, "speed": 9}, {"hp": 24, "breath": 20, "attack": 12, "defence": 9, "speed": 7}, game.texts, 0.0)
	add_child_autofree(card)
	assert_eq((card.find_child("Gain_attack", true, false) as Label).text, "+3")
	assert_eq((card.find_child("Gain_defence", true, false) as Label).text, "")
	assert_eq((card.find_child("Gain_speed", true, false) as Label).text, "−2")


func test_one_of_the_team_that_is_not_out_says_its_level_in_a_line_and_grows_in_a_scene() -> void:
	var mine := LillomonMonster.new("cangrillo", 6)
	var plain := LillomonMonster.new("cangrillo", 8)
	var grows := LillomonMonster.new("chispin", 14)
	await _start([mine, plain, grows])
	var before := grows.figures()
	await game.battle_view._pay([[plain, _worth(plain, 1)], [grows, _worth(grows, 1)]], "won")
	assert_eq([plain.level, grows.species], [9, "chisparron"])
	assert_eq(scenes, 1)
	assert_eq(cards, [{"title": [LillomonBestiary.species("chispin").name, grows.name()], "gains": _rise(before, grows.figures())}], "one card, of all it rose")
	assert_eq(game.battle_view._sides.mine.name.text, mine.name(), "and whoever is out is not touched")


func test_two_that_grow_after_a_fight_have_a_scene_each_and_a_press_cuts_them_short() -> void:
	var team := [LillomonMonster.new("cangrillo", 6), LillomonMonster.new("chispin", 14), LillomonMonster.new("chispin", 14)]
	await _start(team)
	game.battle_view.pause = 1.1
	var began := Time.get_ticks_msec()
	var done := [false]
	var pay := func() -> void:
		await game.battle_view._pay([[team[1], _worth(team[1], 1)], [team[2], _worth(team[2], 1)]], "won")
		done[0] = true
	pay.call()
	while not done[0] and Time.get_ticks_msec() - began < 20000:
		var press := InputEventScreenTouch.new()
		press.pressed = true
		Input.parse_input_event(press)
		await get_tree().process_frame
	assert_true(done[0])
	assert_eq([scenes, cards.size()], [2, 2])
	assert_lt(Time.get_ticks_msec() - began, 8000, "somebody pressing on is through both soon")
	game.battle_view.pause = 0.01


func test_the_card_covers_no_creature_no_plate_and_no_words() -> void:
	for shape: Vector2i in SHAPES:
		for who: Array in [["ciguin", "ciguin", ""], ["acequion", "cardillo", "lider"], ["cangrillo", "acequion", "rival"]]:
			get_tree().root.size = shape
			await get_tree().process_frame
			var mine := LillomonMonster.new(who[0], 20)
			await _start([mine, LillomonMonster.new("chispin", 9)], who[1], who[2])
			var view: LillomonBattleView = game.battle_view
			for i in 12:
				await get_tree().process_frame
			view.battle.foe.hp = 0
			var before := LillomonMonster.figures_of(who[0], 17)
			view._say_rise(game.texts.t("level_up") % [mine.name(), 20], "Nv17", "Nv20", before, mine.figures())
			var card := view._card
			var at := card.get_global_rect()
			var when := "%s, %s" % [shape, who]
			assert_true(Rect2(Vector2.ZERO, view.get_viewport_rect().size).encloses(at), when + ": whole on the screen")
			assert_false(at.intersects(view._outline("mine").grow_individual(-LillomonBattleView.SWAY, 0.0, -LillomonBattleView.SWAY, 0.0)), when + ": clear of the creature")
			for side: String in ["mine", "foe"]:
				assert_false(at.intersects(view._sides[side].box.get_global_rect()), when + ": clear of the plate of " + side)
			assert_false(at.intersects(view._message.get_parent().get_parent().get_global_rect()), when + ": clear of the words")
			assert_false(at.intersects(view._menu.get_global_rect()), when + ": clear of the choices")
			await get_tree().create_timer(0.05).timeout
	game.battle_view.visible = false


func test_the_card_s_words_are_there_in_both_languages() -> void:
	for language: String in ["es", "en"]:
		for which: String in LillomonRiseCard.ORDER:
			assert_ne(LillomonTexts.for_language(language).t("stat_name_" + which), "stat_name_" + which)


func test_a_creature_that_grows_out_in_the_world_tells_what_it_raised() -> void:
	var mine := LillomonMonster.new("raposin", 20)
	game.save.party = [mine]
	game._enter_world()
	_watch(game.dialog.get_parent())
	var before := mine.figures()
	var done := [false]
	var grow := func() -> void:
		await game._grow_scene(mine)
		done[0] = true
	grow.call()
	for i in 600:
		if done[0]:
			break
		if game.dialog.visible:
			game.dialog.advance()
		await get_tree().process_frame
	assert_eq(mine.species, "raposal")
	assert_eq(scenes, 1)
	assert_eq(cards, [{"title": [LillomonBestiary.species("raposin").name, mine.name()], "gains": _rise(before, mine.figures())}])
	assert_false(game.world.locked, "and the road goes on")
