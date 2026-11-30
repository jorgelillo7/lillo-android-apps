extends GutTest
## The shop, fusion, selling, clauses and the counter tip.

const C := preload("res://game/catalog.gd")
const Market := preload("res://game/market.gd")


func _card(type: String, star := "") -> Dictionary:
	return {"type": type, "star": star}


func _power(squad: Array) -> float:
	var total := 0.0
	for u in squad:
		total += Market.power(u)
	return total


func test_three_alike_fuse_and_canteranos_fill_the_gap() -> void:
	var m := Market.new_manager("a", 100)
	var pool := Market.new_pool()
	for k in 3:
		Market.buy(m, _card(C.DEF), pool)
	assert_eq(m["squad"].size(), C.SQUAD_MAX)
	assert_eq(m["squad"].filter(func(u): return u["type"] == C.DEF and u["level"] == 2).size(), 1)
	assert_eq(m["squad"].filter(func(u): return u["type"] == C.DEF and u["level"] == 1).size(), 0)


func test_a_fusion_makes_the_squad_stronger() -> void:
	var m := Market.new_manager("a", 100)
	var pool := Market.new_pool()
	Market.buy(m, _card(C.WNG), pool)
	Market.buy(m, _card(C.WNG), pool)
	var before := _power(m["squad"])
	var result := Market.buy(m, _card(C.WNG), pool)
	assert_eq(result["fused"], [2])
	assert_gt(_power(m["squad"]), before * 1.3)


func test_each_star_exists_once_in_the_league() -> void:
	var pool := Market.new_pool()
	var a := Market.new_manager("a", 100)
	var b := Market.new_manager("b", 100)
	assert_false(Market.buy(a, _card(C.DEF, "El Muro"), pool).is_empty())
	assert_true(Market.buy(b, _card(C.DEF, "El Muro"), pool).is_empty())
	Market.sell(a, a["squad"].find(a["squad"].filter(func(u): return u["star"] == "El Muro")[0]), pool)
	assert_false(Market.buy(b, _card(C.DEF, "El Muro"), pool).is_empty())


func test_a_buyout_pays_the_clause_and_the_money_arrives_next_shop() -> void:
	var pool := Market.new_pool()
	var victim := Market.new_manager("v", 100)
	Market.buy(victim, _card(C.FWD, "El Tanque"), pool)
	var index: int = victim["squad"].find(victim["squad"].filter(func(u): return u["star"] == "El Tanque")[0])
	var thief := Market.new_manager("t", 100)
	var money_before: int = victim["money"]
	assert_false(Market.buyout(thief, victim, index, pool).is_empty())
	assert_eq(thief["money"], 100 - C.clause_of("El Tanque"))
	assert_eq(victim["money"], money_before)
	assert_eq(victim["pending"], C.clause_of("El Tanque"))
	assert_eq(victim["squad"][index]["level"], 0)
	assert_true(victim["squad"][index]["steps_up"])
	assert_true(thief["squad"].any(func(u): return u["star"] == "El Tanque" and u["debut"]))


func test_a_shield_raises_the_clause_beyond_a_rivals_money() -> void:
	var m := Market.new_manager("a", 100)
	var pool := Market.new_pool()
	Market.buy(m, _card(C.WNG, "La Flecha"), pool)
	var index: int = m["squad"].find(m["squad"].filter(func(u): return u["star"] == "La Flecha")[0])
	var before: int = m["squad"][index]["clause"]
	assert_true(Market.shield(m, index))
	assert_eq(m["squad"][index]["clause"], before + C.SHIELD_RISE)
	assert_true(m["touched"].has("La Flecha"))


func test_selling_gives_half_back_and_leaves_a_canterano() -> void:
	var m := Market.new_manager("a", 50)
	var pool := Market.new_pool()
	Market.buy(m, _card(C.GK), pool)
	var index: int = m["squad"].find(m["squad"].filter(func(u): return u["type"] == C.GK)[0])
	var got := Market.sell(m, index, pool)
	assert_eq(got, C.COST[C.GK] / 2)
	assert_eq(m["squad"][index]["level"], 0)
	assert_eq(Market.sell(m, index, pool), 0)


func test_the_counter_tip_answers_the_biggest_type_only_when_it_is_safe() -> void:
	assert_eq(Market.counter_for({C.DEF: 1, C.FWD: 4, C.WNG: 1, C.GK: 1}), C.DEF)
	assert_eq(Market.counter_for({C.DEF: 0, C.FWD: 3, C.WNG: 3, C.GK: 1}), "", "a tie gives no tip")
	assert_eq(Market.counter_for({C.DEF: 0, C.FWD: 4, C.WNG: 3, C.GK: 1}), "", "defenders would fall to the wingers")


func test_rerolls_get_dearer_and_interest_is_capped() -> void:
	assert_eq(C.reroll_cost(0), C.REROLL)
	assert_eq(C.reroll_cost(2), C.REROLL + 2)
	assert_eq(C.interest(25), 2)
	assert_eq(C.interest(500), C.INTEREST_MAX)
	assert_eq(C.income(0), C.INCOME_BASE)
	assert_eq(C.income(50), C.INCOME_MAX)


func test_an_injured_star_cannot_be_bought_out() -> void:
	var pool := Market.new_pool()
	var victim := Market.new_manager("v", 100)
	Market.buy(victim, _card(C.GK, "El Pulpo"), pool)
	var index: int = victim["squad"].find(victim["squad"].filter(func(u): return u["star"] == "El Pulpo")[0])
	victim["squad"][index]["injured"] = true
	assert_true(Market.buyout(Market.new_manager("t", 200), victim, index, pool).is_empty())


func test_a_full_squad_drops_a_canterano_of_its_biggest_type_first() -> void:
	var m := Market.new_manager("a", 100)
	var pool := Market.new_pool()
	Market.buy(m, _card(C.WNG), pool)
	Market.buy(m, _card(C.FWD), pool)
	var shape := Market.counts(m["squad"])
	assert_eq(shape[C.DEF], 2, "the front line stays")
	assert_eq(m["squad"].size(), C.SQUAD_MAX)


func test_a_pair_brings_two_for_less_and_can_complete_a_fusion() -> void:
	var m := Market.new_manager("a", 100)
	var pool := Market.new_pool()
	var pair := {"type": C.DEF, "star": "", "kind": C.PAIR}
	assert_eq(Market.price(pair), 2 * C.COST[C.DEF] - C.PAIR_DISCOUNT)
	Market.buy(m, pair, pool)
	assert_eq(m["squad"].filter(func(u): return u["type"] == C.DEF and u["level"] == 1).size(), 2)
	assert_eq(m["money"], 100 - Market.price(pair))
	var result := Market.buy(m, _card(C.DEF), pool)
	assert_eq(result["fused"], [2])
	assert_eq(m["squad"].size(), C.SQUAD_MAX)


func test_a_promesa_is_cheap_and_plays_as_bought_from_his_second_asalto() -> void:
	var m := Market.new_manager("a", 10)
	var pool := Market.new_pool()
	var kid := {"type": C.FWD, "star": "", "kind": C.PROSPECT}
	assert_eq(Market.price(kid), C.PROSPECT_COST)
	Market.buy(m, kid, pool)
	var prospects: Array = m["squad"].filter(func(u): return u.get("prospect", false))
	assert_eq(prospects.size(), 1, "a full squad drops a plain canterano, not the promesa")
	assert_eq(prospects[0]["level"], 0)
	assert_eq(Market.promote(m, pool), [C.FWD])
	assert_eq(m["squad"].filter(func(u): return u.get("prospect", false)).size(), 0)
	assert_eq(m["squad"].filter(func(u): return u["type"] == C.FWD and u["level"] == 1).size(), 1)
	assert_eq(m["squad"].size(), C.SQUAD_MAX)


func test_a_promesa_can_be_sold() -> void:
	var m := Market.new_manager("a", 10)
	var pool := Market.new_pool()
	Market.buy(m, {"type": C.WNG, "star": "", "kind": C.PROSPECT}, pool)
	var index: int = m["squad"].find(m["squad"].filter(func(u): return u.get("prospect", false))[0])
	assert_eq(Market.sell(m, index, pool), int(C.PROSPECT_COST * C.SELL_SHARE))
	assert_false(m["squad"][index].get("prospect", false))


func test_a_shop_never_shows_the_same_card_twice() -> void:
	var rng := RandomNumberGenerator.new()
	var kinds := {}
	for seed in 300:
		rng.seed = seed
		var shop := Market.draw_shop(Market.new_pool(), rng)
		var seen := {}
		for card in shop:
			var key := "%s/%s/%s" % [card["type"], card["star"], Market.kind(card)]
			assert_false(seen.has(key), "shop %d repeats %s" % [seed, key])
			seen[key] = true
			kinds[Market.kind(card)] = true
			if card["type"] == C.GK:
				assert_eq(Market.kind(card), C.SINGLE, "keepers come single")
	assert_eq(kinds.size(), 3, "singles, pairs and promesas all turn up")
