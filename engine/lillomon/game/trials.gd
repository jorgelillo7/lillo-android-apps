## The trials on the board of the Single Counter: fights already won, fought again under one
## condition for a fixed prize that is given once. A trial is fought with copies of the player's
## creatures, rested, and with a bag of its own: won or lost, the team, the bag and the coins are
## as they were, nothing is learnt in it, and the only thing it ever leaves is its prize.
class_name LillomonTrials
extends RefCounted

## What a trial asks, one key each: `bag` false shuts the bag, `team` is the most creatures that
## come, `first` lets in only creatures that can still grow and have never grown, `without` is the
## element that stays at home, `turns` the turns the fight may last. `foes` are the people fought,
## one after another with no rest between (more than one: the gang, as they come back, each with
## the last `each` of their six, `under` levels under the best that comes, and no other condition); `coins` and `items` the prize.
const TRIALS := [
	{"id": "hilaria", "foes": ["hilaria"], "rule": {"bag": false}, "coins": 120},
	{"id": "sole", "foes": ["sole"], "rule": {"team": 2}, "coins": 150},
	{"id": "maximo", "foes": ["maximo"], "rule": {"first": true}, "coins": 180},
	{"id": "amparo", "foes": ["amparo"], "rule": {"without": "roca"}, "coins": 200},
	{"id": "fulgencio", "foes": ["fulgencio"], "rule": {"turns": 18}, "coins": 220},
	{"id": "casimiro", "foes": ["casimiro"], "rule": {"team": 2}, "coins": 260, "items": {"tortilla": 1}},
	{"id": "candela", "foes": ["candela"], "rule": {"turns": 18}, "coins": 280},
	{"id": "reme", "foes": ["reme"], "rule": {"turns": 30}, "coins": 320, "items": {"tortilla": 1}},
	{"id": "primo_ruben", "foes": ["primo_ruben"], "rule": {"team": 2}, "coins": 360},
	{"id": "presidente", "foes": ["presidente"], "rule": {"team": 3}, "coins": 420, "items": {"tortilla": 2}},
	{"id": "luisin_etapa", "foes": ["luisin_etapa"], "rule": {"team": 4}, "coins": 500, "items": {"chocolate": 1}},
	{"id": "pandilla", "name": "trial_gang", "foes": ["gabriel", "adela", "bruno", "emma", "amaya", "ruben", "arturo"], "rule": {}, "each": 1, "under": 4, "coins": 800, "items": {"tortilla": 3}},
]
## The flag a trial won leaves, before its id.
const WON := "trial_"
## How far under the best of the creatures that come the strongest foe stands.
const UNDER := 1


## True once the counter has opened.
static func open(save: LillomonSave) -> bool:
	return save.won_league()


static func trial(id: String) -> Dictionary:
	for t: Dictionary in TRIALS:
		if t.id == id:
			return t
	return {}


static func won(save: LillomonSave, id: String) -> bool:
	return bool(save.flags.get(WON + id, false))


## The ids of the trials won, in the board's order.
static func diplomas(save: LillomonSave) -> Array:
	var ids: Array = []
	for t: Dictionary in TRIALS:
		if won(save, t.id):
			ids.append(t.id)
	return ids


## True when `m` may come to a trial with `rule`.
static func allowed(m: LillomonMonster, rule: Dictionary) -> bool:
	if rule.has("without") and m.elements().has(str(rule.without)):
		return false
	if rule.get("first", false):
		return LillomonBestiary.base_of(m.species) == m.species and not LillomonBestiary.nexts(m.species).is_empty() \
			and not LillomonBestiary.legendary(m.species)
	return true


## The creatures of `party` that come to a trial with `rule`, in the team's order.
static func comers(party: Array, rule: Dictionary) -> Array:
	var coming: Array = party.filter(func(m: LillomonMonster) -> bool: return allowed(m, rule))
	return coming.slice(0, int(rule.team)) if rule.has("team") else coming


## Rested copies of the creatures that come: what happens to them happens to nobody.
static func team(party: Array, rule: Dictionary) -> Array:
	return comers(party, rule).map(func(m: LillomonMonster) -> LillomonMonster:
		var copy := LillomonMonster.from_dict(m.to_dict())
		copy.restore()
		return copy)


## The bag a trial is fought with: a copy of what can be used in a fight with a trainer, or nothing.
static func bag(carried: Dictionary, rule: Dictionary) -> Dictionary:
	var lent := {}
	if rule.get("bag", true):
		for item: String in carried:
			if not LillomonItems.for_wild(item) and not LillomonItems.for_the_road(item):
				lent[item] = int(carried[item])
	return lent


## The teams of trial `t` for creatures whose best stands at `best`, one per person fought: each
## [[species, level, plan]], moved as a rematch moves them and never under what is written.
static func teams(t: Dictionary, best: int) -> Array:
	var out: Array = []
	for id: String in t.foes:
		if t.foes.size() > 1:
			out.append(LillomonGang.team(id, best, out.size() % 2 == 1, int(t.each), int(t.under)))
			continue
		var who := person(id)
		var written: Array = who.team
		var moved: Array = LillomonMaps.rematch_team(written, best, UNDER)
		var team: Array = []
		for i in moved.size():
			team.append([moved[i][0], moved[i][1], written[i][2] if written[i].size() > 2 else []])
		out.append(team)
	return out


## The person `id`, wherever they stand.
static func person(id: String) -> Dictionary:
	var map := home(id)
	return LillomonMaps.npc(map, id) if map != "" else {}


## The map person `id` stands on, "" for nobody.
static func home(id: String) -> String:
	for map: String in LillomonMaps.MAPS:
		if not LillomonMaps.npc(map, id).is_empty():
			return map
	return ""


## Gives the prize of trial `t` the first time it is won. Returns true when it was given.
static func pay(save: LillomonSave, t: Dictionary) -> bool:
	if won(save, t.id):
		return false
	save.flags[WON + str(t.id)] = true
	save.money += int(t.get("coins", 0))
	save.give(t.get("items", {}))
	return true
