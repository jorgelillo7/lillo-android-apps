extends GutTest


## Fosforita, Pegamoco and Compasaurio throw balls of ink, no other boss does.
func test_only_three_bosses_throw_ink() -> void:
	assert_eq(SummandosLevel.RANGED_BOSSES, ["Skeleton_Mage.glb", "Necromancer.glb", "Dragon.glb"])
	for number in range(5, SummandosLevel.LEVELS_PER_MODE + 1, 5):
		var level := SummandosLevel.generate(SummandosLevel.Mode.EASY, number)
		var boss: Dictionary = level.waves[-1]
		assert_eq(boss.ranged, number in [20, 30], "level %d: they are bosses 4 and 6" % number)
		assert_eq(boss.get("burn", 0) > 0, boss.ranged, "level %d: only a ranged boss burns" % number)


## Each mode's bosses climb from the weakest to its strongest, and Legend's two are the strongest pair; the
## endless run climbs from the weakest to the strongest at level 30 and goes round again, bigger.
func test_bosses_climb_to_the_strongest_in_every_mode() -> void:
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
	assert_eq(endless, climb + climb, "endless: the strongest at 30, then round again")
	assert_gt(SummandosLevel.endless(35).boss.height, SummandosLevel.endless(5).boss.height, "bigger the second time")
	assert_true(SummandosLevel.endless(30).waves[-1].ranged, "it throws ink")


## Within a mode no boss comes twice, and each is bigger than the last.
func test_no_two_bosses_in_a_mode_are_the_same_and_each_is_bigger() -> void:
	for mode in SummandosLevel.Mode.values():
		var seen := {}
		var last_height := 0.0
		for number in range(5, SummandosLevel.level_count(mode) + 1, 5):
			var look := SummandosLevel.boss_look(mode, number)
			assert_false(seen.has(look.model), "mode %d level %d repeats %s" % [mode, number, look.model])
			seen[look.model] = true
			assert_gt(look.height, last_height)
			last_height = look.height
			assert_eq(SummandosLevel.generate(mode, number).boss, look, "the level carries its boss")


## The endless run's bosses grow up to the ninth's size (level 45) and stay there.
func test_endless_bosses_grow_to_a_cap() -> void:
	var last_height := 0.0
	for number in range(5, 185, 5):
		var look := SummandosLevel.boss_look(SummandosLevel.Mode.ADULT, number, true)
		if number <= 45:
			assert_gt(look.height, last_height, "endless level %d is bigger" % number)
		else:
			assert_eq(look.height, last_height, "endless level %d keeps the cap" % number)
		last_height = look.height
	assert_eq(last_height, 9.0)
