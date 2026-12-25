extends "res://story/ways.gd"
## The board of the Single Counter, in the square of the Casa de los Sellos: the trials
## (LillomonTrials), read and fought from its sign once the counter has opened.

const TRIAL_BOARD := "sign_ventanilla"


## Shows the board until it is closed, and plays each trial picked on it.
func _trial_board() -> void:
	if not LillomonTrials.open(save):
		await _tell(texts.t(TRIAL_BOARD))
		return
	await _tell(texts.t("trial_board"))
	while true:
		_cover_world()
		screens.show_trials(save)
		var picked: String = await screens.trial_picked
		screens.close()
		_uncover_world()
		if picked == "":
			return
		await _trial(LillomonTrials.trial(picked))


## Plays trial `t` with rested copies of the creatures that may come, and gives its prize the first
## time it is won. Whatever happens in it, the player's team, bag and coins stay as they were.
func _trial(t: Dictionary) -> void:
	var team: Array = LillomonTrials.team(save.party, t.rule)
	if team.is_empty():
		return
	var best := 1
	for m: LillomonMonster in team:
		best = maxi(best, m.level)
	_lent = {"party": team, "bag": LillomonTrials.bag(save.bag, t.rule), "turns": int(t.rule.get("turns", 0))}
	var teams: Array = LillomonTrials.teams(t, best)
	var paid := [false]
	var won := true
	for i in teams.size():
		var id: String = t.foes[i]
		var who := LillomonTrials.person(id)
		var foes: Array = teams[i].map(func(member: Array) -> LillomonMonster:
			return with_plan(_wild(member[0], member[1]), member[2]))
		var settle := func(beaten: bool) -> void:
			if beaten and i == teams.size() - 1:
				paid[0] = LillomonTrials.pay(save, t)
		_hall = hall_of(who, LillomonTrials.home(id))
		var turns: Array = who.get("turns", [])
		for n in mini(turns.size(), foes.size()):
			battle_view.callers[foes[n]] = turns[n]
		won = await _fight(foes, false, texts.t("name_" + str(who.get("name", id))) + ": %s", true, who.get("figure", who.actor), false, false, settle)
		battle_view.callers.clear()
		if not won:
			break
	_lent = {}
	if paid[0]:
		LillomonSound.play("stamp")
		await _tell(texts.t("trial_won") % screens.trial_prize(t))
	else:
		await _tell(texts.t("trial_again" if won else "trial_lost"))


## The shelf at home: whoever carries the cup sets it there; then what stands on it is told.
func _shelf() -> void:
	if save.flags.get(LillomonSave.CUP_CARRIED, false):
		save.flags.erase(LillomonSave.CUP_CARRIED)
		world.dress_shelf(shelf_picture(save))
		_keep()
		LillomonSound.play("levelup")
		await _tell(texts.t("sign_copa_set"))
		return
	var shown := shelf_picture(save)
	await _tell(texts.t({"copa_balda": "sign_copa", "partido_balda": "sign_balda_partido", "todo_balda": "sign_balda_todo"}.get(shown, CUP_SHELF)))
