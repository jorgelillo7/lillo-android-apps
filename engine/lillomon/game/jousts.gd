class_name LillomonJousts
extends RefCounted
## The Frying Pan Jousts in the lists of Hita: the knights as an open list, the pair chosen for each bout, who rests,
## the ribbons kept and what a bout gives. Nothing here says how many knights there are: whoever shows them reads KNIGHTS.

## The species met only through the lists: wild nowhere, in no map's `legends`, with nobody who gives it.
const GIVES := ["ballenares"]
## The map of the lists: leaving it ends the sitting.
const MAP := "hita"
## The picture behind a bout.
const SCENE := "palenque"
## The flag of the lists opened to the player: from it on the knights stand on the sand.
const OPEN := "jousts_open"
## The start of a knight's id on the sand, followed by the id of the child, and the id of the judge.
const PERSON := "justa_"
const JUDGE := "juez_justas"
## The start of the flag a ribbon is kept under, followed by the knight's id.
const RIBBON := "ribbon_"
## The start of the flag that keeps the last day a knight was beaten, followed by the knight's id.
const DAY := "joust_day_"
## The flag of the day the lists were won: the last knight beaten.
const WON := "jousts_won"
## The flag of the whale's coming seen, once the lists are won.
const HUGGED := "jousts_hugged"
## Where the whale rises in the lists, and how many times its size it is shown.
const RISES := Vector2i(19, 28)
const GROWN := 3
## How many tiles above where it rises a wide screen looks, so that its whole shape is seen.
const WATCHED_ABOVE := 2
## The flag of the whale joined, the map and the tile where its wake rests until then, the picture of
## the wake, how near the player stands to be beside it, and the seconds of standing still that bring it.
const JOINED := "whale_joined"
const WAKE_MAP := "campina"
const WAKE_AT := Vector2i(14, 12)
const WAKE_PICTURE := "estela_reposo"
const WAKE_NEAR := 1
const WAKE_WAIT := 3.0
## The creature found once the ribbon of knight LOST_OF is held, and never before: the flag of that knight's word
## heard, the flag of it joined, the map and the tile where its mark shows between the two, the mark's
## picture, how near the player stands to be beside it, the seconds of standing still that bring it and
## the level it joins at.
const LOST := "dudu"
const LOST_OF := "arturo"
const LOST_TOLD := "dudu_told"
const LOST_JOINED := "dudu_joined"
const LOST_MAP := "campina"
const LOST_AT := Vector2i(15, 19)
const LOST_PICTURE := "nudos_trapo"
const LOST_NEAR := 1
const LOST_WAIT := 2.0
const LOST_LEVEL := 30
## The flag of the book's last page read in its house.
const READ := "read_libro_hita"
## How many creatures a team needs to enter.
const TEAM := 4
## How many ride in a bout, and in the last knight's.
const PAIR := 2
const LAST := 3
## How far under the player's best a knight's strongest comes, when that is over what is written.
const UNDER := 1
## The coins a knight pays the first time they are beaten, with the ribbon. A bout fought again pays none.
const PRIZE := 20
## The creatures a daily rematch brings at most: every knight fought again in a day teaches, between them all,
## what that many creatures would.
const REMATCH_FOES := 6

## One row a knight: who (the id of the child at home), the two inks of the pennant and the ribbon, the device in
## dots (SIDE x SIDE: "#" the first ink, "o" the second, "." the cloth), and the team as written, the mount last:
## [species, level, plan]. `last` closes the lists, with LAST against as many, once every other ribbon is held.
const SIDE := 11
const KNIGHTS := [
	{"id": "gabriel", "inks": ["3f6fc4", "f4f1e6"], "device": [
		"...........", ".....#.....", ".....#.....", ".....#.....", ".....#.....", ".....#.....", ".....#.....", ".....#.....", ".....#.....", ".....o.....", "..........."],
		"team": [["palosaurio", 49, ["corral", "enredo", "guardia"]], ["acequion", 51, ["riada", "chorro", "guardia"]]]},
	{"id": "bruno", "inks": ["e8842c", "8d8f98"], "device": [
		"...........", "..##...##..", ".####.####.", ".#########.", ".#########.", "..#######..", "...#####...", "....###....", ".....#.....", "...........", "..........."],
		"team": [["graveron", 50, ["pedrada", "chorro", "guardia"]], ["algodogo", 52, ["lameton", "contraluz", "mordisco"]]]},
	{"id": "emma", "inks": ["2a2630", "e2b23a"], "device": [
		"...........", "...o...o...", "..o.....o..", ".o.......o.", ".o.......o.", ".o.......o.", ".o.......o.", "..o.....o..", "...oo.oo...", ".....o.....", "..........."],
		"team": [["bafleton", 49, ["descarga", "susto", "brio"]], ["piruetina", 51, ["peonza", "calambre", "despeine"]]]},
	{"id": "adela", "inks": ["3c9a5a", "e2b23a"], "device": [
		"...........", "...o...o...", "...o...o...", "...o...o...", "...ooooo...", "..ooooooo..", "..o#ooo#o..", "..ooooooo..", "...ooooo...", "...........", "..........."],
		"team": [["pattyreina", 51, ["lluviatreboles", "contraluz", "amago"]], ["trashumon", 53, ["trashumancia", "soplido", "guardia"]]]},
	{"id": "amaya", "inks": ["e58fb0", "3c9a5a"], "device": [
		"...........", "...........", ".####.####.", ".#oo#.#oo#.", ".#oo#.#oo#.", ".#oo#.#oo#.", ".#oo###oo#.", ".#########.", "...........", "...........", "..........."],
		"team": [["navileon", 49, ["destello", "mordisco", "guardia"]], ["tejagato", 51, ["gatuperio", "acecho", "zancadilla"]]]},
	{"id": "ruben", "inks": ["d2402f", "3f6fc4"], "device": [
		"...........", "....####...", "....####...", "...........", "..####.....", "..####.....", "...........", "..oooo.....", "..oooo.....", "...........", "..........."],
		"team": [["caniculon", 49, ["fogonazo", "rafaga", "amago"]], ["mangaviento", 51, ["cernida", "pedrada", "fichar"]]]},
	{"id": "arturo", "last": true, "inks": ["d2402f", "26305c"], "device": [
		".....#.....", "....##.o...", "...###.oo..", "..####.ooo.", ".#####.oooo", ".....#.....", "###########", ".#########.", "..#######..", "...........", "..........."],
		"team": [["dudurrey", 52, ["capaestelar", "embestida", "clarear"]], ["alpargaton", 54, ["alpargatazo", "enredo", "zancadilla"]], ["carlancon", 56, ["carlancazo", "susto", "guardia"]]]},
]


## The knight called `id`, {} when there is none.
static func knight(id: String) -> Dictionary:
	for one: Dictionary in KNIGHTS:
		if one.id == id:
			return one
	return {}


## True once `save` holds the ribbon of `id`.
static func tied(save: LillomonSave, id: String) -> bool:
	return bool(save.flags.get(RIBBON + id, false))


## The ids of the ribbons `save` holds, in the list's order.
static func ribbons(save: LillomonSave) -> Array:
	var held: Array = []
	for k: Dictionary in KNIGHTS:
		if tied(save, k.id):
			held.append(k.id)
	return held


## True once `save` holds every ribbon of the list as it stands.
static func whole(save: LillomonSave) -> bool:
	return ribbons(save).size() == KNIGHTS.size()


## What keeps `save` out of the lists: "" when it may enter, else "lillostela", "book" or "team".
static func missing(save: LillomonSave) -> String:
	if not save.won_league():
		return "lillostela"
	if not save.flags.get(READ, false):
		return "book"
	return "team" if save.party.size() < TEAM else ""


## How many ride against `k`, on each side.
static func riders(k: Dictionary) -> int:
	return LAST if k.get("last", false) else PAIR


## True when `k` may be challenged: whoever closes waits for every other ribbon.
static func offered(save: LillomonSave, k: Dictionary) -> bool:
	if not k.get("last", false):
		return true
	for other: Dictionary in KNIGHTS:
		if not other.get("last", false) and not tied(save, other.id):
			return false
	return true


## True when `k` has a bout for `save` on `day`: always until beaten, then once on each later day.
static func due(save: LillomonSave, k: Dictionary, day: int) -> bool:
	return not tied(save, k.id) or int(save.flags.get(DAY + str(k.id), -1)) < day


## Notes `k` as beaten on `day`: the ribbon is tied for good, the lists are won with the one who closes them,
## and the bout is spent until the next day. Returns the coins it pays.
static func win(save: LillomonSave, k: Dictionary, day: int) -> int:
	var coins := prize(save, k)
	save.flags[RIBBON + str(k.id)] = true
	save.flags[DAY + str(k.id)] = day
	if k.get("last", false):
		save.flags[WON] = true
	return coins


## The coins `k` pays `save` when beaten: PRIZE with the ribbon, nothing once it is held.
static func prize(save: LillomonSave, k: Dictionary) -> int:
	return 0 if tied(save, k.id) else PRIZE


## The share of a fight's experience that the creatures of `k` give `save` (LillomonMonster.pays): the whole
## of it until the ribbon is held, then what leaves a day of every knight worth one daily rematch.
static func teaches(save: LillomonSave, k: Dictionary) -> float:
	if not tied(save, k.id):
		return 1.0
	var brought := 0
	for one: Dictionary in KNIGHTS:
		brought += (one.team as Array).size()
	return minf(1.0, float(REMATCH_FOES) / brought)


## Those of `party` who must sit a bout of `size` out: whoever rode last, unless too few would be left to ride.
static func resting(party: Array, size: int) -> Array:
	var rode := party.filter(func(m: LillomonMonster) -> bool: return m.rode)
	return rode if party.size() - rode.size() >= size else []


## Marks `pair` as the ones who rode last, and nobody else of the team or the box of `save`.
static func ride(save: LillomonSave, pair: Array) -> void:
	for m: LillomonMonster in save.party + save.box:
		m.rode = pair.has(m)


## The sitting is over: nobody of the team or the box of `save` is left marked.
static func rise(save: LillomonSave) -> void:
	ride(save, [])


## The team `k` brings against a player whose strongest is at `best`, the mount last: [species, level, plan],
## as written or higher, its strongest UNDER below `best`.
static func team(k: Dictionary, best: int) -> Array:
	var written: Array = k.team
	var moved: Array = LillomonMaps.rematch_team(written, best, UNDER)
	var out: Array = []
	for i in moved.size():
		out.append([moved[i][0], moved[i][1], written[i][2]])
	return out


## True while the whale's wake rests by the bridge: from the ending of the Jousts seen until the whale has joined.
static func waits(flags: Dictionary) -> bool:
	return flags.get(HUGGED, false) and not flags.get(JOINED, false)


## True when `at` on `map` is beside the wake or on it.
static func by_the_wake(map: String, at: Vector2i) -> bool:
	return map == WAKE_MAP and maxi(absi(at.x - WAKE_AT.x), absi(at.y - WAKE_AT.y)) <= WAKE_NEAR


## True while the lost one's mark shows: its knight's ribbon held and his word heard, until it has joined.
static func sought(flags: Dictionary) -> bool:
	return flags.get(RIBBON + LOST_OF, false) and flags.get(LOST_TOLD, false) and not flags.get(LOST_JOINED, false)


## True when `at` on `map` is beside the lost one's mark.
static func by_the_lost(map: String, at: Vector2i) -> bool:
	return map == LOST_MAP and maxi(absi(at.x - LOST_AT.x), absi(at.y - LOST_AT.y)) <= LOST_NEAR
