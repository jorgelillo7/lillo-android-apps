## The back room of the lemonade stall: who of the player's can be put up, who the dealer puts up,
## and the rush his creature fights with.
class_name LillomonBackRoom
extends RefCounted

## The flags of a save: the last day the back room was played; the creatures the dealer keeps, each
## whole as LillomonMonster.to_dict gives it; the species of the rare one he has on the table
## while he keeps them, as it fought, and its temperament; and the level at which the player has
## beaten him for them, while the choice is still to be made.
const DAY := "back_room_day"
const KEPT := "back_room_kept"
const HIS := "back_room_his"
const WON := "back_room_won"
const TEMPER := "back_room_temper"
## Species handed over by somebody of the story, whatever the grass holds.
const GIFTS := ["parlotin", "huchin"]
## Why a creature cannot be put up, as the texts name each reason.
const NOT_WILD := "trastienda_no_salvaje"
const LAST_FIGHTER := "trastienda_ultimo"
const OPENS_A_WAY := "trastienda_camino"
const TOO_FEW := "trastienda_pocos"
const TOO_STRONG := "trastienda_sobrado"
const TOO_WEAK := "trastienda_corto"


## Every species met wild somewhere (grass by day and by night, the rare one of a place, what a
## rod brings up) and every form grown from one of them; and the whole line of what lives in the
## grass, the forms it grew from too.
static func met_wild() -> Dictionary:
	var out := {}
	for map: String in LillomonMaps.MAPS:
		var m: Dictionary = LillomonMaps.MAPS[map]
		var fish: Dictionary = m.get("fish", {})
		for species: String in LillomonMaps.residents(map) + fish.get("wild", []) + [fish.get("rare", "")]:
			if LillomonBestiary.SPECIES.has(species):
				for form: String in LillomonBestiary.line_of(species):
					out[form] = true
		for species: String in LillomonMaps.residents(map):
			for form: String in LillomonBestiary.line_of(LillomonBestiary.base_of(species)):
				out[form] = true
	return out


## Species given once by somebody: the fixed ones and whatever a person of the maps brings or offers,
## with the whole of each one's line.
static func given() -> Dictionary:
	var out := {}
	var firsts: Array = GIFTS.duplicate()
	for map: String in LillomonMaps.MAPS:
		for npc: Dictionary in LillomonMaps.MAPS[map].npcs:
			if npc.has("brings"):
				firsts.append(npc.brings)
			firsts.append_array(npc.get("offers", []))
	for species: String in firsts:
		for form: String in LillomonBestiary.line_of(LillomonBestiary.base_of(species)):
			out[form] = true
	return out


## True when `species` is never put up by anybody: one of a kind, a legendary, an Old One, a
## gift, or one that lives wild nowhere. The line the player started with is told by the save.
static func never(species: String) -> bool:
	if not _never.has(species):
		_never[species] = _is_never(species)
	return _never[species]


static func _is_never(species: String) -> bool:
	return LillomonBestiary.SINGULAR.has(species) or LillomonBestiary.OLD_ONES.has(species) or LillomonBestiary.legendary(species) \
		or given().has(species) or not met_wild().has(species)


## The obstacles still closed in the places `save` has reached, each with who of its team and box
## can open it: [[obstacle, able]]. Worked out once for all of them.
static func closed_ways(save: LillomonSave) -> Array:
	var all: Array = save.party + save.box
	# Creatures of one species and level that were taught the same know the same: each such kind is asked once.
	var kinds := {}
	var out: Array = []
	for map: String in LillomonAtlas.known(save):
		for obstacle: Dictionary in LillomonMaps.obstacles(map):
			if obstacle.has("item") or save.flags.get(LillomonMaps.OPENED + str(obstacle.id), false):
				continue
			if kinds.is_empty():
				for m: LillomonMonster in all:
					var kind := [m.species, m.level, m.taught]
					if not kinds.has(kind):
						kinds[kind] = {"rank": m.rank(), "knows": m.learnt(), "who": []}
					kinds[kind].who.append(m)
			var needed := int(obstacle.get("rank", 0))
			var able: Array = []
			for kind: Array in kinds:
				if int(kinds[kind].rank) >= needed and kinds[kind].knows.any(func(t: String) -> bool: return LillomonField.fits(obstacle, t)):
					able.append_array(kinds[kind].who)
			out.append([obstacle, able])
	return out


## Why the creatures of `group`, of `save`'s team or box, cannot all go at once: it would leave
## nobody of the team able to fight, or nobody able to open an obstacle still closed in a place the
## player has reached. "" when they can. `ways` is `closed_ways(save)` when it is already known.
static func group_blocked(save: LillomonSave, group: Array, ways: Variant = null) -> String:
	if not save.party.any(func(m: LillomonMonster) -> bool: return not m.fainted() and not group.has(m)):
		return LAST_FIGHTER
	for way: Array in (ways if ways != null else closed_ways(save)):
		var able: Array = way[1]
		if not able.is_empty() and able.size() <= group.size() and able.all(func(m: LillomonMonster) -> bool: return group.has(m)):
			return OPENS_A_WAY
	return ""


## True for a creature of the line `save`'s player started with. A game that does not say which
## it was keeps every line a player could once start with.
static func started_with(save: LillomonSave, species: String) -> bool:
	var first := str(save.flags.get("starter", ""))
	if LillomonBestiary.SPECIES.has(first):
		return LillomonBestiary.base_of(first) == LillomonBestiary.base_of(species)
	return LillomonBestiary.FORMER_STARTERS.has(LillomonBestiary.base_of(species))


## Every creature of the team, then of the box, with how many of its kind go together and why it
## cannot be put up ("" when it can): [{who, together, why}]. A common one needs two more common
## ones that can go.
static func rows(save: LillomonSave) -> Array:
	var out: Array = []
	var common := 0
	var standing_up: Array = save.party.filter(func(m: LillomonMonster) -> bool: return not m.fainted())
	var only := {}
	for way: Array in closed_ways(save):
		if way[1].size() == 1:
			only[way[1][0]] = true
	var species := {}
	for m: LillomonMonster in save.party + save.box:
		if not species.has(m.species):
			var kept_out := never(m.species) or started_with(save, m.species)
			species[m.species] = [kept_out, 1 if kept_out else together(m)]
		var out_for_good: bool = species[m.species][0]
		var why := ""
		if out_for_good:
			why = NOT_WILD
		elif standing_up.is_empty() or (standing_up.size() == 1 and standing_up[0] == m):
			why = LAST_FIGHTER
		elif only.has(m):
			why = OPENS_A_WAY
		var row := {"who": m, "together": species[m.species][1], "why": why}
		if why == "" and int(row.together) > 1:
			common += 1
		out.append(row)
	for row: Dictionary in out:
		if row.why == "" and int(row.together) > 1 and int(row.together) > common:
			row.why = TOO_FEW
	return out


## True when the back room, last played on `day`, is closed on `today`: the same day, or the day
## before one written by a clock that ran ahead. A day further ahead than that closes nothing.
static func played(day: int, today: int) -> bool:
	return day == today or day == today + 1


## The creatures the dealer keeps of `save`'s.
static func kept(save: LillomonSave) -> Array:
	var out: Array = []
	var held: Variant = save.flags.get(KEPT, [])
	if held is Array:
		for d: Variant in held:
			if d is Dictionary and LillomonBestiary.SPECIES.has(str(d.get("species", ""))):
				out.append(LillomonMonster.from_dict(d))
	return out


## The dealer takes `group` out of `save`'s team and box and keeps it, with his `species` on the table.
static func put_up(save: LillomonSave, group: Array, species: String, temperament := "") -> void:
	for m: LillomonMonster in group:
		save.party.erase(m)
		save.box.erase(m)
	save.flags[KEPT] = group.map(func(m: LillomonMonster) -> Dictionary: return m.to_dict())
	save.flags[HIS] = species
	save.flags[TEMPER] = temperament


## Everything he keeps goes back to `save`'s team, or its box, and the matter is closed.
static func give_back(save: LillomonSave) -> void:
	for m: LillomonMonster in kept(save):
		save.keep(m)
	close(save)


## Nothing is kept and nothing is on the table any more.
static func close(save: LillomonSave) -> void:
	for flag: String in [KEPT, HIS, WON, TEMPER]:
		save.flags.erase(flag)


## Leaves `save` with a back room that can be gone on with: what he keeps is what can be read of
## it, and with a rare one on the table that no longer exists everything goes back. Returns true
## when it changed something.
static func mend(save: LillomonSave) -> bool:
	if not save.flags.has(KEPT) and not save.flags.has(HIS) and not save.flags.has(WON):
		return false
	var written: Variant = save.flags.get(KEPT, [])
	var held := kept(save)
	if held.is_empty():
		close(save)
		return true
	if not LillomonBestiary.SPECIES.has(str(save.flags.get(HIS, ""))) or never(str(save.flags.get(HIS, ""))):
		give_back(save)
		return true
	if not written is Array or written.size() != held.size():
		save.flags[KEPT] = held.map(func(m: LillomonMonster) -> Dictionary: return m.to_dict())
		return true
	return false


## The temperament of his creature of `species` offered on `day`: settled with the offer.
static func temper(species: String, day: int) -> String:
	var all: Array = LillomonElements.TEMPERAMENTS.keys()
	return all[(absi(day) + LillomonBestiary.SPECIES.keys().find(species)) % all.size()]


## His creature while he keeps some of `save`'s, at `level`: the one that fights for them, and the
## one that joins if it is taken.
static func his(save: LillomonSave, level: int) -> LillomonMonster:
	var m := LillomonMonster.new(str(save.flags.get(HIS, "")), level)
	if LillomonElements.TEMPERAMENTS.has(str(save.flags.get(TEMPER, ""))):
		m.temperament = str(save.flags[TEMPER])
	return m


## What an appearance in each list of a place counts for: its grass at any hour, its grass at
## night, its rare one, what its water gives to a rod and the rare one of that.
const WEIGHTS := {"wild": 1.0, "night": 0.5, "rare": 0.15, "fish": 0.3, "fish_rare": 0.05}
const RARE := "rare"
const UNCOMMON := "uncommon"
const COMMON := "common"
## How many creatures are put up together, by how common they are.
const TOGETHER := {RARE: 1, UNCOMMON: 1, COMMON: 3}
static var _commonness := {}
static var _never := {}
static var _ranked: Array = []


## first form -> how often its line comes up wild over all the maps: each appearance in a list of
## a place, weighted by WEIGHTS.
static func commonness() -> Dictionary:
	if not _commonness.is_empty():
		return _commonness
	for map: String in LillomonMaps.MAPS:
		var m: Dictionary = LillomonMaps.MAPS[map]
		var fish: Dictionary = m.get("fish", {})
		for list: Array in [["wild", m.wild], ["night", m.night], ["rare", [m.rare]], ["fish", fish.get("wild", [])], ["fish_rare", [fish.get("rare", "")]]]:
			for species: String in list[1]:
				if LillomonBestiary.SPECIES.has(species):
					var base := LillomonBestiary.base_of(species)
					_commonness[base] = float(_commonness.get(base, 0.0)) + float(WEIGHTS[list[0]])
	return _commonness


## How common the line of `species` is in the wild: of the lines that anybody may put up, the
## third that comes up least is RARE and the third that comes up most is COMMON.
static func rarity(species: String) -> String:
	var base := LillomonBestiary.base_of(species)
	if _ranked.is_empty():
		var often := commonness()
		_ranked = often.keys().filter(func(id: String) -> bool: return not never(id))
		_ranked.sort_custom(func(a: String, b: String) -> bool: return often[a] < often[b] or (often[a] == often[b] and a < b))
	var lines := _ranked
	var place := lines.find(base)
	if place < 0:
		return COMMON
	if place < lines.size() / 3:
		return RARE
	return COMMON if place >= lines.size() - lines.size() / 3 else UNCOMMON


## How many creatures like `m` are put up together.
static func together(m: LillomonMonster) -> int:
	return int(TOGETHER[rarity(m.species)])


## The first forms the dealer may put up in a game that knows the maps `known`: the rare ones that
## live in their grass, and, while it holds none, the LEAST that come up least of what does.
const LEAST := 3
static func stock(known: Array) -> Array:
	var around: Array = []
	for map: String in known:
		if not LillomonMaps.MAPS.has(map):
			continue
		for species: String in LillomonMaps.residents(map):
			var base := LillomonBestiary.base_of(species)
			if not never(base) and not around.has(base):
				around.append(base)
	var often := commonness()
	around.sort_custom(func(a: String, b: String) -> bool: return often[a] < often[b] or (often[a] == often[b] and a < b))
	var rare: Array = around.filter(func(base: String) -> bool: return rarity(base) == RARE)
	return rare if not rare.is_empty() else around.slice(0, LEAST)


## How badly `threat`'s elements hit a creature of `species`: above 0 when one of them is strong.
static func danger(threat: Array, species: String) -> int:
	var worst := -1
	for element: String in threat:
		worst = maxi(worst, LillomonElements.reads(LillomonElements.against(element, LillomonBestiary.elements(species))))
	return worst


## The figures of `species` added up: what makes two creatures of a level a match.
static func build(species: String) -> int:
	var d: Dictionary = LillomonBestiary.SPECIES[species]
	return int(d.hp) + int(d.attack) + int(d.defence) + int(d.speed)


## The form of `base`'s line the dealer brings against a creature of `species`: the one nearest to
## it in build, whatever level its line grows at. A grown form met early is hard to come by.
static func form(base: String, species: String) -> String:
	var like := build(species)
	var best := base
	for other: String in LillomonBestiary.line_of(base):
		if absi(build(other) - like) < absi(build(best) - like):
			best = other
	return best


## How a fight of `mine` against `his` on a rush stands before it starts: the hits he needs to
## fell it less the hits it needs to fell his, each with its hardest technique and rested. At 0 or
## under, he, who moves first, gets there before.
static func standing(mine: LillomonMonster, his: LillomonMonster) -> int:
	var a := LillomonMonster.from_dict(mine.to_dict())
	a.restore()
	var b := LillomonMonster.new(his.species, his.level)
	b.stages = LillomonBattle.rush_of(b)
	var mine_hit := LillomonBattle.best_choice(a, b)
	var his_hit := LillomonBattle.best_choice(b, a)
	if mine_hit == LillomonTechniques.REST or his_hit == LillomonTechniques.REST:
		return -99
	return ceili(float(a.max_hp()) / maxi(1, LillomonBattle.damage(b, a, his_hit, 0.92))) - ceili(float(b.max_hp()) / maxi(1, LillomonBattle.damage(a, b, mine_hit, 0.92)))


## The first form of what the dealer puts up on `day` against `mine`, out of `stock`: not of its
## line, in the form he brings not strong against it by its elements, and a fight that stands
## between HARDEST and EASIEST for `mine`, LONGER lower at the highest strength; of those, one of the CLOSEST that stand worst for it.
## "" with nothing to put up against it. It is settled by the day and the creature, before
## anything is played.
const CLOSEST := 3
const HARDEST := -1
const EASIEST := 1
## Fights between creatures at their highest strength take more hits, and the band moves by this.
const LONGER := 1
static func rival(stock_now: Array, mine: LillomonMonster, day: int) -> String:
	var stands := {}
	for base: String in stock_now:
		if base != LillomonBestiary.base_of(mine.species) and danger(LillomonBestiary.elements(form(base, mine.species)), mine.species) <= 0:
			var at := standing(mine, fighter(base, mine))
			var longer := LONGER if mine.rank() >= 2 else 0
			if at >= HARDEST - longer and at <= EASIEST - longer:
				stands[base] = at
	if stands.is_empty():
		return ""
	var fair: Array = stands.keys()
	fair.sort_custom(func(a: String, b: String) -> bool: return stands[a] < stands[b] or (stands[a] == stands[b] and a < b))
	return fair[absi(day) % mini(CLOSEST, fair.size())]


## How far outside the band a fight of `mine` against `his` stands: 0 inside it, under 0 when it is
## too hard for `mine` and over 0 when it is too easy.
static func outside(mine: LillomonMonster, his: LillomonMonster) -> int:
	var longer := LONGER if mine.rank() >= 2 else 0
	var at := standing(mine, his)
	if at < HARDEST - longer:
		return at - (HARDEST - longer)
	return maxi(0, at - (EASIEST - longer))


## Every creature of the team, then of the box, for the fight to have the kept ones back, with why
## it cannot fight it ("" when it can): [{who, together, why}]. Only a fight inside the band is
## taken; with nobody inside it, whoever stands nearest to it fights.
static func lend_rows(save: LillomonSave) -> Array:
	var out: Array = []
	var nearest := -1
	var far := {}
	for m: LillomonMonster in save.party + save.box:
		var by := outside(m, his(save, m.level))
		far[m] = by
		out.append({"who": m, "together": 1, "why": "" if by == 0 else (TOO_STRONG if by > 0 else TOO_WEAK)})
		if nearest < 0 or absi(by) < absi(far[out[nearest].who]):
			nearest = out.size() - 1
	if nearest >= 0 and not out.any(func(row: Dictionary) -> bool: return row.why == ""):
		out[nearest].why = ""
	return out


## The creature of `species` the dealer brings as it is, at the level of `mine`: a first form only
## he has, for a game that never had one.
static func first_fighter(species: String, mine: LillomonMonster, day := 0) -> LillomonMonster:
	var m := LillomonMonster.new(species, mine.level)
	m.temperament = temper(species, day)
	return m


## The creature that fights for the dealer against `mine` on `day`, and joins if it is beaten: the
## form of `base`'s line that matches it, at its level.
static func fighter(base: String, mine: LillomonMonster, day := 0) -> LillomonMonster:
	var m := LillomonMonster.new(form(base, mine.species), mine.level)
	m.temperament = temper(m.species, day)
	return m
