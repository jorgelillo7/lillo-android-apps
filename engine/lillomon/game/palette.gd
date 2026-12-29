## The game's colours.
class_name LillomonPalette
extends RefCounted

const INK := Color("28304e")
const PAPER := Color("f8f6ea")
const ACCENT := Color("e2553a")
const BUTTON := Color("2f9e8f")
const BUTTON_LIP := Color("1f6f66")
const MUTED := Color("6b7388")
## The temperament chip of a creature whose hour it is.
const IN_HOUR := Color("d08a1e")
const SKY := Color("bfe3f5")
const HP := Color("58c870")
## A figure that has gone up, dark enough to be read as text on paper.
const RISE := Color("1b7a45")
const HP_LOW := Color("e8b030")
const ALIENTO := Color("4f9be0")
const XP := Color("f0c040")
## The champion's stamp and its name on the pass's paper.
const GOLD := Color("a8780f")
## Gold dark enough to be read as text on paper.
const GOLD_INK := Color("6e4d05")
## The letters of the game's name, in turn.
const LOGO_FACE := Color("e2553a")
const LOGO_SHINE := Color("ffb59a")
const LOGO_SLAB := Color("8f2a1c")
const ELEMENT := {
	"neutral": Color("b0763c"), "fuego": Color("e2553a"), "agua": Color("3f8fd8"),
	"planta": Color("4fa35a"), "viento": Color("7fb8c9"), "roca": Color("9a8f7c"), "rayo": Color("e0b020"),
	"metal": Color("7f8ca3"), "tierra": Color("8f6a48"), "luz": Color("e8c860"), "oscuridad": Color("6a5a9a"),
}
const STATE := {
	"quemado": Color("e2553a"), "empapado": Color("3f8fd8"), "enredado": Color("4fa35a"), "aturdido": Color("e0b020"),
	"sofocado": Color("8f6a48"), "asustado": Color("7a60b8"), "deslumbrado": Color("d8b040"), "fichado": Color("c04a6a"),
	"despeinado": Color("7fb8c9"), "acorralado": Color("9a8f7c"), "abollado": Color("7f8ca3"),
}
## The two tones of the cloth under a menu's sheet.
const CLOTH := Color("2f8f84")
const CLOTH_LIGHT := Color("38998d")
## The minimap: each kind of ground, the woods, a building, and what is marked on it.
const MAP_GROUND := {
	"grass": Color("7cc06a"), "tall": Color("3f8f4a"), "soil": Color("a9773f"), "dirt": Color("d9b877"), "water": Color("4f9be0"),
	"pavement": Color("c9c6bd"), "road": Color("7d8194"), "plaza": Color("e3d3ad"), "platform": Color("b9b4a6"), "track": Color("5d5a66"),
	"colour": Color("e39a6a"), "boards": Color("b98a55"), "sand": Color("ecd29a"), "chapa": Color("a8a39b"), "muro": Color("4a3f4f"),
	"tarima": Color("c99a63"), "pared": Color("4a3f4f"), "risco": Color("8fcb78"), "frente": Color("6b5a66"), "talud": Color("9a6a3c"),
	"seto": Color("2f7a3c"), "wheat": Color("d2a24a"),
}
const MAP_WOODS := Color("2c6a3a")
const MAP_BUILDING := Color("b8553f")
const MAP_PLAYER := Color("ffffff")
const MAP_EXIT := Color("fff6c8")
const MAP_GOAL := Color("ffcc33")
const MAP_UNSEEN := Color("9aa0b3")
