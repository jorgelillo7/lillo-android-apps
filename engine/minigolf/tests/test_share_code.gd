extends GutTest
## The share code: a round trip keeps the run; truncated, oversized, tampered and out-of-range
## codes are refused; codes are found in pasted text; a ghost fits a link.

const AVATARS := 12
const BALLS := 6


func _run(day := 20789, name := "Lola") -> Dictionary:
	var holes := []
	for id in MinigolfDaily.round_of(day):
		var hole := MinigolfCourses.by_id(id)
		var played := MinigolfDemo.play(hole, hole.solution, 60)
		holes.append({"hole": id, "ticks": played.ticks, "strokes": played.strokes, "ghost": played.ghost})
	return {"day": day, "id": 4242, "name": name, "avatar": 3, "ball": 2, "holes": holes}


func test_a_code_carries_the_whole_run() -> void:
	var run := _run()
	var code := MinigolfShareCode.encode(run)
	assert_true(code.begins_with("PD1"))
	var back := MinigolfShareCode.decode(code, AVATARS, BALLS)
	assert_eq(back.day, 20789)
	assert_eq(back.id, 4242)
	assert_eq(back.name, "Lola")
	assert_eq([back.avatar, back.ball], [3, 2])
	assert_eq(back.holes.size(), 3)
	for i in 3:
		assert_eq(back.holes[i].hole, run.holes[i].hole)
		assert_eq(back.holes[i].ticks, run.holes[i].ticks)
		assert_eq(back.holes[i].strokes, run.holes[i].strokes)
	assert_eq(MinigolfShareCode.total(back), MinigolfShareCode.total(run))


func test_a_ghost_starts_with_the_first_shot() -> void:
	var hole := MinigolfCourses.by_id("coast-4")
	var sim := MinigolfSim.new(hole)
	var ghost := MinigolfGhost.new()
	for t in 600:
		if t == 300:
			sim.shoot(float(hole.solution[0][0]), float(hole.solution[0][1]))
		ghost.follow(sim)
		sim.step()
		if sim.holed:
			break
	ghost.record(sim.position)
	assert_true(sim.holed)
	assert_eq(ghost.points[0], hole.to_world(hole.tee) + Vector3(0, MinigolfSim.RADIUS, 0), "the first sample is the tee as the ball is struck")
	assert_eq(ghost.at(0.0), ghost.points[0])
	var code := MinigolfShareCode.encode({"day": 20789, "id": 1, "name": "A", "avatar": 0, "ball": 0,
		"kind": MinigolfShareCode.KIND_CHALLENGE, "holes": [{"hole": hole.id, "ticks": sim.clock(), "strokes": 1, "ghost": ghost}]})
	assert_false(MinigolfShareCode.read(code).is_empty(), "five seconds lining up the putt still make a good code")


## A putt off Coast 2's boardwalk, then the reference run: {sim, ghost}.
func _run_with_a_fall() -> Dictionary:
	var hole := MinigolfCourses.by_id("coast-2")
	var sim := MinigolfSim.new(hole)
	var ghost := MinigolfGhost.new()
	sim.position = hole.to_world(Vector2(1.5, 2.5)) + Vector3(0, MinigolfSim.RADIUS, 0)
	sim.shoot(0.0, 0.6)
	for t in 60 * 20:
		ghost.follow(sim)
		sim.step()
		if sim.falls > 0 and sim.elapsed() % 60 == 0:
			break
	for t in 60:
		ghost.follow(sim)
		sim.step()
	return {"sim": sim, "ghost": ghost, "hole": hole}


func test_a_ghost_waits_the_penalty_of_a_fall_and_released_games_still_read_it() -> void:
	var run := _run_with_a_fall()
	var sim: MinigolfSim = run.sim
	var ghost: MinigolfGhost = run.ghost
	assert_eq(sim.falls, 1)
	assert_almost_eq(float(ghost.points.size() * MinigolfGhost.EVERY), float(sim.clock()), 6.0,
		"as long as the clock, penalty included")
	assert_eq(ghost.at(sim.clock() - 6.0), sim.position)
	# The size a released game accepts: a sample per EVERY ticks of the time, and two more.
	ghost.record(sim.position)
	@warning_ignore("integer_division")
	assert_lte(ghost.points.size(), sim.clock() / MinigolfGhost.EVERY + 2)
	var code := MinigolfShareCode.encode({"day": 20789, "id": 1, "name": "A", "avatar": 0, "ball": 0,
		"kind": MinigolfShareCode.KIND_CHALLENGE,
		"holes": [{"hole": run.hole.id, "ticks": sim.clock(), "strokes": 2, "ghost": ghost}]})
	assert_false(MinigolfShareCode.read(code).is_empty())


func test_a_ghost_comes_back_within_five_centimetres() -> void:
	var ghost: MinigolfGhost = MinigolfDemo.play(MinigolfCourses.by_id("sierra-5"), MinigolfCourses.by_id("sierra-5").solution).ghost
	var back: MinigolfGhost = MinigolfGhost.decode(ghost.encode()).ghost
	assert_eq(back.points.size(), ghost.points.size())
	for i in ghost.points.size():
		assert_lt(back.points[i].distance_to(ghost.points[i]), 0.05)


func test_a_day_of_long_holes_still_fits_a_chat_link() -> void:
	var ghost := MinigolfGhost.new()
	for i in 250:
		ghost.record(Vector3(1.0 + sin(i * 0.1) * 2.0, 0.17, 1.0 + i * 0.04))
	var holes := []
	for id in MinigolfDaily.round_of(20789):
		holes.append({"hole": id, "ticks": 1500, "strokes": 9, "ghost": ghost})
	var code := MinigolfShareCode.encode({"day": 20789, "id": 1, "name": "Abuela Mari", "avatar": 0, "ball": 0, "holes": holes})
	assert_lt(code.length(), 4000, "three 25-second holes in under 4,000 characters (%d)" % code.length())


func test_the_longest_run_the_game_can_make_still_reads_back() -> void:
	var random := RandomNumberGenerator.new()
	random.seed = 7
	var holes := []
	for id in MinigolfDaily.round_of(20810):
		var ghost := MinigolfGhost.new()
		var centre := MinigolfCourses.by_id(id).bounds().get_center()
		for i in MinigolfGhost.MAX_SAMPLES:
			ghost.record(Vector3(centre.x + random.randf_range(-1.5, 1.5), 0.17, centre.y + random.randf_range(-1.5, 1.5)))
		holes.append({"hole": id, "ticks": MinigolfGhost.MAX_SAMPLES * MinigolfGhost.EVERY, "strokes": 40, "ghost": ghost})
	var code := MinigolfShareCode.encode({"day": 20810, "id": 5, "name": "x", "avatar": 0, "ball": 0,
		"twist": MinigolfTwist.of_day(20810), "holes": holes})
	assert_lt(code.length(), MinigolfShareCode.MAX_CODE_CHARS)
	assert_false(MinigolfShareCode.read(code).is_empty(), "three holes of two moving minutes each")


func test_cut_short_or_tampered_codes_are_refused() -> void:
	var code := MinigolfShareCode.encode(_run())
	assert_eq(MinigolfShareCode.decode(code.substr(0, code.length() - 5), AVATARS, BALLS), {})
	assert_eq(MinigolfShareCode.decode(code.substr(0, 20), AVATARS, BALLS), {})
	var flipped := code.substr(0, 30) + ("A" if code[30] != "A" else "B") + code.substr(31)
	assert_eq(MinigolfShareCode.decode(flipped, AVATARS, BALLS), {})
	assert_eq(MinigolfShareCode.decode("PD1" + "!!!!" + code.substr(7), AVATARS, BALLS), {})
	assert_eq(MinigolfShareCode.decode("XX1" + code.substr(3), AVATARS, BALLS), {})
	assert_eq(MinigolfShareCode.decode("", AVATARS, BALLS), {})


func test_oversized_codes_and_inflation_bombs_are_refused() -> void:
	assert_eq(MinigolfShareCode.decode("PD1" + "A".repeat(MinigolfShareCode.MAX_CODE_CHARS), AVATARS, BALLS), {})
	var bomb := PackedByteArray()
	bomb.resize(200000)
	var packed := bomb.compress(FileAccess.COMPRESSION_DEFLATE)
	var head := PackedByteArray()
	head.resize(6)
	head.encode_u16(0, 3392)
	head.encode_u32(2, MinigolfShareCode.checksum(packed))
	var code := "PD1" + Marshalls.raw_to_base64(head + packed).replace("+", "-").replace("/", "_").replace("=", "")
	assert_lt(code.length(), MinigolfShareCode.MAX_CODE_CHARS, "small enough to reach the inflater")
	assert_eq(MinigolfShareCode.decode(code, AVATARS, BALLS), {})
	# The inflater stops at the cap and says so in the log; that is the expected outcome here.
	for e in get_errors():
		e.handled = true


func test_codes_out_of_range_are_refused() -> void:
	var run := _run()
	run.avatar = 40
	assert_eq(MinigolfShareCode.decode(MinigolfShareCode.encode(run), AVATARS, BALLS), {}, "unknown avatar")
	run = _run()
	run.holes[0].ticks = 0
	assert_eq(MinigolfShareCode.decode(MinigolfShareCode.encode(run), AVATARS, BALLS), {}, "a time of nothing")
	run = _run()
	run.holes[1].strokes = 0
	assert_eq(MinigolfShareCode.decode(MinigolfShareCode.encode(run), AVATARS, BALLS), {}, "no strokes")
	run = _run()
	var far := MinigolfGhost.new()
	far.record(Vector3(500, 0, 500))
	run.holes[2].ghost = far
	assert_eq(MinigolfShareCode.decode(MinigolfShareCode.encode(run), AVATARS, BALLS), {}, "a ghost off its hole")
	run = _run()
	var long := MinigolfGhost.new()
	for i in 400:
		long.record(Vector3(1, 0.17, 1))
	run.holes[0].ticks = 60
	run.holes[0].ghost = long
	assert_eq(MinigolfShareCode.decode(MinigolfShareCode.encode(run), AVATARS, BALLS), {}, "a ghost longer than its time")


func test_a_run_over_ten_minutes_reads_back_at_the_limit() -> void:
	var run := _run()
	run.holes[0].ticks = 40000
	run.holes[1].strokes = 150
	var back := MinigolfShareCode.read(MinigolfShareCode.encode(run))
	assert_false(back.is_empty(), "the game's own code always reads back")
	assert_eq(back.holes[0].ticks, MinigolfShareCode.MAX_TICKS)
	assert_eq(back.holes[1].strokes, MinigolfShareCode.MAX_STROKES)
	var challenge := MinigolfShareCode.encode({"day": 20789, "id": 1, "name": "A", "avatar": 0, "ball": 0,
		"kind": MinigolfShareCode.KIND_CHALLENGE, "holes": [run.holes[0]]})
	assert_false(MinigolfShareCode.read(challenge).is_empty(), "a challenge over ten minutes reads back too")


func test_names_are_cleaned_and_cut() -> void:
	assert_eq(MinigolfShareCode.clean_name("  Lola\n\t"), "Lola")
	assert_eq(MinigolfShareCode.clean_name("A very long name indeed"), "A very long")
	assert_eq(MinigolfShareCode.clean_name("\u0007\u0001"), "?")
	var run := _run(20789, "Ab\u0007c")
	assert_eq(MinigolfShareCode.decode(MinigolfShareCode.encode(run), AVATARS, BALLS).name, "Abc")


func test_names_lose_bidi_and_zero_width_controls() -> void:
	assert_eq(MinigolfShareCode.clean_name("Lo\u202Ela"), "Lola", "right-to-left override")
	assert_eq(MinigolfShareCode.clean_name("Lo\u200Bla\u0085"), "Lola", "zero-width space and a C1 control")
	assert_eq(MinigolfShareCode.clean_name("\u2066Lola\u2069\uFEFF\u200F"), "Lola", "isolates, BOM and a direction mark")
	assert_eq(MinigolfShareCode.clean_name("Íñigo 🙂"), "Íñigo 🙂", "accents and emoji stay")
	assert_eq(MinigolfShareCode.clean_name("Lola 👩\u200D💻"), "Lola 👩\u200D💻", "an emoji joined by a ZWJ stays whole")
	assert_eq(MinigolfShareCode.clean_name("Lo\u061Cla\u2028\u2060"), "Lola", "Arabic letter mark, line separator, word joiner")


func test_a_challenge_with_a_twist_or_a_ghost_of_no_samples_is_refused() -> void:
	var run := _run()
	var challenge := {"day": 20789, "id": 9, "name": "A", "avatar": 0, "ball": 0, "kind": MinigolfShareCode.KIND_CHALLENGE,
		"holes": [run.holes[0]]}
	assert_false(MinigolfShareCode.read(MinigolfShareCode.encode(challenge)).is_empty(), "a plain challenge reads")
	challenge.twist = MinigolfTwist.MIRRORED
	assert_eq(MinigolfShareCode.read(MinigolfShareCode.encode(challenge)), {}, "a challenge is played plain")
	run.holes[1].ghost = MinigolfGhost.new()
	assert_eq(MinigolfShareCode.read(MinigolfShareCode.encode(run)), {}, "a ghost with no sample")


func test_every_code_is_found_in_a_pasted_chat() -> void:
	var a := MinigolfShareCode.encode(_run(20789, "Lola"))
	var b := MinigolfShareCode.encode(_run(20789, "Paco"))
	var chat := "Lola: ⛳ Putt Dash · Lola: 12.3 s\nRace my ghost: %s\nPaco: mira %s, ja\n%s" % [
		MinigolfShareCode.link(a), b, MinigolfShareCode.link(a)]
	assert_eq(MinigolfShareCode.find_codes(chat), [a, b])
	assert_eq(MinigolfShareCode.find_codes("nothing here"), [])


func test_a_hostile_text_is_read_only_so_far() -> void:
	var many := []
	for i in 40:
		many.append("PD1AAAAAAA%02d" % i)
	var found := MinigolfShareCode.find_codes(" ".join(many))
	assert_eq(found.size(), MinigolfShareCode.MAX_CODES, "at most %d codes" % MinigolfShareCode.MAX_CODES)
	assert_eq(found, many.slice(0, MinigolfShareCode.MAX_CODES), "the first ones, in order")
	var late := " ".repeat(MinigolfShareCode.MAX_SCANNED) + "PD1BBBBBBBB"
	assert_eq(MinigolfShareCode.find_codes(late), [], "nothing past the characters read")
	assert_eq(MinigolfShareCode.find_codes("PD1CCCC PD1CCCC PD1DDDD"), ["PD1CCCC", "PD1DDDD"], "each once")


## The run as version 1 wrote it (no trail, flag, kind or twist), as 1.0.x builds still send.
func _encode_v1(run: Dictionary) -> String:
	var b := PackedByteArray()
	b.resize(9)
	b.encode_u8(0, 1)
	b.encode_u32(1, run.day)
	b.encode_u32(5, run.id)
	var name := String(run.name).to_utf8_buffer()
	b.append(name.size())
	b.append_array(name)
	b.append(int(run.avatar))
	b.append(int(run.ball))
	b.append(run.holes.size())
	var all := MinigolfCourses.all_holes()
	for h in run.holes:
		b.append(all.find(MinigolfCourses.by_id(h.hole)))
		var at := b.size()
		b.resize(at + 2)
		b.encode_u16(at, h.ticks)
		b.append(h.strokes)
		b.append_array(h.ghost.encode())
	var packed := b.compress(FileAccess.COMPRESSION_DEFLATE)
	var head := PackedByteArray()
	head.resize(6)
	head.encode_u16(0, b.size())
	head.encode_u32(2, MinigolfShareCode.checksum(packed))
	return MinigolfShareCode.PREFIX + Marshalls.raw_to_base64(head + packed).replace("+", "-").replace("/", "_").replace("=", "")


func test_a_version_2_code_carries_kind_twist_and_cosmetics() -> void:
	var run := _run()
	run.trail = 2
	run.flag = 1
	run.twist = 3
	var back := MinigolfShareCode.decode(MinigolfShareCode.encode(run), AVATARS, BALLS, 4, 4, 5)
	assert_eq([back.trail, back.flag, back.twist, back.kind], [2, 1, 3, MinigolfShareCode.KIND_DAY])
	assert_eq(back.holes.size(), 3)


func test_a_ghost_that_flies_off_the_island_still_decodes() -> void:
	var run := _run()
	var hole := MinigolfCourses.by_id(run.holes[0].hole)
	var flight := MinigolfGhost.new()
	var start := hole.to_world(hole.tee)
	for i in 12:
		flight.record(start + Vector3(i * 1.4, -i * 0.25, 0))
	run.holes[0].ghost = flight
	run.holes[0].ticks = 600
	assert_false(MinigolfShareCode.decode(MinigolfShareCode.encode(run), AVATARS, BALLS).is_empty(),
		"a ball shot off the edge flies some metres before it falls")


func test_a_version_1_code_still_decodes() -> void:
	var run := _run()
	var back := MinigolfShareCode.decode(_encode_v1(run), AVATARS, BALLS)
	assert_eq(back.name, "Lola")
	assert_eq([back.trail, back.flag, back.twist, back.kind], [0, 0, 0, MinigolfShareCode.KIND_DAY])
	assert_eq(back.holes.map(func(h: Dictionary) -> int: return h.ticks), run.holes.map(func(h: Dictionary) -> int: return h.ticks))


func test_unknown_kinds_twists_and_cosmetics_are_refused() -> void:
	for key in ["trail", "flag", "twist"]:
		var run := _run()
		run[key] = 1
		assert_eq(MinigolfShareCode.decode(MinigolfShareCode.encode(run), AVATARS, BALLS), {}, key)
	var run := _run()
	run.kind = 7
	assert_eq(MinigolfShareCode.decode(MinigolfShareCode.encode(run), AVATARS, BALLS), {}, "kind")
	run = _run()
	run.kind = MinigolfShareCode.KIND_CHALLENGE
	assert_eq(MinigolfShareCode.decode(MinigolfShareCode.encode(run), AVATARS, BALLS), {}, "a challenge of three holes")


func test_a_challenge_carries_one_hole_and_never_joins_the_table() -> void:
	var path := "user://test_challenge.cfg"
	DirAccess.remove_absolute(path)
	var hole := MinigolfCourses.hole(1, 4)
	var played := MinigolfDemo.play(hole, hole.solution, 60)
	var run := {"day": 20789, "id": 77, "name": "Paco", "avatar": 1, "ball": 0, "kind": MinigolfShareCode.KIND_CHALLENGE,
		"holes": [{"hole": hole.id, "ticks": played.ticks, "strokes": played.strokes, "ghost": played.ghost}]}
	var code := MinigolfShareCode.encode(run)
	var back := MinigolfShareCode.decode(code, AVATARS, BALLS)
	assert_eq(back.kind, MinigolfShareCode.KIND_CHALLENGE)
	assert_eq(back.holes[0].hole, hole.id)
	assert_eq(MinigolfProgress.receive(back, code, 20789, path), "challenge")
	assert_eq(MinigolfProgress.standings(20789, path).size(), 0)
	DirAccess.remove_absolute(path)


## The inflated bytes of `code`.
func _inflated(code: String) -> PackedByteArray:
	var text := code.substr(3).replace("-", "+").replace("_", "/")
	while text.length() % 4 != 0:
		text += "="
	return Marshalls.base64_to_raw(text).slice(6).decompress_dynamic(32768, FileAccess.COMPRESSION_DEFLATE)


## `b` as a code with a true checksum (and a true size unless `size_said`): only the checks after
## the checksum can refuse it.
func _repack(b: PackedByteArray, size_said := -1) -> String:
	var packed := b.compress(FileAccess.COMPRESSION_DEFLATE)
	var head := PackedByteArray()
	head.resize(6)
	head.encode_u16(0, b.size() if size_said < 0 else size_said)
	head.encode_u32(2, MinigolfShareCode.checksum(packed))
	return "PD1" + Marshalls.raw_to_base64(head + packed).replace("+", "-").replace("/", "_").replace("=", "")


func test_well_formed_codes_with_a_bad_field_are_refused() -> void:
	# Version 2, name "Lola": avatar at 14, ball 15, trail 16, flag 17, kind 18, twist 19, count 20,
	# then the first hole's index 21, ticks 22-23, strokes 24 and ghost sample count 25-26.
	var good := _inflated(MinigolfShareCode.encode(_run()))
	assert_false(MinigolfShareCode.decode(_repack(good), AVATARS, BALLS).is_empty(), "repacked untouched, it reads")
	var cases := {
		"a byte left over": func(b: PackedByteArray) -> void: b.append(0),
		"version 0": func(b: PackedByteArray) -> void: b[0] = 0,
		"version 3": func(b: PackedByteArray) -> void: b[0] = 3,
		"an empty name": func(b: PackedByteArray) -> void: b[9] = 0,
		"a name of 49 bytes": func(b: PackedByteArray) -> void: b[9] = 49,
		"a colour the game lacks": func(b: PackedByteArray) -> void: b[15] = BALLS,
		"a pattern the game lacks": func(b: PackedByteArray) -> void: b[15] = 16 * MinigolfCosmetics.PATTERNS.size(),
		"no holes": func(b: PackedByteArray) -> void: b[20] = 0,
		"four holes": func(b: PackedByteArray) -> void: b[20] = 4,
		"a hole the game lacks": func(b: PackedByteArray) -> void: b[21] = MinigolfCourses.all_holes().size(),
		"over ten minutes": func(b: PackedByteArray) -> void: b.encode_u16(22, MinigolfShareCode.MAX_TICKS + 1),
		"100 strokes": func(b: PackedByteArray) -> void: b[24] = 100,
		"a ghost of 1,201 samples": func(b: PackedByteArray) -> void: b.encode_u16(25, MinigolfGhost.MAX_SAMPLES + 1),
	}
	for name in cases:
		var b := good.duplicate()
		cases[name].call(b)
		assert_eq(MinigolfShareCode.decode(_repack(b), AVATARS, BALLS), {}, name)
	assert_eq(MinigolfShareCode.decode(_repack(good, good.size() + 1), AVATARS, BALLS), {}, "a size that is not the one said")


func test_a_code_cut_anywhere_is_refused_even_with_a_true_checksum() -> void:
	var good := _inflated(MinigolfShareCode.encode(_run()))
	for n in range(12, good.size()):
		assert_eq(MinigolfShareCode.decode(_repack(good.slice(0, n)), AVATARS, BALLS), {}, "cut at %d of %d" % [n, good.size()])


func test_full_power_shots_from_every_tee_still_decode() -> void:
	for twist in [MinigolfTwist.NONE, MinigolfTwist.MIRRORED, MinigolfTwist.ICY]:
		for base: MinigolfHole in MinigolfCourses.all_holes():
			var hole := MinigolfTwist.hole(base.id, twist)
			for a in 8:
				var sim := MinigolfSim.new(hole, MinigolfTwist.rules(twist))
				var ghost := MinigolfGhost.new()
				sim.shoot(a * 45.0, 1.0)
				for t in 600:
					ghost.follow(sim)
					sim.step()
					if sim.holed or (t > 5 and sim.ready()):
						break
				var code := MinigolfShareCode.encode({"day": 20789, "id": 1, "name": "A", "avatar": 0, "ball": 0, "twist": twist,
					"holes": [{"hole": hole.id, "ticks": maxi(sim.clock(), 1), "strokes": 1, "ghost": ghost}]})
				assert_false(MinigolfShareCode.read(code).is_empty(), "%s on %s at %d°" % [hole.id, MinigolfTwist.NAMES[twist], a * 45])



func test_a_ghost_keeps_two_minutes_and_rests_at_its_last_sample() -> void:
	var ghost := MinigolfGhost.new()
	for i in MinigolfGhost.MAX_SAMPLES + 50:
		ghost.record(Vector3(i * 0.01, 0.12, 0.0))
	assert_eq(ghost.points.size(), MinigolfGhost.MAX_SAMPLES, "samples past two minutes are dropped")
	var last := ghost.points[MinigolfGhost.MAX_SAMPLES - 1]
	assert_eq(ghost.at(MinigolfGhost.MAX_SAMPLES * MinigolfGhost.EVERY * 3.0), last, "it rests where it was")
	assert_true(ghost.finished(MinigolfGhost.MAX_SAMPLES * MinigolfGhost.EVERY))
	var back: MinigolfGhost = MinigolfGhost.decode(ghost.encode()).ghost
	assert_eq(back.points.size(), MinigolfGhost.MAX_SAMPLES, "a full ghost still reads back")
