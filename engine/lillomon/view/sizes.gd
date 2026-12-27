## How large a creature is drawn: its class from its metres, and whole screen pixels for each of
## its picture's pixels.
class_name LillomonSizes
extends RefCounted

## Under this many metres a creature takes this many screen pixels a picture pixel, on a screen
## 1080 wide and standing far; over the last it takes TOP.
const STEPS := [[0.25, 4], [0.6, 5], [1.1, 6], [1.7, 7], [3.0, 8]]
const TOP := 8
const NAMES := {4: "XS", 5: "S", 6: "M", 7: "L", 8: "XL"}
## A picture's side on the usual grid, and the pixels one of a larger grid takes at its largest.
const GRID := 64
const LARGE := 6
## An Old One still on the usual grid keeps the size it was drawn for when near, a pixel less far.
const OLD := 9
## Far, a creature takes the pixels of its class, never over FAR_MOST; near, two more, never under
## NEAR_LEAST nor over TOP: a picture of the usual grid turns crude past it.
const FAR_MOST := 7
const NEAR_MORE := 2
const NEAR_LEAST := 7
## Units a picture pixel takes in the frame every creature is laid out in.
const FRAME_PIXEL := 4.0
## Screen pixels a unit takes on the screen the steps are written for.
const WRITTEN := 1.5


## The class of `species`: XS, S, M, L, XL or XXL.
static func named(species: String) -> String:
	var metres := float(LillomonBestiary.SPECIES[species].get("m", 0.0))
	if metres >= STEPS[-1][0]:
		return "XXL"
	return NAMES[_step(metres)]


static func _step(metres: float) -> int:
	for step: Array in STEPS:
		if metres < step[0]:
			return step[1]
	return TOP


## Screen pixels a picture pixel of `species` takes on a screen 1080 wide, `near` or far; `grid`
## is the side of its picture.
static func pixels(species: String, near: bool, grid := GRID) -> int:
	var row: Dictionary = LillomonBestiary.SPECIES[species]
	var step := _step(float(row.get("m", 1.0)))
	if grid > GRID:
		return LARGE + 1 if near else LARGE
	if LillomonBestiary.OLD_ONES.has(species):
		return OLD if near else OLD - 1
	return clampi(step + NEAR_MORE, NEAR_LEAST, TOP) if near else mini(FAR_MOST, step)


## The scale of a frame whose pixels are to take `wanted` screen pixels on a 1080 screen, on one
## where a unit takes `unit` screen pixels: the nearest that keeps every pixel whole.
static func grain(wanted: int, unit: float) -> float:
	var whole := maxi(2, roundi(wanted * unit / WRITTEN))
	return whole / (FRAME_PIXEL * unit)


## How tall (or long, or wide across the wings) `species` is, as the bestiary says it: under a
## metre in centimetres, from a metre in metres with one decimal.
static func measure_words(species: String, texts: LillomonTexts) -> String:
	var row: Dictionary = LillomonBestiary.SPECIES[species]
	var metres := float(row.get("m", 0.0))
	var figure := "%d cm" % roundi(metres * 100.0) if metres < 1.0 else "%.1f m" % metres
	if texts.language == "es":
		figure = figure.replace(".", ",")
	var across: String = row.get("across", "height")
	return texts.t(across + "_of") % figure
