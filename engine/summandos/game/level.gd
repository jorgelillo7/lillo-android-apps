## Level data: what waits along the track. A row offers two choices, left and right, each a gate
## or a weapon; a wave is a group of enemies walking towards the squad.
class_name SummandosLevel
extends RefCounted

enum Mode { EASY, NORMAL, ADULT, EXPERT }

const LEVELS_PER_MODE := 30
## Expert is a short, brutal set: two-step sums at every gate, and the worse gate loses the level.
const EXPERT_LEVELS := 10
const ROW_GAP := 28.0
## The most enemies one wave holds.
const MAX_WAVE := 300
## The fewest soldiers good play may be brought down to (see floor_soldiers).
const MIN_SQUAD := 3
## How many sets of gates a level may draw before it keeps the last.
const MAX_DRAWS := 20
## The share of rows (after the first) where both gates take soldiers and the choice is the lesser loss.
const SHRINKING_ROWS := 0.3
## The smallest squad a row that only takes soldiers is drawn for.
const SHRINK_FROM := 12
## The longest a boss holds out against the squad expected to reach it, armed, in seconds.
const BOSS_MAX_SECONDS := 6.5
## The share of the squad a boss's first blow eats on top of its bite.
const BOSS_SLAM_SHARE := 0.08
## Per mode, the share of runs with one wrong gate (best play otherwise) that must still win: a
## slip is forgiven in Recruit, costly in Captain; in Legend a wrong gate loses at once.
const FORGIVEN := [0.75, 0.5, 0.25, 0.0]
## How much each easing step shrinks the waves and the boss, and how many steps there are at most.
const EASE_STEP := 0.85
const EASE_STEPS := 14
## Endless mode, opened by winning every rank's last level: one level after another until one is
## lost. Not a rank: it plays Captain's gates, each level a step harder than Captain's last.
const ENDLESS := -1
const ENDLESS_STEP := 0.05
## Endless levels stop getting harder here.
const ENDLESS_MAX_D := 2.5
## The daily level: one a day for everybody, drawn from the date (`number` is the day, counted
## from 1970-01-01). Soldier's gates, a boss, and a depth between DAILY_DEPTH's two ends.
const DAILY := -2
const DAILY_DEPTH := Vector2(0.25, 0.6)
## The level numbers a daily level borrows its length and boss from (every one has a boss).
const DAILY_NUMBERS := [10, 15, 20, 25]

## Practice: levels one after another from the operations the player picks, drawn for that go. Their
## number packs all of it (practice_code).
const PRACTICE := -3
## What can be practised beside adding and taking away, and how the numbers can be written.
enum Ops { TIMES, PERCENT, BOTH }
enum Written { NUMBERS, SUMS, POWERS }
## Practice levels grow for this many levels.
const PRACTICE_RAMP := 20.0

var length := 0.0
var start_soldiers := 1
## Soldiers left at the end by the best choices, the yardstick for stars; 0 when unknown.
var reference := 0
## Taking the worse gate of a pair loses the level at once (expert).
var strict := false
## How long a "think" row stops the run, in seconds.
var think_seconds := 5.0
## The boss at the end, or empty: {"model": file, "colour": index into BOSS_COLOURS, "height": m}.
var boss := {}

## The bosses that throw fireballs (the dragon breathes them).
const RANGED_BOSSES := ["Skeleton_Mage.glb", "Necromancer.glb", "Dragon.glb"]
## The models a boss can be, weakest to strongest. The Golem and the Necromancer come from a
## bought pack; without it SummandosModels draws a free stand-in, so a level is the same either way.
const BOSS_MODELS := ["Skeleton_Minion.glb", "Skeleton_Rogue.glb", "Skeleton_Warrior.glb", "Skeleton_Mage.glb",
	"Skeleton_Golem.glb", "Necromancer.glb", "Dragon.glb"]
## Each rank's bosses, one every fifth level, climbing to its strongest: Recruit and Soldier end on
## the Necromancer, Captain on the dragon, Legend's two are the strongest pair.
const BOSS_CLIMBS := {
	Mode.EASY: ["Skeleton_Minion.glb", "Skeleton_Rogue.glb", "Skeleton_Warrior.glb", "Skeleton_Mage.glb",
		"Skeleton_Golem.glb", "Necromancer.glb"],
	Mode.NORMAL: ["Skeleton_Minion.glb", "Skeleton_Rogue.glb", "Skeleton_Warrior.glb", "Skeleton_Mage.glb",
		"Skeleton_Golem.glb", "Necromancer.glb"],
	Mode.ADULT: ["Skeleton_Rogue.glb", "Skeleton_Warrior.glb", "Skeleton_Mage.glb", "Skeleton_Golem.glb",
		"Necromancer.glb", "Dragon.glb"],
	Mode.EXPERT: ["Necromancer.glb", "Dragon.glb"],
}
## The endless run's climb, from the minion to the dragon at level 30, then round again bigger.
const ENDLESS_CLIMB := ["Skeleton_Minion.glb", "Skeleton_Warrior.glb", "Skeleton_Mage.glb", "Skeleton_Golem.glb",
	"Necromancer.glb", "Dragon.glb"]
## [{z, left, right, think?}] where left/right are {"gate": LilloGate} or {"weapon": damage multiplier}.
var rows: Array[Dictionary] = []
## [{z, x, count, hp, boss?, bite?, burn?}]: x is the lane the wave comes down (0 the middle), hp
## each enemy's; a boss wave is one enemy that eats `bite` soldiers a second once it reaches the
## squad, and a ranged one throws fireballs that burn `burn` soldiers each.
var waves: Array[Dictionary] = []


static func gate(op: LilloGate.Op, value: int) -> Dictionary:
	return {"gate": LilloGate.new(op, value)}


static func weapon(multiplier: float) -> Dictionary:
	return {"weapon": multiplier}


## The performance test: about 1,000 soldiers and enemies on screen at once.
static func stress() -> SummandosLevel:
	var level := SummandosLevel.new()
	level.length = 200.0
	level.start_soldiers = 400
	level.rows = [{"z": 15.0, "left": gate(LilloGate.Op.ADD, 100), "right": gate(LilloGate.Op.ADD, 100)}]
	level.waves = [
		{"z": 60.0, "count": 500, "hp": 4.0},
		{"z": 110.0, "count": 500, "hp": 4.0},
		{"z": 170.0, "count": 500, "hp": 4.0},
	]
	return level


## How many levels `mode` has.
static func level_count(mode: Mode) -> int:
	return EXPERT_LEVELS if mode == Mode.EXPERT else LEVELS_PER_MODE


## Level `number` of `mode`, of the endless run when `mode` is ENDLESS, or the daily level of day
## `number` when it is DAILY.
static func make(mode: int, number: int) -> SummandosLevel:
	if mode == DAILY:
		return daily(number)
	if mode == PRACTICE:
		return practice(number)
	return endless(number) if mode == ENDLESS else generate(mode as Mode, number)


## Practice level `number` (from 1, under 1,024) of the go `go`, with these operations and writing, as
## the one number make() and practice() take.
static func practice_code(go: int, ops: Ops, written: Written, number: int) -> int:
	return go << 14 | written << 12 | ops << 10 | number


## The practice level packed in `code`: endless-style, with only the operations asked for beside
## adding and taking away. Numbers and small sums make Soldier's levels; powers, roots and equations
## make Captain's, with its pauses to think.
static func practice(code: int) -> SummandosLevel:
	var number := code & 1023
	var ops := (code >> 10) & 3
	var written := (code >> 12) & 3
	var Op := LilloGate.Op
	var pool := [Op.ADD, Op.SUBTRACT]
	if ops != Ops.PERCENT:
		pool.append_array([Op.MULTIPLY, Op.MULTIPLY, Op.DIVIDE, Op.DIVIDE])
	if ops != Ops.TIMES:
		pool.append_array([Op.PERCENT, Op.PERCENT, Op.PERCENT])
	return _generate(Mode.ADULT if written == Written.POWERS else Mode.NORMAL, number,
		minf(1.0, (number - 1) / PRACTICE_RAMP), "summandos-practice-%d" % code, true, {"ops": pool, "tier": written})


## The daily level of `day` (days since 1970-01-01), the same for everybody that day: Soldier's
## gates at a depth and with a boss the date picks.
static func daily(day: int) -> SummandosLevel:
	var random := RandomNumberGenerator.new()
	random.seed = hash("summandos-daily-pick-%d" % day)
	var number: int = DAILY_NUMBERS[random.randi_range(0, DAILY_NUMBERS.size() - 1)]
	var d := random.randf_range(DAILY_DEPTH.x, DAILY_DEPTH.y)
	return _generate(Mode.NORMAL, number, d, "summandos-daily-%d" % day)


## Today's day number for the daily level, by the phone's own date.
static func today() -> int:
	return LilloDaily.today()


## How far into its rank level `number` of `mode` is: 0 for the first, 1 for the last.
static func depth(mode: Mode, number: int) -> float:
	return clampf((number - 1) / float(level_count(mode) - 1), 0.0, 1.0)


## Level `number` (from 1) of the endless run, the same every time: Captain's gates and waves at a
## depth past Captain's last level, growing by ENDLESS_STEP a level up to ENDLESS_MAX_D.
static func endless(number: int) -> SummandosLevel:
	var d := minf(ENDLESS_MAX_D, 1.0 + number * ENDLESS_STEP)
	return _generate(Mode.ADULT, number, d, "summandos-endless-%d" % number, true)


## Level `number` (from 1) of a mode, the same every time: more rows, harder sums and bigger waves
## as the number grows. Waves are sized from the best choices and shrunk until those choices win
## without the squad ever falling below `floor_soldiers`; gates that cannot manage it are drawn again.
static func generate(mode: Mode, number: int) -> SummandosLevel:
	return _generate(mode, number, depth(mode, number), "summandos-%d-%d" % [mode, number])


## `only` ({"ops", "tier"}) draws every gate from those operations, written at that tier (practice).
static func _generate(mode: Mode, number: int, d: float, seed_name: String, endless_run := false,
		only := {}) -> SummandosLevel:
	var level: SummandosLevel
	for attempt in MAX_DRAWS:
		var seed_text := seed_name + ("" if attempt == 0 else "-%d" % attempt)
		level = _draw(mode, number, d, hash(seed_text), endless_run, only)
		var run := SummandosRun.simulate(level, best_sides(level))
		if run.state == SummandosRun.State.WON and run.lowest >= floor_soldiers(level, mode):
			break
	return level


## The fewest soldiers the best choices may be left with at any moment: the starting squad, or in
## the harder modes what the gates alone bring it down to; never under MIN_SQUAD. A squad of one or
## two is a coin toss.
static func floor_soldiers(level: SummandosLevel, mode: Mode) -> int:
	var gates_low := level.start_soldiers
	if mode == Mode.EASY:
		return maxi(MIN_SQUAD, gates_low)
	for crowd in _crowd_by_row(level, _gate_sides(level)):
		gates_low = mini(gates_low, crowd)
	return maxi(MIN_SQUAD, gates_low)


static func _draw(mode: Mode, number: int, d: float, seed_value: int, endless_run := false,
		only := {}) -> SummandosLevel:
	var random := RandomNumberGenerator.new()
	random.seed = seed_value
	var expert := mode == Mode.EXPERT
	var level := SummandosLevel.new()
	level.strict = expert
	level.start_soldiers = 5 + random.randi_range(0, 5)
	# Past a rank's last level (endless) the gates stay as hard as there; the waves keep growing.
	var gate_d := minf(d, 1.0)
	var row_count := 6 + number / 3 if expert else 5 + (4 if d > 1.0 else mini(4, number / 6))
	var weapon_row := random.randi_range(2, row_count - 1) if number >= 3 and not expert else -1
	var crowd := level.start_soldiers
	var shrank := false
	var think_left := 1 + int(gate_d * 2.0) if mode == Mode.ADULT else 0
	for i in row_count:
		var row := {"z": 20.0 + i * ROW_GAP}
		# A weapon beside a gate that only takes soldiers would be a free pick: weapon rows grow.
		# Never two in a row, nor on a small squad, where both gates tend to leave the same few.
		var shrink := i > 0 and i != weapon_row and not shrank and crowd >= SHRINK_FROM \
				and random.randf() < SHRINKING_ROWS
		shrank = shrink
		var left := _option_towards(mode, gate_d, crowd, shrink, random, only)
		var right := _option_towards(mode, gate_d, crowd, shrink, random, only)
		for redraw in MAX_DRAWS * 10:
			if _a_real_choice(left.gate, right.gate, crowd):
				break
			right = _option_towards(mode, gate_d, crowd, shrink, random, only)
			if redraw % 10 == 9:
				# Some gates have no fair partner at this crowd (+5 ties ×2 with 5 soldiers): change both.
				left = _option_towards(mode, gate_d, crowd, shrink, random, only)
		if expert or (mode == Mode.ADULT and think_left > 0 and (left.gate.note != "" or left.gate.shown != "") \
				and random.randf() < 0.6):
			row["think"] = true
			think_left -= 1
		crowd = maxi(left.gate.apply(crowd), right.gate.apply(crowd))
		if i == weapon_row:
			var weapon_side := random.randi_range(0, 1)
			if weapon_side == 0:
				left = weapon(2.0 + random.randi_range(0, 1))
			else:
				right = weapon(2.0 + random.randi_range(0, 1))
		row["left"] = left
		row["right"] = right
		level.rows.append(row)
	if mode == Mode.ADULT and not level.rows.any(func(row: Dictionary) -> bool: return row.get("think", false)):
		_think_before_the_last_puzzle(level)
	level.length = 20.0 + row_count * ROW_GAP + 30.0
	level.waves = []
	for i in range(1, row_count, 2):
		level.waves.append({"z": 20.0 + i * ROW_GAP + ROW_GAP * 0.5, "x": random.randf_range(-2.5, 2.5),
			"count": 1, "hp": 1.0 + d})
	var has_boss := number % 5 == 0
	if has_boss:
		level.boss = boss_look(mode, number, endless_run)
	level.waves.append({"z": level.length - 10.0, "x": 0.0, "count": 1, "hp": 1.0, "boss": has_boss,
		"ranged": has_boss and level.boss.model in RANGED_BOSSES})
	_size_waves(level, mode, d)
	return level


## How the boss of level `number` looks: its mode's climb (BOSS_CLIMBS, ENDLESS_CLIMB) from the
## weakest boss to the strongest, colours rotating so no two bosses in a mode share both model and
## colour, and each bigger than the last, up to the size of the ninth.
static func boss_look(mode: Mode, number: int, endless_run := false) -> Dictionary:
	var turn := maxi(0, number / 5 - 1)
	var climb: Array = ENDLESS_CLIMB if endless_run else BOSS_CLIMBS[mode]
	return {
		"model": climb[turn % climb.size()],
		"colour": (turn + turn / climb.size() + mode * 2) % SummandosPalette.BOSS_COLOURS.size(),
		"height": 5.0 + mini(turn, 8) * 0.5,
	}


## Marks the last row showing a puzzle (or the last row) to think, so every Captain level has a pause.
static func _think_before_the_last_puzzle(level: SummandosLevel) -> void:
	for i in range(level.rows.size() - 1, -1, -1):
		for side in [level.rows[i].left, level.rows[i].right]:
			if side.has("gate") and side.gate.shown != "":
				level.rows[i]["think"] = true
				return
	level.rows[-1]["think"] = true


## A gate that grows the crowd, or one that shrinks it when `shrink`: both gates of a row go the
## same way, so the choice is never "the plus one" at a glance.
static func _option_towards(mode: Mode, d: float, crowd: int, shrink: bool,
		random: RandomNumberGenerator, only := {}) -> Dictionary:
	var option := _option(mode, d, crowd, random, only)
	for redraw in MAX_DRAWS:
		if (option.gate.apply(crowd) < crowd) == shrink:
			break
		option = _option(mode, d, crowd, random, only)
	return option


## Two gates make a choice worth thinking about: they leave different crowds, and unless one hides
## its number in a puzzle, they are different operations (+20 against ×2, never +5 against +20).
static func _a_real_choice(left: LilloGate, right: LilloGate, crowd: int) -> bool:
	if LilloGate.better(left, right, crowd) == -1:
		return false
	return left.op != right.op or left.shown != "" or right.shown != ""


## A gate for a mode: easy keeps to + − ×2 ÷2, normal adds percentages and sums to work out,
## adult writes operands as powers, roots and equations, expert as two-step sums.
static func _option(mode: Mode, d: float, crowd: int, random: RandomNumberGenerator, only := {}) -> Dictionary:
	var Op := LilloGate.Op
	var ops := [Op.ADD, Op.ADD, Op.SUBTRACT, Op.MULTIPLY, Op.DIVIDE]
	# A percentage never becomes a puzzle, so Legend (two-step sums everywhere) leaves it out.
	if mode == Mode.NORMAL or mode == Mode.ADULT:
		ops.append(Op.PERCENT)
	if not only.is_empty():
		ops = only.ops
	var op: LilloGate.Op = ops[random.randi_range(0, ops.size() - 1)]
	var value := 0
	match op:
		Op.ADD:
			value = random.randi_range(5, 20 + int(d * 40.0))
		Op.SUBTRACT:
			value = random.randi_range(3, maxi(4, mini(crowd - 1, 10 + int(d * 30.0))))
		Op.MULTIPLY:
			value = 2 if mode == Mode.EASY else random.randi_range(2, 4 + int(d * 2.0))
		Op.DIVIDE:
			value = 2 if mode == Mode.EASY else random.randi_range(2, 4)
		Op.PERCENT:
			# Never 100 %, which leaves the crowd as it was.
			value = [5, 6, 7, 8, 9, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20][random.randi_range(0, 14)] * 10
	var gate := LilloGate.new(op, value)
	var tier := 0
	if not only.is_empty():
		tier = only.tier
	elif mode == Mode.NORMAL and random.randf() < 0.4 + d * 0.5:
		tier = 1
	elif mode == Mode.ADULT:
		tier = 2 if random.randf() < 0.5 + d * 0.4 else 1
	elif mode == Mode.EXPERT:
		tier = 3
	if op != Op.PERCENT and tier > 0:
		var puzzle := LilloMathPuzzle.express(value, tier, random)
		if puzzle.text != str(value):
			gate.shown = puzzle.text
			gate.note = puzzle.note
	return {"gate": gate}


## What share of the soldiers the best choices should still have at the end of a level: the waves
## and the boss take the rest. Lower for later levels and harder modes.
static func keep_share(mode: Mode, d: float) -> float:
	return 0.85 - d * 0.2 - mode * 0.1


## Sizes the waves and the boss from the crowd the best choices bring to each, scaled until those
## choices finish with keep_share() of their soldiers; records what they leave as the reference.
## Enemies get tougher with the level and the mode, so a weapon is worth more than a few soldiers.
static func _size_waves(level: SummandosLevel, mode: Mode, d: float) -> void:
	var enemy_hp := 2.0 + d * 3.0 + mode
	var boss_seconds := minf(BOSS_MAX_SECONDS, 4.0 + d * 2.0 + mode * 0.75)
	var sides := best_sides(level)
	var crowd_at := _crowd_by_row(level, sides)
	var keep := keep_share(mode, d)
	var boss_cost := boss_bite_share(mode) + BOSS_SLAM_SHARE if not level.boss.is_empty() else 0.0
	var goal := maxf(2.0, crowd_at[-1] * keep * (1.0 - boss_cost))
	var lowest := floor_soldiers(level, mode)
	var low := 0.02
	var high := 8.0
	for attempt in 16:
		var scale := sqrt(low * high)
		_scale_waves(level, crowd_at, scale, enemy_hp, boss_seconds, keep, boss_bite_share(mode))
		_fit_boss(level, sides, boss_seconds, boss_bite_share(mode))
		var run := SummandosRun.simulate(level, sides)
		if run.state == SummandosRun.State.WON and run.soldiers >= goal and run.lowest >= lowest:
			low = scale
		else:
			high = scale
	var ease := 1.0
	for step in EASE_STEPS + 1:
		_scale_waves(level, crowd_at, low * ease, enemy_hp, boss_seconds, keep, boss_bite_share(mode))
		_fit_boss(level, sides, boss_seconds, boss_bite_share(mode), ease)
		if forgiven(level, sides) >= FORGIVEN[mode]:
			break
		ease *= EASE_STEP
	sides = best_sides(level)
	level.reference = maxi(1, SummandosRun.simulate(level, sides).soldiers)


## The share of runs that still win when one row's gate is the wrong one and every other row is
## taken as in `sides`; weapon rows are left as they are. 1 for a level without such rows.
static func forgiven(level: SummandosLevel, sides: Array[float]) -> float:
	var tried := 0
	var won := 0
	for i in level.rows.size():
		if level.rows[i].left.has("weapon") or level.rows[i].right.has("weapon"):
			continue
		var slip := sides.duplicate()
		slip[i] = -slip[i]
		tried += 1
		if SummandosRun.simulate(level, slip).state == SummandosRun.State.WON:
			won += 1
	return 1.0 if tried == 0 else won / float(tried)


## The share of the squad reaching a boss that its bite eats over the fight: more in harder modes.
static func boss_bite_share(mode: Mode) -> float:
	return 0.2 + mode * 0.05


## A boss lasts about `boss_seconds` under the fire of the crowd expected to reach it (`keep` of
## the gates' crowd) armed with the level's weapon, so skipping the weapon makes the fight longer;
## its first blow eats BOSS_SLAM_SHARE of that crowd and its bite boss_bite_share() more over the
## fight, so a squad that arrives small can die there. The other waves grow with `scale`. Past MAX_WAVE enemies a wave stops
## growing and its enemies get tougher instead, so the screen never holds more than it can draw.
static func _scale_waves(level: SummandosLevel, crowd_at: Array[int], scale: float, enemy_hp: float,
		boss_seconds: float, keep: float, bite_share: float) -> void:
	for wave in level.waves:
		var crowd := _crowd_before(level, crowd_at, wave.z)
		if wave.get("boss", false):
			crowd = maxi(1, int(crowd * keep))
			wave.count = 1
			wave.hp = maxf(30.0, crowd * SummandosRun.SHOTS_PER_SECOND * boss_seconds * sqrt(_weapon_power(level)))
			wave.bite = maxf(1.0, crowd * bite_share / boss_seconds)
			wave.slam = int(crowd * BOSS_SLAM_SHARE)
			if wave.get("ranged", false):
				wave.burn = maxi(1, int(crowd * 0.04))
		else:
			var wanted := maxf(3.0, crowd * scale)
			wave.count = int(minf(wanted, MAX_WAVE))
			wave.hp = enemy_hp * wanted / wave.count


## Resizes the boss for the squad `sides` actually bring within range of it, with their weapon:
## it then holds out about `boss_seconds` and its blows eat the same shares of that squad, all
## scaled by `ease`.
static func _fit_boss(level: SummandosLevel, sides: Array[float], boss_seconds: float, bite_share: float,
		ease := 1.0) -> void:
	var boss: Dictionary = level.waves[-1]
	if not boss.get("boss", false):
		return
	var run := SummandosRun.new(level)
	run.think_enabled = false
	for i in 30 * 300:
		var front := run.target()
		if run.state != SummandosRun.State.RUNNING or front.get("boss", false):
			break
		run.steer(run.steer_hint(2.0 * sides[mini(run.next_row, sides.size() - 1)]))
		run.step(1.0 / 30.0)
	var arriving := maxi(1, int(run.soldiers * ease))
	boss.hp = maxf(30.0, arriving * SummandosRun.SHOTS_PER_SECOND * run.damage * boss_seconds)
	boss.bite = maxf(1.0, arriving * bite_share / boss_seconds)
	boss.slam = int(arriving * BOSS_SLAM_SHARE)
	if boss.get("ranged", false):
		boss.burn = maxi(1, int(arriving * 0.04))


## The side (-1 left, 1 right) to take at each row: the gate leaving more soldiers, and for a
## weapon row whichever of weapon or gate finishes the level with more soldiers.
static func best_sides(level: SummandosLevel) -> Array[float]:
	var sides := _gate_sides(level)
	var weapon_rows: Array[int] = []
	for i in level.rows.size():
		if level.rows[i].left.has("weapon") or level.rows[i].right.has("weapon"):
			weapon_rows.append(i)
	if weapon_rows.is_empty() or level.waves.is_empty():
		return _on_the_spot(level, sides)
	var with_weapon := _on_the_spot(level, sides.duplicate())
	for i in weapon_rows:
		with_weapon[i] = -sides[i]
	with_weapon = _on_the_spot(level, with_weapon)
	sides = _on_the_spot(level, sides)
	var plain := SummandosRun.simulate(level, sides)
	var armed := SummandosRun.simulate(level, with_weapon)
	return with_weapon if armed.soldiers > plain.soldiers else sides


## `sides` with each gate row re-picked for the soldiers the squad really has when it gets there
## (the waves before it may have changed which gate leaves more); weapon rows are kept.
static func _on_the_spot(level: SummandosLevel, sides: Array[float]) -> Array[float]:
	var picked := sides.duplicate()
	var run := SummandosRun.new(level)
	run.think_enabled = false
	for i in 30 * 300:
		if run.state != SummandosRun.State.RUNNING:
			break
		if run.next_row < level.rows.size():
			var row: Dictionary = level.rows[run.next_row]
			if row.left.has("gate") and row.right.has("gate"):
				var pick := LilloGate.better(row.left.gate, row.right.gate, run.soldiers)
				if pick != -1:
					picked[run.next_row] = -1.0 if pick == 0 else 1.0
		run.steer(run.steer_hint(2.0 * picked[mini(run.next_row, picked.size() - 1)]))
		run.step(1.0 / 30.0)
	return picked


## The side of the gate leaving more soldiers at each row; at a weapon row, the gate.
static func _gate_sides(level: SummandosLevel) -> Array[float]:
	var sides: Array[float] = []
	var crowd := level.start_soldiers
	for row in level.rows:
		if row.left.has("weapon") or row.right.has("weapon"):
			var gate: LilloGate = row.right.gate if row.left.has("weapon") else row.left.gate
			sides.append(1.0 if row.left.has("weapon") else -1.0)
			crowd = gate.apply(crowd)
		else:
			var pick := LilloGate.better(row.left.gate, row.right.gate, crowd)
			sides.append(-1.0 if pick == 0 else 1.0)
			crowd = (row.left.gate if pick == 0 else row.right.gate).apply(crowd)
	return sides


## Soldiers after each row when taking `sides`, ignoring the waves.
static func _crowd_by_row(level: SummandosLevel, sides: Array[float]) -> Array[int]:
	var result: Array[int] = []
	var crowd := level.start_soldiers
	for i in level.rows.size():
		var pick: Dictionary = level.rows[i].left if sides[i] < 0.0 else level.rows[i].right
		if pick.has("gate"):
			crowd = (pick.gate as LilloGate).apply(crowd)
		result.append(crowd)
	return result


## The damage the level's weapons give together; 1 without any.
static func _weapon_power(level: SummandosLevel) -> float:
	var power := 1.0
	for row in level.rows:
		for side in [row.left, row.right]:
			if side.has("weapon"):
				power *= side.weapon
	return power


static func _crowd_before(level: SummandosLevel, crowd_at: Array[int], z: float) -> int:
	var crowd := level.start_soldiers
	for i in level.rows.size():
		if level.rows[i].z < z:
			crowd = crowd_at[i]
	return crowd
