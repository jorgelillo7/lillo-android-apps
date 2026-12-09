class_name LillomonFonts
extends RefCounted
## The game's one typeface, in pixels like everything else on screen: Jersey 15. Titles and text
## differ by size and colour, not by face. Signs it lacks come from the core's face.

const FACE := preload("res://assets/fonts/Jersey15-Regular.ttf")

## Jersey 15 is narrow: text written for a size is drawn this much larger and takes the same room.
const SCALE := 1.15
## A button's words were sized for a wide, all-capitals face: they need more.
const BUTTON_SCALE := 1.25

static var _font: FontVariation
static var _logo: FontVariation


static func title() -> Font:
	return body()


## The face made heavier, for the game's name alone.
static func logo() -> Font:
	if _logo == null:
		_logo = FontVariation.new()
		_logo.base_font = FACE
		_logo.variation_embolden = 0.9
	return _logo


static func body() -> Font:
	if _font == null:
		_font = FontVariation.new()
		_font.base_font = FACE
		_font.fallbacks = [LilloTheme.BODY_FONT]
	return _font
