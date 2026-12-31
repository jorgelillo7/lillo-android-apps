## Summandos' colour themes: every colour the scene uses, by name. "sunset" is the game's look,
## "night" the dark mode; `named()` falls back to "sunset" for an unknown name.
class_name SummandosPalette
extends RefCounted

const NAMES := ["sunset", "night"]

const THEMES := {
	"sunset": {
		"sky_top": Color("#FF8F6B"), "sky": Color("#FFD3A8"), "ambient": Color("#FFE2CC"),
		"track": Color("#E2C29C"), "track_stripe": Color("#C9A57C"), "edge": Color("#7A4E3A"),
		"squad": Color("#13A89E"), "squad_dark": Color("#0B5E58"), "skin": Color("#F2C9A0"),
		"enemy": Color("#7B3FD1"), "enemy_dark": Color("#3E1C73"), "enemy_skin": Color("#C8A2F0"),
		"boss": Color("#9B2FD1"), "boss_belly": Color("#F2A6E0"), "boss_horns": Color("#FFF1D6"),
		"good_gate": Color(0.07, 0.66, 0.62, 0.45), "bad_gate": Color(0.48, 0.25, 0.82, 0.45),
		"good_floor": Color("#3CC2B5"), "bad_floor": Color("#9C6BE0"),
		"neutral_gate": Color(1.0, 0.82, 0.25, 0.4), "neutral_floor": Color("#E8B04A"),
		"weapon": Color("#FFD23F"), "bullet": Color("#FFF3B0"), "outline": Color("#3A1C0E"),
		"hurt": Color("#FF3B30"), "gain": Color("#7CFF6B"),
		"hill_far": Color("#F29A6E"), "hill_near": Color("#D9785A"), "cloud": Color("#FFF4E6"),
		"gate_frame": Color("#FFC83D"), "sign_good": Color("#0C807A"), "sign_bad": Color("#6A2FC0"),
		"sign_neutral": Color("#2A1838"), "sign_border": Color("#3A1C0E"), "sign_neutral_border": Color("#FFC83D"),
		"sign_text": Color("#FFFFFF"),
		"water": Color("#38B6E8"), "water_deep": Color("#1F7FC4"), "water_shine": Color("#E6FAFF"),
		"bank": Color("#7CC65A"), "bank_dark": Color("#4E9A3C"), "rail": Color("#8A5634"),
		"pillar": Color("#6B4430"), "horizon": Color("#E98A6A"),
		"water_glow": Color(0.06, 0.3, 0.5, 0.35), "prop_tint": Color("#FFFFFF"), "art_tint": Color("#FFFFFF"), "sun": Color("#FFE6C7"),
		"fireball": Color("#FF7A1A"), "landing": Color(0.95, 0.15, 0.05, 0.55), "flash": Color("#FFFBEA"),
		"bone": Color("#F4EEDC"), "shockwave": Color(1.0, 0.95, 0.8, 0.8), "leader_ring": Color("#FFD23F"),
		"squad_glow": 0.0,
		"ruler": Color("#DDB27C"), "ruler_grain": Color("#CB9A62"), "ruler_ink": Color(0.36, 0.19, 0.1, 0.62), "ruler_rim": Color("#A9A3A0"),
		"desk_light": Color("#FFFBF2"), "wax": Color("#FFFFFF"), "card": Color("#FFFFFF"), "sky_card": "sun",
		"paper": Color("#FDFAF0"), "paper_line": Color("#A9D3EC"), "paper_margin": Color("#FF5468"),
		"pages": [Color("#A9DEFF"), Color("#FFE98A"), Color("#ACEFB4"), Color("#FFC2D4")],
		"ink": Color("#46208F"), "ink_shine": Color("#CDB6FF"), "board_wood": Color("#D99A55"), "chalk": Color("#FFFDF4"),
		"confetti": [Color("#FF5D6C"), Color("#FFC83D"), Color("#3DB4F2"), Color("#5FCB6B"), Color("#FF9A3D"), Color("#B071F0")],
		"crayons": [Color("#FF5D6C"), Color("#FFC83D"), Color("#3DB4F2"), Color("#5FCB6B"), Color("#FF9A3D")],
	},
	"night": {
		"sky_top": Color("#070A1A"), "sky": Color("#26305E"), "ambient": Color("#6A74A8"),
		"track": Color("#2A3154"), "track_stripe": Color("#222846"), "edge": Color("#00E0FF"),
		"squad": Color("#22D3EE"), "squad_dark": Color("#0E7490"), "skin": Color("#F2C9A0"),
		"enemy": Color("#FF3D8B"), "enemy_dark": Color("#8A1047"), "enemy_skin": Color("#B8F35C"),
		"boss": Color("#E11D74"), "boss_belly": Color("#FFB3D1"), "boss_horns": Color("#B8F35C"),
		"good_gate": Color(0.13, 0.83, 0.93, 0.4), "bad_gate": Color(1.0, 0.24, 0.55, 0.4),
		"good_floor": Color("#1592A8"), "bad_floor": Color("#B0245E"),
		"neutral_gate": Color(1.0, 0.84, 0.04, 0.35), "neutral_floor": Color("#8A6A12"),
		"weapon": Color("#FFD60A"), "bullet": Color("#FFFFFF"), "outline": Color("#000000"),
		"hurt": Color("#FF5C5C"), "gain": Color("#9CFF57"),
		"hill_far": Color("#2C3566"), "hill_near": Color("#1B2148"), "cloud": Color("#3B4580"),
		"gate_frame": Color("#FFD60A"), "sign_good": Color("#0B6F86"), "sign_bad": Color("#9C1652"),
		"sign_neutral": Color("#0B0E24"), "sign_border": Color("#00E0FF"), "sign_neutral_border": Color("#FFD60A"),
		"sign_text": Color("#FFFFFF"),
		"water": Color("#0D1A4A"), "water_deep": Color("#070C2A"), "water_shine": Color("#3FE6FF"),
		"bank": Color("#3A4C96"), "bank_dark": Color("#24306A"), "rail": Color("#00E0FF"),
		"pillar": Color("#1A2050"), "horizon": Color("#3A2A6E"),
		"water_glow": Color(1.0, 0.24, 0.73, 0.5), "prop_tint": Color("#8490CC"), "art_tint": Color("#8F9BD8"), "sun": Color("#9AA8FF"),
		"fireball": Color("#FF7A1A"), "landing": Color(1.0, 0.2, 0.3, 0.6), "flash": Color("#FFFFFF"),
		"bone": Color("#E8F7FF"), "shockwave": Color(0.25, 0.9, 1.0, 0.8), "leader_ring": Color("#FFD60A"),
		# The blue moonlight darkens warm squad colours (orange reads brown): the squad shines a little.
		"squad_glow": 0.45,
		"ruler": Color("#3B3152"), "ruler_grain": Color("#2E2745"), "ruler_ink": Color(0.62, 0.72, 1.0, 0.5), "ruler_rim": Color("#5B6290"),
		"desk_light": Color("#98A4E0"), "wax": Color("#8E9BD6"), "card": Color("#A3AEE6"), "sky_card": "moon",
		"paper": Color("#1D2040"), "paper_line": Color("#3F4A8C"), "paper_margin": Color("#E04FA0"),
		"pages": [Color("#1E2C66"), Color("#3A2560"), Color("#143F55"), Color("#45214F")],
		"ink": Color("#A63DF0"), "ink_shine": Color("#F0D6FF"), "board_wood": Color("#8A6A9E"), "chalk": Color("#EAF1FF"),
		"confetti": [Color("#FF5D8C"), Color("#FFD23F"), Color("#3FC8FF"), Color("#6BE08A"), Color("#FF9A4D"), Color("#B98CFF")],
		"crayons": [Color("#FF5D8C"), Color("#FFD23F"), Color("#3FC8FF"), Color("#6BE08A"), Color("#FF9A4D")],
	},
}


## Squad colours the player can pick: [squad, helmets/badge]. Each one was checked to stay apart
## from both palettes' enemies, boss and track with every kind of colour vision (tests).
const SQUADS := {
	"default": [],
	"sky": [Color("#38BDF8"), Color("#0B6E99")],
	"orange": [Color("#FF8A1F"), Color("#A34E05")],
	"lime": [Color("#A3E635"), Color("#4D7C0F")],
	"white": [Color("#F2F2F7"), Color("#8A8AA0")],
}
## The steel ruler [face, highlight, engraving, rim] under a squad that the wooden one would swallow, by theme and squad.
const STEEL_RULERS := {"sunset": {"orange": [Color("#C5D2E3"), Color("#E8EEF6"), Color("#1F2937"), Color("#7D8CA3")]}}
## A pencil soldier's bare wood, and the slate blue of a pale squad's lead and painted band (paler than
## PALE_SQUAD, its luminance), which would melt into the wood in its own colour; a BRIGHT_SQUAD's are in
## its darker tone for the same reason.
const PENCIL_WOOD := Color("#FFE3B4")
const PENCIL_SLATE := Color("#3D4F86")
const PALE_SQUAD := 0.85
const BRIGHT_SQUAD := 0.75
## Boss colours, one per boss in turn: each stays apart from every squad colour and both tracks
## with every kind of colour vision (tests).
const BOSS_COLOURS := [Color("#9B2FD1"), Color("#DC2626"), Color("#5B3FE0"), Color("#A21CAF"),
	Color("#9F1239"), Color("#C026D3")]
## The smallest colour difference (ΔE, any vision) a squad keeps from enemies, boss and track.
const MIN_DIFFERENCE := 19.0


## Theme `name` with the squad in `squad` (one of SQUADS; "default" keeps the theme's own).
static func named(name: String, squad := "default") -> Dictionary:
	var theme: Dictionary = THEMES.get(name, THEMES[NAMES[0]]).duplicate()
	var pick: Array = SQUADS.get(squad, [])
	if not pick.is_empty():
		theme.squad = pick[0]
		theme.squad_dark = pick[1]
	var steel: Array = STEEL_RULERS.get(name, {}).get(squad, [])
	if not steel.is_empty():
		theme.ruler = steel[0]
		theme.ruler_grain = steel[1]
		theme.ruler_ink = steel[2]
		theme.ruler_rim = steel[3]
		theme.steel = true
	return theme


## The swatch shown for each squad choice under theme `name`.
static func swatches(name: String) -> Dictionary:
	var result := {}
	for squad in SQUADS:
		result[squad] = named(name, squad).squad
	return result
