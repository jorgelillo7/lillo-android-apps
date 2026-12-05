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
	var block := (day - FIRST_DAY) / DRAW.size()
	var random := RandomNumberGenerator.new()
	random.seed = hash("minigolf-twists-%d" % block)
	var order := DRAW.duplicate()
	for i in range(order.size() - 1, 0, -1):
		var j := random.randi_range(0, i)
		var swap: int = order[i]
		order[i] = order[j]
		order[j] = swap
	return order[(day - FIRST_DAY) % DRAW.size()]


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
