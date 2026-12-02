## Made-up friends' runs for screenshots and the stress run: each plays a hole's reference shots,
## a little off, and its ghost is recorded as a real run's would be.
class_name MinigolfDemo
extends RefCounted

const FRIENDS := [["Lola", 0, 1], ["Paco", 2, 3], ["Abuela Mari", 4, 2], ["Iker", 6, 4], ["Nerea", 8, 5],
	["Toni", 10, 1], ["Sara", 5, 3], ["Dani", 9, 2]]


## A run of `shots` on `hole` with its ghost: {ticks, strokes, ghost, holed}.
static func play(hole: MinigolfHole, shots: Array, aim_pause := 0) -> Dictionary:
	var sim := MinigolfSim.new(hole)
	var ghost := MinigolfGhost.new()
	var next := 0
	var waited := 0
	while sim.tick < 60 * 60 and not sim.holed:
		if sim.tick % MinigolfGhost.EVERY == 0:
			ghost.record(sim.position)
		if next < shots.size() and sim.ready():
			var shot: Array = shots[next]
			if waited >= (int(shot[2]) if shot.size() > 2 else 0) + aim_pause:
				sim.shoot(float(shot[0]), float(shot[1]))
				next += 1
				waited = 0
			else:
				waited += 1
		elif next >= shots.size() and sim.at_rest:
			break
		sim.step()
	ghost.record(sim.position)
	return {"ticks": sim.clock(), "strokes": sim.strokes, "ghost": ghost, "holed": sim.holed}


## Code of friend `index`'s run of `day`'s round: the reference shots after a pause that grows
## with the index, so the friends finish apart.
static func friend_code(index: int, day: int) -> String:
	var f: Array = FRIENDS[index % FRIENDS.size()]
	var holes := []
	for id in MinigolfDaily.round_of(day):
		var hole := MinigolfCourses.by_id(id)
		var run := play(hole, hole.solution, 40 + index * 23)
		holes.append({"hole": id, "ticks": run.ticks, "strokes": run.strokes, "ghost": run.ghost})
	return MinigolfShareCode.encode({"day": day, "id": 1000 + index, "name": f[0], "avatar": f[1], "ball": f[2],
		"holes": holes})
