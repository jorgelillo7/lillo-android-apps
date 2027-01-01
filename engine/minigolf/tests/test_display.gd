extends GutTest


func test_the_screen_is_drawn_multisampled_so_no_driver_leaves_stripes() -> void:
	assert_ne(get_tree().root.msaa_2d, Viewport.MSAA_DISABLED)
	assert_ne(get_tree().root.msaa_3d, Viewport.MSAA_DISABLED)
