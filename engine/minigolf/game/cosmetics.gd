## What a player can wear, earned by playing and never changing a shot: the ball's pattern (over
## its colour), its trail and the flag in the cup. Each has a rule to unlock it, read from the
## player's medals, course cups and days played (MinigolfProgress.stats); the first of each is
## always there. A ball's colour and pattern travel as one id: colour + 16 × pattern, so a plain
## ball's id is its colour index, as in codes made before patterns.
class_name MinigolfCosmetics
extends RefCounted

const PATTERNS := ["plain", "band", "dots", "halves"]
const TRAILS := ["classic", "sparkle", "rainbow", "comet"]
const FLAGS := ["red", "meadow", "coast", "sierra", "gold"]

## A rule: {} always; {"medals": n} medals on n holes; {"golds": n} gold on n holes;
## {"cup": c} a medal on every hole of course c; {"gold_course": 1} gold on every hole of a
## course; {"days": n} today's round finished on n days; {"streak": n} n days in a row.
const PATTERN_RULES := [{}, {"medals": 3}, {"medals": 12}, {"gold_course": 1}]
const TRAIL_RULES := [{}, {"days": 3}, {"streak": 5}, {"golds": 9}]
const FLAG_RULES := [{}, {"cup": 0}, {"cup": 1}, {"cup": 2}, {"golds": 18}]
const PATTERN_STEP := 16


static func ball_id(colour: int, pattern: int) -> int:
	return colour + PATTERN_STEP * pattern


static func colour_of(ball: int) -> int:
	return ball % PATTERN_STEP


@warning_ignore("integer_division")
static func pattern_of(ball: int) -> int:
	return ball / PATTERN_STEP


## True when `ball` is a colour the game has with a pattern it has.
static func ball_known(ball: int, colours: int) -> bool:
	return ball >= 0 and colour_of(ball) < colours and pattern_of(ball) < PATTERNS.size()


## The rules of `kind` ("pattern", "trail" or "flag").
static func rules_of(kind: String) -> Array:
	match kind:
		"pattern": return PATTERN_RULES
		"trail": return TRAIL_RULES
	return FLAG_RULES


## True when `stats` (MinigolfProgress.stats) meet `rule`.
static func meets(rule: Dictionary, stats: Dictionary) -> bool:
	for key in rule:
		match key:
			"medals", "golds", "days":
				if int(stats.get(key, 0)) < int(rule[key]):
					return false
			"streak":
				if int(stats.get("best_streak", 0)) < int(rule.streak):
					return false
			"cup":
				var cups: Array = stats.get("cups", [])
				if int(rule.cup) >= cups.size() or not cups[int(rule.cup)]:
					return false
			"gold_course":
				if int(stats.get("gold_courses", 0)) < int(rule.gold_course):
					return false
	return true


## How far `stats` are towards `rule`: [have, need], `have` never above `need` ([1, 1] for no rule).
static func progress(rule: Dictionary, stats: Dictionary) -> Array:
	for key in rule:
		var need := int(rule[key])
		var have := 0
		match key:
			"medals", "golds", "days":
				have = int(stats.get(key, 0))
			"streak":
				have = int(stats.get("best_streak", 0))
			"cup":
				var holes: Array = stats.get("course_medals", [])
				need = MinigolfCourses.hole_count(int(rule.cup))
				have = int(holes[int(rule.cup)]) if int(rule.cup) < holes.size() else 0
			"gold_course":
				need = MinigolfCourses.hole_count(0)
				have = int(stats.get("most_course_golds", 0))
		return [mini(have, need), need]
	return [1, 1]


## The items stats `after` unlock that `before` did not: [[kind, index], ...].
static func newly_unlocked(before: Dictionary, after: Dictionary) -> Array:
	var found := []
	for kind in ["pattern", "trail", "flag"]:
		for i in rules_of(kind).size():
			if unlocked(kind, i, after) and not unlocked(kind, i, before):
				found.append([kind, i])
	return found


static func unlocked(kind: String, index: int, stats: Dictionary) -> bool:
	var rules := rules_of(kind)
	return index >= 0 and index < rules.size() and meets(rules[index], stats)


## `index` if it is unlocked, else the first one: a stored choice never shows what was not earned.
static func worn(kind: String, index: int, stats: Dictionary) -> int:
	return index if unlocked(kind, index, stats) else 0
