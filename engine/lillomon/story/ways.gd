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


## What somebody has to say before their usual lines, about a side story that is going on. True
## when they said it.
func _side_word(who: Dictionary) -> bool:
	return await _star_word(who) or await _refund_word(who) or await _spy_word(who) or await _big_match_word(who) or await _grow_word(who) or await _dummy_word(who) or await _friendly_word(who)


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


## `m` grows into its next form out in the world: the old and the new picture flicker in the
## middle of the screen, and it is said and saved.
func _grow_scene(m: LillomonMonster) -> void:
	var old: Texture2D = load("res://assets/creatures/%s.png" % m.species)
	if not m.grow():
		return
	save.note_owned()
	_keep()
	var new: Texture2D = load("res://assets/creatures/%s.png" % m.species)
	var shade := ColorRect.new()
	shade.name = "Growing"
	shade.color = Color(0, 0, 0, 0.55)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	dialog.add_sibling(shade)
	dialog.get_parent().move_child(shade, dialog.get_index())
	shade.size = get_viewport().get_visible_rect().size
	var picture := TextureRect.new()
	picture.texture = old
	picture.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	picture.size = Vector2(GROWN_SIDE, GROWN_SIDE)
	picture.position = (shade.size - picture.size) / 2.0
	shade.add_child(picture)
	world.locked = true
	LillomonSound.play("evolve")
	if not battle_view._hurried():
		var wait := 0.22
		for i in 9:
			picture.texture = new if i % 2 == 0 else old
			picture.modulate = Color(3, 3, 3) if i % 2 == 0 else Color.WHITE
			await get_tree().create_timer(wait).timeout
			wait *= 0.8
	picture.texture = new
	picture.modulate = Color.WHITE
	await _tell(texts.t("evolved") % m.name())
	shade.queue_free()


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
