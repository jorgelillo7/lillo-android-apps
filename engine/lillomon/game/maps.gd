## The places of Coslada, as rows of tiles. One character is one tile:
##   . grass   , tall grass (wild creatures)   T tree   = pavement   - road   ~ dirt path
##   x plaza   w water   r reeds   f fence   R roof   B wall   W window   D door   h hay
##   c crops   s sign   b bench   l lamp   t track   p platform   o flowers   F fountain
class_name LillomonMaps
extends RefCounted

const WALKABLE := ".,=-~xpo"
const START_MAP := "granja"
const START := Vector2i(11, 12)
## One step in tall grass in this many meets a wild creature.
const ENCOUNTER_ONE_IN := 7

## One meeting in this many is with the map's rare creature.
const RARE_ONE_IN := 20
## Steps in tall grass after a fight on which nothing comes out.
const CALM_STEPS := 3
## The hours, from the first to before the second, when creatures of the night come out.
const NIGHT := [20, 6]

## id -> {rows, exits [{at, to, land}], npcs [{id, at, actor, facing}], signs [{at, text}],
##        wild [species], night [species that only come out at night], rare (species, "" for none),
##        levels [min, max]}
const MAPS := {
	"granja": {
		"rows": [
			"TTTTTTTTTTTTTTTTTTTT",
			"T..cccccc..RRRRR...T",
			"T..cccccc..RRRRR...T",
			"T..cccccc..BWDWB.h.T",
			"T..........~~~...h.T",
			"T.ffffff...~.......T",
			"T.f....f...~..oo...T",
			"T.f....f~~~~..oo...T",
			"T.ffff.f...~.......T",
			"T..........~...,,,.T",
			"T.h.h......~..,,,,.T",
			"T..........~...,,,.T",
			"T....o.....~.......T",
			"TTTTTTTTTT~~TTTTTTTT",
		],
		"exits": [{"at": [10, 13], "to": "humedal", "land": [10, 1]}, {"at": [11, 13], "to": "humedal", "land": [11, 1]}],
		"npcs": [
			{"id": "charo", "at": [14, 4], "actor": "charo", "facing": "down"},
			{"id": "pastor", "at": [5, 10], "actor": "vecino", "facing": "right"},
		],
		"signs": [],
		"wild": ["liebarro", "chispin", "lagarroca"], "night": [], "rare": "chivasco", "levels": [3, 5],
	},
	"humedal": {
		"rows": [
			"TTTTTTTTTT~~TTTTTTTTTT",
			"T.........~~....,,,,,T",
			"T..,,,....~~....,,,,,T",
			"T..,,,....~~.....,,,.T",
			"T.........~~.........T",
			"T...rrrrrr~~..b......T",
			"T..rwwwwwwr~.........T",
			"T..rwwwwwwwr~~~~~~~~~~",
			"T..rwwwwwwwr~~~~~~~~~~",
			"T..rwwwwwwr.~........T",
			"T...rrrrrr..~..o.o...T",
			"T...........~........T",
			"T.,,,,......~...s....T",
			"T.,,,,,.....~..,,,,..T",
			"T.,,,,,..b..~..,,,,..T",
			"T..,,,......~........T",
			"T....................T",
			"TTTTTTTTTTTTTTTTTTTTTT",
		],
		"exits": [
			{"at": [10, 0], "to": "granja", "land": [10, 12]}, {"at": [11, 0], "to": "granja", "land": [11, 12]},
			{"at": [21, 7], "to": "valleaguado", "land": [1, 8]}, {"at": [21, 8], "to": "valleaguado", "land": [1, 9]},
		],
		"npcs": [
			{"id": "abuelo", "at": [15, 5], "actor": "abuelo", "facing": "left"},
			{"id": "pajarera", "at": [13, 4], "actor": "nina", "facing": "down"},
			{"id": "corredor", "at": [8, 16], "actor": "vecino", "facing": "up"},
		],
		"signs": [{"at": [16, 12], "text": "sign_humedal"}],
		"wild": ["lucerna", "latacol", "liebarro"], "night": ["nocturcio"], "rare": "cangrillo", "levels": [5, 7],
	},
	"valleaguado": {
		"rows": [
			"TTTTTTTTTTTTTTTTTTTTTTTT",
			"T.RRRR.RRRR..RRRRRR.o..T",
			"T.RRRR.RRRR..RRRRRR.o..T",
			"T.BDWB.BWDB..BWDWWB....T",
			"T======================T",
			"T======================T",
			"------------------------",
			"------------------------",
			"=======================T",
			"=======================T",
			"T.l..xxxxxxxxxx..l..==.T",
			"T....xxxxxxxxxx.....==.T",
			"T.b..xxxxFxxxxx..b..==.T",
			"T....xxxxxxxxxx.....==.T",
			"T.l..xxxxxxxxxx..l..==.T",
			"T...................==.T",
			"T.TT..TT..TT..TT....==.T",
			"TTTTTTTTTTTTTTTTTTTT==TT",
		],
		"exits": [
			{"at": [0, 8], "to": "humedal", "land": [20, 7]}, {"at": [0, 9], "to": "humedal", "land": [20, 8]},
			{"at": [20, 17], "to": "estacion", "land": [10, 1]}, {"at": [21, 17], "to": "estacion", "land": [11, 1]},
		],
		"npcs": [
			{"id": "madre", "at": [3, 4], "actor": "madre", "facing": "down"},
			{"id": "nina", "at": [9, 13], "actor": "nina", "facing": "up"},
			{"id": "vecino", "at": [18, 11], "actor": "vecino", "facing": "left"},
			{"id": "jubilado", "at": [3, 11], "actor": "abuelo", "facing": "right"},
			{"id": "vecina", "at": [22, 12], "actor": "madre", "facing": "left"},
		],
		"signs": [],
		"wild": [], "night": [], "rare": "", "levels": [0, 0],
	},
	"estacion": {
		"rows": [
			"TTTTTTTTTT==TTTTTTTTTT",
			"T.........==.........T",
			"T.l.......==.......l.T",
			"T.xxxxxxxxxxxxxxxxxx.T",
			"T.xRRRRRRRxxRRRRRRRx.T",
			"T.xRRRRRRRxxRRRRRRRx.T",
			"T.xBWWDWWBxxBWWsWWBx.T",
			"T.xxxxxxxxxxxxxxxxxx.T",
			"TppppppppppppppppppppT",
			"tttttttttttttttttttttt",
			"tttttttttttttttttttttt",
			"TffffffffffffffffffffT",
			"TTTTTTTTTTTTTTTTTTTTTT",
			"TTTTTTTTTTTTTTTTTTTTTT",
		],
		"exits": [{"at": [10, 0], "to": "valleaguado", "land": [20, 16]}, {"at": [11, 0], "to": "valleaguado", "land": [21, 16]}],
		"npcs": [
			{"id": "revisor", "at": [5, 8], "actor": "revisor", "facing": "down"},
			{"id": "viajera", "at": [15, 2], "actor": "nina", "facing": "down"},
				{"id": "peregrino", "at": [4, 2], "actor": "abuelo", "facing": "right"},
		],
		"signs": [{"at": [15, 6], "text": "sign_estacion"}],
		"wild": [], "night": [], "rare": "", "levels": [0, 0],
	},
}


static func rows(map: String) -> Array:
	return MAPS[map].rows


static func size(map: String) -> Vector2i:
	return Vector2i(str(MAPS[map].rows[0]).length(), MAPS[map].rows.size())


## The tile at `at`, "T" outside the map.
static func tile(map: String, at: Vector2i) -> String:
	var s := size(map)
	if at.x < 0 or at.y < 0 or at.x >= s.x or at.y >= s.y:
		return "T"
	return str(MAPS[map].rows[at.y])[at.x]


## True when a walker can stand on `at`: walkable ground with nobody on it.
static func walkable(map: String, at: Vector2i) -> bool:
	if not WALKABLE.contains(tile(map, at)):
		return false
	return npc_at(map, at).is_empty()


static func npc_at(map: String, at: Vector2i) -> Dictionary:
	for n in MAPS[map].npcs:
		if Vector2i(n.at[0], n.at[1]) == at:
			return n
	return {}


static func sign_at(map: String, at: Vector2i) -> String:
	for s in MAPS[map].signs:
		if Vector2i(s.at[0], s.at[1]) == at:
			return s.text
	return ""


## The exit under `at`: {to, land} or {}.
static func exit_at(map: String, at: Vector2i) -> Dictionary:
	for e in MAPS[map].exits:
		if Vector2i(e.at[0], e.at[1]) == at:
			return e
	return {}


static func is_night(hour: int) -> bool:
	return hour >= NIGHT[0] or hour < NIGHT[1]


## The species that come out of `map`'s tall grass at `hour`, the rare one aside.
static func pool(map: String, hour: int) -> Array:
	var m: Dictionary = MAPS[map]
	return m.wild + (m.night if is_night(hour) else [])


## Every species that lives wild in some map.
static func locals() -> Array:
	var out: Array = []
	for id in MAPS:
		for species in MAPS[id].wild + MAPS[id].night + ([MAPS[id].rare] if MAPS[id].rare != "" else []):
			if not out.has(species):
				out.append(species)
	return out


## A wild creature for a step on tall grass at `roll`, `pick` and `luck` (each 0 to 1): {} for
## none. It never stands above `best` - 1, the level under the player's strongest creature.
static func encounter(map: String, at: Vector2i, roll: float, pick: float, hour := 12, best := 99, luck := 1.0) -> Dictionary:
	var m: Dictionary = MAPS[map]
	var around := pool(map, hour)
	if tile(map, at) != "," or around.is_empty() or roll >= 1.0 / ENCOUNTER_ONE_IN:
		return {}
	var which: String = around[mini(int(pick * around.size()), around.size() - 1)]
	if m.rare != "" and luck < 1.0 / RARE_ONE_IN:
		which = m.rare
	var span: int = m.levels[1] - m.levels[0] + 1
	var level: int = m.levels[0] + int(pick * 97.0) % span
	return {"species": which, "level": clampi(level, 2, maxi(2, best - 1))}
