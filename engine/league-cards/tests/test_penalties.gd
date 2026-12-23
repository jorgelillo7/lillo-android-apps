extends GutTest
## The penalty shootout's rules, the cards, the tournament run and the two-player hints.

const Shootout := preload("res://game/shootout.gd")
const Cards := preload("res://game/pen_cards.gd")
const P := preload("res://game/pen_progress.gd")
const Cup := preload("res://game/cup.gd")
const Catalog := preload("res://game/catalog.gd")


func _side(id: String, n := 5) -> Array:
	var out := []
	for i in n:
		out.append({"id": id, "level": 1})
	return out


func _game(shooter := "ariete", keeper := "candado") -> Shootout:
	return Shootout.new(_side(shooter), {"id": keeper, "level": 1}, _side(shooter), {"id": keeper, "level": 1}, "manu", 7)


func test_a_dive_to_the_wrong_side_lets_any_shot_on_target_in() -> void:
	var goals := 0
	for seed_ in 60:
		for side in [Shootout.LEFT, Shootout.RIGHT]:
			var s := Shootout.new(_side("gacela"), {"id": "candado", "level": 1}, _side("gacela"),
				{"id": "candado", "level": 1}, "manu", seed_)
			# Aimed at the side the keeper leaves open, as the shooter sees it.
			var k := s.kick(0, 0, Vector2(0.7 * -side, 0.4), side)
			if k.result != "miss" and k.result != "post":
				assert_eq(k.result, "goal", "seed %d, dive %d" % [seed_, side])
				goals += 1
	assert_gt(goals, 90, "most of the 120 kicks land on target")


func test_a_low_shot_to_the_side_the_keeper_dives_is_saved() -> void:
	var s := _game("gacela", "pulpo")
	var k := s.kick(0, 0, Vector2(0.65, 0.2), Shootout.RIGHT)
	assert_eq(k.result, "save")


func test_a_top_corner_beats_an_ordinary_keeper_who_guesses_right() -> void:
	var s := _game("gacela", "portero_a")
	var k := s.kick(0, 0, Vector2(0.8, 0.92), Shootout.RIGHT)
	assert_eq(k.result, "goal")


func test_a_keeper_who_stays_saves_down_the_middle() -> void:
	var s := _game("gacela", "candado")
	assert_eq(s.kick(0, 0, Vector2(0.0, 0.3), Shootout.CENTRE).result, "save")


func test_aiming_outside_the_goal_misses() -> void:
	var s := _game("gacela")
	assert_true(["miss", "post"].has(s.kick(0, 0, Vector2(1.6, 0.4), Shootout.CENTRE).result))


func test_better_aim_lands_nearer_the_target() -> void:
	var near := [0.0, 0.0]
	for pair in [["canterano_d", 0], ["gacela", 1]]:
		for n in 200:
			var s := Shootout.new(_side(pair[0]), {"id": "candado", "level": 1}, _side(pair[0]), {"id": "candado", "level": 1}, "manu", n)
			near[pair[1]] += (s.kick(0, 0, Vector2(0.5, 0.5), Shootout.CENTRE).at - Vector2(0.5, 0.5)).length()
	assert_lt(near[1], near[0] * 0.6, "La Gacela (aim 5) is far tighter than a 3-aim reserve")


func test_every_point_of_aim_lands_nearer_than_the_one_below() -> void:
	var before := INF
	for aim in range(1, 7):
		assert_lt(Shootout.SCATTER[aim - 1], before, "aim %d" % aim)
		before = Shootout.SCATTER[aim - 1]
	var far := {2: 0.0, 3: 0.0}
	for level: int in far:
		for n in 200:
			var side := [{"id": "bisonte", "level": level}]
			var s := Shootout.new(side, {"id": "candado", "level": 1}, side, {"id": "candado", "level": 1}, "manu", n)
			far[level] += (s.kick(0, 0, Vector2(0.5, 0.5), Shootout.CENTRE).at - Vector2(0.5, 0.5)).length()
	assert_lt(far[3], far[2] * 0.6, "aim 6 against aim 5")
	assert_eq(Shootout.scatter({"id": "gacela", "level": 1}), Shootout.SCATTER[4] * 0.5, "the colocador halves it")
	assert_eq(Shootout.scatter({"id": "ruben", "level": 1}), 0.0, "todo o nada lands where it is aimed")


func test_five_kicks_each_then_sudden_death_and_it_stops_once_decided() -> void:
	var s := _game()
	# Side 0 scores everything, side 1 misses everything: 3-0 after three each is decided.
	for i in 3:
		s.kick(0, s.available(0)[0], Vector2(0.7, 0.3), Shootout.LEFT)
		assert_false(s.over())
		s.kick(1, s.available(1)[0], Vector2(1.8, 0.3), Shootout.LEFT)
	assert_true(s.over())
	assert_eq(s.winner(), 0)
	var t := _game()
	for i in 6:
		t.kick(0, t.available(0)[0], Vector2(0.7, 0.3), Shootout.LEFT)
		assert_false(t.over(), "level after %d" % i)
		t.kick(1, t.available(1)[0], Vector2(0.7, 0.3), Shootout.LEFT)
	assert_true(t.sudden_death())
	t.kick(0, t.available(0)[0], Vector2(1.8, 0.3), Shootout.LEFT)
	assert_false(t.over(), "the rival still kicks")
	t.kick(1, t.available(1)[0], Vector2(0.7, 0.3), Shootout.LEFT)
	assert_true(t.over())
	assert_eq(t.winner(), 1)


func test_each_shooter_kicks_once_per_round_of_five() -> void:
	var s := _game()
	var seen := []
	for i in 5:
		var idx: int = s.available(0)[0]
		seen.append(idx)
		s.kick(0, idx, Vector2(0.7, 0.3), Shootout.LEFT)
		s.kick(1, s.available(1)[0], Vector2(0.7, 0.3), Shootout.LEFT)
	assert_eq(seen, [0, 1, 2, 3, 4])
	assert_eq(s.available(0).size(), 5, "a new round of five")


func test_the_same_seed_gives_the_same_shootout() -> void:
	var a := _game()
	var b := _game()
	for i in 4:
		assert_eq(a.ai_dive(0), b.ai_dive(0))
		assert_eq(a.ai_aim(0), b.ai_aim(0))
		assert_eq(a.kick(0, 0, Vector2(0.5, 0.5), Shootout.LEFT).at, b.kick(0, 0, Vector2(0.5, 0.5), Shootout.LEFT).at)


func test_the_dive_belongs_to_the_shooter_who_takes_the_kick() -> void:
	# How often the pillo's tell, his own dive, is also the dive another shooter meets, against how
	# often two different shootouts agree.
	var team := [{"id": "bisonte", "level": 1}, {"id": "canterano_a", "level": 1}, {"id": "canterano_b", "level": 1}]
	var keeper := {"id": "portero_a", "level": 1}
	var same := 0
	var chance := 0
	for n in 2000:
		var who: String = ["guest", "fabio", "javi", "lucen"][n % 4]
		var s := Shootout.new(team, keeper, team, keeper, who, n)
		var tell := s.ai_dive(0)
		assert_eq(s.ai_dive(0), tell, "asked again, the same")
		same += int(tell == s.ai_dive(1 + n % 2))
		chance += int(tell == Shootout.new(team, keeper, team, keeper, who, n + 777777).ai_dive(1 + n % 2))
	assert_almost_eq(same / 2000.0, chance / 2000.0, 0.05)


func test_the_reglamento_repeats_one_miss_a_shootout() -> void:
	var s := Shootout.new(_side("lucen"), {"id": "candado", "level": 1}, _side("ariete"), {"id": "candado", "level": 1}, "manu", 3)
	assert_eq(s.kick(0, 0, Vector2(2.0, 0.4), Shootout.CENTRE).result, "retake")
	assert_eq(s.kicks_taken(0), 0)
	assert_eq(s.turn(), 0, "the same side kicks again")
	assert_true(["miss", "post"].has(s.kick(0, 0, Vector2(2.0, 0.4), Shootout.CENTRE).result))


func test_info_always_tells_the_side_of_the_rival_shot() -> void:
	var s := Shootout.new(_side("ariete"), {"id": "fabio", "level": 1}, _side("ariete"), {"id": "candado", "level": 1}, "manu", 3)
	assert_eq(s.hint(Vector2(0.7, 0.4)), Shootout.RIGHT)
	assert_eq(s.hint(Vector2(-0.7, 0.4)), Shootout.LEFT)


func test_a_keeper_learns_the_players_favourite_side() -> void:
	var right := 0
	for n in 200:
		var s := Shootout.new(_side("ariete"), {"id": "candado", "level": 1}, _side("ariete"), {"id": "candado", "level": 1}, "lucen", n)
		for i in 3:
			s.kick(0, s.available(0)[0], Vector2(0.7, 0.3), Shootout.LEFT)
			s.kick(1, s.available(1)[0], Vector2(0.7, 0.3), Shootout.LEFT)
		right += 1 if s.ai_dive(s.available(0)[0]) == Shootout.RIGHT else 0
	assert_gt(right, 110, "after three shots to the right the keeper goes right most of the time")


func test_a_repeated_card_levels_up_to_the_cap() -> void:
	var p := {"cards": Cup.team("")}
	assert_eq(P.add_card(p, "gacela"), "new")
	assert_eq(P.add_card(p, "gacela"), "up")
	assert_eq(P.add_card(p, "gacela"), "up")
	assert_eq(P.add_card(p, "gacela"), "max")
	assert_eq(p.cards.gacela, Cards.MAX_LEVEL)


func test_the_lineup_is_the_five_best_shooters_and_the_best_keeper() -> void:
	var p := {"cards": Cup.team("")}
	P.add_card(p, "gacela")
	P.add_card(p, "pulpo")
	var ids := P.lineup(p).map(func(e: Dictionary) -> String: return e.id)
	assert_eq(ids.size(), 5)
	assert_eq(ids[0], "gacela")
	assert_eq(P.keeper(p).id, "pulpo")


func test_a_rival_side_has_five_shooters_and_their_own_legend() -> void:
	for seat in P.SEATS:
		var side := P.rival_side(seat, 9)
		assert_eq(side[0].size(), 5)
		var ids: Array = side[0].map(func(e: Dictionary) -> String: return e.id) + [side[1].id]
		assert_true(ids.has(seat), "%s plays in their own side" % seat)


func test_hint_reads_the_keeping_side() -> void:
	var s := Shootout.new(_side("ariete"), {"id": "candado", "level": 1}, _side("ariete"), {"id": "fabio", "level": 1}, "manu", 3)
	assert_eq(s.hint(Vector2(0.7, 0.4), 1), Shootout.RIGHT, "the second player's info keeper reads the shot")
	assert_eq(s.hint(Vector2(0.7, 0.4), 0), Shootout.CENTRE, "a keeper without a trick reads nothing")


func test_cup_starts_with_eight_the_youth_team_and_your_legend() -> void:
	var run := Cup.start("ruben", 11)
	assert_eq(run.alive.size(), 8)
	assert_true(run.alive.has("ruben"))
	assert_true(run.alive.has("guest"))
	assert_ne(Cup.rival(run), "ruben")
	assert_true(run.cards.has("ruben"))
	assert_eq(P.lineup(run)[0].id, "ruben", "the manager's legend leads the youth team")


func test_cup_pack_offers_three_different_options_and_never_the_youth_cards() -> void:
	for seed_ in 40:
		var run := Cup.start("javi", seed_)
		var offer := Cup.offer(run)
		assert_eq(offer.size(), 3)
		for option in offer:
			assert_eq(offer.count(option), 1)
			assert_false(Cards.STARTERS.has(option))
		assert_eq(Cup.offer(run), offer, "the same pack however often it is asked for")


func test_cup_take_keeps_one_card_or_trains_the_team() -> void:
	var run := Cup.start("manu", 5)
	assert_eq(Cup.take(run, "gacela"), "new")
	assert_true(run.picked)
	assert_eq(P.lineup(run)[0].id, "gacela")
	var before := int(run.cards[P.keeper(run).id])
	assert_eq(Cup.take(run, Cup.BOOST_KEEPER), "boost")
	assert_eq(int(run.cards[P.keeper(run).id]), before + 1)
	var levels := P.lineup(run).map(func(e: Dictionary) -> int: return e.level)
	Cup.take(run, Cup.BOOST_SHOOTERS)
	for i in 5:
		assert_eq(P.lineup(run)[i].level, levels[i] + 1)


func test_cup_a_retry_keeps_the_team_and_plays_a_new_shootout() -> void:
	var run := Cup.start("pablo", 3)
	Cup.take(run, Cup.offer(run)[0])
	var cards: Dictionary = run.cards.duplicate()
	var first := Cup.shootout_seed(run)
	var rival := Cup.rival(run)
	Cup.lose(run)
	assert_eq(run.cards, cards)
	assert_true(run.picked, "no new pack on a retry")
	assert_eq(Cup.rival(run), rival)
	assert_ne(Cup.shootout_seed(run), first)


func test_cup_three_wins_make_the_champion() -> void:
	var run := Cup.start("gafe", 8)
	assert_false(Cup.win(run))
	assert_eq(run.alive.size(), 4)
	assert_false(run.picked, "a new pack before the semi-final")
	assert_false(Cup.win(run))
	assert_eq(run.alive.size(), 2)
	assert_true(Cup.win(run))
	assert_true(run.done)


func test_side_stats_average_the_shooters_and_read_the_keeper() -> void:
	var st := P.stats([{"id": "tanque", "level": 1}, {"id": "flecha", "level": 1}], {"id": "pulpo", "level": 2})
	assert_almost_eq(st.pot, 3.0, 0.001, "(4 + 2) / 2")
	assert_almost_eq(st.pun, 3.0, 0.001, "(2 + 4) / 2")
	assert_almost_eq(st.alc, 6.0, 0.001, "5 + 1 level")
	assert_almost_eq(st.ref, 4.0, 0.001)


func test_cup_preview_shows_a_card_without_keeping_it() -> void:
	var run := Cup.start("ruben", 4)
	var before := P.side_stats(run)
	var after := Cup.stats_with(run, Cup.BOOST_SHOOTERS)
	assert_almost_eq(after.pot, before.pot + 1.0, 0.001)
	assert_false(run.picked, "a preview keeps nothing")
	assert_eq(P.side_stats(run), before)


func test_todo_o_nada_shoots_exactly_where_aimed_or_into_the_clouds() -> void:
	var sky := 0
	for n in 100:
		var s := Shootout.new(_side("ruben"), {"id": "candado", "level": 1}, _side("ariete"), {"id": "candado", "level": 1}, "manu", n)
		var k := s.kick(0, 0, Vector2(0.6, 0.5), Shootout.CENTRE)
		if k.why == "todo_o_nada":
			sky += 1
			assert_eq(k.result, "miss")
		else:
			assert_eq(k.at, Vector2(0.6, 0.5), "perfect aim")
	assert_between(sky, 5, 40, "about one shot in five goes to the clouds")


func test_the_gafe_either_trips_the_keeper_or_slips() -> void:
	var seen := {}
	for n in 60:
		var s := Shootout.new(_side("gafe"), {"id": "pulpo", "level": 1}, _side("ariete"), {"id": "candado", "level": 1}, "manu", n)
		var k := s.kick(0, 0, Vector2(0.6, 0.3), Shootout.RIGHT)
		seen[k.why] = true
		assert_eq(k.result, "goal" if k.why == "gafe_bien" else "miss", k.why)
	assert_eq(seen.keys().size(), 2, "both ways happen")
	for n in 60:
		var s := Shootout.new(_side("gafe"), {"id": "pulpo", "level": 1}, _side("ariete"), {"id": "candado", "level": 1}, "manu", n)
		var k := s.kick(0, 0, Vector2(2.0, 0.3), Shootout.RIGHT)
		assert_eq(k.result, "miss")
		assert_ne(k.why, "gafe_bien", "no tale of a tripping keeper on a shot that missed by itself")


func test_the_audio_keeps_the_rival_keeper_in_the_centre() -> void:
	var centre := {"manu": 0, "ariete": 0}
	for id in centre:
		for n in 200:
			var s := Shootout.new(_side(id), {"id": "candado", "level": 1}, _side("ariete"), {"id": "candado", "level": 1}, "lucen", n)
			centre[id] += 1 if s.ai_dive(0) == Shootout.CENTRE else 0
	assert_gt(centre.manu, centre.ariete * 3, "ManuPodcast's audio holds the keeper in the middle")


func test_lo_ve_clarisimo_reaches_higher_when_his_side_is_behind() -> void:
	var saves := [0, 0]
	for behind in 2:
		for n in 200:
			var s := Shootout.new(_side("gacela"), {"id": "candado", "level": 1}, _side("ariete"), {"id": "javi", "level": 1}, "manu", n)
			s.goals = [1, 0] if behind else [0, 0]
			if s.kick(0, 0, Vector2(0.7, 0.65), Shootout.RIGHT).result == "save":
				saves[behind] += 1
	assert_gt(saves[1], saves[0] + 50, "behind, NostraJavi flies")


func test_the_adivino_names_the_right_side_or_nothing() -> void:
	var named := 0
	for n in 100:
		var s := Shootout.new(_side("ariete"), {"id": "gato", "level": 1}, _side("ariete"), {"id": "candado", "level": 1}, "manu", n)
		var hint := s.hint(Vector2(-0.7, 0.4))
		assert_true([Shootout.LEFT, Shootout.CENTRE].has(hint))
		named += 1 if hint == Shootout.LEFT else 0
	assert_between(named, 30, 90, "about six times in ten")


func test_sudden_death_goes_on_until_a_pair_is_won() -> void:
	var s := _game()
	for i in 20:
		for side in 2:
			s.kicks.append({"side": side, "result": "goal"})
			s.goals[side] += 1
	assert_false(s.over(), "level after 20 each: still going")
	assert_eq(s.winner(), -1)
	s.kicks.append({"side": 0, "result": "goal"})
	s.goals[0] += 1
	s.kicks.append({"side": 1, "result": "save"})
	assert_true(s.over())
	assert_eq(s.winner(), 0)


func test_cup_pack_never_offers_a_card_already_at_the_top_level() -> void:
	for seed_ in 200:
		var run := Cup.start("javi", seed_)
		for c in Cards.CARDS:
			if not Cards.STARTERS.has(c.id) and c.rarity != Cards.LEGEND:
				run.cards[c.id] = Cards.MAX_LEVEL + (seed_ % 3)
		for option in Cup.offer(run):
			assert_true(Cup.is_boost(option) or int(run.cards.get(option, 0)) < Cards.MAX_LEVEL,
				"seed %d offered %s at level %d" % [seed_, option, int(run.cards.get(option, 0))])


func test_a_level_never_raises_a_stat_its_trick_makes_useless() -> void:
	for level in range(1, 6):
		assert_eq(Cards.stat(Cards.by_id("ruben"), "pun", level), 5)
		assert_eq(Cards.stat(Cards.by_id("gafe"), "pot", level), 3)
	assert_eq(Cards.stat(Cards.by_id("ruben"), "pot", 2), 6)
	assert_eq(Cards.stat(Cards.by_id("gafe"), "pun", 4), 6)
	assert_true(Cards.grows(Cards.by_id("ruben"), 1))
	assert_false(Cards.grows(Cards.by_id("ruben"), 2))


func test_no_pack_offers_what_would_change_no_number() -> void:
	for seed_ in 300:
		var run := Cup.start("ruben", seed_)
		run.cards.ruben = 2
		run.cards.portero_a = 4 + seed_ % 2
		run.round = seed_ % 3
		var before := P.side_stats(run)
		for option in Cup.offer(run):
			assert_ne(option, "ruben", "seed %d" % seed_)
			if Cup.is_boost(option):
				assert_ne(Cup.stats_with(run, option), before, "seed %d: %s" % [seed_, option])


func test_a_training_raises_only_the_cards_that_grow() -> void:
	var run := Cup.start("ruben", 3)
	run.cards.ruben = 2
	Cup.take(run, Cup.BOOST_SHOOTERS)
	assert_eq(int(run.cards.ruben), 2)
	assert_eq(P.lineup(run).filter(func(e: Dictionary) -> bool: return e.level == 2).size(), 5, "his four team-mates went up")


func test_a_saved_run_reads_back_with_the_same_pack() -> void:
	for seed_ in [12345, 7, 99]:
		var run := Cup.start("ruben", seed_)
		var fresh := Cup.start("ruben", seed_)
		var saved := JSON.stringify({"seat": "ruben", "run": run, "cups": 2})
		var back := Cup.restore_save(saved, "{}")
		assert_eq(back.seat, "ruben")
		assert_eq(back.cups, 2)
		assert_typeof(back.run.seed, TYPE_INT)
		assert_eq(Cup.offer(back.run), Cup.offer(fresh), "seed %d: the same pack after a launch" % seed_)


func test_the_2x_manager_carries_over_and_nothing_else_does() -> void:
	var p := Cup.restore_save("", JSON.stringify({"identity": "lucen", "squad": [1, 2]}))
	assert_eq(p.seat, "lucen")
	assert_null(p.run)
	assert_eq(p.cups, 0)
	assert_eq(Cup.restore_save(JSON.stringify({"seat": "javi"}), JSON.stringify({"identity": "lucen"})).seat, "javi",
		"a seat picked in 3.0 wins")
	assert_eq(Cup.restore_save("{not json", JSON.stringify({"identity": "nobody"})).seat, "", "unreadable: a fresh start")
	assert_null(Cup.restore_save(JSON.stringify({"run": {"seed": 3}}), "").run, "half a run is no run")


func test_every_name_follows_its_style() -> void:
	var managers := {}
	for m in Catalog.MANAGERS:
		managers[m.id] = m.name
		assert_true(_pascal(m.name), "a manager is one PascalCase word: " + m.name)
	assert_eq(P.manager_name(Catalog.GUEST), "El Invitado")
	for c in Cards.CARDS:
		if managers.has(c.id):
			assert_eq(c.name, managers[c.id], "a legend carries its manager's name")
			continue
		var words: PackedStringArray = c.name.split(" ")
		for i in words.size():
			var small: bool = i > 0 and words[i] in ["de", "del", "la", "el", "y"]
			var first := words[i].substr(0, 1)
			assert_eq(first, first.to_lower() if small else first.to_upper(), "Spanish title case: " + c.name)


func test_a_saved_run_holds_ids_never_names() -> void:
	var run := Cup.start("lucen", 7)
	Cup.take(run, Cup.offer(run)[0])
	var saved := JSON.stringify(run)
	for m in Catalog.MANAGERS:
		assert_false(saved.contains(m.name), "a save keeps ids, so a renamed manager still loads")


func _pascal(name: String) -> bool:
	var re := RegEx.create_from_string("^([A-Z][a-z]*)+$")
	return re.search(name) != null


func _saved_mid_shootout(playing: Variant) -> Dictionary:
	var run := Cup.start("ruben", 7)
	Cup.take(run, Cup.offer(run)[0])
	if playing != null:
		run.playing = playing
	else:
		run.erase("playing")
	return run


func test_a_shootout_cut_short_by_closing_the_app_costs_one_try_and_changes_only_that_shootout() -> void:
	var run := _saved_mid_shootout(true)
	var before := run.duplicate(true)
	var p := Cup.restore_save(JSON.stringify({"seat": "ruben", "run": run, "cups": 0}), "{}")
	assert_eq(p.run.tries, 1, "one try spent")
	assert_false(p.run.playing)
	assert_true(p.left_midway, "the home will say why")
	assert_ne(Cup.shootout_seed(p.run), Cup.shootout_seed(before), "the retry is another shootout")
	assert_eq(Cup.rival(p.run), Cup.rival(before), "the same rival")
	assert_eq(Cup.offer(p.run), Cup.offer(before), "the same pack")
	assert_eq(p.run.alive, before.alive)
	assert_eq(hash([p.run.seed, p.run.round, "others"]), hash([before.seed, before.round, "others"]))


func test_a_save_without_the_flag_reads_as_no_shootout_on() -> void:
	for playing in [null, false]:
		var run := _saved_mid_shootout(playing)
		var p := Cup.restore_save(JSON.stringify({"seat": "ruben", "run": run, "cups": 0}), "{}")
		assert_eq(p.run.tries, 0, "an old save loses nothing")
		assert_false(p.run.playing)
		assert_false(p.left_midway)


func test_a_won_or_lost_shootout_clears_the_flag() -> void:
	var run := _saved_mid_shootout(true)
	Cup.lose(run)
	assert_false(run.playing)
	run.playing = true
	Cup.win(run)
	assert_false(run.playing)
