extends GutTest
## Coslada's maps hold together.


func test_every_map_is_a_rectangle_of_known_tiles() -> void:
	for id in LillomonMaps.MAPS:
		var width := LillomonMaps.size(id).x
		for row in LillomonMaps.rows(id):
			assert_eq(str(row).length(), width, "%s: %s" % [id, row])
			for c in str(row):
				assert_true(".,T=-~xwrfRBWDhcsbltpoF".contains(c), "%s has an unknown tile %s" % [id, c])


func test_every_exit_leads_to_ground_and_back() -> void:
	for id in LillomonMaps.MAPS:
		for e in LillomonMaps.MAPS[id].exits:
			var at := Vector2i(e.at[0], e.at[1])
			var land := Vector2i(e.land[0], e.land[1])
			assert_true(LillomonMaps.walkable(id, at), "%s exit %s" % [id, at])
			assert_true(LillomonMaps.walkable(e.to, land), "%s lands on %s %s" % [id, e.to, land])
			assert_true(LillomonMaps.exit_at(e.to, land).is_empty(), "no landing on another exit")


func test_everything_can_be_walked_to_from_the_start() -> void:
	var seen := {}
	var queue := [[LillomonMaps.START_MAP, LillomonMaps.START]]
	seen[queue[0]] = true
	while not queue.is_empty():
		var here: Array = queue.pop_back()
		var exit := LillomonMaps.exit_at(here[0], here[1])
		var nexts := []
		if not exit.is_empty():
			nexts.append([exit.to, Vector2i(exit.land[0], exit.land[1])])
		for d in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			if LillomonMaps.walkable(here[0], here[1] + d):
				nexts.append([here[0], here[1] + d])
		for n in nexts:
			if not seen.has(n):
				seen[n] = true
				queue.append(n)
	for id in LillomonMaps.MAPS:
		var s := LillomonMaps.size(id)
		for y in s.y:
			for x in s.x:
				var at := Vector2i(x, y)
				if LillomonMaps.walkable(id, at):
					assert_true(seen.has([id, at]), "%s %s cannot be reached" % [id, at])
		for n in LillomonMaps.MAPS[id].npcs:
			var by := false
			for d in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
				by = by or seen.has([id, Vector2i(n.at[0], n.at[1]) + d])
			assert_true(by, "%s can be talked to" % n.id)


func test_tall_grass_meets_wild_creatures_and_nothing_else_does() -> void:
	var grass := Vector2i(15, 9)
	assert_eq(LillomonMaps.tile("granja", grass), ",")
	var met := LillomonMaps.encounter("granja", grass, 0.0, 0.6)
	assert_true(LillomonDex.SPECIES.has(met.species))
	assert_between(met.level, 3, 5)
	assert_true(LillomonMaps.encounter("granja", grass, 0.9, 0.6).is_empty(), "most steps meet nothing")
	assert_true(LillomonMaps.encounter("granja", Vector2i(11, 11), 0.0, 0.6).is_empty(), "a path is safe")


func test_a_game_is_saved_and_read_back() -> void:
	var path := "user://test_lillomon_save.cfg"
	var save := LillomonSave.new()
	save.hero = "chico"
	save.party = [LillomonMonster.new("cardillo", 6)]
	save.map = "humedal"
	save.at = Vector2i(12, 9)
	save.flags = {"rival": true}
	save.note_owned()
	save.store(path)
	var back := LillomonSave.load_from(path)
	assert_eq(back.to_dict(), save.to_dict())
	assert_true(back.started())
	LillomonSave.erase(path)
	assert_false(LillomonSave.load_from(path).started())
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func test_both_languages_have_the_same_words() -> void:
	assert_eq(LillomonTexts.WORDS.es.keys(), LillomonTexts.WORDS.en.keys())
	for id in LillomonMaps.MAPS:
		assert_true(LillomonTexts.WORDS.es.has("map_" + id))
		for n in LillomonMaps.MAPS[id].npcs:
			assert_true(LillomonTexts.WORDS.es.has("name_" + n.id), n.id)


func test_wild_creatures_stay_under_the_players_best() -> void:
	var grass := Vector2i(15, 9)
	for pick in [0.0, 0.3, 0.6, 0.99]:
		assert_lt(LillomonMaps.encounter("granja", grass, 0.0, pick, 12, 5).level, 5)
		assert_eq(LillomonMaps.encounter("granja", grass, 0.0, pick, 12, 2).level, 2, "never under level 2")
		assert_between(LillomonMaps.encounter("granja", grass, 0.0, pick, 12, 30).level, 3, 5)


func test_some_creatures_only_come_out_at_night() -> void:
	assert_false(LillomonMaps.pool("humedal", 12).has("nocturcio"))
	assert_true(LillomonMaps.pool("humedal", 22).has("nocturcio"))
	assert_true(LillomonMaps.pool("humedal", 3).has("nocturcio"))
	for id in LillomonMaps.MAPS:
		for species in LillomonMaps.locals():
			assert_true(LillomonDex.SPECIES.has(species))


func test_a_rare_creature_comes_out_now_and_then() -> void:
	var grass := Vector2i(15, 9)
	assert_eq(LillomonMaps.encounter("granja", grass, 0.0, 0.5, 12, 99, 0.01).species, "chivasco")
	assert_ne(LillomonMaps.encounter("granja", grass, 0.0, 0.5, 12, 99, 0.5).species, "chivasco")
	assert_true(LillomonMaps.locals().has("lucerna"))
	for starter in LillomonDex.STARTERS:
		assert_false(LillomonMaps.locals().has(starter), "%s is only given" % starter)
