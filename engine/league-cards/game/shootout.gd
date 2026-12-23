extends RefCounted
## A penalty shootout between two sides: side 0 is the player, side 1 the AI rival or a second
## player. Five kicks each, taking turns
## (side 0 first), then sudden death; it ends as soon as one side cannot be caught. Each kick is
## resolved from the shooter's card, where they aimed, the keeper's card and where they dived, on
## the goal's face: x from -1 (left post, as the shooter sees it) to 1 (right post), y from 0
## (ground) to 1 (bar). Every random draw comes from the shootout's seed and the kick's number.

const Cards := preload("res://game/pen_cards.gd")

const ROUNDS := 5
const LEFT := -1
const CENTRE := 0
const RIGHT := 1

## Spread of a shot round where it was aimed, for aim 1 to 6: a standard deviation each way.
const SCATTER := [0.23, 0.185, 0.14, 0.095, 0.05, 0.02]
## Height a diving keeper covers on his side: REACH_BASE + REACH_STEP per point of reach, less
## POWER_BEATS per point of the shooter's power.
const REACH_BASE := 0.4
const REACH_STEP := 0.1
const POWER_BEATS := 0.04
## Half-width a keeper who stays covers: CENTRE_BASE + CENTRE_STEP per point of reflexes.
const CENTRE_BASE := 0.22
const CENTRE_STEP := 0.04
## A ball closer to the middle than this passes under or behind a keeper diving to its side.
const BEHIND := 0.15
## Past the post or bar by less than this, the ball hits it.
const FRAME := 0.08

## Per manager: how their keeper dives (left, centre, right, out of 100) and how their shooter
## aims (the same, plus a chance of a high chip down the middle). Read out by the reporter.
const HABITS := {
	"manu": {"dive": [30, 40, 30], "aim": [40, 20, 40], "chip": 0},
	"fabio": {"dive": [25, 15, 60], "aim": [60, 10, 30], "chip": 0},
	"lucen": {"dive": [45, 10, 45], "aim": [45, 10, 45], "chip": 0},
	"pablo": {"dive": [40, 20, 40], "aim": [20, 15, 65], "chip": 0},
	"ruben": {"dive": [50, 0, 50], "aim": [30, 0, 30], "chip": 40},
	"javi": {"dive": [60, 10, 30], "aim": [35, 30, 35], "chip": 0},
	"gafe": {"dive": [40, 20, 40], "aim": [40, 20, 40], "chip": 10},
	"guest": {"dive": [40, 20, 40], "aim": [40, 20, 40], "chip": 5},
}
## A keeper reads the player's favourite side: this much is added to it per earlier kick there.
const READS := 12

var lineups: Array = [[], []]
var keepers: Array = [{}, {}]
var rival := "guest"
var seed_value := 0
var kicks: Array = []
var goals := [0, 0]
## Shooters used in the current round of five, per side, by lineup index.
var used: Array = [[], []]
var retake_spent := [false, false]
var _player_sides := [0, 0, 0]


## `lineup`s are arrays of {id, level}, shooters only; `keeper`s are {id, level}.
func _init(my_lineup: Array, my_keeper: Dictionary, rival_lineup: Array, rival_keeper: Dictionary,
		rival_id: String, seed_: int) -> void:
	lineups = [my_lineup, rival_lineup]
	keepers = [my_keeper, rival_keeper]
	rival = rival_id if HABITS.has(rival_id) else "guest"
	seed_value = seed_


## The side that kicks next: side 0 first in every pair.
func turn() -> int:
	return kicks_taken(0) - kicks_taken(1)


func kicks_taken(side: int) -> int:
	return kicks.filter(func(k: Dictionary) -> bool: return k.side == side and k.result != "retake").size()


## Over when one side cannot be caught in the first five, or after a sudden-death pair one side
## won: sudden death has no limit, so every shootout has a winner.
func over() -> bool:
	var a := kicks_taken(0)
	var b := kicks_taken(1)
	if a <= ROUNDS and b <= ROUNDS:
		if goals[0] + (ROUNDS - a) < goals[1] or goals[1] + (ROUNDS - b) < goals[0]:
			return true
		if a < ROUNDS or b < ROUNDS:
			return false
	if a != b:
		return false
	return goals[0] != goals[1]


## 0 when the player won, 1 when the rival did, -1 while it lasts.
func winner() -> int:
	if not over() or goals[0] == goals[1]:
		return -1
	return 0 if goals[0] > goals[1] else 1


func sudden_death() -> bool:
	return kicks_taken(0) >= ROUNDS and kicks_taken(1) >= ROUNDS


## Lineup indexes `side` can still send in this round of five (all again once each has kicked).
func available(side: int) -> Array:
	var out := []
	for i in lineups[side].size():
		if not used[side].has(i):
			out.append(i)
	return out


func card(entry: Dictionary) -> Dictionary:
	return Cards.by_id(entry.id)


func shooter(side: int, index: int) -> Dictionary:
	return lineups[side][index]


func _rng(salt: int) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([seed_value, kicks.size(), salt])
	return rng


static func _pick(rng: RandomNumberGenerator, weights: Array) -> int:
	var total := 0
	for w in weights:
		total += w
	var roll := rng.randi_range(1, maxi(total, 1))
	for i in weights.size():
		roll -= weights[i]
		if roll <= 0:
			return i - 1
	return CENTRE


## The rival's next shooter: its strongest one left in the round.
func ai_shooter() -> int:
	var best := -1
	var best_strength := -1
	for i in available(1):
		var e: Dictionary = lineups[1][i]
		var s := Cards.strength(card(e), e.level)
		if s > best_strength:
			best = i
			best_strength = s
	return best


## Where the rival keeper dives against the player's `shooter_index`: his habit, tilted towards the
## side the player has shot to most, and kept in the centre more against the audio trick. The draw
## is the shooter's own: what the pillo is told says nothing of the dive another shooter would meet.
func ai_dive(shooter_index: int) -> int:
	var weights: Array = (HABITS[rival].dive as Array).duplicate()
	weights[0] += _player_sides[0] * READS
	weights[2] += _player_sides[2] * READS
	if card(lineups[0][shooter_index]).get("trick", "") == "audio":
		weights[1] += 70
	return _pick(_rng(1 + 16 * shooter_index), weights)


## Where the rival aims with `shooter_index`: his habit's side, a height from low to high, or a
## chip down the middle.
func ai_aim(shooter_index: int) -> Vector2:
	var rng := _rng(2)
	if rng.randi_range(1, 100) <= HABITS[rival].chip:
		return Vector2(rng.randf_range(-0.1, 0.1), rng.randf_range(0.55, 0.8))
	var side := _pick(rng, HABITS[rival].aim)
	var x := 0.0 if side == CENTRE else side * rng.randf_range(0.5, 0.85)
	return Vector2(x, rng.randf_range(0.1, 0.8))


## How far a shot by `entry` ({id, level}) may fall from where it is aimed: a standard deviation.
static func scatter(entry: Dictionary) -> float:
	var c := Cards.by_id(entry.id)
	var trick: String = c.get("trick", "")
	if trick == "todo_o_nada":
		return 0.0
	return SCATTER[Cards.stat(c, "pun", entry.level) - 1] * (0.5 if trick == "colocador" else 1.0)


## The side a shot is going to, as the keeper of `keeping_side` senses it: always with info, six
## times in ten with adivino, never otherwise (CENTRE means no hint).
func hint(aim: Vector2, keeping_side := 0) -> int:
	var trick: String = card(keepers[keeping_side]).get("trick", "")
	var side := side_of(aim.x)
	if trick == "info":
		return side
	if trick == "adivino" and _rng(4).randi_range(1, 10) <= 6:
		return side
	return CENTRE


static func side_of(x: float) -> int:
	if x < -1.0 / 3.0:
		return LEFT
	if x > 1.0 / 3.0:
		return RIGHT
	return CENTRE


## Shoots: `side`'s shooter at `index` aims at `aim`, the other side's keeper dives to `dive`.
## Returns the kick: {side, index, id, aim, at (where the ball went), dive, result, ended, why}, with
## result goal, save, post, miss or retake (a reglamento repeat: it does not count) and ended how the
## ball did, whatever it counts for.
func kick(side: int, index: int, aim: Vector2, dive: int) -> Dictionary:
	var entry: Dictionary = lineups[side][index]
	var s := card(entry)
	var k_entry: Dictionary = keepers[1 - side]
	var k := card(k_entry)
	var rng := _rng(5)
	var pot := Cards.stat(s, "pot", entry.level)
	var trick: String = s.get("trick", "")
	var spread := scatter(entry)
	var at := aim + Vector2(rng.randfn(0.0, spread), rng.randfn(0.0, spread))
	var why := ""
	var keeper_falls := false
	if trick == "todo_o_nada":
		if rng.randi_range(1, 100) <= 20:
			at.y = 1.35
			why = "todo_o_nada"
	elif trick == "gafe":
		if rng.randi_range(0, 1) == 0:
			keeper_falls = true
			why = "gafe_bien"
		else:
			at.y = 1.3
			why = "gafe_mal"
	at.y = maxf(at.y, 0.03)
	var result := _result(at, dive, pot, trick, k, k_entry.level, side, keeper_falls)
	# The keeper's trip only tells how a goal went in: a shot off target missed by itself.
	if keeper_falls and result != "goal":
		why = ""
	var ended := result
	if (result == "save" or result == "miss" or result == "post") and trick == "reglamento" \
			and not retake_spent[side]:
		retake_spent[side] = true
		why = "reglamento"
		result = "retake"
	var out := {"side": side, "index": index, "id": entry.id, "aim": aim, "at": at, "dive": dive,
		"result": result, "ended": ended, "why": why}
	kicks.append(out)
	if result == "retake":
		return out
	if result == "goal":
		goals[side] += 1
	used[side].append(index)
	if used[side].size() >= lineups[side].size():
		used[side].clear()
	if side == 0:
		_player_sides[side_of(aim.x) + 1] += 1
	return out


func _result(at: Vector2, dive: int, pot: int, trick: String, k: Dictionary, k_level: int,
		side: int, keeper_falls: bool) -> String:
	if absf(at.x) > 1.0 or at.y > 1.0:
		return "post" if absf(at.x) <= 1.0 + FRAME and at.y <= 1.0 + FRAME else "miss"
	if keeper_falls:
		return "goal"
	var k_trick: String = k.get("trick", "")
	if dive == CENTRE:
		var half := CENTRE_BASE + Cards.stat(k, "ref", k_level) * CENTRE_STEP
		if k_trick == "gigante":
			half += 0.1
		return "save" if absf(at.x) <= half and at.y <= 0.9 else "goal"
	if int(signf(at.x)) != dive or absf(at.x) < BEHIND:
		return "goal"
	var reach := REACH_BASE + Cards.stat(k, "alc", k_level) * REACH_STEP - pot * POWER_BEATS
	if trick == "canon":
		reach -= 0.1
	match k_trick:
		"muelle":
			reach += 0.15
		"chanchullo":
			reach += 0.1
		"clarisimo":
			# The keeper's side is behind: the side that is shooting leads.
			if goals[side] > goals[1 - side]:
				reach += 0.2
	return "save" if at.y <= reach else "goal"

