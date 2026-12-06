extends GutTest
## Every seat's kits stand out on the pitch, the shooter's shirt stays apart from the keeper's for
## every kind of colour vision, and white text reads on every fill.

const C := preload("res://game/catalog.gd")
const Palette := preload("res://game/palette.gd")
const ArenaView := preload("res://view/arena_view.gd")


func test_every_seat_has_a_kit() -> void:
	for m in C.MANAGERS + [C.GUEST_INFO]:
		assert_true(Palette.KITS.has(m["id"]), m["id"])


func test_every_kit_stands_out_on_the_pitch() -> void:
	for id in Palette.KITS:
		for kit in ["home", "away"]:
			for grass in [Palette.PITCH, Palette.PITCH_LIGHT]:
				var worst := LilloColours.worst_difference(Palette.KITS[id][kit], grass)
				assert_gt(worst, Palette.MIN_DIFFERENCE, "%s %s on the pitch: ΔE %.1f" % [id, kit, worst])


func test_the_shooter_and_the_keeper_look_apart_for_everyone() -> void:
	for shooter in Palette.KITS:
		for keeper in Palette.KITS:
			if shooter == keeper:
				continue
			var shirt := Palette.shirt(shooter)
			var gloves := Palette.keeper_shirt(Palette.shirt(keeper), shirt)
			var worst := LilloColours.worst_difference(shirt, gloves)
			assert_gt(worst, Palette.MIN_DIFFERENCE, "%s shooting at %s: ΔE %.1f" % [shooter, keeper, worst])


func test_the_view_dresses_the_keeper_in_the_palettes_shirt() -> void:
	var shooter := Palette.shirt("fabio")
	var keeper: Array = ArenaView._kit_colours(Palette.shirt("manu"), true, shooter)
	assert_eq(keeper[0], Palette.keeper_shirt(Palette.shirt("manu"), shooter))


func test_white_text_reads_on_every_seat_fill() -> void:
	for id in Palette.KITS:
		var ratio := LilloColours.contrast(Palette.fill(id), Color.WHITE)
		assert_gt(ratio, 4.5, "%s: %.2f:1" % [id, ratio])
