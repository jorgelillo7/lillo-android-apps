## What the player carries: treats that win over a beaten wild creature, food and water for their
## own. A bocata gives half the health back; a wedge of tortilla all of it, and clears what ails.
class_name LillomonItems
extends RefCounted

const PIPAS := "pipas"
const PALOMITAS := "palomitas"
const BOCATA := "bocata"
const CANTIMPLORA := "cantimplora"
const TORTILLA := "tortilla"
const ORDER := [PIPAS, PALOMITAS, BOCATA, TORTILLA, CANTIMPLORA]
## treat -> how much better than plain odds it wins a creature over.
const TREATS := {PIPAS: 1.0, PALOMITAS: 1.35}
## What a shop asks for each, in coins.
const PRICES := {PIPAS: 12, PALOMITAS: 30, BOCATA: 20, TORTILLA: 45, CANTIMPLORA: 25}
## item -> the item whose picture it borrows while it has none of its own in assets/objects.
const STAND_INS := {TORTILLA: BOCATA}
## The share of full health a bocata gives back.
const BOCATA_SHARE := 0.5
## What Aunt Charo hands over after the first fight.
const FIRST_BAG := {PIPAS: 5, BOCATA: 3, CANTIMPLORA: 2}
## Names an item had in older saved games.
const FORMER := {"cesta": PIPAS}


static func is_treat(item: String) -> bool:
	return TREATS.has(item)


## Uses `item` on `who`. Returns false, and uses nothing, when it would do nothing.
static func use(item: String, who: LillomonMonster) -> bool:
	if item == BOCATA and not who.fainted() and who.hp < who.max_hp():
		who.hp = mini(who.max_hp(), who.hp + int(ceil(who.max_hp() * BOCATA_SHARE)))
		return true
	if item == TORTILLA and not who.fainted() and (who.hp < who.max_hp() or who.state != ""):
		who.hp = who.max_hp()
		who.state = ""
		who.state_turns = 0
		return true
	if item == CANTIMPLORA and not who.fainted() and who.aliento < who.max_aliento():
		who.aliento = who.max_aliento()
		return true
	return false
