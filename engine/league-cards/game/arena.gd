extends RefCounted
## One asalto between two squads, simulated from a seed into an event log the view replays.
## An event: [side, index, target side, target index, damage, fell, got up, target hp share, ability].

const C := preload("res://game/catalog.gd")


## Hit points and attack of one unit, before the chant; `form` (a seat's power) scales both.
static func stats(unit: Dictionary) -> Dictionary:
	var mult: float = C.star(unit["star"])["mult"] if unit["star"] != "" else C.LEVEL_MULT[unit["level"]]
	mult *= unit.get("form", 1.0)
	var base: Dictionary = C.BASE[unit["type"]]
	return {"hp": base["hp"] * mult, "atk": base["atk"] * mult}


## Types with the chant: three or more bought units (canteranos do not sing).
static func chants(squad: Array) -> Array:
	var counts := {}
	for u in squad:
		if u["level"] > 0 and not u.get("injured", false):
			counts[u["type"]] = counts.get(u["type"], 0) + 1
	var out := []
	for t in counts:
		if counts[t] >= C.CHANT_COUNT:
			out.append(t)
	return out


static func _fighters(squad: Array, side: int) -> Array:
	var out := []
	var singing := chants(squad)
	for i in squad.size():
		var u: Dictionary = squad[i]
		if u.get("injured", false):
			continue
		var s := stats(u)
		# The buyout's debut lives here, not in stats(): place() must still see the star at full worth.
		var debut: bool = u.get("debut", false)
		var k: float = (C.DEBUT_FORM if debut else 1.0) * (C.STEP_UP if u.get("steps_up", false) else 1.0)
		s = {"hp": s["hp"] * k, "atk": s["atk"] * k}
		var hp: float = s["hp"] * (1.0 + C.CHANT_HP if singing.has(u["type"]) else 1.0)
		var star: bool = u["star"] != "" and not debut
		var ability: String = C.ABILITY[u["type"]] if star else ""
		var revives := 0
		if u["type"] == C.GK:
			revives = 2 if star else 1
		out.append({"side": side, "i": i, "type": u["type"], "hp": hp, "max": hp, "atk": s["atk"],
			"charged": false, "revives": revives, "ability": ability,
			"wall": C.WALL_HITS if ability == "wall" else 0})
	return out


static func _alive(list: Array) -> Array:
	return list.filter(func(f): return f["hp"] > 0.0)


static func _nearest(enemies: Array) -> Array:
	var row := 99
	for f in enemies:
		row = mini(row, C.ROW[f["type"]])
	return enemies.filter(func(f): return C.ROW[f["type"]] == row)


## Wingers shoot past the front at defenders; a forward's first charge goes for the wingers;
## everyone else hits the nearest row standing.
static func targets(attacker: Dictionary, enemies: Array) -> Array:
	var prey: String = C.BEATS.get(attacker["type"], "")
	var hunts: bool = attacker["type"] == C.WNG or (attacker["type"] == C.FWD and not attacker["charged"])
	if hunts:
		var hunted := enemies.filter(func(f): return f["type"] == prey)
		if not hunted.is_empty():
			return hunted
	return _nearest(enemies)


static func damage(attacker: Dictionary, target: Dictionary) -> float:
	var dmg: float = attacker["atk"]
	if C.BEATS.get(attacker["type"], "") == target["type"]:
		dmg *= C.ADVANTAGE
	elif C.BEATS.get(target["type"], "") == attacker["type"]:
		dmg /= C.ADVANTAGE
	if attacker["type"] == C.FWD and not attacker["charged"]:
		dmg *= 1.5
	return dmg


static func _strike(f: Dictionary, t: Dictionary, rng: RandomNumberGenerator, ability: String) -> Array:
	var dmg := damage(f, t) * rng.randf_range(0.8, 1.2)
	var used := ability
	if t["wall"] > 0:
		t["wall"] -= 1
		dmg *= 0.5
		used = "wall"
	t["hp"] -= dmg
	var fell := false
	var got_up := false
	if t["hp"] <= 0.0:
		if t["revives"] > 0:
			t["revives"] -= 1
			t["hp"] = t["max"] if t["ability"] == "saves" else t["max"] * 0.5
			got_up = true
			if t["ability"] == "saves":
				used = "saves"
		else:
			fell = true
	return [f["side"], f["i"], t["side"], t["i"], dmg, fell, got_up, maxf(t["hp"], 0.0) / t["max"], used]


## {winner: 0, 1 or -1 when both fall, ticks: [[event]], standing: [a, b]}
static func simulate(a: Array, b: Array, seed: int) -> Dictionary:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	var sides := [_fighters(a, 0), _fighters(b, 1)]
	var ticks := []
	for tick in C.MAX_TICKS:
		var order: Array = _alive(sides[0]) + _alive(sides[1])
		for k in range(order.size() - 1, 0, -1):
			var j := rng.randi() % (k + 1)
			var tmp = order[k]
			order[k] = order[j]
			order[j] = tmp
		var events := []
		for f in order:
			if f["hp"] <= 0.0:
				continue
			var shots := 2 if f["ability"] == "double" else 1
			for shot in shots:
				var enemies := _alive(sides[1 - f["side"]])
				if enemies.is_empty():
					break
				var pool := targets(f, enemies)
				var t: Dictionary = pool[rng.randi() % pool.size()]
				if f["ability"] == "ram" and not f["charged"]:
					var row := enemies.filter(func(e): return e["type"] == t["type"])
					for k in mini(C.RAM_TARGETS, row.size()):
						events.append(_strike(f, row[k], rng, "ram"))
				else:
					events.append(_strike(f, t, rng, "double" if shot == 1 else ""))
				if f["type"] == C.FWD:
					f["charged"] = true
		ticks.append(events)
		if _alive(sides[0]).is_empty() or _alive(sides[1]).is_empty():
			break
	var left := [_alive(sides[0]), _alive(sides[1])]
	var winner := -1
	if left[0].size() > 0 and left[1].size() == 0:
		winner = 0
	elif left[1].size() > 0 and left[0].size() == 0:
		winner = 1
	elif left[0].size() > 0:
		winner = 0 if _share(sides[0]) >= _share(sides[1]) else 1
	return {"winner": winner, "ticks": ticks, "standing": [left[0].size(), left[1].size()]}


static func _share(list: Array) -> float:
	var hp := 0.0
	var total := 0.0
	for f in list:
		hp += maxf(f["hp"], 0.0)
		total += f["max"]
	return hp / maxf(total, 1.0)
