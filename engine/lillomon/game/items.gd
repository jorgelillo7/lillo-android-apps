## What the player carries: treats that win over a beaten wild creature, food and water for their
## own. Food gives back health up to a fixed amount, a wedge of tortilla more than a bocata, and
## the wedge clears what ails: in a long fight between strong creatures the bag helps and does not
## decide. A bocata never gives a small creature more than half its health. A dummy (chupete) wins
## a wild creature over at once, without a fight, but it comes along at level 1, drooling: one for
## the collection, not for the team.
## A cup of hot chocolate does nothing for anybody but the one creature it makes grow.
class_name LillomonItems
extends RefCounted

const PIPAS := "pipas"
const PALOMITAS := "palomitas"
const BOCATA := "bocata"
const CANTIMPLORA := "cantimplora"
const TORTILLA := "tortilla"
const CHUPETE := "chupete"
const CHOCOLATE := "chocolate"
const ORDER := [PIPAS, PALOMITAS, CHUPETE, BOCATA, TORTILLA, CANTIMPLORA, CHOCOLATE]
## treat -> how much better than plain odds it wins a creature over.
const TREATS := {PIPAS: 1.0, PALOMITAS: 1.35}
## What a shop asks for each, in coins.
const PRICES := {PIPAS: 12, PALOMITAS: 30, CHUPETE: 150, BOCATA: 20, TORTILLA: 45, CANTIMPLORA: 25, CHOCOLATE: 60}
## The level a creature won over with a dummy comes at.
const CHUPETE_LEVEL := 1
## The most health each food gives back.
const HEALS := {BOCATA: 30, TORTILLA: 75}
## The share of full health a bocata gives a creature too small for all of HEALS.
const BOCATA_SHARE := 0.5


## The health `item` would give `who` now: 0 for anything that is not food.
static func heals(item: String, who: LillomonMonster) -> int:
	var most := int(HEALS.get(item, 0))
	if item == BOCATA:
		most = mini(most, int(ceil(who.max_hp() * BOCATA_SHARE)))
	return mini(most, who.max_hp() - who.hp)
## What Aunt Tere hands over after the first fight.
const FIRST_BAG := {PIPAS: 5, BOCATA: 3, CANTIMPLORA: 2}
## Names an item had in older saved games.
const FORMER := {"cesta": PIPAS}


## True for what is never used in the middle of a fight.
static func for_the_road(item: String) -> bool:
	return item == CHOCOLATE


static func is_treat(item: String) -> bool:
	return TREATS.has(item)


## True for what is only given to a wild creature in a fight: the treats and the dummy.
static func for_wild(item: String) -> bool:
	return is_treat(item) or item == CHUPETE


## Uses `item` on `who`. Returns false, and uses nothing, when it would do nothing.
static func use(item: String, who: LillomonMonster) -> bool:
	if item == BOCATA and not who.fainted() and who.hp < who.max_hp():
		who.hp += heals(BOCATA, who)
		return true
	if item == TORTILLA and not who.fainted() and (who.hp < who.max_hp() or who.state != ""):
		who.hp += heals(TORTILLA, who)
		who.state = ""
		who.state_turns = 0
		return true
	if item == CANTIMPLORA and not who.fainted() and who.aliento < who.max_aliento():
		who.aliento = who.max_aliento()
		return true
	if item == CHOCOLATE and LillomonBestiary.way(who.species) == "cup":
		return who.grow()
	return false
