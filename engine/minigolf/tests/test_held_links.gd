extends GutTest
## A link opened mid-hole waits for the player to be done, and is acted on once.


func test_a_link_opened_while_playing_waits_and_is_acted_on_once() -> void:
	var links := MinigolfHeldLinks.new()
	assert_eq(links.take("https://jorgelillo7.github.io/g/#PD1a", false), "https://jorgelillo7.github.io/g/#PD1a",
		"off a hole a link acts at once")
	assert_false(links.has_any())
	assert_eq(links.take("https://jorgelillo7.github.io/g/#PD1b", true), "", "on a hole it waits")
	assert_eq(links.take("puttdash://g/PD1c", true), "")
	assert_true(links.has_any())
	assert_eq(links.release(), "https://jorgelillo7.github.io/g/#PD1b\nputtdash://g/PD1c", "every kept link, in order")
	assert_eq(links.release(), "", "once")
	assert_false(links.has_any())
	assert_eq(links.take("", true), "", "no link, nothing kept")
	assert_false(links.has_any())


func test_the_day_moves_on_unless_a_round_of_the_kept_day_is_on() -> void:
	assert_eq(MinigolfDaily.current(20799, 20800, false), 20800, "a game left open overnight moves to today")
	assert_eq(MinigolfDaily.current(20799, 20800, true), 20799, "a round started yesterday ends on yesterday")
	assert_eq(MinigolfDaily.current(20800, 20800, false), 20800)


func test_an_overlong_link_is_dropped_and_only_the_latest_are_kept() -> void:
	var links := MinigolfHeldLinks.new()
	var long := "puttdash://g/PD1" + "A".repeat(MinigolfHeldLinks.MAX_LINK)
	assert_eq(links.take(long, false), "", "too long to hold a code: dropped off a hole")
	assert_eq(links.take(long, true), "", "and on one")
	assert_false(links.has_any())
	for i in 6:
		links.take("puttdash://g/PD1%d" % i, true)
	assert_eq(links.release(), "\n".join(["puttdash://g/PD12", "puttdash://g/PD13", "puttdash://g/PD14", "puttdash://g/PD15"]),
		"the latest %d, in order" % MinigolfHeldLinks.MAX_HELD)


func test_a_round_card_drawn_on_another_day_is_stale() -> void:
	# The card was drawn at 23:58 on `day`; the game is brought back and Play tapped after midnight.
	var day := 20809
	var ids := MinigolfDaily.round_of(day)
	var twist := MinigolfTwist.of_day(day)
	assert_true(MinigolfDaily.is_round_of(ids, twist, day), "the same day: play what the card shows")
	assert_ne(MinigolfDaily.round_of(day + 1), ids, "the next day draws another round")
	assert_false(MinigolfDaily.is_round_of(ids, twist, day + 1), "after midnight the card is drawn again")
	assert_false(MinigolfDaily.is_round_of(ids, (twist + 1) % MinigolfTwist.count(), day), "another twist is stale too")
	assert_false(MinigolfDaily.is_round_of([], MinigolfTwist.NONE, day), "no card drawn yet")
