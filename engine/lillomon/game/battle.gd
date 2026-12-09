## A fight in turns between the player's party and one or more foes, one creature a side at a
## time. Each turn the player uses a technique, rests, changes creature, uses an item or throws
## a basket; the foe uses a technique or rests. A change or an item goes before anything; a
## creature that rests goes next and takes less from that turn's hits; then the faster one.
class_name LillomonBattle
extends RefCounted

## The share of turns the foe plays its hardest-hitting technique.
const FOE_BEST_SHARE := 0.75
## Levels the rival's first creature stands below the player's.
const RIVAL_HANDICAP := 2
const CRIT_ONE_IN := 12
const CRIT := 1.5
## How hard a hit lands for its level: flat enough that a fight lasts about four turns at any level.
const DAMAGE_BASE := 0.12
const DAMAGE_PER_LEVEL := 0.008
const SWITCH := "switch:"
const ITEM := "item:"
## The choice that lets a beaten wild creature go.
const LEAVE := "leave"
## How much a beaten creature is drawn to a treat, over its species' own figure, and how much
## more when none of the player's creatures fell in the fight.
const BEATEN_PULL := 1.4
const CLEAN_WIN := 1.25
## The share of a win's experience that a capture gives.
const CAUGHT_SHARE := 0.5

var party: Array = []
var foes: Array = []
var mine: LillomonMonster
var foe: LillomonMonster
## item -> how many; the player's own bag, spent as items are used.
var bag := {}
var rng := RandomNumberGenerator.new()
## True for a wild creature: the player may run or throw a basket.
var wild := false
## The wild creature, once a basket holds it.
var caught: LillomonMonster
## True when the player's creature is down and another must be sent in before the next turn.
var must_switch := false
## The wild creature that has been beaten and waits for a treat or to be let go.
var yielded: LillomonMonster
## False once one of the player's creatures has fallen in this fight.
var clean := true
## The party's creatures that have been out in this fight: they earn the whole reward.
var fought: Array = []
## The share of the reward for a creature that stayed behind.
const BENCH_SHARE := 0.5
var _resting := {"mine": false, "foe": false}


## `player` and `enemy` are each one creature or a list of them.
func _init(player: Variant, enemy: Variant, is_wild := false, seed_value := 0, items := {}) -> void:
	party = player if player is Array else [player]
	foes = enemy if enemy is Array else [enemy]
	mine = _first_up(party)
	fought = [mine]
	foe = _first_up(foes)
	wild = is_wild
	bag = items
	if seed_value != 0:
		rng.seed = seed_value
	else:
		rng.randomize()


static func _first_up(side: Array) -> LillomonMonster:
	for m in side:
		if not m.fainted():
			return m
	return side[0]


static func _all_down(side: Array) -> bool:
	return side.all(func(m: LillomonMonster) -> bool: return m.fainted())


func over() -> bool:
	return caught != null or _all_down(party) or (_all_down(foes) and yielded == null)


func won() -> bool:
	return caught != null or (_all_down(foes) and yielded == null and not _all_down(party))


## Ends what only lasts a fight, on both sides, and gives the party its breath back.
func finish() -> void:
	for m in party + foes:
		m.settle()
	for m in party:
		if not m.fainted():
			m.aliento = m.max_aliento()


## The highest rank of `technique` that `who` has unlocked and can pay for, no higher than
## `cap`; -1 when it can pay for none.
static func best_rank(who: LillomonMonster, technique: String, cap := 2) -> int:
	var top := mini(cap, who.rank()) if LillomonTechniques.hits(technique) else 0
	for r in range(top, -1, -1):
		if who.aliento >= LillomonTechniques.cost(technique, r):
			return r
	return -1


static func can_use(who: LillomonMonster, technique: String) -> bool:
	return technique == LillomonTechniques.REST or best_rank(who, technique) >= 0


## A choice of `technique` at `at_rank`, for `turn`.
static func at(technique: String, at_rank: int) -> String:
	return "%s:%d" % [technique, at_rank]


## Damage of `technique` from `attacker` on `target` at `roll` (0.85 to 1): at least 1, and 0 for
## a technique that does none. `at_rank` -1 is the highest the attacker has unlocked.
static func damage(attacker: LillomonMonster, target: LillomonMonster, technique: String, roll := 1.0, at_rank := -1) -> int:
	var power := LillomonTechniques.power(technique, at_rank if at_rank >= 0 else attacker.rank())
	if power == 0:
		return 0
	var kind := LillomonTechniques.element(technique)
	var raw := power * attacker.fighting("attack") / target.fighting("defence") * (DAMAGE_BASE + attacker.level * DAMAGE_PER_LEVEL)
	if kind == attacker.element():
		raw *= 1.2
	raw *= LillomonElements.multiplier(kind, target.element())
	raw *= LillomonElements.temper(attacker.temperament, target.temperament)
	return maxi(1, int(raw * roll))


## The technique `who` can pay for that hurts `target` most; a rest when it can pay for none.
static func best_choice(who: LillomonMonster, target: LillomonMonster) -> String:
	var best := LillomonTechniques.REST
	var most := 0
	for t in who.techniques():
		var r := best_rank(who, t)
		if r >= 0:
			var d := damage(who, target, t, 1.0, r) * LillomonTechniques.accuracy(t)
			if d > most:
				most = d
				best = t
	return best


## What the foe does: its hardest hit most turns, any technique it can pay for on the others,
## so a fight is never the same twice.
func foe_choice() -> String:
	var best := best_choice(foe, mine)
	var can: Array = foe.techniques().filter(func(t: String) -> bool: return can_use(foe, t))
	if can.is_empty() or rng.randf() < FOE_BEST_SHARE:
		return best
	return can[rng.randi() % can.size()]


## The chance (0 to 1) that a beaten `target` takes `treat` and joins: by its species, by the treat,
## and better after a `clean_win`, with none of the player's creatures fallen.
static func catch_chance(target: LillomonMonster, treat := LillomonItems.PIPAS, clean_win := false) -> float:
	var odds: float = target.data().catch * BEATEN_PULL * LillomonItems.TREATS[treat]
	if clean_win:
		odds *= CLEAN_WIN
	return clampf(odds, 0.05, 0.95)


## How `treat` would fare, for the player: "hard", "fair" or "easy".
static func catch_ease(target: LillomonMonster, treat := LillomonItems.PIPAS, clean_win := false) -> String:
	var odds := catch_chance(target, treat, clean_win)
	return "hard" if odds < 0.45 else ("fair" if odds < 0.7 else "easy")


## The treats the player carries, in the bag's order.
func treats() -> Array:
	return LillomonItems.ORDER.filter(func(item: String) -> bool:
		return LillomonItems.is_treat(item) and int(bag.get(item, 0)) > 0)


## Plays one turn. `choice` is a technique (its highest rank that can be paid for, or one from
## `at`), LillomonTechniques.REST, SWITCH + a party index, or ITEM + an item's id. Returns what happened, in order: dictionaries with a `type` of
## "technique" {who, technique, rank, damage, left, effect, crit, missed, fainted}, "rest" {who},
## "blocked" {who, state}, "state" {who, state}, "stage" {who, stat, by}, "maxed" {who, stat, by} (a stat
## that could go no further), "tick" {who, state,
## damage, left, fainted}, "recovered" {who, state}, "switch" {who, to}, "item" {item}, "capture"
## {caught, item}, "yielded" {} (a beaten wild creature waits: the next choice is ITEM + a treat or LEAVE),
## "left" {}, "next" {who: "foe"}. `who` is "mine" or "foe": for a state, a stage or a tick, the
## side it happens to.
func turn(choice: String) -> Array:
	var events := []
	if over():
		return events
	if yielded != null:
		if choice == LEAVE:
			yielded = null
			events.append({"type": "left"})
		elif choice.begins_with(ITEM):
			_offer(choice.trim_prefix(ITEM), events)
		return events
	if must_switch:
		if choice.begins_with(SWITCH):
			_switch(int(choice.trim_prefix(SWITCH)), events)
		return events
	var other := foe_choice()
	_resting = {"mine": choice == LillomonTechniques.REST, "foe": other == LillomonTechniques.REST}
	if choice.begins_with(SWITCH):
		if _switch(int(choice.trim_prefix(SWITCH)), events):
			_act("foe", foe, mine, other, events)
	elif choice.begins_with(ITEM):
		if _use(choice.trim_prefix(ITEM), events) and not over():
			_act("foe", foe, mine, other, events)
	else:
		var order := [["mine", choice], ["foe", other]]
		var mine_first := mine.fighting("speed") > foe.fighting("speed") \
			or (mine.fighting("speed") == foe.fighting("speed") and rng.randf() < 0.5)
		if _resting.mine != _resting.foe:
			mine_first = _resting.mine
		if not mine_first:
			order.reverse()
		for step in order:
			if mine.fainted() or foe.fainted():
				break
			_act(step[0], mine if step[0] == "mine" else foe, foe if step[0] == "mine" else mine, step[1], events)
	if events.is_empty():
		return events
	_end_of_turn(events)
	return events


func _switch(index: int, events: Array) -> bool:
	if index < 0 or index >= party.size() or party[index] == mine or party[index].fainted():
		return false
	mine.stages.clear()
	mine = party[index]
	if not fought.has(mine):
		fought.append(mine)
	must_switch = false
	events.append({"type": "switch", "who": "mine", "to": index})
	return true


func _use(item: String, events: Array) -> bool:
	if int(bag.get(item, 0)) <= 0:
		return false
	if LillomonItems.is_treat(item) or not LillomonItems.use(item, mine):
		return false
	bag[item] -= 1
	events.append({"type": "item", "item": item})
	return true


func _act(who: String, actor: LillomonMonster, target: LillomonMonster, technique: String, events: Array) -> void:
	var other := "foe" if who == "mine" else "mine"
	if actor.state != "" and rng.randi() % 100 < LillomonTechniques.STATES[actor.state].skip:
		events.append({"type": "blocked", "who": who, "state": actor.state})
		if LillomonTechniques.STATES[actor.state].skip >= 100:
			actor.state = ""
			actor.stun_rest = LillomonTechniques.STUN_REST + 1
		return
	var cap := 2
	if technique.contains(":"):
		cap = int(technique.get_slice(":", 1))
		technique = technique.get_slice(":", 0)
	var r := -1 if technique == LillomonTechniques.REST or not actor.techniques().has(technique) else best_rank(actor, technique, cap)
	if r < 0:
		actor.aliento = mini(actor.max_aliento(), actor.aliento + int(ceil(actor.max_aliento() * LillomonTechniques.REST_SHARE)))
		events.append({"type": "rest", "who": who})
		return
	actor.aliento -= LillomonTechniques.cost(technique, r)
	var family: Dictionary = LillomonTechniques.FAMILIES[technique]
	var hits: bool = LillomonTechniques.hits(technique)
	var event := {"type": "technique", "who": who, "technique": technique, "rank": r, "damage": 0, "effect": 1.0,
		"left": target.hp, "crit": false, "missed": false, "fainted": false}
	events.append(event)
	if hits:
		if rng.randi() % 100 >= LillomonTechniques.accuracy(technique):
			event.missed = true
			return
		var dealt := damage(actor, target, technique, rng.randf_range(0.85, 1.0), r)
		if _resting[other]:
			dealt = maxi(1, int(dealt * LillomonTechniques.REST_COVER))
		if rng.randi() % CRIT_ONE_IN == 0:
			dealt = int(dealt * CRIT)
			event.crit = true
		target.hp = maxi(0, target.hp - dealt)
		event.damage = dealt
		event.effect = LillomonElements.multiplier(LillomonTechniques.element(technique), target.element())
		event.left = target.hp
		event.fainted = target.fainted()
		if target.fainted():
			return
	if rng.randi() % 100 >= LillomonTechniques.chance(technique, r):
		return
	if family.has("state") and target.state == "" and not (family.state == "aturdido" and target.stun_rest > 0):
		target.state = family.state
		target.state_turns = LillomonTechniques.STATES[family.state].turns
		events.append({"type": "state", "who": other, "state": family.state})
	elif family.has("stat"):
		var on_self: bool = family.on == "self"
		var moved := (actor if on_self else target).shift(family.stat, family.by)
		if moved or not hits:
			events.append({"type": "stage" if moved else "maxed", "who": who if on_self else other, "stat": family.stat, "by": family.by})


## Offers `item` to the creature that has yielded: it joins, or eats it and goes.
func _offer(item: String, events: Array) -> void:
	if not LillomonItems.is_treat(item) or int(bag.get(item, 0)) <= 0:
		return
	bag[item] -= 1
	var held := rng.randf() < catch_chance(yielded, item, clean)
	if held:
		caught = yielded
	yielded = null
	events.append({"type": "capture", "caught": held, "item": item})


func _end_of_turn(events: Array) -> void:
	for side in [["mine", mine], ["foe", foe]]:
		var m: LillomonMonster = side[1]
		if not m.fainted():
			m.aliento = mini(m.max_aliento(), m.aliento + LillomonTechniques.BREATH)
			m.stun_rest = maxi(0, m.stun_rest - 1)
		if m.fainted() or m.state == "" or caught != null:
			continue
		var state: Dictionary = LillomonTechniques.STATES[m.state]
		if state.tick > 0.0:
			var lost := maxi(1, int(m.max_hp() * state.tick))
			m.hp = maxi(0, m.hp - lost)
			events.append({"type": "tick", "who": side[0], "state": m.state, "damage": lost, "left": m.hp, "fainted": m.fainted()})
		if state.skip >= 100:
			continue
		m.state_turns -= 1
		if m.state_turns <= 0 and not m.fainted():
			events.append({"type": "recovered", "who": side[0], "state": m.state})
			m.state = ""
	if mine.fainted():
		clean = false
	if foe.fainted() and not _all_down(foes):
		foe = _first_up(foes)
		events.append({"type": "next", "who": "foe"})
	if wild and _all_down(foes) and not _all_down(party) and not treats().is_empty():
		yielded = foe
		events.append({"type": "yielded"})
	elif mine.fainted() and not _all_down(party):
		must_switch = true


## What each creature of the party earns for the win: [[creature, experience]]. Those that
## fought get the whole of it, those that stayed behind and are still standing a share. A capture
## gives a share of a win's.
func rewards() -> Array:
	var amount := 0
	for beaten in foes:
		amount += reward(beaten)
	if caught != null:
		amount = int(amount * CAUGHT_SHARE)
	var out := []
	for m in party:
		if not m.fainted():
			out.append([m, amount if fought.has(m) else int(amount * BENCH_SHARE)])
	return out


## Experience for beating `beaten`.
static func reward(beaten: LillomonMonster) -> int:
	return 8 + beaten.level * 6
