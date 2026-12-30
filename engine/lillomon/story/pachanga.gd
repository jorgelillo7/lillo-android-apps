extends "res://story/jousts.gd"
## The Pachanga on Alovera's beach (LillomonPachanga): the referee, the friends on the sand while it is
## played, and the run, a fight at a time.


func _mark_fights() -> void:
	super()
	world.mark(LillomonPachanga.REFEREE, not LillomonPachanga.pennant(save), "grade")


## The referee tells the rules, the first time, or the record, and asks for a run. False for anybody else.
func _pachanga_word(who: Dictionary) -> bool:
	if world.map != LillomonPachanga.MAP or who.get("id", "") != LillomonPachanga.REFEREE:
		return false
	var knows: bool = save.flags.has(LillomonPachanga.RECORD)
	var key := "pachanga_again" if knows else "pachanga_opens"
	var lines: Array = texts.saying(key, _spoken.get(key, 0)).duplicate()
	_spoken[key] = int(_spoken.get(key, 0)) + 1
	if knows:
		lines.append(texts.t("pachanga_record") % LillomonPachanga.record(save))
	if await _referee_asks(who, lines + [texts.t("pachanga_ask")], [texts.t("yes"), texts.t("not_now")], 1) == 0:
		await _pachanga(who)
	else:
		await _say(who.name, _face(who), "pachanga_no")
	return true


## The referee says `lines` and asks with the last. Returns the answer picked.
func _referee_asks(who: Dictionary, lines: Array, answers: Array, refusal: int, species: Array = []) -> int:
	world.locked = true
	pad.release()
	team_button.visible = false
	dialog.ask(texts.t("name_" + str(who.name)), _face(who), lines, answers, refusal, not species.is_empty(), species)
	var picked: int = await dialog.answered
	team_button.visible = true
	world.locked = false
	return picked


## The referee says `lines`.
func _referee_says(who: Dictionary, lines: Array) -> void:
	world.locked = true
	pad.release()
	dialog.say(texts.t("name_" + str(who.name)), _face(who), lines)
	await dialog.done
	world.locked = false


## Puts the friends on the sand, or takes them away. Wherever else they stand, they stay.
func _friends_on_the_sand(there: bool) -> void:
	var at := 0
	for id: String in LillomonPachanga.FRIENDS:
		if there:
			world.add_person(LillomonPachanga.PERSON + id, LillomonPachanga.FRIENDS[id].actor, LillomonPachanga.STANDS[at], "down")
		else:
			world.remove_person(LillomonPachanga.PERSON + id)
		at += 1


## A run, with rested copies of the team and the bag shut: rounds until a fight is lost or the player
## stops after one. The player's own team, bag and place are never touched. The record and the prizes are
## noted as each fight is won, so a game closed half-way loses the run and nothing else.
func _pachanga(who: Dictionary) -> void:
	var team: Array = LillomonTrials.team(save.party, {})
	var record := LillomonPachanga.record(save)
	var run := {"streak": 0, "news": false, "lost": false}
	var spent := {}
	var opener: LillomonMonster = team[0]
	var round_now := 0
	_friends_on_the_sand(true)
	world.watch(LillomonPachanga.STANDS[5])
	_staged = true
	_stays = true
	_scene = LillomonPachanga.SCENE
	var on := true
	while on:
		round_now += 1
		var raised := LillomonPachanga.raised(round_now, save.difficulty)
		var out: Array = []
		for id: String in LillomonPachanga.order(rng):
			var friend: Dictionary = LillomonPachanga.FRIENDS[id]
			var brought := LillomonPachanga.brings(id, round_now, spent.get(id, []), out, team, save.seen.keys(), rng)
			out.append(brought[0])
			spent[id] = spent.get(id, []) + [brought[0]]
			var foe := LillomonPachanga.made(brought)
			opener = await _who_opens(who, friend, foe, team, opener, run.streak)
			await _say(friend.name, friend.face, "pachanga_" + id)
			var others: Array = team.filter(func(m: LillomonMonster) -> bool: return m != opener)
			var settle := func(beaten: bool) -> void:
				if beaten:
					run.streak += 1
					run.news = LillomonPachanga.note(save, run.streak)
				else:
					LillomonPachanga.note(save, run.streak)
			_lent = {"party": [opener] + others, "bag": {}, "carries": true, "raised": raised}
			on = await _fight([foe], false, texts.t("name_" + str(friend.name)) + ": %s", false, friend.figure, false, false, settle)
			_lent = {}
			if not on:
				run.lost = true
				await _say(friend.name, friend.face, "pachanga_%s_won" % id)
				break
		if on:
			on = await _round_won(who, team, round_now, run)
	_stays = false
	_scene = ""
	_staged = false
	if run.lost:
		await _referee_says(who, [texts.t("pachanga_over") % run.streak])
	if run.streak > record:
		LillomonSound.play("levelup")
		await _referee_says(who, [texts.t("pachanga_record_new") % run.streak])
	world.watch(Vector2i(-1, -1))
	_friends_on_the_sand(false)
	_mark_fights()
	_show_goal()


## The referee gives the count, says who comes next with what, and asks which creature of `team` opens:
## each still standing with the health, the breath and what ails it. Whoever ended the last fight is the
## one offered; with one left there is nothing to ask.
func _who_opens(who: Dictionary, friend: Dictionary, foe: LillomonMonster, team: Array, last: LillomonMonster, streak: int) -> LillomonMonster:
	var up: Array = team.filter(func(m: LillomonMonster) -> bool: return not m.fainted())
	var kinds: Array = foe.elements().map(func(e: String) -> String: return texts.t("element_" + e).to_lower())
	var line: String = (texts.t("pachanga_starts") if streak == 0 else texts.t("pachanga_streak") % [streak, LillomonPachanga.record(save)]) \
		+ " " + texts.t("pachanga_next") % [texts.t("name_" + str(friend.name)), foe.name(), ", ".join(kinds)]
	if up.size() == 1:
		await _referee_says(who, [line])
		return up[0]
	line += " " + texts.t("pachanga_opener")
	var rows: Array = up.map(func(m: LillomonMonster) -> String:
		return texts.t("pachanga_row") % [m.name(), m.hp, m.max_hp(), m.aliento, m.max_aliento()] + ("" if m.state == "" else " · " + texts.t("state_" + m.state)))
	var species: Array = up.map(func(m: LillomonMonster) -> String: return m.species)
	return up[await _referee_asks(who, [line], rows, maxi(0, up.find(last)), species)]


## A round finished: the team rests, the prize it is for is given the first time, and the player says
## whether there is another. Returns true for yes.
func _round_won(who: Dictionary, team: Array, round_now: int, run: Dictionary) -> bool:
	for m: LillomonMonster in team:
		m.restore()
	LillomonSound.play("heal")
	await _referee_says(who, [texts.t("pachanga_round_won") % [round_now, run.streak]])
	if run.news and round_now == LillomonPachanga.PENNANT_AT:
		LillomonSound.play("levelup")
		await _tell(texts.t("pachanga_pennant"))
	elif run.news and round_now == LillomonPachanga.PHOTO_AT:
		LillomonSound.play("levelup")
		await _tell(texts.t("pachanga_photo"))
		_cover_world()
		screens.show_photo(save)
		await screens.lillostela_closed
		screens.close()
		_uncover_world()
	var lines: Array = [texts.t("pachanga_rests")]
	if LillomonPachanga.rule(round_now + 1).raised != LillomonPachanga.rule(round_now).raised:
		lines.append(texts.t("pachanga_raised"))
	if await _referee_asks(who, lines + [texts.t("pachanga_more")], [texts.t("yes"), texts.t("not_now")], 1) == 0:
		return true
	await _referee_says(who, [texts.t("pachanga_stop") % run.streak])
	return false
