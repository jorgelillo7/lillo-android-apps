## What the squad shoots in the desk world, by weapon: stubby pencils from the ruler crossbow, staples in
## bursts from the stapler (×2) and paper balls that bounce from the pen (×3). A picture of the fire and
## no more: how hard the squad hits is SummandosRun's, and few, fat shots stand for everybody's. They fly
## low, under LOW metres, so none crosses the numbers on a gate.
class_name SummandosArsenal
extends Node3D

const LOW := 1.7
## Where a shot leaves its shooter, and how high a paper ball bounces, in metres.
const MUZZLE := 0.55
const BOUNCE := 0.8
## Each weapon: seconds between volleys, shots in one, their speed (m/s) and size.
const WEAPONS := [
	{"every": 0.13, "shots": 2, "speed": 30.0, "size": 0.85},
	{"every": 0.24, "shots": 4, "speed": 34.0, "size": 0.9},
	{"every": 0.3, "shots": 2, "speed": 23.0, "size": 0.72},
]
## A pop at the muzzle, and the hop of whoever shot, in seconds.
const HOP := 0.16

var squad: Color
var confetti_colours: Array
var stubs: SummandosBits
var strokes: SummandosBits
var staples: SummandosBits
var balls: SummandosBits
var pops: SummandosBits
var confetti: SummandosBits
var pools: Array[SummandosBits] = []
var wait := 0.0
## Soldier (his place in the crowd) -> seconds left of his hop.
var hops := {}


func _init(meshes: Dictionary, palette: Dictionary) -> void:
	squad = palette.squad
	confetti_colours = palette.confetti
	strokes = SummandosBits.soft(SummandosBits.Soft.STROKE, 40)
	pops = SummandosBits.soft(SummandosBits.Soft.PUFF, 40)
	stubs = SummandosBits.solid(SummandosDesk.painted(meshes.stub, squad), SummandosBits.Solid.SHOT, 40, palette)
	staples = SummandosBits.solid(meshes.staple, SummandosBits.Solid.SHOT, 60, palette)
	balls = SummandosBits.solid(meshes.ball, SummandosBits.Solid.SHOT, 20, palette)
	var scrap := BoxMesh.new()
	scrap.size = Vector3(0.16, 0.015, 0.1)
	confetti = SummandosBits.solid(scrap, SummandosBits.Solid.TUMBLE, 120, palette)
	pools = [strokes, pops, stubs, staples, balls, confetti]
	for each in pools:
		add_child(each)


func reset() -> void:
	hops.clear()
	wait = 0.0
	for each in pools:
		each.clear()


## Which of WEAPONS stands for `damage`: the ruler, the stapler from ×2, the pen from ×3.
static func weapon_for(damage: float) -> int:
	return 0 if damage < 2.0 else (1 if damage < 3.0 else 2)


func pass_time(delta: float) -> void:
	for each in pools:
		each.pass_time(delta)
	for who in hops.keys():
		hops[who] -= delta
		if hops[who] <= 0.0:
			hops.erase(who)


## Fires at `target` (the front of what is being shot) from some of `muzzles`, the places of the
## soldiers in the front rows ({their number: place}).
func shoot(damage: float, muzzles: Dictionary, target: Vector3, wide: float, delta: float) -> void:
	wait -= delta
	if wait > 0.0 or muzzles.is_empty():
		return
	var kind := weapon_for(damage)
	var weapon: Dictionary = WEAPONS[kind]
	wait = weapon.every
	var who: Array = muzzles.keys()
	for i in int(weapon.shots):
		var shooter: int = who[randi() % who.size()]
		hops[shooter] = HOP
		var from: Vector3 = muzzles[shooter] + Vector3(-0.2, MUZZLE, 0.35)
		var to := target + Vector3(randf_range(-wide, wide), 0, randf_range(0.0, 0.6))
		var after := i * 0.035 if kind == 1 else 0.0
		var life := maxf(0.08, (to.z - from.z) / weapon.speed)
		var speed := (to - from) / life
		pops.throw(from + Vector3(0, 0.05, 0.15), Vector3(0, 0.8, 1.5), [0.55, 0.42, 0.85][kind], 0.16,
			[squad.lightened(0.45), Color(1, 0.97, 0.85), Color.WHITE][kind], 0.0, 0.0, Vector3.ZERO, after)
		match kind:
			0:
				stubs.throw(from, speed, weapon.size, life, Color.WHITE, 0.0, 9.0, Vector3.ZERO)
				strokes.throw(from + Vector3(0, -0.04, 0), speed, 0.24, life + 0.3, squad, 0.0, 0.0, Vector3(life / (life + 0.3), 0, 0))
			1:
				staples.throw(from, speed, weapon.size, life, Color.WHITE, 0.0, 14.0, Vector3.ZERO, after)
			2:
				speed.y = (0.3 - from.y) / life
				balls.throw(from, speed, weapon.size, life, Color(1.0, 0.98, 0.93), 0.0, 9.0, Vector3(0.0, BOUNCE, 1.0))
				for c in 9:
					var out := Vector3(randf_range(-1, 1), randf_range(0.8, 1.5), randf_range(-0.8, 0.4)) * 3.4
					confetti.throw(Vector3(to.x, 0.5, to.z), out, randf_range(0.9, 1.5), 0.75, confetti_colours[c % confetti_colours.size()],
						9.0, 9.0, Vector3(0.04, 0, 0), life)
