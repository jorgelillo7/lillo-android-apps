## What the player carries: treats that win over a beaten wild creature, food and water for their own.
class_name LillomonItems
extends RefCounted

const PIPAS := "pipas"
const PALOMITAS := "palomitas"
const BOCATA := "bocata"
const CANTIMPLORA := "cantimplora"
const ORDER := [PIPAS, PALOMITAS, BOCATA, CANTIMPLORA]
## treat -> how much better than plain odds it wins a creature over.
const TREATS := {PIPAS: 1.0, PALOMITAS: 1.35}
## What a shop asks for each, in coins.
const PRICES := {PIPAS: 12, PALOMITAS: 30, BOCATA: 20, CANTIMPLORA: 25}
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
	if item == CANTIMPLORA and not who.fainted() and who.aliento < who.max_aliento():
		who.aliento = who.max_aliento()
		return true
	return false
