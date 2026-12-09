## The ten elements and which beats which, and the three temperaments. Eight elements form a
## wheel where each beats two and loses to two (Viento: one and one); Luz and Oscuridad only
## answer to each other.
class_name LillomonElements
extends RefCounted

const NEUTRAL := "neutral"
const STRONG := 1.5
const WEAK := 0.67
## What a temperament adds against the one it beats, and loses against the one that beats it.
const TEMPER := 1.1
const TEMPER_WEAK := 0.92

## attacker -> the elements it beats. An element is weak against whatever beats it.
const BEATS := {
	"fuego": ["planta", "metal"],
	"agua": ["fuego", "roca"],
	"planta": ["agua", "tierra"],
	"rayo": ["agua", "metal"],
	"tierra": ["rayo", "fuego"],
	"roca": ["viento", "rayo"],
	"metal": ["roca", "planta"],
	"viento": ["tierra"],
	"luz": ["oscuridad"],
	"oscuridad": ["luz"],
}
## temperament -> the one it beats.
const TEMPERAMENTS := {"madrugador": "siestero", "siestero": "trasnochador", "trasnochador": "madrugador"}
## The names temperaments had in older saves.
const OLD_TEMPERAMENTS := {"noble": "madrugador", "pillo": "siestero", "sabio": "trasnochador"}


## What an `attack` element does to a `defender` element: STRONG, WEAK or 1. Luz and Oscuridad
## are strong against each other.
static func multiplier(attack: String, defender: String) -> float:
	if BEATS.get(attack, []).has(defender):
		return STRONG
	if BEATS.get(defender, []).has(attack) or (attack == defender and attack != NEUTRAL):
		return WEAK
	return 1.0


## What the attacker's temperament does against the defender's: TEMPER, TEMPER_WEAK or 1.
static func temper(attacker: String, defender: String) -> float:
	if TEMPERAMENTS.get(attacker, "") == defender:
		return TEMPER
	return TEMPER_WEAK if TEMPERAMENTS.get(defender, "") == attacker else 1.0
