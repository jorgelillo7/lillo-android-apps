extends "res://story/pachanga.gd"
## What a word with somebody and a step on the map lead to.

## The road the rival will not let the player take before their second fight.
const RIVAL_GUARDS := "canada"

## How many of each the people of Coslada keep the player stocked with.
const MUM_BOCATAS := 3
const TERE_BASKETS := 5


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


## The player takes a thing found on the ground: it goes in the bag, once.
func _pick_up(find: Dictionary) -> void:
	save.flags[LillomonMaps.FOUND + find.id] = true
	save.give(find.get("gives", {find.item: 1}))
	if find.has("keeps"):
		save.flags["has_" + str(find.keeps)] = true
	world.remove_person(find.id)
	_keep()
	LillomonSound.play("heal")
	await _tell(texts.t(find.text) if find.has("text") else texts.t("found") % texts.t("item_" + find.item))


## What is said before `obstacle` when nobody in the team opens it. A hint with room for a name takes that of
## the creature whose own technique opens it, as the bestiary calls it.
static func obstacle_hint(words: LillomonTexts, obstacle: Dictionary) -> String:
	var hint := words.t(str(obstacle.kind) + "_hint")
	if not hint.contains("%s"):
		return hint
	return hint % LillomonBestiary.SPECIES[LillomonTechniques.FAMILIES[obstacle.techniques[0]].of].name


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
		await _tell(texts.t(obstacle.kind + "_strength") if LillomonField.lacks_strength(save.party, obstacle) else obstacle_hint(texts, obstacle))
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
		elif id == TRIAL_BOARD:
			await _trial_board()
		elif id == BOOK_PAGE:
			await _read_the_book()
		elif id == DOUGHNUTS:
			await _doughnut()
		elif id == DARTS:
			await _play_darts()
		elif id == DEAL_TABLE:
			await _deal_table()
		elif id == WALL:
			await _wall()
		elif id == CUP_SHELF:
			await _shelf()
		elif id == SOFA:
			await _sofa()
		elif id == STAMP_WINDOW:
			await _stamp_window()
		elif id == DESK_SIGN:
			await _tell(texts.t("sign_mesa_nota" if _keeper_is_out() else id))
		elif id == CHAMPION_DOOR:
			await _tell(texts.t(id) + (" " + texts.t("sign_luisin_note") if save.won_league() else ""))
		else:
			await _tell(texts.t(id))
			await _train(id)
		return
	for find: Dictionary in LillomonMaps.finds(world.map):
		if find.id == id:
			await _pick_up(find)
			return
	var who := LillomonMaps.npc(world.map, id)
	match id:
		"tere":
			if save.started():
				save.note_owned()
				var owed: Array = LillomonAlbum.owed_starters(save)
				if not owed.is_empty():
					await _say("tere", "tere", "tere_resto")
					for species: String in owed:
						await _hand_over(species, LillomonAlbum.RAISED_FROM)
				elif LillomonAlbum.missing(save).is_empty() and not save.flags.get(LillomonAlbum.DIPLOMA, false):
					save.flags[LillomonAlbum.DIPLOMA] = true
					_keep()
					await _say("tere", "tere", "tere_diploma")
					LillomonSound.play("levelup")
					await _tell(texts.t("album_diploma"))
				else:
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
			await _tell(texts.t("healed" if save.box.is_empty() else "healed_box"))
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
			elif await _joust_word(who):
				pass
			elif await _pachanga_word(who):
				pass
			elif who.has("deal"):
				await _deal_word(who)
			elif who.get("scout", false):
				await _scout(who)
			elif who.get("court", false):
				await _javi(who)
			elif who.has("shop"):
				await _say(who.get("name", id), _face(who), "shop")
				_cover_world()
				screens.show_shop(save, who.shop)
				await screens.shop_closed
				screens.close()
				_uncover_world()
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


## The day has turned with the game open: another trainer may be waiting.
func _look_at_the_day() -> void:
	if in_world and not world.locked:
		_seat_the_keeper()
	if in_world and _day() != _shown_day:
		_mark_fights()
		_show_goal()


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
			world.show_map(world.map, at - LillomonWorld.DIRECTIONS[world.facing], world.facing)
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
	if world.map == SOFA_MAP and BEHIND_SOFA.has(at) and save.dummy() == "missing":
		await _sofa()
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
