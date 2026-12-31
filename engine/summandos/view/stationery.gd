## The screens' look in the notebook world, on with `--soldier=<name>`: cards are squared sheets torn out of
## the notebook and taped down, buttons are pieces of card coloured in with crayon, icons are stickers
## (assets/desk, tools/art/stationery.py), and what is written on paper is written in ink.
class_name SummandosStationery
extends RefCounted

const DIR := "res://assets/desk/"
## The drawings in stickers.png, in its order, COLUMNS to a row.
const STICKERS := ["pencil", "ruler", "compass", "crown", "infinity", "board", "target", "monster", "star", "calendar", "abacus"]
const COLUMNS := 4
const STICKER := 192
## The sticker in the place of each of the game's own pictures (SummandosUi.art).
const IN_PLACE_OF := {"badge-recruit": "pencil", "badge-soldier": "ruler", "badge-captain": "compass", "badge-legend": "crown",
	"badge-endless": "infinity", "icon-gate": "board", "icon-aim": "target", "icon-boss": "monster", "icon-stars": "star"}
## The crayon of each rank's button, Recruit to Legend, and Endless's.
const RANKS := ["green", "blue", "orange", "red", "purple"]
const INK := Color("#27306B")
const BLUE := Color("#1B62BF")
const RED := Color("#D42F3C")

var palette: Dictionary
## What the light makes of white paper: itself by day, dimmer at night.
var paper := Color.WHITE


func _init(colours: Dictionary) -> void:
	palette = colours
	paper = Color.WHITE.lerp(palette.card, 0.55)


## Gives core's cards this look; undress() gives them back.
func dress_cards(font: Font) -> void:
	LilloTheme.card_frame = _nine("sheet", Vector4(80, 64, 80, 64), Vector4(46, 58, 46, 40), true)
	LilloTheme.card_ink = INK
	LilloTheme.card_theme = on_paper(font)


static func undress_cards() -> void:
	LilloTheme.card_ink = Color.WHITE
	LilloTheme.card_theme = null


## The theme of what is written on paper: ink, without the outline letters need over a scene.
static func on_paper(font: Font) -> Theme:
	var theme := Theme.new()
	theme.default_font = font
	theme.set_color("font_color", "Label", INK)
	theme.set_constant("outline_size", "Label", 0)
	return theme


## Every button of `theme` as a piece of coloured card.
func dress(theme: Theme) -> void:
	theme.set_stylebox("normal", "Button", face("yellow"))
	theme.set_stylebox("hover", "Button", face("yellow"))
	theme.set_stylebox("pressed", "Button", face("yellow", true))
	theme.set_stylebox("disabled", "Button", face("grey"))


## `button` in `crayon`, one of the button-<crayon>.png.
func paint(button: Button, crayon: String) -> void:
	for state in ["normal", "hover"]:
		button.add_theme_stylebox_override(state, face(crayon))
	button.add_theme_stylebox_override("pressed", face(crayon, true))


func face(crayon: String, pressed := false) -> StyleBoxTexture:
	var style := _nine("button-" + crayon, Vector4(24, 24, 24, 30), Vector4(18, 10, 18, 18))
	if pressed:
		style.modulate_color = paper.darkened(0.14)
		style.content_margin_top += 4
		style.content_margin_bottom -= 4
	return style


## A strip of plain paper to write a few words on.
func slip(room := Vector4(16, 12, 16, 20)) -> StyleBoxTexture:
	return _nine("slip", Vector4(20, 20, 20, 26), room)


## `room` is the margin its content keeps: left, top, right, bottom.
func _nine(name: String, edge: Vector4, room: Vector4, squares := false) -> StyleBoxTexture:
	var style := StyleBoxTexture.new()
	style.texture = load(DIR + name + ".png")
	style.texture_margin_left = edge.x
	style.texture_margin_top = edge.y
	style.texture_margin_right = edge.z
	style.texture_margin_bottom = edge.w
	style.content_margin_left = room.x
	style.content_margin_top = room.y
	style.content_margin_right = room.z
	style.content_margin_bottom = room.w
	if squares:
		style.axis_stretch_horizontal = StyleBoxTexture.AXIS_STRETCH_MODE_TILE_FIT
		style.axis_stretch_vertical = StyleBoxTexture.AXIS_STRETCH_MODE_TILE_FIT
	style.modulate_color = paper
	return style


## One of STICKERS as a picture.
static func sticker(name: String) -> AtlasTexture:
	var number := STICKERS.find(name)
	var part := AtlasTexture.new()
	part.atlas = load(DIR + "stickers.png")
	part.region = Rect2(number % COLUMNS * STICKER, number / COLUMNS * STICKER, STICKER, STICKER)
	return part


## A frame of paper with an inked edge, for a portrait `side` across; `edge` marks the chosen one.
func frame(side: float, edge := INK) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#DDF0FF") * paper
	style.set_corner_radius_all(int(side * 0.2))
	style.set_border_width_all(5 if edge != INK else 3)
	style.border_color = edge
	style.set_content_margin_all(5)
	return style


## The page behind every screen but the menu, which has the world itself.
func page() -> ColorRect:
	var rect := ColorRect.new()
	rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var paint := ShaderMaterial.new()
	paint.shader = preload("res://view/page.gdshader")
	paint.set_shader_parameter("paper", palette.pages[0])
	paint.set_shader_parameter("line", palette.paper_line)
	paint.set_shader_parameter("margin", palette.paper_margin)
	rect.material = paint
	var size := func() -> void: paint.set_shader_parameter("size", rect.size)
	rect.resized.connect(size)
	return rect


## The squad's weapon for `multiplier` as a toy that rocks to and fro, so it never shows its thin edge.
static func toy(multiplier: float, palette: Dictionary) -> Node3D:
	var kind: String = SummandosToys.HELD[SummandosArsenal.weapon_for(multiplier)]
	var holder := Node3D.new()
	var body := MeshInstance3D.new()
	body.mesh = SummandosDesk.meshes_of(SummandosToys.MODELS)[kind]
	body.material_override = SummandosSoldiers.material(palette)
	var box := body.mesh.get_aabb()
	var fit := 1.0 / maxf(box.size.x, box.size.z)
	body.scale = Vector3.ONE * fit
	body.position = -box.get_center() * fit + Vector3(0, 0.4, 0)
	var tilt := Node3D.new()
	tilt.rotation.x = 0.9
	tilt.add_child(body)
	holder.add_child(tilt)
	holder.ready.connect(func() -> void:
		var rock := holder.create_tween().set_loops()
		for turn in [0.4, -0.4]:
			rock.tween_property(holder, "rotation:y", turn, 0.9).set_trans(Tween.TRANS_SINE))
	return holder
