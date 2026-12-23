extends GutTest
## What the result and table cards offer: today's round to a player with friends on the table,
## Reply after a won or tied challenge, and the note instead of medals on a day that earns none.

var _texts := MinigolfTexts.for_language("en")


func _ui(size := Vector2i(720, 1560)) -> MinigolfUi:
	var audio := LilloAudio.new({})
	autofree(audio)
	var port := SubViewport.new()
	port.size = size
	add_child_autofree(port)
	var ui := MinigolfUi.new(MinigolfPalette.named("day"), _texts, audio)
	port.add_child(ui)
	return ui


## Every button's and label's text on screen `name`.
func _words(ui: MinigolfUi, name: String) -> Array:
	var out := []
	var stack: Array = [ui.screens[name]]
	while not stack.is_empty():
		var node: Node = stack.pop_back()
		if node is Button or node is Label:
			out.append(node.text)
		stack.append_array(node.get_children())
	return out


## The buttons' texts under `node`, top to bottom.
func _buttons(node: Node) -> Array:
	var out := []
	for child in node.get_children():
		if child is Button:
			out.append(child.text)
		out.append_array(_buttons(child))
	return out


func _row(name: String, total: int) -> Dictionary:
	return {"name": name, "avatar": 1, "ball": 1, "flag": 0, "total": total, "holes": [total], "me": false, "id": 7}


func test_the_table_offers_todays_round_to_a_player_who_has_not_played() -> void:
	var ui := _ui()
	ui.show_table([_row("Paco", 900)], [], false)
	await wait_process_frames(1)
	var words := _words(ui, "table")
	assert_has(words, _texts.round_today)
	assert_has(words, _texts.beat_one % "Paco")
	ui.show_table([_row("Paco", 900)], [], true)
	await wait_process_frames(1)
	var after := _words(ui, "table")
	assert_does_not_have(after, _texts.round_today, "not once the round is played")
	assert_does_not_have(after, _texts.beat_one % "Paco")


func test_a_won_challenge_offers_reply_and_a_lost_one_leads_with_again() -> void:
	var ui := _ui()
	ui.show_challenge_result(300, 400, "Paco")
	await wait_process_frames(1)
	assert_eq(_buttons(ui.screens["challenge_result"])[0], _texts.reply, "Reply leads after a win")
	ui.show_challenge_result(460, 400, "Paco")
	await wait_process_frames(1)
	var lost := _words(ui, "challenge_result")
	assert_does_not_have(lost, _texts.reply)
	assert_eq(_buttons(ui.screens["challenge_result"])[0], _texts.again, "Again leads after a loss")
	assert_has(lost, _texts.challenge_gap % MinigolfScore.time(60, "en"))


func test_a_tied_challenge_offers_reply() -> void:
	var ui := _ui()
	ui.show_challenge_result(400, 400, "Paco")
	await wait_process_frames(1)
	var words := _words(ui, "challenge_result")
	assert_has(words, _texts.challenge_tie % "Paco")
	assert_eq(_buttons(ui.screens["challenge_result"])[0], _texts.reply, "Reply leads after a tie")
	assert_does_not_have(words, _texts.challenge_gap % MinigolfScore.time(0, "en"), "no gap on a tie")


func test_a_round_on_a_day_that_earns_no_medals_says_so() -> void:
	var ui := _ui()
	var holes := []
	for id in MinigolfDaily.round_of(20789):
		holes.append({"hole": id, "ticks": 300, "strokes": 2})
	for twist in MinigolfTwist.count():
		ui.show_round_result(900, holes, true, twist)
		await wait_process_frames(1)
		var words := _words(ui, "round_result")
		if MinigolfTwist.counts_for_bests(twist):
			assert_does_not_have(words, _texts.twist_best, MinigolfTwist.NAMES[twist])
		else:
			assert_has(words, _texts.twist_best, MinigolfTwist.NAMES[twist])


## Every visible label's and button's font size as drawn on screen `name` (its card may be shrunk to
## fit), with its text: [[size, text]].
func _sizes(ui: MinigolfUi, name: String) -> Array:
	var out := []
	var stack: Array = [ui.screens[name]]
	while not stack.is_empty():
		var node: Node = stack.pop_back()
		if (node is Label or node is Button) and node.is_visible_in_tree() and node.text != "":
			var drawn: float = node.get_theme_font_size("font_size")
			var above: Node = node
			# The screen itself is left out: it is still popping in.
			while above != ui.screens[name]:
				drawn *= above.scale.y if above is Control else 1.0
				above = above.get_parent()
			out.append([drawn, node.text])
		stack.append_array(node.get_children())
	return out


func test_a_medal_just_missed_puts_again_first() -> void:
	var ui := _ui()
	var medals := [300, 450, 660]
	ui.show_hole_result(330, 2, medals, true, true, true, 400)
	assert_has(_words(ui, "hole_result"), _texts.medal_gaps[3] % "0.5 s")
	assert_has(_words(ui, "hole_result"), _texts.faster % "1.2 s")
	assert_eq(_buttons(ui.screens["hole_result"])[0], _texts.again)
	ui.show_hole_result(400, 2, medals, false, true, true, 350)
	assert_has(_words(ui, "hole_result"), _texts.medal_gaps[3] % "1.7 s")
	assert_eq(_buttons(ui.screens["hole_result"])[0], _texts.next, "too far for one more try to lead")
	ui.show_hole_result(290, 2, medals, true, true, true)
	assert_eq(_words(ui, "hole_result").filter(func(t: String) -> bool: return t.contains(" from ")), [], "nothing over gold")


func test_the_menu_shows_the_days_in_a_row() -> void:
	var ui := _ui()
	ui.show_menu(900, 0, true, 0, 0, 3)
	assert_has(_words(ui, "menu"), _texts.today_done % "15.0 s" + "  ·  " + _texts.streak % 3)
	ui.show_menu(0, 0, true, 0, 0, 3)
	assert_has(_words(ui, "menu"), _texts.streak_keep % 3)
	ui.show_menu(0, 0, true, 0, 0, 1)
	assert_has(_words(ui, "menu"), _texts.today_hint, "one day is no streak")
	ui.today_twist = MinigolfTwist.ICY
	ui.show_menu(0, 0, true, 0, 0, 3)
	assert_has(_words(ui, "menu"), _texts.streak_keep % 3, "under the day's twist too")


func test_no_card_of_the_game_has_text_under_24_px() -> void:
	var ui := _ui()
	ui.today_twist = MinigolfTwist.ICY
	ui.stars_of = func(_c: int, _n: int) -> int: return 2
	ui.open_of = func(_c: int, _n: int) -> bool: return true
	ui.course_open_of = func(_c: int) -> bool: return true
	ui.settings_of = func() -> Dictionary:
		return {"sound": true, "music": true, "vibration": true, "calm": false, "aim": true, "look": "day"}
	var round := MinigolfDaily.round_of(20789)
	var holes := round.map(func(id: String) -> Dictionary: return {"hole": id, "ticks": 300, "strokes": 2})
	var hole := MinigolfCourses.by_id(round[0])
	var party := MinigolfParty.new(["Lola", "Paco"], round)
	party.record(300, 2)
	var normal := MinigolfNormalRound.new([2, 3, 2, 2, 7])
	var ace := MinigolfAceRun.new()
	ace.record(true)
	ace.record(false)
	var me := {"name": "Lola", "avatar": 1, "ball": 2, "colour": 2, "pattern": 0, "trail": 0, "flag": 0}
	var builds := {
		"menu": func() -> void: ui.show_menu(900, 2, true, 7, 4, 12),
		"courses": func() -> void: ui.show_courses(),
		"hole_result": func() -> void: ui.show_hole_result(hole.medals[0] + 20, 3, hole.medals, true, true, true, 9000),
		"leave": func() -> void: ui.show_leave("ace"),
		"normal_hole": func() -> void: ui.show_normal_hole(hole, 6, false, normal),
		"normal_card": func() -> void: ui.show_normal_card(MinigolfNormalRound.new([2, 3, 2, 2, 7, 3, 1, 2, 3, 2, 2, 2, 3, 2, 2, 2, 4, 2]), 38, false),
		"ace_result": func() -> void: ui.show_ace_result(ace, 6, false),
		"challenge_intro": func() -> void: ui.show_challenge_intro("Paco", 2, 400, "The jump (Coast 4)"),
		"challenge_result": func() -> void: ui.show_challenge_result(460, 400, "Paco"),
		"round_result": func() -> void: ui.show_round_result(900, holes, true, MinigolfTwist.ICY),
		"round_intro": func() -> void: ui.show_round_intro(round, MinigolfTwist.ICY),
		"table": func() -> void: ui.show_table([_row("Paco", 900)], [_row("Iker", 950)], false),
		"profile": func() -> void: ui.show_profile("Lola", 1, 2),
		"locker": func() -> void: ui.show_locker(me, {}),
		"unlocked": func() -> void: ui.show_unlocked("trail", 1, 2, "menu"),
		"party": func() -> void: ui.show_party_setup(["Lola", "Paco"]),
		"party_turn": func() -> void: ui.show_party_turn(party),
		"settings": func() -> void: ui.show_settings(),
	}
	for name in builds:
		builds[name].call()
		await wait_process_frames(3)
		for size_text in _sizes(ui, name):
			assert_gte(size_text[0], MinigolfUi.CARD_SMALLEST, "%s: \"%s\"" % [name, size_text[1]])


func test_the_name_card_is_readable_and_whole_both_ways_round() -> void:
	for size in [Vector2i(720, 1560), Vector2i(1560, 720), Vector2i(1280, 720)]:
		var ui := _ui(size)
		ui.show_profile("Lola", 1, 2)
		await wait_process_frames(4)
		for size_text in _sizes(ui, "profile"):
			assert_gte(size_text[0], float(MinigolfUi.CARD_SMALLEST), "%s: \"%s\"" % [size, size_text[1]])
		var card: Control = ui.screens["profile"].get_child(0)
		assert_lte(card.size.y * card.scale.y, float(size.y), "%s" % size)
		assert_lte(card.size.x * card.scale.x, float(size.x), "%s" % size)


func test_the_menu_is_whole_and_clear_of_its_corner_buttons_on_every_screen() -> void:
	# A phone both ways, and the inner and outer screens of the square and the 4:3 foldables.
	for size in [Vector2i(720, 1560), Vector2i(1560, 720), Vector2i(720, 720), Vector2i(800, 720), Vector2i(720, 800),
			Vector2i(960, 720), Vector2i(720, 960), Vector2i(1152, 720), Vector2i(720, 1152)]:
		var ui := _ui(size)
		ui.show_menu(900, 2, true, 3, 5, 4)
		await wait_process_frames(4)
		var card: Control = ui.screens["menu"].get_child(0).get_child(0)
		var drawn := Rect2(card.global_position, card.size * card.scale)
		var corner: Control = ui.screens["menu"].get_node("Corner")
		assert_false(drawn.intersects(corner.get_global_rect()), "%s: %s over %s" % [size, drawn, corner.get_global_rect()])
		assert_true(Rect2(Vector2.ZERO, size).encloses(drawn), "%s: whole on screen, %s" % [size, drawn])
		assert_gt(card.scale.x * 420.0, 200.0, "%s: buttons wide enough to press" % size)


func test_pass_and_play_says_todays_holes_are_played_plain_on_a_twist_day() -> void:
	var ui := _ui()
	ui.show_party_setup([])
	await wait_process_frames(1)
	var note: String = _texts.party_plain % ui.twist_name(MinigolfTwist.ICY).to_lower()
	assert_does_not_have(_words(ui, "party"), note, "a plain day needs no note")
	ui.today_twist = MinigolfTwist.ICY
	ui.show_party_setup([])
	await wait_process_frames(1)
	assert_has(_words(ui, "party"), note)


func test_several_unlocks_from_one_hole_each_get_a_card_in_turn() -> void:
	var ui := _ui()
	ui.show_menu(900, 2, true)
	ui.show_unlocks([["pattern", 1], ["flag", 2]], 2, "menu")
	await wait_process_frames(1)
	var first := _words(ui, "unlocked")
	assert_has(first, "%s: %s" % [_texts.pattern, _texts.patterns[1]])
	assert_eq(ui.current, "unlocked")
	ui.next_unlock()
	await wait_process_frames(1)
	assert_has(_words(ui, "unlocked"), "%s: %s" % [_texts.flag, _texts.flags[2]], "the second card follows the first")
	assert_eq(ui.current, "unlocked")
	ui.next_unlock()
	assert_eq(ui.current, "menu", "after the last card the player is back where the result was")


func test_a_card_freed_while_its_fit_is_pending_leaves_no_error() -> void:
	var ui := _ui()
	ui.show_table([_row("Paco", 900)], [], false)
	ui.screens["table"].free()
	ui.screens.erase("table")
	await wait_process_frames(2)
	ui.show_table([_row("Iker", 950)], [], false)
	await wait_process_frames(2)
	assert_has(_words(ui, "table"), "Iker")
