## Head-and-shoulders pictures of the bosses, rendered once from their 3D model in its colour and
## kept, for the boss bar and the level map. Without the models the picture stays empty.
class_name SummandosPortraits
extends RefCounted

const PIXELS := 192
## Where the camera looks (a share of the model's height) and how far back it stands (times the
## height), by model; a humanoid skeleton's head is at the default.
const FRAMING := {"Dragon.glb": Vector2(0.88, 1.4)}
const DEFAULT_FRAMING := Vector2(0.68, 1.35)

## "model/colour" -> ImageTexture, and the pictures still waiting for one.
static var _done := {}
static var _waiting := {}


## A picture of `look`'s boss (SummandosLevel.boss_look), or of a leader when it has a `tint` (its
## colour), a `clip` and `spares`, filled in once rendered; `host` must be in
## the scene tree, to render it. `sit`, when given, builds the model instead (SummandosCast.sitter).
static func portrait(look: Dictionary, host: Node, sit := Callable()) -> TextureRect:
	var picture := TextureRect.new()
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var key := "%s/%s" % [look.model, look.get("tint", look.get("colour"))]
	if sit.is_valid():
		key += "/desk"
		picture.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	if _done.has(key):
		picture.texture = _done[key]
	elif _waiting.has(key):
		_waiting[key].append(picture)
	else:
		_waiting[key] = [picture]
		_render.call_deferred(look, key, host, sit)
	return picture


## `host` is untyped: a typed parameter errors on a freed node before the validity check below.
static func _render(look: Dictionary, key: String, host, sit := Callable()) -> void:
	if not is_instance_valid(host) or not host.is_inside_tree():
		_waiting.erase(key)
		return
	var height := 2.0
	var body: Node3D = sit.call(look, height) if sit.is_valid() else SummandosModels.character(look.model, look.get("clip", "Idle_Combat"), height,
		look.tint if look.has("tint") else SummandosPalette.BOSS_COLOURS[look.colour], false, look.get("spares", []))
	if body == null:
		_waiting.erase(key)
		return
	(body.get_meta("player") as AnimationPlayer).pause()
	var viewport := SubViewport.new()
	viewport.size = Vector2i(PIXELS, PIXELS)
	viewport.transparent_bg = true
	viewport.own_world_3d = true
	viewport.render_target_update_mode = SubViewport.UPDATE_ONCE
	viewport.add_child(body)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-35, 25, 0)
	viewport.add_child(sun)
	var environment := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_CLEAR_COLOR
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color.WHITE
	env.ambient_light_energy = 0.75
	environment.environment = env
	viewport.add_child(environment)
	var camera := Camera3D.new()
	camera.fov = 30.0
	var framing: Vector2 = FRAMING.get(look.model, DEFAULT_FRAMING) if not sit.is_valid() else SummandosCast.FRAMING
	camera.position = Vector3(0, height * (framing.x + 0.02), height * framing.y)
	viewport.add_child(camera)
	host.add_child(viewport)
	camera.look_at(Vector3(0, height * framing.x, 0))
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	if not is_instance_valid(viewport):
		_waiting.erase(key)
		return
	var image := viewport.get_texture().get_image()
	if sit.is_valid():
		# Drawn far smaller than they are taken, their ink outline needs it.
		image.generate_mipmaps()
	var texture := ImageTexture.create_from_image(image)
	viewport.queue_free()
	_done[key] = texture
	for picture in _waiting.get(key, []):
		if is_instance_valid(picture):
			picture.texture = texture
	_waiting.erase(key)
