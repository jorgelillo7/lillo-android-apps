extends RefCounted
## What the player keeps between tournaments: who they are, their division, titles, records against
## each friend, endings seen, and the weekly jornada's table. A plain Dictionary, saved by main.gd.

const C := preload("res://game/catalog.gd")


static func fresh() -> Dictionary:
	return {"identity": "", "level": 1, "played": 0, "titles": 0, "llorones": 0, "tutorial_done": false,
		"knocked_out_by": {}, "finals_won_against": {}, "endings": {}, "jornada": {"week": 0, "codes": {}}}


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


## This week's codes by seat; {} when the stored table is an older week's.
static func week_codes(p: Dictionary, week: int) -> Dictionary:
	return p["jornada"]["codes"] if p["jornada"]["week"] == week else {}


## Whether the home flags this week's jornada as new: open (after the first tournament) and its
## official run not played yet.
static func jornada_is_new(p: Dictionary, week: int) -> bool:
	return p["tutorial_done"] and not played_jornada(p, week, p["identity"])


## Skipping the first shop's walk-through counts as the tutorial done: it does not come back, and
## the jornada opens.
static func skip_tutorial(p: Dictionary) -> void:
	p["tutorial_done"] = true
