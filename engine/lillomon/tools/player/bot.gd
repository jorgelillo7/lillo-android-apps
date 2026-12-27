extends SceneTree
## Plays the game that runs, main.tscn, by walking, talking and fighting at twelve times the speed, and
## writes what it met: every line said, every goal, and with "!!!" whatever is wrong. It has a save of
## its own. A run extends this and fills play().
## Options: --out=DIR (for the log, the saves and the pictures), --tag=NAME, --lang=es|en, --size=WxH.

var OUT := "user://player/"
var SAVE := "user://player-%d.cfg" % OS.get_process_id()
var game: Node
var port: SubViewport
var lang := "es"
var size := Vector2i(720, 1560)
var tag := "bot"
var _log: FileAccess
var _seen_lines: Array = []
var _seen_q := false
var frames := 0
var idle_locked := 0
var hour := 12
var day := 20000
## Asked for every question: (lines, answers) -> index, or -1 for the first answer.
var answerer := Callable()
## Asked when a screen is up and the bot does not know it: () -> bool (handled).
var on_screen := Callable()
var catch_wild := false
var run_from_wild := true
var last_goal := ""
var shots := 0
var _screen_for := 0
var speed := 12.0


func _initialize() -> void:
	_go.call_deferred()


func _go() -> void:
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--lang="):
			lang = a.split("=")[1]
		if a.begins_with("--size="):
			var p := a.split("=")[1].split("x")
			size = Vector2i(int(p[0]), int(p[1]))
		if a.begins_with("--tag="):
			tag = a.split("=")[1]
		if a.begins_with("--out="):
			OUT = a.split("=")[1].trim_suffix("/") + "/"
	for folder: String in ["logs", "saves", "shots"]:
		DirAccess.make_dir_recursive_absolute(OUT + folder)
	LilloSettings.redirect = SAVE
	LilloSettings.wipe(SAVE)
	_log = FileAccess.open(OUT + "logs/%s.log" % tag, FileAccess.WRITE)
	Engine.time_scale = speed
	OS.low_processor_usage_mode = false
	Engine.max_fps = 0
	await play()
	say("END of run, frames %d" % frames)
	LilloSettings.wipe(SAVE)
	_log.close()
	quit()


func play() -> void:
	pass


func say(words: String) -> void:
	var where := ""
	if game != null and is_instance_valid(game) and game.world.map != "":
		where = "[%s %d,%d] " % [game.world.map, game.world.player_at.x, game.world.player_at.y]
	_log.store_line(where + words)
	_log.flush()
	print(where + words)


func note(words: String) -> void:
	say("!!! " + words)


func boot() -> void:
	port = SubViewport.new()
	port.size = size
	port.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	var scale := 720.0 / minf(size.x, size.y)
	port.size_2d_override = Vector2i(roundi(size.x * scale), roundi(size.y * scale))
	port.size_2d_override_stretch = true
	root.add_child(port)
	game = load("res://main.tscn").instantiate()
	game.texts = LillomonTexts.for_language(lang)
	port.add_child(game)
	game.leave = func() -> void: note("leave() called: the game would close")
	game.rng.seed = 7
	game.clock = func() -> int: return hour
	game.today = day
	_seen_lines = []
	await frame(2)


## Kills the app: with `paused`, the phone told it first.
func kill(paused := true) -> void:
	if paused:
		game.notification(MainLoop.NOTIFICATION_APPLICATION_PAUSED)
	say("--- KILL (paused %s) goal '%s' dialog %s fight %s screens %s locked %s" % [paused, game.goal.text, game.dialog.visible, game.battle_view.visible, game.screens.visible, game.world.locked])
	port.queue_free()
	game = null
	await frame(3)


## Opens the game again and continues slot `slot` from the title, as a player does.
func reopen(slot := 0) -> void:
	await boot()
	if not game.at_title:
		note("reopened and not at the title")
	game.screens.play_pressed.emit()
	await frame(2)
	game.screens.slot_chosen.emit(slot)
	await frame(3)
	say("--- REOPENED at %s %s, party %s, goal '%s'" % [game.world.map, game.world.player_at, party(), game.goal.text])


func party() -> String:
	var out: Array = []
	for m: LillomonMonster in game.save.party:
		out.append("%s:%d(%d/%d)" % [m.species, m.level, m.hp, m.max_hp()])
	return ",".join(out)


func frame(n := 1) -> void:
	for i in n:
		await process_frame
		frames += 1
		if game == null or not is_instance_valid(game):
			continue
		var busy: bool = game.dialog.visible or game.battle_view.visible or game.screens.visible or game.transition.fade > 0.0 or game.padel.visible or game.darts.visible or game.world.moving
		if game.in_world and game.world.locked and not busy:
			idle_locked += 1
			if idle_locked == 3000:
				note("SOFTLOCK? world locked with nothing on screen for 3000 frames")
		else:
			idle_locked = 0
		if game.in_world and game.goal.text != last_goal:
			last_goal = game.goal.text
			var h: Dictionary = LillomonAtlas.heading(game.save, game.world.map)
			say("GOAL %s | key %s | heading map=%s at=%s exits=%s" % [last_goal.replace("\n", " / "), game.save.goal()[0], h.map, h.at, h.exits])


## Real seconds of the game's clock, whatever the frame rate.
func wait(seconds: float) -> void:
	var from := Time.get_ticks_msec()
	while Time.get_ticks_msec() - from < seconds * 1000.0 / Engine.time_scale:
		await frame()


func answers_of() -> Array:
	var out: Array = []
	for b: Node in game.dialog._answers.find_children("*", "Button", true, false):
		out.append((b as Button).text)
	return out


func _hear() -> void:
	var d: Node = game.dialog
	if d._lines != _seen_lines or (d.asking and not _seen_q and d.at_question() and d.answers_ready()):
		if d._lines != _seen_lines:
			_seen_q = false
			say("%s: %s" % [d._name.text if d._name.visible else "-", " | ".join(d._lines.map(func(l: Variant) -> String: return str(l)))])
			_seen_lines = d._lines
		if d.asking and d.at_question() and d.answers_ready():
			_seen_q = true
			say("   ? %s" % [answers_of()])


## One decision on whatever is on screen, then a frame. Returns true when it did something.
func tick() -> bool:
	var d: Node = game.dialog
	var did := true
	if game.padel.visible:
		game._action()
	elif game.darts.visible and not d.visible:
		if frames % 20 == 0:
			game._action()
	elif d.visible:
		_hear()
		if d.asking and d.at_question():
			if d.answers_ready():
				var pick := -1
				if answerer.is_valid():
					pick = answerer.call(d._lines, answers_of())
				if pick == -2:
					say("   -> Back")
					game._back("system")
				elif pick != -3:
					say("   -> %d" % maxi(pick, 0))
					d.answer(maxi(pick, 0))
		else:
			game._action()
	elif game.screens.visible:
		if on_screen.is_valid() and on_screen.call():
			pass
		elif not game.save.started() and game.in_world:
			game.screens.starter_chosen.emit("lagarroca")
		elif game.screens.find_child("Names", true, false) != null and not game.screens.find_child("Names", true, false).is_queued_for_deletion():
			game.screens.name_chosen.emit("Vera")
		else:
			_screen_for += 1
			if _screen_for % 30 == 0:
				var names: Array = []
				for b: Node in game.screens.find_children("*", "Button", true, false):
					names.append((b as Button).text)
				say("   screen up, buttons %s: going back" % [names.slice(0, 12)])
				game._back("system")
			did = false
	elif game.battle_view.visible:
		var view: Node = game.battle_view
		var b: LillomonBattle = view.battle
		if b.must_switch and view._overlay != null:
			var team: Array = b.party
			view._close_overlay()
			view._choose(LillomonBattle.SWITCH + str(team.find(LillomonBattle._first_up(team))), true)
		elif not view._busy:
			if b.yielded != null:
				view._choose(LillomonBattle.ITEM + b.treats()[0] if catch_wild and not b.treats().is_empty() else LillomonBattle.LEAVE)
			else:
				view._choose(LillomonBattle.best_choice(b.mine, b.foe))
		else:
			view._tapped = true
	else:
		did = false
	await frame()
	return did


## Plays whatever is on screen until `until` says stop.
func pump(until: Callable, most := 20000, what := "") -> bool:
	for i in most:
		if until.call():
			return true
		await tick()
	note("pump gave up: %s (dialog %s lines %s, fight %s, screens %s, locked %s)" % [what, game.dialog.visible, game.dialog._lines, game.battle_view.visible, game.screens.visible, game.world.locked])
	return false


func idle() -> bool:
	return game.in_world and not game.world.locked and not game.dialog.visible and not game.battle_view.visible and not game.screens.visible and game.transition.fade == 0.0 and not game.world.moving and not game.padel.visible and not game.darts.visible


## Until the world is the player's again.
func settle(most := 20000) -> bool:
	return await pump(idle, most, "settle")


func w() -> Node:
	return game.world


func here() -> Vector2i:
	return game.world.player_at


func blocked_tile(at: Vector2i) -> bool:
	return game.world.person_at(at) != ""


## The steps from where the player stands to one of `goals`, as directions; [] when there is no way
## (or the player is there). Other maps' doors are walked round unless `through`.
func path_to(goals: Array, through := false) -> Array:
	var map: String = game.world.map
	var start := here()
	var came := {start: start}
	var queue: Array = [start]
	var away: Array = game.world.away()
	var found := Vector2i(-99, -99)
	while not queue.is_empty():
		var at: Vector2i = queue.pop_front()
		if at in goals:
			found = at
			break
		for d: Vector2i in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
			var to: Vector2i = at + d
			if not LillomonMaps.can_step(map, at, to, game.world.afloat, away) or blocked_tile(to):
				continue
			var land: Vector2i = LillomonMaps.landing(map, to)
			if land != to and blocked_tile(land):
				continue
			if came.has(land):
				continue
			if not through and not (land in goals) and not LillomonMaps.exit_at(map, land).is_empty():
				continue
			came[land] = at
			queue.append(land)
	if found == Vector2i(-99, -99):
		return [null]
	var steps: Array = []
	var at := found
	while at != start:
		var from: Vector2i = came[at]
		var d: Vector2i = at - from
		steps.push_front(Vector2i(signi(d.x), signi(d.y)))
		at = from
	return steps


## Walks, by held direction, to one of `goals`. Wild fights and whatever comes up are played and the
## way taken up again. False when no way is found.
func walk_to(goals: Array, through := false) -> bool:
	var map: String = game.world.map
	for attempt in 400:
		if not await settle():
			return false
		if game.world.map != map:
			return true
		if here() in goals:
			game.pad.release()
			return true
		var steps := path_to(goals, through)
		if steps.size() == 1 and steps[0] == null:
			note("no way from %s to %s on %s" % [here(), goals, map])
			return false
		for i in steps.size():
			var step: Vector2i = steps[i]
			var before := here()
			var lifts: bool = i == steps.size() - 1 or steps[i + 1] != step
			game.pad._point(step)
			var waited := 0
			while here() == before and free_or_moving() and game.world.map == map and waited < 400:
				if lifts and game.world.moving:
					game.pad.release()
				await frame()
				waited += 1
			if game.world.map != map:
				game.pad.release()
				await settle()
				return true
			if not free_or_moving() or here() == before:
				break
		game.pad.release()
		while game.world.moving:
			await frame()
	note("walk_to gave up toward %s" % [goals])
	return false


func free_or_moving() -> bool:
	return game.in_world and not game.world.locked and not game.dialog.visible and not game.battle_view.visible and not game.screens.visible


func turn(d: Vector2i) -> void:
	for n: String in LillomonWorld.DIRECTIONS:
		if LillomonWorld.DIRECTIONS[n] == d:
			game.world.face(n)


## Walks beside tile `at` and faces it. False when it cannot be reached.
func stand_by(at: Vector2i) -> bool:
	var map: String = game.world.map
	for attempt in 6:
		var spots: Array = []
		for d: Vector2i in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
			spots.append(at + d)
		if not (here() in spots):
			var steps := path_to(spots)
			if steps.size() == 1 and steps[0] == null:
				note("cannot stand by %s on %s" % [at, map])
				return false
			if not await walk_to(spots):
				return false
		if here() in spots:
			await settle()
			if here() in spots:
				turn(at - here())
				await frame(2)
				return true
	return false


## Presses the action button facing tile `at`, and plays what follows.
func use(at: Vector2i) -> bool:
	if not await stand_by(at):
		return false
	game._action()
	await frame(2)
	await settle()
	return true


func person(id: String) -> Vector2i:
	return game.world.people[id].at if game.world.people.has(id) else Vector2i(-99, -99)


func talk(id: String) -> bool:
	if not game.world.people.has(id):
		note("nobody called %s on %s" % [id, game.world.map])
		return false
	say("> talk %s" % id)
	return await use(person(id))


func read(key: String) -> bool:
	for s: Dictionary in LillomonMaps.MAPS[game.world.map].get("signs", []):
		if s.text == key:
			say("> read %s" % key)
			return await use(Vector2i(s.at[0], s.at[1]))
	note("no sign %s on %s" % [key, game.world.map])
	return false


## Walks through the door of this map that leads to `to` (the first that can be reached).
func cross(to: String) -> bool:
	var map: String = game.world.map
	var doors: Array = []
	for e: Dictionary in LillomonMaps.MAPS[map].exits:
		if e.to == to:
			doors.append(Vector2i(e.at[0], e.at[1]))
	if doors.is_empty():
		note("no door from %s to %s" % [map, to])
		return false
	if not await walk_to(doors):
		return false
	await settle()
	if game.world.map != to:
		note("crossed toward %s and stand on %s %s" % [to, game.world.map, here()])
		return false
	say("> crossed %s -> %s, landed %s; place card '%s'" % [map, to, here(), ""])
	return true


## Follows the atlas over several maps to `to`.
func travel(to: String) -> bool:
	for hop in 40:
		if game.world.map == to:
			return true
		var way: Array = LillomonAtlas.way(game.world.map, to, game.save.stamps, game.save.flags)
		if way.size() < 2:
			note("the atlas knows no way from %s to %s" % [game.world.map, to])
			return false
		if not await cross(way[1]):
			return false
	return false


## Where the game's own goal points from here: follows it one map, or to its tile. Returns
## "there" (stand by the goal's tile), "moved", "stuck".
func follow_goal() -> String:
	var h: Dictionary = LillomonAtlas.heading(game.save, game.world.map)
	if h.at != -Vector2i.ONE:
		return "there" if await stand_by(h.at) else "stuck"
	if h.exits.is_empty():
		return "here" if h.map == game.world.map else "stuck"
	var map: String = game.world.map
	for e: Vector2i in h.exits:
		var exit: Dictionary = LillomonMaps.exit_at(map, e)
		if not LillomonMaps.exit_open(exit, game.save.stamps, game.save.flags):
			note("the goal's mark points at a shut door %s of %s (to %s)" % [e, map, exit.to])
	if not await walk_to(h.exits):
		return "stuck"
	await settle()
	return "moved" if game.world.map != map else "stuck"


func strong_team(level := 70, species: Array = ["acequion", "lagarroca", "chispin", "cangrillo"]) -> void:
	var team: Array = []
	for s: String in species:
		team.append(LillomonMonster.new(s, level))
	for m: LillomonMonster in team:
		game.save.meet(m.species)
	game.save.party = team
	game.save.note_owned()


func heal() -> void:
	game.save.heal()


func shot(name: String) -> void:
	if DisplayServer.get_name() == "headless":
		return
	await frame(3)
	port.get_texture().get_image().save_png(OUT + "shots/%s.png" % name)
	say("shot %s" % name)
