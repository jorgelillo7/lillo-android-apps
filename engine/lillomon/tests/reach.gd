extends RefCounted
## The ground a player can walk to on one map, for the tests that ask what is within reach.

const SIDES := [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]


## Every tile of `map` come to from `starts` (every way out of it when null), as a set of tiles. The obstacles
## stand but those whose id is in `opened`; everybody is in their place but the ids in `away`; `afloat` goes by
## boat too; nothing steps on the tiles of `barred`.
static func tiles(map: String, opened: Array = [], starts: Variant = null, afloat := false, away: Array = [], barred: Array = []) -> Dictionary:
	var shut := {}
	for thing: Dictionary in LillomonMaps.obstacles(map):
		if not opened.has(thing.id):
			shut[_at(thing)] = true
	for at: Vector2i in barred:
		shut[at] = true
	var seen := {}
	var queue: Array = ways_out(map) if starts == null else (starts as Array).duplicate()
	while not queue.is_empty():
		var here: Vector2i = queue.pop_back()
		if seen.has(here) or shut.has(here):
			continue
		seen[here] = true
		for side: Vector2i in SIDES:
			if not shut.has(here + side) and LillomonMaps.can_step(map, here, here + side, afloat, away):
				queue.append(LillomonMaps.landing(map, here + side))
	return seen


## [method tiles] with every obstacle out of the way.
static func opened_up(map: String, starts: Variant = null, afloat := false, away: Array = []) -> Dictionary:
	return tiles(map, obstacles(map), starts, afloat, away)


## The ids of every obstacle of `map`.
static func obstacles(map: String) -> Array:
	return LillomonMaps.obstacles(map).map(func(thing: Dictionary) -> String: return thing.id)


## The tiles of the ways out of `map`; those `open` says no to left out.
static func ways_out(map: String, open := func(_exit: Dictionary) -> bool: return true) -> Array:
	return LillomonMaps.MAPS[map].exits.filter(open).map(_at)


## The tiles of what lies on the ground of `map`.
static func finds(map: String) -> Array:
	return LillomonMaps.finds(map).map(_at)


## True when a tile next to `at` is in `reached`: what stands on `at` can be faced from there.
static func beside(reached: Dictionary, at: Vector2i) -> bool:
	return SIDES.any(func(side: Vector2i) -> bool: return reached.has(at + side))


static func _at(thing: Dictionary) -> Vector2i:
	return Vector2i(thing.at[0], thing.at[1])
