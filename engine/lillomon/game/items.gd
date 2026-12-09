## What the player carries: baskets to catch wild creatures, food and water for their own.
class_name LillomonItems
extends RefCounted

const CESTA := "cesta"
const BOCATA := "bocata"
const CANTIMPLORA := "cantimplora"
const ORDER := [CESTA, BOCATA, CANTIMPLORA]
## The share of full health a bocata gives back.
const BOCATA_SHARE := 0.5
## What Aunt Charo hands over after the first fight.
const FIRST_BAG := {CESTA: 5, BOCATA: 3, CANTIMPLORA: 2}


## Uses `item` on `who`. Returns false, and uses nothing, when it would do nothing.
static func use(item: String, who: LillomonMonster) -> bool:
	if item == BOCATA and not who.fainted() and who.hp < who.max_hp():
		who.hp = mini(who.max_hp(), who.hp + int(ceil(who.max_hp() * BOCATA_SHARE)))
		return true
	if item == CANTIMPLORA and not who.fainted() and who.aliento < who.max_aliento():
		who.aliento = who.max_aliento()
		return true
	return false
