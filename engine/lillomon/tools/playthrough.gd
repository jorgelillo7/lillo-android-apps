extends SceneTree
## Plays the demo's route under the real rules, without the map: the first fight, wild fights and
## captures, the rival's rematch, the trainers, the apprentices and the leader. Two bots play it:
## "naive" always uses its hardest hit; "thinker" changes creature on a bad matchup, spends only the
## strength a knock-out needs, works on the figures while fresh and eats when hurt; "rester" is a
## thinker that rests before every hit, to check that resting is never the whole answer. Both heal at the vet when anybody is down and train three more wild fights
## each time they lose. Prints fights, money and levels at each gate: the gap between the two bots
## is what thinking is worth.
##
##   scripts/godot.sh --headless --path engine/lillomon --script tools/playthrough.gd [-- easy|normal|hard|naive|thinker …]

const RUNS := 40
const Game := preload("res://main.gd")
const GRASS := ["humedal", "canada"]
const TRAINERS := ["pescador", "patinadora", "viajero", "entrenador_1", "entrenadora_2", "aprendiz_1", "aprendiza_2"]

const POLICIES := ["naive", "thinker", "rester"]
## For `duel`: who joins the starter, and the level and size of the team that meets each trainer.
const SAMPLE := ["parlotin", "liebarro", "ciguin"]
const MEETS := {"pescador": [5, 2], "patinadora": [6, 3], "viajero": [7, 3], "entrenador_1": [8, 4], "entrenadora_2": [9, 4],
	"aprendiz_1": [9, 4], "aprendiza_2": [10, 4], "hilaria": [10, 4]}

var rng := RandomNumberGenerator.new()
var policy := "naive"
var turns := 0
var fights := 0


func _init() -> void:
	var args := Array(OS.get_cmdline_user_args())
	if args.has("duel"):
		_duels()
		quit()
		return
	var policies: Array = args.filter(func(a: String) -> bool: return POLICIES.has(a))
	var difficulties: Array = args.filter(func(a: String) -> bool: return not POLICIES.has(a))
	for difficulty: String in (difficulties if not difficulties.is_empty() else ["easy", "normal", "hard"]):
		for starter: String in LillomonDex.STARTERS:
			for bot: String in (policies if not policies.is_empty() else POLICIES):
				policy = bot
				turns = 0
				fights = 0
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
				print("== %s, %s, %s (mean of %d games, %.1f turns a fight)" % [starter, difficulty, bot, RUNS, float(turns) / maxi(1, fights)])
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


## The share of fights each bot wins against each trainer with the same team at the same levels,
## whole and fed before each: what the choices in a fight are worth, apart from training.
func _duels() -> void:
	for difficulty: String in ["normal", "hard"]:
		print("== duels, %s: fights won of 100, by bot" % difficulty)
		for id: String in TRAINERS + ["hilaria"]:
			var line := "   %-14s" % id
			for bot: String in POLICIES:
				policy = bot
				var won := 0
				for run in 300:
					rng.seed = hash([id, run])
					var save := LillomonSave.new()
					save.difficulty = difficulty
					var starter: String = LillomonDex.STARTERS[run % LillomonDex.STARTERS.size()]
					save.party = [LillomonMonster.new(starter, MEETS[id][0])]
					for i in int(MEETS[id][1]) - 1:
						save.party.append(LillomonMonster.new(SAMPLE[i], int(MEETS[id][0]) - 1))
					save.give({LillomonItems.BOCATA: 1})
					if _fight(save, _team(id, save, id == "hilaria"), false, id == "hilaria"):
						won += 1
				line += "  %s %3d" % [bot, roundi(won / 3.0)]
			print(line)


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
	while save.captures < 1 and state.wild < 400:
		_wild(save, state, true)
	_gate(save, state, func() -> Array: return _team(TRAINERS[0], save, false), false, TRAINERS[0])
	while save.captures < LillomonSave.CAPTURES_FOR_RIVAL and state.wild < 400:
		_wild(save, state, true)
	gates["captures"] = _mark(save, state)
	_gate(save, state, func() -> Array:
		var now := maxi(3, save.best_level() - 1)
		return [_foe(Game.RIVAL_SECOND, maxi(2, now - 1)), _foe(LillomonDex.grown(LillomonDex.rival_of(starter), now), now)], false, "rematch")
	gates["rematch"] = _mark(save, state)
	for id: String in TRAINERS.slice(1):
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
	fights += 1
	for turn in 400:
		if battle.over():
			break
		turns += 1
		if battle.yielded != null:
			var treat := catching and save.party.size() < LillomonSave.PARTY_MAX and int(save.bag.get(LillomonItems.PIPAS, 0)) > 0
			battle.turn(LillomonBattle.ITEM + LillomonItems.PIPAS if treat else LillomonBattle.LEAVE)
		elif battle.must_switch:
			battle.turn(LillomonBattle.SWITCH + str(save.party.find(_next_up(battle, save))))
		else:
			for e: Dictionary in battle.turn(_choice(battle, save)):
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


func _next_up(battle: LillomonBattle, save: LillomonSave) -> LillomonMonster:
	if policy == "naive":
		return LillomonBattle._first_up(save.party)
	return _answer(battle, save, null)


## The standing creature of the party that stands best before the foe, leaving out `but`: the one
## it endangers least, then the one that hurts it most.
func _answer(battle: LillomonBattle, save: LillomonSave, but: LillomonMonster) -> LillomonMonster:
	var best: LillomonMonster = null
	var most := -9999.0
	for m: LillomonMonster in save.party:
		if m == but or m.fainted():
			continue
		var hit := LillomonBattle.best_choice(m, battle.foe)
		var hurts := 0.0 if hit == LillomonTechniques.REST else float(LillomonBattle.damage(m, battle.foe, hit, 1.0, LillomonBattle.best_rank(m, hit))) / battle.foe.max_hp()
		var score := hurts - LillomonBattle._danger(battle.foe, m) + float(m.hp) / m.max_hp()
		if score > most:
			most = score
			best = m
	return best


func _choice(battle: LillomonBattle, save: LillomonSave) -> String:
	var mine := battle.mine
	var foe := battle.foe
	if policy == "naive":
		return LillomonBattle.best_choice(mine, foe)
	var theirs := LillomonBattle.best_choice(foe, mine)
	var coming := 0 if theirs == LillomonTechniques.REST else LillomonBattle.damage(foe, mine, theirs, 1.0, LillomonBattle.best_rank(foe, theirs))
	# The cheapest strength that finishes the foe, when one does.
	for t: String in mine.techniques():
		if not LillomonTechniques.hits(t) or LillomonTechniques.accuracy(t) < 100:
			continue
		for r in LillomonBattle.best_rank(mine, t) + 1:
			if LillomonBattle.damage(mine, foe, t, 0.85, r) >= foe.hp:
				return LillomonBattle.at(t, r)
	if policy == "rester" and not mine.primed:
		return LillomonTechniques.REST
	if LillomonBattle._danger(foe, mine) > 0 and mine.stages.is_empty():
		var other := _answer(battle, save, mine)
		if other != null and LillomonBattle._danger(foe, other) <= 0 and other.hp > other.max_hp() / 2:
			return LillomonBattle.SWITCH + str(save.party.find(other))
	if mine.hp <= mine.max_hp() * 0.35 and coming < mine.hp + mine.max_hp() / 2 and int(save.bag.get(LillomonItems.BOCATA, 0)) > 0:
		return LillomonBattle.ITEM + LillomonItems.BOCATA
	if mine.hp > mine.max_hp() * 0.6 and coming * 3 < mine.hp:
		for t: String in mine.techniques():
			var family: Dictionary = LillomonTechniques.FAMILIES[t]
			if LillomonTechniques.hits(t) or not family.has("stat") or not LillomonBattle.can_use(mine, t):
				continue
			var on_self: bool = family.get("on", "foe") == "self"
			var now := int((mine if on_self else foe).stages.get(family.stat, 0))
			if (on_self and now < 1) or (not on_self and now > -1):
				return t
	var hit := LillomonBattle.best_choice(mine, foe)
	if hit == LillomonTechniques.REST:
		return hit
	# The strength that takes the fewest turns to finish the foe, and the cheapest of those.
	var top := LillomonBattle.best_rank(mine, hit)
	var pick := top
	var needed := ceili(float(foe.hp) / maxi(1, LillomonBattle.damage(mine, foe, hit, 0.9, top)))
	for r in range(top - 1, -1, -1):
		if ceili(float(foe.hp) / maxi(1, LillomonBattle.damage(mine, foe, hit, 0.9, r))) <= needed:
			pick = r
	return LillomonBattle.at(hit, pick)
