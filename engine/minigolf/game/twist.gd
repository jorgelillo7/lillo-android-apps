## Today's twist: some days the round is played mirrored, on ice, with a smaller cup or at night,
## drawn from the date like the holes (its own seed, so the rounds already played keep their
## holes), the same for everybody. Mirrored flips the hole's data, icy and small cup are
## parameters of the ball's simulation, night only changes the picture.
class_name MinigolfTwist
extends RefCounted

enum { NONE, MIRRORED, ICY, SMALL_CUP, NIGHT }

## Names, by twist, as written in texts and on the command line (`--twist=`).
const NAMES := ["none", "mirrored", "icy", "small_cup", "night"]
## Days before this one have no twist (days since 1970-01-01).
const FIRST_DAY := 20801
## Every eight days from FIRST_DAY, shuffled by the date: four with no twist and each twist once.
const DRAW := [NONE, NONE, NONE, NONE, MIRRORED, ICY, SMALL_CUP, NIGHT]
## On an icy day every surface holds the ball back this much less.
const ICY_RESISTANCE := 0.5
## The small cup takes a ball within this radius (the usual one is MinigolfSim.CUP_RADIUS).
const SMALL_CUP_RADIUS := 0.2


## When 0 or more, the twist of every day: `--twist=<name>`, for screenshots.
static var forced := -1


static func count() -> int:
	return NAMES.size()


## The twist of `day` (days since 1970-01-01).
static func of_day(day: int) -> int:
	if forced >= 0:
		return forced
	if day < FIRST_DAY:
		return NONE
	@warning_ignore("integer_division")
	return _block((day - FIRST_DAY) / DRAW.size())[(day - FIRST_DAY) % DRAW.size()]


## Most twist days in a row.
const MOST_IN_A_ROW := 2
## The first twist ever played is one of these: a gentle start, not the ice.
const FIRST_TWISTS := [MIRRORED, NIGHT]

static var _blocks: Array = []


## Block `index`'s order: the first shuffle of DRAW, by `hash("minigolf-twists-<index>-<try>")`,
## that keeps the rules across the edge with the block before (never the same twist two days
## running, never more than MOST_IN_A_ROW twist days in a row) and, for block 0, opens on one
## of FIRST_TWISTS. Blocks are drawn in order and kept, so a day's twist never changes.
static func _block(index: int) -> Array:
	while _blocks.size() <= index:
		var before: Array = _blocks.back() if not _blocks.is_empty() else []
		_blocks.append(_draw(_blocks.size(), before))
	return _blocks[index]


static func _draw(index: int, before: Array) -> Array:
	for attempt in 256:
		var random := RandomNumberGenerator.new()
		random.seed = hash("minigolf-twists-%d-%d" % [index, attempt])
		var order := DRAW.duplicate()
		for i in range(order.size() - 1, 0, -1):
			var j := random.randi_range(0, i)
			var swap: int = order[i]
			order[i] = order[j]
			order[j] = swap
		if fits(before, order, index == 0):
			return order
	return [MIRRORED, NONE, ICY, NONE, SMALL_CUP, NONE, NIGHT, NONE]


## True when `order` may follow `before` (the previous block, empty for the first).
static func fits(before: Array, order: Array, first := false) -> bool:
	var days := before + order
	var run := 0
	for i in days.size():
		run = run + 1 if days[i] != NONE else 0
		if run > MOST_IN_A_ROW:
			return false
		if i > 0 and days[i] != NONE and days[i] == days[i - 1]:
			return false
	if first:
		for twist in order:
			if twist != NONE:
				return twist in FIRST_TWISTS
	return true


## The twist called `name`, NONE for an unknown one.
static func named(name: String) -> int:
	return maxi(NAMES.find(name), NONE)


## The simulation's rules for `twist` (MinigolfSim's `rules`).
static func rules(twist: int) -> Dictionary:
	match twist:
		ICY: return {"resistance": ICY_RESISTANCE}
		SMALL_CUP: return {"cup_radius": SMALL_CUP_RADIUS}
	return {}


## Hole `id` as `twist` plays it: mirrored on a mirrored day, as it is otherwise.
static func hole(id: String, twist: int) -> MinigolfHole:
	return MinigolfCourses.mirrored(id) if twist == MIRRORED else MinigolfCourses.by_id(id)


## True when a time on the twist can stand as a hole's best (and earn its medal): only when the
## hole and the ball are as in the courses.
static func counts_for_bests(twist: int) -> bool:
	return twist == NONE or twist == NIGHT


## Each twist's mark in a shared message.
const BADGES := ["", "🪞", "🧊", "🎯", "🌙"]


## What a shared round shows after its time: a medal per hole on a day whose times count for
## medals, the twist's badge instead on one whose don't (the medal times are the plain holes').
static func share_marks(holes: Array, twist: int) -> String:
	if not counts_for_bests(twist):
		return BADGES[twist]
	var marks := ""
	for h in holes:
		marks += ["⛳", "🥉", "🥈", "🥇"][int(MinigolfScore.medal(h.ticks, MinigolfCourses.by_id(h.hole).medals))]
	return marks
