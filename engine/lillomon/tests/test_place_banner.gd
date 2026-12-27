extends GutTest
## The card that names a place: what it says, where it goes and when it stays away.

var SAVE := "user://test-place-banner-settings-%d.cfg" % OS.get_process_id()
const SIZES := [Vector2i(720, 1560), Vector2i(720, 1280), Vector2i(1560, 720), Vector2i(1280, 720), Vector2i(960, 720), Vector2i(826, 720), Vector2i(720, 780)]


func before_each() -> void:
	LilloSettings.redirect = SAVE
	LilloSettings.wipe(SAVE)


func after_each() -> void:
	LilloSettings.wipe(SAVE)
	LilloSettings.redirect = ""


func _game(size: Vector2i, map: String, at: Vector2i, language := "es") -> Node:
	var port := SubViewport.new()
	port.size = size
	add_child_autofree(port)
	var game: Node = load("res://main.tscn").instantiate()
	game.texts = LillomonTexts.for_language(language)
	port.add_child(game)
	await get_tree().process_frame
	game.screens.close()
	game.save.party = [LillomonMonster.new("acequion", 50)]
	game.save.flags = {"rival": true, "has_linterna": true, "has_bici": true, "has_barca": true, "sanfer": true}
	game.save.map = map
	game.save.at = at
	game._enter_world()
	await wait_process_frames(3)
	return game


## Goes to `map` as an exit does, and lets the change of place end.
func _go(game: Node, map: String, at: Vector2i) -> void:
	game._travel(map, at, "down")
	await _until(func() -> bool: return game.world.map == map and game.transition.fade == 0.0)


func _until(done: Callable, frames := 900) -> void:
	for i in frames:
		if done.call():
			break
		await get_tree().process_frame
	await wait_process_frames(2)


func _open_door(map: String) -> Vector2i:
	for from: String in LillomonMaps.MAPS:
		for exit: Dictionary in LillomonMaps.MAPS[from].exits:
			if exit.to == map:
				return Vector2i(exit.land[0], exit.land[1])
	return Vector2i(-1, -1)


func test_every_place_says_its_name_and_the_town_only_when_the_name_does_not() -> void:
	for language: String in ["es", "en"]:
		var texts := LillomonTexts.for_language(language)
		for map: String in LillomonMaps.MAPS:
			var name := texts.t("map_" + map)
			var town := LillomonMaps.town(map, name, texts.t("map_" + LillomonAtlas.outdoors(map)))
			assert_false(town != "" and name.contains(town), "%s: %s / %s" % [map, name, town])
	var es := LillomonTexts.for_language("es")
	var town_of := func(map: String) -> String: return LillomonMaps.town(map, es.t("map_" + map), es.t("map_" + LillomonAtlas.outdoors(map)))
	assert_eq(town_of.call("humedal"), "Coslada")
	assert_eq(town_of.call("luisin"), "Coslada", "a house is in the town of its street")
	assert_eq(town_of.call("taller"), "Mejorada del Campo", "and a room in that of the building it is in")
	assert_eq(town_of.call("claustro"), "Alcalá de Henares", "a building of a place named after its town takes that name")
	assert_eq(town_of.call("alcala"), "")
	assert_eq(town_of.call("apeadero"), "", "the name says Meco")
	assert_eq(LillomonMaps.town("nowhere", "Nowhere"), "", "a new place needs no town")


func test_the_card_fits_and_covers_nothing_wherever_a_place_is_entered() -> void:
	for size: Vector2i in SIZES:
		var game := await _game(size, "humedal", Vector2i(10, 2), "es" if size.x < size.y else "en")
		var banner: LillomonPlaceBanner = game.banner
		for map: String in LillomonMaps.MAPS:
			var at := _open_door(map)
			if at == Vector2i(-1, -1):
				continue
			game.save.map = map
			game.save.at = at
			game.dialog.visible = false
			game._enter_world()
			game._show_minimap()
			banner._process(0.0)
			var seat := banner.seat()
			var where := "%s at %s: %s" % [map, size, seat]
			if not banner.visible:
				fail_test("no card for " + where)
				continue
			assert_true(Rect2(Vector2.ZERO, size).encloses(seat), where)
			for thing: Rect2 in game._controls() + [game._player_rect()]:
				assert_false(seat.intersects(thing), "%s over %s" % [where, thing])
			for label: Label in [banner._name, banner._town, banner._count]:
				if label.text != "":
					assert_lte(label.position.y + label.get_line_count() * label.get_line_height(), seat.size.y, "every line inside, " + where)
					assert_lte(LillomonWidgets.written(label, label.size.x).x, label.size.x + 0.5, "no word cut, " + where)


func test_the_card_makes_room_for_the_small_map_that_comes_up_after_it() -> void:
	for map: Array in [["puerto", Vector2i(10, 10)], ["realsitio", Vector2i(20, 16)]]:
		var game := await _game(Vector2i(720, 1560), map[0], map[1])
		await wait_process_frames(4)
		assert_true(game.banner.visible and game.minimap.visible)
		assert_false(game.banner.seat().intersects(game.minimap.get_global_rect()), "%s: %s over %s" % [map[0], game.banner.seat(), game.minimap.get_global_rect()])


func test_the_card_keeps_off_the_notch() -> void:
	var measure := func(_wide: float) -> Vector2: return Vector2(300, 100)
	var seat := LillomonPlaceBanner.seat_in(Rect2(90, 40, 1400, 660), Rect2(740, 260, 64, 128), [], measure)
	assert_eq(seat.position.y, 40.0, "under the cutout")
	assert_true(Rect2(90, 40, 1400, 660).encloses(seat))
	var beside := LillomonPlaceBanner.seat_in(Rect2(24, 24, 672, 700), Rect2(330, 300, 64, 128), [Rect2(500, 24, 196, 196)], measure)
	assert_lte(beside.end.x, 500.0, "beside the small map, not on it")
	assert_false(LillomonPlaceBanner.seat_in(Rect2(0, 0, 200, 200), Rect2(80, 40, 40, 100), [], measure).has_area(), "no card where there is no room")


func test_the_card_stays_a_moment_while_the_player_walks_and_goes() -> void:
	var game := await _game(Vector2i(720, 1560), "humedal", Vector2i(10, 2))
	var banner: LillomonPlaceBanner = game.banner
	assert_true(banner.visible)
	assert_eq(banner.lines(), ["Parque del Humedal", "Coslada", game.texts.t("place_met") % game.save.met_in("humedal")])
	assert_eq(banner.mouse_filter, Control.MOUSE_FILTER_IGNORE)
	assert_true(banner.find_children("*", "Control", true, false).all(func(c: Control) -> bool: return c.mouse_filter == Control.MOUSE_FILTER_IGNORE), "it takes no touch")
	assert_false(game.world.locked, "and does not stop the player")
	assert_eq(game.goal.modulate.a, 0.0, "the goal steps aside")
	banner._process(LillomonPlaceBanner.SLIDE_SECONDS)
	assert_eq(banner._card.position, banner.seat().position, "it is in")
	banner._process(LillomonPlaceBanner.STAY_SECONDS - 0.1)
	assert_almost_eq(banner._card.modulate.a, 1.0, 0.01, "still there")
	banner._process(LillomonPlaceBanner.SLIDE_SECONDS + 0.2)
	assert_false(banner.visible, "gone")
	await wait_process_frames(2)
	assert_eq(game.goal.modulate.a, 1.0, "and the goal is back")


func test_the_card_waits_for_the_change_of_place_and_goes_at_once_with_a_talk_or_a_fight() -> void:
	var game := await _game(Vector2i(720, 1560), "humedal", Vector2i(10, 2))
	var banner: LillomonPlaceBanner = game.banner
	game._travel("puerto", Vector2i(10, 10), "down")
	await _until(func() -> bool: return game.world.map == "puerto")
	if game.transition.fade > 0.0:
		assert_false(banner.visible, "not while the screen is dark")
	await _until(func() -> bool: return game.transition.fade == 0.0)
	assert_true(banner.visible)
	game._tell("…")
	await wait_process_frames(2)
	assert_false(banner.visible, "a talk takes it away at once")
	game.dialog.advance()
	game.dialog.advance()
	await _until(func() -> bool: return not game.dialog.visible)
	assert_false(banner.visible, "and it does not come back")
	await _go(game, "casco", Vector2i(12, 18))
	assert_true(banner.visible)
	game.transition.closed = 0.1
	await wait_process_frames(2)
	assert_false(banner.visible, "so does a fight")
	game.transition.closed = 0.0
	game.dialog.say("", "", ["…"])
	game._left_at.clear()
	game._announce()
	await wait_process_frames(2)
	assert_true(banner.waiting() and not banner.visible, "a talk already up is let finish")
	game.dialog.advance()
	game.dialog.advance()
	await _until(func() -> bool: return not game.dialog.visible)
	assert_true(banner.visible, "then the name is said")


func test_coming_back_out_or_waking_where_the_fight_was_lost_does_not_repeat_the_name() -> void:
	var game := await _game(Vector2i(720, 1560), "casco", Vector2i(12, 18))
	var banner: LillomonPlaceBanner = game.banner
	await _go(game, "luisin", Vector2i(5, 5))
	assert_true(banner.visible, "a house says its name")
	assert_eq(banner.lines()[0], game.texts.t("map_luisin"))
	await _go(game, "casco", Vector2i(12, 18))
	assert_false(banner.visible or banner.waiting(), "straight back out, nothing")
	await _go(game, "casco", Vector2i(14, 18))
	assert_false(banner.visible or banner.waiting(), "nor waking in the same place")
	game._left_at["luisin"] = Time.get_ticks_msec() - game.BACK_SOON - 1
	await _go(game, "luisin", Vector2i(5, 5))
	assert_true(banner.visible, "after a while it is said again")


func test_the_card_gives_way_to_the_player_who_walks_under_it() -> void:
	var game := await _game(Vector2i(1560, 720), "luisin", Vector2i(5, 5))
	var banner: LillomonPlaceBanner = game.banner
	assert_true(banner.visible)
	banner.player = func() -> Rect2: return banner.seat()
	await wait_process_frames(1)
	assert_false(banner.visible)
