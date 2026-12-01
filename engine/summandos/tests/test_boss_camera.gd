extends GutTest

## Screens the game is played on: aspect (width / height), upright or not, and how far down the
## HUD's plate reaches with the boss bar showing (measured on each, rounded up).
const SCREENS := {
	"phone upright": [540.0 / 1170.0, true, 0.17],
	"tablet upright": [600.0 / 960.0, true, 0.2],
	"phone sideways": [1170.0 / 540.0, false, 0.36],
	"tablet sideways": [2560.0 / 1600.0, false, 0.3],
}


## Every boss the game puts on the track (each rank's, and the endless run's up to the size cap)
## fits its fight camera: its top under the HUD, its sides on screen, the squad's front visible.
func test_every_boss_fight_fits_under_the_hud() -> void:
	var looks := []
	for mode in SummandosLevel.Mode.values():
		for number in range(5, SummandosLevel.level_count(mode) + 1, 5):
			looks.append(SummandosLevel.boss_look(mode, number))
	for number in [30, 45, 60]:
		looks.append(SummandosLevel.boss_look(SummandosLevel.Mode.ADULT, number, true))
	for screen in SCREENS:
		var aspect: float = SCREENS[screen][0]
		var upright: bool = SCREENS[screen][1]
		var hud: float = SCREENS[screen][2]
		var fov := SummandosWorld.FOV_UPRIGHT if upright else SummandosWorld.FOV_SIDEWAYS
		var run_rig := SummandosWorld.RIG_UPRIGHT if upright else SummandosWorld.RIG_SIDEWAYS
		for look in looks:
			var extent := SummandosModels.boss_extent(look.model)
			var view := SummandosWorld.fight_rig(run_rig, look.height, extent, fov, upright, aspect, hud)
			var room := SummandosWorld.room_for(view, look.height, extent, fov, upright, aspect, hud)
			assert_gte(room, 0.0, "%s, %s %.1f m" % [screen, look.model, look.height])


## The point the camera looks at is the screen's centre; a higher one is higher on screen, and,
## looking along +z, one at +x is on the left.
func test_screen_points_follow_the_camera() -> void:
	var view := {"height": 5.0, "back": 5.0, "ahead": 10.0, "look_y": 0.0}
	var ahead := SummandosWorld.screen_point(view, Vector3(0, 0, 10), 60.0, true, 0.5)
	assert_almost_eq(ahead, Vector2(0.5, 0.5), Vector2.ONE * 0.001, "the point looked at is the centre")
	var high := SummandosWorld.screen_point(view, Vector3(0, 8, 10), 60.0, true, 0.5)
	assert_lt(high.y, 0.5, "higher up is higher on screen")
	var side := SummandosWorld.screen_point(view, Vector3(2, 0, 10), 60.0, true, 0.5)
	assert_lt(side.x, 0.5, "looking along +z, +x is on the left")


## BOSS_EXTENTS matches the bosses as their clips move them (top and half-width within 6 %).
func test_boss_extents_match_the_models() -> void:
	for file in SummandosModels.BOSS_EXTENTS:
		if SummandosModels.available(file) != file:
			continue
		var measured := _reach(file)
		if measured == Vector3.ZERO:
			continue
		var table: Vector3 = SummandosModels.BOSS_EXTENTS[file]
		assert_almost_eq(table.x, measured.x, 0.06, "%s top" % file)
		assert_almost_eq(table.y, measured.y, 0.06, "%s half-width" % file)


## (top, half-width, reach towards the squad) of `file` over its walk and its blow, as shares of
## the height it is drawn at; zero when its skin cannot be measured.
func _reach(file: String) -> Vector3:
	var height := 2.4
	var holder := SummandosModels.character(file, "Walking_B", height, Color.RED, true)
	if holder == null or not holder.has_meta("player"):
		return Vector3.ZERO
	var player: AnimationPlayer = holder.get_meta("player")
	var box := AABB()
	var first := true
	for clip in ["Walking_B", "2H_Melee_Attack_Chop"]:
		if not player.has_animation(clip):
			continue
		var length := player.get_animation(clip).length
		player.play(clip)
		for i in 8:
			player.seek(length * i / 8.0, true)
			for part: MeshInstance3D in holder.find_children("*", "MeshInstance3D", true, false):
				var skeleton := part.get_node_or_null(part.skeleton) as Skeleton3D
				var posed: Mesh = part.mesh
				var place := _relative(part, holder)
				if part.skin and skeleton:
					skeleton.force_update_all_bone_transforms()
					posed = LilloPoseBaker.skinned(part.mesh, part.skin, skeleton)
					place = _relative(skeleton, holder)
				var piece: AABB = place * posed.get_aabb()
				box = piece if first else box.merge(piece)
				first = false
	holder.free()
	if box.size.y <= 0.0:
		return Vector3.ZERO
	return Vector3(box.end.y, maxf(-box.position.x, box.end.x), -box.position.z) / height


func _relative(node: Node, root: Node) -> Transform3D:
	var place := Transform3D.IDENTITY
	while node != root:
		if node is Node3D:
			place = (node as Node3D).transform * place
		node = node.get_parent()
	return place


## A handful of soldiers is filmed from closer and lower than a crowd, and the camera pulls back
## step by step as the squad grows, reaching the full rig at FULL_RIG_FROM.
func test_a_small_squad_is_filmed_closer() -> void:
	var full := SummandosWorld.RIG_UPRIGHT
	var close := SummandosWorld.run_rig(full, SummandosWorld.pull_back(5))
	assert_lt(close.x, full.x * 0.9, "lower")
	assert_lt(close.y, full.y * 0.7, "nearer")
	assert_eq(SummandosWorld.run_rig(full, SummandosWorld.pull_back(SummandosWorld.FULL_RIG_FROM)), full)
	var last := -1.0
	for soldiers in range(0, 200, 5):
		var pulled := SummandosWorld.pull_back(soldiers)
		assert_gte(pulled, last, "never closer for more soldiers (%d)" % soldiers)
		last = pulled
	var view := {"height": close.x, "back": close.y, "ahead": close.z, "look_y": 0.0}
	var feet := SummandosWorld.screen_point(view, Vector3(0, 0, 0.2), SummandosWorld.FOV_UPRIGHT, true, 540.0 / 1170.0)
	var head := SummandosWorld.screen_point(view, Vector3(0, 1.2, 0.2), SummandosWorld.FOV_UPRIGHT, true, 540.0 / 1170.0)
	var far_view := {"height": full.x, "back": full.y, "ahead": full.z, "look_y": 0.0}
	var far_feet := SummandosWorld.screen_point(far_view, Vector3(0, 0, 0.2), SummandosWorld.FOV_UPRIGHT, true, 540.0 / 1170.0)
	var far_head := SummandosWorld.screen_point(far_view, Vector3(0, 1.2, 0.2), SummandosWorld.FOV_UPRIGHT, true, 540.0 / 1170.0)
	assert_gt(feet.y - head.y, (far_feet.y - far_head.y) * 1.3, "the leader stands at least 30 % taller on screen")
