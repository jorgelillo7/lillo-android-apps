## Local play: 2 to 4 players on one phone take each hole in turn against the clock; the
## scorecard sums their times, or their strokes when it counts strokes.
class_name MinigolfParty
extends RefCounted

const MIN_PLAYERS := 2
const MAX_PLAYERS := 4

var players: Array = []
var holes: Array = []
var strokes_only := false
## results[player][hole] = {ticks, strokes}
var results: Array = []
var hole_index := 0
var player_index := 0


func _init(names: Array, hole_ids: Array, counting_strokes := false) -> void:
	players = names.slice(0, MAX_PLAYERS)
	holes = hole_ids
	strokes_only = counting_strokes
	for p in players:
		results.append([])


func current_hole() -> String:
	return holes[hole_index] if hole_index < holes.size() else ""


func current_player() -> int:
	return player_index


func finished() -> bool:
	return hole_index >= holes.size()


## Records the current player's hole and passes the turn: to the next player, or to the first
## player on the next hole.
func record(ticks: int, strokes: int) -> void:
	if finished():
		return
	results[player_index].append({"ticks": ticks, "strokes": strokes})
	player_index += 1
	if player_index >= players.size():
		player_index = 0
		hole_index += 1


func total(player: int) -> int:
	var sum := 0
	for r in results[player]:
		sum += r.strokes if strokes_only else r.ticks
	return sum


## The players with the best total: more than one on a tie.
func winners() -> Array:
	var best := total(standings()[0])
	return standings().filter(func(p: int) -> bool: return total(p) == best)


## Player indices, best first (least time, or fewest strokes); ties keep turn order.
func standings() -> Array:
	var order := range(players.size())
	order.sort_custom(func(a: int, b: int) -> bool:
		return total(a) < total(b) or (total(a) == total(b) and a < b))
	return order
