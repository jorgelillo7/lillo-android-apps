## A fight in turns between the player's party and one or more foes, one creature a side at a
## time. Each turn the player uses a technique, rests, changes creature or uses an item; the foe
## uses a technique or rests, and a leader may change creature or use an item. A change or an item
## goes before anything; a creature that rests goes next and takes less from that turn's hits; then
## a technique that goes first; then the faster one. A creature that comes in takes that turn's hit
## as one resting does, and the hit after a rest lands harder. A beaten wild creature waits for a treat.
class_name LillomonBattle
extends RefCounted

## What each difficulty sets: `foe_best` the share of turns the foe plays its hardest-hitting
## technique, `foe_hits` what a foe's hit is multiplied by, `leader` the levels added to a leader's team, `bocatas` how many a
## leader carries with a stamp held (one fewer for the first leader met and for any other trainer
## who plays with their head), `tactics` how often such a foe raises its own figures or lowers the
## player's when it pays, `switches` how many times it changes creature, `all_smart` whether every
## trainer plays so and not only leaders, `counter` whether a trainer leads with the creature best
## matched against the player's, `calls` whether a leader calls its moves a turn ahead.
const DIFFICULTY := {
	"easy": {"foe_best": 0.6, "foe_hits": 0.85, "leader": -1, "bocatas": 0,
		"tactics": 0.0, "switches": 1, "all_smart": false, "counter": false, "calls": true},
	"normal": {"foe_best": 0.65, "foe_hits": 1.0, "leader": 0, "bocatas": 1,
		"tactics": 0.25, "switches": 1, "all_smart": false, "counter": false, "calls": true},
	"hard": {"foe_best": 0.9, "foe_hits": 1.0, "leader": 0, "bocatas": 2,
		"tactics": 0.8, "switches": 2, "all_smart": true, "counter": true, "calls": false},
}
const NORMAL := "normal"
## What a creature earns, as a share of the reward, when it watched the fight or fell in it.
const WATCHED := 0.5
## What a level of difference with the beaten foe adds to the reward or takes from it, and how far.
const GAP := 0.08
const GAP_LEAST := 0.6
const GAP_MOST := 1.4
## What the faster creature adds to its chance of a critical hit, per whole of its speed over the
## target's, and the most it adds.
const CRIT_BY_SPEED := 0.25
const CRIT_MOST := 0.25
## The health share under which a leader feeds its strongest creature, and the one above which a
## foe still spends a turn on its figures.
const FOE_HUNGRY := 0.35
const FOE_FRESH := 0.5
const FOE_SWITCH := "foe_switch"
const FOE_ITEM := "foe_item"
## Levels the rival's first creature stands below the player's.
const RIVAL_HANDICAP := 2
const CRIT_ONE_IN := 12
const CRIT := 1.5
## The share of a hit a resting creature takes with the don for it.
const CAPARAZON_COVER := 0.3
## What each don does once it has woken (LillomonMonster.awake), beside what it does before:
## the share of a hit a shell lets through while resting, how many rests fill the bar, how many
## techniques are free, how many turns a state is cut by, how many times the temperament's edge
## counts and the breath bellows bring back each turn. A steadfast creature awake cannot have its
## speed lowered either.
const CAPARAZON_COVER_AWAKE := 0.2
const SIESTA_RESTS := [1, 2]
const ARRANQUE_FREE := [1, 2]
const SACUDIDA_TURNS := [1, 2]
const CARACTER_TIMES := [2.0, 3.0]
const FUELLE_BREATH := [1, 2]
## The breath a creature gets back each turn beside the rest when the fight is in its hour.
const HOUR_BREATH := 1
## The gift of each temperament, beside its line's don: an early bird acts first on a fight's first
## turn; a napper's first rest of a fight gives back NAP_HEALS of its health; a night owl left alone
## of a team of two or more hits LAST_AWAKE times as hard.
const NAP_HEALS := 0.15
const LAST_AWAKE := 1.15
## How hard a hit lands for its level: flat enough that a fight lasts about four turns at any level.
const DAMAGE_BASE := 0.12
const DAMAGE_PER_LEVEL := 0.008
const SWITCH := "switch:"
const ITEM := "item:"
## The choice that lets a beaten wild creature go.
const LEAVE := "leave"
## How much a beaten creature is drawn to a treat, over its species' own figure, and how much
## more when none of the player's creatures fell in the fight.
const BEATEN_PULL := 1.4
const CLEAN_WIN := 1.25
## What each treat a kind has eaten and left adds to the next offer to that kind.
const FED_PULL := 0.15
## The surest an offer ever is.
const MOST_SURE := 0.95
## The most coins the player's hits put aside in one fight.
const COINS_A_FIGHT := 18
## The share of a win's experience that a capture gives.
const CAUGHT_SHARE := 0.5
## The most levels a creature rises in one fight, whatever the foes were worth.
const LEVELS_A_FIGHT := 3

var party: Array = []
var foes: Array = []
var mine: LillomonMonster
var foe: LillomonMonster
## item -> how many; the player's own bag, spent as items are used.
var bag := {}
var rng := RandomNumberGenerator.new()
## True for a wild creature: the player may run or throw a basket.
var wild := false
## The wild creature, once a basket holds it.
var caught: LillomonMonster
## True for the map's rare creature, which a dummy does not win over.
var rare := false
## True once a dummy has won the wild creature over: it comes at level 1 and the fight teaches nothing.
var collected := false
## True when the player's creature is down and another must be sent in before the next turn.
var must_switch := false
## The wild creature that has been beaten and waits for a treat or to be let go.
var yielded: LillomonMonster
## False once one of the player's creatures has fallen in this fight.
var clean := true
## How many treats this wild creature's kind had eaten from the player and left, before this fight.
var fed := 0
## True once the wild creature has eaten a treat and gone.
var refused := false
## What the dart would add to an offer while the player has it unused today; what it adds to the
## next offer once they have thrown it; and whether an offer has gone with it.
var dart := 0.0
var lucky := 0.0
var lucky_spent := false
## Coins the player's hits have put aside: theirs if the fight is won.
var coins := 0
## The party's creatures that have been out in this fight: they earn the whole reward.
var fought: Array = []
## The fight's difficulty: one of DIFFICULTY's.
var rules: Dictionary = DIFFICULTY[NORMAL]
## The temperament whose part of the day the fight is in ("" for none): a creature of that
## temperament gets HOUR_BREATH more breath a turn, whoever's it is.
var in_hour := ""
## A foe that plays with its head: it changes creature when badly matched, carries bocatas and
## works on the figures.
var smart := false
var foe_bocatas := 0
## True in a leader's fight on a difficulty where leaders call: what its creature does is settled a turn ahead and shown, `called`
## (a technique, LillomonTechniques.REST, FOE_SWITCH or FOE_ITEM; "" before the fight is set up).
var calls := false
var called := ""
var _foe_switches := 0
## The creature the foe set out to send in when it planned this turn's change.
var _foe_next: LillomonMonster
## The creatures a support technique has been used on in this fight: nobody marks one twice.
var marked: Array = []
## Foes whose reward has been given already, as each fell.
var paid: Array = []
## creature of the party -> the level it came to the fight with.
var _came_at := {}
## False for a fight that gives no experience, whoever wins it.
var teaches := true
## The most turns the fight may last (0: as many as it takes), and those played: a turn is one in
## which both sides act, so sending in a creature for one that fell is not one. A fight still on
## when they run out is lost.
var turn_limit := 0
## True while the player keeps the mask: the first hit to land of the creature that opens the fight
## takes MASK_SHARE of the foe's whole breath, and never under MASK_DRAIN. That hit spends it, whatever
## it found: a foe it knocks out loses nothing, and one with no breath gets a "drain" of 0.
var mask := false
const MASK_DRAIN := 4
const MASK_SHARE := 0.25
var _opener: LillomonMonster
var _mask_spent := false
var turns := 0
var _resting := {"mine": false, "foe": false}


## True while the foe's creature fights on a rush: its speed and its attack start raised by the
## stages of RUSH and no turn wears them off. A technique that lowers them can: with neither left
## raised the rush is over. On a rush it carries no food. RUSH_AT_TOP is what
## its attack is raised by once it hits at its highest strength.
var rush := false
const RUSH := {"attack": 1, "speed": 2}
const RUSH_AT_TOP := 2


## stat -> the stages a rush raises it by in `m`.
static func rush_of(m: LillomonMonster) -> Dictionary:
	return {"attack": RUSH_AT_TOP if m.rank() >= 2 else int(RUSH.attack), "speed": int(RUSH.speed)}


## The foe's creature opens the fight on a rush.
func start_rush() -> void:
	rush = true
	foe_bocatas = 0
	var raised := rush_of(foe)
	for stat: String in raised:
		foe.stages[stat] = int(raised[stat])


## The breath the mask takes from `target` when it still has it.
static func mask_takes(target: LillomonMonster) -> int:
	return maxi(MASK_DRAIN, int(target.max_aliento() * MASK_SHARE))


## The temperament whose gift `m` has now: its own, and none while it is ruffled.
static func gift(m: LillomonMonster) -> String:
	return "" if m.state == "despeinado" else m.temperament


## True while `m` is a night owl left alone of a team of two or more.
func last_awake(m: LillomonMonster) -> bool:
	var side := party if party.has(m) else foes
	return gift(m) == "trasnochador" and not m.fainted() and side.size() >= 2 \
		and side.all(func(o: LillomonMonster) -> bool: return o == m or o.fainted())


## `player` and `enemy` are each one creature or a list of them.
func _init(player: Variant, enemy: Variant, is_wild := false, seed_value := 0, items := {}) -> void:
	party = player if player is Array else [player]
	foes = enemy if enemy is Array else [enemy]
	mine = _first_up(party)
	_opener = mine
	for m: LillomonMonster in party:
		_came_at[m] = m.level
	fought = [mine]
	foe = _first_up(foes)
	wild = is_wild
	bag = items
	if seed_value != 0:
		rng.seed = seed_value
	else:
		rng.randomize()


## Sets the fight's difficulty, and makes the foe a leader when `leader`, with `stamps` held by
## the player. On a difficulty where every trainer plays with their head, so does this one.
func set_up(difficulty: String, leader := false, stamps := 1) -> void:
	rules = DIFFICULTY.get(difficulty, DIFFICULTY[NORMAL])
	smart = leader or (bool(rules.all_smart) and not wild)
	var carried := int(rules.bocatas) - (0 if leader and stamps > 0 else 1)
	foe_bocatas = maxi(0, carried) if smart else 0
	if smart and bool(rules.counter):
		foe = _best_against(mine, null)
	calls = leader and bool(rules.get("calls", false))
	if calls:
		called = _foe_plan()


## How much the player's `threat` endangers `m`: the worst its elements do to it, as
## LillomonElements.reads gives it.
static func _danger(threat: LillomonMonster, m: LillomonMonster) -> int:
	var worst := -1
	for element: String in threat.elements():
		worst = maxi(worst, LillomonElements.reads(LillomonElements.against(element, m.elements())))
	return worst


## How well `m` is matched against `threat`: more for what its elements do, less for what they take.
static func matched(m: LillomonMonster, threat: LillomonMonster) -> int:
	return _danger(m, threat) * 2 - _danger(threat, m) * 3


## The foe's standing creature best matched against `threat`, leaving out `but`: the one least in
## danger from it, then the one that hits it hardest.
func _best_against(threat: LillomonMonster, but: LillomonMonster) -> LillomonMonster:
	var best: LillomonMonster = null
	var most := -99
	for m: LillomonMonster in foes:
		if m == but or m.fainted():
			continue
		var score := matched(m, threat)
		if score > most:
			most = score
			best = m
	return best


static func _first_up(side: Array) -> LillomonMonster:
	for m in side:
		if not m.fainted():
			return m
	return side[0]


static func _all_down(side: Array) -> bool:
	return side.all(func(m: LillomonMonster) -> bool: return m.fainted())


func over() -> bool:
	return caught != null or _all_down(party) or (_all_down(foes) and yielded == null) or out_of_time()


func won() -> bool:
	return caught != null or (_all_down(foes) and yielded == null and not _all_down(party))


## True when the turns of a fight with a limit are spent and a foe still stands.
func out_of_time() -> bool:
	return turn_limit > 0 and turns >= turn_limit and not _all_down(foes)


## True for a fight of a run with no rest: the party keeps its breath and its states when it ends.
var carries := false


## Ends what only lasts a fight, on both sides, and gives the party its breath back unless it `carries`.
func finish() -> void:
	for m in party + foes:
		var ails := [m.state, m.state_turns]
		m.settle()
		if carries and party.has(m) and not m.fainted():
			m.state = ails[0]
			m.state_turns = ails[1]
	for m in party:
		if not m.fainted() and not carries:
			m.aliento = m.max_aliento()


## The foe's creature starts with those figures raised: stat -> stages.
func raise_foe(by: Dictionary) -> void:
	for stat: String in by:
		foe.stages[stat] = int(by[stat])


## The highest rank of `technique` that `who` has unlocked and can pay for, no higher than
## `cap`; -1 when it can pay for none.
static func best_rank(who: LillomonMonster, technique: String, cap := 2) -> int:
	var top := mini(cap, who.rank()) if LillomonTechniques.hits(technique) else 0
	if who.state == "asustado" and who.rank() > 0:
		top = mini(top, who.rank() - 1)
	for r in range(top, -1, -1):
		if who.aliento >= cost(who, technique, r):
			return r
	return -1


## What `technique` at `at_rank` costs `who` now: nothing for the first of a fight with the don for it.
static func cost(who: LillomonMonster, technique: String, at_rank: int) -> int:
	if who.don() == "arranque" and not who.opened:
		return 0
	return LillomonTechniques.cost(technique, at_rank)


static func can_use(who: LillomonMonster, technique: String) -> bool:
	return technique == LillomonTechniques.REST or best_rank(who, technique) >= 0


## A choice of `technique` at `at_rank`, for `turn`.
static func at(technique: String, at_rank: int) -> String:
	return "%s:%d" % [technique, at_rank]


## Damage of `technique` from `attacker` on `target` at `roll` (0.85 to 1): at least 1, and 0 for
## a technique that does none. `at_rank` -1 is the highest the attacker has unlocked.
static func damage(attacker: LillomonMonster, target: LillomonMonster, technique: String, roll := 1.0, at_rank := -1) -> int:
	var power := LillomonTechniques.power(technique, at_rank if at_rank >= 0 else attacker.rank())
	if power == 0:
		return 0
	var family: Dictionary = LillomonTechniques.FAMILIES[technique]
	var kind := LillomonTechniques.element(technique)
	var defence := target.fighting("defence")
	if family.get("pierce", false) or target.state == "abollado":
		defence = minf(defence, float(target.stat("defence")))
	var raw := power * attacker.fighting("attack") / defence * (DAMAGE_BASE + attacker.level * DAMAGE_PER_LEVEL)
	if attacker.elements().has(kind):
		raw *= LillomonElements.SAME
	raw *= felt(attacker, kind, target)
	raw *= temper(attacker, target)
	if target.state != "":
		raw *= family.get("pounce", 1.0)
	if LillomonTechniques.reacts(kind, target.state):
		raw *= LillomonTechniques.REACTION
	return maxi(1, int(raw * roll))


## What an attack of `kind` from `attacker` does to `target` by element: a dazzled attacker's is
## never strong.
static func felt(attacker: LillomonMonster, kind: String, target: LillomonMonster) -> float:
	var effect := LillomonElements.against(kind, target.elements())
	return minf(effect, 1.0) if attacker.state == "deslumbrado" else effect


## What the attacker's temperament does against the target's; the edge counts double with the don for it.
static func temper(attacker: LillomonMonster, target: LillomonMonster) -> float:
	var edge := LillomonElements.temper(attacker.temperament, target.temperament)
	if edge > 1.0 and attacker.don() == "caracter":
		return 1.0 + (edge - 1.0) * float(CARACTER_TIMES[int(attacker.awake())])
	return edge


## The chance (0 to 1) that a hit from `attacker` on `target` is critical: more the faster it is.
static func crit_chance(attacker: LillomonMonster, target: LillomonMonster) -> float:
	var faster := attacker.fighting("speed") / maxf(1.0, target.fighting("speed")) - 1.0
	return 1.0 / CRIT_ONE_IN + clampf(faster * CRIT_BY_SPEED, 0.0, CRIT_MOST)


## The main hit `who` can pay for that hurts `target` most; a rest when it can pay for none.
static func best_choice(who: LillomonMonster, target: LillomonMonster) -> String:
	var best := LillomonTechniques.REST
	var most := 0
	for t in who.techniques():
		var r := best_rank(who, t)
		if r >= 0 and not LillomonTechniques.is_support(t):
			var d := damage(who, target, t, 1.0, r) * LillomonTechniques.accuracy(t)
			if d > most:
				most = d
				best = t
	return best


## What the foe does: its hardest hit most turns, any technique it can pay for on the others,
## so a fight is never the same twice.
func foe_choice() -> String:
	if smart and rng.randf() < float(rules.tactics):
		var move := _foe_tactic()
		if move != "":
			return move
	var best := best_choice(foe, mine)
	var can: Array = foe.techniques().filter(func(t: String) -> bool:
		return can_use(foe, t) and (not smart or LillomonTechniques.hits(t)) \
			and (not LillomonTechniques.is_support(t) or (marks(foe, t, mine) and not marked.has(mine))))
	if can.is_empty() or rng.randf() < float(rules.foe_best):
		return best
	return can[rng.randi() % can.size()]


## True when `technique` is a support technique `who` can pay for that would leave `target`,
## which has no state, in one.
static func marks(who: LillomonMonster, technique: String, target: LillomonMonster) -> bool:
	if not LillomonTechniques.is_support(technique) or not LillomonTechniques.FAMILIES[technique].has("state"):
		return false
	var state: String = LillomonTechniques.FAMILIES[technique].state
	if state == "aturdido" and (target.stun_rest > 0 or target.don() == "tenaz"):
		return false
	return target.state == "" and can_use(who, technique) and not (state == "asustado" and target.rank() == 0)


## A technique that works on the figures and pays now: raising one of the foe's own that is not
## raised yet, or lowering one of the player's that is not lowered yet. None ("") when the foe can
## finish the player's creature this turn, or is too hurt to spend the turn.
func _foe_tactic() -> String:
	if foe.hp < foe.max_hp() * FOE_FRESH:
		return ""
	var hit := best_choice(foe, mine)
	if hit != LillomonTechniques.REST and damage(foe, mine, hit, 0.85, best_rank(foe, hit)) >= mine.hp:
		return ""
	var worth: Array = []
	for t: String in foe.techniques():
		var family: Dictionary = LillomonTechniques.FAMILIES[t]
		if marks(foe, t, mine) and not marked.has(mine):
			worth.append(t)
		if LillomonTechniques.hits(t) or not family.has("stat") or not can_use(foe, t):
			continue
		var on_self: bool = family.get("on", "foe") == "self"
		var who := foe if on_self else mine
		var now := int(who.stages.get(family.stat, 0))
		if not on_self and family.stat == "speed" and mine.don() == "tenaz" and mine.awake():
			continue
		if (on_self and int(family.by) > 0 and now < 1) or (not on_self and int(family.by) < 0 and now > -1):
			worth.append(t)
	return "" if worth.is_empty() else str(worth[rng.randi() % worth.size()])


## The chance (0 to 1) that a beaten `target` takes `treat` and joins: by its species, by the treat,
## better after a `clean_win`, with none of the player's creatures fallen, and better for each
## treat its kind has `fed` on and left. A species whose figure is 0 never joins.
static func catch_chance(target: LillomonMonster, treat := LillomonItems.PIPAS, clean_win := false, fed := 0) -> float:
	return odds_for(float(target.data().catch), treat, clean_win, fed)


## The same, for a species' `figure`.
static func odds_for(figure: float, treat: String, clean_win: bool, fed: int) -> float:
	if figure <= 0.0:
		return 0.0
	var odds: float = figure * BEATEN_PULL * LillomonItems.TREATS[treat]
	if clean_win:
		odds *= CLEAN_WIN
	return clampf(odds + FED_PULL * fed, 0.05, MOST_SURE)


## The chance that the creature that has yielded takes `item` and joins: its kind's, plus the
## day's luck when there is some, which makes nothing certain and does nothing for a kind that
## never joins.
func offer_chance(item: String) -> float:
	var chance := catch_chance(yielded, item, clean, fed)
	return minf(MOST_SURE, chance + lucky) if chance > 0.0 else 0.0


## How easy the offer of `item` to the creature that has yielded reads: "hard", "fair" or "easy".
func offer_ease(item: String) -> String:
	var odds := offer_chance(item)
	return "hard" if odds < 0.45 else ("fair" if odds < 0.7 else "easy")


## True when throwing the dart would change an offer: it is unused, not thrown yet, the creature
## can be won over and some treat carried is not already as sure as an offer gets.
func dart_helps() -> bool:
	return dart > 0.0 and lucky == 0.0 and yielded != null and catchable(yielded) and treats().any(func(item: String) -> bool:
		return catch_chance(yielded, item, clean, fed) < MOST_SURE)


## Throws the dart: the next offer has its share added.
func throw_dart() -> void:
	if dart_helps():
		lucky = dart


## Whether `target`'s kind can ever be won over.
static func catchable(target: LillomonMonster) -> bool:
	return float(target.data().catch) > 0.0


## The treats the player carries, in the bag's order.
func treats() -> Array:
	return LillomonItems.ORDER.filter(func(item: String) -> bool:
		return LillomonItems.is_treat(item) and int(bag.get(item, 0)) > 0)


## Plays one turn. `choice` is a technique (its highest rank that can be paid for, or one from
## `at`), LillomonTechniques.REST, SWITCH + a party index, or ITEM + an item's id. Returns what happened, in order: dictionaries with a `type` of
## "technique" {who, technique, rank, damage, left, effect, crit, missed, fainted, reacted (the state
## the hit ended by reacting with it, when it did), and user_left +
## user_fainted when the user's own health moved}, "rest" {who, napped (the health a napper's first rest gave back)}, "early" {who} (an early bird
## went first where its speed would not have let it),
## "blocked" {who, state}, "state" {who, state}, "stage" {who, stat, by (what it moved), limit (it can go no further now)}, "maxed" {who, stat, by} (a stat
## that could go no further), "tick" {who, state,
## damage, left, fainted}, "recovered" {who, state}, "switch" {who, to (the player's)}, "item" {who, item}, "drain" {who, amount (0 when the mask found none), mask (true when the mask took it)} (aliento lost), "capture"
## {caught, item}, "yielded" {} (a beaten wild creature waits: the next choice is ITEM + a treat or LEAVE),
## "left" {}, "next" {who: "foe"}. `who` is "mine" or "foe": for a state, a stage or a tick, the
## side it happens to.
func turn(choice: String) -> Array:
	var events := []
	if over():
		return events
	if yielded != null:
		if choice == LEAVE:
			yielded = null
			events.append({"type": "left"})
		elif choice.begins_with(ITEM):
			_offer(choice.trim_prefix(ITEM), events)
		return events
	if must_switch:
		# The call was made against the one that fell: it is made again for who comes in.
		if choice.begins_with(SWITCH) and _switch(int(choice.trim_prefix(SWITCH)), events) and calls:
			called = _foe_plan()
		return events
	var other := _called_or_plan()
	var foe_busy := other == FOE_SWITCH or other == FOE_ITEM
	_resting = {"mine": choice == LillomonTechniques.REST or choice.begins_with(SWITCH),
		"foe": other == LillomonTechniques.REST or other == FOE_SWITCH}
	var rests := {"mine": choice == LillomonTechniques.REST, "foe": other == LillomonTechniques.REST}
	if choice.begins_with(SWITCH):
		if _switch(int(choice.trim_prefix(SWITCH)), events):
			_foe_acts(other, events)
	elif choice == ITEM + LillomonItems.CHUPETE:
		_collect(events)
		return events
	elif choice.begins_with(ITEM):
		if _use(choice.trim_prefix(ITEM), events) and not over():
			_foe_acts(other, events)
	elif foe_busy:
		_foe_acts(other, events)
		_act("mine", mine, foe, choice, events)
	else:
		var order := [["mine", choice], ["foe", other]]
		var mine_first := mine.fighting("speed") > foe.fighting("speed") \
			or (mine.fighting("speed") == foe.fighting("speed") and rng.randf() < 0.5)
		var hurry := {"mine": LillomonTechniques.first(choice.get_slice(":", 0)), "foe": LillomonTechniques.first(other)}
		if hurry.mine != hurry.foe:
			mine_first = hurry.mine
		var early := {"mine": turns == 0 and gift(mine) == "madrugador", "foe": turns == 0 and gift(foe) == "madrugador"}
		if early.mine != early.foe and not rests.mine and not rests.foe:
			if mine_first != early.mine:
				events.append({"type": "early", "who": "mine" if early.mine else "foe"})
			mine_first = early.mine
		if rests.mine != rests.foe:
			mine_first = rests.mine
		if not mine_first:
			order.reverse()
		for step in order:
			if mine.fainted() or foe.fainted():
				break
			_act(step[0], mine if step[0] == "mine" else foe, foe if step[0] == "mine" else mine, step[1], events)
	if events.is_empty():
		return events
	_end_of_turn(events)
	return events


## What the foe does this turn: what it called, when it calls its moves and still can; else what it
## plans now. A change called by a creature that has since been cornered is not made.
func _called_or_plan() -> String:
	if not calls or called == "" or (called == FOE_SWITCH and foe.state == "acorralado"):
		return _foe_plan()
	return called


## What the foe does this turn: a leader may change creature or feed its strongest instead of a technique.
func _foe_plan() -> String:
	if smart:
		_foe_next = _foe_answer() if _foe_switches < int(rules.switches) and foe.state != "acorralado" else null
		if _foe_next != null:
			return FOE_SWITCH
		if foe_bocatas > 0 and foe.hp <= foe.max_hp() * FOE_HUNGRY \
				and foes.all(func(m: LillomonMonster) -> bool: return m.level <= foe.level):
			return FOE_ITEM
	return foe_choice()


## The creature a foe that plays with its head would send out instead: only when the one that is
## out is weak to one of the player's elements and another standing is not.
func _foe_answer() -> LillomonMonster:
	if _danger(mine, foe) <= 0:
		return null
	var other := _best_against(mine, foe)
	return other if other != null and _danger(mine, other) <= 0 else null


func _foe_acts(plan: String, events: Array) -> void:
	if plan == FOE_SWITCH:
		foe.stages.clear()
		# The player may have changed creature first: with no better answer to the new one, the plan stands.
		var answer := _foe_answer()
		foe = answer if answer != null else _foe_next
		_foe_switches += 1
		events.append({"type": "switch", "who": "foe"})
	elif plan == FOE_ITEM:
		foe_bocatas -= 1
		LillomonItems.use(LillomonItems.BOCATA, foe)
		events.append({"type": "item", "who": "foe", "item": LillomonItems.BOCATA})
	else:
		_act("foe", foe, mine, plan, events)


## True while the player's creature is cornered: it stays out until it falls or gets over it.
func held_in() -> bool:
	return mine.state == "acorralado" and not mine.fainted()


func _switch(index: int, events: Array) -> bool:
	if index < 0 or index >= party.size() or party[index] == mine or party[index].fainted() or held_in():
		return false
	mine.stages.clear()
	mine = party[index]
	if not fought.has(mine):
		fought.append(mine)
	must_switch = false
	events.append({"type": "switch", "who": "mine", "to": index})
	return true


func _use(item: String, events: Array) -> bool:
	if int(bag.get(item, 0)) <= 0:
		return false
	if LillomonItems.is_treat(item) or LillomonItems.for_the_road(item) or not LillomonItems.use(item, mine):
		return false
	bag[item] -= 1
	events.append({"type": "item", "who": "mine", "item": item})
	return true


func _act(who: String, actor: LillomonMonster, target: LillomonMonster, technique: String, events: Array) -> void:
	var other := "foe" if who == "mine" else "mine"
	if actor.state != "" and rng.randi() % 100 < LillomonTechniques.STATES[actor.state].skip:
		events.append({"type": "blocked", "who": who, "state": actor.state})
		if LillomonTechniques.STATES[actor.state].skip >= 100:
			actor.state = ""
			actor.stun_rest = LillomonTechniques.STUN_REST + 1
		return
	var cap := 2
	if technique.contains(":"):
		cap = int(technique.get_slice(":", 1))
		technique = technique.get_slice(":", 0)
	var r := -1 if technique == LillomonTechniques.REST or not actor.techniques().has(technique) else best_rank(actor, technique, cap)
	if r < 0:
		var share := 1.0 if actor.don() == "siesta" and not actor.rested else LillomonTechniques.REST_SHARE
		actor.rests += 1
		actor.rested = actor.rests >= (int(SIESTA_RESTS[int(actor.awake())]) if actor.don() == "siesta" else 1)
		actor.primed = true
		if actor.state == "sofocado":
			share *= LillomonTechniques.WINDED_REST
		actor.aliento = mini(actor.max_aliento(), actor.aliento + int(ceil(actor.max_aliento() * share)))
		var napped := 0
		if gift(actor) == "siestero" and actor.rests == 1:
			napped = mini(actor.max_hp() - actor.hp, int(ceil(actor.max_hp() * NAP_HEALS)))
			actor.hp += napped
		events.append({"type": "rest", "who": who, "napped": napped})
		return
	actor.aliento -= cost(actor, technique, r)
	actor.opens += 1
	actor.opened = actor.opens >= (int(ARRANQUE_FREE[int(actor.awake())]) if actor.don() == "arranque" else 1)
	if LillomonTechniques.is_support(technique):
		marked.append(target)
	var was_primed := actor.primed
	actor.primed = false
	var family: Dictionary = LillomonTechniques.FAMILIES[technique]
	var hits: bool = LillomonTechniques.hits(technique)
	var masks := false
	var event := {"type": "technique", "who": who, "technique": technique, "rank": r, "damage": 0, "effect": 1.0,
		"left": target.hp, "crit": false, "missed": false, "fainted": false}
	events.append(event)
	if hits:
		if rng.randi() % 100 >= LillomonTechniques.accuracy(technique):
			event.missed = true
			return
		masks = who == "mine" and mask and not _mask_spent and actor == _opener
		_mask_spent = _mask_spent or masks
		var times := maxi(1, LillomonTechniques.by_rank(technique, "times", r))
		var dealt := 0
		for blow in times:
			var one := damage(actor, target, technique, rng.randf_range(0.85, 1.0), r)
			if times > 1:
				one = maxi(1, one / times)
				if blow > 0:
					event.times = blow + 1
			if who == "foe":
				one = maxi(1, int(one * float(rules.get("foe_hits", 1.0))))
			if was_primed and blow == 0:
				one = int(one * LillomonTechniques.REST_BOOST)
				event.primed = true
			if last_awake(actor):
				one = int(one * LAST_AWAKE)
			if _resting[other] and not family.get("pierce", false) and target.state != "abollado":
				var cover := LillomonTechniques.REST_COVER
				if target.don() == "caparazon":
					cover = CAPARAZON_COVER_AWAKE if target.awake() else CAPARAZON_COVER
				one = maxi(1, int(one * cover))
			var burst := target.state if LillomonTechniques.reacts(LillomonTechniques.element(technique), target.state) else ""
			var marked := target.state == "fichado"
			if marked:
				one = int(one * LillomonTechniques.MARKED)
				event.crit = true
				event.marked = true
			elif actor.state != "deslumbrado" and rng.randf() < crit_chance(actor, target):
				one = int(one * CRIT)
				event.crit = true
			if marked:
				target.state = ""
				target.state_turns = 0
				events.append({"type": "recovered", "who": other, "state": "fichado"})
			if burst != "":
				target.state = ""
				target.state_turns = 0
				event.reacted = burst
			one = mini(one, target.hp)
			target.hp -= one
			dealt += one
			if target.fainted():
				break
		event.damage = dealt
		event.effect = felt(actor, LillomonTechniques.element(technique), target)
		event.left = target.hp
		event.fainted = target.fainted()
		if who == "mine" and family.has("coins"):
			coins = mini(COINS_A_FIGHT, coins + LillomonTechniques.by_rank(technique, "coins", r))
		var before := actor.hp
		if family.has("recoil"):
			var least := _least(actor, party, foes) if who == "mine" else _least(actor, foes, party)
			actor.hp = maxi(least, actor.hp - maxi(1, int(dealt * float(family.recoil))))
		if family.has("sip"):
			actor.hp = mini(actor.max_hp(), actor.hp + maxi(1, int(dealt * float(family.sip))))
		if actor.hp != before:
			event.user_left = actor.hp
			event.user_fainted = actor.fainted()
		var back := LillomonTechniques.by_rank(technique, "breath", r)
		if back > 0:
			actor.aliento = mini(actor.max_aliento(), actor.aliento + back)
		if target.fainted() or actor.fainted():
			return
	if masks:
		var masked := mini(target.aliento, mask_takes(target))
		target.aliento -= masked
		events.append({"type": "drain", "who": other, "amount": masked, "mask": true})
	var drained := mini(target.aliento, LillomonTechniques.by_rank(technique, "drain", r))
	if drained > 0:
		target.aliento -= drained
		events.append({"type": "drain", "who": other, "amount": drained})
	if family.get("cleanse", false) and actor.state != "":
		events.append({"type": "recovered", "who": who, "state": actor.state})
		actor.state = ""
		actor.state_turns = 0
	if rng.randi() % 100 >= LillomonTechniques.chance(technique, r):
		return
	if family.has("state") and target.state == "" \
			and not (family.state == "aturdido" and (target.stun_rest > 0 or target.don() == "tenaz")):
		target.state = family.state
		target.state_turns = maxi(1, LillomonTechniques.STATES[family.state].turns - (int(SACUDIDA_TURNS[int(target.awake())]) if target.don() == "sacudida" else 0))
		events.append({"type": "state", "who": other, "state": family.state})
	elif family.has("stat"):
		var on_self: bool = family.on == "self"
		var whose := actor if on_self else target
		var held: bool = not on_self and family.stat == "speed" and int(family.by) < 0 and target.don() == "tenaz" and target.awake()
		var moved := 0 if held else whose.shift(family.stat, family.by)
		if moved != 0 or not hits or held:
			events.append({"type": "stage" if moved != 0 else "maxed", "who": who if on_self else other, "stat": family.stat,
				"by": moved if moved != 0 else int(family.by), "limit": absi(int(whose.stages.get(family.stat, 0))) == LillomonMonster.STAGES, "held": held})


## The health `m`, of `side`, cannot be taken under by its own recoil or by what ails it: none, but 1
## for the last one standing once the `other` side is down. The fight is decided by then, and whoever
## decided it is on its feet.
static func _least(m: LillomonMonster, side: Array, other: Array) -> int:
	return 1 if _all_down(other) and side.all(func(o: LillomonMonster) -> bool: return o == m or o.fainted()) else 0


## True while a dummy can be given: a wild fight not yet decided, against a creature that is not
## the map's rare one and is still standing, with a dummy in the bag.
func can_collect() -> bool:
	return wild and not rare and not over() and yielded == null and not must_switch and not foe.fainted() \
		and int(bag.get(LillomonItems.CHUPETE, 0)) > 0


## Gives the wild creature a dummy: it takes it at once and comes along at level 1, with its
## temperament, and the fight ends there.
func _collect(events: Array) -> void:
	if not can_collect():
		return
	bag[LillomonItems.CHUPETE] -= 1
	var kid := LillomonMonster.new(foe.species, LillomonItems.CHUPETE_LEVEL)
	kid.temperament = foe.temperament
	caught = kid
	collected = true
	events.append({"type": "capture", "caught": true, "item": LillomonItems.CHUPETE})


## Offers `item` to the creature that has yielded: it joins, or eats it and goes.
func _offer(item: String, events: Array) -> void:
	if not LillomonItems.is_treat(item) or int(bag.get(item, 0)) <= 0:
		return
	bag[item] -= 1
	var held := rng.randf() < offer_chance(item)
	lucky_spent = lucky > 0.0 and catchable(yielded)
	if held:
		caught = yielded
	refused = not held
	yielded = null
	events.append({"type": "capture", "caught": held, "item": item})


## The breath `m` gets back at the end of a turn: more with bellows, and one more in its hour.
func breath_a_turn(m: LillomonMonster) -> int:
	var bellows: int = int(FUELLE_BREATH[int(m.awake())]) if m.don() == "fuelle" else 0
	return LillomonTechniques.BREATH + bellows + (HOUR_BREATH if in_hour != "" and m.temperament == in_hour else 0)


## The foe's burn comes first: when both last creatures burn, the player's is the one left standing.
func _end_of_turn(events: Array) -> void:
	for side in [["foe", foe, foes, party], ["mine", mine, party, foes]]:
		var m: LillomonMonster = side[1]
		if not m.fainted():
			if m.state != "sofocado":
				m.aliento = mini(m.max_aliento(), m.aliento + breath_a_turn(m))
			m.stun_rest = maxi(0, m.stun_rest - 1)
		if m.fainted() or m.state == "" or caught != null:
			continue
		var state: Dictionary = LillomonTechniques.STATES[m.state]
		if state.tick > 0.0:
			var left := maxi(_least(m, side[2], side[3]), m.hp - maxi(1, int(m.max_hp() * state.tick)))
			var lost := m.hp - left
			m.hp = left
			events.append({"type": "tick", "who": side[0], "state": m.state, "damage": lost, "left": m.hp, "fainted": m.fainted()})
		if state.skip >= 100:
			continue
		m.state_turns -= 1
		if m.state_turns <= 0 and not m.fainted():
			events.append({"type": "recovered", "who": side[0], "state": m.state})
			m.state = ""
	if rush and not foe.fainted() and int(foe.stages.get("attack", 0)) <= 0 and int(foe.stages.get("speed", 0)) <= 0:
		rush = false
		events.append({"type": "rush_over", "who": "foe"})
	turns += 1
	if mine.fainted():
		clean = false
	if foe.fainted() and not _all_down(foes):
		var fallen := foe
		foe = _best_against(mine, null) if smart and bool(rules.counter) and not mine.fainted() else _first_up(foes)
		events.append({"type": "next", "who": "foe", "fallen": fallen})
	if calls and not over():
		called = _foe_plan()
	var beaten := wild and _all_down(foes) and not _all_down(party) and catchable(foe)
	if beaten and not treats().is_empty():
		yielded = foe
		events.append({"type": "yielded"})
	elif beaten and not collected:
		events.append({"type": "untreated"})
	elif mine.fainted() and not _all_down(party):
		must_switch = true


## What each creature of the party earns: [[creature, experience]], for `only` (a foe that has
## just fallen) or for every beaten foe not paid yet. Those that fought and stand get the whole of it; those
## that stayed behind and those that fought and fell get WATCHED of it each, on every difficulty;
## one that was down before the fight gets nothing. A capture gives a share of a win's, and each creature earns more from a foe above its
## level and less from one below, and never more than room_to_grow leaves it. A creature won over
## with a dummy, without a fight, teaches nothing.
func rewards(only: LillomonMonster = null) -> Array:
	if collected or not teaches:
		return []
	var beaten: Array = [only] if only != null else foes.filter(func(f: LillomonMonster) -> bool: return not paid.has(f))
	var out := []
	for m: LillomonMonster in party:
		if m.fainted() and not fought.has(m):
			continue
		var amount := 0.0
		for f: LillomonMonster in beaten:
			amount += reward(f) * gap(f.level, m.level) * f.pays
		if caught != null:
			amount *= CAUGHT_SHARE
		out.append([m, mini(int(amount * (1.0 if fought.has(m) and not m.fainted() else WATCHED)), room_to_grow(m))])
	return out


## The experience `m` can still take in this fight: what it lacks to stand LEVELS_A_FIGHT levels
## over the one it came with, or at the highest level there is, where it takes none.
func room_to_grow(m: LillomonMonster) -> int:
	if m.level >= LillomonMonster.MAX_LEVEL:
		return 0
	var lacks := -m.xp
	for level in range(m.level, mini(LillomonMonster.MAX_LEVEL, int(_came_at.get(m, m.level)) + LEVELS_A_FIGHT)):
		lacks += LillomonMonster.xp_to_leave(level)
	return maxi(0, lacks)


## What a creature of `level` earns for a foe of `foe_level`, as a share of the plain reward:
## more for a foe above it, less for one two or more levels below.
static func gap(foe_level: int, level: int) -> float:
	var levels := foe_level - level
	if levels < 0:
		levels = mini(0, levels + 1)
	return clampf(1.0 + GAP * levels, GAP_LEAST, GAP_MOST)


## Experience for beating `beaten`.
static func reward(beaten: LillomonMonster) -> int:
	return 8 + beaten.level * 6
