extends GutTest
## The bracket, the repesca, the random streams, the tutorial, lines and the league market.

const C := preload("res://game/catalog.gd")
const T := preload("res://game/tournament.gd")
const Market := preload("res://game/market.gd")


func _ids(t) -> Array:
	return t.duels.map(func(d): return d["ids"])


func test_the_draw_follows_the_seed() -> void:
	assert_eq(_ids(T.new(7, 1, C.GUEST)), _ids(T.new(7, 1, C.GUEST)))
	assert_ne(_ids(T.new(7, 1, C.GUEST)), _ids(T.new(8, 1, C.GUEST)))


func test_the_draw_is_the_same_whoever_plays() -> void:
	assert_eq(_ids(T.new(202648, 3, "manu")), _ids(T.new(202648, 3, "javi")))


func test_quarter_final_losers_go_to_the_repesca() -> void:
	var t := T.new(3, 1, C.GUEST)
	t.finish_round()
	var losers := t.duels.map(func(d): return d["loser"])
	t.next_round()
	var repesca := t.duels.filter(func(d): return d["bracket"] == T.REPESCA)
	assert_eq(repesca.size(), 2)
	for d in repesca:
		for id in d["ids"]:
			assert_true(losers.has(id))


func test_losing_twice_puts_you_in_the_final_del_llanto_and_its_loser_is_el_gran_lloron() -> void:
	var t := T.new(11, 1, C.GUEST)
	t.finish_round()
	t.next_round()
	t.finish_round()
	var twice := t.duels.filter(func(d): return d["bracket"] == T.REPESCA).map(func(d): return d["loser"])
	t.next_round()
	var llanto: Dictionary = t.duels.filter(func(d): return d["bracket"] == T.REPESCA)[0]
	assert_eq(llanto["ids"], twice)
	t.run_to_end()
	assert_eq(t.id_with("gran_lloron"), llanto["loser"])


func test_everyone_plays_two_or_three_duels_and_gets_one_result() -> void:
	var t := T.new(5, 1, C.GUEST)
	var duels := {}
	while not t.finished:
		for d in t.duels:
			for id in d["ids"]:
				duels[id] = duels.get(id, 0) + 1
		t.finish_round()
		t.next_round()
	for id in t.managers:
		assert_between(duels[id], 2, 3, id)
	assert_eq(t.results.size(), 8)
	var counts := {}
	for id in t.results:
		counts[t.results[id]] = counts.get(t.results[id], 0) + 1
	assert_eq(counts, {"champion": 1, "runner_up": 1, "semi": 2, "saved": 2, "escaped": 1, "gran_lloron": 1})


func test_one_more_reroll_does_not_change_the_bracket_or_the_battles() -> void:
	var a := T.new(21, 1, C.GUEST)
	var b := T.new(21, 1, C.GUEST)
	a.open_asalto()
	b.open_asalto()
	b.managers[b.me]["money"] += C.REROLL
	b.reroll()
	var ra: Dictionary = a.fight()
	var rb: Dictionary = b.fight()
	assert_eq(ra["result"], rb["result"])


func test_the_tutorial_puts_you_against_fabio_who_does_not_shop_first() -> void:
	var t := T.new(9, 1, "manu", true)
	assert_eq(t.rival_id(), "fabio")
	t.open_asalto()
	assert_eq(t.managers["fabio"]["money"], C.START_MONEY)


func test_the_whole_league_keeps_trading_after_being_knocked_out() -> void:
	var t := T.new(13, 1, C.GUEST)
	t.finish_round()
	t.next_round()
	t.finish_round()
	t.next_round()
	var out: String = t.results.keys()[0]
	var before: int = t.managers[out]["money"] + t.managers[out]["squad"].size()
	t.open_asalto()
	t.fight()
	assert_ne(t.managers[out]["money"] + t.managers[out]["squad"].size(), before)


func test_a_buyouts_debut_and_step_up_last_one_asalto() -> void:
	var t := T.new(4, 1, "manu")
	t.open_asalto()
	var rival: Dictionary = t.managers[t.rival_id()]
	var star: String = t.pool["stars"][0]
	rival["money"] += 40
	Market.buy(rival, {"type": C.star(star)["type"], "star": star}, t.pool)
	var index: int = rival["squad"].find(rival["squad"].filter(func(u): return u["star"] == star)[0])
	t.managers["manu"]["money"] = 200
	assert_false(t.buyout(index).is_empty())
	assert_true(t.managers["manu"]["squad"].any(func(u): return u.get("debut", false)))
	assert_true(rival["squad"].any(func(u): return u.get("steps_up", false)))
	t.fight()
	t.open_asalto()
	assert_false(t.managers["manu"]["squad"].any(func(u): return u.get("debut", false)))
	assert_false(rival["squad"].any(func(u): return u.get("steps_up", false)))


func test_a_line_is_said_once_a_tournament() -> void:
	var t := T.new(1, 1, C.GUEST)
	var first: String = t.line("pablo", "lose")
	assert_ne(first, "")
	assert_eq(t.line("pablo", "lose"), "")


func test_a_ghost_plays_its_recorded_squads() -> void:
	var squad := [{"type": C.WNG, "level": 2, "star": "", "paid": 18, "clause": 0}]
	var t := T.new(4, 1, C.GUEST, false, {"lucen": [squad]})
	t.open_asalto()
	assert_eq(t.managers["lucen"]["squad"], squad)


func test_the_tutorial_rival_has_a_type_to_counter() -> void:
	var t := T.new(9, 1, "manu", true)
	assert_eq(Market.counter_for(Market.counts(t.managers["fabio"]["squad"])), C.DEF)


func test_ghost_stars_leave_the_pool() -> void:
	var squad := [{"type": C.GK, "level": 1, "star": "El Pulpo", "paid": 19, "clause": 38}]
	var t := T.new(4, 1, C.GUEST, false, {"lucen": [squad]})
	assert_false(t.pool["stars"].has("El Pulpo"))


func test_the_players_rally_plays_the_asalto_again_and_settles_it_once() -> void:
	var t := T.new(5, 1, C.GUEST)
	t.open_asalto()
	var report := t.fight()
	var side: int = report["side"]
	var duel: Dictionary = t.player_duel()
	var money: int = t.managers[t.me]["money"]
	var again := t.rally(2)
	assert_false(again.is_empty())
	assert_eq(again["result"]["rallied"][side], 2)
	assert_eq(t.player_duel()["asalto"], duel["asalto"], "the asalto is counted once")
	var lost: int = C.HEARTS - again["hearts"][side]
	assert_eq(t.player_duel()["hearts"][side], again["hearts"][side])
	assert_between(lost, 0, 1, "one asalto costs at most one heart")
	assert_true(t.rally(3).is_empty(), "only once")
	assert_between(t.managers[t.me]["money"] - money, -C.AFTER_LOSS, C.AFTER_LOSS)


func test_each_week_has_an_odd_rule_and_a_week_without_keepers_deals_none() -> void:
	assert_eq(C.event_of(202649), C.event_of(202649 + C.EVENTS.size()))
	var pool := Market.new_pool()
	pool["event"] = "sin_porteros"
	var rng := RandomNumberGenerator.new()
	for seed in 200:
		rng.seed = seed
		for card in Market.draw_shop(pool, rng):
			assert_ne(card["type"], C.GK)


func test_fabio_as_gran_lloron_does_not_cede_the_title_to_himself() -> void:
	assert_false(C.ending_text("gran_lloron", "fabio").contains("LlorosFabio"))
	assert_true(C.ending_text("gran_lloron", "javi").contains("LlorosFabio"))


func test_the_first_shop_walks_through_buy_fuse_and_arena() -> void:
	var t := T.new(9, 1, "manu", true)
	t.open_asalto()
	assert_eq(t.lesson_type(), C.DEF)
	var step := t.coach_step()
	assert_eq(step["step"], "buy")
	assert_eq(Market.kind(t.shop[step["index"]]), C.PAIR)
	assert_eq(t.shop[step["index"]]["type"], C.DEF)
	assert_false(t.buy(step["index"]).is_empty())
	step = t.coach_step()
	assert_eq(step["step"], "fuse")
	assert_false(t.buy(step["index"])["fused"].is_empty())
	assert_eq(t.coach_step(), {"step": "arena", "index": -1})
	t.fight()
	t.open_asalto()
	assert_eq(t.coach_step(), {})


func test_the_walk_through_gives_way_when_its_card_is_gone() -> void:
	var t := T.new(9, 1, "manu", true)
	t.open_asalto()
	t.managers["manu"]["money"] = C.REROLL
	t.reroll()
	assert_eq(t.coach_step()["step"], "arena")
	assert_eq(T.new(9, 1, "manu").coach_step(), {})
