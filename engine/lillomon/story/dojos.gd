extends "res://story/fights.gd"
## The masters: once beaten, each teaches a creature of the team one technique of their style, as
## often as they are spoken to.


## Beaten master `who` asks whom to teach, teaches what is picked and says goodbye.
func _lesson(who: Dictionary) -> void:
	var speaker: String = who.get("name", who.id)
	await _say(speaker, _face(who), str(who.id) + "_lesson")
	_cover_world()
	screens.show_dojo(save, who.dojo)
	var lesson: Dictionary = await screens.lesson_picked
	screens.close()
	_uncover_world()
	if not lesson.is_empty() and lesson.who.teach(lesson.technique, lesson.at):
		_keep()
		LillomonSound.play("levelup")
		await _tell(texts.t("dojo_learnt") % [lesson.who.name(), LillomonTechniques.label(lesson.technique, lesson.who.rank(), texts.language)])
	await _say(speaker, _face(who), str(who.id) + "_after")
