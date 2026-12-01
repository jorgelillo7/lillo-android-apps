extends RefCounted
## A tournament of eight seats (the seven managers and the guest; the player sits in one): a knockout
## of three rounds and, from round two, the Repesca de los Llorones: the quarter-final losers play
## to save themselves, and the two who lose again meet in the final del llanto, whose loser is el
## Gran Llorón.
## Each duel is best of three asaltos with a shop before each. Every random draw has its own stream,
## so one tap more in a shop never changes the bracket, the other shops or the battles.
## Each seat has its power (C.POWERS), whoever sits there, the player included.

const C := preload("res://game/catalog.gd")
const Market := preload("res://game/market.gd")
const Arena := preload("res://game/arena.gd")
const AI := preload("res://game/ai.gd")

const MAIN := "main"
const REPESCA := "repesca"
## Early movers shop first, the last-minute one last, after seeing everyone's moves.
## Type names for what the powers say.
const PLURAL := {C.DEF: "defensas", C.FWD: "delanteros", C.WNG: "extremos", C.GK: "porteros"}
const SINGLE := {C.DEF: "defensa", C.FWD: "delantero", C.WNG: "extremo", C.GK: "portero"}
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
## When the player calls the rally in his own duels: C.RALLY_NEVER until he taps ¡VAMOS!
## (rally()), C.RALLY_AUTO for the demo and the balance tools.
var player_rally := C.RALLY_NEVER
## The player's last asalto before it was settled, so rally() can play it again: the duel, its
## index, both managers and what the asalto earned.
var _undo := {}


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
	var d := {"ids": ids, "hearts": [C.HEARTS, C.HEARTS], "asalto": 0, "winner": "", "loser": "", "bracket": bracket,
		"coin": "", "cup": ""}
	if ids.has("ruben"):
		d["coin"] = "todo" if stream(["coin", round, ids]).randf() < 0.5 else "nada"
	return d


## The field type `squad` has most of; a tie is settled by `rng`.
static func _favourite_type(squad: Array, rng: RandomNumberGenerator) -> String:
	var shape := Market.counts(squad)
	var most := 0
	for t in [C.DEF, C.FWD, C.WNG]:
		most = maxi(most, shape[t])
	var top := [C.DEF, C.FWD, C.WNG].filter(func(t): return shape[t] == most)
	return top[rng.randi() % top.size()]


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


## Opens the shop phase: clause money arrives, last asalto's debuts and step-ups end, promesas who
## played become bought players, every manager
## but the last-minute ones shops (so the player sees the rival's line-up for this asalto before
## buying), and the player gets five cards.
## Returns what happened to the player: {against_you, veda, rival_actions}.
func open_asalto() -> Dictionary:
	for id in managers:
		var m: Dictionary = managers[id]
		m["money"] += m["pending"]
		m["pending"] = 0
		m["touched"] = []
	boost = 0.0
	for id in managers:
		for u in managers[id]["squad"]:
			u.erase("debut")
			u.erase("steps_up")
			if u.get("heals", false):
				u.erase("injured")
				u.erase("heals")
		Market.promote(managers[id], pool)
	managers["pablo"]["money"] += C.CHANCHULLO
	managers[C.GUEST]["money"] += C.NEWCOMER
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
			"leader": leader(), "shop_size": C.SHOP_SIZE - 1 if opp == "manu" else C.SHOP_SIZE}
		var actions := AI.shop_turn(m, ctx)
		for a in actions:
			if a["kind"] != "buyout":
				continue
			a.merge(_jinx(id, a["star"]), true)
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
	var size := C.SHOP_SIZE - 1 if rival_id() == "manu" else C.SHOP_SIZE
	var drawn := Market.draw_shop(pool, stream(["shop", round, managers[me]["asaltos"], rerolls]), size)
	if not coaching() or rerolls > 0:
		return drawn
	# The lesson's shop: a pair and a single of the counter type, which fuse when both are bought.
	var lesson := lesson_type()
	var others := []
	for attempt in 6:
		for card in drawn:
			if others.size() < size - 2 and (card["star"] != "" or card["type"] != lesson) and not others.has(card):
				others.append(card)
		drawn = Market.draw_shop(pool, stream(["shop", "lesson", attempt]), size)
	others.insert(mini(1, others.size()), {"type": lesson, "star": "", "kind": C.PAIR})
	others.insert(mini(3, others.size()), {"type": lesson, "star": "", "kind": C.SINGLE})
	return others


## Whether this is the shop the first tournament walks through: its first asalto.
func coaching() -> bool:
	return tutorial and round == 0 and managers[me]["asaltos"] == 0 and player_active()


## The type the first shop teaches: the answer to the rival's biggest type (defenders against
## Fabio's forwards).
func lesson_type() -> String:
	var answer := Market.counter_for(Market.counts(managers[rival_id()]["squad"]))
	return answer if answer != "" else C.DEF


## The walk-through's step in the first shop, one control each: "buy" (the lesson's pair),
## "fuse" (one more of its type, for three alike) and "arena". {step, index}, where index is the
## shop card to tap or -1 for the arena button; {} outside the first shop. A step that cannot be
## taken (the card is gone or too dear) gives way to the next.
func coach_step() -> Dictionary:
	if not coaching():
		return {}
	var lesson := lesson_type()
	var m: Dictionary = managers[me]
	var bought: Array = m["squad"].filter(func(u): return u["star"] == "" and u["type"] == lesson and u["level"] >= 1)
	if bought.is_empty():
		var pair := _lesson_card(lesson, func(card): return Market.kind(card) == C.PAIR)
		if pair >= 0:
			return {"step": "buy", "index": pair}
	if not bought.any(func(u): return u["level"] >= 2):
		var fuse := _lesson_card(lesson, func(card): return bought.size() + Market.adds(card) >= 3)
		if fuse >= 0:
			return {"step": "fuse" if not bought.is_empty() else "buy", "index": fuse}
	return {"step": "arena", "index": -1}


## The first affordable basic card of `type` in the shop that `fits`, or -1.
func _lesson_card(type: String, fits: Callable) -> int:
	for i in shop.size():
		var card: Dictionary = shop[i]
		if card["star"] == "" and card["type"] == type and Market.price(card) <= managers[me]["money"] and fits.call(card):
			return i
	return -1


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


## The player buys out the rival's star at `index`; {} when it cannot. Carries injured / fired
## when the player is lillogafe.
func buyout(index: int) -> Dictionary:
	var name: String = managers[rival_id()]["squad"][index]["star"]
	var result := Market.buyout(managers[me], managers[rival_id()], index, pool)
	if result.is_empty():
		return result
	return result.merged(_jinx(me, name), true)


## Lillogafe's power on a star it just bought out: injured for the coming asalto, or fired up for
## the rest of the duel, debut skipped.
## {injured, fired}, both false for anyone else.
func _jinx(id: String, star: String) -> Dictionary:
	if id != "gafe":
		return {"injured": false, "fired": false}
	var injured := stream(["gafe", star, lockstep]).randf() < C.JINX
	for u in managers[id]["squad"]:
		if u["star"] == star:
			if injured:
				u["injured"] = true
				u["heals"] = true
			else:
				u["form"] = u.get("form", 1.0) * C.FIRED
				u.erase("debut")
	return {"injured": injured, "fired": not injured}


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
		var battle := _powers(d, k)
		var squads: Array = battle["squads"]
		var rallies := [C.RALLY_AUTO, C.RALLY_AUTO]
		var mine: bool = d["ids"].has(me)
		if mine:
			rallies[d["ids"].find(me)] = player_rally
			_undo = {"duel": d.duplicate(true), "k": k, "squads": squads,
				"managers": [managers[d["ids"][0]].duplicate(true), managers[d["ids"][1]].duplicate(true)]}
		var settled := _settle(d, k, squads, rallies)
		if mine:
			report = {"rival_actions": rival_actions, "against_you": against_you, "veda": veda, "powers": battle["said"],
				"squads": squads}
			report.merge(settled)
	if report.is_empty():
		missed.append_array(against_you)
	for id in managers:
		if _opponent(id) == "":
			managers[id]["money"] += C.INCOME_BASE
	lockstep += 1
	return report


## Plays asalto `d` (index `k`) between `squads` with `rallies`, and settles it: hearts, money,
## the winner when the duel is over. What the player's report needs about it.
func _settle(d: Dictionary, k: int, squads: Array, rallies: Array) -> Dictionary:
	var result := Arena.simulate(squads[0], squads[1], hash([seed, "battle", round, k, d["asalto"]]), rallies)
	d["asalto"] += 1
	var earned := [0, 0]
	for side in 2:
		var m: Dictionary = managers[d["ids"][side]]
		earned[side] = C.income(m["asaltos"]) + C.interest(m["money"])
		if d["ids"][side] == "ruben" and d["coin"] == "nada":
			earned[side] += C.NOTHING_SAVINGS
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
	var side: int = d["ids"].find(me)
	return {"result": result, "hearts": d["hearts"].duplicate(), "done": d["winner"] != "",
		"winner": d["winner"], "side": side, "earned": earned[side] if side >= 0 else 0}


## The player calls ¡VAMOS! at turn `tick` of the asalto just fought: it is played again from the
## same seed with the rally (the turns before it come out the same) and settled anew. The fresh
## {result, hearts, done, winner, side, earned}, or {} when there is nothing to play again.
func rally(tick: int) -> Dictionary:
	if _undo.is_empty():
		return {}
	var d: Dictionary = duels[_undo["k"]]
	var before: Dictionary = _undo["duel"]
	for key in before:
		d[key] = before[key].duplicate(true) if before[key] is Array or before[key] is Dictionary else before[key]
	for side in 2:
		var id: String = d["ids"][side]
		managers[id]["money"] = _undo["managers"][side]["money"]
		managers[id]["asaltos"] = _undo["managers"][side]["asaltos"]
	var rallies := [C.RALLY_AUTO, C.RALLY_AUTO]
	rallies[d["ids"].find(me)] = tick
	var settled := _settle(d, _undo["k"], _undo["squads"], rallies)
	_undo = {}
	return settled


## The squads of duel `d` (index `k`) as they play this asalto, after both seats' powers, and what
## the powers did: {squads: [a, b], said: [{id, text}]}. The managers' own squads are untouched.
func _powers(d: Dictionary, k: int) -> Dictionary:
	var ids: Array = d["ids"]
	var squads := [managers[ids[0]]["squad"].duplicate(true), managers[ids[1]]["squad"].duplicate(true)]
	var said := []
	var tags := [round, k, d["asalto"]]
	for side in 2:
		var id: String = ids[side]
		var own: Array = squads[side]
		var other: Array = squads[1 - side]
		var name: String = info(id)["name"]
		match id:
			"pablo":
				var rng := stream(["sanction"] + tags)
				var playing := range(own.size()).filter(func(i): return own[i]["level"] > 0 and not own[i].get("injured", false))
				if not playing.is_empty() and rng.randf() < C.SANCTION:
					var i: int = playing[rng.randi() % playing.size()]
					own[i]["injured"] = true
					said.append({"id": id, "text": "ALINEACIÓN INDEBIDA: %s se queda sin %s" % [name, _unit_name(own[i])]})
			"ruben":
				_scale(own, C.ALL if d["coin"] == "todo" else C.NOTHING)
				if d["asalto"] == 0:
					said.append({"id": id, "text": "%s va a %s" % [name, d["coin"].to_upper()]})
			"javi":
				var mine := AI.strength(own, Market.counts(other))
				var theirs := AI.strength(other, Market.counts(own))
				if mine > theirs * C.FAVOURITE_BY:
					_scale(own, C.CLEAR)
					said.append({"id": id, "text": "%s lo ve clarísimo... (−5%%)" % name})
				elif mine * C.FAVOURITE_BY < theirs:
					_scale(own, C.NOBODY)
					said.append({"id": id, "text": "Nadie da un duro por %s (+15%%)" % name})
			"lucen":
				d["cup"] = _favourite_type(own, stream(["cup"] + tags))
				for squad in squads:
					_scale(squad, C.CUP, d["cup"])
				said.append({"id": id, "text": "COPA LUCEN: los %s pegan +20%%" % PLURAL[d["cup"]]})
	for side in 2:
		if ids[side] != "fabio":
			continue
		var rng := stream(["info"] + tags)
		var right := rng.randf() < C.INFO_RIGHT
		var target: Array = squads[1 - side] if right else squads[side]
		var best := -1
		for i in target.size():
			if not target[i].get("injured", false) and (best < 0 or Market.power(target[i]) > Market.power(target[best])):
				best = i
		if best >= 0:
			target[best]["form"] = target[best].get("form", 1.0) * C.PARTY
			var whose: String = info(ids[1 - side] if right else ids[side])["name"]
			var text := "INFO DE DENTRO: %s de %s se fue de fiesta" if right else "ERA UN VACILE: %s de %s se fue de fiesta"
			said.append({"id": "fabio", "text": text % [_unit_name(target[best]), whose]})
	return {"squads": squads, "said": said}


static func _unit_name(u: Dictionary) -> String:
	return u["star"] if u["star"] != "" else "un " + SINGLE[u["type"]]


## Scales the form of every unit in `squad`, or of those of `type`.
static func _scale(squad: Array, by: float, type := "") -> void:
	for u in squad:
		if type == "" or u["type"] == type:
			u["form"] = u.get("form", 1.0) * by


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
			u.erase("form")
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
