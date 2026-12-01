extends SceneTree
## Plays many tournaments with set player strategies and prints how far each gets.
## scripts/godot.sh --headless --path engine/league-cards --script res://tools/balance.gd -- [runs] [levels] [strategies] [seats]
## e.g. -- 500 1,3,5 normal,listo gafe,guest (the seat the player sits in, with its power; guest by default)

const C := preload("res://game/catalog.gd")
const T := preload("res://game/tournament.gd")
const AI := preload("res://game/ai.gd")

const STRATEGIES := {
	"pasivo": {"skill": -1.0},
	"al azar": {"skill": 0.0, "keep": 0.0},
	"novato": {"skill": 0.3, "keep": 0.1},
	"normal": {"skill": 0.6, "keep": 0.0},
	"listo": {"skill": 1.0, "keep": 0.0, "shield_all": true},
	"caza estrellas": {"skill": 0.6, "keep": 0.0, "star_hunt": true},
	"siempre clausula": {"skill": 0.6, "keep": 0.0, "buyout_always": true},
	"normal sin cláusulas": {"skill": 0.6, "keep": 0.0, "clause_rate": 0.0},
	"listo sin cláusulas": {"skill": 1.0, "keep": 0.0, "shield_all": true, "clause_rate": 0.0},
	"roba porteros": {"skill": 0.6, "keep": 0.0, "buyout_always": true, "buyout_type": C.GK},
	"salta la 1ª": {"skill": 1.0, "keep": 0.0, "shield_all": true, "skip_first": true},
	"solo DEF": {"skill": 1.0, "keep": 0.0, "only_type": C.DEF},
	"solo DEL": {"skill": 1.0, "keep": 0.0, "only_type": C.FWD},
	"solo EXT": {"skill": 1.0, "keep": 0.0, "only_type": C.WNG},
}


func play(strategy: Dictionary, seed: int, level: int, seat: String) -> Dictionary:
	var t := T.new(seed, level, seat)
	t.player_rally = C.RALLY_AUTO if strategy.get("skill", 0.0) >= 0.0 else C.RALLY_NEVER
	var stats := {"duels": 0, "comebacks": 0, "lost_first": 0, "snowball": 0, "asaltos": 0, "ticks": 0,
		"thief_duels": 0, "thief_won": 0, "robbed_duels": 0, "robbed_won": 0, "thief_first": 0, "thief_first_won": 0}
	while not t.finished:
		while not t.round_done():
			var opened := t.open_asalto()
			if t.player_active() and not opened["against_you"].is_empty():
				t.player_duel()["robbed"] = true
			var skip: bool = strategy.get("skip_first", false) and t.player_active() and t.player_duel()["asalto"] == 0
			if t.player_active() and strategy["skill"] >= 0.0 and not skip:
				var rival: String = t.rival_id()
				var ctx := strategy.merged({"rival_seen": t.managers[rival]["squad"], "rival": t.managers[rival],
					"league": [t.managers[rival]], "pool": t.pool, "rng": t.stream(["player", t.lockstep]), "toc": ""})
				ctx["shop_size"] = C.SHOP_SIZE - 1 if rival == "manu" else C.SHOP_SIZE
				for a in AI.shop_turn(t.managers[t.me], ctx):
					if a["kind"] == "buyout":
						t._jinx(t.me, a["star"])
						t.player_duel()["bought"] = true
			var was_active := t.player_active()
			var report: Dictionary = t.fight()
			if was_active and not report.is_empty():
				stats["asaltos"] += 1
				stats["ticks"] += report["result"]["ticks"].size()
				var d: Dictionary = t.player_duel()
				if not report["against_you"].is_empty():
					d["robbed"] = true
				if d.get("bought", false) and not d.has("bought_at"):
					d["bought_at"] = d["asalto"]
					d["bought_asalto_won"] = report["result"]["winner"] == report["side"]
				if d["asalto"] == 1:
					d["first"] = report["result"]["winner"]
				if report["done"]:
					stats["duels"] += 1
					var won: bool = report["winner"] == t.me
					if d.get("bought", false):
						stats["thief_duels"] += 1
						stats["thief_won"] += int(won)
						stats["thief_first"] += 1
						stats["thief_first_won"] += int(d.get("bought_asalto_won", false))
					if d.get("robbed", false):
						stats["robbed_duels"] += 1
						stats["robbed_won"] += int(won)
					var first: int = d.get("first", -1)
					if first >= 0 and first != report["side"]:
						stats["lost_first"] += 1
						if won:
							stats["comebacks"] += 1
					if first >= 0 and (first == report["side"]) == won:
						stats["snowball"] += 1
		t.next_round()
	stats["result"] = t.results[t.me]
	stats["champion"] = t.id_with("champion")
	return stats


func _init() -> void:
	var args := OS.get_cmdline_user_args()
	var runs := int(args[0]) if args.size() > 0 else 200
	var levels := [1]
	if args.size() > 1:
		levels = Array(args[1].split(",")).map(func(s): return int(s))
	var names: Array = STRATEGIES.keys()
	if args.size() > 2:
		names = Array(args[2].split(","))
	var seats := [C.GUEST]
	if args.size() > 3:
		seats = Array(args[3].split(","))
	for seat in seats:
		for level in levels:
			_report(runs, level, names, seat)
	quit()


func _report(runs: int, level: int, names: Array, seat: String) -> void:
	print("== %s, división %d (%s), habilidad rival %s" % [seat, level, C.DIVISIONS[level - 1],
		[C.skill(0, level), C.skill(1, level), C.skill(2, level)]])
	print("%-17s %6s %6s %6s %6s %8s %8s %6s %6s" % ["estrategia", "semis", "final", "campeón", "llorón",
		"remonta", "bola", "asalt", "ticks"])
	var champions := {}
	for name in names:
		var s: Dictionary = STRATEGIES[name]
		var count := {}
		var totals := {"duels": 0, "comebacks": 0, "lost_first": 0, "snowball": 0, "asaltos": 0, "ticks": 0,
			"thief_duels": 0, "thief_won": 0, "robbed_duels": 0, "robbed_won": 0, "thief_first": 0, "thief_first_won": 0}
		for r in runs:
			var st := play(s, 1000 + r, level, seat)
			count[st["result"]] = count.get(st["result"], 0) + 1
			champions[st["champion"]] = champions.get(st["champion"], 0) + 1
			for k in totals:
				totals[k] += st[k]
		var reached_semi: int = count.get("semi", 0) + count.get("runner_up", 0) + count.get("champion", 0)
		var reached_final: int = count.get("runner_up", 0) + count.get("champion", 0)
		print("%-17s %5d%% %5d%% %5d%% %5d%% %7d%% %7d%% %6.1f %6.1f" % [name, 100 * reached_semi / runs,
			100 * reached_final / runs, 100 * count.get("champion", 0) / runs, 100 * count.get("gran_lloron", 0) / runs,
			100 * totals["comebacks"] / maxi(totals["lost_first"], 1), 100 * totals["snowball"] / maxi(totals["duels"], 1),
			float(totals["asaltos"]) / runs, float(totals["ticks"]) / maxi(totals["asaltos"], 1)])
		print("   duels after your buyout: %d, won %.1f%% (the asalto of the buyout won %.1f%%); duels you were bought out in: %d, won %.1f%%" % [
			totals["thief_duels"], 100.0 * totals["thief_won"] / maxi(totals["thief_duels"], 1),
			100.0 * totals["thief_first_won"] / maxi(totals["thief_first"], 1),
			totals["robbed_duels"], 100.0 * totals["robbed_won"] / maxi(totals["robbed_duels"], 1)])
	var line := "campeones (todas las estrategias): "
	for id in champions:
		line += "%s %d%%  " % ["Tú" if id == seat else C.real(id)["name"], 100 * champions[id] / (runs * names.size())]
	print(line)
