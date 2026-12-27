extends GutTest
## How the map's characters become pictures.


func test_a_tile_alone_takes_rounded_corners_and_one_in_a_field_is_whole() -> void:
	assert_eq(LillomonTiles.piece(false, false, false), LillomonTiles.OUTER)
	assert_eq(LillomonTiles.piece(true, true, true), -1)


func test_a_tile_on_an_edge_takes_that_edge() -> void:
	assert_eq(LillomonTiles.piece(false, true, true), LillomonTiles.ROWS_EDGE)
	assert_eq(LillomonTiles.piece(true, false, false), LillomonTiles.COLUMNS_EDGE)


func test_a_bend_takes_an_inside_corner() -> void:
	assert_eq(LillomonTiles.piece(true, true, false), LillomonTiles.INNER)


func test_a_path_that_leaves_the_map_carries_on_past_its_edge() -> void:
	assert_eq(LillomonTiles.ground("granja", Vector2i(10, 13)), "dirt")
	assert_eq(LillomonTiles.ground("granja", Vector2i(10, 20)), "dirt")
	assert_eq(LillomonTiles.ground("granja", Vector2i(5, 20)), "grass")
	assert_eq(LillomonTiles.ground("granja", Vector2i(-3, -3)), "grass")


func test_a_lamp_stands_on_the_ground_beside_it() -> void:
	assert_eq(LillomonMaps.tile("valleaguado", Vector2i(4, 7)), "M")
	assert_eq(LillomonTiles.ground("valleaguado", Vector2i(4, 7)), "plaza")
	assert_false(LillomonMaps.walkable("valleaguado", Vector2i(4, 7)), "the sculpture is in the way")


func test_a_fence_joins_the_fences_next_to_it() -> void:
	assert_eq(LillomonTiles.fence("granja", Vector2i(2, 5)), 2 + 8, "a corner: right and down")
	assert_eq(LillomonTiles.fence("granja", Vector2i(4, 5)), 1 + 2)


func test_every_building_and_every_thing_on_a_map_has_its_picture() -> void:
	for map in LillomonMaps.MAPS:
		var found := LillomonTiles.buildings(map)
		for b in found:
			assert_true(ResourceLoader.exists(b.picture), "%s: %s" % [map, b.picture])
		for row in LillomonMaps.rows(map):
			for tile in str(row):
				assert_true(LillomonTiles.GROUND.has(tile) or LillomonTiles.FLAT.has(tile) or LillomonTiles.TALL.has(tile)
					or tile in LillomonTiles.BUILDING or tile in ["f", "@"], "%s: tile %s has no picture" % [map, tile])
	assert_eq(LillomonTiles.buildings("granja").size(), 1)
	assert_eq(LillomonTiles.buildings("estacion").size(), 4, "the sign on the wall is part of its building")


func test_every_person_has_a_walking_sheet() -> void:
	var ids := ["chica", "chico", "rival", "tere", "madre", "abuelo", "nina", "vecino", "revisor"]
	for map: String in LillomonMaps.MAPS:
		for n: Dictionary in LillomonMaps.MAPS[map].npcs:
			if not n.actor in ids:
				ids.append(n.actor)
	for id: String in ids:
		var frame := LillomonWorld.frame_of(load("res://assets/actors/%s.png" % id))
		assert_eq(frame.x, float(LillomonTiles.SIZE), "%s: a frame is one tile wide" % id)
		assert_between(frame.y, 1.5 * LillomonTiles.SIZE, 2.0 * LillomonTiles.SIZE, "%s: a frame is a tile and a half to two tiles tall" % id)


func test_a_beat_is_a_straight_open_line_in_plain_sight_with_a_way_round() -> void:
	var walkers := 0
	for map: String in LillomonMaps.MAPS:
		for n: Dictionary in LillomonMaps.MAPS[map].npcs:
			if not n.has("walks"):
				continue
			walkers += 1
			assert_false(n.has("team") or n.has("shop") or n.get("vet", false), "%s only talks" % n.id)
			var from := Vector2i(n.at[0], n.at[1])
			var to := Vector2i(n.walks[0], n.walks[1])
			assert_true(from != to and (from.x == to.x or from.y == to.y), "%s walks a straight line" % n.id)
			var along := (to - from).sign()
			var across := Vector2i(along.y, along.x)
			var at := from
			while at != to + along:
				assert_true(LillomonMaps.walkable(map, at), "%s: %s can walk %s" % [map, n.id, at])
				assert_ne(LillomonMaps.tile(map, at + Vector2i.DOWN), "T", "%s: %s walks under a tree's top" % [map, n.id])
				assert_true(LillomonMaps.walkable(map, at + across) or LillomonMaps.walkable(map, at - across), "%s: there is a way round %s at %s" % [map, n.id, at])
				for e: Dictionary in LillomonMaps.MAPS[map].exits:
					assert_ne(Vector2i(e.at[0], e.at[1]), at, "%s: %s does not walk a way out" % [map, n.id])
				for other: String in LillomonMaps.MAPS:
					for e: Dictionary in LillomonMaps.MAPS[other].exits:
						assert_false(e.to == map and Vector2i(e.land[0], e.land[1]) == at, "%s: nobody arrives onto %s" % [map, n.id])
				at += along
	assert_gt(walkers, 0, "somebody walks")


func test_somebody_on_a_beat_walks_it_gives_way_and_turns_round() -> void:
	var world := LillomonWorld.new()
	add_child_autofree(world)
	world.show_map("puerto", Vector2i(2, 8))
	world.set_process(false)
	var beat: Dictionary = world.beats.repartidor
	var start: Vector2i = beat.ends[0]
	var far: Vector2i = beat.ends[1]
	var next: Vector2i = start + (far - start).sign()
	assert_eq(world.people.repartidor.at, start)
	assert_eq(world.beat_step("repartidor"), next, "toward the far end")
	world.player_at = next
	assert_eq(world.beat_step("repartidor"), start, "not onto the player")
	world.player_at = Vector2i(2, 8)
	world.moving = true
	world._stepping_to = next
	assert_eq(world.beat_step("repartidor"), start, "nor onto the tile the player is stepping to")
	world.moving = false
	world.locked = true
	world._process(LillomonWorld.BEAT_REST + 0.1)
	assert_eq(world.people.repartidor.at, start, "nobody walks while somebody is speaking")
	world.locked = false
	world._walk_beats(LillomonWorld.BEAT_REST + 0.1)
	assert_eq(world.people.repartidor.at, next, "the tile ahead is theirs as they set off")
	assert_eq(world.person_at(next), "repartidor")
	assert_eq(world.person_at(start), "repartidor", "and the one they leave is still taken")
	await wait_seconds(LillomonWorld.STEP_SECONDS * LillomonWorld.BEAT_PACE + 0.2)
	assert_eq(world.person_at(start), "", "until they are off it")
	world.people.repartidor.at = far
	world._walk_beats(LillomonWorld.BEAT_REST + 0.1)
	assert_eq(world.people.repartidor.at, far, "they stand a while at the end")
	assert_eq(world.beat_step("repartidor"), far - (far - start).sign(), "and come back")
	assert_true(LillomonMaps.walkable("puerto", start), "the first tile of a beat is nobody's for good")
	world.show_map("puerto", start)
	assert_eq(world.people.repartidor.at, far, "a game saved on it finds them at the other end")
	assert_eq(world.person_at(start), "")


func test_a_street_that_leaves_the_map_with_no_way_out_stops_the_player_and_says_so() -> void:
	assert_true(LillomonMaps.closed_way("valleaguado", Vector2i(31, 6)), "the road east of Valleaguado goes nowhere yet")
	assert_false(LillomonMaps.walkable("valleaguado", Vector2i(31, 6)))
	assert_false(LillomonMaps.closed_way("casco", Vector2i(0, 11)), "a way out is open")
	assert_true(LillomonMaps.walkable("casco", Vector2i(0, 11)))
	assert_false(LillomonMaps.closed_way("casco", Vector2i(0, 0)), "woods are not a street")
	var texts := LillomonTexts.new()
	for language: String in ["es", "en"]:
		texts.language = language
		assert_ne(texts.t("way_closed"), "way_closed")
	var world := LillomonWorld.new()
	add_child_autofree(world)
	world.show_map("valleaguado", Vector2i(30, 6))
	world.set_process(false)
	watch_signals(world)
	world._try_step(Vector2i.RIGHT)
	assert_eq(world.player_at, Vector2i(30, 6))
	assert_false(world.moving)
	assert_signal_emitted_with_parameters(world, "bumped", [Vector2i(31, 6)])


func test_nobody_stands_hidden_behind_a_building_or_under_the_trees() -> void:
	assert_false(LillomonMaps.walkable("estacion", Vector2i(5, 4)), "the platform behind the station's roof is out of sight, and out of reach")
	assert_true(LillomonMaps.walkable("estacion", Vector2i(11, 4)), "between the two halls it is in sight")
	for map: String in LillomonMaps.MAPS:
		for n: Dictionary in LillomonMaps.MAPS[map].npcs:
			var at := Vector2i(n.at[0], n.at[1])
			assert_ne(LillomonMaps.tile(map, at + Vector2i.DOWN), "T", "%s: %s is under a tree's top" % [map, n.id])
			for b: Dictionary in LillomonTiles.buildings(map):
				var rises: int = load(b.picture).get_height() - b.size.y * LillomonTiles.SIZE
				var hidden := Rect2i(b.at.x, b.at.y - ceili(float(rises - LillomonTiles.HALF) / LillomonTiles.SIZE), b.size.x, b.size.y)
				assert_false(at.y < b.at.y and hidden.has_point(at), "%s: %s is behind %s" % [map, n.id, b.picture])


func test_past_a_town_s_edge_come_a_street_and_blocks_and_past_the_country_s_the_woods() -> void:
	var size := LillomonMaps.size("casco")
	assert_eq(LillomonTiles.ground("casco", Vector2i(-LillomonTown.RING[0], -3)), "road", "the ring road")
	assert_eq(LillomonTiles.ground("casco", Vector2i(size.x + LillomonTown.BLOCKS_FROM, size.y + 9)), "pavement", "the blocks stand on pavement")
	assert_eq(LillomonTiles.ground("casco", Vector2i(-12, 11)), "road", "the street to the Puerto carries on through them")
	assert_eq(LillomonTiles.ground("granja", Vector2i(-5, -5)), "grass")


func test_every_backdrop_fills_an_upright_screen_with_no_blank_band_of_cloud() -> void:
	var screen := Vector2(540, 1170)
	var feet := 780.0
	for file in DirAccess.get_files_at("res://assets/battle"):
		if not file.ends_with(".png") or file == "stand.png":
			continue
		var image: Image = load("res://assets/battle/" + file).get_image()
		var from := Vector2(image.get_size())
		var placed := LillomonBackdrop.placed(from, screen, feet, 4.0)
		assert_true(placed.encloses(Rect2(Vector2.ZERO, screen)), "%s covers the screen" % file)
		var seen := Rect2i(LillomonBackdrop.seen(from, screen, feet, 4.0))
		var blank := 0
		var longest := 0
		for y in range(seen.position.y, seen.end.y):
			var white := 0
			for x in range(seen.position.x, seen.end.x):
				var c := image.get_pixel(x, y)
				if minf(c.r, minf(c.g, c.b)) > 0.86:
					white += 1
			blank = blank + 1 if white > seen.size.x * 0.85 else 0
			longest = maxi(longest, blank)
		assert_lt(longest, 12, "%s has no band of plain white across the screen (%d rows)" % [file, longest])


func test_every_backdrop_has_its_floor_line_and_the_floor_starts_behind_the_far_creature() -> void:
	var pictures: Array = []
	for file in DirAccess.get_files_at("res://assets/battle"):
		if file.ends_with(".png") and file != "stand.png":
			pictures.append(file.trim_suffix(".png"))
	assert_gt(pictures.size(), 20)
	for scene: String in pictures:
		assert_true(LillomonBackdrop.FLOORS.has(scene), "%s has its floor line" % scene)
	for scene: String in LillomonBackdrop.FLOORS:
		assert_true(pictures.has(scene), "%s is a picture" % scene)
		var floor_at := float(LillomonBackdrop.FLOORS[scene])
		assert_between(floor_at, 0.55, 0.9, scene)
		var from := Vector2(load("res://assets/battle/%s.png" % scene).get_size())
		# Upright and sideways phones, tablets both ways and an unfolded foldable.
		for screen: Vector2 in [Vector2(540, 1170), Vector2(1170, 540), Vector2(800, 1280), Vector2(1280, 800), Vector2(900, 1000), Vector2(540, 960)]:
			for far_share: float in [0.22, 0.3, 0.4, 0.5]:
				for apart: float in [40.0, 120.0, 220.0]:
					var far := screen.y * far_share
					var feet := far + apart
					var base := minf(screen.y, feet + 60.0)
					var placed := LillomonBackdrop.placed(from, screen, feet, 4.0, far, floor_at, base)
					var told := "%s on %s, far feet at %d, near at %d" % [scene, screen, far, feet]
					assert_almost_eq(placed.size.x / placed.size.y, from.x / from.y, 0.001, "not stretched: " + told)
					assert_gte(placed.size.x / from.x, 4.0, "never smaller than its grain: " + told)
					assert_lte(placed.position.y + placed.size.y * floor_at, far + 0.5, "the floor starts behind the far creature: " + told)
					assert_lte(placed.position.y, 0.0, "no bare band above: " + told)
					assert_gte(placed.end.y, base - 0.5, "none down to the base: " + told)
					assert_true(placed.position.x <= 0.0 and placed.end.x >= screen.x, "none at the sides: " + told)


func test_tall_grass_has_blades_that_rise_over_the_tile_behind_it() -> void:
	var tips: Texture2D = load("res://assets/objects/tall_tips.png")
	assert_eq(tips.get_width() % LillomonTiles.SIZE, 0, "whole tiles across, one for each look")
	assert_gt(tips.get_height(), LillomonWorld.TIPS_ROOTED, "they come out over the tile behind")
	assert_lt(tips.get_height() - LillomonWorld.TIPS_ROOTED, LillomonTiles.HALF, "and leave most of it in sight")
	var top := tips.get_image().get_region(Rect2i(0, 0, tips.get_width(), tips.get_height() - LillomonWorld.TIPS_ROOTED))
	var drawn := 0
	for y in top.get_height():
		for x in top.get_width():
			drawn += 1 if top.get_pixel(x, y).a > 0.0 else 0
	assert_lt(drawn, top.get_width() * top.get_height() / 2, "as blades with the ground between them, not a band")
	assert_has(LillomonWorld.TIPS_OVER, "grass")
	assert_does_not_have(LillomonWorld.TIPS_OVER, "tall", "only the top row of a patch has them")
	assert_does_not_have(LillomonWorld.TIPS_OVER, "water")


func test_every_terrain_has_its_row_of_tiles_and_every_thing_its_picture() -> void:
	var sheet: Image = load("res://assets/tiles/ground.png").get_image()
	assert_eq(sheet.get_height(), LillomonTiles.TERRAINS.size() * LillomonTiles.SIZE, "a row of ground.png for each terrain")
	for letter in LillomonTiles.GROUND:
		assert_has(LillomonTiles.TERRAINS, LillomonTiles.GROUND[letter], "the terrain of '%s'" % letter)
	for name in LillomonTiles.FLAT.values() + LillomonTiles.TALL.values():
		assert_true(ResourceLoader.exists("res://assets/objects/%s.png" % name), "a picture for %s" % name)
	for letter in LillomonTiles.ON_NEIGHBOUR:
		assert_true(LillomonTiles.FLAT.has(letter) or LillomonTiles.TALL.has(letter) or letter == "@", "'%s' is a thing, or the foot of one" % letter)


func test_every_building_covers_the_tiles_it_stands_on() -> void:
	for map in LillomonMaps.MAPS:
		for b in LillomonTiles.buildings(map):
			var picture: Texture2D = load(b.picture)
			assert_not_null(picture, "%s has no picture %s" % [map, b.picture])
			if picture == null:
				continue
			assert_eq(picture.get_width(), b.size.x * LillomonTiles.SIZE, "%s is as wide as its tiles in %s" % [b.picture, map])
			assert_gte(picture.get_height(), b.size.y * LillomonTiles.SIZE, "%s is as tall as its tiles in %s" % [b.picture, map])


func test_past_the_edge_of_a_room_there_is_only_its_wall() -> void:
	for map: String in ["casa", "catedral"]:
		var size := LillomonMaps.size(map)
		var wall := LillomonTiles.ground(map, Vector2i.ZERO)
		assert_true(wall in LillomonTiles.WALLS, "%s is walled in" % map)
		for x in size.x:
			assert_eq(LillomonTiles.ground(map, Vector2i(x, size.y)), wall, "%s: no floor runs on below column %d" % [map, x])
			assert_eq(LillomonTiles.ground(map, Vector2i(x, -1)), wall, "%s: no floor runs on above column %d" % [map, x])
	assert_eq(LillomonTiles.ground("vega", Vector2i(-1, 0)), LillomonTiles.ground("vega", Vector2i.ZERO), "outdoors the edge tile carries on")



func test_a_held_direction_walks_on_at_one_pace_with_no_stop_between_tiles() -> void:
	var world := LillomonWorld.new()
	add_child_autofree(world)
	var start := Vector2i(-1, -1)
	for y in LillomonMaps.size("granja").y:
		for x in LillomonMaps.size("granja").x - 3:
			var at := Vector2i(x, y)
			if start.x < 0 and LillomonMaps.walkable("granja", at) and LillomonMaps.can_step("granja", at, at + Vector2i.RIGHT) \
					and LillomonMaps.can_step("granja", at + Vector2i.RIGHT, at + Vector2i(2, 0)) \
					and LillomonMaps.can_step("granja", at + Vector2i(2, 0), at + Vector2i(3, 0)):
				start = at
	assert_true(start.x >= 0, "the farm has three open tiles in a row")
	world.show_map("granja", start)
	for id: String in world.people.keys():
		world.people[id].sprite.queue_free()
	world.people.clear()
	world.set_process(false)
	world.held = Vector2i.RIGHT
	var frame := world.step_seconds() / 5.0
	var xs: Array[float] = []
	for i in 14:
		world._process(frame)
		xs.append(world.player.position.x)
	assert_eq(world.player_at, start + Vector2i(2, 0), "two whole steps and a little more")
	for i in range(1, xs.size()):
		assert_almost_eq(xs[i] - xs[i - 1], float(LillomonWorld.TILE) / 5.0, 0.01, "frame %d moves as far as the others" % i)


func test_a_sheet_keeps_its_full_size_on_a_near_square_screen() -> void:
	var screen := SubViewport.new()
	screen.size = Vector2i(827, 720)
	add_child_autofree(screen)
	var screens := LillomonScreens.new()
	screens.texts = LillomonTexts.for_language("es")
	screen.add_child(screens)
	screens.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var save := LillomonSave.new()
	save.party = [LillomonMonster.new("cangrillo", 5)]
	var sheets := {"heroes": screens.show_heroes, "difficulty": screens.show_difficulty, "starters": screens.show_starters, "team": screens.show_team.bind(save),
		"box": screens.show_box.bind(save)}
	for sheet: String in sheets:
		sheets[sheet].call()
		for i in 6:
			await get_tree().process_frame
		assert_eq(screens._sheet.scale, Vector2.ONE, "%s is not made smaller" % sheet)
		assert_false(screens._sheet.has_meta(screens.SCROLLED), "%s is whole, with nothing to scroll" % sheet)
		assert_true(Rect2(Vector2.ZERO, Vector2(screen.size)).encloses(screens._sheet.get_global_rect()), "%s is on the screen" % sheet)


func test_ripe_wheat_carries_on_to_the_horizon_and_nobody_walks_into_it() -> void:
	var size := LillomonMaps.size("llanos")
	assert_eq(LillomonMaps.tile("llanos", Vector2i.ZERO), "$")
	assert_eq(LillomonTiles.ground("llanos", Vector2i(-9, -9)), "wheat", "past the corner too")
	assert_eq(LillomonTiles.ground("llanos", Vector2i(20, size.y + 8)), "wheat")
	assert_false(LillomonMaps.walkable("llanos", Vector2i(20, 0)))


func test_a_bridge_hangs_over_the_walkers_and_thins_out_over_the_player() -> void:
	var world := LillomonWorld.new()
	add_child_autofree(world)
	world.show_map("llanos", Vector2i(40, 5))
	world._process(0.0)
	var bridge: Sprite2D = world.overhead[0]
	assert_gt(bridge.z_index, world.standing.z_index, "over everybody")
	assert_lt(bridge.z_index, 10, "and under the marks on their heads")
	assert_eq(bridge.modulate.a, 1.0)
	world.player_at = Vector2i(44, 5)
	world._place(world.player, world.player_at, "left", 0)
	world._process(0.0)
	assert_almost_eq(bridge.modulate.a, LillomonWorld.OVER_HERO, 0.001, "the player is seen through it")
	world.show_map("meco", Vector2i(28, 8))
	assert_true(world.overhead.is_empty(), "and stays on its own map")


func test_every_picture_hung_over_a_map_exists() -> void:
	for map: String in LillomonMaps.MAPS:
		for piece: Dictionary in LillomonMaps.MAPS[map].get("over", []):
			assert_true(ResourceLoader.exists("res://assets/buildings/%s.png" % piece.picture), "%s: %s" % [map, piece.picture])


func test_a_thing_in_the_way_never_looks_like_the_scenery_of_its_map() -> void:
	for map: String in LillomonMaps.MAPS:
		var scenery: Array = LillomonMaps.MAPS[map].get("looks", {}).values().map(func(look: String) -> String: return "res://assets/objects/%s.png" % look)
		for obstacle: Dictionary in LillomonMaps.obstacles(map):
			assert_false(scenery.has(LillomonWorld.obstacle_picture(obstacle.kind)), "%s of %s" % [obstacle.id, map])
			assert_true(ResourceLoader.exists(LillomonWorld.obstacle_picture(obstacle.kind)) or LillomonWorld.OBSTACLES.has(obstacle.kind), "%s is drawn" % obstacle.kind)
