## Summandos' screens over the 3D world: the menu, the level map, the HUD during a run, the pause
## card and the result card. Emits what the player chose; main.gd decides what happens. It keeps
## working while the game is paused.
class_name SummandosUi
extends CanvasLayer

signal mode_picked(mode: int)
signal endless_picked
signal daily_picked
## The menu's crossbowman was tapped (the secret way into endless mode).
signal hero_tapped
signal level_picked(number: int)
signal night_toggled
signal squad_picked(name: String)
signal leader_picked(name: String)
## Practice asked for with these operations and writing (SummandosLevel.Ops, Written).
signal practice_picked(ops: int, written: int)
## The card's choice changed: its first level can be made meanwhile.
signal practice_changed(ops: int, written: int)
signal share_picked
signal next_picked
signal again_picked
signal levels_picked
signal menu_picked
signal pause_picked
signal resume_picked

const FONT := LilloTheme.TITLE_FONT
const READING_FONT := LilloTheme.BODY_FONT
const PRIVACY_POLICY := "jorgelillo7.github.io/privacy/summandos/"
## The Gemini-drawn pieces (tools/art/illustrations.py).
const ART := "res://assets/art/"
const FADE := preload("res://view/fade.gdshader")
## How big the crossbowman and the next boss stand in the menu's corners.
const MASCOT := Vector2i(256, 296)
## The share of a mascot's picture its figure fills from the bottom (the cheering crossbow reaches
## the top), the space it keeps under the menu's last button, and the smallest it is drawn to keep it.
const MASCOT_FIGURE := 0.97
const MASCOT_GAP := 36.0
const MASCOT_MIN_SCALE := 0.6
## The share of a mascot's picture its figure fills across, and the smallest it is drawn beside
## the menu on a screen too short to stand it underneath.
const MASCOT_FIGURE_WIDTH := 0.55
const MASCOT_BESIDE_MIN := 0.45
## The least room kept between a mascot's figure and the screen's edge.
const MASCOT_EDGE := 8.0
## Bosses whose figure spreads wider across their stage (wings), and how much of it they fill.
const WIDE_MASCOTS := ["Dragon.glb"]
const MASCOT_WIDE_FIGURE := 0.95
## How far back a mascot's outline is pushed (LilloMaterials.two_sided).
const MENU_OUTLINE_PUSH := 0.002
## A mascot's outline, in layout pixels.
const MENU_OUTLINE := 2.0
## The least room between the menu's title (at the top of its breath) and the corner buttons.
const TITLE_GAP := 12.0
## The art for each rank button, Recruit to Legend, and Endless's.
const BADGES := ["badge-recruit", "badge-soldier", "badge-captain", "badge-legend"]
## The icon of each How to play section, in the order of texts.help_sections.
const HELP_ICONS := ["icon-gate", "icon-aim", "icon-boss", "icon-stars", "badge-recruit", "badge-soldier",
	"badge-captain", "badge-legend", "badge-endless", "icon-stars"]

var palette: Dictionary
var texts: Dictionary
## The notebook look (SummandosStationery) when the squad is one of SummandosSoldiers, `soldier_name`; set
## that before the screens enter the tree.
var desk: SummandosStationery
var soldier_name := ""
## The colour of headings and names on a card.
var accent: Color
var level_map: LilloLevelMap
var about: LilloAbout
var swatches: LilloSwatchPicker
var settings: Control
## Cards drawn again each time they open (show_leaders, show_bosses, show_practice).
var leaders: Control
var bosses: Control
var practice: Control
## Whether the screen was sideways when those cards were last laid out.
var _turned := false
## Who leads the squad (SummandosLeaders), on the menu and the result card too.
var leader_name := SummandosLeaders.FIRST
var corner: Control
var mute_button: LilloIconButton
var help: LilloInfoCard
## {name -> colour} for the squad picker, and the current choice.
var squad_choices := {}
var squad_choice := "default"
var audio: LilloAudio
var decor: Control
## The notebook page behind every screen but the menu (SummandosStationery.page).
var _page: Control
var boss_corner: Control
var menu: Control
var hud: Control
## The plate behind the HUD's counts and boss bar.
var hud_plate: Control
var result: Control
var paused_card: Control
var pause_button: LilloIconButton
var hud_heading: Label
var hud_top: Label
var boss_bar: ProgressBar
## The boss bar's row (portrait, name, bar), its portrait's holder and its name.
var boss_box: Control
var boss_face: Control
var boss_name: Label
## How far into the level the squad is, under the counts.
var progress_bar: ProgressBar
## The thinking countdown's ring, and the seconds it started from.
var think_ring: SummandosRing
var think_total := 0.0
var fps_label: Label
var think_box: Control
## Top right of the run: the weapon the squad carries, turning, with its name.
var weapon_badge: VBoxContainer
var weapon_label: Label
var weapon_shown := 1.0
const WEAPON_BADGE_TOP := 120.0
const WEAPON_BADGE_SIZE := Vector2i(150, 110)
const WEAPON_BADGE_ON_CARD := Vector2i(144, 100)
var think_label: Label
## The first level's teaching hint over the run (SummandosTutorial).
var teach_hint: SummandosHint
var result_heading: Label
var result_title: Label
var result_detail: Label
## The teacher's mark on the result card, in the notebook look only.
var result_mark: SummandosMark
var result_stars: CenterContainer
## The gate that cost most, under the count; and Send to the group, on a won daily level.
var result_gate: Label
var share_button: Button
var next_button: Button
## The result card's Again, hidden where SummandosCards.result_has_again says so.
var again_button: Button
## The pause card's Again, hidden in endless runs (SummandosCards.pause_has_again).
var pause_again_button: Button
## The menu's Endless button: dimmed with how to open it until every rank's last level is won.
var endless_button: Button
var endless_hint: Label
## The menu's daily level button (top left) and the line under it: new today, or today's stars.
var daily_button: Button
var daily_hint: Label
## The pause and result cards' second button, which show_leave names.
var leave_buttons: Array[Button] = []
var menu_box: VBoxContainer
var menu_buttons: Array[Button] = []
## The crossbowman in the menu's corner, and the invisible area over it that takes taps.
var hero: Control
var hero_zone: Control
## The key art over the menu's sky.
var key_art: TextureRect
var menu_title: Label
var corner_row: HBoxContainer
## (number) -> Dictionary: the boss look of a level of the mode on the map (SummandosLevel.boss_look).
var boss_of: Callable
## The level map's tiles on show, by level.
var _tiles := {}
## The tile show_waiting set beating, 0 when none.
var _waiting := 0
## Where a won level's cheering crossbowman stands on the result card.
var result_cheer: Control


func _init(colours: Dictionary, words: Dictionary, map: LilloLevelMap, squads: Dictionary, squad: String,
		sounds: LilloAudio) -> void:
	audio = sounds
	palette = colours
	texts = words
	level_map = map
	squad_choices = squads
	squad_choice = squad


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	accent = palette.weapon
	SummandosStationery.undress_cards()
	if SummandosSoldiers.exists(soldier_name):
		desk = SummandosStationery.new(palette)
		palette = palette.duplicate()
		palette.outline = SummandosStationery.INK
		accent = SummandosStationery.BLUE
		desk.dress_cards(FONT)
	else:
		LilloTheme.card_frame = _frame_style()
	level_map.tile_dressing = _dress_tile
	_build_decor()
	var root := MarginContainer.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.theme = LilloTheme.build(FONT, palette.weapon, palette.outline)
	if desk:
		desk.dress(root.theme)
	add_child(root)
	LilloSafeArea.attach(root)
	hud = _build_hud()
	root.add_child(hud)
	menu = _build_menu()
	root.add_child(menu)
	root.add_child(level_map)
	if desk:
		# The arrows are buttons like any other.
		for arrow: Button in level_map.find_children("*", "Button", true, false):
			arrow.remove_theme_stylebox_override("normal")
	level_map.picked.connect(func(number: int) -> void: level_picked.emit(number))
	level_map.back_pressed.connect(func() -> void: menu_picked.emit())
	result = _build_result()
	root.add_child(result)
	paused_card = _build_paused()
	root.add_child(paused_card)
	var version := str(ProjectSettings.get_setting("application/config/version", ""))
	var credits: Array = texts.credits.duplicate()
	if SummandosModels.scene("Skeleton_Golem.glb"):
		credits.insert(1, texts.golem_credit)
	about = LilloAbout.new(texts.title, texts.version % version, credits, texts.about_note, texts.close,
		palette.outline, accent, _reading(), texts.name_story, [texts.privacy, PRIVACY_POLICY])
	about.closed.connect(show_screen.bind("settings"))
	root.add_child(about)
	swatches = LilloSwatchPicker.new(texts.colour_title, squad_choices, squad_choice, texts.close, palette.outline)
	swatches.picked.connect(func(name: String) -> void: squad_picked.emit(name))
	swatches.closed.connect(show_screen.bind("settings"))
	root.add_child(swatches)
	settings = _build_settings()
	root.add_child(settings)
	leaders = _screen()
	bosses = _screen()
	practice = _screen()
	for card in [leaders, bosses, practice]:
		root.add_child(card)
	_turned = _sideways()
	get_viewport().size_changed.connect(_turn_cards)
	var sections: Array = []
	for i in texts.help_sections.size():
		var section: Dictionary = texts.help_sections[i].duplicate()
		if i < HELP_ICONS.size():
			section.icon = _picture(HELP_ICONS[i])
		sections.append(section)
	help = LilloInfoCard.new(texts.help, sections, texts.close, palette.outline, accent, _reading())
	help.closed.connect(show_screen.bind("menu"))
	root.add_child(help)
	corner = _build_corner()
	root.add_child(corner)


## One of the Gemini-drawn pieces in assets/art, by name.
static func art(name: String) -> Texture2D:
	return load(ART + name + ".png")


## art(), or the sticker in its place in the notebook look.
func _picture(name: String) -> Texture2D:
	return SummandosStationery.sticker(SummandosStationery.IN_PLACE_OF[name]) if desk else art(name)


## The illustrated wood-and-gold frame every card takes.
static func _frame_style() -> StyleBoxTexture:
	var style := StyleBoxTexture.new()
	style.texture = art("frame")
	style.set_texture_margin_all(64)
	style.set_content_margin_all(40)
	# The wood is wider than the plain card's edge: text stays off it.
	style.content_margin_left = 58
	style.content_margin_right = 58
	return style


## Fredoka at a medium weight, for text meant to be read rather than shouted.
static func _reading() -> Font:
	var font := FontVariation.new()
	font.base_font = READING_FONT
	font.variation_opentype = {TextServerManager.get_primary_interface().name_to_tag("wght"): 560}
	return font


## Shows one screen: "menu", "levels", "run", "paused", "result", "about", "colours", "settings",
## "help", "leaders", "bosses" or "practice".
func show_screen(screen: String) -> void:
	about.visible = screen == "about"
	swatches.visible = screen == "colours"
	settings.visible = screen == "settings"
	help.visible = screen == "help"
	leaders.visible = screen == "leaders"
	bosses.visible = screen == "bosses"
	practice.visible = screen == "practice"
	corner.visible = screen == "menu"
	menu.visible = screen == "menu"
	level_map.visible = screen == "levels"
	hud.visible = screen in ["run", "paused"]
	pause_button.visible = screen == "run"
	paused_card.visible = screen == "paused"
	result.visible = screen == "result"
	decor.visible = screen in ["menu", "levels", "about", "colours", "settings", "help", "cast", "leaders", "bosses", "practice"]
	key_art.visible = screen == "menu" and desk == null
	if desk:
		_page.visible = screen != "menu"
		# The way back stands where he does.
		hero.visible = screen != "levels"
	if screen == "menu":
		_clear_corner.call_deferred()


func show_levels(mode: int) -> void:
	level_map.count = SummandosLevel.level_count(mode)
	var total := 0
	for number in range(1, level_map.count + 1):
		total += level_map.stars_of.call(number)
	level_map.open("%s   ★ %d/%d" % [texts.modes[mode], total, level_map.count * 3])
	show_screen("levels")


## `heading` names the mode and level; `failed_gate` (SummandosRun.failed_gate) explains an expert
## level lost on a gate; `worst` (SummandosRun.worst_gate) is the gate that cost most on any other.
func show_result(heading: String, won: bool, soldiers: int, kills: int, stars: int, has_next: bool,
		failed_gate := {}, has_again := true, worst := {}) -> void:
	show_screen("result")
	result_heading.text = heading
	result_title.text = texts.won if won else texts.lost
	if desk:
		result_title.add_theme_color_override("font_color", SummandosStationery.RED if not won else SummandosStationery.INK)
		result_mark.text = texts.marks[stars if won else 0]
	result_detail.text = texts.detail % [soldiers, kills]
	if not failed_gate.is_empty():
		result_detail.text = texts.wrong_gate % [SummandosCards.gate_text(failed_gate.taken), failed_gate.taken_result,
			SummandosCards.gate_text(failed_gate.other), failed_gate.other_result]
	result_gate.text = SummandosCards.worst_gate(texts, worst if failed_gate.is_empty() else {})
	result_gate.visible = result_gate.text != ""
	# A lost level has no stars: the line takes their place, so the buttons stay where they are.
	result_stars.visible = won or not result_gate.visible
	share_button.visible = false
	for child in result_stars.get_children():
		child.queue_free()
	for child in result_cheer.get_children():
		child.queue_free()
	# A short screen (a phone on its side) has no room for him above the card.
	if won and get_viewport().get_visible_rect().size.y >= 800.0:
		var archer := _leader("Cheer")
		if archer:
			# Standing on the card's top edge, so the card keeps its size and its buttons their place.
			var stage := LilloModelStage.new(archer, 1.0, Vector2i(180, 170), 0.3)
			stage.set_anchors_preset(Control.PRESET_CENTER_TOP)
			stage.offset_left = -90
			stage.offset_right = 90
			stage.offset_top = -200
			stage.offset_bottom = -30
			result_cheer.add_child(stage)
	if won and stars > 0:
		var row := LilloStars.new(stars, 30.0, palette.weapon)
		if desk:
			row.empty = Color(SummandosStationery.INK, 0.16)
		result_stars.add_child(row)
		row.resized.connect(func() -> void: row.pivot_offset = row.size * 0.5)
		row.scale = Vector2.ONE * 2.2
		row.modulate.a = 0.0
		var land := row.create_tween().set_parallel()
		land.tween_property(row, "modulate:a", 1.0, 0.15).set_delay(0.3)
		land.tween_property(row, "scale", Vector2.ONE, 0.7).set_delay(0.3).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
		for i in stars:
			get_tree().create_timer(0.35 + i * 0.25).timeout.connect(audio.play.bind("star", 1.0 + i * 0.12))
		LilloFx.confetti(result, [palette.weapon, palette.squad, palette.good_floor, Color.WHITE])
	next_button.visible = has_next
	again_button.visible = has_again


## `heading` names the mode and level above the counts in `top`; `progress` (0 to 1) is how far
## into the level the squad is; `boss` is the boss's health (0 to 1) while it is near, else below 0;
## `show_fps` puts the frame rate in the corner (the performance test only).
func update_hud(heading: String, top: String, thinking: float, boss := -1.0, show_fps := false, progress := -1.0) -> void:
	hud_heading.text = heading
	hud_heading.visible = heading != ""
	hud_top.text = top
	progress_bar.visible = progress >= 0.0
	progress_bar.value = clampf(progress, 0.0, 1.0)
	boss_box.visible = boss >= 0.0
	boss_bar.value = maxf(boss, 0.0)
	fps_label.visible = show_fps
	think_box.visible = thinking > 0.0
	think_total = maxf(think_total, thinking) if thinking > 0.0 else 0.0
	think_ring.share = thinking / think_total if think_total > 0.0 else 0.0
	think_ring.queue_redraw()
	think_label.text = texts.think % ceili(thinking)
	fps_label.text = "%d FPS" % Engine.get_frames_per_second()


## The boss of the level about to be played in the boss bar: its portrait and name.
func show_boss_bar(look: Dictionary, name: String) -> void:
	boss_name.text = name
	if not look.is_empty() and boss_bar is SummandosCrayonBar:
		(boss_bar as SummandosCrayonBar).colour = SummandosCast.colour(look)
	elif not look.is_empty():
		(boss_bar.get_theme_stylebox("fill") as StyleBoxFlat).bg_color = SummandosPalette.BOSS_COLOURS[look.colour]
	for child in boss_face.get_children():
		child.queue_free()
	if look.is_empty():
		return
	var face := _portrait(look)
	face.set_anchors_preset(Control.PRESET_FULL_RECT)
	boss_face.add_child(face)


func _build_decor() -> void:
	decor = Control.new()
	decor.set_anchors_preset(Control.PRESET_FULL_RECT)
	decor.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(decor)
	if desk:
		_page = desk.page()
		decor.add_child(_page)
	else:
		decor.add_child(LilloBackdrop.new(palette))
	key_art = TextureRect.new()
	key_art.texture = art("keyart")
	key_art.modulate = palette.art_tint
	key_art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	key_art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	key_art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	key_art.material = ShaderMaterial.new()
	(key_art.material as ShaderMaterial).shader = FADE
	decor.add_child(key_art)
	var archer := _leader("Cheer")
	if archer and desk:
		hero = LilloModelStage.new(archer, 1.0, MASCOT, 0.35)
	elif archer:
		SummandosWorld.dress_like_the_crowd(archer)
		_dress_for_menu(archer)
		hero = LilloModelStage.new(archer, 1.0, MASCOT, 0.35)
		(hero as LilloModelStage).outline_width = MENU_OUTLINE
	else:
		hero = LilloSticker.new("soldier", palette.squad, palette.skin, palette.squad_dark, palette.outline)
		hero.size = Vector2(230, 230)
	decor.add_child(hero)
	boss_corner = Control.new()
	boss_corner.size = Vector2(MASCOT)
	boss_corner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	decor.add_child(boss_corner)
	show_boss({})
	var place := func() -> void:
		var area := decor.get_viewport().get_visible_rect().size
		var upright := area.y > area.x
		key_art.position = Vector2.ZERO
		key_art.size = Vector2(area.x, minf(area.x, area.y * 0.55)) if upright else Vector2(area.y * 1.1, area.y)
		(key_art.material as ShaderMaterial).set_shader_parameter("vertical", 1.0 if upright else 0.0)
		hero.position = Vector2(-10, area.y - hero.size.y)
		boss_corner.position = Vector2(area.x - boss_corner.size.x + 10, area.y - boss_corner.size.y)
	decor.get_viewport().size_changed.connect(place)
	place.call()


## The leader playing `clip`, a metre tall, for a stage.
func _leader(clip: String) -> Node3D:
	if desk:
		return SummandosCast.leader(soldier_name, leader_name, clip, 1.0, palette)
	return SummandosModels.leader(leader_name, clip, 1.0, palette.squad, palette.outline)


## A boss's or a leader's picture (SummandosPortraits).
func _portrait(look: Dictionary) -> TextureRect:
	return SummandosPortraits.portrait(look, self, SummandosCast.sitter.bind(soldier_name, palette) if desk else Callable())


## The cast, for the store: crossbowmen in three squad colours cheering, and the four bosses in
## their combat stance below. Shown over the backdrop with nothing else; empty without models.
func show_cast(squads: Array, looks: Array) -> void:
	show_screen("cast")
	var column := VBoxContainer.new()
	column.set_anchors_preset(Control.PRESET_FULL_RECT)
	column.alignment = BoxContainer.ALIGNMENT_CENTER
	column.add_theme_constant_override("separation", 0)
	decor.add_child(column)
	for row in [[squads, "Rogue_Hooded.glb", "Cheer", 1.0, Vector2i(230, 330)], [looks, "", "Idle_Combat", 1.6, Vector2i(175, 300)]]:
		var line := HBoxContainer.new()
		line.alignment = BoxContainer.ALIGNMENT_CENTER
		line.add_theme_constant_override("separation", -10)
		column.add_child(line)
		for entry in row[0]:
			var file: String = row[1] if row[1] != "" else entry.model
			var colour: Color = entry if entry is Color else SummandosPalette.BOSS_COLOURS[entry.colour]
			var body := SummandosModels.character(file, row[2], SummandosModels.stage_height(file, row[3]), colour, false,
				SummandosModels.ARCHER_SPARES if row[1] != "" else [])
			if body:
				line.add_child(LilloModelStage.new(body, row[3], row[4], 0.25))
	for child in decor.get_children():
		if child != column and not child is LilloBackdrop:
			child.visible = false


## Puts `look` (SummandosLevel.boss_look) in the bottom-right corner: the next boss to beat. An
## empty look, or no models, shows the drawn monster.
func show_boss(look: Dictionary) -> void:
	for child in boss_corner.get_children():
		child.queue_free()
	var boss: Node3D = null
	if not look.is_empty() and desk:
		boss = SummandosCast.boss(look, "Idle_Combat", 1.6 * SummandosCast.STAGE, palette)
	elif not look.is_empty():
		boss = SummandosModels.character(look.model, "Idle_Combat", SummandosModels.stage_height(look.model, 1.6),
			SummandosPalette.BOSS_COLOURS[look.colour], false, [], palette.outline)
	boss_corner.set_meta("figure_width", MASCOT_WIDE_FIGURE if not look.is_empty() and look.model in WIDE_MASCOTS
		else MASCOT_FIGURE_WIDTH)
	_fit_mascots.call_deferred()
	if boss:
		if desk == null:
			_dress_for_menu(boss)
		var stage := LilloModelStage.new(boss, 1.6, MASCOT, -0.35)
		stage.outline_width = MENU_OUTLINE
		boss_corner.add_child(stage)
	else:
		var monster := LilloSticker.new("monster", palette.boss, palette.boss_belly, palette.boss_horns, palette.outline)
		monster.size = Vector2(230, 230)
		monster.position = Vector2(10, 50)
		boss_corner.add_child(monster)


## A mascot seen up close: drawn on both sides (the inside of a cape), its outline only round its
## edges, and the crossbow in its own wood and metal so it reads as one.
static func _dress_for_menu(model: Node3D) -> void:
	for part: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
		var material := part.material_override as ShaderMaterial
		if material == null:
			continue
		LilloMaterials.two_sided(material, MENU_OUTLINE_PUSH)
		if part.name == "2H_Crossbow":
			material.set_shader_parameter("keep", 1.0)


func _column(parent: Control, card := false) -> VBoxContainer:
	var centre := CenterContainer.new()
	centre.set_anchors_preset(Control.PRESET_FULL_RECT)
	parent.add_child(centre)
	var holder: Control = centre
	if card:
		holder = LilloTheme.card(palette.outline)
		centre.add_child(holder)
		LilloFit.centre(centre, holder)
	var box := VBoxContainer.new()
	box.custom_minimum_size = Vector2(minf(420.0, get_viewport().get_visible_rect().size.x - 104.0), 0)
	box.add_theme_constant_override("separation", 18)
	holder.add_child(box)
	return box


func _screen() -> Control:
	var screen := Control.new()
	screen.set_anchors_preset(Control.PRESET_FULL_RECT)
	return screen


func _build_menu() -> Control:
	var screen := _screen()
	var box := _column(screen)
	var title := LilloTheme.title(texts.title, 96)
	menu_title = title
	title.add_theme_color_override("font_color", palette.weapon)
	if desk:
		SummandosLetters.over(title, palette.crayons, palette.outline)
	box.add_child(title)
	title.ready.connect(func() -> void:
		title.pivot_offset = title.size * 0.5
		var tween := title.create_tween().set_loops()
		tween.tween_property(title, "scale", Vector2(1.06, 1.06), 0.9).set_trans(Tween.TRANS_SINE)
		tween.tween_property(title, "scale", Vector2.ONE, 0.9).set_trans(Tween.TRANS_SINE))
	for i in texts.modes.size():
		menu_buttons.append(_mode_button(i))
		box.add_child(menu_buttons[-1])
	endless_button = _mode_button(-1)
	menu_buttons.append(endless_button)
	box.add_child(endless_button)
	menu_box = box
	box.item_rect_changed.connect(_fit_mascots)
	box.item_rect_changed.connect(_clear_corner, CONNECT_DEFERRED)
	get_viewport().size_changed.connect(_fit_mascots, CONNECT_DEFERRED)
	get_viewport().size_changed.connect(_fit_menu)
	_fit_menu.call_deferred()
	hero_zone = Control.new()
	hero_zone.gui_input.connect(func(event: InputEvent) -> void:
		# A touch also arrives as an emulated mouse click: count only the click.
		if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			hero_tapped.emit())
	screen.add_child(hero_zone)
	get_viewport().size_changed.connect(_place_hero_zone)
	_place_hero_zone.call_deferred()

	return screen


## A menu button that flips a setting on and off, its text saying which (texts.<key>_on/_off).
func _switch(key: String, on: bool, apply: Callable) -> Button:
	var button := LilloTheme.button(texts[key + ("_on" if on else "_off")], func() -> void: pass, 26, 64.0)
	button.set_meta("on", on)
	button.pressed.connect(func() -> void:
		var now: bool = not button.get_meta("on")
		button.set_meta("on", now)
		button.text = texts[key + ("_on" if now else "_off")]
		apply.call(now)
		if mute_button:
			mute_button.set_kind("sound" if audio.sound_on or audio.music_on else "muted"))
	return button


## A quiet round button: white on a dark see-through disc, or ink on paper in the notebook look, where
## the skull gives way to a boss's sticker.
func _icon_button(kind: String) -> LilloIconButton:
	if desk == null:
		return LilloIconButton.new(kind, Color(palette.outline, 0.55))
	var button := LilloIconButton.new("" if kind == "skull" else kind, Color("#FFFEF9") * desk.paper, palette.outline)
	var disc := button.get_theme_stylebox("normal") as StyleBoxFlat
	disc.set_border_width_all(3)
	disc.border_width_bottom = 7
	disc.border_color = palette.outline
	if kind == "skull":
		button.add_child(_filling(SummandosStationery.sticker("monster"), 9))
	return button


## `texture` filling its parent but for `room` on every side.
static func _filling(texture: Texture2D, room: float) -> TextureRect:
	var picture := TextureRect.new()
	picture.texture = texture
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	picture.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, int(room))
	return picture


## The two quiet buttons in the top-right corner: mute everything, and the settings card.
func _build_corner() -> Control:
	var layer := Control.new()
	layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var row := HBoxContainer.new()
	corner_row = row
	row.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	row.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	row.add_theme_constant_override("separation", 10)
	layer.add_child(row)
	mute_button = _icon_button("sound" if audio.sound_on or audio.music_on else "muted")
	mute_button.pressed.connect(func() -> void:
		var on := not (audio.sound_on or audio.music_on)
		audio.set_sound(on)
		audio.set_music(on)
		mute_button.set_kind("sound" if on else "muted")
		_refresh_settings())
	var skull := _icon_button("skull")
	skull.pressed.connect(show_bosses)
	row.add_child(skull)
	var question := _icon_button("help")
	question.pressed.connect(show_screen.bind("help"))
	row.add_child(question)
	row.add_child(mute_button)
	var gear := _icon_button("gear")
	gear.pressed.connect(show_screen.bind("settings"))
	row.add_child(gear)
	var daily_box := VBoxContainer.new()
	daily_box.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	daily_box.add_theme_constant_override("separation", 0)
	layer.add_child(daily_box)
	daily_button = LilloTheme.button(texts.daily, func() -> void: daily_picked.emit(), 26, 64.0)
	_gloss(daily_button)
	daily_box.add_child(daily_button)
	daily_hint = LilloTheme.title("", 22)
	daily_box.add_child(daily_hint)
	var gap := Control.new()
	gap.custom_minimum_size.y = 8
	daily_box.add_child(gap)
	var practise := LilloTheme.button(texts.practice, func() -> void: show_practice(), 26, 64.0)
	_gloss(practise)
	if desk:
		desk.paint(practise, "blue")
	daily_box.add_child(practise)
	return layer


## A rank button: its name large, and what its gates hold underneath in the reading font. -1 is
## the Endless button, its record underneath.
func _mode_button(i: int) -> Button:
	var pick := func() -> void:
		if i < 0:
			endless_picked.emit()
		else:
			mode_picked.emit(i)
	var button := LilloTheme.button("", pick, 40, 100.0)
	_gloss(button)
	if desk:
		desk.paint(button, SummandosStationery.RANKS[i])
	var badge := TextureRect.new()
	badge.texture = _picture("badge-endless" if i < 0 else BADGES[i])
	badge.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	badge.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	badge.set_anchors_preset(Control.PRESET_LEFT_WIDE)
	badge.offset_left = 8
	badge.offset_right = 84
	badge.offset_top = 6
	badge.offset_bottom = -10
	var lines := VBoxContainer.new()
	lines.set_anchors_preset(Control.PRESET_FULL_RECT)
	lines.alignment = BoxContainer.ALIGNMENT_CENTER
	lines.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lines.add_theme_constant_override("separation", -2)
	button.add_child(lines)
	var name := LilloTheme.title(texts.endless if i < 0 else texts.modes[i], 40)
	name.add_theme_color_override("font_color", Color.WHITE)
	name.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lines.add_child(name)
	var hint := LilloAbout._text("" if i < 0 else texts.mode_hints[i], _reading(), 22, Color(palette.outline, 0.9))
	hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lines.add_child(hint)
	if i < 0:
		endless_hint = hint
	button.add_child(badge)
	return button


## A glossy highlight over the top of `button`, like light on a toy.
func _gloss(button: Control, radius := 14) -> void:
	if desk:
		return
	var shine := Panel.new()
	var style := StyleBoxFlat.new()
	style.bg_color = Color(1, 1, 1, 0.22)
	style.set_corner_radius_all(radius)
	shine.add_theme_stylebox_override("panel", style)
	shine.mouse_filter = Control.MOUSE_FILTER_IGNORE
	shine.set_anchors_preset(Control.PRESET_TOP_WIDE)
	shine.anchor_bottom = 0.42
	shine.offset_left = 8
	shine.offset_right = -8
	shine.offset_top = 5
	button.add_child(shine)


## A level map tile's dressing: a gloss on every tile, the boss's portrait on a boss level, and the
## next level to play pulsing.
func _dress_tile(number: int, button: Button, side: float) -> void:
	_tiles[number] = button
	_gloss(button)
	if desk and not button.disabled:
		desk.paint(button, "yellow" if number == level_map.next_to_play() else "red" if number % 5 == 0 else "blue")
	if number % 5 == 0 and boss_of.is_valid():
		var frame := PanelContainer.new()
		var round := StyleBoxFlat.new()
		round.bg_color = Color(palette.outline, 0.8)
		round.set_corner_radius_all(int(side * 0.24))
		round.set_border_width_all(3)
		round.border_color = palette.weapon
		frame.add_theme_stylebox_override("panel", desk.frame(side * 0.48) if desk else round)
		frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
		frame.size = Vector2.ONE * side * 0.48
		frame.position = Vector2(side * 0.58, -side * 0.12)
		var face := _portrait(boss_of.call(number))
		face.custom_minimum_size = frame.size - Vector2(6, 6)
		frame.add_child(face)
		button.add_child(frame)
	if number == level_map.next_to_play() and not button.disabled:
		button.resized.connect(func() -> void: button.pivot_offset = button.size * 0.5)
		_beat(button, 1.08, 0.45)


## `button` beats between its size and `reach` times it, each way in `seconds`, in place of any beat it
## had; a `reach` of 1 leaves it still.
func _beat(button: Button, reach: float, seconds := 0.0) -> void:
	if button.has_meta("beat"):
		(button.get_meta("beat") as Tween).kill()
		button.remove_meta("beat")
		button.scale = Vector2.ONE
	if reach == 1.0:
		return
	var beat := button.create_tween().set_loops()
	beat.tween_property(button, "scale", Vector2.ONE * reach, seconds).set_trans(Tween.TRANS_SINE)
	beat.tween_property(button, "scale", Vector2.ONE, seconds).set_trans(Tween.TRANS_SINE)
	button.set_meta("beat", beat)


## Level `number`'s tile beats while the level is still being made, so the tap shows it was taken; the
## one waited for before goes back to how it was.
func show_waiting(number: int) -> void:
	if is_instance_valid(_tiles.get(_waiting)):
		var next := _waiting == level_map.next_to_play()
		_beat(_tiles[_waiting], 1.08 if next else 1.0, 0.45)
	_waiting = 0
	if not is_instance_valid(_tiles.get(number)):
		return
	_waiting = number
	var button: Button = _tiles[number]
	button.pivot_offset = button.size * 0.5
	_beat(button, 0.92, 0.2)


## Keeps the tap area over the crossbowman, which the decor layer places in the corner.
func _place_hero_zone() -> void:
	var box := hero.get_global_rect()
	hero_zone.size = box.size
	hero_zone.global_position = box.position


## Where the HUD's plate ends, as a share of the screen's height (the world keeps a fighting boss
## under it).
func hud_bottom() -> float:
	var height := get_viewport().get_visible_rect().size.y
	return hud_plate.get_global_rect().end.y / maxf(1.0, height) if hud_plate else 0.2


## Stands the two mascots in the bottom corners, each in the corner's free room: under the menu
## (upright) shrunk until its head clears the last button by MASCOT_GAP; else (a short upright
## screen, a tablet, sideways) beside the menu, in its margin, as big as the margin allows and whole
## on screen.
func _fit_mascots() -> void:
	if menu_box == null or hero == null or boss_corner == null:
		return
	var area := get_viewport().get_visible_rect().size
	var menu_rect := menu_box.get_global_rect()
	var free := area.y - menu_rect.end.y - MASCOT_GAP
	var fit := free / (hero.size.y * MASCOT_FIGURE)
	var margins := [menu_rect.position.x, area.x - menu_rect.end.x]
	for side in 2:
		var mascot: Control = [hero, boss_corner][side]
		mascot.pivot_offset = Vector2(mascot.size.x * 0.5, mascot.size.y)
		var corner_x := -10.0 if side == 0 else area.x - mascot.size.x + 10.0
		var under_menu := corner_x < menu_rect.end.x and corner_x + mascot.size.x > menu_rect.position.x
		var scale := 1.0
		var centre: float = corner_x + mascot.size.x * 0.5
		var width: float = mascot.get_meta("figure_width", MASCOT_FIGURE_WIDTH)
		if under_menu and fit >= MASCOT_MIN_SCALE:
			scale = minf(fit, 1.0)
			var half_under: float = mascot.size.x * width * scale * 0.5
			centre = clampf(centre, half_under + MASCOT_EDGE, area.x - half_under - MASCOT_EDGE)
		else:
			# Beside the menu: as big as its margin allows, its figure whole between the screen's
			# edge and the menu, as near its corner as that lets it stand.
			var margin: float = margins[side]
			scale = clampf((margin - MASCOT_GAP) / (mascot.size.x * width), MASCOT_BESIDE_MIN, 1.0)
			var half: float = mascot.size.x * width * scale * 0.5
			var low: float = half + MASCOT_EDGE if side == 0 else menu_rect.end.x + MASCOT_GAP * 0.5 + half
			var high: float = menu_rect.position.x - MASCOT_GAP * 0.5 - half if side == 0 else area.x - half - MASCOT_EDGE
			centre = clampf(centre, low, maxf(low, high))
		mascot.scale = Vector2.ONE * scale
		mascot.position = Vector2(centre - mascot.size.x * 0.5, area.y - mascot.size.y)
	_place_hero_zone()


## A short message at the bottom of the menu, or of the result card.
func toast(text: String) -> void:
	LilloFx.toast(result if result.visible else menu, text, palette.weapon, palette.outline)


## The menu's daily level button: "new today" until it is won today, then today's stars and the
## days won, or the days in a row.
func show_daily(stars: int, wins: int, streak := 0) -> void:
	daily_hint.text = SummandosCards.daily_line(texts, stars, wins, streak)


## The menu's Endless button: with the record when it is open, dimmed with how to open it if not.
func show_endless(open: bool, best: int) -> void:
	endless_button.modulate = Color.WHITE if open else Color(1, 1, 1, SummandosCards.LOCKED_ALPHA)
	endless_hint.text = SummandosCards.endless_line(texts, open, best)


## Five buttons do not fit a landscape phone at full height: shorter buttons, closer together.
func _fit_menu() -> void:
	var area := get_viewport().get_visible_rect().size
	var short := area.y < 900.0
	menu_box.add_theme_constant_override("separation", 8 if short else 18)
	# Clear of the key art: under it upright, beside it sideways.
	var centre := menu_box.get_parent() as Control
	centre.anchor_left = 0.0 if area.y > area.x else 0.4
	centre.anchor_top = 0.16 if area.y > area.x else 0.0
	menu_title.add_theme_font_size_override("font_size", 96 if area.y > area.x else 76)
	for button in menu_buttons:
		button.custom_minimum_size.y = 84.0 if short else 100.0
	_clear_corner.call_deferred()


## Keeps the title clear of the corner buttons (a tablet sideways puts them over its right end):
## moves the menu down into the room under it, and if that is not enough, makes the title narrower.
## Worked out from the column's minimum size, since the containers have not laid it out yet.
func _clear_corner() -> void:
	if corner_row == null or not menu.visible:
		return
	var centre := menu_box.get_parent() as Control
	var row := corner_row.get_global_rect().grow(TITLE_GAP)
	var screen := menu.get_global_rect()
	var top := centre.get_global_rect().position.y - centre.offset_top
	var column := menu_box.get_combined_minimum_size()
	var resting := top + (screen.end.y - top - column.y) * 0.5
	# The title's letters, not its label (as wide as the column), breathing up to 6 % bigger.
	var letters := menu_title.get_minimum_size()
	var middle := centre.get_global_rect().get_center().x
	var left := middle - letters.x * 1.06 * 0.5
	var drop := 0.0
	if left + letters.x * 1.06 > row.position.x and left < row.end.x:
		var high := resting - letters.y * 0.03
		drop = clampf(row.end.y - high, 0.0, maxf(0.0, screen.end.y - column.y - resting))
		if high + drop < row.end.y:
			var size := menu_title.get_theme_font_size("font_size")
			# A little under the fit: the outline does not scale with the size, and a title that only
			# just fits would be measured as overlapping again and shrunk once more.
			var shrunk := int(size * 0.95 * (row.position.x - middle) * 2.0 / (letters.x * 1.06))
			if shrunk < size:
				menu_title.add_theme_font_size_override("font_size", shrunk)
	# The column is centred in what is left under offset_top: moving that edge by d moves it by d / 2.
	if absf(centre.offset_top - drop * 2.0) > 0.5:
		centre.offset_top = drop * 2.0


## Two columns in `box`, one under the other upright and side by side, `widths` wide, sideways.
func _two_sides(box: VBoxContainer, widths: Vector2) -> Array[VBoxContainer]:
	var sides := BoxContainer.new()
	sides.add_theme_constant_override("separation", 18)
	box.add_child(sides)
	var columns: Array[VBoxContainer] = []
	for i in 2:
		var column := VBoxContainer.new()
		column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		column.alignment = BoxContainer.ALIGNMENT_CENTER
		column.add_theme_constant_override("separation", 18)
		sides.add_child(column)
		columns.append(column)
	var lay_out := func() -> void:
		sides.vertical = not _sideways()
		for i in 2:
			columns[i].custom_minimum_size.x = 0.0 if sides.vertical else widths[i]
	get_viewport().size_changed.connect(lay_out)
	lay_out.call()
	return columns


## The settings card: sound, music and vibration switches, night mode, squad colour, leader, About.
## Sideways it takes two columns, since one column is as tall as the screen.
func _build_settings() -> Control:
	var screen := _screen()
	var box := _column(screen, true)
	box.add_child(LilloTheme.title(texts.settings, 48))
	var columns := _two_sides(box, Vector2(300, 300))
	for entry in [["sound", audio.sound_on, audio.set_sound], ["music", audio.music_on, audio.set_music],
			["vibration", audio.vibration_on, audio.set_vibration]]:
		var button := _switch(entry[0], entry[1], entry[2])
		button.name = entry[0]
		columns[0].add_child(button)
	var night: bool = LilloSettings.read("night", false)
	columns[0].add_child(LilloTheme.button(texts.night_on if night else texts.night_off, func() -> void: night_toggled.emit(), 26, 64.0))
	columns[1].add_child(LilloTheme.button(texts.colour, show_screen.bind("colours"), 26, 64.0))
	columns[1].add_child(LilloTheme.button(texts.leader, func() -> void: show_leaders(), 26, 64.0))
	columns[1].add_child(LilloTheme.button(texts.about, show_screen.bind("about"), 26, 64.0))
	columns[1].add_child(LilloTheme.button(texts.close, show_screen.bind("menu"), 26, 64.0))
	return screen


## Puts the switches back in line with the settings after the mute button changed them.
func _refresh_settings() -> void:
	for key in ["sound", "music"]:
		var button: Button = settings.find_child(key, true, false)
		var on: bool = audio.sound_on if key == "sound" else audio.music_on
		button.set_meta("on", on)
		button.text = texts[key + ("_on" if on else "_off")]


func _build_hud() -> Control:
	var screen := _screen()
	screen.mouse_filter = Control.MOUSE_FILTER_IGNORE
	# The counts sit on a soft dark plate, so they read over gates and bosses passing behind.
	var plate := PanelContainer.new()
	var shade := StyleBoxFlat.new()
	shade.bg_color = Color(palette.outline, 0.35)
	shade.set_corner_radius_all(20)
	shade.content_margin_left = 18
	shade.content_margin_right = 18
	shade.content_margin_bottom = 8
	plate.add_theme_stylebox_override("panel", desk.slip() if desk else shade)
	if desk:
		plate.theme = SummandosStationery.on_paper(FONT)
	hud_plate = plate
	plate.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	plate.grow_horizontal = Control.GROW_DIRECTION_BOTH
	plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
	screen.add_child(plate)
	var top := VBoxContainer.new()
	top.add_theme_constant_override("separation", 0)
	top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	plate.add_child(top)
	hud_heading = LilloTheme.title("", 30)
	hud_heading.add_theme_color_override("font_color", accent)
	top.add_child(hud_heading)
	hud_top = LilloTheme.title("", 38)
	top.add_child(hud_top)
	progress_bar = _bar(Vector2(300, 16), palette.weapon)
	boss_box = _build_boss_box()
	# On the notebook's card the weapon stands beside the bars.
	var beside := HBoxContainer.new()
	if desk:
		beside.alignment = BoxContainer.ALIGNMENT_CENTER
		beside.add_theme_constant_override("separation", 4)
		beside.mouse_filter = Control.MOUSE_FILTER_IGNORE
		top.add_child(beside)
		var bars := VBoxContainer.new()
		bars.alignment = BoxContainer.ALIGNMENT_CENTER
		bars.mouse_filter = Control.MOUSE_FILTER_IGNORE
		progress_bar.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		bars.add_child(progress_bar)
		bars.add_child(boss_box)
		beside.add_child(bars)
	else:
		beside.free()
		top.add_child(progress_bar)
		top.add_child(boss_box)
	fps_label = Label.new()
	fps_label.add_theme_font_size_override("font_size", 22)
	fps_label.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	fps_label.position.y = -40
	screen.add_child(fps_label)
	# In the top-left corner, clear of the gates in the middle of the track.
	think_box = VBoxContainer.new()
	think_box.position = Vector2(20, 96 if desk == null else 112)
	think_box.custom_minimum_size.x = 320
	think_box.add_theme_constant_override("separation", 0)
	think_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	screen.add_child(think_box)
	var think_row := HBoxContainer.new()
	think_row.add_theme_constant_override("separation", 10)
	think_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	think_box.add_child(think_row)
	think_ring = SummandosRing.new(palette.weapon, palette.outline)
	think_ring.custom_minimum_size = Vector2(64, 64)
	think_ring.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	think_row.add_child(think_ring)
	think_label = LilloTheme.title("", 52)
	think_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	think_label.add_theme_color_override("font_color", palette.weapon)
	think_row.add_child(think_label)
	var hint := LilloTheme.title(texts.think_hint, 22)
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	think_box.add_child(hint)
	think_box.visible = false
	weapon_badge = VBoxContainer.new()
	if desk == null:
		weapon_badge.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
		weapon_badge.grow_horizontal = Control.GROW_DIRECTION_BEGIN
		weapon_badge.position.y = WEAPON_BADGE_TOP
	weapon_badge.add_theme_constant_override("separation", 0)
	weapon_badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	weapon_badge.visible = false
	(beside if desk else screen).add_child(weapon_badge)
	weapon_label = LilloTheme.title("", 26)
	weapon_label.add_theme_color_override("font_color", palette.weapon)
	if desk:
		weapon_label.theme = SummandosStationery.on_paper(FONT)
		weapon_label.add_theme_font_size_override("font_size", 25)
		weapon_label.add_theme_color_override("font_color", Color.WHITE)
		weapon_label.add_theme_color_override("font_outline_color", SummandosStationery.INK)
		weapon_label.add_theme_constant_override("outline_size", 12)
	weapon_badge.add_child(weapon_label)
	teach_hint = SummandosHint.new(palette.flash, palette.outline, palette.weapon)
	screen.add_child(teach_hint)
	get_viewport().size_changed.connect(_place_hint)
	_place_hint()
	pause_button = _icon_button("pause")
	pause_button.position = Vector2(16, 16)
	pause_button.pressed.connect(func() -> void: pause_picked.emit())
	screen.add_child(pause_button)
	return screen


## The teaching hint stands in the empty sky under the HUD upright, and sideways (where the gates
## reach the HUD) over the left bank, clear of the gates and the squad's count.
func _place_hint() -> void:
	var area := get_viewport().get_visible_rect().size
	var upright := area.y > area.x
	teach_hint.anchor_left = 0.0
	teach_hint.anchor_right = 1.0 if upright else 0.3
	teach_hint.anchor_top = 0.13 if upright else 0.45
	teach_hint.anchor_bottom = 0.29 if upright else 0.62


## The teaching hint over the run: `text` with a finger sliding towards `towards` (-1 left,
## 1 right, 0 in place); an empty text hides it.
func show_hint(text: String, towards := 0.0) -> void:
	teach_hint.say(text, towards)


## Shows the weapon for damage `multiplier` in the badge, or hides it at 1 (bare crossbows).
func show_weapon(multiplier: float, name: String) -> void:
	if multiplier == weapon_shown:
		return
	weapon_shown = multiplier
	for child in weapon_badge.get_children():
		if child is LilloModelStage:
			child.queue_free()
	weapon_badge.visible = multiplier > 1.0
	weapon_label.text = name
	var model: Node3D = null
	if multiplier > 1.0:
		model = SummandosStationery.toy(multiplier, palette) if desk else SummandosModels.weapon(multiplier, 1.0)
	if model:
		var stage := LilloModelStage.new(model, 0.8, WEAPON_BADGE_ON_CARD if desk else WEAPON_BADGE_SIZE, 0.0 if desk else -0.5)
		stage.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		weapon_badge.add_child(stage)
		weapon_badge.move_child(stage, 0)


## The boss's portrait in a round frame beside its name and a fat health bar in the boss's colour.
func _build_boss_box() -> Control:
	var row := HBoxContainer.new()
	row.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	row.add_theme_constant_override("separation", 8)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var frame := PanelContainer.new()
	var round := StyleBoxFlat.new()
	round.bg_color = Color(palette.outline, 0.75)
	round.set_corner_radius_all(44)
	round.set_border_width_all(4)
	round.border_color = palette.weapon
	frame.add_theme_stylebox_override("panel", desk.frame(88) if desk else round)
	frame.custom_minimum_size = Vector2(88, 88)
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(frame)
	boss_face = Control.new()
	boss_face.custom_minimum_size = Vector2(80, 80)
	boss_face.clip_contents = true
	boss_face.mouse_filter = Control.MOUSE_FILTER_IGNORE
	frame.add_child(boss_face)
	var column := VBoxContainer.new()
	column.alignment = BoxContainer.ALIGNMENT_CENTER
	column.add_theme_constant_override("separation", 2)
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(column)
	boss_name = LilloTheme.title("", 28)
	boss_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	boss_name.add_theme_color_override("font_color", accent)
	column.add_child(boss_name)
	boss_bar = _bar(Vector2(280, 32), palette.boss)
	column.add_child(boss_bar)
	row.visible = false
	return row


## A rounded bar `size` big filling with `colour` on a dark track, for the boss's health and the
## level's progress.
func _bar(size: Vector2, colour: Color) -> ProgressBar:
	if desk:
		return SummandosCrayonBar.new(size, colour)
	var bar := ProgressBar.new()
	bar.max_value = 1.0
	bar.show_percentage = false
	bar.custom_minimum_size = size
	bar.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var radius := int(size.y * 0.5)
	var back := StyleBoxFlat.new()
	back.bg_color = Color(palette.outline, 0.6)
	back.set_corner_radius_all(radius)
	back.set_border_width_all(3)
	back.border_color = palette.outline
	var fill := StyleBoxFlat.new()
	fill.bg_color = colour
	fill.set_corner_radius_all(radius)
	fill.set_border_width_all(3)
	fill.border_color = palette.outline
	fill.border_width_bottom = 6
	fill.border_color = palette.outline
	bar.add_theme_stylebox_override("background", back)
	bar.add_theme_stylebox_override("fill", fill)
	return bar


## What happened and the buttons, side by side on a phone held sideways.
func _build_result() -> Control:
	var screen := _screen()
	var box := _column(screen, true)
	result_cheer = Control.new()
	result_cheer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(result_cheer)
	var sides := _two_sides(box, Vector2(380, 240))
	result_heading = LilloTheme.title("", 24)
	result_heading.add_theme_color_override("font_color", accent)
	sides[0].add_child(result_heading)
	result_title = LilloTheme.title("", 72)
	sides[0].add_child(result_title)
	if desk:
		result_mark = SummandosMark.new(SummandosStationery.RED)
		sides[0].add_child(result_mark)
	result_detail = LilloTheme.title("", 28)
	result_detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	sides[0].add_child(result_detail)
	result_gate = LilloAbout._text("", _reading(), 24, LilloTheme.card_ink)
	result_gate.custom_minimum_size.y = 64
	result_gate.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	sides[0].add_child(result_gate)
	result_stars = CenterContainer.new()
	result_stars.custom_minimum_size = Vector2(0, 64)
	sides[0].add_child(result_stars)
	share_button = LilloTheme.button(texts.share, func() -> void: share_picked.emit())
	sides[1].add_child(share_button)
	next_button = LilloTheme.button(texts.next, func() -> void: next_picked.emit())
	if desk:
		desk.paint(next_button, "green")
	sides[1].add_child(next_button)
	again_button = LilloTheme.button(texts.again, func() -> void: again_picked.emit())
	sides[1].add_child(again_button)
	leave_buttons.append(LilloTheme.button(texts.menu, func() -> void: levels_picked.emit()))
	sides[1].add_child(leave_buttons[-1])
	return screen


## Names the pause and result cards' second button: Menu where it leads to the menu, else Levels.
func show_leave(label: String) -> void:
	for button in leave_buttons:
		button.text = label


## The card over a paused run: carry on, start the level again (not in endless runs), or leave
## (show_leave).
func _build_paused() -> Control:
	var screen := _screen()
	var box := _column(screen, true)
	box.add_child(LilloTheme.title(texts.paused, 72))
	var resume := LilloTheme.button(texts.resume, func() -> void: resume_picked.emit())
	if desk:
		desk.paint(resume, "green")
	box.add_child(resume)
	pause_again_button = LilloTheme.button(texts.again, func() -> void: again_picked.emit())
	box.add_child(pause_again_button)
	leave_buttons.append(LilloTheme.button(texts.menu, func() -> void: levels_picked.emit()))
	box.add_child(leave_buttons[-1])
	return screen


# --- Leaders, bosses and practice -------------------------------------------------------------

## `screen` emptied, with a new card's column in it.
func _redraw(screen: Control) -> VBoxContainer:
	for child in screen.get_children():
		child.queue_free()
	var box := _column(screen, true)
	box.add_theme_constant_override("separation", 12)
	return box


## The card on show is drawn again for the way the phone is now held.
func _turn_cards() -> void:
	if _turned == _sideways():
		return
	_turned = _sideways()
	for card in [[leaders, show_leaders], [bosses, show_bosses], [practice, show_practice]]:
		if card[0].visible:
			card[1].call()


func _sideways() -> bool:
	var area := get_viewport().get_visible_rect().size
	return area.x > area.y


func _reading_line(text: String, size := 24) -> Label:
	return LilloAbout._text(text, _reading(), size, LilloTheme.card_ink)


func _boss_name(look: Dictionary) -> String:
	return texts.boss_names[look.model] if desk else SummandosModels.boss_name(look, texts)


## The edge of a portrait's frame: `colour` for one that stands out, else a faint one.
func _edge(marked: bool, colour: Color) -> Color:
	return colour if marked else SummandosStationery.INK if desk else Color(1, 1, 1, 0.35)


## A round-cornered dark frame `side` across round `picture`.
func _framed(picture: Control, side: float, edge: Color) -> PanelContainer:
	var frame := PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = Color(palette.outline, 0.8)
	style.set_corner_radius_all(int(side * 0.2))
	style.set_border_width_all(4)
	style.border_color = edge
	style.set_content_margin_all(5)
	frame.add_theme_stylebox_override("panel", desk.frame(side, edge) if desk else style)
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	frame.custom_minimum_size = Vector2(side, side)
	picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	frame.add_child(picture)
	return frame


## Who may lead the squad: the picked one framed in gold, those still to earn under a padlock, which
## says how many stars they ask for.
func show_leaders() -> void:
	var box := _redraw(leaders)
	box.add_child(LilloTheme.title(texts.leader_title, 40))
	var total := SummandosProgress.total_stars()
	var note := _reading_line(texts.leader_note % total)
	note.custom_minimum_size.y = 60
	var grid := GridContainer.new()
	grid.columns = 4 if _sideways() else 2
	grid.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	grid.add_theme_constant_override("h_separation", 20)
	grid.add_theme_constant_override("v_separation", 14)
	box.add_child(grid)
	for name: String in SummandosLeaders.ALL:
		var look: Dictionary = SummandosLeaders.ALL[name]
		var open := SummandosLeaders.earned(name, total)
		var tile := VBoxContainer.new()
		tile.add_theme_constant_override("separation", 2)
		grid.add_child(tile)
		var button := Button.new()
		button.name = name
		button.flat = true
		button.focus_mode = Control.FOCUS_NONE
		button.custom_minimum_size = Vector2(150, 150)
		button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		var face := _portrait({"model": look.model, "tint": palette.squad, "clip": "Cheer", "spares": look.spares})
		face.modulate = Color.WHITE if open else Color(1, 1, 1, 0.35)
		var frame := _framed(face, 150, _edge(name == leader_name, palette.weapon if desk == null else SummandosStationery.RED))
		button.add_child(frame)
		if not open:
			button.add_child(LilloUnlockRow.padlock(Color(palette.outline, 0.85)) if desk else LilloUnlockRow.padlock())
		button.pressed.connect(func() -> void:
			if open:
				leader_picked.emit(name)
			else:
				note.text = texts.leader_locked % [texts.leaders[name], look.stars, total])
		tile.add_child(button)
		tile.add_child(LilloTheme.title(texts.leaders[name], 22))
		var price := _reading_line("★ %d" % look.stars if look.stars > 0 else "", 22)
		price.add_theme_color_override("font_color", accent)
		tile.add_child(price)
	box.add_child(note)
	box.add_child(LilloTheme.button(texts.close, show_screen.bind("settings"), 26, 64.0))
	show_screen("leaders")


## Every boss: the ones beaten with their portrait, name and where they fell; the others as a
## silhouette, with where the first of them waits.
func show_bosses() -> void:
	var box := _redraw(bosses)
	box.add_child(LilloTheme.title(texts.bosses, 40))
	var grid := GridContainer.new()
	grid.columns = 2 if _sideways() else 1
	grid.add_theme_constant_override("h_separation", 24)
	grid.add_theme_constant_override("v_separation", 8)
	box.add_child(grid)
	for boss in SummandosProgress.bosses():
		var row := HBoxContainer.new()
		row.name = String(boss.model).get_basename()
		row.add_theme_constant_override("separation", 14)
		grid.add_child(row)
		var face := _portrait(boss.look)
		face.modulate = Color.WHITE if boss.beaten else Color(0, 0, 0, 0.75)
		row.add_child(_framed(face, 92, _edge(boss.beaten, SummandosCast.colour(boss.look, desk != null))))
		var lines := VBoxContainer.new()
		lines.alignment = BoxContainer.ALIGNMENT_CENTER
		lines.add_theme_constant_override("separation", 0)
		lines.custom_minimum_size.x = 220 if _sideways() and get_viewport().get_visible_rect().size.x < 1000.0 else 330
		row.add_child(lines)
		var name := LilloTheme.title(_boss_name(boss.look) if boss.beaten else texts.boss_unknown, 26)
		var where := _reading_line((texts.boss_beaten if boss.beaten else texts.boss_waits) % [texts.modes[boss.mode], boss.number], 22)
		name.add_theme_color_override("font_color", accent if boss.beaten else Color(LilloTheme.card_ink, 0.7))
		for line: Label in [name, where]:
			line.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
			lines.add_child(line)
	box.add_child(LilloTheme.button(texts.close, func() -> void: menu_picked.emit(), 26, 64.0))
	show_screen("bosses")


## One of a row of choices, told apart from the rest while it is `chosen`.
func _choose(button: Button, chosen: bool) -> void:
	if desk:
		desk.paint(button, "yellow" if chosen else "grey")
	else:
		button.modulate.a = 1.0 if chosen else 0.5


## What to practise: the operations beside adding and taking away, and how the numbers are written,
## as they were left last time.
func show_practice() -> void:
	var kept: Array = LilloSettings.read("practice", [SummandosLevel.Ops.TIMES, SummandosLevel.Written.NUMBERS])
	var choice := {"ops": clampi(int(kept[0]), 0, 2), "written": clampi(int(kept[1]), 0, 2)}
	var box := _redraw(practice)
	box.add_child(LilloTheme.title(texts.practice, 48))
	for group in [["ops", texts.practice_what, texts.practice_ops], ["written", texts.practice_how, texts.practice_written]]:
		var key: String = group[0]
		box.add_child(_reading_line(group[1], 26))
		var row := HBoxContainer.new()
		row.name = key
		row.add_theme_constant_override("separation", 10)
		box.add_child(row)
		for i in 3:
			var button := LilloTheme.button(group[2][i], func() -> void: pass, 24, 84.0)
			button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			if key == "ops":
				# The gates' own face and size: these are the signs to look for on them.
				button.add_theme_font_override("font", SummandosWorld.gate_font())
				button.add_theme_font_size_override("font_size", 44)
			button.custom_minimum_size.x = 160
			_choose(button, i == choice[key])
			button.pressed.connect(func() -> void:
				choice[key] = i
				for k in 3:
					_choose(row.get_child(k), k == i)
				LilloSettings.write("practice", [choice.ops, choice.written])
				practice_changed.emit(choice.ops, choice.written))
			row.add_child(button)
	box.add_child(_reading_line(texts.practice_note))
	var buttons := BoxContainer.new()
	buttons.vertical = not _sideways()
	buttons.add_theme_constant_override("separation", 12)
	box.add_child(buttons)
	for button in [LilloTheme.button(texts.practice_go, func() -> void: practice_picked.emit(choice.ops, choice.written), 32, 80.0),
			LilloTheme.button(texts.close, func() -> void: menu_picked.emit(), 26, 64.0)]:
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		if desk and buttons.get_child_count() == 0:
			desk.paint(button, "green")
		buttons.add_child(button)
	show_screen("practice")
	practice_changed.emit(choice.ops, choice.written)
