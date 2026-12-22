extends SceneTree
## Tournament balance: many runs by each of a few made-up players, all keeping a random card of each
## pack and sending their strongest shooter first. Prints how often each round's match is won at the
## first try, the shootouts a cup takes and how the kicks end. `--runs=N` (300) sets how many.
##   scripts/godot.sh --headless --path engine/league-cards --script res://tools/pen_balance.gd -- --runs=2100

const Shootout := preload("res://game/shootout.gd")
const Cup := preload("res://game/cup.gd")
const P := preload("res://game/pen_progress.gd")

## How each one aims: how far to a side (from, to) and how high (from, to). `random` draws the side
## with the distance and ignores what the keeper senses; the others dive where he says, else at random.
const PLAYERS := {
	"random": {"x": [-0.85, 0.85], "y": [0.1, 0.85], "listens": false},
	# A newcomer by football instinct: the top corners.
	"corner": {"x": [0.8, 0.95], "y": [0.75, 0.95], "listens": true},
	# Somebody who keeps off the posts.
	"sensible": {"x": [0.5, 0.7], "y": [0.55, 0.75], "listens": true},
	# The same with El Bisonte in the team from the start: shooting away from his tell when he shoots...
	"bisonte": {"x": [0.5, 0.7], "y": [0.55, 0.75], "listens": true, "tell": "own"},
	# ...or reading it and shooting with another card, keeping him for last. It must not pay.
	"peeker": {"x": [0.5, 0.7], "y": [0.55, 0.75], "listens": true, "tell": "peek"},
}


func _init() -> void:
	var runs := int(LilloArgs.value("--runs", "300"))
	print("%-9s %7s %7s %7s  %5s  %7s %7s  %7s" % ["player", "quarter", "semi", "final", "per cup", "scored", "off", "conceded"])
	for player: String in PLAYERS:
		_play(player, runs)
	quit()


func _play(player: String, runs: int) -> void:
	var how: Dictionary = PLAYERS[player]
	var first_try := [0, 0, 0]
	var played := 0
	# Per side: how many of its kicks were goals, saves, and off target.
	var ends := [{"goal": 0, "save": 0, "off": 0}, {"goal": 0, "save": 0, "off": 0}]
	for i in runs:
		var rng := RandomNumberGenerator.new()
		rng.seed = i
		var run := Cup.start(P.SEATS[i % P.SEATS.size()], i)
		if how.has("tell"):
			run.cards["bisonte"] = 1
		while not run.done:
			if not run.picked:
				var offer := Cup.offer(run)
				Cup.take(run, offer[rng.randi_range(0, offer.size() - 1)])
			var side := Cup.rival_side(run)
			var s := Shootout.new(P.lineup(run), P.keeper(run), side[0], side[1], Cup.rival(run), Cup.shootout_seed(run))
			while not s.over():
				var kick := {}
				if s.turn() == 0:
					var left := s.available(0)
					var idx: int = left[0]
					var seer: int = s.lineups[0].find_custom(func(e: Dictionary) -> bool: return e.id == "bisonte")
					if how.get("tell", "") == "peek" and idx == seer and left.size() > 1:
						idx = left[1]
					var aim := Vector2(rng.randf_range(how.x[0], how.x[1]), rng.randf_range(how.y[0], how.y[1]))
					if how.x[0] > 0.0 and rng.randi_range(0, 1) == 0:
						aim.x = -aim.x
					if left.has(seer) and (how.get("tell", "") == "peek" or (how.has("tell") and idx == seer)):
						var tell := s.ai_dive(seer)
						if tell != Shootout.CENTRE:
							aim.x = -tell * absf(aim.x)
					kick = s.kick(0, idx, aim, s.ai_dive(idx))
				else:
					var idx := s.ai_shooter()
					var aim := s.ai_aim(idx)
					var dive := rng.randi_range(-1, 1)
					var hint := s.hint(aim) if how.listens else Shootout.CENTRE
					kick = s.kick(1, idx, aim, hint if hint != Shootout.CENTRE else dive)
				if kick.result != "retake":
					ends[kick.side][kick.result if kick.result in ["goal", "save"] else "off"] += 1
			played += 1
			if s.winner() == 0:
				if run.tries == 0:
					first_try[run.round] += 1
				Cup.win(run)
			else:
				Cup.lose(run)
	var share := func(side: int, end: String) -> float:
		return 100.0 * ends[side][end] / (ends[side].goal + ends[side].save + ends[side].off)
	print("%-9s %6.1f%% %6.1f%% %6.1f%%  %7.1f  %6.1f%% %6.1f%%  %7.1f%%" % [player, 100.0 * first_try[0] / runs,
		100.0 * first_try[1] / runs, 100.0 * first_try[2] / runs, float(played) / runs,
		share.call(0, "goal"), share.call(0, "off"), share.call(1, "goal")])
