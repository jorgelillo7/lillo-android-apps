extends "res://story/deals.gd"
## The Big Match: Javi's partners zone by zone, and the fight at the courts.

## The Big Match. Who may say yes, by zone: the first of a zone to be asked plays, the others of
## it come to cheer. A trainer says yes only once fought.
const BIG_MATCH_ZONES := {"coslada": ["gabriel", "bruno", "emma"], "sanfer": ["amaya", "ruben"], "mejorada": ["corredor_mejorada"], "torrejon": ["patinadora_torrejon"], "paracuellos": ["mirona"], "lossantos": ["chaval_santos"], "rivas": ["fotografo"], "vallecas": ["patinadora_albufera"]}
## Who picks up the balls, and says so once.
const BALL_BOY := "arturo"
## What Javi hands over at so many partners: [coins, things for the bag].
const BIG_MATCH_LOTS := {3: [300, {"palomitas": 3, "bocata": 2}], 6: [600, {"palomitas": 5, "tortilla": 3}]}

## Who plays at Javi's side of the net.
const PADEL_FRIEND := "luisin"

## A creature that winning the match brings, "" for none.
const BIG_MATCH_BRINGS := ""


## The zone of the Big Match that person `id` may play for, "" for none.
static func big_match_zone(id: String) -> String:
	for zone: String in BIG_MATCH_ZONES:
		if BIG_MATCH_ZONES[zone].has(id):
			return zone
	return ""


## What somebody has to say about the Big Match while it is being got up: yes, when their zone
## has nobody yet and, being a trainer, they have been fought; that they will cheer, once, when it
## has. True when they said it.
func _big_match_word(who: Dictionary) -> bool:
	var id: String = who.get("id", "")
	if save.big_match() < 0 or not (save.flags.get("beat_" + id, false) or save.flags.get(FOUGHT + id, false)):
		return false
	var speaker: String = who.get("name", id)
	if id == BALL_BOY and not save.flags.get(CHEERS + id, false):
		save.flags[CHEERS + id] = true
		_keep()
		await _say(speaker, _face(who), id + "_partido")
		return true
	var zone := big_match_zone(id)
	if zone == "":
		return false
	var plays: String = str(save.flags.get(LillomonSave.PARTNER + zone, ""))
	if plays == "":
		save.flags[LillomonSave.PARTNER + zone] = id
		_keep()
		await _say(speaker, _face(who), id + "_partido")
		LillomonSound.play("heal")
		await _tell(texts.t("partido_joined") % save.partners())
		_show_goal()
		return true
	if plays == id or save.flags.get(CHEERS + id, false):
		return false
	save.flags[CHEERS + id] = true
	_keep()
	await _say(speaker, _face(who), "partido_cheer")
	return true


## Javi, who never stops playing: he asks for eight partners, pays at three and at six, plays the
## match at the courts of Meco with eight, and after it a rematch a day.
func _javi(who: Dictionary) -> void:
	var face := _face(who)
	if save.flags.get(LillomonSave.BIG_MATCH_WON, false):
		if int(save.flags.get(JAVI_DAY, -1)) >= _day() or save.worn_out() or not await _ask_to_fight(who.id, face, "javi_rematch"):
			await _say(who.id, face, "javi_after")
			if await _asks(who.id, face, texts.lines("padel_again")):
				await _play_padel(who)
			return
		var day := _day()
		var foes: Array = LillomonMaps.rematch_team(BIG_MATCH.team, save.best_level()).map(func(member: Array) -> LillomonMonster:
			return _wild(member[0], member[1]))
		var settle := func(beaten: bool) -> void:
			if beaten:
				save.flags[JAVI_DAY] = day
				save.money += REMATCH_PRIZE
		_stays = true
		_hall = BIG_MATCH.scene
		var won: bool = await _fight(foes, false, texts.t("name_" + who.id) + ": %s", true, BIG_MATCH.figure, false, false, settle)
		_stays = false
		await _say(who.id, face, "rematch_lost" if won else "partidazo_won")
		return
	if not save.flags.get(LillomonSave.BIG_MATCH, false):
		save.flags[LillomonSave.BIG_MATCH] = true
		_keep()
		await _say(who.id, face, "javi")
		_show_goal()
		return
	var partners := save.partners()
	for at: int in BIG_MATCH_LOTS:
		if partners >= at and not save.flags.get("partido_paid_%d" % at, false):
			var lot: Array = BIG_MATCH_LOTS[at]
			save.flags["partido_paid_%d" % at] = true
			save.money += int(lot[0])
			save.give(lot[1])
			_keep()
			await _say(who.id, face, "javi_%d" % at)
			LillomonSound.play("heal")
			var things: Array = lot[1].keys().map(func(item: String) -> String: return "%s ×%d" % [texts.t("item_" + item), lot[1][item]])
			await _tell(texts.t("got_partido_lot") % [lot[0], ", ".join(things)])
	if partners < LillomonSave.PARTNERS:
		await _say(who.id, face, "javi_count")
		await _tell(texts.t("partido_goal") % partners)
		return
	if save.worn_out():
		await _tell(texts.t("tired"))
		return
	world.locked = true
	pad.release()
	dialog.ask(texts.t("name_" + who.id), face, texts.lines("javi_ready") + [texts.t("grade_warning"), texts.t("javi_go")], [texts.t("yes"), texts.t("not_now")], 1)
	var picked: int = await dialog.answered
	world.locked = false
	if picked != 0:
		await _say(who.id, face, "javi_go_no")
		return
	await _travel(BIG_MATCH_COURT[0], BIG_MATCH_COURT[1], "right")
	world.add_person(BIG_MATCH.id, BIG_MATCH.actor, BIG_MATCH_COURT[1] + Vector2i.RIGHT, "left")
	await _challenge(BIG_MATCH)
	world.remove_person(BIG_MATCH.id)
	if not save.flags.get(LillomonSave.BIG_MATCH_WON, false):
		return
	LillomonSound.play("levelup")
	world.dress_shelf(shelf_picture(save))
	await _tell(texts.t("got_trofeo"))
	await _tell(texts.t("got_raqueta"))
	await _tell(texts.t("won_money") % BIG_MATCH_PRIZE)
	if BIG_MATCH_BRINGS != "":
		await _bring({"id": BIG_MATCH.id, "brings": BIG_MATCH_BRINGS})
	_show_goal()
	await _say(who.id, face, "partido_grande")
	await _star_word(who)
	await _play_padel(who)


## The set of the Big Match, with the partner of the player's own zone against Javi and Luisín: won,
## lost or skipped, only what is said of it changes.
func _play_padel(who: Dictionary) -> void:
	var partner: String = str(save.flags.get(LillomonSave.PARTNER + "coslada", BIG_MATCH_ZONES.coslada[0]))
	_cover_world()
	padel.start(LillomonWorld.hero_sheet(world.hero, world.scarf), partner, [BIG_MATCH.actor, PADEL_FRIEND])
	var how: String = await padel.finished
	padel.visible = false
	_uncover_world()
	await _say(who.id, _face(who), "padel_" + how)
