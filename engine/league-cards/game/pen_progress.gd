extends RefCounted
## A side's cards for the penalties: the seven managers' seats, cards kept as id → level, and the
## lineup the shootout plays (the five best shooters and the best keeper). Works on any
## Dictionary with a "cards" key: a tournament run or a two-player team (game/cup.gd).

const Cards := preload("res://game/pen_cards.gd")
const Catalog := preload("res://game/catalog.gd")

const SEATS := ["manu", "fabio", "lucen", "pablo", "ruben", "javi", "gafe"]


## Adds a card: new at level 1, or one level up for a repeat. Returns "new", "up" or "max".
static func add_card(p: Dictionary, id: String) -> String:
	var cards: Dictionary = p["cards"]
	if not cards.has(id):
		cards[id] = 1
		return "new"
	if cards[id] >= Cards.MAX_LEVEL:
		return "max"
	cards[id] += 1
	return "up"


## The side's five best shooters, strongest first, as {id, level}.
static func lineup(p: Dictionary) -> Array:
	return _best(p, Cards.SHOOTER, 5)


## The side's best keeper as {id, level}.
static func keeper(p: Dictionary) -> Dictionary:
	return _best(p, Cards.KEEPER, 1)[0]


static func _best(p: Dictionary, role: String, count: int) -> Array:
	var owned := []
	for id in p["cards"]:
		var c := Cards.by_id(id)
		if not c.is_empty() and c.role == role:
			owned.append({"id": id, "level": int(p["cards"][id])})
	owned.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		var sa := Cards.strength(Cards.by_id(a.id), a.level)
		var sb := Cards.strength(Cards.by_id(b.id), b.level)
		return sa > sb if sa != sb else a.id < b.id)
	return owned.slice(0, count)


## A manager's side for a shootout: their own legend in place, the rest drawn from `seed_` among
## youth and silver cards (`tier` 0) or silver and gold ones (`tier` 1), each at `level`.
## Returns [lineup, keeper].
static func rival_side(rival: String, seed_: int, tier := 0, level := 1) -> Array:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_
	var shooters := []
	var keeper_id := ""
	var own := Cards.by_id(rival)
	if not own.is_empty():
		if own.role == Cards.SHOOTER:
			shooters.append({"id": rival, "level": level})
		else:
			keeper_id = rival
	var pool: Array = Cards.of_rarity(Cards.SILVER) + Cards.of_rarity(Cards.GOLD if tier > 0 else Cards.COMMON)
	var shooter_pool := pool.filter(func(c: Dictionary) -> bool: return c.role == Cards.SHOOTER)
	var keeper_pool := pool.filter(func(c: Dictionary) -> bool: return c.role == Cards.KEEPER)
	while shooters.size() < 5:
		var c: Dictionary = shooter_pool[rng.randi_range(0, shooter_pool.size() - 1)]
		shooters.append({"id": c.id, "level": level})
	if keeper_id == "":
		keeper_id = keeper_pool[rng.randi_range(0, keeper_pool.size() - 1)].id
	return [shooters, {"id": keeper_id, "level": level}]


static func manager_name(seat: String) -> String:
	for m in Catalog.MANAGERS:
		if m.id == seat:
			return m.name
	return "El Invitado"


## A side's strength as the shootout reads it: the average power and aim of its shooters and its
## keeper's reach and reflexes, each from 1 to 6. `lineup` is [{id, level}], `keeper` {id, level}.
static func stats(lineup: Array, keeper: Dictionary) -> Dictionary:
	var pot := 0.0
	var pun := 0.0
	for e in lineup:
		pot += Cards.stat(Cards.by_id(e.id), "pot", e.level)
		pun += Cards.stat(Cards.by_id(e.id), "pun", e.level)
	var n := maxf(lineup.size(), 1.0)
	var k := Cards.by_id(keeper.id)
	return {"pot": pot / n, "pun": pun / n, "alc": float(Cards.stat(k, "alc", keeper.level)),
		"ref": float(Cards.stat(k, "ref", keeper.level))}


## The same for a side kept as cards (a tournament run or a two-player team).
static func side_stats(p: Dictionary) -> Dictionary:
	return stats(lineup(p), keeper(p))
