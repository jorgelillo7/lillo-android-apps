extends GutTest
## Divisions, records against friends, the jornada code and table, and the chronicle.

const C := preload("res://game/catalog.gd")
const T := preload("res://game/tournament.gd")
const Progress := preload("res://game/progress.gd")
const Chronicle := preload("res://game/chronicle.gd")
const Market := preload("res://game/market.gd")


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



func test_a_pasted_chat_gives_every_code_in_it_once() -> void:
	var a := Chronicle.encode(202649, "manu", "champion", [Market.starting_squad()])
	var b := Chronicle.encode(202649, "javi", "semi", [Market.starting_squad()])
	var chat := "[12:01] Manu: %s\n[12:05] Javi: mirad %s.\nManu otra vez: %s" % [a, b, a]
	assert_eq(Chronicle.find_codes(chat), [a, b])
	assert_eq(Chronicle.find_codes("nada por aquí"), [])
	assert_eq(Chronicle.find_codes("granlloron://jornada/%s,%s" % [a, b]), [a, b], "a link with two codes")


func test_the_home_flags_a_new_jornada_until_it_is_played() -> void:
	var p := Progress.fresh()
	p["identity"] = "javi"
	assert_false(Progress.jornada_is_new(p, 202649))
	p["tutorial_done"] = true
	assert_true(Progress.jornada_is_new(p, 202649))
	Progress.add_jornada_code(p, 202649, "fabio", "x")
	assert_true(Progress.jornada_is_new(p, 202649))
	Progress.add_jornada_code(p, 202649, "javi", "y")
	assert_false(Progress.jornada_is_new(p, 202649))
	assert_true(Progress.jornada_is_new(p, 202650))


func test_only_this_weeks_codes_reach_the_home() -> void:
	var p := Progress.fresh()
	Progress.add_jornada_code(p, 202649, "fabio", "x")
	assert_eq(Progress.week_codes(p, 202649), {"fabio": "x"})
	assert_eq(Progress.week_codes(p, 202650), {})


func test_skipping_the_walk_through_is_kept_and_opens_the_jornada() -> void:
	var p := Progress.fresh()
	p["identity"] = "javi"
	Progress.skip_tutorial(p)
	var again := Progress.fresh().merged(JSON.parse_string(JSON.stringify(p)), true)
	assert_true(again["tutorial_done"])
	assert_true(Progress.jornada_is_new(again, 202649))
