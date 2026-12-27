extends GutTest
## The ways a last form's own technique opens, walked from the edge of the map in the real scene: up
## to the thing, its row, through it to the find, back out, and the saved game after.

var SAVE := "user://test-side-settings-%d.cfg" % OS.get_process_id()
const WAYS := [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]
const LOOKS := {Vector2i.LEFT: "left", Vector2i.RIGHT: "right", Vector2i.UP: "up", Vector2i.DOWN: "down"}

var game: Node


func before_each() -> void:
	LilloSettings.redirect = SAVE
	LilloSettings.wipe(SAVE)
	game = await _opened()


func after_each() -> void:
	Engine.time_scale = 1.0
	LilloSettings.wipe(SAVE)
	LilloSettings.redirect = ""


func _opened() -> Node:
	var it: Node = load("res://main.tscn").instantiate()
	it.texts = LillomonTexts.for_language("es")
	add_child_autofree(it)
	it.battle_view.pause = 0.01
	await get_tree().process_frame
	it.screens.close()
	return it


func _free() -> bool:
	return not game.dialog.visible and not game.world.locked and not game.world.moving


func _through() -> void:
	for i in 3000:
		await get_tree().process_frame
		if game.dialog.asking and game.dialog._index == game.dialog._lines.size() - 1:
			game.dialog.answer(0)
		elif game.dialog.visible:
			game.dialog.advance()
		elif _free():
			return
	fail_test("the talk never ended")


## tile -> the one before it, for every tile the player can walk to from where they stand.
func _roads() -> Dictionary:
	var world: LillomonWorld = game.world
	var from := {world.player_at: world.player_at}
	var queue := [world.player_at]
	while not queue.is_empty():
		var here: Vector2i = queue.pop_front()
		for d: Vector2i in WAYS:
			var next := here + d
			if not world.person_at(next).is_empty() or not LillomonMaps.can_step(world.map, here, next, true, world.away()):
				continue
			next = LillomonMaps.landing(world.map, next)
			if from.has(next) or not LillomonMaps.exit_at(world.map, next).is_empty():
				continue
			from[next] = here
			queue.append(next)
	return from


## Walks to `to`, a step at a time.
func _walk(to: Vector2i) -> bool:
	var from := _roads()
	if not from.has(to):
		return false
	var road := [to]
	while road[0] != game.world.player_at:
		road.push_front(from[road[0]])
	for i in range(1, road.size()):
		game._calm = 100
		game.world._try_step((road[i] - road[i - 1]).sign())
		while game.world.moving:
			await get_tree().process_frame
		await _through()
		if game.world.player_at != road[i]:
			return false
	return true


## Walks beside `at`, turns to it and presses the action.
func _walk_and_press(at: Vector2i) -> bool:
	var from := _roads()
	var best := Vector2i.MAX
	for d: Vector2i in WAYS:
		if from.has(at - d) and LillomonMaps.tile(game.world.map, at - d) != LillomonMaps.LEDGE:
			best = d
			break
	if best == Vector2i.MAX or not await _walk(at - best):
		return false
	game.world.face(LOOKS[best])
	game.world.interact()
	await _through()
	return true


func _landings(map: String) -> Array:
	var found := []
	for other: String in LillomonMaps.MAPS:
		for e: Dictionary in LillomonMaps.MAPS[other].exits:
			if e.to == map:
				found.append(Vector2i(e.land[0], e.land[1]))
	return found


func _sides() -> Array:
	var found := []
	for map: String in LillomonMaps.MAPS:
		for o: Dictionary in LillomonMaps.obstacles(map):
			if o.has("techniques"):
				found.append([map, o])
	return found


func test_every_side_way_is_walked_opened_and_kept() -> void:
	Engine.time_scale = 6.0
	for side: Array in _sides():
		var map: String = side[0]
		var o: Dictionary = side[1]
		for technique: String in o.techniques:
			var flags := {"rival": true, "has_barca": true, "has_cana": true}
			for other: Dictionary in LillomonMaps.obstacles(map):
				if not other.has("techniques"):
					flags[LillomonMaps.OPENED + str(other.id)] = true
			for n: Dictionary in LillomonMaps.MAPS[map].npcs:
				flags["beaten_" + str(n.id)] = true
			game.save.flags = flags
			var owner := LillomonMonster.new(str(LillomonTechniques.FAMILIES[technique].of), 40)
			game.save.party = [owner]
			game.save.slot = 0
			if not game.in_world:
				game._enter_world()
				await _through()
			var arrived := false
			for land: Vector2i in _landings(map):
				await game._travel(map, land, "up")
				await _through()
				var at := Vector2i(o.at[0], o.at[1])
				if not WAYS.any(func(d: Vector2i) -> bool: return _roads().has(at + d)):
					continue
				arrived = true
				var name := "%s with %s" % [o.id, owner.species]
				var before := _roads()
				var breath := owner.aliento
				assert_true(await _walk_and_press(at), "%s: walked up to" % name)
				assert_true(game.save.flags.get(LillomonMaps.OPENED + str(o.id), false), "%s: opened" % name)
				assert_lt(owner.aliento, breath, "%s: paid" % name)
				assert_false(game.world.people.has(o.id), "%s: gone" % name)
				var after := _roads()
				var behind: Array = LillomonMaps.finds(map).filter(func(f: Dictionary) -> bool:
					var by := func(roads: Dictionary) -> bool: return WAYS.any(func(d: Vector2i) -> bool: return roads.has(Vector2i(f.at[0], f.at[1]) + d))
					return by.call(after) and not by.call(before))
				assert_gte(behind.size(), 1, "%s: a find is reached only now" % name)
				for f: Dictionary in behind:
					var had: int = int(game.save.bag.get(f.item, 0))
					assert_true(await _walk_and_press(Vector2i(f.at[0], f.at[1])), "%s: through it to %s" % [name, f.id])
					assert_true(game.save.flags.get("found_" + str(f.id), false), "%s: %s taken" % [name, f.id])
					assert_gt(int(game.save.bag.get(f.item, 0)), had, "%s: it is in the bag" % name)
				assert_true(await _walk(land), "%s: back out the way they came" % name)
				var kept := LillomonSave.load_from()
				assert_true(kept.flags.get(LillomonMaps.OPENED + str(o.id), false), "%s: kept open" % name)
				var again: Node = await _opened()
				again.save = kept
				again._enter_world()
				assert_eq(again.world.map, map)
				assert_false(again.world.people.has(o.id), "%s: still open after coming back" % name)
				for f: Dictionary in behind:
					assert_false(again.world.people.has(f.id), "%s: %s is not there twice" % [name, f.id])
				again.queue_free()
				break
			assert_true(arrived, "%s is reached from an edge of %s" % [o.id, map])
