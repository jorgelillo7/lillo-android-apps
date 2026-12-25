## The game of darts at the bar: where the mark is at each moment, what a dart is worth where it
## lands, and what each of the two at the board throws.
class_name LillomonDarts
extends RefCounted

const THROWS := 3
## From the middle out: how far each ring reaches, as a share of the board's radius, and its points.
const RINGS := [[0.12, 50], [0.32, 25], [0.56, 10], [0.8, 5], [1.0, 2]]
## Times a second the mark crosses the board from side to side and back.
const SWINGS := 0.35
## Turns a second of the line the mark swings along.
const TURNS := 0.07
## How far past the board's edge the mark swings, as a share of its radius.
const REACH := 1.15
## rival -> for each ring from the middle out, the darts in a hundred that land in it; the rest miss.
## One throws hard and lands anywhere, the other seldom leaves the inner rings.
const HANDS := {"primo_ruben": [26, 16, 14, 14, 12], "primo_fabio": [8, 46, 34, 10, 2]}


## Where the mark is `seconds` into a throw, the board's middle being ZERO and its edge 1 away:
## it swings through the middle along a line that turns slowly.
static func mark(seconds: float) -> Vector2:
	return Vector2.from_angle(TAU * TURNS * seconds) * sin(TAU * SWINGS * seconds) * REACH


## What a dart landed on `at` is worth, as `mark` gives places.
static func points(at: Vector2) -> int:
	var far := at.length()
	for ring: Array in RINGS:
		if far <= float(ring[0]):
			return int(ring[1])
	return 0


## What one dart of `rival` is worth, `chance` being a number from 0 to under 1.
static func rival_points(rival: String, chance: float) -> int:
	var left := chance * 100.0
	var hand: Array = HANDS[rival]
	for i in hand.size():
		left -= float(hand[i])
		if left < 0.0:
			return int(RINGS[i][1])
	return 0


static func total(darts: Array) -> int:
	var sum := 0
	for worth: int in darts:
		sum += worth
	return sum
