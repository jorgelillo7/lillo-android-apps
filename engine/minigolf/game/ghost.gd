## A ball's path as a ghost: its position ten times a second, kept to 5 cm, written as small steps
## from one sample to the next. Played back as recorded; nothing is simulated again.
class_name MinigolfGhost
extends RefCounted

## One sample every this many ticks (ten a second).
const EVERY := 6
const STEP := 0.05
## A step that does not fit in a signed byte is written as an escape and a full 16-bit value.
const ESCAPE := -128
const MAX_SAMPLES := 1200

var points: PackedVector3Array = PackedVector3Array()
var _falls := 0


func record(position: Vector3) -> void:
	if points.size() < MAX_SAMPLES:
		points.append(position)


## Records `sim`'s ball when a sample is due: from the first shot, on the clock's ticks. After a fall
## it waits the penalty where the ball came back, so the ghost arrives at the time its run is worth.
func follow(sim: MinigolfSim) -> void:
	while _falls < sim.falls:
		_falls += 1
		@warning_ignore("integer_division")
		for i in MinigolfSim.PENALTY_TICKS / EVERY:
			record(sim.position)
	if sim.start_tick >= 0 and sim.elapsed() % EVERY == 0:
		record(sim.position)


## Where the ghost is `tick` ticks after its first shot, between its samples.
func at(tick: float) -> Vector3:
	if points.is_empty():
		return Vector3.ZERO
	var f := tick / EVERY
	var i := clampi(floori(f), 0, points.size() - 1)
	if i >= points.size() - 1:
		return points[points.size() - 1]
	return points[i].lerp(points[i + 1], f - i)


func finished(tick: float) -> bool:
	return tick / EVERY >= points.size() - 1


## The path as bytes: sample count (u16), then per sample dx, dy, dz in 5 cm steps.
func encode() -> PackedByteArray:
	var out := PackedByteArray()
	out.resize(2)
	out.encode_u16(0, points.size())
	var last := Vector3i.ZERO
	for p in points:
		var q := Vector3i(roundi(p.x / STEP), roundi(p.y / STEP), roundi(p.z / STEP))
		for axis in 3:
			_put(out, q[axis] - last[axis])
		last = q
	return out


static func _put(out: PackedByteArray, d: int) -> void:
	if d > ESCAPE and d < 128:
		out.append(d & 0xFF)
	else:
		out.append(ESCAPE & 0xFF)
		var at := out.size()
		out.resize(at + 2)
		out.encode_s16(at, clampi(d, -32768, 32767))


## The ghost in `bytes` from `offset`, and where it ended: {ghost, next}; {} if the bytes are cut
## short, hold no sample or more samples than a ghost may.
static func decode(bytes: PackedByteArray, offset := 0) -> Dictionary:
	if offset + 2 > bytes.size():
		return {}
	var count := bytes.decode_u16(offset)
	if count == 0 or count > MAX_SAMPLES:
		return {}
	var at := offset + 2
	var ghost := MinigolfGhost.new()
	var q := Vector3i.ZERO
	for i in count:
		for axis in 3:
			if at >= bytes.size():
				return {}
			var d := bytes.decode_s8(at)
			at += 1
			if d == ESCAPE:
				if at + 2 > bytes.size():
					return {}
				d = bytes.decode_s16(at)
				at += 2
			q[axis] += d
		ghost.points.append(Vector3(q) * STEP)
	return {"ghost": ghost, "next": at}


## True when every sample lies within `area` (x, z in metres) grown by `margin` metres, and
## between `low` and `high` in height.
func inside(area: Rect2, low: float, high: float, margin := 1.0) -> bool:
	var grown := area.grow(margin)
	for p in points:
		if not grown.has_point(Vector2(p.x, p.z)) or p.y < low or p.y > high:
			return false
	return true
