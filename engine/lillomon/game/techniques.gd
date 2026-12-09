## Technique families. Each has three ranks (plain, +, ++) unlocked by level; a rank costs more
## aliento, hits harder and is likelier to leave its mark, and the player chooses which to use.
class_name LillomonTechniques
extends RefCounted

const RANK_LEVELS := [1, 12, 26]
const REST := "rest"
## What a turn of rest gives back, as a share of the full aliento.
const REST_SHARE := 0.5
const ACCURACY := 100
## The most techniques a creature uses: the last ones it learnt.
const KNOWN := 4

## What a state does: `turns` it lasts, `tick` the share of full health lost at the end of each
## turn, `slow` the share of speed kept, `skip` the chance in 100 of losing the turn. A state
## that always takes the turn ends when it has taken one.
const STATES := {
	"quemado": {"turns": 3, "tick": 0.1, "slow": 1.0, "skip": 0},
	"empapado": {"turns": 3, "tick": 0.0, "slow": 0.5, "skip": 0},
	"enredado": {"turns": 3, "tick": 0.0, "slow": 1.0, "skip": 30},
	"aturdido": {"turns": 1, "tick": 0.0, "slow": 1.0, "skip": 100},
}
## Turns a creature cannot be stunned again after a stun has taken its turn.
const STUN_REST := 2
## Aliento every creature gets back at the end of a turn.
const BREATH := 2
## The share of a hit a resting creature takes.
const REST_COVER := 0.7

## id -> {es, en, element, power [per rank; 0 does no damage], cost [per rank], accuracy (optional),
##        state + chance [per rank] (optional: leaves the target in that state),
##        stat + by + on ("self"/"foe") + chance [per rank] (optional: moves a stat a stage)}
const FAMILIES := {
	"embestida": {"es": "Embestida", "en": "Charge", "element": "neutral", "power": [40, 60, 85], "cost": [2, 4, 7]},
	"picotazo": {"es": "Picotazo", "en": "Peck", "element": "neutral", "power": [45, 65, 90], "cost": [2, 4, 7]},
	"pinza": {"es": "Pinza", "en": "Pinch", "element": "neutral", "power": [45, 65, 90], "cost": [2, 4, 7]},
	"mordisco": {"es": "Mordisco", "en": "Bite", "element": "neutral", "power": [45, 65, 90], "cost": [2, 4, 7]},
	"guardia": {"es": "Guardia", "en": "Guard", "element": "neutral", "power": [0, 0, 0], "cost": [2, 2, 2],
		"stat": "defence", "by": 1, "on": "self", "chance": [100, 100, 100]},
	"brio": {"es": "Brío", "en": "Vim", "element": "neutral", "power": [0, 0, 0], "cost": [2, 2, 2],
		"stat": "attack", "by": 1, "on": "self", "chance": [100, 100, 100]},
	"amago": {"es": "Amago", "en": "Feint", "element": "neutral", "power": [0, 0, 0], "cost": [2, 2, 2],
		"stat": "attack", "by": -1, "on": "foe", "chance": [100, 100, 100]},
	"zancadilla": {"es": "Zancadilla", "en": "Trip", "element": "neutral", "power": [0, 0, 0], "cost": [2, 2, 2],
		"stat": "speed", "by": -1, "on": "foe", "chance": [100, 100, 100]},
	"ascua": {"es": "Ascua", "en": "Ember", "element": "brasa", "power": [50, 75, 105], "cost": [3, 6, 10],
		"state": "quemado", "chance": [10, 25, 40]},
	"chorro": {"es": "Chorro", "en": "Spout", "element": "rio", "power": [50, 75, 105], "cost": [3, 6, 10],
		"state": "empapado", "chance": [10, 25, 40]},
	"pincho": {"es": "Pincho", "en": "Prickle", "element": "monte", "power": [50, 75, 105], "cost": [3, 6, 10],
		"state": "enredado", "chance": [10, 25, 40]},
	"rafaga": {"es": "Ráfaga", "en": "Gust", "element": "cierzo", "power": [50, 75, 105], "cost": [3, 6, 10],
		"stat": "defence", "by": -1, "on": "foe", "chance": [15, 30, 50]},
	"pedrada": {"es": "Pedrada", "en": "Rock Throw", "element": "piedra", "power": [60, 85, 115], "cost": [4, 7, 11], "accuracy": 85},
	"calambre": {"es": "Calambre", "en": "Jolt", "element": "chispa", "power": [45, 70, 95], "cost": [3, 6, 10],
		"state": "aturdido", "chance": [15, 25, 40]},
	"chatarrazo": {"es": "Chatarrazo", "en": "Scrap Bash", "element": "hierro", "power": [55, 80, 110], "cost": [4, 7, 11], "accuracy": 90},
	"lodazo": {"es": "Lodazo", "en": "Mud Slap", "element": "barro", "power": [45, 70, 95], "cost": [3, 6, 10],
		"stat": "speed", "by": -1, "on": "foe", "chance": [30, 45, 60]},
	"destello": {"es": "Destello", "en": "Glint", "element": "luz", "power": [45, 70, 95], "cost": [3, 6, 10],
		"stat": "attack", "by": -1, "on": "foe", "chance": [20, 30, 45]},
	"susto": {"es": "Susto", "en": "Fright", "element": "sombra", "power": [50, 75, 105], "cost": [3, 6, 10], "accuracy": 90},
}


## The highest rank (0 to 2) a creature of `level` has unlocked.
static func rank(level: int) -> int:
	var r := 0
	for i in RANK_LEVELS.size():
		if level >= RANK_LEVELS[i]:
			r = i
	return r


## True for a technique that does damage: only those have ranks worth choosing.
static func hits(id: String) -> bool:
	return FAMILIES[id].power[0] > 0


static func power(id: String, at_rank: int) -> int:
	return FAMILIES[id].power[at_rank]


static func cost(id: String, at_rank: int) -> int:
	return FAMILIES[id].cost[at_rank]


static func element(id: String) -> String:
	return FAMILIES[id].element


static func accuracy(id: String) -> int:
	return FAMILIES[id].get("accuracy", ACCURACY)


## The chance in 100 that `id` leaves its state or moves its stat at `at_rank`; 0 when it does neither.
static func chance(id: String, at_rank: int) -> int:
	var c: Array = FAMILIES[id].get("chance", [])
	return c[at_rank] if not c.is_empty() else 0


## "Ascua", "Ascua+" or "Ascua++".
static func label(id: String, at_rank: int, language: String) -> String:
	return str(FAMILIES[id][language]) + "+".repeat(at_rank if hits(id) else 0)
