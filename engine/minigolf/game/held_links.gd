## Links opened while a hole is being played, kept until the player is done so the round is not
## thrown away.
class_name MinigolfHeldLinks
extends RefCounted

var _held: Array[String] = []


## `link` to act on now, or "" when `busy`: then it is kept for release().
func take(link: String, busy: bool) -> String:
	if link == "":
		return ""
	if busy:
		_held.append(link)
		return ""
	return link


func has_any() -> bool:
	return not _held.is_empty()


## Every kept link, oldest first, one per line, then forgotten; "" when none is kept.
func release() -> String:
	var text := "\n".join(_held)
	_held.clear()
	return text
