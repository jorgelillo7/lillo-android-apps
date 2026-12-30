extends "res://main.gd"
## The game set up from the command line: a screen, a place or a fight for a capture or a trial. It is
## the script of staging.tscn, which scripts/engine-shot.sh runs in place of main.tscn; neither is in
## the package (the exclude_filter of export_presets.cfg).
##
## Options after `--`: `--lang=es|en`, `--hero=chica|chico`, `--champion=1` (Luisín is beaten at home), `--record=<seconds>` (beaten then, with the team in hand; with `--at` or `--screen`), `--league=1` (the Last Stage is won), `--flags=<a,b>` (those flags are held), `--today=<a,b>` (those flags hold today's day), `--rematch=<trainer>` (with `--at` or `--screen`: the stamp held and that trainer beaten, so they ask for today's rematch), `--at=<map>,<x>,<y>` (start in the
## world with a lillomon), `--screen=heroes|starters|battle|wild|dialog|elements|swap` (the chart; the question after a capture with the team full), `--screen=leader --scene=<picture>` (a leader's fight in front of that picture of assets/battle; `--nearly=<n>` leaves the first n of the team a point short of a level, and `--pays=<n,n,…>` knocks the foe down and gives each of the team, in turn, that many levels), `--screen=names` (the names for the Lillostela), `--screen=team --team=<species,…> --picked=<n>` (the team being put in order, that place in hand), `--screen=halts` (the tickets of the train), `--called=<name>` (the player is called that), `--screen=trials` (the board of trials), `--screen=dojo|lesson --style=<style>` (a master's screens: who learns, with `--team`, and what the first of the team is taught; `--taught=<technique>`, here and with `summary`, is one it already has from a master), `--pachanga=<n>` (that many fights won in a row on Alovera's beach is the record), `--screen=pachanga --won=<n>` with `--at` on that beach (a run played by itself until n are won, stopped at who opens the next, or in that fight with `--until=fight`), `--screen=photo` (its photo), `--jousts=<ribbons>` (with `--at` or a screen: past the ending with a team of five, the lists of Hita open and that many ribbons held; `--rode=<n>` marks the first of the team as having ridden), `--screen=jousts|riders|joust|whale|rural` with `--jousts` (the board of the lists, who rides against `--knight=<id>`, that bout, the whale's coming after `--taps` lines, the Rural Lillostela), `--screen=trial --trial=<id>` (that trial's fight), `--face=up|down|left|right` (with `--at`: turn that way and press the action), `--glimpse=1` (with `--at`: what shows itself once near there does), `--breath=<n>` (the party has that much breath), `--hp=<n>` (the first of the party has that much health at most), `--pad=1` (a controller is in use: the focus ring shows), `--hour=<0-23>` (the clock says that hour), `--temper=<temperament>` (every creature a fight brings has it), `--fresh` (ignore the
## saved game), and LilloCapture's `--shot=<png> --after=<s>`.


func _ready() -> void:
	if LilloCapture.rehost(self):
		return
	var args := OS.get_cmdline_user_args()
	if LilloArgs.has("--lang", args):
		texts = LillomonTexts.for_language(LilloArgs.value("--lang", "es", args))
	if LilloArgs.has("--hour", args):
		var fixed := int(LilloArgs.value("--hour", "12", args))
		clock = func() -> int: return fixed
	super()
	add_child(LilloCapture.new())


func _begin() -> void:
	var args := OS.get_cmdline_user_args()
	if not (LilloArgs.has("--fresh", args) or "--fresh" in args):
		save = LillomonSave.load_from(LilloSettings.PATH, LillomonSave.last_slot())
	if LilloArgs.has("--hero", args):
		save.hero = LilloArgs.value("--hero", "chica", args)
	if LilloArgs.has("--champion", args):
		save.flags[LillomonSave.CHAMPION_BEATEN] = true
	for flag: String in LilloArgs.value("--flags", "", args).split(",", false):
		save.flags[flag] = true
	for flag: String in LilloArgs.value("--today", "", args).split(",", false):
		save.flags[flag] = _day()
	if LilloArgs.has("--money", args):
		save.money = int(LilloArgs.value("--money", "0", args))
	if LilloArgs.has("--league", args):
		save.flags[LillomonSave.LEAGUE_WON] = true
	if LilloArgs.has("--party", args):
		save.party.clear()
		for id in LilloArgs.value("--party", "", args).split(","):
			save.keep(_wild(id, int(LilloArgs.value("--level", "6", args))))
		save.give(LillomonItems.FIRST_BAG)
	_set_speed()
	if not _debug_start(args):
		_show_title()




## Knocks a wild creature down once its fight is on screen, so a screenshot shows the offer.
func _beat_for_the_picture(beaten: LillomonMonster) -> void:
	await get_tree().create_timer(1.5).timeout
	while not battle_view.visible or battle_view.battle == null or battle_view.battle.foe != beaten:
		await get_tree().create_timer(0.2).timeout
	if LilloArgs.has("--yielded", OS.get_cmdline_user_args()):
		battle_view.battle.yielded = beaten
		battle_view._fill_menu()
		return
	battle_view._choose(LillomonBattle.best_choice(save.lead(), beaten))


## Grows the creature that is out into its next form, as a win that earns it would.
func _evolve_for_the_picture() -> void:
	await get_tree().create_timer(1.5).timeout
	var mine: LillomonMonster = battle_view.battle.mine
	var was := mine.name()
	var before := mine.figures()
	mine.species = LillomonBestiary.SPECIES[mine.species].evolves
	battle_view._evolve(was, before)


## Knocks the foe down and gives each of the team, in turn, the experience of that many levels.
func _pay_for_the_picture(levels: PackedStringArray) -> void:
	await get_tree().create_timer(1.5).timeout
	battle_view._set_enabled(false)
	battle_view.battle.foe.hp = 0
	battle_view._drain("foe", 0.0)
	battle_view._sides.foe.sprite.modulate.a = 0.0
	var shares: Array = []
	for i in levels.size():
		var m: LillomonMonster = save.party[i]
		var worth := -m.xp
		for up in int(levels[i]):
			worth += LillomonMonster.xp_to_leave(m.level + up)
		if int(levels[i]) > 0:
			shares.append([m, worth])
	battle_view._pay(shares, "gains")


## Freezes an attack over the fight: `at` is element, flight (0 to 1), mark (0 to 1) and who throws it.
func _strike_for_the_picture(at: PackedStringArray) -> void:
	await get_tree().create_timer(1.2).timeout
	var thrower := "foe" if at.size() > 3 and at[3] == "foe" else "mine"
	var target := "mine" if thrower == "foe" else "foe"
	var strike := LillomonEffects.strike(battle_view, at[0], battle_view._centre(thrower), battle_view._centre(target),
		battle_view._sides[target].sprite.size.y * 0.42, battle_view.arc_ceiling())
	strike.t = float(at[1])
	strike.hit = float(at[2])
	battle_view.pose(thrower, battle_view.STRIKE)
	if strike.hit > 0.0:
		battle_view.pose(target, battle_view.HURT)


## Freezes the wave of the lead creature's signature `at` (0 to 1) of its crossing.
func _sweep_for_the_picture(at: float) -> void:
	await get_tree().create_timer(1.2).timeout
	var own := LillomonTechniques.signature(save.lead().species)
	LillomonEffects.sweeping(battle_view, LillomonTechniques.element(own) if own != "" else "neutral", true,
		LillomonBattleView.face(save.lead().species)).t = at
	battle_view.pose("mine", battle_view.WINDUP)


## Taps through somebody's lines so a screenshot shows their question.
func _ask_for_the_picture() -> void:
	while not dialog._answers.visible:
		dialog.advance()
		await get_tree().create_timer(0.3).timeout


func _play_for_the_picture(choice: String) -> void:
	await get_tree().create_timer(1.5).timeout
	# A fight takes no choice while its opening words are being said.
	while battle_view._busy:
		await get_tree().process_frame
	await get_tree().create_timer(float(LilloArgs.value("--play-after", "0", OS.get_cmdline_user_args()))).timeout
	if LilloArgs.has("--foe-hp", OS.get_cmdline_user_args()):
		battle_view.battle.foe_bocatas = 0
	battle_view._choose(choice)


## With `--temper`, every creature a fight brings has that temperament, so a capture is the same each run.
func _wild(species: String, level: int) -> LillomonMonster:
	var m := super(species, level)
	var temper := LilloArgs.value("--temper", "", OS.get_cmdline_user_args())
	if LillomonElements.TEMPERAMENTS.has(temper):
		m.temperament = temper
	return m


func _tap_for_the_picture(taps: int) -> void:
	for tap in taps:
		await get_tree().create_timer(0.4).timeout
		if dialog.asking and dialog._index == dialog._lines.size() - 1:
			dialog.answer(0)
		else:
			dialog.advance()


## Plays a run of the Pachanga by itself until `won` fights are won, and leaves the question of who opens the
## next one on screen, or that fight when `into`.
func _pachanga_for_the_picture(won: int, into: bool) -> void:
	var pace: float = battle_view.pause
	battle_view.pause = 0.01
	_pachanga(LillomonMaps.npc(LillomonPachanga.MAP, LillomonPachanga.REFEREE))
	var beaten: Array = []
	while true:
		await get_tree().process_frame
		if beaten.size() >= won:
			battle_view.pause = pace
		if battle_view.visible:
			if beaten.size() >= won:
				return
			var battle: LillomonBattle = battle_view.battle
			if not battle_view._busy and not battle.over():
				battle.foe.hp = 1
				battle_view._choose(LillomonBattle.best_choice(battle.mine, battle.foe))
			if battle.over() and not beaten.has(battle):
				beaten.append(battle)
		elif dialog.at_question():
			if beaten.size() >= won and not into:
				dialog.advance()
				if dialog.answers_ready():
					return
			elif dialog.answers_ready():
				dialog.answer(0)
			else:
				dialog.advance()
		elif dialog.visible:
			dialog.advance()


func _debug_start(args: PackedStringArray) -> bool:
	var screen := LilloArgs.value("--screen", "", args)
	if LilloArgs.has("--at", args) or screen in ["darts", "padel", "battle", "wild", "dialog", "team", "summary", "rematch", "box", "bag", "bestiary", "entry", "elements", "swap", "shop", "offer", "pass", "atlas", "board", "techniques", "leader", "demo", "difficulty", "ask", "lillostela", "square", "trials", "trial", "names", "halts", "jousts", "riders", "joust", "whale", "rural", "dojo", "lesson", "pachanga", "photo"]:
		if not save.started():
			save.party = [LillomonMonster.new(LilloArgs.value("--starter", "cangrillo", args), int(LilloArgs.value("--level", "5", args)))]
			save.give(LillomonItems.FIRST_BAG)
		var parts := LilloArgs.value("--at", "granja,11,9", args).split(",")
		if parts.size() != 3 or not LillomonMaps.MAPS.has(parts[0]):
			push_error("--at needs <map>,<x>,<y> with a map that exists: %s" % ",".join(parts))
			get_tree().quit(1)
			return true
		save.map = parts[0]
		save.at = Vector2i(int(parts[1]), int(parts[2]))
		save.called = LilloArgs.value("--called", save.called, args)
		save.flags["rival"] = true
		if LilloArgs.has("--rematch", args):
			save.stamps = ["pano"]
			save.flags["beat_" + LilloArgs.value("--rematch", "", args)] = true
		if LilloArgs.has("--jousts", args):
			save.party = ["acequion", "murallon", "relampardal", "cardonal", "praderon"].map(func(id: String) -> LillomonMonster: return LillomonMonster.new(id, 50))
			save.give({LillomonItems.PALOMITAS: 3})
			for flag: String in [LillomonMaps.LEGEND_AFTER, "seen_patio_leones", LillomonJousts.READ, LillomonJousts.OPEN]:
				save.flags[flag] = true
			for k: Dictionary in LillomonJousts.KNIGHTS.slice(0, int(LilloArgs.value("--jousts", "0", args))):
				LillomonJousts.win(save, k, _day() - 1)
			if save.flags.get(LillomonJousts.WON, false) and LilloArgs.value("--screen", "", args) != "whale":
				save.flags[LillomonJousts.HUGGED] = true
			LillomonJousts.ride(save, save.party.slice(0, int(LilloArgs.value("--rode", "0", args))))
		if LilloArgs.has("--stamps", args):
			save.stamps = Array(LilloArgs.value("--stamps", "pano", args).split(",", false))
			save.flags["rematch"] = true
			save.flags["sanfer"] = true
			for seen in LilloArgs.value("--seen", "", args).split(",", false):
				save.flags[LillomonAtlas.SEEN + seen] = true
		_hall = LilloArgs.value("--hall", LEADER_SCENE, args)
		if LilloArgs.has("--pachanga", args):
			LillomonPachanga.note(save, int(LilloArgs.value("--pachanga", "8", args)))
		if LilloArgs.has("--record", args):
			save.played = float(LilloArgs.value("--record", "0", args))
			save.flags[LillomonSave.CHAMPION_BEATEN] = true
			save.note_champion_win(save.lineup())
		_enter_world()
		if LilloArgs.has("--breath", args):
			for m: LillomonMonster in save.party:
				m.aliento = int(LilloArgs.value("--breath", "0", args))
		if LilloArgs.has("--hp", args):
			save.party[0].hp = mini(save.party[0].hp, int(LilloArgs.value("--hp", "1", args)))
		if LilloArgs.has("--pad", args):
			get_tree().create_timer(1.0).timeout.connect(func() -> void: keys.active = true)
		if LilloArgs.has("--face", args):
			world.show_map(world.map, world.player_at, LilloArgs.value("--face", "up", args))
			_people()
			_casts = int(LilloArgs.value("--casts", "0", args))
			world.interact.call_deferred()
			_tap_for_the_picture(int(LilloArgs.value("--taps", "0", args)))
		if LilloArgs.has("--glimpse", args):
			_glimpse(save.at)
		if screen == "battle":
			var rival := LillomonMonster.new(LillomonBestiary.rival_of(save.lead().species), 4)
			_fight(rival, false, "%s: %s" % [texts.t("name_rival"), rival.name()], false, LilloArgs.value("--trainer", "rival", args))
		elif screen == "darts":
			pad.visible = false
			team_button.visible = false
			goal.visible = false
			darts.start(texts.t("name_" + DARTS_RIVALS[0]))
			darts.throw()
		elif screen == "padel":
			_cover_world()
			padel.start(LillomonWorld.hero_sheet(save.hero, false), "emma", ["javi", PADEL_FRIEND])
			if LilloArgs.has("--play", args):
				padel._phase = "coming"
				padel._stroke(LilloArgs.value("--play", "clean", args))
		elif screen == "wild":
			var met := _wild(LilloArgs.value("--foe", "liebarro", args), int(LilloArgs.value("--foe-level", "4", args)))
			if LilloArgs.has("--known", args):
				save.meet(met.species)
			_fight(met, true, texts.t("wild") % met.name())
			if LilloArgs.has("--play", args):
				_play_for_the_picture(LilloArgs.value("--play", "", args))
			_debug_open(LilloArgs.value("--open", "", args))
		elif screen == "leader":
			if save.stamps.is_empty():
				save.stamps = ["pano"]
			save.difficulty = LilloArgs.value("--difficulty", save.difficulty, args)
			_hall = LilloArgs.value("--scene", _hall, args)
			var team: Array = []
			for member in LilloArgs.value("--foes", "sedalia:23,erizal:21", args).split(","):
				team.append(LillomonMonster.new(member.split(":")[0], int(member.split(":")[1])))
			team[0].hp = mini(team[0].hp, int(LilloArgs.value("--foe-hp", "9999", args)))
			if LilloArgs.has("--nearly", args):
				for m: LillomonMonster in save.party.slice(0, maxi(1, int(LilloArgs.value("--nearly", "1", args)))):
					m.xp = m.xp_to_next() - 1
			if LilloArgs.has("--state", args):
				for m: LillomonMonster in [save.party[0], team[0]]:
					m.state = LilloArgs.value("--state", "quemado", args)
					m.state_turns = 3
			var stage := int(LilloArgs.value("--stage", "0", args))
			if stage != 0:
				for stat in ["attack", "defence", "speed"]:
					save.party[0].stages[stat] = stage
					team[0].stages[stat] = -stage
			_fight(team, false, "", true, LilloArgs.value("--trainer", "lider", args))
			if LilloArgs.has("--play", args):
				_play_for_the_picture(LilloArgs.value("--play", "", args))
			if LilloArgs.has("--evolve", args):
				_evolve_for_the_picture()
			if LilloArgs.has("--pays", args):
				_pay_for_the_picture(LilloArgs.value("--pays", "1", args).split(","))
			if LilloArgs.has("--strike", args):
				_strike_for_the_picture(LilloArgs.value("--strike", "", args).split(","))
			if LilloArgs.has("--sweep", args):
				_sweep_for_the_picture(float(LilloArgs.value("--sweep", "0.5", args)))
		elif screen == "ask":
			var asked := LilloArgs.value("--who", "entrenador_1", args)
			for map: String in LillomonMaps.MAPS:
				var who := LillomonMaps.npc(map, asked)
				if who.has("team") or who.has("champion"):
					if map != world.map:
						world.show_map(map, Vector2i(who.at[0], who.at[1]) + Vector2i.DOWN, "up")
					if who.has("champion"):
						_insisted = CHAMPION_INSISTS
						_champion(who)
					else:
						_challenge(who)
					_ask_for_the_picture()
		elif screen == "dialog":
			_talk("rival", "rival", "rival_arrives")
		elif screen == "team":
			for id in LilloArgs.value("--team", "", args).split(",", false):
				save.party.append(LillomonMonster.new(id, 8))
			_open_team()
			if LilloArgs.has("--picked", args):
				screens.show_team(save, true, int(LilloArgs.value("--picked", "", args)))
		elif screen == "summary":
			if LilloArgs.has("--taught", args):
				save.party[0].teach(LilloArgs.value("--taught", "", args), 1)
			_open_team()
			screens.show_summary(save, 0)
		elif screen == "lillostela":
			screens.show_lillostela(save)
		elif screen == "square":
			_gather_in_the_square()
		elif screen == "pass":
			if save.stamps.is_empty():
				save.stamps = ["pano"]
			_open_team()
			screens.show_pass(save)
		elif screen == "atlas":
			if save.stamps.is_empty():
				save.stamps = ["pano"]
			_open_atlas()
		elif screen == "techniques":
			save.party = [LillomonMonster.new(LilloArgs.value("--of", "chisparron", args), int(LilloArgs.value("--level", "26", args)))]
			screens.show_techniques(save, 0)
		elif screen == "dojo" or screen == "lesson":
			var style := LilloArgs.value("--style", "delante", args)
			for id in LilloArgs.value("--team", "", args).split(",", false):
				save.party.append(LillomonMonster.new(id, save.party[0].level))
			if LilloArgs.has("--taught", args):
				save.party[0].teach(LilloArgs.value("--taught", "", args), 2)
			_cover_world()
			if screen == "dojo":
				screens.show_dojo(save, style)
			else:
				screens.show_lesson(save, style, 0)
		elif screen == "photo":
			_cover_world()
			screens.show_photo(save)
		elif screen == "pachanga":
			_pachanga_for_the_picture(int(LilloArgs.value("--won", "0", args)), LilloArgs.value("--until", "ask", args) == "fight")
		elif screen == "shop":
			save.money = 60
			screens.show_shop(save, LillomonMaps.npc("realsitio", "tendero_realsitio").shop)
		elif screen == "offer":
			save.give({LillomonItems.PALOMITAS: 2})
			var beaten := _wild("liebarro", 5)
			beaten.hp = 1
			_fight(beaten, true, "")
			_beat_for_the_picture(beaten)
		elif screen == "difficulty":
			screens.show_difficulty()
		elif screen == "demo":
			save.stamps = ["pano"]
			for id in LilloArgs.value("--team", "parlotin,liebarro", args).split(","):
				save.party.append(LillomonMonster.new(id, 8))
			_demo_end()
		elif screen == "board":
			_interacted("sign", "sign_incidents")
		elif screen == "halts":
			_cover_world()
			var all_walked: Dictionary = LillomonMaps.STATIONS.keys().reduce(func(seen: Dictionary, halt: String) -> Dictionary: return seen.merged({LillomonAtlas.SEEN + halt: true}), {})
			var staged: bool = LilloArgs.has("--stamps", args)
			screens.show_halts(LillomonMaps.halts(save.flags if staged else all_walked, save.map), save.map, LillomonAtlas.known(save), not staged or LillomonMaps.trains_run(save.stamps))
		elif screen == "names":
			_cover_world()
			screens.show_names(save)
		elif screen == "trastienda":
			var dealer := {"id": "negociante", "actor": "diego"}
			var step := LilloArgs.value("--step", "choice", args)
			var rare := LillomonBackRoom.fighter("caballitin", save.party[0]).species
			var common: Array = save.party.filter(func(m: LillomonMonster) -> bool: return not LillomonBackRoom.never(m.species))
			var group: Array = common.slice(-3) if LilloArgs.has("--three", args) else common.slice(-1)
			if ["back", "return", "settle", "tomorrow"].has(step):
				LillomonBackRoom.put_up(save, group, rare, "siestero")
				if step == "settle":
					save.flags[LillomonBackRoom.WON] = save.party[0].level
				elif step == "tomorrow":
					save.flags[LillomonBackRoom.DAY] = _day()
			if LilloArgs.has("--asked", args):
				_until_asked()
			if step == "choice":
				_cover_world()
				screens.show_back_room(save, false)
			elif step == "return":
				_cover_world()
				screens.show_back_room(save, true)
			elif ["offer", "back", "tomorrow"].has(step):
				_back_room(dealer)
			elif step == "sure":
				_back_room_sure(dealer, group, LillomonBackRoom.fighter("caballitin", group[0], _day()))
			elif step == "fight":
				_back_room_fight(dealer, save.party[0], LillomonBackRoom.fighter("caballitin", save.party[0], _day()), func(_beaten: bool) -> void: pass)
			elif step == "won":
				_dealer_says(dealer, texts.lines("trastienda_gana"))
			elif step == "lost":
				_dealer_says(dealer, texts.lines(_one_or_more("trastienda_pierde", group)))
			elif step == "settle":
				_back_room_choice(dealer)
		elif screen == "trials":
			_cover_world()
			screens.show_trials(save)
		elif screen == "jousts":
			_cover_world()
			screens.show_jousts(save, _day())
		elif screen == "riders" or screen == "joust":
			var knight := LillomonJousts.knight(LilloArgs.value("--knight", "gabriel", args))
			var riders := LillomonJousts.riders(knight)
			if screen == "riders":
				_cover_world()
				screens.show_riders(save, riders, LillomonJousts.resting(save.party, riders))
			else:
				_joust(knight)
				screens.riders_picked.emit.call_deferred(save.party.filter(func(m: LillomonMonster) -> bool: return not m.rode).slice(0, riders))
		elif screen == "whale":
			_whale_ends_it()
			_tap_for_the_picture(int(LilloArgs.value("--taps", "0", args)))
		elif screen == "rural":
			_cover_world()
			screens.show_lillostela(save, false, true)
		elif screen == "trial":
			_trial(LillomonTrials.trial(LilloArgs.value("--trial", "hilaria", args)))
		elif screen == "rematch":
			_fight(_rival_team(), false, "%s: %s" % [texts.t("name_rival"), LillomonBestiary.SPECIES[RIVAL_SECOND].name], false, "rival")
		elif screen == "bestiary" or screen == "entry":
			save.note_owned()
			for id in ["nocturcio", "ciguin", "cangrillo"]:
				save.meet(id)
			_open_team()
			if screen == "entry":
				screens.show_entry(save, LilloArgs.value("--entry", "chivasco", args), LillomonScreens.page_numbers()[LilloArgs.value("--entry", "chivasco", args)])
			else:
				screens.show_bestiary(save)
		elif screen == "bag":
			_open_team()
			screens.show_bag(save)
		elif screen == "elements":
			_open_team()
			screens.show_elements(save)
		elif screen == "swap":
			for id in ["lucerna", "nocturcio", "chispin", "ciguin"]:
				save.party.append(LillomonMonster.new(id, 8))
			save.box.append(_wild("chivasco", 7))
			save.box[0].hp = 0
			_offer_swap(save.box[0])
			if LilloArgs.has("--pick", args):
				dialog.answer.call_deferred(0)
			else:
				_ask_for_the_picture()
		elif screen == "box":
			for id in LilloArgs.value("--box", "lucerna,nocturcio,chispin,liebarro,latacol,chispin,lagarroca", args).split(","):
				save.box.append(_wild(id, 4))
			_open_team()
			screens.show_box(save, 0, ["box", 1] if LilloArgs.has("--pick", args) else [])
		return true
	if screen == "slots":
		if LilloArgs.has("--starter", args):
			var tough := LillomonSave.new()
			tough.difficulty = "hard"
			tough.stamps = ["pano"]
			tough.keep(_wild(LilloArgs.value("--starter", "cangrillo", args), 14))
			tough.map = "realsitio"
			tough.played = 11520.0
			screens.show_slots([tough, LillomonSave.new(), LillomonSave.new()])
		else:
			_show_slots()
		return true
	if screen == "heroes":
		screens.show_heroes()
		return true
	if screen == "welcome":
		_enter_world()
		_introduce()
		return true
	if screen == "starters":
		screens.show_starters()
		return true
	return false


## Opens the fight's "bag" or "team" list once the fight is on screen, for screenshots.
func _debug_open(list: String) -> void:
	if list == "":
		return
	while not battle_view.visible or battle_view._busy:
		await get_tree().process_frame
	if list == "bag":
		battle_view._open_bag()
	elif list == "help":
		battle_view._open_help()
	elif list == "elements":
		battle_view._open_elements()
	elif list == "turn":
		battle_view.battle.foe.state = "enredado"
		battle_view.battle.foe.state_turns = 3
		battle_view._refresh("foe")
		battle_view._choose("amago")
	elif list == "forced":
		battle_view.battle.must_switch = true
		battle_view._open_team(true)
	else:
		battle_view._open_team(false)


## Reads on, for a picture, until the question on screen shows its answers.
func _until_asked() -> void:
	for i in 40:
		await get_tree().create_timer(0.25).timeout
		if dialog.visible and not dialog.answers_ready():
			dialog.advance()
