extends RefCounted
## A tournament run: the player's manager and the other six plus El Invitado in a random knockout
## (quarter-finals, semi-final, final). Before each of the player's matches a pack of three
## options: keep one. A lost match can be retried with the same team; the run ends with the final
## won or when the player gives up. A plain Dictionary that main saves as JSON.

const Cards := preload("res://game/pen_cards.gd")
const P := preload("res://game/pen_progress.gd")

const ROUNDS := 3
const ROUND_NAME := ["CUARTOS DE FINAL", "SEMIFINAL", "FINAL"]
const OFFER_SIZE := 3
## Card rarity odds in the pack before each round, out of 100 (youth cards are never offered).
const PACK_ODDS := [
	{"comun": 0, "plata": 65, "oro": 30, "leyenda": 5},
	{"comun": 0, "plata": 50, "oro": 40, "leyenda": 10},
	{"comun": 0, "plata": 35, "oro": 48, "leyenda": 17},
]
## Chance, out of 100, that a slot of the pack is a training boost instead of a card.
const BOOST_CHANCE := 22
const BOOST_SHOOTERS := "entreno_tiro"
const BOOST_KEEPER := "entreno_portero"
## Levels a boost can take a card to (cards repeated in a pack stop at Cards.MAX_LEVEL).
const BOOST_MAX_LEVEL := 5
## The rivals' cards per round: tier (0 youth and silver, 1 silver and gold) and level.
const RIVAL_STRENGTH := [[0, 1], [1, 1], [1, 2]]


## What penalties.gd keeps between launches, {seat, run, cups}, from its saved JSON (`saved`) and
## the 2.x card game's ("progress", `old`), whose seat carries over when none is saved. Anything
## unreadable falls back to a fresh start.
static func restore_save(saved: String, old: String) -> Dictionary:
	var p := {"seat": "", "run": null, "cups": 0}
	var data: Variant = _json(saved)
	if data is Dictionary:
		p.merge(data, true)
	if not (p.seat is String) or p.seat == "":
		p.seat = ""
		var previous: Variant = _json(old)
		if previous is Dictionary and P.SEATS.has(previous.get("identity", "")):
			p.seat = previous.identity
	p.run = restore(p.run)
	# A shootout still on when the app closed counts as lost: the retry is another shootout.
	p.left_midway = p.get("left_midway", false) == true
	if p.run != null and p.run.playing:
		lose(p.run)
		p.left_midway = true
	p.cups = int(p.cups) if (p.cups is float or p.cups is int) else 0
	return p


## `text` parsed, or null when it is not JSON (quietly: a broken save is not an error to log).
static func _json(text: String) -> Variant:
	var json := JSON.new()
	return json.data if json.parse(text) == OK else null


## A run read back from JSON, or null when it is not one. JSON hands numbers back as floats; the
## run's draws hash them, so they turn back into ints, or the next pack would change.
static func restore(run: Variant) -> Variant:
	if not (run is Dictionary) or not run.has("alive") or not (run.get("cards") is Dictionary):
		return null
	for key in ["seed", "round", "tries"]:
		run[key] = int(run.get(key, 0))
	run.playing = run.get("playing", false) == true
	for id in run.cards:
		run.cards[id] = int(run.cards[id])
	return run


## A new run for `seat`: the bracket shuffled from `seed_`, the youth team plus the manager's own
## legend card.
static func start(seat: String, seed_: int) -> Dictionary:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_
	var field: Array = P.SEATS.duplicate()
	if not field.has(seat):
		field.append(seat)
	if field.size() < 8:
		field.append("guest")
	for i in range(field.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var t = field[i]
		field[i] = field[j]
		field[j] = t
	return {"seat": seat, "seed": seed_, "alive": field, "round": 0, "cards": team(seat),
		"offer": [], "picked": false, "tries": 0, "done": false, "playing": false}


## The cards a manager's side starts with: five youth shooters, the youth keeper, its legend.
static func team(seat: String) -> Dictionary:
	var cards := {}
	for id in Cards.STARTERS:
		cards[id] = 1
	if not Cards.by_id(seat).is_empty():
		cards[seat] = 1
	return cards


## The player's rival in the current round.
static func rival(run: Dictionary) -> String:
	var at: int = run.alive.find(run.seat)
	return run.alive[at ^ 1]


## This round's pack: three different options, each a card id or a boost, and none that would change
## nothing: a card the team has at Cards.MAX_LEVEL or that does not grow, a training that raises
## nobody. The same however often it is asked for; stored in the run once drawn.
static func offer(run: Dictionary) -> Array:
	if not run.offer.is_empty():
		return run.offer
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([run.seed, run.round, "pack"])
	var out := []
	var guard := 0
	while out.size() < OFFER_SIZE and guard < 100:
		guard += 1
		var option := ""
		if rng.randi_range(1, 100) <= BOOST_CHANCE:
			option = BOOST_SHOOTERS if rng.randi_range(0, 2) > 0 else BOOST_KEEPER
			if _trained(run, option).is_empty():
				continue
		else:
			var odds: Dictionary = PACK_ODDS[mini(run.round, PACK_ODDS.size() - 1)]
			var roll := rng.randi_range(1, 100)
			var rarity := Cards.COMMON
			for r in Cards.RARITIES:
				roll -= odds[r]
				if roll <= 0:
					rarity = r
					break
			# The youth cards every team starts with are never offered.
			var pool := Cards.of_rarity(rarity).filter(func(card: Dictionary) -> bool:
				var level := int(run.cards.get(card.id, 0))
				return not Cards.STARTERS.has(card.id) and (level == 0 or (level < Cards.MAX_LEVEL and Cards.grows(card, level))))
			if pool.is_empty():
				continue
			option = pool[rng.randi_range(0, pool.size() - 1)].id
		if not out.has(option):
			out.append(option)
	run.offer = out
	return out


static func is_boost(option: String) -> bool:
	return option == BOOST_SHOOTERS or option == BOOST_KEEPER


## The ids of the cards the training `option` would raise a level.
static func _trained(run: Dictionary, option: String) -> Array:
	var side: Array = [P.keeper(run)] if option == BOOST_KEEPER else P.lineup(run)
	return side.filter(func(e: Dictionary) -> bool:
		return e.level < BOOST_MAX_LEVEL and Cards.grows(Cards.by_id(e.id), e.level)).map(func(e: Dictionary) -> String: return e.id)


## Keeps one option of this round's pack. Returns what happened: "new", "up", "max" for a card,
## "boost" for training.
static func take(run: Dictionary, option: String) -> String:
	run.picked = true
	if is_boost(option):
		for id in _trained(run, option):
			run.cards[id] = int(run.cards[id]) + 1
		return "boost"
	return P.add_card(run, option)


## The rival's side for this round: [lineup, keeper].
static func rival_side(run: Dictionary) -> Array:
	var strength: Array = RIVAL_STRENGTH[mini(run.round, RIVAL_STRENGTH.size() - 1)]
	var who := rival(run)
	return P.rival_side(who, hash([run.seed, run.round, who]), strength[0], strength[1])


## The seed of the shootout now: a retry is a different shootout with the same team.
static func shootout_seed(run: Dictionary) -> int:
	return hash([run.seed, run.round, run.tries, "tanda"])


## The player won this round's match: the other matches are settled from the seed and the next
## round begins. Returns true when that was the final.
static func win(run: Dictionary) -> bool:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([run.seed, run.round, "others"])
	var next := []
	for i in range(0, run.alive.size(), 2):
		var a: String = run.alive[i]
		var b: String = run.alive[i + 1]
		if a == run.seat or b == run.seat:
			next.append(run.seat)
		else:
			next.append(a if rng.randi_range(0, 1) == 0 else b)
	run.playing = false
	run.alive = next
	run.round += 1
	run.offer = []
	run.picked = false
	run.tries = 0
	run.done = run.round >= ROUNDS
	return run.done


## The player lost this round's match: it can be played again with the same team.
static func lose(run: Dictionary) -> void:
	run.playing = false
	run.tries += 1


## What the player's side would be with `option` kept, without keeping it: its stats.
static func stats_with(run: Dictionary, option: String) -> Dictionary:
	var copy := run.duplicate(true)
	take(copy, option)
	return P.side_stats(copy)


## The rival's side stats this round.
static func rival_stats(run: Dictionary) -> Dictionary:
	var side := rival_side(run)
	return P.stats(side[0], side[1])
