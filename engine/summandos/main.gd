## Summandos' entry point: wires the run (game/), the 3D world and the screens (view/) together and
## handles input and the back button. Options after `--`: `--mode=play|stress` starts a run at
## once (stress is the 1,000-unit performance test, reachable only from here;
## `--difficulty=easy|normal|adult|expert --level=<n>` pick a level, `--autosteer` takes the better gate),
## `--endless` plays the endless run from `--level`, `--daily` today's daily level, `--paused` pauses any of
## these runs a moment after it starts, `--levels` opens the level map, `--cast` lines up the characters (store), `--about` the About card,
## `--settings` the Settings card, `--help-card` How to play, `--palette=sunset|night` and `--squad=<colour>` override the saved choices,
## `--soldier=<name>` draws the squad with one of SummandosSoldiers, a prototype reachable only from here,
## `--colours` opens the squad colour picker, `--leaders` the leaders, `--bosses` the bosses, `--practice`
## the practice card, `--result` a made-up result (`--lost` for a lost one, with `--daily` today's), and
## `--lang=es|en` overrides the phone's language, and LilloCapture's `--shot=<png> --after=<s>
## [--shot-size=WxH]` saves a screenshot and quits.
extends Node3D

const MODES := ["easy", "normal", "adult", "expert"]
## How long `--paused` lets the run go before pausing it, in seconds.
const PAUSED_AFTER := 2.0

var texts := SummandosTexts.for_language(OS.get_locale_language())
var theme_name := "night" if LilloSettings.read("night", false) else "sunset"
var squad_choice: String = LilloSettings.read("squad", "default")
var palette := SummandosPalette.named(theme_name, squad_choice)
var difficulty: SummandosLevel.Mode = LilloSettings.read("difficulty", SummandosLevel.Mode.EASY)
var level_number := 1
## The run in progress (or just over) is the endless one: level_number counts its levels.
var endless := false
## The run in progress (or just over) is the daily level; level_number is then its day.
var daily := false
## The run in progress (or just over) is practice; `practice_go` tells this go's levels from another's.
var practice := false
var practice_go := randi() & 0xFFFFFF
var practice_ops := SummandosLevel.Ops.TIMES
var practice_written := SummandosLevel.Written.NUMBERS
## The day the menu's daily line was last drawn for.
var _daily_shown := 0
## An endless run that has beaten the record so far (it is saved at every level won).
var endless_beat := false
## Seven quick taps on the menu's crossbowman open endless mode, like Android's developer options.
var secret := LilloSecretTaps.new()
var mode := "play"
var run: SummandosRun
var target_x := 0.0
var dragging := false
## True when run to take a screenshot: the frame rate stays off the picture.
var capturing := LilloArgs.has("--shot")
var autosteer := OS.get_cmdline_user_args().has("--autosteer")
var world: SummandosWorld
## One of SummandosSoldiers for the notebook look, or empty; set before entering the tree.
var soldier := LilloArgs.value("--soldier")
var ui: SummandosUi
var audio: LilloAudio
var levels := SummandosLevelsAhead.new()
## The level tapped on the map while it was still being made, 0 when none: it starts once it is there.
var waiting_level := 0
## What the last frame saw, to sound what changed: rows taken, soldiers, kills, thinking seconds,
## whether the boss has shown up.
var heard := {}
## The run being played is the first play of Recruit level 1, which teaches (SummandosTutorial).
var teaching := false
## The Android back button: on the pause card it carries on, during a run it pauses, after a run it
## leaves the result card, on About, the colours and the leaders it goes to Settings, on the level
## map, Settings, How to play, the bosses and practice to the menu; on the menu it quits.
var back := LilloBack.new()


func _exit_tree() -> void:
	levels.finish()


func _ready() -> void:
	if LilloCapture.rehost(self):
		return
	var args := OS.get_cmdline_user_args()
	if LilloArgs.has("--palette", args) or LilloArgs.has("--squad", args):
		theme_name = LilloArgs.value("--palette", theme_name, args)
		squad_choice = LilloArgs.value("--squad", squad_choice, args)
		palette = SummandosPalette.named(theme_name, squad_choice)
	var start := LilloArgs.value("--mode", "", args)
	if LilloArgs.has("--difficulty", args):
		difficulty = maxi(0, MODES.find(LilloArgs.value("--difficulty", "", args))) as SummandosLevel.Mode
	if LilloArgs.has("--lang", args):
		texts = SummandosTexts.for_language(LilloArgs.value("--lang", "", args))
	if SummandosSoldiers.exists(soldier):
		texts = SummandosTexts.on_paper(texts)
	level_number = int(LilloArgs.value("--level", str(level_number), args))
	audio = LilloAudio.new(_sounds())
	audio.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(audio)
	audio.click_on_buttons("click")
	var leader := LilloArgs.value("--leader", SummandosLeaders.worn(), args)
	world = SummandosWorld.new(palette, texts)
	world.leader_name = leader
	world.soldier_name = soldier
	add_child(world)
	var map := LilloLevelMap.new(SummandosLevel.LEVELS_PER_MODE,
		func(n: int) -> int: return SummandosProgress.stars(difficulty, n),
		func(n: int) -> bool: return SummandosProgress.unlocked(difficulty, n),
		{"tile": palette.squad, "tile_lip": palette.squad_dark, "tab": SummandosStationery.INK if SummandosSoldiers.exists(soldier) else Color(palette.outline, 0.7),
			"star": palette.weapon, "arrow": palette.squad, "arrow_lip": palette.squad_dark})
	ui = SummandosUi.new(palette, texts, map, SummandosPalette.swatches(theme_name), squad_choice, audio)
	ui.leader_name = leader
	ui.soldier_name = soldier
	ui.boss_of = func(number: int) -> Dictionary: return SummandosLevel.boss_look(difficulty, number)
	add_child(ui)
	add_child(LilloCapture.new())
	ui.mode_picked.connect(_open_levels)
	ui.endless_picked.connect(_pick_endless)
	ui.daily_picked.connect(_start_daily)
	var midnight_watch := Timer.new()
	midnight_watch.wait_time = 30.0
	midnight_watch.autostart = true
	midnight_watch.timeout.connect(_refresh_daily)
	add_child(midnight_watch)
	ui.hero_tapped.connect(_tap_hero)
	ui.level_picked.connect(_pick_level)
	ui.night_toggled.connect(_toggle_night)
	ui.squad_picked.connect(_pick_squad)
	ui.leader_picked.connect(_pick_leader)
	ui.practice_changed.connect(_prepare_practice)
	ui.practice_picked.connect(_start_practice)
	ui.share_picked.connect(_share_daily)
	ui.next_picked.connect(func() -> void: _start("play", level_number + 1))
	ui.again_picked.connect(_again)
	ui.levels_picked.connect(_leave_result)
	ui.menu_picked.connect(_show_menu)
	ui.pause_picked.connect(_pause)
	ui.resume_picked.connect(_resume)
	back.when(func() -> bool: return run != null and get_tree().paused, _resume) \
		.when(func() -> bool: return run != null and run.state == SummandosRun.State.RUNNING, _pause) \
		.when(func() -> bool: return run != null, _leave_result) \
		.when(func() -> bool: return ui.about.visible or ui.swatches.visible or ui.leaders.visible,
			func() -> void: ui.show_screen("settings")) \
		.when(func() -> bool: return ui.level_map.visible or ui.settings.visible or ui.help.visible \
			or ui.bosses.visible or ui.practice.visible, _show_menu)
	ui.show_boss(_next_boss())
	if args.has("--result"):
		_demo_result(args)
	elif args.has("--endless") or args.has("--daily") or start != "":
		if args.has("--endless"):
			_start_endless(level_number)
		elif args.has("--daily"):
			_start_daily()
		else:
			_start(start, level_number)
		if args.has("--paused"):
			get_tree().create_timer(PAUSED_AFTER).timeout.connect(_pause)
	elif args.has("--levels"):
		_open_levels(-1)
	elif args.has("--about"):
		ui.show_screen("about")
	elif args.has("--colours"):
		ui.show_screen("colours")
	elif args.has("--leaders"):
		ui.show_leaders()
	elif args.has("--bosses"):
		ui.show_bosses()
	elif args.has("--practice"):
		ui.show_practice()
	elif args.has("--settings"):
		ui.show_screen("settings")
	elif args.has("--help-card"):
		ui.show_screen("help")
	elif args.has("--cast"):
		var bosses := []
		for number in [5, 10, 15, 20]:
			bosses.append(SummandosLevel.boss_look(SummandosLevel.Mode.EASY, number))
		ui.show_cast([palette.squad, SummandosPalette.named(theme_name, "orange").squad,
			SummandosPalette.named(theme_name, "sky").squad], bosses)
	else:
		_show_menu()


## Every effect in assets/sounds, and the two music loops.
func _sounds() -> Dictionary:
	return LilloAudio.load_effects(["click", "gate_up", "gate_down", "shot", "crunch", "tick", "boss", "star", "win", "lose"])


func _show_menu() -> void:
	get_tree().paused = false
	run = null
	if practice:
		practice_go = randi() & 0xFFFFFF
	endless = false
	daily = false
	practice = false
	audio.tune("menu")
	world.draw_idle()
	ui.show_boss(_next_boss())
	_show_daily()
	ui.show_endless(SummandosProgress.endless_unlocked(), SummandosProgress.endless_best())
	ui.show_screen("menu")
	if SummandosProgress.endless_unlocked():
		levels.prepare(SummandosLevel.ENDLESS, 1)


## The daily button's line and level for today's date.
func _show_daily() -> void:
	_daily_shown = SummandosLevel.today()
	ui.show_daily(SummandosProgress.daily_stars(_daily_shown), SummandosProgress.daily_wins(),
		SummandosProgress.daily_streak(_daily_shown))
	levels.prepare(SummandosLevel.DAILY, _daily_shown)


## A menu left open past midnight offers the new day's level: its line and its level are redone.
func _refresh_daily() -> void:
	if run == null and ui.menu.visible and SummandosCards.daily_line_stale(_daily_shown, SummandosLevel.today()):
		_show_daily()


## The menu's Endless button: starts the run once open, else says how to open it.
func _pick_endless() -> void:
	var notice := SummandosCards.endless_notice(texts, SummandosProgress.endless_unlocked())
	if notice == "":
		_start_endless(1)
	else:
		ui.toast(notice)


## A tap on the menu's crossbowman: the last few of seven quick ones count down, the seventh opens
## endless mode.
func _tap_hero() -> void:
	if SummandosProgress.endless_unlocked():
		if secret.tap(Time.get_ticks_msec() / 1000.0) == 0:
			ui.toast(texts.endless_already)
		return
	var left := secret.tap(Time.get_ticks_msec() / 1000.0)
	if left == 0:
		SummandosProgress.unlock_endless()
		audio.play("win")
		audio.buzz(120)
		ui.toast(texts.endless_unlocked)
		ui.show_endless(true, SummandosProgress.endless_best())
		levels.prepare(SummandosLevel.ENDLESS, 1)
	elif left <= 3:
		audio.play("click")
		ui.toast(texts.endless_taps_one if left == 1 else texts.endless_taps % left)


## "Again" on the pause or result card: the same level; in an endless run it is only on a lost
## level's card (SummandosCards), and starts a new run from level 1.
func _again() -> void:
	if endless:
		_start_endless(1)
	elif daily:
		_start_daily()
	else:
		_start(mode, level_number)


## The cards' second button and the back button after a run: the level map, or the menu after an
## endless or daily run.
func _leave_result() -> void:
	if SummandosCards.leaves_to_menu(endless, daily or practice):
		_show_menu()
	else:
		_open_levels(-1)


## The look of the next boss the player will meet in the current mode.
func _next_boss() -> Dictionary:
	return SummandosLevel.boss_look(difficulty, SummandosProgress.next_boss(difficulty))


## Opens the level map of `picked` mode (-1 keeps the current one).
func _open_levels(picked: int) -> void:
	if picked >= 0:
		difficulty = picked as SummandosLevel.Mode
		LilloSettings.write("difficulty", picked)
	get_tree().paused = false
	run = null
	endless = false
	daily = false
	practice = false
	audio.tune("menu")
	world.draw_idle()
	ui.show_boss(_next_boss())
	waiting_level = 0
	ui.show_levels(difficulty)
	levels.prepare(difficulty, ui.level_map.next_to_play())


## Starts level `number` from the map: at once when it is made, else as soon as the worker has it, its
## tile beating meanwhile.
func _pick_level(number: int) -> void:
	waiting_level = number
	levels.prepare(difficulty, number)
	_start_waiting()
	if waiting_level > 0:
		ui.show_waiting(number)


## Starts the level waited for once it is made; leaving the map drops it.
func _start_waiting() -> void:
	if not ui.level_map.visible:
		waiting_level = 0
	elif levels.ready(difficulty, waiting_level):
		var number := waiting_level
		waiting_level = 0
		_start("play", number)


func _pick_squad(name: String) -> void:
	LilloSettings.write("squad", name)
	get_tree().reload_current_scene()


func _pick_leader(name: String) -> void:
	LilloSettings.write("leader", name)
	get_tree().reload_current_scene()


## Makes the first level of this choice while the card is open.
func _prepare_practice(ops: int, written: int) -> void:
	levels.prepare(SummandosLevel.PRACTICE, SummandosLevel.practice_code(practice_go, ops, written, 1))


## Starts practising from level 1, on levels of its own: the next go draws others.
func _start_practice(ops: int, written: int) -> void:
	practice_ops = ops as SummandosLevel.Ops
	practice_written = written as SummandosLevel.Written
	practice = true
	endless = false
	daily = false
	_start("play", 1)


func _practice_code(number: int) -> int:
	return SummandosLevel.practice_code(practice_go, practice_ops, practice_written, number)


## Sends today's result as text: Android's share sheet, or the clipboard where there is none.
func _share_daily() -> void:
	var text := SummandosCards.daily_share(texts, level_number, run.stars(), run.soldiers, SummandosProgress.daily_streak(level_number))
	if not LilloAndroid.share_text(text, texts.share):
		DisplayServer.clipboard_set(text)
		ui.toast(texts.copied)


func _toggle_night() -> void:
	LilloSettings.write("night", not LilloSettings.read("night", false))
	get_tree().reload_current_scene()


func _start(run_mode: String, number := level_number) -> void:
	get_tree().paused = false
	mode = run_mode
	if practice:
		level_number = clampi(number, 1, 1023)
		_begin(levels.take(SummandosLevel.PRACTICE, _practice_code(level_number)), practice_written == SummandosLevel.Written.POWERS)
		levels.prepare(SummandosLevel.PRACTICE, _practice_code(level_number + 1))
		return
	if daily:
		level_number = number
		_begin(levels.take(SummandosLevel.DAILY, level_number), false)
		return
	if endless:
		level_number = maxi(1, number)
		_begin(levels.take(SummandosLevel.ENDLESS, level_number), true)
		levels.prepare(SummandosLevel.ENDLESS, level_number + 1)
		return
	level_number = clampi(number, 1, SummandosLevel.level_count(difficulty))
	var level := SummandosLevel.stress() if mode == "stress" else levels.take(difficulty, level_number)
	_begin(level, mode == "play" and difficulty >= SummandosLevel.Mode.ADULT)


## Starts the endless run at level `number` (1 from the menu).
func _start_endless(number: int) -> void:
	endless = true
	daily = false
	practice = false
	endless_beat = false
	_start("play", number)


## Starts today's daily level.
func _start_daily() -> void:
	daily = true
	endless = false
	practice = false
	_start("play", SummandosLevel.today())


func _begin(level: SummandosLevel, puzzles: bool) -> void:
	run = SummandosRun.new(level)
	target_x = 0.0
	world.reset(level, puzzles)
	ui.show_boss_bar(level.boss, world.boss_title)
	heard = {"row": 0, "soldiers": run.soldiers, "kills": 0, "think": 0, "boss": false}
	teaching = mode == "play" and not endless and not daily and not practice and SummandosTutorial.wanted(difficulty, level_number)
	ui.show_hint("")
	ui.show_leave(SummandosCards.leave_label(texts, endless, daily or practice))
	ui.pause_again_button.visible = SummandosCards.pause_has_again(endless)
	audio.tune("run")
	ui.show_screen("run")


func _finish() -> void:
	var won := run.state == SummandosRun.State.WON
	if teaching:
		teaching = false
		SummandosTutorial.finish()
		ui.show_hint("")
	if endless:
		_finish_endless(won)
		return
	if daily:
		_finish_daily(won)
		return
	var playing := mode == "play"
	var stars := run.stars() if playing else 0
	var before := SummandosProgress.total_stars()
	if playing and not practice:
		SummandosProgress.record(difficulty, level_number, stars)
		if won:
			levels.prepare(difficulty, level_number + 1)
	audio.play("win" if won else "lose")
	audio.buzz(80 if won else 200)
	ui.show_result(_heading(), won, run.soldiers, run.kills, stars,
		won and playing and (practice or level_number < SummandosLevel.level_count(difficulty)), run.failed_gate, true, run.worst_gate)
	for name in SummandosLeaders.just_earned(before, SummandosProgress.total_stars()):
		ui.toast(texts.leader_new % texts.leaders[name])


## An endless level over: a win goes on to the next one; a loss ends the run with its score, kept
## as the record when it beats it.
func _finish_endless(won: bool) -> void:
	audio.play("win" if won else "lose")
	audio.buzz(80 if won else 200)
	ui.show_result(_heading(), won, run.soldiers, run.kills, 0, won, run.failed_gate,
		SummandosCards.result_has_again(true, won), run.worst_gate)
	var cleared := level_number if won else level_number - 1
	if SummandosProgress.record_endless(cleared):
		endless_beat = true
	var record := SummandosCards.endless_result(texts, cleared, endless_beat, SummandosProgress.endless_best())
	if won:
		ui.result_detail.text += "\n" + record
	else:
		ui.result_detail.text = record


## The daily level over: its best stars of the day are kept, and the days won shown.
func _finish_daily(won: bool) -> void:
	var stars := run.stars()
	SummandosProgress.record_daily(level_number, stars)
	audio.play("win" if won else "lose")
	audio.buzz(80 if won else 200)
	ui.show_result(_heading(), won, run.soldiers, run.kills, stars, false, run.failed_gate, true, run.worst_gate)
	ui.result_detail.text += "\n" + texts.daily_record % SummandosProgress.daily_wins()
	var streak := SummandosProgress.daily_streak(level_number)
	if streak > 1:
		ui.result_detail.text += "\n" + texts.streak % streak
	ui.share_button.visible = won


func _unhandled_input(event: InputEvent) -> void:
	if run == null:
		return
	var width := get_viewport().get_visible_rect().size.x
	if event is InputEventScreenTouch or event is InputEventMouseButton:
		dragging = event.pressed
		# A touch Android takes away (a back swipe, the notification shade) is not a choice.
		if not event.pressed and not event.canceled and run.thinking > 0.0:
			run.done_thinking()
	else:
		target_x = _clamp_x(target_x + SummandosSteer.shift(event, dragging, width, SummandosWorld.TRACK_WIDTH))


## Stops a run in progress where it stands and shows the pause card; nothing moves until
## `_resume`. Not once the run is over.
func _pause() -> void:
	if run == null or run.state != SummandosRun.State.RUNNING or get_tree().paused:
		return
	dragging = false
	get_tree().paused = true
	ui.show_screen("paused")


func _resume() -> void:
	get_tree().paused = false
	ui.show_screen("run")


## Leaving the game (a call, the home button, the notification shade) pauses the run; the back
## button goes where `back` says.
func _notification(what: int) -> void:
	# Only on the phone: a desktop window losing focus would pause the runs screenshots are taken of.
	if what == NOTIFICATION_APPLICATION_PAUSED or (what == NOTIFICATION_APPLICATION_FOCUS_OUT and OS.has_feature("mobile")):
		_pause()
	if what == NOTIFICATION_APPLICATION_RESUMED:
		_refresh_daily()
	back.handle(what)


func _process(delta: float) -> void:
	if waiting_level > 0:
		_start_waiting()
	if run == null:
		return
	var keys := Input.get_axis("ui_left", "ui_right")
	if keys != 0.0:
		target_x = _clamp_x(target_x + keys * 8.0 * delta)
	if mode == "stress" or autosteer:
		target_x = _autosteer()
	run.steer(target_x)
	run.step(delta)
	world.hud_bottom = ui.hud_bottom()
	world.draw_run(run, delta)
	_sound_run()
	ui.update_hud(_heading(), _hud_text(), run.thinking, run.boss_health(), mode == "stress" and not capturing,
		run.z / maxf(1.0, run.level.length))
	if mode == "stress" and Engine.get_process_frames() % 120 == 0:
		print("stress: %d draw calls, %d primitives, %.2f ms process" % [
			Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME),
			Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME),
			Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0])
	if teaching:
		_teach()
	var armed := run.damage if mode == "play" else 1.0
	ui.show_weapon(armed, world.weapon_text(armed))
	if run.state != SummandosRun.State.RUNNING and not ui.result.visible:
		_finish()


## A result card for screenshots: a level just played with one costly gate.
func _demo_result(args: PackedStringArray) -> void:
	if args.has("--daily"):
		_start_daily()
	else:
		_start("play", level_number)
	run.worst_gate = {"taken": LilloGate.new(LilloGate.Op.ADD, 20), "other": LilloGate.new(LilloGate.Op.MULTIPLY, 7),
		"taken_result": 74, "other_result": 378}
	(run.worst_gate.other as LilloGate).shown = "3+4"
	run.soldiers = 0 if args.has("--lost") else roundi(run.level.reference * 0.6)
	run.kills = 212
	run.state = SummandosRun.State.LOST if args.has("--lost") else SummandosRun.State.WON


## Sounds what changed in the run since last frame: a gate (higher for a bigger gain), shots
## while a wave is in range, hits, the thinking countdown, the boss arriving.
func _sound_run() -> void:
	if run.next_row > heard.row:
		var before: int = heard.soldiers
		if run.soldiers >= before:
			audio.play("gate_up", clampf(1.0 + (run.soldiers - before) / maxf(1.0, before) * 0.25, 1.0, 1.6))
		else:
			audio.play("gate_down")
		# LilloAudio skips the buzz with Vibration off.
		audio.buzz(SummandosWorld.GAIN_BUZZ_MS if run.soldiers >= heard.soldiers else SummandosWorld.LOSS_BUZZ_MS)
	if run.shooting():
		audio.play("shot", randf_range(0.9, 1.15), -16.0)
	if run.kills > heard.kills:
		audio.play("crunch", randf_range(0.85, 1.2), -8.0)
	var seconds := ceili(run.thinking)
	if seconds != heard.think and seconds > 0:
		audio.play("tick", 1.3 if seconds <= 3 else 1.0)
	if not heard.boss:
		for wave in run.waves:
			if wave.boss and wave.z - run.z < SummandosRun.WAKE_DISTANCE:
				heard.boss = true
				audio.play("boss")
				audio.buzz(120)
	if run.burnt > 0:
		run.burnt = 0
		audio.play("lose", 1.6, -6.0)
		audio.buzz(60)
	if run.struck > 0:
		run.struck = 0
		audio.play("lose", 0.8, -4.0)
		audio.buzz(90)
	heard.row = run.next_row
	heard.soldiers = run.soldiers
	heard.kills = run.kills
	heard.think = seconds


## The first level's hint for this moment: which way to slide, and what for.
func _teach() -> void:
	var now: Dictionary = SummandosTutorial.hint(run)
	var away: float = now.x - run.x
	var towards := 0.0 if absf(away) < 0.8 else signf(away)
	match now.hint:
		SummandosTutorial.Hint.STEER:
			ui.show_hint(texts.hint_steer, towards)
		SummandosTutorial.Hint.AIM:
			ui.show_hint(texts.hint_aim, towards)
		_:
			ui.show_hint("")


## The mode and level being played, e.g. "Captain · Level 5"; empty in the performance test.
func _heading() -> String:
	if mode != "play":
		return ""
	if daily:
		return texts.daily
	if practice:
		return "%s  ·  %s" % [texts.practice, texts.level % level_number]
	return "%s  ·  %s" % [texts.endless if endless else texts.modes[difficulty], texts.level % level_number]


func _hud_text() -> String:
	return "%s %d   ·   %s %d" % [texts.soldiers, run.soldiers, texts.kills, run.kills]


func _clamp_x(x: float) -> float:
	return clampf(x, -SummandosRun.TRACK_HALF_WIDTH, SummandosRun.TRACK_HALF_WIDTH)


## Steers like a good player: in front of the wave in range, else to the gate leaving more
## soldiers (performance test, --autosteer).
func _autosteer() -> float:
	var gate_x := 0.0
	if run.next_row < run.level.rows.size():
		var row: Dictionary = run.level.rows[run.next_row]
		gate_x = -2.5 if _value(row.left) > _value(row.right) else 2.5
	return run.steer_hint(gate_x)


func _value(pick: Dictionary) -> int:
	if pick.has("gate"):
		return (pick.gate as LilloGate).apply(run.soldiers)
	return run.soldiers
