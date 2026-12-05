extends SceneTree
## Tournament balance: runs played with random aims and random dives, keeping a random card of each
## pack. Prints how often each round's match is won at the first try, and how many tries a run
## needs to lift the cup.
##   scripts/godot.sh --headless --path engine/league-cards --script res://tools/pen_balance.gd

const Shootout := preload("res://game/shootout.gd")
const Cup := preload("res://game/cup.gd")
const P := preload("res://game/pen_progress.gd")


func _init() -> void:
	var first_try := [0, 0, 0]
	var tries_total := 0
	var n := 300
	for i in n:
		var rng := RandomNumberGenerator.new()
		rng.seed = i
		var run := Cup.start(P.SEATS[i % P.SEATS.size()], i)
		while not run.done:
			if not run.picked:
				var offer := Cup.offer(run)
				Cup.take(run, offer[rng.randi_range(0, offer.size() - 1)])
			var side := Cup.rival_side(run)
			var s := Shootout.new(P.lineup(run), P.keeper(run), side[0], side[1], Cup.rival(run), Cup.shootout_seed(run))
			while not s.over():
				if s.turn() == 0:
					var idx: int = s.available(0)[0]
					var aim := Vector2(rng.randf_range(-0.85, 0.85), rng.randf_range(0.1, 0.85))
					s.kick(0, idx, aim, s.ai_dive(idx))
				else:
					var idx := s.ai_shooter()
					s.kick(1, idx, s.ai_aim(idx), rng.randi_range(-1, 1))
			tries_total += 1
			if s.winner() == 0:
				if run.tries == 0:
					first_try[run.round] += 1
				Cup.win(run)
			else:
				Cup.lose(run)
	for r in Cup.ROUNDS:
		print("%-17s won at the first try %.0f%%" % [Cup.ROUND_NAME[r], 100.0 * first_try[r] / n])
	print("matches played per cup: %.1f" % (float(tries_total) / n))
	quit()
