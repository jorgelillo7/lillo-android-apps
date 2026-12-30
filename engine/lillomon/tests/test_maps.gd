extends GutTest
## The maps hold together.

## What the eighth leader fields against whoever holds seven stamps.
const REME := [["anadon", 33], ["juncalin", 33], ["barbazo", 34], ["gravilla", 35], ["espadanon", 39]]


func test_every_map_is_a_rectangle_of_known_tiles() -> void:
	for id in LillomonMaps.MAPS:
		var width := LillomonMaps.size(id).x
		for row in LillomonMaps.rows(id):
			assert_eq(str(row).length(), width, "%s: %s" % [id, row])
			for c in str(row):
				assert_true(".,T=-~xwrfRBWDhcsbltpoFSCvMPqkAajeHmuzZVyi^QUOXnNYgd123456:G79@$#IEJK".contains(c), "%s has an unknown tile %s" % [id, c])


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
			if _stood_on(here[0], here[1] + d):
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
	assert_true(LillomonBestiary.SPECIES.has(met.species))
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
	LilloSettings.wipe(path)


func test_things_to_find_lie_in_sight_on_open_ground_one_flag_each() -> void:
	var ids := {}
	for map: String in LillomonMaps.MAPS:
		for find: Dictionary in LillomonMaps.finds(map):
			var at := Vector2i(find.at[0], find.at[1])
			assert_false(ids.has(find.id), "%s is one thing" % find.id)
			ids[find.id] = true
			assert_true(LillomonItems.ORDER.has(find.item) or LillomonScreens.KEPT.has(find.get("keeps", "")), "%s holds something the bag knows" % find.id)
			assert_true(LillomonMaps.walkable(map, at), "%s lies on open ground" % find.id)
			assert_ne(LillomonMaps.tile(map, at + Vector2i.DOWN), "T", "%s is not under a tree's top" % find.id)
			assert_ne(LillomonMaps.tile(map, at + Vector2i.RIGHT), "T", "%s is not under the lean of the trees to its right" % find.id)
			assert_false("yH".contains(LillomonMaps.tile(map, at + Vector2i.DOWN)), "%s is not behind something tall" % find.id)
			assert_true(LillomonMaps.exit_at(map, at).is_empty() and LillomonMaps.sign_at(map, at) == "")
			var beside := 0
			for d: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
				beside += 1 if LillomonMaps.walkable(map, at + d) else 0
			assert_gt(beside, 0, "%s can be stood beside" % find.id)
			for n: Dictionary in LillomonMaps.MAPS[map].npcs:
				assert_ne(Vector2i(n.at[0], n.at[1]), at, find.id)
	assert_gte(ids.size(), 6, "there are things to find on the way")


func test_the_road_toward_mejorada_leaves_the_real_sitio_and_reaches_the_town() -> void:
	var out := LillomonMaps.exit_at("realsitio", Vector2i(11, 18))
	assert_eq(out.get("to", ""), "vega", "the path the guard shut now leads on")
	assert_true(LillomonMaps.npc("realsitio", "guardia_mejorada").is_empty(), "he is no longer in town")
	assert_true(LillomonMaps.npc("vega", "guardia_mejorada").is_empty(), "nor at the end of the Vega")
	assert_eq(LillomonAtlas.way("vega", "mejorada"), ["vega", "lagunas", "mejorada"], "over the river and past the lagoons")
	assert_eq(LillomonMaps.MAPS.olivar.exits.filter(func(e: Dictionary) -> bool: return e.to != "mejorada"), [], "the olive grove is a walk out of the town and back")
	for step: Array in [["vega", "lagunas"], ["lagunas", "mejorada"], ["mejorada", "olivar"]]:
		var there := false
		var back := false
		for e: Dictionary in LillomonMaps.MAPS[step[0]].exits:
			there = there or (e.to == step[1] and not e.has("stamp"))
		for e: Dictionary in LillomonMaps.MAPS[step[1]].exits:
			back = back or e.to == step[0]
		assert_true(there and back, "%s and %s are joined both ways, with no stamp asked" % step)
	for town_need: String in ["vet", "shop"]:
		var has := false
		for n: Dictionary in LillomonMaps.MAPS.mejorada.npcs:
			has = has or (n.get("vet", false) if town_need == "vet" else n.has("shop"))
		assert_true(has, "Mejorada has a %s" % town_need)
	var trainers := 0
	for n: Dictionary in LillomonMaps.MAPS.vega.npcs:
		if not n.has("team"):
			continue
		trainers += 1
		var top := 0
		for member: Array in n.team:
			top = maxi(top, int(member[1]))
		assert_between(top, 10, 14, "%s is a step past the first leader" % n.id)
		assert_gte(n.team.size(), 2, n.id)
		assert_false(n.has("needs") or n.has("stamp"), "%s shuts no way" % n.id)
	assert_eq(trainers, 5)
	assert_eq(LillomonMaps.finds("vega").size(), 1)
	assert_true(LillomonMaps.MAPS.vega.wild.size() >= 3 and LillomonMaps.MAPS.vega.levels[0] >= 9)


func test_the_cathedral_of_scrap_is_one_room_with_creatures_on_its_floor() -> void:
	var door := LillomonMaps.exit_at("mejorada", Vector2i(15, 22))
	assert_eq(door.get("to", ""), "catedral")
	var ways := {}
	for e: Dictionary in LillomonMaps.MAPS.catedral.exits:
		ways[e.to] = true
	assert_eq(ways.keys(), ["mejorada", "cripta"], "the way in, and the stairs down to the crypt")
	assert_eq(LillomonMaps.tile("catedral", Vector2i(10, 8)), "Q", "the stairs are at the back of the nave")
	assert_true(LillomonMaps.MAPS.catedral.npcs.is_empty(), "nobody stands in it")
	assert_eq(LillomonMaps.tile("mejorada", Vector2i(15, 22)), "D", "its door is in its front")
	assert_true(LillomonMaps.walkable("mejorada", Vector2i(15, 22)), "and a door that leads somewhere is walked into")
	assert_false(LillomonMaps.walkable("mejorada", Vector2i(14, 22)), "its wall is not")
	var floor := Vector2i(5, 5)
	assert_eq(LillomonMaps.tile("catedral", floor), "z")
	assert_false(LillomonMaps.encounter("catedral", floor, 0.0, 0.3).is_empty(), "creatures come out on its floor")
	assert_true(LillomonMaps.encounter("catedral", floor, 1.0 / 12.0, 0.3).is_empty(), "less often than in grass")
	assert_false(LillomonMaps.encounter("vega", Vector2i(6, 1), 0.0, 0.3).is_empty(), "and in the route's tall grass")
	assert_true(LillomonMaps.encounter("vega", Vector2i(2, 1), 0.0, 0.3).is_empty(), "not on its plain grass")
	assert_eq(LillomonMaps.finds("catedral").size(), 1, "something worth the walk lies in it")
	assert_ne(LillomonMaps.sign_at("catedral", Vector2i(2, 3)), "", "and a plaque tells what it is")


func test_a_ledge_is_jumped_down_and_never_climbed() -> void:
	var ledge := Vector2i(3, 18)
	assert_eq(LillomonMaps.tile("vega", ledge), LillomonMaps.LEDGE)
	assert_false(LillomonMaps.walkable("vega", ledge), "nobody stands on it")
	assert_true(LillomonMaps.can_step("vega", ledge + Vector2i.UP, ledge), "from above, down it goes")
	assert_eq(LillomonMaps.landing("vega", ledge), ledge + Vector2i.DOWN)
	assert_false(LillomonMaps.can_step("vega", ledge + Vector2i.DOWN, ledge), "from below it is a wall")
	assert_false(LillomonMaps.can_step("vega", Vector2i(7, 18), Vector2i(6, 18)), "and from its end too")
	var world := LillomonWorld.new()
	add_child_autofree(world)
	world.show_map("vega", ledge + Vector2i.UP)
	world.set_process(false)
	world._try_step(Vector2i.DOWN)
	assert_true(world.moving)
	assert_eq(world._stepping_to, ledge + Vector2i.DOWN, "one stride to the ground under it")
	world.show_map("vega", ledge + Vector2i.DOWN)
	world._try_step(Vector2i.UP)
	assert_false(world.moving, "and no way back up")


func test_the_grass_before_the_first_leader_holds_an_answer_to_her_team_and_a_sign_says_so() -> void:
	var hers: Array = LillomonMaps.npc("realsitio", "hilaria").team
	var answer := ""
	for species: String in LillomonMaps.MAPS.canada.wild:
		var beaten := 0
		for member: Array in hers:
			if LillomonElements.against(LillomonBestiary.SPECIES[species].element, LillomonBestiary.elements(member[0])) > 1.0:
				beaten += 1
		if beaten >= 2:
			answer = species
	assert_ne(answer, "", "one of La Cañada's common creatures beats two of her three")
	assert_gte(LillomonBestiary.SPECIES[answer].catch, 0.4, "and joins without a long fight")
	assert_gte(LillomonMaps.MAPS.canada.levels[1], LillomonMaps.LEADER_BASE - 2, "at a level near hers")
	var seen := 0
	for pick in 100:
		var met := LillomonMaps.encounter("canada", Vector2i(3, 9), 0.0, pick / 100.0)
		seen += 1 if met.get("species", "") == answer else 0
	assert_gte(seen, 30, "about one wild creature in three there is it")
	for language: String in ["es", "en"]:
		assert_true(str(LillomonTexts.WORDS[language].sign_canada).contains(LillomonBestiary.SPECIES[answer].name), "the sign names it")


func test_every_trainer_has_a_first_name_a_figure_and_a_portrait() -> void:
	for map: String in LillomonMaps.MAPS:
		for n: Dictionary in LillomonMaps.MAPS[map].npcs:
			if not n.has("team"):
				continue
			var key: String = "name_" + n.get("name", n.id)
			assert_eq(LillomonTexts.WORDS.es[key], LillomonTexts.WORDS.en[key], "%s goes by a name, not by a trade" % n.id)
			assert_true(ResourceLoader.exists("res://assets/actors/%s.png" % n.actor), "%s walks" % n.id)
			assert_true(ResourceLoader.exists("res://assets/trainers/%s.png" % n.get("figure", n.actor)), "%s stands behind their creature" % n.id)
			var faces := [n.id, n.get("name", ""), n.actor].filter(func(face: String) -> bool:
				return ResourceLoader.exists("res://assets/portraits/%s.png" % face))
			assert_false(faces.is_empty(), "%s speaks with a face" % n.id)


func test_an_art_pixel_is_a_whole_number_of_screen_pixels_on_every_screen() -> void:
	# [window, tile, screen pixels to one art pixel]
	var screens := [
		[Vector2(720, 1600), 16, 4], [Vector2(1080, 2400), 16, 6], [Vector2(540, 1200), 16, 3],
		[Vector2(720, 1600), 32, 2], [Vector2(1080, 2400), 32, 3], [Vector2(2400, 1080), 32, 3],
		[Vector2(1220, 2712), 32, 3], [Vector2(1260, 2800), 32, 4], [Vector2(1440, 3200), 32, 4],
		[Vector2(1600, 2560), 32, 4], [Vector2(2560, 1600), 32, 4], [Vector2(1920, 1080), 32, 3],
		[Vector2(1240, 1080), 32, 3], [Vector2(540, 1200), 32, 2], [Vector2(240, 320), 32, 1],
	]
	for screen: Array in screens:
		var stretch: float = minf(screen[0].x, screen[0].y) / 720.0
		var zoom := LillomonWorld.zoom_for(screen[0], screen[1])
		assert_almost_eq(zoom * stretch, float(screen[2]), 0.0001, "%s at %d px a tile" % [screen[0], screen[1]])
		var tile_across: float = zoom * screen[1]
		assert_between(tile_across, 48.0, 96.0, "a tile stays near its size on %s" % screen[0])
	assert_eq(LillomonWorld.zoom_for(Vector2(1080, 2400), 16), 4.0, "the 16-pixel world keeps the zoom it had")
	assert_eq(LillomonWorld.zoom_for(Vector2(720, 720), 16), 4.0)
	assert_eq(LillomonWorld.zoom_for(Vector2.ZERO, 16), 4.0, "no window yet, no division by zero")


func test_a_walking_sheet_gives_its_own_frame_size() -> void:
	var small := ImageTexture.create_from_image(Image.create_empty(64, 128, false, Image.FORMAT_RGBA8))
	var big := ImageTexture.create_from_image(Image.create_empty(128, 192, false, Image.FORMAT_RGBA8))
	assert_eq(LillomonWorld.frame_of(small), Vector2(16, 32))
	assert_eq(LillomonWorld.frame_of(big), Vector2(32, 48))
	for actor: String in ["chico", "chica", "rival", "madre"]:
		assert_eq(LillomonWorld.frame_of(load("res://assets/actors/%s.png" % actor)).x, float(LillomonTiles.SIZE), "%s is a tile wide" % actor)


func test_somebody_stands_by_their_feet_and_a_mark_sits_on_their_head_whatever_the_frame() -> void:
	var world := LillomonWorld.new()
	add_child_autofree(world)
	world.show_map("casco", Vector2i(12, 20))
	for id: String in ["revisor", "joven"]:
		world.add_person(id, id, Vector2i(9, 21) if id == "revisor" else Vector2i(14, 20), "down")
		var sprite: Sprite2D = world.people[id].sprite
		var figure := LillomonWorld.figure_of(sprite.texture)
		assert_eq(sprite.offset.y + figure.end.y, float(-LillomonWorld.FEET_UP * LillomonTiles.GRAIN), "%s: feet just above the foot of the tile" % id)
		world.mark(id, true)
		var mark: Sprite2D = world.people[id].mark
		var under := mark.position.y + mark.texture.get_height() / 2.0
		assert_eq(under - (sprite.offset.y + figure.position.y), float(LillomonWorld.MARK_OVER_HEAD * LillomonTiles.GRAIN), "%s: the mark rests on the head" % id)


func test_the_champion_s_house_in_the_casco_has_a_door_a_room_and_a_way_back() -> void:
	var door := Vector2i(3, 3)
	assert_eq(LillomonMaps.tile("casco", door), "D")
	var into := LillomonMaps.exit_at("casco", door)
	assert_eq(into.to, "luisin")
	assert_true(LillomonMaps.walkable("casco", door), "the door can be walked into")
	var mat := Vector2i(into.land[0], into.land[1])
	assert_eq(LillomonMaps.tile("luisin", mat), "g", "a mat inside the door")
	var size := LillomonMaps.size("luisin")
	for y in size.y:
		for x: int in [0, size.x - 1]:
			assert_eq(LillomonMaps.tile("luisin", Vector2i(x, y)), "N", "a wall on each side")
	for x in range(1, size.x - 1):
		assert_false(LillomonMaps.walkable("luisin", Vector2i(x, 1)), "the back wall and what stands on it are solid")
	var out := LillomonMaps.exit_at("luisin", mat + Vector2i.DOWN)
	assert_eq(out.to, "casco")
	assert_eq(Vector2i(out.land[0], out.land[1]), door + Vector2i.DOWN, "back on the doorstep")
	assert_true(LillomonMaps.walkable("casco", door + Vector2i.DOWN))
	var him := LillomonMaps.npc("luisin", "luisin")
	assert_true(LillomonMaps.walkable("luisin", Vector2i(him.at[0], him.at[1]) + Vector2i.DOWN), "he can be walked up to")
	for sign: Dictionary in LillomonMaps.MAPS.luisin.signs:
		assert_true(LillomonTexts.WORDS.es.has(sign.text) and LillomonTexts.WORDS.en.has(sign.text), sign.text)
	for letter: String in LillomonMaps.MAPS.luisin.looks:
		assert_true(LillomonTiles.TALL.has(letter), "%s is furniture the room re-dresses" % letter)
		assert_true(ResourceLoader.exists("res://assets/objects/%s.png" % LillomonMaps.look("luisin", letter, LillomonTiles.TALL[letter])))
	assert_eq(LillomonMaps.look("casa", "d", "bed"), "bed", "other rooms keep the usual furniture")


func test_the_champion_s_team_is_at_level_60_in_final_forms_and_covers_itself() -> void:
	var team := LillomonMaps.champion_team(LillomonMaps.npc("luisin", "luisin"))
	assert_eq(team.size(), 6)
	var elements := {}
	for m: LillomonMonster in team:
		assert_eq(m.level, 60, m.species)
		assert_eq(str(m.data().get("evolves", "")), "", "%s is a final form" % m.species)
		assert_eq(m.techniques().size(), LillomonTechniques.KNOWN, m.species)
		var hardest := 0
		for t: String in m.learnt():
			if LillomonTechniques.hits(t) and m.elements().has(LillomonTechniques.element(t)):
				hardest = maxi(hardest, LillomonTechniques.power(t, m.rank()))
		assert_true(m.techniques().any(func(t: String) -> bool:
			return m.elements().has(LillomonTechniques.element(t)) and LillomonTechniques.power(t, m.rank()) == hardest), "%s uses its hardest own hit" % m.species)
		for element: String in m.elements():
			elements[element] = true
	assert_gte(elements.size(), 8, "a varied team")
	assert_eq(LillomonMaps.CHAMPION_LEVEL, LillomonMonster.MAX_LEVEL, "the highest a player's creature reaches")
	for attacker: String in LillomonElements.BEATS:
		var answers := team.filter(func(m: LillomonMonster) -> bool:
			return LillomonElements.against(attacker, m.elements()) < 1.0)
		assert_false(answers.is_empty(), "somebody stands up to %s" % attacker)
	for map: String in LillomonMaps.MAPS:
		for n: Dictionary in LillomonMaps.MAPS[map].npcs:
			assert_false(n.has("champion") and n.has("team"), "the champion is nobody's route trainer")


func test_the_door_of_home_leads_into_a_room_with_walls_and_back_out() -> void:
	var door := Vector2i(4, 3)
	assert_eq(LillomonMaps.tile("valleaguado", door), "D")
	var into := LillomonMaps.exit_at("valleaguado", door)
	assert_eq(into.get("to", ""), "casa")
	assert_true(LillomonMaps.walkable("valleaguado", door), "nobody stands in the doorway")
	assert_true(LillomonMaps.walkable("valleaguado", door + Vector2i.DOWN))
	var rows := LillomonMaps.rows("casa")
	assert_eq(str(rows[1]).replace("Y", "").length() < str(rows[1]).length(), true, "its back wall is seen face on")
	for y in rows.size():
		assert_eq(str(rows[y])[0], "N", "a wall on its left")
		assert_eq(str(rows[y])[-1], "N", "and on its right")
	var mat := Vector2i(into.land[0], into.land[1])
	assert_eq(LillomonMaps.tile("casa", mat), "g", "the player comes in onto the mat")
	var out := LillomonMaps.exit_at("casa", mat + Vector2i.DOWN)
	assert_eq(out.get("to", ""), "valleaguado")
	assert_eq(Vector2i(out.land[0], out.land[1]), door + Vector2i.DOWN, "and goes out to the doorstep")
	assert_ne(LillomonMaps.sign_at("casa", Vector2i(8, 3)), "", "the bed has something to say")


func test_a_raised_bank_is_climbed_by_its_stairs_and_left_by_them_or_off_its_south_face() -> void:
	var top := Vector2i(5, 9)
	assert_eq(LillomonMaps.tile("vega", top), LillomonMaps.STAIRS)
	assert_eq(LillomonMaps.tile("vega", top + Vector2i.DOWN), LillomonMaps.STAIRS, "the stairs run down its face")
	assert_true(LillomonMaps.can_step("vega", top + Vector2i(0, 2), top + Vector2i.DOWN), "up the stairs")
	assert_true(LillomonMaps.can_step("vega", top, top + Vector2i.LEFT), "and onto the bank")
	assert_false(LillomonMaps.walkable("vega", Vector2i(3, 10)), "its earth face is a wall")
	assert_false(LillomonMaps.can_step("vega", Vector2i(10, 8), Vector2i(9, 8)), "nobody climbs its side")
	assert_false(LillomonMaps.can_step("vega", Vector2i(9, 8), Vector2i(10, 8)), "or steps off it")
	assert_false(LillomonMaps.can_step("vega", Vector2i(4, 5), Vector2i(4, 6)), "or walks onto it from behind")
	assert_true(LillomonMaps.can_step("vega", Vector2i(8, 9), Vector2i(8, 10)), "where the face is low, down it goes")
	assert_false(LillomonMaps.can_step("vega", Vector2i(8, 10), Vector2i(8, 9)), "and not back up")
	var find: Dictionary = LillomonMaps.finds("vega")[0]
	assert_eq(LillomonMaps.tile("vega", Vector2i(find.at[0], find.at[1])), LillomonMaps.BANK, "what lies on it is worth the climb")
	var path := Vector2i(5, 8)
	assert_eq(LillomonMaps.tile("vega", path), LillomonMaps.BANK_PATH, "a path runs along its top")
	assert_true(LillomonMaps.can_step("vega", top, path), "from the stairs")
	assert_true(LillomonMaps.can_step("vega", path, path + Vector2i.UP), "onto the lawn of the bank")
	assert_false(LillomonMaps.can_step("vega", Vector2i(5, 5), Vector2i(5, 6)), "and the path is as high as the bank")
	assert_eq(LillomonTiles.ground("vega", path), "sand")
	assert_eq(LillomonTiles.under("vega", path), "risco", "the bank is drawn under its path")
	assert_eq(LillomonTiles.under("vega", Vector2i(6, 8)), "risco", "and under what stands on it")
	assert_eq(LillomonTiles.under("vega", Vector2i(11, 8)), "", "low ground has nothing under it")


func test_both_languages_have_the_same_words() -> void:
	assert_eq(LillomonTexts.WORDS.es.keys(), LillomonTexts.WORDS.en.keys())
	for id in LillomonMaps.MAPS:
		assert_true(LillomonTexts.WORDS.es.has("map_" + id))
		for n in LillomonMaps.MAPS[id].npcs:
			assert_true(LillomonTexts.WORDS.es.has("name_" + n.get("name", n.id)), n.id)
			if n.has("team"):
				for key in [n.id, n.id + "_lost", n.id + "_after"]:
					assert_true(LillomonTexts.WORDS.es.has(key), key)
				for member in n.team:
					assert_true(LillomonBestiary.SPECIES.has(member[0]), n.id)
			elif not n.get("vet", false) and not n.has("shop") and not ["tere", "madre"].has(n.id):
				assert_true(LillomonTexts.WORDS.es.has(n.get("says", n.id)), n.id)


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
			assert_true(LillomonBestiary.SPECIES.has(species))


func test_a_rare_creature_comes_out_now_and_then() -> void:
	var grass := Vector2i(15, 9)
	assert_eq(LillomonMaps.encounter("granja", grass, 0.0, 0.5, 12, 99, 0.01).species, "chivasco")
	assert_ne(LillomonMaps.encounter("granja", grass, 0.0, 0.5, 12, 99, 0.5).species, "chivasco")
	assert_true(LillomonMaps.locals().has("lucerna"))
	for starter in LillomonBestiary.STARTERS:
		assert_false(LillomonMaps.locals().has(starter), "%s is only given" % starter)


func test_a_closed_road_has_a_guard_and_no_exit() -> void:
	var guards := 0
	for id in LillomonMaps.MAPS:
		for n in LillomonMaps.MAPS[id].npcs:
			if n.actor != "guardia":
				continue
			guards += 1
			for d in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
				assert_true(LillomonMaps.exit_at(id, Vector2i(n.at[0], n.at[1]) + d).is_empty(), "%s guards no way out" % n.id)
	assert_gt(guards, 3)


func test_every_named_building_has_its_picture() -> void:
	for id in LillomonMaps.MAPS:
		var found := LillomonTiles.buildings(id)
		for b in found:
			assert_true(ResourceLoader.exists(b.picture), "%s %s" % [id, b.picture])
		for spot in LillomonMaps.MAPS[id].pictures:
			var top_left := false
			for b in found:
				top_left = top_left or "%d,%d" % [b.at.x, b.at.y] == spot
			assert_true(top_left, "%s has no building at %s" % [id, spot])


func test_the_pass_and_the_resting_place_are_saved() -> void:
	var save := LillomonSave.new()
	save.party = [LillomonMonster.new("cangrillo", 9)]
	save.flags = {"rival": true, "rematch": true}
	save.stamps = ["pano"]
	save.rest("casco", Vector2i(22, 5))
	var back := LillomonSave.from_dict(save.to_dict())
	assert_eq(back.stamps, ["pano"])
	assert_eq(back.rest_map, "casco")
	assert_eq(back.rest_at, Vector2i(22, 5))
	assert_eq(back.goal()[0], "goal_mejorada")
	assert_eq(back.played, 0.0, "a new game has not been played")
	assert_true(back.champion_record.is_empty())
	save.played = 11530.7
	assert_true(save.note_champion_win(save.lineup()), "the first win over the champion is kept")
	save.played = 20000.0
	save.party = [LillomonMonster.new("ciguin", 30)]
	assert_false(save.note_champion_win(save.lineup()), "and no later one is written over it")
	back = LillomonSave.from_dict(save.to_dict())
	assert_eq(int(back.played), 20000, "the time played is saved with the game")
	assert_eq(back.champion_record, {"seconds": 11530, "team": [["cangrillo", 9]]}, "the record with it: when, and with whom")
	assert_eq(LillomonTexts.for_language("es").played(11530), "3 h 12 min")
	assert_eq(LillomonTexts.for_language("en").played(59), "0 min")
	assert_eq(LillomonTexts.for_language("es").played(725), "12 min")
	assert_true(LillomonSave.from_dict({"champion_record": {"seconds": 5, "team": [["nobody", 3], "x"]}}).champion_record.is_empty(), "a record of nobody is no record")
	var old := LillomonSave.from_dict({"version": 3, "party": [{"species": "cangrillo", "level": 6}], "map": "valleaguado", "x": 21, "y": 16,
		"flags": {"rival": true, "rematch": true}})
	assert_eq(old.stamps, [])
	assert_eq(old.rest_map, "")
	assert_eq(old.goal()[0], "goal_sanfer", "a save that ended the old beta is sent on")
	var lost := LillomonSave.from_dict({"version": 3, "party": [{"species": "cangrillo", "level": 6}], "map": "estacion", "x": 5, "y": 8})
	assert_true(LillomonMaps.walkable(lost.map, lost.at), "a place that is no longer ground is not kept")


func test_the_way_from_the_wetland_to_the_old_town_goes_through_the_port_quarter() -> void:
	var leads := func(from: String) -> Array:
		return LillomonMaps.MAPS[from].exits.map(func(e: Dictionary) -> String: return e.to)
	assert_true(leads.call("humedal").has("puerto"))
	assert_false(leads.call("humedal").has("casco"), "the old town is not next to the wetland")
	assert_true(leads.call("puerto").has("casco"))
	assert_true(leads.call("casco").has("puerto"))
	for e: Dictionary in LillomonMaps.MAPS.puerto.exits + LillomonMaps.MAPS.humedal.exits + LillomonMaps.MAPS.casco.exits:
		assert_true(LillomonMaps.walkable(e.to, Vector2i(e.land[0], e.land[1])), "%s lands on ground" % e.to)


func test_a_street_with_a_way_out_lets_the_player_out_by_its_whole_width() -> void:
	for map: String in LillomonMaps.MAPS:
		for e: Dictionary in LillomonMaps.MAPS[map].exits:
			var at := Vector2i(e.at[0], e.at[1])
			var size := LillomonMaps.size(map)
			if at.x != 0 and at.x != size.x - 1 and at.y != 0 and at.y != size.y - 1:
				continue
			var along := Vector2i.DOWN if at.x == 0 or at.x == size.x - 1 else Vector2i.RIGHT
			for beside in [at + along, at - along]:
				assert_false(LillomonMaps.closed_way(map, beside), "%s %s is shut beside a way out" % [map, beside])


func test_nobody_walks_out_of_sight_behind_a_tree_inside_a_map() -> void:
	for map: String in LillomonMaps.MAPS:
		var size := LillomonMaps.size(map)
		for y in size.y - 1:
			# The two outer columns are the wood round the map: half hidden there reads as "behind it".
			for x in range(2, size.x - 2):
				var at := Vector2i(x, y)
				if LillomonMaps.tile(map, at + Vector2i.DOWN) == "T":
					assert_false(LillomonMaps.walkable(map, at), "%s %s: a tree's crown would cover whoever stood there" % [map, at])
	for x in [2, 3, 6, 7, 10, 11, 17, 18, 21, 22, 25, 26]:
		assert_true(LillomonMaps.walkable("valleaguado", Vector2i(x, 16)), "the south path of Valleaguado is walked in full view")
		assert_false(LillomonMaps.walkable("valleaguado", Vector2i(x, 17)), "with a hedge under it, not a tree")



func test_every_place_has_a_spot_on_the_atlas_and_a_short_name() -> void:
	var taken := {}
	for map: String in LillomonMaps.MAPS:
		assert_true(LillomonAtlas.PLACES.has(map), "%s is on the atlas" % map)
		var place: Dictionary = LillomonAtlas.PLACES[map]
		if place.has("in"):
			assert_true(LillomonMaps.indoors(map), "%s is a room" % map)
			assert_true(LillomonAtlas.PLACES[LillomonAtlas.outdoors(map)].has("at"), "%s stands in a place under the sky" % map)
			assert_false(LillomonAtlas.way(map, LillomonAtlas.outdoors(map)).is_empty(), "and a way joins them")
			continue
		var spot := LillomonAtlas.spot(map)
		assert_true(Rect2i(Vector2i.ZERO, LillomonAtlas.SHEETS[LillomonAtlas.sheet_of(map)]).has_point(spot), "%s is on the sheet" % map)
		var where := [LillomonAtlas.sheet_of(map), spot]
		assert_false(taken.has(where), "%s has a spot of its own" % map)
		taken[where] = map
		for language in ["es", "en"]:
			assert_ne(LillomonTexts.for_language(language).t("short_" + map), "short_" + map, "%s has a short name in %s" % [map, language])
	for map: String in LillomonAtlas.PLACES:
		assert_true(LillomonMaps.MAPS.has(map), "%s exists" % map)
	for pair: Array in LillomonAtlasSheet.links():
		if LillomonAtlas.sheet_of(pair[0]) != LillomonAtlas.sheet_of(pair[1]):
			continue
		var apart := (LillomonAtlas.spot(pair[0]) - LillomonAtlas.spot(pair[1])).abs()
		assert_lte(maxi(apart.x, apart.y), 1, "%s and %s are neighbours on the sheet" % pair)
	for sheet in LillomonAtlas.SHEETS.size():
		for language in ["es", "en"]:
			assert_ne(LillomonTexts.for_language(language).t("atlas_sheet_%d" % sheet), "atlas_sheet_%d" % sheet, "sheet %d has a name in %s" % [sheet, language])


func test_a_way_to_another_sheet_leaves_a_place_on_the_side_it_really_does() -> void:
	for way: Array in [["ermita", "galiana", Vector2i.UP], ["galiana", "ermita", Vector2i.DOWN], ["albufera", "lago", Vector2i.LEFT], ["lago", "albufera", Vector2i.RIGHT]]:
		assert_eq(LillomonAtlasSheet.side(way[0], way[1]), way[2], "%s to %s" % [way[0], way[1]])
	for pair: Array in LillomonAtlasSheet.links():
		if LillomonAtlas.sheet_of(pair[0]) != LillomonAtlas.sheet_of(pair[1]):
			assert_eq(LillomonAtlasSheet.side(pair[0], pair[1]), -LillomonAtlasSheet.side(pair[1], pair[0]), "%s and %s point at each other" % pair)


func test_the_minimap_draws_every_place_whole_in_its_corner() -> void:
	var minimap := LillomonMinimap.new()
	add_child_autofree(minimap)
	for map: String in LillomonMaps.MAPS:
		minimap.show_place(map, Vector2i.ONE, {"map": "", "at": -Vector2i.ONE, "exits": []})
		assert_gte(minimap.cell(), LillomonMinimap.CELL_LEAST, map)
		if LillomonMaps.size(map).x * LillomonMinimap.CELL_LEAST <= LillomonMinimap.MOST.x:
			assert_lte(minimap.size.x, LillomonMinimap.MOST.x + LillomonMinimap.FRAME * 2.0, "%s fits across" % map)
		else:
			assert_eq(map, "alcala", "only the biggest town is wider than the corner's usual room")
			assert_eq(minimap.size.x, 70 * LillomonMinimap.CELL_LEAST + LillomonMinimap.FRAME * 2.0, "and by eighteen pixels, at the smallest tile")
		assert_lte(minimap.size.y, LillomonMinimap.MOST.y + LillomonMinimap.FRAME * 2.0, "%s fits down" % map)
		assert_eq(LillomonMinimap.ways_out(map).size(), LillomonMaps.MAPS[map].exits.size(), "%s: every way out is marked" % map)
	assert_eq(LillomonMinimap.ink("humedal", Vector2i(5, 7)), LillomonPalette.MAP_GROUND.water, "water is water")
	assert_eq(LillomonMinimap.ink("humedal", Vector2i(0, 0)), LillomonPalette.MAP_WOODS)
	assert_eq(LillomonMinimap.ink("casco", Vector2i(3, 2)), LillomonPalette.MAP_BUILDING)


func test_the_atlas_points_at_the_goal_from_anywhere() -> void:
	var save := LillomonSave.new()
	save.map = "casa"
	var from_home := LillomonAtlas.heading(save, "casa")
	assert_eq(from_home.map, "granja", "a new game is sent to the farm")
	assert_eq(from_home.exits, [Vector2i(4, 7)], "by the door of home")
	assert_eq(LillomonAtlas.heading(save, "granja").at, Vector2i(14, 4), "and at the farm, to Aunt Tere")
	assert_eq(LillomonAtlas.heading(save, "granja").exits, [])
	save.party = [LillomonMonster.new("cangrillo", 9)]
	save.flags["rival"] = true
	save.captures = LillomonSave.CAPTURES_FOR_RIVAL
	var to_rival := LillomonAtlas.heading(save, "casco")
	assert_eq(to_rival.map, "estacion")
	for at: Vector2i in to_rival.exits:
		assert_eq(LillomonMaps.exit_at("casco", at).to, "valleaguado", "the station is past Valleaguado")
	assert_gt(to_rival.exits.size(), 0)
	for key: String in LillomonAtlas.GOALS:
		var goal: Array = LillomonAtlas.GOALS[key]
		assert_true(LillomonMaps.MAPS.has(goal[0]), key)
		assert_ne(LillomonTexts.for_language("es").t(key), key, "%s is a goal the game writes" % key)
		if not goal[1].is_empty():
			var who := LillomonMaps.npc_at(goal[0], Vector2i(goal[1][0], goal[1][1]))
			assert_true(not who.is_empty() or key == "goal_rival", "%s: somebody stands there" % key)


func test_the_atlas_shows_only_the_places_a_game_has_been_to() -> void:
	var save := LillomonSave.new()
	assert_eq(LillomonAtlas.known(save).keys(), ["granja"], "a new game knows only where it is")
	save.flags[LillomonAtlas.SEEN + "casa"] = true
	save.flags[LillomonAtlas.SEEN + "valleaguado"] = true
	assert_true(LillomonAtlas.known(save).has("valleaguado"))
	assert_false(LillomonAtlas.known(save).has("casco"))
	save.party = [LillomonMonster.new("cangrillo", 5)]
	save.map = "valleaguado"
	assert_false(LillomonAtlas.known(save).has("humedal"), "a game that keeps its places is not given the way from the farm")
	var old := LillomonSave.new()
	old.party = [LillomonMonster.new("cangrillo", 12)]
	old.map = "vega"
	old.stamps = ["pano"]
	var known := LillomonAtlas.known(old)
	for map: String in ["granja", "humedal", "puerto", "casco", "valleaguado", "estacion", "canada", "realsitio", "vega"]:
		assert_true(known.has(map), "a game from before places were kept has passed through %s" % map)
	assert_false(known.has("luisin"), "and not through a house off the way")


## True for a tile a game can be on: ground to walk, or the water of a map that is only come to
## with the boat.
func _stood_on(map: String, at: Vector2i) -> bool:
	return LillomonMaps.walkable(map, at) or (LillomonMaps.sailed(map) and LillomonMaps.tile(map, at) == "w" and LillomonMaps.npc_at(map, at).is_empty())


## Every place a game can stand on when the only obstacles that open are those `opens` says yes to, by none of
## the ways that open late.
func _reached(opens: Callable) -> Dictionary:
	var blocked := {}
	for id: String in LillomonMaps.MAPS:
		for o: Dictionary in LillomonMaps.obstacles(id):
			if not opens.call(o):
				blocked[[id, Vector2i(o.at[0], o.at[1])]] = true
	var seen := {}
	var queue := [[LillomonMaps.START_MAP, LillomonMaps.START]]
	seen[queue[0]] = true
	while not queue.is_empty():
		var here: Array = queue.pop_back()
		var exit := LillomonMaps.exit_at(here[0], here[1])
		var nexts := []
		if not exit.is_empty() and not exit.get("late", false):
			nexts.append([exit.to, Vector2i(exit.land[0], exit.land[1])])
		for d in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			if _stood_on(here[0], here[1] + d):
				nexts.append([here[0], here[1] + d])
		for n in nexts:
			if not seen.has(n) and not blocked.has(n):
				seen[n] = true
				queue.append(n)
	return seen


func test_every_stamp_is_reached_by_any_starter_alone() -> void:
	var leaders := []
	for id: String in LillomonMaps.MAPS:
		for n: Dictionary in LillomonMaps.MAPS[id].npcs:
			if n.has("stamp"):
				leaders.append([id, n])
	assert_gte(leaders.size(), 2)
	for starter: String in LillomonBestiary.STARTERS:
		var alone := [LillomonMonster.new(starter, LillomonMaps.LEADER_BASE)]
		var seen := _reached(func(o: Dictionary) -> bool: return o.has("item") or not LillomonField.openers(alone, o).is_empty())
		for leader: Array in leaders:
			var by := false
			for d in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
				by = by or seen.has([leader[0], Vector2i(leader[1].at[0], leader[1].at[1]) + d])
			assert_true(by, "%s alone gets to %s" % [starter, leader[1].id])
		for id: String in LillomonMaps.MAPS:
			if not LillomonMaps.closed(id):
				continue
			var breath := 0
			for o: Dictionary in LillomonMaps.obstacles(id):
				var options := LillomonField.openers(alone, o)
				if not options.is_empty():
					breath += int(options[0].cost)
			assert_lte(breath, alone[0].max_aliento(), "%s has breath for all it can open in %s without leaving" % [starter, id])


func test_a_closed_room_is_never_a_trap() -> void:
	var elements := {}
	for t: String in LillomonTechniques.FAMILIES:
		elements[LillomonTechniques.element(t)] = true
	var rooms := 0
	for id: String in LillomonMaps.MAPS:
		for o: Dictionary in LillomonMaps.obstacles(id):
			for e: String in o.get("elements", []):
				assert_true(elements.has(e), "%s asks for %s, an element some technique has" % [o.id, e])
			for language: String in ["es", "en"]:
				for part: String in ["_face", "_hint", "_strength", "_opened"]:
					assert_ne(LillomonTexts.for_language(language).t(o.kind + part), o.kind + part, "%s%s in %s" % [o.kind, part, language])
		if not LillomonMaps.closed(id):
			continue
		rooms += 1
		var map: Dictionary = LillomonMaps.MAPS[id]
		assert_true(map.wild.is_empty() and map.night.is_empty(), "%s has no fights to wear a team down" % id)
		var far := str(map.get("crossed", ""))
		var ways: Array = map.exits.map(func(e: Dictionary) -> String: return e.to)
		assert_true(ways.has(far), "%s leads to its far side" % id)
		assert_gte(ways.size(), 2)
		assert_true(LillomonMaps.MAPS[far].exits.any(func(e: Dictionary) -> bool: return e.to == id), "and the far side leads back into %s" % id)
		var nothing := _reached(func(_o: Dictionary) -> bool: return false)
		var way_in: Dictionary = map.exits.filter(func(e: Dictionary) -> bool: return e.to != far)[0]
		var back: Dictionary = LillomonMaps.exit_at(way_in.to, Vector2i(way_in.land[0], way_in.land[1]))
		for other: Dictionary in LillomonMaps.MAPS[way_in.to].exits:
			if other.to == id:
				back = other
		assert_true(nothing.has([id, Vector2i(back.land[0], back.land[1])]), "%s is walked into" % id)
		assert_true(nothing.has([id, Vector2i(way_in.at[0], way_in.at[1])]), "and out of again with nothing opened")
	assert_gte(rooms, 1)
	var save := LillomonSave.new()
	save.party = [LillomonMonster.new("cangrillo", 12)]
	save.party[0].aliento = 3
	save.flags[LillomonMaps.OPENED + "bidon_cripta_1"] = true
	for i in 40:
		LillomonField.walked(save, "cripta")
	assert_eq(save.party[0].aliento, 3, "no breath comes back by walking in a closed room")
	for i in 8:
		LillomonField.walked(save, "catedral")
	assert_eq(save.party[0].aliento, 5, "it does outside")
	assert_false(LillomonField.left(save, "catedral", "cripta"), "going in moves nothing")
	assert_true(LillomonField.left(save, "cripta", "catedral"), "leaving by the way in puts everything back")
	assert_false(save.flags.has(LillomonMaps.OPENED + "bidon_cripta_1"))
	assert_false(LillomonField.left(save, "cripta", "catedral"), "with nothing moved there is nothing to tell")
	save.flags[LillomonMaps.OPENED + "bidon_cripta_1"] = true
	assert_false(LillomonField.left(save, "cripta", "taller"), "crossing it keeps it open")
	assert_true(save.flags.get(LillomonMaps.CROSSED + "cripta", false))
	assert_false(LillomonField.left(save, "cripta", "catedral"), "for good")
	assert_true(save.flags.get(LillomonMaps.OPENED + "bidon_cripta_1", false))
	assert_true(LillomonSave.from_dict(save.to_dict()).flags.get(LillomonMaps.CROSSED + "cripta", false), "and it is saved")


func test_the_iron_bridge_opens_with_the_second_stamp_and_leads_to_torrejon_and_its_park() -> void:
	var north := LillomonMaps.exit_at("lagunas", Vector2i(20, 0))
	assert_eq(north.get("to", ""), "puente")
	assert_false(LillomonMaps.exit_open(north, ["pano"]), "the first stamp is not enough")
	assert_true(LillomonMaps.exit_open(north, ["pano", "chatarra"]))
	for language: String in ["es", "en"]:
		assert_ne(LillomonTexts.for_language(language).t(north.notice), north.notice, "the notice that turns back has its words in " + language)
	assert_eq(LillomonAtlas.way("lagunas", "parque"), ["lagunas", "puente", "torrejon", "torrejon_este", "parque"])
	for map: String in ["puente", "torrejon", "torrejon_este", "torrejon_oeste", "parque"]:
		for e: Dictionary in LillomonMaps.MAPS[map].exits:
			assert_true(not e.has("stamp") or e.to in ["avalon", "garena"], "past the bridge only the road north and the bike lane ask for a stamp")
			assert_true(LillomonMaps.MAPS[e.to].exits.any(func(back: Dictionary) -> bool: return back.to == map), "%s and %s are joined both ways" % [map, e.to])
	var town: Array = LillomonMaps.MAPS.torrejon.npcs
	assert_true(town.any(func(n: Dictionary) -> bool: return n.get("vet", false)) and town.any(func(n: Dictionary) -> bool: return n.has("shop")), "Torrejón has a vet and a shop")
	var leader := LillomonMaps.npc("parque", "maximo")
	assert_eq([leader.stamp, leader.scene, leader.needs], ["maqueta", "maqueta", ["jardinera", "guarda_parque"]])
	var team := LillomonMaps.leader_team(leader.team, 2)
	assert_eq(int(team.back()[1]), LillomonMaps.LEADER_BASE + 2 * LillomonMaps.LEADER_STEP, "his strongest stands two steps over the first leader's")
	assert_gte(team.filter(func(m: Array) -> bool: return LillomonBestiary.elements(m[0]).has("roca")).size(), 2, "a team of rock")
	for letter: String in LillomonMaps.MAPS.parque.looks:
		assert_true(ResourceLoader.exists("res://assets/objects/%s.png" % LillomonMaps.MAPS.parque.looks[letter]), "the park's %s is drawn" % letter)


func test_a_side_reward_opens_only_for_a_last_form_s_own_technique() -> void:
	var sides := 0
	for map: String in LillomonMaps.MAPS:
		for o: Dictionary in LillomonMaps.obstacles(map):
			if not o.has("techniques"):
				continue
			sides += 1
			for t: String in o.techniques:
				assert_ne(str(LillomonTechniques.FAMILIES[t].get("of", "")), "", "%s names only techniques that are one species' own" % o.id)
				var owner := LillomonMonster.new(str(LillomonTechniques.FAMILIES[t].of), 40)
				assert_eq(LillomonField.openers([owner], o).map(func(option: Dictionary) -> String: return option.technique), [t], "%s opens %s" % [owner.species, o.id])
			for starter: String in LillomonBestiary.STARTERS:
				var grown := LillomonMonster.new(LillomonBestiary.grown(starter, 25), 25)
				assert_true(LillomonField.openers([grown], o).is_empty(), "%s at 25 does not open %s, whatever its element" % [grown.species, o.id])
			var nobody := _reached(func(other: Dictionary) -> bool: return not other.has("techniques"))
			for n: Dictionary in LillomonMaps.MAPS[map].npcs:
				if n.has("team"):
					var by := false
					for d in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
						by = by or nobody.has([map, Vector2i(n.at[0], n.at[1]) + d])
					assert_true(by, "%s is met without opening %s" % [n.id, o.id])
			var behind := 0
			for f: Dictionary in LillomonMaps.finds(map):
				if not nobody.has([map, Vector2i(f.at[0], f.at[1])]):
					behind += 1
			assert_gte(behind, 1, "something lies behind %s" % o.id)
	assert_eq(sides, 13)
	var rival := LillomonMaps.npc("puente", "izan_puente")
	for starter: String in LillomonBestiary.STARTERS:
		var team: Array = load("res://main.gd").team_of(rival, starter)
		assert_eq(team.size(), 3)
		assert_eq(LillomonBestiary.base_of(team.back()[0]), LillomonBestiary.rival_of(starter), "Izan still brings the creature he chose against %s" % starter)
		assert_eq(int(team.back()[1]), int(rival.rival))
	assert_eq(load("res://main.gd").team_of(LillomonMaps.npc("parque", "jardinera"), "chispin"), LillomonMaps.npc("parque", "jardinera").team, "anybody else brings the team written")


func test_no_line_of_creatures_is_carried_by_two_of_the_children_and_the_four_friends() -> void:
	var whose := {}
	for id: String in LillomonMaps.graded():
		var first: Array = LillomonTrials.person(id).team
		assert_true(LillomonGang.BACK.has(id), "%s comes back" % id)
		var star: Array = [[LillomonGang.STARS[id]]] if LillomonGang.STARS.has(id) else []
		for member: Array in first + LillomonGang.BACK[id] + LillomonJousts.knight(id).team + star:
			var line: String = LillomonBestiary.base_of(member[0])
			assert_eq(whose.get(line, id), id, "the line of %s is carried by one of them alone" % member[0])
			whose[line] = id
	for id: String in LillomonGang.FRIENDS:
		for member: Array in LillomonGang.FRIENDS[id]:
			var line: String = LillomonBestiary.base_of(member[0])
			assert_eq(whose.get(line, id), id, "the line of %s is carried by one of them alone" % member[0])
			whose[line] = id


func test_the_special_trainers_fight_at_a_leader_s_grade() -> void:
	var where := {"gabriel": "estacion", "adela": "puerto", "bruno": "casco", "emma": "valleaguado", "amaya": "trebol", "ruben": "realsitio", "arturo": "chalet"}
	assert_eq(LillomonMaps.graded(), where.keys(), "in the order of the maps")
	var gang: Array = LillomonMaps.graded()
	gang.sort()
	assert_eq(gang, ["adela", "amaya", "arturo", "bruno", "emma", "gabriel", "ruben"])
	var game: Script = load("res://main.gd")
	var stars := {}
	for id: String in where:
		var who := LillomonMaps.npc(where[id], id)
		assert_false(who.is_empty(), "%s is in %s" % [id, where[id]])
		assert_false(who.has("stamp") or who.has("needs"), "%s gives no stamp and shuts no way" % id)
		assert_true(LillomonMaps.trainers().has(id), "and asks for a rematch like any trainer")
		var star: String = LillomonBestiary.base_of(who.team.back()[0])
		assert_true((LillomonBestiary.STARTERS + LillomonBestiary.FORMER_STARTERS + ["patty"]).has(star), "%s's strongest is a first creature, or the rabbit that lives nowhere" % id)
		assert_eq(star == "patty", id == "adela", "the rabbit is hers alone")
		assert_false(stars.has(star), "and nobody else's")
		stars[star] = id
		for stamps: int in ([6, 7] if id == "arturo" else [0, 1, 3]):
			var team: Array = game.challenge_team(who, "cangrillo", stamps, "normal")
			assert_eq(team.size(), 4 - (int(who.get("spares", 0)) if stamps == 0 else 0), "%s leaves one at home only while the player has no stamp" % id)
			assert_eq(int(team.back()[1]), LillomonMaps.LEADER_BASE + LillomonMaps.LEADER_STEP * stamps + game.GRADE_OVER, "%s stands with the leader of the moment with %d stamps" % [id, stamps])
			assert_eq(LillomonBestiary.base_of(team.back()[0]), star, "its star grown to that level")
			var planned := 0
			var crafty := false
			for member: Array in team:
				var m: LillomonMonster = game.with_plan(LillomonMonster.new(member[0], member[1]), member[2])
				if member[2].is_empty():
					continue
				planned += 1
				assert_eq(m.techniques(), member[2], "%s's %s fights with what was planned for it" % [id, member[0]])
				crafty = crafty or m.techniques().any(func(t: String) -> bool: return not LillomonTechniques.hits(t) or LillomonTechniques.is_support(t))
			assert_gte(planned, 2)
			assert_true(crafty, "part of %s's plan is not a plain hit" % id)
		assert_eq(who.get("spares", 0), 1 if id in ["amaya", "ruben"] else 0, "the two of San Fernando hold one back")
		assert_eq(game.challenge_team(who, "cangrillo", 0, "easy").back()[1], LillomonMaps.LEADER_BASE + game.GRADE_OVER - 1, "one level less on easy, as a leader")
		for language: String in ["es", "en"]:
			var texts := LillomonTexts.for_language(language)
			for part: String in ["", "_no", "_lost", "_won", "_after", "_rematch"]:
				assert_false(texts.lines(id + part).is_empty(), "%s%s in %s" % [id, part, language])
	assert_eq(game.with_plan(LillomonMonster.new("ciguin", 3), ["destello", "soplido"]).techniques(), LillomonMonster.new("ciguin", 3).techniques(),
		"a plan the creature has not learnt leaves it as it was")


func test_the_cliff_is_reached_through_el_avalon_and_the_bridge_home_opens_with_its_stamp() -> void:
	for x: int in [21, 22]:
		var north := LillomonMaps.exit_at("torrejon", Vector2i(x, 0))
		assert_eq(north.get("to", ""), "avalon")
		assert_false(LillomonMaps.exit_open(north, ["pano", "chatarra"]), "the road north asks for the third stamp")
		assert_true(LillomonMaps.exit_open(north, ["pano", "chatarra", "maqueta"]))
	assert_eq(LillomonAtlas.way("torrejon", "control"), ["torrejon", "avalon", "paracuellos", "control"])
	assert_eq(LillomonAtlas.way("paracuellos", "estacion"), ["paracuellos", "cuesta", "berrocales", "estacion"], "the way down the cliff ends at home")
	var three := ["pano", "chatarra", "maqueta"]
	var gated := [LillomonMaps.exit_at("paracuellos", Vector2i(8, 22)), LillomonMaps.exit_at("paracuellos", Vector2i(9, 22)),
		LillomonMaps.exit_at("estacion", Vector2i(21, 4)), LillomonMaps.exit_at("berrocales", Vector2i(0, 13)), LillomonMaps.exit_at("berrocales", Vector2i(0, 14))]
	for e: Dictionary in gated:
		assert_false(e.is_empty())
		assert_false(LillomonMaps.exit_open(e, three), "the way to %s waits for the fourth stamp" % e.to)
		assert_true(LillomonMaps.exit_open(e, three + ["cantil"]))
		for language: String in ["es", "en"]:
			assert_ne(LillomonTexts.for_language(language).t(e.notice), e.notice)
	assert_true(LillomonMaps.npc("estacion", "guardia_puente").is_empty(), "nobody keeps the Viveros bridge shut any more")
	var amparo := LillomonMaps.npc("control", "amparo")
	assert_eq(amparo.stamp, "cantil")
	assert_eq(amparo.key, "bici")
	assert_eq(amparo.needs, ["becario", "senalera"])
	var team := LillomonMaps.leader_team(amparo.team, 3)
	assert_eq(team.size(), 4)
	assert_eq(int(team.back()[1]), LillomonMaps.LEADER_BASE + LillomonMaps.LEADER_STEP * 3)
	assert_eq(LillomonBestiary.SPECIES[team.back()[0]].element, "viento", "her strongest is of the wind")
	for map: String in ["avalon", "cuesta", "berrocales"]:
		assert_gt(LillomonMaps.MAPS[map].wild.size(), 2, "%s has grass with something in it" % map)
	assert_false(LillomonMaps.npc("cuesta", "izan_cuesta").is_empty(), "Izan waits half-way down")


func test_a_leader_and_a_trainer_of_a_leader_s_grade_carry_a_mark_of_their_own_shape() -> void:
	var game: Script = load("res://main.gd")
	assert_eq(game.mark_of(LillomonMaps.npc("realsitio", "hilaria")), "leader")
	assert_eq(game.mark_of(LillomonMaps.npc("trebol", "amaya")), "grade")
	assert_eq(game.mark_of(LillomonMaps.npc("puerto", "pescador")), "")
	var world := LillomonWorld.new()
	add_child_autofree(world)
	world.show_map("puerto", Vector2i(12, 12))
	var plain: Texture2D = world._fight_mark()
	var shapes := {}
	for kind: String in ["", "grade", "leader"]:
		var art: Image = world._fight_mark(kind).get_image()
		var outline := []
		for y in art.get_height():
			outline.append(art.get_used_rect().size.x if y == 0 else range(art.get_width()).filter(func(x: int) -> bool: return art.get_pixel(x, y).a > 0.5).size())
		assert_false(shapes.has(outline), "the mark of '%s' has a shape no other has" % kind)
		shapes[outline] = kind
	assert_gt(world._fight_mark("grade").get_height(), plain.get_height(), "the star stands over the bubble")
	assert_gt(world._fight_mark("leader").get_height(), plain.get_height(), "and so does the crown")
	for id: String in ["adela"]:
		var who := LillomonMaps.npc("puerto", id)
		world.mark(id, true, game.mark_of(who))
		var sprite: Sprite2D = world.people[id].sprite
		var mark: Sprite2D = world.people[id].mark
		assert_eq(mark.texture, world._fight_mark("grade"))
		var under := mark.position.y + mark.texture.get_height() / 2.0
		assert_eq(under - (sprite.offset.y + LillomonWorld.figure_of(sprite.texture).position.y), float(LillomonWorld.MARK_OVER_HEAD * LillomonTiles.GRAIN),
			"the mark rests over the top of %s's picture, stick and all" % id)
		world.mark(id, true, "")
		assert_eq(world.people[id].mark.texture, plain, "asked for the plain one, it changes")


func test_the_goal_is_never_pointed_at_through_a_way_the_game_s_stamps_do_not_open() -> void:
	for held: Array in [[], ["pano"], ["pano", "chatarra"], ["pano", "chatarra", "maqueta"], ["pano", "chatarra", "maqueta", "cantil"]]:
		var save := LillomonSave.new()
		save.party = [LillomonMonster.new("chispin", 5)]
		save.stamps = held.duplicate()
		save.flags = {"rival": true, "rematch": true, "sanfer": true}
		for map: String in LillomonMaps.MAPS:
			for exit_at: Vector2i in LillomonAtlas.heading(save, map).exits:
				assert_true(LillomonMaps.exit_open(LillomonMaps.exit_at(map, exit_at), held), "with %d stamps, from %s the goal is not shown through a shut way" % [held.size(), map])
	assert_eq(LillomonAtlas.way("estacion", "torrejon", ["pano", "chatarra"]), ["estacion", "canada", "realsitio", "vega", "lagunas", "puente", "torrejon"],
		"with two stamps the way to Torrejón is the southern one")
	var old := LillomonSave.new()
	old.party = [LillomonMonster.new("chispin", 20)]
	old.stamps = ["pano", "chatarra"]
	old.map = "parque"
	var known := LillomonAtlas.known(old)
	for never: String in ["berrocales", "cuesta", "paracuellos", "avalon"]:
		assert_false(known.has(never), "a game from before places were kept has not been to %s" % never)
	var done := LillomonSave.new()
	done.party = [LillomonMonster.new("chispin", 25)]
	done.stamps = ["pano", "chatarra", "maqueta", "cantil"]
	done.flags = {LillomonAtlas.SEEN + "berrocales": true}
	assert_eq(LillomonAtlas.heading(done, "berrocales").exits, [Vector2i(0, 13), Vector2i(0, 14)], "with the four, the mark at the riverside points over the bridge home")
	var mended := LillomonSave.new()
	mended.party = [LillomonMonster.new("chispin", 25)]
	mended.flags = {"rival": true, "beat_amparo": true}
	assert_true(mended.mend())
	assert_true(mended.flags.get("has_bici", false), "a game that had beaten her without the bike gets it")


func test_alcala_is_reached_by_bike_and_its_galleries_only_with_the_lantern() -> void:
	var four := ["pano", "chatarra", "maqueta", "cantil"]
	var lane := LillomonMaps.exit_at("torrejon_este", Vector2i(33, 8))
	assert_eq(lane.get("to", ""), "garena")
	assert_false(LillomonMaps.exit_open(lane, ["pano", "chatarra", "maqueta"]), "the lane asks for the bike, which comes with the fourth stamp")
	assert_true(LillomonMaps.exit_open(lane, four))
	assert_eq(LillomonAtlas.way("torrejon", "claustro", four), ["torrejon", "torrejon_este", "garena", "alcala", "claustro"])
	assert_true(LillomonAtlas.way("torrejon", "galerias", four).is_empty(), "the galleries cannot be entered any other way")
	assert_eq(LillomonAtlas.way("alcala", "galerias", four + ["claustro"]), ["alcala", "complutum", "galerias"])
	assert_true(LillomonMaps.indoors("galerias") and LillomonMaps.dark("galerias"))
	assert_false(LillomonMaps.dark("complutum"))
	var fulgencio := LillomonMaps.npc("claustro", "fulgencio")
	assert_eq(fulgencio.stamp, "claustro")
	assert_eq(fulgencio.key, "linterna")
	assert_eq(fulgencio.needs, ["opositor", "doctoranda"])
	var team := LillomonMaps.leader_team(fulgencio.team, 4)
	assert_eq(team.size(), 4)
	assert_eq(int(team.back()[1]), LillomonMaps.LEADER_BASE + LillomonMaps.LEADER_STEP * 4)
	assert_true(LillomonBestiary.elements(team.back()[0]).has("luz"), "his strongest is of the light")
	for o: Array in [["complutum", "candado_complutum", "bidoncol"], ["galerias", "candado_galerias", "lagarrisco"], ["galerias", "zanja_galerias", "barrizal"], ["claustro", "brasero_claustro", "cabrasa"]]:
		var obstacle: Dictionary = LillomonMaps.obstacles(o[0]).filter(func(x: Dictionary) -> bool: return x.id == o[1])[0]
		assert_false(LillomonField.openers([LillomonMonster.new(o[2], 24)], obstacle).is_empty(), "%s opens %s" % [o[2], o[1]])
	assert_false(LillomonMaps.npc("alcala", "izan_alcala").is_empty(), "Izan waits under the arcades")
	assert_eq(LillomonAtlas.sheet_of("alcala"), 1)
	assert_eq(LillomonAtlas.sheet_of("galerias"), 1, "a room is on the sheet of its place")
	assert_eq(LillomonAtlas.sheet_of("torrejon"), 0)


func test_los_santos_lies_past_the_galleries_and_its_river_is_fished() -> void:
	var five := ["pano", "chatarra", "maqueta", "cantil", "claustro"]
	assert_eq(LillomonAtlas.way("complutum", "yeseria", five), ["complutum", "galerias", "cerros", "villalbilla", "carcavas", "lossantos", "yeseria"])
	assert_true(LillomonAtlas.way("complutum", "cerros", ["pano", "chatarra", "maqueta", "cantil"]).is_empty(), "the hills are reached only through the galleries")
	var casimiro := LillomonMaps.npc("yeseria", "casimiro")
	assert_eq(casimiro.stamp, "yeso")
	assert_eq(casimiro.key, "cana")
	assert_eq(casimiro.needs, ["peon", "enlucidora"])
	var team: Array = load("res://main.gd").challenge_team(casimiro, "chispin", 5, "normal")
	assert_eq(team.map(func(member: Array) -> String: return member[0]), ["yesin", "barrizal", "raposin", "espartin", "alpargaton"], "five different creatures")
	assert_eq(int(team.back()[1]), LillomonMaps.LEADER_BASE + LillomonMaps.LEADER_STEP * 5 + int(casimiro.harder.normal.levels))
	for o: Array in [["zanja_carcavas", "barrizal"], ["zanja_carcavas", "lagarrisco"], ["secano_carcavas", "anadon"], ["secano_carcavas", "erizal"]]:
		var obstacle: Dictionary = LillomonMaps.obstacles("carcavas").filter(func(x: Dictionary) -> bool: return x.id == o[0])[0]
		assert_false(LillomonField.openers([LillomonMonster.new(o[1], 27)], obstacle).is_empty(), "%s opens %s" % [o[1], o[0]])
	assert_true(LillomonMaps.pale("carcavas"), "the gullies are white")
	assert_false(LillomonMaps.pale("cerros"))
	for x: int in [11, 12]:
		var north := LillomonMaps.exit_at("ermita", Vector2i(x, 0))
		assert_eq(north.get("to", ""), "galiana")
		assert_false(LillomonMaps.exit_open(north, five), "the bridge asks for the sixth stamp")
		assert_true(LillomonMaps.exit_open(north, five + ["yeso"]))
	assert_eq(LillomonAtlas.sheet_of("lossantos"), 2)
	assert_eq(LillomonAtlas.sheet_of("yeseria"), 2)
	assert_true(LillomonMaps.fished("ermita"))
	assert_false(LillomonMaps.fished("humedal"), "water with nothing written for it holds nothing")
	assert_true(LillomonMaps.cast("humedal", 0.0, 0.0).is_empty())
	assert_true(LillomonMaps.cast("ermita", 1.0 / LillomonMaps.BITE_ONE_IN, 0.0).is_empty(), "a cast may bring nothing")
	var fish: Dictionary = LillomonMaps.MAPS.ermita.fish
	for pick: float in [0.0, 0.3, 0.6, 0.99]:
		var bite := LillomonMaps.cast("ermita", 0.0, pick)
		assert_true(fish.wild.has(bite.species), "what bites is one of the river's")
		assert_between(int(bite.level), int(fish.levels[0]), int(fish.levels[1]))
		assert_true(LillomonBestiary.SPECIES.has(bite.species))
	assert_eq(int(LillomonMaps.cast("ermita", 0.0, 0.5, 1.0, 10).level), 9, "never above the level under the player's strongest")


## A pair of terraced houses has its doors on these tiles, whatever its rows say.
const TERRACE_DOORS := [1, 4]


func test_nothing_stands_before_a_door() -> void:
	var doors := 0
	for map: String in LillomonMaps.MAPS:
		var size := LillomonMaps.size(map)
		var before := {}
		for y in size.y - 1:
			for x in size.x:
				if LillomonMaps.tile(map, Vector2i(x, y)) == "D":
					before[Vector2i(x, y + 1)] = true
		for b: Dictionary in LillomonTiles.buildings(map):
			if b.picture.get_file().begins_with("adosados"):
				for t: int in TERRACE_DOORS:
					before[b.at + Vector2i(t, b.size.y)] = true
		doors += before.size()
		for at: Vector2i in before:
			assert_true(LillomonMaps.WALKABLE.contains(LillomonMaps.tile(map, at)), "%s: '%s' at %s stands before a door" % [map, LillomonMaps.tile(map, at), at])
			for kind: String in ["finds", "obstacles"]:
				for thing: Dictionary in LillomonMaps.MAPS[map].get(kind, []):
					assert_ne(Vector2i(thing.at[0], thing.at[1]), at, "%s: %s lies before a door" % [map, thing.id])
	assert_gt(doors, 150, "every door of every map")


func test_every_sign_can_be_faced_from_somewhere() -> void:
	for map: String in LillomonMaps.MAPS:
		for sign: Dictionary in LillomonMaps.MAPS[map].get("signs", []):
			var at := Vector2i(sign.at[0], sign.at[1])
			var faced := false
			for side: Vector2i in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
				faced = faced or LillomonMaps.walkable(map, at + side)
			assert_true(faced, "%s in %s has ground beside it to read it from" % [sign.text, map])


func test_meco_lies_a_long_walk_past_its_own_station() -> void:
	var six := ["pano", "chatarra", "maqueta", "cantil", "claustro", "yeso"]
	assert_eq(LillomonAtlas.way("ermita", "tahona", six), ["ermita", "galiana", "apeadero", "llanos", "meco", "tahona"])
	assert_true(LillomonAtlas.way("ermita", "galiana", six.slice(0, 5)).is_empty(), "the drove road is reached only over the bridge, with the sixth stamp")
	assert_eq(LillomonMaps.size("llanos").x, 60, "the plain is the widest place of the game")
	var told := LillomonTexts.new()
	told.language = "es"
	var boards: Array = LillomonMaps.MAPS.llanos.signs.filter(func(sign: Dictionary) -> bool: return str(sign.text).begins_with("sign_llanos_"))
	boards.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.at[0] > b.at[0])
	var read: Array = boards.map(func(sign: Dictionary) -> String: return told.t(sign.text))
	assert_eq(read.size(), 5)
	assert_eq([read[0], read[1], read[3]], ["MECO: 3 km.", "MECO: 3 km.", "MECO: 3 km."], "walking from the halt, the town never gets closer on the signs")
	assert_true(LillomonMaps.MAPS.apeadero.pictures.values().has("nave_6") and LillomonMaps.MAPS.apeadero.looks.values().has("cartel_meco"), "the halt named after Meco stands among warehouses")
	assert_eq(LillomonMaps.npc("llanos", "acampado").at[0], 29, "somebody gave up half way and camps there")
	for map: String in ["galiana", "apeadero", "llanos", "meco"]:
		assert_eq(LillomonAtlas.sheet_of(map), 3)
	assert_eq(LillomonAtlas.outdoors("chalet"), "meco")
	var game: Script = load("res://main.gd")
	var candela := LillomonMaps.npc("tahona", "candela")
	assert_eq([candela.stamp, candela.key, candela.needs], ["hogaza", "barca", ["amasador", "hornera"]])
	assert_true(game.STAMPS.has("hogaza"))
	var team: Array = game.challenge_team(candela, "chispin", 6, "normal")
	assert_eq(team.map(func(member: Array) -> Array: return [member[0], member[1]]), [["castanazo", 29], ["tortillin", 30], ["farolera", 31], ["achicharron", 35]], "four different creatures, her last her own")
	assert_eq(LillomonBestiary.grown("chicharrin", 35), "achicharron")
	var izan := LillomonMaps.npc("apeadero", "izan_apeadero")
	assert_eq(game.team_of(izan, "chispin").size(), 4, "Izan waits at the halt with four")
	assert_false(LillomonMaps.exit_open(LillomonMaps.exit_at("meco", Vector2i(29, 13)), ["pano", "chatarra", "maqueta", "cantil", "claustro", "yeso", "hogaza", "carrizo", "barrio"], {"beat_sereno": true}), "the street to the next province is shut for the whole story")
	assert_eq(LillomonMaps.npc("meco", "guardia_villanueva").at, [28, 14], "and a guard stands beside it")
	for o: Array in [["galiana", "rebano_galiana", "acequion", true], ["galiana", "rebano_galiana", "sedalia", true], ["galiana", "rebano_galiana", "hornazo", false],
			["galiana", "bandada_galiana", "trasnochon", true], ["galiana", "bandada_galiana", "campanaria", true], ["galiana", "bandada_galiana", "acequion", false],
			["llanos", "horno_llanos", "hornazo", true], ["llanos", "horno_llanos", "castanazo", false]]:
		var obstacle: Dictionary = LillomonMaps.obstacles(o[0]).filter(func(x: Dictionary) -> bool: return x.id == o[1])[0]
		assert_eq(not LillomonField.openers([LillomonMonster.new(o[2], 40)], obstacle).is_empty(), o[3], "%s and %s" % [o[2], o[1]])
	var courts := 0
	for building: Dictionary in LillomonTiles.buildings("meco"):
		courts += 1 if building.picture.ends_with("padel_6.png") else 0
		assert_true(ResourceLoader.exists(building.picture), building.picture)
	assert_eq(courts, 2, "two padel courts")
	assert_true(LillomonMaps.trainers().has("jugador_padel"), "with an ordinary trainer beside them")
	assert_eq(game.mark_of(LillomonMaps.npc("meco", "jugador_padel")), "")
	assert_eq(game.mark_of(LillomonMaps.npc("chalet", "arturo")), "grade")
	assert_true(LillomonMaps.MAPS.meco.exits.any(func(e: Dictionary) -> bool: return e.to == "chalet"), "the chalet is a house one goes into")


## Every tile reached from `from` on `map`, by boat when `afloat`, with the obstacles on `open` out of
## the way and the others, and whatever lies on the ground, in it.
func _got_to(map: String, from: Vector2i, afloat: bool, open: Array = []) -> Dictionary:
	var shut := {}
	for o: Dictionary in LillomonMaps.MAPS[map].get("obstacles", []):
		if not open.has(o.id):
			shut[Vector2i(o.at[0], o.at[1])] = true
	for f: Dictionary in LillomonMaps.MAPS[map].get("finds", []):
		shut[Vector2i(f.at[0], f.at[1])] = true
	var seen := {from: true}
	var queue: Array = [from]
	while not queue.is_empty():
		var here: Vector2i = queue.pop_front()
		for side: Vector2i in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
			var there := here + side
			if seen.has(there) or shut.has(there) or not LillomonMaps.can_step(map, here, there, afloat):
				continue
			seen[there] = true
			queue.append(there)
	return seen


func test_rivas_lies_down_the_river_and_only_the_boat_goes_there() -> void:
	var seven := ["pano", "chatarra", "maqueta", "cantil", "claustro", "yeso", "hogaza"]
	assert_eq(LillomonAtlas.way("mejorada", "observatorio", seven), ["mejorada", "riosur", "rivas", "observatorio"])
	assert_true(LillomonAtlas.way("mejorada", "riosur", seven.slice(0, 6)).is_empty(), "the jetty asks for the stamp the boat comes with")
	for exit: Dictionary in LillomonMaps.MAPS.mejorada.exits:
		if exit.to == "riosur":
			assert_eq([exit.stamp, exit.notice], ["hogaza", "road_needs_barca"])
	assert_true(LillomonMaps.npc("mejorada", "guardia_velilla").is_empty(), "nobody stands before the jetty any more")
	assert_true(LillomonMaps.sailed("riosur"))
	for map: String in ["rivas", "cantiles", "lagunas", "ermita"]:
		assert_false(LillomonMaps.sailed(map), "%s is looked at and fished, not sailed" % map)
	var north := Vector2i(11, 1)
	var south := Vector2i(11, 25)
	var backwater := Vector2i(17, 16)
	assert_false(_got_to("riosur", north, false).has(south), "on foot the river is not crossed")
	var by_boat := _got_to("riosur", north, true)
	assert_true(by_boat.has(south), "by boat the south landing is reached with nothing opened")
	for id: String in ["piraguista_sur", "remera", "pescadora_sur"]:
		var who := LillomonMaps.npc("riosur", id)
		assert_eq(LillomonMaps.tile("riosur", Vector2i(who.at[0], who.at[1])) == "w", id != "pescadora_sur", "%s: two are out on the water and one fishes from the bank" % id)
		var faced := false
		for side: Vector2i in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
			faced = faced or by_boat.has(Vector2i(who.at[0], who.at[1]) + side)
		assert_true(faced, "and is come to from the boat")
	assert_false(by_boat.has(backwater), "the backwater lies behind the reeds")
	for id: String in ["hortelana_piul", "trenero_puente"]:
		var who := LillomonMaps.npc("riosur", id)
		assert_ne(LillomonMaps.tile("riosur", Vector2i(who.at[0], who.at[1])), "w", "%s stands on the bank" % id)
	assert_true(by_boat.has(Vector2i(10, 19)) and by_boat.has(Vector2i(10, 20)), "the boat goes under the railway bridge")
	assert_false(by_boat.has(Vector2i(8, 21)) or by_boat.has(Vector2i(15, 21)), "and round its piers")
	assert_true(_got_to("riosur", north, true, ["carrizo_riosur"]).has(backwater))
	var reeds: Dictionary = LillomonMaps.MAPS.riosur.obstacles[0]
	assert_eq([reeds.kind, reeds.elements, reeds.rank], ["carrizo", ["metal", "planta"], 2])
	assert_false(LillomonMaps.can_step("rivas", Vector2i(12, 9), Vector2i(12, 10), true), "the lagoon is not gone on, boat or no boat")
	assert_eq(LillomonMaps.tile("rivas", Vector2i(12, 10)), "w", "and is fished from its jetty")
	for map: String in ["riosur", "rivas", "cantiles"]:
		assert_true(LillomonMaps.fished(map), "%s has something to fish" % map)
		assert_eq(LillomonAtlas.sheet_of(map), 4)
	assert_eq(LillomonAtlas.outdoors("observatorio"), "rivas")
	var game: Script = load("res://main.gd")
	var reme := LillomonMaps.npc("observatorio", "reme")
	assert_eq([reme.stamp, reme.key, reme.needs], ["carrizo", "tijeras", ["anillador", "censista"]])
	var written: Dictionary = reme.duplicate(true)
	written.erase("harder")
	var team: Array = game.challenge_team(written, "chispin", 7, "normal")
	assert_eq(team.map(func(member: Array) -> Array: return [member[0], member[1]]), REME, "five different creatures")
	assert_eq(int(game.challenge_team(reme, "chispin", 7, "normal").back()[1]), int(REME.back()[1]) + int(reme.harder.normal.levels), "and more levels for the stamp on normal")
	var names := {}
	for member: Array in team:
		names[member[0]] = true
	assert_eq(names.size(), 5)
	var road := Vector2i(26, 9)
	var top := _got_to("cantiles", road, false)
	assert_true(top.has(Vector2i(22, 2)), "the cliff top is climbed by its stairs")
	assert_false(top.has(Vector2i(3, 3)), "its far end lies past a gap")
	assert_true(_got_to("cantiles", road, false, ["cortado_cantiles"]).has(Vector2i(3, 3)))
	var gap: Dictionary = LillomonMaps.MAPS.cantiles.obstacles[0]
	assert_eq(gap.techniques, ["urdimbre"], "which only a silk line bridges")
	var glimpse: Dictionary = LillomonMaps.MAPS.rivas.sightings[0]
	assert_eq(LillomonMaps.tile("rivas", Vector2i(glimpse.at[0], glimpse.at[1])), "w", "what shows itself stands on the lagoon")
	assert_true(ResourceLoader.exists("res://assets/objects/%s.png" % glimpse.picture))


func test_the_last_stage_is_six_fights_in_order_behind_the_ninth_stamp() -> void:
	assert_eq(LillomonMaps.stage_fighters(), ["izan_etapa", "fermin", "marga", "elvira", "presidente", "luisin_etapa"])
	var eight := ["pano", "chatarra", "maqueta", "cantil", "claustro", "yeso", "hogaza", "carrizo"]
	var cable := LillomonMaps.exit_at("noria", Vector2i(12, 4))
	assert_eq(cable.to, "sol")
	assert_false(LillomonMaps.exit_open(cable, eight + ["barrio"], {}), "the cable car waits for the watchman")
	assert_true(LillomonMaps.exit_open(cable, eight + ["barrio"], {"beat_sereno": true}))
	var door := LillomonMaps.exit_at("sol", Vector2i(15, 3))
	assert_false(LillomonMaps.exit_open(door, eight, {}), "the Casa asks for nine stamps")
	assert_true(LillomonMaps.exit_open(door, eight + ["barrio"], {}))
	var rooms := ["sala_1", "sala_2", "sala_3", "sala_4", "despacho", "reloj"]
	var daily := LillomonMaps.trainers()
	var flags := {}
	for i in rooms.size():
		var id: String = LillomonMaps.stage_fighters()[i]
		var who := LillomonMaps.npc(rooms[i], id)
		assert_false(who.is_empty(), "%s stands in %s" % [id, rooms[i]])
		assert_false(daily.has(id), "%s asks for no daily rematch" % id)
		assert_false(who.has("stamp") or who.has("grade"), "%s fights as written" % id)
		var seen := {}
		for member: Array in game_team(who):
			seen[member[0]] = true
		assert_eq(seen.size(), game_team(who).size(), "%s brings no picture twice" % id)
		var up: Array = LillomonMaps.MAPS[rooms[i]].exits.filter(func(e: Dictionary) -> bool: return e.has("after"))
		if i < rooms.size() - 1:
			assert_eq(up.size(), 1)
			assert_eq([up[0].after, up[0].to], [id, rooms[i + 1]])
			assert_false(LillomonMaps.exit_open(up[0], eight + ["barrio"], flags), "the door of %s waits for %s" % [rooms[i], id])
			flags["beat_" + id] = true
			assert_true(LillomonMaps.exit_open(up[0], eight + ["barrio"], flags))
		assert_eq(LillomonAtlas.PLACES[rooms[i]], {"in": "sol"})
	var game: Script = load("res://main.gd")
	assert_eq([game.mark_of(LillomonMaps.npc("despacho", "presidente")), game.mark_of(LillomonMaps.npc("reloj", "luisin_etapa"))], ["crown", "last"], "the last two wear a crown over their mark")
	for kind: String in ["crown", "last"]:
		assert_true(ResourceLoader.exists("res://assets/objects/%s.png" % LillomonWorld.MARKS[kind]))
	var tops: Array = LillomonMaps.stage_fighters().map(func(id: String) -> int:
		var who := LillomonMaps.npc(rooms[LillomonMaps.stage_fighters().find(id)], id)
		return game_team(who).map(func(member: Array) -> int: return member[1]).max())
	for i in range(1, tops.size()):
		assert_gt(tops[i], tops[i - 1], "each one's strongest stands above the one before")
	for map: String in LillomonMaps.MAPS:
		for other: Dictionary in LillomonMaps.MAPS[map].npcs:
			if other.has("team") and not other.has("stage") and other.id != game.CHAMPION:
				var top: int = other.team.map(func(member: Array) -> int: return member[1]).max()
				if map in ["azuqueca", "carrizal", "puente_arabe", "guadalajara", "calle_mayor", "sanroque", "campina", "hita"]:
					assert_between(top, 49, 52, "past Alovera they stand a little above the end of the Way (%s)" % other.id)
				else:
					assert_lt(top, tops.back(), "nobody on the road stands as high as Luisín's strongest (%s)" % other.id)
	for id: String in LillomonMaps.stage_fighters().slice(0, 5):
		assert_true(LillomonMaps.npc(rooms[LillomonMaps.stage_fighters().find(id)], id).get("heals", false), "the team is healed after %s" % id)
	assert_true(LillomonMaps.npc("reloj", "luisin_etapa").get("final", false))
	assert_eq(LillomonMaps.MAPS.sol.npcs.filter(func(n: Dictionary) -> bool: return n.get("vet", false)).size(), 1, "the square has its medic")


## The team trainer `who` brings against a game begun with the rock starter.
func game_team(who: Dictionary) -> Array:
	return load("res://main.gd").team_of(who, "lagarroca")


func test_the_fair_by_the_lake_is_night_at_any_hour_and_its_watchman_keeps_the_gates() -> void:
	var nine := ["pano", "chatarra", "maqueta", "cantil", "claustro", "yeso", "hogaza", "carrizo", "barrio"]
	assert_eq(LillomonAtlas.way("albufera", "noria", nine), ["albufera", "lago", "feria", "bruja", "rusa", "noria"], "the wheel is reached through the rides, on foot")
	assert_true(LillomonAtlas.way("albufera", "lago", nine.slice(0, 8)).is_empty(), "the stairs of the Albufera ask for the stamp the wristband comes with")
	var stairs := LillomonMaps.exit_at("albufera", Vector2i(3, 6))
	assert_eq([stairs.to, stairs.stamp, stairs.notice], ["lago", "barrio", "road_needs_metro"])
	assert_eq(LillomonMaps.exit_at("lago", Vector2i(8, 19)).to, "albufera", "and the same stairs lead back")
	for map: String in ["lago", "feria", "rusa", "noria"]:
		assert_true(LillomonMaps.night_at(map, 12), "%s is under a night sky at noon" % map)
		assert_eq(LillomonAtlas.sheet_of(map), 6)
	assert_false(LillomonMaps.night_at("albufera", 12))
	assert_true(LillomonMaps.dark("bruja"), "the witch train is dark, and lit only round the player")
	assert_true(LillomonMaps.pool("feria", 12).has("trasnochon"), "the creatures of the night are out at any hour")
	for exit: Dictionary in LillomonMaps.MAPS.feria.exits + LillomonMaps.MAPS.rusa.exits:
		if exit.to == "bruja":
			assert_eq(exit.stamp, "claustro", "nobody goes into the dark without the lantern")
	var watchman := LillomonMaps.npc("noria", "sereno")
	assert_true(watchman.boss and not watchman.has("stamp"), "the watchman is a boss, not a leader")
	assert_eq(watchman.team.size(), 6)
	var pictures := {}
	for member: Array in watchman.team:
		pictures[member[0]] = true
	assert_eq(pictures.size(), 6, "six different creatures stand before the player")
	assert_false(LillomonMaps.trainers().has("sereno"), "and he asks for no daily rematch")
	for from: String in ["feria", "noria"]:
		var gates: Array = LillomonMaps.MAPS[from].exits.filter(func(e: Dictionary) -> bool: return e.has("after"))
		assert_eq(gates.size(), 3 if from == "noria" else 2, "the wheel's also has the cable car")
		for gate: Dictionary in gates:
			assert_false(LillomonMaps.exit_open(gate, nine, {}), "the staff gate is shut")
			assert_true(LillomonMaps.exit_open(gate, nine, {"beat_sereno": true}), "and open once he is beaten")
	var yard := Vector2i(25, 18)
	var booth := Vector2i(30, 18)
	var door := Vector2i(32, 10)
	assert_false(_got_to("feria", door, false).has(yard), "the yard of prizes lies behind the generator")
	assert_true(_got_to("feria", door, false, ["generador_feria"]).has(yard))
	assert_false(_got_to("feria", door, false, ["generador_feria"]).has(booth), "and the booth behind its shutter")
	assert_true(_got_to("feria", door, false, ["generador_feria", "tombola_feria"]).has(booth))
	assert_true(_got_to("bruja", Vector2i(3, 16), false).has(Vector2i(24, 8)), "the witch train is walked round its walls with no generator started")
	assert_false(_got_to("rusa", Vector2i(1, 16), false).has(Vector2i(15, 1)), "the siding at the top waits for its generator")
	assert_true(_got_to("rusa", Vector2i(1, 16), false).has(Vector2i(28, 2)), "the coaster is climbed on foot to its far end")


func test_vallecas_lies_past_the_brush_and_two_keep_its_stamp_in_a_bar() -> void:
	var eight := ["pano", "chatarra", "maqueta", "cantil", "claustro", "yeso", "hogaza", "carrizo"]
	assert_eq(LillomonAtlas.way("rivas", "bar", eight), ["rivas", "cantiles", "valdecarros", "villa", "albufera", "bar"])
	assert_true(LillomonAtlas.way("cantiles", "valdecarros", eight.slice(0, 7)).is_empty(), "the road west asks for the stamp the shears come with")
	for exit: Dictionary in LillomonMaps.MAPS.cantiles.exits:
		if exit.to == "valdecarros":
			assert_eq([exit.stamp, exit.notice], ["carrizo", "road_needs_carrizo"])
	var brush: Dictionary = LillomonMaps.MAPS.valdecarros.obstacles[0]
	assert_eq([brush.kind, brush.item], ["maleza", "tijeras"], "the brush is cut with the shears, not by a creature")
	assert_false(brush.has("elements"))
	var east := Vector2i(30, 8)
	var west := Vector2i(1, 9)
	assert_false(_got_to("valdecarros", east, false).has(west), "the brush closes the road")
	assert_true(_got_to("valdecarros", east, false, ["maleza_valdecarros"]).has(west))
	for map: String in ["valdecarros", "villa", "albufera", "palomeras", "tiopio"]:
		assert_eq(LillomonAtlas.sheet_of(map), 5)
	assert_eq(LillomonAtlas.outdoors("bar"), "albufera")
	var game: Script = load("res://main.gd")
	var lead := LillomonMaps.npc("bar", "primo_ruben")
	var beside := LillomonMaps.npc("bar", "primo_fabio")
	assert_eq([lead.stamp, lead.key, lead.needs, lead.partner], ["barrio", "pulsera", ["apuntadora", "camarero_bar"], "primo_fabio"])
	assert_eq(beside.sides_with, "primo_ruben")
	assert_false(beside.has("team"), "the two bring one team")
	assert_eq(game.STAMPS[-1], "barrio")
	assert_eq(lead.turns.size(), lead.team.size(), "each of the team has whoever calls it out")
	assert_lte(lead.team.size(), 6)
	for i in lead.turns.size():
		assert_eq(lead.turns[i], ["primo_ruben", "primo_fabio"][i % 2], "and they take turns")
	assert_true(ResourceLoader.exists("res://assets/trainers/%s.png" % lead.figure), "the two stand in one picture")
	for who: Dictionary in [lead, beside]:
		assert_eq(game.mark_of(LillomonMaps.npc("bar", who.get("sides_with", who.id))), "leader")
		assert_true(ResourceLoader.exists("res://assets/actors/%s.png" % who.actor))
	assert_false(game.ready_for(lead, {}))
	assert_false(game.ready_for(lead, {"beat_apuntadora": true}))
	assert_true(game.ready_for(lead, {"beat_apuntadora": true, "beat_camarero_bar": true}))
	for flag: String in [game.DARTS_WON, game.COLA_DONE]:
		assert_true(game.ready_for(lead, {"beat_apuntadora": true, flag: true}), "%s stands for the second helper" % flag)
		assert_false(game.ready_for(lead, {flag: true}), "the first helper is always fought")
		assert_false(game.ready_for(lead, {"beat_camarero_bar": true, flag: true}))
	var team: Array = game.challenge_team(lead, "chispin", 8, "normal")
	var names := {}
	for member: Array in team:
		names[member[0]] = true
	assert_eq(names.size(), team.size(), "no two of the team look alike")
	var paqui := LillomonMaps.npc("tiopio", "paqui")
	assert_true(paqui.has("team") and not paqui.has("stamp"), "the technician on the hill is one more trainer")
	var glimpse: Dictionary = LillomonMaps.MAPS.tiopio.sightings[0]
	assert_true(ResourceLoader.exists("res://assets/objects/%s.png" % glimpse.picture))
	assert_eq(LillomonMaps.sign_at("bar", Vector2i(2, 1)), game.DARTS, "the dartboard hangs on the bar's wall")
	for language: String in ["es", "en"]:
		var told := LillomonTexts.for_language(language)
		for who: String in ["primo_ruben", "primo_fabio"]:
			assert_false(told.lines(who + "_sends").is_empty())
			for line: String in told.lines(who + "_sends"):
				assert_true("%s" in line, "each call names the creature")


func test_a_creature_handed_over_is_the_one_its_giver_names() -> void:
	var givers := 0
	for map: String in LillomonMaps.MAPS:
		for who: Dictionary in LillomonMaps.MAPS[map].get("npcs", []):
			if not who.has("brings"):
				continue
			givers += 1
			assert_true(LillomonBestiary.SPECIES.has(who.brings), "%s hands over a creature of the game" % who.id)
			assert_eq(LillomonMonster.new(who.brings, 10).species, who.brings, "and that very one joins")
			for language: String in ["es", "en"]:
				var words := LillomonTexts.for_language(language)
				for key: String in [who.id + "_brings", who.id + "_after", who.id + "_after_2"]:
					for line: String in words.lines(key):
						for other: String in LillomonBestiary.SPECIES:
							var named: String = LillomonBestiary.SPECIES[other].name
							if other != who.brings and line.contains(named) and not str(LillomonBestiary.SPECIES[who.brings].name).contains(named):
								fail_test("%s names %s and hands over %s (%s)" % [who.id, named, who.brings, language])
	assert_gt(givers, 1, "somebody hands a creature over")
	var hose := LillomonMaps.npc("palomeras", "chavala_manguera")
	assert_eq(hose.brings, "cubillo")
	assert_string_contains(LillomonTexts.for_language("es").lines("chavala_manguera_brings")[0], "Cubillo")


func test_the_big_match_stands_four_levels_under_the_leader_of_the_moment() -> void:
	var game: Script = load("res://main.gd")
	for stamps: int in [8, 9]:
		var team: Array = game.challenge_team(game.BIG_MATCH, "cangrillo", stamps, "normal")
		var with_the_leader: int = LillomonMaps.LEADER_BASE + LillomonMaps.LEADER_STEP * stamps
		assert_eq(team.size(), 6, "the pair bring six between them")
		assert_eq(int(team.back()[1]), with_the_leader - 4, "their strongest is four under the leader of the moment with %d stamps" % stamps)
		assert_eq(int(game.challenge_team(game.BIG_MATCH, "cangrillo", stamps, "easy").back()[1]), with_the_leader - 5, "and one less on easy, as a leader")
		for member: Array in team:
			assert_eq(LillomonBestiary.SPECIES[member[0]].evolves, "", "%s is fully grown all the same" % member[0])


const UNDER := ["subterranea", "subterranea_fondo", "guarida"]


func test_la_subterranea_opens_with_san_fernando_s_stamp_and_leads_to_the_den() -> void:
	var down: Dictionary = LillomonMaps.exit_at("realsitio", Vector2i(8, 13))
	assert_eq(down.to, "subterranea")
	assert_false(LillomonMaps.exit_open(down, []), "closed before the first stamp")
	assert_true(LillomonMaps.exit_open(down, ["pano"]))
	assert_eq(LillomonAtlas.way("realsitio", "guarida", ["pano"]), ["realsitio", "subterranea", "subterranea_fondo", "guarida"])
	assert_true(LillomonMaps.pool("subterranea_fondo", 12).has("mapillo"), "the raccoon lives down there by day too")
	var kept: Array = LillomonMaps.finds("guarida").filter(func(find: Dictionary) -> bool: return find.get("keeps", "") == "antifaz")
	assert_eq(kept.size(), 1, "the den holds the mask")
	for map: String in UNDER:
		assert_true(ResourceLoader.exists("res://assets/battle/%s.png" % LillomonMaps.scene(map)), "%s has its backdrop" % map)
		for letter: String in LillomonMaps.MAPS[map].looks:
			assert_true(ResourceLoader.exists("res://assets/objects/%s.png" % LillomonMaps.MAPS[map].looks[letter]), "%s draws %s" % [map, letter])


## Whether `to` can be walked to from `from` in `map`, with its obstacles standing or `opened`.
func _walks(map: String, from: Vector2i, to: Vector2i, opened: bool) -> bool:
	var shut := {}
	if not opened:
		for o: Dictionary in LillomonMaps.obstacles(map):
			shut[Vector2i(o.at[0], o.at[1])] = true
	var seen := {from: true}
	var queue: Array = [from]
	while not queue.is_empty():
		var at: Vector2i = queue.pop_front()
		if at == to:
			return true
		for d: Vector2i in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
			var next := at + d
			if not seen.has(next) and not shut.has(next) and LillomonMaps.walkable(map, next):
				seen[next] = true
				queue.append(next)
	return false


func test_the_den_is_reached_only_past_the_pallet_of_tiles() -> void:
	var fondo: Dictionary = LillomonMaps.MAPS.subterranea_fondo
	var entry := Vector2i(2, 2)
	var den: Dictionary = fondo.exits.filter(func(e: Dictionary) -> bool: return e.to == "guarida")[0]
	var stairs := Vector2i(den.at[0], den.at[1])
	assert_false(_walks("subterranea_fondo", entry, stairs, false), "the pallet closes the only way")
	assert_true(_walks("subterranea_fondo", entry, stairs, true))
	var back: Dictionary = LillomonMaps.MAPS.guarida.exits[0]
	assert_true(_walks("subterranea_fondo", Vector2i(back.land[0], back.land[1]), entry, true), "and the way back is open")
	for exit: Dictionary in LillomonMaps.MAPS.subterranea.exits + fondo.exits + LillomonMaps.MAPS.guarida.exits:
		assert_ne(LillomonMaps.tile(exit.to, Vector2i(exit.land[0], exit.land[1])), fondo.lair, "nobody arrives onto a floor where creatures jump out")
	for npc: Dictionary in fondo.npcs:
		assert_ne(LillomonMaps.tile("subterranea_fondo", Vector2i(npc.at[0], npc.at[1])), fondo.lair)


func test_nobody_in_la_subterranea_says_what_it_was_meant_to_be() -> void:
	var banned := ["metro", "línea", "linea", "estación", "estacion", "tren", "andén", "anden", "túnel", "tunel", "obra", "grieta", "humedad", "desaloj",
		"subway", "line", "station", "train", "platform", "tunnel", "railway", "crack", "damp", "evict"]
	var keys := ["subterranea_needs_stamp", "palet_face", "palet_hint", "palet_strength", "palet_opened", "item_antifaz", "item_about_antifaz", "page_mapillo", "page_mapachorro"]
	for map: String in UNDER:
		keys += ["map_" + map, "short_" + map]
		for sign: Dictionary in LillomonMaps.MAPS[map].signs:
			keys.append(sign.text)
		for find: Dictionary in LillomonMaps.finds(map):
			keys.append(find.text)
		for npc: Dictionary in LillomonMaps.MAPS[map].npcs:
			var says: String = npc.get("says", npc.id)
			for tail: String in ["", "_2", "_lost", "_after", "_after_2"]:
				keys.append(says + tail)
			keys.append("name_" + npc.id)
		assert_eq(map.to_lower(), map)
	for language: String in ["es", "en"]:
		for key: String in keys:
			var said := str(LillomonTexts.WORDS[language].get(key, "")).to_lower()
			for word: String in banned:
				assert_false(said.contains(word), "%s says “%s” in %s" % [key, word, language])


func test_every_drawn_sign_speaks_and_no_sign_is_bare_ground() -> void:
	for map: String in LillomonMaps.MAPS:
		var rows := LillomonMaps.rows(map)
		for y in rows.size():
			for x in str(rows[y]).length():
				if str(rows[y])[x] == "s":
					assert_ne(LillomonMaps.sign_at(map, Vector2i(x, y)), "", "the sign at %d, %d of %s has words" % [x, y, map])
		for sign: Dictionary in LillomonMaps.MAPS[map].get("signs", []):
			assert_false(LillomonMaps.walkable(map, Vector2i(sign.at[0], sign.at[1])), "%s in %s stands on something" % [sign.text, map])


func test_the_sluice_of_the_berrocales_keeps_the_field_until_it_opens() -> void:
	var shut := [Vector2i(17, 13)]
	var seen := {Vector2i(10, 1): true}
	var next := [Vector2i(10, 1)]
	while not next.is_empty():
		var at: Vector2i = next.pop_back()
		for side: Vector2i in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
			if not seen.has(at + side) and not shut.has(at + side) and LillomonMaps.walkable("berrocales", at + side):
				seen[at + side] = true
				next.append(at + side)
	assert_true(seen.has(Vector2i(25, 4)), "the street of the houses is open")
	assert_false(seen.has(Vector2i(24, 9)), "the field with the find is not")
	assert_true(LillomonMaps.walkable("berrocales", Vector2i(18, 13)), "and the sluice leads into it")


func test_two_people_of_different_places_do_not_share_a_first_name() -> void:
	# A trade said in place of a name, and the people who are the same in two places.
	var shared := ["abuela", "abuela_tortilla", "nino", "nino_chocolate", "obrero", "obrero_puente", "vecina", "vecina_muro", "izan_puente", "rival", "primo_ruben", "ruben"]
	var words: Dictionary = LillomonTexts.WORDS.es
	var taken := {}
	for key: String in words:
		if not key.begins_with("name_") or shared.has(key.trim_prefix("name_")):
			continue
		assert_false(taken.has(words[key]), "%s and %s are both %s" % [taken.get(words[key], ""), key, words[key]])
		taken[words[key]] = key


func test_the_ending_puts_nobody_on_somebody_or_behind_a_building() -> void:
	var people := {}
	for npc: Dictionary in LillomonMaps.MAPS.sol.npcs:
		if not npc.get("until", "") == "ending_owed":
			people[Vector2i(npc.at[0], npc.at[1])] = npc.id
	var road: Script = load("res://story/road.gd")
	for i in road.ENDING_CROWD.size():
		var at: Vector2i = road.ending_spot(i)
		assert_true(LillomonMaps.walkable("sol", at), "%s stands on ground" % at)
		assert_false(people.has(at), "%s is not where %s is" % [at, people.get(at, "")])
		for built: Dictionary in LillomonTiles.buildings("sol"):
			var drawn: Vector2 = load(built.picture).get_size()
			var over := ceili(drawn.y / drawn.x * built.size.x - built.size.y)
			var covers := Rect2i(built.at - Vector2i(0, over), built.size + Vector2i(0, over))
			assert_false(covers.has_point(at), "%s is not hidden by %s" % [at, built.picture])


func test_the_names_of_the_atlas_fit_their_room() -> void:
	for map: String in LillomonAtlas.PLACES:
		if LillomonAtlas.PLACES[map].has("in"):
			continue
		for language: String in ["es", "en"]:
			var name := LillomonTexts.for_language(language).t("short_" + map)
			var letters := LillomonAtlasSheet.name_size(name, 72.0)
			assert_lte(LillomonFonts.title().get_string_size(name, HORIZONTAL_ALIGNMENT_LEFT, -1, letters).x, 72.0, name)


func test_the_mark_leads_from_the_wheel_to_the_last_room() -> void:
	var save := LillomonSave.new()
	save.party = [LillomonMonster.new("chispin", 60)]
	save.stamps = ["pano", "chatarra", "maqueta", "cantil", "claustro", "yeso", "hogaza", "carrizo", "barrio"]
	save.flags = {"rival": true, "seen_lago": true, "beat_sereno": true}
	assert_eq(LillomonAtlas.heading(save, "noria").exits, [Vector2i(12, 4)], "with the watchman beaten, to the cable car")
	save.flags["seen_sol"] = true
	assert_eq(LillomonAtlas.heading(save, "sol").at, Vector2i(14, 4), "in the square, to the usher")
	var rooms := ["sala_1", "sala_2", "sala_3", "sala_4", "despacho", "reloj"]
	for i in rooms.size():
		var waits: Dictionary = LillomonMaps.MAPS[rooms[i]].npcs[0]
		assert_eq(LillomonAtlas.heading(save, rooms[i]).at, Vector2i(waits.at[0], waits.at[1]), "%s: to who waits there" % rooms[i])
		save.flags["beat_" + waits.id] = true
		if i < rooms.size() - 1:
			var on: Array = LillomonAtlas.heading(save, rooms[i]).exits
			assert_eq(on.size(), 1)
			assert_eq(LillomonMaps.exit_at(rooms[i], on[0]).to, rooms[i + 1], "%s: and then onward, never back" % rooms[i])
