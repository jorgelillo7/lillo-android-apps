extends GutTest
## LilloDaily: the day number every game's daily content is drawn from.


func test_a_date_gives_the_same_day_number_everywhere() -> void:
	assert_eq(LilloDaily.day_of("1970-01-01"), 0)
	assert_eq(LilloDaily.day_of("2026-12-02"), 20789)
	assert_eq(LilloDaily.day_of("2026-12-03") - LilloDaily.day_of("2026-12-02"), 1)


func test_today_is_the_phone_date() -> void:
	assert_eq(LilloDaily.today(), LilloDaily.day_of(Time.get_date_string_from_system()))
