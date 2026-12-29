extends SceneTree
## Loads a saved game standing on every tile that could be stood on in an OLDER version's maps, and says
## which would wake shut in, on something, or on a way out when it was kept on none. Run it whenever a map changes shape.
## git show lillomon/v49:engine/lillomon/game/maps.gd > /tmp/old_maps.gd
## scripts/godot.sh --headless --path engine/lillomon --script tools/old_saves.gd -- /tmp/old_maps.gd [VERSION]
## VERSION is the save format that version of the game wrote (2 when left out): it decides which moved maps apply.

const NINE := ["pano", "chatarra", "maqueta", "cantil", "claustro", "yeso", "hogaza", "carrizo", "barrio"]


func _initialize() -> void:
	var old := GDScript.new()
	old.source_code = FileAccess.get_file_as_string(OS.get_cmdline_user_args()[0]).replace("class_name LillomonMaps\n", "")
	if old.reload() != OK:
		push_error("the old maps do not load")
		quit(1)
		return
	var written := int(OS.get_cmdline_user_args()[1]) if OS.get_cmdline_user_args().size() > 1 else 2
	var tiles := 0
	var moved := 0
	var bad := 0
	for flags: Dictionary in [{"rival": true}, {"rival": true, "has_barca": true}, _everything()]:
		var stamps: Array = NINE if flags.size() > 1 else []
		for map: String in old.MAPS:
			var size: Vector2i = old.size(map)
			for y in size.y:
				for x in size.x:
					var at := Vector2i(x, y)
					if not old.walkable(map, at):
						continue
					tiles += 1
					var save := LillomonSave.from_dict({"version": written, "difficulty": "normal", "money": 100, "stamps": stamps, "rest": [map, x, y],
						"hero": "chica", "party": [{"species": "cangrillo", "level": 20, "hp": 30, "aliento": 10, "xp": 0, "temperament": "noble", "chosen": []}],
						"bag": {"pipas": 2}, "seen": ["cangrillo"], "caught": ["cangrillo"], "map": map, "x": x, "y": y, "flags": flags.duplicate(), "played": 100})
					save.mend()
					moved += int(save.map != map or save.at != at)
					if not LillomonMaps.stands(save.map, save.at, save.flags) or LillomonMaps.shut_in(save.map, save.at, save.flags) or (old.exit_at(map, at).is_empty() and not LillomonMaps.exit_at(save.map, save.at).is_empty()):
						bad += 1
						print("BAD %s %s wakes on %s %s" % [map, at, save.map, save.at])
	print("%d loads, %d moved to another tile, %d bad" % [tiles, moved, bad])
	quit(1 if bad > 0 else 0)


## The flags of a game that has done everything.
func _everything() -> Dictionary:
	var flags := {"rival": true, "has_barca": true}
	for map: String in LillomonMaps.MAPS:
		for one: Dictionary in LillomonMaps.obstacles(map):
			flags[LillomonMaps.OPENED + str(one.id)] = true
		for find: Dictionary in LillomonMaps.finds(map):
			flags[LillomonMaps.FOUND + str(find.id)] = true
		for npc: Dictionary in LillomonMaps.MAPS[map].npcs:
			flags["beat_" + str(npc.id)] = true
	return flags
