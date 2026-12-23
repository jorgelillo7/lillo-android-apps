## What the player keeps on the phone: best time per hole, today's official run and its code,
## the day's table of the group's runs, and the player's name, avatar and id. A received run joins
## the table under its sender's id and never touches the player's own results.
class_name MinigolfProgress
extends RefCounted

## Days a table is kept: today's and yesterday's.
const KEEP_DAYS := 2
## Friends a day's table holds: a run beyond them takes the slowest one's place.
const MAX_ROWS := 24
## Ghosts raced on a hole at once: the fastest on it.
const MAX_GHOSTS := 8


static func best(hole_id: String, path := LilloSettings.PATH) -> int:
	return LilloSettings.read("best_" + hole_id, 0, path)


## Keeps the better time: a slower round never takes a medal away.
static func record(hole_id: String, ticks: int, path := LilloSettings.PATH) -> bool:
	var old := best(hole_id, path)
	if old == 0 or ticks < old:
		LilloSettings.write("best_" + hole_id, ticks, path)
		return true
	return false


## Records a hole finished in `mode` ("course", "daily", "challenge", "normal", "ace" or "party")
## on `twist`: a course hole and a daily hole on a twist that counts for bests keep the better time;
## a twisted round, a challenge, Normal, Hole in one and local play never change the courses'
## progress.
## True when it set a new best; `ghost`, the run's path, is then kept to race against.
static func record_hole(mode: String, hole_id: String, ticks: int, twist: int, path := LilloSettings.PATH,
		ghost: MinigolfGhost = null) -> bool:
	if mode != "course" and not (mode == "daily" and MinigolfTwist.counts_for_bests(twist)):
		return false
	if not record(hole_id, ticks, path):
		return false
	if ghost:
		LilloSettings.write("ghost_" + hole_id, [ticks, ghost.encode()], path)
	return true


## The path of the player's best run on a hole, null when it was set before paths were kept.
static func best_ghost(hole_id: String, path := LilloSettings.PATH) -> MinigolfGhost:
	var kept: Variant = LilloSettings.read("ghost_" + hole_id, [], path)
	if not kept is Array or kept.size() != 2 or not kept[1] is PackedByteArray or kept[0] != best(hole_id, path):
		return null
	return MinigolfGhost.decode(kept[1]).get("ghost")


## Normal's round under way: the scores of the holes played so far; empty when none is.
static func normal_round(path := LilloSettings.PATH) -> MinigolfNormalRound:
	return MinigolfNormalRound.new(LilloSettings.read("normal_round", [], path))


## Keeps Normal's round as it stands; a finished one is cleared, its total kept when it is the
## best. True when it set a new best.
static func save_normal_round(played: MinigolfNormalRound, path := LilloSettings.PATH) -> bool:
	# The hole just recorded starts the next one at no strokes.
	var kept := {"normal_strokes": 0, "normal_ball": [], "normal_round": [] if played.finished() else played.scores}
	var old := normal_best(path)
	var better := played.finished() and (old == 0 or played.total() < old)
	if better:
		kept.normal_best = played.total()
	LilloSettings.write_all(kept, path)
	return better


## Strokes already played on Normal's hole under way: leaving the hole keeps them.
static func normal_strokes(path := LilloSettings.PATH) -> int:
	return LilloSettings.read("normal_strokes", 0, path)


## Keeps a stroke of Normal's hole under way: how many there are now and where it was putted from.
static func keep_normal_stroke(strokes: int, from: Vector3, path := LilloSettings.PATH) -> void:
	LilloSettings.write_all({"normal_strokes": strokes, "normal_ball": [from.x, from.y, from.z]}, path)


## Where the ball of Normal's hole in progress lies (or was last putted from, if it was still
## rolling), [x, y, z]; [] on the tee.
static func normal_ball(path := LilloSettings.PATH) -> Array:
	return LilloSettings.read("normal_ball", [], path)


static func keep_normal_ball(at: Vector3, path := LilloSettings.PATH) -> void:
	LilloSettings.write("normal_ball", [at.x, at.y, at.z], path)


## Drops Normal's round under way, its best kept.
static func drop_normal_round(path := LilloSettings.PATH) -> void:
	LilloSettings.write_all({"normal_round": [], "normal_strokes": 0, "normal_ball": []}, path)


## The fewest strokes over a whole Normal round, 0 before one is finished.
static func normal_best(path := LilloSettings.PATH) -> int:
	return LilloSettings.read("normal_best", 0, path)


## The most holes made in a row in Hole in one.
static func ace_best(path := LilloSettings.PATH) -> int:
	return LilloSettings.read("ace_best", 0, path)


## Keeps `holed` when it beats the best run; true when it did.
static func record_ace(holed: int, path := LilloSettings.PATH) -> bool:
	if holed > ace_best(path):
		LilloSettings.write("ace_best", holed, path)
		return true
	return false


## The hole just finished (`last`: {hole, ticks, strokes, ghost}) as a challenge on `day`, worn as
## the player is now: always played plain, so it carries no twist.
static func challenge_run(last: Dictionary, day: int, path := LilloSettings.PATH) -> Dictionary:
	return dressed({"day": day, "id": player_id(path), "kind": MinigolfShareCode.KIND_CHALLENGE,
		"twist": MinigolfTwist.NONE, "holes": [last]}, path)


## True only until the game has once opened straight on the first hole, and never for a player who
## already has a time on any hole: after that the game opens on the menu.
static func first_launch(path := LilloSettings.PATH) -> bool:
	if LilloSettings.read("welcomed", false, path):
		return false
	for c in MinigolfCourses.COURSES.size():
		for n in MinigolfCourses.hole_count(c):
			if best(MinigolfCourses.hole(c, n + 1).id, path) > 0:
				return false
	return true


static func mark_welcomed(path := LilloSettings.PATH) -> void:
	LilloSettings.write("welcomed", true, path)


static func stars(course: int, number: int, path := LilloSettings.PATH) -> int:
	var hole := MinigolfCourses.hole(course, number)
	return MinigolfScore.stars(best(hole.id, path), hole.medals)


## Holes open in order inside a course; a course opens once every hole of the one before it has a
## medal (bronze is enough).
static func hole_open(course: int, number: int, path := LilloSettings.PATH) -> bool:
	if not course_open(course, path):
		return false
	return number == 1 or best(MinigolfCourses.hole(course, number - 1).id, path) > 0


static func course_open(course: int, path := LilloSettings.PATH) -> bool:
	if course == 0:
		return true
	for n in MinigolfCourses.hole_count(course - 1):
		if stars(course - 1, n + 1, path) == 0:
			return false
	return true


## The player's id, drawn once: it tells their own code apart from the group's.
static func player_id(path := LilloSettings.PATH) -> int:
	var id: int = LilloSettings.read("player_id", 0, path)
	if id == 0:
		var random := RandomNumberGenerator.new()
		random.randomize()
		id = random.randi_range(1, 0x7FFFFFFF)
		LilloSettings.write("player_id", id, path)
	return id


## The player as friends see them: name, avatar, ball (colour and pattern, MinigolfCosmetics),
## trail and flag; a pattern, trail or flag no longer earned shows as the first one.
static func profile(path := LilloSettings.PATH) -> Dictionary:
	var earned := stats(path)
	var colour := MinigolfCosmetics.colour_of(int(LilloSettings.read("ball", 0, path)))
	var pattern := MinigolfCosmetics.worn("pattern", LilloSettings.read("pattern", 0, path), earned)
	return {"name": LilloSettings.read("name", "", path), "avatar": LilloSettings.read("avatar", 0, path),
		"ball": MinigolfCosmetics.ball_id(colour, pattern), "colour": colour, "pattern": pattern,
		"trail": MinigolfCosmetics.worn("trail", LilloSettings.read("trail", 0, path), earned),
		"flag": MinigolfCosmetics.worn("flag", LilloSettings.read("flag", 0, path), earned)}


## Stores the pattern, trail and flag picked; one not yet earned is not kept.
static func save_cosmetics(pattern: int, trail: int, flag: int, path := LilloSettings.PATH) -> void:
	var earned := stats(path)
	LilloSettings.write("pattern", MinigolfCosmetics.worn("pattern", pattern, earned), path)
	LilloSettings.write("trail", MinigolfCosmetics.worn("trail", trail, earned), path)
	LilloSettings.write("flag", MinigolfCosmetics.worn("flag", flag, earned), path)


## Puts on item `index` of `kind` ("pattern", "trail" or "flag"), keeping the other two.
static func wear(kind: String, index: int, path := LilloSettings.PATH) -> void:
	var me := profile(path)
	var chosen := {"pattern": int(me.pattern), "trail": int(me.trail), "flag": int(me.flag)}
	chosen[kind] = index
	save_cosmetics(chosen.pattern, chosen.trail, chosen.flag, path)


## What the results since `before` (a stats() taken earlier) have just unlocked, [[kind, index]],
## remembered as news for the locker until it is opened (`locker_news`).
static func unlocks_since(before: Dictionary, path := LilloSettings.PATH) -> Array:
	var found := MinigolfCosmetics.newly_unlocked(before, stats(path))
	if not found.is_empty():
		LilloSettings.write("locker_news", true, path)
	return found


## True while something unlocked has not been seen in the locker.
static func locker_news(path := LilloSettings.PATH) -> bool:
	return LilloSettings.read("locker_news", false, path)


static func locker_seen(path := LilloSettings.PATH) -> void:
	LilloSettings.write("locker_news", false, path)


## `run` (a code's fields) as the player is now: name, face and cosmetics from the profile.
static func dressed(run: Dictionary, path := LilloSettings.PATH) -> Dictionary:
	var me := profile(path)
	var out := run.duplicate()
	out.name = me.name if me.name != "" else "?"
	out.avatar = me.avatar
	out.ball = me.ball
	out.trail = me.trail
	out.flag = me.flag
	return out


## What unlocks cosmetics: {medals (holes with bronze or better), golds (holes with gold), cups ([bool] per course: a
## medal on every hole), gold_courses (courses with gold on every hole), days (days today's round
## was finished), best_streak (most such days in a row), course_medals ([int] per course: holes
## with a medal), most_course_golds (the most golds in one course)}.
static func stats(path := LilloSettings.PATH) -> Dictionary:
	var medals := 0
	var golds := 0
	var cups := []
	var gold_courses := 0
	var course_medals := []
	var most_course_golds := 0
	for c in MinigolfCourses.course_count():
		var with_medal := 0
		var with_gold := 0
		for n in MinigolfCourses.hole_count(c):
			# A finish slower than bronze opens the next hole but earns no medal here.
			var hole := MinigolfCourses.hole(c, n + 1)
			var medal := MinigolfScore.medal(best(hole.id, path), hole.medals)
			with_medal += 1 if medal != MinigolfScore.Medal.NONE else 0
			with_gold += 1 if medal == MinigolfScore.Medal.GOLD else 0
		medals += with_medal
		golds += with_gold
		cups.append(with_medal == MinigolfCourses.hole_count(c))
		gold_courses += 1 if with_gold == MinigolfCourses.hole_count(c) else 0
		course_medals.append(with_medal)
		most_course_golds = maxi(most_course_golds, with_gold)
	return {"medals": medals, "golds": golds, "cups": cups, "gold_courses": gold_courses,
		"course_medals": course_medals, "most_course_golds": most_course_golds,
		"days": LilloSettings.read("rounds_days", 0, path), "best_streak": LilloSettings.read("rounds_best_streak", 0, path),
		"streak": streak(LilloDaily.today(), path)}


## Days in a row today's round was finished, up to `today` (a run that ended yesterday still
## counts until today is over, and so does one whose date was set back).
static func streak(today: int, path := LilloSettings.PATH) -> int:
	var last: int = LilloSettings.read("rounds_last_day", -10, path)
	return LilloSettings.read("rounds_streak", 0, path) if last in [today, today - 1] or _set_back(today, last) else 0


## The phone's date went back a day or two since `last` (a flight west, a corrected clock): it is not a
## new day. Further back, the clock had been ahead: it counts as any day.
static func _set_back(day: int, last: int) -> bool:
	return last - day in [1, 2]


## Counts `day` as a day today's round was finished: days played, the streak and the best streak. The
## last day counted, or a day or two before it, changes nothing.
static func count_day(day: int, path := LilloSettings.PATH) -> void:
	var last: int = LilloSettings.read("rounds_last_day", -10, path)
	if last == day or _set_back(day, last):
		return
	var run: int = LilloSettings.read("rounds_streak", 0, path) + 1 if last == day - 1 else 1
	LilloSettings.write_all({
		"rounds_last_day": day,
		"rounds_streak": run,
		"rounds_days": int(LilloSettings.read("rounds_days", 0, path)) + 1,
		"rounds_best_streak": maxi(run, LilloSettings.read("rounds_best_streak", 0, path)),
	}, path)


static func save_profile(name: String, avatar: int, ball: int, path := LilloSettings.PATH) -> void:
	LilloSettings.write("name", MinigolfShareCode.clean_name(name), path)
	LilloSettings.write("avatar", avatar, path)
	LilloSettings.write("ball", ball, path)


## Today's official run as its code, "" before it is played. The first finished round counts;
## later ones are practice.
static func official_code(day: int, path := LilloSettings.PATH) -> String:
	return LilloSettings.read("daily_%d" % day, "", path)


static func keep_official(day: int, code: String, path := LilloSettings.PATH) -> bool:
	if official_code(day, path) != "":
		return false
	LilloSettings.write("daily_%d" % day, code, path)
	count_day(day, path)
	return true


## Day's table: id -> {name, avatar, ball, total, holes ([ticks…]), code}.
static func table(day: int, path := LilloSettings.PATH) -> Dictionary:
	return LilloSettings.read("table_%d" % day, {}, path)


## Adds a friend's run (decoded) to its day's table. Refused, with the reason, when it is the
## player's own, from another day than today or yesterday, not for that day's round, or played
## on another twist than that day's (a game from before twists plays every day plain), or no
## faster than anyone on a full table.
static func receive(run: Dictionary, code: String, today: int, path := LilloSettings.PATH) -> String:
	if run.is_empty():
		return "invalid"
	if run.id == player_id(path):
		return "own"
	if int(run.get("kind", MinigolfShareCode.KIND_DAY)) != MinigolfShareCode.KIND_DAY:
		return "challenge"
	if run.day != today and run.day != today - 1:
		return "day"
	var round_ids := MinigolfDaily.round_of(run.day)
	var ids: Array = run.holes.map(func(h: Dictionary) -> String: return h.hole)
	if ids != round_ids:
		return "round"
	if int(run.get("twist", MinigolfTwist.NONE)) != MinigolfTwist.of_day(run.day):
		return "twist"
	var day_table := table(run.day, path)
	if day_table.size() >= MAX_ROWS and not day_table.has(run.id):
		var slowest: Variant = null
		for id in day_table:
			if slowest == null or day_table[id].total > day_table[slowest].total:
				slowest = id
		if day_table[slowest].total <= MinigolfShareCode.total(run):
			return "full"
		day_table.erase(slowest)
	day_table[run.id] = {"name": run.name, "avatar": run.avatar, "ball": run.ball, "flag": run.get("flag", 0),
		"total": MinigolfShareCode.total(run), "holes": run.holes.map(func(h: Dictionary) -> int: return h.ticks),
		"code": code}
	LilloSettings.write("table_%d" % run.day, day_table, path)
	return "ok"


## The day's rows, the player's own included when played, fastest first: [{name, avatar, total,
## holes, me}].
static func standings(day: int, path := LilloSettings.PATH) -> Array:
	var rows := []
	var day_table := table(day, path)
	for id in day_table:
		var row: Dictionary = day_table[id].duplicate()
		row.me = false
		row.id = id
		rows.append(row)
	var own := official_code(day, path)
	if own != "":
		var me := profile(path)
		var run := MinigolfShareCode.read(own)
		if not run.is_empty():
			rows.append({"name": me.name if me.name != "" else run.name, "avatar": me.avatar, "ball": me.ball, "flag": me.flag,
				"total": MinigolfShareCode.total(run), "holes": run.holes.map(func(h: Dictionary) -> int: return h.ticks),
				"me": true, "code": own, "id": run.id})
	rows.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.total < b.total)
	return rows


## The MAX_GHOSTS fastest ghosts on a hole from the day's table: [{name, avatar, ball, trail, ghost}].
static func ghosts(day: int, hole_id: String, path := LilloSettings.PATH) -> Array:
	var out := []
	var place := MinigolfDaily.round_of(day).find(hole_id)
	if place < 0:
		return out
	var rows: Array = table(day, path).values()
	rows.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.holes[place] < b.holes[place])
	for row in rows.slice(0, MAX_GHOSTS):
		var run := MinigolfShareCode.read(row.code)
		for h in run.get("holes", []):
			if h.hole == hole_id:
				out.append({"name": run.name, "avatar": run.avatar, "ball": run.ball, "trail": run.trail, "ghost": h.ghost})
	return out


## Drops tables and official runs older than KEEP_DAYS.
static func tidy(today: int, path := LilloSettings.PATH) -> void:
	var old := []
	for key in LilloSettings.keys(path):
		for prefix in ["table_", "daily_"]:
			if key.begins_with(prefix) and int(key.trim_prefix(prefix)) <= today - KEEP_DAYS:
				old.append(key)
	LilloSettings.erase(old, path)


static func setting(key: String, fallback: Variant, path := LilloSettings.PATH) -> Variant:
	return LilloSettings.read(key, fallback, path)
