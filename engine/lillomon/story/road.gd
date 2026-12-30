extends "res://story/dojos.gd"
## The road of the nine stamps: the first lillomon and the rival, the leaders, the Last Stage and its
## closing scene, the champion at home, and the errands and games on the way.

## How many levels over the leader of the moment the strongest creature of a trainer of a leader's
## grade stands: none, and what makes the fight harder is a fourth creature and a plan.
const GRADE_OVER := 0

## The days the station's board shows after a quiet spell.
const QUIET_DAYS := 2

## The highest his strongest stands in that fight: two under the first leader's.
const RIVAL_SECOND_MOST := LillomonMaps.LEADER_BASE - 2

## Where whoever falls in the Last Stage wakes: before the medic of the square.
const STAGE_REST := ["sol", Vector2i(6, 13)]

## The scenes of the Way's end, said in order under the clock.
const ENDING := ["ending_1", "ending_2", "ending_3", "ending_4", "ending_5", "ending_6", "ending_7", "ending_8"]
## The flag that keeps how long the game had been played when the Last Stage was won.
const STAGE_SECONDS := "stage_seconds"

## Set with a fighter of the Last Stage's name once its prize is paid: it is paid once.
const STAGE_PAID := "etapa_paid_"

## How many scenes of the ending are told before the clock stops; the one after it is told in the
## silence, and the rest down in the square.
const ENDING_STOPS := 5
## Where the player stands in the square for the end, where the row of neighbours begins, who
## they are ([map, id]), how many of the old ones cross and how long the first takes.
const ENDING_AT := Vector2i(14, 9)
const ENDING_ROW := Vector2i(5, 5)
const ENDING_CROWD := [["granja", "tere"], ["realsitio", "hilaria"], ["taller", "sole"], ["parque", "maximo"], ["control", "amparo"], ["claustro", "fulgencio"], ["yeseria", "casimiro"], ["tahona", "candela"], ["observatorio", "reme"], ["bar", "tabernero"]]
const ENDING_PERSON := "ending_"
const ENDING_SHAPES := 6
## How wide the picture of each of the old ones is drawn as it crosses the square, whatever its grid.
const ENDING_ACROSS := 192
## Seconds between one of them setting out across the square and the next.
const ENDING_APART := 2.6
## Set once the champion has shown the player who lives at his home now.
const GUESTS_SHOWN := "saw_antiguos_home"


## The café's doughnut heals the team, one a day; it is no place to wake at, as a vet's is.
func _doughnut() -> void:
	await _tell(texts.t(DOUGHNUTS))
	if not save.started():
		return
	if int(save.flags.get(DOUGHNUT_DAY, -1)) >= _day():
		await _tell(texts.t("rosquilla_gone"))
		return
	save.heal()
	save.flags[DOUGHNUT_DAY] = _day()
	_keep()
	LillomonSound.play("heal")
	await _tell(texts.t("rosquilla_eaten"))


## Whoever stands beside a leader as `who` does: the same fight as the leader's until it is won,
## and their own words after.
func _beside(who: Dictionary) -> void:
	if await _errand(who):
		return
	var lead := LillomonMaps.npc(world.map, who.sides_with)
	if save.flags.get("beat_" + str(lead.id), false) or not save.started():
		await _say(who.get("name", who.id), _face(who), says(who, save.stamps, save.flags))
		return
	await _challenge(lead)


## The errand of the bar: the barman hands over a glass, and taking it to whom it is for counts
## as one of the ways to the stamp. True when `who` had a part in it just now.
func _errand(who: Dictionary) -> bool:
	if save.flags.get(COLA_DONE, false) or not save.started():
		return false
	var carried: bool = save.flags.get(COLA_CARRIED, false)
	if who.id == BARMAN and not carried:
		await _say(who.get("name", who.id), _face(who), "tabernero_cola")
		save.flags[COLA_CARRIED] = true
		_keep()
		LillomonSound.play("heal")
		await _tell(texts.t("got_cola"))
		return true
	if who.id == COLA_FOR and carried:
		save.flags.erase(COLA_CARRIED)
		save.flags[COLA_DONE] = true
		_keep()
		await _say(who.get("name", who.id), _face(who), "primo_fabio_cola_late" if save.stamps.has(STAMPS[-1]) else "primo_fabio_cola")
		_mark_fights()
		return true
	return false


## The dartboard of the bar: three darts against one of the two who play there, as often as wanted.
func _play_darts() -> void:
	world.locked = true
	pad.release()
	dialog.ask("", "", [texts.t(DARTS)], [texts.t("darts_ruben"), texts.t("darts_fabio"), texts.t("not_now")], 2)
	var picked: int = await dialog.answered
	if picked >= DARTS_RIVALS.size():
		world.locked = false
		return
	var rival: String = DARTS_RIVALS[picked]
	_cover_world()
	darts.start(texts.t("name_" + rival))
	var mine: Array = await darts.finished
	if mine.is_empty():
		_uncover_world(save.started())
		return
	var theirs: Array = []
	for i in LillomonDarts.THROWS:
		theirs.append(LillomonDarts.rival_points(rival, rng.randf()))
	darts.show_rival(theirs)
	await darts.closed
	darts.visible = false
	_uncover_world(save.started())
	await _darts_played(rival, LillomonDarts.total(mine), LillomonDarts.total(theirs))


## A game of darts against `rival` ended `mine` to `theirs`: what is said, and, the first time it
## is won, the prize and the flag that stands for beating a helper.
func _darts_played(rival: String, mine: int, theirs: int) -> void:
	if mine == theirs:
		for line: String in texts.lines("darts_tie"):
			await _tell(line)
		return
	for line: String in texts.lines("darts_%s_%s" % ["won" if mine > theirs else "lost", rival]):
		await _tell(line)
	if mine > theirs and not save.flags.get(DARTS_WON, false):
		save.flags[DARTS_WON] = true
		save.give(DARTS_PRIZE)
		_keep()
		_mark_fights()
		LillomonSound.play("levelup")
		await _tell(texts.t("darts_prize"))


## The key of what such a one says first.
func _play_word(who: Dictionary) -> String:
	return who.id


## Somebody too small to give orders offers a fight that is none: their creature `plays` is
## shown, a few lines go by, and nothing of the game changes.
func _play_at_fighting(who: Dictionary) -> void:
	var speaker: String = who.get("name", who.id)
	world.locked = true
	pad.release()
	team_button.visible = false
	var word := _play_word(who)
	var lines: Array = texts.saying(word, _spoken.get(word, 0)).duplicate()
	_spoken[word] = int(_spoken.get(word, 0)) + 1
	dialog.ask(texts.t("name_" + speaker), who.plays, lines + [texts.t(who.id + "_ask")], [texts.t("yes"), texts.t("not_now")], 1)
	var picked: int = await dialog.answered
	team_button.visible = save.started()
	world.locked = false
	await _say(speaker, who.plays, who.id + ("_plays" if picked == 0 else "_no"))


## After the panel of a halt has been read, the map of the line: with the trains running, a ticket
## to any other halt already walked, which costs nothing and takes the player to that halt's panel;
## before that, or with nowhere else walked, it is only looked at. A halt neither walked nor on the
## atlas nor where the goal lies keeps its name.
func _train(sign: String) -> void:
	var here := LillomonMaps.halt_of(world.map, sign)
	if here == "":
		return
	var running := LillomonMaps.trains_run(save.stamps)
	var others: Array = LillomonMaps.halts(save.flags, here)
	var told := LillomonAtlas.known(save)
	told[LillomonAtlas.heading(save, save.map).map] = true
	_cover_world()
	screens.show_halts(others, here, told, running)
	var to: String = await screens.halt_picked
	screens.close()
	_uncover_world()
	if to == "":
		return
	LillomonSound.play("blip")
	await _say("megafonia", "lejanias", "train_goes")
	var stop: Dictionary = LillomonMaps.STATIONS[to]
	await _travel(to, Vector2i(stop.at[0], stop.at[1]), stop.look)
	await _tell(texts.t("train_arrived") % texts.halt(to))


## The station's board counts the days since its last incident; reading it brings one.
func _incidents() -> void:
	var day := _day()
	var quiet := clampi(day - int(save.flags.get("incident_day", day - QUIET_DAYS)), 0, QUIET_DAYS)
	await _tell(texts.t("sign_incidents") % quiet)
	if quiet == 0:
		return
	LillomonSound.play("blip")
	await _say("megafonia", "lejanias", "megafonia")
	save.flags["incident_day"] = day
	_keep()
	await _tell(texts.t("sign_incidents_reset"))


## A fight against somebody who waits for it: once won, they only talk. A leader gives a stamp.
func _challenge(who: Dictionary) -> void:
	var id: String = who.id
	var speaker: String = who.get("name", id)
	var face := _face(who)
	if LillomonGang.back(id, save) and not LillomonGang.won(save, id) and not (save.flags.get("beat_" + id, false) and _owes(who)):
		await _comeback(who)
		return
	if save.flags.get("beat_" + id, false):
		if who.has("dojo"):
			await _lesson(who)
			return
		if who.has("offers") and await _offer(who):
			return
		if _owes(who):
			await _say(speaker, face, id + "_brings")
			await _bring(who)
			return
		if id == _rematch_today():
			await _daily_rematch(who)
			return
		var later: Dictionary = who.get("with", {})
		await _say(speaker, face, id + "_back_after" if LillomonGang.won(save, id) else (later.says if later.has("flag") and save.flags.get(later.flag, false) else id + "_after"))
		return
	if not ready_for(who, save.flags):
		await _say(speaker, face, id + "_wait")
		return
	if save.worn_out():
		await _tell(texts.t("tired"))
		return
	var graded: bool = who.get("grade", false)
	var partner: Dictionary = LillomonMaps.npc(world.map, who.partner) if who.has("partner") else {}
	if not partner.is_empty():
		await _say(partner.id, _face(partner), partner.id + "_first")
	var staged_run: bool = who.has("stage")
	var greets := id + "_again" if who.get("final", false) and save.beat_champion() else id
	if who.get("agreed", false):
		await _say(speaker, face, greets)
	elif not await _ask_to_fight(speaker, face, greets, [texts.t("grade_warning")] if graded else []):
		await _say(speaker, face, id + "_no" if not texts.lines(id + "_no").is_empty() else "fight_no")
		return
	var leader: bool = who.has("stamp")
	var staged: bool = leader or graded or who.get("boss", false) or staged_run
	_hall = hall_of(who, world.map)
	var foes: Array = []
	for member: Array in challenge_team(who, _starter(), save.stamps.size(), save.difficulty):
		foes.append(with_plan(_wild(member[0], member[1]), member[2]))
		foes.back().pays = who.get("pays", 1.0)
	var prize := 0 if save.flags.get(STAGE_PAID + id, false) else prize_of(foes)
	var stamped: bool = leader and not save.stamps.has(who.stamp)
	var settle := func(beaten: bool) -> void:
		if not beaten:
			if staged_run:
				for fighter: String in LillomonMaps.stage_fighters():
					save.flags.erase("beat_" + fighter)
				save.rest_map = STAGE_REST[0]
				save.rest_at = STAGE_REST[1]
			return
		save.flags["beat_" + id] = true
		save.money += prize
		if staged_run:
			save.flags[STAGE_PAID + id] = true
		if id == BIG_MATCH.id and not save.flags.get("has_trofeo", false):
			save.flags["has_trofeo"] = true
			save.flags["has_raqueta"] = true
			save.flags[JAVI_DAY] = _day()
			save.money += BIG_MATCH_PRIZE
		if who.get("heals", false):
			save.heal()
		if who.get("final", false) and not save.won_league():
			save.flags[LillomonSave.LEAGUE_WON] = true
			save.flags[LillomonSave.ENDING_OWED] = true
			save.flags[STAGE_SECONDS] = int(save.played)
		if who.has("gives"):
			save.give({who.gives: 1})
		if stamped:
			save.stamps.append(who.stamp)
			if who.has("key"):
				save.flags["has_" + str(who.key)] = true
			if who.has("keepsake"):
				save.flags["has_" + str(who.keepsake)] = true
	_stays = graded
	var turns: Array = who.get("turns", [])
	for i in mini(turns.size(), foes.size()):
		battle_view.callers[foes[i]] = turns[i]
	var won: bool = await _fight(foes, false, texts.t("name_" + speaker) + ": %s", staged, who.get("figure", who.actor), false, false, settle)
	battle_view.callers.clear()
	_stays = false
	if not save.flags.get(FOUGHT + id, false):
		save.flags[FOUGHT + id] = true
		save.store()
	if not won and graded:
		await _say(speaker, face, id + "_won")
		await _tell(texts.t("grade_lost"))
		return
	if not won:
		_wake_says = "stage_lost" if staged_run else ""
		await _wake()
		_mark_fights()
		return
	_mark_fights()
	await _say(speaker, face, id + "_lost")
	if who.get("heals", false):
		LillomonSound.play("heal")
		await _tell(texts.t("stage_healed" if id == STAGE_DECREE else "stage_rested"))
	if who.get("final", false):
		await _end_the_way()
	if not partner.is_empty():
		await _say(partner.id, _face(partner), partner.id + "_lost")
	if prize > 0:
		await _tell(texts.t("won_money") % prize)
	if who.has("gives"):
		await _tell(texts.t("won_item") % texts.t("item_" + who.gives))
	if _owes(who):
		await _bring(who)
	if stamped:
		LillomonSound.play("levelup")
		await _tell(texts.t("got_stamp") % [texts.t("stamp_" + who.stamp), save.stamps.size(), STAMPS.size()])
		if who.has("key"):
			world.riding = save.flags.get("has_bici", false)
			world.afloat = save.flags.get("has_barca", false)
			await _tell(texts.t("got_" + str(who.key)))
		if who.has("keepsake"):
			await _tell(texts.t("got_" + str(who.keepsake)))
		if who.has("offers"):
			await _offer(who)
	if who.has("dojo"):
		await _lesson(who)
	_show_goal()


## The end of the Way, under the clock: the scenes in order, the Lillostela, the scarf for whoever
## has none, and the closing screen.
func _end_the_way() -> void:
	var hurried := battle_view._hurried()
	_staged = true
	_struck = false
	pad.release()
	pad.visible = false
	team_button.visible = false
	_show_goal()
	for scene: String in ENDING.slice(0, ENDING_STOPS):
		await _say("", "", scene)
	world.locked = true
	LillomonSound.play("bump")
	if not hurried:
		await world.quake()
	LillomonSound.hush()
	_struck = true
	await _say("", "", ENDING[ENDING_STOPS])
	await _say("", "", "ending_window")
	await _gather_in_the_square()
	for scene: String in ENDING.slice(ENDING_STOPS + 1):
		await _say("", "", scene)
	LillomonSound.music(LillomonMaps.tune(STAGE_REST[0]))
	LillomonSound.play("levelup")
	await _tell(texts.t("got_lillostela"))
	_cover_world()
	if save.called == "":
		screens.show_names(save)
		save.called = await screens.name_chosen
	screens.show_lillostela(save)
	await screens.lillostela_closed
	screens.close()
	if save.beat_champion():
		await _say(CHAMPION, _face(LillomonMaps.npc("luisin", CHAMPION)), "ending_9_scarf")
	else:
		await _say(CHAMPION, _face(LillomonMaps.npc("luisin", CHAMPION)), "ending_9")
		world.wear_scarf()
		await _tell(texts.t("got_scarf"))
	for i in ENDING_CROWD.size():
		world.remove_person(ENDING_PERSON + str(i))
	world.remove_person(ENDING_PERSON + CHAMPION)
	for shape: Variant in _crossing:
		if is_instance_valid(shape):
			world.fade_shape(shape)
	_crossing.clear()
	_staged = false
	save.flags.erase(LillomonSave.ENDING_OWED)
	_struck = false
	_keep()
	await _demo_end()


## Where the neighbour number `i` of the ending stands: in two staggered rows, clear of the statue.
static func ending_spot(i: int) -> Vector2i:
	return ENDING_ROW + Vector2i(i, i % 2)


## Takes the player down to the square, where the neighbours of the Way stand in a row beside
## Luisín while the old ones cross it.
func _gather_in_the_square() -> void:
	await _travel(STAGE_REST[0], ENDING_AT, "down")
	for i in ENDING_CROWD.size():
		var one: Dictionary = LillomonMaps.npc(ENDING_CROWD[i][0], ENDING_CROWD[i][1])
		world.add_person(ENDING_PERSON + str(i), one.actor, ending_spot(i), "down")
	world.add_person(ENDING_PERSON + CHAMPION, LillomonMaps.npc("luisin", CHAMPION).actor, ENDING_AT + Vector2i(1, 0), "down")
	for i in ENDING_SHAPES:
		var picture: Texture2D = load("res://assets/creatures/%s.png" % LillomonBestiary.OLD_ONES[i])
		_crossing.append(world.cross(LillomonBestiary.OLD_ONES[i], ENDING_AT.y + 3 + i % 2, ENDING_CROSSING, ENDING_ACROSS / picture.get_width(), ENDING_APART * i))


## Today's rematch: a beaten trainer with their own team, grown to a level under the player's best. A
## win is paid and spends the day, in the save that closes the fight; a loss leaves them waiting.
func _daily_rematch(who: Dictionary) -> void:
	var speaker: String = who.get("name", who.id)
	var face := _face(who)
	if save.worn_out():
		await _tell(texts.t("tired"))
		return
	var day := _day()
	if not await _ask_to_fight(speaker, face, who.id + "_rematch" if not texts.lines(who.id + "_rematch").is_empty() else "rematch_ask"):
		await _say(speaker, face, "fight_no")
		return
	var foes: Array = _back_team(who.id) if LillomonGang.back(who.id, save) else LillomonMaps.rematch_team(team_of(who, _starter()), save.best_level()).map(func(member: Array) -> LillomonMonster:
		return _wild(member[0], member[1]))
	var settle := func(beaten: bool) -> void:
		if beaten:
			save.win_rematch(day)
			save.money += REMATCH_PRIZE
	_stays = who.get("grade", false)
	var won: bool = await _fight(foes, false, texts.t("name_" + speaker) + ": %s", false, who.actor, false, false, settle)
	var stays := _stays
	_stays = false
	await _say(speaker, face, "rematch_lost" if won else "rematch_won")
	if not won and stays:
		await _tell(texts.t("grade_lost"))
		return
	if not won:
		await _wake()
		return
	await _tell(texts.t("won_money") % REMATCH_PRIZE)
	_mark_fights()
	_show_goal()


## The six of `id` come back, against the player's best of now, with one of the star's two plans.
func _back_team(id: String) -> Array:
	return LillomonGang.team(id, save.best_level(), rng.randi() % 2 == 1).map(func(member: Array) -> LillomonMonster:
		return with_plan(_wild(member[0], member[1]), member[2]))


## Whoever has a star to hand over (LillomonGang.star_due) says so and gives it, once: it joins the team,
## or the box when the team is full. True when it was given.
func _star_word(who: Dictionary) -> bool:
	var giver: String = who.get("actor", who.id)
	if not LillomonGang.star_due(giver, save):
		return false
	await _say(who.get("name", who.id), _face(who), giver + "_estrella")
	var star := _wild(LillomonGang.STARS[giver], LillomonGang.star_level(giver))
	var joined := save.keep(star)
	save.flags[LillomonGang.STAR_GIVEN + giver] = true
	save.note_owned()
	_keep()
	LillomonSound.play("caught")
	await _tell(texts.t("star_joins") % star.name())
	await _tell(texts.t("joined" if joined else "boxed") % star.name())
	return true


## One of the gang, once the Lillostela is won: the fight with their six, as a leader's. Losing leaves
## the game where it stood, healed. Winning pays, polishes their pin and, for whoever had never beaten
## them, gives what the first win gives.
func _comeback(who: Dictionary) -> void:
	var id: String = who.id
	var speaker: String = who.get("name", id)
	var face := _face(who)
	if save.worn_out():
		await _tell(texts.t("tired"))
		return
	if not await _ask_to_fight(speaker, face, id + "_back", [texts.t("back_warning")]):
		await _say(speaker, face, id + "_no" if not texts.lines(id + "_no").is_empty() else "fight_no")
		return
	_hall = hall_of(who, world.map)
	var first: bool = not save.flags.get("beat_" + id, false)
	var foes := _back_team(id)
	var prize := prize_of(foes)
	var settle := func(beaten: bool) -> void:
		if not beaten:
			return
		save.flags[LillomonGang.WON + id] = true
		save.flags["beat_" + id] = true
		save.money += prize
		if first and who.has("gives"):
			save.give({who.gives: 1})
	_stays = true
	var won: bool = await _fight(foes, false, texts.t("name_" + speaker) + ": %s", true, who.get("figure", who.actor), false, false, settle)
	_stays = false
	if not won:
		await _say(speaker, face, id + "_back_won")
		await _tell(texts.t("grade_lost"))
		return
	_mark_fights()
	await _say(speaker, face, id + "_back_lost")
	LillomonSound.play("levelup")
	await _tell(texts.t("got_polished") % texts.t("name_" + speaker))
	await _tell(texts.t("won_money") % prize)
	if first and who.has("gives"):
		await _tell(texts.t("won_item") % texts.t("item_" + who.gives))
	if _owes(who):
		await _bring(who)
	await _star_word(who)
	_show_goal()


## The champion gives a tip each time he is spoken to; whoever insists is offered a fight against
## his team. Losing costs nothing: he heals the team where it stands. He can always be fought again.
## The six he keeps after the Last Stage are fought a few at a time, in the game's difficulty, with
## the team healed between; a visit is won by beating them all, and one lost starts them all again.
func _champion(who: Dictionary) -> void:
	var face := _face(who)
	var tips := texts.count(CHAMPION)
	var heard := int(save.flags.get("champion_tips", 0))
	var after := save.won_league()
	if after and not save.flags.get(GUESTS_SHOWN, false):
		save.flags[GUESTS_SHOWN] = true
		_keep()
		await _say(CHAMPION, face, "luisin_home_after")
		_insisted = CHAMPION_INSISTS
	_insisted += 1
	if _insisted < CHAMPION_INSISTS - (1 if heard >= tips else 0):
		_spoken[CHAMPION] = heard
		await _say(CHAMPION, face, CHAMPION)
		save.flags["champion_tips"] = heard + 1
		_keep()
		return
	_insisted = 0
	if save.worn_out():
		save.heal()
	var offer := "luisin_again" if save.beat_champion() else "luisin_offer"
	if after:
		offer = "luisin_antiguos_again" if save.beat_old_ones() else "luisin_antiguos_offer"
	var quoted: Array = [] if after or save.champion_record.is_empty() or not save.beat_champion() \
		else [texts.t("luisin_record") % texts.played(int(save.champion_record.seconds))]
	var lineup := save.lineup()
	if not await _ask_to_fight(CHAMPION, face, offer, quoted):
		await _say(CHAMPION, face, "luisin_antiguos_no" if after else "luisin_no")
		return
	var foes := LillomonMaps.champion_team(who, after)
	var prize := prize_of(foes)
	var first := not (save.beat_old_ones() if after else save.beat_champion())
	var settle := func(beaten: bool) -> void:
		if not beaten:
			save.heal()
			return
		if after:
			save.flags[LillomonSave.OLD_ONES_BEATEN] = true
			if first:
				save.flags[LillomonSave.OLD_ONES_SECONDS] = int(save.played)
				save.flags[LillomonSave.CUP_CARRIED] = true
		else:
			_note_champion_beaten(lineup)
		if first:
			save.money += prize
	var won := true
	if after:
		for from in range(0, foes.size(), LillomonMaps.OLD_ONES_REST):
			if from > 0:
				save.heal()
				LillomonSound.play("heal")
				await _say(CHAMPION, face, "luisin_antiguos_rest")
			var last: bool = from + LillomonMaps.OLD_ONES_REST >= foes.size()
			var closes := func(beaten: bool) -> void:
				if last or not beaten:
					settle.call(beaten)
			won = await _fight(foes.slice(from, from + LillomonMaps.OLD_ONES_REST), false, texts.t("name_" + CHAMPION) + ": %s", true, who.actor, false, false, closes)
			if not won:
				break
	else:
		won = await _fight(foes, false, texts.t("name_" + CHAMPION) + ": %s", false, who.actor, true, false, settle)
	if not won:
		await _say(CHAMPION, face, "luisin_antiguos_won" if after else "luisin_won")
		LillomonSound.play("heal")
		await _tell(texts.t("healed"))
		return
	await _say(CHAMPION, face, "luisin_antiguos_lost" if after else "luisin_lost")
	if first:
		LillomonSound.play("levelup")
		if after:
			await _tell(texts.t("got_copa"))
		else:
			world.wear_scarf()
			await _tell(texts.t("got_scarf"))
		await _tell(texts.t("won_money") % prize)


## The team of trainer `who` as written, in a game begun with `starter`: the rival brings, last, the
## creature he chose against it, grown to the level his `rival` key gives. A creature not drawn
## yet keeps its own name here, so that it grows along its own line.
static func team_of(who: Dictionary, starter: String) -> Array:
	var team: Array = who.team.duplicate(true)
	if who.has("rival"):
		team.append([LillomonBestiary.grown(LillomonBestiary.rival_of(starter), int(who.rival)), int(who.rival)])
	return team


## True when beaten trainer `who` has a creature to hand over and has not yet.
func _owes(who: Dictionary) -> bool:
	return who.has("brings") and not save.flags.get("brought_" + str(who.id), false)


## The flag that keeps which of a keeper's two creatures was picked, and the one set when the other
## has come too, before the keeper's id.
const OFFER_PICKED := "picked_"
const OFFER_BOTH := "both_"


## A keeper with two creatures to give offers them once the stamp is held: the player picks one, and
## the other comes once that keeper's trial of the board is won. True when something was said.
func _offer(who: Dictionary) -> bool:
	var id: String = who.id
	var speaker: String = who.get("name", id)
	var face := _face(who)
	var picked: String = str(save.flags.get(OFFER_PICKED + id, ""))
	if picked == "":
		world.locked = true
		pad.release()
		team_button.visible = false
		dialog.ask(texts.t("name_" + speaker), face, texts.lines(id + "_offers"), who.offers.map(func(species: String) -> String: return str(LillomonBestiary.SPECIES[species].name)) + [texts.t("not_now")], who.offers.size(), true)
		var choice: int = await dialog.answered
		team_button.visible = save.started()
		world.locked = false
		if choice < 0 or choice >= who.offers.size():
			await _say(speaker, face, id + "_later")
			return true
		picked = who.offers[choice]
		save.flags[OFFER_PICKED + id] = picked
		await _hand_over(picked, _offer_level(who))
		await _say(speaker, face, id + "_offered")
	elif not save.flags.get(OFFER_BOTH + id, false) and LillomonTrials.won(save, id):
		await _say(speaker, face, id + "_other")
	else:
		return false
	if not save.flags.get(OFFER_BOTH + id, false) and LillomonTrials.won(save, id):
		save.flags[OFFER_BOTH + id] = true
		for species: String in who.offers:
			if species != picked:
				await _hand_over(species, _offer_level(who))
	return true


## The level a keeper's gift comes at: a few under the player's best, and never under the weakest
## of the team it was fought in.
func _offer_level(who: Dictionary) -> int:
	var low := LillomonMonster.MAX_LEVEL
	for member: Array in who.team:
		low = mini(low, int(member[1]))
	return maxi(low, save.best_level() - DEAL_BRINGS_UNDER)


## Creature `species` joins at `level`: the team, or the box when it is full.
func _hand_over(species: String, level: int) -> void:
	var friend := _wild(species, level)
	var joined := save.keep(friend)
	save.note_owned()
	_keep()
	LillomonSound.play("caught")
	await _tell(texts.t("brought") % friend.name())
	await _tell(texts.t("joined" if joined else "boxed") % friend.name())


## Trainer `who` hands over their creature, once in a game: to the team, or to the box when it is full.
func _bring(who: Dictionary) -> void:
	var friend := _wild(who.brings, BROUGHT_LEVEL)
	var joined := save.keep(friend)
	save.flags["brought_" + str(who.id)] = true
	save.note_owned()
	_keep()
	LillomonSound.play("caught")
	await _tell(texts.t("brought") % friend.name())
	await _tell(texts.t("joined" if joined else "boxed") % friend.name())


## The team trainer `who` brings against a game begun with `starter` that holds `stamps` stamps, on
## `difficulty`: each member its species, its level and the techniques planned for it (none: its
## usual ones). A leader's grows with the stamps, and on the difficulties its `harder` names by so
## many `levels` more, its strongest by `ace` more, with `harder.team` in the place of the written
## one; so does that of whoever fights at a leader's
## grade, GRADE_OVER levels over the leader of the moment plus their own `over`; while the player holds no stamp, that
## one leaves at home the first `spares` of the team.
static func challenge_team(who: Dictionary, starter: String, stamps: int, difficulty: String) -> Array:
	var written: Array = team_of(who, starter)
	var more: Dictionary = who.get("harder", {}).get(difficulty, {}) if who.has("stamp") else {}
	if not more.is_empty():
		written = who.harder.get("team", written)
	var team: Array = written
	if who.has("stamp") or who.get("grade", false):
		var over: int = int(LillomonBattle.DIFFICULTY[difficulty].leader) + (GRADE_OVER + int(who.get("over", 0)) if who.get("grade", false) else 0)
		team = LillomonMaps.leader_team(written, stamps, over + int(more.get("levels", 0)), int(more.get("ace", 0)))
	var out: Array = []
	for i in team.size():
		out.append([team[i][0], team[i][1], written[i][2] if written[i].size() > 2 else []])
	return out.slice(int(who.get("spares", 0)) if stamps == 0 else 0)


## `m` with those of the techniques of `plan` it has learnt as its chosen ones; as it was when
## they are not a set it can fight with. One of the plan that only a master teaches is taught to it.
static func with_plan(m: LillomonMonster, plan: Array) -> LillomonMonster:
	var lessons: Array = plan.filter(func(t: String) -> bool: return LillomonDojos.can_learn(m, t))
	if not lessons.is_empty():
		m.taught = lessons[0]
	var known := m.learnt()
	m.choose(plan.filter(func(t: String) -> bool: return known.has(t)).slice(0, LillomonTechniques.KNOWN))
	return m


## The end of the demo, until the player goes on.
func _demo_end() -> void:
	_cover_world()
	screens.show_demo_end(save, str(ProjectSettings.get_setting("application/config/version")))
	await screens.demo_closed
	screens.close()
	_uncover_world()


## Aunt Tere tells what a lillomon is, over the whole screen.
func _introduce() -> void:
	var hurried := battle_view._hurried()
	world.locked = true
	pad.release()
	if not hurried:
		await transition.darken()
	goal.visible = false
	var scene := LillomonWelcome.new()
	ui.add_child(scene)
	ui.move_child(scene, dialog.get_index())
	var words: Array = texts.lines("tere_world").duplicate()
	words[0] = words[0] % texts.t("welcome_" + save.hero)
	dialog.say(texts.t("name_tere"), "", words)
	_seat_scene(scene)
	if not hurried:
		transition.lighten()
	await dialog.done
	if not hurried:
		await transition.darken()
	scene.queue_free()
	if not hurried:
		transition.lighten()
	_show_goal()


## Stands `scene` on the dialogue box, once the box has been laid out and whenever the screen turns.
func _seat_scene(scene: LillomonWelcome) -> void:
	while is_instance_valid(scene) and not scene.is_queued_for_deletion():
		await get_tree().process_frame
		if is_instance_valid(scene) and dialog.visible and scene.box_top != dialog.box_top():
			scene.box_top = dialog.box_top()


## Aunt Tere's three lillomon, the choice, the rival and the first fight. From the choice to the
## end of the fight the saved game is the one that comes after it, so leaving half-way costs the
## fight and no more.
func _first_lillomon() -> void:
	await _say("tere", "tere", "tere_at_last")
	await _introduce()
	await _say("tere", "tere", "tere_hello")
	world.locked = true
	screens.show_starters()
	var chosen: String = await screens.starter_chosen
	screens.close()
	save.party = [_wild(chosen, 5)]
	save.flags["starter"] = chosen
	team_button.visible = true
	save.note_owned()
	_hold()
	_keep()
	await _say("tere", "tere", "tere_after_pick")
	world.locked = true
	world.add_person("rival", "rival", RIVAL_PATH[0], "up")
	await world.walk_person("rival", RIVAL_PATH.slice(1))
	world.face("down" if world.player_at.y < RIVAL_PATH[-1].y else "left")
	await _say("rival", "rival", "rival_arrives")
	var foe := _wild(LillomonBestiary.rival_of(chosen), 5 - LillomonBattle.RIVAL_HANDICAP)
	var settle := func(beaten: bool) -> void:
		save.first_gift()
		if beaten:
			save.money += prize_of([foe])
	var won: bool = await _fight(foe, false, texts.t("name_rival") + ": %s", false, "rival", false, false, settle)
	await _say("rival", "rival", "rival_lost" if won else "rival_won")
	if won:
		await _tell(texts.t("won_money") % prize_of([foe]))
	world.locked = true
	var back: Array = RIVAL_PATH.duplicate()
	back.reverse()
	await world.walk_person("rival", back.slice(1))
	world.remove_person("rival")
	await _say("tere", "tere", "tere_gift")
	LillomonSound.play("heal")
	await _tell(texts.t("got_items"))
	await _say("tere", "tere", "tere_go")
	_show_goal()


## The rival's second fight, at the station: two creatures a level under the player's best. He
## asks first, and waits there until he is beaten.
func _rematch() -> void:
	if not await _ask_to_fight("rival", "rival", "rival_again"):
		await _say("rival", "rival", "rival_again_no")
		return
	var team := _rival_team()
	var settle := func(beaten: bool) -> void:
		if not beaten:
			return
		save.flags["rematch"] = true
		save.money += prize_of(team)
	var won: bool = await _fight(team, false,
		texts.t("name_rival") + ": %s", false, "rival", false, false, settle)
	await _say("rival", "rival", "rival_again_lost" if won else "rival_again_won")
	if won:
		await _tell(texts.t("won_money") % prize_of(team))
		world.remove_person("rival")
		_show_goal()
	else:
		await _wake()


func _rival_team() -> Array:
	return rival_second(_starter(), save.best_level()).map(func(member: Array) -> LillomonMonster: return _wild(member[0], member[1]))


## The rival's team [[species, level]] for his second fight, against a player who began with
## `starter` and whose strongest stands at `best`: a level under it, and never past
## RIVAL_SECOND_MOST, so a player who has trained one creature far ahead can still pass him.
static func rival_second(starter: String, best: int) -> Array:
	var level := clampi(best - 1, 3, RIVAL_SECOND_MOST)
	return [[RIVAL_SECOND, maxi(2, level - 1)], [LillomonBestiary.grown(LillomonBestiary.rival_of(starter), level), level]]


## The first form of the lillomon the player chose at the farm.
func _starter() -> String:
	if save.flags.has("starter") and LillomonBestiary.SPECIES.has(str(save.flags["starter"])):
		return str(save.flags["starter"])
	for firsts: Array in [LillomonBestiary.FORMER_STARTERS, LillomonBestiary.STARTERS]:
		for m in save.party + save.box:
			if firsts.has(LillomonBestiary.base_of(m.species)):
				return LillomonBestiary.base_of(m.species)
	return LillomonBestiary.STARTERS[0]


## Notes a win over the champion by the team `lineup`. True the first time he is beaten. The record
## of the team and the time played is written by the first win that finds none, so a game that beat
## him before records were kept gets one from its next win.
func _note_champion_beaten(lineup: Array) -> bool:
	var first := not save.beat_champion()
	save.flags[LillomonSave.CHAMPION_BEATEN] = true
	save.note_champion_win(lineup)
	return first
