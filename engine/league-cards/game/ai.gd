extends RefCounted
## How a manager shops. `skill` 0 buys any card that helps, 1 the best for the money against the
## rival; the habit (TOC, catalog.gd) adds one visible rule each.

const C := preload("res://game/catalog.gd")
const Market := preload("res://game/market.gd")
const Arena := preload("res://game/arena.gd")


## A rough strength of `squad` against a rival shaped like `shape`: total toughness times total hit.
static func strength(squad: Array, shape: Dictionary) -> float:
	var total := 0.0
	for t in shape:
		total += shape[t]
	total = maxf(total, 1.0)
	var singing := Arena.chants(squad)
	var hp := 0.0
	var atk := 0.0
	for u in squad:
		if u.get("injured", false):
			continue
		var s := Arena.stats(u)
		var t: String = u["type"]
		var prey_share: float = shape.get(C.BEATS.get(t, ""), 0) / total
		var hunter_share: float = shape.get(C.answer_to(t), 0) / total
		var a: float = s["atk"] * (1.0 + 0.3 * prey_share)
		var h: float = s["hp"] * (1.0 - 0.25 * hunter_share)
		if singing.has(t):
			h *= 1.0 + C.CHANT_HP
		if t == C.FWD:
			a *= 1.2
		if t == C.DEF:
			h *= 1.2
		if t == C.GK:
			h *= 1.5
		if u["star"] != "":
			a *= 1.15
		hp += h
		atk += a
	return hp * atk


## A small pull towards a second copy, the step before a fusion.
static func _pair_bonus(after: Array, card: Dictionary) -> float:
	if card["star"] != "":
		return 0.0
	var same := after.filter(func(u): return u["star"] == "" and u["type"] == card["type"] and u["level"] == 1).size()
	return 0.04 if same == 2 else 0.0


## The squad worth most at market prices: the hunter's "leader".
static func value(squad: Array) -> int:
	var v := 0
	for u in squad:
		v += u["clause"] if u["star"] != "" else u["paid"]
	return v


## One shop for `m`. `ctx`: rival_seen (the rival's squad when the shop opened), rival (the real
## rival manager or {}), league (every other manager that can be bought from), pool, rng, skill,
## toc, clause_rate, leader (id), shop_size, and for strategies: keep (share of money saved), only_type,
## star_hunt (rerolls for stars), shield_all, buyout_always, buyout_type (only stars of that type).
## Returns the actions, for the chat and the banners: buyout, sell, shield, buy.
static func shop_turn(m: Dictionary, ctx: Dictionary) -> Array:
	var actions := []
	var rng: RandomNumberGenerator = ctx["rng"]
	var skill: float = ctx["skill"]
	var toc: Dictionary = C.TOC[ctx.get("toc", "")]
	var pool: Dictionary = ctx["pool"]
	var shape := Market.counts(ctx["rival_seen"])
	var bought_out := _try_buyout(m, ctx, toc)
	if not bought_out.is_empty():
		actions.append(bought_out)
	if toc.get("sells", false):
		var worst := -1
		for i in m["squad"].size():
			var u: Dictionary = m["squad"][i]
			if u["level"] == 1 and u["star"] == "" and (worst < 0 or Market.power(u) < Market.power(m["squad"][worst])):
				worst = i
		if worst >= 0:
			var type: String = m["squad"][worst]["type"]
			Market.sell(m, worst, pool)
			actions.append({"kind": "sell", "type": type})
	if not toc.get("never_shields", false):
		for i in m["squad"].size():
			var u: Dictionary = m["squad"][i]
			if u["star"] == "" or m["money"] < C.SHIELD_COST + 4:
				continue
			var low: bool = u["clause"] < C.star(u["star"])["value"] * (C.CLAUSE_SHARE + 0.5)
			var wants: bool = toc.get("shield", false) or ctx.get("shield_all", false) \
				or (skill > 0.4 and rng.randf() < skill * 0.5)
			if low and wants:
				Market.shield(m, i)
				actions.append({"kind": "shield", "star": u["star"]})
	var keep_share: float = ctx.get("keep", toc["keep"] * (1.0 - skill * 0.5) + 0.15 * (1.0 - skill))
	var keep := int(m["money"] * keep_share)
	var favourites: Array = toc.get("favourites", [])
	var only: String = ctx.get("only_type", "")
	var size: int = ctx.get("shop_size", C.SHOP_SIZE)
	var shop := Market.draw_shop(pool, rng, size)
	var rerolls := 0
	var max_rerolls := 6 if ctx.get("star_hunt", false) else int(skill * 3.0)
	while true:
		var options := []
		var now := strength(m["squad"], shape)
		for idx in shop.size():
			var card: Dictionary = shop[idx]
			if only != "" and card["type"] != only and card["type"] != C.GK:
				continue
			var cost := Market.price(card)
			var favourite := favourites.has(card["star"])
			if not Market.available(pool, card) or cost > m["money"] - (0 if favourite else keep):
				continue
			var prospect: bool = card["star"] == "" and Market.kind(card) == C.PROSPECT
			var joins: Dictionary = card
			if prospect:
				joins = {"type": card["type"], "star": "", "kind": C.SINGLE}
			var after: Array = Market.place_card(m["squad"], joins)["squad"]
			var gain := strength(after, shape) / maxf(now, 1.0) - 1.0 + _pair_bonus(after, card)
			if prospect:
				gain *= 0.5
			if card["star"] != "":
				gain *= toc["star"] * (3.0 if ctx.get("star_hunt", false) else 1.0)
			if favourite:
				gain = INF
			if gain > 0.0:
				options.append([idx, gain / cost])
		var hunting_stars: bool = ctx.get("star_hunt", false) and not shop.any(func(c): return c["star"] != "")
		if options.is_empty() or (hunting_stars and m["money"] - keep >= 20):
			var cost := C.reroll_cost(rerolls)
			if rerolls < max_rerolls and m["money"] - keep >= cost + 5:
				m["money"] -= cost
				shop = Market.draw_shop(pool, rng, size)
				rerolls += 1
				continue
			if options.is_empty():
				break
		var pick: Array = options[rng.randi() % options.size()]
		if rng.randf() < skill or pick[1] == INF:
			for o in options:
				if o[1] > pick[1]:
					pick = o
		var card: Dictionary = shop[pick[0]]
		var result := Market.buy(m, card, pool)
		actions.append({"kind": "buy", "card": card, "fused": result.get("fused", [])})
		shop.remove_at(pick[0])
	return actions


static func _try_buyout(m: Dictionary, ctx: Dictionary, toc: Dictionary) -> Dictionary:
	var rng: RandomNumberGenerator = ctx["rng"]
	var rival: Dictionary = ctx.get("rival", {})
	var rate: float = ctx.get("clause_rate", 1.0)
	var boost: float = ctx.get("boost", 0.0)
	var always: bool = ctx.get("buyout_always", false)
	var favourites: Array = toc.get("favourites", [])
	var best := {}
	var best_score := 0.0
	for o in ctx.get("league", []):
		for i in o["squad"].size():
			var u: Dictionary = o["squad"][i]
			if u["star"] == "" or u["clause"] > m["money"] or u.get("injured", false):
				continue
			if ctx.get("buyout_type", "") not in ["", u["type"]]:
				continue
			var p: float = toc["clause"] * (0.3 + 0.7 * ctx["skill"]) * rate
			if not rival.is_empty() and o["id"] == rival["id"]:
				p *= 1.0
			else:
				p *= C.LEAGUE_WIDE
			if ctx.get("toc", "") == "hunter":
				p = p if o["id"] == ctx.get("leader", "") else 0.0
			if ctx.get("toc", "") == "last_minute":
				p = p * 2.0 if o["touched"].has(u["star"]) else p * 0.3
			if favourites.has(u["star"]):
				p = C.FAVOURITE_BUYOUT
			if always and not rival.is_empty() and o["id"] == rival["id"]:
				p = 1.0
			p = minf(p + (boost if toc["clause"] > 0.0 else 0.0), 1.0)
			var score: float = p * C.star(u["star"])["mult"]
			if score > best_score:
				best_score = score
				best = {"victim": o, "index": i, "p": p}
	if best.is_empty() or rng.randf() >= best["p"]:
		return {}
	var victim: Dictionary = best["victim"]
	var name: String = victim["squad"][best["index"]]["star"]
	var paid: int = victim["squad"][best["index"]]["clause"]
	if Market.buyout(m, victim, best["index"], ctx["pool"]).is_empty():
		return {}
	return {"kind": "buyout", "star": name, "paid": paid, "from": victim["id"], "veda": toc.get("veda", false)}
