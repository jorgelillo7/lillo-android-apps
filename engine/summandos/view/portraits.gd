## Pictures of the bosses and the leaders, each rendered once from its 3D model and kept, for the boss bar, the
## level map and the cards.
class_name SummandosPortraits
extends RefCounted

const PIXELS := 192
## How tall a sitter is, in metres.
const HEIGHT := 2.0
## Where the camera looks (a share of the figure's height) and how far back it stands (times the height): the
## whole figure, for its shape is its name.
const FRAMING := Vector2(0.52, 2.35)

## key -> ImageTexture, and the pictures still waiting for one.
static var _done := {}
static var _waiting := {}


## A picture of `look`'s boss (SummandosLevel.boss_look), filled in once rendered; `host` must be in the scene
## tree, to render it.
static func boss(look: Dictionary, host: Node, palette: Dictionary) -> TextureRect:
	return _picture(boss_key(look), host, SummandosCast.sitting.bind(look, HEIGHT, palette))


## The same of the leader called `name`, cheering in the squad's colour.
static func leader(name: String, host: Node, palette: Dictionary) -> TextureRect:
	return _picture("%s/%s" % [name, palette.squad], host,
		SummandosCast.leader.bind(name, "Cheer", HEIGHT * 0.92, palette))


static func boss_key(look: Dictionary) -> String:
	return look.model


static func _picture(key: String, host: Node, sit: Callable) -> TextureRect:
	var picture := TextureRect.new()
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	picture.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	if _done.has(key):
		picture.texture = _done[key]
	elif _waiting.has(key):
		_waiting[key].append(picture)
	else:
		_waiting[key] = [picture]
		_render.call_deferred(key, host, sit)
	return picture


## `host` is untyped: a typed parameter errors on a freed node before the validity check below.
static func _render(key: String, host, sit: Callable) -> void:
	if not is_instance_valid(host) or not host.is_inside_tree():
		_waiting.erase(key)
		return
	var body: Node3D = sit.call()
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
	camera.position = Vector3(0, HEIGHT * (FRAMING.x + 0.02), HEIGHT * FRAMING.y)
	viewport.add_child(camera)
	host.add_child(viewport)
	camera.look_at(Vector3(0, HEIGHT * FRAMING.x, 0))
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	if not is_instance_valid(viewport):
		_waiting.erase(key)
		return
	var image := viewport.get_texture().get_image()
	# Drawn far smaller than they are taken, their ink outline needs it.
	image.generate_mipmaps()
	var texture := ImageTexture.create_from_image(image)
	viewport.queue_free()
	_done[key] = texture
	for picture in _waiting.get(key, []):
		if is_instance_valid(picture):
			picture.texture = texture
	_waiting.erase(key)
