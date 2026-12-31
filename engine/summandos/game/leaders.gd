## Who runs at the head of the squad: the plain pencil from the first day, and three more earned with
## stars from any rank. Only the leader's looks change, never the run. What is earned is worked out
## from the stars kept, so a player who already has them has the leaders too.
class_name SummandosLeaders
extends RefCounted

## Saves name them by these keys.
const FIRST := "crossbow"
## The stars each asks for, in the order they are earned.
const ALL := {"crossbow": 0, "barbarian": 30, "knight": 90, "mage": 180}


static func earned(name: String, stars: int) -> bool:
	return ALL.has(name) and stars >= int(ALL[name])


## The leader to draw: the one picked while it is earned, else the first.
static func worn(path := LilloSettings.PATH) -> String:
	var picked := str(LilloSettings.read("leader", FIRST, path))
	return picked if earned(picked, SummandosProgress.total_stars(path)) else FIRST


## The leaders that going from `before` to `after` stars has just earned.
static func just_earned(before: int, after: int) -> Array:
	return ALL.keys().filter(func(name: String) -> bool: return not earned(name, before) and earned(name, after))
