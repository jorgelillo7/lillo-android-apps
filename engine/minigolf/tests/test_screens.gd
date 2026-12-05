extends GutTest
## What the result and table cards offer: today's round to a player with friends on the table,
## Reply after a won or tied challenge, and the note instead of medals on a day that earns none.

var _texts := MinigolfTexts.for_language("en")


func _ui() -> MinigolfUi:
	var audio := LilloAudio.new({})
	autofree(audio)
	var port := SubViewport.new()
	port.size = Vector2i(720, 1560)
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
