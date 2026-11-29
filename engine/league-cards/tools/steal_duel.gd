extends SceneTree
## How much a buyout decides the asalto right after it: for six stars (three keepers, three field
## stars), the thief's win rate against the victim before and after Market.buyout, through the real
## Arena.simulate over 400 seeds, with seven level-1 squads and with two level-2 units each. Also
## prints the thief with the star against a plain squad, and a plain unit in the star's place, to
## tell the star's weight from the victim's gap. Used for 2.0.3's debut and step-up
## (docs/plans/league-cards-2.0.md, "Buyouts, 2.0.3").
## scripts/godot.sh --headless --path engine/league-cards --script res://tools/steal_duel.gd

const C := preload("res://game/catalog.gd")
const Market := preload("res://game/market.gd")
const Arena := preload("res://game/arena.gd")

const SEEDS := 400


var mid := false


func base_squad() -> Array:
	var squad := [{"type": C.GK, "level": 1, "star": "", "paid": 8, "clause": 0}]
	for t in [C.DEF, C.DEF, C.FWD, C.FWD, C.WNG, C.WNG]:
		squad.append({"type": t, "level": 1, "star": "", "paid": C.COST[t], "clause": 0})
	if mid:
		squad[2]["level"] = 2
		squad[6]["level"] = 2
	return squad


func with_star(name: String) -> Array:
	var squad := base_squad()
	var type: String = C.star(name)["type"]
	for i in squad.size():
		if squad[i]["type"] == type:
			squad[i] = Market.unit_for({"type": type, "star": name})
			return squad
	return squad


func rate(a: Array, b: Array) -> float:
	var wins := 0
	for s in SEEDS:
		if Arena.simulate(a, b, s)["winner"] == 0:
			wins += 1
	return 100.0 * wins / SEEDS


func _init() -> void:
	for m in [false, true]:
		mid = m
		print("-- squads: ", "with two level-2 units each" if mid else "seven level-1 units")
		_table()
	quit()


func _table() -> void:
	for name in ["El Pulpo", "La Araña", "El Gato", "El Muro", "El Bisonte", "La Gacela"]:
		var thief := Market.new_manager("a", 100)
		thief["squad"] = base_squad()
		var victim := Market.new_manager("b", 0)
		victim["squad"] = with_star(name)
		var before := rate(thief["squad"], victim["squad"])
		var idx: int = victim["squad"].find_custom(func(u): return u["star"] == name)
		Market.buyout(thief, victim, idx, Market.new_pool())
		var after := rate(thief["squad"], victim["squad"])
		var one_sided := rate(thief["squad"], base_squad())
		var plain: Array = Market.place(base_squad(), {"type": C.star(name)["type"], "level": 1, "star": "", "paid": 6, "clause": 0})["squad"]
		print("   same shape, a plain level-1 instead of the star, vs victim: %5.1f%%" % rate(plain, victim["squad"]))
		print("%-11s thief vs victim before %5.1f%%  after buyout %5.1f%%  (thief+star vs plain squad %5.1f%%)" % [name, before, after, one_sided])
