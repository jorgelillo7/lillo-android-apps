## Small player preferences kept between sessions in `user://settings.cfg`, shared by every game.
class_name LilloSettings
extends RefCounted

const PATH := "user://settings.cfg"
const SECTION := "player"
## When set, reads and writes meant for PATH go to this file instead: tests use it to stay off the
## real settings.
static var redirect := ""


static func read(key: String, fallback: Variant, path := PATH) -> Variant:
	path = _target(path)
	var file := ConfigFile.new()
	if file.load(path) != OK:
		return fallback
	return file.get_value(SECTION, key, fallback)


## Saves through a temporary file renamed over the old one, so a kill mid-save leaves the old file
## whole; when the temporary file cannot be written, nothing is. A file that exists but cannot be
## parsed is renamed to `<path>.unreadable.<n>` first, and left alone (the key unsaved) when that
## rename fails: it holds every game's progress.
static func write(key: String, value: Variant, path := PATH) -> void:
	path = _target(path)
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


static func _target(path: String) -> String:
	return redirect if path == PATH and redirect != "" else path
