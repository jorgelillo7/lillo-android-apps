class_name LillomonFeedback
extends RefCounted
## What a player sends back after the demo: the build, how they played and three questions to answer.


## How many creatures of the team share a line.
const PER_LINE := 3


## The lines that say how the game went: the build and difficulty, the team PER_LINE to a line, and
## what was seen and caught.
static func summary(save: LillomonSave, texts: LillomonTexts, version: String) -> Array:
	var lines: Array = [texts.t("demo_build") % [version, texts.t("difficulty_" + save.difficulty)]]
	var row: Array = []
	for m: LillomonMonster in save.party:
		row.append("%s %s" % [m.name(), texts.t("level") % m.level])
		if row.size() == PER_LINE:
			lines.append(", ".join(row))
			row = []
	if not row.is_empty():
		lines.append(", ".join(row))
	lines.append(texts.t("demo_counts") % [save.seen.size(), save.caught.size(), save.captures])
	return lines


## The message to share: the summary, then the questions, each with room for an answer.
static func message(save: LillomonSave, texts: LillomonTexts, version: String) -> String:
	var lines: Array = [texts.t("feedback_title")] + summary(save, texts, version) + [""]
	for question in ["feedback_liked", "feedback_change", "feedback_stuck"]:
		lines.append(texts.t(question))
		lines.append("")
	return "\n".join(lines)
