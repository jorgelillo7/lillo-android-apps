extends GutTest
## What the towns' tests share: the same questions asked of each one's maps.

const Reach := preload("res://tests/reach.gd")


## A game saved on `at` of `map` as it was written, opened again.
func reopened(map: String, at: Vector2i, flags := {}, stamps: Array = [], team: Array = [["cangrillo", 20]]) -> LillomonSave:
	var save := LillomonSave.new()
	save.party = team.map(func(one: Array) -> LillomonMonster: return LillomonMonster.new(one[0], one[1]))
	save.flags = {"rival": true}
	save.flags.merge(flags)
	save.stamps = stamps.duplicate()
	save.map = map
	save.at = at
	save.rest_map = map
	save.rest_at = at
	return LillomonSave.from_dict(save.to_dict())


## Fails on the first tile of the `size` first of `map` where a game kept with `flags` and `stamps` does not
## wake on ground of `free`.
func wakes_within(map: String, size: Vector2i, free: Dictionary, flags := {}, stamps: Array = []) -> void:
	for y in size.y:
		for x in size.x:
			var again := reopened(map, Vector2i(x, y), flags, stamps)
			if again.map != map or not free.has(again.at):
				fail_test("%s %d,%d wakes on %s %s" % [map, x, y, again.map, again.at])
				return
	pass_test("all of %s" % map)


## A game kept on any tile that was walked on in `rows`, the older ground of `map`, with the obstacles of `opened`
## out of the way: it opens on the same tile, or on one of `reached` when that one is no longer ground.
func stays_on_the_older_ground(map: String, rows: Array, reached: Dictionary, opened: Array = []) -> void:
	var flags := {}
	for id: String in opened:
		flags[LillomonMaps.OPENED + id] = true
	for y in rows.size():
		for x in str(rows[y]).length():
			if not LillomonMaps.WALKABLE.contains(str(rows[y])[x]):
				continue
			var at := Vector2i(x, y)
			var save := reopened(map, at, flags)
			assert_eq(save.map, map, "%s %s opens in its own map" % [map, at])
			assert_true(LillomonMaps.stands(map, save.at, save.flags), "%s %s stands on open ground" % [map, at])
			assert_eq(save.rest_map, map, "%s %s still rests there" % [map, at])
			if LillomonMaps.walkable(map, at) and not LillomonMaps.shut_in(map, at, save.flags):
				assert_eq(save.at, at, "%s %s does not move" % [map, at])
			else:
				assert_true(reached.has(save.at), "%s %s can walk out from %s" % [map, at, save.at])


## Everybody of `map`, both ends of whoever walks, every sign and every find but those of `kept_back` can be
## walked up to from `reached`, and no building's picture is drawn over them.
func reached_and_seen(map: String, reached: Dictionary, kept_back: Array = []) -> void:
	var tile := LillomonTiles.SIZE
	var spots := {}
	for who: Dictionary in LillomonMaps.MAPS[map].npcs:
		spots[who.id] = Vector2i(who.at[0], who.at[1])
		if who.has("walks"):
			spots[who.id + " far"] = Vector2i(who.walks[0], who.walks[1])
	for sign: Dictionary in LillomonMaps.MAPS[map].signs:
		spots[sign.text] = Vector2i(sign.at[0], sign.at[1])
	for find: Dictionary in LillomonMaps.finds(map):
		if not kept_back.has(find.id):
			spots[find.id] = Vector2i(find.at[0], find.at[1])
	for id: String in spots:
		var at: Vector2i = spots[id]
		assert_true(reached.has(at) or Reach.beside(reached, at), "%s of %s is reached" % [id, map])
		for b: Dictionary in LillomonTiles.buildings(map):
			var art: Texture2D = load(b.picture)
			var foot: int = (b.at.y + b.size.y) * tile
			var box := Rect2(b.at.x * tile, foot - art.get_height(), art.get_width(), art.get_height())
			assert_false((at.y + 1) * tile < foot and box.has_point(Vector2(at) * tile + Vector2.ONE * tile / 2.0), "%s of %s is not behind %s" % [id, map, b.picture.get_file()])


## Every way out, person, sign, obstacle and find of `map` is come to from its first way in with its obstacles
## open, and the first way in from every other.
func everything_joined(map: String) -> void:
	var place: Dictionary = LillomonMaps.MAPS[map]
	var doors := Reach.ways_out(map)
	var free := Reach.opened_up(map, [doors[0]])
	for exit: Dictionary in place.exits:
		var at := Vector2i(exit.at[0], exit.at[1])
		assert_true(free.has(at), "%s: the way to %s" % [map, exit.to])
		assert_true(Reach.opened_up(map, [at]).has(doors[0]), "%s: and back from %s" % [map, exit.to])
	for thing: Dictionary in place.npcs + place.signs + LillomonMaps.obstacles(map) + LillomonMaps.finds(map):
		assert_true(Reach.beside(free, Vector2i(thing.at[0], thing.at[1])), "%s: %s" % [map, thing.get("id", thing.get("text", ""))])


## Every way out of `map` lands on open ground that is no way out itself, one step from the way back, which lands
## on open ground too.
func ways_agree(map: String) -> void:
	for exit: Dictionary in LillomonMaps.MAPS[map].exits:
		var land := Vector2i(exit.land[0], exit.land[1])
		assert_true(LillomonMaps.walkable(exit.to, land), "%s lands on ground in %s" % [map, exit.to])
		assert_true(LillomonMaps.exit_at(exit.to, land).is_empty(), "and not on a way out of %s" % exit.to)
		var back: Array = LillomonMaps.MAPS[exit.to].exits.filter(func(b: Dictionary) -> bool: return b.to == map)
		assert_false(back.is_empty(), "%s has a way back to %s" % [exit.to, map])
		for b: Dictionary in back:
			assert_true(LillomonMaps.walkable(map, Vector2i(b.land[0], b.land[1])), "%s comes back to ground in %s" % [exit.to, map])
		assert_true(back.any(func(b: Dictionary) -> bool: return (Vector2i(b.at[0], b.at[1]) - land).length() < 2.0), "%s: the way back is one step from %s" % [exit.to, land])


## The optional fighters of `fights` (map -> ids): off the ways out, asked for by nobody, with a tenth of the
## coins and a thing to hand over.
func fights_are_optional(fights: Dictionary) -> void:
	var lead := LillomonMaps.npc("bar", "primo_ruben")
	for map: String in fights:
		for id: String in fights[map]:
			var who := LillomonMaps.npc(map, id)
			assert_true(LillomonMaps.trainers().has(id), "%s fights" % id)
			assert_eq(who.get("pays", 1.0), 0.1, id)
			assert_true(who.has("gives"), "%s hands something over" % id)
			assert_false(lead.needs.has(id), "nobody asks for %s" % id)
			for exit: Dictionary in LillomonMaps.MAPS[map].exits:
				assert_ne(Vector2i(who.at[0], who.at[1]), Vector2i(exit.at[0], exit.at[1]), "%s is off the way out" % id)


## Every tile of `map` come to by whoever holds no stamp and has opened nothing.
func reached_at_first(map: String) -> Dictionary:
	return Reach.tiles(map, [], Reach.ways_out(map, func(exit: Dictionary) -> bool: return LillomonMaps.exit_open(exit, [])))
