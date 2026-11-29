extends GutTest
## The asalto: deterministic, the triangle shows, injured units sit out, star abilities work.

const C := preload("res://game/catalog.gd")
const Arena := preload("res://game/arena.gd")
const Market := preload("res://game/market.gd")


func _squad_of(type: String, money: int) -> Array:
	var squad := Market.starting_squad()
	for k in money / C.COST[type]:
		squad = Market.place(squad, Market.unit_for({"type": type, "star": ""}))["squad"]
	return squad


func _unit(type: String, level := 1, star := "") -> Dictionary:
	return {"type": type, "level": level, "star": star, "paid": 0, "clause": 0}


func test_same_seed_gives_the_same_asalto() -> void:
	var a := _squad_of(C.DEF, 20)
	var b := _squad_of(C.WNG, 20)
	assert_eq(Arena.simulate(a, b, 42), Arena.simulate(a, b, 42))


func test_each_type_beats_the_one_it_counters_with_the_same_money() -> void:
	for attacker in C.BEATS:
		var won := 0
		for seed in 100:
			if Arena.simulate(_squad_of(attacker, 40), _squad_of(C.BEATS[attacker], 40), seed)["winner"] == 0:
				won += 1
		assert_gt(won, 65, "%s against %s won %d of 100" % [attacker, C.BEATS[attacker], won])


func test_an_injured_unit_sits_out() -> void:
	var a := Market.starting_squad()
	a[1] = _unit(C.DEF, 1, "La Roca")
	a[1]["injured"] = true
	var result := Arena.simulate(a, Market.starting_squad(), 3)
	for tick in result["ticks"]:
		for e in tick:
			assert_false(e[0] == 0 and e[1] == 1, "the injured star attacked")
			assert_false(e[2] == 0 and e[3] == 1, "the injured star was hit")


func test_a_keeper_star_gets_up_twice_at_full_strength() -> void:
	var keeper := [_unit(C.GK, 1, "El Gato")]
	var attackers := []
	for k in 6:
		attackers.append(_unit(C.WNG, 2))
	var result := Arena.simulate(keeper, attackers, 1)
	var saves := 0
	for tick in result["ticks"]:
		for e in tick:
			if e[6]:
				saves += 1
				assert_eq(e[7], 1.0)
				assert_eq(e[8], "saves")
	assert_eq(saves, 2)


func test_a_debuting_star_plays_at_half_without_its_ability() -> void:
	var gato := _unit(C.GK, 1, "El Gato")
	var debut := gato.duplicate()
	debut["debut"] = true
	var fighter: Dictionary = Arena._fighters([debut], 0)[0]
	assert_almost_eq(fighter["max"], Arena.stats(gato)["hp"] * C.DEBUT_FORM, 0.001)
	assert_almost_eq(fighter["atk"], Arena.stats(gato)["atk"] * C.DEBUT_FORM, 0.001)
	assert_eq(fighter["ability"], "")
	assert_eq(fighter["revives"], 1, "one plain save, like a bought keeper")


func test_the_canterano_in_the_gap_steps_up() -> void:
	var kid := Market.canterano(C.FWD)
	var stepping := kid.duplicate()
	stepping["steps_up"] = true
	var fighter: Dictionary = Arena._fighters([stepping], 0)[0]
	assert_almost_eq(fighter["max"], Arena.stats(kid)["hp"] * C.STEP_UP, 0.001)
	assert_almost_eq(fighter["max"], Arena.stats(_unit(C.FWD))["hp"], 0.5, "about a bought player")


func test_the_wall_halves_its_first_four_hits() -> void:
	var wall := [_unit(C.DEF, 1, "El Muro")]
	var result := Arena.simulate(wall, [_unit(C.FWD, 2), _unit(C.FWD, 2)], 5)
	var walled := 0
	for tick in result["ticks"]:
		for e in tick:
			if e[2] == 0 and e[8] == "wall":
				walled += 1
	assert_eq(walled, C.WALL_HITS)


func test_three_bought_units_of_a_type_sing_and_canteranos_do_not() -> void:
	var squad := [_unit(C.DEF), _unit(C.DEF), _unit(C.DEF), _unit(C.FWD, 0), _unit(C.FWD, 0), _unit(C.FWD, 0)]
	assert_eq(Arena.chants(squad), [C.DEF])
