extends "bot.gd"
## The whole road, from a new game to the ninth stamp, with a team at level 70: it follows the goal's
## mark and nothing else, crosses the real doors, beats who the leaders ask for and closes and reopens
## the game at each stamp. Options: --until=STAMPS, --from=SAVE.cfg (one of an earlier run).

var until_stamps := 9
var from_save := ""


func play() -> void:
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--until="):
			until_stamps = int(a.split("=")[1])
		if a.begins_with("--from="):
			from_save = a.split("=")[1]
	if from_save != "":
		DirAccess.copy_absolute(from_save, ProjectSettings.globalize_path(SAVE))
		await reopen()
		await settle()
	else:
		await boot()
		game.screens.play_pressed.emit()
		await frame(2)
		game.screens.slot_chosen.emit(0)
		await frame(2)
		game.screens.hero_chosen.emit("chico")
		await frame(2)
		game.screens.difficulty_chosen.emit("normal")
		await settle()
		await follow_goal()
		await pump(func() -> bool: return game.save.flags.get("rival", false) and idle(), 30000, "first lillomon and rival")
		team()
		catch_wild = true
	var stalled := 0
	var last := ""
	for round in 400:
		if game.save.stamps.size() >= until_stamps:
			break
		var state := "%s|%s|%s|%d" % [game.save.goal()[0], game.world.map, game.save.stamps, game.save.flags.size()]
		stalled = stalled + 1 if state == last else 0
		last = state
		if stalled >= 3:
			note("STALLED at %s" % state)
			break
		game.save.heal()
		await step()
	say("road ends: stamps %s goal %s party %s money %d played %d" % [game.save.stamps, game.save.goal()[0], party(), game.save.money, int(game.save.played)])
	keep("road_%d" % game.save.stamps.size())


func keep(name: String) -> void:
	game._keep()
	DirAccess.copy_absolute(ProjectSettings.globalize_path(SAVE), OUT + "saves/%s.cfg" % name)
	say("saved copy %s" % name)


func team() -> void:
	var picked: Array = []
	var elements := {}
	for id: String in LillomonBestiary.SPECIES:
		var s: Dictionary = LillomonBestiary.SPECIES[id]
		if s.get("evolves", "") != "" or LillomonBestiary.legendary(id) or s.get("legend", false):
			continue
		if elements.has(s.element) or picked.size() >= 5:
			continue
		elements[s.element] = true
		picked.append(id)
	strong_team(70, picked)
	say("strong team: %s" % party())


func step() -> void:
	var key: String = game.save.goal()[0]
	var stamps: int = game.save.stamps.size()
	if key == "goal_catch":
		if await follow_goal() == "here":
			await graze(func() -> bool: return game.save.captures >= 3)
		return
	var r := await follow_goal()
	say("follow(%s): %s" % [key, r])
	if r == "moved":
		return
	if r == "there":
		var h: Dictionary = LillomonAtlas.heading(game.save, game.world.map)
		var who: Dictionary = LillomonMaps.npc_at(game.world.map, h.at, game.world.away())
		if who.is_empty():
			var id: String = game.world.person_at(h.at)
			say("at the goal's tile stands '%s', sign '%s'" % [id, LillomonMaps.sign_at(game.world.map, h.at)])
			game._action()
			await frame(2)
			await settle()
		else:
			await beat(who.id)
		if game.save.stamps.size() > stamps:
			say("=== STAMP %d: %s, flags has_*: %s" % [game.save.stamps.size(), game.save.stamps.back(), game.save.flags.keys().filter(func(k: String) -> bool: return k.begins_with("has_"))])
			keep("stamp_%d" % game.save.stamps.size())
			await kill()
			await reopen()
			await settle()
		return
	if r == "stuck":
		await unblock()


## Opens whatever obstacle of this map can be reached, with the creature that can.
func unblock() -> void:
	var map: String = game.world.map
	for o: Dictionary in LillomonMaps.obstacles(map):
		if game.save.flags.get(LillomonMaps.OPENED + str(o.id), false):
			continue
		var at := Vector2i(o.at[0], o.at[1])
		var spots: Array = [at + Vector2i.UP, at + Vector2i.DOWN, at + Vector2i.LEFT, at + Vector2i.RIGHT]
		var way := path_to(spots)
		if way.size() == 1 and way[0] == null and not (here() in spots):
			continue
		if not o.has("item") and LillomonField.openers(game.save.party, o).is_empty():
			var found := ""
			for id: String in LillomonBestiary.SPECIES:
				var m := LillomonMonster.new(id, 70)
				if not LillomonField.openers([m], o).is_empty():
					found = id
					if LillomonBestiary.SPECIES[id].get("evolves", "") == "":
						break
			say("OBSTACLE %s (%s) wants %s rank %s: nobody of the team; bringing %s" % [o.id, o.kind, o.get("elements", o.get("techniques", [])), o.get("rank", 0), found])
			if found != "":
				game.save.party[game.save.party.size() - 1] = LillomonMonster.new(found, 70)
		say("> obstacle %s at %s" % [o.id, at])
		await use(at)
		say("  opened: %s" % game.save.flags.get(LillomonMaps.OPENED + str(o.id), false))


## Beats trainer `id` wherever they stand, and before them whoever they ask for.
func beat(id: String, depth := 0) -> void:
	if depth > 4:
		return
	var where: String = LillomonMaps.trainers().get(id, game.world.map)
	var who: Dictionary = LillomonMaps.npc(where, id)
	var instead: Dictionary = who.get("instead", {})
	for other: String in who.get("needs", []):
		if game.save.flags.get("beat_" + other, false):
			continue
		if instead.get(other, []).any(func(flag: String) -> bool: return game.save.flags.get(flag, false)):
			continue
		await beat(other, depth + 1)
	if game.world.map != where:
		say("> going to %s for %s" % [where, id])
		if not await travel(where):
			return
	game.save.heal()
	if not game.world.people.has(id):
		await unblock()
	await talk(id)
	if not game.save.flags.get("beat_" + id, false):
		var path := path_to([person(id) + Vector2i.UP, person(id) + Vector2i.DOWN, person(id) + Vector2i.LEFT, person(id) + Vector2i.RIGHT])
		if path.size() == 1 and path[0] == null:
			await unblock()
			await talk(id)
	say("  beat_%s: %s" % [id, game.save.flags.get("beat_" + id, false)])


func graze(done: Callable) -> void:
	var map: String = game.world.map
	var lair: String = LillomonMaps.lair(map)
	var tiles: Array = []
	var size := LillomonMaps.size(map)
	for y in size.y:
		for x in size.x:
			if lair.contains(LillomonMaps.tile(map, Vector2i(x, y))):
				tiles.append(Vector2i(x, y))
	var i := 0
	for round in 300:
		if done.call() or game.world.map != map:
			return
		var reach: Array = tiles.filter(func(t: Vector2i) -> bool: return t != here())
		await walk_to([reach[(i * 7) % reach.size()]])
		i += 1
