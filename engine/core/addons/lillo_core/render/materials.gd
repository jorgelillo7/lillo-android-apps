## Materials every 3D game reuses: flat colours, banded ground and a camera-facing badge.
class_name LilloMaterials
extends RefCounted

const BANDS := preload("bands.gdshader")
const BADGE := preload("badge.gdshader")
const TEAM := preload("team.gdshader")

static var _team_two_sided: Shader


## A plain colour; `transparent` for see-through panels, `glowing` for things that shine.
static func flat(colour: Color, transparent := false, glowing := false) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = colour
	if transparent:
		material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		material.cull_mode = BaseMaterial3D.CULL_DISABLED
		material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	if glowing:
		material.emission_enabled = true
		material.emission = colour
	return material


## Ground in bands of `base` and `stripe` across z, `period` metres per pair.
static func bands(base: Color, stripe: Color, period := 4.0) -> ShaderMaterial:
	var material := ShaderMaterial.new()
	material.shader = BANDS
	material.set_shader_parameter("base", base)
	material.set_shader_parameter("stripe", stripe)
	material.set_shader_parameter("period", period)
	return material


## A rounded badge for a QuadMesh of size (2, 0.95), drawn over everything, facing the camera.
static func badge(colour: Color) -> ShaderMaterial:
	var material := ShaderMaterial.new()
	material.shader = BADGE
	material.set_shader_parameter("colour", colour)
	return material


## A textured model repainted in `colour`, keeping the texture's shading (see team.gdshader);
## `keep_skin` leaves its skin tones unpainted, `brightness` scales the painted colour and
## `top_light` lightens what faces up (a crowd seen from above then splits into bodies).
static func team(texture: Texture2D, colour: Color, keep := 0.12, keep_skin := false, brightness := 1.0,
		top_light := 0.0) -> ShaderMaterial:
	var material := ShaderMaterial.new()
	material.shader = TEAM
	material.set_shader_parameter("albedo_texture", texture)
	material.set_shader_parameter("team", colour)
	material.set_shader_parameter("keep", keep)
	material.set_shader_parameter("skin", 1.0 if keep_skin else 0.0)
	material.set_shader_parameter("brightness", brightness)
	material.set_shader_parameter("top_light", top_light)
	return material


## `material` with a cartoon outline drawn behind it: `colour`, `width` pixels thick on screen.
## Returns the same material, its next pass set.
static func outlined(material: Material, colour: Color, width: float) -> Material:
	var rim := ShaderMaterial.new()
	rim.shader = preload("res://addons/lillo_core/render/outline.gdshader")
	rim.set_shader_parameter("colour", colour)
	rim.set_shader_parameter("width", width)
	material.next_pass = rim
	return material



## `material` (a team material) drawn on both sides, for models with open shells seen up close
## (a cape's inside); its outline, if any, pushed back so it stays round the edges.
static func two_sided(material: ShaderMaterial, push := 0.02) -> void:
	if _team_two_sided == null:
		_team_two_sided = Shader.new()
		_team_two_sided.code = TEAM.code.replace("render_mode ", "render_mode cull_disabled, ")
	material.shader = _team_two_sided
	var rim := material.next_pass as ShaderMaterial
	if rim:
		rim.set_shader_parameter("depth_push", push)
