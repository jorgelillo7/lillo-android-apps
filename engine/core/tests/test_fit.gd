extends GutTest
## A card too tall for the screen moves up, then shrinks.


func _hung(height: float, room: float, top := 90.0) -> Control:
	var screen := Control.new()
	add_child_autofree(screen)
	screen.size = Vector2(720, room)
	var card := PanelContainer.new()
	card.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	card.custom_minimum_size.y = height
	LilloFit.hang(screen, card, top)
	await wait_process_frames(2)
	return card


func test_a_card_with_room_stays_where_it_was_put() -> void:
	var card := await _hung(500, 1280)
	assert_eq(card.get_global_rect(), Rect2(0, 90, 720, 500))


func test_a_card_a_little_too_tall_moves_up_at_its_own_size() -> void:
	var card := await _hung(800, 868)
	assert_eq(card.get_global_transform().get_scale().x, 1.0)
	assert_almost_eq(card.get_global_rect().end.y, 858.0, 0.5)


func test_a_card_taller_than_the_screen_shrinks_and_follows_a_turn() -> void:
	var card := await _hung(1000, 728)
	var shown := card.get_global_rect()
	assert_almost_eq(shown.position.y, 10.0, 0.5)
	assert_almost_eq(shown.end.y, 718.0, 0.5)
	assert_almost_eq(shown.get_center().x, 360.0, 0.5, "round its middle")
	(card.get_parent().get_parent() as Control).size.y = 1280
	await wait_process_frames(2)
	assert_eq(card.get_global_rect(), Rect2(0, 90, 720, 1000))


func test_a_card_wider_than_the_screen_shrinks_in_the_middle_and_goes_back() -> void:
	var card := await _hung(300, 1280)
	card.custom_minimum_size.x = 1000
	await wait_process_frames(2)
	var shown := card.get_global_rect()
	assert_almost_eq(shown.position.x, 10.0, 0.5)
	assert_almost_eq(shown.end.x, 710.0, 0.5)
	assert_almost_eq(shown.position.y, 90.0, 0.5, "as far down as it was put")
	card.custom_minimum_size.x = 0
	await wait_process_frames(2)
	assert_eq(card.get_global_rect(), Rect2(0, 90, 720, 300))


func test_a_centred_card_shrinks_about_the_middle_only_when_it_must() -> void:
	for need in [Vector2(500, 600), Vector2(500, 1000), Vector2(900, 600)]:
		var screen := Control.new()
		add_child_autofree(screen)
		screen.size = Vector2(720, 800)
		var centre := CenterContainer.new()
		centre.set_anchors_preset(Control.PRESET_FULL_RECT)
		screen.add_child(centre)
		var card := PanelContainer.new()
		card.custom_minimum_size = need
		centre.add_child(card)
		LilloFit.centre(centre, card)
		await wait_process_frames(3)
		var shown := card.get_global_rect()
		assert_true(Rect2(9, 9, 702, 782).encloses(shown), "%s shows at %s" % [need, shown])
		assert_almost_eq(shown.get_center(), Vector2(360, 400), Vector2.ONE)
		assert_eq(shown.size == need, need == Vector2(500, 600))


func test_a_card_freed_before_its_fit_leaves_no_error() -> void:
	var screen := Control.new()
	add_child_autofree(screen)
	var card := PanelContainer.new()
	LilloFit.hang(screen, card, 0.0).free()
	await wait_process_frames(2)
	assert_eq(screen.get_child_count(), 0)
