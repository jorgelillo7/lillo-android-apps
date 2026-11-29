extends GutTest
## Playing well pays: the same tournaments played carefully, at random and without buying.

const C := preload("res://game/catalog.gd")
const T := preload("res://game/tournament.gd")
const AI := preload("res://game/ai.gd")

const RUNS := 40


func _titles(skill: float) -> int:
	var titles := 0
	for r in RUNS:
		var t := T.new(5000 + r, 1, C.GUEST)
		while not t.finished:
			while not t.round_done():
				t.open_asalto()
				if t.player_active() and skill >= 0.0:
					var rival: String = t.rival_id()
					AI.shop_turn(t.managers[t.me], {"rival_seen": t.managers[rival]["squad"], "rival": t.managers[rival],
						"league": [t.managers[rival]], "pool": t.pool, "rng": t.stream(["player", t.lockstep]),
						"skill": skill, "keep": 0.0, "toc": ""})
				t.fight()
			t.next_round()
		if t.results[t.me] == "champion":
			titles += 1
	return titles


func test_a_careful_player_wins_more_than_a_random_one_and_a_passive_one_never() -> void:
	var careful := _titles(1.0)
	var random := _titles(0.0)
	assert_gt(careful, random, "careful %d, random %d of %d" % [careful, random, RUNS])
	assert_eq(_titles(-1.0), 0)
