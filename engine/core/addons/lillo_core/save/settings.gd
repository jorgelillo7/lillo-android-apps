## Small player preferences and progress kept between sessions in `user://settings.cfg`, shared by
## every game. The file is parsed once and kept: a read costs a look at the file's date and size.
class_name LilloSettings
extends RefCounted

const PATH := "user://settings.cfg"
const SECTION := "player"
## The command-line option of a debug build that names the file to use in place of PATH: a
## screenshot shows a sample game with it and the player's own settings are never opened.
const OPTION := "--settings"
## How old, in seconds, the copy in `<path>.bak` gets before a write refreshes it. Not on every
## write: a power cut can take the last few files written, and the copy must not be one of them.
const BACKUP_AGE := 600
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


## Forgets `gone`, a list of keys, in one save; nothing is written when none of them has a value.
static func erase(gone: Array, path := PATH) -> void:
	path = target(path)
	var file: ConfigFile = _open(path).file
	var here := gone.filter(func(key: String) -> bool: return file.has_section_key(SECTION, key))
	for key: String in here:
		file.erase_section_key(SECTION, key)
	if not here.is_empty():
		_save(path)


## Files set aside for being unreadable, oldest first.
static func unreadable(path := PATH) -> PackedStringArray:
	var found := PackedStringArray()
	var n := 1
	while FileAccess.file_exists("%s.unreadable.%d" % [path, n]):
		found.append("%s.unreadable.%d" % [path, n])
		n += 1
	return found


## Renames an unreadable file to the next free `<path>.unreadable.<n>`; anything but OK means it
## is still at `path`.
static func set_aside(path: String) -> Error:
	return DirAccess.rename_absolute(path, _aside(path))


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
## file that is empty or cannot be parsed gives way to its backup when that one can; with none it reads as
## empty and stays where it is until the first write sets it aside.
static func _open(path: String) -> Dictionary:
	var stamp := _stamp(path)
	if _kept.has(path) and _kept[path].stamp == stamp:
		return _kept[path]
	var kept := {"file": ConfigFile.new(), "stamp": stamp, "broken": false}
	_kept[path] = kept
	if stamp.is_empty() or (stamp[1] > 0 and kept.file.load(path) == OK):
		return kept
	kept.file = ConfigFile.new()
	kept.broken = true
	var backup := ConfigFile.new()
	if FileAccess.file_exists(path + ".bak") and backup.load(path + ".bak") == OK:
		kept.file = backup
		# Copied, not renamed: a kill between two renames would leave no settings file at all.
		if DirAccess.copy_absolute(path, _aside(path)) == OK and _replace(path, backup.encode_to_text()):
			kept.broken = false
			kept.stamp = _stamp(path)
	return kept


## Puts the entry of `path` on disk, once a broken file there has been set aside. One that cannot be
## saved is forgotten, so what is read stays what is on disk.
static func _save(path: String) -> void:
	var kept: Dictionary = _kept[path]
	if kept.broken and set_aside(path) != OK:
		_kept.erase(path)
		return
	kept.broken = false
	_back_up(path)
	var text: String = kept.file.encode_to_text()
	# Never an empty file: that is what a power cut leaves.
	if _replace(path, text if text != "" else "[%s]\n" % SECTION):
		kept.stamp = _stamp(path)
	else:
		_kept.erase(path)


static func _back_up(path: String) -> void:
	var backup := path + ".bak"
	if not FileAccess.file_exists(path):
		return
	if FileAccess.file_exists(backup) and absf(Time.get_unix_time_from_system() - FileAccess.get_modified_time(backup)) < BACKUP_AGE:
		return
	_replace(backup, FileAccess.get_file_as_string(path))


## Writes `text` to a temporary file renamed over `path`, so a kill or a full disk leaves the old
## file whole. False when `path` does not hold the text.
static func _replace(path: String, text: String) -> bool:
	var temporary := path + ".tmp"
	if not _store(temporary, text):
		DirAccess.remove_absolute(temporary)
		return false
	if DirAccess.rename_absolute(temporary, path) == OK:
		return true
	# The new contents are whole in the temporary file; only then is an in-place save worth the risk.
	var stored := _store(path, text)
	DirAccess.remove_absolute(temporary)
	return stored


## A full disk takes part of a file without an error: only the size on disk says it is whole.
static func _store(path: String, text: String) -> bool:
	var bytes := text.to_utf8_buffer()
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null or not file.store_buffer(bytes):
		return false
	file.close()
	return FileAccess.get_size(path) == bytes.size()
