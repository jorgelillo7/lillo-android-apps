extends GutTest
## LilloTheme: the two typefaces every game draws with.


func test_the_title_and_body_faces_are_two_different_fonts() -> void:
	assert_true(LilloTheme.TITLE_FONT is FontFile)
	assert_true(LilloTheme.BODY_FONT is FontFile)
	assert_ne(LilloTheme.TITLE_FONT, LilloTheme.BODY_FONT, "titles and reading text are not the same face")
	assert_true(LilloTheme.TITLE_FONT.get_string_size("Aa", HORIZONTAL_ALIGNMENT_LEFT, -1, 40).x > 0.0, "the face has glyphs")
