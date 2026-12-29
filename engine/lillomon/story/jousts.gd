extends "res://story/trials.gd"
## The Frying Pan Jousts in the lists of Hita (LillomonJousts): the book's last page, the keeper who
## opens them, the board, the pair picked for each bout and the bout itself.

const BOOK_PAGE := "sign_libro_hita"
const KEEPER := "librada"


## Reads the last page of the book, which the lists ask for.
func _read_the_book() -> void:
	await _tell(texts.t(BOOK_PAGE))
	if not save.flags.get(LillomonJousts.READ, false):
		save.flags[LillomonJousts.READ] = true
		_keep()


## Whoever of the jousts `who` is has their word. Returns false for anybody else.
func _joust_word(who: Dictionary) -> bool:
	var id: String = who.get("id", "")
	if world.map != LillomonJousts.MAP:
		return false
	if id == KEEPER:
		await _keeper(who)
		return true
	var k := LillomonJousts.knight(id.trim_prefix(LillomonJousts.PERSON)) if id.begins_with(LillomonJousts.PERSON) else {}
	if k.is_empty():
		return false
	await _knight(who, k)
	return true


## The keeper says what the player lacks to enter; with nothing lacking she lends the pot and reads
## the rules, once, and shows the board.
func _keeper(who: Dictionary) -> void:
	var lacks := LillomonJousts.missing(save)
	if lacks != "":
		await _say(KEEPER, _face(who), KEEPER + "_" + lacks)
		return
	if save.flags.get(LillomonJousts.OPEN, false):
		await _say(KEEPER, _face(who), KEEPER)
	else:
		await _say(KEEPER, _face(who), KEEPER + "_opens")
		save.flags[LillomonJousts.OPEN] = true
		_knights_come()
		_keep()
	await _joust_board()


## Puts on the sand whoever stands there once the lists are open.
func _knights_come() -> void:
	for n: Dictionary in LillomonMaps.MAPS[world.map].npcs:
		if n.get("from", "") == LillomonJousts.OPEN and not world.people.has(n.id) and LillomonMaps.present(n, save.flags):
			world.add_person(n.id, n.actor, Vector2i(n.at[0], n.at[1]), n.facing)


## Shows the board until it is left, and rides against each knight picked on it.
func _joust_board() -> void:
	while true:
		_cover_world()
		screens.show_jousts(save, _day())
		var picked: String = await screens.joust_picked
		screens.close()
		_uncover_world()
		if picked == "":
			return
		await _joust(LillomonJousts.knight(picked))


## A knight on the sand speaks, and offers the bout when there is one to give.
func _knight(who: Dictionary, k: Dictionary) -> void:
	var speaker: String = who.get("name", who.id)
	var key: String = str(who.id) + ("_tied" if LillomonJousts.tied(save, k.id) else "")
	if LillomonJousts.missing(save) != "" or not LillomonJousts.offered(save, k) or not LillomonJousts.due(save, k, _day()):
		await _say(speaker, _face(who), key)
		return
	if await _ask_to_fight(speaker, _face(who), key):
		await _joust(k)


## A bout against `k`: the player picks who rides, everybody comes rested, the bag stays shut and the
## creatures that ride are the player's own. Won or lost, whoever rode is marked and the team is
## healed; a win ties the ribbon and pays what the first one pays; a loss takes nothing.
func _joust(k: Dictionary) -> void:
	var size := LillomonJousts.riders(k)
	_cover_world()
	screens.show_riders(save, size, LillomonJousts.resting(save.party, size))
	var pair: Array = await screens.riders_picked
	screens.close()
	_uncover_world()
	if pair.size() != size:
		return
	save.heal()
	var who := LillomonMaps.npc(LillomonJousts.MAP, LillomonJousts.PERSON + str(k.id))
	var share := LillomonJousts.teaches(save, k)
	var foes: Array = LillomonJousts.team(k, save.best_level()).map(func(member: Array) -> LillomonMonster:
		var m := with_plan(_wild(member[0], member[1]), member[2])
		m.pays = share
		return m)
	var day := _day()
	var coins := [0]
	var settle := func(beaten: bool) -> void:
		LillomonJousts.ride(save, pair)
		save.heal()
		if beaten:
			coins[0] = LillomonJousts.win(save, k, day)
			save.money += coins[0]
	_lent = {"party": pair, "bag": {}, "own": true}
	_stays = true
	_scene = LillomonJousts.SCENE
	var won: bool = await _fight(foes, false, texts.t("name_" + str(k.id)) + ": %s", false, who.actor, false, false, settle)
	_lent = {}
	_stays = false
	_scene = ""
	if not won:
		await _tell(texts.t("joust_lost"))
		return
	LillomonSound.play("levelup")
	await _tell(texts.t("joust_won") % texts.t("joust_title_" + str(k.id)))
	if coins[0] > 0:
		await _tell(texts.t("won_money") % coins[0])
	await _say(str(k.id), _face(who), str(who.id) + "_tied")
