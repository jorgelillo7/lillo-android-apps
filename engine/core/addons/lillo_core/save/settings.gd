## Small player preferences and progress kept between sessions in `user://settings.cfg`, shared by
## every game. The file is parsed once and kept: a read costs a look at the file's date and size.
class_name LilloSettings
extends RefCounted

const PATH := "user://settings.cfg"
const SECTION := "player"
## The command-line option of a debug build that names the file to use in place of PATH: a
## screenshot shows a sample game with it and the player's own settings are never opened.
const OPTION := "--settings"
## How old, in seconds, a file has to be to become the backup, `<path>.bak`. Android writes files to
## the disk some time after the game does, half a minute or so later: a power cut can take the newest
## ones, and a minute makes it unlikely, not impossible, that it takes the file and its backup. A test
## changes it.
static var settled := 60.0
## The file a write replaced, which waits beside the backup until it is old enough to be it.
const NEXT := ".bak.next"
## When set, reads and writes meant for PATH go to this file instead: tests use it to stay off the
## real settings.
static var redirect := ""
static var _asked := false
## path -> {file (ConfigFile), stamp (the file on disk it was read from), broken (it cannot be parsed)}.
static var _kept := {}


## The value of `key`, the caller's own to change.
static func read(key: String, fallback: Variant, path := PATH) -> Variant:
	var file: ConfigFile = _open(target(path)).file
	return _own(file.get_value(SECTION, key)) if file.has_section_key(SECTION, key) else fallback


## Every key with a value.
static func keys(path := PATH) -> PackedStringArray:
	var file: ConfigFile = _open(target(path)).file
	return file.get_section_keys(SECTION) if file.has_section(SECTION) else PackedStringArray()


static func write(key: String, value: Variant, path := PATH) -> void:
	write_all({key: value}, path)


## Saves every key of `values` in one go: all of them are kept, or none.
static func write_all(values: Dictionary, path := PATH) -> void:
	path = target(path)
	var file: ConfigFile = _open(path).file
	for key: String in values:
		file.set_value(SECTION, key, _own(values[key]))
	_save(path)


## Forgets `gone`, a list of keys, in one save, and in the backups too, so they never come back.
## Asked again after a kill half-way, it finishes: a file is only written when it has one of them.
static func erase(gone: Array, path := PATH) -> void:
	path = target(path)
	var file: ConfigFile = _open(path).file
	var here := gone.filter(func(key: String) -> bool: return file.has_section_key(SECTION, key))
	for key: String in here:
		file.erase_section_key(SECTION, key)
	if here.is_empty() or _save(path):
		for backup: String in [path + ".bak", path + NEXT]:
			_erase_from_backup(gone, backup)


## Deletes the file, its backup and anything half-written: nothing was ever kept there. For tests.
static func wipe(path := PATH) -> void:
	path = target(path)
	for left: String in [path, path + ".bak", path + NEXT, path + ".tmp", path + ".bak.tmp", path + NEXT + ".tmp"]:
		if FileAccess.file_exists(left):
			DirAccess.remove_absolute(left)
	_kept.erase(path)


## Files set aside for being unreadable, oldest first.
static func unreadable(path := PATH) -> PackedStringArray:
	var found := PackedStringArray()
	var n := 1
	while FileAccess.file_exists("%s.unreadable.%d" % [path, n]):
		found.append("%s.unreadable.%d" % [path, n])
		n += 1
	return found


## Sets the redirect from OPTION in `args`, in a debug build only; true when it did.
static func take_option(args := OS.get_cmdline_user_args(), debug := OS.is_debug_build()) -> bool:
	if not debug or not LilloArgs.has(OPTION, args):
		return false
	redirect = LilloArgs.value(OPTION, "", args)
	return true


## The file a read or write of `path` goes to: the redirect for PATH when there is one.
static func target(path := PATH) -> String:
	if not _asked:
		_asked = true
		if redirect == "":
			take_option()
	return redirect if path == PATH and redirect != "" else path


## Where an unreadable file at `path` is set aside.
static func _aside(path: String) -> String:
	return "%s.unreadable.%d" % [path, unreadable(path).size() + 1]


## A copy of `value` that shares nothing with it.
static func _own(value: Variant) -> Variant:
	if value is Dictionary or value is Array:
		return value.duplicate(true)
	return value.duplicate() if typeof(value) >= TYPE_PACKED_BYTE_ARRAY else value


## What tells one state of the file on disk from another; empty when there is no file. Two files of
## one size written by somebody else in the same second look the same.
static func _stamp(path: String) -> Array:
	return [FileAccess.get_modified_time(path), FileAccess.get_size(path)] if FileAccess.file_exists(path) else []


## The entry of `path`, parsed again only when the file on disk is not the one it came from. A
## file that is missing, empty or cannot be parsed gives way to its backup when that one can; with
## none it reads as empty, and a broken one stays where it is until the first write sets it aside.
static func _open(path: String) -> Dictionary:
	var stamp := _stamp(path)
	if _kept.has(path) and _kept[path].stamp == stamp:
		return _kept[path]
	var whole := _parse(path)
	var kept := {"file": whole if whole else ConfigFile.new(), "stamp": stamp, "broken": whole == null and not stamp.is_empty()}
	_kept[path] = kept
	if whole:
		return kept
	_renew_backup(path)
	# With no file at all, the one waiting is the file itself, moved there by a write that was cut off
	# before the new one took its place; beside a broken file it may have been written with it.
	var backups := [path + ".bak", path + NEXT] if kept.broken else [path + NEXT, path + ".bak"]
	var backup := _parse(backups[0])
	if backup == null:
		backup = _parse(backups[1])
	if backup:
		kept.file = backup
		_put(kept, path)
	return kept


## The file at `path` parsed, or null when there is none, it is empty or it cannot be parsed. One cut
## short exactly at the end of a value still can: it is taken for a whole one.
static func _parse(path: String) -> ConfigFile:
	var file := ConfigFile.new()
	return file if FileAccess.file_exists(path) and FileAccess.get_size(path) > 0 and file.load(path) == OK else null


## Saves the entry of `path`. One that cannot be saved is forgotten, so what is read stays what is on
## disk. True when it was.
static func _save(path: String) -> bool:
	var kept: Dictionary = _kept[path]
	var aside := "" if FileAccess.file_exists(path + NEXT) else path + NEXT
	if _put(kept, path, aside):
		_renew_backup(path)
		return true
	_kept.erase(path)
	return false


## The file waiting to be the backup takes its place once it is old enough. The next write leaves
## another one waiting, so a game that saves every few seconds has a backup a couple of minutes old.
static func _renew_backup(path: String) -> void:
	var next := path + NEXT
	# Either way: a clock put back would leave a date still to come.
	if not FileAccess.file_exists(next) or absf(Time.get_unix_time_from_system() - FileAccess.get_modified_time(next)) < settled:
		return
	if _parse(next):
		DirAccess.rename_absolute(next, path + ".bak")
	else:
		DirAccess.remove_absolute(next)


## Puts the entry on disk. The file it replaces moves to `aside`; a broken one, always out of the way
## under its own name.
static func _put(kept: Dictionary, path: String, aside := "") -> bool:
	var text: String = kept.file.encode_to_text()
	# Never an empty file: that is what a power cut leaves.
	if not _replace(path, text if text != "" else "[%s]\n" % SECTION, _aside(path) if kept.broken else aside, kept.broken):
		return false
	kept.broken = false
	kept.stamp = _stamp(path)
	return true


static func _erase_from_backup(gone: Array, backup: String) -> void:
	var file := _parse(backup)
	if file == null:
		return
	var here := gone.filter(func(key: String) -> bool: return file.has_section_key(SECTION, key))
	for key: String in here:
		file.erase_section_key(SECTION, key)
	# A backup that cannot be told to forget is no longer wanted.
	if not here.is_empty() and not _put({"file": file, "broken": false}, backup):
		DirAccess.remove_absolute(backup)


## Writes `text` to a temporary file and renames it over `path`, so a kill or a full disk leaves the
## old file whole. With an `aside`, the old file moves there once the new one is whole on disk, and
## back if it cannot take its place. One that will not move is replaced all the same (a backup that
## cannot be made is no reason to lose the write) unless it `must`. False when `path` does not hold
## the text.
static func _replace(path: String, text: String, aside := "", must := false) -> bool:
	var temporary := path + ".tmp"
	var moved := false
	if _store(temporary, text):
		moved = aside != "" and FileAccess.file_exists(path) and DirAccess.rename_absolute(path, aside) == OK
		if (moved or not must or not FileAccess.file_exists(path)) and DirAccess.rename_absolute(temporary, path) == OK:
			return true
	DirAccess.remove_absolute(temporary)
	if moved:
		DirAccess.rename_absolute(aside, path)
	return false


## A full disk takes part of a file without an error: only the size on disk says it is whole.
static func _store(path: String, text: String) -> bool:
	var bytes := text.to_utf8_buffer()
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null or not file.store_buffer(bytes):
		return false
	file.close()
	return FileAccess.get_size(path) == bytes.size()
