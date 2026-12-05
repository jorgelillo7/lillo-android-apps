## What the player keeps on the phone: best time per hole, today's official run and its code,
## the day's table of the group's runs, and the player's name, avatar and id. A received run joins
## the table under its sender's id and never touches the player's own results.
class_name MinigolfProgress
extends RefCounted

## Days a table is kept: today's and yesterday's.
const KEEP_DAYS := 2


static func best(hole_id: String, path := LilloSettings.PATH) -> int:
	return LilloSettings.read("best_" + hole_id, 0, path)


## Keeps the better time: a slower round never takes a medal away.
static func record(hole_id: String, ticks: int, path := LilloSettings.PATH) -> bool:
	var old := best(hole_id, path)
	if old == 0 or ticks < old:
		LilloSettings.write("best_" + hole_id, ticks, path)
		return true
	return false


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


static func profile(path := LilloSettings.PATH) -> Dictionary:
	return {"name": LilloSettings.read("name", "", path), "avatar": LilloSettings.read("avatar", 0, path),
		"ball": LilloSettings.read("ball", 0, path)}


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
	return true


## Day's table: id -> {name, avatar, ball, total, holes ([ticks…]), code}.
static func table(day: int, path := LilloSettings.PATH) -> Dictionary:
	return LilloSettings.read("table_%d" % day, {}, path)


## Adds a friend's run (decoded) to its day's table. Refused, with the reason, when it is the
## player's own, from another day than today or yesterday, or not for that day's round.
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
	var day_table := table(run.day, path)
	day_table[run.id] = {"name": run.name, "avatar": run.avatar, "ball": run.ball,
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
		var run := MinigolfShareCode.decode(own, 255, 255)
		if not run.is_empty():
			rows.append({"name": me.name if me.name != "" else run.name, "avatar": me.avatar, "ball": me.ball,
				"total": MinigolfShareCode.total(run), "holes": run.holes.map(func(h: Dictionary) -> int: return h.ticks),
				"me": true, "code": own, "id": run.id})
	rows.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.total < b.total)
	return rows


## Today's ghosts for a hole from the table: [{name, avatar, ball, ghost}].
static func ghosts(day: int, hole_id: String, avatars: int, balls: int, path := LilloSettings.PATH) -> Array:
	var out := []
	var day_table := table(day, path)
	for id in day_table:
		var run := MinigolfShareCode.decode(day_table[id].code, avatars, balls)
		for h in run.get("holes", []):
			if h.hole == hole_id:
				out.append({"name": run.name, "avatar": run.avatar, "ball": run.ball, "ghost": h.ghost})
	return out


## Drops tables and official runs older than KEEP_DAYS.
static func tidy(today: int, path := LilloSettings.PATH) -> void:
	var file := ConfigFile.new()
	if file.load(path) != OK:
		return
	var changed := false
	for key in file.get_section_keys(LilloSettings.SECTION):
		for prefix in ["table_", "daily_"]:
			if key.begins_with(prefix) and int(key.trim_prefix(prefix)) <= today - KEEP_DAYS:
				file.erase_section_key(LilloSettings.SECTION, key)
				changed = true
	if changed:
		file.save(path)


static func setting(key: String, fallback: Variant, path := LilloSettings.PATH) -> Variant:
	return LilloSettings.read(key, fallback, path)
