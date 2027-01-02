## What a single game can end up with in its bestiary: where every species comes from, what is
## still missing in a save, and the clue a page never met gives.
class_name LillomonAlbum
extends RefCounted

## The flag of the diploma aunt Tere signs once every page is had.
const DIPLOMA := "album_diploma"
## Where aunt Tere lives: she hands over every first creature a game never had.
const STARTERS_AT := "granja"
## The creatures somebody of the story hands over once, whatever the maps say, and where.
const HANDED := {"parlotin": "valleaguado", "huchin": "meco", "chupetoso": "chalet", "tortugon": "palacio", "legajin": "alcala"}
## Those handed over at the end of an errand, whose page says what to look for in a line of its own, `clue_<species>`.
const ERRANDS := ["tortugon", "legajin"]
## The one the scout hands over, once a day and for good.
const SIGNED := "parlotin"
## The level a creature handed over to be raised comes at.
const RAISED_FROM := 5
## Where the back room is.
const BACK_ROOM_AT := "parque"


## Every species somebody hands over: species -> {map, again (it can be had more than once), after
## (it waits for the Lillostela), beat (whoever has it must be beaten first), lost (nobody hands it
## over: it is waited for there)}. A species with more than one giver keeps the one met first.
static func given() -> Dictionary:
	var out := {}
	for species: String in LillomonBestiary.STARTERS:
		out[species] = _gift(STARTERS_AT, true, false)
	for species: String in HANDED:
		out[species] = _gift(HANDED[species], false, false)
	out[SIGNED].again = true
	out[LillomonJousts.LOST] = _gift(LillomonJousts.LOST_MAP, LillomonMaps.LEGEND_AFTER == LillomonSave.LEAGUE_WON, false)
	out[LillomonJousts.LOST].lost = true
	for map: String in LillomonMaps.MAPS:
		for npc: Dictionary in LillomonMaps.MAPS[map].npcs:
			for species: String in npc.get("offers", []) + ([npc.brings] if npc.has("brings") else []):
				if not out.has(species):
					out[species] = _gift(map, false, npc.has("team"))
	for giver: String in LillomonGang.STARS:
		out[LillomonGang.STARS[giver]] = _gift(_stands(giver), LillomonGang.BACK.has(giver) or LillomonGang.FRIENDS.has(giver), true)
	for species: String in back_room_only():
		if not out.has(species):
			out[species] = _gift(BACK_ROOM_AT, true, true)
			out[species].again = true
	return out


static func _gift(map: String, after: bool, beat: bool) -> Dictionary:
	return {"map": map, "again": false, "after": after, "beat": beat, "lost": false}


## The first map somebody played by `actor`, or called so, stands on.
static func _stands(actor: String) -> String:
	for map: String in LillomonMaps.MAPS:
		for npc: Dictionary in LillomonMaps.MAPS[map].npcs:
			if npc.id == actor or npc.get("actor", "") == actor:
				return map
	return ""


## The first forms that live in no grass or water while a form grown from them lives in the grass,
## and that nobody hands over: only the back room has them.
static func back_room_only() -> Array:
	var out: Array = []
	for species: String in wild():
		var base := LillomonBestiary.base_of(species)
		if not wild().has(base) and not out.has(base) and not LillomonBackRoom.never(base) and not LillomonBestiary.STARTERS.has(base):
			out.append(base)
	return out


static var _wild := {}
## Every species a player can meet wild: in the grass of a map that has such grass, or in a water
## that is fished.
static func wild() -> Dictionary:
	if _wild.is_empty():
		for map: String in LillomonMaps.MAPS:
			var grass := false
			for row: String in LillomonMaps.rows(map):
				for letter: String in LillomonMaps.lair(map):
					grass = grass or row.contains(letter)
			var fish: Dictionary = LillomonMaps.MAPS[map].get("fish", {})
			for species: String in (LillomonMaps.residents(map) if grass else []) + fish.get("wild", []) + [fish.get("rare", "")]:
				if LillomonBestiary.SPECIES.has(species):
					_wild[species] = true
	return _wild


## How `species` is come by, the nearest way first: "wild", "given", "grown" (from another one),
## "wayfarer", "whale" or "old"; "" for one that nothing gives.
static func source(species: String) -> String:
	if LillomonBestiary.OLD_ONES.has(species):
		return "old"
	if LillomonMaps.legends().has(species):
		return "wayfarer"
	if LillomonJousts.GIVES.has(species):
		return "whale"
	if wild().has(species):
		return "wild"
	if given().has(species):
		return "given"
	return "grown" if LillomonBestiary.base_of(species) != species else ""


## Every species one game that began with `starter` can end up having had, an Old One counting once
## beaten. `firsts` and `again` stand in for the game's own lists: what is come by with no growing,
## and which of it can be had as often as wanted.
static func reachable(starter: String, firsts: Variant = null, again: Variant = null) -> Dictionary:
	var have := {}
	var many := {}
	if firsts == null:
		for species: String in LillomonBestiary.SPECIES:
			if not ["grown", ""].has(source(species)):
				have[species] = true
		for species: String in wild():
			many[species] = true
		for species: String in given():
			if given()[species].again:
				many[species] = true
	else:
		for species: String in firsts:
			have[species] = true
		for species: String in again:
			many[species] = true
	have[starter] = true
	var todo: Array = have.keys()
	while not todo.is_empty():
		var species: String = todo.pop_back()
		var d: Dictionary = LillomonBestiary.SPECIES[species]
		# One creature grows one way: every branch needs a kind that can be had again.
		var next: Array = LillomonBestiary.nexts(species) if many.has(species) or not d.has("branches") else []
		for grown: String in next:
			var news := not have.has(grown) or (many.has(species) and not many.has(grown))
			have[grown] = true
			if many.has(species):
				many[grown] = true
			if news:
				todo.append(grown)
	return have


## True when `save` has had `species`: owned at some time, or, for an Old One, beaten.
static func had(save: LillomonSave, species: String) -> bool:
	return save.caught.has(species) or (LillomonBestiary.OLD_ONES.has(species) and save.beat_old_ones())


## The pages `save` has not had yet, in the bestiary's order.
static func missing(save: LillomonSave) -> Array:
	return LillomonBestiary.pages().filter(func(species: String) -> bool: return not had(save, species))


## The first creatures aunt Tere still has for `save`: every one a game can begin with that it
## never had, once the Lillostela is won.
static func owed_starters(save: LillomonSave) -> Array:
	if not save.won_league():
		return []
	return LillomonBestiary.STARTERS.filter(func(species: String) -> bool: return not save.caught.has(species))


## The temperament of the one the scout offers `save` on `day`: one whose last form the game has
## not had and no creature of the line it holds would grow into, while there is any; any after that.
static func signed_temper(save: LillomonSave, day: int) -> String:
	var branches := {}
	for form: String in LillomonBestiary.line_of(SIGNED):
		branches.merge(LillomonBestiary.SPECIES[form].get("branches", {}))
	var held := {}
	for m: LillomonMonster in save.party + save.box:
		if LillomonBestiary.base_of(m.species) == SIGNED:
			held[m.temperament] = true
	var all: Array = LillomonElements.TEMPERAMENTS.keys()
	for temper: String in all:
		if branches.has(temper) and not save.caught.has(branches[temper]) and not held.has(temper):
			return temper
	return all[posmod(day, all.size())]


## What the back room has for `save` before anything else, once the Lillostela is won: the first
## forms only it has, while the game never had one.
static func back_room_first(save: LillomonSave) -> Array:
	if not save.won_league():
		return []
	return back_room_only().filter(func(species: String) -> bool: return not save.caught.has(species))


## The form `species` grows from, "" for a first form.
static func grows_from(species: String) -> String:
	for other: String in LillomonBestiary.SPECIES:
		if LillomonBestiary.nexts(other).has(species):
			return other
	return ""


## The clue of the page of `species` for `save`, which never met it: {key (of the texts), map,
## from, temper}, each "" when the clue does not say it. A place is only named once the player has
## been there, and the form it grows from only once that one was met. One of ERRANDS has its own line there, with no map. One handed over says whether
## its giver must be beaten, and, while the Lillostela is not won, that it waits for it.
static func clue(save: LillomonSave, species: String) -> Dictionary:
	var out := {"key": "", "map": "", "from": "", "temper": ""}
	var kind := source(species)
	var known: Dictionary = LillomonAtlas.known(save)
	if kind == "wild":
		for home: Dictionary in LillomonMaps.homes(species):
			if known.has(home.map):
				out.key = "clue_lives" if home.when == "" else "clue_lives_" + str(home.when)
				out.map = home.map
				return out
		kind = "grown" if save.seen.has(grows_from(species)) else "far"
	if kind == "given":
		var map: String = given()[species].map
		if not known.has(map):
			out.key = "clue_given_far"
			return out
		if ERRANDS.has(species):
			out.key = "clue_" + species
			return out
		var gift: Dictionary = given()[species]
		out.key = ("clue_lost" if gift.lost else "clue_given_beat" if gift.beat else "clue_given") + ("_later" if gift.after and not save.won_league() else "")
		out.map = map
		return out
	out.key = "clue_" + (kind if kind != "" else "grown")
	var before := grows_from(species)
	if kind == "grown" and save.seen.has(before):
		out.key = "clue_grown_of"
		out.from = before
		var branches: Dictionary = LillomonBestiary.SPECIES[before].get("branches", {})
		if branches.values().has(species):
			out.key = "clue_grown_temper"
			out.temper = branches.find_key(species)
	return out
