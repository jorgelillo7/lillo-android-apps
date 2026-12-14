extends GutTest

const PATH := "user://test_settings.cfg"


func after_each() -> void:
	for aside in LilloSettings.unreadable(PATH):
		DirAccess.remove_absolute(aside)
	for left in [PATH, PATH + ".tmp", PATH + ".unreadable.1"]:
		DirAccess.remove_absolute(left)


func _store(text: String) -> void:
	var file := FileAccess.open(PATH, FileAccess.WRITE)
	file.store_string(text)
	file.close()


func test_an_unset_key_reads_its_fallback() -> void:
	assert_eq(LilloSettings.read("night", false, PATH), false)


func test_a_written_key_reads_back() -> void:
	LilloSettings.write("night", true, PATH)
	LilloSettings.write("volume", 3, PATH)
	assert_eq(LilloSettings.read("night", false, PATH), true)
	assert_eq(LilloSettings.read("volume", 0, PATH), 3)


func test_an_unreadable_file_is_set_aside_not_overwritten() -> void:
	var broken := "[player]\nstars = {\nlevel = 12\n"
	var file := FileAccess.open(PATH, FileAccess.WRITE)
	file.store_string(broken)
	file.close()
	LilloSettings.write("night", true, PATH)
	assert_eq(LilloSettings.read("night", false, PATH), true)
	var aside := LilloSettings.unreadable(PATH)
	assert_eq(aside.size(), 1)
	assert_eq(FileAccess.get_file_as_string(aside[0]), broken)
	assert_engine_error_count(1)


func test_a_second_unreadable_file_does_not_replace_the_first() -> void:
	for text in ["[player\n", "= oops\n"]:
		var file := FileAccess.open(PATH, FileAccess.WRITE)
		file.store_string(text)
		file.close()
		LilloSettings.write("night", true, PATH)
	assert_eq(LilloSettings.unreadable(PATH).size(), 2)
	assert_engine_error_count(2)


func test_a_write_leaves_no_temporary_file() -> void:
	LilloSettings.write("night", true, PATH)
	assert_false(FileAccess.file_exists(PATH + ".tmp"))


func test_an_unreadable_file_that_cannot_be_set_aside_is_left_whole() -> void:
	var broken := "[player]\nstars = {\nlevel = 12\n"
	_store(broken)
	DirAccess.make_dir_absolute(PATH + ".unreadable.1")
	LilloSettings.write("night", true, PATH)
	assert_eq(FileAccess.get_file_as_string(PATH), broken)
	assert_engine_error_count(1)


func test_a_failed_save_never_touches_the_saved_file() -> void:
	LilloSettings.write("level", 12, PATH)
	var before := FileAccess.get_file_as_string(PATH)
	DirAccess.make_dir_absolute(PATH + ".tmp")
	LilloSettings.write("night", true, PATH)
	assert_eq(FileAccess.get_file_as_string(PATH), before)


func test_a_debug_run_may_name_its_own_settings_file_and_a_released_one_may_not() -> void:
	assert_false(LilloSettings.take_option(["--lang=es"], true), "no option, no redirect")
	assert_false(LilloSettings.take_option(["--settings=" + PATH], false), "a released build ignores it")
	assert_eq(LilloSettings.redirect, "")
	assert_true(LilloSettings.take_option(["--settings=" + PATH], true))
	assert_eq(LilloSettings.target(), PATH)
	var real := FileAccess.get_file_as_string(LilloSettings.PATH)
	LilloSettings.write("sound", false)
	assert_false(LilloSettings.read("sound", true), "the named file is the one read and written")
	LilloSettings.redirect = ""
	assert_eq(FileAccess.get_file_as_string(LilloSettings.PATH), real, "and the player's own is as it was")


func test_a_redirect_keeps_the_real_settings_untouched() -> void:
	var real := FileAccess.get_file_as_string(LilloSettings.PATH)
	LilloSettings.redirect = PATH
	LilloSettings.write("sound", false)
	assert_false(LilloSettings.read("sound", true), "the default path reads the redirect")
	LilloSettings.redirect = ""
	assert_eq(FileAccess.get_file_as_string(LilloSettings.PATH), real, "the real file is never written")
	assert_false(LilloSettings.read("sound", true, PATH))
