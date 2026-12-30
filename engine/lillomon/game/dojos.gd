## The masters: each has a style and a few techniques, and teaches one of them to a creature that
## would not learn it by itself. A creature keeps one taught technique at a time (LillomonMonster.taught).
class_name LillomonDojos
extends RefCounted

## style -> {master (their id on the maps, where `dojo` names the style), teaches [techniques, each in one style only],
##           after (how many stamps open the way to them)}, in the order they are met.
const STYLES := {
	"delante": {"master": "eufrasia", "teaches": ["timbrazo", "soplido", "limadura", "bachazo", "fichar"], "after": 2},
	"aguantar": {"master": "hipolito", "teaches": ["parapeto", "savia", "parrillada", "quitamiedos"], "after": 5},
	"respirar": {"master": "eustaquio", "teaches": ["buche", "sombrajo", "polvareda", "pelusilla"], "after": 7},
	"liarla": {"master": "nela", "teaches": ["chamusquina", "rociada", "enredo", "corral", "abollon"], "after": 9},
}


## The style technique `t` belongs to, "" for one no master teaches.
static func style_of(t: String) -> String:
	for style: String in STYLES:
		if STYLES[style].teaches.has(t):
			return style
	return ""


## The level at which `m`, or a form it still has to grow into, learns `t` by itself; 0 for never.
static func learns_at(m: LillomonMonster, t: String) -> int:
	var form := m.species
	while form != "":
		for known: Array in LillomonBestiary.learns(form):
			if known[0] == t:
				return int(known[1])
		form = LillomonBestiary.next_of(form, m.temperament)
	return 0


## True when a master can teach `t` to `m`: any creature takes any of their techniques but those
## it learns by itself.
static func can_learn(m: LillomonMonster, t: String) -> bool:
	return style_of(t) != "" and learns_at(m, t) == 0


## The place among the techniques `m` uses that a newly taught one takes when `asked` is wanted: that of the
## taught one it uses, the first free one, or `asked`.
static func place_for(m: LillomonMonster, asked: int) -> int:
	var used := m.techniques()
	if m.taught != "" and used.has(m.taught):
		return used.find(m.taught)
	return clampi(asked, 0, used.size() - 1) if used.size() >= LillomonTechniques.KNOWN else used.size()
