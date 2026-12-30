## The waves drawn as living ink blots instead of skeletons. Each wave keeps its blots, which close ranks
## as their front falls; one that falls is squashed flat, bursts into drops and leaves a splat on the ruler
## that soon fades. Where and how many there are is always the run's.
class_name SummandosBlots
extends Node3D

## How tall a blot stands in a big wave, and how much bigger in a small one (COUNTED or fewer).
const SIZE := 0.62
const FEW := 1.35
const COUNTED := Vector2(12, 160)
const SPACING := Vector2(0.47, 0.5)
const WIDTH := 7.2
## How fast a blot takes the place that opens in front of it, a share a second.
const CLOSE_UP := 7.0
## The most that burst in one frame; the rest of a wave's fallen simply go.
const BURSTS := 4

var ink: Color
var view: LilloCrowdView
var drops: SummandosBits
var splats: SummandosBits
var flat: SummandosBits
## Wave (its number from the level's start) -> {"at": offsets from the wave, "size": each one's scale}.
var mobs := {}
var places := {}


func _init(meshes: Dictionary, palette: Dictionary) -> void:
	ink = palette.ink
	var paint := ShaderMaterial.new()
	paint.shader = preload("res://view/ink.gdshader")
	paint.set_shader_parameter("ink", ink)
	paint.set_shader_parameter("shine", palette.ink_shine)
	view = LilloCrowdView.new(meshes.blot, paint, SummandosWorld.ENEMY_CAPACITY)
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


## Draws the waves of `run` in view. Returns where one was last burst, or Vector3.ZERO.
func draw(run: SummandosRun, delta: float) -> Vector3:
	for each: SummandosBits in [drops, splats, flat]:
		each.pass_time(delta)
	var points := PackedVector3Array()
	var sizes := PackedFloat32Array()
	var first := run.level.waves.size() - run.waves.size()
	var left := BURSTS
	var burst := Vector3.ZERO
	for gone in mobs.keys():
		if gone < first:
			for i in mini(left, mobs[gone].at.size()):
				burst = mobs[gone].from + mobs[gone].at[i]
				_burst(burst, mobs[gone].size[i])
			left = maxi(0, left - mobs[gone].at.size())
			mobs.erase(gone)
	for w in run.waves.size():
		var wave: Dictionary = run.waves[w]
		if wave.boss or wave.z - run.z > SummandosWorld.VISIBLE_AHEAD:
			continue
		if not mobs.has(first + w):
			mobs[first + w] = _gather(wave.count)
		var mob: Dictionary = mobs[first + w]
		mob.from = Vector3(SummandosWorld.world_x(wave.x), 0.0, wave.z)
		var at: PackedVector3Array = mob.at
		var size: PackedFloat32Array = mob.size
		while at.size() > wave.count:
			# One of the front rows falls.
			var i := randi() % mini(at.size(), mini(14, 2 * mob.columns))
			if left > 0:
				left -= 1
				burst = mob.from + at[i]
				_burst(burst, size[i])
			# Those behind him step forward, one row each.
			var last := at.size() - 1
			while i < last:
				var next: int = i + mob.columns if i + mob.columns <= last else last
				at[i] = at[next]
				size[i] = size[next]
				i = next
			at.resize(last)
			size.resize(last)
		var rows := _places(wave.count, mob.columns, mob.spread)
		var step := 1.0 - exp(-CLOSE_UP * delta)
		for i in at.size():
			at[i] = at[i].lerp(rows[i], step)
			if points.size() < SummandosWorld.ENEMY_CAPACITY:
				var x := clampf(mob.from.x + at[i].x, -SummandosWorld.TRACK_WIDTH * 0.5 + 0.35, SummandosWorld.TRACK_WIDTH * 0.5 - 0.35)
				points.append(Vector3(x, 0.02, mob.from.z + at[i].z))
				sizes.append(size[i])
		mob.at = at
		mob.size = size
	view.show_points(points, sizes)
	return burst


func _gather(count: int) -> Dictionary:
	var spread := lerpf(FEW, 1.0, smoothstep(COUNTED.x, COUNTED.y, count))
	var size := PackedFloat32Array()
	for i in count:
		size.append(SIZE / 0.87 * spread * randf_range(0.86, 1.14))
	var columns := clampi(ceili(sqrt(count * 0.8)), 1, int(WIDTH / (SPACING.x * spread)))
	return {"at": _places(count, columns, spread).duplicate(), "size": size, "spread": spread, "columns": columns, "from": Vector3.ZERO}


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
