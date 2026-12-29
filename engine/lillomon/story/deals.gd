extends "res://story/legends.gd"
## The business on the side: the scouting for the Lillomunio, the three deals and what has to be put
## right after them.


## What the scout's rival says of the line-ups that go between the two, and of the last matchday.
## True when he spoke of them.
func _spy_word(who: Dictionary) -> bool:
	if who.get("id", "") != RIVAL_SCOUT:
		return false
	var face := _face(who)
	var stage := int(save.flags.get(SPY, 0))
	if stage == 1 or stage == 3:
		save.flags[SPY] = stage + 1
		if stage == 3:
			save.money += SPY_PAY
		_keep()
		await _say(who.id, face, "fabio_espia" if stage == 1 else "fabio_recibe")
		await _tell(texts.t("spy_got_fabio") if stage == 1 else texts.t("spy_paid") % SPY_PAY)
		return true
	var helped: String = str(save.flags.get(MATCHDAY + "1", ""))
	if helped != "" and not save.flags.get("matchday_said", false):
		save.flags["matchday_said"] = true
		_keep()
		await _say(who.id, face, "fabio_gana" if helped == RIVAL_SCOUT else "fabio_robado")
		return true
	return false


## True when one of the team is of `element` (any, for "") and at `level` or over.
static func can_show(party: Array, element: String, level: int) -> bool:
	return party.any(func(m: LillomonMonster) -> bool: return m.level >= level and (element == "" or m.elements().has(element)))


## The matchday the scout can play now: 1 for the last one, once the line-ups have gone both ways
## and the stamp of the bar is held; 2 for the next season's, after so many more creatures shown;
## 0 for none.
static func matchday_due(flags: Dictionary, stamps: Array) -> int:
	if not flags.has(MATCHDAY + "1"):
		return 1 if int(flags.get(SPY, 0)) >= 4 and stamps.has(MATCHDAY_STAMP) else 0
	if not flags.has(MATCHDAY + "2") and int(flags.get(SIGNINGS, 0)) - int(flags.get("signings_then", 0)) >= SEASON_SIGNINGS:
		return 2
	return 0


## The scout: plays the matchday that is due, sends for his rival's line-up, and once a day asks
## to be shown a creature and pays for it.
func _scout(who: Dictionary) -> void:
	var face := _face(who)
	var due := matchday_due(save.flags, save.stamps)
	if due == 1:
		world.locked = true
		pad.release()
		team_button.visible = false
		var lines: Array = texts.lines("manu_jornada").duplicate()
		lines[-1] = str(lines[-1]) % SEASON_SIGNINGS
		dialog.ask(texts.t("name_" + who.id), face, lines, [texts.t("help_manu"), texts.t("help_fabio"), texts.t("not_now")], 2, true)
		var picked: int = await dialog.answered
		team_button.visible = save.started()
		world.locked = false
		if picked > 1:
			await _say(who.id, face, "manu_jornada_no")
			return
		var helped: String = MATCHDAY_GIFTS.keys()[picked]
		save.flags[MATCHDAY + "1"] = helped
		save.flags["signings_then"] = int(save.flags.get(SIGNINGS, 0))
		save.flags["has_" + str(MATCHDAY_GIFTS[helped])] = true
		_keep()
		await _say(who.id, face, "manu_gana" if helped == who.id else "manu_robado")
		LillomonSound.play("levelup")
		await _tell(texts.t("got_" + str(MATCHDAY_GIFTS[helped])))
		return
	if due == 2:
		var other: String = MATCHDAY_GIFTS.keys().filter(func(id: String) -> bool: return id != str(save.flags[MATCHDAY + "1"]))[0]
		save.flags[MATCHDAY + "2"] = other
		save.flags["has_" + str(MATCHDAY_GIFTS[other])] = true
		_keep()
		await _say(who.id, face, "manu_temporada")
		LillomonSound.play("levelup")
		await _tell(texts.t("got_" + str(MATCHDAY_GIFTS[other])))
		return
	var stage := int(save.flags.get(SPY, 0))
	if save.stamps.size() >= SPY_STAMPS and (stage == 0 or stage == 2):
		save.flags[SPY] = stage + 1
		if stage == 2:
			save.money += SPY_PAY
		_keep()
		await _say(who.id, face, "manu_espia" if stage == 0 else "manu_recibe")
		if stage == 2:
			await _tell(texts.t("spy_paid") % SPY_PAY)
		return
	if not save.flags.get("met_scout", false):
		save.flags["met_scout"] = true
		_keep()
		await _say(who.id, face, who.id)
	if int(save.flags.get(SCOUT_DAY, -1)) >= _day():
		await _say(who.id, face, "manu_manana")
		return
	var asked := LillomonMaps.scout_request(_day(), save.stamps.size(), LillomonMaps.scouted(LillomonAtlas.known(save).keys()))
	var wanted: String = texts.t("manu_pide") % [texts.t("element_" + asked.element), asked.level] if asked.element != "" else texts.t("manu_pide_any")
	world.locked = true
	pad.release()
	dialog.say(texts.t("name_" + who.id), face, [wanted])
	await dialog.done
	world.locked = false
	if not can_show(save.party, asked.element, asked.level):
		await _say(who.id, face, "manu_nada")
		return
	var pay: int = SCOUT_PAY[0] + SCOUT_PAY[1] * save.stamps.size()
	save.flags[SCOUT_DAY] = _day()
	save.flags[SIGNINGS] = int(save.flags.get(SIGNINGS, 0)) + 1
	save.money += pay
	_keep()
	await _say(who.id, face, "manu_ficha")
	await _tell(texts.t("scout_paid") % pay)
	if save.won_league():
		await _signed(who)
	if stage == 1 or stage == 3:
		await _say(who.id, face, "manu_espera_%d" % stage)


## The scout offers the one he hands over with a day's request met, its temperament said before
## the answer; taken, it joins the team or the box.
func _signed(who: Dictionary) -> void:
	var signed := LillomonMonster.new(LillomonAlbum.SIGNED, LillomonAlbum.RAISED_FROM)
	signed.temperament = LillomonAlbum.signed_temper(save, _day())
	var lines: Array = texts.lines("manu_cede").duplicate()
	lines[-1] = str(lines[-1]) % texts.t("temper_is_" + signed.temperament)
	if not await _asks(who.id, _face(who), lines):
		await _say(who.id, _face(who), "manu_cede_no")
		return
	var joined := save.keep(signed)
	save.note_owned()
	_keep()
	LillomonSound.play("caught")
	await _tell(texts.t("signed_given") % signed.name())
	await _tell(texts.t("joined" if joined else "boxed") % signed.name())


## What a stake in the deals of the park is, for a game with so many `stamps`.
static func deal_stake(stamps: int) -> int:
	return DEAL_STAKE[0] + DEAL_STAKE[1] * stamps


## Somebody of the deals of the park is spoken to: the one who deals, the three held at Meco, or
## the guard who lets them go.
func _deal_word(who: Dictionary) -> void:
	match str(who.deal):
		"dealer":
			if save.flags.get(LillomonSave.DEAL_FREED, false):
				await _stall(who)
			else:
				await _deal(who)
		"held":
			if save.flags.get(APOLOGY_ASKED, false) and not save.flags.get(APOLOGY_GIVEN, false):
				save.flags[APOLOGY_GIVEN] = true
				_keep()
				await _say(who.name, _face(who), "retenido_disculpa")
				LillomonSound.play("heal")
				await _tell(texts.t("got_disculpa"))
			else:
				await _say(who.name, _face(who), "retenido_listo" if refunds_left(save.flags).is_empty() else who.id)
		"guard":
			if not save.dealers_held():
				await _say(who.name, _face(who), "guardia_cuartelillo")
			elif not refunds_left(save.flags).is_empty():
				await _say(who.name, _face(who), "guardia_retenidos")
			else:
				await _free_dealers(who)


## The one who deals: tells how the last deal went, and once a day offers three to put a stake in.
func _deal(who: Dictionary) -> void:
	var face := _face(who)
	var day := _day()
	if save.deal_due(day):
		var kind := str(save.flags[LillomonSave.DEAL_KIND])
		var paid := save.settle_deal()
		_keep()
		await _say(who.id, face, "deal_result_" + kind)
		await _tell(texts.t("deal_back") % paid if paid > 0 else texts.t("deal_nothing"))
	if day <= int(save.flags.get(LillomonSave.DEAL_DAY, -1)):
		await _say(who.id, face, "deal_tomorrow")
		return
	var stake := deal_stake(save.stamps.size())
	if save.money - stake < VET_FEE:
		await _say(who.id, face, "deal_short")
		return
	world.locked = true
	pad.release()
	var lines: Array = texts.saying(who.id, _spoken.get(who.id, 0)).duplicate()
	_spoken[who.id] = int(_spoken.get(who.id, 0)) + 1
	lines.append(texts.t("deal_ask") % stake)
	team_button.visible = false
	var answers: Array = LillomonSave.DEALS.keys().map(func(kind: String) -> String: return texts.t("deal_" + kind))
	dialog.ask(texts.t("name_" + who.id), face, lines, answers + [texts.t("not_now")], answers.size(), true)
	var picked: int = await dialog.answered
	team_button.visible = save.started()
	world.locked = false
	if picked >= answers.size():
		await _say(who.id, face, "deal_no")
		return
	var chosen: String = LillomonSave.DEALS.keys()[picked]
	save.deal(chosen, stake, day)
	_keep()
	await _say(who.id, face, "deal_taken_" + chosen)
	await _tell(texts.t("deal_paid") % stake)


## The folding table of the deals: its sign, or, with the three taken away, the note left on it,
## which tells it, pays the deal that was waiting and says where they are.
func _deal_table() -> void:
	if not save.dealers_held():
		await _tell(texts.t("sign_limonada") if save.flags.get(LillomonSave.DEAL_FREED, false) else texts.t(DEAL_TABLE) % texts.t("name_negociante"))
		return
	for line: String in texts.lines("deal_note"):
		await _tell(line)
	if str(save.flags.get(LillomonSave.DEAL_KIND, "")) != "":
		var paid := save.settle_deal()
		_keep()
		await _tell(texts.t("deal_note_back") % paid if paid > 0 else texts.t("deal_note_nothing"))
	await _tell(texts.t("deal_note_meco"))


## Who of DEAL_REFUNDS still waits for their ticket's money or their apology, in a game with `flags`.
static func refunds_left(flags: Dictionary) -> Array:
	return DEAL_REFUNDS.keys().filter(func(id: String) -> bool: return not flags.get(REFUND + id, false))


## A neighbour who bought a ticket, while the three are held: wants the money back, or an apology
## in writing. True when they spoke of it.
func _refund_word(who: Dictionary) -> bool:
	var id: String = who.get("id", "")
	if not save.dealers_held() or not DEAL_REFUNDS.has(id) or save.flags.get(REFUND + id, false):
		return false
	var speaker: String = who.get("name", id)
	var face := _face(who)
	var price: int = DEAL_REFUNDS[id]
	if price == 0:
		if not save.flags.get(APOLOGY_GIVEN, false):
			save.flags[APOLOGY_ASKED] = true
			_keep()
			await _say(speaker, face, id + "_entrada")
			return true
	elif save.money < price:
		await _say(speaker, face, id + "_entrada")
		await _tell(texts.t("refund_short") % price)
		return true
	else:
		world.locked = true
		pad.release()
		dialog.ask(texts.t("name_" + speaker), face, texts.lines(id + "_entrada") + [texts.t("refund_ask") % price], [texts.t("yes"), texts.t("not_now")], 1)
		var picked: int = await dialog.answered
		world.locked = false
		if picked != 0:
			return true
		save.pay(price)
	save.flags[REFUND + id] = true
	_keep()
	LillomonSound.play("heal")
	await _say(speaker, face, id + "_devuelto")
	await _tell(texts.t("refund_left") % refunds_left(save.flags).size() if not refunds_left(save.flags).is_empty() else texts.t("refund_done"))
	return true


## The guard lets the three go: they leave Meco, and the one who deals hands over the jar.
func _free_dealers(guard: Dictionary) -> void:
	await _say(guard.name, _face(guard), "guardia_suelta")
	var dealer := LillomonMaps.npc(world.map, "negociante_meco")
	await _say(dealer.name, _face(dealer), "retenido_libre")
	var friend := _wild(DEAL_BRINGS, maxi(BROUGHT_LEVEL, save.best_level() - DEAL_BRINGS_UNDER))
	var joined := save.keep(friend)
	var owed := save.settle_deal() if str(save.flags.get(LillomonSave.DEAL_KIND, "")) != "" else 0
	save.flags[LillomonSave.DEAL_FREED] = true
	save.note_owned()
	_keep()
	if owed > 0:
		await _tell(texts.t("deal_back") % owed)
	LillomonSound.play("caught")
	await _tell(texts.t("brought") % friend.name())
	await _tell(texts.t("joined" if joined else "boxed") % friend.name())
	_people()
	_show_goal()


## The lemonade stall the deals end in: a glass a day, and after it the back room.
func _stall(who: Dictionary) -> void:
	await _glass(who)
	await _back_room(who)


## Once a day and in a low voice, the back room: a fight of one against one for a creature. With
## creatures of the player's kept there, it is the fight to have them back; and a fight for them
## already won waits for its choice whatever the day.
func _back_room(who: Dictionary) -> void:
	if int(save.flags.get(LillomonBackRoom.WON, 0)) > 0:
		await _back_room_choice(who)
		return
	var last := int(save.flags.get(LillomonBackRoom.DAY, -1))
	var kept := LillomonBackRoom.kept(save)
	if kept.is_empty():
		var lines: Array = texts.lines("trastienda") + (texts.lines("trastienda_unico") if not LillomonAlbum.back_room_first(save).is_empty() else [])
		if not LillomonBackRoom.played(last, _day()) and await _dealer_asks(who, lines, "trastienda_pasar"):
			await _back_room_deal(who)
		return
	if last == _day():
		await _dealer_says(who, [texts.t(_one_or_more("trastienda_manana", kept)) % _names(kept)])
		return
	var lines: Array = texts.lines(_one_or_more("trastienda_retiene", kept)).duplicate()
	lines[0] = str(lines[0]) % _names(kept)
	lines[-1] = str(lines[-1]) % LillomonBackRoom.his(save, 1).name()
	if await _dealer_asks(who, lines, _one_or_more("trastienda_jugar", kept)):
		await _back_room_return(who)


## `key` as it is said of the creatures of `group`: its own text for one, the one ending in
## "_varios" for more.
static func _one_or_more(key: String, group: Array) -> String:
	return key if group.size() == 1 else key + "_varios"


## The dealer says `lines` and asks; true for the answer `yes`. Saying no is where the choice waits.
func _dealer_asks(who: Dictionary, lines: Array, yes: String, no := "not_now") -> bool:
	world.locked = true
	pad.release()
	team_button.visible = false
	dialog.ask(texts.t("name_" + who.id), _face(who), lines, [texts.t(yes), texts.t(no)], 1, true)
	var picked: int = await dialog.answered
	team_button.visible = save.started()
	world.locked = false
	return picked == 0


func _names(group: Array) -> String:
	return ", ".join(group.map(func(m: LillomonMonster) -> String: return texts.t("trastienda_uno") % [m.name(), m.level]))


## The player chooses what to put up, sees what the dealer puts up against it, and is asked once
## more before the fight. Won, his joins as it fought; lost, he keeps what was put up.
func _back_room_deal(who: Dictionary) -> void:
	while true:
		var group: Array = await _back_room_pick(false)
		if group.is_empty():
			return
		var mine: LillomonMonster = group[0]
		var only: Array = LillomonAlbum.back_room_first(save)
		var base := LillomonBackRoom.rival(LillomonBackRoom.stock(LillomonAtlas.known(save).keys()), mine, _day()) if only.is_empty() else ""
		if base == "" and only.is_empty():
			await _dealer_says(who, [texts.t("trastienda_nada") % mine.name()])
			continue
		var his := LillomonBackRoom.fighter(base, mine, _day()) if only.is_empty() else LillomonBackRoom.first_fighter(only[0], mine, _day())
		if not await _back_room_sure(who, group, his, not only.is_empty()):
			continue
		var prize := LillomonMonster.from_dict(his.to_dict())
		var joined := [false]
		var settle := func(beaten: bool) -> void:
			if beaten:
				joined[0] = save.keep(prize)
				save.note_owned()
			else:
				LillomonBackRoom.put_up(save, group, his.species, his.temperament)
		if await _back_room_fight(who, mine, his, settle):
			await _dealer_says(who, texts.lines("trastienda_gana"))
			LillomonSound.play("levelup")
			await _tell(texts.t("joined" if joined[0] else "boxed") % prize.name())
		else:
			await _dealer_says(who, texts.lines(_one_or_more("trastienda_pierde", group)))
			await _tell(texts.t(_one_or_more("trastienda_se_queda", group)) % _names(group))
		return


## The choice of who goes to the back room: `lent` for the fight to have the kept ones back, in
## which nothing is put up. [] when the player walks away; the first is the one that fights.
func _back_room_pick(lent: bool) -> Array:
	_cover_world()
	screens.show_back_room(save, lent)
	var group: Array = await screens.back_room_picked
	screens.close()
	_uncover_world()
	return group


## What the dealer puts up is shown as it fights and would join, and the question that names what
## can be lost is asked.
func _back_room_sure(who: Dictionary, group: Array, his: LillomonMonster, only := false) -> bool:
	var lines: Array = texts.lines("trastienda_pone_unico" if only else "trastienda_pone" if LillomonBackRoom.rarity(his.species) == LillomonBackRoom.RARE else "trastienda_pone_poco").duplicate()
	lines[0] = str(lines[0]) % [his.name(), his.level]
	lines.append(texts.t(_one_or_more("trastienda_seguro", group)) % [group[0].name(), _names(group)])
	return await _dealer_asks(who, lines, "trastienda_seguro_si", "trastienda_no")


func _dealer_says(who: Dictionary, lines: Array) -> void:
	world.locked = true
	pad.release()
	dialog.say(texts.t("name_" + who.id), _face(who), lines)
	await dialog.done
	world.locked = false


## A rested copy of `mine` fights alone, with the bag shut, against `his` on a rush. The day's try
## is spent before the fight, so a game closed during it has lost the try and nothing else.
## `settle` is told how it went before the game is written.
func _back_room_fight(who: Dictionary, mine: LillomonMonster, his: LillomonMonster, settle: Callable) -> bool:
	save.flags[LillomonBackRoom.DAY] = _day()
	_keep()
	var copy := LillomonMonster.from_dict(mine.to_dict())
	copy.restore()
	_lent = {"party": [copy], "bag": {}, "turns": 0, "rush": true}
	var won: bool = await _fight([his], false, texts.t("trastienda_abre"), false, who.get("figure", who.actor), false, false, settle)
	_lent = {}
	return won


## The fight to have the kept ones back: any creature of the player's fights and none is put up,
## against his at its level. Lost, nothing changes; won, the choice follows.
func _back_room_return(who: Dictionary) -> void:
	var group: Array = await _back_room_pick(true)
	if group.is_empty():
		return
	var level: int = group[0].level
	var settle := func(beaten: bool) -> void:
		if beaten:
			save.flags[LillomonBackRoom.WON] = level
	if await _back_room_fight(who, group[0], LillomonBackRoom.his(save, level), settle):
		await _back_room_choice(who)
	else:
		await _dealer_says(who, texts.lines(_one_or_more("trastienda_sigue", LillomonBackRoom.kept(save))))


## After beating him for them: everything he keeps comes back, or his rare one joins as it fought
## and what he keeps is his for good, which is asked twice. Going back from the choice leaves it
## for the next time he is spoken to, and neither answer is taken before it has been on screen.
func _back_room_choice(who: Dictionary) -> void:
	var kept := LillomonBackRoom.kept(save)
	var prize := LillomonBackRoom.his(save, int(save.flags.get(LillomonBackRoom.WON, 1)))
	while true:
		world.locked = true
		pad.release()
		team_button.visible = false
		dialog.ask(texts.t("name_" + who.id), _face(who), [texts.t(_one_or_more("trastienda_elige", kept)) % [_names(kept), prize.name(), prize.level]],
			[texts.t(_one_or_more("trastienda_mios", kept)), texts.t("trastienda_suyo") % prize.name()], -1, true)
		var picked: int = await dialog.answered
		team_button.visible = save.started()
		world.locked = false
		if picked < 0:
			await _dealer_says(who, [texts.t("trastienda_luego")])
			return
		if picked == 0:
			LillomonBackRoom.give_back(save)
			save.note_owned()
			_keep()
			LillomonSound.play("heal")
			await _tell(texts.t(_one_or_more("trastienda_vuelven", kept)) % _names(kept))
			return
		if await _dealer_asks(who, [texts.t(_one_or_more("trastienda_seguro_suyo", kept)) % [prize.name(), _names(kept)]], "trastienda_suyo_si", "trastienda_no"):
			LillomonBackRoom.close(save)
			var joined := save.keep(prize)
			save.note_owned()
			_keep()
			await _dealer_says(who, texts.lines(_one_or_more("trastienda_cierra", kept)))
			LillomonSound.play("levelup")
			await _tell(texts.t("joined" if joined else "boxed") % prize.name())
			return


## A glass a day, on the house, for whoever of the team is worst off.
func _glass(who: Dictionary) -> void:
	var face := _face(who)
	var worst: LillomonMonster = null
	for m: LillomonMonster in save.party:
		if (m.hp < m.max_hp() or m.aliento < m.max_aliento() or m.state != "") and (worst == null or float(m.hp) / m.max_hp() < float(worst.hp) / worst.max_hp()):
			worst = m
	if int(save.flags.get(STALL_DAY, -1)) >= _day():
		await _say(who.id, face, "puesto_manana")
		return
	if worst == null:
		await _say(who.id, face, "puesto_sanos")
		return
	worst.hp = worst.max_hp()
	worst.aliento = worst.max_aliento()
	worst.state = ""
	worst.state_turns = 0
	save.flags[STALL_DAY] = _day()
	_keep()
	await _say(who.id, face, "puesto")
	LillomonSound.play("heal")
	await _tell(texts.t("puesto_bebe") % worst.name())
