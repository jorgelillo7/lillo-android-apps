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


func test_names_are_cleaned_and_cut() -> void:
	assert_eq(MinigolfShareCode.clean_name("  Lola\n\t"), "Lola")
	assert_eq(MinigolfShareCode.clean_name("A very long name indeed"), "A very long")
	assert_eq(MinigolfShareCode.clean_name("\u0007\u0001"), "?")
	var run := _run(20789, "Ab\u0007c")
	assert_eq(MinigolfShareCode.decode(MinigolfShareCode.encode(run), AVATARS, BALLS).name, "Abc")


func test_every_code_is_found_in_a_pasted_chat() -> void:
	var a := MinigolfShareCode.encode(_run(20789, "Lola"))
	var b := MinigolfShareCode.encode(_run(20789, "Paco"))
	var chat := "Lola: ⛳ Putt Dash · Lola: 12.3 s\nRace my ghost: %s\nPaco: mira %s, ja\n%s" % [
		MinigolfShareCode.link(a), b, MinigolfShareCode.link(a)]
	assert_eq(MinigolfShareCode.find_codes(chat), [a, b])
	assert_eq(MinigolfShareCode.find_codes("nothing here"), [])
