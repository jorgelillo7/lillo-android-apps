extends GutTest
## The shared addon reaches this game through addons/lillo_core.


func test_the_shared_daily_clock_is_available() -> void:
	assert_eq(LilloDaily.day_of("1970-01-02"), 1)
