extends GutTest
## What a fight's buttons and boxes say before anything is pressed.

var SAVE := "user://test-fight-face-settings-%d.cfg" % OS.get_process_id()
const PHONE := Vector2i(720, 1560)
const SIDEWAYS := Vector2i(1280, 720)

var game: Node
var screen: SubViewport


func before_each() -> void:
	LilloSettings.redirect = SAVE
	LilloSettings.wipe(SAVE)
	game = load("res://main.tscn").instantiate()
	game.texts = LillomonTexts.for_language("es")
	add_child_autofree(game)
	game.battle_view.pause = 0.01
	screen = SubViewport.new()
	add_child_autofree(screen)
	game.reparent(screen)
	await get_tree().process_frame


func after_each() -> void:
	LilloSettings.wipe(SAVE)
	LilloSettings.redirect = ""


## A fight on a screen of `shape`, its view laid out.
func _fight(shape: Vector2i, party: Array[LillomonMonster], foes: Array, wild := true, known := true) -> LillomonBattleView:
	screen.size = shape
	game.save.party = party
	var view: LillomonBattleView = game.battle_view
	view.texts = game.texts
	view.trainer = "" if wild else "rival"
	view.known = {}
	if known:
		for foe: LillomonMonster in foes:
			view.known[foe.species] = true
	view.start(LillomonBattle.new(game.save.party, foes, wild, 0, game.save.bag), "")
	for frame in 4:
		await get_tree().process_frame
	return view


func _buttons(view: LillomonBattleView) -> Array:
	return view._menu.find_children("*", "Button", true, false).filter(func(b: Button) -> bool: return not b.is_queued_for_deletion())


func _technique_button(view: LillomonBattleView, technique: String) -> Button:
	var mine := view.battle.mine
	var called := LillomonTechniques.label(technique, maxi(0, LillomonBattle.best_rank(mine, technique, view._rank_cap)), game.texts.language)
	return _buttons(view).filter(func(b: Button) -> bool: return b.text == called).front()


## A species of one element that a hit of `element` reads as strong against.
func _weak_to(element: String) -> String:
	for species: String in LillomonBestiary.SPECIES:
		var foe := LillomonMonster.new(species, 10)
		if LillomonElements.reads(LillomonElements.against(element, foe.elements())) > 0:
			return species
	return ""


func _chispin(level: int) -> LillomonMonster:
	var mine := LillomonMonster.new("chispin", level)
	mine.choose(["calambre", "brio", "picotazo"])
	return mine


func test_a_technique_s_button_says_its_element_its_power_and_what_it_does() -> void:
	var mine := _chispin(12)
	for shape: Vector2i in [PHONE, SIDEWAYS]:
		var view := await _fight(shape, [mine], [LillomonMonster.new("liebarro", 10)])
		for technique: String in mine.techniques():
			var brief: Label = _technique_button(view, technique).find_child("Brief", true, false)
			assert_not_null(brief, "%s has its line on %s" % [technique, shape])
			var top := LillomonBattle.best_rank(mine, technique, view._rank_cap)
			var whole := LillomonWidgets.technique_brief(technique, top, game.texts, true)
			if LillomonTechniques.hits(technique):
				# A card half as wide as its block says the element and the figure, without the word for it.
				whole = "%s · %d" % [game.texts.t("element_" + LillomonTechniques.element(technique)), LillomonTechniques.power(technique, top)]
			assert_eq(brief.text, whole)
		var hit: String = _technique_button(view, "calambre").find_child("Brief", true, false).text
		assert_string_contains(hit, game.texts.t("element_rayo"), "the element as a word, not only a colour")
		assert_string_contains(hit, str(LillomonTechniques.power("calambre", mine.rank())), "the power at the strength chosen")
		view._rank_cap = 0
		view._fill_menu()
		await get_tree().process_frame
		assert_string_contains(_technique_button(view, "calambre").find_child("Brief", true, false).text, str(LillomonTechniques.power("calambre", 0)), "a lower strength, its own power")
		view._rank_cap = 2
		assert_eq(LillomonWidgets.technique_brief("brio", 0, game.texts), game.texts.t("brief_up_2") % game.texts.t("stat_low_attack"))
	game.battle_view.visible = false


func test_every_technique_s_line_fits_its_button_in_both_languages() -> void:
	var size := roundi(LillomonBattleView.BRIEF_FONT * LillomonFonts.SCALE)
	for language in ["es", "en"]:
		var texts := LillomonTexts.for_language(language)
		for id: String in LillomonTechniques.FAMILIES:
			for r in LillomonTechniques.RANK_LEVELS.size():
				for short: bool in [false, true]:
					var said := LillomonWidgets.technique_brief(id, r, texts, short)
					assert_ne(said, "", "%s says something" % id)
					var room: float = LillomonBattleView.BRIEF_ROOM_WIDE if short else LillomonBattleView.BRIEF_ROOM
					assert_lte(LillomonFonts.body().get_string_size(said, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x, room, "%s (%s)" % [said, language])
		var no_breath := texts.t("no_breath")
		assert_lte(LillomonFonts.body().get_string_size(no_breath, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x, LillomonBattleView.BRIEF_ROOM_WIDE, no_breath)


func test_a_technique_that_cannot_be_paid_says_so_on_its_button() -> void:
	var mine := _chispin(12)
	mine.aliento = 0
	var view := await _fight(PHONE, [mine], [LillomonMonster.new("liebarro", 10)])
	for technique: String in mine.techniques():
		var button := _technique_button(view, technique)
		assert_true(button.disabled)
		assert_eq((button.find_child("Brief", true, false) as Label).text, game.texts.t("no_breath"))
	var rest: Button = _buttons(view).filter(func(b: Button) -> bool: return b.text == game.texts.t("rest")).front()
	assert_true(rest.has_meta(LillomonKeys.LEAD), "a controller starts on Rest when nothing else can be done")
	assert_not_null(rest.find_child("Breath", true, false), "Rest wears the mark of what it gives back")
	mine.aliento = mine.max_aliento()
	view._fill_menu()
	await get_tree().process_frame
	rest = _buttons(view).filter(func(b: Button) -> bool: return b.text == game.texts.t("rest")).front()
	assert_false(rest.has_meta(LillomonKeys.LEAD), "with breath, the techniques lead")
	view.visible = false


func test_a_hit_s_edge_is_told_with_a_word_and_an_unmet_foe_keeps_it_hidden() -> void:
	var mine := _chispin(12)
	var foe := _weak_to("rayo")
	assert_ne(foe, "")
	var view := await _fight(PHONE, [mine], [LillomonMonster.new(foe, 10)], true, true)
	var edge: Control = _technique_button(view, "calambre").find_child("Edge", true, false)
	assert_not_null(edge)
	var said: Array = edge.find_children("*", "Label", true, false).map(func(l: Label) -> String: return l.text)
	assert_has(said, game.texts.t("edge_strong"), "strong is a word beside its arrow")
	assert_gt(edge.find_children("*", "Polygon2D", true, false).size(), 0)
	assert_null(_technique_button(view, "brio").find_child("Edge", true, false), "nothing to tell of a technique that does not hit")
	view = await _fight(PHONE, [mine], [LillomonMonster.new(foe, 10)], true, false)
	edge = _technique_button(view, "calambre").find_child("Edge", true, false)
	said = edge.find_children("*", "Label", true, false).map(func(l: Label) -> String: return l.text)
	assert_eq(said, ["?"], "an unmet species gives nothing away")
	assert_eq(edge.find_children("*", "Polygon2D", true, false).size(), 0)
	view.visible = false


func test_the_strengths_are_a_finger_tall_upright_and_the_chosen_one_is_filled() -> void:
	var view := await _fight(PHONE, [_chispin(30)], [LillomonMonster.new("liebarro", 10)])
	var picks: Array = _buttons(view).filter(func(b: Button) -> bool: return b.text in ["1", "2", "3"])
	assert_eq(picks.size(), 3)
	for pick: Button in picks:
		assert_gte(pick.custom_minimum_size.y, float(view.ROW), "strength %s is a whole finger tall" % pick.text)
		var style := pick.get_theme_stylebox("normal") as StyleBoxFlat
		assert_eq(style.bg_color == LillomonPalette.XP, pick.has_meta(view.PICKED), "only the chosen one is gold")
	view.visible = false


func test_the_boxes_count_both_teams_and_number_only_the_player_s_own_bars() -> void:
	var fallen := LillomonMonster.new("cangrillo", 12)
	fallen.hp = 0
	var mine := _chispin(12)
	mine.hp -= 5
	var party: Array[LillomonMonster] = [mine, fallen, LillomonMonster.new("liebarro", 12)]
	for shape: Vector2i in [PHONE, SIDEWAYS]:
		var view := await _fight(shape, party, [LillomonMonster.new("liebarro", 10), LillomonMonster.new("ciguin", 10)], false)
		var said: Array = view._sides.mine.box.find_children("*", "Label", true, false).map(func(l: Label) -> String: return l.text)
		assert_has(said, "%d/%d" % [mine.hp, mine.max_hp()], "the player's health in numbers on %s" % shape)
		assert_has(said, "%d/%d" % [mine.aliento, mine.max_aliento()], "and its breath")
		for words: String in view._sides.foe.box.find_children("*", "Label", true, false).map(func(l: Label) -> String: return l.text):
			assert_false(words.contains("/"), "the foe's bars keep their numbers to themselves: %s" % words)
		for who: String in ["mine", "foe"]:
			assert_not_null(view._sides[who].box.find_child("Health", true, false), who + ": the health bar has its mark")
			assert_not_null(view._sides[who].box.find_child("Breath", true, false), who + ": and the breath bar its own")
		var squares: Array = view._party_count.get_children().filter(func(c: Node) -> bool: return not c.is_queued_for_deletion())
		assert_true(view._party_count.is_visible_in_tree())
		assert_eq(squares.size(), 3, "one square for each of the player's")
		assert_eq(squares.filter(func(s: Control) -> bool: return s.has_meta(view.FALLEN)).size(), 1, "the fallen one is hollow")
		assert_eq(view._team_count.get_child_count(), 2)
		assert_true(view._team_count.is_visible_in_tree())
		view._drain("mine", 3.0)
		await get_tree().create_timer(0.8).timeout
		said = view._sides.mine.box.find_children("*", "Label", true, false).map(func(l: Label) -> String: return l.text)
		assert_has(said, "3/%d" % mine.max_hp(), "the number follows the bar down")
	var alone := await _fight(PHONE, [_chispin(12)], [LillomonMonster.new("liebarro", 10)])
	assert_false(alone._party_count.is_visible_in_tree(), "one creature alone is not counted")
	assert_false(alone._team_count.is_visible_in_tree())
	alone.visible = false


func test_a_called_move_stands_on_a_line_of_its_own_upright() -> void:
	var foes := [LillomonMonster.new("latacol", 30), LillomonMonster.new("ciguin", 30)]
	screen.size = PHONE
	game.save.party = [_chispin(30)]
	var battle := LillomonBattle.new(game.save.party, foes, false, 4, game.save.bag)
	battle.set_up("normal", true, 3)
	battle.foe.state = "empapado"
	battle.foe.state_turns = 3
	var view: LillomonBattleView = game.battle_view
	view.texts = game.texts
	view.trainer = "lider"
	view.start(battle, "")
	for frame in 5:
		await get_tree().process_frame
	var chips: Control = view._sides.foe.chips
	var called: Label = chips.find_child("Called", false, false)
	assert_not_null(called)
	assert_string_contains(called.text, view.called_label())
	for chip: Control in chips.get_children():
		if chip != called and not chip.is_queued_for_deletion():
			assert_false(absf(chip.global_position.y - called.global_position.y) < called.size.y / 2.0, "no other chip shares the call's line")
	assert_true(view._sides.foe.box.get_global_rect().grow(1.0).encloses(called.get_global_rect()), "and it is whole inside the box")
	view.visible = false


func test_a_strong_hit_s_number_carries_a_mark_and_a_plain_one_none() -> void:
	var board := Control.new()
	add_child_autofree(board)
	LillomonEffects.number(board, Vector2.ZERO, "-12", Color.WHITE, 1)
	LillomonEffects.number(board, Vector2.ZERO, "-12", Color.WHITE, -1)
	LillomonEffects.number(board, Vector2.ZERO, "-12", Color.WHITE)
	var marks: Array = board.get_children().map(func(n: Node) -> int: return n.find_children("*", "Polygon2D", true, false).size())
	assert_gt(marks[0], 0, "strong: an arrow up")
	assert_gt(marks[1], 0, "weak: an arrow down")
	assert_eq(marks[2], 0)


func test_the_fight_s_buttons_fit_a_phone_upright_and_sideways_in_both_languages() -> void:
	for language in ["es", "en"]:
		game.texts.language = language
		for shape: Vector2i in [PHONE, Vector2i(720, 1280), SIDEWAYS, Vector2i(1560, 720), Vector2i(1024, 720), Vector2i(827, 720)]:
			var party: Array[LillomonMonster] = [LillomonMonster.new("murallon", 40), LillomonMonster.new("ciguin", 5)]
			var view := await _fight(shape, party, [LillomonMonster.new("chivasco", 40)])
			var whole := Rect2(Vector2.ZERO, Vector2(shape)).grow(1.0)
			var seen: Array[Rect2] = []
			for button: Button in _buttons(view):
				var rect := button.get_global_rect()
				assert_true(whole.encloses(rect), "%s at %s: %s is on screen" % [language, shape, button.text])
				for other in seen:
					assert_false(rect.grow(-1.0).intersects(other), "%s at %s: %s lies on another" % [language, shape, button.text])
				seen.append(rect)
				for part: Control in button.find_children("*", "Control", true, false):
					if part.is_visible_in_tree() and (part.name in ["Brief", "Edge", "Cost"]):
						assert_true(rect.grow(1.0).encloses(part.get_global_rect()), "%s at %s: %s of %s stays on its button" % [language, shape, part.name, button.text])
					assert_ne(part.mouse_filter, Control.MOUSE_FILTER_STOP, "%s at %s: %s of %s lets a press through" % [language, shape, part.name, button.text])
				var edge: Control = button.find_child("Edge", true, false)
				var cost: Control = button.find_child("Cost", true, false)
				var breath: Control = button.get_node_or_null("Breath")
				if breath != null:
					assert_false(_name_at(button).intersects(breath.get_global_rect()), "%s at %s: %s keeps clear of its mark" % [language, shape, button.text])
				if edge != null and not view._tight():
					assert_gte(rect.end.x - edge.get_global_rect().end.x, 12.0, "%s at %s: the mark of %s keeps off the button's lip" % [language, shape, button.text])
				if cost != null:
					var style := button.get_theme_stylebox("normal")
					if not button.disabled:
						var off := button.get_theme_stylebox("disabled")
						assert_eq([off.content_margin_left, off.content_margin_right, off.content_margin_bottom],
							[style.content_margin_left, style.content_margin_right, style.content_margin_bottom],
							"%s at %s: %s keeps its lines where they are while a turn is told" % [language, shape, button.text])
					var face := button.get_theme_font("font")
					var written := face.get_string_size(button.text, HORIZONTAL_ALIGNMENT_LEFT, -1, button.get_theme_font_size("font_size"))
					var room := Rect2(rect.position + Vector2(style.content_margin_left, style.content_margin_top),
						rect.size - Vector2(style.content_margin_left + style.content_margin_right, style.content_margin_top + style.content_margin_bottom))
					var name_at := Rect2(room.get_center() - written / 2.0, written).grow_individual(0.0, -written.y * 0.2, 0.0, -written.y * 0.2)
					assert_false(name_at.intersects(cost.get_global_rect()), "%s at %s: %s keeps clear of its cost" % [language, shape, button.text])
					if edge != null:
						assert_false(name_at.intersects(edge.get_global_rect()), "%s at %s: %s keeps clear of its mark" % [language, shape, button.text])
						assert_false(edge.get_global_rect().intersects(cost.get_global_rect().grow(-2.0)), "%s at %s: the mark of %s keeps clear of its cost" % [language, shape, button.text])
			for who: String in ["mine", "foe"]:
				assert_lte(view._sides[who].box.get_global_rect().end.y, view._message.global_position.y, "%s at %s: %s box over the words" % [language, shape, who])
	game.battle_view.visible = false


func test_a_one_line_button_keeps_its_mark_clear_of_the_spark() -> void:
	for shape: Vector2i in [Vector2i(1024, 720), Vector2i(827, 720)]:
		for met in [true, false]:
			var party: Array[LillomonMonster] = [LillomonMonster.new("cangrillo", 27)]
			var view := await _fight(shape, party, [LillomonMonster.new("sedalia", 23)], true, met)
			view.battle.foe.state = "enredado"
			view._fill_menu()
			await get_tree().process_frame
			await get_tree().process_frame
			var sparks := 0
			for button: Button in _buttons(view):
				var spark: Control = button.find_child("Spark", true, false)
				var edge: Control = button.find_child("Edge", true, false)
				if spark == null or edge == null:
					continue
				sparks += 1
				assert_false(edge.get_global_rect().intersects(spark.get_global_rect()), "%s, met %s: the mark of %s keeps clear of its spark" % [shape, met, button.text])
				assert_false(_name_at(button).intersects(edge.get_global_rect()), "%s, met %s: %s keeps clear of its mark" % [shape, met, button.text])
			assert_gt(sparks, 0, "%s, met %s: a technique that sets the state off has a spark and a mark" % [shape, met])
	game.battle_view.visible = false


## Where `button`'s word is drawn, less the empty top and bottom of its line.
func _name_at(button: Button) -> Rect2:
	var rect := button.get_global_rect()
	var style := button.get_theme_stylebox("normal")
	var written := button.get_theme_font("font").get_string_size(button.text, HORIZONTAL_ALIGNMENT_LEFT, -1, button.get_theme_font_size("font_size"))
	var room := Rect2(rect.position + Vector2(style.content_margin_left, style.content_margin_top),
		rect.size - Vector2(style.content_margin_left + style.content_margin_right, style.content_margin_top + style.content_margin_bottom))
	return Rect2(room.get_center() - written / 2.0, written).grow_individual(0.0, -written.y * 0.2, 0.0, -written.y * 0.2)


const UPRIGHT := [Vector2i(720, 1560), Vector2i(720, 1280), Vector2i(720, 1152)]
const ON_ITS_SIDE := [Vector2i(1600, 720), Vector2i(1280, 720), Vector2i(800, 720), Vector2i(720, 648)]


## A trainer's fight with every chip up on both sides, laid out and fitted.
func _crowded(shape: Vector2i, mine: String, foe: String, chips := true) -> LillomonBattleView:
	var own := LillomonMonster.new(mine, 30)
	var theirs := LillomonMonster.new(foe, 30)
	for m: LillomonMonster in ([own, theirs] if chips else []):
		m.state = "deslumbrado"
		m.state_turns = 3
		m.stages = {"attack": 6, "defence": -6, "speed": 6}
	var view := await _fight(shape, [own, LillomonMonster.new("ciguin", 5)], [theirs, LillomonMonster.new("ciguin", 5)], false)
	await get_tree().create_timer(0.6).timeout
	return view


func test_upright_each_plate_stands_beside_its_creature_and_covers_neither() -> void:
	for language in ["es", "en"]:
		game.texts.language = language
		for shape: Vector2i in UPRIGHT:
			for pair: Array in [["cangrillo", "sedalia"], ["murallon", "cangrillo"], ["hornazo", "murallon"], ["travesierpe", "cangrillo"], ["mayriton", "travesierpe"], ["cangrillo", "sietelomas"]]:
				var view := await _crowded(shape, pair[0], pair[1])
				var said := "%s at %s, %s against %s" % [language, shape, pair[0], pair[1]]
				var whole := Rect2(Vector2.ZERO, Vector2(shape)).grow(1.0)
				var mine: Rect2 = view._sides.mine.box.get_global_rect()
				var foe: Rect2 = view._sides.foe.box.get_global_rect()
				assert_lt(foe.get_center().x, shape.x / 2.0, said + ": the foe's plate is at the left, beside the foe")
				assert_gt(mine.get_center().x, shape.x / 2.0, said + ": the player's plate is at the right, beside their creature")
				assert_gt(mine.position.y, foe.position.y, said + ": the player's plate is the lower one")
				assert_true(whole.encloses(mine) and whole.encloses(foe), said + ": both plates are whole")
				assert_lte(mine.end.y, view._message.global_position.y, said + ": the player's plate is over the words")
				for who: String in ["mine", "foe"]:
					var body: Rect2 = view._body(who)
					assert_true(whole.encloses(body), said + ": the %s creature is whole, at %s" % [who, body])
					assert_false(body.grow(-6.0).intersects(mine), said + ": the player's plate covers no part of the %s creature" % who)
					assert_false(body.grow(-6.0).intersects(foe), said + ": the foe's plate covers no part of the %s creature" % who)
				assert_lte(view._body("mine").end.x, view._body("foe").position.x + LillomonBattleView.OVERLAP + 1.0, said + ": the near one does not stand over the far")
				var figure: Control = view._sides.foe.spot.get_node("Trainer")
				var head := Rect2(figure.global_position, Vector2(figure.size.x, figure.size.y * 0.4))
				assert_false(head.intersects(mine) or head.intersects(foe), said + ": no plate covers the trainer's face")
	game.battle_view.visible = false


func test_sideways_every_creature_stands_whole_under_its_own_plate() -> void:
	for shape: Vector2i in ON_ITS_SIDE:
		for pair: Array in [["cangrillo", "sedalia"], ["murallon", "cangrillo"], ["hornazo", "murallon"], ["cangrillo", "travesierpe"]]:
			# A folded screen has no room under a plate with every chip up, nor under any for a picture of the larger grid.
			if shape.y < 720 and pair[1] == "travesierpe":
				continue
			var view := await _crowded(shape, pair[0], pair[1], shape.y >= 720)
			if shape.y >= 720:
				# A chip that comes up later makes the plate taller, and the creature under it gives way.
				view.battle.foe.state = "quemado"
				view.battle.foe.stages = {"attack": -6, "defence": 6, "speed": -6}
				view._refresh("foe")
				view.battle.foe.state = "deslumbrado"
				await get_tree().create_timer(0.2).timeout
			var said := "%s, %s against %s" % [shape, pair[0], pair[1]]
			var whole := Rect2(Vector2.ZERO, Vector2(shape)).grow(1.0)
			assert_lte(view._body("mine").end.x, view._body("foe").position.x + LillomonBattleView.OVERLAP + 1.0, said + ": neither stands over the other")
			for who: String in ["mine", "foe"]:
				var body: Rect2 = view._body(who)
				assert_true(whole.encloses(body), said + ": the %s creature is whole, at %s" % [who, body])
				assert_false(body.grow(-1.0).intersects(view._sides[who].box.get_global_rect()), said + ": the %s creature is clear of its plate" % who)
	game.battle_view.visible = false


func test_sideways_the_scene_takes_the_whole_screen_and_the_plates_stand_beside() -> void:
	for language in ["es", "en"]:
		game.texts.language = language
		for shape: Vector2i in [Vector2i(1280, 720), Vector2i(1600, 720)]:
			for pair: Array in [["cangrillo", "sedalia"], ["murallon", "cangrillo"], ["mayriton", "travesierpe"], ["cangrillo", "sietelomas"]]:
				var view := await _crowded(shape, pair[0], pair[1])
				var said := "%s at %s, %s against %s" % [language, shape, pair[0], pair[1]]
				var whole := Rect2(Vector2.ZERO, Vector2(shape)).grow(1.0)
				assert_lt(view._backdrop.base, 0.0, said + ": the scene reaches the foot of the screen")
				var mine: Rect2 = view._sides.mine.box.get_global_rect()
				var foe: Rect2 = view._sides.foe.box.get_global_rect()
				var near: Rect2 = view._body("mine")
				var far: Rect2 = view._body("foe")
				assert_gt(near.end.y, far.end.y + 100.0, said + ": the near one stands lower than the far")
				assert_lt(near.get_center().x, shape.x / 2.0, said + ": the near one is at the left")
				assert_gt(far.get_center().x, shape.x / 2.0, said + ": the far one is at the right")
				assert_gte(mine.position.x, near.end.x - 1.0, said + ": the player's plate is at the right of their creature")
				assert_lte(foe.end.x, far.position.x + 1.0, said + ": the foe's plate is at the left of the foe")
				assert_lte(near.end.y, view._message.global_position.y, said + ": the near one's feet are over the words")
				assert_lte(far.end.y, view._menu.global_position.y, said + ": the far one's feet are over the choices")
				for plate: Rect2 in [mine, foe]:
					assert_true(whole.encloses(plate), said + ": a plate is whole")
					assert_false(plate.intersects(near.grow(-1.0)) or plate.intersects(far.grow(-1.0)), said + ": a plate covers no creature")
					assert_false(plate.intersects(view._menu.get_global_rect()), said + ": a plate keeps off the choices")
				assert_true(whole.encloses(near) and whole.encloses(far), said + ": both creatures are whole")
				for b: Button in _buttons(view):
					assert_true(whole.encloses(b.get_global_rect()), said + ": %s is whole on the screen" % b.text)
				assert_true(whole.encloses(view._message.get_parent().get_parent().get_global_rect()), said + ": the words are whole")
				var figure: Control = view._sides.foe.spot.get_node("Trainer")
				var head := Rect2(figure.global_position, Vector2(figure.size.x, figure.size.y * 0.4))
				assert_true(whole.encloses(head), said + ": the trainer's face is on the screen, at %s" % head)
				assert_false(head.intersects(mine) or head.intersects(foe), said + ": no plate covers the trainer's face")
	game.texts.language = "es"
	game.battle_view.visible = false


## The fight's margins with a cutout of `inset` on every side, as a phone with a notch gives them.
func _inset(view: LillomonBattleView, inset: int, sides := ["left", "top", "right", "bottom"]) -> MarginContainer:
	var margin: MarginContainer = view._column.get_parent()
	for side: String in sides:
		margin.add_theme_constant_override("margin_" + side, margin.get_theme_constant("margin_" + side) + inset)
	return margin


func test_sideways_the_choices_keep_their_width_and_their_margin_whatever_they_hold() -> void:
	for language in ["es", "en"]:
		game.texts.language = language
		for shape: Vector2i in [Vector2i(1280, 720), Vector2i(1600, 720)]:
			# A sideways phone has its cutouts at the ends; a 16:9 handheld has none.
			for inset: int in ([0, 48] if shape.x > 1500 else [0]):
				var said := "%s at %s, cutout %d" % [language, shape, inset]
				var few := await _fight(shape, [LillomonMonster.new("ciguin", 3)], [LillomonMonster.new("liebarro", 10)], false)
				var margin := _inset(few, inset, ["left", "right"])
				await get_tree().create_timer(0.3).timeout
				var plain: Rect2 = few._menu.get_global_rect()
				var view := await _fight(shape, [_chispin(30), LillomonMonster.new("ciguin", 5)] as Array[LillomonMonster], [LillomonMonster.new("liebarro", 10)])
				margin = _inset(view, inset, ["left", "right"])
				await get_tree().create_timer(0.3).timeout
				var edge: float = shape.x - margin.get_theme_constant("margin_right")
				var foot: float = shape.y - margin.get_theme_constant("margin_bottom")
				var all: Array = _buttons(view)
				assert_gte(all.size(), 10, said + ": three strengths, three techniques, Rest and the four signs")
				var block: Rect2 = view._menu.get_global_rect()
				assert_almost_eq(block.end.x, edge, 1.0, said + ": the block ends at the margin")
				assert_almost_eq(block.size.x, plain.size.x, 1.0, said + ": the block is as wide with every sign as with few")
				for b: Button in all:
					var at := b.get_global_rect()
					assert_lte(at.end.x, edge + 1.0, said + ": %s keeps the right margin" % b.text)
					assert_lte(at.end.y, foot + 1.0, said + ": %s keeps the bottom margin" % b.text)
					assert_gte(at.position.y, float(margin.get_theme_constant("margin_top")) - 1.0, said + ": %s keeps the top margin" % b.text)
	game.texts.language = "es"
	game.battle_view.visible = false


func test_upright_every_choice_keeps_the_bottom_margin_on_every_screen() -> void:
	for shape: Vector2i in [Vector2i(720, 1616), PHONE, Vector2i(720, 1440), Vector2i(720, 1280)]:
		for inset: int in [0, 48]:
			var view := await _fight(shape, [_chispin(30), LillomonMonster.new("ciguin", 5)] as Array[LillomonMonster], [LillomonMonster.new("liebarro", 10)])
			var margin := _inset(view, inset)
			await get_tree().create_timer(0.4).timeout
			var foot: float = shape.y - margin.get_theme_constant("margin_bottom")
			for b: Button in _buttons(view):
				assert_lte(b.get_global_rect().end.y, foot + 1.0, "%s at %s, cutout %d: keeps the bottom margin" % [b.text, shape, inset])
			for who: String in ["mine", "foe"]:
				assert_gte(view._sides[who].box.global_position.y, float(margin.get_theme_constant("margin_top")) - 1.0, "%s's plate at %s, cutout %d: under the top margin" % [who, shape, inset])
	game.battle_view.visible = false


func test_upright_the_two_face_each_other_with_little_bare_ground_between() -> void:
	for shape: Vector2i in [Vector2i(720, 1616), PHONE, Vector2i(720, 1280)]:
		for wild: bool in [true, false]:
			for pair: Array in [["cangrillo", "liebarro"], ["cangrillo", "murallon"], ["mayriton", "cangrillo"], ["mayriton", "travesierpe"]]:
				var view := await _fight(shape, [LillomonMonster.new(pair[0], 30)], [LillomonMonster.new(pair[1], 30)], wild)
				await get_tree().create_timer(0.6).timeout
				var said := "%s against %s at %s, %s" % [pair[0], pair[1], shape, "wild" if wild else "trainer"]
				var scene: float = view._message.global_position.y
				var near: Rect2 = view._body("mine")
				var far: Rect2 = view._body("foe")
				assert_lt(near.position.y - far.end.y, scene * 0.2, said + ": the bare ground between them is under a fifth of the scene")
				assert_gt(near.end.y, scene * 0.82, said + ": the near one stands at the foot of the scene")
				assert_gte(far.position.y, -1.0, said + ": the far one is whole")
				assert_gte(view._sides.foe.box.global_position.y, 0.0, said + ": its plate is whole")
				assert_between(far.end.y / scene, 0.42, 0.6, said + ": the far one's feet are about the middle of the scene")
	game.battle_view.visible = false


func test_the_words_of_a_fight_fit_a_strip_that_keeps_its_height() -> void:
	for language in ["es", "en"]:
		game.texts.language = language
		for shape: Vector2i in [Vector2i(1280, 720), Vector2i(1600, 720), PHONE, Vector2i(720, 1280)]:
			var view := await _crowded(shape, "cangrillo", "sedalia")
			var tall: float = view._message.size.y
			var near: Vector2 = view._body("mine").position
			for tip: String in ["tip_breath", "tip_rest", "tip_arrow", "tip_rank", "tip_hour", "tip_reaction", "tip_called"]:
				view._message.text = game.texts.t(tip)
				await get_tree().process_frame
				await get_tree().process_frame
				# Upright the longest tip of all runs to a fourth line, and only then the strip grows.
				var most := 3 if shape.x > shape.y else 4
				assert_lte(view._message.get_line_count(), most, "%s at %s: %s is %d lines at most" % [language, shape, tip, most])
				if view._message.get_line_count() <= 3:
					assert_almost_eq(view._message.size.y, tall, 0.5, "%s at %s: the strip is as tall with %s" % [language, shape, tip])
			view._message.text = "."
			await get_tree().process_frame
			await get_tree().process_frame
			assert_almost_eq(view._message.size.y, tall, 0.5, "%s at %s: and with one word" % [language, shape])
			assert_eq(view._body("mine").position, near, "%s at %s: the near creature has not moved" % [language, shape])
	game.texts.language = "es"
	game.battle_view.visible = false


func test_a_creature_is_drawn_by_its_metres_and_larger_near_than_far() -> void:
	var view := await _crowded(PHONE, "cabrasa", "cabrasa")
	assert_gt(view._full("mine").x, view._full("foe").x, "the same creature is larger near than far")
	view = await _crowded(PHONE, "cangrillo", "murallon")
	assert_lt(view._drawn("mine").y, view._drawn("foe").y, "a hand-long crayfish near is still smaller than a wall far")
	view = await _crowded(PHONE, "murallon", "cangrillo")
	assert_gt(view._drawn("mine").y, view._drawn("foe").y * 1.5, "and the wall near stands well over the crayfish far")
	view = await _crowded(PHONE, "cangrillo", "travesierpe")
	assert_gt(view._full("foe").x, 1.0, "a picture on the larger grid is told by its width and drawn larger")
	assert_lt(view._drawn("mine").y, view._drawn("foe").y)
	for who: String in ["mine", "foe"]:
		var pixel: float = view._full(who).x * LillomonBattleView.PIXEL * LillomonSizes.GRID / view._picture(view._monster(who).species).get_width()
		assert_almost_eq(pixel, roundf(pixel), 0.001, "%s: a picture pixel is a whole number of screen pixels" % who)
		assert_true(view._body(who).has_point(view._centre(who) + view.global_position), "%s: what is aimed at it lands on its drawn part" % who)
		assert_lte(view._sides[who].shadow.size.x, maxf(LillomonBattleView.SHADOW_LEAST, view._drawn(who).x * 1.2), "%s: its shadow is its own width" % who)
	game.battle_view.visible = false


func test_the_teams_are_counted_in_seals_and_only_the_player_s_tell_who_is_hurt() -> void:
	var party: Array[LillomonMonster] = []
	for n in 4:
		party.append(LillomonMonster.new("ciguin", 20))
	party[1].hp = 1
	party[2].state = "quemado"
	party[3].hp = 0
	var foes: Array = [LillomonMonster.new("chivasco", 20), LillomonMonster.new("chivasco", 20), LillomonMonster.new("chivasco", 20)]
	foes[1].hp = 1
	foes[1].state = "quemado"
	foes[2].hp = 0
	var view := await _fight(PHONE, party, foes, false)
	var own: Array = view._party_count.get_children().map(func(t: Node) -> String: return t.get_meta(&"state"))
	assert_eq(own, ["standing", "hurt", "ailing", "fallen"], "the player's own team: whole, hurt, ailing, fallen")
	var theirs: Array = view._team_count.get_children().map(func(t: Node) -> String: return t.get_meta(&"state"))
	assert_eq(theirs, ["standing", "standing", "fallen"], "the foe's bench keeps who is hurt or ailing to itself")
	var pictures := {}
	for state: String in ["standing", "hurt", "ailing", "fallen"]:
		pictures[(LillomonWidgets.team_token(state).texture as ImageTexture).get_image().get_data()] = true
	assert_eq(pictures.size(), 4, "each state has a shape of its own")
	game.battle_view.visible = false


func test_upright_the_choices_are_four_cards_two_by_two_with_their_pictures() -> void:
	for element: String in LillomonPalette.ELEMENT:
		assert_true(LillomonWidgets.ICONS.has(element), "%s has its small picture" % element)
	var view := await _fight(PHONE, [_chispin(30), LillomonMonster.new("ciguin", 5)] as Array[LillomonMonster], [LillomonMonster.new("liebarro", 10)])
	var grid: GridContainer = view._menu.find_children("*", "GridContainer", true, false)[0]
	assert_eq(grid.columns, 2)
	assert_eq(grid.get_child_count(), 4, "three techniques and Rest")
	assert_eq((grid.get_child(3) as Button).text, game.texts.t("rest"), "Rest is the fourth card")
	for card: Button in grid.get_children():
		assert_gte(card.size.y, 84.0, "%s is a finger tall" % card.text)
		assert_not_null(card.find_child("Icon", true, false), "%s has its picture" % card.text)
	for word: String in ["team", "bag", "run"]:
		var small: Array = _buttons(view).filter(func(b: Button) -> bool: return b.text == game.texts.t(word))
		if not small.is_empty():
			assert_gte(minf(small[0].size.x, small[0].size.y), 72.0, "%s is a finger wide and tall" % word)
			assert_not_null(small[0].find_child("Icon", true, false), "%s has its picture" % word)
	game.battle_view.visible = false


func test_a_fight_arriving_never_holds_a_choice_up() -> void:
	game.battle_view.pause = LillomonBattleView.NORMAL_PAUSE
	var view := await _fight(PHONE, [_chispin(30)] as Array[LillomonMonster], [LillomonMonster.new("liebarro", 10)], false)
	var first: Button = _buttons(view)[0]
	assert_false(first.disabled, "a choice can be made while the fight arrives")
	await get_tree().create_timer(0.6).timeout
	for part: Control in [view._menu, view._sides.mine.box, view._sides.foe.box]:
		assert_almost_eq(part.modulate.a, 1.0, 0.01, "what came in is all there in well under a second")
	game.battle_view.pause = 0.01
	game.battle_view.visible = false


func test_every_name_and_line_fits_a_card_half_the_screen_wide() -> void:
	var view := await _fight(Vector2i(720, 1280), [_chispin(30)] as Array[LillomonMonster], [LillomonMonster.new("liebarro", 10)])
	var card: Button = (view._menu.find_children("*", "GridContainer", true, false)[0] as GridContainer).get_child(0)
	var cost: Control = card.find_child("Cost", true, false)
	var style := card.get_theme_stylebox("normal")
	var name_room := card.size.x - style.content_margin_left - style.content_margin_right
	var brief: Label = card.find_child("Brief", true, false)
	var brief_room := brief.size.x
	assert_gt(name_room, 150.0)
	assert_lte(card.size.x - style.content_margin_right, cost.global_position.x - card.global_position.x + 1.0, "a name ends before the cost begins")
	var name_size := card.get_theme_font_size("font_size")
	var brief_size := brief.get_theme_font_size("font_size")
	for language in ["es", "en"]:
		var texts := LillomonTexts.for_language(language)
		for id: String in LillomonTechniques.FAMILIES:
			for r in LillomonTechniques.RANK_LEVELS.size():
				var called := LillomonTechniques.label(id, r, language)
				assert_lte(card.get_theme_font("font").get_string_size(called, HORIZONTAL_ALIGNMENT_LEFT, -1, name_size).x, name_room, "%s (%s) in %d" % [called, language, roundi(name_room)])
				var said := LillomonWidgets.technique_brief(id, r, texts, true)
				if LillomonTechniques.hits(id):
					said = "%s · %d" % [texts.t("element_" + LillomonTechniques.element(id)), LillomonTechniques.power(id, r)]
				assert_lte(brief.get_theme_font("font").get_string_size(said, HORIZONTAL_ALIGNMENT_LEFT, -1, brief_size).x, brief_room, "%s (%s) in %d" % [said, language, roundi(brief_room)])
		for words: String in [texts.t("no_breath"), texts.t("rest_brief")]:
			assert_lte(brief.get_theme_font("font").get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, brief_size).x, brief_room, words)
	game.battle_view.visible = false


func test_a_controller_reaches_every_choice_of_a_fight() -> void:
	for shape: Vector2i in [PHONE, Vector2i(1280, 720)]:
		var view := await _fight(shape, [_chispin(30), LillomonMonster.new("ciguin", 5)] as Array[LillomonMonster], [LillomonMonster.new("liebarro", 10)])
		var all: Array = _buttons(view).filter(func(b: Button) -> bool: return not b.disabled)
		assert_gte(all.size(), 8, "techniques, Rest, strengths, team, flee and help at %s" % shape)
		var choices: Array = game.keys.choices()
		for b: Button in all:
			assert_true(choices.has(b), "%s takes the focus at %s" % [b.text, shape])
		# A step goes to a choice that lies to that side and shares the row or the column.
		var reached := {all[0]: true}
		var walk: Array = [all[0]]
		while not walk.is_empty():
			var at: Rect2 = (walk.pop_back() as Control).get_global_rect()
			for b: Button in all:
				var to := b.get_global_rect()
				var beside: bool = to.position.y < at.end.y and to.end.y > at.position.y
				var in_line: bool = to.position.x < at.end.x and to.end.x > at.position.x
				if not reached.has(b) and (beside or in_line):
					reached[b] = true
					walk.append(b)
		for b: Button in all:
			assert_true(reached.has(b), "%s is reached with the pad at %s" % [b.text, shape])
			assert_true(Rect2(Vector2.ZERO, Vector2(shape)).grow(1.0).encloses(b.get_global_rect()), "%s is whole on the screen at %s" % [b.text, shape])
	game.battle_view.visible = false


func test_a_creature_keeps_its_size_from_one_moment_to_the_next() -> void:
	for shape: Vector2i in [PHONE, Vector2i(720, 1152), SIDEWAYS, Vector2i(800, 720)]:
		for pair: Array in [["travesierpe", "cangrillo"], ["mayriton", "travesierpe"], ["cangrillo", "sedalia"]]:
			var view := await _crowded(shape, pair[0], pair[1])
			var said := "%s, %s against %s" % [shape, pair[0], pair[1]]
			var was := [view._full("mine"), view._full("foe"), view._body("mine"), view._body("foe")]
			for frame in 30:
				await get_tree().process_frame
				assert_eq([view._full("mine"), view._full("foe"), view._body("mine"), view._body("foe")], was, said + ": at rest nothing changes size or place")
			view._say("A line long enough to take three lines of the box of words, so that the ground the creatures stand on is a little shorter than it was a moment ago.")
			await get_tree().create_timer(0.2).timeout
			view._say("Short.")
			await get_tree().create_timer(0.2).timeout
			var after := [view._full("mine"), view._full("foe")]
			for frame in 20:
				await get_tree().process_frame
				assert_eq([view._full("mine"), view._full("foe")], after, said + ": after the words change, the sizes settle")
	game.battle_view.visible = false
