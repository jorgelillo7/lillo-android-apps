extends GutTest
## Rivas's town on the plateau: two maps hung from the lagoon by a lane, off the road.

const TOWN := ["rivas_centro", "covibar"]
const SEVEN := ["pano", "chatarra", "maqueta", "cantil", "claustro", "yeso", "hogaza"]


func test_the_town_is_a_branch_reached_only_by_the_lane_from_the_lagoon() -> void:
	var lane := LillomonMaps.exit_at("rivas", Vector2i(6, 0))
	assert_eq([lane.to, lane.land], ["rivas_centro", [10, 28]])
	for y in range(1, 6):
		assert_true(LillomonMaps.walkable("rivas", Vector2i(6, y)), "the lane is walked at row %d" % y)
	for map: String in LillomonMaps.MAPS:
		for e: Dictionary in LillomonMaps.MAPS[map].exits:
			if e.to in TOWN and not map in TOWN:
				assert_eq([map, e.at], ["rivas", [6, 0]], "no other way goes up to the town")
	for map: String in TOWN:
		for e: Dictionary in LillomonMaps.MAPS[map].exits:
			assert_has(TOWN + ["rivas"], e.to, "%s leads nowhere new" % map)
			assert_false(e.has("stamp") or e.has("flag"), "%s to %s asks for nothing" % [map, e.to])
			var land := Vector2i(e.land[0], e.land[1])
			assert_true(LillomonMaps.walkable(e.to, land), "%s lands on ground in %s" % [map, e.to])
			assert_true(LillomonMaps.exit_at(e.to, land).is_empty(), "and not on a way out")
	assert_eq(LillomonMaps.MAPS.covibar.exits.map(func(e: Dictionary) -> String: return e.to), ["rivas_centro", "rivas_centro"], "Covibar is the end of the branch")
	assert_eq(LillomonAtlas.way("covibar", "cantiles", SEVEN + ["carrizo"]), ["covibar", "rivas_centro", "rivas", "cantiles"])
	assert_eq(LillomonAtlas.way("mejorada", "covibar", SEVEN), ["mejorada", "riosur", "rivas", "rivas_centro", "covibar"])
	assert_true(LillomonAtlas.way("mejorada", "covibar", SEVEN.slice(0, 6)).is_empty(), "nobody is up there before the boat")
	for map: String in TOWN:
		assert_false(LillomonMaps.STATIONS.has(map), "no train goes up")


func test_the_road_down_the_river_does_not_pass_through_the_town() -> void:
	assert_eq(LillomonAtlas.way("mejorada", "cantiles", SEVEN + ["carrizo"]), ["mejorada", "riosur", "rivas", "cantiles"])
	var shop: Dictionary = LillomonMaps.npc("rivas", "tendera_rivas")
	var vet: Dictionary = LillomonMaps.npc("rivas", "vet_rivas")
	assert_eq([shop.at, vet.at], [[9, 5], [14, 5]], "the shop and the vet stay by the lagoon")
	for map: String in TOWN:
		for n: Dictionary in LillomonMaps.MAPS[map].npcs:
			assert_false(n.has("shop") or n.has("vet") or n.has("stamp"), "%s keeps nothing the road needs" % n.id)
	assert_eq(LillomonAtlas.GOALS.goal_rivas, ["rivas", []], "the goal is still the lagoon")


func test_the_town_sits_north_west_of_the_lagoon_on_the_river_s_sheet() -> void:
	assert_eq(LillomonAtlas.SHEETS[4], Vector2i(3, 3))
	assert_eq(LillomonAtlas.spot("rivas") - LillomonAtlas.spot("rivas_centro"), Vector2i(1, 1))
	assert_eq(LillomonAtlas.spot("rivas_centro") - LillomonAtlas.spot("covibar"), Vector2i.DOWN, "Covibar is north of the centre")
	assert_eq(LillomonAtlas.spot("rivas") - LillomonAtlas.spot("riosur"), Vector2i.DOWN, "the river still comes down from the north")
	for map: String in TOWN + ["riosur", "velilla", "rivas", "cantiles"]:
		assert_eq(LillomonAtlas.sheet_of(map), 4)
		var spot := LillomonAtlas.spot(map)
		assert_true(spot.x < 3 and spot.y < 3, "%s is on the sheet" % map)


func test_wild_creatures_of_the_town_live_only_in_its_parks_at_the_lagoon_s_levels() -> void:
	var parks := {"rivas_centro": [Rect2i(1, 10, 8, 6), Rect2i(33, 19, 10, 8)], "covibar": [Rect2i(1, 19, 9, 9)]}
	for map: String in TOWN:
		assert_eq(LillomonMaps.MAPS[map].levels, [32, 35])
		var size := LillomonMaps.size(map)
		var tall := 0
		for y in size.y:
			for x in size.x:
				if LillomonMaps.tile(map, Vector2i(x, y)) == ",":
					tall += 1
					assert_true(parks[map].any(func(park: Rect2i) -> bool: return park.has_point(Vector2i(x, y))), "%s (%d, %d) is in a park" % [map, x, y])
		assert_gt(tall, 0, "%s has tall grass" % map)
		for n: Dictionary in LillomonMaps.MAPS[map].npcs:
			for one: Array in n.get("team", []):
				assert_between(int(one[1]), 35, 36, "%s fights at the lagoon's level" % n.id)


func test_a_game_kept_anywhere_by_the_lagoon_before_the_lane_wakes_on_ground_by_the_lagoon() -> void:
	var size := LillomonMaps.size("rivas")
	for y in size.y:
		for x in size.x:
			var save := LillomonSave.new()
			save.party = [LillomonMonster.new("cangrillo", 35)]
			save.flags = {"rival": true, "has_barca": true}
			save.stamps = SEVEN.duplicate()
			save.map = "rivas"
			save.at = Vector2i(x, y)
			var again := LillomonSave.from_dict(save.to_dict())
			if again.map != "rivas" or not LillomonMaps.WALKABLE.contains(LillomonMaps.tile("rivas", again.at)):
				fail_test("rivas %d,%d wakes on %s %s" % [x, y, again.map, again.at])
				return
	pass_test("all of them")
