## Small player preferences kept between sessions in `user://settings.cfg`, shared by every game.
class_name LilloSettings
extends RefCounted

const PATH := "user://settings.cfg"
const SECTION := "player"
## The command-line option of a debug build that names the file to use in place of PATH: a
## screenshot shows a sample game with it and the player's own settings are never opened.
const OPTION := "--settings"
## When set, reads and writes meant for PATH go to this file instead: tests use it to stay off the
## real settings.
static var redirect := ""
static var _asked := false


static func read(key: String, fallback: Variant, path := PATH) -> Variant:
	path = target(path)
	var file := ConfigFile.new()
	if file.load(path) != OK:
		return fallback
	return file.get_value(SECTION, key, fallback)


## Saves through a temporary file renamed over the old one, so a kill mid-save leaves the old file
## whole; when the temporary file cannot be written, nothing is. A file that exists but cannot be
## parsed is renamed to `<path>.unreadable.<n>` first, and left alone (the key unsaved) when that
## rename fails: it holds every game's progress.
static func write(key: String, value: Variant, path := PATH) -> void:
	path = target(path)
	var file := ConfigFile.new()
	var loaded := file.load(path)
	if loaded != OK and loaded != ERR_FILE_NOT_FOUND:
		if set_aside(path) != OK:
			return
		file = ConfigFile.new()
	file.set_value(SECTION, key, value)
	var temporary := path + ".tmp"
	if file.save(temporary) != OK:
		DirAccess.remove_absolute(temporary)
		return
	if DirAccess.rename_absolute(temporary, path) != OK:
		# The new contents are whole in the temporary file; only then is an in-place save worth the risk.
		file.save(path)
		DirAccess.remove_absolute(temporary)


## Files set aside by [method write], oldest first.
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
	var n := unreadable(path).size() + 1
	return DirAccess.rename_absolute(path, "%s.unreadable.%d" % [path, n])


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
