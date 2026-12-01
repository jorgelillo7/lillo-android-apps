extends Control
## El Gran Llorón: home, who you are, the draw, a shop before every asalto, the clash replayed from
## the arena's event log, the repesca, the chronicle for the group and the weekly jornada.
## Options after `--`: --me=<seat>, --seed=N, --level=N, --demo (the player's side shops and plays
## by itself, for screenshots), --screen=home|who|jornada|help|tutorial (the first tournament's
## first shop; --steps=N follows N steps of its walk-through).

const C := preload("res://game/catalog.gd")
const Market := preload("res://game/market.gd")
const Arena := preload("res://game/arena.gd")
const AI := preload("res://game/ai.gd")
const Tournament := preload("res://game/tournament.gd")
const Progress := preload("res://game/progress.gd")
const Chronicle := preload("res://game/chronicle.gd")
const Palette := preload("res://game/palette.gd")
const ArenaView := preload("res://view/arena_view.gd")
const UI := preload("res://view/ui.gd")
const ShopCard := preload("res://view/shop_card.gd")
const Android := preload("res://view/android.gd")

const SAVE_KEY := "progress"
## What a buyout does to the coming asalto, said on its banner (C.DEBUT_FORM, C.STEP_UP).
const DEBUT_LINE := "\nAún no conoce el vestuario:\neste asalto juega a medio gas"
const STEP_UP_LINE := "\nTu canterano se sale:\neste asalto juega como un fichaje"

var p := {}
var t: Tournament
## The last link the game was opened with, so coming back does not take it in twice.
var last_link := ""
var jornada := false
var demo := false
var forced_seed := -1
var forced_level := -1
var coach_steps := 0
var arena: ArenaView
var hud: Control
var top: Control
var panel: Control
var momentum_bar: Control
var busy := false
var sell_layer: Control
var audio: LilloAudio


func _ready() -> void:
	if LilloCapture.rehost(self):
		return
	theme = LilloTheme.build(UI.BODY_FONT, Palette.BRAND, Palette.INK)
	p = Progress.fresh().merged(JSON.parse_string(LilloSettings.read(SAVE_KEY, "{}")) as Dictionary, true)
	var screen := ""
	for arg in OS.get_cmdline_user_args():
		if arg == "--demo":
			demo = true
		elif arg.begins_with("--me="):
			p["identity"] = arg.get_slice("=", 1)
		elif arg.begins_with("--seed="):
			forced_seed = int(arg.get_slice("=", 1))
		elif arg.begins_with("--level="):
			forced_level = int(arg.get_slice("=", 1))
		elif arg.begins_with("--screen="):
			screen = arg.get_slice("=", 1)
		elif arg.begins_with("--steps="):
			coach_steps = int(arg.get_slice("=", 1))
	audio = LilloAudio.new(_sounds())
	add_child(audio)
	# Soft: the whole mix 6 dB down (the league found the first sounds too much).
	AudioServer.set_bus_volume_db(0, -6.0)
	audio.click_on_buttons("click")
	arena = ArenaView.new()
	add_child(arena)
	arena.sound.connect(func(name: String, pitch: float) -> void: audio.play(name, pitch))
	arena.callout.connect(func(text: String) -> void: LilloFx.toast(hud, text, Palette.GOLD, Palette.INK, 1.2))
	arena.momentum.connect(_on_momentum)
	hud = Control.new()
	hud.set_anchors_preset(Control.PRESET_FULL_RECT)
	hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(hud)
	add_child(LilloCapture.new())
	if screen == "who" or (p["identity"] == "" and not demo):
		_pick_identity()
	elif screen == "jornada":
		_jornada_table()
	elif screen == "help":
		_help()
	elif screen == "tutorial":
		_first_shop()
	elif demo:
		if p["identity"] == "":
			p["identity"] = C.GUEST
		_start(false)
	else:
		_home()
	if not demo:
		_import_copied_codes()


## Coming back to the game (from WhatsApp, say) brings in the week's codes copied there or in
## the link it was opened with.
func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_RESUMED and not demo and t == null:
		_import_copied_codes()


## Adds every code of this week's jornada found in the link the game was opened with (the /j/
## page's button) and in what was copied (one message or a whole chat), and says whose; quiet when
## there is none or all were already in.
func _import_copied_codes() -> void:
	var text := Android.opened_link().uri_decode()
	if text == last_link:
		text = ""
	else:
		last_link = text
	if DisplayServer.clipboard_has():
		text += "\n" + DisplayServer.clipboard_get()
	var week := Progress.jornada_week(int(Time.get_unix_time_from_system()))
	var known := Progress.week_codes(p, week)
	var names := []
	for code in Chronicle.find_codes(text):
		var d := Chronicle.decode(code)
		if d["week"] != week or known.get(d["seat"], "") == code or d["seat"] == p["identity"]:
			continue
		Progress.add_jornada_code(p, week, d["seat"], code)
		names.append(C.real(d["seat"]).get("name", "un amigo"))
	if names.is_empty():
		return
	_save()
	LilloFx.toast(hud, "Jornada: añadido %s" % ", ".join(names), Color.WHITE, Palette.INK, 2.4)


func _save() -> void:
	if not demo:
		LilloSettings.write(SAVE_KEY, JSON.stringify(p))


func _clear() -> void:
	for child in hud.get_children():
		child.queue_free()
	top = null
	panel = null
	momentum_bar = null


# --- Home, who you are, the jornada's table ----------------------------------------------------

func _home() -> void:
	_clear()
	# Your canteranos warm up on the pitch below the menu.
	arena.show_squads([Market.starting_squad(), []], Palette.kits(p["identity"], C.GUEST if p["identity"] != C.GUEST else "fabio"))
	var column := UI.card(hud, 120)
	var art := "res://assets/art/keyart.png"
	if ResourceLoader.exists(art):
		var hero := TextureRect.new()
		hero.texture = load(art)
		hero.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		hero.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		# Shorter on a tablet upright, where the 720-unit width leaves the least height.
		hero.custom_minimum_size = Vector2(0, clampf(get_viewport().get_visible_rect().size.y - 1000.0, 140.0, 300.0))
		hero.mouse_filter = Control.MOUSE_FILTER_IGNORE
		column.add_child(hero)
		LilloFx.pop_in(hero)
	column.add_child(UI.label("EL GRAN LLORÓN", true, UI.TITLE_XL, Palette.GOLD))
	var me := C.real(p["identity"])
	column.add_child(UI.label("%s · %s" % [me.get("name", "Tú") if p["identity"] != C.GUEST else "Tú",
		me.get("house", "")], false, UI.TEXT, Color.WHITE))
	column.add_child(UI.label("División: %s" % Progress.division(p), true, UI.TITLE_M, Palette.GOLD))
	column.add_child(_chips([
		["CÓMO GANAR", "", ""],
		["★ " + C.power(p["identity"])["name"], C.power(p["identity"])["name"].to_upper(), _power_lines(p["identity"])],
		["PALMARÉS · %d títulos" % p["titles"], "TU PALMARÉS",
			"Títulos: %d\nGrandes Llorones: %d\nFinales ganadas a %d de los 7" % [p["titles"], p["llorones"], Progress.final_trophies(p)]],
	]))
	var nemesis := Progress.nemesis(p)
	if not nemesis.is_empty():
		column.add_child(UI.label("%s te ha eliminado %d %s. Revancha." % [C.real(nemesis["id"])["name"],
			nemesis["times"], "vez" if nemesis["times"] == 1 else "veces"], false, UI.TEXT, Palette.GOLD))
	column.add_child(LilloTheme.button("TORNEO", func() -> void: _start(false), UI.BUTTON_MAIN, 92))
	var week := Progress.jornada_week(int(Time.get_unix_time_from_system()))
	var official := not Progress.played_jornada(p, week, p["identity"])
	var event: Dictionary = C.event_of(week)
	var jornada_text := "JORNADA %d · %s" % [week % 100, event["name"]] if official else "JORNADA %d · ya jugada, ahora es práctica" % (week % 100)
	if not p["tutorial_done"]:
		jornada_text = "JORNADA %d · se abre tras tu primer torneo" % (week % 100)
	var play := UI.button(jornada_text, Palette.SECONDARY, func() -> void: _start(true), UI.BUTTON, 80, p["tutorial_done"])
	column.add_child(play)
	if Progress.jornada_is_new(p, week):
		play.add_child(_new_badge("JORNADA NUEVA"))
	var rows := Chronicle.table(Progress.week_codes(p, week))
	if not rows.is_empty():
		column.add_child(_results_line(rows))
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	var table := UI.button("TABLA DE LA JORNADA" + (" · %d" % rows.size() if not rows.is_empty() else ""),
		Palette.SECONDARY, _jornada_table, UI.BUTTON, 70)
	table.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(table)
	var who := UI.button("CAMBIAR MANAGER", Palette.SECONDARY, _pick_identity, UI.BUTTON, 70)
	var sound := UI.button("SONIDO: SÍ" if audio.sound_on else "SONIDO: NO", Palette.SECONDARY, func() -> void:
		audio.set_sound(not audio.sound_on)
		_home(), UI.BUTTON, 70)
	who.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(who)
	column.add_child(row)
	column.add_child(sound)
	column.add_child(UI.label("versión %s" % ProjectSettings.get_setting("application/config/version"), false, UI.TEXT_S, Palette.MUTED))


## A gold tag over the top-right corner of a button, pulsing gently: something new behind it.
static func _new_badge(text: String) -> Control:
	var badge := PanelContainer.new()
	badge.add_theme_stylebox_override("panel", LilloTheme.box(Palette.GOLD, Palette.GOLD.darkened(0.4), false, 12))
	badge.anchor_left = 1
	badge.anchor_right = 1
	badge.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	badge.offset_right = -10
	badge.offset_top = -16
	badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	badge.add_child(UI.label(" %s " % text, true, UI.TITLE_S, Palette.INK, false, false))
	var pulse := badge.create_tween().set_loops()
	pulse.tween_property(badge, "modulate:a", 0.7, 0.7)
	pulse.tween_property(badge, "modulate:a", 1.0, 0.7)
	return badge


## This week's results from the codes in (`rows`, best first) as one line: who leads and who is
## at the bottom, and how many are in.
func _results_line(rows: Array) -> Control:
	var ends := [rows[0]] if rows.size() == 1 else [rows[0], rows[-1]]
	var parts := ends.map(func(row): return "%s %s" % [C.real(row["seat"])["name"], Chronicle.RESULT_NAME[row["result"]].to_lower()])
	return UI.label("Esta jornada (%d): %s" % [rows.size(), " · ".join(parts)], false, UI.TEXT_S, Palette.GOLD)


func _pick_identity() -> void:
	_clear()
	arena.show_squads([[], []])
	var column := UI.card(hud, 160)
	column.add_child(UI.label("¿QUIÉN ERES?", true, UI.TITLE_XL, Palette.GOLD))
	column.add_child(UI.label("Tu silla en la liga, con su poder. Tus amigos serán los rivales.", false, UI.TEXT, Color.WHITE))
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 10)
	grid.add_theme_constant_override("v_separation", 10)
	for m in C.MANAGERS + [C.GUEST_INFO]:
		var id: String = m["id"]
		var text: String = "%s\n%s" % [m["name"], m["house"]] if id != C.GUEST else "Invitado\nLos del Sofá"
		text += "\n★ " + C.power(id)["name"]
		var b := UI.button(text, Palette.fill(id), func() -> void:
			p["identity"] = id
			_save()
			_home(), UI.TEXT_S, 112)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var face := "res://assets/avatars/%s.png" % id
		if ResourceLoader.exists(face):
			b.icon = load(face)
			b.expand_icon = true
			b.add_theme_constant_override("icon_max_width", 76)
			b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		grid.add_child(b)
	column.add_child(grid)


func _jornada_table() -> void:
	_clear()
	var week := Progress.jornada_week(int(Time.get_unix_time_from_system()))
	var column := UI.card(hud, 160)
	column.add_child(UI.label("JORNADA %d" % (week % 100), true, UI.TITLE_XL, Palette.GOLD))
	var rows := Chronicle.table(Progress.week_codes(p, week))
	if rows.is_empty():
		column.add_child(UI.label("Aún no hay resultados. Juega la jornada y pega aquí los códigos que manden tus amigos al grupo.", false, UI.TEXT, Color.WHITE))
	for row in rows:
		var name: String = C.real(row["seat"])["name"]
		var colour := Palette.GOLD if row["result"] == "champion" else (Palette.DANGER if row["result"] == "gran_lloron" else Color.WHITE)
		column.add_child(UI.label("%s · %s" % [name, Chronicle.RESULT_NAME[row["result"]]], false, UI.TEXT, colour))
	column.add_child(UI.label("Los códigos pegados traen el equipo real de ese amigo a tu jornada.", false, UI.TEXT_S, Palette.MUTED))
	column.add_child(UI.label("Toca el enlace que manda un amigo y pulsa ABRIR EN EL JUEGO: su código entra solo. También vale copiar sus mensajes y volver aquí.", false, UI.TEXT_S, Palette.MUTED))
	column.add_child(UI.button("PEGAR CÓDIGOS DEL GRUPO", Palette.SECONDARY, func() -> void:
		var added := 0
		for pasted in Chronicle.find_codes(DisplayServer.clipboard_get()):
			var d := Chronicle.decode(pasted)
			if d["week"] == week:
				Progress.add_jornada_code(p, week, d["seat"], pasted)
				added += 1
		if added == 0:
			LilloFx.toast(hud, "No hay códigos de esta jornada en lo copiado", Color.WHITE, Palette.INK, 1.6)
			return
		_save()
		_jornada_table(), 22, 76))
	column.add_child(UI.button("INICIO", Palette.SECONDARY, _home, UI.BUTTON, 70))


# --- The tournament ----------------------------------------------------------------------------

func _start(weekly: bool) -> void:
	jornada = weekly
	var week := Progress.jornada_week(int(Time.get_unix_time_from_system()))
	var seed := week if weekly else (forced_seed if forced_seed >= 0 else randi())
	var level: int = C.JORNADA_LEVEL if weekly else (forced_level if forced_level > 0 else p["level"])
	var ghosts := {}
	if weekly and p["jornada"]["week"] == week:
		for seat in p["jornada"]["codes"]:
			var d := Chronicle.decode(p["jornada"]["codes"][seat])
			if not d.is_empty():
				ghosts[seat] = d["squads"]
	t = Tournament.new(seed, level, p["identity"], not p["tutorial_done"] and not weekly and not demo, ghosts)
	if weekly:
		t.pool["event"] = C.event_of(week)["id"]
	if demo:
		t.player_rally = C.RALLY_AUTO
	_draw_ceremony()


func _draw_ceremony() -> void:
	_clear()
	var rival := t.rival_id()
	arena.show_squads([t.managers[t.me]["squad"], t.managers[rival]["squad"]], _kits())
	# Low on the screen: the rival's line-up, the news, stays in sight above it.
	var column := UI.card(hud, _low_card_top())
	column.add_child(UI.label(t.stage_name(), true, UI.TITLE_L, Palette.GOLD))
	column.add_child(_versus(t.me, rival))
	# The rest in one glance: the details wait behind small buttons.
	var info := t.info(rival)
	var toc: Dictionary = C.TOC[info["toc"]]
	var duels := []
	for d in t.duels:
		var text := "%s  vs  %s" % [t.info(d["ids"][0])["name"], t.info(d["ids"][1])["name"]]
		duels.append(("repesca · " if d["bracket"] == Tournament.REPESCA else "") + text)
	var chips := _chips([
		[toc["name"], toc["name"].to_upper(), "%s (%s)\n%s" % [info["name"], info["house"], toc["rule"]]],
		["★ " + C.power(rival)["name"], C.power(rival)["name"].to_upper(), _power_lines(rival)],
		["VER CUADRO", t.stage_name(), "\n".join(duels)],
	] + ([[C.event_of(t.seed)["name"].to_upper(), C.event_of(t.seed)["name"].to_upper(), C.event_of(t.seed)["rule"]]]
		if jornada else []))
	column.add_child(chips)
	var d := t.player_duel()
	if d["coin"] != "":
		column.add_child(UI.label("Moneda de Rubén: ¡%s!" % d["coin"].to_upper(), true, UI.TITLE_S, Palette.GOLD))
	var said := t.line(rival, "draw")
	if said != "":
		column.add_child(UI.label("\"%s\"" % said, false, UI.TEXT_S, Palette.MUTED))
	var go := func() -> void:
		_clear()
		_open_asalto()
	column.add_child(LilloTheme.button("AL MERCADO", go, UI.BUTTON_MAIN, 88))
	if demo:
		await get_tree().create_timer(1.2).timeout
		if is_instance_valid(column):
			go.call()


## The first tournament's first shop straight away, `coach_steps` of its walk-through taken.
func _first_shop() -> void:
	if p["identity"] == "":
		p["identity"] = "ruben"
	p["tutorial_done"] = false
	_start(false)
	_clear()
	await _open_asalto()
	for k in coach_steps:
		var step := t.coach_step()
		if step.get("index", -1) >= 0:
			_buy(step["index"])


## Whether the first shop's walk-through shows: the first tournament, until the player skips it.
func _coaching() -> bool:
	return not demo and not p["tutorial_done"] and t.coaching()


## The walk-through's line for `step` (Tournament.coach_step), numbered.
func _coach_text(step: Dictionary) -> String:
	var rival: String = t.info(t.rival_id())["name"]
	var lesson := t.lesson_type()
	match step["step"]:
		"buy":
			return "1/3 · Ficha la pareja de %s: le ganan a lo que más lleva %s." % [UI.TYPE_PLURAL[lesson], rival]
		"fuse":
			return "2/3 · Ficha un %s más: tres iguales se fusionan en uno de nivel 2, mucho más fuerte." % UI.TYPE_NAME[lesson].to_lower()
	return "3/3 · ¡A la arena! Tu equipo juega solo; pulsa ¡VAMOS! una vez para darle un empujón."


## A gold frame with a dark rim pulsing round `target`, the one control the walk-through points
## at; the rim keeps it seen on the orange button and the cream cards alike.
static func _spotlight(target: Control) -> void:
	var frame := Control.new()
	frame.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	# Over the neighbouring cards, which are drawn after it.
	frame.z_index = 1
	for ring in [[14.0, Palette.INK, 6], [9.0, Palette.GOLD, 8]]:
		var edge := Panel.new()
		var style := StyleBoxFlat.new()
		style.bg_color = Color(0, 0, 0, 0)
		style.border_color = ring[1]
		style.set_border_width_all(ring[2])
		style.set_corner_radius_all(24)
		edge.add_theme_stylebox_override("panel", style)
		edge.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		edge.offset_left = -ring[0]
		edge.offset_top = -ring[0]
		edge.offset_right = ring[0]
		edge.offset_bottom = ring[0]
		edge.mouse_filter = Control.MOUSE_FILTER_IGNORE
		frame.add_child(edge)
	target.add_child(frame)
	var pulse := frame.create_tween().set_loops()
	pulse.tween_property(frame, "modulate:a", 0.55, 0.5)
	pulse.tween_property(frame, "modulate:a", 1.0, 0.5)


## Whether buying `card` gives the squad a synergy it lacks (a promesa counts once grown).
static func _completes_synergy(squad: Array, card: Dictionary) -> bool:
	if card["star"] == "" and Market.kind(card) == C.PROSPECT:
		card = {"type": card["type"], "star": "", "kind": C.SINGLE}
	var before := Arena.synergies(squad).size()
	var after := Arena.synergies(Market.place_card(squad, card)["squad"]).size()
	return after > before


## Where a card sits when what is above it matters (the rival's half of the pitch).
func _low_card_top() -> float:
	return get_viewport().get_visible_rect().size.y * 0.42


## The two faces of a duel side by side with a VS between them, each name under its face,
## popping in one after the other.
func _versus(left: String, right: String) -> Control:
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 10)
	var sides := [left, "", right]
	for k in sides.size():
		var part: Control
		if sides[k] == "":
			part = UI.label("VS", true, UI.TITLE_XL, Palette.GOLD, true, false)
		else:
			var face := VBoxContainer.new()
			face.custom_minimum_size = Vector2(190, 0)
			face.add_theme_constant_override("separation", 2)
			var avatar := UI.avatar(sides[k], 116)
			if avatar:
				avatar.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
				face.add_child(avatar)
			face.add_child(UI.label(t.info(sides[k])["name"], true, UI.TITLE_S, Palette.GOLD if sides[k] == t.me else Color.WHITE, true, false))
			part = face
		part.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		row.add_child(part)
		LilloFx.pop_in(part, 0.15 * k)
	return row


## Small buttons in a centred row, each [label, popup title, popup text]: the details of a screen
## a tap away instead of in paragraphs.
func _chips(items: Array) -> Control:
	var row := HFlowContainer.new()
	row.alignment = FlowContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("h_separation", 8)
	row.add_theme_constant_override("v_separation", 8)
	for item in items:
		var open := func() -> void: _popup(item[1], item[2])
		if item[1] == "":
			open = _help
		var chip := UI.button(item[0], Palette.SYNERGY.darkened(0.2) if item[1] == "" else Palette.SECONDARY, open, UI.TEXT_S, 50)
		chip.custom_minimum_size.x = 0
		row.add_child(chip)
	return row


## How to play and how to climb to Champions (C.HELP), scrolling, over the home.
func _help() -> void:
	_clear()
	var column := UI.card(hud, 60)
	column.add_child(UI.label("CÓMO GANAR", true, UI.TITLE_L, Palette.GOLD))
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(0, get_viewport().get_visible_rect().size.y * 0.66)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	var list := VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation", 14)
	for part in C.HELP:
		list.add_child(UI.label(part[0], true, UI.TITLE_S, Palette.GOLD, true, true))
		list.add_child(UI.label(part[1], false, UI.TEXT_S, Color.WHITE, false, true))
	scroll.add_child(list)
	column.add_child(scroll)
	column.add_child(LilloTheme.button("VOLVER", _home, UI.BUTTON_MAIN, 76))


## A card over the screen with `title` and `text`, closed with a tap anywhere.
func _popup(title: String, text: String) -> void:
	var blocker := ColorRect.new()
	blocker.color = Color(0, 0, 0, 0.6)
	blocker.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	blocker.mouse_filter = Control.MOUSE_FILTER_STOP
	hud.add_child(blocker)
	blocker.gui_input.connect(func(event: InputEvent) -> void:
		if event is InputEventMouseButton and event.pressed:
			blocker.queue_free())
	var column := UI.card(blocker, 360)
	column.add_child(UI.label(title, true, UI.TITLE_L, Palette.GOLD))
	column.add_child(UI.label(text, false, UI.TEXT, Color.WHITE))
	column.add_child(UI.button("VALE", Palette.SECONDARY, blocker.queue_free, UI.BUTTON, 64))
	LilloFx.pop_in(column)


## A seat's power for a popup: what goes for it and, when there is one, what goes against it.
func _power_lines(id: String) -> String:
	var power := C.power(id)
	var text: String = "A favor: %s." % power["good"]
	if power["bad"] != "":
		text += "\n\nEn contra: %s." % power["bad"]
	return text


func _open_asalto() -> void:
	var missed := t.take_missed()
	var events := t.open_asalto()
	var fresh: Array = events["against_you"]
	events["against_you"] = missed + fresh
	_show_lines()
	_build_top()
	_build_shop()
	for a in events["against_you"]:
		await _banner("¡CLAUSULAZO!", "%s se lleva a %s por %d M\n\"%s\"%s" % [t.info(a["thief"])["name"], a["star"],
			a["paid"], _said(a["thief"], "buyout"), STEP_UP_LINE if fresh.has(a) else ""], Palette.DANGER, 2.6)
		await _jinx_banner(a["star"], a)
	if events["veda"] != "":
		await _banner("SE ABRIÓ LA VEDA", "%s clausula y todos se animan" % t.info(events["veda"])["name"], Palette.DANGER, 2.0)
	if demo:
		await get_tree().create_timer(0.8).timeout
		var rival := t.rival_id()
		AI.shop_turn(t.managers[t.me], {"rival_seen": t.managers[rival]["squad"], "rival": t.managers[rival],
			"league": [t.managers[rival]], "pool": t.pool, "rng": t.stream(["demo", t.lockstep]), "skill": 1.0, "keep": 0.0, "toc": ""})
		_show_lines()
		_build_top()
		_build_shop()
		await get_tree().create_timer(1.6).timeout
		_fight()


## A seat's power in one line: its name, the good side and the bad side.
func _power_text(id: String) -> String:
	var power := C.power(id)
	var text: String = "★ %s: %s" % [power["name"], power["good"].left(1).to_lower() + power["good"].substr(1)]
	if power["bad"] != "":
		text += ". " + power["bad"]
	return text + "."


## Every effect in assets/sounds (tools/generate_sounds.py), all soft.
func _sounds() -> Dictionary:
	var effects := {}
	for name in ["click", "kick", "whistle", "whistle_end", "clausulazo", "buy", "fusion"]:
		effects[name] = load("res://assets/sounds/%s.wav" % name)
	return effects


## The body colours of the player's duel: [the player's, the rival's].
func _kits() -> Array:
	return Palette.kits(t.me, t.rival_id())


## Lillogafe's buyout: the star got injured or fired up (nothing for anyone else).
func _jinx_banner(star: String, outcome: Dictionary) -> void:
	if outcome.get("injured", false):
		await _banner("¡Y SE LESIONA!", "El gafe ataca de nuevo: %s se pierde\neste asalto" % star, Palette.DANGER, 2.4)
	elif outcome.get("fired", false):
		await _banner("¡SE VIENE ARRIBA!", "La IA de Farolillo acierta: %s juega\na tope (+50%%) lo que queda de duelo" % star, Palette.GOLD.darkened(0.35), 2.4)


func _said(id: String, moment: String) -> String:
	var text := t.line(id, moment)
	return text if text != "" else t.line("reporter", moment)


## Both line-ups on the pitch; `before`, the player's squad before a buy, makes the newcomers drop in.
func _show_lines(before := []) -> void:
	var squad: Array = t.managers[t.me]["squad"]
	arena.show_squads([squad, t.managers[t.rival_id()]["squad"]], _kits(), _arrivals(before, squad))


## Indices of `after` with no matching player in `before` (same type, level, star and promesa).
static func _arrivals(before: Array, after: Array) -> Array:
	if before.is_empty():
		return []
	var left := before.duplicate()
	var out := []
	for i in after.size():
		var u: Dictionary = after[i]
		var found := -1
		for k in left.size():
			var b: Dictionary = left[k]
			if b["type"] == u["type"] and b["level"] == u["level"] and b["star"] == u["star"] \
					and b.get("prospect", false) == u.get("prospect", false):
				found = k
				break
		if found < 0:
			out.append(i)
		else:
			left.remove_at(found)
	return out


## The two plates; `hearts`, when given, shows those instead of the duel's (the asalto on screen
## has not been settled for the eye yet). `fight` cuts them to face, name and hearts, so the
## pitch keeps the room while the ball flies.
func _build_top(hearts := [], fight := false) -> void:
	if top:
		top.queue_free()
	var d := t.player_duel()
	var me := t.player_side()
	var rival := t.rival_id()
	top = VBoxContainer.new()
	top.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	top.offset_top = 34
	top.offset_left = 14
	top.offset_right = -14
	top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.add_child(top)
	var plates := HBoxContainer.new()
	plates.add_theme_constant_override("separation", 8)
	top.add_child(plates)
	var shown: Array = hearts if not hearts.is_empty() else d["hearts"]
	plates.add_child(_plate(t.info(t.me), t.me, shown[me], t.managers[t.me]["squad"], "Caja · %d M" % t.managers[t.me]["money"], fight))
	var vs := UI.label("VS", true, UI.TITLE_L, Palette.GOLD)
	vs.autowrap_mode = TextServer.AUTOWRAP_OFF
	vs.custom_minimum_size = Vector2(78, 0)
	vs.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	plates.add_child(vs)
	var info := t.info(rival)
	plates.add_child(_plate(info, rival, shown[1 - me], t.managers[rival]["squad"],
		C.TOC[info["toc"]]["name"] + " · %d M" % t.managers[rival]["money"], fight))
	var stage := "FIN DEL DUELO" if d["winner"] != "" else "ASALTO %d" % (d["asalto"] + 1)
	# On a dark pill: it sits over the stands.
	var stage_line := PanelContainer.new()
	stage_line.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	stage_line.add_theme_stylebox_override("panel", LilloTheme.box(Color(Palette.INK, UI.CARD_OPACITY), Color(0, 0, 0, 0), false, 14))
	stage_line.add_child(UI.label(" %s · %s · %s " % [t.stage_name(), stage, C.DIVISIONS[t.level - 1].to_upper()], false, UI.TEXT_S, Color.WHITE, false, false))
	top.add_child(stage_line)


## A seat's plate: its dark tone behind white text, its home kit as the lip.
func _plate(info: Dictionary, id: String, hearts: int, squad: Array, toc: String, fight := false) -> Control:
	var plate := PanelContainer.new()
	plate.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	plate.add_theme_stylebox_override("panel", LilloTheme.box(Palette.fill(id), Palette.KITS[id]["home"], false, 22))
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 0)
	plate.add_child(column)
	var face := HBoxContainer.new()
	face.alignment = BoxContainer.ALIGNMENT_CENTER
	face.add_theme_constant_override("separation", 6)
	column.add_child(face)
	var avatar := UI.avatar(id, 52)
	if avatar:
		avatar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		face.add_child(avatar)
	# One line beside the face: a size down so the longest nickname still fits half the screen.
	var name := UI.label(info["name"], true, UI.TITLE_M - 4 if avatar else UI.TITLE_M, Color.WHITE, true, avatar == null)
	face.add_child(name)
	if not fight:
		# One line each, so both plates stand as tall: the house, then the habit (or the cash).
		for line in [[info["house"], Color.WHITE], [toc, Palette.MUTED], ["★ " + C.power(id)["name"], Palette.GOLD]]:
			var l := UI.label(line[0], false, UI.TEXT_S, line[1], true, false)
			l.clip_text = true
			l.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
			column.add_child(l)
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	column.add_child(row)
	for i in C.HEARTS:
		var heart: Control = UI.art_icon("heart" if i < hearts else "heart-lost", 34)
		if heart == null:
			heart = UI.Heart.new()
			heart.full = i < hearts
			heart.custom_minimum_size = Vector2(36, 32)
		row.add_child(heart)
	if fight:
		return plate
	var shape := Market.counts(squad)
	var chips := HBoxContainer.new()
	chips.alignment = BoxContainer.ALIGNMENT_CENTER
	chips.add_theme_constant_override("separation", 4)
	for type in [C.DEF, C.FWD, C.WNG]:
		var chip := PanelContainer.new()
		chip.add_theme_stylebox_override("panel", LilloTheme.box(Palette.TYPE[type], Palette.TYPE[type].darkened(0.4), false, 8))
		chip.add_child(UI.label(" %d %s " % [shape[type], UI.TYPE_SHORT[type]], true, UI.TITLE_S, Color.WHITE, true, false))
		chips.add_child(chip)
	column.add_child(chips)
	return plate


# --- Shop ------------------------------------------------------------------------------------

func _build_shop() -> void:
	if panel:
		panel.queue_free()
	if is_instance_valid(sell_layer):
		sell_layer.queue_free()
	var me: Dictionary = t.managers[t.me]
	var rival_id := t.rival_id()
	var rival: Dictionary = t.managers[rival_id]
	var answer := Market.counter_for(Market.counts(rival["squad"]))
	var box := VBoxContainer.new()
	box.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	box.grow_vertical = Control.GROW_DIRECTION_BEGIN
	box.offset_left = 14
	box.offset_right = -14
	box.offset_bottom = -24
	box.add_theme_constant_override("separation", 8)
	hud.add_child(box)
	panel = box
	var coach := t.coach_step() if _coaching() else {}
	if coach.is_empty():
		box.add_child(_tip(_tip_text(rival_id, answer)))
	else:
		var tip := _tip(_coach_text(coach))
		var skip := UI.button("SALTAR\nTUTORIAL", Palette.SECONDARY, func() -> void:
			Progress.skip_tutorial(p)
			_save()
			_build_shop(), UI.TEXT_S, 60)
		tip.get_child(0).add_child(skip)
		box.add_child(tip)
	var stars := HFlowContainer.new()
	stars.alignment = FlowContainer.ALIGNMENT_CENTER
	stars.add_theme_constant_override("h_separation", 8)
	for i in me["squad"].size():
		var u: Dictionary = me["squad"][i]
		if u["star"] != "":
			stars.add_child(UI.button("BLINDAR %s · %d M\ncláusula %d" % [u["star"], C.SHIELD_COST, u["clause"]],
				Palette.SECONDARY, func() -> void:
					t.shield(i)
					_build_shop(), UI.TEXT_S, 64, me["money"] >= C.SHIELD_COST))
	for i in rival["squad"].size():
		var u: Dictionary = rival["squad"][i]
		if u["star"] != "" and not rival.has("ghost") and not u.get("injured", false):
			stars.add_child(UI.button("CLAUSULAZO %s\n%d M" % [u["star"], u["clause"]], Palette.DANGER, func() -> void:
				var name: String = u["star"]
				var got := t.buyout(i)
				if not got.is_empty():
					_show_lines()
					_build_top()
					_build_shop()
					await _banner("¡CLAUSULAZO!", "Te llevas a %s%s\n%s" % [name,
						"" if got["injured"] or got["fired"] else DEBUT_LINE, C.LINES["reporter"]["buyout"][0]], Palette.DANGER, 2.2)
					await _jinx_banner(name, got)
				_build_shop(), UI.TEXT_S, 64, me["money"] >= u["clause"]))
	if stars.get_child_count() > 0:
		box.add_child(stars)
	var cards := HBoxContainer.new()
	cards.add_theme_constant_override("separation", 6)
	for i in t.shop.size():
		var card := _card(t.shop[i], i, me, answer)
		if not coach.is_empty():
			if coach["index"] == i:
				_spotlight(card)
			elif not card.disabled:
				card.modulate = Color(0.62, 0.62, 0.68)
		cards.add_child(card)
	box.add_child(cards)
	var actions := HBoxContainer.new()
	actions.add_theme_constant_override("separation", 8)
	var money := VBoxContainer.new()
	money.custom_minimum_size = Vector2(112, 0)
	money.alignment = BoxContainer.ALIGNMENT_CENTER
	money.add_theme_constant_override("separation", -4)
	var coin := UI.art_icon("coin", 40)
	if coin:
		money.add_child(coin)
	money.add_child(UI.label("%d M" % me["money"] if coin else "CAJA\n%d M" % me["money"], true, UI.TITLE_M, Palette.GOLD, true, false))
	actions.add_child(money)
	var sell := UI.button("VENDER", Palette.SECONDARY, _sell_panel, UI.BUTTON, 80)
	sell.custom_minimum_size.x = 112
	actions.add_child(sell)
	var reroll := UI.button("RENOVAR\n%d M" % t.reroll_cost(), Palette.SECONDARY, func() -> void:
		t.reroll()
		_build_shop(), 20, 80, me["money"] >= t.reroll_cost())
	reroll.custom_minimum_size.x = 124
	actions.add_child(reroll)
	var go := LilloTheme.button("¡A LA ARENA!", _fight, UI.BUTTON_MAIN, 80)
	go.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	actions.add_child(go)
	if coach.get("step", "") == "arena":
		_spotlight(go)
	box.add_child(actions)
	var legend := HBoxContainer.new()
	legend.alignment = BoxContainer.ALIGNMENT_CENTER
	legend.add_theme_constant_override("separation", 10)
	legend.add_child(UI.triangle())
	var have := Arena.synergies(me["squad"])
	var names := have.map(func(s): return s["name"])
	var rules := "\n\n".join(C.SYNERGIES.map(func(s): return s["name"] + (" (LA TIENES)" if names.has(s["name"]) else "") + ": " + s["rule"]))
	var synergy := UI.button("MEZCLAS %d/%d" % [have.size(), C.SYNERGIES.size()], Palette.SYNERGY.darkened(0.2), func() -> void:
		_popup("MEZCLAS", "Tres iguales se fusionan en uno de nivel 2. Y mezclar tipos suma:\n\n" + rules), UI.TEXT_S, 44)
	synergy.custom_minimum_size.x = 0
	legend.add_child(synergy)
	box.add_child(legend)


func _card(card: Dictionary, index: int, me: Dictionary, answer: String) -> Button:
	var type: String = card["type"]
	var cost := Market.price(card)
	var star: bool = card["star"] != ""
	var kind := Market.kind(card)
	var fill: Color = Palette.GOLD.darkened(0.25) if star else Palette.TYPE[type]
	var affordable: bool = me["money"] >= cost and Market.available(t.pool, card)
	var better_keeper := false
	if type == C.GK:
		for u in me["squad"]:
			if u["type"] == C.GK and Market.power(u) >= Market.power(Market.unit_for(card)):
				better_keeper = true
	affordable = affordable and not better_keeper
	var view_size := get_viewport().get_visible_rect().size
	# Sideways the pitch has little height to spare: a shorter card.
	var wide := view_size.x > view_size.y
	var title: String = card["star"] if star else UI.TYPE_NAME[type]
	var subtitle: String = UI.ABILITY_NAME[type] if star else UI.CARD_ROLE[type]
	var badge := "★★★" if star else ""
	if not star and kind == C.PAIR:
		badge = "×2"
		subtitle = "pareja −%d M" % C.PAIR_DISCOUNT
	elif not star and kind == C.PROSPECT:
		badge = "PROMESA"
		subtitle = "crece en 1 asalto"
	var ribbons := []
	var same: int = me["squad"].filter(func(u): return u["star"] == "" and u["type"] == type and u["level"] == 1).size()
	var adds := Market.adds(card)
	if adds > 0 and same + adds >= 3:
		ribbons.append(["¡FUSIÓN!", Palette.GOLD])
	if type == answer:
		ribbons.append(["CONTRA", Palette.COUNTER])
	if better_keeper:
		ribbons.append(["YA TIENES MEJOR", Palette.SECONDARY])
	elif _completes_synergy(me["squad"], card):
		ribbons.append(["¡SINERGIA!", Palette.SYNERGY])
	var count := 2 if kind == C.PAIR and not star else 1
	var prospect: bool = kind == C.PROSPECT and not star
	var picture: Control = ShopCard.drawn(card["star"] if star else type, count, prospect)
	if picture == null:
		picture = arena.portrait(type, star, count, prospect, Vector2i(120, 140))
	picture.custom_minimum_size = Vector2.ZERO
	var button := ShopCard.build({"fill": fill, "title": title, "subtitle": subtitle, "cost": cost, "badge": badge,
		"ribbons": ribbons, "foil": star, "enabled": affordable, "wide": wide}, picture)
	button.pressed.connect(func() -> void: _buy(index))
	return button


## The player buys the shop's card at `index`; the newcomers drop in and a fusion is called out.
func _buy(index: int) -> void:
	var type: String = t.shop[index]["type"]
	var before: Array = t.managers[t.me]["squad"].duplicate(true)
	var result := t.buy(index)
	if result.is_empty():
		return
	audio.play("fusion" if not result["fused"].is_empty() else "buy")
	_show_lines(before)
	_build_top()
	if not result["fused"].is_empty():
		LilloFx.toast(hud, "¡FUSIÓN! %s de nivel 2" % UI.TYPE_NAME[type].to_lower(), Palette.GOLD, Palette.INK, 1.4)
	_build_shop()


func _sell_panel() -> void:
	var blocker := ColorRect.new()
	blocker.color = Color(0, 0, 0, 0.55)
	blocker.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	blocker.mouse_filter = Control.MOUSE_FILTER_STOP
	hud.add_child(blocker)
	sell_layer = blocker
	var column := UI.card(blocker, 300)
	column.add_child(UI.label("VENDER", true, UI.TITLE_L, Palette.GOLD))
	column.add_child(UI.label("Recuperas la mitad; entra un canterano.", false, UI.TEXT_S, Color.WHITE))
	var me: Dictionary = t.managers[t.me]
	var any := false
	for i in me["squad"].size():
		var u: Dictionary = me["squad"][i]
		var prospect: bool = u.get("prospect", false)
		if u["level"] == 0 and not prospect:
			continue
		any = true
		var name: String = u["star"] if u["star"] != "" else "%s nivel %d" % [UI.TYPE_NAME[u["type"]].to_lower(), u["level"]]
		if prospect:
			name = "promesa %s" % UI.TYPE_NAME[u["type"]].to_lower()
		column.add_child(UI.button("%s · +%d M" % [name, int(u["paid"] * C.SELL_SHARE)], Palette.TYPE[u["type"]], func() -> void:
			t.sell(i)
			_show_lines()
			_build_top()
			_build_shop(), 20, 60))
	if not any:
		column.add_child(UI.label("Solo tienes canteranos.", false, UI.TEXT, Color.WHITE))
	column.add_child(UI.button("CERRAR", Palette.SECONDARY, blocker.queue_free, UI.BUTTON, 60))


## The reporter's tip, always true: a first-tournament lesson, a manager who can pay your star's
## clause, or the type that beats the rival's biggest one.
func _tip_text(rival_id: String, answer: String) -> String:
	var rival: Dictionary = t.managers[rival_id]
	var name: String = t.info(rival_id)["name"]
	if t.tutorial and t.round == 0:
		match t.managers[t.me]["asaltos"]:
			0:
				if answer != "":
					return "Toca la carta CONTRA: le gana a lo que más lleva %s. Luego, ¡a la arena!" % name
				return "Cada carta que fichas sustituye a un canterano pequeño. Gasta la caja y ¡a la arena!"
			1:
				return "Tres iguales se fusionan en uno de nivel 2, mucho más fuerte. Busca la pareja."
	for id in t.managers:
		if id == t.me or t.managers[id].has("ghost"):
			continue
		var toc: String = t.info(id)["toc"]
		if C.TOC[toc]["clause"] < 0.6:
			continue
		for u in t.managers[t.me]["squad"]:
			if u["star"] != "" and u["clause"] <= t.managers[id]["money"]:
				return "%s tiene %d M y %s. Blinda a %s." % [t.info(id)["name"], t.managers[id]["money"],
					C.TOC[toc]["rule"].left(1).to_lower() + C.TOC[toc]["rule"].substr(1), u["star"]]
	if answer != "":
		var shape := Market.counts(rival["squad"])
		var top: String = C.BEATS[answer]
		return "%s junta %d %s: los %s se los comen." % [name, shape[top], UI.TYPE_PLURAL[top], UI.TYPE_PLURAL[answer]]
	return "%s va mezclado: mejor subir de nivel con fusiones." % name


func _tip(text: String) -> Control:
	var box := PanelContainer.new()
	box.add_theme_stylebox_override("panel", LilloTheme.box(Palette.CREAM, Palette.REPORTER, false, 16))
	var row := HBoxContainer.new()
	box.add_child(row)
	var avatar := UI.avatar("reporter", 44)
	if avatar:
		row.add_child(avatar)
	var l := UI.label("EL CRONISTA · " + text, false, UI.TEXT_S, Palette.INK, false)
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	row.add_child(l)
	return box


# --- Fight -----------------------------------------------------------------------------------

func _fight() -> void:
	if busy:
		return
	busy = true
	if panel:
		panel.queue_free()
		panel = null
	var rival := t.rival_id()
	var hearts_before: Array = t.player_duel()["hearts"].duplicate()
	var report := t.fight()
	var me: int = report["side"]
	var squads: Array = report["squads"]
	for a in report["against_you"]:
		arena.show_squads([squads[me], squads[1 - me]], _kits())
		await _banner("¡CLAUSULAZO DE ÚLTIMO MINUTO!", "%s se lleva a %s\n\"%s\"%s" % [t.info(a["thief"])["name"], a["star"],
			_said(a["thief"], "buyout"), STEP_UP_LINE], Palette.DANGER, 2.6)
	arena.show_squads([squads[me], squads[1 - me]], _kits())
	_build_top(hearts_before, true)
	var names := {}
	for side in 2:
		for i in squads[side].size():
			if squads[side][i]["star"] != "":
				names[[side, i]] = squads[side][i]["star"]
	for said in report["powers"]:
		await _banner("★ " + C.power(said["id"])["name"].to_upper(), said["text"], Palette.fill(said["id"]), 1.6)
	var controls := _fight_controls(report)
	audio.play("whistle")
	await arena.replay(report["result"], me, names)
	controls.queue_free()
	if momentum_bar:
		momentum_bar.queue_free()
		momentum_bar = null
	_build_top([], true)
	var winner: int = report["result"]["winner"]
	if winner >= 0:
		arena.cheer(0 if winner == me else 1)
	if winner == 1 - me:
		audio.play("groan")
	if report["done"]:
		audio.play("whistle_end")
	if winner == me:
		await _banner("¡ASALTO PARA TI!", "+%d M" % report["earned"], Palette.fill(t.me), 1.5)
	elif winner == 1 - me:
		await _banner("ASALTO PARA %s" % t.info(rival)["name"].to_upper(), "+%d M para remontar" % report["earned"], Palette.fill(rival), 1.5)
	else:
		await _banner("¡CAEN TODOS!", "Nadie pierde corazón", Palette.INK, 1.5)
	_build_top([], true)
	busy = false
	if not report["done"]:
		_open_asalto()
		return
	var won: bool = report["winner"] == t.me
	var stage := t.stage_name()
	t.finish_round()
	t.next_round()
	if t.finished or not t.player_active():
		t.run_to_end()
		_finish(rival, won)
	else:
		_duel_over(rival, won, stage)


## ×2, ¡VAMOS! (once, while the asalto is on: it replays from the next turn with the rally and
## updates `report`) and SALTAR.
func _fight_controls(report: Dictionary) -> Control:
	var row := HBoxContainer.new()
	row.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	row.grow_vertical = Control.GROW_DIRECTION_BEGIN
	row.offset_left = 50
	row.offset_right = -50
	row.offset_bottom = -50
	row.add_theme_constant_override("separation", 20)
	hud.add_child(row)
	arena.speed = 2.0 if demo else 1.0
	arena.skipping = false
	var fast := UI.button("×2", Palette.SECONDARY, func() -> void: arena.speed = 2.0 if arena.speed == 1.0 else 1.0, UI.BUTTON, 70)
	fast.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(fast)
	var rally := LilloTheme.button("¡VAMOS!", func() -> void: pass, UI.BUTTON_MAIN, 70)
	rally.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rally.size_flags_stretch_ratio = 1.6
	rally.pressed.connect(func() -> void:
		rally.disabled = true
		var at: int = arena.tick_now + 1
		if arena.skipping or at >= arena.live["ticks"].size():
			return
		var fresh := t.rally(at)
		if fresh.is_empty():
			return
		report.merge(fresh, true)
		arena.live = fresh["result"])
	row.add_child(rally)
	var skip := UI.button("SALTAR", Palette.SECONDARY, func() -> void: arena.skipping = true, UI.BUTTON, 70)
	skip.custom_minimum_size.x = 0
	skip.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(skip)
	momentum_bar = HBoxContainer.new()
	momentum_bar.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	momentum_bar.offset_left = 50
	momentum_bar.offset_right = -50
	momentum_bar.offset_top = -150
	momentum_bar.offset_bottom = -136
	momentum_bar.add_theme_constant_override("separation", 0)
	for colour in _kits():
		var part := ColorRect.new()
		part.color = colour
		part.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		part.size_flags_stretch_ratio = 1.0
		momentum_bar.add_child(part)
	hud.add_child(momentum_bar)
	return row


func _on_momentum(share_you: float, share_rival: float) -> void:
	if momentum_bar == null:
		return
	momentum_bar.get_child(0).size_flags_stretch_ratio = maxf(share_you, 0.001)
	momentum_bar.get_child(1).size_flags_stretch_ratio = maxf(share_rival, 0.001)


func _duel_over(rival: String, won: bool, stage: String) -> void:
	_clear()
	var column := UI.card(hud, 330)
	if won:
		column.add_child(UI.label("¡VICTORIA!", true, UI.TITLE_XL, Palette.GOLD))
		column.add_child(UI.label("%s: \"%s\"" % [t.info(rival)["name"], _said(rival, "lose")], false, UI.TEXT, Palette.GOLD))
		LilloFx.confetti(hud, [Palette.GOLD, Palette.KITS[t.me]["home"], Color.WHITE])
	else:
		column.add_child(UI.label("A LA REPESCA" if t.round == 1 else "A LA FINAL DEL LLANTO", true, UI.TITLE_XL, Palette.DANGER))
		column.add_child(UI.label("%s: \"%s\"" % [t.info(rival)["name"], _said(rival, "win")], false, UI.TEXT, Palette.GOLD))
		var text := "Gana y te salvas. Pierde y te juegas el título de Gran Llorón." if t.round == 1 else "Pierde y eres el Gran Llorón."
		column.add_child(UI.label(text, false, UI.TEXT, Color.WHITE))
	column.add_child(UI.label("Ahora: %s contra %s" % [t.stage_name().to_lower(), t.info(t.rival_id())["name"]], false, UI.TEXT, Palette.MUTED))
	column.add_child(UI.label("Caja: %d M" % t.managers[t.me]["money"], true, UI.TITLE_M, Palette.GOLD))
	var go := func() -> void:
		_draw_ceremony()
	column.add_child(LilloTheme.button("SIGUIENTE DUELO", go, UI.BUTTON_MAIN, 88))
	if demo:
		await get_tree().create_timer(2.0).timeout
		if is_instance_valid(column):
			go.call()


func _finish(last_rival: String, won_last: bool) -> void:
	_clear()
	var result: String = t.results[t.me]
	var before: int = p["level"]
	if not jornada:
		Progress.record(p, result, "" if won_last else last_rival, last_rival if result == "champion" else "")
		p["tutorial_done"] = true
	var code := ""
	if jornada:
		code = Chronicle.encode(t.seed, t.me, result, t.recorded)
		if Progress.played_jornada(p, t.seed, t.me):
			code = ""
		else:
			Progress.add_jornada_code(p, t.seed, t.me, code)
	_save()
	arena.show_squads([[], []])
	var column := UI.card(hud, 150)
	column.add_child(_podium(t.id_with("champion"), t.id_with("gran_lloron")))
	var title_colour := Palette.GOLD if result in ["champion", "runner_up", "semi"] else Palette.DANGER
	column.add_child(UI.label(Chronicle.RESULT_NAME[result].to_upper(), true, UI.TITLE_XL, title_colour))
	column.add_child(UI.label(C.ending_text(result, t.me), false, UI.TEXT, Color.WHITE))
	if result == "champion":
		LilloFx.confetti(hud, [Palette.GOLD, Palette.KITS[t.me]["home"], Color.WHITE])
	if not jornada:
		var change := "División: %s" % Progress.division(p)
		if p["level"] > before:
			change = "¡Subes a %s!" % Progress.division(p)
		elif p["level"] < before:
			change = "Bajas a %s" % Progress.division(p)
		column.add_child(UI.label(change, true, UI.TITLE_M, Palette.GOLD))
	var page := Chronicle.front_page(t)
	var paper := PanelContainer.new()
	paper.add_theme_stylebox_override("panel", LilloTheme.box(Palette.CREAM, Palette.REPORTER, false, 12))
	var news := VBoxContainer.new()
	paper.add_child(news)
	news.add_child(UI.label("EL GRAN LLORÓN · CRÓNICA", true, UI.TITLE_S, Palette.INK, false))
	news.add_child(UI.label(page["headline"], true, UI.TITLE_M, Palette.DANGER, false))
	if page["quote"] != "":
		news.add_child(UI.label("\"%s\"" % page["quote"], false, UI.TEXT_S, Palette.INK, false))
	for l in page["lines"]:
		news.add_child(UI.label(l, false, UI.TEXT_S, Palette.INK, false))
	column.add_child(paper)
	var text := Chronicle.share_text(page, code)
	column.add_child(LilloTheme.button("COMPARTIR EN EL GRUPO", func() -> void: _share_chronicle(text), UI.BUTTON_MAIN, 84))
	if code != "":
		column.add_child(UI.button("COPIAR MI CÓDIGO DE JORNADA", Palette.SECONDARY, func() -> void:
			DisplayServer.clipboard_set(code)
			LilloFx.toast(hud, "Código copiado", Color.WHITE, Palette.INK, 1.2), 20, 66))
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	var again := UI.button("OTRO TORNEO", Palette.SECONDARY, func() -> void: _start(false), UI.BUTTON, 80)
	again.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(again)
	var home := UI.button("INICIO", Palette.SECONDARY, _home, UI.BUTTON, 80)
	home.custom_minimum_size.x = 150
	row.add_child(home)
	column.add_child(row)
	print("END %s level=%d" % [result, p["level"]])


## Sends the end screen as a picture with `text` through Android's share sheet; elsewhere, or when
## that fails, the text alone to WhatsApp.
func _share_chronicle(text: String) -> void:
	var picture := get_viewport().get_texture().get_image()
	var path := ProjectSettings.globalize_path("user://cronica.png")
	if picture.save_png(path) == OK and Android.share_image(path, text, "El Gran Llorón"):
		return
	OS.shell_open("https://wa.me/?text=" + text.uri_encode())


## The tournament's podium: the champion's face and the cup on one side, the Gran Llorón's face
## and the crying cup on the other, each popping in.
func _podium(champion: String, lloron: String) -> Control:
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 6)
	var sides := [[champion, "res://assets/art/trophy.png", "CAMPEÓN", Palette.GOLD],
		[lloron, "res://assets/art/keyart.png", "GRAN LLORÓN", Palette.DANGER]]
	for k in sides.size():
		var side: Array = sides[k]
		var block := VBoxContainer.new()
		block.custom_minimum_size = Vector2(230, 0)
		block.add_theme_constant_override("separation", 0)
		var pair := HBoxContainer.new()
		pair.alignment = BoxContainer.ALIGNMENT_CENTER
		var face := UI.avatar(side[0], 92)
		if face:
			face.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			pair.add_child(face)
		if ResourceLoader.exists(side[1]):
			var art := TextureRect.new()
			art.texture = load(side[1])
			art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			art.custom_minimum_size = Vector2(110, 130)
			art.mouse_filter = Control.MOUSE_FILTER_IGNORE
			pair.add_child(art)
		block.add_child(pair)
		block.add_child(UI.label(side[2], true, UI.TITLE_S, side[3], true, false))
		block.add_child(UI.label(t.info(side[0])["name"], false, UI.TEXT_S, Color.WHITE, true, false))
		row.add_child(block)
		LilloFx.pop_in(block, 0.2 * k)
	return row


func _banner(title: String, line: String, fill: Color, seconds: float) -> void:
	if title.begins_with("¡CLAUSULAZO") or title == "¡Y SE LESIONA!" or title == "SE ABRIÓ LA VEDA":
		audio.play("clausulazo")
	var plate := PanelContainer.new()
	plate.add_theme_stylebox_override("panel", LilloTheme.box(fill, fill.darkened(0.5), false, 24))
	plate.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	plate.offset_left = 22
	plate.offset_right = -22
	plate.offset_top = 600
	var column := VBoxContainer.new()
	plate.add_child(column)
	column.add_child(UI.label(title, true, UI.TITLE_L, Color.WHITE))
	column.add_child(UI.label(line, false, UI.TEXT, Color.WHITE))
	hud.add_child(plate)
	LilloFx.pop_in(plate)
	await get_tree().create_timer(seconds / (2.0 if demo else 1.0)).timeout
	plate.queue_free()
