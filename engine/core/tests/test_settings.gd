extends GutTest

const PATH := "user://test_settings.cfg"


func after_each() -> void:
	for aside in LilloSettings.unreadable(PATH):
		DirAccess.remove_absolute(aside)
	DirAccess.remove_absolute(PATH)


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
