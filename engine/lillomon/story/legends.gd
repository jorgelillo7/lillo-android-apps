extends "res://story/road.gd"
## The creatures that come once: those glimpsed in the grass, the scenes they come with, and the one
## in the water.

## The wait between one ember of a legendary's scene and the next.
const EMBER_SECONDS := 0.35


## A creature that shows itself once: whoever comes near sees its shape, is told, and it is gone.
## One with an `until` no longer shows once that flag is held.
func _glimpse(at: Vector2i) -> bool:
	for sight: Dictionary in LillomonMaps.MAPS[world.map].get("sightings", []):
		var there := Vector2i(sight.at[0], sight.at[1])
		if save.flags.get("saw_" + str(sight.id), false) or not LillomonMaps.present(sight, save.flags) or maxi(absi(at.x - there.x), absi(at.y - there.y)) > LillomonMaps.SIGHT_NEAR:
			continue
		save.flags["saw_" + str(sight.id)] = true
		_keep()
		world.locked = true
		pad.release()
		_staged = true
		_show_goal()
		if battle_view._wide():
			world.watch(there)
		var shape := world.show_shape(sight.picture, there)
		for line: String in texts.lines(sight.text):
			await _tell(line)
		world.locked = true
		await world.fade_shape(shape)
		world.watch(Vector2i(-1, -1))
		_staged = false
		_show_goal()
		world.locked = false
		return true
	return false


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
	if at.y > world.player_at.y + 1:
		world.face("down")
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
