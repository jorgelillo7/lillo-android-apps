extends GutTest
## The Big Match played with the racket: the strokes, the points, and the scene at the court.

var SAVE := "user://test-padel-settings-%d.cfg" % OS.get_process_id()

var game: Node


func before_each() -> void:
	LilloSettings.redirect = SAVE
	LilloSettings.wipe(SAVE)
	game = load("res://main.tscn").instantiate()
	game.texts = LillomonTexts.for_language("es")
	add_child_autofree(game)
	await get_tree().process_frame
	game.screens.close()
	game.save.party = [LillomonMonster.new("murallon", 60)]
	game.save.flags = {"rival": true, "partido": true, "beat_partidazo": true, "javi_day": 400}
	game.today = 400
	game.save.map = "alcala"
	game.save.at = Vector2i(28, 21)
	game._enter_world()


func after_each() -> void:
	LilloSettings.wipe(SAVE)
	LilloSettings.redirect = ""


func test_a_stroke_on_the_bounce_wins_the_point_and_one_far_off_loses_it() -> void:
	assert_eq(LillomonPadel.stroke(0.0), "clean")
	assert_eq(LillomonPadel.stroke(-0.2), "good")
	assert_eq(LillomonPadel.stroke(0.2), "good")
	assert_eq(LillomonPadel.stroke(0.4), "miss")
	var it := LillomonPadel.new()
	var slow := it.flight()
	assert_eq(it.play("good"), "", "given back: the rally goes on")
	assert_lt(it.flight(), slow, "and the next ball comes quicker")
	assert_eq(it.play("good"), "")
	assert_eq(it.play("good"), "mine", "the third has no answer")
	assert_eq(it.flight(), slow, "a new rally starts slow")
	assert_eq(it.play("clean"), "mine")
	assert_eq(it.play("miss"), "theirs")
	assert_false(it.over())
	assert_eq(it.play("clean"), "mine")
	assert_true(it.over() and it.won())


func test_the_longest_match_is_under_a_minute() -> void:
	var it := LillomonPadel.new()
	var seconds := 0.0
	while not it.over():
		seconds += LillomonPadelView.SERVE
		var point := ""
		while point == "":
			seconds += it.flight() * (1.0 + LillomonPadelView.BACK) + LillomonPadel.GOOD
			var last := it.strokes == LillomonPadel.RALLY - 1
			point = it.play("miss" if last and it.theirs < it.mine else "good")
		seconds += LillomonPadelView.END_SHOWN
	assert_eq(it.mine + it.theirs, LillomonPadel.POINTS * 2 - 1)
	assert_lt(seconds, 60.0)


## Runs the match on, a frame of a sixtieth at a time, pressing the action button `off` seconds from
## each bounce; never, with INF.
func _play_out(off: float) -> void:
	var view: LillomonPadelView = game.padel
	view.set_process(false)
	for i in 6000:
		if not view.visible or view._phase == "":
			break
		if view._phase == "coming" and view._clock >= view._long + off:
			game._action()
		view._process(1.0 / 60.0)
	view.set_process(true)
	assert_eq(view._phase, "", "it comes to its end")


func _asked_for_a_set() -> void:
	game._javi(LillomonMaps.npc("alcala", "javi"))
	for i in 600:
		await get_tree().process_frame
		if game.padel.visible:
			return
		if game.dialog.asking and game.dialog._index == game.dialog._lines.size() - 1:
			game.dialog.answer(0)
		elif game.dialog.visible:
			game.dialog.advance()
	fail_test("no match")


func _said() -> Array:
	for i in 60:
		await get_tree().process_frame
		if game.dialog.visible:
			break
	return game.dialog._lines


func test_a_set_is_won_lost_or_skipped_and_nothing_is_won_or_lost_with_it() -> void:
	for how: Array in [[0.0, "padel_won"], [INF, "padel_lost"], ["skip", "padel_skipped"], ["back", "padel_skipped"]]:
		var before: Dictionary = game.save.to_dict()
		await _asked_for_a_set()
		assert_true(game.world.locked and not game.pad.visible, "the court has the screen")
		if how[0] is String:
			if how[0] == "skip":
				game.padel._skip.pressed.emit()
			else:
				game._backed_at = -1000
				game._back("button")
		else:
			_play_out(how[0])
		var said: Array = await _said()
		assert_eq(said, game.texts.lines(how[1]), "%s: what Javi says of it" % [how[0]])
		assert_false(game.padel.visible)
		game.dialog.advance()
		for i in 60:
			await get_tree().process_frame
			game.dialog.advance()
		assert_true(game.pad.visible and not game.world.locked, "and the map is walked again")
		var after: Dictionary = game.save.to_dict()
		for key: String in ["money", "bag", "flags", "party", "stamps"]:
			assert_eq_deep(after[key], before[key])


func test_a_press_while_the_ball_is_far_is_no_stroke_and_a_touch_is_one() -> void:
	await _asked_for_a_set()
	var view: LillomonPadelView = game.padel
	view.set_process(false)
	while view._phase != "coming":
		view._process(1.0 / 60.0)
	view.swing()
	assert_eq(view.set_of.theirs, 0, "too soon: nothing happens")
	while view._clock < view._long:
		view._process(1.0 / 60.0)
	var touch := InputEventScreenTouch.new()
	touch.pressed = true
	view._gui_input(touch)
	assert_eq(view.set_of.mine, 1, "a touch on the bounce wins the point")
	view.skip()


func test_the_court_and_its_words_fit_every_screen_without_meeting() -> void:
	for language: String in ["es", "en"]:
		for size: Vector2i in [Vector2i(720, 1560), Vector2i(720, 1280), Vector2i(1560, 720), Vector2i(1280, 720), Vector2i(960, 720)]:
			var port := SubViewport.new()
			port.size = size
			add_child_autofree(port)
			var view := LillomonPadelView.new()
			view.texts = LillomonTexts.for_language(language)
			port.add_child(view)
			await get_tree().process_frame
			view.start("chica", "emma", ["javi", "luisin"])
			await wait_process_frames(2)
			var on := view.court().grow(14)
			var screen := Rect2(Vector2.ZERO, size)
			assert_true(screen.encloses(on), "%s: the court is whole" % size)
			for what: Control in [view._help, view._score, view._skip]:
				var rect := Rect2(what.position, what.size)
				assert_true(screen.encloses(rect), "%s %s: %s on screen (%s)" % [language, size, what.get("text"), rect])
				if what is Label:
					assert_lte(float(what.get_line_count() * what.get_line_height()), rect.size.y, "%s %s: %s is whole" % [language, size, what.text])
				assert_false(rect.intersects(view.court()), "%s %s: %s off the court" % [language, size, what.get("text")])
			assert_false(Rect2(view._help.position, view._help.size).intersects(Rect2(view._score.position, view._score.size)))
