extends SceneTree
## Draws maps whole, as the game draws them, one PNG each at 32 pixels a tile.
## scripts/godot.sh --path engine/lillomon --script tools/draw_maps.gd -- OUT_DIR HOUR MARGIN all|MAP [MAP ...]
## HOUR 0 to 23 (night is dark); MARGIN is how many tiles of the edge outside the map are drawn.

const TILE := 32


func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	var out: String = a[0]
	var margin := int(a[2])
	var maps: Array = Array(a.slice(3))
	if maps == ["all"]:
		maps = LillomonMaps.MAPS.keys()
	DirAccess.make_dir_recursive_absolute(out)
	for map: String in maps:
		var port := SubViewport.new()
		port.size = (LillomonMaps.size(map) + Vector2i.ONE * margin * 2) * TILE
		port.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		port.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
		root.add_child(port)
		var world := LillomonWorld.new()
		port.add_child(world)
		world.hour = int(a[1])
		var exits: Array = LillomonMaps.MAPS[map].exits
		world.show_map(map, Vector2i(exits[0].at[0], exits[0].at[1]) if not exits.is_empty() else Vector2i.ONE, "down")
		for find: Dictionary in LillomonMaps.finds(map):
			world.add_find(find.id, Vector2i(find.at[0], find.at[1]), find.get("shown", ""))
		for one: Dictionary in LillomonMaps.obstacles(map):
			world.add_obstacle(one.id, Vector2i(one.at[0], one.at[1]), one.kind)
		await _frames(2)
		world.set_process(false)
		world.scale = Vector2.ONE
		world.position = Vector2.ONE * margin * TILE
		world.zoom = 1.0
		await _frames(5)
		port.get_texture().get_image().save_png("%s/%s.png" % [out, map])
		print("drawn ", map)
		port.queue_free()
		await _frames(1)
	quit()


func _frames(count: int) -> void:
	for i in count:
		await process_frame
