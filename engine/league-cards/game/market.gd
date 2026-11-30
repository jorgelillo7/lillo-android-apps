extends RefCounted
## The market: the shop (basic units without limit, each star once in the whole league), buying with
## fusion, selling, release clauses and shields.
## A manager is a Dictionary: {id, money, pending, squad, touched}.

const C := preload("res://game/catalog.gd")
const Arena := preload("res://game/arena.gd")


static func new_pool() -> Dictionary:
	var free := []
	for s in C.STARS:
		free.append(s["name"])
	return {"stars": free}


static func canterano(type: String) -> Dictionary:
	return {"type": type, "level": 0, "star": "", "paid": 0, "clause": 0}


static func starting_squad() -> Array:
	var squad := [canterano(C.GK)]
	for t in [C.DEF, C.DEF, C.FWD, C.FWD, C.WNG, C.WNG]:
		squad.append(canterano(t))
	return squad


static func new_manager(id: String, money: int) -> Dictionary:
	return {"id": id, "money": money, "pending": 0, "squad": starting_squad(), "touched": []}


static func price(card: Dictionary) -> int:
	if card["star"] != "":
		return C.star(card["star"])["value"]
	match kind(card):
		C.PAIR:
			return 2 * C.COST[card["type"]] - C.PAIR_DISCOUNT
		C.PROSPECT:
			return C.PROSPECT_COST
	return C.COST[card["type"]]


## A card's kind: C.SINGLE (also every star), C.PAIR or C.PROSPECT.
static func kind(card: Dictionary) -> String:
	return card.get("kind", C.SINGLE)


## How many bought players of its type `card` brings: 2 for a pair, 0 for a promesa or a star.
static func adds(card: Dictionary) -> int:
	if card["star"] != "":
		return 0
	return {C.SINGLE: 1, C.PAIR: 2, C.PROSPECT: 0}[kind(card)]


static func power(unit: Dictionary) -> float:
	var s := Arena.stats(unit)
	return s["hp"] * s["atk"]


## `size` cards, no two alike: stars at C.STAR_CHANCE a card, else a basic card whose type
## follows C.SHOP_WEIGHT and kind C.KIND_WEIGHT; the jornada's event (pool["event"]) bends them.
static func draw_shop(pool: Dictionary, rng: RandomNumberGenerator, size := C.SHOP_SIZE) -> Array:
	var event: String = pool.get("event", "")
	var type_weight := C.SHOP_WEIGHT.duplicate()
	var kind_weight := C.KIND_WEIGHT.duplicate()
	var star_chance := C.STAR_CHANCE * (3.0 if event == "estrellas" else 1.0)
	if event == "sin_porteros":
		type_weight[C.GK] = 0
	if event == "promesas":
		kind_weight[C.PROSPECT] *= 2
	if event == "parejas":
		kind_weight[C.PAIR] *= 2
	var shop := []
	for k in size:
		var free: Array = pool["stars"].filter(func(n): return not shop.any(func(c): return c["star"] == n) \
			and (event != "sin_porteros" or C.star(n)["type"] != C.GK))
		if not free.is_empty() and rng.randf() < star_chance:
			var name: String = free[rng.randi() % free.size()]
			shop.append({"type": C.star(name)["type"], "star": name, "kind": C.SINGLE})
			continue
		var card := {}
		for attempt in 12:
			card = {"type": _pick(C.TYPES, type_weight, rng), "star": "", "kind": C.SINGLE}
			if card["type"] != C.GK:
				card["kind"] = _pick(kind_weight.keys(), kind_weight, rng)
			if not shop.any(func(c): return c["star"] == "" and c["type"] == card["type"] and kind(c) == card["kind"]):
				break
		shop.append(card)
	return shop


static func _pick(keys: Array, weight: Dictionary, rng: RandomNumberGenerator) -> String:
	var total := 0
	for key in keys:
		total += weight[key]
	var roll := rng.randi() % total
	for key in keys:
		roll -= weight[key]
		if roll < 0:
			return key
	return keys[-1]


static func available(pool: Dictionary, card: Dictionary) -> bool:
	return card["star"] == "" or pool["stars"].has(card["star"])


static func give_back(pool: Dictionary, unit: Dictionary) -> void:
	if unit["star"] != "" and not pool["stars"].has(unit["star"]):
		pool["stars"].append(unit["star"])


## The squad after adding `unit`: three alike fuse into one of the next level and two canteranos
## take the freed places; past seven (or a second keeper) one goes: a canterano of the type with
## most players first, so the front line is not emptied, then the weakest bought unit.
## {squad, fused: [levels made], out: [units dropped]}; money and pool are not touched.
static func place(squad: Array, unit: Dictionary) -> Dictionary:
	var next := squad.duplicate(true)
	next.append(unit.duplicate(true))
	var fused := []
	var merged := true
	while merged:
		merged = false
		for t in C.TYPES:
			for lvl in range(1, C.MAX_LEVEL):
				var same := []
				for i in next.size():
					var u: Dictionary = next[i]
					if u["star"] == "" and u["type"] == t and u["level"] == lvl:
						same.append(i)
				if same.size() >= 3:
					var paid := 0
					same = same.slice(0, 3)
					same.reverse()
					for i in same:
						paid += next[i]["paid"]
						next.remove_at(i)
					next.append({"type": t, "level": lvl + 1, "star": "", "paid": paid, "clause": 0})
					next.append(canterano(t))
					next.append(canterano(t))
					fused.append(lvl + 1)
					merged = true
	var out := []
	var keepers := []
	for i in next.size():
		if next[i]["type"] == C.GK:
			keepers.append(i)
	if keepers.size() > 1:
		keepers.sort_custom(func(x, y): return power(next[x]) < power(next[y]))
		out.append(next[keepers[0]])
		next.remove_at(keepers[0])
	while next.size() > C.SQUAD_MAX:
		var shape := counts(next)
		var weakest := -1
		for i in next.size():
			if next[i]["type"] == C.GK:
				continue
			if weakest < 0 or _drop_first(next[i], next[weakest], shape):
				weakest = i
		out.append(next[weakest])
		next.remove_at(weakest)
	return {"squad": next, "fused": fused, "out": out}


## Plain canteranos go first, then promesas, then bought players.
static func _drop_first(a: Dictionary, b: Dictionary, shape: Dictionary) -> bool:
	if _rank(a) != _rank(b):
		return _rank(a) < _rank(b)
	if _rank(a) == 0:
		return shape[a["type"]] > shape[b["type"]]
	return power(a) < power(b)


static func _rank(u: Dictionary) -> int:
	if u["level"] > 0:
		return 2
	return 1 if u.get("prospect", false) else 0


## One player `card` brings (a pair brings two of these).
static func unit_for(card: Dictionary) -> Dictionary:
	if card["star"] == "" and kind(card) == C.PROSPECT:
		var kid := canterano(card["type"])
		kid["paid"] = C.PROSPECT_COST
		kid["prospect"] = true
		return kid
	var paid := price(card) / 2 if kind(card) == C.PAIR and card["star"] == "" else price(card)
	var unit := {"type": card["type"], "level": 1, "star": card["star"], "paid": paid, "clause": 0}
	if card["star"] != "":
		unit["clause"] = C.clause_of(card["star"])
	return unit


## The squad after `card`'s players join it, as place() says, for every player of a pair.
static func place_card(squad: Array, card: Dictionary) -> Dictionary:
	var result := place(squad, unit_for(card))
	if kind(card) == C.PAIR and card["star"] == "":
		var second := place(result["squad"], unit_for(card))
		second["fused"] = result["fused"] + second["fused"]
		second["out"] = result["out"] + second["out"]
		return second
	return result


## Every promesa of `m` who has played an asalto becomes a bought player (fusing if he makes three).
## Returns the types promoted.
static func promote(m: Dictionary, pool: Dictionary) -> Array:
	var types := []
	var i := 0
	while i < m["squad"].size():
		var u: Dictionary = m["squad"][i]
		if not u.get("prospect", false):
			i += 1
			continue
		m["squad"].remove_at(i)
		var grown := {"type": u["type"], "level": 1, "star": "", "paid": u["paid"], "clause": 0}
		_settle(m, place(m["squad"], grown), pool)
		types.append(u["type"])
		i = 0
	return types


static func _settle(m: Dictionary, result: Dictionary, pool: Dictionary) -> void:
	m["squad"] = result["squad"]
	for u in result["out"]:
		if u["level"] > 0:
			m["money"] += int(u["paid"] * C.SELL_SHARE)
		give_back(pool, u)


## Buys `card` for `m`. The place() result, or {} when it cannot.
static func buy(m: Dictionary, card: Dictionary, pool: Dictionary) -> Dictionary:
	var cost := price(card)
	if m["money"] < cost or not available(pool, card):
		return {}
	m["money"] -= cost
	if card["star"] != "":
		pool["stars"].erase(card["star"])
		m["touched"].append(card["star"])
	var result := place_card(m["squad"], card)
	_settle(m, result, pool)
	return result


## Sells the unit at `index` for half of what it cost; a canterano takes its place.
static func sell(m: Dictionary, index: int, pool: Dictionary) -> int:
	var u: Dictionary = m["squad"][index]
	if u["level"] == 0 and not u.get("prospect", false):
		return 0
	var got := int(u["paid"] * C.SELL_SHARE)
	m["money"] += got
	give_back(pool, u)
	m["squad"][index] = canterano(u["type"])
	return got


## `thief` pays the clause of `victim`'s star at `index`: the star crosses over at once and debuts
## (C.DEBUT_FORM) in the coming asalto, the money reaches the victim at its next shop, and the
## canterano in the victim's gap steps up (C.STEP_UP) for that asalto.
static func buyout(thief: Dictionary, victim: Dictionary, index: int, pool: Dictionary) -> Dictionary:
	var u: Dictionary = victim["squad"][index]
	if u["star"] == "" or thief["money"] < u["clause"] or u.get("injured", false):
		return {}
	thief["money"] -= u["clause"]
	victim["pending"] += u["clause"]
	victim["squad"][index] = canterano(u["type"])
	victim["squad"][index]["steps_up"] = true
	var moved := u.duplicate()
	moved["paid"] = u["clause"]
	moved["debut"] = true
	var result := place(thief["squad"], moved)
	_settle(thief, result, pool)
	return result


static func shield(m: Dictionary, index: int) -> bool:
	if m["money"] < C.SHIELD_COST or m["squad"][index]["star"] == "":
		return false
	m["money"] -= C.SHIELD_COST
	m["squad"][index]["clause"] += C.SHIELD_RISE
	m["touched"].append(m["squad"][index]["star"])
	return true


static func counts(squad: Array) -> Dictionary:
	var out := {C.DEF: 0, C.FWD: 0, C.WNG: 0, C.GK: 0}
	for u in squad:
		if not u.get("injured", false):
			out[u["type"]] += 1
	return out


## The type to buy against `shape`: the answer to its single biggest field type, unless the rival
## also holds 40% or more of the type that beats that answer. "" when there is no safe answer.
static func counter_for(shape: Dictionary) -> String:
	var field := [C.DEF, C.FWD, C.WNG]
	var top := ""
	var tie := false
	for t in field:
		if top == "" or shape[t] > shape[top]:
			top = t
			tie = false
		elif shape[t] == shape[top]:
			tie = true
	if tie or shape[top] == 0:
		return ""
	var answer := C.answer_to(top)
	var total := 0
	for t in field:
		total += shape[t]
	if shape[C.answer_to(answer)] * 10 >= total * 4:
		return ""
	return answer
