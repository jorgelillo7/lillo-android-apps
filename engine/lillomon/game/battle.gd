## A fight between two creatures, in turns. Each side picks a technique or rests; the faster acts
## first. A technique spends aliento; resting gives half of it back.
class_name LillomonBattle
extends RefCounted

## The share of turns the foe plays its best technique.
const FOE_BEST_SHARE := 0.75
## Levels the rival's first creature stands below the player's.
const RIVAL_HANDICAP := 1

var mine: LillomonMonster
var foe: LillomonMonster
var rng := RandomNumberGenerator.new()
## True for a wild creature: the player may run.
var wild := false


func _init(player: LillomonMonster, enemy: LillomonMonster, is_wild := false, seed_value := 0) -> void:
	mine = player
	foe = enemy
	wild = is_wild
	if seed_value != 0:
		rng.seed = seed_value
	else:
		rng.randomize()


func over() -> bool:
	return mine.fainted() or foe.fainted()


func won() -> bool:
	return foe.fainted() and not mine.fainted()


static func can_use(who: LillomonMonster, technique: String) -> bool:
	return technique == LillomonTechniques.REST or who.aliento >= LillomonTechniques.cost(technique, who.level)


## Damage of `technique` from `attacker` on `target` at `roll` (0.85 to 1): at least 1.
static func damage(attacker: LillomonMonster, target: LillomonMonster, technique: String, roll := 1.0) -> int:
	var power := LillomonTechniques.power(technique, attacker.level)
	var kind := LillomonTechniques.element(technique)
	var raw := power * float(attacker.stat("attack")) / target.stat("defence") * (0.06 + attacker.level * 0.012)
	if kind == attacker.element():
		raw *= 1.2
	raw *= LillomonElements.multiplier(kind, target.element())
	return maxi(1, int(raw * roll))


## The technique `who` can pay for that hurts `target` most; a rest when it can pay for none.
static func best_choice(who: LillomonMonster, target: LillomonMonster) -> String:
	var best := LillomonTechniques.REST
	var most := 0
	for t in who.techniques():
		if can_use(who, t):
			var d := damage(who, target, t)
			if d > most:
				most = d
				best = t
	return best


## What the foe does: its best technique most turns, any it can pay for on the others, so a
## fight is never the same twice.
func foe_choice() -> String:
	var best := best_choice(foe, mine)
	var can: Array = foe.techniques().filter(func(t: String) -> bool: return can_use(foe, t))
	if can.is_empty() or rng.randf() < FOE_BEST_SHARE:
		return best
	return can[rng.randi() % can.size()]


## Plays one turn with the player's `choice`. Returns the events in order, each
## {who ("mine"/"foe"), technique, damage, effect (multiplier), rested, fainted}.
func turn(choice: String) -> Array:
	var events := []
	if over():
		return events
	var other := foe_choice()
	var order := [["mine", choice], ["foe", other]]
	var mine_first := mine.stat("speed") > foe.stat("speed") \
		or (mine.stat("speed") == foe.stat("speed") and rng.randf() < 0.5)
	if not mine_first:
		order.reverse()
	for step in order:
		if over():
			break
		var actor: LillomonMonster = mine if step[0] == "mine" else foe
		var target: LillomonMonster = foe if step[0] == "mine" else mine
		events.append(_act(step[0], actor, target, step[1]))
	return events


func _act(who: String, actor: LillomonMonster, target: LillomonMonster, technique: String) -> Dictionary:
	if technique == LillomonTechniques.REST or not can_use(actor, technique):
		actor.aliento = mini(actor.max_aliento(), actor.aliento + int(ceil(actor.max_aliento() * LillomonTechniques.REST_SHARE)))
		return {"who": who, "technique": LillomonTechniques.REST, "damage": 0, "effect": 1.0, "rested": true, "fainted": false}
	actor.aliento -= LillomonTechniques.cost(technique, actor.level)
	var dealt := damage(actor, target, technique, rng.randf_range(0.85, 1.0))
	target.hp = maxi(0, target.hp - dealt)
	return {"who": who, "technique": technique, "damage": dealt, "rested": false,
		"effect": LillomonElements.multiplier(LillomonTechniques.element(technique), target.element()),
		"fainted": target.fainted()}


## Experience for beating `beaten`.
static func reward(beaten: LillomonMonster) -> int:
	return 8 + beaten.level * 6
