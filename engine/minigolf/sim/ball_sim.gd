## The ball on one hole, stepped at a fixed 60 ticks a second (four substeps each) without the
## engine's physics: it rolls on the hole's height field with a steady felt-like resistance per
## surface, banks off rails, bumpers and movers, flies off drops and lips, drops into the cup below
## a capture speed and goes back to its last shot with a time penalty when it leaves the island.
## Pure and headless: the same shots give the same result on the same build, and tests run it
## faster than real time. Events of the last step are in `events`.
class_name MinigolfSim
extends RefCounted

const TICKS := 60
const SUBSTEPS := 4
const RADIUS := 0.17
const GRAVITY := 9.8
## A rolling ball feels 5/7 of the slope's pull (part of it goes into spinning).
const ROLLING_PULL := 5.0 / 7.0
const MAX_SPEED := 11.0
const MIN_POWER := 0.04
## Deceleration on each surface, m/s².
const RESISTANCE := {"grass": 1.25, "sand": 5.0, "ice": 0.3}
## Below this speed the felt grips harder, so a ball settles instead of creeping.
const SETTLE_SPEED := 0.8
const SETTLE_EXTRA := 0.9
const BOOST := 9.0
const BOOST_TOP := 9.5
## Shoot again as soon as the ball is this slow.
const READY_SPEED := 0.3
const REST_SPEED := 0.05
## A ball that rolls less than this far (metres) in this many ticks is held where it is: no longer
## moving, though not at rest, since a slope and a boost strip push it from both sides.
const STALL_REACH := 0.01
const STALL_TICKS := 60
const CUP_RADIUS := 0.27
const CAPTURE_SPEED := 2.6
const LIP_TURN := 0.35
const RAIL_BOUNCE := 0.72
const RAIL_GRIP := 0.96
const BUMPER_KICK := 3.5
const PENALTY_TICKS := 120
const FALL_DEPTH := 3.0

var hole: MinigolfHole
var position := Vector3.ZERO
var velocity := Vector3.ZERO
var grounded := true
var at_rest := true
var holed := false
## Ticks since the hole began; movers read it, so they stand at the same place for everybody.
var tick := 0
## The tick of the first shot, -1 before it: the clock starts there.
var start_tick := -1
var penalty_ticks := 0
var strokes := 0
var falls := 0
## Where the ball was shot from last: where it comes back after leaving the island.
var last_rest := Vector3.ZERO
var events: Array = []
## The day's rules (MinigolfTwist.rules): every surface's resistance is multiplied by
## `resistance`, and the cup takes a ball within `cup_radius`.
var resistance := 1.0
var cup_radius := CUP_RADIUS
var _lipped := false
var _sub := 0
var _held_at := Vector3.INF
var _held_ticks := 0


func _init(on_hole: MinigolfHole, rules := {}) -> void:
	hole = on_hole
	resistance = float(rules.get("resistance", 1.0))
	cup_radius = float(rules.get("cup_radius", CUP_RADIUS))
	var tee := hole.to_world(hole.tee)
	position = tee + Vector3(0, RADIUS, 0)
	last_rest = position


## The time on the clock in ticks: ticks since the first shot plus penalties; 0 before it.
func clock() -> int:
	return elapsed() + penalty_ticks


## Ticks since the first shot, 0 before it: what ghosts are recorded and played on.
func elapsed() -> int:
	return tick - start_tick if start_tick >= 0 else 0


func ready() -> bool:
	return not holed and grounded and Vector2(velocity.x, velocity.z).length() < READY_SPEED


## Hits the ball towards `angle_deg` (0 along +x, 90 along +z) with `power` from 0 to 1. False
## when the ball is not ready.
func shoot(angle_deg: float, power: float) -> bool:
	if not ready():
		return false
	var speed := MAX_SPEED * clampf(maxf(power, MIN_POWER), 0.0, 1.0)
	var a := deg_to_rad(angle_deg)
	velocity = Vector3(cos(a), 0.0, sin(a)) * speed
	last_rest = position
	if start_tick < 0:
		start_tick = tick
	strokes += 1
	at_rest = false
	_held_at = Vector3.INF
	events.append({"type": "shot", "power": power})
	return true


## One tick. Returns the events it raised ("rail", "bumper", "lip", "land", "holed", "off",
## "ready", "rest", "stalled").
func step() -> Array:
	events = [] if events.is_empty() or events[0].type != "shot" else [events[0]]
	if holed:
		return events
	var was_ready := ready()
	var dt := 1.0 / (TICKS * SUBSTEPS)
	if not at_rest or not grounded:
		for i in SUBSTEPS:
			_sub = i
			_substep(dt)
			if holed or events.any(func(e: Dictionary) -> bool: return e.type == "off"):
				break
	else:
		_movers_push(dt)
	tick += 1
	if not holed:
		_settle()
		_watch_stall()
		if not was_ready and ready():
			events.append({"type": "ready"})
	return events


func _time() -> float:
	return tick + float(_sub) / SUBSTEPS


func _substep(dt: float) -> void:
	var ground := hole.height_at(position.x, position.z)
	if grounded and (is_nan(ground) or position.y - RADIUS > ground + 0.03):
		grounded = false
	if grounded:
		_roll(dt, ground)
	else:
		velocity.y -= GRAVITY * dt
		position += velocity * dt
		if not is_nan(ground) and position.y - RADIUS <= ground and velocity.y <= 0.0:
			var fall := -velocity.y
			position.y = ground + RADIUS
			velocity.y = 0.0
			grounded = true
			velocity.x *= 0.92
			velocity.z *= 0.92
			events.append({"type": "land", "speed": fall})
	_collide()
	_cup()
	if position.y < hole.lowest_level() * MinigolfHole.LEVEL - FALL_DEPTH:
		_fall_off()


func _roll(dt: float, ground: float) -> void:
	var cell := hole.cell_at(position.x, position.z)
	var flat := Vector2(velocity.x, velocity.z)
	var slope := hole.gradient_at(position.x, position.z)
	flat -= slope * GRAVITY * ROLLING_PULL * dt
	if cell.get("boost", "") != "":
		var push := Vector2(MinigolfHole.DIRS[cell.boost])
		if flat.dot(push) < BOOST_TOP:
			flat += push * BOOST * dt
	var resist: float = RESISTANCE.get(cell.get("surface", "grass"), RESISTANCE.grass) * resistance
	if flat.length() < SETTLE_SPEED and slope == Vector2.ZERO:
		resist += SETTLE_EXTRA
	var speed := flat.length()
	if speed > 0.0:
		flat = flat * maxf(speed - resist * dt, 0.0) / speed
	var before := position
	position.x += flat.x * dt
	position.z += flat.y * dt
	var next := hole.height_at(position.x, position.z)
	# Following the surface: the vertical speed is what carries the ball off a lip or a drop.
	var climb := flat.dot(slope)
	velocity = Vector3(flat.x, climb, flat.y)
	if is_nan(next) or next < ground - 0.03:
		position.y = before.y + climb * dt
		grounded = false
	else:
		position.y = next + RADIUS


func _collide() -> void:
	var bottom := position.y - RADIUS
	for i in hole.walls_near(position.x, position.z):
		var w: Dictionary = hole.walls[i]
		if bottom >= w.top - 0.02 or position.y + RADIUS < w.bottom:
			continue
		_bounce_segment(w.a, w.b, w.half, Vector2.ZERO, 0.0, Vector2.ZERO, RAIL_BOUNCE, "rail" if w.kind != "wall" else "wall")
	for b in hole.bumpers:
		var centre := Vector2(b[0], b[1]) * MinigolfHole.CELL
		var reach := float(b[2]) * MinigolfHole.CELL + RADIUS
		var off := Vector2(position.x, position.z) - centre
		if off.length() < reach and off.length() > 0.0:
			var n := off.normalized()
			var p2 := centre + n * reach
			position.x = p2.x
			position.z = p2.y
			var v := Vector2(velocity.x, velocity.z)
			var into := v.dot(n)
			if into < 0.0:
				v -= n * into * 2.0
				v += n * maxf(0.0, BUMPER_KICK - v.dot(n))
				velocity.x = v.x
				velocity.z = v.y
				events.append({"type": "bumper", "speed": v.length()})
	for m in hole.movers:
		for blade in mover_segments(m, _time()):
			_bounce_segment(blade[0], blade[1], 0.1, blade[2], blade[3], blade[4], 0.8, "mover")


## Pushes the ball out of a segment of half-thickness `half` moving at `moving` and bounces it.
## A turning segment (`spin` rad/s round `centre`) moves at the contact point too.
func _bounce_segment(a: Vector2, b: Vector2, half: float, moving: Vector2, spin: float, centre: Vector2,
		bounce: float, kind: String) -> void:
	var p := Vector2(position.x, position.z)
	var closest := Geometry2D.get_closest_point_to_segment(p, a, b)
	var off := p - closest
	var d := off.length()
	var reach := RADIUS + half
	if d >= reach:
		return
	var n: Vector2
	if d > 0.000001:
		n = off / d
	else:
		n = (b - a).orthogonal().normalized()
	p = closest + n * reach
	position.x = p.x
	position.z = p.y
	if spin != 0.0:
		moving += (closest - centre).orthogonal() * -spin
	var v := Vector2(velocity.x, velocity.z)
	var relative := v - moving
	var into := relative.dot(n)
	if into < 0.0:
		var tangent := relative - n * into
		relative = tangent * RAIL_GRIP - n * into * bounce
		v = relative + moving
		velocity.x = v.x
		velocity.z = v.y
		at_rest = false
		events.append({"type": kind, "speed": -into})


## The blades of a mover at time `t` in ticks: [[a, b, velocity, spin, centre]] in metres.
## windmill: {at, length, blades, period, phase, turn (1, or -1 for the other way round)} turns
## round `at`; gate: {at, to, width, period, phase} slides a bar of `width` across between `at`
## and `to`.
static func mover_segments(m: Dictionary, t: float) -> Array:
	var centre := Vector2(m.at[0], m.at[1]) * MinigolfHole.CELL
	var period := float(m.get("period", 240))
	var phase := float(m.get("phase", 0.0))
	var out := []
	if m.kind == "windmill":
		var length := float(m.get("length", 0.8)) * MinigolfHole.CELL
		var count := int(m.get("blades", 2))
		var turn := float(m.get("turn", 1.0))
		var spin := turn * TAU * TICKS / period
		for i in count:
			var angle := turn * TAU * (t / period + phase + float(i) / count / 2.0)
			var d := Vector2(cos(angle), sin(angle))
			# Each blade crosses the hub: it reaches out on both sides.
			out.append([centre - d * length, centre + d * length, Vector2.ZERO, spin, centre])
	else:
		var to := Vector2(m.to[0], m.to[1]) * MinigolfHole.CELL
		var s := 0.5 - 0.5 * cos(TAU * (t / period + phase))
		var speed := 0.5 * sin(TAU * (t / period + phase)) * TAU * TICKS / period
		var middle := centre.lerp(to, s)
		var across := (to - centre).orthogonal().normalized() * float(m.get("width", 0.4)) * MinigolfHole.CELL
		out.append([middle - across, middle + across, (to - centre) * speed, 0.0, Vector2.ZERO])
	return out


## A resting ball is still swept by a mover.
func _movers_push(dt: float) -> void:
	if hole.movers.is_empty():
		return
	for i in SUBSTEPS:
		_sub = i
		var before := velocity
		_collide()
		if velocity != before:
			at_rest = false
			_substep(dt)


func _cup() -> void:
	if not grounded:
		return
	var centre := hole.to_world(hole.cup)
	var off := Vector2(position.x - centre.x, position.z - centre.z)
	if off.length() >= cup_radius:
		_lipped = false
		return
	var v := Vector2(velocity.x, velocity.z)
	if v.length() < CAPTURE_SPEED:
		holed = true
		velocity = Vector3.ZERO
		position = centre + Vector3(0, RADIUS, 0)
		events.append({"type": "holed", "tick": tick})
	elif not _lipped:
		_lipped = true
		var side := signf(v.orthogonal().dot(off))
		side = 1.0 if side == 0.0 else side
		v = v.rotated(-side * LIP_TURN * (1.0 - off.length() / cup_radius)) * 0.85
		velocity.x = v.x
		velocity.z = v.y
		events.append({"type": "lip"})


func _fall_off() -> void:
	position = last_rest
	velocity = Vector3.ZERO
	grounded = true
	at_rest = true
	penalty_ticks += PENALTY_TICKS
	falls += 1
	events.append({"type": "off"})


func _settle() -> void:
	if not grounded or at_rest:
		return
	var flat := Vector2(velocity.x, velocity.z)
	var cell := hole.cell_at(position.x, position.z)
	# A ball never rests on a slope: it rolls back down what it cannot climb.
	var on_slope := hole.gradient_at(position.x, position.z) != Vector2.ZERO
	if flat.length() < REST_SPEED and not on_slope and cell.get("boost", "") == "":
		velocity = Vector3.ZERO
		at_rest = true
		events.append({"type": "rest"})


## Raises "stalled" once when the ball is held in place without resting. It only watches: the ball
## goes on exactly as before, so a shot lands where it does on every version of the game.
func _watch_stall() -> void:
	if at_rest or not grounded or position.distance_to(_held_at) > STALL_REACH:
		_held_at = position
		_held_ticks = 0
		return
	_held_ticks += 1
	if _held_ticks == STALL_TICKS:
		events.append({"type": "stalled"})


## Plays `shots` ([angle, power] or [angle, power, wait ticks]) each as soon as the ball is ready,
## for at most `limit` ticks under the day's `rules`. Returns {holed, ticks (the clock), strokes,
## falls}.
static func replay(on_hole: MinigolfHole, shots: Array, limit := 60 * 90, rules := {}) -> Dictionary:
	var sim := MinigolfSim.new(on_hole, rules)
	var next := 0
	var waited := 0
	while sim.tick < limit and not sim.holed:
		if next < shots.size() and sim.ready():
			var shot: Array = shots[next]
			if waited >= (int(shot[2]) if shot.size() > 2 else 0):
				sim.shoot(float(shot[0]), float(shot[1]))
				next += 1
				waited = 0
			else:
				waited += 1
		elif next >= shots.size() and sim.ready() and sim.at_rest:
			break
		sim.step()
	return {"holed": sim.holed, "ticks": sim.clock(), "strokes": sim.strokes, "falls": sim.falls,
		"end": sim.position}
