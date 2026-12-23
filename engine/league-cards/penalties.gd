extends Control
## El Gran Llorón, penalties. Two modes from the home: the tournament (pick a manager, a random
## knockout, a pack before each match to keep one card, retry a lost match with the same team) and
## two players on one phone (each picks a manager and a card, then they take turns: the shooter
## drags to the goal, passes the phone, the keeper picks a side).
## Options after `--`: --me=<seat>, --screen=home|who|bracket|pack|pick|shoot|keep|wide|leave|end|sudden|duo|curtain|about, --seed=N,
## --card=<id> (with shoot: in the team and chosen), --aim=<x>,<y> (with shoot: a finger on the goal there),
## --demo (the player's side kicks and dives by itself, for screenshots).

const Shootout := preload("res://game/shootout.gd")
const Cards := preload("res://game/pen_cards.gd")
const Cup := preload("res://game/cup.gd")
const P := preload("res://game/pen_progress.gd")
const T := preload("res://game/pen_texts.gd")
const Palette := preload("res://game/palette.gd")
const PenaltyView := preload("res://view/penalty_view.gd")
const UI := preload("res://view/ui.gd")

const SAVE_KEY := "penaltis"
const RARITY_COLOUR := {"comun": Color("8d8aa3"), "plata": Color("c9d3dd"), "oro": Color("ffc83d"), "leyenda": Color("b46cff")}
const BOOST_COLOUR := Color("5fd86b")
const CONFETTI: Array[Color] = [Color("ffc83d"), Color("ff7a3d"), Color.WHITE]
const CUP := "cup"
## The stats the chart compares: key, name, icon in assets/ui/stat-<icon>.png.
const STATS := [["pot", "POTENCIA", "potencia"], ["pun", "PUNTERÍA", "punteria"], ["alc", "ALCANCE", "alcance"], ["ref", "REFLEJOS", "reflejos"]]
const DUO := "duo"
## What makes a lift a shot, the aim being on the goal or close to it (GOAL_AREA on its face): a finger
## that moved this far, in units of the 720 base, or stayed this long, in milliseconds. A tap is neither.
const DRAG_LEAST := 24.0
const HOLD_LEAST := 250
const GOAL_AREA := Rect2(-1.5, -0.2, 3.0, 1.8)
## Milliseconds of a turn in which no touch starts anything: a second tap on what led to it.
const TURN_CALM := 300
## The most kicks a side's row of dots shows.
const DOTS := 8
const PRIVACY_POLICY := "jorgelillo7.github.io/privacy/league-cards/"

## What Settings and About say that every game says the same way.
var words := LilloTexts.common("es")
## What is kept between launches: the seat, the tournament in progress (or null) and the cups won.
var p := {"seat": "", "run": null, "cups": 0}
var s: Shootout
var mode := CUP
## Two players: their seats and their teams (Cup-shaped runs, for the pack and the cards).
var duo: Array = []
## The managers of the shootout on screen, by side. Kept until the next one: the tournament's run is
## gone by the time its last scoreboard is drawn.
var _seats := ["guest", "guest"]
var view: PenaltyView
var hud: Control
var audio: LilloAudio
var demo := false
var forced_seed := -1
var chosen := -1
var busy := false
var _keeping := false
var _shooter := 0
## The kick to keep: who takes it, by lineup index.
var _kicker := 0
var _dragging := false
## The touch that is aiming; any other is ignored until it lifts.
var _finger := 0
var _aim: Variant = null
## Where and when (Time.get_ticks_msec) the aiming finger came down, and whether it has moved enough.
var _pressed_at := Vector2.ZERO
var _pressed_since := 0
var _dragged := false
## The touch about to pick where to dive, -1 for none, and the moment touches start to count.
var _diving := -1
var _calm_until := 0
var _pending_aim := Vector2.ZERO
var _top: Control
var _hand: HBoxContainer
var _help: Label
var _band: ColorRect
## The lines over the shootout, to be fitted again when the phone turns.
var _help_lines: Array = []
var _last_kick := {}
var _pack_buttons: Array = []
## The Android back gesture: closes the question on show, asks whether to leave during a shootout,
## otherwise steps up from the screen on show; the home quits.
var back := LilloBack.new()
## The screen on show, by name; `_redraw` builds it again when the phone turns, `_up` is where back
## goes from it.
var screen := ""
var _redraw := Callable()
var _up := Callable()
var _screen_id := 0
var _redrawing := false
var _was_wide := false
## The question on show (leave the shootout, drop the tournament); the game is paused under it.
var _asking: Control
## The settled end of the tournament shootout just decided, until its end screen shows.
var _settled := {}
## Why the last try was spent, shown on the home and bracket until the next shootout.
var _notice := ""


func _ready() -> void:
	if LilloCapture.rehost(self):
		return
	theme = LilloTheme.build(UI.BODY_FONT, Palette.BRAND, Palette.INK)
	p = Cup.restore_save(str(LilloSettings.read(SAVE_KEY, "{}")), str(LilloSettings.read("progress", "{}")))
	var args := OS.get_cmdline_user_args()
	if args.has("--demo"):
		demo = true
	p.seat = LilloArgs.value("--me", p.seat, args)
	forced_seed = int(LilloArgs.value("--seed", str(forced_seed), args))
	var start := LilloArgs.value("--screen", "", args)
	audio = LilloAudio.new(_sounds())
	add_child(audio)
	AudioServer.set_bus_volume_db(0, -6.0)
	audio.click_on_buttons("click")
	view = PenaltyView.new()
	add_child(view)
	view.sound.connect(func(name: String, pitch: float) -> void: audio.play(name, pitch))
	# The interface stays clear of the status bar and cutouts; the stadium runs under them.
	var safe := MarginContainer.new()
	safe.set_anchors_preset(Control.PRESET_FULL_RECT)
	safe.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(safe)
	LilloSafeArea.attach(safe)
	hud = Control.new()
	hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	safe.add_child(hud)
	# After a turn of the phone the HUD takes its new width later than this screen.
	hud.resized.connect(_fit_help)
	var capture := LilloCapture.new()
	# Screenshots of the leave question, which pauses the game.
	capture.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(capture)
	resized.connect(_on_resized)
	_was_wide = _wide()
	# A decided shootout is a moment from its end screen: back waits for it.
	back.when(func() -> bool: return _asking != null, _keep_playing) \
		.when(func() -> bool: return s != null and s.over(), func() -> void: pass) \
		.when(func() -> bool: return s != null, _ask_to_leave) \
		.when(func() -> bool: return _up.is_valid(), func() -> void: _up.call())
	if p.seat == "" and start != "":
		p.seat = "ruben"
	match start:
		"who":
			_pick_seat("¿QUIÉN ERES?", "", func(seat: String) -> void: _home())
		"bracket", "pack", "pick", "shoot", "keep", "wide", "leave", "end", "sudden":
			_new_cup()
			if start == "pack" or start == "pick":
				_pack()
				if start == "pick":
					get_tree().create_timer(1.4).timeout.connect(func() -> void: _pack_buttons[0].pressed.emit())
			elif start in ["shoot", "keep", "wide", "leave"]:
				Cup.take(p.run, Cup.offer(p.run)[0])
				var card := LilloArgs.value("--card", "", args)
				if card != "":
					p.run.cards[card] = 1
				_cup_match()
				if card != "":
					_choose(s.lineups[0].map(func(e: Dictionary) -> String: return e.id).find(card))
				var finger := LilloArgs.value("--aim", "", args).split_floats(",")
				if finger.size() == 2:
					view.show_aim(Vector2(finger[0], finger[1]), _scatter(chosen))
				if start == "wide":
					view.play_kick(Vector2(0.8, 0.5), Shootout.LEFT, func(_dive: int) -> Dictionary:
						return {"result": "miss", "ended": "miss", "at": Vector2(1.2, 0.55)}, _scatter(chosen))
				if start == "keep":
					s.kicks.append({"side": 0, "result": "goal"})
					s.goals = [1, 0]
					_next()
				if start == "leave":
					get_tree().create_timer(0.3).timeout.connect(_ask_to_leave)
			elif start == "end" or start == "sudden":
				_cup_match()
				var rounds := 4 if start == "end" else 14
				for i in rounds:
					s.kicks.append({"side": 0, "result": "goal" if i < 1 or start == "sudden" else "miss"})
					s.kicks.append({"side": 1, "result": "goal"})
				s.goals = [1, 4] if start == "end" else [14, 14]
				if start == "end":
					_next()
				else:
					_scoreboard()
			else:
				_bracket()
		"duo", "curtain":
			_duo_begin("manu", "fabio")
			if start == "curtain":
				_curtain(Vector2(0.6, 0.4))
		"about":
			_about()
		_:
			_home()


func _sounds() -> Dictionary:
	return LilloAudio.load_effects(["click", "kick", "whistle", "whistle_end", "clausulazo", "buy", "fusion"])


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		_let_go()
	back.handle(what)


## Starts screen `name`: `redraw` builds it again after a turn of the phone, `up` is where back
## goes from it (none for the home, which quits).
func _screen(name: String, redraw: Callable, up: Callable) -> void:
	screen = name
	_redraw = redraw
	_up = up
	if not _redrawing:
		_screen_id += 1


## Each screen is laid out for the way the phone is held: a turn builds the one on show again. The
## shootout follows the turn by itself (the hand here, the camera in the view).
func _on_resized() -> void:
	_layout_hand()
	var wide := _wide()
	if wide == _was_wide:
		return
	_was_wide = wide
	if s == null and _redraw.is_valid():
		_redrawing = true
		_redraw.call()
		_redrawing = false


func _save() -> void:
	if not demo:
		LilloSettings.write(SAVE_KEY, JSON.stringify(p))


func _clear() -> void:
	for c in hud.get_children():
		c.queue_free()
	_top = null
	_hand = null
	_help = null
	_band = null


func _kit(seat: String) -> Color:
	return Palette.shirt(seat)


func _seed() -> int:
	return forced_seed if forced_seed >= 0 else hash([Time.get_unix_time_from_system(), Time.get_ticks_usec()])


func _wide() -> bool:
	return size.x > size.y


# --- Home and seats ---------------------------------------------------------------------------

func _home() -> void:
	_clear()
	_screen("home", _home, Callable())
	s = null
	mode = CUP
	view.set_players(_kit(p.seat if p.seat != "" else "guest"), _kit("guest"))
	var wide := _wide()
	# Upright: the title on top, the buttons at the bottom. Sideways: the title left, buttons right.
	var page: BoxContainer = HBoxContainer.new() if wide else VBoxContainer.new()
	page.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	page.offset_left = 30
	page.offset_right = -30
	page.offset_bottom = -10 if wide else -30
	page.add_theme_constant_override("separation", 30 if wide else 10)
	page.alignment = BoxContainer.ALIGNMENT_CENTER
	page.mouse_filter = Control.MOUSE_FILTER_IGNORE
	LilloFit.hang(hud, page, 10.0 if wide else 50.0)
	# Sideways the title and the buttons share the width, up to 560 each (a tablet is short of 1200).
	var half := minf(560.0, (size.x - 90.0) / 2.0)
	page.add_child(_title_block(half if wide else 640.0, 150.0 if wide else 230.0))
	if not wide:
		var gap := Control.new()
		gap.size_flags_vertical = Control.SIZE_EXPAND_FILL
		gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
		page.add_child(gap)
	var buttons := VBoxContainer.new()
	buttons.add_theme_constant_override("separation", 12)
	buttons.alignment = BoxContainer.ALIGNMENT_CENTER
	if wide:
		buttons.custom_minimum_size = Vector2(half, 0)
	page.add_child(buttons)
	# The two modes look exactly alike: same colour, size and face; only the words differ.
	var cup_text := "CONTINUAR TORNEO" if p.run != null else "TORNEO"
	for item in [[cup_text, _bracket if p.run != null else _cup_begin], ["2 JUGADORES", _duo_setup]]:
		var b := UI.button(item[0], Palette.BRAND, item[1], UI.BUTTON_MAIN, 104.0 if wide else 116.0)
		buttons.add_child(b)
		LilloFx.squishy(b)
	var change := ["Cambiar mánager", func() -> void: _pick_seat("¿QUIÉN ERES?", "", func(seat: String) -> void: _home())]
	if p.run != null:
		buttons.add_child(_pair(["Nuevo torneo", _ask_new_cup], change))
	else:
		buttons.add_child(_pair(change))
	_notice_label(buttons)
	var status := _status()
	if status != "":
		buttons.add_child(UI.label(status, false, UI.TEXT_S, Color.WHITE))
	buttons.add_child(_pair([_sound_text(), _toggle_sound], [words.about, _about]))


## Says once that a shootout left by closing the app counted as lost, on the home and the
## bracket until the next shootout starts.
func _notice_label(parent: Control) -> void:
	if p.get("left_midway", false):
		p.left_midway = false
		_notice = T.LEFT_MIDWAY
		_save()
	if _notice != "":
		var panel := PanelContainer.new()
		panel.name = "Notice"
		panel.add_theme_stylebox_override("panel", LilloSkin.box("panel", UI.PANEL))
		panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
		panel.add_child(UI.label(_notice, false, UI.TEXT_S, Palette.GOLD))
		parent.add_child(panel)


func _sound_text() -> String:
	return words.sound_on if audio.sound_on else words.sound_off


## Flips the sound; kept between launches except in demo, which saves nothing.
func _toggle_sound() -> void:
	if demo:
		audio.sound_on = not audio.sound_on
	else:
		audio.set_sound(not audio.sound_on)
	_home()


## The version, the credits and the privacy policy (core LilloAbout); back or Cerrar goes home.
func _about() -> void:
	_clear()
	_screen("about", _about, _home)
	# The stadium stays behind, dimmed, so the crowd never runs through the credits.
	var dim := ColorRect.new()
	dim.color = Color(Palette.INK, 0.8)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.offset_top = -200
	dim.offset_bottom = 200
	dim.offset_left = -200
	dim.offset_right = 200
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.add_child(dim)
	var about := LilloAbout.new("El Gran Llorón", words.version % ProjectSettings.get_setting("application/config/version", ""),
		T.CREDITS, "Sin anuncios, sin compras y sin datos que salgan del móvil.", words.close,
		Palette.INK, Palette.GOLD, UI.BODY_BOLD, "", [words.privacy, PRIVACY_POLICY])
	about.closed.connect(_home)
	hud.add_child(about)


## The home's line: who the player is, and the cups won. A tournament under way keeps the manager
## it started with; a manager changed since plays from the next one.
func _status() -> String:
	var status := ""
	var playing: String = p.run.seat if p.run != null else p.seat
	if playing != "":
		status = "Juegas con %s" % P.manager_name(playing)
	if p.run != null and p.seat != "" and p.seat != playing:
		status += "\nDesde el próximo torneo, %s" % P.manager_name(p.seat)
	if int(p.cups) > 0:
		status += "  ·  🏆 × %d" % p.cups
	return status


## The crying ball over the title banner: "EL GRAN LLORÓN" on the ribbon, "PENALTIS" on its plate.
func _title_block(width: float, ball: float) -> Control:
	var block := VBoxContainer.new()
	block.add_theme_constant_override("separation", -ball * 0.12)
	block.alignment = BoxContainer.ALIGNMENT_CENTER
	block.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var art := UI.art_icon("icon", ball)
	if art:
		art.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		block.add_child(art)
		LilloFx.pop_in(art)
	var banner := TextureRect.new()
	banner.texture = load("res://assets/ui/title-banner.png")
	banner.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	banner.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	banner.custom_minimum_size = Vector2(width, width * 269.0 / 720.0)
	banner.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	banner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	block.add_child(banner)
	for words in [["EL GRAN LLORÓN", 0.33, 0.085, Color("fff4dc")], ["PENALTIS", 0.77, 0.062, Palette.GOLD]]:
		var label := UI.label(words[0], true, int(width * words[2]), words[3], true, false)
		label.set_anchors_preset(Control.PRESET_TOP_WIDE)
		label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		var mid: float = banner.custom_minimum_size.y * words[1]
		label.offset_top = mid - width * 0.07
		label.offset_bottom = mid + width * 0.07
		banner.add_child(label)
	return block


## A row of equal quiet buttons, each [text, action].
func _pair(first: Array, second: Array = []) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	for item in [first, second]:
		if item.is_empty():
			continue
		var b := UI.button(item[0], UI.PANEL.lightened(0.15), item[1], UI.BUTTON, 64.0)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(b)
	return row


## The seven managers to choose from (all but `exclude`); `then` gets the seat picked, which
## becomes the player's own when `remember`.
func _pick_seat(heading: String, exclude: String, then: Callable, remember := true) -> void:
	_clear()
	_screen("who", _pick_seat.bind(heading, exclude, then, remember), _home)
	view.set_players(_kit("guest"), _kit("guest"))
	var column := UI.card(hud, 40 if _wide() else 120)
	column.add_child(UI.ribbon(heading, Palette.BRAND))
	var grid := GridContainer.new()
	grid.columns = 4 if _wide() else 2
	grid.add_theme_constant_override("h_separation", 10)
	grid.add_theme_constant_override("v_separation", 10)
	for seat in P.SEATS:
		if seat == exclude:
			continue
		var card := Cards.by_id(seat)
		var b := UI.button("", Palette.fill(seat), func() -> void:
			if remember:
				p.seat = seat
				_save()
			then.call(seat), UI.TEXT_S, 84)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_face_on(b, seat, T.TRICKS_SHORT.get(card.get("trick", ""), ""))
		grid.add_child(b)
	column.add_child(grid)
	column.add_child(UI.label("Tu mánager juega en tu equipo, con su manía.", false, UI.TEXT_S, Palette.MUTED))
	column.add_child(UI.button("VOLVER", Palette.SECONDARY, _home, UI.BUTTON, 60))


## Lays a manager's face, name and `trick` on their button of the picker.
func _face_on(b: Button, id: String, trick: String) -> void:
	var line := HBoxContainer.new()
	line.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 12)
	line.add_theme_constant_override("separation", 10)
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(line)
	var face := UI.avatar(id, 60)
	if face:
		face.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		line.add_child(face)
	var words := VBoxContainer.new()
	words.alignment = BoxContainer.ALIGNMENT_CENTER
	words.add_theme_constant_override("separation", -2)
	words.mouse_filter = Control.MOUSE_FILTER_IGNORE
	line.add_child(words)
	for text in [[P.manager_name(id), Color.WHITE], [trick, Palette.GOLD]]:
		var label := UI.label(text[0], false, UI.TEXT_S, text[1], true, false)
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		words.add_child(label)


# --- Tournament -------------------------------------------------------------------------------

func _cup_begin() -> void:
	if p.seat == "":
		_pick_seat("¿QUIÉN ERES?", "", func(seat: String) -> void: _cup_begin())
		return
	_new_cup()
	_bracket()


## A new tournament would drop the one under way, team and all: asked first.
func _ask_new_cup() -> void:
	_question("NewCup", "¿EMPIEZAS DE CERO?", "Pierdes el torneo que tienes a medias, con las cartas de tu equipo.",
		"SEGUIR CON EL MÍO", "EMPEZAR OTRO", func() -> void:
			_keep_playing()
			_cup_begin())


func _new_cup() -> void:
	p.run = Cup.start(p.seat, _seed())
	_save()


## The bracket of the current round, the player's match lit, and what comes next.
func _bracket() -> void:
	_clear()
	_screen("bracket", _bracket, _home)
	mode = CUP
	var run: Dictionary = p.run
	var rival := Cup.rival(run)
	view.set_players(_kit(run.seat), _kit(rival))
	var column := UI.card(hud, 30 if _wide() else 90)
	column.add_child(UI.ribbon(Cup.ROUND_NAME[run.round], Palette.GOLD.darkened(0.1)))
	var grid := GridContainer.new()
	grid.columns = 2 if _wide() and run.alive.size() > 2 else 1
	grid.add_theme_constant_override("h_separation", 12)
	grid.add_theme_constant_override("v_separation", 6)
	for i in range(0, run.alive.size(), 2):
		var a: String = run.alive[i]
		var b: String = run.alive[i + 1]
		var mine: bool = a == run.seat or b == run.seat
		grid.add_child(_match_row(a, b, mine))
	column.add_child(grid)
	# Two matches side by side need more width than a 4:3 screen has.
	if column.get_parent_control().get_combined_minimum_size().x > size.x - 2.0 * UI.CARD_SIDE:
		grid.columns = 1
	column.add_child(UI.label(T.HABIT_TIP.get(rival, ""), false, UI.TEXT_S, Palette.REPORTER))
	_notice_label(column)
	if int(run.tries) > 0:
		column.add_child(UI.label("Intento %d" % (int(run.tries) + 1), false, UI.TEXT_S, Palette.MUTED))
	if not run.picked:
		column.add_child(UI.button("🎁 ABRIR EL SOBRE", Palette.GOLD.darkened(0.35), _pack, UI.BUTTON_MAIN, 96))
	else:
		var go := UI.button("⚽ ¡A LOS PENALTIS!", Palette.BRAND, _cup_match, UI.BUTTON_MAIN, 96)
		column.add_child(go)
		LilloFx.squishy(go)
	column.add_child(_pair(["Mi equipo", _team], ["Inicio", _home]))


func _match_row(a: String, b: String, mine: bool) -> Control:
	var row := PanelContainer.new()
	row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_theme_stylebox_override("panel", LilloSkin.box("button", Palette.GOLD.darkened(0.1) if mine else UI.PANEL.lightened(0.18)))
	var line := HBoxContainer.new()
	line.alignment = BoxContainer.ALIGNMENT_CENTER
	line.add_theme_constant_override("separation", 8)
	row.add_child(line)
	for seat in [a, b]:
		var face := UI.avatar(seat, 40)
		if face:
			line.add_child(face)
		var name := UI.label(P.manager_name(seat), mine, UI.TEXT_S if not mine else UI.TITLE_S,
			Color.WHITE, true, false)
		name.custom_minimum_size = Vector2(170, 0)
		line.add_child(name)
		if seat == a:
			line.add_child(UI.label("vs", true, UI.TITLE_S, Color.WHITE if mine else Palette.GOLD, true, false))
	return row


## The player's team in the tournament: five shooters and a keeper, as cards.
func _team() -> void:
	_clear()
	_screen("team", _team, _bracket)
	var run: Dictionary = p.run
	var column := UI.card(hud, 30 if _wide() else 90)
	column.add_child(UI.ribbon("MI EQUIPO", Palette.GOLD.darkened(0.1)))
	var grid := GridContainer.new()
	grid.columns = 6 if _wide() else 3
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	for e in P.lineup(run) + [P.keeper(run)]:
		grid.add_child(_card_face(Cards.by_id(e.id), int(e.level), 150.0 if _wide() else 190.0))
	column.add_child(grid)
	column.add_child(UI.button("VOLVER", Palette.BRAND, _bracket, UI.BUTTON_MAIN, 72))


## This round's pack: three options, keep one, and straight to the shootout.
func _pack() -> void:
	var run: Dictionary = p.run
	_offer(run, "SOBRE: QUÉDATE UNA", Cup.rival_stats(run), Cup.rival(run),
		func(_r: String) -> void: _cup_match(), _bracket)


## Shows `run`'s pack as three cards. Tapping one marks it, says its trick and shows what it does to
## the team next to the rival (`rival` stats of `rival_seat`); confirming keeps it and runs `then` with what
## happened. Back goes to `up`; `marked` is the option marked before the phone turned.
func _offer(run: Dictionary, heading: String, rival: Dictionary, rival_seat: String, then: Callable,
		up: Callable, marked := "") -> void:
	_clear()
	var picked := {"option": ""}
	_screen("pack", func() -> void:
		# Once kept, the pack is on its way out: drawn again it would deal from the changed team.
		if not run.picked:
			_offer(run, heading, rival, rival_seat, then, up, picked.option), up)
	var shown := _screen_id
	var wide := _wide()
	var column := UI.card(hud, 20 if wide else 90)
	column.add_child(UI.ribbon(heading, Palette.BRAND))
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 10)
	var body: BoxContainer = HBoxContainer.new() if wide else VBoxContainer.new()
	body.alignment = BoxContainer.ALIGNMENT_CENTER
	body.add_theme_constant_override("separation", 16)
	column.add_child(body)
	body.add_child(row)
	var right := VBoxContainer.new()
	right.add_theme_constant_override("separation", 8)
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_child(right)
	var chart := VBoxContainer.new()
	right.add_child(chart)
	# Its two lines are kept from the start, so marking a card moves nothing.
	var says := UI.label("", false, UI.TEXT_S, Palette.GOLD)
	says.name = "Says"
	says.custom_minimum_size = Vector2(0, 56)
	says.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	right.add_child(says)
	var keep := UI.button("Toca una carta", Palette.BRAND, func() -> void: pass, UI.BUTTON_MAIN, 72 if wide else 84, false)
	right.add_child(keep)
	var mine := P.side_stats(run)
	_stat_chart(chart, mine, rival, run.seat, rival_seat, {})
	var options := Cup.offer(run)
	var buttons := []
	_pack_buttons = buttons
	var mark := func(i: int) -> void:
		if run.picked:
			return
		picked.option = options[i]
		for k in buttons.size():
			var other: Button = buttons[k]
			other.modulate = Color.WHITE if k == i else Color(1, 1, 1, 0.45)
			# Tweened, so the lift outlasts the row laying its cards out.
			other.create_tween().tween_property(other, "position:y", -14.0 if k == i else 0.0, 0.08)
		for c in chart.get_children():
			c.queue_free()
		_stat_chart(chart, mine, rival, run.seat, rival_seat, Cup.stats_with(run, options[i]))
		says.text = Cards.TRICKS.get(Cards.by_id(options[i]).get("trick", ""), "")
		keep.disabled = false
		keep.text = "ME QUEDO ESTA"
	for i in options.size():
		var option: String = options[i]
		var face := _option_face(run, option, 150.0 if wide else 180.0)
		var b := Button.new()
		b.flat = true
		b.focus_mode = Control.FOCUS_NONE
		b.custom_minimum_size = face.custom_minimum_size
		b.add_child(face)
		for child in [face] + face.find_children("*", "Control", true, false):
			child.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.modulate.a = 0.0
		buttons.append(b)
		b.pressed.connect(mark.bind(i))
		row.add_child(b)
		if marked != "":
			b.modulate.a = 1.0
			continue
		var tw := b.create_tween()
		tw.tween_interval(0.25 + i * 0.35)
		tw.tween_callback(func() -> void: audio.play("buy", 1.0 + i * 0.1))
		tw.tween_property(b, "modulate:a", 1.0, 0.25)
	if options.has(marked):
		mark.call(options.find(marked))
	keep.pressed.connect(func() -> void:
		if run.picked or picked.option == "":
			return
		var got := Cup.take(run, picked.option)
		audio.play("fusion" if got == "boost" or got == "up" else "buy")
		_save()
		LilloFx.toast(hud, _took_text(picked.option, got), Palette.GOLD, Palette.INK, 1.6)
		get_tree().create_timer(0.9).timeout.connect(func() -> void:
			if _screen_id == shown:
				then.call(got)))


## The player's side against the rival's, stat by stat (core LilloStatChart): shooters' power and
## aim (averages of five) and the keeper's reach and reflexes, on the cards' 1-6 scale. With
## `preview`, the gain a card would bring shows in green.
func _stat_chart(parent: Control, mine: Dictionary, rival: Dictionary, my_seat: String, rival_seat: String, preview: Dictionary) -> void:
	var rows := []
	for stat in STATS:
		var row := {"label": stat[1], "icon": load("res://assets/ui/stat-%s.png" % stat[2]), "mine": mine[stat[0]], "rival": rival[stat[0]]}
		if preview.has(stat[0]):
			row.preview = preview[stat[0]]
		rows.append(row)
	var sides := [_side(my_seat, Palette.GOLD), _side(rival_seat, Palette.DANGER)]
	parent.add_child(LilloStatChart.build(rows, sides, 6.0, UI.TITLE_FONT, BOOST_COLOUR))


func _side(seat: String, colour: Color) -> Dictionary:
	var face := "res://assets/avatars/%s.png" % seat
	return {"name": UI.shown(P.manager_name(seat), true), "colour": colour, "face": load(face) if ResourceLoader.exists(face) else null}


func _took_text(option: String, got: String) -> String:
	if got == "boost":
		return T.BOOSTS[option].done
	var name: String = Cards.by_id(option).name
	return {"new": "¡%s ficha por tu equipo!", "up": "%s sube de nivel", "max": "%s ya estaba al máximo"}[got] % name


## A pack option as a card: a player card (with what it would do for the team) or a boost.
func _option_face(run: Dictionary, option: String, width: float) -> Control:
	if Cup.is_boost(option):
		var frame := PanelContainer.new()
		frame.add_theme_stylebox_override("panel", LilloTheme.box(Palette.INK, BOOST_COLOUR, false, 14))
		frame.custom_minimum_size = Vector2(width, width * 1.45)
		var col := VBoxContainer.new()
		col.alignment = BoxContainer.ALIGNMENT_CENTER
		col.add_theme_constant_override("separation", 6)
		frame.add_child(col)
		col.add_child(UI.label("ENTRENAMIENTO", false, 16, BOOST_COLOUR, false))
		col.add_child(UI.label("💪" if option == Cup.BOOST_SHOOTERS else "🧤", true, 64, Color.WHITE, false))
		col.add_child(UI.label(T.BOOSTS[option].name, true, 20, Color.WHITE))
		col.add_child(UI.label(T.BOOSTS[option].what, false, 16, Palette.GOLD))
		return frame
	var level := 1
	var tag := "NUEVA"
	if run.cards.has(option):
		level = mini(int(run.cards[option]) + 1, Cards.MAX_LEVEL)
		tag = "SUBE A NIVEL %d" % level
	return _card_face(Cards.by_id(option), level, width, tag)


func _cup_match() -> void:
	mode = CUP
	var run: Dictionary = p.run
	var side := Cup.rival_side(run)
	# Saved at once: a shootout cut short by closing the app counts as lost on the next launch.
	run.playing = true
	_save()
	_start(Shootout.new(P.lineup(run), P.keeper(run), side[0], side[1], Cup.rival(run), Cup.shootout_seed(run)))


# --- Two players ------------------------------------------------------------------------------

func _duo_setup() -> void:
	_pick_seat("JUGADOR 1: ¿QUIÉN ERES?", "", _duo_first, false)


func _duo_first(a: String) -> void:
	_pick_seat("JUGADOR 2: ¿QUIÉN ERES?", a, _duo_second.bind(a), false)


func _duo_second(b: String, a: String) -> void:
	var seed_ := _seed()
	duo = [Cup.start(a, hash([seed_, 0])), Cup.start(b, hash([seed_, 1]))]
	for run in duo:
		run.round = 1
	_offer(duo[0], "SOBRE DE %s" % P.manager_name(a), P.side_stats(duo[1]), b, _duo_pack_two, _home)


func _duo_pack_two(_got: String) -> void:
	_offer(duo[1], "SOBRE DE %s" % P.manager_name(duo[1].seat), P.side_stats(duo[0]),
		duo[0].seat, func(_g: String) -> void: _duo_match(), _home)


## Straight into a two-player shootout between `a` and `b`, for screenshots.
func _duo_begin(a: String, b: String) -> void:
	var seed_ := _seed()
	duo = [Cup.start(a, hash([seed_, 0])), Cup.start(b, hash([seed_, 1]))]
	_duo_match()


func _duo_match() -> void:
	mode = DUO
	_start(Shootout.new(P.lineup(duo[0]), P.keeper(duo[0]), P.lineup(duo[1]), P.keeper(duo[1]), duo[1].seat, _seed()))


func _seat_of(side: int) -> String:
	return _seats[side]


## Two players: the shot is chosen and hidden; the keeper takes the phone before seeing anything.
func _curtain(aim: Vector2) -> void:
	busy = true
	_kicker = chosen
	_pending_aim = aim
	view.show_aim(null)
	var keeper := P.manager_name(_seat_of(1 - _shooter))
	var cover := ColorRect.new()
	cover.name = "Curtain"
	cover.color = Palette.INK
	cover.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	cover.offset_top = -200
	cover.offset_bottom = 200
	cover.offset_left = -200
	cover.offset_right = 200
	add_child(cover)
	var column := VBoxContainer.new()
	column.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	column.grow_horizontal = Control.GROW_DIRECTION_BOTH
	column.grow_vertical = Control.GROW_DIRECTION_BOTH
	column.custom_minimum_size = Vector2(560, 0)
	column.add_theme_constant_override("separation", 24)
	cover.add_child(column)
	var face := UI.avatar(_seat_of(1 - _shooter), 160)
	if face:
		face.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		column.add_child(face)
	column.add_child(UI.label("PÁSALE EL MÓVIL A", true, UI.TITLE_M, Color.WHITE))
	column.add_child(UI.label(keeper, true, UI.TITLE_L, Palette.GOLD))
	column.add_child(UI.label("%s ya ha apuntado. ¡Que no mire!" % P.manager_name(_seat_of(_shooter)), false, UI.TEXT, Palette.MUTED))
	column.add_child(UI.button("SOY %s: A PARAR" % keeper, Palette.BRAND, func() -> void:
		cover.queue_free()
		_keep(), UI.BUTTON_MAIN, 96))


# --- The shootout ----------------------------------------------------------------------------

func _start(shootout: Shootout) -> void:
	_clear()
	_screen("shootout", Callable(), Callable())
	_notice = ""
	s = shootout
	_seats = [duo[0].seat, duo[1].seat] if mode == DUO else [p.run.seat, s.rival]
	_build_hud()
	audio.play("whistle")
	_next()


func _build_hud() -> void:
	# A dark band behind the scoreboard and Lloriquín's line, so they read over the crowd.
	_band = ColorRect.new()
	_band.color = Color(Palette.INK, 0.82)
	_band.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	_band.offset_top = -200
	_band.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.add_child(_band)
	_top = VBoxContainer.new()
	_top.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	_top.offset_top = 16
	_top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.add_child(_top)
	_help = UI.label("", false, UI.TEXT, Color.WHITE)
	_help.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	_help.offset_top = 120
	_help.offset_bottom = 200
	_help.offset_left = 20
	_help.offset_right = -20
	hud.add_child(_help)
	_hand = HBoxContainer.new()
	_hand.alignment = BoxContainer.ALIGNMENT_CENTER
	_hand.add_theme_constant_override("separation", 6)
	hud.add_child(_hand)
	_layout_hand()
	_scoreboard()


## Upright the hand runs along the bottom; sideways it shrinks into the bottom-left corner, clear
## of the ball and the goal.
func _layout_hand() -> void:
	if _hand == null:
		return
	# Upright a long tip takes a third line; sideways the goal starts right under two.
	_band.offset_bottom = 205 if _wide() else 236
	_fit_help()
	if size.x > size.y:
		_hand.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
		_hand.scale = Vector2.ONE * 0.6
		_hand.offset_left = 12
		_hand.offset_top = -236 * 0.6 - 8
		_hand.alignment = BoxContainer.ALIGNMENT_BEGIN
	else:
		_hand.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
		_hand.scale = Vector2.ONE
		_hand.offset_top = -236
		_hand.offset_bottom = -12
		_hand.alignment = BoxContainer.ALIGNMENT_CENTER


func _scoreboard() -> void:
	for c in _top.get_children():
		c.queue_free()
	for side in 2:
		var seat := _seat_of(side)
		var row := HBoxContainer.new()
		row.alignment = BoxContainer.ALIGNMENT_CENTER
		row.add_theme_constant_override("separation", 6)
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var face := UI.avatar(seat, 44)
		if face:
			row.add_child(face)
		var name := UI.label("%s  %d" % [P.manager_name(seat), s.goals[side]], true, UI.TITLE_S, Color.WHITE, true, false)
		name.custom_minimum_size = Vector2(250, 0)
		row.add_child(name)
		var mine := s.kicks.filter(func(k: Dictionary) -> bool: return k.side == side and k.result != "retake")
		# Sudden death has no limit: the row shows the last DOTS kicks so it always fits.
		mine = mine.slice(maxi(0, mine.size() - DOTS))
		for i in maxi(5, mine.size()):
			var dot := ColorRect.new()
			dot.custom_minimum_size = Vector2(22, 22)
			dot.color = Color(1, 1, 1, 0.25)
			if i < mine.size():
				dot.color = Color("5fd86b") if mine[i].result == "goal" else Palette.DANGER
			row.add_child(dot)
		_top.add_child(row)


## Lloriquín's line under the scoreboard (or a toast when no shootout is on screen).
func _say(text: String, colour := Color.WHITE) -> void:
	if _help == null:
		LilloFx.toast(hud, text, colour, Palette.INK, 2.2)
		return
	_help_lines = Array(text.split("\n"))
	_help.add_theme_color_override("font_color", colour)
	_fit_help()


## Sets the lines over the shootout in the band's room, three lines upright and two sideways: smaller
## when they need more, down to the floor of reading text, and then without the first, the tip.
func _fit_help() -> void:
	if _help == null:
		return
	var lines := _help_lines.duplicate()
	if _wide() and lines.size() > 2:
		lines = [" · ".join(lines.slice(0, -1)), lines[-1]]
	var fits := false
	while not fits:
		for font_size in [UI.TEXT, UI.TEXT_S]:
			_help.add_theme_font_size_override("font_size", font_size)
			fits = _help_rows(lines, font_size) <= (2 if _wide() else 3)
			if fits:
				break
		if not fits and lines.size() == 1:
			break
		if not fits:
			lines.pop_front()
	_help.text = "\n".join(lines)


func _help_rows(lines: Array, font_size: int) -> int:
	var rows := 0
	for line: String in lines:
		var high := UI.BODY_BOLD.get_multiline_string_size(line, HORIZONTAL_ALIGNMENT_CENTER, hud.size.x - 40.0, font_size).y
		rows += roundi(high / UI.BODY_BOLD.get_height(font_size))
	return rows


## The kick's result, big in the middle of the screen for a moment.
func _flash(text: String, colour: Color) -> void:
	var label := UI.label(text, true, UI.TITLE_XL, colour)
	label.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	label.grow_horizontal = Control.GROW_DIRECTION_BOTH
	label.grow_vertical = Control.GROW_DIRECTION_BOTH
	label.offset_top = -260
	label.offset_bottom = -170
	label.offset_left = -340
	label.offset_right = 340
	label.pivot_offset = Vector2(340, 45)
	hud.add_child(label)
	label.scale = Vector2.ONE * 0.4
	var tw := label.create_tween()
	tw.tween_property(label, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_interval(1.0)
	tw.tween_property(label, "modulate:a", 0.0, 0.3)
	tw.tween_callback(label.queue_free)


func _next() -> void:
	_scoreboard()
	if s.over():
		_finish()
		return
	busy = false
	_keeping = false
	view.reset_ball()
	_shooter = s.turn()
	view.set_players(_kit(_seat_of(_shooter)), _kit(_seat_of(1 - _shooter)))
	if mode == DUO or _shooter == 0:
		_show_hand()
		_calm_until = Time.get_ticks_msec() + TURN_CALM
		if demo and mode == CUP:
			var game := s
			get_tree().create_timer(0.6, false).timeout.connect(func() -> void:
				if s != game:
					return
				_shoot(Vector2(0.62, 0.35)))
	else:
		_kicker = s.ai_shooter()
		_pending_aim = s.ai_aim(_kicker)
		_keep()


## The shooters to choose from, the strongest one left already chosen.
func _show_hand() -> void:
	_clear_hand()
	var avail := s.available(_shooter)
	for i in s.lineups[_shooter].size():
		var e: Dictionary = s.lineups[_shooter][i]
		var face := _hand_card(Cards.by_id(e.id), e.level)
		var b := Button.new()
		b.flat = true
		b.focus_mode = Control.FOCUS_NONE
		b.custom_minimum_size = face.custom_minimum_size
		b.add_child(face)
		face.mouse_filter = Control.MOUSE_FILTER_IGNORE
		for child in face.find_children("*", "Control", true, false):
			child.mouse_filter = Control.MOUSE_FILTER_IGNORE
		if not avail.has(i):
			b.disabled = true
			b.modulate = Color(1, 1, 1, 0.3)
		b.pressed.connect(func() -> void: _choose(i))
		_hand.add_child(b)
	_choose(avail[0], false)


func _clear_hand() -> void:
	for c in _hand.get_children():
		_hand.remove_child(c)
		c.queue_free()
	chosen = -1


## Chooses who shoots, by lineup index; `tapped` when the player did.
func _choose(i: int, tapped := true) -> void:
	if busy or _keeping:
		return
	chosen = i
	for k in _hand.get_child_count():
		var b := _hand.get_child(k) as Button
		if not b.disabled:
			b.modulate = Color.WHITE if k == i else Color(0.8, 0.8, 0.86)
			# Tweened, so the lift outlasts the row laying its cards out.
			b.create_tween().tween_property(b, "position:y", -18.0 if k == i else 0.0, 0.08)
	var card := s.card(s.lineups[_shooter][i])
	var trick: String = card.get("trick", "")
	var told := trick == "pillo" and mode == CUP
	var dive := s.ai_dive(i) if told else Shootout.CENTRE
	view.lean(dive)
	_say(_shot_help(card, T.TELL[dive + 1] % card.name if told else "", tapped), Palette.GOLD if told else Color.WHITE)


## The two lines over a shot by `card`: Lloriquín on the rival's keeper, or whose turn it is with two
## players, and under it how to shoot, on a side's first kick, or what the card's trick does once the
## card is `tapped` and from the second kick on. A `tell` always shows.
func _shot_help(card: Dictionary, tell: String, tapped: bool) -> String:
	var first := s.kicks_taken(_shooter) == 0
	if tell != "" and first:
		return tell + "\n" + T.SHOOT_HELP
	var trick: String = card.get("trick", "")
	var under: String = tell if tell != "" else Cards.TRICKS.get(trick, "")
	var useless := mode == DUO and T.AGAINST_THE_AI.has(trick)
	if useless:
		under = T.AGAINST_THE_AI_NOTE % T.TRICKS_SHORT[trick] + ("\n" + T.SHOOT_HELP if first else "")
	elif first and (under == "" or not tapped):
		under = T.SHOOT_HELP
	var over: String = T.SHOOTS % P.manager_name(_seat_of(_shooter)) if mode == DUO else T.DIVES_TIP.get(s.rival, T.HABIT_TIP[s.rival])
	return "\n".join([over, under].filter(func(line: String) -> bool: return line != ""))


func _input(event: InputEvent) -> void:
	if s == null or busy:
		return
	if _keeping:
		_handle_dive(event)
	elif chosen >= 0:
		_handle(event)


## Forgets the finger on the screen, whose lift may never come: the app has lost the screen or a
## question covers it.
func _let_go() -> void:
	if _dragging:
		view.show_aim(null)
	_dragging = false
	_diving = -1


## Where to dive is picked as the finger lifts, by the touch that came down for it: one Android takes
## away picks nothing.
func _handle_dive(event: InputEvent) -> void:
	if event.device == InputEvent.DEVICE_ID_EMULATION or not (event is InputEventScreenTouch or event is InputEventMouseButton):
		return
	var finger: int = event.index if event is InputEventScreenTouch else 0
	if event.pressed:
		if _diving < 0:
			_diving = finger
	elif finger == _diving:
		_diving = -1
		if not event.canceled:
			_pick_dive(event.position)


func _handle(event: InputEvent) -> void:
	if s == null or busy or _keeping or chosen < 0:
		return
	# Android's touches come twice, as themselves and as a mouse: the copy is left out.
	if event.device == InputEvent.DEVICE_ID_EMULATION:
		return
	var finger: int = event.index if event is InputEventScreenTouch or event is InputEventScreenDrag else 0
	if _dragging and finger != _finger:
		return
	var pos := Vector2.ZERO
	var down := false
	var up := false
	var moved := false
	if event is InputEventScreenTouch or event is InputEventMouseButton:
		pos = event.position
		down = event.pressed
		up = not event.pressed
	elif event is InputEventScreenDrag or event is InputEventMouseMotion:
		pos = event.position
		moved = true
		if event is InputEventMouseMotion and not _dragging:
			return
	else:
		return
	if down and _hand.get_global_rect().grow(10).has_point(pos):
		return
	var calm := Time.get_ticks_msec() < _calm_until
	if down:
		_dragging = true
		_finger = finger
		_pressed_at = pos
		_pressed_since = maxi(Time.get_ticks_msec(), _calm_until)
		_dragged = false
	if (down or moved) and _dragging:
		_dragged = _dragged or pos.distance_to(_pressed_at) >= DRAG_LEAST
		_aim = view.screen_to_goal(pos)
		if not calm:
			_show_aim()
		elif down:
			# Down as the turn starts and still there once it is calm: it aims from then on.
			get_tree().create_timer((_calm_until - Time.get_ticks_msec()) / 1000.0, false).timeout.connect(func() -> void:
				if _dragging and not busy:
					_show_aim())
	if up and _dragging:
		_dragging = false
		if event.canceled:
			# Android took the touch away (a back swipe, the notification shade): no shot.
			view.show_aim(null)
		elif calm:
			pass
		elif not _on_goal() or not (_dragged or Time.get_ticks_msec() - _pressed_since >= HOLD_LEAST):
			view.show_aim(null)
			if not _help_lines.has(T.SHOOT_HELP):
				_help_lines.append(T.SHOOT_HELP)
				_fit_help()
		else:
			var aim := Vector2(_aim.x, maxf(_aim.y, 0.0))
			if mode == DUO:
				_curtain(aim)
			else:
				_shoot(aim)


## The circle where the finger aims, dim where a lift would not shoot.
func _show_aim() -> void:
	view.show_aim(_aim, _scatter(chosen), not _on_goal())


func _on_goal() -> bool:
	return _aim != null and GOAL_AREA.has_point(_aim)


func _shoot(aim: Vector2) -> void:
	_say("")
	_play_kick(chosen, aim, s.ai_dive(chosen))


## Plays the kick of the side whose turn it is and what comes after it. The aim's circle shows with it
## unless it is the rival's, whose aim is nobody's to see.
func _play_kick(index: int, aim: Vector2, dive: int) -> void:
	busy = true
	var side := _shooter
	var game := s
	view.play_kick(aim, dive, func(d: int) -> Dictionary:
		_last_kick = game.kick(side, index, aim, d)
		return _last_kick, _scatter(index) if side == 0 or mode == DUO else -1.0)
	await view.landed
	if s != game:
		return
	_dive_buttons(false)
	_after_kick(_last_kick)


func _scatter(index: int) -> float:
	return Shootout.scatter(s.lineups[_shooter][index])


## The kick waits for whoever keeps to pick where to dive, with no clock, and plays at once.
func _keep() -> void:
	busy = true
	_diving = -1
	_clear_hand()
	var keeping := 1 - _shooter
	var who := P.manager_name(_seat_of(keeping))
	var hint := s.hint(_pending_aim, keeping)
	if hint != Shootout.CENTRE:
		_say("%s lo intuye: va a la %s" % [who if mode == DUO else "Tu portero", "izquierda" if hint < 0 else "derecha"], Palette.GOLD)
	elif mode == DUO:
		_say("%s: %s" % [who, T.KEEP_HELP.to_lower()])
	else:
		_say("\n".join([T.SHOTS_TIP.get(s.rival, ""), T.KEEP_HELP].filter(func(line: String) -> bool: return line != "")))
	_dive_buttons(true)
	# The tap that closed the curtain, or one left over from the last kick, must not count as the dive.
	var game := s
	await get_tree().create_timer(0.2, false).timeout
	if s != game:
		return
	busy = false
	_keeping = true
	if demo and mode == CUP:
		await get_tree().create_timer(0.8, false).timeout
		if s == game and _keeping:
			_pick_dive(Vector2(size.x - 1.0, 0))


## Three big arrows over the goal while keeping: where to dive. A tap anywhere in a third does it.
func _dive_buttons(on: bool) -> void:
	var old := hud.get_node_or_null("Dive")
	if old:
		old.queue_free()
	if not on:
		return
	var row := HBoxContainer.new()
	row.name = "Dive"
	row.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	row.grow_horizontal = Control.GROW_DIRECTION_BOTH
	row.offset_left = -330
	row.offset_right = 330
	row.offset_top = -40
	row.offset_bottom = 60
	row.add_theme_constant_override("separation", 20)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for i in 3:
		var arrow := UI.label(["◀", "●", "▶"][i], true, UI.TITLE_XL, Color(1, 1, 1, 0.75))
		arrow.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		arrow.name = "A%d" % i
		row.add_child(arrow)
	hud.add_child(row)


func _pick_dive(pos: Vector2) -> void:
	_keeping = false
	var third := size.x / 3.0
	var dive := Shootout.LEFT if pos.x < third else (Shootout.RIGHT if pos.x > 2 * third else Shootout.CENTRE)
	_say(["← A la izquierda", "Me quedo en el centro", "A la derecha →"][dive + 1], Palette.GOLD)
	var row := hud.get_node_or_null("Dive")
	if row:
		for i in 3:
			(row.get_child(i) as Label).add_theme_color_override("font_color", Palette.GOLD if i == dive + 1 else Color(1, 1, 1, 0.3))
	Input.vibrate_handheld(30)
	_play_kick(_kicker, _pending_aim, dive)


func _after_kick(kick: Dictionary) -> void:
	var result: String = kick.result
	var mine: bool = kick.side == 0 or mode == DUO
	_flash(T.RESULT[result], Palette.GOLD if (result == "goal") == mine else Palette.DANGER)
	var line := ""
	if kick.why != "" and T.WHY.has(kick.why):
		line = T.WHY[kick.why]
	elif mode == DUO:
		line = T.pick(T.AFTER["you_scored" if result == "goal" else "you_saved"], s.kicks.size())
	elif mine:
		line = T.pick(T.AFTER["you_scored" if result == "goal" else "you_missed"], s.kicks.size())
	else:
		line = T.pick(T.AFTER["they_scored" if result == "goal" else "you_saved"], s.kicks.size())
	_say(line, Palette.REPORTER)
	view.react(result == "goal")
	if s.over() and mode == CUP:
		_settle()
	var game := s
	await get_tree().create_timer(1.6, false).timeout
	if s == game:
		_next()


func _finish() -> void:
	audio.play("whistle_end")
	for c in _hand.get_children():
		c.queue_free()
	_say("")
	var end := _settle()
	if mode == DUO:
		end = {"score": _score_line(), "kind": "duo", "winner": _seat_of(0 if s.winner() == 0 else 1),
			"line": T.duo_line(P.manager_name(_seat_of(1 if s.winner() == 0 else 0)), s.kicks.size())}
	_settled = {}
	if end.kind != "lost":
		LilloFx.confetti(hud, CONFETTI)
	s = null
	_result(end)


func _score_line() -> String:
	return "%s %d - %d %s" % [P.manager_name(_seat_of(0)), s.goals[0], s.goals[1], P.manager_name(_seat_of(1))]


## Settles a decided tournament shootout once, at its deciding kick: the run moves on or spends a
## try and is saved, so closing the app before the end screen keeps the result. Returns the end
## screen's contents; empty in two-player mode.
func _settle() -> Dictionary:
	if mode != CUP or not _settled.is_empty():
		return _settled
	var end := {"score": _score_line()}
	if s.winner() == 0:
		var run: Dictionary = p.run
		if Cup.win(run):
			p.cups = int(p.cups) + 1
			p.run = null
			end.kind = "champion"
			end.line = T.pick(T.CHAMPION_LINES, s.kicks.size())
		else:
			end.kind = "won"
			end.line = "Pasas a la %s" % Cup.ROUND_NAME[run.round].to_lower()
	else:
		Cup.lose(p.run)
		end.kind = "lost"
		end.line = T.pick(T.LOSE_LINES, s.kicks.size())
	_save()
	_settled = end
	return end


## The end of a shootout over its scoreboard: who won, the score, and what next.
func _result(end: Dictionary) -> void:
	_screen("result", _result.bind(end), _home)
	var old := hud.get_node_or_null("Result")
	if old:
		old.name = "Gone"
		old.queue_free()
	var wide := _wide()
	# Sideways the card covers the scoreboard's place and carries the score itself.
	for top in [_top, _band]:
		if top:
			top.visible = not wide
	var column := UI.card(hud, 60 if wide else 220)
	column.get_parent().get_parent().name = "Result"
	match end.kind:
		"duo":
			column.add_child(UI.label("¡GANA %s!" % P.manager_name(end.winner), true, UI.TITLE_L, Palette.GOLD))
			column.add_child(UI.label(end.score, true, UI.TITLE_M, Color.WHITE))
			column.add_child(UI.label(end.line, false, UI.TEXT, Palette.REPORTER))
			column.add_child(UI.button("REVANCHA", Palette.BRAND, _duo_match, UI.BUTTON_MAIN, 88))
			column.add_child(UI.button("INICIO", Palette.SECONDARY, _home, UI.BUTTON, 64))
			return
		"champion":
			column.add_child(UI.label("¡CAMPEÓN!", true, UI.TITLE_XL, Palette.GOLD))
			column.add_child(UI.label(end.score, true, UI.TITLE_M, Color.WHITE))
			column.add_child(UI.label(end.line, false, UI.TEXT, Palette.REPORTER))
			column.add_child(UI.button("OTRO TORNEO", Palette.BRAND, _cup_begin, UI.BUTTON_MAIN, 88))
		"won":
			column.add_child(UI.label("¡GANAS!", true, UI.TITLE_XL, Palette.GOLD))
			column.add_child(UI.label(end.score, true, UI.TITLE_M, Color.WHITE))
			column.add_child(UI.label(end.line, false, UI.TEXT, Palette.REPORTER))
			var go := UI.button("SIGUIENTE RONDA", Palette.BRAND, _bracket, UI.BUTTON_MAIN, 88)
			column.add_child(go)
			LilloFx.squishy(go)
		_:
			column.add_child(UI.label("ELIMINADO", true, UI.TITLE_XL, Palette.DANGER))
			column.add_child(UI.label(end.score, true, UI.TITLE_M, Color.WHITE))
			column.add_child(UI.label(end.line, false, UI.TEXT, Palette.REPORTER))
			column.add_child(UI.label("¿REINTENTAR?", true, UI.TITLE_L, Color.WHITE))
			var again := UI.button("🔁 SÍ, OTRA VEZ", Palette.BRAND, _cup_match, UI.BUTTON_MAIN, 96)
			column.add_child(again)
			LilloFx.squishy(again)
			column.add_child(UI.button("Me rindo", Palette.SECONDARY, _give_up, UI.BUTTON, 60))
	column.add_child(UI.button("INICIO", Palette.SECONDARY, _home, UI.BUTTON, 56))


## Ends the tournament after a loss: the next one starts from the youth team.
func _give_up() -> void:
	p.run = null
	_save()
	_home()


# --- Leaving a shootout -----------------------------------------------------------------------

## Back during a shootout: the game pauses under a question, so a stray swipe never throws it away.
func _ask_to_leave() -> void:
	_let_go()
	var why := "Cuenta como derrota, pero sigues en el torneo: la repites con otra tanda." if mode == CUP else "Nadie gana esta tanda."
	_question("Leave", "¿DEJAS LA TANDA?", why, "SEGUIR JUGANDO", "SALIR", _leave)


## A question over the whole screen, the game paused under it: `stay` closes it, as back does; `go`
## runs `then`.
func _question(cover_name: String, heading: String, why: String, stay: String, go: String, then: Callable) -> void:
	get_tree().paused = true
	var cover := ColorRect.new()
	cover.name = cover_name
	cover.process_mode = Node.PROCESS_MODE_ALWAYS
	cover.color = Color(Palette.INK, 0.88)
	cover.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	cover.offset_top = -200
	cover.offset_bottom = 200
	cover.offset_left = -200
	cover.offset_right = 200
	add_child(cover)
	_asking = cover
	var column := VBoxContainer.new()
	column.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	column.grow_horizontal = Control.GROW_DIRECTION_BOTH
	column.grow_vertical = Control.GROW_DIRECTION_BOTH
	column.custom_minimum_size = Vector2(560, 0)
	column.add_theme_constant_override("separation", 20)
	cover.add_child(column)
	column.add_child(UI.label(heading, true, UI.TITLE_L, Color.WHITE))
	column.add_child(UI.label(why, false, UI.TEXT, Palette.MUTED))
	column.add_child(UI.button(stay, Palette.BRAND, _keep_playing, UI.BUTTON_MAIN, 96))
	column.add_child(UI.button(go, Palette.SECONDARY, then, UI.BUTTON, 64))


func _keep_playing() -> void:
	if _asking:
		_asking.queue_free()
	_asking = null
	get_tree().paused = false


## Abandons the shootout through the leave question: in the tournament it counts as a lost try,
## as closing the app does (the retry is a different shootout, so leaving never previews it); two
## players go home.
func _leave() -> void:
	_keep_playing()
	var curtain := get_node_or_null("Curtain")
	if curtain:
		curtain.queue_free()
	view.stop_kick()
	s = null
	busy = false
	_keeping = false
	_dragging = false
	if mode == CUP and p.run != null:
		Cup.lose(p.run)
		_save()
		_bracket()
	else:
		_home()


# --- Cards ------------------------------------------------------------------------------------

## A card drawn as a framed panel `width` wide: rarity, role, face or badge, name, stats, trick.
func _card_face(c: Dictionary, level: int, width: float, tag := "") -> Control:
	var frame := PanelContainer.new()
	var edge: Color = RARITY_COLOUR[c.rarity]
	frame.add_theme_stylebox_override("panel", LilloTheme.box(Palette.INK, edge, false, 14))
	frame.custom_minimum_size = Vector2(width, width * 1.45)
	var col := VBoxContainer.new()
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	col.add_theme_constant_override("separation", 2)
	frame.add_child(col)
	var head := "%s · %s" % [T.RARITY_NAME[c.rarity], T.ROLE_NAME[c.role]]
	col.add_child(UI.label(head, false, 16, edge, false))
	var art := _art(c, width * 0.62)
	if art:
		art.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		col.add_child(art)
	col.add_child(UI.label(c.name, true, UI.fit_size(c.name, 20, width - 24), Color.WHITE))
	var stats := "POT %d · PUN %d" % [Cards.stat(c, "pot", level), Cards.stat(c, "pun", level)]
	if c.role == Cards.KEEPER:
		stats = "ALC %d · REF %d" % [Cards.stat(c, "alc", level), Cards.stat(c, "ref", level)]
	col.add_child(UI.label(stats + ("  Nv%d" % level if level > 1 else ""), false, 17, Palette.GOLD, false))
	if c.has("trick"):
		col.add_child(UI.label(T.TRICKS_SHORT.get(c.trick, ""), false, 15, Palette.MUTED, false))
	if tag != "":
		col.add_child(UI.label(tag, true, 16, Palette.BRAND.lightened(0.3)))
	return frame


## A card's picture `size` tall: the manager's face for a legend, the drawn player otherwise.
func _art(c: Dictionary, size: float) -> Control:
	if c.rarity == Cards.LEGEND:
		return UI.avatar(c.id, size)
	var path := Cards.art(c)
	if not ResourceLoader.exists(path):
		return null
	var pic := TextureRect.new()
	pic.texture = load(path)
	pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	pic.custom_minimum_size = Vector2(size, size)
	pic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return pic


## A shooter in the hand: small, so five fit across an upright phone.
func _hand_card(c: Dictionary, level: int) -> Control:
	var frame := PanelContainer.new()
	var edge: Color = RARITY_COLOUR[c.rarity]
	frame.add_theme_stylebox_override("panel", LilloTheme.box(Palette.INK, edge, false, 12))
	frame.custom_minimum_size = Vector2(130, 214)
	var col := VBoxContainer.new()
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	col.add_theme_constant_override("separation", 0)
	frame.add_child(col)
	var art := _art(c, 100)
	if art:
		art.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		col.add_child(art)
	var name := UI.label(c.name, true, UI.fit_size(c.name, 19, 114), Color.WHITE)
	name.custom_minimum_size = Vector2(114, 0)
	col.add_child(name)
	col.add_child(UI.label("%d · %d" % [Cards.stat(c, "pot", level), Cards.stat(c, "pun", level)], true, 22, Palette.GOLD, false))
	if c.has("trick"):
		col.add_child(UI.label(T.TRICKS_SHORT.get(c.trick, ""), false, 16, edge, false))
	return frame
