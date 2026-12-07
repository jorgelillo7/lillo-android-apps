## Turns an animated character (a glTF scene with a skeleton) into a few still meshes along one
## animation, so a crowd of hundreds can be drawn as instances and still look like it moves.
## Each frame is one mesh, scaled to `height`, facing -z like LilloFigure, and simplified to at
## most `triangles` triangles when that is above 0.
class_name LilloPoseBaker
extends RefCounted


## `frames` meshes evenly spread over `animation`. `skip` names mesh nodes to leave out (spare
## weapons, shields). `grow` scales bones by name ({"head": 1.3} gives a crowd bigger heads, which
## read from further away). `host` must be in the scene tree: the character is posed there and removed.
static func bake(host: Node, scene: PackedScene, animation: String, frames: int, height: float,
		skip: PackedStringArray = PackedStringArray(), triangles := 0, grow := {}) -> Array[Mesh]:
	return bake_node(host, scene.instantiate(), animation, frames, height, skip, triangles, grow)


## The same from a character already built (for one whose clips come from other files): `root`
## holds a Skeleton3D and an AnimationPlayer with `animation`; it is added to `host` and freed.
static func bake_node(host: Node, root: Node3D, animation: String, frames: int, height: float,
		skip: PackedStringArray = PackedStringArray(), triangles := 0, grow := {}) -> Array[Mesh]:
	host.add_child(root)
	var player: AnimationPlayer = root.find_children("*", "AnimationPlayer", true, false)[0]
	var skeleton: Skeleton3D = root.find_children("*", "Skeleton3D", true, false)[0]
	var parts: Array[MeshInstance3D] = []
	for node in root.find_children("*", "MeshInstance3D", true, false):
		if not skip.has(node.name):
			parts.append(node)
	var clip := player.get_animation(animation)
	player.play(animation)
	var raw: Array[ArrayMesh] = []
	for frame in frames:
		if not grow.is_empty():
			# Back to rest first, or a bone the clip does not scale would grow again every frame.
			skeleton.reset_bone_poses()
		player.seek(clip.length * frame / float(frames), true)
		for bone_name in grow:
			var bone := skeleton.find_bone(bone_name)
			if bone >= 0:
				skeleton.set_bone_pose_scale(bone, skeleton.get_bone_pose_scale(bone) * float(grow[bone_name]))
		skeleton.force_update_all_bone_transforms()
		raw.append(_merge(root, parts))
	root.queue_free()
	var box := raw[0].get_aabb()
	var k := height / maxf(0.001, box.size.y)
	var fit := Transform3D(Basis(Vector3.UP, PI).scaled(Vector3.ONE * k), Vector3(0, -box.position.y * k, 0))
	var result: Array[Mesh] = []
	for mesh in raw:
		result.append(simplify(_transformed(mesh, fit), triangles))
	return result


## One mesh of every part in its current pose, one surface per material.
static func _merge(root: Node3D, parts: Array[MeshInstance3D]) -> ArrayMesh:
	var tools := {}
	for part in parts:
		var posed: Mesh = part.mesh
		var place := root.global_transform.affine_inverse() * part.global_transform
		var skeleton := part.get_node_or_null(part.skeleton) as Skeleton3D
		if part.skin != null and skeleton != null:
			posed = skinned(part.mesh, part.skin, skeleton)
			place = root.global_transform.affine_inverse() * skeleton.global_transform
		for surface in posed.get_surface_count():
			var material := part.get_active_material(surface)
			if not tools.has(material):
				var tool := SurfaceTool.new()
				tool.begin(Mesh.PRIMITIVE_TRIANGLES)
				tools[material] = tool
			tools[material].append_from(posed, surface, place)
	var mesh := ArrayMesh.new()
	for material in tools:
		tools[material].commit(mesh)
		mesh.surface_set_material(mesh.get_surface_count() - 1, material)
	return mesh


## `mesh` deformed by `skeleton`'s current pose through `skin`, in the skeleton's space. Done on the
## CPU from the bones' global poses, so it holds the pose just set (the renderer's copy of the
## skeleton only catches up at the end of a frame) and works without a GPU.
static func skinned(mesh: Mesh, skin: Skin, skeleton: Skeleton3D) -> ArrayMesh:
	var binds: Array[Transform3D] = []
	for i in skin.get_bind_count():
		var bone := skin.get_bind_bone(i)
		if bone < 0:
			bone = skeleton.find_bone(skin.get_bind_name(i))
		var pose := skeleton.get_bone_global_pose(bone) if bone >= 0 else Transform3D.IDENTITY
		binds.append(pose * skin.get_bind_pose(i))
	var out := ArrayMesh.new()
	for surface in mesh.get_surface_count():
		var arrays := mesh.surface_get_arrays(surface)
		var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL] if arrays[Mesh.ARRAY_NORMAL] != null else PackedVector3Array()
		var bones = arrays[Mesh.ARRAY_BONES]
		var weights = arrays[Mesh.ARRAY_WEIGHTS]
		if bones != null and weights != null and not vertices.is_empty():
			var per: int = bones.size() / vertices.size()
			for v in vertices.size():
				var blended := Transform3D(Basis(Vector3.ZERO, Vector3.ZERO, Vector3.ZERO), Vector3.ZERO)
				var total := 0.0
				for k in per:
					var w: float = weights[v * per + k]
					if w <= 0.0:
						continue
					var t: Transform3D = binds[bones[v * per + k]]
					blended.basis.x += t.basis.x * w
					blended.basis.y += t.basis.y * w
					blended.basis.z += t.basis.z * w
					blended.origin += t.origin * w
					total += w
				if total <= 0.0:
					continue
				vertices[v] = blended * vertices[v]
				if v < normals.size():
					normals[v] = (blended.basis * normals[v]).normalized()
		arrays[Mesh.ARRAY_VERTEX] = vertices
		if not normals.is_empty():
			arrays[Mesh.ARRAY_NORMAL] = normals
		arrays[Mesh.ARRAY_BONES] = null
		arrays[Mesh.ARRAY_WEIGHTS] = null
		arrays[Mesh.ARRAY_TANGENT] = null
		out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
		out.surface_set_material(out.get_surface_count() - 1, mesh.surface_get_material(surface))
	return out


static func _transformed(mesh: ArrayMesh, place: Transform3D) -> ArrayMesh:
	var result := ArrayMesh.new()
	for surface in mesh.get_surface_count():
		var tool := SurfaceTool.new()
		tool.begin(Mesh.PRIMITIVE_TRIANGLES)
		tool.append_from(mesh, surface, place)
		tool.commit(result)
		result.surface_set_material(surface, mesh.surface_get_material(surface))
	return result


## The same mesh with at most about `triangles` triangles over all its surfaces (each keeps its
## share), from Godot's own LOD generator; unchanged when `triangles` is 0 or the mesh is already
## that small. A surface the generator cannot take that low (it keeps texture seams and hard edges)
## gets the smallest level it makes.
static func simplify(mesh: ArrayMesh, triangles: int) -> ArrayMesh:
	var total := 0
	for surface in mesh.get_surface_count():
		total += _triangle_count(mesh.surface_get_arrays(surface))
	if triangles <= 0 or total <= triangles:
		return mesh
	var result := ArrayMesh.new()
	for surface in mesh.get_surface_count():
		var arrays := mesh.surface_get_arrays(surface)
		var budget := maxi(1, int(float(triangles) * _triangle_count(arrays) / total))
		var importer := ImporterMesh.new()
		importer.add_surface(Mesh.PRIMITIVE_TRIANGLES, arrays)
		importer.generate_lods(25.0, 60.0, [])
		var best: PackedInt32Array = arrays[Mesh.ARRAY_INDEX] if arrays[Mesh.ARRAY_INDEX] != null else _counting(arrays)
		for lod in importer.get_surface_lod_count(0):
			var indices := importer.get_surface_lod_indices(0, lod)
			var over := best.size() / 3 > budget
			var fits := indices.size() / 3 <= budget
			# Over the budget, any smaller level is better; within it, the largest that still fits.
			if (over and indices.size() < best.size()) or (fits and indices.size() > best.size()):
				best = indices
		arrays[Mesh.ARRAY_INDEX] = best
		result.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
		result.surface_set_material(surface, mesh.surface_get_material(surface))
	return result


static func _triangle_count(arrays: Array) -> int:
	var indices: Variant = arrays[Mesh.ARRAY_INDEX]
	if indices != null:
		return (indices as PackedInt32Array).size() / 3
	return (arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array).size() / 3


## A triangle list for a surface with none: its vertices in order.
static func _counting(arrays: Array) -> PackedInt32Array:
	var indices := PackedInt32Array()
	for i in (arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array).size():
		indices.append(i)
	return indices
