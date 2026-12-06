## Today's round: three holes drawn from every course by the date, the same for everybody that
## day, ordered as the courses go (easier first).
class_name MinigolfDaily
extends RefCounted

const HOLES := 3


## The round of `day` (days since 1970-01-01) as hole ids.
static func round_of(day: int) -> Array:
	var all := MinigolfCourses.all_holes()
	var random := RandomNumberGenerator.new()
	random.seed = hash("minigolf-daily-%d" % day)
	var picked := []
	while picked.size() < HOLES:
		var i := random.randi_range(0, all.size() - 1)
		if not picked.has(i):
			picked.append(i)
	picked.sort()
	return picked.map(func(i: int) -> String: return all[i].id)


## The day the game plays: the clock's day `now`, or `kept` while `holding` (a round of that day
## is being played or its result is on screen, so it ends and is shared under its own day).
static func current(kept: int, now: int, holding: bool) -> int:
	return kept if holding else now


## True when `ids` and `twist` (what a round's card shows) are still the round of `day`.
static func is_round_of(ids: Array, twist: int, day: int) -> bool:
	return ids == round_of(day) and twist == MinigolfTwist.of_day(day)


static func today() -> int:
	return LilloDaily.today()
