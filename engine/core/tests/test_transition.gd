extends GutTest

var transition: LilloTransition


func before_each() -> void:
	transition = LilloTransition.new()
	add_child_autofree(transition)


func test_the_bars_close_the_screen_and_open_it_again() -> void:
	await transition.flash_and_close()
	assert_eq(transition.closed, 1.0, "closed, to change the scene behind")
	assert_eq(transition.flash, 0.0, "with no flash left on")
	await transition.open()
	assert_eq(transition.closed, 0.0)


func test_a_fade_covers_the_screen_and_clears_it() -> void:
	await transition.darken()
	assert_eq(transition.fade, 1.0)
	await transition.lighten()
	assert_eq(transition.fade, 0.0)


func test_it_never_takes_a_touch_and_covers_whatever_the_window_is() -> void:
	assert_eq(transition.mouse_filter, Control.MOUSE_FILTER_IGNORE)
	assert_eq(transition.size, transition.get_parent_area_size())
