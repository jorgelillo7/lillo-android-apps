extends SceneTree
## Plays the demo's route under the real rules, without the map: the first fight, wild fights and
## captures, the rival's rematch, the two trainers, the apprentices and the leader. A bot that
## always uses its hardest hit, heals at the vet when anybody is down and trains three more wild
## fights each time it loses. Prints fights, money and levels at each gate.
##
##   scripts/godot.sh --headless --path engine/lillomon --script tools/playthrough.gd [-- easy|normal|hard …]

const RUNS := 40
const Game := preload("res://main.gd")
const GRASS := ["humedal", "canada"]

var rng := RandomNumberGenerator.new()


func _init() -> void:
	for difficulty in (OS.get_cmdline_user_args() if not OS.get_cmdline_user_args().is_empty() else ["easy", "normal", "hard"]):
		for starter: String in LillomonDex.STARTERS:
			var totals := {}
			var lost_to := {}
			for run in RUNS:
				rng.seed = hash([difficulty, starter, run])
				var gates := _play(starter, difficulty)
				for who: String in gates.leader.to:
					lost_to[who] = int(lost_to.get(who, 0)) + int(gates.leader.to[who])
				for gate: String in gates:
					var sum: Dictionary = totals.get(gate, {"wild": 0, "lost": 0, "money": 0, "lead": 0, "rest": 0.0, "team": 0})
					for key: String in sum:
						sum[key] += gates[gate][key]
					totals[gate] = sum
			print("== %s, %s (mean of %d games)" % [starter, difficulty, RUNS])
			for gate: String in totals:
				var sum: Dictionary = totals[gate]
				print("   %-12s wild fights %5.1f  lost %4.1f  coins %5.1f  team of %.1f  lead lv %4.1f  others lv %4.1f" % [gate,
					float(sum.wild) / RUNS, float(sum.lost) / RUNS, float(sum.money) / RUNS, float(sum.team) / RUNS,
					float(sum.lead) / RUNS, sum.rest / RUNS])
			var where := ""
			for who: String in lost_to:
				where += "  %s %.1f" % [who, float(lost_to[who]) / RUNS]
			print("   lost to:" + where)
	quit()


func _play(starter: String, difficulty: String) -> Dictionary:
	var save := LillomonSave.new()
	save.difficulty = difficulty
	save.party = [LillomonMonster.new(starter, 5)]
	var state := {"wild": 0, "lost": 0, "to": {}}
	var gates := {}
	_fight(save, [_foe(LillomonDex.rival_of(starter), 5 - LillomonBattle.RIVAL_HANDICAP)], false, false)
	save.heal()
	save.give(LillomonItems.FIRST_BAG)
	save.money += Game.POCKET_MONEY
	save.party.append(LillomonMonster.new("parlotin", Game.MASCOT_LEVEL))
	while save.captures < LillomonSave.CAPTURES_FOR_RIVAL and state.wild < 400:
		_wild(save, state, true)
	gates["captures"] = _mark(save, state)
	_gate(save, state, func() -> Array:
		var now := maxi(3, save.best_level() - 1)
		return [_foe(Game.RIVAL_SECOND, maxi(2, now - 1)), _foe(LillomonDex.grown(LillomonDex.rival_of(starter), now), now)], false, "rematch")
	gates["rematch"] = _mark(save, state)
	for id in ["entrenador_1", "entrenadora_2", "aprendiz_1", "aprendiza_2"]:
		_gate(save, state, func() -> Array: return _team(id, save, false), false, id)
	gates["apprentices"] = _mark(save, state)
	_gate(save, state, func() -> Array: return _team("hilaria", save, true), true, "hilaria")
	gates["leader"] = _mark(save, state)
	gates["leader"]["to"] = state.to
	return gates


func _mark(save: LillomonSave, state: Dictionary) -> Dictionary:
	var rest := 0.0
	for i in range(1, save.party.size()):
		rest += save.party[i].level
	return {"wild": state.wild, "lost": state.lost, "money": save.money, "lead": save.party[0].level,
		"rest": rest / maxf(1.0, save.party.size() - 1.0), "team": save.party.size()}


func _team(id: String, save: LillomonSave, leader: bool) -> Array:
	var team: Array = []
	for map: String in LillomonMaps.MAPS:
		for person: Dictionary in LillomonMaps.MAPS[map].get("npcs", []):
			if person.id == id:
				team = person.team
	if leader:
		team = LillomonMaps.leader_team(team, save.stamps.size(), LillomonBattle.DIFFICULTY[save.difficulty].leader)
	return team.map(func(member: Array) -> LillomonMonster: return _foe(member[0], member[1]))


## Fights the team `foes` builds until it is beaten, with the vet and three wild fights after each loss.
func _gate(save: LillomonSave, state: Dictionary, foes: Callable, leader: bool, who: String) -> void:
	for attempt in 60:
		_rest(save)
		var team: Array = foes.call()
		if _fight(save, team, false, leader):
			var prize := 0
			for foe: LillomonMonster in team:
				prize = maxi(prize, Game.PRIZE_PER_LEVEL * foe.level)
			save.money += prize
			return
		state.lost += 1
		state.to[who] = int(state.to.get(who, 0)) + 1
		save.heal()
		for i in 3:
			_wild(save, state, false)


func _wild(save: LillomonSave, state: Dictionary, catching: bool) -> void:
	_rest(save)
	var map: String = GRASS[rng.randi() % GRASS.size()]
	var around: Array = LillomonMaps.pool(map, 12)
	var levels: Array = LillomonMaps.MAPS[map].levels
	var level := clampi(rng.randi_range(levels[0], levels[1]), 2, maxi(2, save.best_level() - 1))
	state.wild += 1
	_fight(save, [_foe(around[rng.randi() % around.size()], level)], true, false, catching)


func _rest(save: LillomonSave) -> void:
	if save.party.any(func(m: LillomonMonster) -> bool: return m.hp < m.max_hp() / 2):
		save.pay(Game.VET_FEE)
		save.heal()
	if save.money >= 60 and int(save.bag.get(LillomonItems.PIPAS, 0)) < 2:
		save.buy(LillomonItems.PIPAS)


func _foe(species: String, level: int) -> LillomonMonster:
	var m := LillomonMonster.new(species, level)
	m.temperament = LillomonElements.TEMPERAMENTS.keys()[rng.randi() % LillomonElements.TEMPERAMENTS.size()]
	return m


func _fight(save: LillomonSave, foes: Array, wild: bool, leader: bool, catching := false) -> bool:
	var battle := LillomonBattle.new(save.party, foes, wild, rng.randi(), save.bag)
	battle.set_up(save.difficulty, leader, save.stamps.size())
	for turn in 400:
		if battle.over():
			break
		if battle.yielded != null:
			var treat := catching and save.party.size() < LillomonSave.PARTY_MAX and int(save.bag.get(LillomonItems.PIPAS, 0)) > 0
			battle.turn(LillomonBattle.ITEM + LillomonItems.PIPAS if treat else LillomonBattle.LEAVE)
		elif battle.must_switch:
			battle.turn(LillomonBattle.SWITCH + str(save.party.find(LillomonBattle._first_up(save.party))))
		else:
			for e: Dictionary in battle.turn(LillomonBattle.best_choice(battle.mine, battle.foe)):
				if e.type == "next" and e.has("fallen"):
					for share: Array in battle.rewards(e.fallen):
						share[0].gain(share[1])
					battle.paid.append(e.fallen)
	var won := battle.won()
	if won:
		for share: Array in battle.rewards():
			share[0].gain(share[1])
	if battle.caught != null:
		save.captures += 1
		save.keep(battle.caught)
	elif wild and won and rng.randi() % Game.BASKET_ONE_IN == 0:
		save.give({LillomonItems.PIPAS: 1})
	battle.finish()
	if save.worn_out():
		save.heal()
	return won
