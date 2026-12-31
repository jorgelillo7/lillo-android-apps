## What the squad shoots in the desk world, always on a streak of the squad's own colour, by weapon: stubby
## pencils like the soldiers from the ruler crossbow, big staples in pairs with a double streak from the
## stapler (×2) and paper darts folded out of the notebook with a tapered ribbon from the pen (×3). A picture of the fire and no more: how hard the squad
## hits is SummandosRun's. The stream leaves the whole front of the crowd and thickens with it. Shots fly
## low, under LOW metres, so none crosses the numbers on a gate.
class_name SummandosArsenal
extends Node3D

const LOW := 1.7
## Where a shot leaves its shooter, in metres.
const MUZZLE := 0.55
## Each weapon: shots a second from a handful of soldiers and from a CROWD, their speed (m/s) and size, and
## the width and the seconds of the streak behind each.
const WEAPONS := [
	{"few": 22.0, "many": 100.0, "speed": 30.0, "size": 1.0, "wide": 0.52, "tail": 0.1},
	{"few": 18.0, "many": 66.0, "speed": 34.0, "size": 0.85, "wide": 0.8, "tail": 0.12},
	{"few": 11.0, "many": 28.0, "speed": 24.0, "size": 0.75, "wide": 0.5, "tail": 0.26},
]
const CROWD := 420.0
## The most darts in the air at once.
const DARTS := 14
## How far to each side of the leader, in metres, no shot starts: he and the ground at his feet stay in sight.
const LEADER_ROOM := 0.75
## The hop of whoever shot, in seconds, and how wide a stream stays when its target is narrower, a share of
## the squad's own front.
const HOP := 0.16
const SPREAD := 0.45

## The squad's colour, on every streak and hit, and the dark one that edges them, the soldiers' own band for
## the pale squads.
var streak: Color
var edge: Color
## The squad's colour and its neighbours, for the scraps a paper dart bursts into.
var confetti_colours: Array
var stubs: SummandosBits
var strokes: SummandosBits
var staples: SummandosBits
var darts: SummandosBits
var pops: SummandosBits
var stars: SummandosBits
var confetti: SummandosBits
var pools: Array[SummandosBits] = []
## Shots owed and not yet thrown, and all thrown so far.
var owed := 0.0
var shots := 0
## The seconds each dart in the air has left.
var flights: Array[float] = []
## Soldier (his place in the crowd) -> seconds left of his hop.
var hops := {}


func _init(meshes: Dictionary, palette: Dictionary) -> void:
	streak = palette.squad
	edge = edge_for(palette)
	confetti_colours = [streak, streak.lightened(0.4), streak, streak.darkened(0.25)]
	var rim := Color(palette.outline)
	strokes = SummandosBits.soft(SummandosBits.Soft.STROKE, 80)
	pops = SummandosBits.soft(SummandosBits.Soft.PUFF, 36)
	stars = SummandosBits.soft(SummandosBits.Soft.STAR, 40)
	stubs = SummandosBits.solid(SummandosDesk.rimmed(SummandosDesk.painted(meshes.stub, palette.squad), 0.05, rim), SummandosBits.Solid.SHOT, 50, palette)
	staples = SummandosBits.solid(SummandosDesk.rimmed(meshes.staple, 0.055, rim), SummandosBits.Solid.SHOT, 70, palette)
	darts = SummandosBits.solid(SummandosDesk.rimmed(meshes.dart, 0.05, rim), SummandosBits.Solid.SHOT, DARTS, palette)
	var scrap := BoxMesh.new()
	scrap.size = Vector3(0.22, 0.015, 0.14)
	confetti = SummandosBits.solid(scrap, SummandosBits.Solid.TUMBLE, 120, palette)
	for each: SummandosBits in [strokes, stars]:
		each.paint_edge(edge)
	pools = [strokes, pops, stubs, staples, darts, stars, confetti]
	for each in pools:
		add_child(each)


func reset() -> void:
	hops.clear()
	flights.clear()
	owed = 0.0
	for each in pools:
		each.clear()


## The dark edge of a shot in `palette`'s squad colour: what lifts it off the ruler whatever the squad.
static func edge_for(palette: Dictionary) -> Color:
	return SummandosSoldiers.trim(palette).darkened(0.55)


## Which of WEAPONS stands for `damage`: the ruler, the stapler from ×2, the pen from ×3.
static func weapon_for(damage: float) -> int:
	return 0 if damage < 2.0 else (1 if damage < 3.0 else 2)


## Shots a second drawn for `soldiers` with weapon `kind`: more for a bigger squad, up to what a phone draws.
static func rate(kind: int, soldiers: int) -> float:
	return lerpf(WEAPONS[kind].few, WEAPONS[kind].many, clampf(soldiers / CROWD, 0.0, 1.0))


func pass_time(delta: float) -> void:
	for each in pools:
		each.pass_time(delta)
	for i in flights.size():
		flights[i] -= delta
	flights.assign(flights.filter(func(left: float) -> bool: return left > 0.0))
	for who in hops.keys():
		hops[who] -= delta
		if hops[who] <= 0.0:
			hops.erase(who)


## Fires at `target` (the front of what is being shot, `wide` metres to each side) from `muzzles`, the
## places of the soldiers along the crowd's front ({their number: place}), for a squad of `soldiers` whose leader
## stands at `leader_x`.
## None ends nearer than `clear` metres to its middle, so what stands there stays in sight.
func shoot(damage: float, soldiers: int, muzzles: Dictionary, target: Vector3, wide: float, delta: float, leader_x: float, clear := 0.0) -> void:
	if muzzles.is_empty():
		return
	var kind := weapon_for(damage)
	owed = minf(owed + rate(kind, soldiers) * delta, 8.0)
	if owed < 1.0:
		return
	var who: Array = muzzles.keys()
	var left := INF
	var right := -INF
	for place: Vector3 in muzzles.values():
		left = minf(left, place.x)
		right = maxf(right, place.x)
	var middle := (left + right) * 0.5
	var half := maxf(0.6, (right - left) * 0.5)
	while owed >= 1.0:
		owed -= 1.0
		if kind == 2 and flights.size() >= DARTS:
			continue
		var shooter: int = who[randi() % who.size()]
		hops[shooter] = HOP
		var from: Vector3 = muzzles[shooter] + Vector3(randf_range(-0.25, 0.25), MUZZLE, 0.35)
		if absf(from.x - leader_x) < LEADER_ROOM:
			from.x = leader_x + LEADER_ROOM * (1.0 if from.x >= leader_x else -1.0)
		# Side by side as they left, only drawn together as much as the target asks.
		var across := (from.x - middle) / half * maxf(wide, half * SPREAD) + randf_range(-0.35, 0.35)
		if absf(across) < clear:
			across = clear * (1.0 if across >= 0.0 else -1.0) * randf_range(1.0, 1.35)
		_throw(kind, from, target + Vector3(across, 0, randf_range(0.0, 0.7)), randf() * delta)


func _throw(kind: int, from: Vector3, to: Vector3, after: float) -> void:
	var weapon: Dictionary = WEAPONS[kind]
	var life := maxf(0.08, (to.z - from.z) / weapon.speed)
	var speed := (to - from) / life
	shots += 1
	pops.throw(from + Vector3(0, 0.05, 0.2), Vector3(0, 0.8, 9.0), [0.6, 0.6, 0.85][kind], 0.12, streak.lightened(0.5), 0.0, 0.0, Vector3.ZERO, after)
	var lasts: float = life + weapon.tail
	strokes.throw(from, speed, weapon.wide, lasts, streak, weapon.tail, 0.0, Vector3(life / lasts, kind, 0), after)
	match kind:
		0:
			stubs.throw(from, speed, weapon.size, life, Color.WHITE, 0.0, 9.0, Vector3.ZERO, after)
		1:
			for side in [-0.3, 0.3]:
				staples.throw(from + Vector3(side, 0.04, 0), speed, weapon.size, life, Color.WHITE, 0.0, 0.0, Vector3.ZERO, after)
		2:
			flights.append(life + after)
			darts.throw(from, speed, weapon.size, life, Color.WHITE, 0.0, 9.0, Vector3(0.0, 0.0, 1.0), after)
			for c in 4:
				var out := Vector3(randf_range(-1, 1), randf_range(0.8, 1.5), randf_range(-0.8, 0.4)) * 3.6
				confetti.throw(Vector3(to.x, 0.5, to.z), out, randf_range(0.9, 1.5), 0.7, confetti_colours[(shots + c) % confetti_colours.size()],
					9.0, 9.0, Vector3(0.04, 0, 0), after + life)
	stars.throw(Vector3(to.x, to.y + randf_range(0.0, 0.3), to.z - 0.3), Vector3.ZERO, [1.0, 1.0, 1.5][kind] * randf_range(0.8, 1.2), 0.17, streak, 0.0, 0.0,
		Vector3.ZERO, after + life)
