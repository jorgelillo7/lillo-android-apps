extends GutTest
## The map of the Lejanías line: where its halts stand on any screen, which of them can be picked
## and what it tells of the ones not walked yet.

## What the game lays out in: a phone upright and a shorter one, 1920x1080, 1280x720 and 960x540
## (the three come to 1280x720), a phone sideways, and a sideways screen so narrow that the line folds.
const SCREENS := [Vector2i(720, 1560), Vector2i(720, 1280), Vector2i(1280, 720), Vector2i(1560, 720), Vector2i(1000, 720)]

var SETTINGS := "user://test-line-map-settings-%d.cfg" % OS.get_process_id()
var game: Node
var port: SubViewport


func before_each() -> void:
	LilloSettings.redirect = SETTINGS
	LilloSettings.wipe(SETTINGS)
	port = SubViewport.new()
	port.size = Vector2i(720, 1560)
	add_child_autofree(port)
	game = load("res://main.tscn").instantiate()
	game.texts = LillomonTexts.for_language("es")
	port.add_child(game)
	await get_tree().process_frame
	game.battle_view.pause = 0.01
	game.screens.close()
	game.save.party = [LillomonMonster.new("acequion", 50)]
	game.save.flags = {"rival": true, "seen_estacion": true}
	game.save.map = "estacion"
	game.save.at = Vector2i(6, 8)
	game._enter_world()
	await wait_process_frames(3)


func after_each() -> void:
	LilloSettings.wipe(SETTINGS)
	LilloSettings.redirect = ""


func _line() -> LillomonLineMap:
	return game.screens.find_child("Halts", true, false) as LillomonLineMap


func _read(panel: String) -> void:
	game._interacted("sign", panel)
	for i in 2000:
		if _line() != null:
			break
		if game.dialog.visible:
			game.dialog.advance()
		await get_tree().process_frame
	await wait_process_frames(4)


func _leave() -> void:
	game.screens.back()
	for i in 200:
		if not game.world.locked and not game.dialog.visible:
			break
		if game.dialog.visible:
			game.dialog.advance()
		await get_tree().process_frame
	await wait_process_frames(4)


func _texts_of(node: Node) -> Array:
	var said := []
	for child in node.get_children():
		for field: String in ["text", "tooltip_text"]:
			if field in child and str(child.get(field)) != "":
				said.append(str(child.get(field)))
		said.append_array(_texts_of(child))
	return said


func test_the_halts_stand_in_the_order_of_the_line_whatever_their_number_and_the_screen() -> void:
	for count: int in [2, 11, 12, 16]:
		for room: Vector2 in [Vector2(560, 760), Vector2(560, 1140), Vector2(800, 0), Vector2(1120, 0), Vector2(1400, 0)]:
			for across: bool in [false, true]:
				if across != (room.y == 0.0):
					continue
				var plan := LillomonLineMap.layout(count, room, across)
				var all := Rect2(Vector2.ZERO, plan.size)
				var what := "%d halts in %s" % [count, room]
				assert_eq(plan.stops.size(), count, what)
				assert_almost_eq(float(plan.size.x), room.x, 0.5, what)
				for i in count:
					var box: Rect2 = plan.boxes[i]
					var name: Rect2 = plan.names[i]
					assert_true(all.grow(0.5).encloses(box) and all.grow(0.5).encloses(name), "%s: halt %d is on the sheet" % [what, i])
					assert_true(box.has_point(plan.stops[i]), what)
					assert_gte(minf(box.size.x, box.size.y), 48.0, "%s: a finger finds halt %d" % [what, i])
					assert_gte(name.size.x, 88.0, "%s: room for a name" % what)
					for j in count:
						if j != i:
							assert_false(name.grow(-0.5).intersects(plan.boxes[j]), "%s: the name of %d is not on the ground of %d" % [what, i, j])
					for j in i:
						assert_false(box.grow(-0.5).intersects(plan.boxes[j]), "%s: halts %d and %d share no ground" % [what, j, i])
						assert_false(name.grow(-0.5).intersects(plan.names[j]), "%s: names %d and %d do not cross" % [what, j, i])
				if not across:
					for i in range(1, count):
						assert_gt(plan.stops[i].y, plan.stops[i - 1].y, "down the screen, in order")
				elif int(plan.rows) == 1:
					for i in range(1, count):
						assert_gt(plan.stops[i].x, plan.stops[i - 1].x, "across the screen, in order")
				else:
					for i in range(1, count):
						var step: Vector2 = plan.stops[i] - plan.stops[i - 1]
						assert_true(is_zero_approx(step.x) != is_zero_approx(step.y), "%s: a folded line goes on from where its row ended" % what)


func test_a_halt_more_is_one_entry_more_and_the_map_takes_its_order_from_the_line() -> void:
	var line: Array = LillomonMaps.STATIONS.keys() + ["meco"]
	game.screens.show_halts(["lago", "meco"], "estacion", {}, true, line)
	await wait_process_frames(4)
	var drawn := _line()
	assert_eq(drawn._states.size(), LillomonMaps.STATIONS.size() + 1)
	assert_eq(drawn._states[line.find("estacion")], "here")
	assert_eq(drawn._states[-1], "open")
	assert_eq(drawn._states.count("shut"), LillomonMaps.STATIONS.size() - 2)
	assert_eq(drawn.open_halts().map(func(b: Button) -> String: return b.name), ["Halt_lago", "Halt_meco"], "as the train meets them")
	assert_eq(LillomonMaps.STATIONS.keys()[0], "lago")
	assert_eq(LillomonMaps.STATIONS.keys()[-1], "puente_arabe")
	game.screens.close()


func test_the_map_marks_where_the_player_is_sells_to_walked_halts_only_and_keeps_untold_names() -> void:
	game.save.stamps = game.STAMPS.duplicate()
	game.save.flags["seen_lago"] = true
	game.save.flags["seen_apeadero"] = true
	for language: String in ["es", "en"]:
		game.texts = LillomonTexts.for_language(language)
		game.screens.texts = game.texts
		await _read("sign_estacion")
		var drawn := _line()
		assert_not_null(drawn, "the panel opens the map of the line")
		var picked: Array = drawn.open_halts().map(func(b: Button) -> String: return b.name)
		assert_eq(picked, LillomonMaps.halts(game.save.flags, "estacion").map(func(map: String) -> String: return "Halt_" + map), "the same tickets as ever")
		var said := _texts_of(game.screens)
		assert_true(said.has(game.texts.halt("estacion")), "the halt the player is at, by its panel's name")
		assert_true(said.has(game.texts.t("train_here")))
		assert_true(said.has(game.texts.halt("lago")))
		var told: Dictionary = LillomonAtlas.known(game.save)
		var goal: String = LillomonAtlas.heading(game.save, game.save.map).map
		var kept := 0
		for map: String in LillomonMaps.STATIONS:
			if map == "estacion" or told.has(map) or map == goal or game.save.flags.has("seen_" + map):
				continue
			kept += 1
			for words: String in said:
				assert_false(words.contains(game.texts.halt(map)), "%s is not walked nor told: the map keeps its name" % map)
		assert_gt(kept, 0, "some halt is still a secret here")
		assert_true(said.has(game.texts.t("train_ask")))
		assert_not_null(game.screens.find_child("NoHalt", true, false), "staying is still there")
		await _leave()
		assert_eq(game.world.map, "estacion", "and Back leaves with no ticket")
		assert_false(game.screens.visible)


func test_before_the_trains_run_the_map_is_only_looked_at_and_says_so() -> void:
	game.save.stamps = ["pano"]
	game.save.flags["seen_lago"] = true
	await _read("sign_estacion")
	var drawn := _line()
	assert_not_null(drawn, "the panel shows the line all the same")
	assert_eq(drawn.open_halts(), [], "and nothing can be picked")
	assert_eq(drawn._states[LillomonMaps.STATIONS.keys().find("lago")], "walked", "a halt walked is not drawn as one never seen")
	assert_true(_texts_of(game.screens).has(game.texts.halt("lago")))
	assert_true(_texts_of(game.screens).has(game.texts.t("train_stopped")))
	assert_eq(game.keys.choices().map(func(b: Button) -> String: return b.name), ["NoHalt"], "a controller rests on staying")
	(game.screens.find_child("NoHalt", true, false) as Button).pressed.emit()
	await wait_process_frames(6)
	assert_eq(game.world.map, "estacion")
	assert_false(game.world.locked, "and the walk goes on")
	game.save.stamps = game.STAMPS.duplicate()
	game.save.flags = {"rival": true, "seen_estacion": true}
	await _read("sign_estacion")
	assert_eq(_line().open_halts(), [], "with the trains running and nowhere else walked there is no ticket either")
	assert_true(_texts_of(game.screens).has(game.texts.t("train_nowhere")))
	await _leave()


func test_the_map_fits_every_screen_and_a_controller_walks_it_along_the_line() -> void:
	game.save.stamps = game.STAMPS.duplicate()
	for map: String in LillomonMaps.STATIONS:
		game.save.flags["seen_" + map] = true
	for language: String in ["es", "en"]:
		game.texts = LillomonTexts.for_language(language)
		game.screens.texts = game.texts
		for shape: Vector2i in SCREENS:
			port.size = shape
			await wait_process_frames(3)
			await _read("sign_estacion")
			await wait_process_frames(6)
			var drawn := _line()
			var what := "%s at %s" % [language, shape]
			var screen := Rect2(Vector2.ZERO, game.screens.get_viewport().get_visible_rect().size)
			var grown: Vector2 = drawn.get_global_transform().get_scale()
			assert_gte(grown.x, 0.99, "%s: the line is not made smaller to fit" % what)
			var buttons: Array = drawn.open_halts()
			assert_eq(buttons.size(), LillomonMaps.STATIONS.size() - 1, what)
			var stay := game.screens.find_child("NoHalt", true, false) as Button
			for b: Button in buttons + [stay]:
				var box := b.get_global_rect()
				assert_true(screen.encloses(box), "%s: %s is on the screen" % [what, b.name])
				assert_gte(minf(box.size.x, box.size.y), 48.0, "%s: a finger finds %s" % [what, b.name])
			for label: Label in drawn.find_children("*", "Label", true, false):
				if label.name == "HereMark":
					continue
				var room := label.size
				var size := label.get_theme_font_size("font_size")
				assert_gte(size * grown.x, 15.0, "%s: letters of a size to read" % what)
				var needs := label.get_theme_font("font").get_multiline_string_size(label.text, HORIZONTAL_ALIGNMENT_LEFT, room.x, size)
				assert_lte(needs.y, room.y + 1.0, "%s: «%s» fits its place" % [what, label.text])
				for word: String in label.text.split(" "):
					assert_lte(label.get_theme_font("font").get_string_size(word, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x, room.x, "%s: no word of «%s» is cut" % [what, label.text])
			var chain: Array = buttons + [stay]
			var reached := {stay: true}
			var walk: Array = [stay]
			while not walk.is_empty():
				var b: Button = walk.pop_back()
				var from := b.get_global_rect().get_center()
				for side: String in ["left", "right", "top", "bottom"]:
					var to := b.get_node(b.get("focus_neighbor_" + side)) as Button
					if to == b:
						continue
					var toward := to.get_global_rect().get_center() - from
					assert_gt({"left": -toward.x, "right": toward.x, "top": -toward.y, "bottom": toward.y}[side], 0.0, "%s: %s lies %s of %s" % [what, to.name, side, b.name])
					if b != stay and to != stay:
						assert_eq(absi(chain.find(to) - chain.find(b)), 1, "%s: an arrow moves one halt along the line" % what)
					if not reached.has(to):
						reached[to] = true
						walk.append(to)
			assert_eq(reached.size(), chain.size(), "%s: every halt and staying are reached by the arrows" % what)
			assert_eq(game.keys.choices(), chain, "%s: a controller finds them all" % what)
			await _leave()
	port.size = Vector2i(720, 1560)
	await wait_process_frames(3)
	await _read("sign_estacion")
	var upright: Dictionary = _line()._plan
	assert_false(upright.across, "upright the line runs down the screen")
	port.size = Vector2i(1560, 720)
	await wait_process_frames(8)
	assert_not_null(_line(), "a turned phone keeps the map open")
	assert_true(_line()._plan.across, "and lays it across")
	(_line().open_halts()[0] as Button).pressed.emit()
	await wait_process_frames(3)
	for i in 3000:
		if game.world.map == "lago" and not game.world.locked and not game.dialog.visible:
			break
		if game.dialog.visible:
			game.dialog.advance()
		await get_tree().process_frame
	assert_eq(game.world.map, "lago", "a halt picked after the turn is where the train goes")


func test_a_finger_on_a_wide_name_picks_its_own_halt_and_a_fold_loses_no_halt_to_the_arrows() -> void:
	game.save.stamps = game.STAMPS.duplicate()
	for map: String in LillomonMaps.STATIONS:
		game.save.flags["seen_" + map] = true
	port.size = Vector2i(1280, 720)
	await wait_process_frames(3)
	await _read("sign_estacion")
	var drawn := _line()
	assert_eq(int(drawn._plan.rows), 1)
	var buttons: Array = drawn.open_halts()
	for b: Button in buttons:
		var whole: Rect2 = (b.get_node("Name") as Label).get_global_rect()
		for other: Button in buttons:
			if other != b:
				assert_false(whole.grow(-0.5).intersects(other.get_global_rect()), "the name of %s is not over %s" % [b.name, other.name])
		var tap := b.get_node_or_null("NameTap") as Button
		assert_not_null(tap, "%s: all of a wide name is pressed" % b.name)
		assert_true(tap.get_global_rect().grow(0.5).encloses(whole))
		assert_false(game.keys.choices().has(tap), "and the ring never rests on it")
	watch_signals(drawn)
	(buttons[0].get_node("NameTap") as Button).pressed.emit()
	assert_signal_emitted_with_parameters(drawn, "picked", [str(buttons[0].name).trim_prefix("Halt_")])
	for i in 3000:
		if not game.world.locked and not game.dialog.visible and not game.screens.visible:
			break
		if game.dialog.visible:
			game.dialog.advance()
		await get_tree().process_frame
	await wait_process_frames(4)
	port.size = Vector2i(1000, 720)
	await wait_process_frames(3)
	var line: Array = LillomonMaps.STATIONS.keys()
	var per := ceili(line.size() / 2.0)
	var sparse: Array = [line[0], line[per - 1], line[per + 2]]
	game.screens.show_halts(sparse, line[1], {}, true)
	await wait_process_frames(6)
	drawn = _line()
	assert_eq(int(drawn._plan.rows), 2, "a narrow sideways screen folds the line")
	var stay := game.screens.find_child("NoHalt", true, false) as Button
	var reached := {stay: true}
	var walk: Array = [stay]
	while not walk.is_empty():
		var b: Button = walk.pop_back()
		for side: String in ["left", "right", "top", "bottom"]:
			var to := b.get_node(b.get("focus_neighbor_" + side)) as Button
			if to == b:
				continue
			var toward := to.get_global_rect().get_center() - b.get_global_rect().get_center()
			assert_gt({"left": -toward.x, "right": toward.x, "top": -toward.y, "bottom": toward.y}[side], 0.0, "%s lies %s of %s" % [to.name, side, b.name])
			if not reached.has(to):
				reached[to] = true
				walk.append(to)
	assert_eq(reached.size(), sparse.size() + 1, "with few halts walked the arrows still reach each of them")
	var middle: Button = drawn.open_halts()[1]
	var around := ["left", "right", "top", "bottom"].map(func(side: String) -> Node: return middle.get_node(middle.get("focus_neighbor_" + side)))
	assert_true(around.has(drawn.open_halts()[0]) and around.has(drawn.open_halts()[2]), "the halt at the fold goes back and on")
	game.screens.close()
