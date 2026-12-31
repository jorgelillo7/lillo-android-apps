## The squad of designed soldiers (SummandosSoldiers), up to CAPACITY of them. Each stands where the crowd's
## formation puts him and the whole crowd is moved as one, so running costs nothing for each soldier: only a new
## formation, or a hop, places anybody again. In a big crowd only the front row carries its weapon, and the rest are a
## simpler mesh.
class_name SummandosPlatoon
extends Node3D

const CAPACITY := 1600
const ARMED := 320
const POSES := 4
const STEPS := 10.0
## The most triangles in the mesh of whoever carries no weapon.
const PLAIN_TRIANGLES := 240
## A squad that has grown spreads out from the room it had, in these seconds.
const SWELL := 0.32
## Seconds between two formations while the squad shrinks little by little.
const REST := 0.12

var paint: ShaderMaterial
## The crowd now standing (SummandosSoldiers.crowd) and for how many it was made.
var crowd := {}
var built := -1
var _armed_meshes := {}
var _plain_meshes := {}
var _armed: Array[LilloCrowdView] = []
var _plain: Array[LilloCrowdView] = []
var _shadows: LilloCrowdView
var _clock := 0.0
var _since := 0.0
var _swell := 1.0
var _shown := ""
## Soldier -> [his view, his place in it], for the armed ones, and those off the ground when last drawn.
var _slots := {}
var _hopping := {}
var _full_outline := 0.0


func _init(palette: Dictionary) -> void:
	paint = SummandosSoldiers.material(palette)
	_full_outline = (paint.next_pass as ShaderMaterial).get_shader_parameter("width")


## Bakes soldier `name`; `host` is in the tree.
func enlist(host: Node, name: String) -> void:
	var packed := SummandosSoldiers.scene(name)
	var height: float = SummandosSoldiers.HEIGHTS[name]
	for clip: String in [SummandosWorld.RUN, SummandosWorld.SHOOT]:
		for weapon in SummandosToys.HELD.size():
			# A crowd is only seen from behind, so it leaves its face out.
			var spares := PackedStringArray(["face", SummandosSoldiers.FAR_PART])
			for other in SummandosToys.HELD.size():
				if other != weapon:
					spares.append(SummandosToys.HELD[other])
			_armed_meshes["%s/%d" % [clip, weapon]] = LilloPoseBaker.bake(host, packed, clip, POSES, height, spares, SummandosWorld.SQUAD_TRIANGLES)
		var spares := PackedStringArray(["face"] + SummandosToys.HELD)
		if SummandosSoldiers.has_far_part(name):
			spares.append(name)
		_plain_meshes[clip] = LilloPoseBaker.bake(host, packed, clip, POSES, height, spares, PLAIN_TRIANGLES)
	for i in POSES:
		_armed.append(_view(_armed_meshes[SummandosWorld.RUN + "/0"][i], ARMED / POSES))
		_plain.append(_view(_plain_meshes[SummandosWorld.RUN][i], CAPACITY / POSES))
	_shadows = SummandosSoldiers.shadows(CAPACITY)
	_shadows.custom_aabb = _armed[0].custom_aabb
	add_child(_shadows)


func _view(mesh: Mesh, room: int) -> LilloCrowdView:
	var view := LilloCrowdView.new(mesh, paint, room)
	# It moves without being measured again.
	view.custom_aabb = AABB(Vector3(-20, -2, -60), Vector3(40, 8, 80))
	add_child(view)
	return view


func clear() -> void:
	built = -1
	crowd = {}
	_swell = 1.0
	_hopping.clear()
	for view in _armed + _plain + [_shadows]:
		view.multimesh.visible_instance_count = 0


## Whether `count` soldiers need a new formation: at once when many come or go, after a REST when few do.
func outgrown(count: int) -> bool:
	return built < 0 or (count != built and (absi(count - built) > built / 40 + 1 or _since > REST))


## Takes the places of `formation` (SummandosSoldiers.crowd), made for `count`.
func form(formation: Dictionary, count: int) -> void:
	if built > 0 and count > built * 1.15:
		_swell = maxf(0.45, sqrt(float(built) / count))
	crowd = formation
	built = count
	_since = 0.0
	_slots.clear()
	_hopping.clear()
	var armed: Dictionary = SummandosSoldiers.armed(crowd, ARMED)
	var filled := PackedInt32Array()
	filled.resize(POSES * 2)
	var points: PackedVector3Array = crowd.points
	for i in points.size():
		var pose := i % POSES
		var place := LilloCrowdView.placement(points[i], crowd.scales[i], crowd.yaws[i])
		var has: bool = armed.has(i) and filled[pose] < ARMED / POSES
		var view := _armed[pose] if has else _plain[pose]
		var at := pose if has else POSES + pose
		if has:
			_slots[i] = [view, filled[at]]
		view.multimesh.set_instance_transform(filled[at], place)
		filled[at] += 1
		_shadows.multimesh.set_instance_transform(i, LilloCrowdView.placement(points[i] + Vector3(0, 0.03, 0), crowd.scales[i]))
	for pose in POSES:
		_armed[pose].multimesh.visible_instance_count = filled[pose]
		_plain[pose].multimesh.visible_instance_count = filled[POSES + pose]
	_shadows.multimesh.visible_instance_count = points.size()


## The crowd with its leader at `at`, playing `clip` with `weapon` in hand; `hops` as in SummandosArsenal.
func march(at: Vector3, clip: String, weapon: int, hops: Dictionary, delta: float) -> void:
	_clock += delta
	_since += delta
	_swell = minf(1.0, _swell + (1.0 - _swell) * (1.0 - exp(-delta * 4.0 / SWELL)) + delta * 0.1)
	position = at
	scale = Vector3.ONE * _swell
	var step := int(_clock * STEPS)
	var showing := "%s/%d/%d" % [clip, weapon, step % POSES]
	if showing != _shown:
		_shown = showing
		for i in POSES:
			_armed[i].multimesh.mesh = _armed_meshes["%s/%d" % [clip, weapon]][(i + step) % POSES]
			_plain[i].multimesh.mesh = _plain_meshes[clip][(i + step) % POSES]
	for who: int in _hopping.keys():
		if not hops.has(who):
			_lift(who, 0.0)
			_hopping.erase(who)
	for who: int in hops:
		if _slots.has(who):
			_lift(who, sin(PI * float(hops[who]) / SummandosArsenal.HOP))
			_hopping[who] = true


## Whoever shoots hops back and up.
func _lift(who: int, share: float) -> void:
	var place := LilloCrowdView.placement(crowd.points[who] + Vector3(0, 0.14, -0.1) * share, crowd.scales[who], crowd.yaws[who])
	(_slots[who][0] as LilloCrowdView).multimesh.set_instance_transform(_slots[who][1], place)


## Paints the crowd as one of `count` (a number that glides, so nothing jumps): see SummandosSoldiers.plainness.
func dress(palette: Dictionary, count: float) -> void:
	var plain := SummandosSoldiers.plainness(count)
	paint.set_shader_parameter("wood", SummandosSoldiers.wood(palette, count))
	paint.set_shader_parameter("plain", plain)
	(paint.next_pass as ShaderMaterial).set_shader_parameter("width", _full_outline * lerpf(1.0, SummandosSoldiers.FINE_OUTLINE, plain))
