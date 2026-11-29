extends GutTest
## Each TOC shows one rule in play.

const C := preload("res://game/catalog.gd")
const Market := preload("res://game/market.gd")
const AI := preload("res://game/ai.gd")


func _with_star(id: String, star: String, money := 0) -> Dictionary:
	var m := Market.new_manager(id, money)
	var pool := Market.new_pool()
	m["money"] += C.star(star)["value"]
	Market.buy(m, {"type": C.star(star)["type"], "star": star}, pool)
	return m


func _ctx(rival: Dictionary, league: Array, toc: String, seed: int, extra := {}) -> Dictionary:
	var pool := Market.new_pool()
	for o in league:
		for u in o["squad"]:
			pool["stars"].erase(u["star"])
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	return {"rival_seen": rival.get("squad", []), "rival": rival, "league": league, "pool": pool, "rng": rng,
		"skill": 1.0, "toc": toc}.merged(extra, true)


func _bought_out(actions: Array) -> Array:
	return actions.filter(func(a): return a["kind"] == "buyout")


func test_the_patient_one_never_buys_out() -> void:
	for seed in 30:
		var victim := _with_star("v", "La Roca")
		var m := Market.new_manager("pablo", 200)
		assert_true(_bought_out(AI.shop_turn(m, _ctx(victim, [victim], "patient", seed))).is_empty())


func test_the_hunter_goes_only_for_the_leader() -> void:
	for seed in 30:
		var rich := _with_star("rich", "La Roca", 50)
		var rival := _with_star("rival", "El Muro")
		var m := Market.new_manager("fabio", 200)
		for a in _bought_out(AI.shop_turn(m, _ctx(rival, [rival, rich], "hunter", seed, {"leader": "rich"}))):
			assert_eq(a["from"], "rich")


func test_the_collector_pays_anything_for_his_favourites() -> void:
	var taken := 0
	for seed in 40:
		var victim := _with_star("v", "La Gacela")
		var m := Market.new_manager("javi", 200)
		for a in _bought_out(AI.shop_turn(m, _ctx(victim, [victim], "collector", seed, {"skill": 0.0}))):
			assert_eq(a["star"], "La Gacela")
			taken += 1
	assert_between(taken, 6, 22, "at the lowest skill, about a third of the time")


func test_the_last_minute_one_prefers_what_you_just_touched() -> void:
	var touched := 0
	var other := 0
	for seed in 80:
		var victim := _with_star("v", "El Muro")
		var pool := Market.new_pool()
		victim["money"] += 30
		Market.buy(victim, {"type": C.WNG, "star": "La Flecha"}, pool)
		victim["touched"] = ["La Flecha"]
		var m := Market.new_manager("ruben", 200)
		for a in _bought_out(AI.shop_turn(m, _ctx(victim, [victim], "last_minute", seed))):
			if a["star"] == "La Flecha":
				touched += 1
			else:
				other += 1
	assert_gt(touched, other * 3)


func test_the_speculator_sells_every_shop() -> void:
	var m := Market.new_manager("lucen", 40)
	var pool := Market.new_pool()
	Market.buy(m, {"type": C.DEF, "star": ""}, pool)
	var actions := AI.shop_turn(m, _ctx({}, [], "speculator", 4))
	assert_true(actions.any(func(a): return a["kind"] == "sell"))


func test_the_farmer_shields_his_stars() -> void:
	var m := _with_star("manu", "El Pulpo", 30)
	var actions := AI.shop_turn(m, _ctx({}, [], "farmer", 2, {"skill": 0.0}))
	assert_true(actions.any(func(a): return a["kind"] == "shield" and a["star"] == "El Pulpo"))


func test_lillogafes_buyouts_arrive_injured_and_open_the_veda() -> void:
	var seen := 0
	for seed in 60:
		var victim := _with_star("v", "La Roca")
		var m := Market.new_manager("gafe", 200)
		for a in _bought_out(AI.shop_turn(m, _ctx(victim, [victim], "arsonist", seed))):
			seen += 1
			assert_true(a["injured"])
			assert_true(a["veda"])
			assert_true(m["squad"].filter(func(u): return u["star"] == "La Roca")[0].get("injured", false))
	assert_gt(seen, 0)
