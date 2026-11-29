extends RefCounted
## Every colour the game draws with, by name. Type colours are the shop's and the pitch discs';
## team colours dress the players. Both sets stay apart for every kind of colour vision (tests).

const C := preload("res://game/catalog.gd")

const MIN_DIFFERENCE := 19.0

const NIGHT := Color("2b2340")
const INK := Color("1b1630")
const PITCH := Color("3f9a4a")
const PITCH_LIGHT := Color("4aa955")
const STONE := Color("b9a27c")
const STONE_DARK := Color("7d6a4c")
const SKIN := Color("f2c79b")
const GOLD := Color("ffc83d")
const CREAM := Color("f4f1ea")
const MINT := Color("5fd8bc")
const DANGER := Color("d9443b")

const YOU := Color("f2f2f2")
const YOU_PLATE := Color("2f7fe0")
const RIVAL := Color("2a2438")
const RIVAL_PLATE := Color("c8466f")

const TYPE := {
	C.DEF: Color("2b6fd6"),
	C.FWD: Color("f2a20c"),
	C.WNG: Color("13a06f"),
	C.GK: Color("e05aa8"),
}
