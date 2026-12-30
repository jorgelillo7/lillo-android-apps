## Draws a squad soldier (SummandosSoldiers) from the back, three-quarters from above and behind, the
## front and the side, in the game's own material, on one picture. Run from the repo root:
## scripts/godot.sh --path engine/summandos --script tools/soldier_sheet.gd -- \
##   --soldier=<name> --out=<png> [--squad=<colour>] [--palette=<name>] [--clip=<clip>] [--at=<0..1>]
## With --frames=<n>, a contact sheet of the clip instead: n moments from the back and from the side.
extends SceneTree

const TILE := Vector2i(900, 1000)
## Where the camera stands for each view, from the soldier's middle: he looks down +z.
const VIEWS: Array[Vector3] = [Vector3(0, 0.25, -1), Vector3(0.5, 0.95, -0.85), Vector3(0.12, 0.2, 1), Vector3(-1, 0.18, 0.05)]


func _init() -> void:
	_draw.call_deferred()


func _draw() -> void:
	var palette := SummandosPalette.named(LilloArgs.value("--palette", "sunset"), LilloArgs.value("--squad", "default"))
	var name := LilloArgs.value("--soldier")
	var clip := LilloArgs.value("--clip", "Running_A")
	var frames := int(LilloArgs.value("--frames", "0"))
	var tile := TILE if frames == 0 else TILE / 3
	var columns := 2 if frames == 0 else frames
	var sheet := Image.create(tile.x * columns, tile.y * 2, false, Image.FORMAT_RGB8)
	for n in columns * 2:
		var view := VIEWS[n] if frames == 0 else VIEWS[0 if n < frames else 3]
		var at := float(LilloArgs.value("--at", "0.1")) if frames == 0 else float(n % frames) / frames
		var picture := await _view(name, clip, at, view.normalized(), palette, tile)
		sheet.blit_rect(picture, Rect2i(Vector2i.ZERO, tile), Vector2i(n % columns, n / columns) * tile)
	sheet.save_png(LilloArgs.value("--out"))
	quit()


## The soldier `name` at the moment `at` (0 to 1) of `clip`, seen from direction `from`.
func _view(name: String, clip: String, at: float, from: Vector3, palette: Dictionary, tile: Vector2i) -> Image:
	var stage := SubViewport.new()
	stage.size = tile
	stage.own_world_3d = true
	stage.msaa_3d = Viewport.MSAA_8X
	stage.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(stage)
	var environment := WorldEnvironment.new()
	environment.environment = Environment.new()
	environment.environment.background_mode = Environment.BG_COLOR
	environment.environment.background_color = Color("#F6DFC4")
	stage.add_child(environment)
	var height: float = SummandosSoldiers.HEIGHTS[name]
	var soldier := SummandosSoldiers.character(name, clip, height, palette)
	stage.add_child(soldier)
	for part: MeshInstance3D in soldier.find_children("*", "MeshInstance3D", true, false):
		(part.material_override.next_pass as ShaderMaterial).set_shader_parameter("width", 7.0 * tile.x / TILE.x)
		# The game's light stands behind the camera; it follows this one round.
		(part.material_override as ShaderMaterial).set_shader_parameter("key",
			from * 0.5 - from.cross(Vector3.UP) * 0.45 + Vector3.UP * 0.75)
	var player: AnimationPlayer = soldier.get_meta("player")
	player.seek(player.current_animation_length * at, true)
	player.pause()
	var shadow := SummandosSoldiers.shadows(1)
	stage.add_child(shadow)
	shadow.show_points(PackedVector3Array([Vector3(0, 0.002, 0)]), PackedFloat32Array([1.1]))
	var camera := Camera3D.new()
	camera.fov = 24.0
	stage.add_child(camera)
	var middle := Vector3(0, height * 0.49, 0)
	camera.look_at_from_position(middle + from * height * 3.3, middle)
	for frame in 4:
		await process_frame
	await RenderingServer.frame_post_draw
	var picture := stage.get_texture().get_image()
	picture.convert(Image.FORMAT_RGB8)
	stage.queue_free()
	return picture
