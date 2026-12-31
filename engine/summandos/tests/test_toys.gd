extends GutTest

## The desk world drawn with `--soldier=pencil`: blots, shots, boards and boss, and that none of it is there,
## nor changes a run, without the option.

const TEXTS := ["es", "en"]


func _world(soldier: String) -> SummandosWorld:
	var world := SummandosWorld.new(SummandosPalette.named("sunset"), SummandosTexts.for_language("es"))
	world.soldier_name = soldier
	add_child_autofree(world)
	return world


## Runs level 10 of Recruit for `seconds`, drawn by `world` when there is one: what it came to, step by step.
func _played(world: SummandosWorld, seconds: float) -> Array:
	var level := SummandosLevel.generate(SummandosLevel.Mode.EASY, 10)
	var run := SummandosRun.new(level)
	run.think_enabled = false
	if world:
		world.reset(level)
	var seen := []
	for i in int(seconds * 30):
		run.steer(run.steer_hint(2.5))
		run.step(1.0 / 30.0)
		if world:
			world.draw_run(run, 1.0 / 30.0)
		seen.append([run.soldiers, run.kills, run.z, run.damage, run.state])
	return seen


func test_without_the_option_nothing_of_the_desk_is_there() -> void:
	var world := _world("")
	assert_null(world.toys)
	assert_null(world.desk)
	assert_null(world.soldier_shadows)
	assert_not_null(world.scenery)
	_played(world, 3.0)
	assert_eq(world.stood_off, Vector3.ONE, "the camera stands where it always did")
	assert_eq(world.find_children("*", "MultiMeshInstance3D", true, false).filter(func(n: Node) -> bool: return n is SummandosBits).size(), 0)
	assert_eq(world.weapon_text(2.0), "PISTOLAS ×2")
	for board in [world.row_nodes[0].get_meta("sides")[0]]:
		assert_false(board.has_meta("chalk"))


func test_the_look_never_changes_a_run() -> void:
	var plain := _played(null, 24.0)
	assert_eq(_played(_world(""), 24.0), plain)
	assert_eq(_played(_world("pencil"), 24.0), plain)


func test_every_enemy_of_a_wave_is_a_blot_and_the_fallen_drop_soon_after() -> void:
	var world := _world("pencil")
	var level := SummandosLevel.stress()
	level.waves = [{"z": 40.0, "count": 130, "hp": 3.0}]
	var run := SummandosRun.new(level)
	world.reset(level)
	var gone := -1
	for i in 240:
		run.step(1.0 / 30.0)
		world.draw_run(run, 1.0 / 30.0)
		var alive: int = 0 if run.waves.is_empty() else run.waves[0].count
		var drawn := world.toys.blots.view.multimesh.visible_instance_count
		assert_between(drawn, alive, 130)
		if run.waves.is_empty() and gone < 0:
			gone = i
		if gone >= 0 and i > gone + 45:
			assert_eq(drawn, 0, "a wave shot down in the run is gone from the picture a second and a half later")
	assert_gt(gone, 0)
	assert_false(world.toys.firing)


## The picture brings a wave closer, never past the squad nor out of order, and moves none that is far.
func test_a_wave_is_drawn_nearer_only_within_reach() -> void:
	var before := 0.0
	for step in range(10, 700):
		var away := step * 0.1
		var drawn := SummandosBlots.drawn_at(away)
		assert_gt(drawn, before - 0.001)
		assert_lte(drawn, away + 0.001)
		before = drawn
	assert_eq(SummandosBlots.drawn_at(1.0), 1.0, "it touches the squad when the run says so")
	assert_eq(SummandosBlots.drawn_at(60.0), 60.0)
	assert_lt(SummandosBlots.drawn_at(SummandosRun.RANGE), SummandosRun.RANGE * 0.55)


## Whoever plays sees at a glance that the shots are his: every weapon, squad colour and theme.
func test_every_shot_takes_the_squad_s_colour() -> void:
	var meshes := SummandosDesk.meshes_of(SummandosToys.MODELS)
	for theme in SummandosPalette.NAMES:
		for squad in SummandosPalette.SQUADS:
			var colours := SummandosPalette.named(theme, squad)
			var arsenal: SummandosArsenal = autofree(SummandosArsenal.new(meshes, colours))
			var name := "%s, %s" % [squad, theme]
			assert_eq(arsenal.streak, colours.squad, name)
			assert_eq(arsenal.confetti_colours[0], colours.squad, name)
			for scrap: Color in arsenal.confetti_colours:
				assert_almost_eq(scrap.h, Color(colours.squad).h, 0.02, name)
			var painted: PackedColorArray = arsenal.stubs.multimesh.mesh.surface_get_arrays(0)[Mesh.ARRAY_COLOR]
			var paint := Color(colours.squad).srgb_to_linear()
			var hue := 0
			for colour in painted:
				hue += int(absf(colour.h - paint.h) < 0.03 and absf(colour.s - paint.s) < 0.06)
			assert_gt(hue, painted.size() / 10, "the pencils shot are the soldiers' colour: " + name)
			for deck in ["ruler", "ruler_grain"]:
				var apart := maxf(LilloColours.worst_difference(arsenal.edge, colours[deck]), LilloColours.worst_difference(colours.squad, colours[deck]))
				assert_gt(apart, SummandosPalette.MIN_DIFFERENCE, "%s against the %s" % [name, deck])


func test_a_bigger_squad_fires_a_thicker_stream_from_its_whole_front() -> void:
	for kind in SummandosArsenal.WEAPONS.size():
		assert_gt(SummandosArsenal.rate(kind, 200), SummandosArsenal.rate(kind, 20) * 1.4)
		assert_eq(SummandosArsenal.rate(kind, 5000), float(SummandosArsenal.WEAPONS[kind].many), "up to what a phone draws")
	var crowd := SummandosSoldiers.crowd(200, 6.0, 5.0, 0.3)
	var xs: Array = crowd.front.map(func(i: int) -> float: return crowd.points[i].x)
	var all: Array = Array(crowd.points).map(func(p: Vector3) -> float: return p.x)
	assert_gt(xs.max() - xs.min(), (all.max() - all.min()) * 0.9)


func test_ink_stays_apart_from_every_squad_and_the_ruler_for_everyone() -> void:
	for theme in SummandosPalette.NAMES:
		for squad in SummandosPalette.SQUADS:
			var colours := SummandosPalette.named(theme, squad)
			for other in ["squad", "ruler", "ruler_grain"]:
				var worst := LilloColours.worst_difference(colours.ink, colours[other])
				assert_gt(worst, SummandosPalette.MIN_DIFFERENCE, "ink against the %s %s in %s: ΔE %.1f" % [squad, other, theme, worst])


func test_each_weapon_has_its_shots_and_its_name_fits() -> void:
	assert_eq([1.0, 2.0, 3.0, 6.0].map(SummandosArsenal.weapon_for), [0, 1, 2, 2])
	for language in TEXTS:
		var names: Dictionary = SummandosTexts.for_language(language).desk_weapons
		for times in [2, 3]:
			var text := "%s ×%d" % [names[times], times]
			var size := SummandosToys.name_size(text)
			assert_gte(size, SummandosToys.NAME_FONT, text)
			assert_lte(SummandosWorld.text_width(text, size), SummandosWorld.GATE_TEXT_WIDTH, text)


## No shot is ever drawn over the number of the gate in front, near or far, whatever the squad's size.
func test_shots_fly_below_the_numbers_on_the_gates() -> void:
	assert_lt(SummandosArsenal.MUZZLE + 0.8, SummandosArsenal.LOW + 0.02)
	for soldiers in [5, 60, 200, 600]:
		var rig := SummandosWorld.run_rig(SummandosWorld.RIG_UPRIGHT, SummandosWorld.pull_back(soldiers)) * SummandosSoldiers.stand_off(soldiers)
		var view := {"height": rig.x, "back": rig.y, "ahead": rig.z, "look_y": 0.0}
		for ahead in range(4, 30):
			var board := SummandosWorld.board_at(ahead)
			var letters := board.y - board.x * SummandosWorld.GATE_FONT * SummandosWorld.LABEL_PIXEL * 0.35
			var bottom := SummandosWorld.screen_point(view, Vector3(0, letters, ahead), SummandosWorld.FOV_UPRIGHT, true, 0.45).y
			for z in range(1, ahead + 1):
				var shot := SummandosWorld.screen_point(view, Vector3(0, SummandosArsenal.LOW, z), SummandosWorld.FOV_UPRIGHT, true, 0.45).y
				assert_gt(shot, bottom, "%d soldiers, a gate %d m ahead, a shot at %d m" % [soldiers, ahead, z])


## With the camera standing back for a big squad, a far sign's letters are as tall as they are today.
func test_far_boards_read_as_big_behind_a_big_squad() -> void:
	var heights := []
	for stand in [Vector3.ONE, SummandosSoldiers.stand_off(600)]:
		var rig: Vector3 = SummandosWorld.RIG_UPRIGHT * (stand as Vector3)
		var view := {"height": rig.x, "back": rig.y, "ahead": rig.z, "look_y": 0.0}
		var board := SummandosWorld.board_at(50.0, Vector2(SummandosWorld.BOARD_GROWTH * stand.y, SummandosWorld.BOARD_LIFT))
		var letters := SummandosWorld.GATE_FONT * SummandosWorld.LABEL_PIXEL * 0.7 * board.x
		heights.append(SummandosWorld.screen_point(view, Vector3(2, board.y - letters * 0.5, 50), SummandosWorld.FOV_UPRIGHT, true, 0.45).y
			- SummandosWorld.screen_point(view, Vector3(2, board.y + letters * 0.5, 50), SummandosWorld.FOV_UPRIGHT, true, 0.45).y)
	assert_gte(heights[1], heights[0])


func test_every_boss_has_its_piece_of_stationery_and_fits_the_screen() -> void:
	assert_eq(SummandosCast.BOSSES.keys(), SummandosLevel.BOSS_MODELS, "the game's own bosses, by their own ids")
	var files := {}
	for boss: String in SummandosCast.BOSSES:
		var file := SummandosCast.boss_file(boss)
		files[file] = true
		assert_true(SummandosModels.BOSS_EXTENTS.has(file), file)
		var extent: Vector3 = SummandosModels.BOSS_EXTENTS[file]
		for height in [5.0, 7.0, 9.0]:
			for upright in [true, false]:
				var rig := SummandosWorld.RIG_UPRIGHT if upright else SummandosSoldiers.RIG_SIDEWAYS
				var fov := SummandosWorld.FOV_UPRIGHT if upright else SummandosWorld.FOV_SIDEWAYS
				var aspect := 0.45 if upright else 2.2
				var hud := 0.2 if upright else 0.28
				var view := SummandosWorld.fight_rig(rig, height, extent, fov, upright, aspect, hud)
				assert_gte(SummandosWorld.room_for(view, height, extent, fov, upright, aspect, hud), 0.0, "%s %.0f m, upright %s" % [file, height, upright])
		var model := SummandosCast.boss({"model": boss, "colour": 0}, "Idle_Combat", 2.0, SummandosPalette.named("sunset"))
		var player: AnimationPlayer = model.get_meta("player")
		for clip in ["Walking_B", "2H_Melee_Attack_Chop", "Idle_Combat"]:
			assert_true(player.has_animation(clip), "%s %s" % [file, clip])
		var triangles := 0
		for part: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
			triangles += _triangles(part.mesh)
		assert_lte(triangles, 2600, file)
		model.free()
	assert_eq(files.size(), SummandosCast.BOSSES.size(), "no two alike")


func test_a_boss_keeps_its_id_and_takes_its_name_on_paper() -> void:
	for language in ["es", "en"]:
		var plain := SummandosTexts.for_language(language)
		var paper := SummandosTexts.on_paper(plain)
		for boss: String in SummandosLevel.BOSS_MODELS:
			assert_true(paper.boss_names.has(boss), "%s %s" % [language, boss])
		assert_eq(paper.leaders.keys(), plain.leaders.keys(), language)
		assert_eq(paper.marks.size(), 4, language)
		for boss: String in plain.boss_names:
			assert_ne(paper.boss_names[boss], plain.boss_names[boss], boss)
	var world := _world("pencil")
	world.texts = SummandosTexts.on_paper(world.texts)
	for number in [5, 10, 15, 20]:
		var level := SummandosLevel.generate(SummandosLevel.Mode.EASY, number)
		world.reset(level)
		assert_eq(world.boss_extent, SummandosModels.BOSS_EXTENTS[SummandosCast.boss_file(level.boss.model)])
		assert_eq(world.boss_title, world.texts.boss_names[level.boss.model])


func test_a_phone_can_carry_what_repeats() -> void:
	var toys := SummandosDesk.meshes_of(SummandosToys.MODELS)
	assert_lte(_triangles(toys.blot), SummandosWorld.ENEMY_TRIANGLES)
	for name in ["stub", "staple", "dart", "drop", "curl"]:
		assert_lte(_triangles(toys[name]), 130, name)
	var pencil := SummandosDesk.meshes_of("res://assets/soldiers/pencil.glb")
	for held in SummandosToys.HELD:
		assert_lte(_triangles(pencil.pencil) + _triangles(pencil[held]), SummandosWorld.SQUAD_TRIANGLES, held)


func _triangles(mesh: Mesh) -> int:
	return mesh.surface_get_arrays(0)[Mesh.ARRAY_INDEX].size() / 3


## The drawings that pop up at the sides never reach over the ruler, so never cover a gate or the squad.
func test_the_pop_up_drawings_stay_off_the_ruler() -> void:
	var stands := _world("pencil").desk.notebook.stands
	assert_gt(stands.size(), 0)
	for place in stands:
		assert_gt(absf(place.origin.x) - place.basis.get_scale().x * 0.5, SummandosWorld.TRACK_WIDTH * 0.5)


func test_day_and_night_name_a_drawing_for_the_sky() -> void:
	for theme in SummandosPalette.NAMES:
		assert_has(SummandosNotebook.CARDS, SummandosPalette.named(theme).sky_card)


## The bosses' colours: none near the purple of the blots and of the gates that take away, each apart from
## the next ones in the gallery, and all but two apart from every squad. The highlighter's yellow and the
## glue's orange are near a squad's own; the black cap and the white bottle set those two apart.
func test_each_boss_has_a_colour_of_its_own() -> void:
	var names := SummandosCast.COLOURS.keys()
	assert_eq(names, SummandosCast.BOSSES.keys())
	for i in names.size():
		var colour: Color = SummandosCast.COLOURS[names[i]]
		for theme in SummandosPalette.NAMES:
			for squad in SummandosPalette.SQUADS:
				var palette := SummandosPalette.named(theme, squad)
				for key in ["ink", "sign_bad", "bad_floor"]:
					assert_gt(LilloColours.worst_difference(colour, palette[key]), SummandosPalette.MIN_DIFFERENCE, "%s, %s of %s" % [names[i], key, theme])
				if names[i] not in ["Skeleton_Mage.glb", "Necromancer.glb"]:
					assert_gt(LilloColours.worst_difference(colour, palette.squad), SummandosPalette.MIN_DIFFERENCE, "%s, squad %s of %s" % [names[i], squad, theme])
				assert_gt(LilloColours.worst_difference(colour, palette.ruler), 15.0, "%s, ruler %s of %s" % [names[i], squad, theme])
		if i > 0:
			assert_gt(LilloColours.worst_difference(colour, SummandosCast.COLOURS[names[i - 1]]), SummandosPalette.MIN_DIFFERENCE, "%s after its neighbour" % names[i])


## The orange squad runs on steel: the wooden ruler is nearly its colour.
func test_the_ruler_stands_apart_from_the_squad() -> void:
	for squad in SummandosPalette.SQUADS:
		var palette := SummandosPalette.named("sunset", squad)
		assert_gt(LilloColours.worst_difference(palette.squad, palette.ruler), 25.0, squad)
