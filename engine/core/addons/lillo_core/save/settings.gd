## Small player preferences kept between sessions in `user://settings.cfg`, shared by every game.
class_name LilloSettings
extends RefCounted

const PATH := "user://settings.cfg"
const SECTION := "player"


static func read(key: String, fallback: Variant, path := PATH) -> Variant:
	var file := ConfigFile.new()
	if file.load(path) != OK:
		return fallback
	return file.get_value(SECTION, key, fallback)


## Saves through a temporary file renamed over the old one, so a kill mid-save leaves the old file
## whole. A file that exists but cannot be parsed is renamed to `<path>.unreadable.<n>` first, never
## overwritten: it holds every game's progress.
static func write(key: String, value: Variant, path := PATH) -> void:
	var file := ConfigFile.new()
	var loaded := file.load(path)
	if loaded != OK and loaded != ERR_FILE_NOT_FOUND:
		set_aside(path)
		file = ConfigFile.new()
	file.set_value(SECTION, key, value)
	var temporary := path + ".tmp"
	if file.save(temporary) != OK or DirAccess.rename_absolute(temporary, path) != OK:
		DirAccess.remove_absolute(temporary)
		file.save(path)


## Files set aside by [method write], oldest first.
static func unreadable(path := PATH) -> PackedStringArray:
	var found := PackedStringArray()
	var n := 1
	while FileAccess.file_exists("%s.unreadable.%d" % [path, n]):
		found.append("%s.unreadable.%d" % [path, n])
		n += 1
	return found


static func set_aside(path: String) -> void:
	var n := unreadable(path).size() + 1
	DirAccess.rename_absolute(path, "%s.unreadable.%d" % [path, n])
