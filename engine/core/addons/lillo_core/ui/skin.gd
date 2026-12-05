## The glossy 9-slice skins in skins/ (README there), in any colour: each grey body is multiplied
## by the colour and its white shine laid over it, baked once per skin and colour and cached.
class_name LilloSkin
extends RefCounted

const DIR := "res://addons/lillo_core/ui/skins/"
## Texture margins (left, top, right, bottom) of each skin, in the 720-wide layout's units.
const MARGINS := {
	"button": [26, 17, 26, 20],
	"button_pressed": [26, 17, 26, 20],
	"panel": [44, 44, 44, 44],
	"ribbon": [52, 14, 52, 34],
	"bar": [11, 0, 11, 0],
}
## Where content sits inside each skin (left, top, right, bottom).
const CONTENT := {
	"button": [20, 8, 20, 14],
	"button_pressed": [20, 12, 20, 10],
	"panel": [28, 28, 28, 28],
	"ribbon": [52, 6, 52, 30],
	"bar": [0, 0, 0, 0],
}

static var _cache := {}


## `skin` in `colour`: the body tinted, the shine over it.
static func texture(skin: String, colour: Color) -> Texture2D:
	var key := "%s#%s" % [skin, colour.to_html()]
	if _cache.has(key):
		return _cache[key]
	var body := (load(DIR + skin + ".png") as Texture2D).get_image()
	body.decompress()
	body.convert(Image.FORMAT_RGBA8)
	var shine_path := DIR + skin + "_shine.png"
	var shine: Image = null
	if ResourceLoader.exists(shine_path):
		shine = (load(shine_path) as Texture2D).get_image()
		shine.decompress()
		shine.convert(Image.FORMAT_RGBA8)
	for y in body.get_height():
		for x in body.get_width():
			var c := body.get_pixel(x, y)
			var out := Color(c.r * colour.r, c.g * colour.g, c.b * colour.b, c.a)
			if shine:
				out = out.blend(shine.get_pixel(x, y))
			body.set_pixel(x, y, out)
	var result := ImageTexture.create_from_image(body)
	_cache[key] = result
	return result


## A StyleBoxTexture of `skin` in `colour`, stretched through its 9-slice margins.
static func box(skin: String, colour: Color) -> StyleBoxTexture:
	var style := StyleBoxTexture.new()
	style.texture = texture(skin, colour)
	var m: Array = MARGINS[skin]
	style.texture_margin_left = m[0]
	style.texture_margin_top = m[1]
	style.texture_margin_right = m[2]
	style.texture_margin_bottom = m[3]
	var c: Array = CONTENT[skin]
	style.content_margin_left = c[0]
	style.content_margin_top = c[1]
	style.content_margin_right = c[2]
	style.content_margin_bottom = c[3]
	return style


## Dresses `button` in the glossy skin of `colour`: lighter on hover, sunk when pressed, dim and
## greyed when disabled.
static func dress(button: Button, colour: Color) -> void:
	for state in ["normal", "focus"]:
		button.add_theme_stylebox_override(state, box("button", colour))
	button.add_theme_stylebox_override("hover", box("button", colour.lightened(0.08)))
	button.add_theme_stylebox_override("pressed", box("button_pressed", colour.darkened(0.08)))
	button.add_theme_stylebox_override("disabled", box("button", colour.darkened(0.45).lerp(Color(0.4, 0.4, 0.45), 0.4)))
