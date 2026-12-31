## The 3D side of Summandos: sky, track, gates, the squad, enemies, boss and bullets, and the
## chase camera. Draws a SummandosRun each frame; knows nothing about menus.
class_name SummandosWorld
extends Node3D

const SPACING := 0.42
const TRACK_WIDTH := 10.0
const SOLDIER_CAPACITY := 600
const ENEMY_CAPACITY := 700
const BULLET_CAPACITY := 300
const BULLET_SPEED := 45.0
const VISIBLE_AHEAD := 70.0
## A boss shows from further away, so it is seen walking in at full size.
const BOSS_VISIBLE_AHEAD := 150.0
## The fewest seconds between two hit flashes, like the crunch sound's throttle.
const HIT_EVERY := 0.08
## How far a boss's shockwave spreads (times its starting ring) and for how long, in seconds.
const SHOCKWAVE_REACH := 5.0
## The boss's name plate hides once the boss is this close, in metres.
const PLATE_HIDES_WITHIN := 14.0
const SHOCKWAVE_SECONDS := 0.5
const BOSS_HEIGHT := 5.0
const GATE_FLOOR_LENGTH := 7.0
const LABEL_PIXEL := 0.01
## A gate's width, the height of its sign's centre and the sign's height (taller with a note under
## the operation), in metres.
const GATE_WIDTH := TRACK_WIDTH * 0.5 - 0.3
const SIGN_Y := 3.2
const SIGN_HEIGHT := 1.7
const SIGN_NOTE_HEIGHT := 2.25
## Far gate signs grow: full size within BOARD_NEAR metres, BOARD_GROWTH times bigger and
## BOARD_LIFT metres higher from BOARD_FAR on, so the next row's signs read over the row in front
## on a small phone. Sideways the screen is short and the far rows reach the HUD, so they grow
## and rise less (BOARD_SIDEWAYS: growth, lift).
const BOARD_NEAR := 16.0
const BOARD_FAR := 48.0
const BOARD_GROWTH := 1.9
const BOARD_LIFT := 1.6
const BOARD_SIDEWAYS := Vector2(1.6, 1.0)
## How much of the camera's stepping back for a big squad the signs near by make up for, a share.
const NEAR_BOARDS := 0.6
## How wide a gate's text may draw, in metres: the sign less its rim and a margin each side.
const GATE_TEXT_WIDTH := GATE_WIDTH - 0.4
## The largest font of a gate's operation (alone, and with a note under it) and of its note.
const GATE_FONT := 160
const GATE_FONT_WITH_NOTE := 124
const NOTE_FONT := 90
## The smallest font a gate's text shrinks to; the tests check every generated gate fits above it.
const MIN_GATE_FONT := 60
const SIGN_SHADER := preload("res://view/sign.gdshader")
const GATE_FACE := LilloTheme.BODY_FONT
const NAME_FONT := LilloTheme.TITLE_FONT
## How long the weapon on a crate is, and how high its name floats above it, in metres.
const WEAPON_LENGTH := 2.4
const WEAPON_LABEL_HEIGHT := 2.7
const FIGURE_HEIGHT := 0.85
## How much of a gate's tint the desk world's boards keep under them.
const GLASS := 0.38
## The room the loose crowd leaves to the deck's and the screen's edge, in metres.
const EDGE := 0.45
## How much of the camera's stepping back the designed leader makes up for by growing, a share.
const LEADER_KEEPS := 0.55
## How much of the run's stepping back for a big squad the camera keeps in a boss fight, a share.
const FIGHT_KEEPS := 0.35
## The seconds the camera takes to go back to the run's place once the boss has fallen.
const FIGHT_LETS_GO := 0.6
## How far down from the middle of the screen the last soldier's feet are, a share of its half.
const FOOT := 0.94
## The squad seen from behind is a field of hoods: bigger heads, a body painted darker than the
## hood below the neck (a share of the figure's height) and a brighter rim split it into soldiers.
const SQUAD_GROW := {"head": 1.15}
const SQUAD_BODY_SHADE := 0.7
const SQUAD_NECK := 0.95
const SQUAD_FADE := 0.35
const SQUAD_RIM := 0.8
const SQUAD_OUTLINE := 3.2
## How much brighter than the palette's colour the skeletons are painted, so a wave reads from afar.
const ENEMY_BRIGHTNESS := 1.3
## Most triangles each crowd member keeps: up to 1,300 on the track at once, and the outline draws
## every one twice. The archer's simplified levels go about 3,000, 1,200, then about 30, so the
## squad keeps 1,200 (below it the hoods turn to shards); the skeletons' level under 350 has about
## 250 and keeps their shape.
const SQUAD_TRIANGLES := 1400
const ENEMY_TRIANGLES := 350
const RUN := "Running_A"
const SHOOT := "2H_Ranged_Shooting"
## The boss's blow; models without it (the bought Golem and Necromancer) only lunge.
const BOSS_ATTACK := "2H_Melee_Attack_Chop"
## How long a boss's lunge lasts and how far it reaches, and how long the camera shakes after it.
const LUNGE_SECONDS := 0.4
const LUNGE_REACH := 1.2
const SHAKE_SECONDS := 0.3
## A designed boss far ahead is drawn up to FAR_BOSS times his size, from his own at BOSS_GROWN_FROM's first metres
## to that at its last. The camera pushes in on him for PUSH_SECONDS when no gate is left before him: PUSH is the share
## of its field of view it closes to and how far up him it turns. Sideways the card would cover him, so neither happens.
const FAR_BOSS := 2.1
const BOSS_GROWN_FROM := Vector2(6.0, 26.0)
const PUSH_SECONDS := 0.8
const PUSH := Vector2(0.78, 0.12)
## When the camera is back from it, in times PUSH_SECONDS: slowly enough for the boss never to shrink as he comes.
const PUSH_LETS_GO := 3.0
## The chase camera upright (field of view across the width) and sideways (up the height): its
## height, distance behind the squad and look-ahead, in metres.
const FOV_UPRIGHT := 62.0
const RIG_UPRIGHT := Vector3(7.0, 6.5, 12.0)
const FOV_SIDEWAYS := 50.0
const RIG_SIDEWAYS := Vector3(7.5, 9.0, 14.0)
## A small squad is filmed closer, so a handful of soldiers fills the frame as a crowd of hundreds
## does: the rig scaled by CLOSE_RIG up to CLOSE_UP_TO soldiers, back to the full rig from
## FULL_RIG_FROM on. The camera glides between them at CAMERA_GLIDE (per second), never jumping
## when a gate changes the count.
const CLOSE_RIG := Vector3(0.85, 0.6, 0.88)
const CLOSE_UP_TO := 10
const FULL_RIG_FROM := 60
const CAMERA_GLIDE := 2.5
## The designed crowd's: nearly there in half a second.
const STAND_OFF_GLIDE := 5.0
## The camera's step back when a gate multiplies the squad: its share of the distance, and its seconds.
const BUMP := 0.06
const BUMP_SECONDS := 0.2
## How far ahead of the squad a boss stops to fight it (SummandosRun blocks the squad 1 m short).
const BOSS_STOP := 1.0
## Where the squad's count floats, between the leader's head and the number on the gate he is about to
## take, and where it moves while a boss is on the squad, out of the boss's way: upright lower and nearer the camera, over the crowd; sideways, where the
## squad is near the bottom of the screen, beside the boss (x is away from the deck's middle).
const COUNT_ABOVE := Vector3(0, 2.25, 0)
const COUNT_IN_FIGHT_UPRIGHT := Vector3(0, 1.0, -2.4)
const COUNT_IN_FIGHT_SIDEWAYS := Vector3(4.3, 1.9, 0)
## The boss's distance (m) at which the count starts moving, and where it has moved all the way.
const COUNT_MOVES_WITHIN := Vector2(14.0, 4.0)
## The size and opacity of a designed squad's count while there is something to shoot, and the seconds it takes to move.
const COUNT_NEAR := Vector2(0.8, 0.7)
const BUSY_SECONDS := 0.3
## Where it stands then: its height over the ground and how far behind the leader, in metres.
const COUNT_ON_ROWS := Vector2(0.7, -2.1)
## After a gate the count runs up (or down) to the new number over this many seconds, flashing
## the gain or loss colour.
const COUNT_UP_SECONDS := 0.45
## The phone's buzz for a gate, in milliseconds: a short tick for a gain, a longer one for a loss.
const GAIN_BUZZ_MS := 20
const LOSS_BUZZ_MS := 45

var palette: Dictionary
var texts: Dictionary
var camera: Camera3D
var scenery: SummandosScenery
var leader: Node3D
## Who leads (SummandosLeaders); set before the world enters the tree.
var leader_name := SummandosLeaders.FIRST
## One of SummandosSoldiers for the whole squad, or "" for the crossbowmen; set before the world enters
## the tree.
var soldier_name := ""
var platoon: SummandosPlatoon
var leader_shadow: LilloCrowdView
## What stands round the deck with the designed soldiers, and how far the camera has moved off for a
## big crowd of them (SummandosSoldiers.stand_off).
var desk: SummandosDesk
var toys: SummandosToys
## Soldiers along the crowd's front, as last drawn: {their number in the crowd: where they stand}.
var front_rows := {}
var stood_off := Vector3.ONE
## The squad's number as the designed crowd is painted for (SummandosPlatoon.dress), gliding to the real one.
var dressed := 0.0
## Seconds left of the camera's step back after a gate that multiplies.
var bump := 0.0
## How far the count has moved out of the way of a fight, 0 to 1.
var busy := 0.0
## How far the camera is in the boss fight's place, 0 to 1.
var filmed := 0.0
## Seconds since the boss was left alone with the squad, or -1 before: see _reveal.
var revealed := -1.0
## The leader's clip while the squad shoots.
var leader_shoot := SHOOT
## The leader's AnimationPlayer when it is a model, to switch between running and shooting.
var leader_player: AnimationPlayer
var count_label: Label3D
var count_badge: MeshInstance3D
var soldiers_view: LilloAnimatedCrowd
var enemies_view: LilloAnimatedCrowd
var bullets_view: LilloCrowdView
## The mage's fireballs in flight, and a red ring where each will land.
var fireballs_view: LilloCrowdView
var landing_view: LilloCrowdView
var boss_view: LilloCrowdView
## The boss as one fully animated model, when the models are there; else boss_view draws it.
var boss_model: Node3D
var boss_player: AnimationPlayer
var boss_walk := ""
## The boss of the level being played, by name (SummandosModels.boss_name).
var boss_title := ""
## The name over the boss's head; hidden once the boss is close, where the boss bar names it.
var boss_plate: Label3D
var seen_strikes := 0
## Kills already shown with a hit flash, where the wave being shot stands, and when the last flash was.
var seen_kills := 0
var hit_point := Vector3.ZERO
var last_hit := 0.0
## Where the HUD's plate ends, as a share of the screen's height from the top (main keeps it up to
## date), and the camera for this level's boss fight (fight_rig), worked out for the HUD and the
## screen it was last asked for.
var hud_bottom := 0.2
var boss_rig := {}
var boss_rig_key := ""
## The boss's reach (SummandosModels.boss_extent) and the height it is drawn at.
var boss_extent := Vector3(1.1, 0.4, 0.4)
var boss_height := BOSS_HEIGHT
## How close the boss is, 0 to 1 (_boss_near), where the count goes for the fight in this
## orientation, and to which side (+1 right, -1 left), picked as the boss comes near.
var fight := 0.0
var count_in_fight := COUNT_IN_FIGHT_UPRIGHT
var fight_side := 1.0
## Seconds left of the boss's lunge and of the camera shake after a blow.
var lunge := 0.0
var shake := 0.0
var row_nodes: Array[Node3D] = []
var formation_cache := {}
var bullets := PackedVector3Array()
var bullet_ends := PackedFloat32Array()
## Sideways distance each bolt covers on its way, so it flies to the wave's lane.
var bullet_drift := PackedFloat32Array()
var shown_row := 0
## The count a gate started from, the seconds its count-up has left, and the soldiers last frame.
var count_from := 0
var count_left := 0.0
var last_soldiers := 0
## Gates all in one colour, so the colour never hints which one grows the squad.
var neutral_gates := false
## Camera rig for the current orientation: height, distance behind the squad, look-ahead.
var rig := Vector3(7.5, 8.5, 9.0)
## How far the run's camera has pulled back from the close rig to the full one, 0 to 1 (pull_back).
var pulled := 1.0
## The camera's field of view in this orientation.
var full_fov := FOV_UPRIGHT
## CLOSE_RIG upright; sideways the screen is short and the full rig already fills it.
var close_rig := CLOSE_RIG
## How far signs grow and rise in this orientation (board_at).
var board_growth := Vector2(BOARD_GROWTH, BOARD_LIFT)


func _init(colours: Dictionary, words: Dictionary) -> void:
	palette = colours
	texts = words


func _ready() -> void:
	_build()
	get_viewport().size_changed.connect(_fit_camera)
	_fit_camera()


## Clears what the last run left and lays out `level`'s gates; `neutral` paints every gate alike.
func reset(level: SummandosLevel, neutral := false) -> void:
	neutral_gates = neutral
	_dress_boss(level)
	if toys:
		toys.reset()
	seen_strikes = 0
	seen_kills = 0
	hit_point = Vector3.ZERO
	lunge = 0.0
	shake = 0.0
	bullets.clear()
	bullet_ends.clear()
	bullet_drift.clear()
	formation_cache.clear()
	shown_row = 0
	pulled = pull_back(level.start_soldiers)
	if platoon:
		platoon.clear()
		stood_off = SummandosSoldiers.stand_off(level.start_soldiers, rig)
		dressed = level.start_soldiers
	bump = 0.0
	busy = 0.0
	filmed = 0.0
	revealed = -1.0
	last_soldiers = level.start_soldiers
	count_left = 0.0
	for node in row_nodes:
		node.queue_free()
	row_nodes.clear()
	for row in level.rows:
		var node := Node3D.new()
		node.position = Vector3(0, 0, row.z)
		var left := _choice(row.left, -1.0)
		var right := _choice(row.right, 1.0)
		node.add_child(left)
		node.add_child(right)
		node.set_meta("sides", [left, right])
		add_child(node)
		row_nodes.append(node)


func _build() -> void:
	var environment := WorldEnvironment.new()
	var on_paper := SummandosSoldiers.exists(soldier_name)
	var sky: Color = palette.paper if on_paper else palette.sky
	var env := LilloSky.environment(sky if on_paper else palette.sky_top, sky, sky, palette.ambient, 0.6, sky, 0.0)
	# Distance melts into the sky, so the props popping in far ahead never show.
	env.fog_mode = Environment.FOG_MODE_DEPTH
	env.fog_depth_begin = 70.0
	env.fog_depth_end = 190.0
	environment.environment = env
	add_child(environment)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-55, -30, 0)
	sun.light_color = palette.sun
	sun.light_energy = 0.85
	add_child(sun)

	var ground := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(TRACK_WIDTH, SummandosScenery.LENGTH)
	ground.mesh = plane
	ground.position.z = SummandosScenery.LENGTH * 0.4
	ground.material_override = LilloMaterials.bands(palette.track, palette.track_stripe)
	add_child(ground)
	if SummandosSoldiers.exists(soldier_name):
		ground.material_override = SummandosDesk.ruler(palette)
		desk = SummandosDesk.new(palette)
		add_child(desk)
		toys = SummandosToys.new(palette)
		add_child(toys)
	else:
		scenery = SummandosScenery.new(palette)
		add_child(scenery)

	var outline := Color(palette.outline, 0.9)
	var archer := SummandosModels.scene("Rogue_Hooded.glb")
	var minion := SummandosModels.scene("Skeleton_Minion.glb")
	var spares := SummandosModels.ARCHER_SPARES
	if archer and minion:
		var running := LilloPoseBaker.bake(self, archer, RUN, 4, FIGURE_HEIGHT, spares, SQUAD_TRIANGLES, SQUAD_GROW)
		var tint: ShaderMaterial = SummandosModels.team(running[0], palette.squad, palette.outline)
		tint.set_shader_parameter("body_shade", SQUAD_BODY_SHADE)
		tint.set_shader_parameter("neck", FIGURE_HEIGHT * SQUAD_NECK)
		tint.set_shader_parameter("rim", SQUAD_RIM)
		tint.set_shader_parameter("glow", palette.squad_glow)
		tint.set_shader_parameter("fade", SQUAD_FADE)
		(tint.next_pass as ShaderMaterial).set_shader_parameter("width", SummandosModels.outline_width() * SQUAD_OUTLINE / SummandosModels.OUTLINE_WIDTH)
		soldiers_view = LilloAnimatedCrowd.new(running, SOLDIER_CAPACITY, 10.0, tint)
		soldiers_view.add_clip(SHOOT, LilloPoseBaker.bake(self, archer, SHOOT, 4, FIGURE_HEIGHT, spares, SQUAD_TRIANGLES, SQUAD_GROW))
		var walking := LilloPoseBaker.bake(self, minion, "Walking_A", 4, FIGURE_HEIGHT, PackedStringArray(), ENEMY_TRIANGLES)
		enemies_view = LilloAnimatedCrowd.new(walking, ENEMY_CAPACITY, 6.0, SummandosModels.team(walking[0], palette.enemy, palette.outline, ENEMY_BRIGHTNESS, false))
		leader = SummandosModels.leader(leader_name, RUN, 1.2, palette.squad, palette.outline, palette.squad_glow)
		leader_shoot = SummandosModels.leader_look(leader_name).shoot
		leader_player = leader.get_meta("player")
		dress_like_the_crowd(leader)
	else:
		var soldier: Array[Mesh] = [LilloFigure.build(0.75, palette.squad_dark, palette.skin, palette.squad)]
		soldiers_view = LilloAnimatedCrowd.new(soldier, SOLDIER_CAPACITY, 1.0, LilloFigure.material(outline))
		var enemy: Array[Mesh] = [LilloFigure.build(0.75, palette.enemy, palette.enemy_skin)]
		enemies_view = LilloAnimatedCrowd.new(enemy, ENEMY_CAPACITY, 1.0, LilloFigure.material(outline))
		var figure := MeshInstance3D.new()
		figure.mesh = LilloFigure.build(1.1, palette.squad_dark, palette.skin, palette.squad)
		figure.material_override = LilloFigure.material(outline)
		figure.rotation.y = PI
		leader = Node3D.new()
		leader.add_child(figure)
	if SummandosSoldiers.exists(soldier_name):
		_enlist(soldier_name)
	add_child(soldiers_view)
	add_child(enemies_view)
	add_child(leader)
	leader.add_child(_leader_ring())
	var monster := LilloFigure.monster(BOSS_HEIGHT, palette.boss, palette.boss_belly, palette.boss_horns)
	boss_view = LilloCrowdView.new(monster, LilloFigure.material(outline), 4)
	add_child(boss_view)
	var bullet_material := LilloMaterials.flat(palette.bullet, false, true)
	bullet_material.vertex_color_use_as_albedo = true
	bullets_view = LilloCrowdView.new(LilloFigure.streak(0.9, 0.035, palette.bullet), bullet_material, BULLET_CAPACITY)
	add_child(bullets_view)
	var ball := SphereMesh.new()
	ball.radius = 0.7
	ball.height = 1.4
	fireballs_view = LilloCrowdView.new(ball, toys.ink_ball() if toys else LilloMaterials.flat(palette.fireball, false, true), 8)
	add_child(fireballs_view)
	var ring := CylinderMesh.new()
	ring.top_radius = SummandosRun.FIREBALL_RADIUS
	ring.bottom_radius = SummandosRun.FIREBALL_RADIUS
	ring.height = 0.02
	landing_view = LilloCrowdView.new(ring, toys.danger() if toys else LilloMaterials.flat(palette.landing, true), 8)
	add_child(landing_view)

	count_label = Label3D.new()
	count_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	count_label.font_size = 96
	count_label.outline_size = 24
	count_label.pixel_size = 0.01
	count_label.no_depth_test = true
	count_label.render_priority = LilloFx.RISING_PRIORITY + 1
	count_label.outline_render_priority = LilloFx.RISING_PRIORITY
	count_label.modulate = palette.weapon
	count_label.outline_modulate = palette.outline
	add_child(count_label)
	count_badge = MeshInstance3D.new()
	var quad := QuadMesh.new()
	quad.size = Vector2(2.0, 0.95)
	count_badge.mesh = quad
	var badge := LilloMaterials.badge(palette.squad_dark)
	badge.render_priority = LilloFx.RISING_PRIORITY - 1
	count_badge.material_override = badge
	add_child(count_badge)

	camera = Camera3D.new()
	add_child(camera)


## Puts soldier `name` in the squad's and the leader's place, each with a soft shadow.
func _enlist(name: String) -> void:
	soldiers_view.free()
	soldiers_view = LilloAnimatedCrowd.new([] as Array[Mesh], 1)
	leader.free()
	platoon = SummandosPlatoon.new(palette)
	platoon.enlist(self, name)
	add_child(platoon)
	leader = SummandosSoldiers.character(name, RUN, SummandosSoldiers.HEIGHTS[name] * SummandosSoldiers.LEADER_SCALE, palette)
	SummandosToys.arm(leader, 0)
	SummandosCast.put_hat(leader, leader_name, palette)
	leader_shoot = SHOOT
	leader_player = leader.get_meta("player")
	leader_shadow = SummandosSoldiers.shadows(1)
	add_child(leader_shadow)


## The squad of designed soldiers behind (`x`, `z`), loose and round (SummandosSoldiers.crowd), moved
## aside as little as it takes to stand whole on the deck and on the screen.
func _draw_loose(count: int, x: float, z: float, clip: String, weapon: int, delta: float) -> void:
	var near := run_rig(rig, pull_back(count), close_rig) * SummandosSoldiers.stand_off(count, rig)
	var view := {"height": near.x, "back": near.y, "ahead": near.z, "look_y": 0.0}
	if platoon.outgrown(count):
		platoon.form(SummandosSoldiers.crowd(count, _ground_behind(view) - SummandosSoldiers.BEHIND,
			_half_view(view, 0.0) - EDGE, _half_view(view, 0.0) - _half_view(view, -1.0)), count)
	var crowd := platoon.crowd
	var left := -INF
	var right := INF
	for row: int in crowd.rim:
		var span: Vector2 = crowd.rim[row]
		var half := _half_view(view, row) - EDGE
		right = minf(right, minf(TRACK_WIDTH * 0.5 - EDGE, half + x * 0.35) - span.y)
		left = maxf(left, -minf(TRACK_WIDTH * 0.5 - EDGE, half - x * 0.35) - span.x)
	var at := Vector3((left + right) * 0.5 if left > right else clampf(x, left, right), 0.0, z)
	platoon.march(at, clip, weapon, toys.arsenal.hops, delta)
	front_rows.clear()
	for i: int in crowd.front:
		front_rows[i] = crowd.points[i] + at
	if front_rows.is_empty():
		front_rows[-1] = Vector3(x, 0.0, z)
	leader_shadow.show_points(PackedVector3Array([Vector3(x, 0.03, z + 0.2)]), PackedFloat32Array([SummandosSoldiers.LEADER_SCALE]))


## How far behind the squad's leader the ground is on screen for `view` (see screen_point), short of a margin at
## the lower edge.
func _ground_behind(view: Dictionary) -> float:
	var size := get_viewport().get_visible_rect().size
	var half := tan(deg_to_rad(full_fov) * 0.5)
	var half_h := half * size.y / size.x if camera.keep_aspect == Camera3D.KEEP_WIDTH else half
	var lowest := atan2(view.height, view.back + view.ahead) + atan(half_h * FOOT)
	return maxf(0.5, view.back - float(view.height) / tan(minf(lowest, 1.5)))


## Half the width of ground on screen `z` metres from the leader for `view`.
func _half_view(view: Dictionary, z: float) -> float:
	var size := get_viewport().get_visible_rect().size
	var half := tan(deg_to_rad(full_fov) * 0.5)
	var half_w := half if camera.keep_aspect == Camera3D.KEEP_WIDTH else half * size.x / size.y
	var forward := Vector2(view.back + view.ahead, -float(view.height)).normalized()
	return forward.dot(Vector2(z + float(view.back), -float(view.height))) * half_w


## The leader drawn like the crowd behind it: the same bigger head (the clips only turn the head,
## so the scale set once holds) and the same two tones, in the model's own units.
static func dress_like_the_crowd(model: Node3D) -> void:
	for skeleton: Skeleton3D in model.find_children("*", "Skeleton3D", true, false):
		for bone_name in SQUAD_GROW:
			var bone := skeleton.find_bone(bone_name)
			if bone >= 0:
				skeleton.set_bone_pose_scale(bone, Vector3.ONE * float(SQUAD_GROW[bone_name]))
	for part: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
		var material := part.material_override as ShaderMaterial
		if material == null:
			continue
		material.set_shader_parameter("body_shade", SQUAD_BODY_SHADE)
		material.set_shader_parameter("neck", SummandosModels.NATIVE_HEIGHT * SQUAD_NECK)
		material.set_shader_parameter("fade", SQUAD_FADE)
		material.set_shader_parameter("rim", SQUAD_RIM)


## A glowing ring on the ground round the leader, so the squad's head stands out of the crowd.
func _leader_ring() -> MeshInstance3D:
	var ring := MeshInstance3D.new()
	var torus := TorusMesh.new()
	torus.inner_radius = 0.42
	torus.outer_radius = 0.58
	torus.rings = 24
	torus.ring_segments = 6
	ring.mesh = torus
	ring.scale = Vector3(1.0, 0.25, 1.0)
	ring.position.y = 0.05
	ring.material_override = LilloMaterials.flat(palette.leader_ring, false, true)
	ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return ring


## Puts this level's boss on the track: its skeleton model, colour and size (SummandosLevel.boss),
## or the default look for a boss whose level does not say; no model on a level with no boss. Without
## models boss_view draws the monster.
func _dress_boss(level: SummandosLevel) -> void:
	if boss_model:
		boss_model.queue_free()
		boss_model = null
	var look := level.boss if not level.boss.is_empty() else {"model": "Skeleton_Warrior.glb", "colour": 0, "height": BOSS_HEIGHT}
	var colour: Color = SummandosPalette.BOSS_COLOURS[look.colour]
	boss_extent = SummandosModels.boss_extent(SummandosCast.boss_file(look.model) if toys else String(look.model))
	boss_height = float(look.height)
	boss_rig_key = ""
	if level.waves.any(func(wave: Dictionary) -> bool: return wave.get("boss", false)):
		if toys:
			boss_model = SummandosCast.boss(look, "Walking_B", boss_height, palette, true)
		else:
			boss_model = SummandosModels.character(look.model, "Walking_B", look.height, colour, true, [], palette.outline)
	boss_player = null
	boss_title = texts.boss_names[look.model] if toys else SummandosModels.boss_name(look, texts)
	if boss_model:
		boss_model.visible = false
		add_child(boss_model)
		var plate := Label3D.new()
		plate.text = boss_title
		plate.font = NAME_FONT
		plate.font_size = 110
		plate.outline_size = 26
		plate.pixel_size = LABEL_PIXEL
		plate.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		plate.modulate = palette.weapon
		plate.outline_modulate = palette.outline
		# Over the model's own top: a dragon's head and wings stand above its nominal height.
		plate.position.y = maxf(float(look.height), SummandosModels.bounds(boss_model).end.y) + 0.9
		boss_model.add_child(plate)
		boss_plate = plate
		boss_player = boss_model.get_meta("player")
		boss_walk = boss_player.current_animation
		if boss_player.has_animation(BOSS_ATTACK):
			boss_player.get_animation(BOSS_ATTACK).loop_mode = Animation.LOOP_NONE


func _fit_camera() -> void:
	var size := get_viewport().get_visible_rect().size
	if size.y > size.x:
		camera.keep_aspect = Camera3D.KEEP_WIDTH
		camera.fov = FOV_UPRIGHT
		rig = RIG_UPRIGHT
		close_rig = CLOSE_RIG
		board_growth = Vector2(BOARD_GROWTH, BOARD_LIFT)
		count_in_fight = COUNT_IN_FIGHT_UPRIGHT
	else:
		camera.keep_aspect = Camera3D.KEEP_HEIGHT
		camera.fov = FOV_SIDEWAYS
		rig = SummandosSoldiers.RIG_SIDEWAYS if SummandosSoldiers.exists(soldier_name) else RIG_SIDEWAYS
		close_rig = Vector3.ONE
		board_growth = BOARD_SIDEWAYS
		count_in_fight = COUNT_IN_FIGHT_SIDEWAYS
	full_fov = camera.fov


func _label(text: String, font_size: int, outline: int, height: float) -> Label3D:
	var label := Label3D.new()
	label.font = gate_font()
	label.text = text
	label.font_size = font_size
	label.outline_size = outline
	label.pixel_size = LABEL_PIXEL
	label.rotation.y = PI
	label.position.y = height
	return label


func _choice(pick: Dictionary, side: float) -> Node3D:
	var node := Node3D.new()
	node.position.x = world_x(side * TRACK_WIDTH * 0.25)
	if pick.has("gate"):
		var gate: LilloGate = pick.gate
		var good := gate.apply(100) >= 100
		var panel := MeshInstance3D.new()
		var quad := QuadMesh.new()
		quad.size = Vector2(GATE_WIDTH - 0.3, SIGN_Y - 0.6)
		panel.mesh = quad
		panel.position.y = quad.size.y * 0.5
		var gate_colour: Color = palette.neutral_gate if neutral_gates else (palette.good_gate if good else palette.bad_gate)
		var floor_colour: Color = palette.neutral_floor if neutral_gates else (palette.good_floor if good else palette.bad_floor)
		if toys:
			# Clear glass: the fight goes on right behind it.
			gate_colour.a *= GLASS
		panel.material_override = LilloMaterials.flat(gate_colour, true)
		node.set_meta("panel", panel)
		node.add_child(panel)
		var frame := MeshInstance3D.new()
		frame.mesh = _gate_frame()
		frame.material_override = _frame_material()
		node.add_child(frame)
		var floor := MeshInstance3D.new()
		var floor_plane := PlaneMesh.new()
		floor_plane.size = Vector2(TRACK_WIDTH * 0.5 - 0.15, GATE_FLOOR_LENGTH)
		floor.mesh = floor_plane
		floor.position = Vector3(0, 0.01, -GATE_FLOOR_LENGTH * 0.5)
		floor.material_override = LilloMaterials.flat(floor_colour)
		node.add_child(floor)
		if toys:
			frame.mesh = SummandosBoards.legs(GATE_WIDTH, SIGN_Y)
			floor.material_override = SummandosBoards.floor_chalk(floor_colour, floor_plane.size)
		var text := gate.label()
		var sizes := gate_font_sizes(text, gate.note)
		var plate: Color = palette.sign_neutral if neutral_gates else (palette.sign_good if good else palette.sign_bad)
		var rim: Color = palette.sign_neutral_border if neutral_gates else palette.sign_border
		# The sign and its text hang on a board centred on the sign, which grows with distance.
		var board := Node3D.new()
		board.position.y = SIGN_Y
		node.add_child(board)
		node.set_meta("board", board)
		var sign := _sign(plate, rim, SIGN_NOTE_HEIGHT if gate.note != "" else SIGN_HEIGHT)
		sign.position.y -= SIGN_Y
		board.add_child(sign)
		node.set_meta("sign", sign)
		var main_label := _label(text, sizes.x, int(sizes.x * 0.16), 0.36 if gate.note != "" else 0.0)
		main_label.modulate = palette.sign_text
		main_label.outline_modulate = palette.outline
		main_label.position.z = -0.08
		board.add_child(main_label)
		if gate.note != "":
			var note := _label(gate.note, sizes.y, int(sizes.y * 0.16), -0.55)
			note.modulate = palette.sign_text
			note.outline_modulate = palette.outline
			note.position.z = -0.08
			board.add_child(note)
		if toys:
			var size: Vector2 = (sign.mesh as QuadMesh).size
			sign.material_override = SummandosBoards.slate(plate, size, palette)
			board.add_child(SummandosBoards.specks(plate, size))
			main_label.modulate = palette.chalk
			node.set_meta("chalk", floor_colour)
	else:
		var crate := MeshInstance3D.new()
		var box := BoxMesh.new()
		box.size = Vector3(2.2, 0.9, 1.0)
		crate.mesh = box
		crate.position.y = 0.4
		crate.material_override = LilloMaterials.flat(palette.weapon, false, true)
		node.add_child(crate)
		var shown := toys.pickup(pick.weapon, WEAPON_LENGTH) if toys else SummandosModels.weapon(pick.weapon, WEAPON_LENGTH)
		if toys:
			crate.mesh = toys.pad()
			crate.position.y = 0.0
			crate.material_override = desk.paint_things()
		if shown:
			shown.position.y = 0.95
			node.add_child(shown)
		var name := weapon_text(pick.weapon)
		var weapon_size := fit_font_size(name, 110, GATE_TEXT_WIDTH)
		var name_height := WEAPON_LABEL_HEIGHT if shown else 1.3
		if toys:
			weapon_size = SummandosToys.name_size(name)
			name_height += 0.15
		var label := _label(name, weapon_size, int(weapon_size * 0.2), name_height)
		label.modulate = palette.weapon
		node.add_child(label)
	return node


## The weapon a multiplier stands for, by name: pistols ×2, a bazooka ×3.
func weapon_text(multiplier: float) -> String:
	var name: String = (texts.desk_weapons if toys else texts.weapons).get(int(multiplier), texts.weapon)
	return "%s ×%s" % [name, str(multiplier).trim_suffix(".0")]


## The font sizes of a gate's operation `label` (x) and of its `note` (y, 0 without one), each
## shrunk to fit the sign.
static func gate_font_sizes(label: String, note: String) -> Vector2i:
	if note == "":
		return Vector2i(fit_font_size(label, GATE_FONT, GATE_TEXT_WIDTH), 0)
	return Vector2i(fit_font_size(label, GATE_FONT_WITH_NOTE, GATE_TEXT_WIDTH),
		fit_font_size(note, NOTE_FONT, GATE_TEXT_WIDTH))


## A gate's sign, `height` metres tall, facing the camera: a rounded `fill` plate with a `rim`.
func _sign(fill: Color, rim: Color, height: float) -> MeshInstance3D:
	var sign := MeshInstance3D.new()
	var quad := QuadMesh.new()
	quad.size = Vector2(GATE_WIDTH, height)
	sign.mesh = quad
	sign.rotation.y = PI
	sign.position = Vector3(0, SIGN_Y, -0.04)
	var material := ShaderMaterial.new()
	material.shader = SIGN_SHADER
	material.set_shader_parameter("fill", fill)
	material.set_shader_parameter("border", rim)
	material.set_shader_parameter("size", quad.size)
	sign.material_override = material
	return sign


static var _frame_mesh: ArrayMesh


## Two posts with a ball on each and a bar across under the sign, as one mesh shared by every gate.
static func _gate_frame() -> ArrayMesh:
	if _frame_mesh:
		return _frame_mesh
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var post := CylinderMesh.new()
	post.top_radius = 0.16
	post.bottom_radius = 0.2
	post.height = SIGN_Y + 0.6
	post.radial_segments = 10
	var ball := SphereMesh.new()
	ball.radius = 0.28
	ball.height = 0.56
	ball.radial_segments = 12
	ball.rings = 6
	var bar := BoxMesh.new()
	bar.size = Vector3(GATE_WIDTH, 0.26, 0.26)
	for x in [-1.0, 1.0]:
		var at: float = x * (GATE_WIDTH * 0.5 - 0.05)
		tool.append_from(post, 0, Transform3D(Basis.IDENTITY, Vector3(at, post.height * 0.5, 0)))
		tool.append_from(ball, 0, Transform3D(Basis.IDENTITY, Vector3(at, post.height + 0.18, 0)))
	tool.append_from(bar, 0, Transform3D(Basis.IDENTITY, Vector3(0, SIGN_Y, 0.06)))
	_frame_mesh = tool.commit()
	return _frame_mesh


var _frame: StandardMaterial3D


## The gates' glossy frame, shared by every gate.
func _frame_material() -> StandardMaterial3D:
	if _frame == null:
		if toys:
			_frame = SummandosBoards.wood(palette)
			return _frame
		_frame = StandardMaterial3D.new()
		_frame.albedo_color = palette.gate_frame
		_frame.roughness = 0.25
		_frame.metallic = 0.35
		_frame.metallic_specular = 0.8
		_frame.rim_enabled = true
		_frame.rim = 0.4
	return _frame


static var _gate_font: FontVariation


## Fredoka at a bold weight for what gates and crates say: its lowercase x never reads as ×. Signs
## it lacks (√, most superscripts) come from Godot's own font.
static func gate_font() -> Font:
	if _gate_font == null:
		_gate_font = FontVariation.new()
		_gate_font.base_font = GATE_FACE
		_gate_font.variation_opentype = {TextServerManager.get_primary_interface().name_to_tag("wght"): 650}
		_gate_font.fallbacks = [ThemeDB.fallback_font]
	return _gate_font


## The largest font size, up to `largest`, at which `text` (outline included) is at most `width`
## metres wide on a gate's Label3D; never below MIN_GATE_FONT.
static func fit_font_size(text: String, largest: int, width: float) -> int:
	var size := largest
	while size > MIN_GATE_FONT and text_width(text, size) > width:
		size -= 2
	return size


## How wide `text` draws on a gate's Label3D at `font_size`, outline included, in metres.
static func text_width(text: String, font_size: int) -> float:
	var outline := font_size * 0.2
	var drawn := gate_font().get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
	return (drawn + outline) * LABEL_PIXEL


## The camera looks down +z, so the screen's right is the world's -x; the run's x is screen-side.
static func world_x(screen_x: float) -> float:
	return -screen_x


func _offsets(count: int) -> PackedVector3Array:
	if not formation_cache.has(count):
		if formation_cache.size() > 64:
			formation_cache.clear()
		formation_cache[count] = LilloFormation.offsets(count, SPACING, TRACK_WIDTH - 1.0)
	return formation_cache[count]


## Enemy waves stand as a loose mob rather than a parade block.
func _enemy_offsets(count: int) -> PackedVector3Array:
	var key := -count
	if not formation_cache.has(key):
		var offsets := LilloFormation.offsets(count, SPACING * 1.1, TRACK_WIDTH - 1.5)
		formation_cache[key] = LilloFormation.scatter(offsets, SPACING * 0.35, count)
	return formation_cache[key]


## A small squad standing at the start, behind the menus.
func draw_idle() -> void:
	soldiers_view.play("default")
	if platoon:
		# The menu's cards would hide them: its own pencil stands in front of it instead.
		platoon.clear()
		leader_shadow.show_points(PackedVector3Array())
		leader.visible = false
	else:
		soldiers_view.show_at(Vector3.ZERO, _offsets(12).duplicate(), true)
	enemies_view.show_points(PackedVector3Array())
	bullets_view.show_points(PackedVector3Array())
	fireballs_view.show_points(PackedVector3Array())
	landing_view.show_points(PackedVector3Array())
	boss_view.show_points(PackedVector3Array())
	if boss_model:
		boss_model.visible = false
	count_badge.visible = false
	leader.position = Vector3(0, 0.0, 0.6)
	count_label.text = ""
	for node in row_nodes:
		node.visible = false
	camera.position = Vector3(0, rig.x, -rig.y)
	camera.look_at(Vector3(0, 0, rig.z))
	if scenery:
		scenery.follow(camera.position.z)
	if desk:
		desk.follow(camera.position.z)


func draw_run(run: SummandosRun, delta: float) -> void:
	var x := world_x(run.x)
	var squad := Vector3(x, 0.35, run.z)
	# Only the soldiers drawn are placed: a squad can count tens of thousands, and its number changes
	# every frame of a fight.
	var behind := PackedVector3Array()
	if platoon == null:
		var squad_offsets := _offsets(mini(run.soldiers, SOLDIER_CAPACITY))
		behind.resize(squad_offsets.size())
		for i in squad_offsets.size():
			var o := squad_offsets[i]
			behind[i] = Vector3(clampf(o.x * 0.9 + x, -TRACK_WIDTH * 0.5 + 0.3, TRACK_WIDTH * 0.5 - 0.3), 0.0, -o.z - 0.6)
	var shooting := toys.firing if toys else run.shooting()
	var held := SummandosArsenal.weapon_for(run.damage) if toys else 0
	soldiers_view.play(SHOOT if shooting else "default")
	if leader_player and leader_player.current_animation != (leader_shoot if shooting else RUN):
		leader_player.play(leader_shoot if shooting else RUN, 0.2)
	if platoon:
		leader.visible = true
		SummandosToys.arm(leader, held)
		_draw_loose(mini(run.soldiers, SummandosPlatoon.CAPACITY), x, run.z, SHOOT if shooting else RUN, held, delta)
	else:
		soldiers_view.show_at(Vector3(0, 0.0, run.z), behind, true)
	leader.position = Vector3(x, 0.0, run.z + 0.2)
	if platoon:
		leader.scale = Vector3.ONE * lerpf(1.0, maxf(1.0, _reach()), LEADER_KEEPS)
	var running := run.state == SummandosRun.State.RUNNING
	fight = _boss_near(run)
	if fight == 0.0:
		fight_side = 1.0 if x >= 0.0 else -1.0
	var aside := count_in_fight * Vector3(fight_side, 1.0, 1.0)
	if platoon:
		busy = move_toward(busy, 1.0 if shooting or fight > 0.0 else 0.0, delta / BUSY_SECONDS)
		_place_count(squad, smoothstep(0.0, 1.0, busy))
	else:
		count_label.position = squad + COUNT_ABOVE.lerp(aside, fight)
	count_badge.position = count_label.position
	count_badge.visible = running
	if run.next_row > shown_row:
		shown_row = run.next_row
		var pick := run.last_pick
		var text := (pick.gate as LilloGate).label() if pick.has("gate") else weapon_text(pick.weapon)
		var risen := LilloFx.rising_text(count_label, Vector3(0, 0.7, 0), text, palette.weapon, palette.outline)
		if toys and pick.has("weapon"):
			# A long name would leave the screen from a squad at the edge of the ruler.
			risen.pixel_size *= 0.7
			risen.offset.x = count_label.position.x * 0.55 / risen.pixel_size
		LilloFx.pulse(count_label)
		if toys:
			_cross_board(run)
			if text.begins_with("×") and run.soldiers > last_soldiers:
				bump = BUMP_SECONDS
		if run.soldiers != last_soldiers:
			_gate_flash(run.soldiers > last_soldiers)
	count_left = maxf(0.0, count_left - delta)
	var shown := counted(count_from, run.soldiers, 1.0 - count_left / COUNT_UP_SECONDS)
	count_label.text = str(shown) if running else ""
	last_soldiers = run.soldiers
	for node in row_nodes:
		node.visible = node.position.z > run.z - 0.5
		if node.visible:
			_grow_boards(node, node.position.z - run.z)
	_highlight(run)

	var enemy_points := PackedVector3Array()
	var boss_points := PackedVector3Array()
	for wave in run.waves:
		if wave.boss and wave.z - run.z <= BOSS_VISIBLE_AHEAD:
			boss_points.append(Vector3(world_x(wave.x), 0.0, wave.z))
			continue
		if toys or wave.z - run.z > VISIBLE_AHEAD or enemy_points.size() >= ENEMY_CAPACITY:
			continue
		for o in _enemy_offsets(wave.count):
			if enemy_points.size() >= ENEMY_CAPACITY:
				break
			var ex := clampf(world_x(wave.x) + o.x * 0.6, -TRACK_WIDTH * 0.5 + 0.3, TRACK_WIDTH * 0.5 - 0.3)
			enemy_points.append(Vector3(ex, 0.0, wave.z + o.z))
	if toys:
		toys.draw(run, front_rows, boss_model, boss_height, delta)
	else:
		enemies_view.show_points(enemy_points)
		_hits(run)
	if run.strikes > seen_strikes:
		seen_strikes = run.strikes
		_boss_strikes(run.last_strike)
	lunge = maxf(0.0, lunge - delta)
	shake = maxf(0.0, shake - delta)
	var reach := Vector3(0, 0, -LUNGE_REACH * sin(PI * (1.0 - lunge / LUNGE_SECONDS))) if lunge > 0.0 else Vector3.ZERO
	if boss_model:
		boss_model.visible = not boss_points.is_empty()
		if boss_model.visible:
			# Stood back by its reach, so a big boss's front, not its middle, meets the squad.
			boss_model.position = boss_points[0] + reach + Vector3(0, 0, boss_extent.z * boss_height)
			if boss_plate:
				boss_plate.visible = platoon == null and boss_points[0].z - run.z > PLATE_HIDES_WITHIN
			if platoon:
				boss_model.scale = Vector3.ONE * _reveal(run, boss_points[0].z - run.z, delta)
	else:
		if not boss_points.is_empty():
			boss_points[0] += reach
		boss_view.show_points(boss_points)
	if toys == null:
		_draw_bullets(run, delta)
	_draw_fireballs(run)
	if platoon:
		stood_off = stood_off.lerp(SummandosSoldiers.stand_off(run.soldiers, rig), 1.0 - exp(-STAND_OFF_GLIDE * delta))
		dressed = lerpf(dressed, run.soldiers, 1.0 - exp(-STAND_OFF_GLIDE * delta))
		platoon.dress(palette, dressed)
		bump = maxf(0.0, bump - delta)
	pulled = lerpf(pulled, pull_back(run.soldiers), 1.0 - exp(-CAMERA_GLIDE * delta))
	var jolt := Vector3(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0), 0.0) * 0.15 * shake / SHAKE_SECONDS
	filmed = maxf(fight, move_toward(filmed, fight, delta / FIGHT_LETS_GO)) if platoon else fight
	var view := _view_for(filmed)
	var push := _push_in()
	if platoon:
		camera.fov = lerpf(full_fov, full_fov * PUSH.x, push)
	view.look_y += boss_height * PUSH.y * push
	camera.position = Vector3(x * 0.35, view.height, run.z - view.back) + jolt
	camera.look_at(Vector3(x * 0.35, view.look_y, run.z + view.ahead) + jolt)
	if scenery:
		scenery.follow(camera.position.z)
	if desk:
		desk.follow(camera.position.z)


## The designed squad's count: over its leader and, `near` 1, when there is something to shoot, over the first rows
## behind him, smaller and see-through. It keeps its size on the screen as the camera backs off.
func _place_count(squad: Vector3, near: float) -> void:
	var away := maxf(1.0, _reach())
	var tall: float = SummandosSoldiers.HEIGHTS[soldier_name] * SummandosSoldiers.LEADER_SCALE * leader.scale.y
	count_label.position = squad + Vector3(0, tall + 0.35 * away, 0).lerp(Vector3(0, COUNT_ON_ROWS.x, COUNT_ON_ROWS.y * away), near)
	var size := lerpf(1.0, COUNT_NEAR.x, near) * lerpf(1.0, away, 0.8)
	count_label.pixel_size = 0.01 * size
	(count_badge.mesh as QuadMesh).size = Vector2(0.5 + 0.55 * maxi(2, count_label.text.length()), 0.95) * size
	var solid := lerpf(1.0, COUNT_NEAR.y, near)
	count_label.modulate.a = solid
	count_label.outline_modulate.a = solid
	(count_badge.material_override as ShaderMaterial).set_shader_parameter("colour", Color(palette.squad_dark, solid))


## The count after a gate: it runs from what the squad had and flashes the gain or loss colour,
## with a burst of that colour round the leader.
func _gate_flash(gained: bool) -> void:
	count_from = last_soldiers
	count_left = COUNT_UP_SECONDS
	var colour: Color = palette.gain if gained else palette.hurt
	count_label.modulate = colour
	count_label.create_tween().tween_property(count_label, "modulate", palette.weapon, COUNT_UP_SECONDS * 1.6) \
		.set_ease(Tween.EASE_IN)
	if toys == null:
		LilloBurst.spawn(self, leader.position + Vector3(0, 0.8, 0), colour, 2.0)


## The number a count-up shows `share` (0 to 1) of the way from `from` to `to`, fast first and
## settling on `to`.
static func counted(from: int, to: int, share: float) -> int:
	var t := clampf(share, 0.0, 1.0)
	return roundi(lerpf(from, to, 1.0 - pow(1.0 - t, 3.0)))


## The board the squad has just gone through bursts in chalk.
func _cross_board(run: SummandosRun) -> void:
	var row := row_nodes[run.next_row - 1]
	var side: Node3D = row.get_meta("sides")[0 if run.x < 0.0 else 1]
	if side.has_meta("chalk"):
		toys.dust(row.position + side.position + Vector3(0, SIGN_Y, 0), side.get_meta("chalk"))


## A boss's blow: it lunges (swinging its weapon when the model has the clip), the camera shakes
## and what it ate rises over the squad.
func _boss_strikes(eaten: int) -> void:
	lunge = LUNGE_SECONDS
	shake = SHAKE_SECONDS
	if boss_player and boss_player.has_animation(BOSS_ATTACK):
		boss_player.play(BOSS_ATTACK, 0.1, 1.6)
		if boss_walk != "":
			boss_player.queue(boss_walk)
	if eaten > 0:
		LilloFx.rising_text(count_label, _over_count(), "−%d" % eaten, palette.hurt, palette.outline)
		LilloFx.pulse(count_label)
	if toys:
		toys.bite(leader.position + Vector3(0, 0, 0.4), eaten)
	_shockwave(leader.position + Vector3(0, 0.08, 1.2))


## How far the run's camera stands back for `soldiers`: 0 at the close rig, 1 at the full one.
static func pull_back(soldiers: int) -> float:
	return smoothstep(float(CLOSE_UP_TO), float(FULL_RIG_FROM), float(soldiers))


## The run's camera rig, `pulled_back` (pull_back) from the `close` share of the full rig to the
## full `full` one.
static func run_rig(full: Vector3, pulled_back: float, close := CLOSE_RIG) -> Vector3:
	return full * close.lerp(Vector3.ONE, pulled_back)


## How many times its usual distance away the camera stands.
func _reach() -> float:
	return SummandosSoldiers.reach(stood_off, rig)


## The camera between the run's rig (0) and the boss fight's (1), eased. The fight's camera is
## worked out from the full rig, whatever the squad's size.
func _view_for(near: float) -> Dictionary:
	var near_rig := run_rig(rig, pulled, close_rig) * stood_off
	near_rig += Vector3(near_rig.x, near_rig.y + near_rig.z, 0.0) * BUMP * sin(PI * bump / BUMP_SECONDS)
	var run_view := {"height": near_rig.x, "back": near_rig.y, "ahead": near_rig.z, "look_y": 0.0}
	if near <= 0.0:
		return run_view
	var size := get_viewport().get_visible_rect().size
	var key := "%s/%.3f/%.3f" % [size, hud_bottom, boss_height]
	if key != boss_rig_key:
		boss_rig_key = key
		boss_rig = fight_rig(rig, boss_height, boss_extent, full_fov, camera.keep_aspect == Camera3D.KEEP_WIDTH,
			size.x / maxf(1.0, size.y), hud_bottom)
	var t := smoothstep(0.0, 1.0, near)
	var away := lerpf(1.0, maxf(1.0, _reach()), FIGHT_KEEPS) if platoon else 1.0
	var view := {}
	for k in run_view:
		view[k] = lerpf(run_view[k], boss_rig[k] * (away if k in ["height", "back"] else 1.0), t)
	return view


## How big to draw the boss `ahead` metres away, past the last gate: grown while he is far, as the signs are, so
## he fills his share of the screen from the start, and his own size by the time he fights.
func _reveal(run: SummandosRun, ahead: float, delta: float) -> float:
	if run.next_row >= row_nodes.size() and run.target().get("boss", false):
		revealed = delta if revealed < 0.0 else revealed + delta
	if revealed < 0.0 or count_in_fight != COUNT_IN_FIGHT_UPRIGHT:
		return 1.0
	return lerpf(1.0, FAR_BOSS, smoothstep(0.0, PUSH_SECONDS * 0.5, revealed) * smoothstep(BOSS_GROWN_FROM.x, BOSS_GROWN_FROM.y, ahead))


## How far the camera has pushed in on the boss just revealed, 0 to 1: in, held a moment and out again.
func _push_in() -> float:
	if revealed < 0.0 or count_in_fight != COUNT_IN_FIGHT_UPRIGHT:
		return 0.0
	return smoothstep(0.0, PUSH_SECONDS, revealed) * (1.0 - smoothstep(PUSH_SECONDS, PUSH_SECONDS * PUSH_LETS_GO, revealed))


## The camera for a boss fight: from the run's `rig` (height, distance behind, look-ahead), pulled
## back and up as little as it takes, and tilted up, so that the whole boss, `height` tall with
## `extent` (top, half-width, reach towards the squad, as shares of its height), stands below the
## HUD (`hud`, a share of the screen from the top) and inside the screen's sides even at the peak
## of its lunge, with the squad's front still on screen. Every point relative to the squad.
static func fight_rig(run_rig: Vector3, height: float, extent: Vector3, fov: float, keep_width: bool,
		aspect: float, hud: float) -> Dictionary:
	var best := {}
	for step in 121:
		var pull := step * 0.5
		var margin := -INF
		for tilt in 13:
			var view := {"height": run_rig.x + pull * 0.45, "back": run_rig.y + pull, "ahead": BOSS_STOP + 4.0,
				"look_y": height * extent.x * tilt / 12.0}
			var room := room_for(view, height, extent, fov, keep_width, aspect, hud)
			if room > margin:
				margin = room
				best = view
		if margin >= 0.0:
			break
	return best


## How much room the boss (see fight_rig) has in `view`, its front at its lunge's peak: the
## smallest gap, as a share of the screen, between it and the HUD, it and the screen's sides, and
## the squad's front and the bottom. Negative when something does not fit.
static func room_for(view: Dictionary, height: float, extent: Vector3, fov: float, keep_width: bool,
		aspect: float, hud: float) -> float:
	var stand := BOSS_STOP - LUNGE_REACH
	var boss_z := stand + extent.z * height
	var top := screen_point(view, Vector3(0, height * extent.x, boss_z), fov, keep_width, aspect)
	var wing := screen_point(view, Vector3(height * extent.y, height * extent.x * 0.7, stand), fov, keep_width, aspect)
	var squad := screen_point(view, Vector3(0, 0, -1.5), fov, keep_width, aspect)
	# The boss is as wide either side; one wing tip, wherever it lands, measures both.
	var side := minf(wing.x, 1.0 - wing.x)
	return minf(minf(top.y - hud - 0.02, side), 0.95 - squad.y)


## Where `point` lands on the screen (0..1 across and down) for the camera of `view`, looking along
## +z at x = 0 (so +x is on the left, as in Godot). `fov` is the camera's, across the width when `keep_width`, else up the height.
static func screen_point(view: Dictionary, point: Vector3, fov: float, keep_width: bool, aspect: float) -> Vector2:
	var eye := Vector3(0, view.height, -view.back)
	var forward := (Vector3(0, view.look_y, view.ahead) - eye).normalized()
	var right := forward.cross(Vector3.UP).normalized()
	var up := right.cross(forward)
	var to := point - eye
	var depth := maxf(0.01, to.dot(forward))
	var half := tan(deg_to_rad(fov) * 0.5)
	var half_w := half if keep_width else half * aspect
	var half_h := half / aspect if keep_width else half
	return Vector2(0.5 + 0.5 * to.dot(right) / (depth * half_w), 0.5 - 0.5 * to.dot(up) / (depth * half_h))


## How close the boss is to the squad, from 0 (far, or none) to 1 (fighting it).
func _boss_near(run: SummandosRun) -> float:
	for wave in run.waves:
		if wave.boss:
			return clampf((COUNT_MOVES_WITHIN.x - (wave.z - run.z)) / (COUNT_MOVES_WITHIN.x - COUNT_MOVES_WITHIN.y), 0.0, 1.0)
	return 0.0


## Where a blow's "−N" rises from, in count_label's space: just over the count, which stays out of
## the boss's way during a fight, so the "−N" is never drawn on the boss (whose colour may be the
## same red) nor cut at the screen's edge however long the numbers are.
func _over_count() -> Vector3:
	return Vector3(0, 0.8, 0)


## A ring that spreads over the deck from where the boss's blow lands, and fades.
func _shockwave(at: Vector3) -> void:
	var ring := MeshInstance3D.new()
	var torus := TorusMesh.new()
	torus.inner_radius = 0.8
	torus.outer_radius = 1.0
	torus.rings = 32
	torus.ring_segments = 4
	ring.mesh = torus
	var material := LilloMaterials.flat(palette.shockwave, true)
	ring.material_override = material
	ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	ring.position = at
	ring.scale = Vector3(0.5, 0.15, 0.5)
	add_child(ring)
	var spread := ring.create_tween().set_parallel()
	spread.tween_property(ring, "scale", Vector3(SHOCKWAVE_REACH, 0.15, SHOCKWAVE_REACH), SHOCKWAVE_SECONDS).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	spread.tween_property(material, "albedo_color:a", 0.0, SHOCKWAVE_SECONDS).set_ease(Tween.EASE_IN)
	spread.chain().tween_callback(ring.queue_free)
	if toys == null:
		LilloBurst.spawn(self, at + Vector3(0, 0.6, 0), palette.hurt, 2.5)


## A white flash and a pop of bone bits where the squad's bolts are felling a wave, at most one
## every HIT_EVERY seconds however fast the kills come.
func _hits(run: SummandosRun) -> void:
	var wave := run.target()
	if not wave.is_empty():
		hit_point = Vector3(world_x(wave.x), 0.7, wave.z)
	if run.kills <= seen_kills:
		return
	seen_kills = run.kills
	var now := Time.get_ticks_msec() / 1000.0
	if now - last_hit < HIT_EVERY or hit_point == Vector3.ZERO:
		return
	last_hit = now
	var spread := Vector3(randf_range(-1.2, 1.2), randf_range(0.0, 0.5), randf_range(-0.3, 0.5))
	LilloBurst.spawn(self, hit_point + spread, palette.bone, 1.8)


## Grows the signs of a row `ahead` metres away so they read from far off: full size up to
## BOARD_NEAR, BOARD_GROWTH times bigger from BOARD_FAR, each pushed outwards so the pair never
## overlap and lifted so they clear the row in front.
func _grow_boards(row: Node3D, ahead: float) -> void:
	# As the camera backs off for a big squad, far signs grow by as much, to read the same.
	var away := maxf(1.0, _reach()) if platoon else 1.0
	var board_now := board_at(ahead, Vector2(board_growth.x * away, board_growth.y), lerpf(1.0, away, NEAR_BOARDS))
	for side: Node3D in row.get_meta("sides"):
		if not side.has_meta("board"):
			continue
		var board: Node3D = side.get_meta("board")
		board.scale = Vector3.ONE * board_now.x
		board.position.x = signf(side.position.x) * (board_now.x - 1.0) * GATE_WIDTH * 0.5
		board.position.y = board_now.y


## A row's signs `ahead` metres away: how much bigger they are drawn (x) and the height of their
## centre (y), for a `growth` (largest size, lift) that defaults to upright's and a size `close_by`.
static func board_at(ahead: float, growth := Vector2(BOARD_GROWTH, BOARD_LIFT), close_by := 1.0) -> Vector2:
	var far := smoothstep(BOARD_NEAR, BOARD_FAR, ahead)
	return Vector2(lerpf(close_by, growth.x, far), SIGN_Y + growth.y * far)


## Lights the gate the squad is heading through and dims the other, so the choice is never a
## surprise (a squad dead centre takes the right gate).
func _highlight(run: SummandosRun) -> void:
	if run.next_row >= row_nodes.size():
		return
	var node := row_nodes[run.next_row]
	var near := clampf(1.0 - (node.position.z - run.z) / 25.0, 0.0, 1.0)
	var taken := 0 if run.x < 0.0 else 1
	var sides: Array = node.get_meta("sides")
	for i in 2:
		var side: Node3D = sides[i]
		var chosen := i == taken
		side.scale = Vector3.ONE * (1.0 + (0.12 * near if chosen else 0.0))
		if side.has_meta("panel"):
			var material: StandardMaterial3D = (side.get_meta("panel") as MeshInstance3D).material_override
			material.albedo_color.a = lerpf(0.45, 0.8 if chosen else 0.2, near) * (GLASS if toys else 1.0)


## Each fireball arcs from the boss to where the squad stood when it was thrown, over a red ring
## marking the spot, so the player sees where to move out of.
func _draw_fireballs(run: SummandosRun) -> void:
	var balls := PackedVector3Array()
	var rings := PackedVector3Array()
	for ball in run.fireballs:
		var t: float = 1.0 - ball.left / SummandosRun.FIREBALL_FLIGHT
		var start := Vector3(world_x(ball.from_x), 3.0, ball.from_z)
		var end := Vector3(world_x(ball.x), 0.3, run.z)
		var at := start.lerp(end, t)
		at.y += sin(t * PI) * 3.0
		balls.append(at)
		rings.append(Vector3(end.x, 0.03, run.z))
	fireballs_view.show_points(balls)
	landing_view.show_points(rings)


func _draw_bullets(run: SummandosRun, delta: float) -> void:
	if run.shooting():
		var wave := run.target()
		var lane := world_x(wave.x) - world_x(run.x)
		for i in mini(8, run.soldiers):
			if bullets.size() >= BULLET_CAPACITY:
				break
			var spread := Vector3(randf_range(-1.5, 1.5), 0.6, randf_range(-1.0, 0.5))
			bullets.append(Vector3(world_x(run.x), 0.0, run.z) + spread)
			bullet_ends.append(wave.z)
			bullet_drift.append(lane)
	var i := bullets.size() - 1
	while i >= 0:
		var flight := maxf(1.0, bullet_ends[i] - run.z)
		bullets[i].z += BULLET_SPEED * delta
		bullets[i].x += bullet_drift[i] * BULLET_SPEED * delta / flight
		if bullets[i].z >= bullet_ends[i]:
			bullets.remove_at(i)
			bullet_ends.remove_at(i)
			bullet_drift.remove_at(i)
		i -= 1
	# Pistols fire thicker bolts and a bazooka thicker still, so the weapon shows.
	var thickness := PackedFloat32Array()
	thickness.resize(bullets.size())
	thickness.fill(1.0 + (run.damage - 1.0) * 0.6)
	bullets_view.show_points(bullets, thickness)
