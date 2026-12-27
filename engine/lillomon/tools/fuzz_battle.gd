extends SceneTree
## Random fights of every kind through LillomonBattle with a random but legal player, and what must
## always hold in them: they end, nothing leaves its range, a call is kept, nobody is changed who cannot be.
## scripts/godot.sh --headless --path engine/lillomon --script tools/fuzz_battle.gd -- <fights> <first seed>
var problems := {}
var stats := {}

func note(kind: String, text: String) -> void:
	if not problems.has(kind):
		problems[kind] = []
	if problems[kind].size() < 6:
		problems[kind].append(text)
	stats[kind] = int(stats.get(kind, 0)) + 1

func creature(r: RandomNumberGenerator, species: Array, lo: int, hi: int) -> LillomonMonster:
	var m := LillomonMonster.new(species[r.randi() % species.size()], r.randi_range(lo, hi))
	m.temperament = ["madrugador", "siestero", "trasnochador"][r.randi() % 3]
	var known := m.learnt()
	known.shuffle()
	var picked: Array = known.slice(0, 3)
	m.choose(picked)
	return m

func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	var fights := int(a[0])
	var seed0 := int(a[1])
	var species: Array = LillomonBestiary.SPECIES.keys()
	var states: Array = LillomonTechniques.STATES.keys()
	for n in fights:
		var r := RandomNumberGenerator.new()
		r.seed = seed0 + n
		var mode: String = ["wild", "trainer", "leader", "leader", "trial", "rush", "mask"][n % 7]
		var diff: String = ["easy", "normal", "hard"][r.randi() % 3]
		var mid := r.randi_range(3, 58)
		var party: Array = []
		for i in r.randi_range(1, 6):
			party.append(creature(r, species, maxi(1, mid - 4), mini(60, mid + 4)))
		var foes: Array = []
		for i in (1 if mode == "wild" else r.randi_range(1, 6)):
			foes.append(creature(r, species, maxi(1, mid - 4), mini(60, mid + 4)))
		var bag := {"pipas": r.randi_range(0, 3), "palomitas": r.randi_range(0, 2), "bocata": r.randi_range(0, 3), "tortilla": r.randi_range(0, 2), "cantimplora": r.randi_range(0, 2), "chupete": r.randi_range(0, 1)}
		var b := LillomonBattle.new(party, foes, mode == "wild", seed0 * 7 + n + 1, bag)
		if mode == "trial":
			b.turn_limit = r.randi_range(3, 12)
			b.teaches = false
		if mode == "mask":
			b.mask = true
		b.set_up(diff, mode in ["leader", "rush", "mask"], r.randi_range(0, 9))
		if mode == "rush":
			b.start_rush()
		# a random state now and then, to see every one of them often
		var tag := "%s/%s seed %d" % [mode, diff, seed0 + n]
		var guard := 0
		var idle := 0
		while not b.over() and guard < 600:
			guard += 1
			if r.randi() % 9 == 0 and not b.must_switch and b.yielded == null:
				var who: LillomonMonster = b.mine if r.randi() % 2 == 0 else b.foe
				if who.state == "" and not who.fainted():
					who.state = states[r.randi() % states.size()]
					who.state_turns = int(LillomonTechniques.STATES[who.state].turns)
			var choice := ""
			var legal := true
			if b.yielded != null:
				var treats: Array = b.treats()
				choice = LillomonBattle.LEAVE if treats.is_empty() or r.randi() % 3 == 0 else LillomonBattle.ITEM + str(treats[r.randi() % treats.size()])
			elif b.must_switch:
				var up: Array = []
				for i in b.party.size():
					if not b.party[i].fainted():
						up.append(i)
				if up.is_empty():
					note("must_switch with nobody standing", tag)
					break
				choice = LillomonBattle.SWITCH + str(up[r.randi() % up.size()])
			else:
				var roll := r.randi() % 20
				if roll < 11:
					var ts: Array = b.mine.techniques()
					var t: String = ts[r.randi() % ts.size()]
					choice = t if r.randi() % 2 == 0 else "%s:%d" % [t, r.randi() % 3]
				elif roll < 14:
					choice = LillomonTechniques.REST
				elif roll < 17:
					var i := r.randi() % b.party.size()
					choice = LillomonBattle.SWITCH + str(i)
					legal = not (b.party[i] == b.mine or b.party[i].fainted() or b.held_in())
				elif roll < 19:
					var item: String = ["bocata", "tortilla", "cantimplora", "pipas"][r.randi() % 4]
					choice = LillomonBattle.ITEM + item
					legal = false  # may or may not be usable; not judged
					if int(b.bag.get(item, 0)) > 0 and item == "bocata" and b.mine.hp < b.mine.max_hp():
						legal = true
				else:
					choice = LillomonBattle.ITEM + "chupete"
					legal = b.can_collect()
			var was_called := b.called if b.calls else ""
			var foe_before := b.foe
			var mine_before := b.mine
			var held := b.held_in()
			var foe_state_before := b.foe.state
			var could_pay := was_called != "" and LillomonTechniques.FAMILIES.has(was_called) and LillomonBattle.can_use(b.foe, was_called)
			var ev: Array = b.turn(choice)
			if ev.is_empty():
				idle += 1
				if legal:
					note("legal choice did nothing", "%s choice %s mine %s state %s must_switch %s yielded %s" % [tag, choice, b.mine.species, b.mine.state, b.must_switch, b.yielded != null])
				if idle > 200:
					note("no choice moves the fight", tag)
					break
			else:
				idle = 0
			if held and choice.begins_with(LillomonBattle.SWITCH) and b.mine != mine_before:
				note("cornered creature was changed", tag)
			# the call against what happened
			if was_called != "" and not ev.is_empty() and choice != LillomonBattle.ITEM + "chupete" and mine_before == mine_before:
				var did := ""
				for e: Dictionary in ev:
					if e.get("who", "") == "foe" and e.type in ["technique", "rest", "blocked", "switch", "item"]:
						did = str(e.type) + ":" + str(e.get("technique", ""))
						break
				var want := ""
				if was_called == LillomonBattle.FOE_SWITCH:
					want = "switch:"
				elif was_called == LillomonBattle.FOE_ITEM:
					want = "item:"
				elif was_called == LillomonTechniques.REST:
					want = "rest:"
				else:
					want = "technique:" + was_called
				if did != "" and did != want and not did.begins_with("blocked"):
					var drained_first := false
					for e2: Dictionary in ev:
						if e2.type == "drain" and e2.get("who", "") == "foe":
							drained_first = true
						if e2.type == "rest" and e2.get("who", "") == "foe":
							break
					var why := "cannot pay at the call" if (did == "rest:" and not could_pay) else ("cornered" if foe_state_before == "acorralado" else ("player drained it first" if drained_first and did == "rest:" else "?"))
					var breath_now := foe_before.aliento
					if why != "?":
						stats["call lawfully changed: " + why] = int(stats.get("call lawfully changed: " + why, 0)) + 1
					else:
						note("call not kept (%s): called %s, did %s" % [why, "a technique" if LillomonTechniques.FAMILIES.has(was_called) else was_called, did.get_slice(":", 0)], "%s called %s did %s foe %s L%d breath after %d/%d choice %s events %s" % [tag, was_called, did, foe_before.species, foe_before.level, breath_now, foe_before.max_aliento(), choice, str(ev.map(func(e: Dictionary) -> String: return str(e.type) + "/" + str(e.get("who", "")) + "/" + str(e.get("technique", e.get("state", "")))))])
			for m: LillomonMonster in b.party + b.foes:
				if m.hp < 0 or m.hp > m.max_hp():
					note("hp out of range", "%s %s %d/%d" % [tag, m.species, m.hp, m.max_hp()])
				if m.aliento < 0 or m.aliento > m.max_aliento():
					note("breath out of range", "%s %s %d/%d" % [tag, m.species, m.aliento, m.max_aliento()])
				if m.state != "" and not LillomonTechniques.STATES.has(m.state):
					note("unknown state", tag + " " + m.state)
				if m.state != "" and m.state_turns <= 0 and m.state != "aturdido" and not m.fainted():
					note("state with no turns left", "%s %s %s %d" % [tag, m.species, m.state, m.state_turns])
			if not b.over():
				if b.mine.fainted() and not b.must_switch and b.yielded == null:
					note("mine down, no switch asked", tag)
				if b.foe.fainted() and b.yielded == null:
					note("foe down and still out", tag)
				if b.calls and b.called == "":
					note("leader with no call", tag)
				if b.calls and LillomonTechniques.FAMILIES.has(b.called) and not b.foe.techniques().has(b.called):
					note("call of a technique the foe out does not have", "%s %s %s" % [tag, b.called, b.foe.species])
				if b.calls and b.called == LillomonBattle.FOE_SWITCH and (b._foe_next == null or b._foe_next.fainted() or b._foe_next == b.foe):
					note("called change to nobody", tag)
		if not b.over():
			note("fight did not end in 600 turns", tag)
		else:
			stats["ended " + mode] = int(stats.get("ended " + mode, 0)) + 1
			if b.won() and b.party.all(func(m: LillomonMonster) -> bool: return m.fainted()):
				note("won with everybody down", tag)
			if b.caught != null and not b.wild:
				note("caught in a trainer fight", tag)
			var rw: Array = b.rewards()
			for pair: Array in rw:
				if int(pair[1]) < 0:
					note("negative reward", tag)
		b.finish()
	print("STATS ", stats)
	for k: String in problems:
		print("PROBLEM ", k, " x", stats[k])
		for t: String in problems[k]:
			print("    ", t)
	quit()
