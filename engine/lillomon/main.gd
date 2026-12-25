extends Node2D
## Lillomon: wires the rules (game/) to the screens (view/), the story of the beta and input.
##
## Options after `--`: `--lang=es|en`, `--hero=chica|chico`, `--champion=1` (Luisín is beaten at home), `--record=<seconds>` (beaten then, with the team in hand; with `--at` or `--screen`), `--league=1` (the Last Stage is won), `--rematch=<trainer>` (with `--at` or `--screen`: the stamp held and that trainer beaten, so they ask for today's rematch), `--at=<map>,<x>,<y>` (start in the
## world with a lillomon), `--screen=heroes|starters|battle|wild|dialog|elements|swap` (the chart; the question after a capture with the team full), `--face=up|down|left|right` (with `--at`: turn that way and press the action), `--breath=<n>` (the party has that much breath), `--fresh` (ignore the
## saved game), and LilloCapture's `--shot=<png> --after=<s>`.

## A beaten wild creature leaves a basket behind one time in this many.
const BASKET_ONE_IN := 4
## map -> the tune that plays there.
const TUNES := {"granja": "campo", "humedal": "campo", "canada": "campo", "casco": "barrio", "valleaguado": "barrio",
	"estacion": "barrio", "realsitio": "barrio", "puerto": "barrio", "vega": "campo", "catedral": "barrio", "casa": "barrio", "luisin": "barrio",
	"olivar": "campo", "mejorada": "barrio", "lagunas": "campo", "cripta": "barrio", "taller": "barrio",
	"puente": "campo", "torrejon": "barrio", "parque": "campo",
	"avalon": "campo", "paracuellos": "barrio", "control": "barrio", "cuesta": "campo", "berrocales": "campo",
	"garena": "campo", "alcala": "barrio", "claustro": "barrio", "complutum": "campo", "galerias": "barrio", "isla": "campo",
	"cerros": "campo", "villalbilla": "barrio", "carcavas": "campo", "lossantos": "barrio", "yeseria": "barrio", "ermita": "campo",
	"galiana": "campo", "apeadero": "campo", "llanos": "campo", "meco": "barrio", "tahona": "barrio", "chalet": "barrio", "pan_era": "barrio",
	"riosur": "campo", "rivas": "barrio", "observatorio": "barrio", "cantiles": "campo",
	"valdecarros": "campo", "villa": "barrio", "albufera": "barrio", "bar": "barrio", "palomeras": "barrio", "tiopio": "campo",
	"lago": "campo", "feria": "barrio", "bruja": "barrio", "rusa": "barrio", "noria": "barrio",
	"sol": "barrio", "sala_1": "barrio", "sala_2": "barrio", "sala_3": "barrio", "sala_4": "barrio", "despacho": "barrio", "reloj": "barrio"}
## map -> the picture behind its fights.
const SCENES := {"granja": "campo", "humedal": "humedal", "canada": "campo", "casco": "barrio", "valleaguado": "barrio",
	"estacion": "estacion", "realsitio": "barrio", "puerto": "barrio", "vega": "vega", "catedral": "catedral", "casa": "barrio", "luisin": "barrio",
	"olivar": "campo", "mejorada": "barrio", "lagunas": "humedal", "cripta": "catedral", "taller": "catedral",
	"puente": "humedal", "torrejon": "barrio", "parque": "campo",
	"avalon": "campo", "paracuellos": "barrio", "control": "etapa", "cuesta": "campo", "berrocales": "humedal",
	"garena": "campo", "alcala": "barrio", "claustro": "barrio", "complutum": "campo", "galerias": "galeria", "isla": "humedal",
	"cerros": "campo", "villalbilla": "barrio", "carcavas": "campo", "lossantos": "barrio", "yeseria": "telar", "ermita": "humedal",
	"galiana": "campo", "apeadero": "estacion", "llanos": "campo", "meco": "barrio", "tahona": "telar", "chalet": "salon", "pan_era": "barrio",
	"riosur": "humedal", "rivas": "humedal", "observatorio": "telar", "cantiles": "campo",
	"valdecarros": "campo", "villa": "barrio", "albufera": "barrio", "bar": "telar", "palomeras": "barrio", "tiopio": "campo",
	"lago": "humedal", "feria": "barrio", "bruja": "galeria", "rusa": "barrio", "noria": "barrio",
	"sol": "barrio", "sala_1": "etapa", "sala_2": "etapa", "sala_3": "etapa", "sala_4": "etapa", "despacho": "etapa", "reloj": "reloj"}
## The picture behind a leader's fight, whatever the map: her own hall.
const LEADER_SCENE := "telar"
## How many levels over the leader of the moment the strongest creature of a trainer of a leader's
## grade stands: none, and what makes the fight harder is a fourth creature and a plan.
const GRADE_OVER := 0
## The level of a creature a beaten trainer hands over.
const BROUGHT_LEVEL := 10
## The flag of a player who has been told what a room with no air does.
const AIR_TOLD := "air_told"
const HOME := LillomonMaps.HOME
## Where the rival waits at the station for another fight.
const RIVAL_WAITS_AT := Vector2i(13, 9)
## The road the rival will not let the player take before their second fight.
const RIVAL_GUARDS := "canada"
## The flag of a player whose mother has told them the way from home back to the farm.
const WAY_TOLD := "way_told"
## The tunes of a fight, each list from the one wanted to the one that always exists.
const LEADER_TUNES := ["lider", "rival"]
const WIN_TUNES := ["victoria"]
## The days the station's board shows after a quiet spell.
const QUIET_DAYS := 2
## The most one frame adds to the time played, in seconds: the long frame that follows a pause or
## the app coming back from the background is not time played.
const PLAYED_FRAME_MOST := 1.0
## What the vet charges, what a beaten trainer pays per level of their strongest, and Aunt Tere's
## pocket money with the first bag.
const VET_FEE := 10
## The most coins a day that hits which put coins aside pay.
const COINS_A_DAY := 40
const PRIZE_PER_LEVEL := 6
const POCKET_MONEY := LillomonSave.POCKET_MONEY
## What the daily rematch pays, whatever the levels: two visits to the vet.
const REMATCH_PRIZE := 20
## The sign of the café's doughnuts, and the flag that keeps the day the last one was eaten.
const DOUGHNUTS := "sign_rosquillas"
const DOUGHNUT_DAY := "doughnut_day"
## The dartboard's sign at the bar, and the flag a first win at it leaves.
const DARTS := "darts_ask"
const DARTS_WON := "won_darts"
const DARTS_RIVALS := ["primo_ruben", "primo_fabio"]
const DARTS_PRIZE := {"palomitas": 3}
## Who hands over the glass at the bar and who it is for, and the flags of carrying and delivering it.
const BARMAN := "tabernero"
const COLA_FOR := "primo_fabio"
const COLA_CARRIED := "carries_cola"
const COLA_DONE := "cola_done"
const STAMPS := ["pano", "chatarra", "maqueta", "cantil", "claustro", "yeso", "hogaza", "carrizo", "barrio"]
## How many of each the people of Coslada keep the player stocked with.
const MUM_BOCATAS := 3
const TERE_BASKETS := 5
## The creature the rival has caught by the second fight.
const RIVAL_SECOND := "nocturcio"
## The highest his strongest stands in that fight: two under the first leader's.
const RIVAL_SECOND_MOST := LillomonMaps.LEADER_BASE - 2
## The holder of the Lillostela, at home in the Casco: tips first, and a fight for whoever insists.
const CHAMPION := "luisin"
## Where whoever falls in the Last Stage wakes: before the medic of the square.
const STAGE_REST := ["sol", Vector2i(6, 13)]
## Who heals by decree; the others of the Last Stage send for the trolley.
const STAGE_DECREE := "presidente"
## The scenes of the Way's end, said in order under the clock.
const ENDING := ["ending_1", "ending_2", "ending_3", "ending_4", "ending_5", "ending_6", "ending_7", "ending_8"]
## The flag that keeps how long the game had been played when the Last Stage was won.
const STAGE_SECONDS := "stage_seconds"
## The scout of the Casco and his rival at the bar of the darts. What showing a creature pays,
## [with no stamps, more for each one]; the stamps from which he asks for the rival's line-up and
## what each pays for the other's; the stamp after which the last matchday is played, what each
## gives to whoever helps him win it, and how many more creatures shown open the season that gives
## the other. What the dart adds to the day's first offer.
const SCOUT_PAY := [15, 5]
const SPY_STAMPS := 8
const SPY_PAY := 60
const SPY := "spy"
const RIVAL_SCOUT := "primo_fabio"
const MATCHDAY_STAMP := "barrio"
const MATCHDAY_GIFTS := {"manu": "silbato", "primo_fabio": "dardo"}
const MATCHDAY := "matchday_"
const SEASON_SIGNINGS := 5
const SIGNINGS := "signings"
const SCOUT_DAY := "scout_day"
const WHISTLE_DAY := "whistle_day"
const DART_DAY := "dart_day"
const DART_PULL := 0.15
## The deals of the park: the stake, [for no stamps, more for each one]; the sign on their table; who
## at Meco bought a ticket and what they want back, nothing for the one who wants an apology in
## writing; the creature the one who deals hands over once out, and how far under the team's best.
const DEAL_STAKE := [20, 10]
const DEAL_TABLE := "sign_negocios"
## Set with a fighter of the Last Stage's name once its prize is paid: it is paid once.
const STAGE_PAID := "etapa_paid_"
## Where their table stands, and what it looks like once it is a lemonade stall.
const DEAL_MAP := "parque"
const DEAL_TABLE_AT := Vector2i(13, 17)
const DEAL_STALL := "mesa_limonada"
const DEAL_REFUNDS := {"vecina_meco": 40, "jugadora_padel": 40, "jubilado_meco": 0}
const DEAL_BRINGS := "huchin"
const DEAL_BRINGS_UNDER := 4
const REFUND := "refund_"
const APOLOGY_ASKED := "apology_asked"
const APOLOGY_GIVEN := "apology_given"
const STALL_DAY := "stall_day"
## The Big Match. Who may say yes, by zone: the first of a zone to be asked plays, the others of
## it come to cheer. A trainer says yes only once fought.
const BIG_MATCH_ZONES := {"coslada": ["gabriel", "bruno", "emma"], "sanfer": ["amaya", "ruben"], "mejorada": ["corredor_mejorada"], "torrejon": ["patinadora_torrejon"], "paracuellos": ["mirona"], "lossantos": ["chaval_santos"], "rivas": ["fotografo"], "vallecas": ["patinadora_albufera"]}
## Who picks up the balls, and says so once.
const BALL_BOY := "arturo"
## What Javi hands over at so many partners: [coins, things for the bag].
const BIG_MATCH_LOTS := {3: [300, {"palomitas": 3, "bocata": 2}], 6: [600, {"palomitas": 5, "tortilla": 3}]}
## Where the match is played, and what winning it pays besides the trophy and the racket.
const BIG_MATCH_COURT := ["meco", Vector2i(24, 21)]
const BIG_MATCH_PRIZE := 1500
## A creature that winning the match brings, "" for none.
const BIG_MATCH_BRINGS := ""
## Javi and his partner at the court: one team that takes turns, at a leader's grade.
const BIG_MATCH := {"id": "partidazo", "name": "javi", "actor": "javi", "figure": "javi_pareja", "grade": true, "over": -4, "scene": "pista", "agreed": true,
	"team": [["vencejet", 40], ["radiogrillo", 40], ["mangaviento", 41], ["urracero", 41], ["relampardal", 42], ["campanaria", 44]],
	"turns": ["javi", "pareja_javi", "javi", "pareja_javi", "javi", "pareja_javi"]}
## Before a trainer's id: fought once, won or lost. Before a person's: has said they will cheer.
const FOUGHT := "fought_"
const CHEERS := "cheers_"
const JAVI_DAY := "javi_day"
## How many scenes of the ending are told before the clock stops; the one after it is told in the
## silence, and the rest down in the square.
const ENDING_STOPS := 5
## Where the player stands in the square for the end, where the row of neighbours begins, who
## they are ([map, id]), how many of the old ones cross and how long the first takes.
const ENDING_AT := Vector2i(14, 9)
const ENDING_ROW := Vector2i(5, 6)
const ENDING_CROWD := [["granja", "tere"], ["realsitio", "hilaria"], ["taller", "sole"], ["parque", "maximo"], ["control", "amparo"], ["claustro", "fulgencio"], ["yeseria", "casimiro"], ["tahona", "candela"], ["observatorio", "reme"], ["bar", "tabernero"]]
const ENDING_PERSON := "ending_"
const ENDING_SHAPES := 6
## How many times its picture each of the old ones is drawn at as it crosses the square.
const ENDING_GROWN := 3
## Seconds between one of them setting out across the square and the next.
const ENDING_APART := 2.6
## Set once the champion has shown the player who lives at his home now.
const GUESTS_SHOWN := "saw_antiguos_home"
## The shelf of the player's home, where the cup stands once it is won.
const CUP_SHELF := "sign_balda"
const ENDING_CROSSING := 9.0
## How many times in a row he must be spoken to before he offers a fight; one fewer once his
## tips have all been heard.
const CHAMPION_INSISTS := 3
## The place's name: how far down the screen it is written, the least room a band beside a room
## must give it, and the gap kept to that band's sides.
const PLACE_TOP := 128.0
const PLACE_BAND := 180.0
const PLACE_MARGIN := 24.0
## Between the name and the goal's line when both are seated beside a room.
const PLACE_GAP := 12.0
## Between the minimap in its corner and the goal's line or the place's name beside it.
const MINIMAP_GAP := 12.0
## The mascot, where it waits in Valleaguado until it joins the player, and the level it joins at.
const MASCOT := "parlotin"
const MASCOT_AT := Vector2i(18, 13)
const MASCOT_LEVEL := 5
const RIVAL_PATH := [Vector2i(11, 12), Vector2i(11, 11), Vector2i(11, 10), Vector2i(11, 9), Vector2i(11, 8),
	Vector2i(11, 7), Vector2i(11, 6), Vector2i(11, 5)]

## key of a saying -> how many times it has been said, so people do not repeat themselves.
var _spoken := {}
## Times the champion has been spoken to since the player came in or last had his offer.
var _insisted := 0
var texts := LillomonTexts.for_language(OS.get_locale_language())
var save := LillomonSave.new()
## The title is what is on screen: back leaves the game only from there.
var at_title := false
## Counts the games begun and the returns to the title, so a start left half-way does not go on.
var _starting := 0
var world := LillomonWorld.new()
var layer := CanvasLayer.new()
var ui := Control.new()
var pad := LillomonPad.new()
var dialog := LillomonDialog.new()
var screens := LillomonScreens.new()
var battle_view := LillomonBattleView.new()
var darts := LillomonDartsView.new()
var transition := LillomonTransition.new()
var place: Label
var team_button: Button
var minimap := LillomonMinimap.new()
var _pad_gave_way := false
var _team_gave_way := false
var keys := LillomonKeys.new()
var _backed_at := 0
var _run_held := false
var _backed_by := ""
var goal: Label
## The goal's line the minimap's marks were made for.
var _minimap_goal := ""
## The room the goal's line leaves the minimap, in its row at the top.
var _minimap_room: Control
## Steps left on which the tall grass stays quiet.
var _calm := 0
var rng := RandomNumberGenerator.new()
var in_world := false
## The day the station's board and the daily rematch go by, in place of the phone's; a test sets it.
const WALL := "sign_muro"
const GROWN_SIDE := 256.0
var today := -1
## The day the marks and the goal on screen were made for.
var _shown_day := -1
## Returns the hour of the day, 0 to 23; a test and `--hour` set their own.
var clock := func() -> int: return Time.get_time_dict_from_system().hour
## True from a lost fight, settled as it ends, until the player wakes.
var _waking := false
## True while the fight is one whose loss leaves the player where they stand, healed.
var _stays := false
## What is told on waking instead of the usual line; "" for the usual one.
var _wake_says := ""
## True while the end of the Way is being told: no goal, map, pad or Team button over the scene.
var _staged := false
## The old ones still crossing the square at the end of the Way.
var _crossing: Array = []
## The picture behind the leader's fight that comes.
var _hall := LEADER_SCENE


func _ready() -> void:
	if LilloCapture.rehost(self):
		return
	var args := OS.get_cmdline_user_args()
	if LilloArgs.has("--lang", args):
		texts = LillomonTexts.for_language(LilloArgs.value("--lang", "es", args))
	RenderingServer.set_default_clear_color(LillomonPalette.INK)
	_controller_buttons()
	add_child(LilloCapture.new())
	rng.randomize()
	var audio := LilloAudio.new(LilloAudio.load_effects(LillomonSound.EFFECTS))
	add_child(audio)
	LillomonSound.audio = audio
	audio.click_on_buttons("click")
	if LilloArgs.has("--hour", args):
		var fixed := int(LilloArgs.value("--hour", "12", args))
		clock = func() -> int: return fixed
	add_child(world)
	add_child(layer)
	ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ui.theme = LilloTheme.build(LillomonFonts.title(), LillomonPalette.BUTTON, LillomonPalette.INK)
	LillomonWidgets.square_buttons(ui.theme)
	ui.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(ui)
	ui.add_child(pad)
	place = LillomonWidgets.text("", 30, Color.WHITE, true)
	place.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	place.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	# Deferred: the world has to lay the map on the new screen first.
	get_viewport().size_changed.connect(_seat_place, CONNECT_DEFERRED)
	place.add_theme_constant_override("outline_size", 10)
	place.add_theme_color_override("font_outline_color", LillomonPalette.INK)
	place.modulate.a = 0.0
	LillomonWidgets.backed(place)
	ui.add_child(place)
	var top := MarginContainer.new()
	top.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.add_child(top)
	LilloSafeArea.attach(top)
	goal = LillomonWidgets.text("", 24, Color.WHITE, true)
	goal.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	goal.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	goal.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	goal.add_theme_constant_override("outline_size", 8)
	goal.add_theme_color_override("font_outline_color", LillomonPalette.INK)
	goal.mouse_filter = Control.MOUSE_FILTER_IGNORE
	goal.visible = false
	LillomonWidgets.backed(goal)
	goal.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var along := HBoxContainer.new()
	along.mouse_filter = Control.MOUSE_FILTER_IGNORE
	along.add_theme_constant_override("separation", 0)
	top.add_child(along)
	along.add_child(goal)
	_minimap_room = Control.new()
	_minimap_room.mouse_filter = Control.MOUSE_FILTER_IGNORE
	along.add_child(_minimap_room)
	team_button = LillomonWidgets.button(texts.t("team"), _open_team, 26, 84)
	team_button.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	team_button.visible = false
	ui.add_child(team_button)
	var corner := MarginContainer.new()
	corner.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	corner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.add_child(corner)
	LilloSafeArea.attach(corner)
	pad.safe = corner
	_place_team_button()
	get_viewport().size_changed.connect(_place_team_button)
	minimap.size_flags_horizontal = Control.SIZE_SHRINK_END
	minimap.visible = false
	minimap.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	minimap.pressed.connect(_open_atlas)
	corner.add_child(minimap)
	screens.texts = texts
	battle_view.texts = texts
	ui.add_child(battle_view)
	ui.add_child(screens)
	darts.texts = texts
	ui.add_child(darts)
	ui.add_child(dialog)
	keys.roots = [dialog, battle_view, screens]
	keys.talk = dialog
	ui.add_child(keys)
	ui.add_child(transition)
	pad.direction_changed.connect(func(d: Vector2i) -> void: world.held = d)
	pad.action.connect(_action)
	pad.player_at = world.player_on_screen
	pad.keep_clear = [team_button, minimap]
	pad.run = LilloSettings.read("run", true)
	world.running = pad.run
	pad.run_switched.connect(func(on: bool) -> void:
		LilloSettings.write("run", on)
		world.running = on or _run_held)
	world.stepped.connect(_stepped)
	world.interacted.connect(_interacted)
	dialog.visibility_changed.connect(_pad_gives_way)
	world.bumped.connect(func(at: Vector2i) -> void:
		if LillomonMaps.closed_way(world.map, at) and not world.locked:
			_tell(texts.t("way_closed")))
	screens.play_pressed.connect(_show_slots)
	screens.slot_chosen.connect(_open_slot)
	screens.slot_erased.connect(func(slot: int) -> void:
		LillomonSave.erase(LilloSettings.PATH, slot)
		_show_slots(texts.t("slot_gone") % (slot + 1)))
	screens.slots_closed.connect(_show_title)
	screens.speed_changed.connect(_set_speed)
	if not (LilloArgs.has("--fresh", args) or "--fresh" in args):
		save = LillomonSave.load_from(LilloSettings.PATH, LillomonSave.last_slot())
	if LilloArgs.has("--hero", args):
		save.hero = LilloArgs.value("--hero", "chica", args)
	if LilloArgs.has("--champion", args):
		save.flags[LillomonSave.CHAMPION_BEATEN] = true
	for flag: String in LilloArgs.value("--flags", "", args).split(",", false):
		save.flags[flag] = true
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
	mine.species = LillomonBestiary.SPECIES[mine.species].evolves
	battle_view._evolve()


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
	if LilloArgs.has("--foe-hp", OS.get_cmdline_user_args()):
		battle_view.battle.foe_bocatas = 0
	battle_view._choose(choice)


func _tap_for_the_picture(taps: int) -> void:
	for tap in taps:
		await get_tree().create_timer(0.4).timeout
		if dialog.asking and dialog._index == dialog._lines.size() - 1:
			dialog.answer(0)
		else:
			dialog.advance()


func _debug_start(args: PackedStringArray) -> bool:
	var screen := LilloArgs.value("--screen", "", args)
	if LilloArgs.has("--at", args) or screen in ["darts", "battle", "wild", "dialog", "team", "summary", "rematch", "box", "bag", "bestiary", "entry", "elements", "swap", "shop", "offer", "pass", "atlas", "board", "techniques", "leader", "demo", "difficulty", "ask", "lillostela", "square"]:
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
		save.flags["rival"] = true
		if LilloArgs.has("--rematch", args):
			save.stamps = ["pano"]
			save.flags["beat_" + LilloArgs.value("--rematch", "", args)] = true
		if LilloArgs.has("--stamps", args):
			save.stamps = Array(LilloArgs.value("--stamps", "pano", args).split(",", false))
			save.flags["rematch"] = true
			save.flags["sanfer"] = true
			for seen in LilloArgs.value("--seen", "", args).split(",", false):
				save.flags[LillomonAtlas.SEEN + seen] = true
		_hall = LilloArgs.value("--hall", LEADER_SCENE, args)
		if LilloArgs.has("--record", args):
			save.played = float(LilloArgs.value("--record", "0", args))
			save.flags[LillomonSave.CHAMPION_BEATEN] = true
			save.note_champion_win(save.lineup())
		_enter_world()
		if LilloArgs.has("--breath", args):
			for m: LillomonMonster in save.party:
				m.aliento = int(LilloArgs.value("--breath", "0", args))
		if LilloArgs.has("--face", args):
			world.show_map(world.map, world.player_at, LilloArgs.value("--face", "up", args))
			_people()
			_casts = int(LilloArgs.value("--casts", "0", args))
			world.interact.call_deferred()
			_tap_for_the_picture(int(LilloArgs.value("--taps", "0", args)))
		if screen == "battle":
			var rival := LillomonMonster.new(LillomonBestiary.rival_of(save.lead().species), 4)
			_fight(rival, false, "%s: %s" % [texts.t("name_rival"), rival.name()], false, LilloArgs.value("--trainer", "rival", args))
		elif screen == "darts":
			pad.visible = false
			team_button.visible = false
			goal.visible = false
			darts.start(texts.t("name_" + DARTS_RIVALS[0]))
			darts.throw()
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
			var team: Array = []
			for member in LilloArgs.value("--foes", "sedalia:23,erizal:21", args).split(","):
				team.append(LillomonMonster.new(member.split(":")[0], int(member.split(":")[1])))
			team[0].hp = mini(team[0].hp, int(LilloArgs.value("--foe-hp", "9999", args)))
			if LilloArgs.has("--nearly", args):
				save.party[0].xp = save.party[0].xp_to_next() - 1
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
		elif screen == "summary":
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
		elif screen == "rematch":
			_fight(_rival_team(), false, "%s: %s" % [texts.t("name_rival"), LillomonBestiary.SPECIES[RIVAL_SECOND].name], false, "rival")
		elif screen == "bestiary" or screen == "entry":
			save.note_owned()
			for id in ["nocturcio", "ciguin", "cangrillo"]:
				save.meet(id)
			_open_team()
			if screen == "entry":
				screens.show_entry(save, LilloArgs.value("--entry", "chivasco", args), 7)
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


func _set_speed() -> void:
	if not battle_view._hurried():
		battle_view.pause = LillomonBattleView.FAST_PAUSE if save.fast else LillomonBattleView.NORMAL_PAUSE


func _show_title() -> void:
	in_world = false
	at_title = true
	_starting += 1
	pad.release()
	pad.visible = false
	world.held = Vector2i.ZERO
	world.locked = true
	team_button.visible = false
	goal.visible = false
	LillomonSound.music("title")
	screens.show_title()


func _show_slots(note := "") -> void:
	at_title = false
	var games := []
	for slot in LillomonSave.SLOTS:
		games.append(LillomonSave.load_from(LilloSettings.PATH, slot))
	screens.show_slots(games, note)


## Goes on with the game kept in `slot`, or starts one there.
func _open_slot(slot: int) -> void:
	LillomonSave.remember_slot(slot)
	save = LillomonSave.load_from(LilloSettings.PATH, slot)
	if save.started():
		_set_speed()
		_continue()
	else:
		_new_game(slot)


func _new_game(slot := 0) -> void:
	at_title = false
	_starting += 1
	var mine := _starting
	save = LillomonSave.new()
	save.slot = slot
	_set_speed()
	screens.show_heroes()
	var hero: String = await screens.hero_chosen
	if mine != _starting:
		return
	save.hero = hero
	screens.show_difficulty()
	var difficulty: String = await screens.difficulty_chosen
	if mine != _starting:
		return
	save.difficulty = difficulty
	screens.close()
	save.map = LillomonMaps.OPENING_MAP
	save.at = LillomonMaps.OPENING
	_enter_world()
	world.face("left")
	await _say("madre", "madre", "mum_letter")
	await _say("carta", "", "intro")
	await _tell(texts.t("controls"))


## Goes on with the game in hand, put right first if it was left half-way through a scene.
func _continue() -> void:
	screens.close()
	var mended := save.mend()
	_enter_world()
	if mended:
		_keep()
	if save.flags.get(LillomonSave.ENDING_OWED, false):
		await _end_the_way()


func _enter_world() -> void:
	in_world = true
	world.locked = false
	pad.visible = true
	team_button.visible = save.started()
	world.hero = save.hero
	world.scarf = save.beat_champion() or save.won_league()
	world.trophy = save.beat_old_ones()
	world.riding = save.flags.get("has_bici", false)
	world.afloat = save.flags.get("has_barca", false)
	world.hour = clock.call()
	save.flags[LillomonAtlas.SEEN + save.map] = true
	world.show_map(save.map, save.at)
	_announce()


## Puts in the map the people who are only there for a while.
func _people() -> void:
	if world.map == LillomonMaps.OPENING_MAP and not save.started() and not world.people.has("madre"):
		world.add_person("madre", "madre", LillomonMaps.MOTHER_AT, "right")
	if world.map == "estacion" and save.rival_waits() and not world.people.has("rival"):
		world.add_person("rival", "rival", RIVAL_WAITS_AT + (Vector2i.LEFT if world.player_at == RIVAL_WAITS_AT else Vector2i.ZERO), "up")


	if world.map == "valleaguado" and save.flags.get("rival", false) and not save.flags.get(MASCOT, false) and not world.people.has(MASCOT):
		world.add_person(MASCOT, MASCOT, MASCOT_AT + (Vector2i.RIGHT if world.player_at == MASCOT_AT else Vector2i.ZERO), "down")
	if not save.flags.get(LillomonSave.DEAL_HELD, false) and save.deals_over() and _day() > int(save.flags.get(LillomonSave.DEAL_DAY, -1)):
		save.flags[LillomonSave.DEAL_HELD] = true
		save.store()
	if world.map == DEAL_MAP and save.flags.get(LillomonSave.DEAL_FREED, false):
		world.reskin(DEAL_TABLE_AT, DEAL_STALL)
	for who: Dictionary in LillomonMaps.MAPS[world.map].npcs:
		if world.people.has(who.id) and not LillomonMaps.present(who, save.flags):
			world.remove_person(who.id)
	for find: Dictionary in LillomonMaps.finds(world.map):
		if not save.flags.get(LillomonMaps.FOUND + find.id, false) and not world.people.has(find.id):
			world.add_find(find.id, Vector2i(find.at[0], find.at[1]))
	for obstacle: Dictionary in LillomonMaps.obstacles(world.map):
		if not save.flags.get(LillomonMaps.OPENED + obstacle.id, false) and not world.people.has(obstacle.id):
			world.add_obstacle(obstacle.id, Vector2i(obstacle.at[0], obstacle.at[1]), obstacle.kind)
	_mark_fights()


## The mascot follows the player home from the square.
func _meet_mascot() -> void:
	await _say("", "", "mascot_meets")
	var friend := _wild(MASCOT, MASCOT_LEVEL)
	var joined := save.keep(friend)
	save.flags[MASCOT] = true
	save.note_owned()
	world.remove_person(MASCOT)
	_keep()
	LillomonSound.play("caught")
	await _tell(texts.t("joined" if joined else "boxed") % friend.name())
	await _tell(texts.t("mascot_temper") % [friend.name(), texts.t("temper_is_" + friend.temperament)])


func _show_goal() -> void:
	screens.rematch = _rematch_today()
	var said := goal.text
	goal.text = "▸ " + screens.goal_line(save)
	if goal.text != said:
		_seat_place()
	goal.visible = in_world and not battle_view.visible and not screens.visible and not _staged


func _announce() -> void:
	if world.map == "realsitio" and not save.flags.get("sanfer", false):
		save.flags["sanfer"] = true
	_people()
	_casts = 0
	_show_goal()
	LillomonSound.music(TUNES.get(world.map, "campo"))
	place.text = texts.t("map_" + world.map)
	var met := save.met_in(world.map)
	if met[1] > 0:
		place.text += "\n" + texts.t("place_met") % met
	_seat_place()
	place.modulate.a = 1.0
	var tween := create_tween()
	tween.tween_interval(1.6)
	tween.tween_property(place, "modulate:a", 0.0, 0.6)


func _seat_place() -> void:
	if world.map == "":
		return
	var room := Rect2()
	if LillomonTiles.ground(world.map, -Vector2i.ONE) in LillomonTiles.WALLS:
		room = Rect2(world.position, Vector2(LillomonMaps.size(world.map)) * LillomonWorld.TILE * world.zoom)
	var view := get_viewport().get_visible_rect().size
	var seat := place_seat(view, room, _written(place, -1.0))
	place.position = seat.position
	place.size = Vector2(seat.size.x, 0)
	var under := goal_seat(view, seat, _written(place, seat.size.x).y)
	# With no height left for all its lines under the name, the goal goes back to the top.
	if under.has_area() and under.position.y + _written(goal, under.size.x).y + PLACE_GAP > view.y:
		under = Rect2()
	# Out of its container's hands while it is seated with the name.
	goal.top_level = under.has_area()
	if goal.top_level:
		goal.position = under.position
		goal.size = Vector2(under.size.x, 0)
	else:
		goal.get_parent().get_parent().queue_sort()
		# The goal's lines are at the top, two of them on the day of a rematch: the name goes under them.
		var margins: MarginContainer = goal.get_parent().get_parent()
		var wide := view.x - margins.get_theme_constant("margin_left") - margins.get_theme_constant("margin_right") - _minimap_room.custom_minimum_size.x
		place.position.y = maxf(place.position.y, margins.get_theme_constant("margin_top") + _written(goal, wide).y + PLACE_GAP * 2.0)


	_clear_of_minimap()


## The place's name is never written over the minimap: it goes under it when the two would meet.
func _clear_of_minimap() -> void:
	if not minimap.visible:
		return
	var corner := Rect2(minimap.global_position, minimap.size).grow(MINIMAP_GAP)
	var said := _written(place, place.size.x)
	var name := Rect2(place.position + Vector2((place.size.x - said.x) / 2.0 - 20.0, -5.0), said + Vector2(40, 10))
	if name.intersects(corner):
		place.position.y = corner.end.y


## The size of a label's words in its face, on one line or wrapped to `wide`.
func _written(label: Label, wide: float) -> Vector2:
	return LillomonWidgets.written(label, wide) + Vector2(label.get_theme_constant("outline_size"), 0)


## Where a place's name `name` (its size) is written on a screen `view`: across the top, in the
## middle. A room does not fill a screen on its side: when `room` reaches up under the name there,
## the name goes in the band beside the room, which is as wide as what comes back; under the room
## when that band is too thin, and at the top, over it, when there is no height left under it either.
static func place_seat(view: Vector2, room: Rect2, name: Vector2) -> Rect2:
	var top := Rect2((view.x - name.x) / 2.0, PLACE_TOP, name.x, name.y)
	if not room.has_area() or not room.intersects(top):
		return top
	var band := room.position.x - PLACE_MARGIN * 2.0
	if band >= PLACE_BAND:
		return Rect2(PLACE_MARGIN, PLACE_TOP, band, name.y)
	if room.end.y + name.y <= view.y:
		return Rect2(top.position.x, room.end.y, name.x, name.y)
	return top


## Where the goal's line is written once the place's name, `high` tall, has been seated at `seat`
## off a room: under the name, as wide as its band, or right across the screen when the name is
## under the room. No area when the name is at the top in the middle: the goal keeps its own place.
static func goal_seat(view: Vector2, seat: Rect2, high: float) -> Rect2:
	if seat.position.y != PLACE_TOP:
		return Rect2(0, seat.position.y + high, view.x, view.y - seat.position.y - high)
	if seat.position.x == PLACE_MARGIN and seat.get_center().x < view.x / 2.0 - 1.0:
		return Rect2(seat.position.x, PLACE_TOP + high + PLACE_GAP, seat.size.x, view.y)
	return Rect2()


## A person speaks `key`'s lines; the player cannot move until they end.
func _say(who: String, portrait: String, key: String) -> void:
	world.locked = true
	pad.release()
	dialog.say(texts.t("name_" + who) if who != "" else "", portrait, texts.saying(key, _spoken.get(key, 0)))
	_spoken[key] = int(_spoken.get(key, 0)) + 1
	await dialog.done
	world.locked = false


## A person speaks `key`'s lines, then `more`, and ends by asking for a fight. Returns true for
## yes; going back is a no.
func _ask_to_fight(who: String, portrait: String, key: String, more: Array = []) -> bool:
	world.locked = true
	pad.release()
	var lines: Array = texts.saying(key, _spoken.get(key, 0)).duplicate()
	_spoken[key] = int(_spoken.get(key, 0)) + 1
	lines.append_array(more)
	lines.append(texts.t("ask_fight"))
	team_button.visible = false
	dialog.ask(texts.t("name_" + who), portrait, lines, [texts.t("yes"), texts.t("not_now")], 1)
	var picked: int = await dialog.answered
	team_button.visible = save.started()
	world.locked = false
	return picked == 0


## Hangs the mark of a fight on offer over everybody of the map who would fight if asked.
func _mark_fights() -> void:
	_shown_day = _day()
	var again := _rematch_today()
	for n: Dictionary in LillomonMaps.MAPS[world.map].npcs:
		var lead: Dictionary = LillomonMaps.npc(world.map, n.sides_with) if n.has("sides_with") else n
		var waits: bool = lead.has("team") and save.started() and not save.flags.get("beat_" + lead.id, false) and ready_for(lead, save.flags)
		world.mark(n.id, waits or n.id == again, mark_of(lead))
		if n.get("court", false):
			var played: bool = save.flags.get(LillomonSave.BIG_MATCH_WON, false)
			world.mark(n.id, save.big_match() >= LillomonSave.PARTNERS or (played and int(save.flags.get(JAVI_DAY, -1)) < _day()), "grade")
	world.mark("rival", world.map == "estacion" and save.rival_waits())


## The text somebody who only talks says to a game with `stamps`: their own, or the one their `with`
## gives once its stamp is held.
static func says(who: Dictionary, stamps: Array, flags := {}) -> String:
	var later: Dictionary = who.get("with", {})
	if later.has("stamp") and stamps.has(later.stamp):
		return later.says
	if later.has("flag") and flags.get(later.flag, false):
		return later.says
	return who.get("says", who.id)


## True when trainer `who` fights a game with `flags`: everybody of their `needs` is beaten, or
## holds one of the flags their `instead` lists for that one.
static func ready_for(who: Dictionary, flags: Dictionary) -> bool:
	var instead: Dictionary = who.get("instead", {})
	for other: String in who.get("needs", []):
		if flags.get("beat_" + other, false):
			continue
		if not instead.get(other, []).any(func(flag: String) -> bool: return flags.get(flag, false)):
			return false
	return true


## The kind of fight mark trainer `who` carries: a leader's, that of a leader's grade, or "" for
## the plain one.
static func mark_of(who: Dictionary) -> String:
	if who.get("final", false):
		return "last"
	if who.get("id", "") == STAGE_DECREE:
		return "crown"
	return "leader" if who.has("stamp") else "grade" if who.get("grade", false) else ""


## The picture of person `who` of a map for the dialogue: their own, their trade's (the name they
## speak under) or their figure's, whichever is drawn; "" for none.
func _face(who: Dictionary) -> String:
	for key: String in [who.get("id", ""), who.get("name", ""), who.get("actor", "")]:
		if key != "" and ResourceLoader.exists("res://assets/portraits/%s.png" % key):
			return key
	return ""


func _talk(who: String, portrait: String, key: String) -> void:
	await _say(who, portrait, key)


func _tell(words: String) -> void:
	world.locked = true
	pad.release()
	dialog.say("", "", [words])
	await dialog.done
	world.locked = false


## The pad and the Team button are not drawn over a line of dialogue or a question, and come back
## with the world.
func _pad_gives_way() -> void:
	if dialog.visible and pad.visible:
		_pad_gave_way = true
		_team_gave_way = team_button.visible
		pad.visible = false
		team_button.visible = false
	elif not dialog.visible and _pad_gave_way:
		_pad_gave_way = false
		pad.visible = not battle_view.visible
		team_button.visible = _team_gave_way and pad.visible


func _action() -> void:
	if darts.visible:
		darts.throw()
	elif dialog.visible:
		dialog.advance()
	elif in_world and not battle_view.visible and not screens.visible:
		world.interact()


## The player takes a thing found on the ground: it goes in the bag, once.
func _pick_up(find: Dictionary) -> void:
	save.flags[LillomonMaps.FOUND + find.id] = true
	save.give(find.get("gives", {find.item: 1}))
	world.remove_person(find.id)
	_keep()
	LillomonSound.play("heal")
	await _tell(texts.t(find.text) if find.has("text") else texts.t("found") % texts.t("item_" + find.item))


## The player faces `obstacle`: one row for each creature that can open it, its sprite and its
## cheapest technique; a hint when none can. One short of the breath says so and opens nothing.
func _face_obstacle(obstacle: Dictionary) -> void:
	if obstacle.has("item"):
		if not save.flags.get("has_" + str(obstacle.item), false):
			await _tell(texts.t(obstacle.kind + "_hint"))
			return
		save.flags[LillomonMaps.OPENED + str(obstacle.id)] = true
		world.remove_person(obstacle.id)
		_keep()
		LillomonSound.play("heal")
		await _tell(texts.t(obstacle.kind + "_opened"))
		return
	var options := LillomonField.openers(save.party, obstacle)
	if options.is_empty():
		await _tell(texts.t(obstacle.kind + ("_strength" if LillomonField.lacks_strength(save.party, obstacle) else "_hint")))
		return
	var rows: Array = []
	var species: Array = []
	for option: Dictionary in options:
		rows.append(LillomonTechniques.label(option.technique, option.who.rank(), texts.language))
		species.append(option.who.species)
	rows.append(texts.t("field_leave"))
	world.locked = true
	pad.release()
	dialog.ask("", "", [texts.t(obstacle.kind + "_face")], rows, rows.size() - 1, true, species)
	var picked: int = await dialog.answered
	world.locked = false
	if picked >= options.size():
		return
	var by: Dictionary = options[picked]
	if not LillomonField.open(save, obstacle, by):
		await _tell(texts.t("field_winded") % by.who.name() + " " + texts.t("field_breath"))
		return
	world.remove_person(obstacle.id)
	_keep()
	LillomonSound.play("heal")
	await _tell(texts.t(obstacle.kind + "_opened") % [by.who.name(), LillomonTechniques.label(by.technique, by.who.rank(), texts.language)])


func _interacted(kind: String, id: String) -> void:
	if kind == "bench":
		if LillomonField.sat(save):
			_keep()
			LillomonSound.play("heal")
		await _tell(texts.t("bench"))
		return
	for obstacle: Dictionary in LillomonMaps.obstacles(world.map):
		if obstacle.id == id:
			await _face_obstacle(obstacle)
			return
	if kind == "water":
		await _fish()
		return
	if kind == "sign":
		if await _legend_word(id):
			return
		if id == "sign_incidents":
			await _incidents()
		elif id == DOUGHNUTS:
			await _doughnut()
		elif id == DARTS:
			await _play_darts()
		elif id == DEAL_TABLE:
			await _deal_table()
		elif id == WALL:
			await _wall()
		elif id == CUP_SHELF:
			await _tell(texts.t("sign_copa" if save.beat_old_ones() else CUP_SHELF))
		else:
			await _tell(texts.t(id))
		return
	for find: Dictionary in LillomonMaps.finds(world.map):
		if find.id == id:
			await _pick_up(find)
			return
	var who := LillomonMaps.npc(world.map, id)
	match id:
		"tere":
			if save.started():
				await _say("tere", "tere", "tere_campeon" if save.won_league() else "tere_again")
				var baskets := save.top_up(LillomonItems.PIPAS, TERE_BASKETS)
				if baskets > 0:
					_keep()
					LillomonSound.play("heal")
					await _tell(texts.t("tere_baskets") % baskets)
			else:
				await _first_lillomon()
		"madre" when not save.started():
			await _say("madre", "madre", "mum_go")
		"madre":
			await _say("madre", _face(who), "madre")
			save.rest(HOME[0], HOME[1])
			_keep()
			LillomonSound.play("heal")
			await _tell(texts.t("healed"))
			var bocatas := save.top_up(LillomonItems.BOCATA, MUM_BOCATAS) if save.flags.get("rival", false) else 0
			if bocatas > 0:
				_keep()
				await _tell(texts.t("mum_bocatas") % bocatas)
		"rival":
			await _rematch()
		MASCOT:
			await _meet_mascot()
		CHAMPION:
			await _champion(who)
		_:
			if await _side_word(who):
				pass
			elif who.has("deal"):
				await _deal_word(who)
			elif who.get("scout", false):
				await _scout(who)
			elif who.get("court", false):
				await _javi(who)
			elif who.has("shop"):
				await _say(who.get("name", id), _face(who), "shop")
				pad.release()
				pad.visible = false
				team_button.visible = false
				goal.visible = false
				world.locked = true
				screens.show_shop(save, who.shop)
				await screens.shop_closed
				screens.close()
				_show_goal()
				pad.visible = true
				team_button.visible = true
				world.locked = false
				_keep()
			elif who.get("vet", false):
				save.rest(world.map, world.player_at)
				var short := save.money < VET_FEE
				save.pay(VET_FEE)
				_keep()
				LillomonSound.play("heal")
				var words: String = texts.saying("vet_broke" if short else "vet", _spoken.get("vet", 0))[0]
				_spoken["vet"] = int(_spoken.get("vet", 0)) + 1
				world.locked = true
				pad.release()
				dialog.say(texts.t("name_" + who.get("name", id)), _face(who), [words % VET_FEE if not short else words])
				await dialog.done
				world.locked = false
			elif who.has("plays"):
				await _play_at_fighting(who)
			elif who.has("sides_with"):
				await _beside(who)
			elif id == BARMAN and await _errand(who):
				pass
			elif who.has("team") and save.started():
				await _challenge(who)
			else:
				await _say(who.get("name", id), _face(who), says(who, save.stamps, save.flags))


## The café's doughnut heals the team, one a day; it is no place to wake at, as a vet's is.
func _doughnut() -> void:
	await _tell(texts.t(DOUGHNUTS))
	if not save.started():
		return
	if int(save.flags.get(DOUGHNUT_DAY, -1)) >= _day():
		await _tell(texts.t("rosquilla_gone"))
		return
	save.heal()
	save.flags[DOUGHNUT_DAY] = _day()
	_keep()
	LillomonSound.play("heal")
	await _tell(texts.t("rosquilla_eaten"))


## Whoever stands beside a leader as `who` does: the same fight as the leader's until it is won,
## and their own words after.
func _beside(who: Dictionary) -> void:
	if await _errand(who):
		return
	var lead := LillomonMaps.npc(world.map, who.sides_with)
	if save.flags.get("beat_" + str(lead.id), false) or not save.started():
		await _say(who.get("name", who.id), _face(who), says(who, save.stamps, save.flags))
		return
	await _challenge(lead)


## The errand of the bar: the barman hands over a glass, and taking it to whom it is for counts
## as one of the ways to the stamp. True when `who` had a part in it just now.
func _errand(who: Dictionary) -> bool:
	if save.flags.get(COLA_DONE, false) or not save.started():
		return false
	var carried: bool = save.flags.get(COLA_CARRIED, false)
	if who.id == BARMAN and not carried:
		await _say(who.get("name", who.id), _face(who), "tabernero_cola")
		save.flags[COLA_CARRIED] = true
		_keep()
		LillomonSound.play("heal")
		await _tell(texts.t("got_cola"))
		return true
	if who.id == COLA_FOR and carried:
		save.flags.erase(COLA_CARRIED)
		save.flags[COLA_DONE] = true
		_keep()
		await _say(who.get("name", who.id), _face(who), "primo_fabio_cola_late" if save.stamps.has(STAMPS[-1]) else "primo_fabio_cola")
		_mark_fights()
		return true
	return false


## The dartboard of the bar: three darts against one of the two who play there, as often as wanted.
func _play_darts() -> void:
	world.locked = true
	pad.release()
	dialog.ask("", "", [texts.t(DARTS)], [texts.t("darts_ruben"), texts.t("darts_fabio"), texts.t("not_now")], 2)
	var picked: int = await dialog.answered
	if picked >= DARTS_RIVALS.size():
		world.locked = false
		return
	var rival: String = DARTS_RIVALS[picked]
	pad.visible = false
	team_button.visible = false
	goal.visible = false
	darts.start(texts.t("name_" + rival))
	var mine: Array = await darts.finished
	var theirs: Array = []
	for i in LillomonDarts.THROWS:
		theirs.append(LillomonDarts.rival_points(rival, rng.randf()))
	darts.show_rival(theirs)
	await darts.closed
	darts.visible = false
	pad.visible = true
	team_button.visible = save.started()
	world.locked = false
	_show_goal()
	await _darts_played(rival, LillomonDarts.total(mine), LillomonDarts.total(theirs))


## A game of darts against `rival` ended `mine` to `theirs`: what is said, and, the first time it
## is won, the prize and the flag that stands for beating a helper.
func _darts_played(rival: String, mine: int, theirs: int) -> void:
	if mine == theirs:
		for line: String in texts.lines("darts_tie"):
			await _tell(line)
		return
	for line: String in texts.lines("darts_%s_%s" % ["won" if mine > theirs else "lost", rival]):
		await _tell(line)
	if mine > theirs and not save.flags.get(DARTS_WON, false):
		save.flags[DARTS_WON] = true
		save.give(DARTS_PRIZE)
		_keep()
		_mark_fights()
		LillomonSound.play("levelup")
		await _tell(texts.t("darts_prize"))


## Somebody too small to give orders offers a fight that is none: their creature `plays` is
## shown, a few lines go by, and nothing of the game changes.
func _play_at_fighting(who: Dictionary) -> void:
	var speaker: String = who.get("name", who.id)
	world.locked = true
	pad.release()
	team_button.visible = false
	var lines: Array = texts.saying(who.id, _spoken.get(who.id, 0)).duplicate()
	_spoken[who.id] = int(_spoken.get(who.id, 0)) + 1
	dialog.ask(texts.t("name_" + speaker), who.plays, lines + [texts.t(who.id + "_ask")], [texts.t("yes"), texts.t("not_now")], 1)
	var picked: int = await dialog.answered
	team_button.visible = save.started()
	world.locked = false
	await _say(speaker, who.plays, who.id + ("_plays" if picked == 0 else "_no"))


## A creature that shows itself once: whoever comes near sees its shape, is told, and it is gone.
func _glimpse(at: Vector2i) -> bool:
	for sight: Dictionary in LillomonMaps.MAPS[world.map].get("sightings", []):
		var there := Vector2i(sight.at[0], sight.at[1])
		if save.flags.get("saw_" + str(sight.id), false) or maxi(absi(at.x - there.x), absi(at.y - there.y)) > LillomonMaps.SIGHT_NEAR:
			continue
		save.flags["saw_" + str(sight.id)] = true
		_keep()
		world.locked = true
		pad.release()
		var shape := world.show_shape(sight.picture, there)
		for line: String in texts.lines(sight.text):
			await _tell(line)
		world.locked = true
		await world.fade_shape(shape)
		world.locked = false
		return true
	return false


## How many times running the rod has been cast into a legendary's well since the map was entered,
## and whether the fight about to start is under a night that the rite brought.
var _casts := 0
var _night_brought := false
## The wait between one ember of a legendary's scene and the next.
const EMBER_SECONDS := 0.35


## The player reads the sign `sign`. False when no legendary is met there. Before the ending it
## is only a sign, and once its legendary has joined it says so. Between the two, what brings
## the legendary is asked (the night, casts of the rod, a technique that brings the night), a
## bag without treats stops there, and then comes its scene and the fight: it joins as any wild
## creature does, and until it does the place can be asked again.
func _legend_word(sign: String) -> bool:
	var legend := LillomonMaps.legend(world.map, sign)
	if legend.is_empty():
		return false
	var species: String = legend.species
	var rite: String = legend.rite
	if save.flags.get(LillomonSave.WAYFARER + species, false):
		await _tell(texts.t(rite + "_joined"))
		return true
	if not save.flags.get(LillomonMaps.LEGEND_AFTER, false):
		for line: String in texts.lines(rite + ("_late" if legend.has("late") and save.stamps.has(str(legend.late)) else "_before")):
			await _tell(line)
		return true
	if save.worn_out():
		await _tell(texts.t("tired"))
		return true
	if not LillomonItems.ORDER.any(func(item: String) -> bool: return LillomonItems.is_treat(item) and int(save.bag.get(item, 0)) > 0):
		await _tell(texts.t("andariego_no_treats"))
		return true
	if not await _legend_comes(legend):
		return true
	_staged = true
	pad.release()
	pad.visible = false
	team_button.visible = false
	_show_goal()
	var shown := await _legend_scene(legend)
	var fed := save.fed(species)
	var foe := _wild(species, LillomonMaps.LEGEND_LEVEL)
	_night_brought = legend.get("night", false)
	battle_view.starry = legend.get("starry", false)
	battle_view.deep_night = _night_brought
	var joins := func(_beaten: bool) -> void:
		if save.caught.has(species):
			save.flags[LillomonSave.WAYFARER + species] = true
	var won: bool = await _fight(foe, true, texts.t(rite + "_meets"), false, "", false, true, joins)
	_night_brought = false
	battle_view.starry = false
	battle_view.deep_night = false
	for thing: Node in shown:
		thing.queue_free()
	world.watch(Vector2i(-1, -1))
	_staged = false
	_show_goal()
	if not won:
		await _wake()
	elif save.caught.has(species):
		_show_goal()
		LillomonSound.play("heal")
		await _tell(texts.t("andariego_stamp") % [foe.name(), texts.t("paso_" + species)])
		if save.wayfarers().size() == LillomonMaps.legends().size():
			await _tell(texts.t("andariego_all"))
	else:
		await _tell(texts.t(rite + ("_fed" if save.fed(species) > fed else "_gone")))
	return true


## What brings `legend` is done or asked for. True when it comes.
func _legend_comes(legend: Dictionary) -> bool:
	var rite: String = legend.rite
	if legend.has("casts"):
		if not save.flags.get("has_cana", false):
			await _tell(texts.t(rite + "_no_rod"))
			return false
		_casts += 1
		if _casts < int(legend.casts):
			await _tell(texts.t("%s_cast_%d" % [rite, _casts]))
			return false
		_casts = 0
		return true
	if LillomonMaps.night_at(world.map, world.hour):
		return true
	for line: String in texts.lines(rite + "_day"):
		await _tell(line)
	if not legend.has("elements"):
		return false
	var options := LillomonField.openers(save.party, legend)
	if options.is_empty():
		await _tell(texts.t(rite + ("_strength" if LillomonField.lacks_strength(save.party, legend) else "_hint")))
		return false
	var rows: Array = []
	var species: Array = []
	for option: Dictionary in options:
		rows.append(LillomonTechniques.label(option.technique, option.who.rank(), texts.language))
		species.append(option.who.species)
	rows.append(texts.t("field_leave"))
	world.locked = true
	pad.release()
	dialog.ask("", "", [texts.t(rite + "_face")], rows, rows.size() - 1, true, species)
	var picked: int = await dialog.answered
	world.locked = false
	if picked >= options.size():
		return false
	var by: Dictionary = options[picked]
	if by.who.aliento < int(by.cost):
		await _tell(texts.t("field_winded") % by.who.name() + " " + texts.t("field_breath"))
		return false
	by.who.aliento -= int(by.cost)
	await _tell(texts.t(rite + "_dark") % [by.who.name(), LillomonTechniques.label(by.technique, by.who.rank(), texts.language)])
	return true


## The moment `legend` shows itself: the music stops, the map darkens and its lines are said one
## by one. Where it has embers they come on one after another while the second line is read, and
## then it stands on its tile; where it has none it stands there from the second line on, after
## the ground shakes if it `shakes` it, with its `body` laid along the ground. Returns what the
## scene left on the map, for whoever asked to take away.
func _legend_scene(legend: Dictionary) -> Array:
	var lines: Array = texts.lines(str(legend.rite) + "_rite")
	var at := Vector2i(legend.shown[0], legend.shown[1])
	var left: Array = []
	LillomonSound.hush()
	if battle_view._wide():
		world.watch(at)
	await _tell(lines[0])
	if not LillomonMaps.dark(world.map):
		left.append(world.dim())
	if legend.has("embers"):
		_light_embers(legend.embers, left)
		await _tell(lines[1])
	else:
		if legend.get("shakes", false) and not battle_view._hurried():
			LillomonSound.play("metal")
			world.locked = true
			await world.quake(1.5)
			world.locked = false
	if legend.has("body"):
		left.append(world.lay(legend.body.picture, Vector2i(legend.body.at[0], legend.body.at[1]), int(legend.get("grown", 1))))
	left.append(world.show_creature(legend.species, at, int(legend.get("grown", 1)), legend.get("turned", false), legend.get("rises", "")))
	for line: String in lines.slice(1 if not legend.has("embers") else 2):
		await _tell(line)
	return left


## Lights an ember on each tile of `tiles`, one after another, and notes them in `lit`.
func _light_embers(tiles: Array, lit: Array) -> void:
	for tile: Array in tiles:
		if not _staged:
			return
		lit.append(world.light_ember(Vector2(tile[0], tile[1])))
		if not battle_view._hurried():
			LillomonSound.play("blip", 0.7 + 0.08 * lit.size())
			await get_tree().create_timer(EMBER_SECONDS).timeout


## The player faces water: with the rod, a cast, which brings a fight where something bites.
func _fish() -> void:
	if not save.flags.get("has_cana", false):
		await _tell(texts.t("fish_no_rod"))
		return
	if save.worn_out():
		await _tell(texts.t("tired"))
		return
	if not LillomonMaps.fished(world.map):
		await _tell(texts.t("fish_cast") + " " + texts.t("fish_nothing"))
		return
	var met := LillomonMaps.cast(world.map, rng.randf(), rng.randf(), rng.randf(), save.best_level())
	if met.is_empty():
		await _tell(texts.t("fish_cast") + " " + texts.t("fish_none"))
		return
	await _tell(texts.t("fish_cast") + " " + texts.t("fish_bite"))
	var foe := _wild(met.species, met.level)
	var won: bool = await _fight(foe, true, texts.t("wild") % foe.name(), false, "", false, met.rare)
	if not won:
		await _wake()


## Sets the Team button over the action button, clear of the phone's cutouts as the pad is.
func _place_team_button() -> void:
	var in_from_right := pad.room("right")
	var up_from_bottom := pad.room("bottom")
	team_button.offset_left = -178 - in_from_right
	team_button.offset_right = -22 - in_from_right
	team_button.offset_top = -320 - up_from_bottom
	team_button.offset_bottom = -236 - up_from_bottom
	pad.queue_redraw()


## The temperament whose hour a fight begun here and now is in: the night's wherever the sky is night.
func _hour_of_the_fight() -> String:
	var hour: int = clock.call()
	if world.map != "" and LillomonMaps.night_at(world.map, hour):
		return LillomonElements.of_hour(LillomonElements.HOURS.trasnochador)
	return LillomonElements.of_hour(hour)


## The day by the phone's own date, so "tomorrow" begins at its midnight.
func _day() -> int:
	return today if today >= 0 else LilloDaily.today()


## The id of the beaten trainer who asks for another fight today, "" once it is won or with nobody to.
func _rematch_today() -> String:
	return save.rematch_with(_day()) if save.rematch_due(_day()) else ""


## The day has turned with the game open: another trainer may be waiting.
func _look_at_the_day() -> void:
	if in_world and _day() != _shown_day:
		_mark_fights()
		_show_goal()


## The station's board counts the days since its last incident; reading it brings one.
func _incidents() -> void:
	var day := _day()
	var quiet := clampi(day - int(save.flags.get("incident_day", day - QUIET_DAYS)), 0, QUIET_DAYS)
	await _tell(texts.t("sign_incidents") % quiet)
	if quiet == 0:
		return
	LillomonSound.play("blip")
	await _say("megafonia", "lejanias", "megafonia")
	save.flags["incident_day"] = day
	_keep()
	await _tell(texts.t("sign_incidents_reset"))


## A fight against somebody who waits for it: once won, they only talk. A leader gives a stamp.
func _challenge(who: Dictionary) -> void:
	var id: String = who.id
	var speaker: String = who.get("name", id)
	var face := _face(who)
	if save.flags.get("beat_" + id, false):
		if _owes(who):
			await _say(speaker, face, id + "_brings")
			await _bring(who)
			return
		if id == _rematch_today():
			await _daily_rematch(who)
			return
		var later: Dictionary = who.get("with", {})
		await _say(speaker, face, later.says if later.has("flag") and save.flags.get(later.flag, false) else id + "_after")
		return
	if not ready_for(who, save.flags):
		await _say(speaker, face, id + "_wait")
		return
	if save.worn_out():
		await _tell(texts.t("tired"))
		return
	var graded: bool = who.get("grade", false)
	var partner: Dictionary = LillomonMaps.npc(world.map, who.partner) if who.has("partner") else {}
	if not partner.is_empty():
		await _say(partner.id, _face(partner), partner.id + "_first")
	var staged_run: bool = who.has("stage")
	var greets := id + "_again" if who.get("final", false) and save.beat_champion() else id
	if who.get("agreed", false):
		await _say(speaker, face, greets)
	elif not await _ask_to_fight(speaker, face, greets, [texts.t("grade_warning")] if graded else []):
		await _say(speaker, face, id + "_no" if not texts.lines(id + "_no").is_empty() else "fight_no")
		return
	var leader: bool = who.has("stamp")
	var staged: bool = leader or graded or who.get("boss", false) or staged_run
	_hall = hall_of(who, world.map)
	var foes: Array = []
	for member: Array in challenge_team(who, _starter(), save.stamps.size(), save.difficulty):
		foes.append(with_plan(_wild(member[0], member[1]), member[2]))
	var prize := 0 if save.flags.get(STAGE_PAID + id, false) else prize_of(foes)
	var stamped: bool = leader and not save.stamps.has(who.stamp)
	var settle := func(beaten: bool) -> void:
		if not beaten:
			if staged_run:
				for fighter: String in LillomonMaps.stage_fighters():
					save.flags.erase("beat_" + fighter)
				save.rest_map = STAGE_REST[0]
				save.rest_at = STAGE_REST[1]
			return
		save.flags["beat_" + id] = true
		save.money += prize
		if staged_run:
			save.flags[STAGE_PAID + id] = true
		if id == BIG_MATCH.id and not save.flags.get("has_trofeo", false):
			save.flags["has_trofeo"] = true
			save.flags["has_raqueta"] = true
			save.flags[JAVI_DAY] = _day()
			save.money += BIG_MATCH_PRIZE
		if who.get("heals", false):
			save.heal()
		if who.get("final", false) and not save.won_league():
			save.flags[LillomonSave.LEAGUE_WON] = true
			save.flags[LillomonSave.ENDING_OWED] = true
			save.flags[STAGE_SECONDS] = int(save.played)
		if who.has("gives"):
			save.give({who.gives: 1})
		if stamped:
			save.stamps.append(who.stamp)
			if who.has("key"):
				save.flags["has_" + str(who.key)] = true
			if who.has("keepsake"):
				save.flags["has_" + str(who.keepsake)] = true
	_stays = graded
	var turns: Array = who.get("turns", [])
	for i in mini(turns.size(), foes.size()):
		battle_view.callers[foes[i]] = turns[i]
	var won: bool = await _fight(foes, false, texts.t("name_" + speaker) + ": %s", staged, who.get("figure", who.actor), false, false, settle)
	battle_view.callers.clear()
	_stays = false
	if not save.flags.get(FOUGHT + id, false):
		save.flags[FOUGHT + id] = true
		save.store()
	if not won and graded:
		await _say(speaker, face, id + "_won")
		await _tell(texts.t("grade_lost"))
		return
	if not won:
		_wake_says = "stage_lost" if staged_run else ""
		await _wake()
		_mark_fights()
		return
	_mark_fights()
	await _say(speaker, face, id + "_lost")
	if who.get("heals", false):
		LillomonSound.play("heal")
		await _tell(texts.t("stage_healed" if id == STAGE_DECREE else "stage_rested"))
	if who.get("final", false):
		await _end_the_way()
	if not partner.is_empty():
		await _say(partner.id, _face(partner), partner.id + "_lost")
	if prize > 0:
		await _tell(texts.t("won_money") % prize)
	if who.has("gives"):
		await _tell(texts.t("won_item") % texts.t("item_" + who.gives))
	if _owes(who):
		await _bring(who)
	if stamped:
		LillomonSound.play("levelup")
		await _tell(texts.t("got_stamp") % [texts.t("stamp_" + who.stamp), save.stamps.size(), STAMPS.size()])
		if who.has("key"):
			world.riding = save.flags.get("has_bici", false)
			world.afloat = save.flags.get("has_barca", false)
			await _tell(texts.t("got_" + str(who.key)))
		if who.has("keepsake"):
			await _tell(texts.t("got_" + str(who.keepsake)))
	_show_goal()


## The end of the Way, under the clock: the scenes in order, the Lillostela, the scarf for whoever
## has none, and the closing screen.
func _end_the_way() -> void:
	var hurried := battle_view._hurried()
	_staged = true
	pad.release()
	pad.visible = false
	team_button.visible = false
	_show_goal()
	for scene: String in ENDING.slice(0, ENDING_STOPS):
		await _say("", "", scene)
	world.locked = true
	LillomonSound.play("bump")
	if not hurried:
		await world.quake()
	LillomonSound.hush()
	await _say("", "", ENDING[ENDING_STOPS])
	await _say("", "", "ending_window")
	await _gather_in_the_square()
	for scene: String in ENDING.slice(ENDING_STOPS + 1):
		await _say("", "", scene)
	LillomonSound.music(TUNES.get(STAGE_REST[0], "campo"))
	LillomonSound.play("levelup")
	await _tell(texts.t("got_lillostela"))
	world.locked = true
	pad.visible = false
	team_button.visible = false
	goal.visible = false
	screens.show_lillostela(save)
	await screens.lillostela_closed
	screens.close()
	if save.beat_champion():
		await _say(CHAMPION, _face(LillomonMaps.npc("luisin", CHAMPION)), "ending_9_scarf")
	else:
		await _say(CHAMPION, _face(LillomonMaps.npc("luisin", CHAMPION)), "ending_9")
		world.wear_scarf()
		await _tell(texts.t("got_scarf"))
	for i in ENDING_CROWD.size():
		world.remove_person(ENDING_PERSON + str(i))
	world.remove_person(ENDING_PERSON + CHAMPION)
	for shape: Variant in _crossing:
		if is_instance_valid(shape):
			world.fade_shape(shape)
	_crossing.clear()
	_staged = false
	save.flags.erase(LillomonSave.ENDING_OWED)
	_keep()
	await _demo_end()


## What somebody has to say before their usual lines, about a side story that is going on. True
## when they said it.
func _side_word(who: Dictionary) -> bool:
	return await _refund_word(who) or await _spy_word(who) or await _big_match_word(who) or await _grow_word(who)


## A question with a yes and a no, asked by `who` after `lines`. Going back is a no.
func _asks(who: String, portrait: String, lines: Array) -> bool:
	world.locked = true
	pad.release()
	team_button.visible = false
	dialog.ask(texts.t("name_" + who) if who != "" else "", portrait, lines, [texts.t("yes"), texts.t("not_now")], 1)
	var picked: int = await dialog.answered
	team_button.visible = save.started()
	world.locked = false
	return picked == 0


## The first creature of the party that grows by `way`, null with none.
func _grows_by(way: String) -> LillomonMonster:
	for m: LillomonMonster in save.party:
		if LillomonBestiary.way(m.species) == way:
			return m
	return null


## `m` grows into its next form out in the world: the old and the new picture flicker in the
## middle of the screen, and it is said and saved.
func _grow_scene(m: LillomonMonster) -> void:
	var old: Texture2D = load("res://assets/creatures/%s.png" % m.species)
	if not m.grow():
		return
	save.note_owned()
	_keep()
	var new: Texture2D = load("res://assets/creatures/%s.png" % m.species)
	var shade := ColorRect.new()
	shade.name = "Growing"
	shade.color = Color(0, 0, 0, 0.55)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	dialog.add_sibling(shade)
	dialog.get_parent().move_child(shade, dialog.get_index())
	shade.size = get_viewport().get_visible_rect().size
	var picture := TextureRect.new()
	picture.texture = old
	picture.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	picture.size = Vector2(GROWN_SIDE, GROWN_SIDE)
	picture.position = (shade.size - picture.size) / 2.0
	shade.add_child(picture)
	world.locked = true
	LillomonSound.play("evolve")
	if not battle_view._hurried():
		var wait := 0.22
		for i in 9:
			picture.texture = new if i % 2 == 0 else old
			picture.modulate = Color(3, 3, 3) if i % 2 == 0 else Color.WHITE
			await get_tree().create_timer(wait).timeout
			wait *= 0.8
	picture.texture = new
	picture.modulate = Color.WHITE
	await _tell(texts.t("evolved") % m.name())
	shade.queue_free()


## What somebody who helps a creature grow says and does: the lonely man of the swap, the
## counter that loses a case, the binder at the library. True when `who` is one of them.
func _grow_word(who: Dictionary) -> bool:
	var way: String = who.get("grows", "")
	if way == "":
		return false
	var name: String = who.get("name", who.id)
	var face := _face(who)
	if way == "lost":
		await _counter(who)
		return true
	var mine := _grows_by(way)
	if mine == null:
		await _say(name, face, who.says)
		return true
	if not await _asks(name, face, texts.lines(way + "_ask")):
		return true
	await _say(name, face, way + "_done")
	await _grow_scene(mine)
	return true


## The station counter: a case checked in is lost, and is back grown on any later day, at any
## counter. One that would leave the player with nobody able to fight is not taken.
func _counter(who: Dictionary) -> void:
	var name: String = who.get("name", who.id)
	var face := _face(who)
	var lost: Variant = save.flags.get(LillomonSave.LOST_CASE)
	if lost is Dictionary:
		if int(lost.get("day", 0)) == _day():
			await _say(name, face, "lost_wait")
			return
		await _say(name, face, "lost_back")
		var back := LillomonMonster.from_dict(lost.get("creature", {}))
		save.flags.erase(LillomonSave.LOST_CASE)
		var with_me := save.keep(back)
		_keep()
		await _grow_scene(back)
		if not with_me:
			await _tell(texts.t("lost_boxed") % back.name())
		return
	var mine := _grows_by("lost")
	if mine == null:
		await _say(name, face, who.get("says", who.id))
		await _say(name, face, "lost_hint")
		return
	if not save.party.any(func(m: LillomonMonster) -> bool: return m != mine and not m.fainted()):
		await _say(name, face, "lost_alone")
		return
	if not await _asks(name, face, texts.lines("lost_ask")):
		return
	save.party.erase(mine)
	save.flags[LillomonSave.LOST_CASE] = {"creature": mine.to_dict(), "day": _day()}
	_keep()
	await _say(name, face, "lost_done")


## The wall left for painting: by night a scribble of the party covers it and grows.
func _wall() -> void:
	var mine := _grows_by("wall")
	await _tell(texts.t(WALL))
	if mine == null:
		return
	if not LillomonMaps.night_at(world.map, clock.call()):
		await _tell(texts.t("wall_day") % mine.name())
		return
	if not await _asks("", "", [texts.t("wall_ask") % mine.name()]):
		return
	await _tell(texts.t("wall_done") % mine.name())
	await _grow_scene(mine)


## What the scout's rival says of the line-ups that go between the two, and of the last matchday.
## True when he spoke of them.
func _spy_word(who: Dictionary) -> bool:
	if who.get("id", "") != RIVAL_SCOUT:
		return false
	var face := _face(who)
	var stage := int(save.flags.get(SPY, 0))
	if stage == 1 or stage == 3:
		save.flags[SPY] = stage + 1
		if stage == 3:
			save.money += SPY_PAY
		_keep()
		await _say(who.id, face, "fabio_espia" if stage == 1 else "fabio_recibe")
		await _tell(texts.t("spy_got_fabio") if stage == 1 else texts.t("spy_paid") % SPY_PAY)
		return true
	var helped: String = str(save.flags.get(MATCHDAY + "1", ""))
	if helped != "" and not save.flags.get("matchday_said", false):
		save.flags["matchday_said"] = true
		_keep()
		await _say(who.id, face, "fabio_gana" if helped == RIVAL_SCOUT else "fabio_robado")
		return true
	return false


## True when one of the team is of `element` (any, for "") and at `level` or over.
static func can_show(party: Array, element: String, level: int) -> bool:
	return party.any(func(m: LillomonMonster) -> bool: return m.level >= level and (element == "" or m.elements().has(element)))


## The matchday the scout can play now: 1 for the last one, once the line-ups have gone both ways
## and the stamp of the bar is held; 2 for the next season's, after so many more creatures shown;
## 0 for none.
static func matchday_due(flags: Dictionary, stamps: Array) -> int:
	if not flags.has(MATCHDAY + "1"):
		return 1 if int(flags.get(SPY, 0)) >= 4 and stamps.has(MATCHDAY_STAMP) else 0
	if not flags.has(MATCHDAY + "2") and int(flags.get(SIGNINGS, 0)) - int(flags.get("signings_then", 0)) >= SEASON_SIGNINGS:
		return 2
	return 0


## The scout: plays the matchday that is due, sends for his rival's line-up, and once a day asks
## to be shown a creature and pays for it.
func _scout(who: Dictionary) -> void:
	var face := _face(who)
	var due := matchday_due(save.flags, save.stamps)
	if due == 1:
		world.locked = true
		pad.release()
		team_button.visible = false
		var lines: Array = texts.lines("manu_jornada").duplicate()
		lines[-1] = str(lines[-1]) % SEASON_SIGNINGS
		dialog.ask(texts.t("name_" + who.id), face, lines, [texts.t("help_manu"), texts.t("help_fabio"), texts.t("not_now")], 2, true)
		var picked: int = await dialog.answered
		team_button.visible = save.started()
		world.locked = false
		if picked > 1:
			await _say(who.id, face, "manu_jornada_no")
			return
		var helped: String = MATCHDAY_GIFTS.keys()[picked]
		save.flags[MATCHDAY + "1"] = helped
		save.flags["signings_then"] = int(save.flags.get(SIGNINGS, 0))
		save.flags["has_" + str(MATCHDAY_GIFTS[helped])] = true
		_keep()
		await _say(who.id, face, "manu_gana" if helped == who.id else "manu_robado")
		LillomonSound.play("levelup")
		await _tell(texts.t("got_" + str(MATCHDAY_GIFTS[helped])))
		return
	if due == 2:
		var other: String = MATCHDAY_GIFTS.keys().filter(func(id: String) -> bool: return id != str(save.flags[MATCHDAY + "1"]))[0]
		save.flags[MATCHDAY + "2"] = other
		save.flags["has_" + str(MATCHDAY_GIFTS[other])] = true
		_keep()
		await _say(who.id, face, "manu_temporada")
		LillomonSound.play("levelup")
		await _tell(texts.t("got_" + str(MATCHDAY_GIFTS[other])))
		return
	var stage := int(save.flags.get(SPY, 0))
	if save.stamps.size() >= SPY_STAMPS and (stage == 0 or stage == 2):
		save.flags[SPY] = stage + 1
		if stage == 2:
			save.money += SPY_PAY
		_keep()
		await _say(who.id, face, "manu_espia" if stage == 0 else "manu_recibe")
		if stage == 2:
			await _tell(texts.t("spy_paid") % SPY_PAY)
		return
	if not save.flags.get("met_scout", false):
		save.flags["met_scout"] = true
		_keep()
		await _say(who.id, face, who.id)
	if int(save.flags.get(SCOUT_DAY, -1)) >= _day():
		await _say(who.id, face, "manu_manana")
		return
	var asked := LillomonMaps.scout_request(_day(), save.stamps.size(), LillomonMaps.scouted(LillomonAtlas.known(save).keys()))
	var wanted: String = texts.t("manu_pide") % [texts.t("element_" + asked.element), asked.level] if asked.element != "" else texts.t("manu_pide_any")
	world.locked = true
	pad.release()
	dialog.say(texts.t("name_" + who.id), face, [wanted])
	await dialog.done
	world.locked = false
	if not can_show(save.party, asked.element, asked.level):
		await _say(who.id, face, "manu_nada")
		return
	var pay: int = SCOUT_PAY[0] + SCOUT_PAY[1] * save.stamps.size()
	save.flags[SCOUT_DAY] = _day()
	save.flags[SIGNINGS] = int(save.flags.get(SIGNINGS, 0)) + 1
	save.money += pay
	_keep()
	await _say(who.id, face, "manu_ficha")
	await _tell(texts.t("scout_paid") % pay)
	if stage == 1 or stage == 3:
		await _say(who.id, face, "manu_espera_%d" % stage)


## What a stake in the deals of the park is, for a game with so many `stamps`.
static func deal_stake(stamps: int) -> int:
	return DEAL_STAKE[0] + DEAL_STAKE[1] * stamps


## Somebody of the deals of the park is spoken to: the one who deals, the three held at Meco, or
## the guard who lets them go.
func _deal_word(who: Dictionary) -> void:
	match str(who.deal):
		"dealer":
			if save.flags.get(LillomonSave.DEAL_FREED, false):
				await _stall(who)
			else:
				await _deal(who)
		"held":
			if save.flags.get(APOLOGY_ASKED, false) and not save.flags.get(APOLOGY_GIVEN, false):
				save.flags[APOLOGY_GIVEN] = true
				_keep()
				await _say(who.name, _face(who), "retenido_disculpa")
				LillomonSound.play("heal")
				await _tell(texts.t("got_disculpa"))
			else:
				await _say(who.name, _face(who), "retenido_listo" if refunds_left(save.flags).is_empty() else who.id)
		"guard":
			if not save.dealers_held():
				await _say(who.name, _face(who), "guardia_cuartelillo")
			elif not refunds_left(save.flags).is_empty():
				await _say(who.name, _face(who), "guardia_retenidos")
			else:
				await _free_dealers(who)


## The one who deals: tells how the last deal went, and once a day offers three to put a stake in.
func _deal(who: Dictionary) -> void:
	var face := _face(who)
	var day := _day()
	if save.deal_due(day):
		var kind := str(save.flags[LillomonSave.DEAL_KIND])
		var paid := save.settle_deal()
		_keep()
		await _say(who.id, face, "deal_result_" + kind)
		await _tell(texts.t("deal_back") % paid if paid > 0 else texts.t("deal_nothing"))
	if day <= int(save.flags.get(LillomonSave.DEAL_DAY, -1)):
		await _say(who.id, face, "deal_tomorrow")
		return
	var stake := deal_stake(save.stamps.size())
	if save.money - stake < VET_FEE:
		await _say(who.id, face, "deal_short")
		return
	world.locked = true
	pad.release()
	var lines: Array = texts.saying(who.id, _spoken.get(who.id, 0)).duplicate()
	_spoken[who.id] = int(_spoken.get(who.id, 0)) + 1
	lines.append(texts.t("deal_ask") % stake)
	team_button.visible = false
	var answers: Array = LillomonSave.DEALS.keys().map(func(kind: String) -> String: return texts.t("deal_" + kind))
	dialog.ask(texts.t("name_" + who.id), face, lines, answers + [texts.t("not_now")], answers.size(), true)
	var picked: int = await dialog.answered
	team_button.visible = save.started()
	world.locked = false
	if picked >= answers.size():
		await _say(who.id, face, "deal_no")
		return
	var chosen: String = LillomonSave.DEALS.keys()[picked]
	save.deal(chosen, stake, day)
	_keep()
	await _say(who.id, face, "deal_taken_" + chosen)
	await _tell(texts.t("deal_paid") % stake)


## The folding table of the deals: its sign, or, with the three taken away, the note left on it,
## which tells it, pays the deal that was waiting and says where they are.
func _deal_table() -> void:
	if not save.dealers_held():
		await _tell(texts.t("sign_limonada" if save.flags.get(LillomonSave.DEAL_FREED, false) else DEAL_TABLE) % texts.t("name_negociante"))
		return
	for line: String in texts.lines("deal_note"):
		await _tell(line)
	if str(save.flags.get(LillomonSave.DEAL_KIND, "")) != "":
		var paid := save.settle_deal()
		_keep()
		await _tell(texts.t("deal_note_back") % paid if paid > 0 else texts.t("deal_note_nothing"))
	await _tell(texts.t("deal_note_meco"))


## Who of DEAL_REFUNDS still waits for their ticket's money or their apology, in a game with `flags`.
static func refunds_left(flags: Dictionary) -> Array:
	return DEAL_REFUNDS.keys().filter(func(id: String) -> bool: return not flags.get(REFUND + id, false))


## A neighbour who bought a ticket, while the three are held: wants the money back, or an apology
## in writing. True when they spoke of it.
func _refund_word(who: Dictionary) -> bool:
	var id: String = who.get("id", "")
	if not save.dealers_held() or not DEAL_REFUNDS.has(id) or save.flags.get(REFUND + id, false):
		return false
	var speaker: String = who.get("name", id)
	var face := _face(who)
	var price: int = DEAL_REFUNDS[id]
	if price == 0:
		if not save.flags.get(APOLOGY_GIVEN, false):
			save.flags[APOLOGY_ASKED] = true
			_keep()
			await _say(speaker, face, id + "_entrada")
			return true
	elif save.money < price:
		await _say(speaker, face, id + "_entrada")
		await _tell(texts.t("refund_short") % price)
		return true
	else:
		world.locked = true
		pad.release()
		dialog.ask(texts.t("name_" + speaker), face, texts.lines(id + "_entrada") + [texts.t("refund_ask") % price], [texts.t("yes"), texts.t("not_now")], 1)
		var picked: int = await dialog.answered
		world.locked = false
		if picked != 0:
			return true
		save.pay(price)
	save.flags[REFUND + id] = true
	_keep()
	LillomonSound.play("heal")
	await _say(speaker, face, id + "_devuelto")
	await _tell(texts.t("refund_left") % refunds_left(save.flags).size() if not refunds_left(save.flags).is_empty() else texts.t("refund_done"))
	return true


## The guard lets the three go: they leave Meco, and the one who deals hands over the jar.
func _free_dealers(guard: Dictionary) -> void:
	await _say(guard.name, _face(guard), "guardia_suelta")
	var dealer := LillomonMaps.npc(world.map, "negociante_meco")
	await _say(dealer.name, _face(dealer), "retenido_libre")
	var friend := _wild(DEAL_BRINGS, maxi(BROUGHT_LEVEL, save.best_level() - DEAL_BRINGS_UNDER))
	var joined := save.keep(friend)
	var owed := save.settle_deal() if str(save.flags.get(LillomonSave.DEAL_KIND, "")) != "" else 0
	save.flags[LillomonSave.DEAL_FREED] = true
	save.note_owned()
	_keep()
	if owed > 0:
		await _tell(texts.t("deal_back") % owed)
	LillomonSound.play("caught")
	await _tell(texts.t("brought") % friend.name())
	await _tell(texts.t("joined" if joined else "boxed") % friend.name())
	_people()
	_show_goal()


## The lemonade stall the deals end in: a glass a day, on the house, for whoever of the team is
## worst off.
func _stall(who: Dictionary) -> void:
	var face := _face(who)
	var worst: LillomonMonster = null
	for m: LillomonMonster in save.party:
		if (m.hp < m.max_hp() or m.aliento < m.max_aliento() or m.state != "") and (worst == null or float(m.hp) / m.max_hp() < float(worst.hp) / worst.max_hp()):
			worst = m
	if int(save.flags.get(STALL_DAY, -1)) >= _day():
		await _say(who.id, face, "puesto_manana")
		return
	if worst == null:
		await _say(who.id, face, "puesto_sanos")
		return
	worst.hp = worst.max_hp()
	worst.aliento = worst.max_aliento()
	worst.state = ""
	worst.state_turns = 0
	save.flags[STALL_DAY] = _day()
	_keep()
	await _say(who.id, face, "puesto")
	LillomonSound.play("heal")
	await _tell(texts.t("puesto_bebe") % worst.name())


## The zone of the Big Match that person `id` may play for, "" for none.
static func big_match_zone(id: String) -> String:
	for zone: String in BIG_MATCH_ZONES:
		if BIG_MATCH_ZONES[zone].has(id):
			return zone
	return ""


## What somebody has to say about the Big Match while it is being got up: yes, when their zone
## has nobody yet and, being a trainer, they have been fought; that they will cheer, once, when it
## has. True when they said it.
func _big_match_word(who: Dictionary) -> bool:
	var id: String = who.get("id", "")
	if save.big_match() < 0 or not (save.flags.get("beat_" + id, false) or save.flags.get(FOUGHT + id, false)):
		return false
	var speaker: String = who.get("name", id)
	if id == BALL_BOY and not save.flags.get(CHEERS + id, false):
		save.flags[CHEERS + id] = true
		_keep()
		await _say(speaker, _face(who), id + "_partido")
		return true
	var zone := big_match_zone(id)
	if zone == "":
		return false
	var plays: String = str(save.flags.get(LillomonSave.PARTNER + zone, ""))
	if plays == "":
		save.flags[LillomonSave.PARTNER + zone] = id
		_keep()
		await _say(speaker, _face(who), id + "_partido")
		LillomonSound.play("heal")
		await _tell(texts.t("partido_joined") % save.partners())
		_show_goal()
		return true
	if plays == id or save.flags.get(CHEERS + id, false):
		return false
	save.flags[CHEERS + id] = true
	_keep()
	await _say(speaker, _face(who), "partido_cheer")
	return true


## Javi, who never stops playing: he asks for eight partners, pays at three and at six, plays the
## match at the courts of Meco with eight, and after it a rematch a day.
func _javi(who: Dictionary) -> void:
	var face := _face(who)
	if save.flags.get(LillomonSave.BIG_MATCH_WON, false):
		if int(save.flags.get(JAVI_DAY, -1)) >= _day() or save.worn_out() or not await _ask_to_fight(who.id, face, "javi_rematch"):
			await _say(who.id, face, "javi_after")
			return
		var day := _day()
		var foes: Array = LillomonMaps.rematch_team(BIG_MATCH.team, save.best_level()).map(func(member: Array) -> LillomonMonster:
			return _wild(member[0], member[1]))
		var settle := func(beaten: bool) -> void:
			if beaten:
				save.flags[JAVI_DAY] = day
				save.money += REMATCH_PRIZE
		_stays = true
		_hall = BIG_MATCH.scene
		var won: bool = await _fight(foes, false, texts.t("name_" + who.id) + ": %s", true, BIG_MATCH.figure, false, false, settle)
		_stays = false
		await _say(who.id, face, "rematch_lost" if won else "partidazo_won")
		return
	if not save.flags.get(LillomonSave.BIG_MATCH, false):
		save.flags[LillomonSave.BIG_MATCH] = true
		_keep()
		await _say(who.id, face, "javi")
		_show_goal()
		return
	var partners := save.partners()
	for at: int in BIG_MATCH_LOTS:
		if partners >= at and not save.flags.get("partido_paid_%d" % at, false):
			var lot: Array = BIG_MATCH_LOTS[at]
			save.flags["partido_paid_%d" % at] = true
			save.money += int(lot[0])
			save.give(lot[1])
			_keep()
			await _say(who.id, face, "javi_%d" % at)
			LillomonSound.play("heal")
			var things: Array = lot[1].keys().map(func(item: String) -> String: return "%s ×%d" % [texts.t("item_" + item), lot[1][item]])
			await _tell(texts.t("got_partido_lot") % [lot[0], ", ".join(things)])
	if partners < LillomonSave.PARTNERS:
		await _say(who.id, face, "javi_count")
		await _tell(texts.t("partido_goal") % partners)
		return
	if save.worn_out():
		await _tell(texts.t("tired"))
		return
	world.locked = true
	pad.release()
	dialog.ask(texts.t("name_" + who.id), face, texts.lines("javi_ready") + [texts.t("grade_warning"), texts.t("javi_go")], [texts.t("yes"), texts.t("not_now")], 1)
	var picked: int = await dialog.answered
	world.locked = false
	if picked != 0:
		await _say(who.id, face, "javi_go_no")
		return
	await _travel(BIG_MATCH_COURT[0], BIG_MATCH_COURT[1], "right")
	world.add_person(BIG_MATCH.id, BIG_MATCH.actor, BIG_MATCH_COURT[1] + Vector2i.RIGHT, "left")
	await _challenge(BIG_MATCH)
	world.remove_person(BIG_MATCH.id)
	if not save.flags.get(LillomonSave.BIG_MATCH_WON, false):
		return
	LillomonSound.play("levelup")
	await _tell(texts.t("got_trofeo"))
	await _tell(texts.t("got_raqueta"))
	await _tell(texts.t("won_money") % BIG_MATCH_PRIZE)
	if BIG_MATCH_BRINGS != "":
		await _bring({"id": BIG_MATCH.id, "brings": BIG_MATCH_BRINGS})
	_show_goal()


## Takes the player down to the square, where the neighbours of the Way stand in a row beside
## Luisín while the old ones cross it.
func _gather_in_the_square() -> void:
	await _travel(STAGE_REST[0], ENDING_AT, "down")
	for i in ENDING_CROWD.size():
		var one: Dictionary = LillomonMaps.npc(ENDING_CROWD[i][0], ENDING_CROWD[i][1])
		world.add_person(ENDING_PERSON + str(i), one.actor, ENDING_ROW + Vector2i(i * 2, i % 2), "down")
	world.add_person(ENDING_PERSON + CHAMPION, LillomonMaps.npc("luisin", CHAMPION).actor, ENDING_AT + Vector2i(1, 0), "down")
	for i in ENDING_SHAPES:
		_crossing.append(world.cross(LillomonBestiary.OLD_ONES[i], ENDING_AT.y + 3 + i % 2, ENDING_CROSSING, ENDING_GROWN, ENDING_APART * i))


## Today's rematch: a beaten trainer with their own team, grown to a level under the player's best. A
## win is paid and spends the day, in the save that closes the fight; a loss leaves them waiting.
func _daily_rematch(who: Dictionary) -> void:
	var speaker: String = who.get("name", who.id)
	var face := _face(who)
	if save.worn_out():
		await _tell(texts.t("tired"))
		return
	var day := _day()
	if not await _ask_to_fight(speaker, face, who.id + "_rematch" if not texts.lines(who.id + "_rematch").is_empty() else "rematch_ask"):
		await _say(speaker, face, "fight_no")
		return
	var foes: Array = LillomonMaps.rematch_team(team_of(who, _starter()), save.best_level()).map(func(member: Array) -> LillomonMonster:
		return _wild(member[0], member[1]))
	var settle := func(beaten: bool) -> void:
		if beaten:
			save.win_rematch(day)
			save.money += REMATCH_PRIZE
	_stays = who.get("grade", false)
	var won: bool = await _fight(foes, false, texts.t("name_" + speaker) + ": %s", false, who.actor, false, false, settle)
	var stays := _stays
	_stays = false
	await _say(speaker, face, "rematch_lost" if won else "rematch_won")
	if not won and stays:
		await _tell(texts.t("grade_lost"))
		return
	if not won:
		await _wake()
		return
	await _tell(texts.t("won_money") % REMATCH_PRIZE)
	_mark_fights()
	_show_goal()


## The champion gives a tip each time he is spoken to; whoever insists is offered a fight against
## his team. Losing costs nothing: he heals the team where it stands. He can always be fought again.
## The six he keeps after the Last Stage are fought a few at a time, in the game's difficulty, with
## the team healed between; a visit is won by beating them all, and one lost starts them all again.
func _champion(who: Dictionary) -> void:
	var face := _face(who)
	var tips := texts.count(CHAMPION)
	var heard := int(save.flags.get("champion_tips", 0))
	var after := save.won_league()
	if after and not save.flags.get(GUESTS_SHOWN, false):
		save.flags[GUESTS_SHOWN] = true
		_keep()
		await _say(CHAMPION, face, "luisin_home_after")
		_insisted = CHAMPION_INSISTS
	_insisted += 1
	if _insisted < CHAMPION_INSISTS - (1 if heard >= tips else 0):
		_spoken[CHAMPION] = heard
		await _say(CHAMPION, face, CHAMPION)
		save.flags["champion_tips"] = heard + 1
		_keep()
		return
	_insisted = 0
	if save.worn_out():
		save.heal()
	var offer := "luisin_again" if save.beat_champion() else "luisin_offer"
	if after:
		offer = "luisin_antiguos_again" if save.beat_old_ones() else "luisin_antiguos_offer"
	var quoted: Array = [] if after or save.champion_record.is_empty() or not save.beat_champion() \
		else [texts.t("luisin_record") % texts.played(int(save.champion_record.seconds))]
	var lineup := save.lineup()
	if not await _ask_to_fight(CHAMPION, face, offer, quoted):
		await _say(CHAMPION, face, "luisin_antiguos_no" if after else "luisin_no")
		return
	var foes := LillomonMaps.champion_team(who, after)
	var prize := prize_of(foes)
	var first := not (save.beat_old_ones() if after else save.beat_champion())
	var settle := func(beaten: bool) -> void:
		if not beaten:
			save.heal()
			return
		if after:
			save.flags[LillomonSave.OLD_ONES_BEATEN] = true
			world.trophy = true
			if first:
				save.flags[LillomonSave.OLD_ONES_SECONDS] = int(save.played)
		else:
			_note_champion_beaten(lineup)
		if first:
			save.money += prize
	var won := true
	if after:
		for from in range(0, foes.size(), LillomonMaps.OLD_ONES_REST):
			if from > 0:
				save.heal()
				LillomonSound.play("heal")
				await _say(CHAMPION, face, "luisin_antiguos_rest")
			var last: bool = from + LillomonMaps.OLD_ONES_REST >= foes.size()
			var closes := func(beaten: bool) -> void:
				if last or not beaten:
					settle.call(beaten)
			won = await _fight(foes.slice(from, from + LillomonMaps.OLD_ONES_REST), false, texts.t("name_" + CHAMPION) + ": %s", true, who.actor, false, false, closes)
			if not won:
				break
	else:
		won = await _fight(foes, false, texts.t("name_" + CHAMPION) + ": %s", false, who.actor, true, false, settle)
	if not won:
		await _say(CHAMPION, face, "luisin_antiguos_won" if after else "luisin_won")
		LillomonSound.play("heal")
		await _tell(texts.t("healed"))
		return
	await _say(CHAMPION, face, "luisin_antiguos_lost" if after else "luisin_lost")
	if first:
		LillomonSound.play("levelup")
		if after:
			await _tell(texts.t("got_copa"))
		else:
			world.wear_scarf()
			await _tell(texts.t("got_scarf"))
		await _tell(texts.t("won_money") % prize)


## The team of trainer `who` as written, in a game begun with `starter`: the rival brings, last, the
## creature he chose against it, grown to the level his `rival` key gives. A creature not drawn
## yet keeps its own name here, so that it grows along its own line.
static func team_of(who: Dictionary, starter: String) -> Array:
	var team: Array = who.team.duplicate(true)
	if who.has("rival"):
		team.append([LillomonBestiary.grown(LillomonBestiary.rival_of(starter), int(who.rival)), int(who.rival)])
	return team


## True when beaten trainer `who` has a creature to hand over and has not yet.
func _owes(who: Dictionary) -> bool:
	return who.has("brings") and not save.flags.get("brought_" + str(who.id), false)


## Trainer `who` hands over their creature, once in a game: to the team, or to the box when it is full.
func _bring(who: Dictionary) -> void:
	var friend := _wild(who.brings, BROUGHT_LEVEL)
	var joined := save.keep(friend)
	save.flags["brought_" + str(who.id)] = true
	save.note_owned()
	_keep()
	LillomonSound.play("caught")
	await _tell(texts.t("brought") % friend.name())
	await _tell(texts.t("joined" if joined else "boxed") % friend.name())


## The team trainer `who` brings against a game begun with `starter` that holds `stamps` stamps, on
## `difficulty`: each member its species, its level and the techniques planned for it (none: its
## usual ones). A leader's grows with the stamps, and so does that of whoever fights at a leader's
## grade, GRADE_OVER levels over the leader of the moment; while the player holds no stamp, that
## one leaves at home the first `spares` of the team.
static func challenge_team(who: Dictionary, starter: String, stamps: int, difficulty: String) -> Array:
	var written: Array = team_of(who, starter)
	var team: Array = written
	if who.has("stamp") or who.get("grade", false):
		var over: int = int(LillomonBattle.DIFFICULTY[difficulty].leader) + (GRADE_OVER + int(who.get("over", 0)) if who.get("grade", false) else 0)
		team = LillomonMaps.leader_team(written, stamps, over)
	var out: Array = []
	for i in team.size():
		out.append([team[i][0], team[i][1], written[i][2] if written[i].size() > 2 else []])
	return out.slice(int(who.get("spares", 0)) if stamps == 0 else 0)


## `m` with those of the techniques of `plan` it has learnt as its chosen ones; as it was when
## they are not a set it can fight with.
static func with_plan(m: LillomonMonster, plan: Array) -> LillomonMonster:
	var known := m.learnt()
	m.choose(plan.filter(func(t: String) -> bool: return known.has(t)).slice(0, LillomonTechniques.KNOWN))
	return m


## The last stamp this version holds: winning it closes the game's story so far.
static func last_stamp() -> String:
	return STAMPS.filter(func(stamp: String) -> bool: return stamp != "")[-1]


## The end of the demo, until the player goes on.
func _demo_end() -> void:
	pad.release()
	pad.visible = false
	team_button.visible = false
	goal.visible = false
	world.locked = true
	screens.show_demo_end(save, str(ProjectSettings.get_setting("application/config/version")))
	await screens.demo_closed
	screens.close()
	pad.visible = true
	team_button.visible = true
	world.locked = false
	_show_goal()


## Settles a fight that left nobody standing: the saved game is already healed where the team last
## rested, and [method _wake] takes the player there.
func _fall() -> void:
	if save.worn_out() and _stays:
		save.heal()
	elif save.worn_out():
		_waking = true
		save.wake()


## After a fight with nobody left standing: the player wakes, healed, where the team last rested.
func _wake() -> void:
	_fall()
	if not _waking:
		return
	await _travel(save.map, save.at, "up")
	_waking = false
	if save.map == HOME[0]:
		await _say("madre", _face(LillomonMaps.npc(HOME[0], "madre")), "madre")
		if not save.flags.get(WAY_TOLD, false):
			save.flags[WAY_TOLD] = true
			await _say("madre", _face(LillomonMaps.npc(HOME[0], "madre")), "mum_way")
			_keep()
	else:
		await _tell(texts.t(_wake_says if _wake_says != "" else "woke_at_vet"))
	_wake_says = ""


## What the team `foes` pays when beaten: by the level of its strongest.
static func prize_of(foes: Array) -> int:
	var top := 0
	for foe: LillomonMonster in foes:
		top = maxi(top, foe.level)
	return PRIZE_PER_LEVEL * top


## Aunt Tere tells what a lillomon is, over the whole screen.
func _introduce() -> void:
	var hurried := battle_view._hurried()
	world.locked = true
	pad.release()
	if not hurried:
		await transition.darken()
	goal.visible = false
	var scene := LillomonWelcome.new()
	ui.add_child(scene)
	ui.move_child(scene, dialog.get_index())
	var words: Array = texts.lines("tere_world").duplicate()
	words[0] = words[0] % texts.t("welcome_" + save.hero)
	dialog.say(texts.t("name_tere"), "", words)
	_seat_scene(scene)
	if not hurried:
		transition.lighten()
	await dialog.done
	if not hurried:
		await transition.darken()
	scene.queue_free()
	if not hurried:
		transition.lighten()
	_show_goal()


## Stands `scene` on the dialogue box, once the box has been laid out and whenever the screen turns.
func _seat_scene(scene: LillomonWelcome) -> void:
	while is_instance_valid(scene) and not scene.is_queued_for_deletion():
		await get_tree().process_frame
		if is_instance_valid(scene) and dialog.visible and scene.box_top != dialog.box_top():
			scene.box_top = dialog.box_top()


## Aunt Tere's three lillomon, the choice, the rival and the first fight. From the choice to the
## end of the fight the saved game is the one that comes after it, so leaving half-way costs the
## fight and no more.
func _first_lillomon() -> void:
	await _say("tere", "tere", "tere_at_last")
	await _introduce()
	await _say("tere", "tere", "tere_hello")
	world.locked = true
	screens.show_starters()
	var chosen: String = await screens.starter_chosen
	screens.close()
	save.party = [_wild(chosen, 5)]
	save.flags["starter"] = chosen
	team_button.visible = true
	save.note_owned()
	_hold()
	_keep()
	await _say("tere", "tere", "tere_after_pick")
	world.locked = true
	world.add_person("rival", "rival", RIVAL_PATH[0], "up")
	await world.walk_person("rival", RIVAL_PATH.slice(1))
	world.face("down" if world.player_at.y < RIVAL_PATH[-1].y else "left")
	await _say("rival", "rival", "rival_arrives")
	var foe := _wild(LillomonBestiary.rival_of(chosen), 5 - LillomonBattle.RIVAL_HANDICAP)
	var settle := func(beaten: bool) -> void:
		save.first_gift()
		if beaten:
			save.money += prize_of([foe])
	var won: bool = await _fight(foe, false, texts.t("name_rival") + ": %s", false, "rival", false, false, settle)
	await _say("rival", "rival", "rival_lost" if won else "rival_won")
	if won:
		await _tell(texts.t("won_money") % prize_of([foe]))
	world.locked = true
	var back: Array = RIVAL_PATH.duplicate()
	back.reverse()
	await world.walk_person("rival", back.slice(1))
	world.remove_person("rival")
	await _say("tere", "tere", "tere_gift")
	LillomonSound.play("heal")
	await _tell(texts.t("got_items"))
	await _say("tere", "tere", "tere_go")
	_show_goal()


## The rival's second fight, at the station: two creatures a level under the player's best. He
## asks first, and waits there until he is beaten.
func _rematch() -> void:
	if not await _ask_to_fight("rival", "rival", "rival_again"):
		await _say("rival", "rival", "rival_again_no")
		return
	var team := _rival_team()
	var settle := func(beaten: bool) -> void:
		if not beaten:
			return
		save.flags["rematch"] = true
		save.money += prize_of(team)
	var won: bool = await _fight(team, false,
		texts.t("name_rival") + ": %s", false, "rival", false, false, settle)
	await _say("rival", "rival", "rival_again_lost" if won else "rival_again_won")
	if won:
		await _tell(texts.t("won_money") % prize_of(team))
		world.remove_person("rival")
		_show_goal()
	else:
		await _wake()


func _rival_team() -> Array:
	return rival_second(_starter(), save.best_level()).map(func(member: Array) -> LillomonMonster: return _wild(member[0], member[1]))


## The rival's team [[species, level]] for his second fight, against a player who began with
## `starter` and whose strongest stands at `best`: a level under it, and never past
## RIVAL_SECOND_MOST, so a player who has trained one creature far ahead can still pass him.
static func rival_second(starter: String, best: int) -> Array:
	var level := clampi(best - 1, 3, RIVAL_SECOND_MOST)
	return [[RIVAL_SECOND, maxi(2, level - 1)], [LillomonBestiary.grown(LillomonBestiary.rival_of(starter), level), level]]


## The first form of the lillomon the player chose at the farm.
func _starter() -> String:
	if save.flags.has("starter") and LillomonBestiary.SPECIES.has(str(save.flags["starter"])):
		return str(save.flags["starter"])
	for firsts: Array in [LillomonBestiary.FORMER_STARTERS, LillomonBestiary.STARTERS]:
		for m in save.party + save.box:
			if firsts.has(LillomonBestiary.base_of(m.species)):
				return LillomonBestiary.base_of(m.species)
	return LillomonBestiary.STARTERS[0]


## Plays a fight against `against`, one creature or a team, brought by the person whose figure is
## `trainer` ("" for a wild one). Returns true when won.
## `rare`: the wild creature is the map's rare one, which a dummy does not win over.
## `settle` (won) gives what the fight leaves, before a word is said of it: what is saved while the
## fight lasts is the game from before it, and from its end on the one with everything given. A team
## it leaves with nobody standing is sent to wake.
func _fight(against: Variant, wild: bool, opening: String, leader := false, trainer := "", champion := false, rare := false,
		settle := Callable()) -> bool:
	_hold()
	var foes: Array = against if against is Array else [against]
	var foe: LillomonMonster = foes[0]
	goal.visible = false
	world.locked = true
	pad.release()
	var hurried := battle_view._hurried()
	if not hurried:
		LillomonSound.play("encounter")
		LillomonSound.music(fight_tune(wild, leader or champion, wild and LillomonBestiary.legendary(foes[0].species)))
		if wild:
			await world.surprise()
		await transition.into_fight()
	pad.visible = false
	battle_view.scene = fight_scene(world.map, leader, _hall)
	battle_view.night = _night_brought or (LillomonMaps.MAPS.has(world.map) and LillomonMaps.MAPS[world.map].get("sky", "") == "night")
	team_button.visible = false
	battle_view.known = save.seen.duplicate()
	battle_view.told = save.flags
	battle_view.trainer = trainer
	for met in foes:
		save.meet(met.species)
	var battle := LillomonBattle.new(save.party, foes, wild, 0, save.bag)
	battle.in_hour = _hour_of_the_fight()
	battle.rare = rare
	if wild:
		battle.fed = save.fed(foes[0].species)
		if save.flags.get("has_dardo", false) and int(save.flags.get(DART_DAY, -1)) < _day() and not LillomonBestiary.SPECIES[foes[0].species].get("legend", false):
			battle.dart = DART_PULL
	if champion:
		battle.set_up("hard", true)
	else:
		battle.set_up(save.difficulty, leader, save.stamps.size())
	battle_view.start(battle, opening % battle.foe.name() if "%s" in opening else opening, 0.0 if hurried else LillomonTransition.OPEN_SECONDS * 0.5)
	if not hurried:
		transition.open()
		_play_the_win(battle)
	var result: Array = await battle_view.finished
	pad.visible = true
	team_button.visible = true
	world.locked = false
	var is_new := battle.caught != null and not save.caught.has(battle.caught.species)
	var better := battle.caught != null and (is_new or outgrows(battle.caught, save.party))
	var joined := battle.caught != null and save.keep(battle.caught)
	if battle.caught != null:
		save.captures += 1
	if battle.refused:
		save.feed(foes[0].species)
	if battle.lucky_spent:
		save.flags[DART_DAY] = _day()
	var cadged := save.take_coins(battle.coins, _day(), COINS_A_DAY) if result[0] else 0
	if is_new:
		save.give({LillomonItems.BOCATA: 1})
	if wild:
		_calm = LillomonMaps.CALM_STEPS
	save.note_owned()
	_note_place()
	if settle.is_valid():
		settle.call(result[0])
	_fall()
	save.release()
	save.store()
	_show_goal()
	if not hurried:
		transition.fade = 1.0
		LillomonSound.music(TUNES.get(world.map, "campo"))
		transition.lighten()
	if cadged > 0:
		await _tell(texts.t("cadged") % cadged)
	if battle.caught != null:
		await _tell(texts.t("joined" if joined else "boxed") % battle.caught.name())
		if is_new:
			await _tell(texts.t("new_species") % battle.caught.name())
		if save.rival_waits() and save.captures == LillomonSave.CAPTURES_FOR_RIVAL:
			await _tell(texts.t("goal_rival") + ".")
		# One a dummy brought is for the collection, at level 1: it is not worth a question.
		if not joined and better and not battle.collected:
			await _offer_swap(battle.caught)
	elif wild and result[0] and rng.randi() % BASKET_ONE_IN == 0:
		save.give({LillomonItems.PIPAS: 1})
		_keep()
		await _tell(texts.t("found_treat"))
	return result[0]


## True when `newcomer` stands above the lowest of `team`.
static func outgrows(newcomer: LillomonMonster, team: Array) -> bool:
	return team.any(func(m: LillomonMonster) -> bool: return newcomer.level > m.level)


## The team was full and `newcomer` went to the box: asks whether to swap it in, and opens the box
## with it picked up. The fight is over and saved by now; the box is saved as it closes.
func _offer_swap(newcomer: LillomonMonster) -> void:
	world.locked = true
	pad.release()
	var asked := texts.t("swap_ask") % newcomer.name()
	if newcomer.fainted():
		asked += " " + texts.t("swap_worn")
	dialog.ask("", "", [asked], [texts.t("yes"), texts.t("not_now")], 1)
	var picked: int = await dialog.answered
	if picked == 0:
		pad.visible = false
		team_button.visible = false
		goal.visible = false
		screens.show_newcomer(save, save.box.find(newcomer))
		await screens.team_closed
		screens.close()
		_show_goal()
		pad.visible = true
		team_button.visible = true
		_keep()
	world.locked = false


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


## A creature of `species` at `level` with a temperament of its own.
func _wild(species: String, level: int) -> LillomonMonster:
	var m := LillomonMonster.new(species, level)
	m.temperament = LillomonElements.TEMPERAMENTS.keys()[rng.randi() % 3]
	return m


## The team screen, from the world: who goes first, and the bag.
func _open_team() -> void:
	if not in_world or world.locked or battle_view.visible or dialog.visible or screens.visible:
		return
	world.locked = true
	pad.release()
	pad.visible = false
	team_button.visible = false
	goal.visible = false
	screens.show_team(save)
	await screens.team_closed
	screens.close()
	_show_goal()
	pad.visible = true
	team_button.visible = true
	world.locked = false
	_keep()


## The map of the Corredor, from the minimap.
func _open_atlas() -> void:
	if not in_world or world.locked or battle_view.visible or dialog.visible or screens.visible:
		return
	world.locked = true
	pad.release()
	pad.visible = false
	team_button.visible = false
	goal.visible = false
	screens.show_atlas(save, true)
	await screens.team_closed
	screens.close()
	_show_goal()
	pad.visible = true
	team_button.visible = save.started()
	world.locked = false


## The minimap is up with the goal's line, and follows the player.
func _show_minimap() -> void:
	minimap.visible = goal.visible and in_world and not dialog.visible and world.map != ""
	var room := minimap.size.x + MINIMAP_GAP if minimap.visible else 0.0
	if _minimap_room.custom_minimum_size.x != room:
		_minimap_room.custom_minimum_size.x = room
		_seat_place.call_deferred()
	if minimap.visible and (minimap.map != world.map or minimap.player != world.player_at or _minimap_goal != goal.text):
		_minimap_goal = goal.text
		var turned := minimap.map != world.map
		minimap.show_place(world.map, world.player_at, LillomonAtlas.heading(save, world.map))
		if turned:
			_seat_place.call_deferred()


## Moves to another map through a short fade.
func _travel(map: String, at: Vector2i, look: String) -> void:
	_insisted = 0
	world.hour = clock.call()
	var put_back := LillomonField.left(save, save.map, map)
	save.map = map
	save.at = at
	save.flags[LillomonAtlas.SEEN + map] = true
	if battle_view._hurried():
		world.show_map(map, at, look)
	else:
		world.locked = true
		LillomonSound.play("door")
		await transition.darken()
		world.show_map(map, at, look)
		world.locked = false
		transition.lighten()
	_keep()
	_announce()
	if put_back:
		await _tell(texts.t("closed_put_back"))
	elif LillomonMaps.closed(map) and not save.flags.get(AIR_TOLD, false):
		save.flags[AIR_TOLD] = true
		await _tell(texts.t("closed_no_air"))


func _stepped(at: Vector2i) -> void:
	if not in_world:
		return
	save.at = at
	world.set_hour(clock.call())
	_look_at_the_day()
	LillomonField.walked(save, world.map)
	var exit := LillomonMaps.exit_at(world.map, at)
	if not exit.is_empty():
		if not save.started() and world.map == LillomonMaps.OPENING_MAP:
			# The streets between are no place without a lillomon: straight to the farm.
			await _travel(LillomonMaps.START_MAP, LillomonMaps.FARM_ARRIVAL, "up")
			await _first_lillomon()
			return
		if not save.started():
			world.locked = true
			await _tell(texts.t("wait_tere"))
			world.show_map(world.map, at + Vector2i.UP, "up")
			save.at = world.player_at
			return
		if exit.to == RIVAL_GUARDS and not save.flags.get("rematch", false):
			world.locked = true
			await _tell(texts.t("road_closed_rival"))
			world.show_map(world.map, at + Vector2i.LEFT, "left")
			save.at = world.player_at
			_people()
			return
		if not LillomonMaps.exit_open(exit, save.stamps, save.flags):
			world.locked = true
			await _tell(texts.t(exit.get("notice", "road_needs_stamp")))
			world.show_map(world.map, at - LillomonWorld.DIRECTIONS[world.facing], world.facing)
			save.at = world.player_at
			_people()
			return
		await _travel(exit.to, Vector2i(exit.land[0], exit.land[1]), world.facing)
		return
	if not save.started():
		return
	if await _glimpse(at):
		return
	if _calm > 0 and LillomonMaps.lair(world.map).contains(LillomonMaps.tile(world.map, at)):
		_calm -= 1
		return
	var whistled: bool = save.flags.get("has_silbato", false) and int(save.flags.get(WHISTLE_DAY, -1)) < _day() and not save.worn_out()
	var met := LillomonMaps.encounter(world.map, at, rng.randf(), rng.randf(), world.hour, save.best_level(), 0.0 if whistled else rng.randf())
	if met.is_empty():
		return
	if save.worn_out():
		await _tell(texts.t("tired"))
		return
	if whistled and met.rare:
		save.flags[WHISTLE_DAY] = _day()
		_keep()
		await _tell(texts.t("silbato_suena"))
	var foe := _wild(met.species, met.level)
	var won: bool = await _fight(foe, true, texts.t("wild") % foe.name(), false, "", false, met.rare)
	if not won:
		await _wake()


func _keep() -> void:
	_note_place()
	save.store()


func _note_place() -> void:
	if in_world and save.map == world.map and not _waking:
		save.at = world.player_at


## What is saved from now on is the game as it stands, until the fight that comes ends.
func _hold() -> void:
	_note_place()
	save.hold()


## Notes a win over the champion by the team `lineup`. True the first time he is beaten. The record
## of the team and the time played is written by the first win that finds none, so a game that beat
## him before records were kept gets one from its next win.
func _note_champion_beaten(lineup: Array) -> bool:
	var first := not save.beat_champion()
	save.flags[LillomonSave.CHAMPION_BEATEN] = true
	save.note_champion_win(lineup)
	return first


func _process(delta: float) -> void:
	if in_world:
		save.played += minf(delta, PLAYED_FRAME_MOST)
	_show_minimap()
	if not in_world:
		world.held = Vector2i.ZERO
	elif pad.direction == Vector2i.ZERO:
		var v := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
		var d := Vector2i.ZERO
		if absf(v.x) > absf(v.y) and absf(v.x) > 0.4:
			d = Vector2i.RIGHT if v.x > 0 else Vector2i.LEFT
		elif absf(v.y) > 0.4:
			d = Vector2i.DOWN if v.y > 0 else Vector2i.UP
		world.held = d


## Puts a controller's A and B on "accept" and "cancel": the engine ties only keys to them.
static func _controller_buttons() -> void:
	for pair: Array in [["ui_accept", JOY_BUTTON_A], ["ui_cancel", JOY_BUTTON_B]]:
		var press := InputEventJoypadButton.new()
		press.button_index = pair[1]
		press.device = -1
		if not InputMap.action_has_event(pair[0], press):
			InputMap.action_add_event(pair[0], press)


## A controller's or a keyboard's buttons: they wake the focus, B or Escape goes back, and Start, X
## or Y opens the team from the map. A touch puts the focus away.
func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch or event is InputEventMouseButton:
		keys.active = false
		return
	if not (event is InputEventJoypadButton or event is InputEventKey \
			or (event is InputEventJoypadMotion and absf(event.axis_value) > 0.5)):
		return
	keys.active = true
	if _is_run(event):
		# On the map B is for running, held; the way back to the title is Escape or the phone's own.
		if not event.pressed or _on_free_map():
			_run_held = event.pressed
			world.running = _run_held or pad.run
			get_viewport().set_input_as_handled()
			return
	if event.is_action_pressed("ui_cancel"):
		_back("button")
		get_viewport().set_input_as_handled()
	elif event is InputEventJoypadButton and event.pressed and event.button_index in [JOY_BUTTON_START, JOY_BUTTON_X, JOY_BUTTON_Y] \
			and team_button.visible and not dialog.visible and not battle_view.visible and not screens.visible and not world.locked:
		_open_team()
		get_viewport().set_input_as_handled()


## The picture behind a fight on `map`.
static func fight_scene(map: String, leader: bool, hall := LEADER_SCENE) -> String:
	return hall if leader else SCENES.get(map, "campo")


## The picture behind the fight with `who`, met on `map`, when it is staged as a leader's: their own
## `scene`, the map's for one of a leader's grade, else the leaders' hall.
static func hall_of(who: Dictionary, map: String) -> String:
	return who.get("scene", SCENES.get(map, LEADER_SCENE) if who.get("grade", false) else LEADER_SCENE)


## Pictures of fights under the sky, and the roofed maps that are open to it: a fight under a roof
## shows none of the first anywhere else.
const OPEN_AIR := ["campo", "humedal", "vega", "barrio", "estacion", "maqueta", "pista"]
const COURTYARDS := ["claustro"]


## The tune of a fight: a wild one's, a trainer's, or the leader's when it is composed.
static func fight_tune(wild: bool, leader: bool, legend := false) -> String:
	if legend:
		return LillomonSound.first_tune(LEADER_TUNES)
	if wild:
		return "combate"
	return LillomonSound.first_tune(LEADER_TUNES) if leader else "rival"


## Waits for `battle` to be won and plays the win tune, when there is one, until the map's returns.
func _play_the_win(battle: LillomonBattle) -> void:
	var tune := LillomonSound.first_tune(WIN_TUNES)
	if tune == "":
		return
	while battle_view.visible and not battle.over():
		await get_tree().process_frame
	if battle_view.visible and battle.won() and not battle.wild:
		LillomonSound.music(tune)


static func _is_run(event: InputEvent) -> bool:
	return (event is InputEventJoypadButton and event.button_index == JOY_BUTTON_B) \
			or (event is InputEventKey and event.keycode == KEY_SHIFT)


func _on_free_map() -> bool:
	return in_world and not dialog.visible and not battle_view.visible and not screens.visible


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_accept"):
		_action()


## One step back: from a list over a fight to the fight, from a screen to the one before it, from the
## map (saving) to the title, from the title out of the game. A phone may send its own request after
## a controller's button `by` which this one came: the two count as one.
func _back(by := "system") -> void:
	var now := Time.get_ticks_msec()
	if by != _backed_by and now - _backed_at < 250:
		return
	_backed_at = now
	_backed_by = by
	if dialog.asking:
		dialog.refuse()
	elif battle_view.visible:
		battle_view.back()
	elif in_world and not dialog.visible and not battle_view.visible and not screens.visible:
		# A fade or somebody walking in: the story would go on over the title.
		if world.locked:
			return
		if save.started():
			_keep()
		_show_title()
	elif in_world and screens.visible and not dialog.visible and not battle_view.visible:
		screens.back()
	elif not in_world and at_title:
		get_tree().quit()
	elif not in_world:
		_show_title()


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_PAUSED and in_world and save.started():
		_keep()
	elif what == NOTIFICATION_APPLICATION_RESUMED:
		world.set_hour(clock.call())
		_look_at_the_day()
	elif what == NOTIFICATION_WM_GO_BACK_REQUEST:
		_back()
