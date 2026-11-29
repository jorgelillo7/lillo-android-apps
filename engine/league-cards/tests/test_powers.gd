extends GutTest
## Each seat's power, whoever sits there: Manu's audio, Fabio's tip-off, Lucen's cup, Pablo's
## chanchullo, Ruben's coin, Javi's predictions, lillogafe's jinx and the guest's bonus.

const C := preload("res://game/catalog.gd")
const T := preload("res://game/tournament.gd")
const Market := preload("res://game/market.gd")
const Arena := preload("res://game/arena.gd")


func _bought(types: Array, level := 1) -> Array:
	return types.map(func(type): return {"type": type, "level": level, "star": "", "paid": C.COST[type], "clause": 0})


func _forms(squad: Array) -> Array:
	return squad.map(func(u): return u.get("form", 1.0))


func test_every_seat_has_a_power() -> void:
	for m in C.MANAGERS + [C.GUEST_INFO]:
		assert_true(C.POWERS.has(m["id"]), m["id"])
		assert_ne(C.power(m["id"])["good"], "")


func test_a_form_scales_a_units_strength() -> void:
	var plain := Arena.stats({"type": C.WNG, "level": 1, "star": ""})
	var fired := Arena.stats({"type": C.WNG, "level": 1, "star": "", "form": C.FIRED})
	assert_almost_eq(fired["atk"], plain["atk"] * C.FIRED, 0.001)
	assert_almost_eq(fired["hp"], plain["hp"] * C.FIRED, 0.001)


func test_a_power_belongs_to_the_seat_whoever_sits_there() -> void:
	var t := T.new(5, 1, "pablo")
	var before: int = t.managers["pablo"]["money"]
	t.open_asalto()
	assert_eq(t.managers["pablo"]["money"], before + C.CHANCHULLO, "the player as Pablo gets the chanchullo")
	var g := T.new(5, 1, C.GUEST)
	before = g.managers[C.GUEST]["money"]
	g.open_asalto()
	assert_eq(g.managers[C.GUEST]["money"], before + C.NEWCOMER)


func test_manus_rival_gets_four_cards() -> void:
	var checked := 0
	for seed in 60:
		var t := T.new(seed, 1, "fabio")
		t.open_asalto()
		assert_eq(t.shop.size(), C.SHOP_SIZE - 1 if t.rival_id() == "manu" else C.SHOP_SIZE)
		if t.rival_id() == "manu":
			checked += 1
	assert_gt(checked, 0)


func test_fabios_tip_off_is_usually_right() -> void:
	var t := T.new(3, 1, C.GUEST)
	var right := 0
	for asalto in 100:
		var d := t._duel(["fabio", "manu"], T.MAIN)
		d["asalto"] = asalto
		var battle := t._powers(d, 0)
		var rival_hit: bool = _forms(battle["squads"][1]).has(C.PARTY)
		var own_hit: bool = _forms(battle["squads"][0]).has(C.PARTY)
		assert_ne(rival_hit, own_hit, "one unit, on one side, goes partying")
		if rival_hit:
			right += 1
	assert_between(right, 55, 85)


func test_lucens_cup_lifts_one_type_for_both_teams() -> void:
	var t := T.new(3, 1, C.GUEST)
	t.managers["lucen"]["squad"] = _bought([C.GK, C.WNG, C.WNG, C.WNG, C.DEF, C.FWD, C.FWD])
	var d := t._duel(["lucen", "manu"], T.MAIN)
	var battle := t._powers(d, 0)
	assert_eq(d["cup"], C.WNG, "the type Lucen has most of")
	for squad in battle["squads"]:
		for u in squad:
			assert_eq(u.get("form", 1.0), C.CUP if u["type"] == C.WNG else 1.0)


func test_pablo_is_sometimes_sanctioned() -> void:
	var t := T.new(3, 1, C.GUEST)
	t.managers["pablo"]["squad"] = _bought([C.GK, C.DEF, C.DEF, C.FWD, C.FWD, C.WNG, C.WNG])
	var sanctioned := 0
	for asalto in 100:
		var d := t._duel(["pablo", "manu"], T.MAIN)
		d["asalto"] = asalto
		var out: Array = t._powers(d, 0)["squads"][0].filter(func(u): return u.get("injured", false))
		assert_lt(out.size(), 2)
		sanctioned += out.size()
	assert_between(sanctioned, 8, 35)
	assert_false(t.managers["pablo"]["squad"].any(func(u): return u.get("injured", false)), "only for that asalto")


func test_rubens_coin_is_todo_or_nada() -> void:
	var coins := {}
	for seed in 30:
		var t := T.new(seed, 1, C.GUEST)
		var d := t._duel(["ruben", "manu"], T.MAIN)
		coins[d["coin"]] = true
		var forms := _forms(t._powers(d, 0)["squads"][0])
		for f in forms:
			assert_eq(f, C.ALL if d["coin"] == "todo" else C.NOTHING)
	assert_eq(coins.keys().size(), 2, "both sides of the coin come up")


func test_javi_plays_worse_as_favourite_and_better_as_underdog() -> void:
	var t := T.new(3, 1, C.GUEST)
	var strong := _bought([C.GK, C.DEF, C.DEF, C.FWD, C.FWD, C.WNG, C.WNG], 2)
	var weak := Market.starting_squad()
	t.managers["javi"]["squad"] = strong
	t.managers["manu"]["squad"] = weak
	var d := t._duel(["javi", "manu"], T.MAIN)
	for f in _forms(t._powers(d, 0)["squads"][0]):
		assert_eq(f, C.CLEAR)
	t.managers["javi"]["squad"] = weak.duplicate(true)
	t.managers["manu"]["squad"] = strong
	for f in _forms(t._powers(d, 0)["squads"][0]):
		assert_eq(f, C.NOBODY)


func test_a_gafe_buyout_either_injures_the_star_for_an_asalto_or_fires_it_up() -> void:
	var outcomes := {"injured": 0, "fired": 0}
	for seed in 40:
		var t := T.new(seed, 1, "gafe")
		t.open_asalto()
		var rival: Dictionary = t.managers[t.rival_id()]
		var star: String = t.pool["stars"][0]
		rival["money"] += 40
		Market.buy(rival, {"type": C.star(star)["type"], "star": star}, t.pool)
		var index: int = rival["squad"].find(rival["squad"].filter(func(u): return u["star"] == star)[0])
		t.managers["gafe"]["money"] = 200
		var result := t.buyout(index)
		assert_ne(result["injured"], result["fired"])
		var unit: Dictionary = t.managers["gafe"]["squad"].filter(func(u): return u["star"] == star)[0]
		if result["injured"]:
			assert_true(unit.get("injured", false))
			outcomes["injured"] += 1
			t.fight()
			t.open_asalto()
			assert_false(unit.get("injured", false), "back for the next asalto")
		else:
			assert_eq(unit.get("form", 1.0), C.FIRED)
			assert_false(unit.get("debut", false), "fired up from the first asalto")
			outcomes["fired"] += 1
	assert_between(outcomes["injured"], 10, 30, "about half and half")
	assert_gt(outcomes["fired"], 0)


func test_anyone_elses_buyout_is_plain() -> void:
	var t := T.new(4, 1, "manu")
	t.open_asalto()
	var rival: Dictionary = t.managers[t.rival_id()]
	var star: String = t.pool["stars"][0]
	rival["money"] += 40
	Market.buy(rival, {"type": C.star(star)["type"], "star": star}, t.pool)
	var index: int = rival["squad"].find(rival["squad"].filter(func(u): return u["star"] == star)[0])
	t.managers["manu"]["money"] = 200
	var result := t.buyout(index)
	assert_false(result["injured"])
	assert_false(result["fired"])
