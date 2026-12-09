## One creature: its species, level, health, aliento and experience.
class_name LillomonMonster
extends RefCounted

const MAX_LEVEL := 50
const STAGES := 2
## What a stage adds to a stat, or takes from it.
const STAGE := 0.4

var species := ""
var level := 1
var hp := 0
var aliento := 0
var xp := 0
var temperament := "madrugador"
## What ails it ("" for nothing) and for how many more turns.
var state := ""
var state_turns := 0
## stat -> stages up or down, from -STAGES to STAGES; they last one fight.
var stages := {}
## Turns left in which it cannot be stunned.
var stun_rest := 0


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


## The highest technique rank it has unlocked.
func rank() -> int:
	return LillomonTechniques.rank(level)


## The techniques it uses: the last LillomonTechniques.KNOWN it learnt.
func techniques() -> Array:
	var known: Array = []
	for t in data().techniques:
		if level >= t[1]:
			known.append(t[0])
	return known.slice(maxi(0, known.size() - LillomonTechniques.KNOWN))


func max_hp() -> int:
	return 12 + int(data().hp * level / 12.0) + level


func max_aliento() -> int:
	return 10 + level


func stat(which: String) -> int:
	return 5 + int(data()[which] * level / 25.0)


## `which` stat as it stands in a fight: its stages, and its state for speed.
func fighting(which: String) -> float:
	var value := float(stat(which))
	var stage: int = stages.get(which, 0)
	value *= 1.0 + STAGE * stage if stage >= 0 else 1.0 / (1.0 + STAGE * -stage)
	if which == "speed" and state != "":
		value *= LillomonTechniques.STATES[state].slow
	return value


## Moves `which` stat `by` stages. Returns false when it was already as far as it goes.
func shift(which: String, by: int) -> bool:
	var now: int = stages.get(which, 0)
	var next := clampi(now + by, -STAGES, STAGES)
	stages[which] = next
	return next != now


## Ends what only lasts a fight.
func settle() -> void:
	stages.clear()
	state = ""
	state_turns = 0
	stun_rest = 0


func fainted() -> bool:
	return hp <= 0


func restore() -> void:
	hp = max_hp()
	aliento = max_aliento()
	settle()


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
		var next := LillomonDex.next_of(species, temperament)
		if next != "" and level >= d.at:
			var share := float(hp) / max_hp()
			species = next
			hp = maxi(1, int(round(max_hp() * share)))
			out.evolved_to = species
	return out


func to_dict() -> Dictionary:
	return {"species": species, "level": level, "hp": hp, "aliento": aliento, "xp": xp, "temperament": temperament}


static func from_dict(d: Dictionary) -> LillomonMonster:
	var m := LillomonMonster.new(str(d.get("species", "ciguin")), int(d.get("level", 1)))
	m.hp = clampi(int(d.get("hp", m.max_hp())), 0, m.max_hp())
	m.aliento = clampi(int(d.get("aliento", m.max_aliento())), 0, m.max_aliento())
	m.xp = int(d.get("xp", 0))
	var temper := str(d.get("temperament", ""))
	temper = LillomonElements.OLD_TEMPERAMENTS.get(temper, temper)
	m.temperament = temper if LillomonElements.TEMPERAMENTS.has(temper) else "madrugador"
	return m
