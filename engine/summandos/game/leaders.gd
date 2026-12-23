## Who runs at the head of the squad: the crossbowman from the first day, and three more earned with
## stars from any rank. Only the leader's looks change, never the run. What is earned is worked out
## from the stars kept, so a player who already has them has the leaders too.
class_name SummandosLeaders
extends RefCounted

const FIRST := "crossbow"
## By name, in the order they are earned: the stars asked for, the model, its clip while the squad
## shoots, and the spare kit it leaves out.
const ALL := {
	"crossbow": {"stars": 0, "model": "Rogue_Hooded.glb", "shoot": "2H_Ranged_Shooting",
		"spares": ["Knife_Offhand", "1H_Crossbow", "Knife", "Throwable"]},
	"barbarian": {"stars": 30, "model": "Barbarian.glb", "shoot": "1H_Melee_Attack_Chop",
		"spares": ["1H_Axe_Offhand", "2H_Axe", "Mug"]},
	"knight": {"stars": 90, "model": "Knight.glb", "shoot": "1H_Melee_Attack_Slice_Diagonal",
		"spares": ["1H_Sword_Offhand", "Rectangle_Shield", "Round_Shield", "Spike_Shield", "2H_Sword"]},
	"mage": {"stars": 180, "model": "Mage.glb", "shoot": "Spellcast_Shoot",
		"spares": ["Spellbook", "Spellbook_open", "1H_Wand"]},
}


static func earned(name: String, stars: int) -> bool:
	return ALL.has(name) and stars >= int(ALL[name].stars)


## The leader to draw: the one picked while it is earned, else the first.
static func worn(path := LilloSettings.PATH) -> String:
	var picked := str(LilloSettings.read("leader", FIRST, path))
	return picked if earned(picked, SummandosProgress.total_stars(path)) else FIRST


## The leaders that going from `before` to `after` stars has just earned.
static func just_earned(before: int, after: int) -> Array:
	return ALL.keys().filter(func(name: String) -> bool: return not earned(name, before) and earned(name, after))
