extends "res://story/stage.gd"
## A fight from the map: how it begins and ends, what it pays, the creature that joins, and waking
## after a defeat.

## A beaten wild creature leaves a basket behind one time in this many.
const BASKET_ONE_IN := 4

## map -> the picture behind its fights.
const SCENES := {"granja": "campo", "humedal": "humedal", "canada": "campo", "casco": "barrio", "valleaguado": "barrio",
	"estacion": "estacion", "realsitio": "barrio", "puerto": "barrio", "vega": "vega", "catedral": "catedral", "casa": "barrio", "luisin": "barrio",
	"olivar": "campo", "mejorada": "barrio", "lagunas": "humedal", "cripta": "catedral", "taller": "catedral",
	"puente": "humedal", "torrejon": "barrio", "parque": "campo",
	"avalon": "campo", "paracuellos": "plaza", "control": "control", "cuesta": "carcavas", "berrocales": "humedal",
	"garena": "campo", "alcala": "plaza", "claustro": "claustro", "complutum": "campo", "galerias": "galeria", "isla": "humedal",
	"cerros": "carcavas", "villalbilla": "plaza", "carcavas": "carcavas", "lossantos": "plaza", "yeseria": "yeseria", "ermita": "humedal",
	"galiana": "campo", "apeadero": "estacion", "llanos": "campo", "meco": "plaza", "tahona": "tahona", "chalet": "salon", "pan_era": "barrio",
	"riosur": "humedal", "rivas": "humedal", "observatorio": "mirador", "cantiles": "carcavas",
	"valdecarros": "campo", "villa": "barrio", "albufera": "barrio", "bar": "bar", "palomeras": "barrio", "tiopio": "campo",
	"lago": "humedal", "feria": "feria", "bruja": "galeria", "rusa": "feria", "noria": "feria",
	"subterranea": "subterranea", "subterranea_fondo": "subterranea", "guarida": "subterranea",
	"sol": "barrio", "sala_1": "etapa", "sala_2": "etapa", "sala_3": "etapa", "sala_4": "etapa", "despacho": "etapa", "reloj": "reloj"}

## The flag of a player whose mother has told them the way from home back to the farm.
const WAY_TOLD := "way_told"
## The tunes of a fight, each list from the one wanted to the one that always exists.
const LEADER_TUNES := ["lider", "rival"]
const WIN_TUNES := ["victoria"]

## The most coins a day that hits which put coins aside pay.
const COINS_A_DAY := 40
const PRIZE_PER_LEVEL := 6
const POCKET_MONEY := LillomonSave.POCKET_MONEY


## The flag of the mask found in the den, kept for good.
const MASK := "has_antifaz"
## The start of the flag that says a trainer's question has already carried the hint about healing.
const HINTED := "hinted_"


## The line that says where to heal, for a question asked with `key`: only before the first stamp,
## with the creature that would open the fight under half its health, and once for each trainer.
## "" otherwise. The opening fight with the rival asks nothing, so it never carries it.
func _hurt_hint(key: String) -> String:
	if not save.stamps.is_empty() or save.flags.get(HINTED + key, false):
		return ""
	var up: Array = save.party.filter(func(m: LillomonMonster) -> bool: return not m.fainted())
	if up.is_empty():
		return ""
	var first: LillomonMonster = up[0]
	if first.hp * 2 >= first.max_hp():
		return ""
	save.flags[HINTED + key] = true
	return texts.t("hint_hurt") % first.name()


## A person speaks `key`'s lines, then `more`, and ends by asking for a fight. Returns true for
## yes; going back is a no.
func _ask_to_fight(who: String, portrait: String, key: String, more: Array = []) -> bool:
	world.locked = true
	pad.release()
	var lines: Array = texts.saying(key, _spoken.get(key, 0)).duplicate()
	_spoken[key] = int(_spoken.get(key, 0)) + 1
	lines.append_array(more)
	var hint := _hurt_hint(key)
	if hint != "":
		lines.append(hint)
	lines.append(texts.t("ask_fight"))
	team_button.visible = false
	dialog.ask(texts.t("name_" + who), portrait, lines, [texts.t("yes"), texts.t("not_now")], 1)
	var picked: int = await dialog.answered
	team_button.visible = save.started()
	world.locked = false
	return picked == 0


## The temperament whose hour a fight begun here and now is in: the night's wherever the sky is night.
func _hour_of_the_fight() -> String:
	var hour: int = clock.call()
	if world.map != "" and LillomonMaps.night_at(world.map, hour):
		return LillomonElements.of_hour(LillomonElements.HOURS.trasnochador)
	return LillomonElements.of_hour(hour)


## Settles a fight that left nobody standing: the saved game is already healed where the team last
## rested, and [method _wake] takes the player there.
func _fall() -> void:
	if save.worn_out() and _stays:
		save.heal()
	elif save.worn_out():
		_waking = true
		save.wake()


## After a fight with nobody left standing: the player wakes, healed, where the team last rested.
func _wake() -> void:
	_fall()
	if not _waking:
		return
	await _travel(save.map, save.at, "up")
	_waking = false
	if save.map == HOME[0]:
		await _say("madre", _face(LillomonMaps.npc(HOME[0], "madre")), "madre")
		if not save.flags.get(WAY_TOLD, false):
			save.flags[WAY_TOLD] = true
			await _say("madre", _face(LillomonMaps.npc(HOME[0], "madre")), "mum_way")
			_keep()
	else:
		await _tell(texts.t(_wake_says if _wake_says != "" else "woke_at_vet"))
	_wake_says = ""


## What the team `foes` pays when beaten: by the level of its strongest, and the share it `pays`.
static func prize_of(foes: Array) -> int:
	var top := 0
	for foe: LillomonMonster in foes:
		top = maxi(top, foe.level)
	return PRIZE_PER_LEVEL * top if foes.is_empty() else int(PRIZE_PER_LEVEL * top * foes[0].pays)


## What a trial's fights are fought with in place of the player's own: `party`, `bag` and `turns`
## (LillomonBattle.turn_limit). Empty for every other fight.
var _lent := {}


## Plays a fight against `against`, one creature or a team, brought by the person whose figure is
## `trainer` ("" for a wild one). Returns true when won.
## `rare`: the wild creature is the map's rare one, which a dummy does not win over.
## `settle` (won) gives what the fight leaves, before a word is said of it: what is saved while the
## fight lasts is the game from before it, and from its end on the one with everything given. A team
## it leaves with nobody standing is sent to wake.
func _fight(against: Variant, wild: bool, opening: String, leader := false, trainer := "", champion := false, rare := false,
		settle := Callable()) -> bool:
	_hold()
	var foes: Array = against if against is Array else [against]
	var foe: LillomonMonster = foes[0]
	goal.visible = false
	world.locked = true
	pad.release()
	var hurried := battle_view._hurried()
	if not hurried:
		LillomonSound.play("encounter")
		LillomonSound.music(fight_tune(wild, leader or champion, wild and LillomonBestiary.legendary(foes[0].species)))
		if wild:
			await world.surprise()
		await transition.into_fight()
	pad.visible = false
	battle_view.scene = fight_scene(world.map, leader, _hall)
	battle_view.night = _night_brought or (LillomonMaps.MAPS.has(world.map) and LillomonMaps.MAPS[world.map].get("sky", "") == "night")
	team_button.visible = false
	battle_view.known = save.seen.duplicate()
	battle_view.told = save.flags
	battle_view.trainer = trainer
	for met in foes:
		save.meet(met.species)
	var battle := LillomonBattle.new(_lent.get("party", save.party), foes, wild, 0, _lent.get("bag", save.bag))
	battle.teaches = _lent.is_empty()
	battle.mask = _lent.is_empty() and save.flags.get(MASK, false)
	battle.turn_limit = int(_lent.get("turns", 0))
	battle.in_hour = _hour_of_the_fight()
	battle.rare = rare
	if wild:
		battle.fed = save.fed(foes[0].species)
		if save.flags.get("has_dardo", false) and int(save.flags.get(DART_DAY, -1)) < _day() and not LillomonBestiary.SPECIES[foes[0].species].get("legend", false):
			battle.dart = DART_PULL
	if champion:
		battle.set_up("hard", true)
	else:
		battle.set_up(save.difficulty, leader, save.stamps.size())
	if _lent.get("rush", false):
		battle.start_rush()
	battle_view.start(battle, opening % battle.foe.name() if "%s" in opening else opening, 0.0 if hurried else LillomonTransition.OPEN_SECONDS * 0.5)
	if not hurried:
		transition.open()
		_play_the_win(battle)
	var result: Array = await battle_view.finished
	pad.visible = true
	team_button.visible = true
	world.locked = false
	var is_new := battle.caught != null and not save.caught.has(battle.caught.species)
	var better := battle.caught != null and (is_new or outgrows(battle.caught, save.party))
	var joined := battle.caught != null and save.keep(battle.caught)
	if battle.caught != null:
		save.captures += 1
	if battle.refused:
		save.feed(foes[0].species)
	if battle.lucky_spent:
		save.flags[DART_DAY] = _day()
	var cadged := save.take_coins(battle.coins, _day(), COINS_A_DAY) if result[0] and _lent.is_empty() else 0
	if is_new:
		save.give({LillomonItems.BOCATA: 1})
	if wild:
		_calm = LillomonMaps.CALM_STEPS
	save.note_owned()
	_note_place()
	if settle.is_valid():
		settle.call(result[0])
	_fall()
	save.release()
	save.store()
	_show_goal()
	if not hurried:
		transition.fade = 1.0
		LillomonSound.music(TUNES.get(world.map, "campo"))
		transition.lighten()
	if cadged > 0:
		await _tell(texts.t("cadged") % cadged)
	if battle.caught != null:
		await _tell(texts.t("joined" if joined else "boxed") % battle.caught.name())
		if is_new:
			await _tell(texts.t("new_species") % battle.caught.name())
		if save.rival_waits() and save.captures == LillomonSave.CAPTURES_FOR_RIVAL:
			await _tell(texts.t("goal_rival") + ".")
		# One a dummy brought is for the collection, at level 1: it is not worth a question.
		if not joined and better and not battle.collected:
			await _offer_swap(battle.caught)
	elif wild and result[0] and rng.randi() % BASKET_ONE_IN == 0:
		save.give({LillomonItems.PIPAS: 1})
		_keep()
		await _tell(texts.t("found_treat"))
	return result[0]


## True when `newcomer` stands above the lowest of `team`.
static func outgrows(newcomer: LillomonMonster, team: Array) -> bool:
	return team.any(func(m: LillomonMonster) -> bool: return newcomer.level > m.level)


## The team was full and `newcomer` went to the box: asks whether to swap it in, and opens the box
## with it picked up. The fight is over and saved by now; the box is saved as it closes.
func _offer_swap(newcomer: LillomonMonster) -> void:
	world.locked = true
	pad.release()
	var asked := texts.t("swap_ask") % newcomer.name()
	if newcomer.fainted():
		asked += " " + texts.t("swap_worn")
	dialog.ask("", "", [asked], [texts.t("yes"), texts.t("not_now")], 1)
	var picked: int = await dialog.answered
	if picked == 0:
		_cover_world()
		screens.show_newcomer(save, save.box.find(newcomer))
		await screens.team_closed
		screens.close()
		_uncover_world()
		_keep()
	world.locked = false


## A creature of `species` at `level` with a temperament of its own.
func _wild(species: String, level: int) -> LillomonMonster:
	var m := LillomonMonster.new(species, level)
	m.temperament = LillomonElements.TEMPERAMENTS.keys()[rng.randi() % 3]
	return m


## The picture behind a fight on `map`.
static func fight_scene(map: String, leader: bool, hall := LEADER_SCENE) -> String:
	return hall if leader else SCENES.get(map, "campo")


## The picture behind the fight with `who`, met on `map`, when it is staged as a leader's: their own
## `scene`, the map's for one of a leader's grade, else the leaders' hall.
static func hall_of(who: Dictionary, map: String) -> String:
	return who.get("scene", SCENES.get(map, LEADER_SCENE) if who.get("grade", false) else LEADER_SCENE)


## The tune of a fight: a wild one's, a trainer's, or the leader's when it is composed.
static func fight_tune(wild: bool, leader: bool, legend := false) -> String:
	if legend:
		return LillomonSound.first_tune(LEADER_TUNES)
	if wild:
		return "combate"
	return LillomonSound.first_tune(LEADER_TUNES) if leader else "rival"


## Waits for `battle` to be won and plays the win tune, when there is one, until the map's returns.
func _play_the_win(battle: LillomonBattle) -> void:
	var tune := LillomonSound.first_tune(WIN_TUNES)
	if tune == "":
		return
	while battle_view.visible and not battle.over():
		await get_tree().process_frame
	if battle_view.visible and battle.won() and not battle.wild:
		LillomonSound.music(tune)
