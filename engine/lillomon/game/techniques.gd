## Technique families. Each has three ranks (plain, +, ++) unlocked by level; a rank costs more
## aliento, hits harder and is likelier to leave its mark, and the player chooses which to use.
class_name LillomonTechniques
extends RefCounted

const RANK_LEVELS := [1, 8, 26]
const REST := "rest"
## What a turn of rest gives back, as a share of the full aliento.
const REST_SHARE := 0.5
const ACCURACY := 100
## The most techniques a creature uses: the last ones it learnt.
const KNOWN := 3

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
const REST_COVER := 0.5
## What the hit after a rest adds.
const REST_BOOST := 1.5

## id -> {es, en, element, power [per rank; 0 does no damage], cost [per rank], accuracy (optional),
##        state + chance [per rank] (optional: leaves the target in that state),
##        stat + by + on ("self"/"foe") + chance [per rank] (optional: moves a stat a stage),
##        and optional jobs: first (acts before speed is looked at), recoil (share of the damage the user
##        takes), sip (share of the damage the user heals), breath [per rank] (aliento back to the user),
##        drain [per rank] (aliento the target loses), pounce (times the damage on a target with a
##        state), pierce (ignores the target's raised defence and its rest), cleanse (ends the user's state)}
const FAMILIES := {
	"embestida": {"es": "Arreón", "en": "Barge", "element": "neutral", "power": [40, 60, 85], "cost": [2, 4, 7]},
	"picotazo": {"es": "Picotón", "en": "Beak Rap", "element": "neutral", "power": [45, 65, 90], "cost": [2, 4, 7]},
	"pinza": {"es": "Pinza", "en": "Pinch", "element": "neutral", "power": [45, 65, 90], "cost": [2, 4, 7]},
	"mordisco": {"es": "Dentellada", "en": "Chomp", "element": "neutral", "power": [45, 65, 90], "cost": [2, 4, 7]},
	"guardia": {"es": "Guardia", "en": "Guard", "element": "neutral", "power": [0, 0, 0], "cost": [2, 2, 2],
		"stat": "defence", "by": 1, "on": "self", "chance": [100, 100, 100]},
	"brio": {"es": "Brío", "en": "Vim", "element": "neutral", "power": [0, 0, 0], "cost": [2, 2, 2],
		"stat": "attack", "by": 2, "on": "self", "chance": [100, 100, 100]},
	"amago": {"es": "Farol", "en": "Bluff", "element": "neutral", "power": [0, 0, 0], "cost": [2, 2, 2],
		"stat": "attack", "by": -2, "on": "foe", "chance": [100, 100, 100]},
	"zancadilla": {"es": "Zancadilla", "en": "Trip", "element": "neutral", "power": [0, 0, 0], "cost": [2, 2, 2],
		"stat": "speed", "by": -1, "on": "foe", "chance": [100, 100, 100], "drain": [3, 3, 3]},
	"ascua": {"es": "Brasa", "en": "Cinder", "element": "fuego", "power": [50, 75, 105], "cost": [3, 6, 10],
		"state": "quemado", "chance": [10, 25, 40]},
	"chorro": {"es": "Manguerazo", "en": "Hosing", "element": "agua", "power": [50, 75, 105], "cost": [3, 6, 10],
		"state": "empapado", "chance": [10, 25, 40]},
	"pincho": {"es": "Pincho", "en": "Prickle", "element": "planta", "power": [50, 75, 105], "cost": [3, 6, 10],
		"state": "enredado", "chance": [10, 25, 40]},
	"rafaga": {"es": "Ventolera", "en": "Squall", "element": "viento", "power": [50, 75, 105], "cost": [3, 6, 10],
		"stat": "defence", "by": -1, "on": "foe", "chance": [15, 30, 50]},
	"pedrada": {"es": "Cantazo", "en": "Cobble Toss", "element": "roca", "power": [60, 90, 125], "cost": [4, 7, 11], "accuracy": 85},
	"calambre": {"es": "Calambre", "en": "Jolt", "element": "rayo", "power": [45, 70, 95], "cost": [3, 6, 10],
		"state": "aturdido", "chance": [15, 25, 40]},
	"chatarrazo": {"es": "Chatarrazo", "en": "Scrap Bash", "element": "metal", "power": [55, 85, 120], "cost": [4, 7, 11], "accuracy": 90},
	"lodazo": {"es": "Lodazo", "en": "Bog Splat", "element": "tierra", "power": [45, 70, 95], "cost": [3, 6, 10],
		"stat": "speed", "by": -1, "on": "foe", "chance": [30, 45, 60]},
	"destello": {"es": "Relumbrón", "en": "Glint", "element": "luz", "power": [45, 70, 95], "cost": [3, 6, 10],
		"stat": "attack", "by": -1, "on": "foe", "chance": [20, 30, 45]},
	"susto": {"es": "Susto", "en": "Fright", "element": "oscuridad", "power": [50, 75, 105], "cost": [3, 6, 10]},
	"fogonazo": {"es": "Fogonazo", "en": "Flare-up", "element": "fuego", "power": [65, 95, 130], "cost": [3, 6, 10], "recoil": 0.25},
	"buche": {"es": "Buche", "en": "Mouthful", "element": "agua", "power": [40, 60, 85], "cost": [2, 4, 7], "breath": [2, 3, 4]},
	"savia": {"es": "Savia", "en": "Sap", "element": "planta", "power": [40, 60, 85], "cost": [3, 6, 10], "sip": 0.4},
	"soplido": {"es": "Soplido", "en": "Puff", "element": "viento", "power": [35, 50, 70], "cost": [3, 5, 8], "first": true},
	"parapeto": {"es": "Parapeto", "en": "Bulwark", "element": "roca", "power": [40, 60, 85], "cost": [3, 6, 10],
		"stat": "defence", "by": 1, "on": "self", "chance": [100, 100, 100]},
	"descarga": {"es": "Calambrazo", "en": "Livewire", "element": "rayo", "power": [40, 60, 85], "cost": [3, 6, 10], "pounce": 1.5},
	"limadura": {"es": "Limadura", "en": "Filing", "element": "metal", "power": [40, 60, 85], "cost": [3, 6, 10],
		"stat": "defence", "by": -1, "on": "foe", "chance": [50, 70, 90]},
	"polvareda": {"es": "Polvareda", "en": "Dust Cloud", "element": "tierra", "power": [40, 60, 85], "cost": [3, 6, 10], "drain": [2, 3, 4]},
	"clarear": {"es": "Clarear", "en": "Daybreak", "element": "luz", "power": [0, 0, 0], "cost": [3, 3, 3], "cleanse": true,
		"stat": "speed", "by": 1, "on": "self", "chance": [100, 100, 100]},
	"acecho": {"es": "Acecho", "en": "Lurk", "element": "oscuridad", "power": [45, 70, 95], "cost": [3, 6, 10], "pierce": true},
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


## True for a technique that acts before speed is looked at.
static func first(id: String) -> bool:
	return id != REST and FAMILIES[id].get("first", false)


## What a job that grows by rank (`breath`, `drain`) gives at `at_rank`; 0 without it.
static func by_rank(id: String, job: String, at_rank: int) -> int:
	var values: Array = FAMILIES[id].get(job, [])
	return values[at_rank] if not values.is_empty() else 0


static func accuracy(id: String) -> int:
	return FAMILIES[id].get("accuracy", ACCURACY)


## The chance in 100 that `id` leaves its state or moves its stat at `at_rank`; 0 when it does neither.
static func chance(id: String, at_rank: int) -> int:
	var c: Array = FAMILIES[id].get("chance", [])
	return c[at_rank] if not c.is_empty() else 0


## "Brasa", "Brasa+" or "Brasa++".
static func label(id: String, at_rank: int, language: String) -> String:
	return str(FAMILIES[id][language]) + "+".repeat(at_rank if hits(id) else 0)
