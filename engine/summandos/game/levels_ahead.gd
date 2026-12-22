## Generates levels on a worker thread before they are played and keeps them, so starting a level
## (or playing it again) never waits on SummandosLevel.generate, which simulates the level many
## times over. Call finish() before letting go of it.
class_name SummandosLevelsAhead
extends RefCounted

var _levels := {}
var _tasks := {}


## Starts generating level `number` of `mode` (SummandosLevel.ENDLESS for the endless run,
## SummandosLevel.DAILY with the day for the daily level) in the
## background, unless it is already there.
func prepare(mode: int, number: int) -> void:
	if number < 1 or (mode >= 0 and number > SummandosLevel.level_count(mode as SummandosLevel.Mode)):
		return
	var key := _key(mode, number)
	if _levels.has(key):
		return
	var box: Array[SummandosLevel] = []
	_levels[key] = box
	_tasks[key] = WorkerThreadPool.add_task(func() -> void: box.append(SummandosLevel.make(mode, number)))


## Level `number` of `mode`, waiting for it if it is still being generated.
func take(mode: int, number: int) -> SummandosLevel:
	prepare(mode, number)
	var key := _key(mode, number)
	if _tasks.has(key):
		WorkerThreadPool.wait_for_task_completion(_tasks[key])
		_tasks.erase(key)
	return _levels[key][0]


## Whether take() would return level `number` of `mode` at once.
func ready(mode: int, number: int) -> bool:
	var key := _key(mode, number)
	return _levels.has(key) and (not _tasks.has(key) or WorkerThreadPool.is_task_completed(_tasks[key]))


## Waits for every level still being generated.
func finish() -> void:
	for key in _tasks:
		WorkerThreadPool.wait_for_task_completion(_tasks[key])
	_tasks.clear()


func _key(mode: int, number: int) -> String:
	return "%d-%d" % [mode, number]
