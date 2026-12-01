extends GutTest

## The operations a Recruit gate may show, and the first character of its sign for each.
const RECRUIT_SIGNS := ["+", "−", "×", "÷"]


## In Recruit the sign's colour (teal grows, purple shrinks) is never the only clue: every sign
## starts with its operation, and the text is the same white on either colour.
func test_recruit_gates_say_their_operation_not_only_their_colour() -> void:
	for number in range(1, SummandosLevel.LEVELS_PER_MODE + 1):
		var level := SummandosLevel.generate(SummandosLevel.Mode.EASY, number)
		for row in level.rows:
			for side in [row.left, row.right]:
				if not side.has("gate"):
					continue
				var label: String = side.gate.label()
				assert_has(RECRUIT_SIGNS, label.left(1), "Recruit %d: %s" % [number, label])
				assert_true(label.substr(1).is_valid_int(), "Recruit %d: %s shows a plain number" % [number, label])
	for theme in SummandosPalette.NAMES:
		var palette := SummandosPalette.named(theme)
		assert_ne(palette.sign_good, palette.sign_bad, theme)
		assert_gte(LilloColours.contrast(palette.sign_text, palette.sign_good), 4.5, "%s: text on a growing sign" % theme)
		assert_gte(LilloColours.contrast(palette.sign_text, palette.sign_bad), 4.5, "%s: text on a shrinking sign" % theme)


## On a small upright phone (540 px wide) a plain sign's operation stands at least 16 px tall even
## at its farthest, and the next row's operations stand clear above the row in front, with the camera
## close to a small squad or back for a crowd.
func test_far_signs_read_over_the_row_in_front_on_a_small_phone() -> void:
	var aspect := 540.0 / 960.0
	for pulled in [0.0, 1.0]:
		var rig := SummandosWorld.run_rig(SummandosWorld.RIG_UPRIGHT, pulled)
		var view := {"height": rig.x, "back": rig.y, "ahead": rig.z, "look_y": 0.0}
		for near in [SummandosWorld.BOARD_NEAR, 20.0, 26.0]:
			var far: float = near + SummandosLevel.ROW_GAP
			var front := SummandosWorld.board_at(near)
			var behind := SummandosWorld.board_at(far)
			var front_top := _on_screen(view, front.y + front.x * SummandosWorld.SIGN_HEIGHT * 0.5, near, aspect)
			var letters_bottom := behind.y - behind.x * SummandosWorld.GATE_FONT * SummandosWorld.LABEL_PIXEL * 0.35
			var behind_bottom := _on_screen(view, letters_bottom, far, aspect)
			assert_lt(behind_bottom, front_top, "rows at %d and %d m, camera %s" % [near, far, pulled])
		var farthest := SummandosWorld.board_at(SummandosWorld.BOARD_FAR + 10.0)
		var letters: float = SummandosWorld.GATE_FONT * SummandosWorld.LABEL_PIXEL * 0.7 * farthest.x
		var tall := (_on_screen(view, farthest.y - letters * 0.5, SummandosWorld.BOARD_FAR + 10.0, aspect)
			- _on_screen(view, farthest.y + letters * 0.5, SummandosWorld.BOARD_FAR + 10.0, aspect)) * 960.0
		assert_gte(tall, 16.0, "letters %.1f px tall far ahead, camera %s" % [tall, pulled])


## How far down a small phone's screen (0 top, 1 bottom) a point `height` m up and `ahead` m in
## front of the squad is drawn.
func _on_screen(view: Dictionary, height: float, ahead: float, aspect: float) -> float:
	return SummandosWorld.screen_point(view, Vector3(2.5, height, ahead), SummandosWorld.FOV_UPRIGHT, true, aspect).y
