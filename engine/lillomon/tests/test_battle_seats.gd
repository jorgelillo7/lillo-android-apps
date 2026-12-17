extends GutTest
## On a screen on its side, a trainer and the two status boxes each have their place.


func test_a_trainer_stands_in_sight_beside_the_status_boxes_on_every_sideways_screen() -> void:
	for wide: float in [827.0, 960.0, 1280.0, 1560.0]:
		for file: String in ResourceLoader.list_directory("res://assets/trainers"):
			var art: Vector2 = load("res://assets/trainers/" + file).get_size()
			var figure := art.x * LillomonBattleView.TRAINER_TALL / art.y
			var seats := LillomonBattleView.wide_seats(wide, 16.0, 16.0, figure)
			var side := (wide - 32.0 - LillomonBattleView.ARENA_GAP) / 2.0
			var foe_side := 16.0 + side + LillomonBattleView.ARENA_GAP
			var middle: float = foe_side + (side - 256.0) / 2.0 + seats.trainer
			assert_lte(middle + figure / 2.0, wide, "%s is whole on a screen %d wide" % [file, wide])
			var starts: float = foe_side - seats.pull
			assert_lte(starts + seats.foe, middle - minf(figure, LillomonBattleView.TRAINER_CLEAR) / 2.0, "%s's face is clear of the box at %d" % [file, wide])
			assert_lte(16.0 + seats.mine, starts, "the two boxes do not touch at %d" % wide)
	assert_eq(LillomonBattleView.wide_seats(1280.0, 16.0, 16.0, 0.0).pull, 0.0, "with nobody there the box keeps its half")
