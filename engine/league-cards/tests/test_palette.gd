extends GutTest
## Type colours and every seat's kits stay apart for every kind of colour vision; text reads.

const C := preload("res://game/catalog.gd")
const Palette := preload("res://game/palette.gd")


func test_type_colours_stay_apart_for_everyone() -> void:
	var types: Array = Palette.TYPE.keys()
	for i in types.size():
		for j in range(i + 1, types.size()):
			var worst := LilloColours.worst_difference(Palette.TYPE[types[i]], Palette.TYPE[types[j]])
			assert_gt(worst, Palette.MIN_DIFFERENCE, "%s against %s: ΔE %.1f" % [types[i], types[j], worst])


func test_every_seat_has_a_kit() -> void:
	for m in C.MANAGERS + [C.GUEST_INFO]:
		assert_true(Palette.KITS.has(m["id"]), m["id"])


func test_every_kit_stands_out_on_the_pitch() -> void:
	for id in Palette.KITS:
		for kit in ["home", "away"]:
			for grass in [Palette.PITCH, Palette.PITCH_LIGHT]:
				var worst := LilloColours.worst_difference(Palette.KITS[id][kit], grass)
				assert_gt(worst, Palette.MIN_DIFFERENCE, "%s %s on the pitch: ΔE %.1f" % [id, kit, worst])


func test_both_teams_of_any_duel_look_apart_for_everyone() -> void:
	var away := 0
	for player in Palette.KITS:
		for rival in Palette.KITS:
			if player == rival:
				continue
			var kits := Palette.kits(player, rival)
			assert_eq(kits[0], Palette.KITS[player]["home"], "the player always plays at home")
			var worst := LilloColours.worst_difference(kits[0], kits[1])
			assert_gt(worst, Palette.MIN_DIFFERENCE, "%s against %s: ΔE %.1f" % [player, rival, worst])
			if kits[1] == Palette.KITS[rival]["away"]:
				away += 1
	assert_between(away, 1, 40, "the rival changes kit only when the home kits clash")


func test_a_stars_cap_stands_out_on_every_kit() -> void:
	for id in Palette.KITS:
		for kit in ["home", "away"]:
			var body: Color = Palette.KITS[id][kit]
			var worst := LilloColours.worst_difference(Palette.star_cap(body), body)
			assert_gt(worst, Palette.MIN_DIFFERENCE, "%s %s: ΔE %.1f" % [id, kit, worst])


func test_white_text_reads_on_every_seat_fill() -> void:
	for id in Palette.KITS:
		var ratio := LilloColours.contrast(Palette.fill(id), Color.WHITE)
		assert_gt(ratio, 4.5, "%s: %.2f:1" % [id, ratio])
