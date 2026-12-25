class_name LillomonField
extends RefCounted
## What the party's techniques do on the map: opening an obstacle with a technique of the element
## it yields to, for the breath that technique costs, and getting that breath back on the way.

## Steps that give each creature one of breath back.
const STEPS_A_BREATH := 4
## The flag that counts steps towards the next breath.
const STEPS := "steps"


## Who can open `obstacle` (as LillomonMaps lists it): one {who, technique, rank, cost, able} for
## each creature of `party` still standing that has learnt a technique of one of its elements,
## chosen for fights or not, and has the strength the obstacle asks: the cheapest such technique,
## the first learnt among equals. `able` is false when it is short of the breath.
static func openers(party: Array, obstacle: Dictionary) -> Array:
	var found: Array = []
	var needed := int(obstacle.get("rank", 0))
	for who: LillomonMonster in party:
		if who.fainted() or who.rank() < needed:
			continue
		var cheapest := {}
		for t: String in who.learnt():
			if fits(obstacle, t):
				var cost := LillomonTechniques.cost(t, needed)
				if cheapest.is_empty() or cost < int(cheapest.cost):
					cheapest = {"who": who, "technique": t, "rank": needed, "cost": cost, "able": who.aliento >= cost}
		if not cheapest.is_empty():
			found.append(cheapest)
	return found


## True when technique `t` opens `obstacle`: one of those it names, or any of its elements when it
## names none.
static func fits(obstacle: Dictionary, t: String) -> bool:
	if obstacle.has("techniques"):
		return obstacle.techniques.has(t)
	return obstacle.get("elements", []).has(LillomonTechniques.element(t))


## True when a creature of `party` has a technique of the obstacle's elements but not yet the
## strength it asks.
static func lacks_strength(party: Array, obstacle: Dictionary) -> bool:
	return party.any(func(who: LillomonMonster) -> bool:
		return not who.fainted() and who.rank() < int(obstacle.get("rank", 0)) \
			and who.learnt().any(func(t: String) -> bool: return fits(obstacle, t)))


## The creature of `option` (one of `openers`) pays its breath and `obstacle` is open for good in
## `save`. False, and nothing changes, when it cannot pay.
static func open(save: LillomonSave, obstacle: Dictionary, option: Dictionary) -> bool:
	var who: LillomonMonster = option.who
	if who.fainted() or who.aliento < int(option.cost):
		return false
	who.aliento -= int(option.cost)
	save.flags[LillomonMaps.OPENED + str(obstacle.id)] = true
	return true


## The player goes from `from` to `to`. Reaching the far side of a closed room keeps it crossed;
## leaving one not yet crossed puts its obstacles back. True when they went back.
static func left(save: LillomonSave, from: String, to: String) -> bool:
	if not LillomonMaps.MAPS.has(from) or not LillomonMaps.closed(from) or save.flags.get(LillomonMaps.CROSSED + from, false):
		return false
	if to == str(LillomonMaps.MAPS[from].get("crossed", "")):
		save.flags[LillomonMaps.CROSSED + from] = true
		return false
	var back := false
	for obstacle: Dictionary in LillomonMaps.obstacles(from):
		back = save.flags.erase(LillomonMaps.OPENED + str(obstacle.id)) or back
	return back


## One step on `map` (any place when not given): every STEPS_A_BREATH of them each creature standing
## gets one of breath back, but not in a closed room.
static func walked(save: LillomonSave, map := "") -> void:
	if map != "" and LillomonMaps.closed(map):
		return
	var steps := int(save.flags.get(STEPS, 0)) + 1
	if steps >= STEPS_A_BREATH:
		steps = 0
		for who: LillomonMonster in save.party:
			if not who.fainted():
				who.aliento = mini(who.max_aliento(), who.aliento + 1)
	save.flags[STEPS] = steps


## A while on a bench: every creature standing has its breath back. False when none needed it.
static func sat(save: LillomonSave) -> bool:
	var rested := false
	for who: LillomonMonster in save.party:
		if not who.fainted() and who.aliento < who.max_aliento():
			who.aliento = who.max_aliento()
			rested = true
	return rested
