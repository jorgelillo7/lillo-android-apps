extends RefCounted
## What the player keeps between tournaments: who they are, their division, titles, records against
## each friend, endings seen, and the weekly jornada's table. A plain Dictionary, saved by main.gd.

const C := preload("res://game/catalog.gd")


static func fresh() -> Dictionary:
	return {"identity": "", "level": 1, "played": 0, "titles": 0, "llorones": 0, "tutorial_done": false,
		"knocked_out_by": {}, "finals_won_against": {}, "endings": {}, "jornada": {"week": 0, "codes": {}},
		"legacy": {}, "legacy_checked": false, "legacy_notice": false}


## Folds a finished tournament in: the division climbs with a title and drops with the Gran Llorón.
## `nemesis` is who ended your run (or ""), `final_rival` whom you beat in the final (or "").
static func record(p: Dictionary, result: String, nemesis: String, final_rival: String) -> void:
	p["played"] += 1
	p["endings"][result] = true
	if result == "champion":
		p["titles"] += 1
		p["level"] = mini(p["level"] + 1, C.DIVISIONS.size())
		if final_rival != "":
			p["finals_won_against"][final_rival] = true
	elif result == "gran_lloron":
		p["llorones"] += 1
		p["level"] = maxi(p["level"] - 1, 1)
	if nemesis != "":
		p["knocked_out_by"][nemesis] = p["knocked_out_by"].get(nemesis, 0) + 1


## Folds in the 1.x record (Legacy.record) once: seasons, titles, best position and endings seen
## are kept to show on the home; a season under way is dropped, with a notice shown once.
static func absorb_1x(p: Dictionary, legacy: Dictionary) -> void:
	p["legacy_checked"] = true
	if legacy.is_empty():
		return
	p["legacy"] = {"seasons": legacy["seasons"], "titles": legacy["titles"], "best": legacy["best"],
		"endings": legacy["endings"]}
	p["legacy_notice"] = legacy["dropped"]


static func division(p: Dictionary) -> String:
	return C.DIVISIONS[p["level"] - 1]


## The friend who has knocked you out most, with the count; {} before anyone has.
static func nemesis(p: Dictionary) -> Dictionary:
	var best := ""
	for id in p["knocked_out_by"]:
		if best == "" or p["knocked_out_by"][id] > p["knocked_out_by"][best]:
			best = id
	return {} if best == "" else {"id": best, "times": p["knocked_out_by"][best]}


## How many of the seven you have beaten in a final.
static func final_trophies(p: Dictionary) -> int:
	return p["finals_won_against"].size()


## The ISO week used as the jornada, as year * 100 + week, from a Unix time: the week belongs to
## the year of its Thursday, and weeks start on Monday.
static func jornada_week(unix: int) -> int:
	var weekday: int = Time.get_date_dict_from_unix_time(unix)["weekday"]
	var iso_day := 7 if weekday == 0 else weekday
	var thursday := unix + (4 - iso_day) * 86400
	var d := Time.get_date_dict_from_unix_time(thursday)
	var jan1 := Time.get_unix_time_from_datetime_dict({"year": d["year"], "month": 1, "day": 1})
	return d["year"] * 100 + int((thursday - jan1) / 86400) / 7 + 1


## Whether the player already played this week's official jornada; later runs are practice.
static func played_jornada(p: Dictionary, week: int, seat: String) -> bool:
	return p["jornada"]["week"] == week and p["jornada"]["codes"].has(seat)


## Keeps the codes of this week only; a new week starts an empty table.
static func add_jornada_code(p: Dictionary, week: int, seat: String, code: String) -> void:
	if p["jornada"]["week"] != week:
		p["jornada"] = {"week": week, "codes": {}}
	p["jornada"]["codes"][seat] = code
