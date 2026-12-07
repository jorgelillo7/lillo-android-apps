extends GutTest


## A two-bone character: a body box (x ±0.5, y 0..1) on "root" and a head box (x ±0.25,
## y 1..1.5) on "head", with a still clip "idle".
func _character() -> Node3D:
	var root := Node3D.new()
	var skeleton := Skeleton3D.new()
	skeleton.name = "Skeleton3D"
	root.add_child(skeleton)
	skeleton.add_bone("root")
	skeleton.add_bone("head")
	skeleton.set_bone_parent(1, 0)
	skeleton.set_bone_rest(1, Transform3D(Basis(), Vector3(0, 1, 0)))
	skeleton.reset_bone_poses()
	var tool := SurfaceTool.new()
	tool.set_skin_weight_count(SurfaceTool.SKIN_4_WEIGHTS)
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	_box(tool, Vector3(-0.5, 0, -0.5), Vector3(0.5, 1, 0.5), 0)
	_box(tool, Vector3(-0.25, 1, -0.25), Vector3(0.25, 1.5, 0.25), 1)
	var body := MeshInstance3D.new()
	body.mesh = tool.commit()
	skeleton.add_child(body)
	body.skeleton = NodePath("..")
	body.skin = skeleton.create_skin_from_rest_transforms()
	var clip := Animation.new()
	clip.length = 1.0
	var track := clip.add_track(Animation.TYPE_ROTATION_3D)
	clip.track_set_path(track, NodePath("Skeleton3D:head"))
	clip.rotation_track_insert_key(track, 0.0, Quaternion.IDENTITY)
	var library := AnimationLibrary.new()
	library.add_animation("idle", clip)
	var player := AnimationPlayer.new()
	player.add_animation_library("", library)
	root.add_child(player)
	return root


func _box(tool: SurfaceTool, low: Vector3, high: Vector3, bone: int) -> void:
	var corners: Array[Vector3] = []
	for i in 8:
		corners.append(Vector3(high.x if i & 1 else low.x, high.y if i & 2 else low.y, high.z if i & 4 else low.z))
	for face in [[0, 1, 3, 2], [4, 6, 7, 5], [0, 4, 5, 1], [2, 3, 7, 6], [0, 2, 6, 4], [1, 5, 7, 3]]:
		for index in [face[0], face[1], face[2], face[0], face[2], face[3]]:
			tool.set_bones(PackedInt32Array([bone, 0, 0, 0]))
			tool.set_weights(PackedFloat32Array([1, 0, 0, 0]))
			tool.add_vertex(corners[index])


## The widest |x| of the mesh's vertices in its top quarter: the head's half-width.
func _head_width(mesh: Mesh) -> float:
	var vertices: PackedVector3Array = mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
	var top := mesh.get_aabb().end.y
	var widest := 0.0
	for v in vertices:
		if v.y > top * 0.75:
			widest = maxf(widest, absf(v.x))
	return widest


func test_a_grown_bone_bakes_bigger_and_only_once() -> void:
	var host := Node3D.new()
	add_child_autofree(host)
	var plain := LilloPoseBaker.bake_node(host, _character(), "idle", 1, 2.0, PackedStringArray(), 0)
	var grown := LilloPoseBaker.bake_node(host, _character(), "idle", 3, 2.0, PackedStringArray(), 0, {"head": 2.0})
	assert_almost_eq(plain[0].get_aabb().size.y, 2.0, 0.01, "scaled to the asked height")
	assert_almost_eq(grown[0].get_aabb().size.y, 2.0, 0.01, "still the asked height")
	# Unscaled the head is half the body's width; grown twice it is as wide as the body.
	assert_almost_eq(_head_width(plain[0]) / plain[0].get_aabb().size.x, 0.25, 0.02)
	assert_almost_eq(_head_width(grown[0]) / grown[0].get_aabb().size.x, 0.5, 0.02)
	for frame in grown:
		assert_almost_eq(frame.get_aabb().size, grown[0].get_aabb().size, Vector3.ONE * 0.01,
			"every frame grows the head once, not once more per frame")


## A sphere of about 4,000 triangles; `patched` gives every triangle its own patch of the texture,
## which Godot's LOD generator keeps as seams and cannot simplify at all.
func _sphere(patched: bool) -> ArrayMesh:
	var sphere := SphereMesh.new()
	sphere.radial_segments = 64
	sphere.rings = 32
	if not patched:
		var plain := ArrayMesh.new()
		plain.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, sphere.get_mesh_arrays())
		return plain
	var faces := sphere.get_faces()
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in faces.size():
		var patch := i / 3
		tool.set_uv(Vector2(fmod(patch * 0.618, 1.0), fmod(patch * 0.382, 1.0)))
		tool.add_vertex(faces[i])
	tool.generate_normals()
	tool.index()
	var mesh := tool.commit()
	assert_ne(mesh.surface_get_arrays(0)[Mesh.ARRAY_INDEX], null, "an indexed surface, as a baked figure's")
	return mesh


func test_a_mesh_with_no_budget_or_within_it_is_kept() -> void:
	var sphere := _sphere(false)
	assert_same(LilloPoseBaker.simplify(sphere, 0), sphere, "no budget")
	assert_same(LilloPoseBaker.simplify(sphere, 100000), sphere, "already small enough")


func test_a_simplified_mesh_stays_within_its_budget_and_its_shape() -> void:
	var sphere := _sphere(false)
	var simple := LilloPoseBaker.simplify(sphere, 300)
	assert_between(simple.get_faces().size() / 3, 50, 300, "within the budget, still a shape")
	assert_almost_eq(simple.get_aabb().size, sphere.get_aabb().size, Vector3.ONE * 0.15, "the same size")


func test_a_budget_below_every_level_gets_the_smallest_one() -> void:
	var simple := LilloPoseBaker.simplify(_sphere(false), 1)
	assert_between(simple.get_faces().size() / 3, 2, 50, "the smallest level, not nothing")


func test_each_part_keeps_its_share_of_the_budget_and_its_material() -> void:
	var sphere := _sphere(false)
	var two := ArrayMesh.new()
	var paints: Array[StandardMaterial3D] = [StandardMaterial3D.new(), StandardMaterial3D.new()]
	for i in 2:
		two.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, sphere.surface_get_arrays(0))
		two.surface_set_material(i, paints[i])
	var simple := LilloPoseBaker.simplify(two, 600)
	assert_eq(simple.get_surface_count(), 2, "both parts")
	for i in 2:
		assert_same(simple.surface_get_material(i), paints[i], "part %d keeps its material" % i)
		var arrays := simple.surface_get_arrays(i)
		assert_between(arrays[Mesh.ARRAY_INDEX].size() / 3, 50, 300, "part %d keeps about half the budget" % i)


func test_a_mesh_that_cannot_reach_its_budget_keeps_every_triangle_it_must() -> void:
	var sphere := _sphere(true)
	var simple := LilloPoseBaker.simplify(sphere, 300)
	assert_eq(simple.get_faces().size(), sphere.get_faces().size(), "nothing left out to meet the budget")
