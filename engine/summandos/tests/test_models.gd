extends GutTest


## A bought model is drawn when this machine has the pack and its free stand-in when not, so
## every boss level has a model either way.
func test_a_missing_bought_model_falls_back_to_a_free_one() -> void:
	for file in SummandosLevel.BOSS_MODELS:
		var shown := SummandosModels.available(file)
		if SummandosModels.present(SummandosModels.DIR + file):
			assert_eq(shown, file)
		else:
			assert_eq(shown, SummandosModels.STAND_INS.get(file, file), file)
	assert_eq(SummandosModels.STAND_INS, {"Skeleton_Golem.glb": "Skeleton_Warrior.glb",
		"Necromancer.glb": "Skeleton_Mage.glb"}, "the Golem fights as a warrior, the Necromancer as a mage")
	for stand_in in SummandosModels.STAND_INS.values():
		assert_does_not_have(SummandosModels.STAND_INS.keys(), stand_in, "%s is free" % stand_in)


## The mage, the Necromancer and the dragon throw fireballs, no other boss does; a stand-in keeps
## the boss's own behaviour.
func test_only_the_mage_the_necromancer_and_the_dragon_throw_fireballs() -> void:
	assert_eq(SummandosLevel.RANGED_BOSSES, ["Skeleton_Mage.glb", "Necromancer.glb", "Dragon.glb"])
	for number in range(5, SummandosLevel.LEVELS_PER_MODE + 1, 5):
		var level := SummandosLevel.generate(SummandosLevel.Mode.EASY, number)
		var boss: Dictionary = level.waves[-1]
		assert_eq(boss.ranged, number in [20, 30], "level %d: the mage is boss 4, the Necromancer boss 6" % number)
		assert_eq(boss.get("burn", 0) > 0, boss.ranged, "level %d: only a ranged boss burns" % number)


## Pistols come as a pair and the bazooka alone, each standing on the ground at the asked length.
func test_weapons_show_as_pistols_or_a_bazooka() -> void:
	var pistols := SummandosModels.weapon(2.0, 1.5)
	var bazooka := SummandosModels.weapon(3.0, 1.5)
	assert_eq(pistols.get_child_count(), 2)
	assert_eq(bazooka.get_child_count(), 1)
	var box := SummandosModels.bounds(bazooka)
	assert_almost_eq(maxf(box.size.x, box.size.z), 1.5, 0.01)
	assert_almost_eq(box.position.y, 0.0, 0.01)
	pistols.free()
	bazooka.free()


## A boss is named after its model; a bought one drawn by its stand-in takes the stand-in's name
## with "II".
func test_every_boss_has_its_own_name() -> void:
	var es := SummandosTexts.for_language("es")
	var en := SummandosTexts.for_language("en")
	assert_eq(SummandosModels.boss_name({"model": "Skeleton_Warrior.glb"}, es), "Rompehuesos")
	assert_eq(SummandosModels.boss_name({"model": "Skeleton_Warrior.glb"}, en), "Bonebreaker")
	assert_eq(SummandosModels.boss_name({"model": "Dragon.glb"}, es), "Alanegra")
	assert_eq(SummandosModels.boss_name({"model": "Dragon.glb"}, en), "Duskwing")
	var golem := SummandosModels.boss_name({"model": "Skeleton_Golem.glb"}, es)
	if SummandosModels.present(SummandosModels.DIR + "Skeleton_Golem.glb"):
		assert_eq(golem, "Gólem de Hueso")
	else:
		assert_eq(golem, "Rompehuesos II")
	for model in SummandosLevel.BOSS_MODELS:
		for texts in [es, en]:
			assert_true(texts.boss_names.has(model), "%s has a name" % model)


## The dragon is our own build (tools/blender/boss.py, committed), so every build has it. Each
## mode's bosses climb from the weakest to its strongest: Recruit and Soldier to the Necromancer,
## Captain to the dragon, Legend's two are the Necromancer and the dragon; the endless run climbs
## from the minion to the dragon at level 30 and goes round again, bigger.
func test_bosses_climb_to_the_strongest_in_every_mode() -> void:
	assert_eq(SummandosModels.available("Dragon.glb"), "Dragon.glb")
	assert_not_null(SummandosModels.scene("Dragon.glb"), "committed, never fetched")
	var Mode := SummandosLevel.Mode
	var climbs := {
		Mode.EASY: ["Skeleton_Minion.glb", "Skeleton_Rogue.glb", "Skeleton_Warrior.glb", "Skeleton_Mage.glb",
			"Skeleton_Golem.glb", "Necromancer.glb"],
		Mode.NORMAL: ["Skeleton_Minion.glb", "Skeleton_Rogue.glb", "Skeleton_Warrior.glb", "Skeleton_Mage.glb",
			"Skeleton_Golem.glb", "Necromancer.glb"],
		Mode.ADULT: ["Skeleton_Rogue.glb", "Skeleton_Warrior.glb", "Skeleton_Mage.glb", "Skeleton_Golem.glb",
			"Necromancer.glb", "Dragon.glb"],
		Mode.EXPERT: ["Necromancer.glb", "Dragon.glb"],
	}
	for mode in climbs:
		var bosses := []
		for number in range(5, SummandosLevel.level_count(mode) + 1, 5):
			bosses.append(SummandosLevel.boss_look(mode, number).model)
		assert_eq(bosses, climbs[mode], "mode %d climbs to its strongest" % mode)
	var endless := []
	for number in range(5, 65, 5):
		endless.append(SummandosLevel.endless(number).boss.model)
	var climb := ["Skeleton_Minion.glb", "Skeleton_Warrior.glb", "Skeleton_Mage.glb", "Skeleton_Golem.glb",
		"Necromancer.glb", "Dragon.glb"]
	assert_eq(endless, climb + climb, "endless: minion to dragon at 30, then round again")
	assert_gt(SummandosLevel.endless(35).boss.height, SummandosLevel.endless(5).boss.height, "bigger the second time")
	assert_true(SummandosLevel.endless(30).waves[-1].ranged, "the dragon breathes fire")


## A bought model whose committed .import file is here without the model (a machine without the
## pack) is not taken for present, so its free stand-in is drawn instead of a failed load.
func test_an_import_file_without_its_model_is_not_a_model() -> void:
	var dir := "res://tests/"
	var path := dir + "Bought_test.glb"
	var remap := ConfigFile.new()
	remap.set_value("remap", "importer", "scene")
	remap.set_value("remap", "type", "PackedScene")
	remap.set_value("remap", "path", "res://.godot/imported/Bought_test.glb-missing.scn")
	remap.save(path + ".import")
	assert_true(ResourceLoader.exists(path), "Godot alone takes the .import file for the model")
	assert_false(SummandosModels.present(path), "only the .import file is there")
	assert_true(SummandosModels.present("res://assets/bosses/Dragon.glb"), "an imported model is")
	DirAccess.remove_absolute(path + ".import")
