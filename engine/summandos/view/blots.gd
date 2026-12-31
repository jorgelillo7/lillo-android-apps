## The waves, drawn as living ink blots. Each wave keeps its blots, which close ranks
## as their front falls; one that falls is squashed flat, bursts into drops and leaves a splat on the ruler
## that soon fades. The run says where and how many there are; the picture brings the fight closer: a wave
## within reach is drawn nearer than it is (drawn_at), and its fallen drop over a moment, still charging,
## where the run counts them at once.
class_name SummandosBlots
extends Node3D

## The most blots on the track at once, and how far ahead of the squad, in metres, a wave shows.
const CAPACITY := 700
const VISIBLE_AHEAD := 70.0
## How tall a blot stands in a big wave, and how much bigger in a small one (COUNTED or fewer).
const SIZE := 0.76
const FEW := 1.35
const COUNTED := Vector2(12, 160)
const SPACING := Vector2(0.52, 0.56)
const WIDTH := 7.2
## How fast a blot takes the place that opens in front of it, a share a second.
const CLOSE_UP := 7.0
## The most that burst in one frame; the rest of a wave's fallen simply go.
const BURSTS := 6
## A wave the squad shoots (within REACH metres) is drawn at NEARER of its distance; from MEET on it stands
## where the run has it.
const REACH := SummandosRun.RANGE
const NEARER := 0.48
const MEET := 48.0
## Seconds a whole wave takes to fall in the picture, at least, and how near the squad none is left standing.
const FALL := 1.1
const LAST := 1.3

var ink: Color
var view: LilloCrowdView
var drops: SummandosBits
var splats: SummandosBits
var flat: SummandosBits
## Wave (its number from the level's start) -> {"at": offsets from the wave, "size": each one's scale,
## "from": where its front is drawn, "away": metres ahead of the squad, "alive": the run's count, "first":
## how many it had, "owed": falls it may still draw}.
var mobs := {}
var burst_at := Vector3.ZERO
var bursts_left := 0
var places := {}


func _init(meshes: Dictionary, palette: Dictionary) -> void:
	ink = palette.ink
	var paint := ShaderMaterial.new()
	paint.shader = preload("res://view/ink.gdshader")
	paint.set_shader_parameter("ink", ink)
	paint.set_shader_parameter("shine", palette.ink_shine)
	view = LilloCrowdView.new(meshes.blot, paint, CAPACITY)
	view.custom_aabb = AABB(Vector3(-10, -1, -1e4), Vector3(20, 4, 2e4))
	add_child(view)
	drops = SummandosBits.solid(meshes.drop, SummandosBits.Solid.TUMBLE, 140, palette)
	splats = SummandosBits.soft(SummandosBits.Soft.SPLAT, 48)
	flat = SummandosBits.solid(meshes.blot, SummandosBits.Solid.SQUASH, 40, palette)
	for each in [splats, drops, flat]:
		add_child(each)


func reset() -> void:
	mobs.clear()
	view.show_points(PackedVector3Array())
	for each: SummandosBits in [drops, splats, flat]:
		each.clear()


## How far ahead of the squad a wave `away` metres off is drawn.
static func drawn_at(away: float) -> float:
	if away >= MEET:
		return away
	if away > REACH:
		return remap(away, REACH, MEET, REACH * NEARER, MEET)
	return maxf(minf(away, 1.0), away * NEARER)


## The front of the wave being shot in the picture, {"at", "wide": metres to each side}, or {} with none in
## reach.
func front() -> Dictionary:
	for key in mobs:
		var mob: Dictionary = mobs[key]
		if mob.away <= REACH * NEARER + 0.1 and not mob.at.is_empty():
			var across: float = mini(mob.columns, mob.at.size()) * SPACING.x * mob.spread
			return {"at": mob.from + Vector3(0, 0.45, 0), "wide": across * 0.5}
	return {}


## Draws the waves of `run` in view. Returns where one was last burst, or Vector3.ZERO.
func draw(run: SummandosRun, delta: float) -> Vector3:
	for each: SummandosBits in [drops, splats, flat]:
		each.pass_time(delta)
	var points := PackedVector3Array()
	var sizes := PackedFloat32Array()
	var first := run.level.waves.size() - run.waves.size()
	burst_at = Vector3.ZERO
	bursts_left = BURSTS
	for w in run.waves.size():
		var wave: Dictionary = run.waves[w]
		if wave.boss or wave.z - run.z > VISIBLE_AHEAD:
			continue
		if not mobs.has(first + w):
			mobs[first + w] = _gather(wave.count)
		var mob: Dictionary = mobs[first + w]
		mob.away = drawn_at(wave.z - run.z)
		mob.from = Vector3(SummandosWorld.world_x(wave.x), 0.0, run.z + mob.away)
		mob.alive = wave.count
	for key in mobs.keys():
		var mob: Dictionary = mobs[key]
		if key < first:
			# Shot down in the run already: what is left of it in the picture charges on.
			mob.alive = 0
			mob.away -= (SummandosRun.SPEED if run.state == SummandosRun.State.RUNNING else 0.0) * NEARER * delta
			mob.from.z = run.z + mob.away
		_fall(mob, run.state == SummandosRun.State.WON, delta)
		if mob.at.is_empty():
			mobs.erase(key)
			continue
		var at: PackedVector3Array = mob.at
		var rows := _places(at.size(), mob.columns, mob.spread)
		var step := 1.0 - exp(-CLOSE_UP * delta)
		for i in at.size():
			at[i] = at[i].lerp(rows[i], step)
			if points.size() < CAPACITY:
				var x := clampf(mob.from.x + at[i].x, -SummandosWorld.TRACK_WIDTH * 0.5 + 0.35, SummandosWorld.TRACK_WIDTH * 0.5 - 0.35)
				points.append(Vector3(x, 0.02, mob.from.z + at[i].z))
				sizes.append(mob.size[i])
		mob.at = at
	view.show_points(points, sizes)
	return burst_at


## Lets those of `mob` the run counts as fallen drop, a few at a time, or all `at_once`.
func _fall(mob: Dictionary, at_once: bool, delta: float) -> void:
	var at: PackedVector3Array = mob.at
	var size: PackedFloat32Array = mob.size
	mob.owed = mob.owed + mob.first / FALL * delta * (3.0 if mob.away < LAST * 2.0 else 1.0)
	if at_once or mob.away < LAST:
		mob.owed = at.size()
	while at.size() > mob.alive and mob.owed >= 1.0:
		mob.owed -= 1.0
		# One of the front rows falls.
		var i := randi() % mini(at.size(), mini(14, 2 * mob.columns))
		if bursts_left > 0:
			bursts_left -= 1
			burst_at = mob.from + at[i]
			_burst(burst_at, size[i])
		# Those behind him step forward, one row each.
		var last := at.size() - 1
		while i < last:
			var next: int = i + mob.columns if i + mob.columns <= last else last
			at[i] = at[next]
			size[i] = size[next]
			i = next
		at.resize(last)
		size.resize(last)
	mob.owed = minf(mob.owed, 1.0 + mob.first * 0.05)
	mob.at = at
	mob.size = size


func _gather(count: int) -> Dictionary:
	var spread := lerpf(FEW, 1.0, smoothstep(COUNTED.x, COUNTED.y, count))
	var size := PackedFloat32Array()
	for i in count:
		size.append(SIZE / 0.87 * spread * randf_range(0.86, 1.14))
	var columns := clampi(ceili(sqrt(count * 0.8)), 1, int(WIDTH / (SPACING.x * spread)))
	return {"at": _places(count, columns, spread).duplicate(), "size": size, "spread": spread, "columns": columns, "from": Vector3.ZERO,
		"away": VISIBLE_AHEAD, "alive": count, "first": count, "owed": 0.0}


## Where `count` blots stand behind their wave's front, in loose rows of `columns`.
func _places(count: int, columns: int, spread: float) -> PackedVector3Array:
	var key := Vector3(count, columns, spread)
	if not places.has(key):
		if places.size() > 64:
			places.clear()
		var rows := PackedVector3Array()
		for i in count:
			var row := i / columns
			var x := i % columns - (columns - 1) * 0.5 + (0.25 if row % 2 else -0.25)
			# The same nudge for the same place whatever the count, so nobody jumps when one falls.
			rows.append(Vector3(x * SPACING.x + 0.13 * sin(i * 12.9), 0.0, row * SPACING.y + 0.13 * sin(i * 78.2)) * spread)
		places[key] = rows
	return places[key]


func _burst(at: Vector3, size: float) -> void:
	flat.throw(at, Vector3.ZERO, size, 0.16, ink)
	splats.throw(Vector3(at.x, 0.02 + 0.0004 * (splats.thrown % 40), at.z), Vector3.ZERO, size * randf_range(1.5, 2.3), 1.3, ink)
	for i in 4:
		var out := Vector3(randf_range(-1, 1), randf_range(0.9, 1.6), randf_range(-1, 1)) * 3.0
		drops.throw(at + Vector3(0, 0.35, 0), out, randf_range(0.12, 0.27), randf_range(0.4, 0.6), ink, 15.0, 5.0)
