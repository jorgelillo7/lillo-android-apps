## Draws up to `capacity` copies of one mesh in a single draw call, for crowds, bullets or any
## swarm. Positions are set every frame; only the first `visible` instances are drawn.
class_name LilloCrowdView
extends MultiMeshInstance3D


func _init(mesh: Mesh, material: Material, capacity: int) -> void:
	var instances := MultiMesh.new()
	instances.transform_format = MultiMesh.TRANSFORM_3D
	instances.mesh = mesh
	instances.instance_count = capacity
	instances.visible_instance_count = 0
	multimesh = instances
	material_override = material
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func capacity() -> int:
	return multimesh.instance_count


## Places members at `origin + offsets[i]` (facing -z, or +z when `facing_back`); extra offsets
## beyond the capacity are not drawn.
func show_at(origin: Vector3, offsets: PackedVector3Array, facing_back := false) -> void:
	var shown := mini(offsets.size(), multimesh.instance_count)
	var basis := Basis(Vector3.UP, PI) if facing_back else Basis.IDENTITY
	for i in shown:
		multimesh.set_instance_transform(i, Transform3D(basis, origin + offsets[i]))
	multimesh.visible_instance_count = shown


## Places members at absolute positions, each scaled by `scales[i]` and turned `yaws[i]` radians
## about the vertical when given.
func show_points(points: PackedVector3Array, scales := PackedFloat32Array(), yaws := PackedFloat32Array()) -> void:
	var shown := mini(points.size(), multimesh.instance_count)
	for i in shown:
		var scale := scales[i] if i < scales.size() else 1.0
		var yaw := yaws[i] if i < yaws.size() else 0.0
		multimesh.set_instance_transform(i, placement(points[i], scale, yaw))
	multimesh.visible_instance_count = shown


## A member at `point`, `scale` times its size, turned `yaw` radians from facing -z.
static func placement(point: Vector3, scale := 1.0, yaw := 0.0) -> Transform3D:
	return Transform3D(Basis(Vector3.UP, yaw).scaled(Vector3.ONE * scale), point)
