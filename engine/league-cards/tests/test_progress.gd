extends GutTest
## Divisions, records against friends, the jornada code and table, and the chronicle.

const C := preload("res://game/catalog.gd")
const T := preload("res://game/tournament.gd")
const Progress := preload("res://game/progress.gd")
const Chronicle := preload("res://game/chronicle.gd")


func test_a_title_climbs_a_division_and_the_gran_lloron_drops_one() -> void:
	var p := Progress.fresh()
	Progress.record(p, "champion", "", "fabio")
	assert_eq(Progress.division(p), C.DIVISIONS[1])
	assert_true(p["finals_won_against"].has("fabio"))
	Progress.record(p, "gran_lloron", "manu", "")
	assert_eq(p["level"], 1)
	Progress.record(p, "gran_lloron", "manu", "")
	assert_eq(p["level"], 1)


func test_the_nemesis_is_who_knocked_you_out_most() -> void:
	var p := Progress.fresh()
	assert_eq(Progress.nemesis(p), {})
	Progress.record(p, "semi", "javi", "")
	Progress.record(p, "saved", "fabio", "")
	Progress.record(p, "runner_up", "fabio", "")
	assert_eq(Progress.nemesis(p), {"id": "fabio", "times": 2})


func test_a_new_week_starts_an_empty_table() -> void:
	var p := Progress.fresh()
	Progress.add_jornada_code(p, 202647, "manu", "x")
	Progress.add_jornada_code(p, 202648, "javi", "y")
	assert_eq(p["jornada"]["codes"], {"javi": "y"})


func test_a_jornada_code_round_trips_with_the_squads() -> void:
	var squads := [[{"type": C.GK, "level": 0, "star": "", "paid": 0, "clause": 0},
		{"type": C.WNG, "level": 2, "star": "", "paid": 18, "clause": 0},
		{"type": C.DEF, "level": 1, "star": "La Roca", "paid": 30, "clause": C.clause_of("La Roca")}]]
	var code := Chronicle.encode(202648, "lucen", "semi", squads)
	var d := Chronicle.decode(code)
	assert_eq(d["week"], 202648)
	assert_eq(d["seat"], "lucen")
	assert_eq(d["result"], "semi")
	assert_eq(Chronicle.encode_squad(d["squads"][0]), Chronicle.encode_squad(squads[0]))


func test_a_tampered_code_is_refused() -> void:
	var code := Chronicle.encode(202648, "lucen", "semi", [])
	assert_eq(Chronicle.decode(code.replace("semi", "champion")), {})
	assert_eq(Chronicle.decode("hola"), {})


func test_the_table_puts_the_champion_first() -> void:
	var rows := Chronicle.table({"manu": Chronicle.encode(1, "manu", "gran_lloron", []),
		"javi": Chronicle.encode(1, "javi", "champion", [])})
	assert_eq(rows.map(func(r): return r["seat"]), ["javi", "manu"])


func test_the_front_page_mocks_the_gran_lloron() -> void:
	var t := T.new(6, 1, C.GUEST)
	t.run_to_end()
	var page := Chronicle.front_page(t)
	assert_string_contains(page["headline"], t.info(t.id_with("gran_lloron"))["name"].to_upper())
	var text := Chronicle.share_text(page)
	assert_string_contains(text, "#NOALOSCLAUSULAZOS")
	if page["quote"] != "":
		assert_string_contains(text, page["quote"])


func test_a_code_is_found_inside_a_pasted_message() -> void:
	var code := Chronicle.encode(202648, "lucen", "semi", [])
	var message := "📰 EL GRAN LLORÓN\nblah\n\nMi jornada: %s\n" % code
	assert_eq(Chronicle.find_code(message), code)
	var shared := Chronicle.share_text({"headline": "X", "quote": "", "lines": []}, code)
	assert_string_contains(shared, Chronicle.JORNADA_LINK + code, "the shared text links to the jornada's page")
	assert_eq(Chronicle.find_code(shared), code, "and pasting it back still finds the code")
	assert_eq(Chronicle.find_code("nada"), "")


func test_the_jornada_is_the_iso_week_and_one_official_run() -> void:
	var sunday := Time.get_unix_time_from_datetime_dict({"year": 2026, "month": 11, "day": 29, "hour": 12})
	var monday := Time.get_unix_time_from_datetime_dict({"year": 2026, "month": 11, "day": 30, "hour": 12})
	var new_year := Time.get_unix_time_from_datetime_dict({"year": 2027, "month": 1, "day": 1, "hour": 12})
	assert_eq(Progress.jornada_week(sunday), 202648)
	assert_eq(Progress.jornada_week(monday), 202649)
	assert_eq(Progress.jornada_week(new_year), 202653)
	var p := Progress.fresh()
	assert_false(Progress.played_jornada(p, 202649, "manu"))
	Progress.add_jornada_code(p, 202649, "manu", "x")
	assert_true(Progress.played_jornada(p, 202649, "manu"))


func test_a_1x_save_keeps_its_record_and_drops_the_season() -> void:
	const Legacy := preload("res://game/legacy.gd")
	var bytes := FileAccess.get_file_as_bytes("res://tests/fixtures/league-1x.preferences_pb")
	var legacy := Legacy.record(bytes)
	assert_eq(legacy["seasons"], 3)
	assert_eq(legacy["titles"], 1)
	assert_eq(legacy["best"], 2)
	assert_true(legacy["dropped"], "a season was under way")
	var p := Progress.fresh()
	Progress.absorb_1x(p, legacy)
	assert_eq(p["legacy"]["seasons"], 3)
	assert_eq(p["legacy"]["titles"], 1)
	assert_true(p["legacy_notice"], "the home says once that the season under way did not carry over")
	assert_true(p["legacy_checked"])
	assert_eq(p["level"], 1, "2.0 progress starts afresh")


func test_an_unreadable_1x_save_is_left_alone() -> void:
	const Legacy := preload("res://game/legacy.gd")
	var path := "res://tests/fixtures/league-1x-corrupt.preferences_pb"
	var before := FileAccess.get_file_as_bytes(path)
	assert_eq(Legacy.record(before), {})
	assert_eq(Legacy.record(PackedByteArray()), {})
	var p := Progress.fresh()
	Progress.absorb_1x(p, Legacy.record(before))
	assert_eq(p["legacy"], {})
	assert_false(p["legacy_notice"])
	assert_true(p["legacy_checked"], "it is not tried again on every start")
	assert_eq(FileAccess.get_file_as_bytes(path), before, "the file is only read")
