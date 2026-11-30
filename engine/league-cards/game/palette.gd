extends RefCounted
## Every colour the game draws with, by name. Type colours are the shop's and the pitch discs';
## each seat's kit dresses its players. Both sets stay apart for every kind of colour vision (tests).

const C := preload("res://game/catalog.gd")

const MIN_DIFFERENCE := 19.0

const NIGHT := Color("2b2340")
const INK := Color("1b1630")
const PITCH := Color("2f7d3c")
const PITCH_LIGHT := Color("38893f")
const STONE := Color("b9a27c")
const STONE_DARK := Color("7d6a4c")
const SKIN := Color("f2c79b")
const GOLD := Color("ffc83d")
## A shop card's frame, and the ribbon that says a card counters the rival.
## The stands at night: dark concrete, and the seat rows under the fans.
const STAND := Color("3b3658")
const SEATS := Color("272244")
## The royal box: its seats and its glass front.
const ROYAL := Color("6b3fa0")
const GLASS := Color(0.6, 0.85, 1.0, 0.35)
const CARD_EDGE := Color("fff3dc")
const COUNTER := Color("e23b5a")
## Synergies: a mix of types that plays better together.
const SYNERGY := Color("17a398")
const CREAM := Color("f4f1ea")
const DANGER := Color("d9443b")
## The interface, kept to a few colours that each mean something: one brand colour for the
## screen's main action, one neutral tone for every other button, light text with a muted tone
## for secondary lines, gold for stars, money, trophies and highlights, the danger red for
## clausulazos and losses, and the reporter's lilac for whatever he says.
const BRAND := Color("e0662f")
const SECONDARY := Color("3d3756")
const MUTED := Color("c9c4d8")
const REPORTER := Color("a791f5")

## Each seat's colours, from the deck's characters: the home kit is the deck colour (Manu's a touch
## lighter to stand out on the pitch); the away kit is a dark tone of it, worn by the rival when both
## home kits look alike, and the fill behind white text.
const KITS := {
	"manu": {"home": Color("f39679"), "away": Color("57362c")},
	"fabio": {"home": Color("e86f9c"), "away": Color("a24e6d")},
	"lucen": {"home": Color("4cc38a"), "away": Color("1d4a34")},
	"pablo": {"home": Color("2ec4b6"), "away": Color("114742")},
	"ruben": {"home": Color("e5b33e"), "away": Color("453613")},
	"javi": {"home": Color("53bdeb"), "away": Color("204859")},
	"gafe": {"home": Color("7ad06b"), "away": Color("294724")},
	"guest": {"home": Color("f2f2f2"), "away": Color("5c5c5c")},
}

const TYPE := {
	C.DEF: Color("2b6fd6"),
	C.FWD: Color("f2a20c"),
	C.WNG: Color("13a06f"),
	C.GK: Color("e05aa8"),
}


## The body colours of a duel: the player's side always at home, the rival away when the two home
## kits would look alike to anyone. Returns [player's kit, rival's kit].
static func kits(player: String, rival: String) -> Array:
	var mine: Color = KITS.get(player, KITS["guest"])["home"]
	var other: Dictionary = KITS.get(rival, KITS["guest"])
	var theirs: Color = other["home"]
	if LilloColours.worst_difference(mine, theirs) < MIN_DIFFERENCE:
		theirs = other["away"]
	return [mine, theirs]


## The dark tone of a seat: fills behind white text (plates, buttons).
static func fill(id: String) -> Color:
	return KITS[id]["away"]


## A star's cap: gold, unless the kit is too close to gold, then ink.
static func star_cap(kit: Color) -> Color:
	return GOLD if LilloColours.worst_difference(kit, GOLD) >= MIN_DIFFERENCE else INK
