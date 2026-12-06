## A run as a code for the group's chat: the day, who played (an id, a name, an avatar, a ball
## with its colour and pattern, a trail and a flag), what it is (the day's round, or a challenge on one hole), the
## day's twist, and per hole the time, the strokes and the ghost, packed, deflated and written in
## URL-safe base64 after "PD1". Version 1 codes (no trail, flag, kind or twist) still decode. A code is untrusted input: decode() checks its length before and
## after inflating, every field's range and that each ghost stays on its hole, and refuses
## anything else.
class_name MinigolfShareCode
extends RefCounted

const PREFIX := "PD1"
const LINK := "https://jorgelillo7.github.io/g/#"
const VERSION := 2
const KIND_DAY := 0
const KIND_CHALLENGE := 1
## The faces a player can pick (MinigolfAvatar.KINDS).
const AVATARS := 12
const NAME_CHARS := 12
const MAX_CODE_CHARS := 12000
const MAX_INFLATED := 32768
## find_codes reads at most this many characters and keeps at most this many codes.
const MAX_SCANNED := MAX_CODE_CHARS * 8
const MAX_CODES := 32
const MAX_TICKS := 60 * 60 * 10
const MAX_STROKES := 99
## How far beyond its hole (metres) a ghost may go: a ball shot off the island at full speed flies
## this far before it falls deep enough to be brought back.
const FLY_MARGIN := 20.0
const BASE64URL := "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-_"


## The code for `run`: {day, id, name, avatar, ball, holes: [{hole (id), ticks, strokes, ghost
## (MinigolfGhost)}]} and, when not 0, trail, flag, kind and twist. A hole's time is kept to ten
## minutes and its strokes to 99.
static func encode(run: Dictionary) -> String:
	var b := PackedByteArray()
	b.resize(9)
	b.encode_u8(0, VERSION)
	b.encode_u32(1, run.day)
	b.encode_u32(5, run.id)
	var name := clean_name(run.name).to_utf8_buffer()
	b.append(name.size())
	b.append_array(name)
	b.append(int(run.avatar))
	b.append(int(run.ball))
	for key in ["trail", "flag", "kind", "twist"]:
		b.append(int(run.get(key, 0)))
	b.append(run.holes.size())
	for h in run.holes:
		b.append(_hole_index(h.hole))
		var at := b.size()
		b.resize(at + 2)
		# Clamped to what decode accepts, so the game's own codes always read back.
		b.encode_u16(at, clampi(h.ticks, 0, MAX_TICKS))
		b.append(clampi(h.strokes, 0, MAX_STROKES))
		b.append_array(h.ghost.encode())
	var packed := b.compress(FileAccess.COMPRESSION_DEFLATE)
	var head := PackedByteArray()
	head.resize(6)
	head.encode_u16(0, b.size())
	head.encode_u32(2, checksum(packed))
	return PREFIX + _to_base64url(head + packed)


static func link(code: String) -> String:
	return LINK + code


## The run in `code` checked against everything this game has, or {} (see decode).
static func read(code: String) -> Dictionary:
	return decode(code, AVATARS, MinigolfPalette.BALLS.size(), MinigolfCosmetics.TRAILS.size(),
		MinigolfCosmetics.FLAGS.size(), MinigolfTwist.count())


## The run in `code`, or {} when anything in it is out of shape. `avatars`, `balls` (colours; a
## ball id also carries its pattern, MinigolfCosmetics), `trails`, `flags` and `twists` are how
## many of each the game has. A challenge holds exactly one hole.
static func decode(code: String, avatars: int, balls: int, trails := 1, flags := 1, twists := 1) -> Dictionary:
	var text := code.strip_edges()
	if not text.begins_with(PREFIX) or text.length() > MAX_CODE_CHARS or text.length() < PREFIX.length() + 8:
		return {}
	var raw := _from_base64url(text.substr(PREFIX.length()))
	if raw.size() < 7:
		return {}
	var expected := raw.decode_u16(0)
	if expected > MAX_INFLATED or expected < 12:
		return {}
	# A code cut short or changed in a chat fails here, before anything is inflated.
	var packed := raw.slice(6)
	if raw.decode_u32(2) != checksum(packed):
		return {}
	var b := packed.decompress_dynamic(MAX_INFLATED, FileAccess.COMPRESSION_DEFLATE)
	if b.size() != expected:
		return {}
	var version := b.decode_u8(0)
	if version != 1 and version != VERSION:
		return {}
	var run := {"day": b.decode_u32(1), "id": b.decode_u32(5)}
	var at := 9
	var name_size := b.decode_u8(at)
	at += 1
	var extra := 4 if version >= 2 else 0
	if name_size == 0 or name_size > NAME_CHARS * 4 or at + name_size + 3 + extra > b.size():
		return {}
	run.name = clean_name(b.slice(at, at + name_size).get_string_from_utf8())
	at += name_size
	run.avatar = b.decode_u8(at)
	run.ball = b.decode_u8(at + 1)
	at += 2
	run.trail = 0
	run.flag = 0
	run.kind = KIND_DAY
	run.twist = 0
	if version >= 2:
		run.trail = b.decode_u8(at)
		run.flag = b.decode_u8(at + 1)
		run.kind = b.decode_u8(at + 2)
		run.twist = b.decode_u8(at + 3)
		at += 4
	var count := b.decode_u8(at)
	at += 1
	if run.avatar >= avatars or not MinigolfCosmetics.ball_known(run.ball, balls) or count < 1 or count > MinigolfDaily.HOLES:
		return {}
	if run.trail >= trails or run.flag >= flags or run.twist >= twists or run.kind > KIND_CHALLENGE:
		return {}
	# A challenge is played on the plain hole, so it never carries a twist.
	if run.kind == KIND_CHALLENGE and (count != 1 or run.twist != MinigolfTwist.NONE):
		return {}
	var all := MinigolfCourses.all_holes()
	run.holes = []
	for i in count:
		if at + 4 > b.size():
			return {}
		var index := b.decode_u8(at)
		if index >= all.size():
			return {}
		# The ghost is checked on the hole as the day's twist laid it out.
		var hole := MinigolfTwist.hole(all[index].id, run.twist)
		var ticks := b.decode_u16(at + 1)
		var strokes := b.decode_u8(at + 3)
		at += 4
		if ticks < 1 or ticks > MAX_TICKS or strokes < 1 or strokes > MAX_STROKES:
			return {}
		var read := MinigolfGhost.decode(b, at)
		if read.is_empty():
			return {}
		var ghost: MinigolfGhost = read.ghost
		at = read.next
		var low := hole.lowest_level() * MinigolfHole.LEVEL - MinigolfSim.FALL_DEPTH - 1.0
		var high := hole.highest_level() * MinigolfHole.LEVEL + 3.0
		if ghost.points.size() > ticks / MinigolfGhost.EVERY + 2 or not ghost.inside(hole.bounds(), low, high, FLY_MARGIN):
			return {}
		run.holes.append({"hole": hole.id, "ticks": ticks, "strokes": strokes, "ghost": ghost})
	if at != b.size():
		return {}
	return run


## The total time of a run in ticks.
static func total(run: Dictionary) -> int:
	var sum := 0
	for h in run.holes:
		sum += h.ticks
	return sum


## Every code inside `text` (a pasted message or a whole chat), each once, in order: at most
## MAX_CODES, read from the first MAX_SCANNED characters, so a hostile link cannot stall the game.
static func find_codes(text: String) -> Array:
	var scanned := text.substr(0, MAX_SCANNED)
	var seen := {}
	var out := []
	var at := scanned.find(PREFIX)
	while at >= 0 and out.size() < MAX_CODES:
		var end := at + PREFIX.length()
		while end < scanned.length() and BASE64URL.contains(scanned[end]):
			end += 1
		var code := scanned.substr(at, end - at)
		if not seen.has(code) and code.length() <= MAX_CODE_CHARS:
			seen[code] = true
			out.append(code)
		at = scanned.find(PREFIX, end)
	return out


## A name as shown: printable characters only, at most NAME_CHARS, never empty. Bidi and
## zero-width controls go too, so a name cannot turn round the text written after it.
static func clean_name(name: String) -> String:
	var out := ""
	for ch in name.strip_edges():
		var c := ch.unicode_at(0)
		if c >= 32 and not _hidden(c) and out.length() < NAME_CHARS:
			out += ch
	out = out.strip_edges()
	return out if out != "" else "?"


## True for DEL, C1 controls, the zero-width space, direction marks (Arabic letter mark, LRM,
## RLM), line and paragraph separators, invisible operators and word joiner, bidi embeddings and
## isolates, the byte-order mark and the replacement character. The zero-width joiner and
## non-joiner stay: emoji sequences and some scripts need them.
static func _hidden(c: int) -> bool:
	return (c >= 0x7F and c <= 0x9F) or c == 0x061C or c == 0x200B or c == 0x200E or c == 0x200F \
		or c == 0x2028 or c == 0x2029 or (c >= 0x202A and c <= 0x202E) or (c >= 0x2060 and c <= 0x2069) \
		or c == 0xFEFF or c == 0xFFFD


## FNV-1a of `bytes`, 32 bits.
static func checksum(bytes: PackedByteArray) -> int:
	var h := 2166136261
	for byte in bytes:
		h = ((h ^ byte) * 16777619) & 0xFFFFFFFF
	return h


static func _hole_index(id: String) -> int:
	var all := MinigolfCourses.all_holes()
	for i in all.size():
		if all[i].id == id:
			return i
	return 0


static func _to_base64url(bytes: PackedByteArray) -> String:
	return Marshalls.raw_to_base64(bytes).replace("+", "-").replace("/", "_").replace("=", "")


static func _from_base64url(text: String) -> PackedByteArray:
	if text.length() % 4 == 1:
		return PackedByteArray()
	for ch in text:
		if not BASE64URL.contains(ch):
			return PackedByteArray()
	var padded := text.replace("-", "+").replace("_", "/")
	while padded.length() % 4 != 0:
		padded += "="
	return Marshalls.base64_to_raw(padded)
