## Technique families. Each has three ranks (plain, +, ++) reached by level; a rank costs more
## aliento and hits harder.
class_name LillomonTechniques
extends RefCounted

const RANK_LEVELS := [1, 12, 26]
const REST := "rest"
## What a turn of rest gives back, as a share of the full aliento.
const REST_SHARE := 0.5

## id -> {es, en, element, power [per rank], cost [per rank]}
const FAMILIES := {
	"embestida": {"es": "Embestida", "en": "Charge", "element": "neutral", "power": [40, 60, 85], "cost": [2, 4, 6]},
	"picotazo": {"es": "Picotazo", "en": "Peck", "element": "neutral", "power": [45, 65, 90], "cost": [3, 5, 7]},
	"pinza": {"es": "Pinza", "en": "Pinch", "element": "neutral", "power": [45, 65, 90], "cost": [3, 5, 7]},
	"ascua": {"es": "Ascua", "en": "Ember", "element": "brasa", "power": [50, 75, 105], "cost": [4, 7, 10]},
	"chorro": {"es": "Chorro", "en": "Spout", "element": "rio", "power": [50, 75, 105], "cost": [4, 7, 10]},
	"pincho": {"es": "Pincho", "en": "Prickle", "element": "monte", "power": [50, 75, 105], "cost": [4, 7, 10]},
	"rafaga": {"es": "Ráfaga", "en": "Gust", "element": "cierzo", "power": [50, 75, 105], "cost": [4, 7, 10]},
}


## The rank (0 to 2) a creature of `level` uses.
static func rank(level: int) -> int:
	var r := 0
	for i in RANK_LEVELS.size():
		if level >= RANK_LEVELS[i]:
			r = i
	return r


static func power(id: String, level: int) -> int:
	return FAMILIES[id].power[rank(level)]


static func cost(id: String, level: int) -> int:
	return FAMILIES[id].cost[rank(level)]


static func element(id: String) -> String:
	return FAMILIES[id].element


## "Ascua", "Ascua+" or "Ascua++".
static func label(id: String, level: int, language: String) -> String:
	return str(FAMILIES[id][language]) + "+".repeat(rank(level))
