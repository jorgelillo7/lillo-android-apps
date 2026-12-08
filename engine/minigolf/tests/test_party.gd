extends GutTest
## Local play: turns go round each hole, the scorecard sums times (or strokes with the clock off).


func test_each_player_takes_the_hole_in_turn_then_the_next_hole() -> void:
	var party := MinigolfParty.new(["Ana", "Bea", "Carlos"], ["meadow-1", "meadow-2"])
	assert_eq(party.current_player(), 0)
	party.record(300, 2)
	assert_eq(party.current_player(), 1)
	assert_eq(party.current_hole(), "meadow-1")
	party.record(200, 1)
	party.record(400, 3)
	assert_eq(party.current_player(), 0)
	assert_eq(party.current_hole(), "meadow-2")
	party.record(100, 1)
	party.record(150, 1)
	party.record(100, 1)
	assert_true(party.finished())
	assert_eq(party.total(0), 400)
	assert_eq(party.standings(), [1, 0, 2])


func test_counting_strokes_ranks_the_fewest_first_and_a_party_has_at_most_four() -> void:
	var party := MinigolfParty.new(["A", "B", "C", "D", "E"], ["meadow-1"], true)
	assert_eq(party.players.size(), 4)
	party.record(900, 1)
	party.record(100, 3)
	party.record(100, 2)
	party.record(100, 2)
	assert_eq(party.standings()[0], 0, "fewest strokes wins without the clock")


func test_equal_totals_rank_in_turn_order() -> void:
	var party := MinigolfParty.new(["Ana", "Bea", "Carlos"], ["meadow-1"])
	party.record(300, 2)
	party.record(200, 1)
	party.record(300, 4)
	assert_eq(party.standings(), [1, 0, 2], "Ana and Carlos tie on 300: Ana, who went first, ranks ahead")
	var strokes := MinigolfParty.new(["Ana", "Bea", "Carlos"], ["meadow-1"], true)
	strokes.record(900, 3)
	strokes.record(100, 3)
	strokes.record(100, 3)
	assert_eq(strokes.standings(), [0, 1, 2], "three equal stroke counts keep the turn order")


func test_a_tie_on_top_names_every_winner() -> void:
	var party := MinigolfParty.new(["Ana", "Bea", "Carla"], ["meadow-1"], true)
	party.record(300, 3)
	party.record(200, 2)
	party.record(400, 2)
	assert_eq(party.winners(), [1, 2], "both on 2 strokes win")
	var clocked := MinigolfParty.new(["Ana", "Bea"], ["meadow-1"])
	clocked.record(300, 3)
	clocked.record(200, 3)
	assert_eq(clocked.winners(), [1])
