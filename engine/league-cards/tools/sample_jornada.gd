extends SceneTree
## Writes a save for screenshots of the home in the middle of this week's jornada: the veteran
## sample (tools/samples/veteran.cfg) with three friends' codes of the current week in, and the
## player's own run still to play. Codes are week-bound, so it is made when the shot is taken.
## scripts/godot.sh --headless --path engine/league-cards --script res://tools/sample_jornada.gd -- <out.cfg>

const Progress := preload("res://game/progress.gd")
const Chronicle := preload("res://game/chronicle.gd")
const Market := preload("res://game/market.gd")


func _init() -> void:
	var out: String = OS.get_cmdline_user_args()[0]
	var sample := ConfigFile.new()
	sample.load("res://tools/samples/veteran.cfg")
	var p: Dictionary = JSON.parse_string(sample.get_value("player", "progress"))
	var week := Progress.jornada_week(int(Time.get_unix_time_from_system()))
	for entry in [["fabio", "champion"], ["javi", "semi"], ["manu", "gran_lloron"], ["lucen", "saved"]]:
		Progress.add_jornada_code(p, week, entry[0], Chronicle.encode(week, entry[0], entry[1], [Market.starting_squad()]))
	sample.set_value("player", "progress", JSON.stringify(p))
	sample.save(out)
	quit()
