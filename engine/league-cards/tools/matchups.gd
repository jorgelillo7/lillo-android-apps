extends SceneTree
## Same-money squads, each built of one type on top of the canteranos, against each other: the
## triangle should show and no type should rule. -- [money]

const C := preload("res://game/catalog.gd")
const Arena := preload("res://game/arena.gd")
const Market := preload("res://game/market.gd")


func squad_of(type: String, money: int) -> Array:
	var squad := Market.starting_squad()
	for k in money / C.COST[type]:
		squad = Market.place(squad, Market.unit_for({"type": type, "star": ""}))["squad"]
	return squad


func _init() -> void:
	var args := OS.get_cmdline_user_args()
	var money := int(args[0]) if args.size() > 0 else 30
	var types := [C.DEF, C.FWD, C.WNG]
	var line := "%d M: " % money
	for a in types:
		for b in types:
			if types.find(a) >= types.find(b):
				continue
			var won := 0
			for s in 200:
				if Arena.simulate(squad_of(a, money), squad_of(b, money), s)["winner"] == 0:
					won += 1
			line += "%s-%s %d%%  " % [a, b, won / 2]
	print(line)
	quit()
