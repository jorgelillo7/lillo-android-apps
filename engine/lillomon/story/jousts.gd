extends "res://story/trials.gd"
## The Frying Pan Jousts in the lists of Hita (LillomonJousts): the book's last page, the keeper who
## opens them, the board, the pair picked for each bout and the bout itself.

const BOOK_PAGE := "sign_libro_hita"
const KEEPER := "librada"
## The flag of the thanks said for the lost one found.
const LOST_THANKED := "dudu_thanked"

## True from the whale's coming until the board, if it was open, has been left for it.
var _whale_came := false
## The wake on the map, the seconds stood still beside it, where, and whether that standing has
## already been answered: another answer takes a step first.
var _wake_shape: Sprite2D = null
var _stood := 0.0
var _stood_at := Vector2i(-1, -1)
var _wake_answered := false
## The lost one's mark on the map and the seconds stood still beside it, where, and whether that
## standing has already been answered.
var _lost_shape: Sprite2D = null
var _lost_stood := 0.0
var _lost_stood_at := Vector2i(-1, -1)
var _lost_answered := false


func _people() -> void:
	super()
	_wake_rests()
	_lost_mark()


## Shows the lost one's mark on its map while it is sought, and takes it away once it has joined.
func _lost_mark() -> void:
	var there := is_instance_valid(_lost_shape) and not _lost_shape.is_queued_for_deletion() and _lost_shape.get_parent() == world.standing
	if world.map != LillomonJousts.LOST_MAP or not LillomonJousts.sought(save.flags):
		if there:
			_lost_shape.queue_free()
		_lost_shape = null
	elif not there:
		_lost_shape = world.show_shape(LillomonJousts.LOST_PICTURE, LillomonJousts.LOST_AT)


## Counts `delta` seconds of the player standing still beside the lost one's mark, and at LOST_WAIT it
## comes out and joins. A step, or anything else going on, starts the count again. Called every frame.
func _wait_for_the_lost_one(delta: float) -> void:
	if not in_world or not LillomonJousts.sought(save.flags) or not LillomonJousts.by_the_lost(world.map, world.player_at):
		_lost_stood = 0.0
		_lost_answered = false
		return
	if world.player_at != _lost_stood_at:
		_lost_stood_at = world.player_at
		_lost_stood = 0.0
		_lost_answered = false
	if _lost_answered or world.moving or world.held != Vector2i.ZERO or world.locked or dialog.visible or _staged or screens.visible or battle_view.visible:
		_lost_stood = 0.0
		return
	_lost_stood += delta
	if _lost_stood >= LillomonJousts.LOST_WAIT:
		_lost_stood = 0.0
		_lost_answered = true
		_lost_one_joins()


## The lost one comes out to whoever waited and joins for good, with no fight: the team, or the box
## when it is full. Noted as joined before anything is said.
func _lost_one_joins() -> void:
	var friend := _wild(LillomonJousts.LOST, LillomonJousts.LOST_LEVEL)
	save.flags[LillomonJousts.LOST_JOINED] = true
	var joined := save.keep(friend)
	save.note_owned()
	_keep()
	_show_goal()
	for line: String in texts.lines("dudu_comes"):
		await _tell(line)
	_lost_mark()
	LillomonSound.play("caught")
	await _tell(texts.t("dudu_joins") % friend.name())
	await _tell(texts.t("joined" if joined else "boxed") % friend.name())


## What the knight whose creature has a lost brother says of it once their ribbon is held: where it was
## lost, the first time; where again, until it is found; and thanks, once, when it is.
func _lost_word(who: Dictionary, k: Dictionary) -> void:
	if k.id != LillomonJousts.LOST_OF or not LillomonJousts.tied(save, k.id):
		return
	var key := str(who.id) + "_dudu"
	if save.flags.get(LillomonJousts.LOST_JOINED, false):
		if save.flags.get(LOST_THANKED, false):
			return
		save.flags[LOST_THANKED] = true
		key += "_found"
	elif save.flags.get(LillomonJousts.LOST_TOLD, false):
		key += "_again"
	else:
		save.flags[LillomonJousts.LOST_TOLD] = true
	_keep()
	_show_goal()
	await _say(who.get("name", who.id), _face(who), key)


## Lays the wake on its map while the whale waits, and takes it away once it has joined.
func _wake_rests() -> void:
	var there := is_instance_valid(_wake_shape) and not _wake_shape.is_queued_for_deletion() and _wake_shape.get_parent() == world.standing
	if world.map != LillomonJousts.WAKE_MAP or not LillomonJousts.waits(save.flags):
		if there:
			_wake_shape.queue_free()
		_wake_shape = null
	elif not there:
		_wake_shape = world.show_shape(LillomonJousts.WAKE_PICTURE, LillomonJousts.WAKE_AT)


## Counts `delta` seconds of the player standing still beside the wake, and at WAKE_WAIT the whale
## comes. A step, or anything else going on, starts the count again. Called every frame.
func _wait_for_the_whale(delta: float) -> void:
	if not in_world or not LillomonJousts.waits(save.flags) or not LillomonJousts.by_the_wake(world.map, world.player_at):
		_stood = 0.0
		_wake_answered = false
		return
	if world.player_at != _stood_at:
		_stood_at = world.player_at
		_stood = 0.0
		_wake_answered = false
	if world.moving or world.held != Vector2i.ZERO:
		_stood = 0.0
		return
	if _wake_answered or world.locked or dialog.visible or _staged or screens.visible or battle_view.visible:
		_stood = 0.0
		return
	_stood += delta
	if _stood >= LillomonJousts.WAKE_WAIT:
		_stood = 0.0
		_wake_answered = true
		_whale_meets()


## The whale comes to whoever waited: a team worn out or a bag without treats stops there, as with a
## Wayfarer; then the fight. It joins by being caught, and until it does the wake stays.
func _whale_meets() -> void:
	var species: String = LillomonJousts.GIVES[0]
	if save.worn_out():
		await _tell(texts.t("tired"))
		return
	if not LillomonItems.ORDER.any(func(item: String) -> bool: return LillomonItems.is_treat(item) and int(save.bag.get(item, 0)) > 0):
		await _tell(texts.t("andariego_no_treats"))
		return
	_staged = true
	pad.release()
	pad.visible = false
	team_button.visible = false
	_show_goal()
	LillomonSound.hush()
	for line: String in texts.lines("whale_waited"):
		await _tell(line)
	var shown: Array = [world.dim(), world.show_creature(species, LillomonJousts.WAKE_AT, LillomonJousts.GROWN)]
	var fed := save.fed(species)
	var foe := _wild(species, LillomonMaps.LEGEND_LEVEL)
	var joins := func(_beaten: bool) -> void:
		if save.caught.has(species):
			save.flags[LillomonJousts.JOINED] = true
	var won: bool = await _fight(foe, true, texts.t("whale_meets"), false, "", false, true, joins)
	for thing: Node in shown:
		thing.queue_free()
	_staged = false
	_show_goal()
	if not won:
		await _wake()
	elif save.caught.has(species):
		_wake_rests()
		LillomonSound.play("heal")
		await _tell(texts.t("whale_joined") % foe.name())
	else:
		await _tell(texts.t("whale_fed" if save.fed(species) > fed else "whale_gone"))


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
	if _whale_owed():
		await _whale_ends_it()
		_whale_came = false
		return
	if save.flags.get(LillomonJousts.JOINED, false):
		await _say(KEEPER, _face(who), KEEPER + "_whole")
	elif save.flags.get(LillomonJousts.WON, false):
		await _say(KEEPER, _face(who), KEEPER + "_won")
	elif save.flags.get(LillomonJousts.OPEN, false):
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
	_whale_came = false
	while true:
		_cover_world()
		screens.show_jousts(save, _day())
		var picked: String = await screens.joust_picked
		screens.close()
		_uncover_world()
		if picked == "":
			return
		await _joust(LillomonJousts.knight(picked))
		if _whale_came:
			_whale_came = false
			return


## A knight on the sand speaks, and offers the bout when there is one to give.
func _knight(who: Dictionary, k: Dictionary) -> void:
	var speaker: String = who.get("name", who.id)
	var key: String = str(who.id) + ("_after" if save.flags.get(LillomonJousts.HUGGED, false) else "_tied" if LillomonJousts.tied(save, k.id) else "")
	await _lost_word(who, k)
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
	if not save.flags.get(LillomonJousts.LOST_TOLD, false):
		await _lost_word(who, k)
	if _whale_owed():
		await _whale_ends_it()


## True when the lists are won and the whale has not been seen to end them.
func _whale_owed() -> bool:
	return save.flags.get(LillomonJousts.WON, false) and not save.flags.get(LillomonJousts.HUGGED, false)


## The whale ends the jousts: the sand shakes, its shape rises over the lists, everybody is healed, it
## leaves through the wheat with no fight, and the Rural Lillostela is shown over the whole screen.
## Noted as seen before the sheet is shown.
func _whale_ends_it() -> void:
	var lines: Array = texts.lines("whale_ends")
	_staged = true
	pad.release()
	pad.visible = false
	team_button.visible = false
	_show_goal()
	LillomonSound.hush()
	if battle_view._wide():
		world.watch(LillomonJousts.RISES + Vector2i.UP * LillomonJousts.WATCHED_ABOVE)
	await _tell(lines[0])
	var left: Array = [world.dim()]
	if not battle_view._hurried():
		LillomonSound.play("metal")
		world.locked = true
		await world.quake(1.5)
		world.locked = false
	left.append(world.show_creature(LillomonJousts.GIVES[0], LillomonJousts.RISES, LillomonJousts.GROWN))
	save.meet(LillomonJousts.GIVES[0])
	await _tell(lines[1])
	await _tell(lines[2])
	save.heal()
	LillomonSound.play("heal")
	for line: String in lines.slice(3):
		await _tell(line)
	for thing: Node in left:
		thing.queue_free()
	world.watch(Vector2i(-1, -1))
	save.flags[LillomonJousts.HUGGED] = true
	_whale_came = true
	_keep()
	_staged = false
	_show_goal()
	LillomonSound.music(LillomonMaps.tune(world.map))
	_cover_world()
	screens.show_lillostela(save, false, true)
	await screens.lillostela_closed
	screens.close()
	_uncover_world()
