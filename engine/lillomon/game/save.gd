## The player's game, kept on the phone: who they are, their creatures, where they stand and
## what has happened.
class_name LillomonSave
extends RefCounted

const KEY := "game"
const PARTY_MAX := 5
## Slots on one page of the box.
const BOX_PAGE := 20

var hero := "chica"
## The creatures that travel with the player, PARTY_MAX at most; the rest wait in the box.
var party: Array = []
var box: Array = []
## item -> how many.
var bag := {}
## The bestiary: species -> true, for those met in a fight and those the player has had.
var seen := {}
var caught := {}
var map := LillomonMaps.START_MAP
var at := LillomonMaps.START
var flags := {}


func started() -> bool:
	return not party.is_empty()


func lead() -> LillomonMonster:
	return party[0] if not party.is_empty() else null


## True when no creature of the party can fight.
func worn_out() -> bool:
	return party.all(func(m: LillomonMonster) -> bool: return m.fainted())


## Takes in a caught creature. Returns true when it joined the party, false when it went to the box.
func keep(caught: LillomonMonster) -> bool:
	if party.size() < PARTY_MAX:
		party.append(caught)
		return true
	box.append(caught)
	return false


## Puts the creature at `index` at the head of the party.
func lead_with(index: int) -> void:
	if index > 0 and index < party.size():
		party.push_front(party.pop_at(index))


## Sends the party's creature at `index` to the box. Returns false when it is the only one
## left that can fight.
func store_away(index: int) -> bool:
	if index < 0 or index >= party.size():
		return false
	var able := party.filter(func(m: LillomonMonster) -> bool: return not m.fainted())
	if party.size() < 2 or (able.size() < 2 and not party[index].fainted()):
		return false
	box.append(party.pop_at(index))
	return true


## Swaps the party's creature at `mine` with the box's at `boxed`. Returns false when the
## party would be left with nobody able to fight.
func exchange(mine: int, boxed: int) -> bool:
	if mine < 0 or mine >= party.size() or boxed < 0 or boxed >= box.size():
		return false
	var others := party.filter(func(m: LillomonMonster) -> bool: return m != party[mine] and not m.fainted())
	if others.is_empty() and box[boxed].fainted():
		return false
	var out: LillomonMonster = party[mine]
	party[mine] = box[boxed]
	box[boxed] = out
	return true


## Swaps two places in the party.
func reorder(a: int, b: int) -> void:
	if a >= 0 and b >= 0 and a < party.size() and b < party.size():
		var held: LillomonMonster = party[a]
		party[a] = party[b]
		party[b] = held


## How many pages the box shows: always one with room to spare.
func box_pages() -> int:
	return box.size() / BOX_PAGE + 1


## Brings the box's creature at `index` into the party. Returns false when the party is full.
func take_out(index: int) -> bool:
	if index < 0 or index >= box.size() or party.size() >= PARTY_MAX:
		return false
	party.append(box.pop_at(index))
	return true


## Writes `species` in the bestiary as met.
func meet(species: String) -> void:
	seen[species] = true


## Writes every creature the player has in the bestiary as theirs.
func note_owned() -> void:
	for m in party + box:
		seen[m.species] = true
		caught[m.species] = true


func give(items: Dictionary) -> void:
	for item in items:
		bag[item] = int(bag.get(item, 0)) + int(items[item])


func heal() -> void:
	for m in party:
		m.restore()


func to_dict() -> Dictionary:
	var plain := func(m: LillomonMonster) -> Dictionary: return m.to_dict()
	return {"version": 2, "hero": hero, "party": party.map(plain), "box": box.map(plain), "bag": bag,
		"seen": seen.keys(), "caught": caught.keys(),
		"map": map, "x": at.x, "y": at.y, "flags": flags}


static func from_dict(d: Dictionary) -> LillomonSave:
	var s := LillomonSave.new()
	s.hero = str(d.get("hero", "chica"))
	for list in ["party", "box"]:
		for m in d.get(list, []):
			if m is Dictionary and LillomonDex.SPECIES.has(str(m.get("species", ""))):
				(s.party if list == "party" and s.party.size() < PARTY_MAX else s.box).append(LillomonMonster.from_dict(m))
	for list in ["seen", "caught"]:
		var known: Variant = d.get(list, [])
		if known is Array:
			for id in known:
				if LillomonDex.SPECIES.has(str(id)):
					s.get(list)[str(id)] = true
	for id in s.caught:
		s.seen[id] = true
	s.note_owned()
	var old_flags: Variant = d.get("flags", {})
	if int(d.get("version", 1)) < 2 and old_flags is Dictionary and old_flags.get("rival", false):
		s.give(LillomonItems.FIRST_BAG)
	var carried: Variant = d.get("bag", {})
	if carried is Dictionary:
		for item in LillomonItems.ORDER:
			if int(carried.get(item, 0)) > 0:
				s.bag[item] = int(carried[item])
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
