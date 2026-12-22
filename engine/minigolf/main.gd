## Putt Dash's entry point: wires the holes and rules (game/), the ball's simulation (sim/) and
## the 3D world and screens (view/), and handles the pull-back gesture and the back button.
## Options after `--`: `--hole=<id>` plays a hole, `--autoplay` plays its reference shots,
## `--daily` today's round, `--courses`, `--map=<course>`, `--normal` (Normal's round, `--normal-card`
## its scorecard part played), `--ace` (Hole in one, `--ace-result` a run ended on its fourth hole),
## `--party`, `--table`,
## `--party-card` (a local-play scorecard half played), `--race-check` (an autoplayed round
## shared and pasted back with a friend's, printing the table), `--settings`, `--help-card`, `--about`, `--profile`
## (`--no-name` with no name yet), `--hole-result`, `--round-result`, `--round-intro` (today's round's card),
## `--twist=<name>` forces today's twist (with `--hole=`, that hole alone as today's round on it),
## `--locker`, `--unlocked` (a "New!" card over the menu), `--menu` (the menu even on a first launch),
## `--leave` (the question before today's round is left, or a Hole in one run with `--ace`), `--over-gold=<ticks>` (with `--hole-result`,
## how far from gold),
## `--challenge`, `--challenge-play` and `--challenge-result` (`--lost` for a lost one) with a demo
## friend's challenge,
## `--demo` fills today's table with made-up friends, `--aim=<angle>,<power>` shows the aim line
## (`--aim-pull=<0..1>` how far the camera pulls out for it, the game's own pull by default),
## `--ball=<x>,<z>` and `--ball-from=<x>,<z>` place the resting ball (`_place_ball`),
## `--mode=stress` (the biggest hole, eight ghosts, every effect; prints the frame time),
## `--look=day|dusk`, `--lang=es|en`, and LilloCapture's `--shot=<png> --after=<s>`.
extends Node3D

## Hints about the clock or its penalty, left out where no clock runs.
const CLOCK_HINTS := ["clock", "edge"]

var texts := MinigolfTexts.for_language(OS.get_locale_language())
var look: String = LilloSettings.read("look", "day")
var colours := MinigolfPalette.named(look)
var audio: LilloAudio
var world: MinigolfWorld
var camera: MinigolfCameraRig
var ball_view: MinigolfBallView
var ui: MinigolfUi
## The Android back button: from a course's map to the courses, from a hole of a course to its
## map, from any other screen to the menu, asked first when that throws a game away; on the menu it
## quits.
var back := LilloBack.new() \
	.when(func() -> bool: return ui.current == "leave", _stay) \
	.when(_would_lose_game, _ask_to_leave) \
	.when(func() -> bool: return ui.current == "map", _show_courses) \
	.when(func() -> bool: return ui.current == "hud" and mode == "course", func() -> void: _show_map(course)) \
	.when(func() -> bool: return ui.current != "menu", _show_menu)
var sim: MinigolfSim
var hole: MinigolfHole
var ghost: MinigolfGhost
## "course", "daily", "challenge", "party", "normal" or "ace".
var mode := "course"
var course := 0
var number := 1
var round_ids: Array = []
var round_index := 0
var round_results: Array = []
var party: MinigolfParty
## Normal's round under way, and Hole in one's run.
var normal: MinigolfNormalRound
var ace: MinigolfAceRun
## Hole in one's best run when this run began: the card's "New best!" is against it.
var ace_best_before := 0
## Normal's last hole set a new best round.
var normal_new_best := false
var playing := false
var aiming := false
## Whether the aim line is drawn, read from the settings once per drag.
var aim_line := true
## The finger is down during play (aiming or not); held still it pulls the camera out to look.
var pressed := false
var pressed_for := 0.0
var drag_start := Vector2.ZERO
var aim_shot := {}
var aim_step := 0
var autoplay := false
var auto_next := 0
var auto_wait := 0
var stress := false
var hint_left := ""
var _prev_ball := Vector3.ZERO
var _frames := 0
var _frame_time := 0.0
## What the name card was opened for: "share", "challenge", or "" from Settings.
var _after_profile := ""
var today := LilloDaily.today()
## Today's twist (MinigolfTwist), or the one `--twist=<name>` asks for.
var twist := MinigolfTwist.of_day(LilloDaily.today())
## The twist the hole being played is on: today's in the round, none elsewhere.
var playing_twist := MinigolfTwist.NONE
## What unlocks stand on (MinigolfProgress.stats) before today's round or a course's hole, to tell
## what it opened: on its card, or on the menu when it was left before that.
var _round_stats := {}
## The hole just holed set a new best time, and the best before it (0 when none).
var new_best := false
var best_before := 0
## The screen under the question about leaving.
var _asked_over := ""
## Bumped whenever a hole starts or play stops, so a timer from an earlier hole does nothing.
var run_id := 0
## Links opened while a hole was being played, acted on once the player leaves play.
var held_links := MinigolfHeldLinks.new()
## The friend's run being played against in "challenge" mode (a decoded code).
var challenge := {}
## The last hole finished: {hole, ticks, strokes, ghost}, what a challenge sends.
var last_run := {}


func _ready() -> void:
	if LilloCapture.rehost(self):
		return
	var args := OS.get_cmdline_user_args()
	if LilloArgs.has("--lang", args):
		texts = MinigolfTexts.for_language(LilloArgs.value("--lang", "", args))
	if LilloArgs.has("--look", args):
		look = LilloArgs.value("--look", "", args)
		colours = MinigolfPalette.named(look)
	if LilloArgs.has("--twist", args):
		MinigolfTwist.forced = MinigolfTwist.named(LilloArgs.value("--twist", "", args))
		twist = MinigolfTwist.of_day(today)
	autoplay = args.has("--autoplay") or args.has("--race-check")
	MinigolfProgress.tidy(today)
	audio = LilloAudio.new(_sounds())
	add_child(audio)
	audio.click_on_buttons("click")
	world = MinigolfWorld.new(colours)
	world.calm = LilloSettings.read("calm", false)
	add_child(world)
	camera = MinigolfCameraRig.new()
	camera.calm = world.calm
	add_child(camera)
	ball_view = MinigolfBallView.new(colours)
	add_child(ball_view)
	_wear()
	ui = MinigolfUi.new(colours, texts, audio)
	ui.stars_of = func(c: int, n: int) -> int: return MinigolfProgress.stars(c, n)
	ui.open_of = func(c: int, n: int) -> bool: return MinigolfProgress.hole_open(c, n)
	ui.course_open_of = func(c: int) -> bool: return MinigolfProgress.course_open(c)
	ui.settings_of = _settings_state
	ui.calm = world.calm
	add_child(ui)
	add_child(LilloCapture.new())
	_connect_ui()
	if not _self_check():
		push_error("share code round trip failed")
	if args.has("--demo"):
		for i in 4:
			var code := MinigolfDemo.friend_code(i, today, twist)
			MinigolfProgress.receive(MinigolfShareCode.read(code), code, today)
	_start_from(args)
	_check_link(true)


## A link the game was opened or brought back with: its codes are handled like a paste, or kept
## until the player is done when it comes in the middle of a hole. A link the game was opened
## with (`cold`) always acts: no round was under way.
func _check_link(cold := false) -> void:
	var link := LilloAndroid.new_link()
	var now := held_links.take(link, not cold and _busy())
	if now != "":
		_take_codes(now, false)
	elif link != "":
		ui.toast(texts.link_held)


## True while a hole is on (being played or holed with its result still to come)
## and between local-play turns, whose scorecard a link must not throw away.
func _busy() -> bool:
	return playing or ui.current in ["hud", "leave"] \
		or (ui.current == "party_turn" and party != null and not party.finished()) \
		or (ui.current == "ace_result" and ace != null and not ace.finished())


func _release_links() -> void:
	if not held_links.has_any() or _busy():
		return
	if ui.current == "unlocked":
		# Not over a New! card: try again once it is closed.
		get_tree().create_timer(0.5).timeout.connect(_release_links)
		return
	_take_codes(held_links.release(), false)


## Moves `today` and its twist to the clock's day, unless `holding` (MinigolfDaily.current). True
## when the day changed.
func _roll_day(holding := false) -> bool:
	var now := MinigolfDaily.current(today, LilloDaily.today(), holding)
	if now == today:
		return false
	today = now
	twist = MinigolfTwist.of_day(today)
	MinigolfProgress.tidy(today)
	return true


## A round of the kept day is on: being played, or its result on screen.
func _holding_day() -> bool:
	return _busy() or ui.current == "round_result"


func _start_from(args: PackedStringArray) -> void:
	for arg in args:
		if arg.begins_with("--hole="):
			var h := MinigolfCourses.by_id(arg.trim_prefix("--hole="))
			if h:
				mode = "course"
				if MinigolfTwist.forced >= 0:
					# `--twist=` with `--hole=`: that hole alone as today's round on that twist.
					mode = "daily"
					round_ids = [h.id]
					h = MinigolfTwist.hole(h.id, twist)
				_play(h)
				_place_ball(args)
				if args.has("--hole-result"):
					var over := int(LilloArgs.value("--over-gold", "-40", args))
					ui.show_hole_result(h.medals[0] + over, 2, h.medals, true, true, true, h.medals[0] + over + 24)
				for a in args:
					if a.begins_with("--aim="):
						var parts := a.trim_prefix("--aim=").split(",")
						_show_static_aim(float(parts[0]), float(parts[1]))
				return
		if arg.begins_with("--map="):
			ui.show_courses()
			_show_map(int(arg.trim_prefix("--map=")))
			return
		if arg == "--mode=stress":
			_stress()
			return
	if args.has("--challenge") or args.has("--challenge-play") or args.has("--challenge-result"):
		# A demo friend's challenge on Coast's fourth hole, to see it without a phone.
		var on := MinigolfCourses.hole(1, 4)
		var played := MinigolfDemo.play(on, on.solution, 60)
		var code := MinigolfShareCode.encode({"day": today, "id": 7, "name": "Paco", "avatar": 2, "ball": 3,
			"kind": MinigolfShareCode.KIND_CHALLENGE, "holes": [{"hole": on.id, "ticks": played.ticks,
			"strokes": played.strokes, "ghost": played.ghost}]})
		_take_codes(MinigolfShareCode.link(code), false)
		if args.has("--challenge"):
			return
		if args.has("--challenge-play"):
			_play(on)
			return
		if args.has("--challenge-result"):
			ui.show_challenge_result(played.ticks + (90 if args.has("--lost") else -25), played.ticks, "Paco")
		return
	if args.has("--race-check") or args.has("--daily"):
		_begin_daily(false)
	elif args.has("--leave"):
		if args.has("--ace"):
			_start_ace()
			ace.record(true)
		else:
			_begin_daily(false)
			sim.strokes = 1
		_ask_to_leave()
	elif args.has("--round-intro"):
		_start_daily()
	elif args.has("--locker"):
		_show_menu()
		_show_locker()
	elif args.has("--unlocked"):
		# The card a new trail gets, over the menu (the menu then wears the gear's dot).
		LilloSettings.write("locker_news", true)
		_show_menu()
		ui.show_unlocked("trail", 3, int(MinigolfProgress.profile().colour), "menu")
	elif args.has("--courses"):
		_show_courses()
	elif args.has("--normal-card"):
		# A finished round's scorecard.
		_show_menu()
		mode = "normal"
		normal = MinigolfNormalRound.new([2, 3, 2, 2, 4, 3, 1, 2, 3, 2, 2, 3, 2, 2, 1, 2, 4, 2])
		ui.show_normal_card(normal, 41, false)
	elif args.has("--normal"):
		_start_normal()
	elif args.has("--ace-result"):
		_show_menu()
		mode = "ace"
		ace = MinigolfAceRun.new()
		for made in [true, true, true, false]:
			ace.record(made)
		ui.show_ace_result(ace, 5, false)
	elif args.has("--ace"):
		_start_ace()
	elif args.has("--party"):
		_show_party()
	elif args.has("--table"):
		_show_table()
	elif args.has("--settings"):
		_show_menu()
		ui.show_settings()
	elif args.has("--help-card"):
		_show_menu()
		ui.show_help()
	elif args.has("--about"):
		_show_menu()
		ui.show_about()
	elif args.has("--profile"):
		_show_menu()
		ui.show_profile("" if args.has("--no-name") else "Lola", 0, 1)
	elif args.has("--party-card"):
		# With --strokes: a finished round without the clock, two players sharing the best total.
		var strokes_only := args.has("--strokes")
		party = MinigolfParty.new(["Lola", "Paco", "Abuela Mari", "Iker"], MinigolfDaily.round_of(today), strokes_only)
		var turns := [[260, 2], [310, 2], [420, 3], [290, 2], [240, 1], [500, 4], [380, 3], [270, 2]]
		if strokes_only:
			turns += [[300, 3], [350, 3], [330, 3], [400, 2]]
		for t in turns:
			party.record(t[0], t[1])
		mode = "party"
		world.build(MinigolfCourses.by_id(party.current_hole()))
		camera.frame(world.hole)
		ui.show_party_turn(party)
	elif args.has("--round-result"):
		_demo_round_result()
	elif MinigolfProgress.first_launch() and not args.has("--menu"):
		# The first launch is the first hole: no menus before playing.
		MinigolfProgress.mark_welcomed()
		mode = "course"
		_play(MinigolfCourses.hole(0, 1))
	else:
		_show_menu()


func _sounds() -> Dictionary:
	return LilloAudio.load_effects(["click", "putt", "rail", "bumper", "tick", "cup", "lip", "splash", "land", "medal", "fanfare"])


func _music(name: String) -> void:
	audio.music(LilloAudio.looping(load("res://assets/sounds/music_%s.wav" % name)))


func _connect_ui() -> void:
	ui.today_picked.connect(_start_daily)
	ui.courses_picked.connect(_show_courses)
	ui.course_picked.connect(_show_map)
	ui.hole_picked.connect(func(c: int, n: int) -> void:
		mode = "course"
		_play(MinigolfCourses.hole(c, n)))
	ui.normal_picked.connect(_pick_normal)
	ui.normal_resumed.connect(_start_normal)
	ui.normal_restarted.connect(_new_normal)
	ui.ace_picked.connect(_start_ace)
	ui.party_picked.connect(_show_party)
	ui.party_started.connect(_start_party)
	ui.turn_started.connect(func() -> void: _play(MinigolfCourses.by_id(party.current_hole())))
	ui.table_picked.connect(_show_table)
	ui.paste_picked.connect(_paste)
	ui.share_picked.connect(_share)
	ui.challenge_picked.connect(_send_challenge)
	ui.challenge_started.connect(func() -> void: _play(MinigolfCourses.by_id(challenge.holes[0].hole)))
	ui.next_picked.connect(_next_hole)
	ui.again_picked.connect(_again)
	ui.map_picked.connect(func() -> void: _show_map(hole.course))
	ui.menu_picked.connect(func() -> void: _ask_to_leave() if _would_lose_game() else _show_menu())
	ui.stayed.connect(_stay)
	ui.left.connect(func() -> void:
		get_tree().paused = false
		_show_menu())
	ui.normal_shared.connect(func() -> void: _send(texts.normal_share % [normal.total(),
		MinigolfNormalRound.to_par_text(normal.to_par(), texts.language), normal.marks()]))
	ui.profile_saved.connect(_save_profile)
	ui.profile_closed.connect(_leave_profile)
	ui.locker_saved.connect(_save_locker)
	ui.unlock_worn.connect(_wear_unlocked)
	ui.round_started.connect(func() -> void: _begin_daily())
	ui.setting_toggled.connect(_toggle)


func _settings_state() -> Dictionary:
	return {"sound": audio.sound_on, "music": audio.music_on, "vibration": audio.vibration_on,
		"calm": LilloSettings.read("calm", false), "aim": LilloSettings.read("aim", true), "look": look}


# --- Screens ------------------------------------------------------------------------------

func _show_menu() -> void:
	_stop()
	_roll_day()
	_music("menu")
	_backdrop()
	ui.today_twist = twist
	# A round or a hole left before its card: what it unlocked is news before the menu draws its gear's dot.
	var found := MinigolfProgress.unlocks_since(_round_stats) if not _round_stats.is_empty() else []
	_round_stats = {}
	ui.locker_news = MinigolfProgress.locker_news()
	var own := MinigolfShareCode.read(MinigolfProgress.official_code(today))
	var ticks := MinigolfShareCode.total(own) if not own.is_empty() else 0
	var on_hole := MinigolfProgress.normal_round()
	ui.show_menu(ticks, MinigolfProgress.table(today).size(), audio.sound_on,
		on_hole.index() + 1 if on_hole.index() > 0 or MinigolfProgress.normal_strokes() > 0 else 0, MinigolfProgress.ace_best(),
		MinigolfProgress.streak(today))
	_show_unlock(found, "menu", 0.0)


## Today's first hole behind the screens, when nothing has been drawn yet.
func _backdrop() -> void:
	if world.hole == null:
		world.build(MinigolfCourses.by_id(MinigolfDaily.round_of(today)[0]), _world_rules())
		camera.frame(world.hole)


func _show_courses() -> void:
	_stop()
	_backdrop()
	ui.show_courses()


func _show_map(c: int) -> void:
	_stop()
	_backdrop()
	course = c
	ui.show_map(c)


func _show_party() -> void:
	_stop()
	_backdrop()
	_roll_day()
	ui.today_twist = twist
	var names: Array = LilloSettings.read("party_names", [])
	ui.show_party_setup(names, LilloSettings.read("party_strokes", false))


func _show_table() -> void:
	_stop()
	_backdrop()
	ui.show_table(MinigolfProgress.standings(today), MinigolfProgress.standings(today - 1),
		MinigolfProgress.official_code(today) != "")


## True when leaving now throws away something played: local play's scorecard, today's round or a run
## of Hole in one with a hole made, which start over. Normal keeps its round, and the other modes
## play one hole at a time.
func _would_lose_game() -> bool:
	if mode == "party" and party != null and ui.current in ["hud", "party_turn"]:
		var begun: bool = not party.results[0].is_empty() or (ui.current == "hud" and sim.strokes > 0)
		return begun and not party.finished()
	if mode == "ace" and ace != null and ui.current in ["hud", "ace_result"]:
		return ace.holed > 0 and not ace.finished()
	return mode == "daily" and ui.current == "hud" and (round_index > 0 or sim.strokes > 0)


## The game waits, ball and clock included, while the question is up.
func _ask_to_leave() -> void:
	_asked_over = ui.current
	aiming = false
	pressed = false
	ball_view.hide_aim()
	get_tree().paused = true
	ui.show_leave({"party": "party", "ace": "ace"}.get(mode, "round"))


func _stay() -> void:
	get_tree().paused = false
	ui.show_screen(_asked_over)


func _stop() -> void:
	run_id += 1
	playing = false
	aiming = false
	pressed = false
	_after_profile = ""
	ball_view.hide_aim()
	if held_links.has_any():
		_release_links.call_deferred()
	if world.colours != colours:
		_world_look(false)
		if world.hole:
			world.build(world.hole, _world_rules())
	if world.hole:
		camera.frame(world.hole)


# --- Playing a hole -----------------------------------------------------------------------

## Today's round starts on its card: the three holes and the day's twist.
func _start_daily() -> void:
	_stop()
	_roll_day()
	mode = "daily"
	round_ids = MinigolfDaily.round_of(today)
	playing_twist = twist
	_world_look(twist == MinigolfTwist.NIGHT)
	world.build(MinigolfTwist.hole(round_ids[0], twist), _world_rules())
	camera.frame(world.hole)
	ui.show_round_intro(round_ids, twist)


## Today's round from its card. A card drawn on another day (left open past midnight, or the day
## rolled while it showed) is drawn again with today's round instead. `from_card` false starts
## the round with no card (`--daily`, `--race-check`).
func _begin_daily(from_card := true) -> void:
	_roll_day()
	if from_card and not MinigolfDaily.is_round_of(round_ids, playing_twist, today):
		_start_daily()
		return
	mode = "daily"
	round_ids = MinigolfDaily.round_of(today)
	playing_twist = twist
	round_index = 0
	round_results = []
	_round_stats = MinigolfProgress.stats()
	_play(MinigolfTwist.hole(round_ids[0], twist))


## The world drawn at night (the twist) or in the player's look.
func _world_look(night: bool) -> void:
	var wanted := MinigolfPalette.night() if night else colours
	if world.colours != wanted:
		world.set_palette(wanted, false)
	ball_view.set_night(night)


## What the world draws besides the hole: the cup's size and the player's flag.
func _world_rules() -> Dictionary:
	return {"cup_radius": float(MinigolfTwist.rules(playing_twist).get("cup_radius", MinigolfSim.CUP_RADIUS)),
		"flag": int(MinigolfProgress.profile().flag), "icy": playing_twist == MinigolfTwist.ICY}


## Normal from the menu: a card to carry on or start again when a round is under way, else the
## first hole.
func _pick_normal() -> void:
	var under_way := MinigolfProgress.normal_round()
	if under_way.index() > 0 or MinigolfProgress.normal_strokes() > 0:
		_stop()
		ui.show_normal_start(under_way.index() + 1)
	else:
		_start_normal()


## Normal: the round under way from its next hole (with the strokes already played on it), or a
## new one.
func _start_normal() -> void:
	_stop()
	normal = MinigolfProgress.normal_round()
	mode = "normal"
	_play(normal.current_hole())
	sim.strokes = MinigolfProgress.normal_strokes()
	var lies: Array = MinigolfProgress.normal_ball()
	if lies.size() == 3 and sim.strokes > 0:
		sim.position = Vector3(lies[0], lies[1], lies[2])
		sim.last_rest = sim.position
		_prev_ball = sim.position
		camera.chase(hole, sim.position)
		ball_view.show_ball(sim.position, false, 0.0)
	# Left after the last stroke and before it came to rest: the hole is over at the limit.
	if MinigolfNormalRound.out_of_strokes(sim.strokes):
		_missed()


## A new Normal round, the one under way dropped.
func _new_normal() -> void:
	MinigolfProgress.drop_normal_round()
	_start_normal()


## Hole in one from the bottom of the ladder.
func _start_ace() -> void:
	_stop()
	ace = MinigolfAceRun.new()
	ace_best_before = MinigolfProgress.ace_best()
	mode = "ace"
	_play(ace.current_hole())


## "Again" on a result card: a new Normal round or Hole in one run, else the same hole.
func _again() -> void:
	if mode == "normal":
		_new_normal()
	elif mode == "ace":
		_start_ace()
	else:
		_play(hole)


func _start_party(names: Array, use_today: bool, strokes_only := false) -> void:
	LilloSettings.write("party_names", names)
	LilloSettings.write("party_strokes", strokes_only)
	var ids: Array = MinigolfDaily.round_of(today) if use_today else []
	if not use_today:
		for n in MinigolfCourses.hole_count(0):
			ids.append(MinigolfCourses.hole(0, n + 1).id)
	party = MinigolfParty.new(names, ids, strokes_only)
	mode = "party"
	ui.show_party_turn(party)


func _play(on_hole: MinigolfHole) -> void:
	run_id += 1
	pressed = false
	aiming = false
	hole = on_hole
	course = hole.course
	number = hole.number
	playing_twist = twist if mode == "daily" else MinigolfTwist.NONE
	_world_look(playing_twist == MinigolfTwist.NIGHT)
	sim = MinigolfSim.new(hole, MinigolfTwist.rules(playing_twist))
	ghost = MinigolfGhost.new()
	world.build(hole, _world_rules())
	camera.chase(hole, sim.position)
	_prev_ball = sim.position
	ball_view.hole = hole
	ball_view.show_ball(sim.position, false, 0.0)
	var racing: Array = []
	if mode == "daily":
		racing = MinigolfProgress.ghosts(today, hole.id)
	elif mode == "course":
		var own := MinigolfProgress.best_ghost(hole.id)
		if own:
			var me := MinigolfProgress.profile()
			racing = [{"name": texts.best_ghost, "avatar": me.avatar, "ball": me.ball, "trail": me.trail, "ghost": own}]
	elif mode == "challenge":
		racing = [{"name": challenge.name, "avatar": challenge.avatar, "ball": challenge.ball, "trail": challenge.trail,
			"ghost": challenge.holes[0].ghost}]
	ball_view.set_ghosts(racing, MinigolfUi.FONT)
	auto_next = 0
	auto_wait = 0
	_music("play")
	var label := "%s · %s" % [texts.hole % hole.number, hole.name_in(texts.language)]
	if mode == "daily":
		label = "%s · %s" % [texts.hole_of % [round_index + 1, round_ids.size()], hole.name_in(texts.language)]
	elif mode == "challenge":
		label = "%s · %s" % [texts.challenge_of % [challenge.name, MinigolfScore.time(challenge.holes[0].ticks, texts.language)],
			hole.name_in(texts.language)]
	elif mode == "party":
		label = "%s · %s" % [texts.turn % party.players[party.current_player()], texts.hole_of % [party.hole_index + 1, party.holes.size()]]
	elif mode == "normal":
		label = "%s · %s" % [texts.hole_of % [normal.index() + 1, MinigolfNormalRound.hole_ids().size()], hole.name_in(texts.language)]
	elif mode == "ace":
		label = "%s · %s" % [texts.ace_of % [ace.holed + 1, MinigolfAceRun.length()], hole.name_in(texts.language)]
	var note := ""
	if mode == "normal":
		note = texts.par % hole.par
	elif mode == "ace":
		note = texts.one_putt
	ui.show_hud(label, not _clocked(), playing_twist, note)
	ui.set_clock(0, 0)
	hint_left = texts.hints.get(hole.hint, "") if hole.hint != "" else ""
	if not _clocked() and hole.hint in CLOCK_HINTS:
		hint_left = ""
	if mode == "ace" and ace.holed == 0:
		hint_left = texts.ace_hint
	world.show_tick(0)
	# The clock waits for the first putt, so play starts as the hole shows.
	playing = true
	ui.set_hint(hint_left)


## True in the modes played against the clock.
func _clocked() -> bool:
	return mode != "normal" and mode != "ace" and not _counting_strokes()


## True where strokes are the score: Normal, and local play with the clock off. Both end a hole
## after MinigolfCourses.MAX_STROKES strokes, scored one more.
func _counting_strokes() -> bool:
	return mode == "normal" or (mode == "party" and party != null and party.strokes_only)


## True when the ball may be shot: it is ready, and the mode allows another stroke (Hole in one one,
## Normal up to its limit).
func _can_shoot() -> bool:
	if sim == null or not sim.ready():
		return false
	if mode == "ace":
		return sim.strokes == 0
	if _counting_strokes():
		return not MinigolfNormalRound.out_of_strokes(sim.strokes)
	return true


func _physics_process(_delta: float) -> void:
	if not playing or sim == null:
		return
	if autoplay:
		_autoplay_step()
	_prev_ball = sim.position
	ghost.follow(sim)
	for e in sim.step():
		_on_event(e)
		if not playing:
			return
	world.show_tick(sim.tick)
	# On the player's clock, their own penalties included: who is ahead on the hole is ahead on time.
	ball_view.show_ghosts(sim.clock())
	ui.set_clock(sim.clock(), sim.strokes, _clocked() and MinigolfScore.medal_slipping(sim.clock(), hole.medals))
	if sim.holed:
		playing = false
		ui.still_clock()
		ghost.record(sim.position)
		_record_hole()
		_keep_result(true)
		var run := run_id
		get_tree().create_timer(0.9, false).timeout.connect(func() -> void:
			if run == run_id:
				_hole_done())


func _autoplay_step() -> void:
	if auto_next >= hole.solution.size() or not sim.ready():
		return
	var shot: Array = hole.solution[auto_next]
	# The same timing as MinigolfSim.replay, so movers are where the reference run met them.
	if auto_wait < (int(shot[2]) if shot.size() > 2 else 0):
		auto_wait += 1
		return
	sim.shoot(float(shot[0]), float(shot[1]))
	_putt_puff(float(shot[1]))
	audio.play("putt", 0.8 + float(shot[1]) * 0.5)
	auto_next += 1
	auto_wait = 0


func _on_event(e: Dictionary) -> void:
	match e.type:
		"rail", "wall":
			var speed: float = e.speed
			if speed > 0.6:
				audio.play("rail", 0.9 + minf(speed, 8.0) * 0.04, linear_to_db(clampf(speed / 6.0, 0.15, 1.0)))
				if speed > 2.0:
					ball_view.puff(sim.position, colours.dust, clampf(speed / 8.0, 0.0, 1.0))
				if speed > 3.0:
					audio.buzz(15)
					ball_view.squash(0.5)
		"mover":
			audio.play("rail", 0.7)
		"bumper":
			audio.play("bumper")
			audio.buzz(20)
		"lip":
			audio.play("lip")
			world.rattle()
		"land":
			if e.speed > 1.0:
				audio.play("land")
				ball_view.squash(minf(e.speed / 4.0, 1.0))
				ball_view.puff(sim.position - Vector3(0, MinigolfSim.RADIUS, 0), colours.dust, minf(e.speed / 4.0, 1.0))
		"off":
			audio.play("splash")
			audio.buzz(60)
			if mode == "ace" or (_counting_strokes() and MinigolfNormalRound.out_of_strokes(sim.strokes)):
				_missed()
			elif _clocked():
				ui.toast(texts.penalty)
		"rest", "stalled":
			if mode == "ace" and sim.strokes > 0:
				_missed()
			elif _counting_strokes() and MinigolfNormalRound.out_of_strokes(sim.strokes):
				_missed()
			elif mode == "normal":
				MinigolfProgress.keep_normal_ball(sim.position)
		"holed":
			audio.play("cup")
			audio.buzz(40)
			LilloBurst.spawn(world, hole.to_world(hole.cup) + Vector3(0, 0.3, 0), colours.gold, 1.2)
			world.celebrate()
			# On the hole itself, before the result card covers the cup.
			var medal := MinigolfScore.medal(sim.clock(), hole.medals)
			if mode == "course" and medal != MinigolfScore.Medal.NONE:
				ball_view.confetti(hole.to_world(hole.cup) + Vector3(0, 0.1, 0),
					[MinigolfPalette.medal_colour(colours, medal), colours.accent, colours.button, Color.WHITE])


func _process(delta: float) -> void:
	if sim == null:
		return
	var f := Engine.get_physics_interpolation_fraction()
	var shown := _prev_ball.lerp(sim.position, f) if playing else sim.position
	ball_view.show_ball(shown, playing and _can_shoot() and not aiming, delta)
	if pressed:
		pressed_for += delta
	var drawing: bool = aiming and not aim_shot.is_empty() and not aim_shot.cancelled
	camera.follow(shown, delta, aiming, playing and sim.ready(), pressed and not drawing and pressed_for > 0.3)
	if drawing:
		_show_aim_line()
	if stress:
		_frames += 1
		_frame_time += delta
		if _frames % 120 == 0:
			print("stress: %.2f ms a frame over the last %d frames" % [_frame_time * 1000.0 / 120.0, 120])
			_frame_time = 0.0


func _hole_done() -> void:
	var ticks := sim.clock()
	last_run = {"hole": hole.id, "ticks": ticks, "strokes": sim.strokes, "ghost": ghost}
	match mode:
		"course":
			_medal_sound(MinigolfScore.medal(ticks, hole.medals))
			ui.show_hole_result(ticks, sim.strokes, hole.medals, new_best, number < MinigolfCourses.hole_count(course), true, best_before)
			_reveal_unlocks(_round_stats, "hole_result")
			_round_stats = {}
		"challenge":
			var theirs: int = challenge.holes[0].ticks
			_medal_sound(MinigolfScore.Medal.GOLD if ticks < theirs else MinigolfScore.Medal.NONE)
			ui.show_challenge_result(ticks, theirs, challenge.name)
		"normal":
			_normal_done(true)
		"ace":
			_ace_done()
		"daily":
			round_results.append({"hole": hole.id, "ticks": ticks, "strokes": sim.strokes, "ghost": ghost})
			round_index += 1
			if round_index < round_ids.size():
				_play(MinigolfTwist.hole(round_ids[round_index], twist))
			else:
				_finish_round()
		"party":
			party.record(ticks, sim.strokes)
			audio.play("medal")
			ui.show_party_turn(party)


## The ball came to rest outside the cup with no stroke left (the limit of Normal and of local play
## without the clock, Hole in one's single putt), or fell off in Hole in one: the hole ends there, after a beat to see it.
func _missed() -> void:
	playing = false
	ui.still_clock()
	_keep_result(false)
	var run := run_id
	get_tree().create_timer(0.9, false).timeout.connect(func() -> void:
		if run != run_id:
			return
		if mode == "normal":
			_normal_done(false)
		elif mode == "party":
			party.record(sim.clock(), MinigolfNormalRound.score(sim.strokes, false))
			audio.play("lip")
			ui.show_party_turn(party)
			ui.toast(texts.out_of_strokes)
		else:
			_ace_done())


## The one place a finished hole is recorded, as the ball drops, so leaving during the beat before
## its card keeps the time; record_hole decides what each mode may change.
func _record_hole() -> void:
	if mode == "course" and _round_stats.is_empty():
		_round_stats = MinigolfProgress.stats()
	best_before = MinigolfProgress.best(hole.id)
	new_best = MinigolfProgress.record_hole(mode, hole.id, sim.clock(), playing_twist, LilloSettings.PATH, ghost)


## Keeps the hole's outcome in Normal and Hole in one the moment it is decided, so leaving during
## the beat before its card loses nothing: Normal's score with the round, Hole in one's run and best.
func _keep_result(holed: bool) -> void:
	if mode == "normal":
		normal.record(MinigolfNormalRound.score(sim.strokes, holed))
		normal_new_best = MinigolfProgress.save_normal_round(normal)
	elif mode == "ace":
		ace.record(holed and sim.strokes == 1)
		MinigolfProgress.record_ace(ace.holed)


## A stroke played in Normal is kept at once, so leaving a hole and coming back keeps its strokes.
func _stroke_taken() -> void:
	if mode == "normal":
		MinigolfProgress.keep_normal_strokes(sim.strokes)
		# Left while it rolls, the ball comes back to where it was putted from.
		MinigolfProgress.keep_normal_ball(sim.last_rest)


## Normal's hole card (the scorecard after the 18th).
func _normal_done(holed: bool) -> void:
	audio.play("medal" if holed else "lip")
	if normal.finished():
		audio.play("fanfare")
		ui.show_normal_card(normal, MinigolfProgress.normal_best(), normal_new_best)
	else:
		ui.show_normal_hole(hole, sim.strokes, holed, normal)


## Hole in one's card: up the ladder, or the run's end against the best run before it.
func _ace_done() -> void:
	var new_best := ace.finished() and ace.holed > ace_best_before
	if ace.perfect():
		audio.play("fanfare")
		LilloFx.confetti(ui.root, [colours.gold, colours.accent, colours.button, Color.WHITE])
	elif ace.over:
		audio.play("lip")
	else:
		audio.play("medal")
	ui.show_ace_result(ace, MinigolfProgress.ace_best(), new_best)


## A puff of grass dust where the ball is struck, bigger for a harder putt.
func _putt_puff(power: float) -> void:
	ball_view.puff(sim.position - Vector3(0, MinigolfSim.RADIUS * 0.8, 0), colours.dust, clampf(power, 0.3, 1.0))


func _medal_sound(medal: MinigolfScore.Medal) -> void:
	audio.play("fanfare" if medal == MinigolfScore.Medal.GOLD else "medal")
	if medal == MinigolfScore.Medal.GOLD:
		LilloFx.confetti(ui.root, [colours.gold, colours.accent, colours.button, Color.WHITE])


func _next_hole() -> void:
	if mode == "normal":
		_start_normal()
		return
	if mode == "ace":
		_play(ace.current_hole())
		return
	if number < MinigolfCourses.hole_count(course):
		_play(MinigolfCourses.hole(course, number + 1))
	else:
		_show_map(course)


func _finish_round() -> void:
	var code := MinigolfShareCode.encode(MinigolfProgress.dressed({"day": today, "id": MinigolfProgress.player_id(),
		"twist": twist, "holes": round_results}))
	var official := MinigolfProgress.keep_official(today, code)
	var total := MinigolfShareCode.total({"holes": round_results})
	audio.play("fanfare")
	LilloFx.confetti(ui.root, [colours.gold, colours.accent, colours.button, Color.WHITE])
	ui.show_round_result(total, round_results, official, twist)
	if OS.get_cmdline_user_args().has("--race-check"):
		_race_check()
	elif not _round_stats.is_empty():
		_reveal_unlocks(_round_stats, "round_result")
	_round_stats = {}


## `--race-check`: after an autoplayed round, shares it and pastes it back plus a friend's code
## through the real clipboard, printing what each step left.
func _race_check() -> void:
	if MinigolfProgress.profile().name == "":
		MinigolfProgress.save_profile("Check", 1, 2)
	_share()
	var shared := DisplayServer.clipboard_get()
	var own := MinigolfShareCode.find_codes(shared)
	print("race-check: shared %d chars, %d code(s); own code decodes: %s" % [shared.length(), own.size(),
		not MinigolfShareCode.read(own[0]).is_empty() if own.size() > 0 else false])
	DisplayServer.clipboard_set(shared + "\n" + MinigolfDemo.friend_code(1, today))
	_paste()
	var rows := MinigolfProgress.standings(today)
	print("race-check: table %s" % [rows.map(func(r: Dictionary) -> String:
		return "%s%s %s" % [r.name, " (me)" if r.me else "", MinigolfScore.time(int(r.total), texts.language)])])
	print("race-check: ghosts on %s: %d" % [round_ids[0], MinigolfProgress.ghosts(today, round_ids[0]).size()])


func _demo_round_result() -> void:
	round_results = []
	for id in MinigolfDaily.round_of(today):
		var h := MinigolfCourses.by_id(id)
		var run := MinigolfDemo.play(h, h.solution, 50)
		round_results.append({"hole": id, "ticks": run.ticks, "strokes": run.strokes, "ghost": run.ghost})
	playing_twist = twist
	_world_look(twist == MinigolfTwist.NIGHT)
	world.build(MinigolfTwist.hole(round_results[2].hole, twist), _world_rules())
	camera.frame(world.hole)
	ui.show_round_result(MinigolfShareCode.total({"holes": round_results}), round_results, true, twist)


# --- Sharing ------------------------------------------------------------------------------

func _share() -> void:
	var me := MinigolfProgress.profile()
	if me.name == "":
		_after_profile = "share"
		ui.show_profile("", me.avatar, me.colour)
		return
	var code := MinigolfProgress.official_code(today)
	if code == "":
		return
	var run := MinigolfShareCode.read(code)
	if run.is_empty():
		return
	# The code was made before the name was asked: the shared one carries the name, face and
	# cosmetics as they are now.
	run = MinigolfProgress.dressed(run)
	code = MinigolfShareCode.encode(run)
	var medals := MinigolfTwist.share_marks(run.holes, int(run.twist))
	var date := Time.get_date_dict_from_unix_time(int(run.day) * 86400)
	var month: String = texts.months[date.month - 1]
	var when := "%s %d" % [month, date.day] if texts.language == "en" else "%d %s" % [date.day, month]
	if int(run.twist) != MinigolfTwist.NONE:
		when += " (%s)" % texts.twists[MinigolfTwist.NAMES[run.twist]].name
	var text: String = texts.share_text % [when, me.name, MinigolfScore.time(MinigolfShareCode.total(run), texts.language), medals,
		MinigolfShareCode.link(code)]
	_send(text)


## The share sheet with `text`; off Android, or when it cannot open, the clipboard.
func _send(text: String) -> void:
	if OS.get_cmdline_user_args().has("--race-check") or not LilloAndroid.share_text(text, texts.share):
		DisplayServer.clipboard_set(text)
		ui.toast(texts.copied)


## Sends the hole just finished as a challenge: its time, strokes and ghost.
func _send_challenge() -> void:
	var me := MinigolfProgress.profile()
	if me.name == "":
		_after_profile = "challenge"
		ui.show_profile("", me.avatar, me.colour)
		return
	if last_run.is_empty():
		return
	var code := MinigolfShareCode.encode(MinigolfProgress.challenge_run(last_run, today))
	var on := MinigolfCourses.by_id(last_run.hole)
	_send(texts.challenge_text % [me.name, _where(on), MinigolfScore.time(last_run.ticks, texts.language),
		MinigolfShareCode.link(code)])


## "The jump (Coast 4)": a hole and where it is.
func _where(on: MinigolfHole) -> String:
	return "%s (%s %d)" % [on.name_in(texts.language), MinigolfCourses.course_name(on.course, texts.language), on.number]


func _paste() -> void:
	_take_codes(DisplayServer.clipboard_get(), true)


## Every code in `text`: each day's result joins the table, then the first challenge starts on its
## hole. `pasted` says it came from the paste button, which tells when nothing was found.
func _take_codes(text: String, pasted: bool) -> void:
	_roll_day(_holding_day())
	var codes := MinigolfShareCode.find_codes(text)
	if codes.is_empty():
		if pasted:
			ui.toast(texts.nothing_to_paste)
		return
	var said := ""
	var joined := false
	var challenged := {}
	for code in codes:
		var run := MinigolfShareCode.read(code)
		if int(run.get("kind", -1)) == MinigolfShareCode.KIND_CHALLENGE and run.id != MinigolfProgress.player_id():
			challenged = run if challenged.is_empty() else challenged
			continue
		var reason := MinigolfProgress.receive(run, code, today)
		joined = joined or reason == "ok"
		said = texts.received % run.name if reason == "ok" else texts.refused[reason]
	if said != "":
		ui.toast(said)
	if not challenged.is_empty():
		_start_challenge(challenged)
	elif joined or pasted:
		_show_table()


func _start_challenge(run: Dictionary) -> void:
	_stop()
	challenge = run
	mode = "challenge"
	var on := MinigolfCourses.by_id(run.holes[0].hole)
	world.build(on, _world_rules())
	camera.frame(world.hole)
	ui.show_challenge_intro(run.name, run.avatar, run.holes[0].ticks, _where(on))


func _save_profile(name: String, avatar: int, ball: int) -> void:
	MinigolfProgress.save_profile(name, avatar, ball)
	_wear()
	if _after_profile == "share":
		_after_profile = ""
		_share()
		_show_result("round_result")
	elif _after_profile == "challenge":
		_after_profile = ""
		_send_challenge()
		_show_result(_challenged_from())
	else:
		_show_menu()


## The name card closed without saving: back to the screen it was opened from, nothing sent.
func _leave_profile() -> void:
	var asked_for := _after_profile
	_after_profile = ""
	match asked_for:
		"share": _show_result("round_result")
		"challenge": _show_result(_challenged_from())
		_: ui.show_settings()


## The card a challenge is sent from.
func _challenged_from() -> String:
	return "challenge_result" if mode == "challenge" else "hole_result"


## The result card `name` again, the menu when it is gone.
func _show_result(name: String) -> void:
	ui.show_screen(name) if ui.screens.has(name) else _show_menu()


func _toggle(key: String) -> void:
	match key:
		"sound": audio.set_sound(not audio.sound_on)
		"music": audio.set_music(not audio.music_on)
		"vibration": audio.set_vibration(not audio.vibration_on)
		"calm":
			world.calm = not world.calm
			camera.calm = world.calm
			ui.calm = world.calm
			LilloSettings.write("calm", world.calm)
		"aim": LilloSettings.write("aim", not LilloSettings.read("aim", true))
		"look":
			look = "dusk" if look == "day" else "day"
			LilloSettings.write("look", look)
			colours = MinigolfPalette.named(look)
			world.set_palette(colours)
		"profile":
			var me := MinigolfProgress.profile()
			ui.show_profile(me.name, me.avatar, me.colour)
		"locker":
			_show_locker()


## The player's ball, trail and flag as the profile has them.
func _wear() -> void:
	var me := MinigolfProgress.profile()
	ball_view.wear(me.ball, me.trail)


## What can be worn, what is earned and the rule of what is not.
func _show_locker() -> void:
	MinigolfProgress.locker_seen()
	ui.locker_news = false
	var me := MinigolfProgress.profile()
	ui.show_locker(me, MinigolfProgress.stats())


## After a result: everything the results since `before` (a stats()) unlocked, each on its own
## card over screen `back`.
func _reveal_unlocks(before: Dictionary, back: String) -> void:
	_show_unlock(MinigolfProgress.unlocks_since(before), back, 1.6)


## `found` ([[kind, index]]) on cards over screen `back`, after `beat` seconds (so
## a result's time is seen first) unless the player has moved on by then.
func _show_unlock(found: Array, back: String, beat: float) -> void:
	if found.is_empty():
		return
	ui.locker_news = true
	var show := func() -> void: ui.show_unlocks(found, int(MinigolfProgress.profile().colour), back)
	if beat <= 0.0:
		show.call()
		return
	var run := run_id
	get_tree().create_timer(beat).timeout.connect(func() -> void:
		if run == run_id and ui.current == back:
			show.call())


## The ball and trail change at once; a new flag stands in the next cup built.
func _wear_unlocked(kind: String, index: int) -> void:
	MinigolfProgress.wear(kind, index)
	_wear()
	ui.next_unlock()


func _save_locker(pattern: int, trail: int, flag: int) -> void:
	MinigolfProgress.save_cosmetics(pattern, trail, flag)
	_wear()
	if world.hole:
		world.build(world.hole, _world_rules())
		camera.frame(world.hole)


func _self_check() -> bool:
	var g := MinigolfGhost.new()
	g.record(Vector3(1, 0.12, 1))
	var id: String = MinigolfDaily.round_of(today)[0]
	var code := MinigolfShareCode.encode({"day": today, "id": 7, "name": "a", "avatar": 0, "ball": 0,
		"holes": [{"hole": id, "ticks": 60, "strokes": 1, "ghost": g}]})
	return not MinigolfShareCode.read(code).is_empty()


# --- Input --------------------------------------------------------------------------------

func _unhandled_input(event: InputEvent) -> void:
	if not playing or sim == null or autoplay:
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		pressed = event.pressed
		pressed_for = 0.0
		if event.pressed and _can_shoot():
			aiming = true
			drag_start = event.position
			aim_line = LilloSettings.read("aim", true)
			aim_step = 0
			aim_shot = {}
		elif not event.pressed and aiming:
			aiming = false
			ball_view.hide_aim()
			# A touch Android takes away (a back swipe, the notification shade) is no shot.
			if not event.canceled and not aim_shot.is_empty() and not aim_shot.cancelled and _can_shoot():
				var angle := camera.world_angle(aim_shot.direction, sim.position)
				sim.shoot(angle, aim_shot.power)
				_stroke_taken()
				_putt_puff(aim_shot.power)
				audio.play("putt", 0.8 + aim_shot.power * 0.5)
				audio.buzz(20)
				hint_left = ""
				ui.set_hint("")
	elif event is InputEventMouseMotion and aiming:
		var size := get_viewport().get_visible_rect().size
		aim_shot = MinigolfShot.aim(drag_start, event.position, minf(size.x, size.y))
		if aim_shot.cancelled:
			ball_view.hide_aim()
			if hole.hint == "pull":
				ui.set_hint(texts.hints.cancel)
		else:
			_show_aim_line()
		if aim_shot.step > aim_step:
			audio.play("tick", 1.0 + aim_shot.step * 0.15)
			audio.buzz(12)
		aim_step = aim_shot.step


## The aim line for the drag so far, from the camera as it stands now (it eases while pulling
## out, and the shot on release reads the same camera).
func _show_aim_line() -> void:
	ball_view.show_aim(hole, sim.position, camera.world_angle(aim_shot.direction, sim.position), aim_shot.power, aim_line)


## `--ball=<x>,<z>` puts the resting ball there (metres), the camera arriving from
## `--ball-from=<x>,<z>` as it would in play: for screenshots of any moment of a hole.
func _place_ball(args: PackedStringArray) -> void:
	var at := Vector2.INF
	var from := Vector2.INF
	for arg in args:
		if arg.begins_with("--ball="):
			var parts := arg.trim_prefix("--ball=").split(",")
			at = Vector2(float(parts[0]), float(parts[1]))
		elif arg.begins_with("--ball-from="):
			var parts := arg.trim_prefix("--ball-from=").split(",")
			from = Vector2(float(parts[0]), float(parts[1]))
	if at == Vector2.INF:
		return
	var ground := func(p: Vector2) -> Vector3:
		var h := hole.height_at(p.x, p.y)
		return Vector3(p.x, hole.height_at(hole.to_world(hole.cup).x, hole.to_world(hole.cup).z) if is_nan(h) else h, p.y) \
			+ Vector3(0, MinigolfSim.RADIUS, 0)
	camera.chase(hole, ground.call(from if from != Vector2.INF else at))
	sim.position = ground.call(at)
	_prev_ball = sim.position


func _show_static_aim(angle: float, power: float) -> void:
	var pull := float(LilloArgs.value("--aim-pull", str(MinigolfCameraRig.AIM_PULL)))
	get_tree().create_timer(2.2).timeout.connect(func() -> void:
		camera.hold_pull(pull)
		ball_view.show_aim(hole, sim.position, angle, power, true))


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_RESUMED and ui != null:
		if _roll_day(_holding_day()) and ui.current == "menu":
			_show_menu()
		_check_link()
	back.handle(what)


# --- The stress run -----------------------------------------------------------------------

## The biggest hole with eight ghosts and the reference shots playing, printing the frame time.
func _stress() -> void:
	stress = true
	autoplay = true
	mode = "course"
	var biggest: MinigolfHole = null
	for h in MinigolfCourses.all_holes():
		if biggest == null or h.cells.size() > biggest.cells.size():
			biggest = h
	_play(biggest)
	var list := []
	for i in 8:
		var run := MinigolfDemo.play(biggest, biggest.solution, 20 + i * 15)
		list.append({"name": MinigolfDemo.FRIENDS[i][0], "ball": MinigolfDemo.FRIENDS[i][2], "trail": MinigolfDemo.FRIENDS[i][3], "ghost": run.ghost})
	ball_view.set_ghosts(list, MinigolfUi.FONT)
