## The player's game, kept on the phone: who they are, their creatures, where they stand and
## what has happened.
class_name LillomonSave
extends RefCounted

## The format a game is written in. 6 added the time played and the champion's record; an older
## game is read with what it lacks at its defaults.
const VERSION := 8
## Maps whose tiles moved: [the version that first writes the new shape, how far its tiles moved, and, where
## parts of it moved another way, each as [its box on the old map, the map it is on now, how far it moved]];
## the first box that holds a tile says where it went.
const GROWN := {
	"meco": [7, Vector2i(0, 8)],
	"torrejon": [8, Vector2i(6, 7)],
	"guadalajara": [8, Vector2i(4, 0), [
		[Rect2i(1, 25, 7, 4), "guadalajara", Vector2i(1, -8)], [Rect2i(1, 0, 2, 32), "guadalajara", Vector2i.ZERO],
		[Rect2i(18, 22, 6, 7), "calle_mayor", Vector2i(6, -9)], [Rect2i(24, 22, 8, 6), "calle_mayor", Vector2i(2, 1)],
		[Rect2i(32, 22, 8, 6), "calle_mayor", Vector2i(-1, -4)], [Rect2i(24, 28, 16, 3), "calle_mayor", Vector2i(-3, -2)],
		[Rect2i(3, 26, 21, 5), "calle_mayor", Vector2i(1, 1)], [Rect2i(33, 15, 7, 7), "calle_mayor", Vector2i(0, -3)],
		[Rect2i(23, 11, 11, 6), "guadalajara", Vector2i(5, -9)], [Rect2i(34, 11, 6, 4), "guadalajara", Vector2i(7, 0)],
		[Rect2i(23, 17, 10, 5), "guadalajara", Vector2i(7, 2)], [Rect2i(3, 21, 15, 5), "guadalajara", Vector2i(4, 4)],
		[Rect2i(24, 0, 16, 11), "guadalajara", Vector2i(7, 0)], [Rect2i(3, 11, 20, 10), "guadalajara", Vector2i(4, 1)],
	]],
}
const KEY := "game"
const LAST := "game_slot"
## How many games are kept side by side.
const SLOTS := 3
const PARTY_MAX := 5
## Slots on one page of the box.
const BOX_PAGE := 20

## Which of the SLOTS this game is kept in; not part of what is saved.
var slot := 0
## What [method store] writes while a fight or a scene is under way, in place of the game as it
## stands; empty when there is none.
var held := {}
var hero := "chica"
## What the player is called on the Lillostela: one of NAMES, or "" for nobody in particular.
var called := ""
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
## How many wild creatures the player has caught.
var captures := 0
## True when the lines of a fight go by quickly.
var fast := true
## One of LillomonBattle.DIFFICULTY's, chosen when a game starts and fixed from then on.
var difficulty := LillomonBattle.NORMAL

## Coins: won from trainers, spent at the vet's.
var money := 0
## Seconds this game has been played.
var played := 0.0
## The first win over the champion at his house: {seconds (played by then), team [[species, level]]};
## empty until then, and never written again.
var champion_record := {}
## The stamps on the pass, in the order won.
var stamps: Array = []
## Where the player wakes after a lost fight: the last place somebody healed the team.
var rest_map := ""
var rest_at := Vector2i.ZERO

## The flag of having beaten Luisín at his house.
const CHAMPION_BEATEN := "beat_luisin"
## The names the player can be called by on the Lillostela: picked, never typed.
const NAMES := ["Abril", "Alba", "Elia", "Enzo", "Greta", "Iris", "Jana", "Joel", "Lara", "Leo", "Nico", "Nora",
	"Olmo", "Pau", "Teo", "Tina", "Unai", "Vera", "Yago", "Zoe"]
## Set from the cup being won until it is set on the shelf at home: the player carries it.
const CUP_CARRIED := "copa_carried"
## The flag of having won the Last Stage, and the stamp given for it: on the pass, apart from the
## leaders' stamps, which it is never counted with.
const LEAGUE_WON := "league_champion"
## The deals of the park: what each gives back of a stake, in hundredths; how many are made in all
## and how many lost running end them; and the flags that keep the deal that waits, the counts,
## and the three being held at Meco and got out.
const DEALS := {"sistema": 0, "libros": 115, "entradas": 50}
const DEALS_IN_ALL := 5
const DEALS_LOST_RUNNING := 3
const DEAL_KIND := "deal_kind"
const DEAL_STAKE := "deal_stake"
const DEAL_DAY := "deal_day"
const DEALS_MADE := "deals_made"
const DEALS_LOST := "deals_lost"
const DEAL_HELD := "deal_held"
const DEAL_FREED := "deal_freed"
## The day coins put aside in fights were last paid, and how many that day.
const COINS_DAY := "coins_day"
const COINS_GOT := "coins_got"
## The flag of a legendary that has joined, before its species.
const WAYFARER := "andariego_"
const OLD_ONES_BEATEN := "beat_antiguos"
## The time played when they were first beaten, in seconds.
const OLD_ONES_SECONDS := "antiguos_seconds"
## The Big Match: asked for, won, and before a zone, who of it plays.
const BIG_MATCH := "partido"
const BIG_MATCH_WON := "beat_partidazo"
const PARTNER := "partner_"
const PARTNERS := 8
## Before a species: how many treats its kind has eaten and left.
const FED := "fed_"
## Set once a game has been told of the techniques its creatures knew before it had seen them.
const TOLD_TECHNIQUES := "told_techniques"
## The stamp that opens the dummy's errand, and the flags of its two steps.
const DUMMY_STAMP := "hogaza"
const DUMMY_FOUND := "dummy_found"
const DUMMY_JOINED := "dummy_joined"
## The fossil of the museum: asked for, and joined once it is put together. Its pieces and its file are kept as
## "has_" flags until they are handed in.
const FOSSIL_ASKED := "fossil_asked"
const FOSSIL_JOINED := "fossil_joined"
const FOSSIL_PIECES := ["fosil_pata", "fosil_caparazon", "fosil_costilla"]
const FOSSIL_FILE := "expediente"
## The steps of that file at the archive: sent for a stamp, stamped, and handed over.
const FILE_SENT := "file_sent"
const FILE_STAMPED := "file_stamped"
const FILE_GIVEN := "file_given"
## Set when the Last Stage is won, until its ending has been told to the end.
const ENDING_OWED := "ending_owed"
## The creature left at a station's counter, with the day it was left: {creature, day}.
const LOST_CASE := "lost_case"
const CHAMPION_STAMP := "campeon"
## Wild creatures to catch before the rival comes back.
const CAPTURES_FOR_RIVAL := 3
## The flag that keeps the daily rematch.
const DAILY := "daily_rematch"
## Aunt Tere's pocket money with the first bag.
const POCKET_MONEY := 30


## True once the six the champion keeps at home after the Last Stage are beaten.
func beat_old_ones() -> bool:
	return bool(flags.get(OLD_ONES_BEATEN, false))


func beat_champion() -> bool:
	return bool(flags.get(CHAMPION_BEATEN, false))


## Keeps the record of the first win over the champion, with `team` ([[species, level]]) as it
## went into the fight. Returns false, and keeps nothing, when there is one already.
func note_champion_win(team: Array) -> bool:
	if not champion_record.is_empty():
		return false
	champion_record = {"seconds": int(played), "team": team.duplicate(true)}
	return true


## The party as a record keeps it: [[species, level]], in order.
func lineup() -> Array:
	return party.map(func(m: LillomonMonster) -> Array: return [m.species, m.level])


func won_league() -> bool:
	return bool(flags.get(LEAGUE_WON, false))


func started() -> bool:
	return not party.is_empty()


func lead() -> LillomonMonster:
	return party[0] if not party.is_empty() else null


## True when no creature of the party can fight.
func worn_out() -> bool:
	return party.all(func(m: LillomonMonster) -> bool: return m.fainted())


## Takes in a caught creature, and with it the trust its kind had gained from treats eaten for
## nothing. Returns true when it joined the party, false when it went to the box.
func keep(caught: LillomonMonster) -> bool:
	flags.erase(FED + caught.species)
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


## How many of the species that live in `map` the player has met, and how many there are.
func met_in(map_id: String) -> Array:
	var there := LillomonMaps.residents(map_id)
	return [there.filter(func(species: String) -> bool: return seen.has(species)).size(), there.size()]


## Writes every creature the player has in the bestiary as theirs.
func note_owned() -> void:
	for m in party + box:
		seen[m.species] = true
		caught[m.species] = true


## The strongest creature's level among the party, 1 with nobody.
func best_level() -> int:
	var best := 1
	for m in party:
		best = maxi(best, m.level)
	return best


## Pays `coins` put aside in a fight won on `day`, up to `most` a day. Returns what was paid.
func take_coins(coins: int, day: int, most: int) -> int:
	if day > int(flags.get(COINS_DAY, -1)):
		flags[COINS_DAY] = day
		flags[COINS_GOT] = 0
	var paid := clampi(coins, 0, most - int(flags.get(COINS_GOT, 0)))
	if paid > 0:
		flags[COINS_GOT] = int(flags.get(COINS_GOT, 0)) + paid
		money += paid
	return paid


## What a deal of `kind` gives back of `stake` coins.
static func deal_returns(kind: String, stake: int) -> int:
	var back: int = stake * int(DEALS[kind]) / 100
	return maxi(stake + 1, back) if int(DEALS[kind]) > 100 else back


## Puts `stake` coins into the deal `kind` on `day`: its result is told from the next day on.
func deal(kind: String, stake: int, day: int) -> void:
	money -= stake
	flags[DEAL_KIND] = kind
	flags[DEAL_STAKE] = stake
	flags[DEAL_DAY] = day
	flags[DEALS_MADE] = int(flags.get(DEALS_MADE, 0)) + 1
	flags[DEALS_LOST] = int(flags.get(DEALS_LOST, 0)) + 1 if deal_returns(kind, stake) < stake else 0


## True when a deal's result waits to be told on `day`.
func deal_due(day: int) -> bool:
	return str(flags.get(DEAL_KIND, "")) != "" and day > int(flags.get(DEAL_DAY, -1))


## Pays the result of the deal that waits. Returns what it paid.
func settle_deal() -> int:
	var paid := deal_returns(str(flags[DEAL_KIND]), int(flags.get(DEAL_STAKE, 0)))
	flags[DEAL_KIND] = ""
	money += paid
	return paid


## True when the deals are over: so many made, or so many lost running.
func deals_over() -> bool:
	return int(flags.get(DEALS_MADE, 0)) >= DEALS_IN_ALL or int(flags.get(DEALS_LOST, 0)) >= DEALS_LOST_RUNNING


## True while the three of the deals wait at Meco to be got out.
func dealers_held() -> bool:
	return bool(flags.get(DEAL_HELD, false)) and not flags.get(DEAL_FREED, false)


## How many have said yes to the Big Match.
func partners() -> int:
	return flags.keys().filter(func(flag: String) -> bool: return flag.begins_with(PARTNER)).size()


## The Big Match, for the goal's line: -1 when nobody has asked or it has been played, else how
## many partners there are.
func big_match() -> int:
	return partners() if flags.get(BIG_MATCH, false) and not flags.get(BIG_MATCH_WON, false) else -1


## The legendaries that have joined, in the order of LillomonMaps.legends().
func wayfarers() -> Array:
	return LillomonMaps.legends().filter(func(species: String) -> bool: return bool(flags.get(WAYFARER + species, false)))


## How many treats `species` has eaten from the player and left.
func fed(species: String) -> int:
	return int(flags.get(FED + species, 0))


## Notes that one of `species` ate a treat and left: the next of its kind trusts the player more.
func feed(species: String) -> void:
	flags[FED + species] = fed(species) + 1



## What the player is after now: [key of its line, how far along, out of how many].
## Where the dummy of the house in Meco stands: "" before the town's stamp, then "missing", "found" once it is seen
## behind the sofa, and "joined" when it has been taken back and has come along.
func dummy() -> String:
	if flags.get(DUMMY_JOINED, false):
		return "joined"
	if not stamps.has(DUMMY_STAMP):
		return ""
	return "found" if flags.get(DUMMY_FOUND, false) else "missing"


## Where the fossil of the museum stands: "" before it is asked for, then "asked", "ready" with every piece and the
## file carried, and "joined" when it has been put together and has come along.
func fossil() -> String:
	if flags.get(FOSSIL_JOINED, false):
		return "joined"
	if not flags.get(FOSSIL_ASKED, false):
		return ""
	return "ready" if fossil_pieces() == FOSSIL_PIECES.size() and flags.get("has_" + FOSSIL_FILE, false) else "asked"


## The pieces of the fossil that are still to be found while it is asked for, in the order of FOSSIL_PIECES.
func fossil_missing() -> Array:
	return [] if fossil() in ["", "joined"] else FOSSIL_PIECES.filter(func(piece: String) -> bool: return not flags.get("has_" + piece, false))


## How many pieces of the fossil are carried.
func fossil_pieces() -> int:
	return FOSSIL_PIECES.filter(func(piece: String) -> bool: return flags.get("has_" + piece, false)).size()


## Where the fossil's file stands at the archive: "" before the museum asks, then "wanted", "sent" for its stamp,
## "stamped", and "given" for good.
func file() -> String:
	if flags.get(FILE_GIVEN, false):
		return "given"
	if flags.get(FILE_STAMPED, false):
		return "stamped"
	if flags.get(FILE_SENT, false):
		return "sent"
	return "wanted" if flags.get(FOSSIL_ASKED, false) else ""


func goal() -> Array:
	if not flags.get("rival", false):
		return ["goal_tere", 0, 0]
	if stamps.has("barrio"):
		if won_league():
			if flags.get(LillomonAtlas.SEEN + "luisin", false):
				for town: String in ["villanueva", "alovera", "azuqueca", "carrizal", "puente_arabe", "guadalajara", "calle_mayor", "sanroque", "patio_leones", "campina", "hita"]:
					if not flags.get(LillomonAtlas.SEEN + town, false):
						return ["goal_" + town, 0, 0]
			if beat_old_ones() and dummy() in ["missing", "found"]:
				return ["goal_chupete", 0, 0]
			if beat_old_ones():
				return ["goal_done" if LillomonPachanga.pennant(self) else "goal_pachanga", 0, 0]
			return ["goal_casa_luisin", 0, 0]
		if flags.get("beat_sereno", false):
			return ["goal_etapa" if flags.get(LillomonAtlas.SEEN + "sol", false) else "goal_sol", 0, 0]
		return ["goal_noria" if flags.get(LillomonAtlas.SEEN + "lago", false) else "goal_feria", 0, 0]
	if stamps.has("carrizo"):
		return ["goal_barrio" if flags.get(LillomonAtlas.SEEN + "villa", false) else "goal_vallecas", 0, 0]
	if stamps.has("hogaza"):
		return ["goal_carrizo" if flags.get(LillomonAtlas.SEEN + "rivas", false) else "goal_rivas", 0, 0]
	if stamps.has("yeso"):
		return ["goal_hogaza" if flags.get(LillomonAtlas.SEEN + "meco", false) else "goal_meco", 0, 0]
	if stamps.has("claustro"):
		if not flags.get(LillomonAtlas.SEEN + "galerias", false):
			return ["goal_galerias", 0, 0]
		return ["goal_yeso" if flags.get(LillomonAtlas.SEEN + "lossantos", false) else "goal_santos", 0, 0]
	if stamps.has("cantil"):
		if flags.get(LillomonAtlas.SEEN + "alcala", false):
			return ["goal_claustro", 0, 0]
		return ["goal_alcala" if flags.get(LillomonAtlas.SEEN + "berrocales", false) else "goal_viveros", 0, 0]
	if stamps.has("maqueta"):
		return ["goal_cantil" if flags.get(LillomonAtlas.SEEN + "paracuellos", false) else "goal_paracuellos", 0, 0]
	if stamps.has("chatarra"):
		return ["goal_stamp3" if flags.get(LillomonAtlas.SEEN + "torrejon", false) else "goal_torrejon", 0, 0]
	if not stamps.is_empty():
		return ["goal_stamp2" if flags.get(LillomonAtlas.SEEN + "mejorada", false) else "goal_mejorada", 0, 0]
	if flags.get("rematch", false):
		return ["goal_stamp" if flags.get("sanfer", false) else "goal_sanfer", 0, 0]
	if captures < CAPTURES_FOR_RIVAL:
		return ["goal_catch", captures, CAPTURES_FOR_RIVAL]
	return ["goal_rival", 0, 0]


## True once the rival waits at the station for another fight.
func rival_waits() -> bool:
	return goal()[0] == "goal_rival"


## What is kept of the daily rematch: {won (the last day one was won), for and who (the day a trainer
## was picked, and which), since (see rematch_due)}.
func _daily() -> Dictionary:
	if not flags.get(DAILY) is Dictionary:
		flags[DAILY] = {}
	return flags[DAILY]


## True when a beaten trainer wants another fight on `day` (days since 1970): with a stamp held, one a
## day until it is won. A phone's clock put back gives none that day. One that had
## been far ahead when a rematch was won does not shut them out until then: they come back the day
## after the clock is seen behind that win.
func rematch_due(day: int) -> bool:
	if stamps.is_empty():
		return false
	var kept := _daily()
	var won := int(kept.get("won", -1))
	if day >= won:
		return day > won
	if day < int(kept.get("since", day + 1)):
		kept["since"] = day
	return day > int(kept["since"])


## Counts `day`'s rematch as won.
func win_rematch(day: int) -> void:
	var kept := _daily()
	if day > int(kept.get("won", -1)):
		kept["won"] = day
		kept.erase("since")
	else:
		kept["since"] = day


## The id of the trainer who asks on `day`, "" with none beaten: whoever comes after the last one who
## asked, by their ids, so nobody asks twice running while there is another. It stays the whole day.
func rematch_with(day: int) -> String:
	var kept := _daily()
	var ids: Array = LillomonMaps.trainers().keys()
	var beaten := ids.filter(func(id: String) -> bool: return flags.get("beat_" + id, false))
	if beaten.is_empty():
		return ""
	var last := str(kept.get("who", ""))
	if int(kept.get("for", -1)) == day and beaten.has(last):
		return last
	var after := beaten.filter(func(id: String) -> bool: return id > last)
	kept["for"] = day
	kept["who"] = after[0] if not after.is_empty() else beaten[0]
	return kept["who"]


## Fills `item` up to `most`. Returns how many were added.
func top_up(item: String, most: int) -> int:
	var added := maxi(0, most - int(bag.get(item, 0)))
	if added > 0:
		give({item: added})
	return added


func give(items: Dictionary) -> void:
	for item in items:
		bag[item] = int(bag.get(item, 0)) + int(items[item])


## Heals the team and the creatures kept in the box.
func heal() -> void:
	for m in party + box:
		m.restore()


## Pays up to `price` and returns what was paid: somebody without enough pays what they have.
func pay(price: int) -> int:
	var paid := mini(price, money)
	money -= paid
	return paid


## Buys one `item` at its shop price. Returns false, and takes nothing, without enough coins.
func buy(item: String) -> bool:
	var price: int = LillomonItems.PRICES[item]
	if money < price:
		return false
	money -= price
	give({item: 1})
	return true


## Heals the team and makes `map`, `at` the place to wake after a lost fight.
func rest(map_id: String, spot: Vector2i) -> void:
	heal()
	rest_map = map_id
	rest_at = spot


## Everybody down: the team is healed and the player stands where it last rested, or at home.
func wake() -> void:
	heal()
	wake_place()


## Stands the player where the team last rested, or at home.
func wake_place() -> void:
	if rest_map == "" or rest_map == LillomonMaps.HOME[0]:
		map = LillomonMaps.HOME[0]
		at = LillomonMaps.HOME[1]
	else:
		map = rest_map
		at = rest_at


## What the rival's first fight leaves, won or lost: the team healed, the first bag, some pocket
## money and the story under way.
func first_gift() -> void:
	heal()
	flags["rival"] = true
	give(LillomonItems.FIRST_BAG)
	money += POCKET_MONEY


## Puts right a game that was cut off half-way through a scene, which could go no further: a
## lillomon chosen and no first gift, a leader beaten and no stamp, a team with nobody standing.
## Returns false, and changes nothing, for any other game.
func mend() -> bool:
	var mended := LillomonBackRoom.mend(self)
	if started() and not flags.get("rival", false):
		first_gift()
		mended = true
	for place: String in LillomonMaps.MAPS:
		for n: Dictionary in LillomonMaps.MAPS[place].npcs:
			if n.has("stamp") and flags.get("beat_" + n.id, false) and not stamps.has(n.stamp):
				stamps.append(n.stamp)
				mended = true
			if n.has("key") and flags.get("beat_" + n.id, false) and not flags.get("has_" + str(n.key), false):
				flags["has_" + str(n.key)] = true
				mended = true
	if started() and worn_out():
		wake()
		mended = true
	return mended


## From now until [method release], what is stored is the game as it stands here, already mended:
## one closed half-way through goes on from there. A hold inside another keeps the first.
func hold() -> void:
	if held.is_empty():
		var here := from_dict(to_dict().duplicate(true))
		here.mend()
		held = here.to_dict()


func release() -> void:
	held = {}


func to_dict() -> Dictionary:
	var plain := func(m: LillomonMonster) -> Dictionary: return m.to_dict()
	return {"version": VERSION, "difficulty": difficulty, "money": money, "stamps": stamps, "rest": [rest_map, rest_at.x, rest_at.y], "hero": hero, "called": called, "captures": captures, "fast": fast, "party": party.map(plain), "box": box.map(plain), "bag": bag,
		"seen": seen.keys(), "caught": caught.keys(),
		"map": map, "x": at.x, "y": at.y, "flags": flags, "played": int(played), "champion_record": champion_record}


static func from_dict(d: Dictionary) -> LillomonSave:
	var s := LillomonSave.new()
	s.hero = str(d.get("hero", "chica"))
	s.called = str(d.get("called", "")) if NAMES.has(str(d.get("called", ""))) else ""
	for list in ["party", "box"]:
		for m in d.get(list, []):
			if m is Dictionary and LillomonBestiary.SPECIES.has(str(m.get("species", ""))):
				(s.party if list == "party" and s.party.size() < PARTY_MAX else s.box).append(LillomonMonster.from_dict(m))
	for list in ["seen", "caught"]:
		var known: Variant = d.get(list, [])
		if known is Array:
			for id in known:
				if LillomonBestiary.SPECIES.has(str(id)):
					s.get(list)[str(id)] = true
	for id in s.caught:
		s.seen[id] = true
	s.note_owned()
	var old_flags: Variant = d.get("flags", {})
	if int(d.get("version", 1)) < 2 and old_flags is Dictionary and old_flags.get("rival", false):
		s.give(LillomonItems.FIRST_BAG)
	var carried: Variant = d.get("bag", {})
	if carried is Dictionary:
		for item in carried:
			var now: String = LillomonItems.FORMER.get(str(item), str(item))
			if LillomonItems.ORDER.has(now) and int(carried[item]) > 0:
				s.bag[now] = int(s.bag.get(now, 0)) + int(carried[item])
	s.flags = old_flags if old_flags is Dictionary else {}
	s.captures = int(d.get("captures", maxi(0, s.party.size() + s.box.size() - 1)))
	s.fast = bool(d.get("fast", false))
	var asked := str(d.get("difficulty", LillomonBattle.NORMAL))
	s.difficulty = asked if LillomonBattle.DIFFICULTY.has(asked) else LillomonBattle.NORMAL
	s.money = maxi(0, int(d.get("money", 0)))
	s.played = maxf(0.0, float(d.get("played", 0)))
	var record: Variant = d.get("champion_record", {})
	if record is Dictionary and record.get("team") is Array:
		var team: Array = []
		for member: Variant in record.team:
			if member is Array and member.size() == 2 and LillomonBestiary.SPECIES.has(str(member[0])):
				team.append([str(member[0]), int(member[1])])
		if not team.is_empty():
			s.champion_record = {"seconds": maxi(0, int(record.get("seconds", 0))), "team": team}
	var won: Variant = d.get("stamps", [])
	if won is Array:
		for stamp in won:
			s.stamps.append(str(stamp))
	var rest: Variant = d.get("rest", [])
	if rest is Array and rest.size() == 3 and LillomonMaps.MAPS.has(str(rest[0])):
		var bed := _grown(d, str(rest[0]), Vector2i(int(rest[1]), int(rest[2])))
		var slept := s._good(str(bed[0]), bed[1], bed != [str(rest[0]), Vector2i(int(rest[1]), int(rest[2]))])
		if slept != -Vector2i.ONE:
			s.rest_map = str(bed[0])
			s.rest_at = slept
	var where := str(d.get("map", LillomonMaps.START_MAP))
	var spot := Vector2i(int(d.get("x", LillomonMaps.START.x)), int(d.get("y", LillomonMaps.START.y)))
	var moved := false
	if LillomonMaps.MAPS.has(where):
		var now := _grown(d, where, spot)
		moved = now != [where, spot]
		where = str(now[0])
		spot = now[1]
	var good := s._good(where, spot, moved) if LillomonMaps.MAPS.has(where) else -Vector2i.ONE
	if good != -Vector2i.ONE:
		s.map = where
		s.at = good
	elif d.has("map") and s.started():
		s.wake_place()
	return s


## `at` of `map` as the game `d` wrote it, as [the map, the tile] it is on now.
static func _grown(d: Dictionary, map: String, at: Vector2i) -> Array:
	if not GROWN.has(map) or int(d.get("version", 1)) >= int(GROWN[map][0]):
		return [map, at]
	var moved: Array = GROWN[map]
	if moved.size() > 2:
		for part: Array in moved[2]:
			if (part[0] as Rect2i).has_point(at):
				return [part[1], at + (part[2] as Vector2i)]
	return [map, at + (moved[1] as Vector2i)]


## `spot` when the player can stand there and it is no doorway, else the nearest tile of `where` that is good; (-1, -1) on
## water sailed without the boat, and where nothing is. `carried` is a tile a map that grew moved: a way out is not good then.
func _good(where: String, spot: Vector2i, carried := false) -> Vector2i:
	if LillomonMaps.stands(where, spot, flags) and LillomonMaps.tile(where, spot) != "D" and not LillomonMaps.shut_in(where, spot, flags) \
			and not (carried and not LillomonMaps.exit_at(where, spot).is_empty()):
		return spot
	if LillomonMaps.sailed(where) and LillomonMaps.tile(where, spot) == LillomonMaps.WATER and not flags.get("has_barca", false):
		return -Vector2i.ONE
	return LillomonMaps.nearest_free(where, spot, stamps, flags)


## Where the game in `slot` is kept: the first slot is where the only game used to be.
static func key(slot: int) -> String:
	return KEY if slot == 0 else "%s_%d" % [KEY, slot + 1]


## Writes the game, or the one on hold, whose time played goes on counting.
func store(path := LilloSettings.PATH) -> void:
	if not held.is_empty():
		held.played = int(played)
	LilloSettings.write(key(slot), to_dict() if held.is_empty() else held, path)


static func load_from(path := LilloSettings.PATH, from_slot := 0) -> LillomonSave:
	var d: Variant = LilloSettings.read(key(from_slot), {}, path)
	var s := from_dict(d if d is Dictionary else {})
	s.slot = from_slot
	return s


static func erase(path := LilloSettings.PATH, from_slot := 0) -> void:
	LilloSettings.erase([key(from_slot)], path)


## The slot played last, so the game opens on it.
static func last_slot(path := LilloSettings.PATH) -> int:
	return clampi(int(LilloSettings.read(LAST, 0, path)), 0, SLOTS - 1)


static func remember_slot(played: int, path := LilloSettings.PATH) -> void:
	LilloSettings.write(LAST, played, path)
