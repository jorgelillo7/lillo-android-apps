extends "road.gd"
## From the ninth stamp to the ending told and the square after it: the fair, the watchman, a loss half
## way up the Last Stage, and the game closed inside the Casa and while the ending is told.
## Option: --from=SAVE.cfg, a game with nine stamps (road.gd leaves road_9.cfg in its saves).


func play() -> void:
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--from="):
			from_save = a.split("=")[1]
	DirAccess.copy_absolute(from_save, ProjectSettings.globalize_path(SAVE))
	hour = 15
	await reopen()
	await settle()
	for round in 60:
		if game.save.flags.get("beat_sereno", false):
			break
		game.save.heal()
		await step()
	if not game.save.flags.get("beat_sereno", false) or game.world.map != "noria":
		note("the way to the watchman did not end at the wheel")
		return
	await read("sign_teleferico")
	await cross("sol")
	say("at %s goal %s heading %s" % [game.world.map, game.save.goal()[0], LillomonAtlas.heading(game.save, game.world.map)])
	for id: String in game.world.people.keys():
		await talk(id)
	for sign: Dictionary in LillomonMaps.MAPS["sol"].signs:
		await read(sign.text)
	keep("sol")
	var six: Array = LillomonMaps.stage_fighters()
	for i in six.size():
		var id: String = six[i]
		game.save.heal()
		await climb_to(i)
		say("in %s: heading %s" % [game.world.map, LillomonAtlas.heading(game.save, game.world.map)])
		if i == 2:
			await beat_lose(id)
			await climb_to(i)
		if i == 5:
			break
		await beat(id)
		say("money %d" % game.save.money)
		if i == 3:
			await kill()
			await reopen()
			await settle()
			say("reopened inside the Casa: %s, beaten %s" % [game.world.map, six.filter(func(f: String) -> bool: return game.save.flags.get("beat_" + f, false))])
	keep("before_luisin")
	# The last of the six, and the ending closed while it is told.
	var last: String = six[5]
	await stand_by(person(last))
	game._action()
	await pump(func() -> bool: return game.save.flags.get(LillomonSave.ENDING_OWED, false) and game.world.map == "sol" and game.dialog.visible, 60000, "the ending begins")
	say("ending under way: map %s people %s" % [game.world.map, game.world.people.keys()])
	await kill(false)
	await reopen()
	say("reopened with the ending owed: map %s at %s owed %s dialog %s" % [game.world.map, here(), game.save.flags.get(LillomonSave.ENDING_OWED, false), game.dialog.visible])
	await pump(func() -> bool: return not game.save.flags.get(LillomonSave.ENDING_OWED, false) and idle(), 80000, "the ending told")
	say("ending told: goal %s, map %s at %s, called %s, played %d" % [game.goal.text, game.world.map, here(), game.save.called, int(game.save.played)])
	keep("ended")
	await kill()
	await reopen()
	await settle()
	say("after the ending, reopened: map %s goal %s" % [game.world.map, game.goal.text.replace("\n", " / ")])
	# what people say now, in the square
	for id: String in game.world.people.keys():
		await talk(id)


## Loses to `id` on purpose with one weak creature, then puts the team back.
func beat_lose(id: String) -> void:
	var team: Array = game.save.party
	game.save.party = [LillomonMonster.new("cangrillo", 3)]
	say("> losing to %s on purpose" % id)
	await stand_by(person(id))
	game._action()
	await frame(2)
	await settle()
	say("lost: woke at %s %s, beaten of the six: %s, party %s" % [game.world.map, here(), LillomonMaps.stage_fighters().filter(func(f: String) -> bool: return game.save.flags.get("beat_" + f, false)), party()])
	game.save.party = team
	game.save.heal()


const ROOMS := ["sala_1", "sala_2", "sala_3", "sala_4", "despacho", "reloj"]


## Walks up the Casa to the room of the i-th of the six, beating whoever is in the way.
func climb_to(i: int) -> void:
	var six: Array = LillomonMaps.stage_fighters()
	var at: int = ROOMS.find(game.world.map)
	for k in range(maxi(at, 0), i + 1):
		if game.world.map != ROOMS[k]:
			if not await cross(ROOMS[k]):
				return
		if k < i and not game.save.flags.get("beat_" + six[k], false):
			game.save.heal()
			await beat(six[k])
