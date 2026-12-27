extends GutTest
## How large a creature is drawn: the metres every species carries, the class they give and the
## height row of its bestiary page.


func test_every_species_has_its_metres() -> void:
	var lacking: Array = []
	for id: String in LillomonBestiary.SPECIES:
		if float(LillomonBestiary.SPECIES[id].get("m", 0.0)) <= 0.0:
			lacking.append(id)
	assert_eq(lacking, [], "add \"m\" (metres, over 0) to these rows of SPECIES, and \"across\": \"length\" or \"wingspan\" if it is not its height")


func test_metres_never_fall_along_a_line() -> void:
	for id: String in LillomonBestiary.SPECIES:
		for next: String in LillomonBestiary.nexts(id):
			var from := float(LillomonBestiary.SPECIES[id].get("m", 0.0))
			var to := float(LillomonBestiary.SPECIES[next].get("m", 0.0))
			assert_true(to >= from, "%s (%s m) grows into %s (%s m), which is smaller" % [id, from, next, to])


func test_the_grain_is_a_whole_number_of_screen_pixels_of_at_least_two() -> void:
	for unit: float in [1.0, 1.5, 2.0]:
		for wanted in range(2, 10):
			var screen := LillomonSizes.grain(wanted, unit) * LillomonSizes.FRAME_PIXEL * unit
			assert_almost_eq(screen, roundf(screen), 0.0001, "wanted %d at unit %s" % [wanted, unit])
			assert_gte(roundf(screen), 2.0, "wanted %d at unit %s" % [wanted, unit])


func test_near_is_larger_than_far_and_a_usual_picture_never_passes_eight() -> void:
	assert_eq(LillomonSizes.pixels("cangrillo", true), LillomonSizes.NEAR_LEAST, "the smallest stands near at no less than this")
	assert_eq(LillomonSizes.pixels("cangrillo", false), 4)
	for id: String in LillomonBestiary.SPECIES:
		var near := LillomonSizes.pixels(id, true, LillomonSizes.GRID)
		var far := LillomonSizes.pixels(id, false, LillomonSizes.GRID)
		assert_gt(near, far, "%s: near over far" % id)
		if not LillomonBestiary.OLD_ONES.has(id):
			assert_lte(near, 8, "%s: a 64 picture turns crude past 8" % id)


func test_the_smallest_is_extra_small_and_the_largest_extra_extra_large() -> void:
	assert_eq(LillomonSizes.named("cangrillo"), "XS")
	assert_eq(LillomonSizes.named("sietelomas"), "XXL")


var SAVE := "user://test-sizes-settings-%d.cfg" % OS.get_process_id()


func _page(size: Vector2i, id: String, had: bool, language := "es") -> Node:
	LilloSettings.redirect = SAVE
	LilloSettings.wipe(SAVE)
	var port := SubViewport.new()
	port.size = size
	add_child_autofree(port)
	var game: Node = load("res://main.tscn").instantiate()
	game.texts = LillomonTexts.for_language(language)
	port.add_child(game)
	await get_tree().process_frame
	game.screens.close()
	game.save.meet(id)
	if had:
		game.save.caught[id] = true
	game.screens.texts = game.texts
	game.screens.show_entry(game.save, id, 1)
	await wait_process_frames(6)
	return game


func after_each() -> void:
	LilloSettings.wipe(SAVE)
	LilloSettings.redirect = ""


func test_the_page_of_a_creature_had_shows_its_height_and_one_only_seen_does_not() -> void:
	var had: Node = await _page(Vector2i(720, 1560), "ciguin", true)
	assert_not_null(had.screens.find_child("Height", true, false), "a creature the player has had says how tall it is")
	var seen: Node = await _page(Vector2i(720, 1560), "ciguin", false)
	assert_null(seen.screens.find_child("Height", true, false), "one only seen keeps its size to itself, like the rest of its page")


func test_the_height_row_reads_the_metres_of_the_species_in_both_languages() -> void:
	var cases := {
		"ciguin": ["Altura 30 cm", "Height 30 cm"],
		"cangrillo": ["Largo 12 cm", "Length 12 cm"],
		"sedalia": ["Envergadura 50 cm", "Wingspan 50 cm"],
		"campanaria": ["Altura 1,4 m", "Height 1.4 m"],
	}
	for id: String in cases:
		for n in 2:
			var game: Node = await _page(Vector2i(720, 1560), id, true, ["es", "en"][n])
			var words: Label = game.screens.find_child("Height", true, false).find_child("Words", true, false)
			assert_eq(words.text, cases[id][n], "%s in %s" % [id, ["es", "en"][n]])


func test_the_height_row_leaves_the_page_and_its_back_button_on_the_screen() -> void:
	for size: Vector2i in [Vector2i(720, 1560), Vector2i(1280, 720)]:
		for id: String in ["ciguin", "sietelomas"]:
			var game: Node = await _page(size, id, true)
			var row: Control = game.screens.find_child("Height", true, false)
			assert_not_null(row, "%s at %s" % [id, size])
			var screen := Rect2(Vector2.ZERO, size)
			assert_true(screen.encloses(row.get_global_rect()), "%s: the row is on screen at %s" % [id, size])
			var back: Button = game.screens.find_children("*", "Button", true, false).back()
			assert_true(screen.encloses(back.get_global_rect()), "%s: the back button is on screen at %s" % [id, size])
