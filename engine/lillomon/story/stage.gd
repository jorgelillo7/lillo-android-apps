extends Node2D
## What every scene of the story stands on: the game's state and screens, the goal line and the place
## name, talking with somebody, travelling between maps and keeping the game.
##
## The game is one node whose script is a chain, each file extending the one before: stage, fights,
## dojos, road, legends, deals, big_match, ways, trials, jousts, pachanga, encounters, and main.gd on top. A file may call
## what is in the files before it, never the ones after.

## The picture behind a leader's fight, whatever the map: her own hall.
const LEADER_SCENE := "telar"

## The level of a creature a beaten trainer hands over.
const BROUGHT_LEVEL := 10
## The flag of a player who has been told what a room with no air does.
const AIR_TOLD := "air_told"
const HOME := LillomonMaps.HOME
## Where the rival waits at the station for another fight.
const RIVAL_WAITS_AT := Vector2i(13, 9)

## What the vet charges, what a beaten trainer pays per level of their strongest, and Aunt Tere's
## pocket money with the first bag.
const VET_FEE := 10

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

## The creature the rival has caught by the second fight.
const RIVAL_SECOND := "nocturcio"

## What the shelf at home shows: the cup once it has been set there, the Big Match's trophy and
## racket, both, or "" for an empty shelf.
static func shelf_picture(of: LillomonSave) -> String:
	var cup: bool = of.beat_old_ones() and not of.flags.get(LillomonSave.CUP_CARRIED, false)
	var match_won: bool = of.flags.get("has_trofeo", false)
	if cup and match_won:
		return "todo_balda"
	return "copa_balda" if cup else ("partido_balda" if match_won else "")


## The holder of the Lillostela, at home in the Casco: tips first, and a fight for whoever insists.
const CHAMPION := "luisin"

## Who heals by decree; the others of the Last Stage send for the trolley.
const STAGE_DECREE := "presidente"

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

## Where their table stands, and what it looks like once it is a lemonade stall.
const DEAL_MAP := "parque"
const DEAL_TABLE_AT := Vector2i(38, 21)
const DEAL_STALL := "mesa_limonada"
const DEAL_REFUNDS := {"vecina_meco": 40, "jugadora_padel": 40, "jubilado_meco": 0}
const DEAL_BRINGS := "huchin"
const DEAL_BRINGS_UNDER := 4
const REFUND := "refund_"
const APOLOGY_ASKED := "apology_asked"
const APOLOGY_GIVEN := "apology_given"
const STALL_DAY := "stall_day"

## Where the match is played, and what winning it pays besides the trophy and the racket.
const BIG_MATCH_COURT := ["meco", Vector2i(24, 29)]
const BIG_MATCH_PRIZE := 1500

## Javi at the court: `over` levels from the leader of the moment, each creature with his call.
const BIG_MATCH := {"id": "partidazo", "name": "javi", "actor": "javi", "figure": "javi", "grade": true, "over": -4, "scene": "pista", "agreed": true,
	"team": [["vencejet", 40], ["radiogrillo", 40], ["mangaviento", 41], ["urracero", 41], ["tumbon", 42, ["reposapies", "guardia", "amago"]], ["campanaria", 44]],
	"turns": ["javi", "javi", "javi", "javi", "javi", "javi"]}
## Before a trainer's id: fought once, won or lost. Before a person's: has said they will cheer.
const FOUGHT := "fought_"
const CHEERS := "cheers_"
const JAVI_DAY := "javi_day"

## The shelf of the player's home, where the cup stands once it is won.
const CUP_SHELF := "sign_balda"
## The letterbox at the champion's door, which gets a note once the Old Ones live there.
const CHAMPION_DOOR := "sign_luisin"
const ENDING_CROSSING := 9.0
## How many times in a row he must be spoken to before he offers a fight; one fewer once his
## tips have all been heard.
const CHAMPION_INSISTS := 3
## The least room a band beside a room must give the goal's line, the gap kept to that band's sides,
## and the one to the room and the controls.
const PLACE_BAND := 180.0
const PLACE_MARGIN := 24.0
const PLACE_GAP := 12.0
## Between the minimap in its corner and the goal's line beside it.
const MINIMAP_GAP := 12.0
## A place entered again within this many milliseconds of leaving it does not say its name again.
const BACK_SOON := 15000
## The mascot, where it waits in Valleaguado until it joins the player, and the level it joins at.
const MASCOT := "parlotin"
const MASCOT_AT := Vector2i(19, 13)
const MASCOT_LEVEL := 5
## The building with the clock, stopped at five to twelve until the ending makes it strike.
const CLOCK_MAP := "sol"
const CLOCK_AT := Vector2i(11, 1)
const CLOCK_AT_TWELVE := "casa_sellos_doce_9"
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
var padel := LillomonPadelView.new()
var transition := LilloTransition.new(LillomonPalette.INK)
var banner := LillomonPlaceBanner.new()
## map -> when the player left it, in the engine's milliseconds.
var _left_at := {}
var team_button: Button
var minimap := LillomonMinimap.new()
var _pad_gave_way := false
var _team_gave_way := false
var keys := LilloKeys.new(LillomonPalette.XP, LillomonPalette.INK)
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
var today := -1
## The day the marks and the goal on screen were made for.
var _shown_day := -1
## Returns the hour of the day, 0 to 23; a test and `--hour` set their own.
var clock := func() -> int: return Time.get_time_dict_from_system().hour
## Returns the minute of that hour, 0 to 59; a test sets its own.
var clock_minute := func() -> int: return Time.get_time_dict_from_system().minute
## True from a lost fight, settled as it ends, until the player wakes.
var _waking := false
## True while the fight is one whose loss leaves the player where they stand, healed.
var _stays := false
## What is told on waking instead of the usual line; "" for the usual one.
var _wake_says := ""
## True while the end of the Way is being told: no goal, map, pad or Team button over the scene.
var _staged := false
## True from the scene of the ending in which the clock strikes until the ending is told.
var _struck := false
## The old ones still crossing the square at the end of the Way.
var _crossing: Array = []
## The picture behind the leader's fight that comes.
var _hall := LEADER_SCENE

## How many times running the rod has been cast into a legendary's well since the map was entered,
## and whether the fight about to start is under a night that the rite brought.
var _casts := 0
var _night_brought := false


func _show_slots(note := "") -> void:
	at_title = false
	var games := []
	for slot in LillomonSave.SLOTS:
		games.append(LillomonSave.load_from(LilloSettings.PATH, slot))
	screens.show_slots(games, note)


func _enter_world() -> void:
	in_world = true
	world.locked = false
	pad.visible = true
	team_button.visible = save.started()
	world.hero = save.hero
	world.scarf = save.beat_champion() or save.won_league()
	world.dress_shelf(shelf_picture(save))
	world.riding = save.flags.get("has_bici", false)
	world.afloat = save.flags.get("has_barca", false)
	world.hour = clock.call()
	save.flags[LillomonAtlas.SEEN + save.map] = true
	_left_at.clear()
	if save.map != LillomonJousts.MAP:
		LillomonJousts.rise(save)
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
	if world.map == CLOCK_MAP and save.won_league() and (_struck or not save.flags.get(LillomonSave.ENDING_OWED, false)):
		world.rebuild(CLOCK_AT, CLOCK_AT_TWELVE)
	for who: Dictionary in LillomonMaps.MAPS[world.map].npcs:
		if world.people.has(who.id) and not LillomonMaps.present(who, save.flags):
			world.remove_person(who.id)
	for find: Dictionary in LillomonMaps.finds(world.map):
		if not save.flags.get(LillomonMaps.FOUND + find.id, false) and not world.people.has(find.id):
			world.add_find(find.id, Vector2i(find.at[0], find.at[1]), find.get("shown", ""))
	for obstacle: Dictionary in LillomonMaps.obstacles(world.map):
		if not save.flags.get(LillomonMaps.OPENED + obstacle.id, false) and not world.people.has(obstacle.id):
			world.add_obstacle(obstacle.id, Vector2i(obstacle.at[0], obstacle.at[1]), obstacle.kind)
	_mark_fights()


func _show_goal() -> void:
	screens.rematch = _rematch_today()
	var said := goal.text
	goal.text = "▸ " + screens.goal_line(save)
	if goal.text != said:
		_seat_goal()
	goal.visible = in_world and not battle_view.visible and not screens.visible and not _staged


func _announce() -> void:
	if world.map == "realsitio" and not save.flags.get("sanfer", false):
		save.flags["sanfer"] = true
	_people()
	_casts = 0
	_show_goal()
	LillomonSound.music(LillomonMaps.tune(world.map))
	_seat_goal()
	_name_place()


func _seat_goal() -> void:
	if world.map == "":
		return
	var room := Rect2()
	if LillomonTiles.ground(world.map, -Vector2i.ONE) in LillomonTiles.WALLS:
		room = Rect2(world.position, Vector2(LillomonMaps.size(world.map)) * LillomonWorld.TILE * world.zoom)
	var view := get_viewport().get_visible_rect().size
	var margins: MarginContainer = goal.get_parent().get_parent()
	var from := Vector2(margins.get_theme_constant("margin_left"), margins.get_theme_constant("margin_top"))
	var wide := view.x - from.x - margins.get_theme_constant("margin_right") - _minimap_room.custom_minimum_size.x
	var said := _written(goal, wide)
	var line := Rect2(from + Vector2((wide - said.x) / 2.0, 0), said)
	# Nothing is written over the pad or the buttons: what lies under their top has no room.
	var free := team_button.global_position.y - PLACE_GAP if team_button.visible else view.y
	var seat := goal_seat(view, room, line, free, func(across: float) -> float: return _written(goal, across).y)
	# Out of its container's hands while it is seated off a room.
	goal.top_level = seat.has_area()
	if goal.top_level:
		goal.position = seat.position
		goal.size = Vector2(seat.size.x, 0)
	else:
		margins.queue_sort()


## The size of a label's words in its face, on one line or wrapped to `wide`.
func _written(label: Label, wide: float) -> Vector2:
	return LillomonWidgets.written(label, wide) + Vector2(label.get_theme_constant("outline_size"), 0)


## Where the goal's line goes on a screen `view` when it is written at `line` by itself. No area: it
## stays there. When the room `room` reaches up under it, it goes in the band beside the room, under
## the room when that band is too thin, and stays when there is no height for it above `free`, where
## the controls start. `high` gives its height at a width.
static func goal_seat(view: Vector2, room: Rect2, line: Rect2, free: float, high: Callable) -> Rect2:
	if not room.has_area() or not room.intersects(line.grow(PLACE_GAP)):
		return Rect2()
	var band := room.position.x - PLACE_MARGIN * 2.0
	if band >= PLACE_BAND and line.position.y + high.call(band) + PLACE_GAP <= free:
		return Rect2(PLACE_MARGIN, line.position.y, band, high.call(band))
	var under := Rect2(PLACE_MARGIN, room.end.y + PLACE_GAP, view.x - PLACE_MARGIN * 2.0, high.call(view.x - PLACE_MARGIN * 2.0))
	return under if under.end.y + PLACE_GAP <= free else Rect2()


## The card with the name of the place just entered. One left a moment ago does not say it again:
## coming out of a house, or waking where the fight was lost.
func _name_place() -> void:
	banner.drop()
	if Time.get_ticks_msec() - int(_left_at.get(world.map, -BACK_SOON)) < BACK_SOON:
		return
	var name := texts.t("map_" + world.map)
	var met := save.met_in(world.map)
	var town := LillomonMaps.town(world.map, name, texts.t("map_" + LillomonAtlas.outdoors(world.map)))
	banner.say(name, town, texts.t("place_met") % met if met[1] > 0 else "")


## True while something else has the screen, so the place's name waits or goes.
func _screen_taken() -> bool:
	return not in_world or _staged or dialog.visible or battle_view.visible or screens.visible or darts.visible or padel.visible \
		or transition.fade > 0.0 or transition.flash > 0.0 or transition.closed > 0.0


## The player's figure on the screen, head to feet.
func _player_rect() -> Rect2:
	var tile := LillomonWorld.TILE * world.zoom
	return Rect2(world.player_on_screen() - Vector2(tile * 0.5, tile * 1.5), Vector2(tile, tile * 2.0))


## What the place's name keeps clear of: the small map, the pad and the buttons.
func _controls() -> Array:
	var out: Array = []
	if minimap.visible:
		out.append(minimap.get_global_rect())
	if pad.visible:
		out.append(Rect2(pad.pad_centre(), Vector2.ZERO).grow(LillomonPad.RADIUS))
		out.append(Rect2(pad.action_centre(), Vector2.ZERO).grow(LillomonPad.ACTION_RADIUS))
		out.append(Rect2(pad.run_centre(), Vector2.ZERO).grow(LillomonPad.RUN_RADIUS))
	if team_button.visible:
		out.append(team_button.get_global_rect())
	return out


## A person speaks `key`'s lines; the player cannot move until they end.
func _say(who: String, portrait: String, key: String) -> void:
	world.locked = true
	pad.release()
	dialog.say(texts.t("name_" + who) if who != "" else "", portrait, texts.saying(key, _spoken.get(key, 0)))
	_spoken[key] = int(_spoken.get(key, 0)) + 1
	await dialog.done
	world.locked = false


## Hangs the mark of a fight on offer over everybody of the map who would fight if asked.
func _mark_fights() -> void:
	_shown_day = _day()
	var again := _rematch_today()
	for n: Dictionary in LillomonMaps.MAPS[world.map].npcs:
		var lead: Dictionary = LillomonMaps.npc(world.map, n.sides_with) if n.has("sides_with") else n
		var waits: bool = lead.has("team") and save.started() and not save.flags.get("beat_" + lead.id, false) and ready_for(lead, save.flags)
		waits = waits or (LillomonGang.back(lead.id, save) and not LillomonGang.won(save, lead.id))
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


## The day by the phone's own date, so "tomorrow" begins at its midnight.
func _day() -> int:
	return today if today >= 0 else LilloDaily.today()


## The id of the beaten trainer who asks for another fight today, "" once it is won or with nobody to.
func _rematch_today() -> String:
	return save.rematch_with(_day()) if save.rematch_due(_day()) else ""


## Clears the map for a sheet that covers it: the player stops, and the pad, the Team button and
## the goal line go. `_uncover_world` brings them back.
func _cover_world() -> void:
	world.locked = true
	pad.release()
	pad.visible = false
	team_button.visible = false
	goal.visible = false


## The map again once the sheet over it has closed, with the Team button if `with_team`.
func _uncover_world(with_team := true) -> void:
	_show_goal()
	pad.visible = true
	team_button.visible = with_team
	world.locked = false


## The team screen, from the world: who goes first, and the bag.
func _open_team() -> void:
	if not in_world or world.locked or battle_view.visible or dialog.visible or screens.visible:
		return
	_cover_world()
	screens.show_team(save)
	await screens.team_closed
	screens.close()
	_uncover_world()
	_keep()


## The map of the Corredor, from the minimap.
func _open_atlas() -> void:
	if not in_world or world.locked or battle_view.visible or dialog.visible or screens.visible:
		return
	_cover_world()
	screens.show_atlas(save, true)
	await screens.team_closed
	screens.close()
	_uncover_world(save.started())


## Moves to another map through a short fade.
func _travel(map: String, at: Vector2i, look: String) -> void:
	_insisted = 0
	_left_at[world.map] = Time.get_ticks_msec()
	world.hour = clock.call()
	var put_back := LillomonField.left(save, save.map, map)
	if world.map == LillomonJousts.MAP and map != LillomonJousts.MAP:
		LillomonJousts.rise(save)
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
