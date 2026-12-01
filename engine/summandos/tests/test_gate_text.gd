extends GutTest


## Every text a generated level puts on a gate (the operation, the equation under it, a weapon's
## name) fits inside its sign at a readable size, in both languages.
func test_every_gate_text_fits_its_gate() -> void:
	var too_wide := []
	for language in ["es", "en"]:
		var texts := SummandosTexts.for_language(language)
		for mode in SummandosLevel.Mode.values():
			for number in range(1, SummandosLevel.level_count(mode) + 1):
				for row in SummandosLevel.generate(mode, number).rows:
					for side in [row.left, row.right]:
						var lines := {}
						if side.has("gate"):
							var gate: LilloGate = side.gate
							var sizes := SummandosWorld.gate_font_sizes(gate.label(), gate.note)
							lines[gate.label()] = sizes.x
							if gate.note != "":
								lines[gate.note] = sizes.y
						else:
							var weapon := "%s ×%d" % [texts.weapons[int(side.weapon)], int(side.weapon)]
							lines[weapon] = SummandosWorld.fit_font_size(weapon, 110, SummandosWorld.GATE_TEXT_WIDTH)
						for line in lines:
							if SummandosWorld.text_width(line, lines[line]) > SummandosWorld.GATE_TEXT_WIDTH:
								too_wide.append("%s (mode %d level %d)" % [line, mode, number])
	assert_eq(too_wide, [], "gate texts wider than their gate")


func test_a_long_equation_shrinks_and_a_short_one_stays_big() -> void:
	var width := SummandosWorld.GATE_TEXT_WIDTH
	assert_lt(SummandosWorld.fit_font_size("+x  3x+4=x+18", 200, width), SummandosWorld.fit_font_size("+5", 200, width))
	assert_eq(SummandosWorld.fit_font_size("+5", 200, width), 200)
	assert_eq(SummandosWorld.gate_font_sizes("+5", "").x, SummandosWorld.GATE_FONT, "a short operation stays at full size")
