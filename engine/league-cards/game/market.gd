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
	return C.star(card["star"])["value"] if card["star"] != "" else C.COST[card["type"]]


static func power(unit: Dictionary) -> float:
	var s := Arena.stats(unit)
	return s["hp"] * s["atk"]


static func draw_shop(pool: Dictionary, rng: RandomNumberGenerator, size := C.SHOP_SIZE) -> Array:
	var shop := []
	for k in size:
		var free: Array = pool["stars"].filter(func(n): return not shop.any(func(c): return c["star"] == n))
		if not free.is_empty() and rng.randf() < C.STAR_CHANCE:
			var name: String = free[rng.randi() % free.size()]
			shop.append({"type": C.star(name)["type"], "star": name})
			continue
		var total := 0
		for t in C.TYPES:
			total += C.SHOP_WEIGHT[t]
		var roll := rng.randi() % total
		for t in C.TYPES:
			roll -= C.SHOP_WEIGHT[t]
			if roll < 0:
				shop.append({"type": t, "star": ""})
				break
	return shop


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


static func _drop_first(a: Dictionary, b: Dictionary, shape: Dictionary) -> bool:
	if (a["level"] == 0) != (b["level"] == 0):
		return a["level"] == 0
	if a["level"] == 0:
		return shape[a["type"]] > shape[b["type"]]
	return power(a) < power(b)


static func unit_for(card: Dictionary) -> Dictionary:
	var unit := {"type": card["type"], "level": 1, "star": card["star"], "paid": price(card), "clause": 0}
	if card["star"] != "":
		unit["clause"] = C.clause_of(card["star"])
	return unit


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
	var result := place(m["squad"], unit_for(card))
	_settle(m, result, pool)
	return result


## Sells the unit at `index` for half of what it cost; a canterano takes its place.
static func sell(m: Dictionary, index: int, pool: Dictionary) -> int:
	var u: Dictionary = m["squad"][index]
	if u["level"] == 0:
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
