## Everything that moves in the notebook besides the squad: ink blots for enemies, what the three weapons shoot,
## what flies off a boss, and the chalk of the gates. It reads a SummandosRun and never changes it.
class_name SummandosToys
extends Node3D

const MODELS := "res://assets/desk/toys.glb"
## The soldiers' weapon parts (tools/blender/soldiers.py), by SummandosArsenal's weapon.
const HELD := ["crossbow", "stapler", "pen"]
## Seconds between two spurts of shavings off a boss being shot, and between two damage numbers.
const CHIP_EVERY := 0.14
const NUMBER_EVERY := 1.25
## What the player must see coming is drawn after every shot, and before the numbers.
const WARNING_PRIORITY := 5
## How high up a boss the shots go, a share of its height.
const BOSS_AIM := 0.42
## Shots go to its flanks: how far from its middle, a share of its height, none lands.
const BOSS_CLEAR := 0.27

var palette: Dictionary
var meshes: Dictionary
var blots: SummandosBlots
var _pad: Mesh
var arsenal: SummandosArsenal
var curls: SummandosBits
var chalk: SummandosBits
var crumbs: SummandosBits
var chip_wait := 0.0
var number_wait := 0.0
## The boss's health when the last damage number rose.
var hurt_from := -1.0
## Whether the squad was shooting when last drawn.
var firing := false
## Where the boss was last seen alive, or Vector3.INF.
var boss_at := Vector3.INF


func _init(colours: Dictionary) -> void:
	palette = colours
	meshes = SummandosDesk.meshes_of(MODELS)
	_pad = SummandosDesk.painted(_bigger(SummandosDesk.meshes_of(SummandosDesk.MODELS).notes, Vector3(1.7, 2.6, 0.95)), palette.weapon)
	blots = SummandosBlots.new(meshes, palette)
	arsenal = SummandosArsenal.new(meshes, palette)
	curls = SummandosBits.solid(meshes.curl, SummandosBits.Solid.TUMBLE, 90, palette)
	chalk = SummandosBits.soft(SummandosBits.Soft.PUFF, 40)
	crumbs = SummandosBits.solid(meshes.drop, SummandosBits.Solid.TUMBLE, 40, palette)
	for each in [blots, arsenal, curls, crumbs, chalk]:
		add_child(each)


func reset() -> void:
	blots.reset()
	arsenal.reset()
	for each: SummandosBits in [curls, chalk, crumbs]:
		each.clear()
	hurt_from = -1.0
	number_wait = NUMBER_EVERY
	boss_at = Vector3.INF
	firing = false


## Draws the waves, the shots and what flies off them. `muzzles` as in SummandosArsenal.shoot; `boss` is the
## boss's model, or null.
func draw(run: SummandosRun, muzzles: Dictionary, boss: Node3D, boss_height: float, delta: float) -> void:
	for each: SummandosBits in [curls, chalk, crumbs]:
		each.pass_time(delta)
	blots.draw(run, delta)
	arsenal.pass_time(delta)
	var alive := run.waves.filter(func(wave: Dictionary) -> bool: return wave.boss)
	if not alive.is_empty():
		boss_at = Vector3(SummandosWorld.world_x(alive[0].x), 0.0, alive[0].z)
	elif boss_at != Vector3.INF:
		_fall_apart(boss_at, boss_height)
		boss_at = Vector3.INF
	firing = false
	if run.state != SummandosRun.State.RUNNING or run.soldiers <= 0:
		return
	var leader_x := SummandosWorld.world_x(run.x)
	var mob := blots.front()
	if not mob.is_empty():
		firing = true
		arsenal.shoot(run.damage, run.soldiers, muzzles, mob.at, mob.wide, delta, leader_x)
		return
	var wave := run.target()
	if not wave.get("boss", false):
		return
	firing = true
	# At its body: hits at its feet would hide what it stands on.
	var front := Vector3(SummandosWorld.world_x(wave.x), maxf(1.1, boss_height * BOSS_AIM), wave.z)
	arsenal.shoot(run.damage, run.soldiers, muzzles, front, boss_height * 0.36, delta, leader_x, boss_height * BOSS_CLEAR)
	_chip(front, boss_height, delta)
	_count_damage(wave, boss, boss_height, delta)


static func _bigger(mesh: Mesh, times: Vector3) -> Mesh:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	tool.append_from(mesh, 0, Transform3D(Basis.from_scale(times), Vector3.ZERO))
	return tool.commit()


## The boss brought down: it goes in a cloud of chalk and a fountain of its own shavings.
func _fall_apart(at: Vector3, height: float) -> void:
	for i in 34:
		var from := at + Vector3(randf_range(-0.35, 0.35), randf_range(0.1, 0.85), randf_range(0.0, 0.3)) * height
		var out := Vector3(randf_range(-1, 1), randf_range(0.5, 1.7), randf_range(0.0, 1.0)) * 4.5
		_curl(from, out, randf_range(0.6, 1.15))
	for i in 12:
		var from := at + Vector3(randf_range(-0.35, 0.35), randf_range(0.1, 0.8), 0.0) * height
		chalk.throw(from, Vector3(randf_range(-1, 1), randf_range(0.4, 1.4), 0) * 1.5, randf_range(0.3, 0.5) * height, randf_range(0.5, 0.8), palette.chalk)


## Shavings jump off the boss while it is being hit.
func _chip(front: Vector3, height: float, delta: float) -> void:
	chip_wait -= delta
	if chip_wait > 0.0:
		return
	chip_wait = CHIP_EVERY
	var from := front + Vector3(randf_range(-0.25, 0.25) * height, randf_range(-0.05, 0.3) * height, 0.2)
	for i in 2:
		_curl(from, Vector3(randf_range(-1, 1), randf_range(0.6, 1.3), randf_range(-0.9, -0.2)) * 4.0, randf_range(0.5, 0.9))


func _curl(from: Vector3, speed: Vector3, size: float) -> void:
	curls.throw(from, speed, size, randf_range(0.6, 0.95), Color.WHITE.lerp(palette.squad, 0.15), 12.0, randf_range(5.0, 9.0), Vector3(0.15, 0, 0))


## What the boss lost, now and then and beside it: the only damage numbers in the run.
func _count_damage(wave: Dictionary, boss: Node3D, height: float, delta: float) -> void:
	if hurt_from < 0.0:
		hurt_from = wave.damage_taken
	number_wait -= delta
	if number_wait > 0.0 or boss == null:
		return
	number_wait = NUMBER_EVERY
	var lost := roundi(wave.damage_taken - hurt_from)
	hurt_from = wave.damage_taken
	if lost <= 0:
		return
	var label := LilloFx.rising_text(self, boss.position + Vector3(height * 0.4, height * 0.72, -height * 0.3),
		str(lost), palette.flash, palette.outline)
	label.font = SummandosWorld.gate_font()
	label.font_size = 84


## The boss's bite at `at`, where the squad's front stands: `eaten` soldiers come out as shavings.
func bite(at: Vector3, eaten: int) -> void:
	for i in clampi(eaten, 4, 22):
		var out := Vector3(randf_range(-1, 1), randf_range(0.7, 1.5), randf_range(0.2, 1.2)) * 4.0
		_curl(at + Vector3(randf_range(-1.6, 1.6), 0.4, randf_range(-0.8, 0.4)), out, randf_range(0.55, 0.95))


## A burst of chalk where the squad crosses a board of `colour` centred on `at`.
func dust(at: Vector3, colour: Color) -> void:
	for i in 12:
		var out := Vector3(randf_range(-1.8, 1.8), randf_range(-0.6, 0.9), 0.0)
		chalk.throw(at + out * Vector3(1.0, 0.6, 0.0), Vector3(out.x * 1.2, out.y + 0.6, SummandosRun.SPEED * 0.75), randf_range(0.7, 1.3),
			randf_range(0.45, 0.7), Color(palette.chalk).lerp(colour, 0.35 if i % 3 == 0 else 0.0), 1.5)
	for i in 14:
		crumbs.throw(at + Vector3(randf_range(-1.6, 1.6), randf_range(-0.5, 0.5), 0), Vector3(randf_range(-2, 2), randf_range(1, 4), SummandosRun.SPEED * 0.8),
			randf_range(0.1, 0.2), 0.7, palette.chalk, 13.0, 6.0)


## The red ground where a ball of ink will land, drawn over everything but the ball.
func danger() -> ShaderMaterial:
	var red := ShaderMaterial.new()
	red.shader = preload("res://view/danger.gdshader")
	red.set_shader_parameter("colour", palette.landing)
	red.set_shader_parameter("radius", SummandosRun.FIREBALL_RADIUS)
	red.render_priority = WARNING_PRIORITY
	return red


## A ball of ink for the bosses that throw from afar, drawn over the squad's own shots.
func ink_ball() -> ShaderMaterial:
	var paint := ShaderMaterial.new()
	paint.shader = preload("res://view/ink_ball.gdshader")
	paint.set_shader_parameter("ink", palette.ink)
	paint.render_priority = WARNING_PRIORITY + 1
	return paint


## The weapon of `multiplier` lying on the track, `length` metres long and turning.
func pickup(multiplier: float, length: float) -> Node3D:
	var holder := Node3D.new()
	var body := MeshInstance3D.new()
	body.mesh = meshes[HELD[SummandosArsenal.weapon_for(multiplier)]]
	body.material_override = SummandosSoldiers.material(palette)
	var box := body.mesh.get_aabb()
	body.scale = Vector3.ONE * length / box.size.x
	# Tipped towards the camera, which looks down at it.
	body.rotation.x = -0.5
	body.position.y = 0.35
	holder.add_child(body)
	holder.ready.connect(func() -> void:
		var spin := holder.create_tween().set_loops()
		spin.tween_property(holder, "rotation:y", TAU, SummandosModels.WEAPON_TURN).as_relative())
	return holder


## The smallest letters a weapon's name is written in.
const NAME_FONT := 56


## The font size at which a weapon's `name` fits its half of the track.
static func name_size(name: String) -> int:
	var size := 110
	while size > NAME_FONT and SummandosWorld.text_width(name, size) > SummandosWorld.GATE_TEXT_WIDTH:
		size -= 1
	return size


## The pad of sticky notes a weapon lies on.
func pad() -> Mesh:
	return _pad


## Arms `model` (a pencil soldier) with one of HELD, hiding the others.
static func arm(model: Node, weapon: int) -> void:
	for i in HELD.size():
		var part := model.find_child(HELD[i], true, false) as Node3D
		if part:
			part.visible = i == weapon
