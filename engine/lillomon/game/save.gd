## The player's game, kept on the phone: who they are, their creatures, where they stand and
## what has happened.
class_name LillomonSave
extends RefCounted

const KEY := "game"

var hero := "chica"
var party: Array = []
var map := LillomonMaps.START_MAP
var at := LillomonMaps.START
var flags := {}


func started() -> bool:
	return not party.is_empty()


func lead() -> LillomonMonster:
	return party[0] if not party.is_empty() else null


func heal() -> void:
	for m in party:
		m.restore()


func to_dict() -> Dictionary:
	return {"version": 1, "hero": hero, "party": party.map(func(m: LillomonMonster) -> Dictionary: return m.to_dict()),
		"map": map, "x": at.x, "y": at.y, "flags": flags}


static func from_dict(d: Dictionary) -> LillomonSave:
	var s := LillomonSave.new()
	s.hero = str(d.get("hero", "chica"))
	for m in d.get("party", []):
		if LillomonDex.SPECIES.has(str(m.get("species", ""))):
			s.party.append(LillomonMonster.from_dict(m))
	var where := str(d.get("map", LillomonMaps.START_MAP))
	var spot := Vector2i(int(d.get("x", LillomonMaps.START.x)), int(d.get("y", LillomonMaps.START.y)))
	if LillomonMaps.MAPS.has(where) and LillomonMaps.walkable(where, spot):
		s.map = where
		s.at = spot
	s.flags = d.get("flags", {})
	return s


func store(path := LilloSettings.PATH) -> void:
	LilloSettings.write(KEY, to_dict(), path)


static func load_from(path := LilloSettings.PATH) -> LillomonSave:
	var d: Variant = LilloSettings.read(KEY, {}, path)
	return from_dict(d if d is Dictionary else {})


static func erase(path := LilloSettings.PATH) -> void:
	LilloSettings.write(KEY, {}, path)
