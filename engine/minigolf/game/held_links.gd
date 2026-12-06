## Links opened while a hole is being played, kept until the player is done so the round is not
## thrown away.
class_name MinigolfHeldLinks
extends RefCounted

## A link longer than this holds no code the game would read, and is dropped.
const MAX_LINK := MinigolfShareCode.MAX_CODE_CHARS + 64
## Only the latest links are kept.
const MAX_HELD := 4

var _held: Array[String] = []


## `link` to act on now, or "" when `busy` (then it is kept for release(), the oldest dropped past
## MAX_HELD) or when it is longer than MAX_LINK.
func take(link: String, busy: bool) -> String:
	if link == "" or link.length() > MAX_LINK:
		return ""
	if busy:
		if _held.size() >= MAX_HELD:
			_held.pop_front()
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
