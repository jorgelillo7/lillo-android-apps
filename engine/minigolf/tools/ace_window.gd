## How forgiving each hole is in one shot. Sweeps every direction (1° steps) and power (0.05 steps)
## for shots that hole in one, groups neighbouring hits into windows, and measures from the middle of
## each how far the angle (degrees) and the power can move either way and still drop first time.
## Prints each hole's widest window, widest first: Hole in one's ladder
## (MinigolfCourses.ACE_LADDER) and each ladder hole's `ace` shot come from it. A hole with movers
## is left out: where they stand when a player putts depends on how long the player takes.
##   scripts/godot.sh --headless --path engine/minigolf --script res://tools/ace_window.gd [-- <hole id>…]
extends SceneTree

const SWEEP_ANGLE := 1.0
const SWEEP_POWER := 0.05
const ANGLE_STEP := 0.1
const ANGLE_LIMIT := 15.0
const POWER_STEP := 0.005
const POWER_LIMIT := 0.5


func _initialize() -> void:
	var want := OS.get_cmdline_user_args()
	var rows := []
	for hole in MinigolfCourses.all_holes():
		if not want.is_empty() and not want.has(hole.id):
			continue
		if not hole.movers.is_empty():
			print("%-10s movers: left out" % hole.id)
			continue
		var best := _widest(hole)
		if best.is_empty():
			print("%-10s no hole in one" % hole.id)
			continue
		best.id = hole.id
		rows.append(best)
		print("%-10s %s" % [hole.id, _line(best)])
	rows.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.area > b.area)
	print("\nwidest first:")
	for r in rows:
		print("%-10s %s" % [r.id, _line(r)])
	quit()


func _line(r: Dictionary) -> String:
	return "ace [%.1f, %.3f]  angle %4.1f°  power %.3f%s  area %.3f%s" % [r.angle, r.power, r.angle_width,
		r.power_width, "+ (to full)" if r.full else "", r.area, "" if r.room else "  NO ROOM"]


## The hole's widest one-shot window: {angle, power (its middle), angle_width, power_width, full,
## area}; {} when no shot of the sweep holes in one.
func _widest(hole: MinigolfHole) -> Dictionary:
	var hits := {}
	var powers := int(round((1.0 - SWEEP_POWER) / SWEEP_POWER)) + 1
	for a in int(360.0 / SWEEP_ANGLE):
		for p in powers:
			if _drops(hole, a * SWEEP_ANGLE, SWEEP_POWER + p * SWEEP_POWER):
				hits[Vector2i(a, p)] = true
	var best := {}
	for cluster in _clusters(hits, int(360.0 / SWEEP_ANGLE)):
		var middle := _middle(cluster)
		var found := _window(hole, middle.x * SWEEP_ANGLE, SWEEP_POWER + middle.y * SWEEP_POWER)
		if best.is_empty() or found.area > best.area:
			best = found
	return best


## Connected groups of hits on the sweep's grid, the angle wrapping round at `columns`.
func _clusters(hits: Dictionary, columns: int) -> Array:
	var seen := {}
	var out := []
	for start in hits:
		if seen.has(start):
			continue
		var group := []
		var queue := [start]
		seen[start] = true
		while not queue.is_empty():
			var at: Vector2i = queue.pop_back()
			group.append(at)
			for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				var next := Vector2i(posmod(at.x + d.x, columns), at.y + d.y)
				if hits.has(next) and not seen.has(next):
					seen[next] = true
					queue.append(next)
		out.append(group)
	return out


## The hit of `cluster` with the most hits round it: the middle of the window, not its edge.
func _middle(cluster: Array) -> Vector2i:
	var inside := {}
	for c in cluster:
		inside[c] = true
	var best: Vector2i = cluster[0]
	var most := -1
	for c in cluster:
		var around := 0
		for dx in range(-3, 4):
			for dy in range(-2, 3):
				if inside.has(Vector2i(c.x + dx, c.y + dy)):
					around += 1
		if around > most:
			most = around
			best = c
	return best


func _window(hole: MinigolfHole, angle: float, power: float) -> Dictionary:
	# Re-centred on the angle at the power, then on the power at that angle, a few times over: a
	# window is not a rectangle, and its middle moves as either is centred.
	var centre := angle
	var middle := power
	var left := 0
	var right := 0
	var soft := 0
	var hard := 0
	for i in 3:
		left = _reach(hole, centre, middle, -ANGLE_STEP, 0.0, ANGLE_LIMIT / ANGLE_STEP)
		right = _reach(hole, centre, middle, ANGLE_STEP, 0.0, ANGLE_LIMIT / ANGLE_STEP)
		centre += (right - left) * ANGLE_STEP / 2.0
		soft = _reach(hole, centre, middle, 0.0, -POWER_STEP, POWER_LIMIT / POWER_STEP)
		hard = _reach(hole, centre, middle, 0.0, POWER_STEP, POWER_LIMIT / POWER_STEP)
		middle = clampf(middle + (hard - soft) * POWER_STEP / 2.0, MinigolfSim.MIN_POWER, 1.0)
	left = _reach(hole, centre, middle, -ANGLE_STEP, 0.0, ANGLE_LIMIT / ANGLE_STEP)
	right = _reach(hole, centre, middle, ANGLE_STEP, 0.0, ANGLE_LIMIT / ANGLE_STEP)
	var angle_width := (left + right) * ANGLE_STEP
	var power_width := (soft + hard) * POWER_STEP
	# A window that reaches full power runs on past it: any longer pull is the same shot.
	var full := middle + hard * POWER_STEP >= 1.0 - POWER_STEP / 2.0
	return {"angle": fposmod(centre, 360.0), "power": middle, "angle_width": angle_width, "power_width": power_width,
		"full": full, "area": angle_width * (power_width + (0.1 if full else 0.0)), "room": _room(hole, centre, middle)}


## True when the shot still drops in one off by 1° either way, 0.02 of power either way, or both a
## little: the room Hole in one's ladder asks of each hole (test_modes.gd checks the same).
func _room(hole: MinigolfHole, angle: float, power: float) -> bool:
	for d in [[1.0, 0.0], [-1.0, 0.0], [0.0, 0.02], [0.0, -0.02], [0.7, 0.015], [-0.7, -0.015]]:
		if not _drops(hole, angle + d[0], minf(power + d[1], 1.0)):
			return false
	return true


## Steps of (`d_angle`, `d_power`) from the shot that still hole in one, up to `limit`.
func _reach(hole: MinigolfHole, angle: float, power: float, d_angle: float, d_power: float, limit: float) -> int:
	var n := 0
	while n < int(limit):
		var p := power + d_power * (n + 1)
		if p < MinigolfSim.MIN_POWER or p > 1.0 + POWER_STEP / 2.0:
			return n
		if not _drops(hole, angle + d_angle * (n + 1), minf(p, 1.0)):
			return n
		n += 1
	return n


func _drops(hole: MinigolfHole, angle: float, power: float) -> bool:
	var run := MinigolfSim.replay(hole, [[angle, power]], 60 * 20)
	return run.holed and run.strokes == 1
