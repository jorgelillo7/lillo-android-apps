## Draws a squad soldier (SummandosSoldiers) from the back, three-quarters from above and behind, the
## front and the side, in the game's own material, on one picture. Run from the repo root:
## scripts/godot.sh --path engine/summandos --script tools/soldier_sheet.gd -- \
##   --soldier=<name> --out=<png> [--squad=<colour>] [--palette=<name>] [--clip=<clip>] [--at=<0..1>]
extends SceneTree

const TILE := Vector2i(900, 1000)
## Where the camera stands for each view, from the soldier's middle: he looks down +z.
const VIEWS: Array[Vector3] = [Vector3(0, 0.25, -1), Vector3(0.5, 0.95, -0.85), Vector3(0.12, 0.2, 1), Vector3(-1, 0.18, 0.05)]


func _init() -> void:
	_draw.call_deferred()


func _draw() -> void:
	var palette := SummandosPalette.named(LilloArgs.value("--palette", "sunset"), LilloArgs.value("--squad", "default"))
	var name := LilloArgs.value("--soldier")
	var height: float = SummandosSoldiers.HEIGHTS[name]
	var sheet := Image.create(TILE.x * 2, TILE.y * 2, false, Image.FORMAT_RGB8)
	for n in VIEWS.size():
		var stage := SubViewport.new()
		stage.size = TILE
		stage.own_world_3d = true
		stage.msaa_3d = Viewport.MSAA_8X
		stage.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		root.add_child(stage)
		var environment := WorldEnvironment.new()
		environment.environment = Environment.new()
		environment.environment.background_mode = Environment.BG_COLOR
		environment.environment.background_color = Color("#F6DFC4")
		stage.add_child(environment)
		var soldier := SummandosSoldiers.character(name, LilloArgs.value("--clip", "Running_A"), height, palette)
		stage.add_child(soldier)
		for part: MeshInstance3D in soldier.find_children("*", "MeshInstance3D", true, false):
			(part.material_override.next_pass as ShaderMaterial).set_shader_parameter("width", 7.0)
			# The game's light stands behind the camera; it follows this one round.
			var side := VIEWS[n].normalized().cross(Vector3.UP)
			(part.material_override as ShaderMaterial).set_shader_parameter("key", VIEWS[n].normalized() * 0.5 + side * -0.45 + Vector3.UP * 0.75)
		var player: AnimationPlayer = soldier.get_meta("player")
		player.seek(player.current_animation_length * float(LilloArgs.value("--at", "0.1")), true)
		player.pause()
		var shadow := SummandosSoldiers.shadows(1)
		stage.add_child(shadow)
		shadow.show_points(PackedVector3Array([Vector3(0, 0.002, 0)]), PackedFloat32Array([1.25]))
		var camera := Camera3D.new()
		camera.fov = 24.0
		stage.add_child(camera)
		var middle := Vector3(0, 0.5, 0)
		camera.look_at_from_position(middle + VIEWS[n].normalized() * 3.1, middle)
		for frame in 4:
			await process_frame
		await RenderingServer.frame_post_draw
		var picture := stage.get_texture().get_image()
		picture.convert(Image.FORMAT_RGB8)
		sheet.blit_rect(picture, Rect2i(Vector2i.ZERO, TILE), Vector2i(n % 2, n / 2) * TILE)
		stage.queue_free()
	sheet.save_png(LilloArgs.value("--out"))
	quit()
