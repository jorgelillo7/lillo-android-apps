extends "res://story/big_match.gd"
## What somebody on a side way says and asks for: the creature that grows by a scene, the counter
## of the office and the wall.


## The creature that was a dummy, the level it comes at, whose it was, the sign of the sofa, its map and the tiles behind it: by its back and by its side.
const DUMMY := "chupetoso"
const DUMMY_LEVEL := 25
const DUMMY_BABY := "bebe"
const SOFA := "sign_chalet_sofa"
const SOFA_MAP := "chalet"
const BEHIND_SOFA := [Vector2i(2, 2), Vector2i(1, 3)]
## The two of the museum's errand, the creature each hands over with its level, and the sign of the stamp window.
const MUSEUM := "ruth"
const FOSSIL := "tortugon"
const FOSSIL_LEVEL := 25
const ARCHIVE := "archivero"
const BUNDLE := "legajin"
const BUNDLE_LEVEL := 24
## The keeper's coffee: from the first minute of the day to before the second, by the clock of the phone, he is at
## COFFEE_AT with a cup and his desk has a note on it. Nothing is lost by it: what was asked for waits.
const COFFEE := [11 * 60, 11 * 60 + 30]
const COFFEE_MAP := "alcala"
const COFFEE_AT := Vector2i(54, 8)
const COFFEE_SHEET := "archivero_cafe"
const DESK_AT := Vector2i(50, 8)
const DESK_SIGN := "sign_mesa_archivo"
const STAMP_WINDOW := "sign_sellos"
## Who stands near each piece of the fossil and has seen it.
const WITNESSES := {"pajarera_cerros": "fosil_pata", "fosiles_carcavas": "fosil_caparazon", "becaria_galerias": "fosil_costilla"}
## The stamp that comes with the lantern, without which nobody gets to any of the pieces.
const LANTERN_STAMP := "claustro"
## What the box of words takes at the foot of the screen while a creature grows out in the world.
const UNDER_GROWING := 240.0
## The piece of the fossil the last rumour was about, "" before the first.
var _rumour := ""


## What somebody has to say before their usual lines, about a side story that is going on. True
## when they said it.
func _side_word(who: Dictionary) -> bool:
	return await _coffee_word(who) or await _star_word(who) or await _refund_word(who) or await _spy_word(who) or await _big_match_word(who) or await _grow_word(who) or await _dummy_word(who) or await _witness_word(who) or await _fossil_word(who) or await _file_word(who) or await _friendly_word(who)


## The baby of the house whose dummy got away: it cries while the dummy is missing, and once it is found the dummy
## is handed back, turns out to be a creature and comes along with no fight.
func _dummy_word(who: Dictionary) -> bool:
	if who.id != DUMMY_BABY or not save.dummy() in ["missing", "found"]:
		return false
	if save.dummy() == "missing":
		await _say(who.name, who.plays, "bebe_llora")
		return true
	await _say(who.name, who.plays, "bebe_vuelve")
	var friend := _wild(DUMMY, DUMMY_LEVEL)
	var joined := save.keep(friend)
	save.flags[LillomonSave.DUMMY_JOINED] = true
	save.note_owned()
	_keep()
	_show_goal()
	LillomonSound.play("caught")
	await _tell(texts.t("chupetoso_joins"))
	await _tell(texts.t("joined" if joined else "boxed") % friend.name())
	return true


## The keeper of the museum: she asks for the pieces of a fossil and its file, says what is missing, and with all of it
## puts the fossil together. It wakes and comes along, once.
func _fossil_word(who: Dictionary) -> bool:
	if who.id != MUSEUM or save.fossil() == "joined" or not save.started():
		return false
	match save.fossil():
		"":
			save.flags[LillomonSave.FOSSIL_ASKED] = true
			_keep()
			await _say(who.id, _face(who), "ruth_pide")
			await _tell_a_rumour(who)
			return true
		"asked":
			await _say(who.id, _face(who), "ruth_falta_papel" if save.fossil_missing().is_empty() else "ruth_espera")
			await _tell_a_rumour(who)
			await _tell(texts.t("fossil_count") % [save.fossil_pieces(), LillomonSave.FOSSIL_PIECES.size(), texts.t("fossil_file_yes" if save.flags.get("has_" + LillomonSave.FOSSIL_FILE, false) else "fossil_file_no")])
			return true
	await _say(who.id, _face(who), "ruth_monta")
	await _tell_all("fossil_wakes")
	for thing: String in LillomonSave.FOSSIL_PIECES + [LillomonSave.FOSSIL_FILE]:
		save.flags.erase("has_" + thing)
	save.flags[LillomonSave.FOSSIL_JOINED] = true
	var words := _comes_along(FOSSIL, FOSSIL_LEVEL)
	await _say(who.id, _face(who), "ruth_despierta")
	LillomonSound.play("caught")
	await _tell(words)
	return true


## The next rumour about a piece that is still missing, a different one each time while there is more than one, and
## what shuts the way to it.
func _tell_a_rumour(who: Dictionary) -> void:
	var missing := save.fossil_missing()
	if missing.is_empty():
		return
	var all := LillomonSave.FOSSIL_PIECES
	var at := all.find(_rumour)
	for i in all.size():
		at = (at + 1) % all.size()
		if missing.has(all[at]):
			break
	_rumour = all[at]
	await _say(who.id, _face(who), "rumor_" + _rumour)
	if not save.stamps.has(LANTERN_STAMP):
		await _say(who.id, _face(who), "rumor_sin_linterna")


## Somebody near a piece of the fossil says where they saw it while it is asked for and missing. Never true: their usual
## lines, or their fight, come after it.
func _witness_word(who: Dictionary) -> bool:
	if WITNESSES.has(who.id) and save.fossil_missing().has(WITNESSES[who.id]):
		await _say(who.get("name", who.id), _face(who), "pista_" + WITNESSES[who.id])
	return false


func _people() -> void:
	_seat_the_keeper()
	super()


func _coffee_time() -> bool:
	var now: int = clock.call() * 60 + clock_minute.call()
	return now >= COFFEE[0] and now < COFFEE[1]


## True while the keeper of the archive stands with his cup, which outlasts his coffee until he can go back.
func _keeper_is_out() -> bool:
	return world.map == COFFEE_MAP and world.people.has(ARCHIVE) and world.people[ARCHIVE].at == COFFEE_AT


## Puts the keeper of the archive where the clock has him, at his desk or at his coffee, and the note on the desk. He
## waits while the player stands on his place.
func _seat_the_keeper() -> void:
	if world.map != COFFEE_MAP or not world.people.has(ARCHIVE):
		return
	var out := _coffee_time()
	var who := LillomonMaps.npc(COFFEE_MAP, ARCHIVE)
	var to := COFFEE_AT if out else Vector2i(who.at[0], who.at[1])
	if world.people[ARCHIVE].at == to or world.player_at == to:
		return
	world.remove_person(ARCHIVE)
	world.add_person(ARCHIVE, COFFEE_SHEET if out else who.actor, to, who.facing)
	world.reskin(DESK_AT, "mesa_archivo_nota" if out else "mesa_archivo")


## The keeper at his coffee attends nobody and says when he is back; spoken to once it is over, he goes. True when he was.
func _coffee_word(who: Dictionary) -> bool:
	if who.id != ARCHIVE or not _keeper_is_out():
		return false
	if _coffee_time():
		await _say(who.id, _face(who), "archivero_cafe")
	else:
		await _say(who.id, _face(who), "archivero_cafe_fin")
		_seat_the_keeper()
	return true


## The keeper of the archive: asked for the fossil's file he sends the player for a stamp, and with it hands the file
## over, and a creature of his own, once.
func _file_word(who: Dictionary) -> bool:
	if who.id != ARCHIVE or save.file() in ["", "given"]:
		return false
	match save.file():
		"wanted":
			save.flags[LillomonSave.FILE_SENT] = true
			_keep()
			await _say(who.id, _face(who), "archivero_pide")
			return true
		"sent":
			await _say(who.id, _face(who), "archivero_espera")
			return true
	await _say(who.id, _face(who), "archivero_da")
	save.flags[LillomonSave.FILE_GIVEN] = true
	save.flags["has_" + LillomonSave.FOSSIL_FILE] = true
	var words := _comes_along(BUNDLE, BUNDLE_LEVEL)
	LillomonSound.play("heal")
	await _tell(texts.t("found_expediente"))
	await _say(who.id, _face(who), "archivero_legajo")
	LillomonSound.play("caught")
	await _tell(words)
	return true


## Hands `species` over at `level` and keeps the game. Returns where it went, to be told.
func _comes_along(species: String, level: int) -> String:
	var friend := _wild(species, level)
	var joined := save.keep(friend)
	save.note_owned()
	_keep()
	return texts.t("joined" if joined else "boxed") % friend.name()


## The window where a paper is stamped: it stamps the file's once, and is a sign the rest of the time.
func _stamp_window() -> void:
	match save.file():
		"sent":
			save.flags[LillomonSave.FILE_STAMPED] = true
			_keep()
			LillomonSound.play("hit")
			await _tell_all("ventanilla_sella")
		"stamped":
			await _tell(texts.t("ventanilla_ya"))
		_:
			await _tell(texts.t(STAMP_WINDOW))


func _play_word(who: Dictionary) -> String:
	return "bebe_despues" if who.id == DUMMY_BABY and save.dummy() == "joined" else super(who)


## What is behind the sofa of that house, looked at or stood behind: nothing to say before the dummy is missing.
func _sofa() -> void:
	match save.dummy():
		"missing":
			save.flags[LillomonSave.DUMMY_FOUND] = true
			_keep()
			LillomonSound.play("caught")
			await _tell_all("sofa_chupete")
		"found":
			await _tell(texts.t("sofa_cogido"))
		"joined":
			await _tell(texts.t("sofa_pelusa"))


func _tell_all(key: String) -> void:
	for line: String in texts.lines(key):
		await _tell(line)

## A friend with a team of their own asks for a friendly before anything else, once the Lillostela is
## won and until one is won that day. True when it was fought: said no, they go on with their usual
## business. No coin is paid or asked for; losing leaves the game where it stood, healed.
func _friendly_word(who: Dictionary) -> bool:
	var id: String = who.get("actor", "")
	if not LillomonGang.FRIENDS.has(id) or not save.won_league() or str(who.get("deal", "")) == "held" or save.worn_out():
		return false
	var day := _day()
	if int(save.flags.get(LillomonGang.FRIEND_DAY + id, -1)) >= day:
		return false
	var speaker: String = who.get("name", who.id)
	var face := _face(who)
	if not await _ask_to_fight(speaker, face, id + "_reta", [texts.t("friendly_warning")]):
		return false
	var foes: Array = LillomonGang.friend_team(id, save.best_level()).map(func(member: Array) -> LillomonMonster:
		return with_plan(_wild(member[0], member[1]), member[2]))
	var settle := func(beaten: bool) -> void:
		if beaten:
			save.flags[LillomonGang.FRIEND_DAY + id] = day
			save.flags[LillomonGang.FRIEND_WON + id] = true
	_stays = true
	_hall = LillomonMaps.scene(world.map)
	var won: bool = await _fight(foes, false, texts.t("name_" + speaker) + ": %s", true, who.get("figure", who.actor), false, false, settle)
	_stays = false
	await _say(speaker, face, id + ("_reta_lost" if won else "_reta_won"))
	if not won:
		await _tell(texts.t("grade_lost"))
		return true
	await _star_word(who)
	return true


## The first creature of the party that grows by `way`, null with none.
func _grows_by(way: String) -> LillomonMonster:
	for m: LillomonMonster in save.party:
		if LillomonBestiary.way(m.species) == way:
			return m
	return null


## `m` grows into its next form out in the world: its scene in the middle of the screen, what it
## raised on a card, and it is said and saved.
func _grow_scene(m: LillomonMonster) -> void:
	var was := m.name()
	var before := m.figures()
	var old: Texture2D = load("res://assets/creatures/%s.png" % m.species)
	if not m.grow():
		return
	save.note_owned()
	_keep()
	world.locked = true
	var whole := get_viewport().get_visible_rect().size
	var scene := LillomonGrowing.over(dialog.get_parent(), old, Rect2(0.0, 0.0, whole.x, whole.y - UNDER_GROWING))
	dialog.get_parent().move_child(scene, dialog.get_index())
	LillomonSound.play("evolve")
	var pace := battle_view._pace()
	await scene.grow(load("res://assets/creatures/%s.png" % m.species), pace)
	scene.tell(LillomonRiseCard.made(was, m.name(), before, m.figures(), texts, pace), pace)
	await _tell(texts.t("evolved") % m.name())
	scene.leave()


## What somebody who helps a creature grow says and does: the lonely man of the swap, the
## counter that loses a case, the binder at the library. True when `who` is one of them.
func _grow_word(who: Dictionary) -> bool:
	var way: String = who.get("grows", "")
	if way == "":
		return false
	var name: String = who.get("name", who.id)
	var face := _face(who)
	if way == "lost":
		await _counter(who)
		return true
	var mine := _grows_by(way)
	if mine == null:
		await _say(name, face, who.says)
		return true
	if not await _asks(name, face, texts.lines(way + "_ask")):
		return true
	await _say(name, face, way + "_done")
	await _grow_scene(mine)
	return true


## The station counter: a case checked in is lost, and is back grown on any later day, at any
## counter. One that would leave the player with nobody able to fight is not taken.
func _counter(who: Dictionary) -> void:
	var name: String = who.get("name", who.id)
	var face := _face(who)
	var lost: Variant = save.flags.get(LillomonSave.LOST_CASE)
	if lost is Dictionary:
		if int(lost.get("day", 0)) == _day():
			await _say(name, face, "lost_wait")
			return
		await _say(name, face, "lost_back")
		var back := LillomonMonster.from_dict(lost.get("creature", {}))
		save.flags.erase(LillomonSave.LOST_CASE)
		var with_me := save.keep(back)
		_keep()
		await _grow_scene(back)
		if not with_me:
			await _tell(texts.t("lost_boxed") % back.name())
		return
	var mine := _grows_by("lost")
	if mine == null:
		await _say(name, face, says(who, save.stamps, save.flags))
		await _say(name, face, "lost_hint")
		return
	if not save.party.any(func(m: LillomonMonster) -> bool: return m != mine and not m.fainted()):
		await _say(name, face, "lost_alone")
		return
	if not await _asks(name, face, texts.lines("lost_ask")):
		return
	save.party.erase(mine)
	save.flags[LillomonSave.LOST_CASE] = {"creature": mine.to_dict(), "day": _day()}
	_keep()
	await _say(name, face, "lost_done")


## The wall left for painting: by night a scribble of the party covers it and grows.
func _wall() -> void:
	var mine := _grows_by("wall")
	await _tell(texts.t(WALL))
	if mine == null:
		return
	if not LillomonMaps.night_at(world.map, clock.call()):
		await _tell(texts.t("wall_day") % mine.name())
		return
	if not await _asks("", "", [texts.t("wall_ask") % mine.name()]):
		return
	await _tell(texts.t("wall_done") % mine.name())
	await _grow_scene(mine)
