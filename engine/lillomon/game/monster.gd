## One creature: its species, level, health, aliento and experience.
class_name LillomonMonster
extends RefCounted

const MAX_LEVEL := 60
## The level at which a creature's don wakes and does more.
const DON_WAKES := 40
## From this level on every level asks for the same number of fights, not for more each time.
const XP_KNEE := 32
## What each stage adds to a stat, the first the most: a raise that is worth its turn, and repeats
## that still do something without one creature sweeping a whole team. Lowering divides by the same.
const STAGE_STEPS := [0.4, 0.4, 0.3, 0.3, 0.2, 0.2]
## The furthest a stat goes, up or down.
const STAGES := 6

var species := ""
## The share of the usual coins and experience it is worth when beaten: an optional trainer's `pays`.
var pays := 1.0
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
## The techniques its trainer picked, at most LillomonTechniques.KNOWN; empty for the last it learnt.
var chosen: Array = []
## The techniques it used, in the order shown, before it last grew or was told which to use: empty
## for one that has done neither.
var places: Array = []
## The technique a master taught it (LillomonDojos), "" for none.
var taught := ""
## Whether it rode in the last bout of the lists, and so sits the next one out.
var rode := false
## In this fight: whether it has rested, whether it has used a technique, and whether its last
## turn was a rest, which its next hit pays back.
var rested := false
var opened := false
var primed := false
## In this fight: how many times it has rested and how many techniques it has used.
var rests := 0
var opens := 0


func _init(of_species := "ciguin", at_level := 1) -> void:
	species = of_species
	level = at_level
	restore()


func data() -> Dictionary:
	return LillomonBestiary.species(species)


func name() -> String:
	return data().name


func element() -> String:
	return data().element


## Its elements: one, or two.
func elements() -> Array:
	var d := data()
	return [d.element, d.second] if d.has("second") else [d.element]


## True once its don has woken: every don does more from DON_WAKES on.
func awake() -> bool:
	return level >= DON_WAKES


## Its don ("" for none): what it does differently, by its line. A ruffled creature's does nothing.
func don() -> String:
	return "" if state == "despeinado" else str(data().get("don", ""))


## The highest technique rank it has unlocked.
func rank() -> int:
	return LillomonTechniques.rank(level)


## Every technique it has learnt by its level, in the order learnt, then the one a master taught it;
## its form's signature, which it has for being that form whatever its level, comes last.
func learnt() -> Array:
	var known: Array = []
	for t in LillomonBestiary.learns(species):
		if level >= t[1] and not known.has(t[0]):
			known.append(t[0])
	if taught != "" and not known.has(taught):
		known.append(taught)
	var own := LillomonTechniques.signature(species)
	if own != "":
		known.append(own)
	return known


## The techniques it uses: those chosen for it that it still knows, else its usual ones. Each one
## it used before it last grew stays where it was, and a new one takes the place left free.
func techniques() -> Array:
	var known := learnt()
	var picked: Array = chosen.filter(func(t: String) -> bool: return known.has(t))
	var hits := picked.any(func(t: String) -> bool: return LillomonTechniques.hits(t))
	return in_place(picked.slice(0, LillomonTechniques.KNOWN) if hits else usual(), places)


## `used` with each technique that is in `before` at the place it had there, when that place still
## exists, and the others in the places left, in their order.
static func in_place(used: Array, before: Array) -> Array:
	var out: Array = []
	out.resize(used.size())
	var rest: Array = []
	for t: String in used:
		var at := before.find(t)
		if at >= 0 and at < out.size() and out[at] == null:
			out[at] = t
		else:
			rest.append(t)
	for i in out.size():
		if out[i] == null:
			out[i] = rest.pop_front()
	return out


## What it uses when nobody has picked: the hardest hit it knows, its newest hit of its own element
## when that one is not, its newest other hit, then the newest of the rest, in the order learnt.
## A support technique is never one of the two hits. One a master taught it always has the last place.
func usual() -> Array:
	var known := learnt()
	if known.size() <= LillomonTechniques.KNOWN:
		return known
	var room := _room()
	var newest: Array = known.filter(func(t: String) -> bool: return t != taught)
	newest.reverse()
	var own: Array = newest.filter(func(t: String) -> bool:
		return _main_hit(t) and elements().has(LillomonTechniques.element(t)))
	var hardest := _hardest(newest)
	var kept: Array = [hardest] if hardest != "" else []
	if not own.is_empty() and not own.has(hardest):
		kept.append(own[0])
	for t: String in newest:
		if kept.size() < 2 and _main_hit(t) and not kept.has(t):
			kept.append(t)
	for support: bool in [false, true]:
		for t: String in newest:
			if kept.size() < room and not kept.has(t) and LillomonTechniques.is_support(t) == support:
				kept.append(t)
	if taught != "":
		kept.append(taught)
	return known.filter(func(t: String) -> bool: return kept.has(t))


## How many places are left for the techniques it learnt by itself.
func _room() -> int:
	return LillomonTechniques.KNOWN - (1 if taught != "" else 0)


## The hit of `newest` (newest first) that does most at its rank, by power and accuracy and more for
## its own element: the newest among equals, and never one that hurts whoever uses it. "" when it has none.
func _hardest(newest: Array) -> String:
	var best := ""
	var most := 0.0
	for t: String in newest:
		if not _main_hit(t) or LillomonTechniques.FAMILIES[t].has("recoil"):
			continue
		var does := LillomonTechniques.power(t, rank()) * LillomonTechniques.accuracy(t) * (LillomonElements.SAME if elements().has(LillomonTechniques.element(t)) else 1.0)
		if does > most:
			most = does
			best = t
	return best


static func _main_hit(t: String) -> bool:
	return LillomonTechniques.hits(t) and not LillomonTechniques.is_support(t)


## Picks its strongest techniques: the hardest hit of each of its elements, a second hit when it
## has one element, and the newest it knows that is not a hit. One a master taught it takes a place.
func train() -> void:
	var known := learnt()
	var own_ones: Array = known.filter(func(t: String) -> bool: return t != taught)
	var hits: Array = own_ones.filter(_main_hit)
	hits.reverse()
	hits.sort_custom(func(a: String, b: String) -> bool: return LillomonTechniques.power(a, rank()) > LillomonTechniques.power(b, rank()))
	var picked: Array = []
	for own: String in elements():
		for t: String in hits:
			if LillomonTechniques.element(t) == own and not picked.has(t):
				picked.append(t)
				break
	for t: String in hits:
		if picked.size() < 2 and not picked.has(t):
			picked.append(t)
	var rest: Array = own_ones.filter(func(t: String) -> bool: return not LillomonTechniques.hits(t))
	rest.reverse()
	for t: String in rest + hits + own_ones.filter(LillomonTechniques.is_support):
		if picked.size() < _room() and not picked.has(t):
			picked.append(t)
	if taught != "":
		picked.append(taught)
	choose(known.filter(func(t: String) -> bool: return picked.has(t)))


## Picks the techniques it uses. Returns false, and changes nothing, unless `picked` is one to
## LillomonTechniques.KNOWN techniques it has learnt, one of them a hit.
func choose(picked: Array) -> bool:
	var known := learnt()
	if picked.is_empty() or picked.size() > LillomonTechniques.KNOWN \
			or not picked.all(func(t: String) -> bool: return known.has(t)) \
			or not picked.any(func(t: String) -> bool: return LillomonTechniques.hits(t)):
		return false
	chosen = picked.duplicate()
	places = chosen.duplicate()
	return true


## A master teaches it `t`, in the place `at` of those it uses or the one LillomonDojos.place_for gives
## instead; the one taught before is forgotten. False, and nothing changes, when it cannot learn `t` or
## has it already.
func teach(t: String, at: int) -> bool:
	if t == taught or not LillomonDojos.can_learn(self, t):
		return false
	var used := techniques()
	var place := LillomonDojos.place_for(self, at)
	if place < used.size():
		used[place] = t
	else:
		used.append(t)
	taught = t
	return choose(used)


## Keeps a choice of `picked` in which one is the own technique of the form it grows into: the others are
## used now, if one of them hits, and that one after them once it has grown. Changes nothing for any other choice.
func _keep_for_later(picked: Array) -> void:
	var known := learnt()
	var now: Array = picked.filter(func(t: String) -> bool: return known.has(t))
	var next := LillomonBestiary.next_of(species, temperament)
	var later: Array = picked.filter(func(t: String) -> bool: return not known.has(t))
	if next != "" and later == [LillomonTechniques.signature(next)] and picked.size() <= LillomonTechniques.KNOWN:
		chosen = now + later
		places = chosen.duplicate()


func max_hp() -> int:
	return 12 + int(data().hp * level / 12.0) + level


func max_aliento() -> int:
	return 10 + level


func stat(which: String) -> int:
	return 5 + int(data()[which] * level / 25.0)


## Its figures: its most health and breath, and its three stats.
func figures() -> Dictionary:
	return {"hp": max_hp(), "breath": max_aliento(), "attack": stat("attack"), "defence": stat("defence"), "speed": stat("speed")}


## The figures any creature of `of_species` has at `at_level`.
static func figures_of(of_species: String, at_level: int) -> Dictionary:
	return LillomonMonster.new(of_species, at_level).figures()


## `which` stat as it stands in a fight: its stages, and its state for speed.
func fighting(which: String) -> float:
	var value := float(stat(which)) * stage_factor(stages.get(which, 0))
	if which == "speed" and state != "":
		value *= LillomonTechniques.STATES[state].slow
	return value


## What a stat `stage` stages up (or down, below 0) is multiplied by.
static func stage_factor(stage: int) -> float:
	var factor := 1.0
	for i in mini(absi(stage), STAGES):
		factor += STAGE_STEPS[i]
	return factor if stage >= 0 else 1.0 / factor


## Moves `which` stat `by` stages. Returns the stages it moved: 0 when it was already as far as it goes.
func shift(which: String, by: int) -> int:
	var now: int = stages.get(which, 0)
	var next := clampi(now + by, -STAGES, STAGES)
	stages[which] = next
	return next - now


## Ends what only lasts a fight.
func settle() -> void:
	stages.clear()
	state = ""
	state_turns = 0
	stun_rest = 0
	rested = false
	opened = false
	primed = false
	rests = 0
	opens = 0


func fainted() -> bool:
	return hp <= 0


func restore() -> void:
	hp = max_hp()
	aliento = max_aliento()
	settle()


## Experience needed to leave the current level.
func xp_to_next() -> int:
	return xp_to_leave(level)


## Experience needed to leave level `at`.
static func xp_to_leave(at: int) -> int:
	return 10 + 2 * at * mini(at, XP_KNEE)


## Adds experience. Returns {levels, evolved_to ("" if not)}; health grows with each level. At
## MAX_LEVEL none is kept, and one that stands there in a form its line has since grown past grows now.
func gain(amount: int) -> Dictionary:
	var out := {"levels": 0, "evolved_to": ""}
	var down := fainted()
	var used := techniques()
	xp += amount
	while level < MAX_LEVEL and xp >= xp_to_next():
		xp -= xp_to_next()
		var before := max_hp()
		level += 1
		hp += max_hp() - before
		out.levels += 1
		if LillomonBestiary.way(species) == "" and level >= int(data().at) and grow():
			out.evolved_to = species
	if level >= MAX_LEVEL:
		xp = 0
		if out.evolved_to == "" and owes_a_form() and grow():
			out.evolved_to = species
	if down:
		hp = 0
	if out.levels > 0:
		places = used
	return out


## True when it grows by level and already stands at the level its next form comes at.
func owes_a_form() -> bool:
	return LillomonBestiary.way(species) == "" and LillomonBestiary.next_of(species, temperament) != "" and level >= int(data().at)


## Turns it into its next form, keeping the share of health it had. False when it has none.
func grow() -> bool:
	var next := LillomonBestiary.next_of(species, temperament)
	if next == "":
		return false
	var share := float(hp) / max_hp()
	places = techniques()
	species = next
	hp = 0 if share <= 0.0 else maxi(1, int(round(max_hp() * share)))
	return true


func to_dict() -> Dictionary:
	var d := {"species": species, "level": level, "hp": hp, "aliento": aliento, "xp": xp, "temperament": temperament,
		"chosen": chosen, "places": places, "rode": rode}
	if taught != "":
		d["taught"] = taught
	return d


static func from_dict(d: Dictionary) -> LillomonMonster:
	var m := LillomonMonster.new(str(d.get("species", "ciguin")), int(d.get("level", 1)))
	m.hp = clampi(int(d.get("hp", m.max_hp())), 0, m.max_hp())
	m.aliento = clampi(int(d.get("aliento", m.max_aliento())), 0, m.max_aliento())
	m.xp = 0 if m.level >= MAX_LEVEL else int(d.get("xp", 0))
	var temper := str(d.get("temperament", ""))
	temper = LillomonElements.OLD_TEMPERAMENTS.get(temper, temper)
	m.temperament = temper if LillomonElements.TEMPERAMENTS.has(temper) else "madrugador"
	var lesson: Variant = d.get("taught", "")
	if lesson is String and LillomonDojos.can_learn(m, lesson):
		m.taught = lesson
	var picked: Variant = d.get("chosen", [])
	if picked is Array:
		var named: Array = picked.map(func(t: Variant) -> String: return str(t))
		if not m.choose(named):
			m._keep_for_later(named)
	var placed: Variant = d.get("places", [])
	if placed is Array:
		m.places = placed.map(func(t: Variant) -> String: return str(t))
	m.rode = bool(d.get("rode", false))
	return m
