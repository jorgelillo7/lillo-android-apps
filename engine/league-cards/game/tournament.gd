extends RefCounted
## A tournament of eight seats (the seven managers and the guest; the player sits in one): a knockout
## of three rounds and, from round two, the Repesca de los Llorones: the quarter-final losers play
## to save themselves, and the two who lose again meet in the final del llanto, whose loser is el
## Gran Llorón.
## Each duel is best of three asaltos with a shop before each. Every random draw has its own stream,
## so one tap more in a shop never changes the bracket, the other shops or the battles.

const C := preload("res://game/catalog.gd")
const Market := preload("res://game/market.gd")
const Arena := preload("res://game/arena.gd")
const AI := preload("res://game/ai.gd")

const MAIN := "main"
const REPESCA := "repesca"
## Early movers shop first, the last-minute one last, after seeing everyone's moves.
const SHOP_ORDER := ["arsonist", "farmer", "speculator", "hunter", "collector", "", "patient", "last_minute"]

var seed := 0
var level := 1
var me := C.GUEST
var tutorial := false
var managers := {}
var pool := {}
var round := 0
var duels := []
var results := {}
var finished := false
var shop := []
var rerolls := 0
var seen := {}
var lockstep := 0
var lines_said := []
var recorded := []
var news := []
var boost := 0.0
var missed := []


func _init(seed_: int, level_: int, me_: String, tutorial_ := false, ghosts := {}) -> void:
	seed = seed_
	level = level_
	me = me_
	tutorial = tutorial_
	pool = Market.new_pool()
	var seats := []
	for m in C.MANAGERS:
		seats.append(m["id"])
	seats.append(C.GUEST)
	for id in seats:
		var money := C.START_MONEY
		if id != me and level >= C.RICH_FROM:
			money += C.RICH_BONUS
		managers[id] = Market.new_manager(id, money)
		managers[id]["asaltos"] = 0
		if ghosts.has(id) and id != me:
			managers[id]["ghost"] = ghosts[id]
	var draw := stream(["draw"])
	for k in range(seats.size() - 1, 0, -1):
		var j := draw.randi() % (k + 1)
		var tmp = seats[k]
		seats[k] = seats[j]
		seats[j] = tmp
	for id in managers:
		if managers[id].has("ghost"):
			for squad in managers[id]["ghost"]:
				for u in squad:
					pool["stars"].erase(u["star"])
	if tutorial:
		var tutor := "fabio" if me != "fabio" else "manu"
		managers[tutor]["squad"] = [Market.canterano(C.GK), Market.canterano(C.DEF)] + \
			[Market.canterano(C.FWD), Market.canterano(C.FWD), Market.canterano(C.FWD), Market.canterano(C.FWD), Market.canterano(C.WNG)]
		seats.erase(me)
		seats.erase(tutor)
		seats = [me, tutor] + seats
	duels = []
	for k in range(0, seats.size(), 2):
		duels.append(_duel([seats[k], seats[k + 1]], MAIN))


func _duel(ids: Array, bracket: String) -> Dictionary:
	return {"ids": ids, "hearts": [C.HEARTS, C.HEARTS], "asalto": 0, "winner": "", "loser": "", "bracket": bracket}


## A random stream of its own for `tags` within this tournament.
func stream(tags: Array) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([seed] + tags)
	return rng


func info(id: String) -> Dictionary:
	var real := C.real(id)
	if id == me:
		var name: String = "Tú" if id == C.GUEST else real["name"]
		var house: String = "Los del Sofá" if id == C.GUEST else real["house"]
		return {"id": id, "name": name, "house": house, "toc": ""}
	if managers.has(id) and managers[id].has("ghost"):
		return {"id": id, "name": real["name"], "house": real["house"] + " · equipo real", "toc": ""}
	return real


func skill() -> float:
	return C.skill(round, level)


func player_duel() -> Dictionary:
	for d in duels:
		if d["ids"].has(me):
			return d
	return {}


func player_active() -> bool:
	var d := player_duel()
	return not finished and not d.is_empty() and d["winner"] == ""


func rival_id() -> String:
	var d := player_duel()
	if d.is_empty():
		return ""
	return d["ids"][1] if d["ids"][0] == me else d["ids"][0]


func player_side() -> int:
	return player_duel()["ids"].find(me)


func stage_name() -> String:
	var d := player_duel()
	if d.is_empty() or d["bracket"] == MAIN:
		return C.ROUND_NAMES[round]
	return C.REPESCA_NAMES[round]


## The squad worth most: the hunter's target.
func leader() -> String:
	var best := ""
	for id in managers:
		if best == "" or AI.value(managers[id]["squad"]) > AI.value(managers[best]["squad"]):
			best = id
	return best


## A line of `id` for `moment` not yet said in this tournament, or "".
func line(id: String, moment: String) -> String:
	var key := "reporter" if id == "reporter" else id
	if not C.LINES.has(key):
		return ""
	for text in C.LINES[key].get(moment, []):
		if not lines_said.has(text):
			lines_said.append(text)
			return text
	return ""


## Opens the shop phase: clause money arrives, every manager but the last-minute ones shops (so the
## player sees the rival's line-up for this asalto before buying), and the player gets five cards.
## Returns what happened to the player: {against_you, veda, rival_actions}.
func open_asalto() -> Dictionary:
	for id in managers:
		var m: Dictionary = managers[id]
		m["money"] += m["pending"]
		m["pending"] = 0
		m["touched"] = []
	boost = 0.0
	for id in managers:
		var m: Dictionary = managers[id]
		if m.has("ghost") and not m["ghost"].is_empty():
			m["squad"] = m["ghost"][mini(m["asaltos"], m["ghost"].size() - 1)].duplicate(true)
	var events := _shops(func(id): return info(id)["toc"] != "last_minute")
	seen = {}
	for id in managers:
		seen[id] = managers[id]["squad"].duplicate(true)
	rerolls = 0
	shop = _draw_player_shop() if player_active() else []
	return events


## Every other manager picked by `which` shops, in TOC order. {against_you, veda, rival_actions}
func _shops(which: Callable) -> Dictionary:
	var events := {"against_you": [], "veda": "", "rival_actions": []}
	var order := managers.keys().filter(func(id): return id != me and which.call(id))
	order.sort_custom(func(x, y): return SHOP_ORDER.find(info(x)["toc"]) < SHOP_ORDER.find(info(y)["toc"]))
	var player_rival := rival_id() if player_active() else ""
	for id in order:
		var m: Dictionary = managers[id]
		if m.has("ghost"):
			continue
		if tutorial and round == 0 and managers[me]["asaltos"] == 0 and id == player_rival:
			continue
		var opp := _opponent(id)
		var league := []
		for other in managers:
			if other != id and not managers[other].has("ghost"):
				league.append(managers[other])
		var rival_now: Array = managers[opp]["squad"] if opp != "" else []
		var ctx := {"rival_seen": rival_now, "rival": managers[opp] if opp != "" else {},
			"league": league, "pool": pool, "rng": stream(["ai", id, lockstep]), "skill": skill(),
			"toc": info(id)["toc"], "clause_rate": C.CLAUSE_RATE_BY_LEVEL[level - 1], "boost": boost,
			"leader": leader()}
		var actions := AI.shop_turn(m, ctx)
		for a in actions:
			if a["kind"] != "buyout":
				continue
			news.append({"round": round, "thief": id, "victim": a["from"], "star": a["star"]})
			if a["from"] == me:
				events["against_you"].append(a.merged({"thief": id}))
			if a["veda"]:
				events["veda"] = id
				boost = C.VEDA_BOOST
		if id == player_rival:
			events["rival_actions"] = actions
	return events


func _draw_player_shop() -> Array:
	return Market.draw_shop(pool, stream(["shop", round, managers[me]["asaltos"], rerolls]))


func reroll_cost() -> int:
	return C.reroll_cost(rerolls)


func reroll() -> bool:
	var cost := reroll_cost()
	if managers[me]["money"] < cost:
		return false
	managers[me]["money"] -= cost
	rerolls += 1
	shop = _draw_player_shop()
	return true


func buy(index: int) -> Dictionary:
	var result := Market.buy(managers[me], shop[index], pool)
	if not result.is_empty():
		shop.remove_at(index)
	return result


func sell(index: int) -> int:
	return Market.sell(managers[me], index, pool)


func buyout(index: int) -> Dictionary:
	return Market.buyout(managers[me], managers[rival_id()], index, pool)


func shield(index: int) -> bool:
	return Market.shield(managers[me], index)


func _opponent(id: String) -> String:
	for d in duels:
		if d["winner"] == "" and d["ids"].has(id):
			return d["ids"][1] if d["ids"][0] == id else d["ids"][0]
	return ""


## The last-minute managers shop, having seen everyone's moves, then every open duel plays one
## asalto. Returns the player's report, or {} when the player is not playing: {rival_actions (the
## last-minute rival's), against_you, veda, result, squads, hearts, done, winner, side, earned}.
func fight() -> Dictionary:
	var events := _shops(func(id): return info(id)["toc"] == "last_minute")
	var against_you: Array = events["against_you"]
	var rival_actions: Array = events["rival_actions"]
	var veda: String = events["veda"]
	if player_active():
		recorded.append(managers[me]["squad"].duplicate(true))
	var report := {}
	for k in duels.size():
		var d: Dictionary = duels[k]
		if d["winner"] != "":
			continue
		var a: Array = managers[d["ids"][0]]["squad"]
		var b: Array = managers[d["ids"][1]]["squad"]
		var squads := [a.duplicate(true), b.duplicate(true)]
		var result := Arena.simulate(a, b, hash([seed, "battle", round, k, d["asalto"]]))
		d["asalto"] += 1
		var earned := [0, 0]
		for side in 2:
			var m: Dictionary = managers[d["ids"][side]]
			earned[side] = C.income(m["asaltos"]) + C.interest(m["money"])
			m["asaltos"] += 1
		if result["winner"] >= 0:
			var loser: int = 1 - result["winner"]
			d["hearts"][loser] -= 1
			earned[loser] += C.AFTER_LOSS
		for side in 2:
			managers[d["ids"][side]]["money"] += earned[side]
		if d["hearts"].min() == 0 or d["asalto"] >= C.MAX_ASALTOS:
			var w := 0
			if d["hearts"][1] > d["hearts"][0] or (d["hearts"][1] == d["hearts"][0] and stream(["tie", round, k]).randf() < 0.5):
				w = 1
			d["winner"] = d["ids"][w]
			d["loser"] = d["ids"][1 - w]
		if d["ids"].has(me):
			var side: int = d["ids"].find(me)
			report = {"rival_actions": rival_actions, "against_you": against_you, "veda": veda,
				"result": result, "squads": squads, "hearts": d["hearts"].duplicate(),
				"done": d["winner"] != "", "winner": d["winner"], "side": side, "earned": earned[side]}
	if report.is_empty():
		missed.append_array(against_you)
	for id in managers:
		if _opponent(id) == "":
			managers[id]["money"] += C.INCOME_BASE
	lockstep += 1
	return report


func round_done() -> bool:
	return duels.all(func(d): return d["winner"] != "")


## Plays the open duels without the player to their end; buyouts of the player's stars meanwhile
## wait in take_missed() for the next shop.
func finish_round() -> void:
	while not round_done():
		missed.append_array(open_asalto()["against_you"])
		fight()


## Buyouts of the player's stars while the player was not playing, once.
func take_missed() -> Array:
	var out := missed
	missed = []
	return out


## Pairs the next round: winners on, quarter-final losers into the repesca, repesca losers into the
## final del llanto, a result for whoever leaves. After round three the tournament is over.
func next_round() -> void:
	var main := duels.filter(func(d): return d["bracket"] == MAIN)
	var repesca := duels.filter(func(d): return d["bracket"] == REPESCA)
	var next := []
	match round:
		0:
			next.append(_duel([main[0]["winner"], main[1]["winner"]], MAIN))
			next.append(_duel([main[2]["winner"], main[3]["winner"]], MAIN))
			next.append(_duel([main[0]["loser"], main[1]["loser"]], REPESCA))
			next.append(_duel([main[2]["loser"], main[3]["loser"]], REPESCA))
		1:
			for d in main:
				results[d["loser"]] = "semi"
			for d in repesca:
				results[d["winner"]] = "saved"
			next.append(_duel([main[0]["winner"], main[1]["winner"]], MAIN))
			next.append(_duel([repesca[0]["loser"], repesca[1]["loser"]], REPESCA))
		2:
			results[main[0]["winner"]] = "champion"
			results[main[0]["loser"]] = "runner_up"
			results[repesca[0]["winner"]] = "escaped"
			results[repesca[0]["loser"]] = "gran_lloron"
			finished = true
	for id in managers:
		for u in managers[id]["squad"]:
			u.erase("injured")
	if finished:
		return
	round += 1
	duels = next


func run_to_end() -> void:
	while not finished:
		finish_round()
		next_round()


func id_with(result: String) -> String:
	for id in results:
		if results[id] == result:
			return id
	return ""
