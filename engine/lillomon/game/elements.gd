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
## What an attack gains from being of one of its user's elements.
const SAME := 1.2
## The least and the most an attack does to a creature of two elements.
const LEAST := 0.5
const MOST := 2.0
## A result this close to 1 reads as neither strong nor weak.
const EVEN := 0.05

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
## The first hour of each temperament's part of the day: early birds have the morning, nappers the
## afternoon and night owls the night.
const HOURS := {"madrugador": 6, "siestero": 14, "trasnochador": 20}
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


## What an `attack` element does to a creature of `elements` (one or two): the two results
## multiplied, never under LEAST nor over MOST.
static func against(attack: String, elements: Array) -> float:
	var result := 1.0
	for element: String in elements:
		result *= multiplier(attack, element)
	return clampf(result, LEAST, MOST)


## What a creature of `elements` hits hard with one of its own.
static func beats(elements: Array) -> Array:
	return BEATS.keys().filter(func(e: String) -> bool:
		return elements.any(func(own: String) -> bool: return BEATS.get(own, []).has(e)))


## The attacks that land hard on a creature of `elements`, all of them taken together.
static func loses_to(elements: Array) -> Array:
	return BEATS.keys().filter(func(e: String) -> bool: return reads(against(e, elements)) > 0)


## How a result reads: 1 for strong, -1 for weak, 0 for neither.
static func reads(result: float) -> int:
	return 0 if absf(result - 1.0) <= EVEN else (1 if result > 1.0 else -1)


## True for a result in which both elements of the defender count the same way: as strong, or as
## weak, as a hit can be.
static func twice(result: float) -> bool:
	return result >= MOST - EVEN or result <= LEAST + EVEN


## What the attacker's temperament does against the defender's: TEMPER, TEMPER_WEAK or 1.
static func temper(attacker: String, defender: String) -> float:
	if TEMPERAMENTS.get(attacker, "") == defender:
		return TEMPER
	return TEMPER_WEAK if TEMPERAMENTS.get(defender, "") == attacker else 1.0


## The temperament whose part of the day `hour` (0 to 23) falls in.
static func of_hour(hour: int) -> String:
	if hour >= HOURS.trasnochador or hour < HOURS.madrugador:
		return "trasnochador"
	return "siestero" if hour >= HOURS.siestero else "madrugador"

