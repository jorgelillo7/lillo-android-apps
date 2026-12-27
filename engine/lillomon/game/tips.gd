class_name LillomonTips
extends RefCounted
## What a fight explains the first time it comes up: one line each, once per saved game.

const ORDER := ["tip_breath", "tip_rest", "tip_arrow", "tip_rank", "tip_hour", "tip_reaction", "tip_called"]


## The tip the player's turn calls for and has not been `told`, or "" when there is none.
## `known` holds the species whose elements the player has seen.
static func next(battle: LillomonBattle, known: Dictionary, told: Dictionary) -> String:
	for tip: String in ORDER:
		if not told.get(tip, false) and _applies(tip, battle, known):
			return tip
	return ""


static func _applies(tip: String, battle: LillomonBattle, known: Dictionary) -> bool:
	var mine := battle.mine
	match tip:
		"tip_breath":
			return true
		"tip_rest":
			for t: String in mine.techniques():
				if not LillomonBattle.can_use(mine, t):
					return true
			return false
		"tip_arrow":
			if not known.has(battle.foe.species):
				return false
			for t: String in mine.techniques():
				if LillomonTechniques.hits(t) and LillomonElements.reads(LillomonElements.against(LillomonTechniques.element(t), battle.foe.elements())) != 0:
					return true
			return false
		"tip_rank":
			return mine.rank() > 0
		"tip_hour":
			return battle.in_hour != "" and mine.temperament == battle.in_hour
		"tip_called":
			return battle.calls and battle.called != ""
		"tip_reaction":
			for t: String in mine.techniques():
				if LillomonTechniques.hits(t) and LillomonTechniques.reacts(LillomonTechniques.element(t), battle.foe.state):
					return true
			return false
	return false
