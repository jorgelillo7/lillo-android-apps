extends RefCounted
## League Cards 1.x's save, read once by 2.0 so an updated player keeps their record. 1.x kept its
## state as JSON under the key "state" of a DataStore preferences file (a protobuf PreferenceMap:
## field 1 holds map entries, each a key (1) and a Value (2) whose string is field 5). Godot's
## user:// is the app's files/ folder, where 1.x wrote it. The file is only ever read.

const PATH := "user://datastore/league.preferences_pb"


## The JSON text under "state", or "" when `bytes` is not a preferences file holding one.
static func state_json(bytes: PackedByteArray) -> String:
	for entry in _fields(bytes, 1):
		var key := ""
		var value := PackedByteArray()
		for field in _all(entry):
			if field[0] == 1:
				key = (field[1] as PackedByteArray).get_string_from_utf8()
			elif field[0] == 2:
				value = field[1]
		if key == "state":
			var text: Array = _fields(value, 5)
			return "" if text.is_empty() else (text[0] as PackedByteArray).get_string_from_utf8()
	return ""


## The 1.x record from the file's `bytes`: {seasons, titles, best, endings, dropped} (dropped: a
## season was under way), or {} when the file cannot be read.
static func record(bytes: PackedByteArray) -> Dictionary:
	var text := state_json(bytes)
	var json := JSON.new()
	if text == "" or json.parse(text) != OK or not json.data is Dictionary:
		return {}
	var saved: Dictionary = json.data
	var season = saved.get("season")
	return {
		"seasons": int(saved.get("seasonsPlayed", 0)),
		"titles": int(saved.get("titles", 0)),
		"best": int(saved.get("bestPosition", 0) if saved.get("bestPosition") != null else 0),
		"endings": (saved.get("endingsSeen", []) as Array).size(),
		"dropped": season is Dictionary and season.get("ending") == null,
	}


## The length-delimited payloads of field `number` in `bytes`; [] when they do not parse.
static func _fields(bytes: PackedByteArray, number: int) -> Array:
	return _all(bytes).filter(func(f): return f[0] == number and f[1] is PackedByteArray).map(func(f): return f[1])


## Every [field number, value] of a protobuf message: an int for varints, bytes for
## length-delimited fields; [] when the bytes are not a well-formed message.
static func _all(bytes: PackedByteArray) -> Array:
	var out := []
	var at := 0
	while at < bytes.size():
		var tag := _varint(bytes, at)
		if tag.is_empty():
			return []
		at = tag[1]
		var number: int = tag[0] >> 3
		match tag[0] & 7:
			0:
				var v := _varint(bytes, at)
				if v.is_empty():
					return []
				out.append([number, v[0]])
				at = v[1]
			1:
				at += 8
			2:
				var length := _varint(bytes, at)
				if length.is_empty() or length[1] + length[0] > bytes.size():
					return []
				out.append([number, bytes.slice(length[1], length[1] + length[0])])
				at = length[1] + length[0]
			5:
				at += 4
			_:
				return []
		if at > bytes.size():
			return []
	return out


## [value, next index] of the varint at `at`, or [] when it runs off the end.
static func _varint(bytes: PackedByteArray, at: int) -> Array:
	var value := 0
	var shift := 0
	while at < bytes.size() and shift < 64:
		var b := bytes[at]
		value |= (b & 0x7f) << shift
		at += 1
		if b & 0x80 == 0:
			return [value, at]
		shift += 7
	return []
