extends GutTest

const PATH := "user://test_settings.cfg"


func after_each() -> void:
	LilloSettings.settled = 60.0
	LilloSettings.wipe(PATH)
	for aside in LilloSettings.unreadable(PATH):
		DirAccess.remove_absolute(aside)
	# A test may have put a folder in the way of either.
	for left in [PATH + ".tmp", PATH + ".unreadable.1"]:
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
	assert_eq(LilloSettings.read("level", 0, PATH), 0, "deleted, with no backup yet")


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


## A file with `stars` and `night`, and a backup of when it had only `stars`.
func _with_a_backup() -> void:
	LilloSettings.wipe(PATH)
	LilloSettings.settled = 0.0
	LilloSettings.write("stars", [3, 2, 1], PATH)
	LilloSettings.write("night", true, PATH)
	LilloSettings.settled = 60.0


## The process closed and the game opened again.
func _opened_again() -> void:
	LilloSettings._kept.erase(PATH)


func test_an_empty_or_unreadable_file_is_set_aside_and_read_from_its_backup() -> void:
	for broken in ["", "[player]\n\nstars=[3, 2"]:
		_with_a_backup()
		var asides := LilloSettings.unreadable(PATH).size()
		_store(broken)
		assert_eq(LilloSettings.read("stars", [], PATH), [3, 2, 1], "from the backup")
		var aside := LilloSettings.unreadable(PATH)
		assert_eq(aside.size(), asides + 1)
		assert_eq(FileAccess.get_file_as_string(aside[-1]), broken, "the broken one is kept whole")
		assert_string_contains(FileAccess.get_file_as_string(PATH), "stars=[3, 2, 1]", "and the file is good again before any write")
		_opened_again()
		LilloSettings.write("volume", 3, PATH)
		assert_eq(LilloSettings.read("stars", [], PATH), [3, 2, 1])
		assert_eq(LilloSettings.unreadable(PATH).size(), asides + 1, "set aside once")
	assert_engine_error_count(1)


func test_a_missing_file_is_read_from_its_backup() -> void:
	_with_a_backup()
	DirAccess.remove_absolute(PATH)
	assert_eq(LilloSettings.read("stars", [], PATH), [3, 2, 1])
	LilloSettings.write("volume", 3, PATH)
	_opened_again()
	assert_eq(LilloSettings.read("stars", [], PATH), [3, 2, 1], "and a write after it loses nothing")
	LilloSettings.wipe(PATH)
	assert_eq(LilloSettings.read("stars", [], PATH), [], "wiped, there is nothing to go back to")


func test_with_no_room_to_save_a_broken_file_stays_and_the_backup_is_read() -> void:
	_with_a_backup()
	_store("[player]\nstars = {\n")
	# Nothing can be written: the temporary file's place is taken by a folder that cannot be removed.
	DirAccess.make_dir_recursive_absolute(PATH + ".tmp/full")
	for start in 3:
		_opened_again()
		assert_eq(LilloSettings.read("stars", [], PATH), [3, 2, 1])
		LilloSettings.write("volume", 3, PATH)
		assert_eq(LilloSettings.read("volume", 0, PATH), 0, "not saved, so not read")
		assert_eq(FileAccess.get_file_as_string(PATH), "[player]\nstars = {\n", "never without a file")
		assert_eq(LilloSettings.unreadable(PATH).size(), 0, "nor with a pile of copies")
	DirAccess.remove_absolute(PATH + ".tmp/full")
	DirAccess.remove_absolute(PATH + ".tmp")
	_opened_again()
	LilloSettings.write("volume", 3, PATH)
	assert_eq(LilloSettings.read("stars", [], PATH), [3, 2, 1], "with room again everything is there")
	assert_eq(LilloSettings.read("volume", 0, PATH), 3)
	assert_eq(LilloSettings.unreadable(PATH).size(), 1)
	assert_engine_error_count(7)


func test_an_empty_or_broken_backup_is_no_backup() -> void:
	for bad in ["", "[player]\nstars = {\n"]:
		LilloSettings.wipe(PATH)
		_store("[player\n")
		var file := FileAccess.open(PATH + ".bak", FileAccess.WRITE)
		file.store_string(bad)
		file.close()
		for start in 3:
			_opened_again()
			assert_eq(LilloSettings.read("stars", "none", PATH), "none")
		assert_eq(LilloSettings.unreadable(PATH).size(), 0, "nothing piles up")
		assert_eq(FileAccess.get_file_as_string(PATH), "[player\n")
	assert_engine_error_count(9)


func test_what_was_erased_does_not_come_back_from_the_backup() -> void:
	_with_a_backup()
	LilloSettings.erase(["stars"], PATH)
	for broken in ["", "gone"]:
		if broken == "gone":
			DirAccess.remove_absolute(PATH)
		else:
			_store(broken)
		_opened_again()
		assert_eq(LilloSettings.read("stars", "none", PATH), "none")
	_with_a_backup()
	LilloSettings.settled = 0.0
	LilloSettings.erase(["stars"], PATH)
	DirAccess.remove_absolute(PATH)
	assert_eq(LilloSettings.read("stars", "none", PATH), "none", "nor from the file the erase moved there")
	assert_eq(LilloSettings.read("night", false, PATH), true, "and the rest is still backed up")


func test_an_unreadable_file_with_no_backup_reads_its_fallbacks_and_waits_for_a_write() -> void:
	_store("[player]\nstars = {\n")
	for i in 3:
		assert_eq(LilloSettings.read("stars", {}, PATH), {})
	assert_eq(FileAccess.get_file_as_string(PATH), "[player]\nstars = {\n")
	assert_engine_error_count(1)


func test_an_erase_cut_half_way_is_finished_by_asking_again() -> void:
	_with_a_backup()
	var before := FileAccess.get_file_as_string(PATH + ".bak")
	LilloSettings.erase(["stars"], PATH)
	# Killed after the file and before its backups.
	for left in [".bak", LilloSettings.NEXT]:
		var file := FileAccess.open(PATH + left, FileAccess.WRITE)
		file.store_string(before)
		file.close()
	var main := FileAccess.get_file_as_string(PATH)
	LilloSettings.erase(["stars"], PATH)
	assert_eq(FileAccess.get_file_as_string(PATH), main, "the file had nothing left to forget")
	for left in [".bak", LilloSettings.NEXT]:
		assert_false(FileAccess.get_file_as_string(PATH + left).contains("stars"), left)


func test_only_a_file_old_enough_becomes_the_backup_and_the_newer_one_is_the_last_resort() -> void:
	LilloSettings.write("level", 1, PATH)
	LilloSettings.write("level", 2, PATH)
	LilloSettings.write("level", 3, PATH)
	assert_false(FileAccess.file_exists(PATH + ".bak"), "none is a minute old")
	assert_string_contains(FileAccess.get_file_as_string(PATH + LilloSettings.NEXT), "level=1", "the first waits its turn")
	DirAccess.remove_absolute(PATH)
	assert_eq(LilloSettings.read("level", 0, PATH), 1, "with no backup, the one waiting is better than nothing")
	LilloSettings.settled = 0.0
	LilloSettings.write("level", 4, PATH)
	assert_true(FileAccess.file_exists(PATH + ".bak"))
	assert_false(FileAccess.file_exists(PATH + LilloSettings.NEXT))


func test_a_write_cut_off_between_its_two_moves_goes_on_from_the_newest_file() -> void:
	var level := func(left: String, value: int) -> void:
		var file := FileAccess.open(PATH + left, FileAccess.WRITE)
		file.store_string("[player]\n\nlevel=%d\n" % value)
		file.close()
	level.call(".bak", 10)
	level.call(LilloSettings.NEXT, 50)
	assert_eq(LilloSettings.read("level", 0, PATH), 50, "the file had been moved there, and nothing took its place")
	assert_string_contains(FileAccess.get_file_as_string(PATH), "level=50", "it is the file again")
	_opened_again()
	level.call(".bak", 10)
	level.call(LilloSettings.NEXT, 50)
	_store("[player]\nlevel = {\n")
	assert_eq(LilloSettings.read("level", 0, PATH), 10, "beside a broken file, the older one is the safe one")
	assert_engine_error_count(1)


func test_a_broken_file_waiting_never_takes_the_backup_s_place() -> void:
	_with_a_backup()
	var file := FileAccess.open(PATH + LilloSettings.NEXT, FileAccess.WRITE)
	file.close()
	LilloSettings.settled = 0.0
	LilloSettings.write("volume", 3, PATH)
	assert_string_contains(FileAccess.get_file_as_string(PATH + ".bak"), "stars=[3, 2, 1]")
	assert_false(FileAccess.file_exists(PATH + LilloSettings.NEXT))


func test_a_game_that_never_stops_saving_has_a_recent_backup() -> void:
	LilloSettings.settled = 2.0
	var writes := 0
	var until := Time.get_ticks_msec() + 9000
	while Time.get_ticks_msec() < until:
		writes += 1
		LilloSettings.write("level", writes, PATH)
		await wait_seconds(0.2)
	DirAccess.remove_absolute(PATH)
	DirAccess.remove_absolute(PATH + LilloSettings.NEXT)
	var kept: int = LilloSettings.read("level", 0, PATH)
	assert_between(kept, writes / 4, writes - 1, "of %d writes, all less than two seconds apart" % writes)
