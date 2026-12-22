extends GutTest

const PATH := "user://test_settings.cfg"


func after_each() -> void:
	LilloSettings._kept.erase(PATH)
	for aside in LilloSettings.unreadable(PATH):
		DirAccess.remove_absolute(aside)
	for left in [PATH, PATH + ".tmp", PATH + ".unreadable.1", PATH + ".bak", PATH + ".bak.tmp"]:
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


## What every game's released version leaves on a phone: one section, values as Godot writes them.
const RELEASED := """[player]

sound=false
stars_0=[3, 2, 1]
player_id=1234567890123
look="night"
table_20650={
"7": {
"code": "abc",
"name": "Ñ \\"x\\""
}
}
normal_ball=[1.5, 0.0, -2.25]
"""


func test_a_released_file_loads_unchanged_and_keeps_every_key_when_another_is_written() -> void:
	_store(RELEASED)
	var expected := {"sound": false, "stars_0": [3, 2, 1], "player_id": 1234567890123, "look": "night",
		"table_20650": {"7": {"code": "abc", "name": "Ñ \"x\""}}, "normal_ball": [1.5, 0.0, -2.25]}
	for key: String in expected:
		assert_eq(LilloSettings.read(key, null, PATH), expected[key], key)
	assert_eq(FileAccess.get_file_as_string(PATH), RELEASED, "reading writes nothing")
	LilloSettings.write("music", true, PATH)
	assert_eq(FileAccess.get_file_as_string(PATH), RELEASED + "music=true\n", "a write adds its key in the same format")


func test_a_file_is_parsed_once_however_many_reads() -> void:
	LilloSettings.write_all({"a": 1, "b": [1, 2]}, PATH)
	var parsed: ConfigFile = LilloSettings._open(PATH).file
	for i in 50:
		LilloSettings.read("a", 0, PATH)
	LilloSettings.write("a", 2, PATH)
	assert_same(LilloSettings._open(PATH).file, parsed, "nor is it parsed again after a write of our own")
	assert_eq(LilloSettings.read("a", 0, PATH), 2)


func test_a_file_changed_or_deleted_by_somebody_else_is_read_again() -> void:
	LilloSettings.write("level", 12, PATH)
	_store("[player]\n\nlevel=1234\n")
	assert_eq(LilloSettings.read("level", 0, PATH), 1234)
	DirAccess.remove_absolute(PATH)
	assert_eq(LilloSettings.read("level", 0, PATH), 0, "a backup does not bring a deleted file back")


func test_what_is_read_or_written_is_the_caller_s_own() -> void:
	var team := {"names": ["a"]}
	LilloSettings.write("team", team, PATH)
	team.names.append("b")
	assert_eq(LilloSettings.read("team", {}, PATH), {"names": ["a"]}, "changed after the write")
	LilloSettings.read("team", {}, PATH).names.append("c")
	assert_eq(LilloSettings.read("team", {}, PATH), {"names": ["a"]}, "changed after the read")


func test_several_keys_are_saved_in_one_go() -> void:
	LilloSettings.write_all({"day": 5, "stars": 3, "wins": 1}, PATH)
	assert_eq([LilloSettings.read("day", 0, PATH), LilloSettings.read("stars", 0, PATH), LilloSettings.read("wins", 0, PATH)], [5, 3, 1])
	assert_eq(Array(LilloSettings.keys(PATH)), ["day", "stars", "wins"])
	DirAccess.make_dir_absolute(PATH + ".tmp")
	LilloSettings.write_all({"day": 6, "stars": 0}, PATH)
	assert_eq([LilloSettings.read("day", 0, PATH), LilloSettings.read("stars", 0, PATH)], [5, 3], "all of them or none")


func test_erased_keys_are_gone_and_the_rest_stays() -> void:
	LilloSettings.write_all({"table_1": {"a": 1}, "table_2": {}, "name": "Ana"}, PATH)
	LilloSettings.erase(["table_1", "never_there"], PATH)
	assert_eq(Array(LilloSettings.keys(PATH)), ["table_2", "name"])
	assert_eq(LilloSettings.read("table_1", "gone", PATH), "gone")
	assert_false(FileAccess.file_exists(PATH + ".tmp"))
	LilloSettings.erase(["table_2", "name"], PATH)
	assert_gt(FileAccess.get_file_as_string(PATH).length(), 0, "with no key left it is still a settings file")
	assert_eq(LilloSettings.keys(PATH).size(), 0)
	assert_eq(LilloSettings.unreadable(PATH).size(), 0)


func test_erasing_from_an_unreadable_file_leaves_it_whole() -> void:
	_store("[player]\nstars = {\n")
	LilloSettings.erase(["stars"], PATH)
	assert_eq(FileAccess.get_file_as_string(PATH), "[player]\nstars = {\n")
	assert_engine_error_count(1)


func test_a_file_cut_short_is_set_aside_and_read_from_its_backup() -> void:
	for cut in ["", "[player]\n\nstars=[3, 2"]:
		DirAccess.remove_absolute(PATH)
		DirAccess.remove_absolute(PATH + ".bak")
		LilloSettings.write("stars", [3, 2, 1], PATH)
		LilloSettings.write("night", true, PATH)
		var asides := LilloSettings.unreadable(PATH).size()
		_store(cut)
		assert_eq(LilloSettings.read("stars", [], PATH), [3, 2, 1], "from the backup")
		var aside := LilloSettings.unreadable(PATH)
		assert_eq(aside.size(), asides + 1)
		assert_eq(FileAccess.get_file_as_string(aside[-1]), cut, "the broken one is kept whole")
		assert_string_contains(FileAccess.get_file_as_string(PATH), "stars=[3, 2, 1]", "and the file is good again before any write")
		LilloSettings.write("volume", 3, PATH)
		assert_eq(LilloSettings.read("stars", [], PATH), [3, 2, 1])
	assert_engine_error_count(1)


func test_an_unreadable_file_with_no_backup_reads_its_fallbacks_and_waits_for_a_write() -> void:
	_store("[player]\nstars = {\n")
	for i in 3:
		assert_eq(LilloSettings.read("stars", {}, PATH), {})
	assert_eq(FileAccess.get_file_as_string(PATH), "[player]\nstars = {\n")
	assert_engine_error_count(1)


func test_the_backup_is_a_while_older_than_the_file() -> void:
	LilloSettings.write("level", 1, PATH)
	LilloSettings.write("level", 2, PATH)
	LilloSettings.write("level", 3, PATH)
	assert_string_contains(FileAccess.get_file_as_string(PATH + ".bak"), "level=1", "a fresh one is left alone")
