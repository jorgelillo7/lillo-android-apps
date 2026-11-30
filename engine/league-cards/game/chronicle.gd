extends RefCounted
## The reporter's chronicle of a finished tournament (it mocks whoever cried most, never praises the
## player), the text sent to the group, and the jornada code: a friend's result plus the squads they
## played, which brings them back as a ghost team in the same week's jornada.

const C := preload("res://game/catalog.gd")

const RANK := {"champion": 6, "runner_up": 5, "semi": 4, "saved": 3, "escaped": 2, "gran_lloron": 1}
const RESULT_NAME := {"champion": "Campeón", "runner_up": "Subcampeón", "semi": "Semifinalista",
	"saved": "Salvado en la repesca", "escaped": "Se libra del llanto", "gran_lloron": "EL GRAN LLORÓN"}
## The web page that opens a jornada code (jorgelillo7.github.io, /j/); the code rides after #.
const JORNADA_LINK := "https://jorgelillo7.github.io/j/#"
const UNIT_CODES := "ABCDEFGHIJKL"
const STAR_CODES := "abcdefghijkl"


## {headline, quote, lines}: the front page. `t` is a finished tournament.
static func front_page(t) -> Dictionary:
	var lloron: String = t.id_with("gran_lloron")
	var champion: String = t.id_with("champion")
	var name: String = t.info(lloron)["name"]
	var quote: String = "" if lloron == t.me else t.line(lloron, "lose")
	var headline := "%s, EL GRAN LLORÓN" % name.to_upper()
	if lloron == t.me:
		headline = "%s, GRAN LLORÓN. SILENCIADO UN AÑO" % name.to_upper()
	var lines := ["Campeón: %s (%s)" % [t.info(champion)["name"], t.info(champion)["house"]]]
	var runner: String = t.id_with("runner_up")
	lines.append("Subcampeón: %s" % t.info(runner)["name"])
	if not t.news.is_empty():
		var n: Dictionary = t.news[t.news.size() - 1]
		lines.append("Clausulazo de %s a %s: %s" % [t.info(n["thief"])["name"], t.info(n["victim"])["name"], n["star"]])
	if t.results.has(t.me) and t.me != champion and t.me != lloron:
		lines.append("%s: %s" % [t.info(t.me)["name"], RESULT_NAME[t.results[t.me]].to_lower()])
	return {"headline": headline, "quote": quote, "lines": lines}


## The text for the group from a front page already made (a line is said only once).
static func share_text(page: Dictionary, code := "") -> String:
	var text := "📰 EL GRAN LLORÓN\n%s\n" % page["headline"]
	if page["quote"] != "":
		text += "\"%s\"\n" % page["quote"]
	for l in page["lines"]:
		text += "%s\n" % l
	text += "#NOALOSCLAUSULAZOS"
	if code != "":
		text += "\n\nMi jornada: %s" % (JORNADA_LINK + code)
	return text


static func encode_squad(squad: Array) -> String:
	var out := ""
	for u in squad:
		if u["star"] != "":
			for k in C.STARS.size():
				if C.STARS[k]["name"] == u["star"]:
					out += STAR_CODES[k]
		else:
			out += UNIT_CODES[C.TYPES.find(u["type"]) * 3 + u["level"]]
	return out


static func decode_squad(text: String) -> Array:
	var squad := []
	for ch in text:
		var s := STAR_CODES.find(ch)
		if s >= 0:
			var star: Dictionary = C.STARS[s]
			squad.append({"type": star["type"], "level": 1, "star": star["name"], "paid": star["value"], "clause": C.clause_of(star["name"])})
			continue
		var u := UNIT_CODES.find(ch)
		if u < 0:
			return []
		var level := u % 3
		var type: String = C.TYPES[u / 3]
		squad.append({"type": type, "level": level, "star": "", "paid": C.COST[type] * int(pow(3, maxi(level - 1, 0))) if level > 0 else 0, "clause": 0})
	return squad


## GL1.<week>.<seat>.<result>.<squads by asalto, dash-joined>.<check>
static func encode(week: int, seat: String, result: String, squads: Array) -> String:
	var parts := PackedStringArray()
	for s in squads:
		parts.append(encode_squad(s))
	var body := "GL1.%d.%s.%s.%s" % [week, seat, result, "-".join(parts)]
	return "%s.%d" % [body, body.hash() % 10000]


## The first jornada code inside `text` (a whole pasted message), or "".
## Every valid jornada code in `text` (a whole copied chat), each once.
static func find_codes(text: String) -> Array:
	var out := []
	var at := text.find("GL1.")
	while at >= 0:
		var end := at
		while end < text.length() and not text[end] in [" ", "\n", "\t", "\r", "\"", "'", ","]:
			end += 1
		var code := text.substr(at, end - at).rstrip(".,;:")
		if not decode(code).is_empty() and not out.has(code):
			out.append(code)
		at = text.find("GL1.", at + 4)
	return out


static func find_code(text: String) -> String:
	var at := text.find("GL1.")
	while at >= 0:
		var end := at
		while end < text.length() and not text[end] in [" ", "\n", "\t", "\r", "\"", "'", ","]:
			end += 1
		var code := text.substr(at, end - at).rstrip(".,;:")
		if not decode(code).is_empty():
			return code
		at = text.find("GL1.", at + 4)
	return ""


## {week, seat, result, squads} or {} when the code is not a valid one.
static func decode(code: String) -> Dictionary:
	var parts := code.strip_edges().split(".")
	if parts.size() != 6 or parts[0] != "GL1":
		return {}
	var body := ".".join(parts.slice(0, 5))
	if str(body.hash() % 10000) != parts[5] or not RANK.has(parts[3]):
		return {}
	if C.real(parts[2]).is_empty():
		return {}
	var squads := []
	for s in parts[4].split("-", false):
		var squad := decode_squad(s)
		if squad.is_empty():
			return {}
		squads.append(squad)
	return {"week": int(parts[1]), "seat": parts[2], "result": parts[3], "squads": squads}


## The jornada's table from the codes kept this week, best result first.
static func table(codes: Dictionary) -> Array:
	var rows := []
	for seat in codes:
		var d := decode(codes[seat])
		if not d.is_empty():
			rows.append({"seat": seat, "result": d["result"], "rank": RANK[d["result"]]})
	rows.sort_custom(func(a, b): return a["rank"] > b["rank"])
	return rows
