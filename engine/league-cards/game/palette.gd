extends RefCounted
## Every colour the game draws with, by name, and each seat's kit. Kits stand apart from the grass
## and the shooter's shirt from the keeper's for every kind of colour vision (tests).

const GUEST := "guest"
const MIN_DIFFERENCE := 19.0

const NIGHT := Color("2b2340")
const INK := Color("1b1630")
const PITCH := Color("2f7d3c")
const PITCH_LIGHT := Color("38893f")
const SKIN := Color("f2c79b")
const GOLD := Color("ffc83d")
## The stands at night: dark concrete, and the seat rows under the fans.
const STAND := Color("3b3658")
const SEATS := Color("272244")
## The royal box: its seats and its glass front.
const ROYAL := Color("6b3fa0")
const GLASS := Color(0.6, 0.85, 1.0, 0.35)
const CREAM := Color("f4f1ea")
const DANGER := Color("d9443b")
## The interface, kept to a few colours that each mean something: one brand colour for the
## screen's main action, one neutral tone for every other button, light text with a muted tone
## for secondary lines, gold for trophies and highlights, the danger red for losses, and the
## reporter's lilac for whatever he says.
const BRAND := Color("e0662f")
const SECONDARY := Color("3d3756")
const MUTED := Color("c9c4d8")
const REPORTER := Color("a791f5")

## Each seat's colours: the home kit (Manu's a touch lighter to stand out on the pitch) and a dark
## tone of it, the fill behind white text.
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

## Seats whose home colour reads as bare skin on the footballer model: on the pitch they wear the
## dark tone.
const SKIN_LIKE_KITS := ["manu"]


## A seat's shirt on the pitch.
static func shirt(seat: String) -> Color:
	var kit: Dictionary = KITS.get(seat, KITS[GUEST])
	return kit["away"] if SKIN_LIKE_KITS.has(seat) else kit["home"]


## The keeper's shirt for a team in `team` facing a shooter in `shooter`: a tone of the team's
## colour (darker when it is light, lighter when it is dark), or the other tone, or the team's own
## colour, whichever first stands apart from the shooter's shirt for everyone.
static func keeper_shirt(team: Color, shooter: Color) -> Color:
	var light := team.get_luminance() > 0.45
	var tones := [team.darkened(0.55), team.lightened(0.55)] if light else [team.lightened(0.55), team.darkened(0.55)]
	tones.append(team)
	var best: Color = tones[0]
	for tone: Color in tones:
		if LilloColours.worst_difference(tone, shooter) >= MIN_DIFFERENCE:
			return tone
		if LilloColours.worst_difference(tone, shooter) > LilloColours.worst_difference(best, shooter):
			best = tone
	return best


## The dark tone of a seat: fills behind white text (plates, buttons).
static func fill(id: String) -> Color:
	return KITS[id]["away"]
