## The elements and which beats which: our own chart, named after the land.
class_name LillomonElements
extends RefCounted

const NEUTRAL := "neutral"
const BRASA := "brasa"
const RIO := "rio"
const MONTE := "monte"
const CIERZO := "cierzo"

const STRONG := 1.5
const WEAK := 0.67

## attacker -> the elements it beats. An element is weak against whatever beats it.
const BEATS := {
	BRASA: [MONTE, CIERZO],
	RIO: [BRASA],
	MONTE: [RIO],
	CIERZO: [MONTE],
}


## What an `attack` element does to a `defender` element: STRONG, WEAK or 1.
static func multiplier(attack: String, defender: String) -> float:
	if BEATS.get(attack, []).has(defender):
		return STRONG
	if BEATS.get(defender, []).has(attack) or (attack == defender and attack != NEUTRAL):
		return WEAK
	return 1.0


## An element that beats `element`, "" when none does.
static func counter(element: String) -> String:
	for e in BEATS:
		if BEATS[e].has(element):
			return e
	return ""
