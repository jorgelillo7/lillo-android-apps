## Finds a reference run for holes: a greedy search over angles and powers, shot after shot,
## scored by the distance left to the cup along the track, keeping only runs that still hole out
## when every shot is nudged (so a last-bit difference between CPUs cannot break them). Prints a
## `solution` and medal times to paste into game/courses.gd.
##   scripts/godot.sh --headless --path engine/minigolf --script res://tools/solve.gd -- <hole id>|all
extends SceneTree

const NUDGES := [[0.15, 0.0], [-0.15, 0.0], [0.0, 0.006], [0.0, -0.006]]

var _distance := {}


func _initialize() -> void:
	var want := "all"
	for arg in OS.get_cmdline_user_args():
		want = arg
	for hole in MinigolfCourses.all_holes():
		if want == "all" or hole.id == want:
			_solve(hole)
	quit()


func _solve(hole: MinigolfHole) -> void:
	_distance = _cup_distances(hole)
	var shots := []
	var started := Time.get_ticks_msec()
	for depth in 5:
		var best := _best_shot(hole, shots)
		if best.is_empty():
			break
		shots.append(best.shot)
		if best.holed:
			var result := MinigolfSim.replay(hole, shots)
			var robust := _robust(hole, shots)
			var medals := MinigolfScore.medals_for(result.ticks, shots.size())
			print("%s solution=%s ticks=%d robust=%s medals=%s (%d s)" % [hole.id,
				JSON.stringify(shots), result.ticks, robust, medals, (Time.get_ticks_msec() - started) / 1000])
			return
	print("%s NO SOLUTION, best=%s" % [hole.id, JSON.stringify(shots)])


func _best_shot(hole: MinigolfHole, before: Array) -> Dictionary:
	var best := {}
	var best_score := INF
	var candidates := []
	for a in range(0, 360, 4):
		for p in range(2, 21):
			candidates.append([float(a), p * 0.05])
	for round_number in 2:
		for shot in candidates:
			var run := before + [shot]
			var r := MinigolfSim.replay(hole, run)
			var score := _score(hole, r)
			if r.holed and not _robust(hole, run):
				score += 3.0
			if score < best_score:
				best_score = score
				best = {"shot": shot, "holed": r.holed and _robust(hole, run)}
		if best.is_empty():
			return best
		candidates = []
		for da in range(-8, 9):
			for dp in range(-6, 7):
				candidates.append([snappedf(best.shot[0] + da * 0.5, 0.1), snappedf(clampf(best.shot[1] + dp * 0.01, 0.05, 1.0), 0.001)])
	return best


func _score(hole: MinigolfHole, r: Dictionary) -> float:
	if r.holed:
		return r.ticks / 600.0
	var key := Vector2i(floori(r.end.x / MinigolfHole.CELL), floori(r.end.z / MinigolfHole.CELL))
	var cup := hole.to_world(hole.cup)
	var steps: float = _distance.get(key, 99)
	return 2.0 + steps * 2.0 + Vector2(r.end.x - cup.x, r.end.z - cup.z).length() * 0.3 + r.falls * 5.0 + r.ticks / 600.0


func _robust(hole: MinigolfHole, run: Array) -> bool:
	for n in NUDGES:
		var nudged := []
		for shot in run:
			nudged.append([shot[0] + n[0], shot[1] + n[1]] + (shot.slice(2) if shot.size() > 2 else []))
		if not MinigolfSim.replay(hole, nudged).holed:
			return false
	return true


func _cup_distances(hole: MinigolfHole) -> Dictionary:
	var start := Vector2i(floori(hole.cup.x), floori(hole.cup.y))
	var dist := {start: 0}
	var queue := [start]
	while not queue.is_empty():
		var at: Vector2i = queue.pop_front()
		for d in MinigolfHole.DIRS.values():
			var next: Vector2i = at + d
			if hole.cells.has(next) and not dist.has(next):
				dist[next] = dist[at] + 1
				queue.append(next)
	return dist
