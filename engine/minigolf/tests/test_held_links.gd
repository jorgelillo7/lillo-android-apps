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
