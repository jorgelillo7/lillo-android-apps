## The first play of Recruit level 1 teaches the game's two verbs, one at a time: steer through
## the gate that gives more, then stand in front of a wave to shoot it. Once that first play is
## over (won or lost) the save remembers it and the hints never show again.
class_name SummandosTutorial
extends RefCounted

enum Hint { NONE, STEER, AIM }

const SAVED := "tutorial_done"
## Where the squad stands to take a gate, as the run's x (screen-side).
const GATE_X := 2.5
## How close the next row may be while the aim hint shows: nearer, steering for it comes first.
const GATE_FIRST := 8.0


## True when this run is the first play of Recruit level 1: never finished before, and no stars on
## it (a player from before the hints existed has some).
static func wanted(mode: int, number: int, path := LilloSettings.PATH) -> bool:
	return mode == SummandosLevel.Mode.EASY and number == 1 and not LilloSettings.read(SAVED, false, path) \
		and SummandosProgress.stars(SummandosLevel.Mode.EASY, 1, path) == 0


## Remembers that the first play is over.
static func finish(path := LilloSettings.PATH) -> void:
	LilloSettings.write(SAVED, true, path)


## What to teach at this moment of `run`: {"hint": Hint, "x": where to steer, as the run's x}.
## STEER until the first row is taken, pointing at its better gate; then AIM while the first wave
## is alive and near, pointing at its lane; then NONE.
static func hint(run: SummandosRun) -> Dictionary:
	var level := run.level
	if run.next_row == 0 and not level.rows.is_empty():
		var row: Dictionary = level.rows[0]
		var better := LilloGate.better(row.left.gate, row.right.gate, run.soldiers)
		return {"hint": Hint.STEER, "x": -GATE_X if better == 0 else GATE_X}
	var first_alive: bool = not run.waves.is_empty() and run.waves.size() == level.waves.size() \
		and not run.waves[0].boss
	var gate_near: bool = run.next_row < level.rows.size() and level.rows[run.next_row].z - run.z < GATE_FIRST
	if first_alive and run.waves[0].z - run.z <= SummandosRun.WAKE_DISTANCE and not gate_near:
		return {"hint": Hint.AIM, "x": float(run.waves[0].x)}
	return {"hint": Hint.NONE, "x": 0.0}
