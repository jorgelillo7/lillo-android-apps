## Every colour the game uses, by name, in its two looks: "day" and "dusk", and "night" for the
## night twist's world (the screens keep the player's look). Each course is told apart by its rail
## stripe. `named()` falls back to "day".
class_name MinigolfPalette
extends RefCounted

## The looks a player picks.
const NAMES := ["day", "dusk"]
## Every look the world can be drawn in.
const WORLDS := ["day", "dusk", "night"]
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
	"night": {
		"sky_top": Color("#0E1433"), "sky": Color("#2E3D73"), "ambient": Color("#7F8FD0"),
		"sun": Color("#B8C6FF"), "sun_energy": 0.42,
		"fairway": Color("#3F8A6A"), "fairway_stripe": Color("#387E61"), "grass": Color("#2F6B57"),
		"chalk": Color("#9A9CB8"), "underside": Color("#4C4178"), "underside_dark": Color("#3A3163"),
		"rail": Color("#E4E8FA"), "sand": Color("#C9B98A"), "ice": Color("#9CC6EE"), "boost": Color("#FFC83D"),
		"water": Color("#2D5D9C"), "cliff": Color("#9895B0"),
		"ball": Color("#FFFFFF"), "ink": Color("#12101F"), "cloud": Color("#3B4677"), "cloud_shade": Color("#2A3260"), "deep_sky": Color("#1A2250"),
		"tree": Color("#2E7059"), "tree_dark": Color("#235645"), "blossom": Color("#C48AB0"), "trunk": Color("#5E4540"),
		"rock": Color("#8A82A0"), "wall": Color("#C9CCE0"), "white": Color("#EEF1FF"), "roof": Color("#9A5060"),
		"flag": Color("#FF5E6E"), "cup": Color("#12101F"), "ready": Color("#FFF3B8"), "aim": Color("#FFF4E0"),
		"panel": Color("#FFF8F0"), "panel_text": Color("#1C1830"), "accent": Color("#FF6F59"),
		"accent_lip": Color("#B23F33"), "button": Color("#1FA394"), "button_lip": Color("#106A60"),
		"gold": Color("#FFC83D"), "silver": Color("#C9D3DD"), "bronze": Color("#D9925B"),
		"lamp": Color("#FFE29A"), "lamp_energy": 2.2,
		"rail_side": Color("#BEC3DC"), "fairway_edge": Color("#357559"), "grass_light": Color("#3B7D65"),
		"foam": Color("#C9D8FF"), "shadow": Color("#05040C"), "dust": Color("#C8CCE6"),
		"ice_sheen": Color("#D2E8FF"), "ice_glow": 0.6, "cloud_rim": Color("#94A6E8"),
		"glow": Color("#FFE7A3"),
	},
}

## Each course's rail stripe: teal Meadow, coral Coast, violet Sierra.
const STRIPES := [Color("#22B8A7"), Color("#FF6F59"), Color("#8B6FE8")]

## Ball colours to pick from; the ghosts of friends wear theirs.
const BALLS := [Color("#FFFFFF"), Color("#FFD23F"), Color("#FF9EC4"), Color("#5BC0FF"), Color("#9B7BFF"),
	Color("#FF8A3D")]
## Each ball colour's pattern colour (band, dots, the other half).
const BALL_TRIMS := [Color("#FF4F5E"), Color("#FFFFFF"), Color("#FFFFFF"), Color("#FFFFFF"), Color("#FFFFFF"),
	Color("#FFFFFF")]
## Flags (MinigolfCosmetics.FLAGS): the cloth and the band near the pole.
const FLAG_CLOTHS := [Color("#FF4F5E"), Color("#22B8A7"), Color("#FF6F59"), Color("#8B6FE8"), Color("#FFC83D")]
const FLAG_BANDS := [Color("#FFFFFF"), Color("#FFFFFF"), Color("#FFFFFF"), Color("#FFFFFF"), Color("#2B2540")]
## Trails (MinigolfCosmetics.TRAILS) other than the ball's own colour: sparkle's two golds, the
## comet's head and tail.
const SPARKLE := [Color("#FFFFFF"), Color("#FFD23F")]
const COMET := [Color("#FFF3B0"), Color("#FF4F5E")]


static func named(look: String) -> Dictionary:
	return LOOKS.get(look, LOOKS.day)


## The world on a night twist.
static func night() -> Dictionary:
	return LOOKS.night


## A ball id's colour (MinigolfCosmetics: colour + 16 × pattern).
static func ball_colour(ball: int) -> Color:
	return ball(MinigolfCosmetics.colour_of(ball))


static func ball_trim(ball: int) -> Color:
	return BALL_TRIMS[clampi(MinigolfCosmetics.colour_of(ball), 0, BALL_TRIMS.size() - 1)]


static func flag(index: int) -> Array:
	var i := clampi(index, 0, FLAG_CLOTHS.size() - 1)
	return [FLAG_CLOTHS[i], FLAG_BANDS[i]]


## The colour along trail `trail` of a ball of `colour`: a LilloRibbonTrail's `colour_at`.
## `time_of` returns seconds, for the trails that move.
static func trail_colours(trail: int, colour: Color, time_of: Callable) -> Callable:
	match trail:
		1: return func(f: float) -> Color:
			return (SPARKLE[0] as Color).lerp(SPARKLE[1], 0.5 + 0.5 * sin(f * 38.0 - float(time_of.call()) * 14.0))
		2: return LilloRibbonTrail.rainbow(time_of)
		3: return LilloRibbonTrail.blend(COMET[0], COMET[1])
	return func(_f: float) -> Color: return colour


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
