extends GutTest
## LilloUnlockRow: an earned choice is picked and ringed; one not earned stays unpicked, says so,
## and wears a padlock.

var drawn := {}


func _row(locked: Array, chosen := 0) -> LilloUnlockRow:
	drawn.clear()
	var row := LilloUnlockRow.new(locked, chosen, func(_canvas: Control, index: int, _size: float) -> void:
		drawn[index] = true, Color.WHITE, 48.0)
	add_child_autofree(row)
	return row


func test_an_earned_choice_is_picked() -> void:
	var row := _row([false, false, true])
	watch_signals(row)
	row.press(1)
	assert_eq(row.selected, 1)
	assert_signal_emitted_with_parameters(row, "picked", [1])
	assert_signal_not_emitted(row, "locked_picked")


func test_a_choice_not_earned_is_never_picked() -> void:
	var row := _row([false, true, true], 0)
	watch_signals(row)
	row.press(2)
	assert_eq(row.selected, 0, "the choice stays")
	assert_signal_emitted_with_parameters(row, "locked_picked", [2])
	assert_signal_not_emitted(row, "picked")
	row.press(9)
	assert_eq(row.selected, 0, "a choice out of range does nothing")


func test_every_choice_is_drawn_and_only_locked_ones_wear_a_padlock() -> void:
	var row := _row([false, true, false])
	await wait_process_frames(2)
	assert_eq(drawn.keys().size(), 3, "the game draws every choice")
	assert_eq(row.buttons.size(), 3)
	assert_eq(row.buttons[0].get_child_count(), 0)
	assert_eq(row.buttons[1].get_child_count(), 1, "a padlock over the one not earned")
	assert_lt(row.buttons[1].self_modulate.a, 1.0, "and dimmed")
