## One creature: its species, level, health, aliento and experience.
class_name LillomonMonster
extends RefCounted

const MAX_LEVEL := 50

var species := ""
var level := 1
var hp := 0
var aliento := 0
var xp := 0


func _init(of_species := "ciguin", at_level := 1) -> void:
	species = of_species
	level = at_level
	restore()


func data() -> Dictionary:
	return LillomonDex.species(species)


func name() -> String:
	return data().name


func element() -> String:
	return data().element


func techniques() -> Array:
	return data().techniques


func max_hp() -> int:
	return 12 + int(data().hp * level / 12.0) + level


func max_aliento() -> int:
	return 10 + level


func stat(which: String) -> int:
	return 5 + int(data()[which] * level / 25.0)


func fainted() -> bool:
	return hp <= 0


func restore() -> void:
	hp = max_hp()
	aliento = max_aliento()


## Experience needed to leave the current level.
func xp_to_next() -> int:
	return 10 + level * level * 2


## Adds experience. Returns {levels, evolved_to ("" if not)}; health grows with each level.
func gain(amount: int) -> Dictionary:
	var out := {"levels": 0, "evolved_to": ""}
	xp += amount
	while level < MAX_LEVEL and xp >= xp_to_next():
		xp -= xp_to_next()
		var before := max_hp()
		level += 1
		hp += max_hp() - before
		out.levels += 1
		var d := data()
		if d.evolves != "" and level >= d.at:
			var share := float(hp) / max_hp()
			species = d.evolves
			hp = maxi(1, int(round(max_hp() * share)))
			out.evolved_to = species
	return out


func to_dict() -> Dictionary:
	return {"species": species, "level": level, "hp": hp, "aliento": aliento, "xp": xp}


static func from_dict(d: Dictionary) -> LillomonMonster:
	var m := LillomonMonster.new(str(d.get("species", "ciguin")), int(d.get("level", 1)))
	m.hp = clampi(int(d.get("hp", m.max_hp())), 0, m.max_hp())
	m.aliento = clampi(int(d.get("aliento", m.max_aliento())), 0, m.max_aliento())
	m.xp = int(d.get("xp", 0))
	return m
