## Takes a picture, on nothing, of someone of the notebook look, for the icon and the store:
##   scripts/godot.sh --path engine/summandos --script res://tools/pose.gd -- --who=<leader or boss model> \
##     --out=<png> [--clip=Cheer --at=0.4 --turn=0.3 --tilt=0 --squad=default --colour=0 --size=1024]
extends SceneTree


func _init() -> void:
	_take.call_deferred()


func _take() -> void:
	var who := LilloArgs.value("--who", SummandosLeaders.FIRST)
	var palette := SummandosPalette.named("sunset", LilloArgs.value("--squad", "default"))
	var side := int(LilloArgs.value("--size", "1024"))
	var view := SubViewport.new()
	view.size = Vector2i(side, side)
	view.transparent_bg = true
	view.own_world_3d = true
	view.msaa_3d = Viewport.MSAA_4X
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(view)
	var is_boss := who.ends_with(".glb")
	var clip := LilloArgs.value("--clip", "Idle_Combat" if is_boss else "Cheer")
	var figure: Node3D
	if is_boss:
		figure = SummandosCast.boss({"model": who, "colour": int(LilloArgs.value("--colour", "0"))}, clip, 2.0, palette)
	else:
		figure = SummandosCast.leader("pencil", who, clip, 2.0, palette)
	var tilt := Node3D.new()
	tilt.rotation.z = float(LilloArgs.value("--tilt", "0"))
	figure.rotation.y = float(LilloArgs.value("--turn", "0.3"))
	tilt.add_child(figure)
	view.add_child(tilt)
	var player: AnimationPlayer = figure.get_meta("player")
	player.play(clip)
	player.seek(float(LilloArgs.value("--at", "0.4")), true)
	player.pause()
	var camera := Camera3D.new()
	camera.fov = 24.0
	camera.position = Vector3(0, 1.5, 8.2)
	view.add_child(camera)
	camera.look_at(Vector3(0, 1.15, 0))
	for i in 6:
		await process_frame
	await RenderingServer.frame_post_draw
	var image := view.get_texture().get_image()
	image.save_png(LilloArgs.value("--out"))
	quit()
