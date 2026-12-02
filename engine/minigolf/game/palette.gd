## Every colour the game uses, by name, in its two looks: "day" and "dusk". Each course is told
## apart by its rail stripe. `named()` falls back to "day".
class_name MinigolfPalette
extends RefCounted

const NAMES := ["day", "dusk"]
## Colours that must stay apart under every kind of colour vision (tests).
const MIN_DIFFERENCE := 12.0

const LOOKS := {
	"day": {
		"sky_top": Color("#8FD3F4"), "sky": Color("#FDE9C9"), "ambient": Color("#FFF1DC"),
		"sun": Color("#FFF3DD"), "sun_energy": 1.15,
		"fairway": Color("#7ED67A"), "fairway_stripe": Color("#6CC96A"), "grass": Color("#58B368"),
		"chalk": Color("#F6E7C8"), "underside": Color("#E88F7A"), "underside_dark": Color("#C96F6A"),
		"rail": Color("#FFF8EC"), "sand": Color("#FBE7B5"), "ice": Color("#CFEFFF"), "boost": Color("#FFD23F"),
		"water": Color("#4FC3E8"), "cliff": Color("#E9D2AC"),
		"ball": Color("#FFFFFF"), "ink": Color("#2B2540"), "cloud": Color("#FFFFFF"), "cloud_shade": Color("#E7EEF8"), "deep_sky": Color("#A9DDF5"),
		"tree": Color("#4CAF63"), "tree_dark": Color("#3C8F57"), "blossom": Color("#F7A8C4"), "trunk": Color("#9A6B4F"),
		"rock": Color("#D9B48A"), "wall": Color("#F1E4CF"), "white": Color("#FFFFFF"), "roof": Color("#E2725B"),
		"flag": Color("#FF4F5E"), "cup": Color("#2B2540"), "ready": Color("#FFFFFF"), "aim": Color("#FFFFFF"),
		"panel": Color("#FFFDF7"), "panel_text": Color("#2B2540"), "accent": Color("#FF6F59"),
		"accent_lip": Color("#C9483A"), "button": Color("#22B8A7"), "button_lip": Color("#14786D"),
		"gold": Color("#FFC83D"), "silver": Color("#C9D3DD"), "bronze": Color("#D9925B"),
		"lamp": Color("#FFE7A3"), "lamp_energy": 0.0,
		"rail_side": Color("#E6D6C4"), "fairway_edge": Color("#5DB862"), "grass_light": Color("#6FC77A"),
		"foam": Color("#E9FAFF"), "shadow": Color("#2B2540"), "dust": Color("#FFF3DD"),
		"ice_sheen": Color("#F2FBFF"), "ice_glow": 0.1, "cloud_rim": Color("#FFFFFF"),
	},
	"dusk": {
		"sky_top": Color("#3B2F63"), "sky": Color("#F7A27A"), "ambient": Color("#C9A7C8"),
		"sun": Color("#FFC59A"), "sun_energy": 0.95,
		"fairway": Color("#4FA98A"), "fairway_stripe": Color("#449A7E"), "grass": Color("#3C8C73"),
		"chalk": Color("#D9B9A6"), "underside": Color("#A0527A"), "underside_dark": Color("#7A3C66"),
		"rail": Color("#F3E3D3"), "sand": Color("#D9B47A"), "ice": Color("#A6DCFA"), "boost": Color("#FFC83D"),
		"water": Color("#3F8FC4"), "cliff": Color("#C9A48E"),
		"ball": Color("#FFFFFF"), "ink": Color("#1C1830"), "cloud": Color("#F6C3B4"), "cloud_shade": Color("#C99AB2"), "deep_sky": Color("#6E5A9E"),
		"tree": Color("#2F8C66"), "tree_dark": Color("#246E55"), "blossom": Color("#E58AB4"), "trunk": Color("#7A5040"),
		"rock": Color("#B8906E"), "wall": Color("#E2CDB8"), "white": Color("#FFF4EA"), "roof": Color("#C9584C"),
		"flag": Color("#FF5E6E"), "cup": Color("#1C1830"), "ready": Color("#FFFFFF"), "aim": Color("#FFF4E0"),
		"panel": Color("#FFF8F0"), "panel_text": Color("#1C1830"), "accent": Color("#FF6F59"),
		"accent_lip": Color("#B23F33"), "button": Color("#1FA394"), "button_lip": Color("#106A60"),
		"gold": Color("#FFC83D"), "silver": Color("#C9D3DD"), "bronze": Color("#D9925B"),
		"lamp": Color("#FFD27A"), "lamp_energy": 1.6,
		"rail_side": Color("#DCC6BA"), "fairway_edge": Color("#3D8F74"), "grass_light": Color("#4A9F82"),
		"foam": Color("#FFE3D8"), "shadow": Color("#1C1830"), "dust": Color("#F3D9C6"),
		"ice_sheen": Color("#C9E9FF"), "ice_glow": 0.42, "cloud_rim": Color("#FFE8DC"),
	},
}

## Each course's rail stripe: teal Meadow, coral Coast, violet Sierra.
const STRIPES := [Color("#22B8A7"), Color("#FF6F59"), Color("#8B6FE8")]

## Ball colours to pick from; the ghosts of friends wear theirs.
const BALLS := [Color("#FFFFFF"), Color("#FFD23F"), Color("#FF9EC4"), Color("#5BC0FF"), Color("#9B7BFF"),
	Color("#FF8A3D")]


static func named(look: String) -> Dictionary:
	return LOOKS.get(look, LOOKS.day)


static func stripe(course: int) -> Color:
	return STRIPES[clampi(course, 0, STRIPES.size() - 1)]


static func ball(index: int) -> Color:
	return BALLS[clampi(index, 0, BALLS.size() - 1)]


static func medal_colour(colours: Dictionary, medal: MinigolfScore.Medal) -> Color:
	match medal:
		MinigolfScore.Medal.GOLD: return colours.gold
		MinigolfScore.Medal.SILVER: return colours.silver
		MinigolfScore.Medal.BRONZE: return colours.bronze
	return Color(1, 1, 1, 0.2)
