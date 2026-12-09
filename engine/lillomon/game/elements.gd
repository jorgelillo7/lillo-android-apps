## The ten elements and which beats which, and the three temperaments: our own chart, named
## after the land. Every element beats three and loses to three.
class_name LillomonElements
extends RefCounted

const NEUTRAL := "neutral"
const STRONG := 1.5
const WEAK := 0.67
## What a temperament adds against the one it beats.
const TEMPER := 1.25

## attacker -> the elements it beats. An element is weak against whatever beats it.
const BEATS := {
	"brasa": ["monte", "hierro", "cierzo"],
	"rio": ["brasa", "piedra", "barro"],
	"monte": ["rio", "piedra", "chispa"],
	"cierzo": ["monte", "barro", "sombra"],
	"piedra": ["brasa", "cierzo", "luz"],
	"chispa": ["rio", "cierzo", "hierro"],
	"hierro": ["piedra", "sombra", "luz"],
	"barro": ["chispa", "hierro", "brasa"],
	"luz": ["sombra", "rio", "barro"],
	"sombra": ["luz", "monte", "chispa"],
}
## temperament -> the one it beats.
const TEMPERAMENTS := {"noble": "pillo", "pillo": "sabio", "sabio": "noble"}


## What an `attack` element does to a `defender` element: STRONG, WEAK or 1. Luz and Sombra are
## strong against each other.
static func multiplier(attack: String, defender: String) -> float:
	if BEATS.get(attack, []).has(defender):
		return STRONG
	if BEATS.get(defender, []).has(attack) or (attack == defender and attack != NEUTRAL):
		return WEAK
	return 1.0


## What the attacker's temperament adds against the defender's: TEMPER or 1.
static func temper(attacker: String, defender: String) -> float:
	return TEMPER if TEMPERAMENTS.get(attacker, "") == defender else 1.0
