## The places of Coslada and San Fernando, as rows of tiles. One character is one tile:
##   . grass   , tall grass (wild creatures)   T tree   = pavement   - road   ~ dirt path
##   x plaza   w water   r reeds   f fence   R roof   B wall   W window   D door   h hay
##   c crops   s sign   b bench   l lamp   t track   p platform   o flowers   F fountain
##   S statue   C cedar   v olive tree   M sculpture   P playground   q coloured floor   k boardwalk   A poplar
##   a sand   j reeds   e ledge (jumped down only)   H scrap heap   m junk   u drum
##   z the cathedral's floor   Z its wall   V a window in it   y a pillar
##   i raised bank   : a path along it   ^ its earth face   Q stairs   U hedge   O rock   X mailbox
##   $ ripe wheat, a field nobody walks into   # the bank a bridge stands on   @ the foot of a piece of `over`, in the way
##   n a room's floor   N its wall   Y its back wall, face on   g rug   d bed   1-6 furniture
class_name LillomonMaps
extends RefCounted

const WALKABLE := ".,=-~xpoqkaziQng:"
## A raised bank: left only southwards, by dropping off its face, or by its stairs.
const BANK := "i"
## A path along the top of a bank.
const BANK_PATH := ":"
## Everything that is the top of a bank.
const RAISED := "i:"
const STAIRS := "Q"
const WATER := "w"
## How near, in tiles, a creature that shows itself once lets the player come.
const SIGHT_NEAR := 3
## A ledge: stepped onto only from above, and jumped down in the same stride.
const LEDGE := "e"
## The level of the champion's team at home: over the highest a player's creature reaches.
const CHAMPION_LEVEL := 60
## How many of the six the champion keeps after the Last Stage are fought before he has the team healed.
const OLD_ONES_REST := 3
## Where a new game begins, by the bed at home, with the player's mother next to it until there is a
## first lillomon; and where the player arrives at the farm from there, at Aunt Tere's feet.
const OPENING_MAP := "casa"
const OPENING := Vector2i(7, 3)
const MOTHER_AT := Vector2i(6, 3)
const FARM_ARRIVAL := Vector2i(14, 5)
const START_MAP := "granja"
## The player's doorstep, and the map it is on.
const HOME := ["valleaguado", Vector2i(3, 5)]
const START := Vector2i(11, 12)
## One step in tall grass in this many meets a wild creature.
const ENCOUNTER_ONE_IN := 7

## One cast in this many gets a bite, where there is something to fish.
const BITE_ONE_IN := 2
## One meeting in this many is with the map's rare creature.
const RARE_ONE_IN := 20
## The level a scout asks for: [with no stamps, more for each one], never over where the kind is met.
const SCOUT_LEVEL := [4, 4]
## Steps in tall grass after a fight on which nothing comes out.
const CALM_STEPS := 3
## The hours, from the first to before the second, when creatures of the night come out.
const NIGHT := [20, 6]
## The walls of a room and of the cathedral: a map closed by them is the inside of a building.
const INSIDE_WALLS := "NZ"

## id -> {tune (what plays there), scene (the picture of assets/battle behind its fights), rows, exits [{at, to, land}], signs [{at, text}],
##        npcs [{id, at, actor, facing; optional: name and says (text keys, the id when absent),
##               vet (heals), shop [items sold], team [[species, level]] (fights once), gives (item won from them),
##               pays (the share of the usual coins and experience they are worth, 1 when absent: a trainer
##               added to a road already in balance),
##               stamp (the stamp won from them), needs [ids to beat first],
##               walks (the far end of a straight beat they walk from `at` and back)}],
##        finds (optional) [{id, at, item; optional: gives {item: how many} when it is more than
##               one of `item`, text (what is said on taking it)}]: a thing lying on the ground,
##               taken once (FOUND + id),
##        closed (optional, true): a room with no air: breath does not come back by walking, and its
##               obstacles go back to their places when it is left before it has been crossed,
##        crossed (with closed): the map on its far side; reaching it keeps the room open for good,
##        a leader's `harder` {difficulty: {levels, ace}, team (optional)} makes its first fight
##        harder on those difficulties only (see Game.challenge_team); what is fought again is `team`,
##        an npc with `dojo` is the master of that style (LillomonDojos): once beaten, they teach;
##        an npc with `grade` fights as a leader does (see Game.challenge_team) and gives no stamp; a
##        member of a `team` may carry, third, the techniques planned for it,
##        an npc with `partner` fights beside that other one of the map, who carries `sides_with`: one
##        fight, the team taking `turns` (who calls each member out, by its place), under `figure`
##        (the picture of both), and gives with the stamp a `keepsake` that does nothing; `instead` {id of `needs`: [flags]} lets any of those flags stand for
##        beating that one,
##        an obstacle with `item` is opened by the key the player holds under that name, not by a creature,
##        where `rides` is true a building stands on the ground beside it, not on grass;
##        an exit with `after` opens once that trainer is beaten, one with `flag` once the game holds that flag; one with `late` joins two ends of the
##        Way that nobody could walk between before (see LillomonAtlas.known);
##        an npc with `stage` is one of the Last Stage, met in that order and fought as written:
##        losing to one clears the run; `heals` has the team healed once they are beaten; `final` ends the Way;
##        an npc with `court` is spoken to in a way of their own (see Game._javi);
##        an npc with `scout` asks to be shown a creature a day (see Game._scout);
##        `deal` is somebody's part in the deals of the park (see Game._deal_word); `from` names a flag
##        without which they are not there, `until` one with which they are gone, unless `back`'s is set too;
##        `with` may name a `flag` instead of a `stamp`; a map with `sky` "night" is
##        always lit and lived in as by night; a trainer with `boss` fights before a backdrop
##        obstacles (optional) [{id, at, kind, elements, rank, techniques (optional: only these open it)}]: something in the way that a learnt
##               technique of one of `elements` opens for good (OPENED + id), from a creature that
##               has reached the strength `rank` (0 the first),
##        pictures {"x,y" of a building's top left tile -> its picture, when not the map's usual},
##        over (optional): pictures of assets/buildings/ over the heads of the walkers, seen through while they
##               hide the player. [{at (its top left tile), picture, tiles (how many it covers, repeating)}] hangs
##               over everybody, like a bridge; [{foot (its bottom left tile), picture, centred (true: on that
##               tile)}] stands among them, like a gate: its openings are walked, `@` is where it is in the way;
##               [{floor (its top left tile), picture, tiles}] lies on the ground under everybody, like a mosaic,
##        wild [species], night [species that only come out at night], rare (species, "" for none),
##        levels [min, max],
##        dry (optional, true): its grass is a summer meadow's, or "gold", a burnt slope's, around (optional, "scrub"): bushes of broom past its
##               edge instead of woods, paving (optional): the pattern of assets/tiles/ laid on its squares,
##        view (optional) [column, tiles]: from that column west a tall screen looks so many tiles further to the left,
##        looks (optional) {letter: picture of assets/objects/}: what that letter is drawn as there; "^" takes a sheet of
##               faces (see LillomonTiles.face_piece),
##        lights (optional) [{at (the middle, in tiles and parts of one), wide (tiles), tint}]: a coloured glow once it is dark,
##        lookout (optional): the tiles the screen climbs over the top of the map for whoever stands at its first rows,
##        lair (optional: the ground creatures come out of, tall grass when absent),
##        one_in (optional: one step in this many on that ground meets one, ENCOUNTER_ONE_IN when absent)}
## A road that is not open yet has no exit: a guard stands at its end.
## The start of the flag a save keeps for each thing found.
const FOUND := "found_"
## The start of the flag a save keeps for each obstacle opened.
const OPENED := "opened_"
## The start of the flag a save keeps for each closed room it has crossed.
const CROSSED := "crossed_"
const MAPS := {
	"granja": {
		"tune": "campo", "scene": "campo", "town": "Coslada",
		"rows": [
			"TTTTTTTTTTTTTTTTTTTT",
			"T.ocuuuuu..RRRRR.hhT",
			"TT.cmmMmm..RRRRR.h.T",
			"T..cuuuuu.XBWDWB.hoT",
			"T.o.....~~~~~~.o...T",
			"T.ffffff.o~~.U.o.o.T",
			"T.fh..hf..~~.UoOo..T",
			"T.fG...~~~~~..oo.b.T",
			"T.ffffff..~~.....,.T",
			"T......wwr~~..,,,,.T",
			"T.h.h.wwww~~.,,,,,TT",
			"T..o..rwwr~~..,,,,.T",
			"TT.o.O...~~~~.o.,..T",
			"TTTTTTTTTT~~TTTTTTTT",
		],
		"exits": [{"at": [10, 13], "to": "humedal", "land": [10, 1]}, {"at": [11, 13], "to": "humedal", "land": [11, 1]}],
		"npcs": [
			{"id": "tere", "at": [14, 4], "actor": "tere", "facing": "down"},
			{"id": "pastor", "at": [5, 10], "actor": "pastor", "facing": "right"},
		],
		"signs": [], "pictures": {}, "looks": {"M": "espantapajaros", "u": "lechugas", "m": "tomateras", "G": "cabras"},
		"wild": ["liebarro", "cardillo", "latacol"], "night": [], "rare": "chivasco", "levels": [3, 5],
	},
	"humedal": {
		"tune": "campo", "scene": "pinar", "town": "Coslada",
		"rows": [
			"TaaTTTTTTTaaTTT@@@@@TT",
			"TaaT.o.,,.aaso,,,,,a.T",
			"TaaT,,,,..aa..,,,,,a.T",
			"TaaT,,,..oaa.bC,,.sa.T",
			"TaaaoM..aaaaaaaaaaaaaa",
			"Taaaaaaaaaaaaaaaaaaaaa",
			"Taa.HHHHHPkks.HHHHHa.T",
			"Taa.HwwwwwkkwwRRR..a.T",
			"Taa.wwGwwwkkkwBWBw.a.T",
			"Taa.wSwwwwkkkkkkkkkaaT",
			"Taa.wwwwwwkkwwywww.a.T",
			"Taar.wwFwkkkwwwGw..a.T",
			"TaaT..www.kk.www..Ca.T",
			"TaaT.HHHHHkk.HHHHH.a.T",
			"---T,,,...aaaaaaaaaa.T",
			"---aaaaaaaaaa.A.A.A..T",
			"T,,,,,o..aa....,,,,,.T",
			"T,,,,..d.aa.,A,E,A,,.T",
			"T.,,.o..baa.,,,,,,,,.T",
			"T..oC...r..o,A,A,A,,.T",
			"T...................,T",
			"TTTTTTTTTTTTTTTTTTTTTT",
		],
		"exits": [{"at": [10, 0], "to": "granja", "land": [10, 12]}, {"at": [11, 0], "to": "granja", "land": [11, 12]}, {"at": [1, 0], "to": "puerto", "land": [11, 19]}, {"at": [2, 0], "to": "puerto", "land": [12, 19]},
			{"at": [0, 14], "to": "ambroz", "land": [32, 20], "stamp": "barrio", "notice": "road_needs_ring", "late": true}, {"at": [0, 15], "to": "ambroz", "land": [32, 21], "stamp": "barrio", "notice": "road_needs_ring", "late": true},
			{"at": [21, 4], "to": "elcerro", "land": [1, 11], "stamp": "pano", "notice": "road_needs_pano", "late": true}, {"at": [21, 5], "to": "elcerro", "land": [1, 12], "stamp": "pano", "notice": "road_needs_pano", "late": true}],
		"npcs": [
			{"id": "abuelo", "at": [12, 3], "actor": "abuelo", "facing": "left"},
			{"id": "pajarera", "at": [12, 8], "actor": "pajarera", "facing": "right"},
			{"id": "corredor", "at": [4, 15], "walks": [8, 15], "actor": "corredor", "facing": "right"},
			{"id": "pescador", "at": [9, 11], "actor": "pescador", "facing": "left", "team": [["ciguin", 4], ["latacol", 3]], "gives": "pipas"},
			{"id": "guardia_vicalvaro", "at": [1, 13], "actor": "guardia", "facing": "down", "name": "guardia", "says": "guardia_vicalvaro", "with": {"stamp": "barrio", "says": "guardia_vicalvaro_abierta"}},
			{"id": "pinera", "at": [11, 17], "actor": "exploradora", "facing": "right", "team": [["cardillo", 3], ["latacol", 3]], "pays": 0.1, "gives": "pipas"},
			{"id": "nino_prismaticos", "at": [18, 8], "actor": "nino", "facing": "left", "name": "nino", "says": "nino_prismaticos"},
			{"id": "cometa", "at": [7, 4], "actor": "patinadora", "facing": "down", "team": [["ciguin", 3], ["liebarro", 4]], "pays": 0.1, "gives": "pipas"},
		],
		"finds": [{"id": "find_humedal", "at": [4, 18], "item": "cantimplora"}],
		"signs": [{"at": [12, 1], "text": "sign_humedal"}, {"at": [12, 6], "text": "sign_esparragal"}, {"at": [18, 3], "text": "sign_naturalario"},
			{"at": [9, 6], "text": "look_nido"}, {"at": [15, 8], "text": "look_observatorio"}, {"at": [15, 17], "text": "look_cometa"}, {"at": [5, 4], "text": "look_porteria"}], "pictures": {"14,7": "observatorio_aves_3"},
		"over": [{"floor": [2, 5], "picture": "orilla_humedal"}, {"foot": [15, 0], "picture": "naturalario"}], "lookout": 3,
		"looks": {"A": "pino_carrasco", "T": "pino_carrasco_bajo", "C": "tamarisco", "M": "porteria_vieja", "H": "carrizo", "P": "nido_ciguena", "G": "isla_juncos", "S": "garza_real", "y": "patos_laguna", "F": "fochas", "d": "mesa_picnic", "E": "pino_cometa"}, "dry": true, "rides": true, "gravel": true, "around": "pines",
		"wild": ["ciguin", "liebarro", "latacol"], "night": ["nocturcio"], "rare": "lucerna", "levels": [5, 7],
	},
	"puerto": {
		"tune": "barrio", "scene": "barrio", "town": "Coslada",
		"rows": [
			"TTTTTTTTTTTTTTTTTTTTTTTT",
			"T.RRRRRR.RRRRRR.RRRRRR.T",
			"T.RRRRRR.RRRRRR.RRRRRR.T",
			"T.BWWDWB.BWWDWB.BWWDWB.T",
			"To.X.a.o.X..a.l...Xas..T",
			"T======================T",
			"T---H-----y-------------",
			"T-----------------------",
			"T===============C=======",
			"Taaaaaaaaaaaaaaaaaaaaaaa",
			"TUU.xxxxxxaaaURRRRRRRR.T",
			"T.jwwwwjxxaaaURRRRRRRR.T",
			"T.wwFwwwxxaaa.RRRRRRRR.T",
			"T.wwwwMwxxaaa.BBBBBBBB.T",
			"T.jwwwwjxxaaao.b..l.b..T",
			"T.RRR.xxxxaaaaaaaaaaaa.T",
			"T.BBB.o.b.aaa..S..S..S.T",
			"T......o..aaa..o.o..o..T",
			"tttttttttttkkttttttttttt",
			"tttttttttttkkttttttttttt",
			"TTTTTTTTTTTaaTTTTTTTTTTT",
		],
		"exits": [{"at": [11, 20], "to": "humedal", "land": [1, 1]}, {"at": [12, 20], "to": "humedal", "land": [2, 1]}, {"at": [23, 6], "to": "casco", "land": [1, 11]}, {"at": [23, 7], "to": "casco", "land": [1, 12]}, {"at": [23, 8], "to": "casco", "land": [1, 13]}, {"at": [23, 9], "to": "casco", "land": [1, 14]}],
		"npcs": [
			{"id": "adela", "at": [9, 14], "actor": "adela", "facing": "down", "grade": true, "gives": "bocata", "team": [["raposin", 11], ["juncalin", 12], ["sisillo", 12, ["rafaga", "zancadilla", "picotazo"]], ["patty", 12, ["embestida", "amago"]]]},
			{"id": "vecina_puerto", "at": [10, 4], "actor": "vecina", "facing": "down", "name": "vecina", "says": "vecina_puerto"},
			{"id": "jubilado_puerto", "at": [5, 16], "actor": "jubilado", "facing": "right", "name": "jubilado", "says": "jubilado_puerto"},
			{"id": "repartidor", "at": [13, 5], "actor": "obrero", "facing": "up", "walks": [20, 5]},
			{"id": "nina_fuente", "at": [8, 14], "actor": "chavala", "facing": "left", "name": "nina"},
			{"id": "corredor_puerto", "at": [20, 15], "actor": "corredor", "facing": "left", "team": [["ciguin", 5], ["liebarro", 5]], "gives": "pipas"},
			{"id": "petanca", "at": [7, 17], "actor": "pescador", "facing": "left", "team": [["latacol", 5], ["liebarro", 6]], "pays": 0.1, "gives": "bocata"},
			{"id": "ciclista_puerto", "at": [17, 15], "actor": "ciclista", "facing": "up", "team": [["ciguin", 5], ["patuco", 5]], "pays": 0.1, "gives": "pipas"},
		],
		"finds": [{"id": "find_puerto", "at": [3, 17], "item": "bocata"}],
		"signs": [{"at": [20, 4], "text": "sign_puerto"}], "pictures": {"2,1": "bloque_puerto_6", "9,1": "bloque_puerto2_6", "16,1": "bloque_puerto3_6", "14,10": "velodromo_8", "2,15": "olivo_anillo_3"},
		"looks": {"F": "chorro", "M": "patos_lago", "S": "macetero_cubo", "H": "coche_rojo", "y": "coche_blanco", "C": "parada_bus"},
		"wild": [], "night": [], "rare": "", "levels": [0, 0],
	},
	"casco": {
		"tune": "barrio", "scene": "barrio", "town": "Coslada",
		"rows": [
			"TTTTTTTTTTTTTTTTTTTTTTTTTT",
			"TRRRRR.RRRRRRRURRRRURRRR.T",
			"TRRRRR.RRRRRRRURRRRURRRR.T",
			"TBWDWB.BWWDWWBUBWDBUBWDB.T",
			"TxsxXlxxsxxxxxlxxxxlxxxXxT",
			"TxxxxxxxxxxxxxxxxxxxxxxxxT",
			"TxbxxSxxxxxxxxxxxSxxPxxbxT",
			"TxxxxxxxxxxxxxxxxxxxxxxxxT",
			"TxbxxSxxxxxxxxxxxSxxxxxbxT",
			"TxxlxxxxxxxxxxxxxxxxxxxxlT",
			"==========================",
			"--------------------------",
			"------H-----------y-------",
			"====================C=====",
			"aaaaaaaaaaaaaaaaaaaaaaaaaa",
			"TToaaaaaaaaaaaaaaaaaaaaaoT",
			"T.RRRRRR.aa..RRRRRRR.aa..T",
			"T.RRRRRR.aa..RRRRRRR.aa..T",
			"T.RRRRRR.aasURRRRRRR.aa.oT",
			"T.BWWDWB.aa.lBWWDWWBlaaUUT",
			"T.oaaaaaaaaaaaaaaaaaaaaobT",
			"TppppppppppppppppppppppppT",
			"tttttttttttttttttttttttttt",
			"tttttttttttttttttttttttttt",
			"TffffffffffffffffffffffffT",
			"TTTTTTTTTTTTTTTTTTTTTTTTTT",
		],
		"exits": [{"at": [0, 10], "to": "puerto", "land": [22, 5]}, {"at": [0, 11], "to": "puerto", "land": [22, 6]}, {"at": [0, 12], "to": "puerto", "land": [22, 7]}, {"at": [0, 13], "to": "puerto", "land": [22, 8]}, {"at": [0, 14], "to": "puerto", "land": [22, 9]}, {"at": [25, 10], "to": "valleaguado", "land": [1, 5]}, {"at": [25, 11], "to": "valleaguado", "land": [1, 6]}, {"at": [25, 12], "to": "valleaguado", "land": [1, 7]}, {"at": [25, 13], "to": "valleaguado", "land": [1, 8]}, {"at": [25, 14], "to": "valleaguado", "land": [1, 9]}, {"at": [3, 3], "to": "luisin", "land": [5, 6]}],
		"npcs": [
			{"id": "bruno", "at": [19, 7], "actor": "bruno", "facing": "down", "grade": true, "gives": "tortilla", "team": [["muellin", 10], ["yesin", 11, ["pedrada", "destello", "guardia"]], ["nocturcio", 11], ["lagarroca", 12, ["pedrada", "fichar", "guardia"]]]},
			{"id": "vet_casco", "at": [22, 4], "actor": "vet", "facing": "down", "name": "vet", "vet": true},
			{"id": "tendero_casco", "at": [17, 4], "actor": "tendero", "facing": "down", "name": "tendero", "shop": ["pipas", "chupete", "bocata", "cantimplora"]},
			{"id": "funcionario", "at": [11, 4], "actor": "funcionario", "facing": "down", "with": {"flag": "league_champion", "says": "funcionario_campeon"}},
			{"id": "revisor", "at": [9, 21], "actor": "revisor", "facing": "up", "team": [["lucerna", 6], ["chivasco", 6]], "gives": "bocata"},
			{"id": "viajera", "at": [14, 20], "actor": "joven", "facing": "down"},
			{"id": "peregrino", "at": [10, 17], "actor": "peregrino", "facing": "right"},
			{"id": "jubilado_casco", "at": [12, 17], "actor": "abuelo", "facing": "left", "name": "jubilado", "says": "jubilado_casco"},
			{"id": "manu", "at": [7, 8], "actor": "manu", "facing": "down", "scout": true},
			{"id": "musico", "at": [12, 7], "actor": "aprendiz", "facing": "down", "team": [["ciguin", 6], ["chispin", 6]], "pays": 0.1, "gives": "bocata"},
			{"id": "repartidor_casco", "at": [8, 14], "actor": "ciclista", "facing": "down", "team": [["liebarro", 6], ["ciguin", 6]], "pays": 0.1, "gives": "pipas"},
		],
		"finds": [{"id": "find_casco", "at": [23, 21], "item": "palomitas"}],
		"signs": [{"at": [11, 18], "text": "sign_incidents"}, {"at": [16, 19], "text": "sign_central"}, {"at": [2, 4], "text": "sign_luisin"}, {"at": [8, 4], "text": "sign_plaza"}], "pictures": {"1,1": "soportal_5", "7,1": "ayuntamiento_coslada_7", "15,1": "soportal_tienda_4", "20,1": "soportal_vet_4", "2,16": "iglesia_sanpedro_6", "13,16": "estacion_central_7"},
		"looks": {"P": "castillo_madera", "S": "macetero_cubo", "H": "coche_rojo", "y": "coche_blanco", "C": "parada_bus"}, "paving": "losas",
		"wild": [], "night": [], "rare": "", "levels": [0, 0],
	},
	"valleaguado": {
		"tune": "barrio", "scene": "barrio", "town": "Coslada",
		"rows": [
			"TTTTTTTTTTTTTTTTTTTTaaTTTTTTTTTT",
			"T.RRRR.RRRR.RRRRRR..aa.RRRRRRR.T",
			"T.RRRR.RRRR.RRRRRR..aa.RRRRRRR.T",
			"T.BWDB.BWDB.BBBBBB..aasBWWDWWB.T",
			"T.oaaX.o.aX.U.a.o.U.aa.oU.a.Uo.T",
			"================================",
			"---xxxx-----y-------------H-----",
			"---x@@x-------------------------",
			"=======s=========C==============",
			"aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa",
			"T.UUUUUU.l..xkkxxx.l.o.UUUUUUU.T",
			"T........jwwFkkwwwj....o.......T",
			"T.RRRRRR.wwwwkkwFww.qqqRRRRRRR.T",
			"T.RRRRRR.RRRwkkwwww.qPqRRRRRRR.T",
			"T.BWDWWB.BBBwkkwSwj.qqqBWWDWWB.T",
			"T.oaaasa.jwwwkkwwj..sqq..aaa.o.T",
			"T..aaaaaaaaaaaaaaaaaaaaaaaaa...T",
			"T.UU.oUU..UU..aa.UU.oUU..UU....T",
			"TTTTTTTTTTTTTTaaTTTTTTTTTTTTTTTT",
		],
		"exits": [{"at": [0, 5], "to": "casco", "land": [24, 10]}, {"at": [0, 6], "to": "casco", "land": [24, 11]}, {"at": [0, 7], "to": "casco", "land": [24, 12]}, {"at": [0, 8], "to": "casco", "land": [24, 13]}, {"at": [0, 9], "to": "casco", "land": [24, 14]}, {"at": [20, 0], "to": "estacion", "land": [10, 17]}, {"at": [21, 0], "to": "estacion", "land": [11, 17]}, {"at": [4, 3], "to": "casa", "land": [4, 6]}, {"at": [14, 18], "to": "elcerro", "land": [12, 1]}, {"at": [15, 18], "to": "elcerro", "land": [13, 1]},
			{"at": [31, 5], "to": "canada", "land": [1, 6]}, {"at": [31, 6], "to": "canada", "land": [1, 6]}, {"at": [31, 7], "to": "canada", "land": [1, 7]}, {"at": [31, 8], "to": "canada", "land": [1, 7]}, {"at": [31, 9], "to": "canada", "land": [1, 7]}],
		"npcs": [
			{"id": "emma", "at": [19, 12], "actor": "emma", "facing": "left", "grade": true, "gives": "bocata", "team": [["taludin", 10, ["calambre", "zancadilla", "picotazo"]], ["lucerna", 11], ["chatarraca", 11], ["chispin", 12, ["calambre", "fichar", "brio"]]]},
			{"id": "madre", "at": [3, 4], "actor": "madre", "facing": "down"},
			{"id": "nina", "at": [20, 14], "actor": "nina", "facing": "right"},
			{"id": "vecino", "at": [18, 10], "actor": "vecino", "facing": "down"},
			{"id": "jubilado", "at": [2, 9], "actor": "jubilado", "facing": "right"},
			{"id": "vecina", "at": [21, 11], "actor": "senora", "facing": "left"},
			{"id": "suplente", "at": [14, 4], "actor": "suplente", "facing": "up"},
			{"id": "patinadora", "at": [10, 10], "actor": "patinadora", "facing": "up", "team": [["nocturcio", 7], ["liebarro", 8]], "gives": "cantimplora"},
			{"id": "patos", "at": [8, 15], "actor": "hortelana", "facing": "right", "team": [["patuco", 6], ["patuco", 7]], "pays": 0.1, "gives": "bocata"},
			{"id": "cinefila", "at": [24, 15], "actor": "aprendiza", "facing": "down", "team": [["lucerna", 8], ["nocturcio", 7]], "pays": 0.1, "gives": "pipas"},
		],
		"finds": [{"id": "find_valleaguado", "at": [29, 16], "item": "pipas"}],
		"signs": [{"at": [20, 15], "text": "sign_centro"}, {"at": [6, 15], "text": "sign_biblioteca"}, {"at": [22, 3], "text": "sign_poli"}, {"at": [7, 8], "text": "sign_mujer"}], "pictures": {"2,1": "torre_ladrillo_4", "7,1": "torres_gemelas_4", "9,13": "grada_lago_3", "12,1": "court_6", "23,1": "poli_7", "2,12": "biblioteca_lago_6", "23,12": "rambla_7"},
		"looks": {"F": "chorro", "S": "patos_lago", "H": "coche_rojo", "y": "coche_blanco", "C": "parada_bus"},
		"over": [{"floor": [1, 5], "picture": "rotonda_mujer"}, {"foot": [4, 7], "picture": "mujer_coslada"}, {"at": [-2, -11], "picture": "puente_tren", "tiles": [3, 43]}, {"at": [12.875, 10], "picture": "baranda_lago", "tiles": [0.25, 5.5]}, {"at": [14.875, 10], "picture": "baranda_lago", "tiles": [0.25, 5.5]}],
		"wild": [], "night": [], "rare": "", "levels": [0, 0],
	},
	"elcerro": {
		"tune": "campo", "scene": "campo", "town": "Coslada",
		"rows": [
			"TTTTTTTTTTTTaaTTTTTTTTTTTT",
			"T..o.....r..aa.ffffffffffT",
			"T.iiiCiii...aa.f@@@@@@..fT",
			"T.iC:b:iC...aa.f@@@@@@.SfT",
			"T.iiiiiii..oaa.f@@@@@@..fT",
			"T.^^^Q^^^...aa.f@@@@@@..fT",
			"Tiiiiiiiiii.aa.f........fT",
			"TiCiiiiiCii.aa.f.H.oH.H.fT",
			"T^^^^^^Q^^^.aasfff..fffffT",
			"T^^^^^^Q^^^.aa....aa..C..T",
			"T.C....a..C.aa....aa...C.T",
			"aaaaaaaaaaaaaaaaaaaaaaaaaT",
			"aaaaaaaaaaaaaaaaaaaaaaaaaT",
			"T..s.o..b.C.aa.........C.T",
			"T.C,,,C,,...aa.lRRRRRR...T",
			"T,,,,,,,,,C.aa..RRRRRR.b.T",
			"T.C,,,C,,...aaaaBBBBBBs..T",
			"T,,,,,,,,,C.aaaaaaaaaaaa.T",
			"T.C...C.o..r..o..r..o..C.T",
			"TTTTTTTTTTTTTTTTTTTTTTTTTT",
		],
		"exits": [{"at": [12, 0], "to": "valleaguado", "land": [14, 17]}, {"at": [13, 0], "to": "valleaguado", "land": [15, 17]},
			{"at": [0, 11], "to": "humedal", "land": [20, 4], "stamp": "pano", "notice": "road_needs_pano"}, {"at": [0, 12], "to": "humedal", "land": [20, 5], "stamp": "pano", "notice": "road_needs_pano"}],
		"npcs": [
			{"id": "guardia_cerro", "at": [11, 3], "actor": "guardia", "facing": "right", "name": "guardia", "says": "guardia_cerro"},
			{"id": "nadador_cerro", "at": [20, 9], "actor": "remero", "facing": "left", "team": [["patuco", 8], ["barbillo", 8]], "pays": 0.1, "gives": "cantimplora"},
			{"id": "pinonera", "at": [4, 13], "actor": "hortelana", "facing": "up", "team": [["cardillo", 7], ["chatarraca", 8]], "pays": 0.1, "gives": "pipas"},
			{"id": "vecina_cerro", "at": [6, 3], "actor": "senora", "facing": "down", "name": "vecina", "says": "vecina_cerro"},
			{"id": "nino_cerro", "at": [15, 16], "actor": "nino", "facing": "right", "name": "nino", "says": "nino_cerro"},
		],
		"finds": [{"id": "find_elcerro", "at": [16, 6], "item": "pipas", "gives": {"pipas": 2, "chupete": 1}, "text": "found_elcerro"}],
		"signs": [{"at": [3, 13], "text": "sign_elcerro"}, {"at": [14, 8], "text": "sign_piscina"}, {"at": [22, 16], "text": "sign_campo_cerro"}], "pictures": {"16,14": "court_6"},
		"looks": {"C": "pino", "^": "talud_ocre", "S": "silla_socorrista", "H": "sombrilla"}, "dry": true,
		"over": [{"floor": [16, 2], "picture": "piscina"}],
		"wild": ["chatarraca", "cardillo", "liebarro"], "night": ["nocturcio"], "rare": "vencejin", "levels": [6, 8],
	},
	"estacion": {
		"tune": "barrio", "scene": "estacion", "town": "Coslada",
		"rows": [
			"TTTTTTTTTTTTTTTTTTTTTT",
			"TffffffffffffffffffffT",
			"tttttttttttttttttttttt",
			"tttttttttttttttttttttt",
			"Tppppppppppppppppppppp",
			"T.RRRRRRRRR.RRRRR.xx.T",
			"T.RRRRRRRRR.RRRRR.xx.T",
			"T.BWWWDWWWB.BWDWB.xx.T",
			"TxxxxxxxxxxxxxxxxxxxxT",
			"T.lo..b..aaa..b.oUl..T",
			"T.oC.....aaaaaaaaaaaaa",
			"TT...b...aaaaaaaaaaaaa",
			"T.o......aaa.....o..oT",
			"T.RRRRRR.aaa.RRRRRR..T",
			"T.RRRRRR.aaa.RRRRRR..T",
			"T.BWDWWB.aaa.BWDWDB..T",
			"T.o.aaaaaaaaaaaa..bl.T",
			"T..oUUUUUUaaUUUUUU.o.T",
			"TTTTTTTTTTaaTTTTTTTTTT",
		],
		"exits": [{"at": [10, 18], "to": "valleaguado", "land": [20, 1]}, {"at": [11, 18], "to": "valleaguado", "land": [21, 1]}, {"at": [21, 10], "to": "canada", "land": [11, 1]}, {"at": [21, 11], "to": "canada", "land": [12, 1]}, {"at": [21, 4], "to": "berrocales", "land": [1, 13], "stamp": "cantil", "notice": "road_needs_cantil"}],
		"npcs": [
			{"id": "vecina_estacion", "at": [5, 9], "actor": "vecina", "facing": "right", "name": "vecina", "says": "vecina_estacion"},
			{"id": "taquillera", "at": [8, 8], "actor": "tendera", "facing": "down", "grows": "lost"},
			{"id": "mochilero", "at": [12, 11], "actor": "chaval", "facing": "down", "walks": [19, 11]},
			{"id": "jubilado_estacion", "at": [3, 11], "actor": "abuelo", "facing": "right", "name": "jubilado"},
			{"id": "viajero", "at": [16, 9], "actor": "viajero", "facing": "down", "team": [["lucerna", 8], ["chivasco", 8]], "gives": "bocata"},
			{"id": "mozo_nave", "at": [8, 12], "actor": "chatarrero", "facing": "right", "team": [["muellin", 8], ["latacol", 7]], "pays": 0.1, "gives": "bocata"},
			{"id": "jardinera_estacion", "at": [19, 14], "actor": "hortelana", "facing": "down", "team": [["cardillo", 8], ["latacol", 8]], "pays": 0.1, "gives": "bocata"},
			{"id": "gabriel", "at": [7, 10], "actor": "gabriel", "facing": "down", "grade": true, "gives": "cantimplora", "team": [["patuco", 11, ["chorro", "rafaga", "zancadilla"]], ["barbillo", 12], ["garabato", 10], ["cangrillo", 12, ["chorro", "rociada", "guardia"]]]},
		],
		"finds": [{"id": "find_estacion", "at": [1, 8], "item": "bocata"}],
		"signs": [{"at": [6, 7], "text": "sign_estacion"}], "pictures": {"2,5": "estacion_sanfernando_9", "12,5": "estacion_vieja_5", "2,13": "nave_6", "13,13": "adosados_6"},
		"looks": {"C": "parada_bus"},
		"wild": [], "night": [], "rare": "", "levels": [0, 0],
	},
	"canada": {
		"tune": "campo", "scene": "campo", "town": "Coslada",
		"rows": [
			"TTTTTTTTTTaaaaTTTTTTTTTTTTTTTT",
			"TRRRRRRU..aaaa.oRRRRURRRR...UT",
			"TRRRRRR.v.aaaa..RRRRURRRR.,UTT",
			"TBWDWWB..Oaaaao.BWDBUBWDB,,,TT",
			"T=======l.aaaayUb====l====,,.T",
			"To.b.U.o..aaaa..o..U.b.o..,,.T",
			"aaaaaaaaaaaaaaaaaaaaaaaaaaaaaa",
			"aaaaaaaaaaaaaaaaaaaaaaaaaaaaaa",
			"T..o.O..s.aaaa.=.oU....b.oaa.T",
			"T,,,,,.v..aaaaM=l.........aaTT",
			"T,,,,,,,..aaaa.=UUUUUUUUU.aaoT",
			"T,,,,,,.O.aHaa.=UUUUUUUUUoaa.T",
			"T.,,,,,,,.aaaa.=URRRRRRRR.aaTT",
			"Tv..,,,.o.aaaa.=URRRRRRRRoaa.T",
			"T..jwwj...aaaa.=.BWWWDWWB.aaoT",
			"T.jwwwwj..aaHa.xsxxxxxxx@xaaTT",
			"T.rwwwwj..aHaa.xxxxxxxxxxxaa.T",
			"T...jwwj.Maaaa.lxdbdxdbdxlaavT",
			"T.O..o.v..aaaa.U.o.r.o.U.r.oTT",
			"TTTTTTTTTTaaaaTTTTTTTTTTTTTTTT",
		],
		"exits": [{"at": [0, 6], "to": "valleaguado", "land": [30, 6]}, {"at": [0, 7], "to": "valleaguado", "land": [30, 7]}, {"at": [10, 0], "to": "estacion", "land": [20, 10]}, {"at": [11, 0], "to": "estacion", "land": [20, 10]}, {"at": [12, 0], "to": "estacion", "land": [20, 11]}, {"at": [13, 0], "to": "estacion", "land": [20, 11]},
			{"at": [29, 6], "to": "realsitio", "land": [1, 10]}, {"at": [29, 7], "to": "realsitio", "land": [1, 11]}],
		"npcs": [
			{"id": "entrenador_1", "at": [9, 5], "actor": "ciclista", "facing": "down", "team": [["liebarro", 7], ["ciguin", 8]], "gives": "bocata"},
			{"id": "celadora", "at": [21, 15], "actor": "celadora", "facing": "down", "name": "celadora", "says": "celadora"},
			{"id": "entrenadora_2", "at": [21, 8], "actor": "exploradora", "facing": "up", "team": [["latacol", 9], ["cardillo", 9]], "gives": "pipas"},
			{"id": "trashumante_novato", "at": [12, 13], "actor": "viajero", "facing": "up", "team": [["liebarro", 6], ["chivasco", 6]], "gives": "cantimplora"},
			{"id": "corredor_urgencias", "at": [26, 12], "actor": "corredor", "facing": "left", "team": [["ciguin", 6], ["liebarro", 6]], "gives": "pipas"},
		],
		"finds": [{"id": "find_canada", "at": [4, 5], "item": "tortilla"},
			{"id": "find_zarza", "at": [27, 1], "item": "palomitas", "gives": {"palomitas": 2, "cantimplora": 1}, "text": "found_zarza"}],
		"obstacles": [{"id": "zarza_canada", "at": [26, 1], "kind": "zarza", "elements": ["fuego", "metal"], "rank": 0}],
		"signs": [{"at": [8, 8], "text": "sign_canada"}, {"at": [16, 15], "text": "sign_hospital"}],
		"pictures": {"1,1": "block_6", "16,1": "casa_4", "21,1": "casa_4", "17,12": "hospital_8"},
		"over": [{"foot": [24, 15], "picture": "roca_hospital", "centred": true}],
		"looks": {"y": "abrevadero", "M": "mojon_canada", "H": "rebano", "d": "macetero_cubo"},
		"wild": ["chivasco", "liebarro", "ciguin"], "night": ["nocturcio", "mapillo"], "rare": "lucerna", "levels": [6, 9],
	},
	"realsitio": {
		"tune": "barrio", "scene": "barrio",
		"rows": [
			"TTTTTTTTTTTTTTTTTTTTTTTTTTTTTTT--TTTTTTTTTTTTTTTTT",
			"=URRRRRRRRRRRrRRRRRRrRRRRrRRRR=--=wocccc.ccccvjwwT",
			"=URRRRRRRRRRRrRRRRRRrRRRRrRRRR=--=w.cccc.cccc.awwT",
			"=UBWWWWDWWWWBrBDWWDBUBWDB.BWDB=--Hw.cccc.ccccOawwT",
			"===v=======v==l==H==l.C.U.C..=d--=w,,,,.,,,.,.awwT",
			"=d====BBB====dxxxxxxx.UxoooxU.=--=w,,,........jwwT",
			"======BBB=====xxxxxxxxxxoSoxxx=--=w...........awwT",
			"======BBB=====xxxxxxx.UxoooxU.=--=w..o........awwT",
			"==C=v=====v=C=sG==G==o.xxxxx.o=--lw.s.........awwT",
			"U=HbH===HbH==sH=2==bsbUUxxxUUb=--=w.y.A.A.A.A.awwT",
			"aaaaaaaaaaaaaaaaaaaaaaaaaaaaaa=--=kaaaaaaaaaaaawwT",
			"aaaaaaaaaaaaaaaaaaaaaaaaaaaaaa=--=kaaaaaaaaaaaawwT",
			"U.oRRRR.U.aa.......RRRR.UUUUU==--=w.y.UbUUUbUoawwT",
			"=..RRRR.Q.aaoRRRR.bRRRR.qqqqb=d--=wo.o........awwT",
			"=.XBWDB...aa.RRRR.XBDWB.qqqqqU=--=w...........jwwT",
			"=..aaaaaaaaa.BWDBlaaaaa.qqPqqr=--Hw.s.A.A.A.A.awwT",
			"=U,,,.o...aaaaaaaaaaaaaaaaaaaU=--=w,,.cccccccOawwT",
			"=U,,,,.v.UaaUoU.b.o.U.b.U..b.o=--=w,,.ccccccc.jwwT",
			"=UUUUUUUUUUaUUUUUUUUUUUUUUUUUU=--=TTTTTTTTTTTTTTTT",
		],
		"exits": [{"at": [0, 10], "to": "canada", "land": [28, 6]}, {"at": [0, 11], "to": "canada", "land": [28, 7]}, {"at": [11, 18], "to": "vega", "land": [15, 1], "stamp": "pano"}, {"at": [8, 13], "to": "subterranea", "land": [2, 3], "stamp": "pano", "notice": "subterranea_needs_stamp"}, {"at": [31, 0], "to": "trebol", "land": [15, 23]}, {"at": [32, 0], "to": "trebol", "land": [16, 23]}],
		"npcs": [
			{"id": "ruben", "at": [18, 5], "actor": "ruben", "facing": "down", "grade": true, "spares": 1, "gives": "bocata", "team": [["tortillin", 12, ["lodazo", "ascua", "guardia"]], ["castasca", 12, ["ascua", "embestida", "guardia"]], ["duquin", 12], ["chivasco", 12, ["ascua", "amago", "pedrada"]]]},
			{"id": "hilaria", "at": [7, 4], "actor": "lider", "facing": "down", "team": [["latacol", 11], ["madejo", 11], ["liebarro", 11]], "stamp": "pano", "needs": ["aprendiz_1", "aprendiza_2"]},
			{"id": "aprendiz_1", "at": [4, 6], "actor": "aprendiz", "facing": "down", "team": [["nocturcio", 8], ["ciguin", 9]]},
			{"id": "aprendiza_2", "at": [10, 6], "actor": "aprendiza", "facing": "down", "team": [["liebarro", 10], ["cardillo", 10]]},
			{"id": "vet_realsitio", "at": [20, 15], "actor": "veterinaria", "facing": "down", "name": "vet", "vet": true},
			{"id": "tendero_realsitio", "at": [5, 15], "actor": "tendero2", "facing": "down", "name": "tendero", "shop": ["pipas", "palomitas", "chupete", "bocata", "tortilla", "cantimplora"]},
			{"id": "abuela_tortilla", "at": [15, 5], "actor": "abuela", "facing": "down"},
			{"id": "corredor_chopos", "at": [37, 10], "actor": "corredor", "facing": "right", "name": "corredor", "says": "corredor_chopos", "walks": [44, 10]},
			{"id": "pintor", "at": [36, 6], "actor": "abuelo", "facing": "right"},
			{"id": "pescadora", "at": [46, 8], "actor": "jubilada", "facing": "right"},
			{"id": "nino_rio", "at": [46, 16], "actor": "nino", "facing": "right", "name": "nino"},
			{"id": "hortelana_espera", "at": [37, 16], "actor": "hortelana", "facing": "up", "name": "hortelana_huerta", "until": "beat_hilaria"},
			{"id": "patinadora_espera", "at": [24, 15], "actor": "patinadora", "facing": "down", "name": "patinadora_libertad", "until": "beat_hilaria"},
			{"id": "hortelana_huerta", "at": [37, 16], "actor": "hortelana", "facing": "up", "from": "beat_hilaria", "team": [["cardillo", 10], ["liebarro", 11]], "gives": "tortilla"},
			{"id": "patinadora_libertad", "at": [24, 15], "actor": "patinadora", "facing": "down", "from": "beat_hilaria", "team": [["vencejin", 11], ["chispin", 10]], "gives": "bocata"},
		],
		"signs": [{"at": [20, 9], "text": "sign_fernando"}, {"at": [13, 9], "text": "sign_espana"}, {"at": [14, 8], "text": "sign_libertad"}, {"at": [36, 8], "text": "sign_chopos"}, {"at": [36, 15], "text": "sign_huerta"}],
		"pictures": {"2,1": "real_fabrica_11", "14,1": "tejedores_6", "21,1": "casa_4", "26,1": "brick_4", "6,5": "gradas_3", "3,12": "shop_4", "13,13": "tejedores_4", "19,12": "vet_4"},
		"looks": {"C": "cedro", "S": "rey", "A": "platano", "H": "macetero_cubo", "d": "farola_curva", "y": "poste_piedra", "G": "mesa_bar", "2": "palomas"},
		"wild": ["cardillo", "liebarro"], "night": ["mapillo"], "rare": "", "levels": [7, 9],
	},
	"trebol": {
		"tune": "barrio", "scene": "barrio",
		"rows": [
			"TTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTT",
			"TTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTT",
			"To..................AxxxxxxxxxxA.T",
			"T.RRRRR..........o..xx........xx.T",
			"T.RRRRR.ARRRR.A.....xx...P....xx.T",
			"T.RRRRR..RRRR.......xx.b....b.xx.T",
			"T.BWDWB..BWDB..o....AxxxxxxxxxxA.T",
			"Txxxxxxlxxxxxxxxlxx..s...........T",
			"TaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaT",
			"TaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaT",
			"TURRRRRRRUAxxxxsxxxAUURRRRRRRRUU.T",
			"TURRRRRRRUxbx@@@xbxxUURRRRRRRRUU.T",
			"TURRRRRRRUxxx@F@xxxxUURRRRRRRRUU.T",
			"T.RRRRRRR.xbx@@@xbxx..RRRRRRRR...T",
			"T.BWDWWWB.oxxxxxxxxo..BWWDDWWB...T",
			"TxxxxxxxxlsxxxxxxxxxlsxxxxxxxxxlxT",
			"TaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaT",
			"TaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaT",
			"T.RRRR..RRRRRR.aa..RRRRRR..RRRR..T",
			"T.RRRR..RRRRRR.aas.RRRRRR..RRRR..T",
			"T.RRRR.oRRRRRR.aa..RRRRRRo.RRRR..T",
			"T.BWDB..BDWWDBlaal.BDWWDB..BWDB..T",
			"To.............aa...............oT",
			"TUUUUUUUUUUUUUUaaUUUUUUUUUUUUUUUUT",
			"TTTTTTTTTTTTTTTaaTTTTTTTTTTTTTTTTT",
		],
		"exits": [{"at": [15, 24], "to": "realsitio", "land": [31, 1]}, {"at": [16, 24], "to": "realsitio", "land": [32, 1]}],
		"npcs": [
			{"id": "bibliotecario_real", "at": [6, 15], "actor": "jubilado", "facing": "down", "name": "bibliotecario", "says": "bibliotecario_real"},
			{"id": "acomodadora_real", "at": [27, 15], "actor": "vecina", "facing": "down", "name": "vecina", "says": "acomodadora_real"},
			{"id": "abuela_trebol", "at": [12, 12], "actor": "abuela", "facing": "right", "name": "abuela", "says": "abuela_trebol"},
			{"id": "nina_mayo", "at": [26, 5], "actor": "nina", "facing": "left", "name": "nina", "says": "nina_mayo"},
			{"id": "tejedora_real", "at": [12, 22], "actor": "hortelana", "facing": "up", "name": "vecina", "says": "tejedora_real"},
			{"id": "estudiante_real", "at": [5, 7], "actor": "aprendiza", "facing": "down", "team": [["ciguin", 8], ["cardillo", 9]], "pays": 0.1, "gives": "pipas"},
			{"id": "patinadora_trebol", "at": [28, 8], "actor": "patinadora", "facing": "left", "team": [["vencejin", 9], ["liebarro", 8]], "pays": 0.1, "gives": "cantimplora"},
			{"id": "amaya", "at": [3, 15], "actor": "amaya", "facing": "down", "grade": true, "spares": 1, "brings": "regalin", "team": [["callejin", 9, ["susto", "mordisco", "amago"]], ["regalin", 10, ["destello", "guardia", "embestida"]], ["vencejin", 10, ["rafaga", "zancadilla", "picotazo"]], ["ciguin", 12, ["rafaga", "calambre", "picotazo"]]]},
		],
		"finds": [{"id": "find_trebol", "at": [17, 5], "item": "palomitas"}],
		"signs": [{"at": [10, 15], "text": "sign_biblioteca_real"}, {"at": [21, 15], "text": "sign_teatro_real"}, {"at": [15, 10], "text": "sign_trebol"}, {"at": [21, 7], "text": "sign_parque_mayo"}, {"at": [17, 19], "text": "sign_a_plaza_espana"}], "pictures": {"2,3": "pisos_torrejon_5", "9,4": "brick_4", "2,10": "biblioteca_real_7", "22,10": "teatro_real_8", "2,18": "tejedores_4", "8,18": "tejedores_6", "19,18": "tejedores_6", "27,18": "tejedores_4"},
		"over": [{"floor": [13, 11], "picture": "fuente_trebol"}],
		"looks": {"A": "platano", "d": "farola_curva", "F": "chorro"},
		"wild": [], "night": [], "rare": "", "levels": [0, 0],
	},
	"subterranea": {
		"tune": "barrio", "scene": "subterranea",
		"rows": [
			"NNNNNNNNNNNNNNN",
			"NY4Y5Y6Y4YYY5YN",
			"NQ===========9N",
			"N=============N",
			"N==y=====y====N",
			"N=============N",
			"N=9=========9=N",
			"N=============N",
			"NNNNNNN=NNNNNNN",
		],
		"exits": [{"at": [1, 2], "to": "realsitio", "land": [7, 13]}, {"at": [7, 8], "to": "subterranea_fondo", "land": [2, 2]}],
		"npcs": [
			{"id": "alicatador", "at": [5, 2], "actor": "obrero", "facing": "down", "says": "alicatador"},
			{"id": "vecina_subterranea", "at": [11, 3], "actor": "vecina", "facing": "left", "says": "vecina_subterranea"},
			{"id": "heredero", "at": [9, 6], "actor": "aprendiz", "facing": "left", "team": [["madejo", 13], ["latacol", 13]]},
		],
		"finds": [{"id": "find_subterranea", "at": [13, 7], "item": "bocata", "gives": {"bocata": 2, "cantimplora": 1}, "text": "found_subterranea"}],
		"signs": [{"at": [2, 1], "text": "sign_subterranea"}, {"at": [6, 1], "text": "sign_muestrario"}], "pictures": {},
		"looks": {"4": "alicatado_damero", "5": "alicatado_rayas", "6": "alicatado_azul", "9": "cajas_baldosas"},
		"wild": [], "night": [], "rare": "", "levels": [0, 0],
	},
	"subterranea_fondo": {
		"tune": "barrio", "scene": "subterranea",
		"rows": [
			"NNNNNNNNNNNNNNNNNNNN",
			"NYY4YYY5YYYY6YYY4YYN",
			"NQ=======9=========N",
			"N==================N",
			"N==NNNNNNNNNN==NN==N",
			"N==NYY5YYY6YN==NY==N",
			"N==NzzzzzzzzN==Nzz=N",
			"N==Nzz9zzzzzN==Nzz=N",
			"N==N==NNNN==N==N===N",
			"N=====NYYN=====NN=NN",
			"N=zzz=N==N=zzz=NY=YN",
			"N=z9z=N==N=z9z=NNQNN",
			"N========N======NNNN",
			"NNNNNNNNNNNNNNNNNNNN",
		],
		"exits": [{"at": [1, 2], "to": "subterranea", "land": [7, 7]}, {"at": [17, 11], "to": "guarida", "land": [2, 2]}],
		"npcs": [
			{"id": "peon_subterranea_1", "at": [2, 7], "actor": "chatarrero", "facing": "up", "team": [["latacol", 13], ["callejin", 14]]},
			{"id": "peon_subterranea_2", "at": [13, 8], "actor": "aprendiza", "facing": "down", "team": [["muellin", 14], ["mapillo", 15]], "gives": "tortilla"},
		],
		"finds": [{"id": "find_fondo", "at": [7, 10], "item": "tortilla", "gives": {"tortilla": 2, "palomitas": 2}, "text": "found_fondo"}],
		"obstacles": [{"id": "palet_fondo", "at": [17, 9], "kind": "palet", "elements": ["tierra", "roca", "metal"], "rank": 1}],
		"signs": [{"at": [7, 1], "text": "sign_fondo"}], "pictures": {},
		"looks": {"4": "alicatado_damero", "5": "alicatado_rayas", "6": "alicatado_azul", "9": "cajas_baldosas"},
		"lair": "z",
		"one_in": 8,
		"wild": ["mapillo", "callejin", "latacol"], "night": [], "rare": "muellin", "levels": [12, 14],
	},
	"guarida": {
		"tune": "barrio", "scene": "subterranea",
		"rows": [
			"NNNNNNNNNNN",
			"NYY4YYY5YYN",
			"NQ====H===N",
			"N=========N",
			"N==9===9==N",
			"N=========N",
			"NNNNNNNNNNN",
		],
		"exits": [{"at": [1, 2], "to": "subterranea_fondo", "land": [17, 10]}],
		"npcs": [],
		"finds": [{"id": "find_antifaz", "at": [7, 2], "item": "antifaz", "keeps": "antifaz", "gives": {}, "text": "found_antifaz"}],
		"signs": [{"at": [6, 2], "text": "sign_guarida"}], "pictures": {},
		"looks": {"4": "alicatado_damero", "5": "alicatado_rayas", "9": "cajas_baldosas", "H": "monton_guarida"},
		"wild": [], "night": [], "rare": "", "levels": [0, 0],
	},
	"vega": {
		"tune": "campo", "scene": "vega", "town": "San Fernando de Henares",
		"rows": [
			"TTTTTTTTTTTTTTaaTTTwwwwTTTTTTTTT",
			"TT.o..,,,,,...aas.jwwwwjArrArrAT",
			"T....,,,,,,,..aa..jwwwwjrArrArrT",
			"TT....,,,,,..aaa..jwwwwjjjjjjjjj",
			"TTy.y.y.y...aaa..ojwwwwwwwwwwwww",
			"TT.o......aaaa....jwwwwwwwwwwwww",
			"Tiiiiiiiii.aaa.,,,jwwwwwwwwwwwww",
			"Tiyiyiyiyi.aaa,,,,jwwwwwwwwwwwww",
			"Tii:::Oiii.aaa,,,,jwwwwjjjjjjjjj",
			"TiiiiQiiii.aaa.,,,jwwwwj..v..o.T",
			"T^^^^Q^....aaa..b.jwwwwj.,,,,..T",
			"T.o..a...aaaa.....jwwwwj.,,,,,.T",
			"TT...a...aaaaaaaaaakkkkaaaaaaaaa",
			"T..U.aaaaaaaaaaaaaakkkkaaaaaaaaa",
			"TT.,,,,..aaa..s.o.jwwwwj..b....T",
			"T.,,,,,,.aaa.RRRR.jwwwwj....y..T",
			"TT,,,,,,.aaa.RRRR.jwwwwj.,,,...T",
			"T.,,,,,..aaa.BWDB.jwwwwj.,,,y..T",
			"Teeeeee..aaaaaaa..jwwwwjcuuu..bT",
			"T.o......aaa.,,,,.jwwwwjcccc...T",
			"T.cuuuu..aaa.,,,,.jwwwwjcmmm.O.T",
			"T.cmmmm.haaa......jwwwwj.......T",
			"T........aaa......jwwwwj.......T",
			"T......R......R...jwwRwj....R..T",
			"T......B......B...jwwBwj....B..T",
			"T..o.........,,,..jwwwwj..,,,..T",
			"T.v..O.......,,,,.jwwwwj.v...v.T",
			"TTTTTTTTTTTTTTTTTTTwwwwTTTTTTTTT",
		],
		"exits": [{"at": [14, 0], "to": "realsitio", "land": [11, 17]}, {"at": [15, 0], "to": "realsitio", "land": [11, 17]},
			{"at": [31, 12], "to": "lagunas", "land": [1, 6]}, {"at": [31, 13], "to": "lagunas", "land": [1, 7]}],
		"npcs": [
			{"id": "remero", "at": [17, 11], "actor": "remero", "facing": "left", "team": [["barbillo", 10], ["patuco", 10], ["cigona", 11]], "gives": "cantimplora"},
			{"id": "hortelana", "at": [8, 19], "actor": "hortelana", "facing": "right", "team": [["cardillo", 11], ["muellin", 12], ["liebarro", 12]], "gives": "bocata"},
			{"id": "peona_vega", "at": [12, 25], "actor": "soldadora", "facing": "left", "team": [["muellin", 11], ["latacol", 12]], "gives": "pipas"},
			{"id": "ciclista_vega", "at": [24, 14], "actor": "ciclista", "facing": "up", "team": [["ciguin", 11], ["cardillo", 12]], "gives": "cantimplora"},
			{"id": "pescador_vega", "at": [24, 25], "actor": "pescador", "facing": "left", "team": [["barbillo", 11], ["patuco", 12], ["muellin", 12]], "gives": "palomitas"},
		],
		"finds": [{"id": "find_vega", "at": [2, 8], "item": "palomitas"}],
		"signs": [{"at": [16, 1], "text": "sign_vega"}, {"at": [14, 14], "text": "sign_huertas"}], "pictures": {"13,15": "casa_4", "7,23": "pilar_1", "14,23": "pilar_1", "21,23": "pilar_1", "28,23": "pilar_1"},
		"over": [{"at": [-17, 20.5], "picture": "viaducto", "tiles": [63, 3]}, {"at": [19, 13.5], "picture": "pasarela"}],
		"looks": {"y": "frutal", "u": "lechugas", "m": "tomateras"}, "rides": true,
		"wild": ["barbillo", "muellin", "liebarro", "ciguin"], "night": ["nocturcio", "mapillo"], "rare": "chatarraca", "levels": [9, 12],
	},
	"olivar": {
		"tune": "campo", "scene": "campo", "town": "Mejorada del Campo",
		"rows": [
			"TTTTTTTTTTTTTTTTTTTTTTTT",
			"T~v~~v~~~v~~v~~v~~v~~v~T",
			"T~~~,,,,~~~~~~~,,,,~~~~T",
			"T~v~,,,,~v~~v~~,,,,~~v~T",
			"T~~~,,,,~~~~~~~~~~~~~~~T",
			"T~v~~v~~~v~~v~~v~~v~~v~T",
			"aaaaaaaaaaaaa~~~~~~~~~~T",
			"aaaaaaaaaaaaaaaaaaaa~~bT",
			"T~v~~v~~~aaa~~v~~~s~v~~T",
			"T~~~~~v~~aaa~~~cccccc~~T",
			"TUUUU~~UU~aaa~~cvcvcv~vT",
			"T~~~~~v~U~aaa~~cccccc~~T",
			"T~~v~~~~~~aaa~~RRRR~~v~T",
			"Tv~~~v~~U~aaaa~RRRR~,,,T",
			"TUUUUUUUU~aaa~~BWDBy,,,T",
			"TU~~~~~,,,aaaaaaaa~~~~~T",
			"T~~v~~v,,,~~v~~v~~v~~v~T",
			"TTTTTTTTTTTTTTTTTTTTTTTT",
		],
		"exits": [{"at": [0, 6], "to": "mejorada", "land": [30, 6]}, {"at": [0, 7], "to": "mejorada", "land": [30, 7]}],
		"npcs": [
			{"id": "vareador", "at": [8, 5], "actor": "ciclista", "facing": "right", "team": [["aceitun", 11], ["chivasco", 12]], "gives": "bocata"},
			{"id": "senderista", "at": [15, 8], "actor": "exploradora", "facing": "left", "team": [["liebarro", 12], ["muellin", 12], ["torrejin", 13]], "gives": "pipas"},
			{"id": "peregrina_olivar", "at": [21, 7], "actor": "peregrino", "facing": "left", "name": "peregrino", "says": "peregrina_olivar"},
			{"id": "almazarera_olivar", "at": [13, 14], "actor": "hortelana", "facing": "left", "team": [["aceitun", 13], ["tortillin", 13]], "gives": "tortilla"},
		],
		"finds": [{"id": "find_olivar", "at": [3, 11], "item": "tortilla", "gives": {"tortilla": 1, "palomitas": 2}, "text": "found_olivar"},
			{"id": "find_rama", "at": [6, 10], "item": "tortilla", "gives": {"tortilla": 2, "bocata": 1}, "text": "found_rama"}],
		"obstacles": [{"id": "zanja_olivar", "at": [8, 12], "kind": "zanja", "elements": ["tierra", "roca"], "rank": 1},
			{"id": "rama_olivar", "at": [5, 10], "kind": "rama", "elements": ["planta"], "rank": 1, "techniques": ["vareo"]}],
		"signs": [{"at": [18, 8], "text": "sign_olivar"}], "pictures": {"15,12": "casa_4"}, "looks": {"y": "muela", "T": "retama"}, "dry": true, "around": "scrub",
		"wild": ["aceitun", "cardillo", "torrejin", "chivasco"], "night": ["nocturcio"], "rare": "tortillin", "levels": [11, 13],
	},
	"mejorada": {
		"tune": "barrio", "scene": "barrio",
		"rows": [
			"TTTTTTTTTT==TTTTTTTTTTTTTTTTTTTT",
			"T.RRRRRR..==..RRRRRR...RRRR..o.T",
			"T.RRRRRR.o==..RRRRRR...RRRR....T",
			"T.RRRRRR..==..RRRRRR...BWDB.v..T",
			"T.BBBDBB..==..BWWDWB.l...=X..o.T",
			"================================",
			"-----y--------------------------",
			"--------------------------P-----",
			"================================",
			"TRRRRRRR==lxxxxxxxxxxl==....o..T",
			"TRRRRRRR==xxxxxxxxxxxx==M.RRRR.T",
			"TRRRRRRR==bxxxxFxxxxxb==..RRRR.T",
			"TBBBDBBB==xxxxxxxxxxxx==.sBWDB.T",
			"T.o.======lxxxxxxxxxxl=======.oT",
			"T==============================T",
			"T==============================T",
			"TRRRRRR.==............==.UUUUUUT",
			"TRRRRRR.==............==.b....UT",
			"TBDBBDB.==.RRRRRRRRR.C======F.UT",
			"T.========.RRRRRRRRR..==.o....bT",
			"T.o.....==.RRRRRRRRR.H==.UUUUUUT",
			"TRRRRRR.==.RRRRRRRRR.u==RRRRRR.T",
			"TRRRRRR.==.BBBBDBBBB.m==RRRRRR.T",
			"TBDBBDB.==.QQQQQQQQQ..==BDBBDB.T",
			"T.=..=.o==.QQQQQQQQQ..==.=..=.oT",
			"================================",
			"-------------------y------------",
			"-------------P------------------",
			"================================",
			"T..s==.o..........b...o.....v..T",
			"T...==.........................T",
			"T...==..RRRRRR..RRRRR..RRRR....T",
			"T.o.==..RRRRRRA.RRRRR..RRRR.o..T",
			"T...==slBDWWDB..BWDWB.lBWDB..A.T",
			"T...===========================T",
			"TUUU==UUUUUUUUUUUUUUUUUUUUUUUUUT",
			"TTTT==TTTTTTTTTTTTTTTTTTTTTTTTTT",
		],
		"exits": [{"at": [10, 0], "to": "lagunas", "land": [10, 16]}, {"at": [11, 0], "to": "lagunas", "land": [11, 16]}, {"at": [31, 5], "to": "olivar", "land": [1, 6]}, {"at": [31, 6], "to": "olivar", "land": [1, 6]}, {"at": [31, 7], "to": "olivar", "land": [1, 7]}, {"at": [31, 8], "to": "olivar", "land": [1, 7]}, {"at": [15, 22], "to": "catedral", "land": [5, 8]}, {"at": [4, 36], "to": "riosur", "land": [11, 1], "stamp": "hogaza", "notice": "road_needs_barca"}, {"at": [5, 36], "to": "riosur", "land": [12, 1], "stamp": "hogaza", "notice": "road_needs_barca"}],
		"npcs": [
			{"id": "vet_mejorada", "at": [28, 13], "actor": "veterinaria", "facing": "down", "name": "vet", "vet": true},
			{"id": "tendero_mejorada", "at": [25, 4], "actor": "tendero2", "facing": "down", "name": "tendero", "shop": ["pipas", "palomitas", "chupete", "bocata", "tortilla", "cantimplora"]},
			{"id": "alguacil", "at": [17, 5], "actor": "funcionario", "facing": "down"},
			{"id": "abuela_mejorada", "at": [11, 11], "actor": "abuela", "facing": "right", "name": "abuela_tortilla", "says": "abuela_mejorada"},
			{"id": "nino_mejorada", "at": [15, 12], "actor": "nino", "facing": "up", "name": "nino", "says": "nino_mejorada"},
			{"id": "vecina_mejorada", "at": [7, 20], "actor": "vecina", "facing": "right", "name": "vecina", "says": "vecina_mejorada"},
			{"id": "jubilado_mejorada", "at": [26, 17], "actor": "jubilado", "facing": "left", "name": "jubilado", "says": "jubilado_mejorada"},
			{"id": "corredor_mejorada", "at": [10, 10], "actor": "corredor", "facing": "right", "team": [["barbillo", 12], ["vencejin", 12], ["antenillo", 13]], "gives": "cantimplora"},
			{"id": "chatarrero", "at": [17, 25], "actor": "chatarrero", "facing": "left", "team": [["latacol", 13], ["chatarraca", 13], ["barbazo", 14]], "gives": "tortilla"},
			{"id": "albanil_mejorada", "at": [20, 24], "actor": "aprendiz", "facing": "left", "team": [["muellin", 12], ["liebarro", 13]], "gives": "bocata"},
			{"id": "conductor_mejorada", "at": [23, 11], "actor": "revisor", "facing": "left", "team": [["callejin", 12], ["vencejin", 13]], "gives": "pipas"},
			{"id": "jardinera_mejorada", "at": [27, 19], "actor": "hortelana", "facing": "left", "team": [["cardillo", 12], ["aceitun", 13]], "gives": "chupete"},
			{"id": "pescador_mejorada", "at": [2, 33], "actor": "pescador", "facing": "right", "name": "pescador", "says": "pescador_mejorada"},
			{"id": "vecino_rio_mejorada", "at": [15, 33], "actor": "vecino", "facing": "down", "name": "vecino", "says": "vecino_rio_mejorada"},
			{"id": "madre_mejorada", "at": [21, 33], "actor": "madre", "facing": "down", "name": "vecina", "says": "madre_mejorada"},
			{"id": "nina_mejorada", "at": [27, 33], "actor": "nina", "facing": "left", "name": "nina", "says": "nina_mejorada"},
			{"id": "jubilada_mejorada", "at": [28, 33], "actor": "jubilada", "facing": "down", "name": "jubilada", "says": "jubilada_mejorada"},
		],
		"finds": [{"id": "find_mejorada", "at": [27, 4], "item": "palomitas"}],
		"signs": [{"at": [25, 12], "text": "sign_mejorada"}, {"at": [3, 29], "text": "sign_embarcadero"}, {"at": [6, 33], "text": "sign_calle_rio"}],
		"pictures": {"2,1": "adosados_b_6", "14,1": "consistorio_6", "23,1": "shop_4", "1,9": "parroquia_7", "26,10": "vet_4", "1,16": "adosados_c_6", "1,21": "adosados_crema_6", "24,21": "adosados_b_6", "11,18": "catedral_9", "8,31": "adosados_6", "16,31": "casa_5", "23,31": "casa_4"},
		"looks": {"F": "fuente_amarilla", "Q": "escalones_rojos", "A": "platano", "M": "parada_bus", "P": "coche_rojo", "y": "coche_blanco"},
		"wild": [], "night": [], "rare": "", "levels": [0, 0],
	},
	"lagunas": {
		"tune": "campo", "scene": "humedal", "town": "Mejorada del Campo",
		"rows": [
			"TTTTTTTTTTTTTTTTTTTTaaTTTTTT",
			"T.,,,,..jwwwSwwj...aaa..o..T",
			"T,,,,,,.jwywwwFwj..aaaRRRRRT",
			"T.,,,,...rwwwwwj...aaaRRRRRT",
			"T....o...rrMrr....aaa.BBDBBT",
			"T..........aaaaaaaaaaaaaaa.T",
			"aaaaaaaaaaaaa..b...aa...,,.T",
			"aaaaaaaaaaaaa......aa......T",
			"T.2.2..aa....jwwwwj.aa..o..T",
			"T......aa...jwFwwSwj.aaaa..T",
			"T.,,,..aa...kkkkkwwwj..aa..T",
			"T,,,,,.aa...jwwwwFwj...aa..T",
			"T.,,,,.aa....rwywwr....aas.T",
			"T..,,..aaaaaaaaaaaaaaaaaa..T",
			"T.o.......aa......b...o....T",
			"T...U..,,.aa...U...,,,,..b.T",
			"T.o.U.,,,.aa.o.U..,,,,,,..oT",
			"TTTTTTTTTTaaTTTTTTTTTTTTTTTT",
		],
		"exits": [{"at": [0, 6], "to": "vega", "land": [30, 12]}, {"at": [0, 7], "to": "vega", "land": [30, 13]},
			{"at": [10, 17], "to": "mejorada", "land": [10, 1]}, {"at": [11, 17], "to": "mejorada", "land": [11, 1]},
			{"at": [20, 0], "to": "puente", "land": [10, 18], "stamp": "chatarra", "notice": "road_needs_chatarra"},
			{"at": [21, 0], "to": "puente", "land": [11, 18], "stamp": "chatarra", "notice": "road_needs_chatarra"}],
		"npcs": [
			{"id": "piraguista", "at": [17, 7], "actor": "piraguista", "facing": "left", "team": [["patuco", 11], ["cigona", 12], ["barbazo", 13]], "gives": "cantimplora"},
			{"id": "pescador_lagunas", "at": [14, 14], "actor": "pescador", "facing": "up", "team": [["barbazo", 13], ["latacol", 13], ["muellin", 14]], "gives": "tortilla"},
			{"id": "pajarera_lagunas", "at": [22, 8], "actor": "pajarera", "facing": "left", "name": "pajarera", "says": "pajarera_lagunas"},
			{"id": "guardia_puente_hierro", "at": [19, 2], "actor": "guardia", "facing": "down", "name": "guardia", "says": "guardia_puente_hierro"},
			{"id": "excursionista_lagunas", "at": [3, 9], "actor": "viajero", "facing": "up", "team": [["patuco", 12], ["torrejin", 12]], "gives": "bocata"},
			{"id": "fotografa_lagunas", "at": [22, 11], "actor": "exploradora", "facing": "left", "team": [["cigona", 13], ["antenillo", 13]], "gives": "palomitas"},
		],
		"finds": [{"id": "find_lagunas", "at": [16, 10], "item": "palomitas", "gives": {"palomitas": 2, "chupete": 1}, "text": "found_lagunas"}],
		"obstacles": [{"id": "compuerta_lagunas", "at": [12, 10], "kind": "compuerta", "elements": ["viento", "rayo"], "rank": 1}],
		"signs": [{"at": [25, 12], "text": "sign_lagunas"}], "pictures": {"22,2": "observatorio_5"},
		"looks": {"M": "azud", "y": "garza_real", "S": "islote", "F": "fochas"},
		"over": [{"at": [-17, 16], "picture": "viaducto", "tiles": [63, 3]}],
		"wild": ["patuco", "barbillo", "antenillo", "muellin"], "night": ["nocturcio", "lucerna"], "rare": "chatarraca", "levels": [12, 14],
	},
	"cripta": {
		"tune": "barrio", "scene": "catedral",
		"rows": [
			"ZZZZZZZZZZZZZ",
			"ZZZVZZZZZVZZZ",
			"ZQzzyzzzyzzzZ",
			"ZzzzyzzzyzzzZ",
			"ZzzzyzzzyzzzZ",
			"ZzzzzzzzzzzzZ",
			"ZzzzZZzZZzzQZ",
			"ZZZZZZzZZZZZZ",
			"ZZZZZzzzZZZZZ",
			"ZZZZZZZZZZZZZ",
		],
		"exits": [{"at": [1, 2], "to": "catedral", "land": [9, 8]}, {"at": [11, 6], "to": "taller", "land": [2, 7]}],
		"npcs": [],
		"finds": [{"id": "find_cripta", "at": [5, 8], "item": "tortilla", "gives": {"tortilla": 2, "cantimplora": 2}, "text": "found_cripta"},
			{"id": "find_cripta_2", "at": [7, 8], "item": "chupete"}],
		"obstacles": [
			{"id": "bidon_cripta_1", "at": [4, 5], "kind": "bidon", "elements": ["neutral"], "rank": 0},
			{"id": "bidon_cripta_2", "at": [8, 5], "kind": "bidon", "elements": ["neutral"], "rank": 0},
			{"id": "chatarra_cripta", "at": [6, 6], "kind": "chatarra", "elements": ["metal", "roca"], "rank": 1},
			{"id": "oscuro_cripta", "at": [6, 7], "kind": "oscuro", "elements": ["luz", "fuego", "rayo"], "rank": 1}],
		"closed": true, "crossed": "taller",
		"signs": [{"at": [3, 1], "text": "sign_cripta"}], "pictures": {},
		"wild": [], "night": [], "rare": "", "levels": [0, 0],
	},
	"taller": {
		"tune": "barrio", "scene": "catedral",
		"rows": [
			"ZZZZZZZZZZZZ",
			"ZZVZZZZZZVZZ",
			"ZzzHzzzzzmzZ",
			"ZzzzzzzzzzzZ",
			"ZuzzzzzzzzuZ",
			"ZzzzzzzzzzzZ",
			"ZzzmzzzzHzzZ",
			"ZQzzzzzzzzzZ",
			"ZZZZZZZZZZZZ",
		],
		"exits": [{"at": [1, 7], "to": "cripta", "land": [10, 6]}],
		"npcs": [
			{"id": "sole", "at": [6, 2], "actor": "soldadora", "facing": "down", "team": [["chatarraca", 13], ["muellin", 14], ["barbazo", 14], ["latacol", 15]], "stamp": "chatarra", "scene": "catedral", "needs": ["remachador", "chispera"]},
			{"id": "remachador", "at": [3, 4], "actor": "aprendiz", "facing": "down", "team": [["latacol", 12], ["barbazo", 13]]},
			{"id": "chispera", "at": [8, 4], "actor": "aprendiza", "facing": "down", "team": [["muellin", 13], ["chatarraca", 13]]},
		],
		"finds": [],
		"signs": [{"at": [2, 1], "text": "sign_taller"}], "pictures": {},
		"wild": [], "night": [], "rare": "", "levels": [0, 0],
	},
	"puente": {
		"tune": "campo", "scene": "humedal", "town": "San Fernando de Henares",
		"rows": [
			"TTTTTTTTTTaaTTTTTTTTTT",
			"T.A..,,,..aa...A....AT",
			"T...,,,,..aa..,,,,...T",
			"T.A.,,,...aa..,,,,.A.T",
			"T.....s...aa...,,....T",
			"T..b..aaaaaa......o..T",
			"T.A...aa.OaaO.A..A..AT",
			"Tjjjjjj..wzzw.jjjjjjjT",
			"TwwwwwwwwwzzwwwwwwwwwT",
			"TwwwwwwwwwzzwwwwwwwwwT",
			"TwwwwwwwwwzzwwwwwwwwwT",
			"Tjjjjjj..wzzw.jjjjjjjT",
			"T.A......OaaO.....A..T",
			"T...,,,...aa.s.......T",
			"T..,,,,,..aaaaaaaa...T",
			"T..,,,,...aa.....a.b.T",
			"T.A.......aa..UUUaUUUT",
			"T....o....aa..U.....UT",
			"T.A.......aa..U.o...AT",
			"TTTTTTTTTTaaTTTTTTTTTT",
		],
		"exits": [{"at": [10, 19], "to": "lagunas", "land": [20, 1]}, {"at": [11, 19], "to": "lagunas", "land": [21, 1]},
			{"at": [10, 0], "to": "torrejon", "land": [21, 30]}, {"at": [11, 0], "to": "torrejon", "land": [22, 30]}],
		"npcs": [
			{"id": "izan_puente", "at": [10, 10], "actor": "rival", "facing": "down", "name": "rival", "team": [["nocturcio", 15], ["vencejin", 15]], "rival": 16},
			{"id": "ciclista_puente", "at": [15, 14], "actor": "ciclista", "facing": "left", "team": [["patuco", 14], ["aceitun", 15], ["chivasco", 15]], "gives": "bocata"},
			{"id": "exploradora_puente", "at": [8, 4], "actor": "exploradora", "facing": "right", "team": [["torrejin", 15], ["liebarro", 15], ["cigona", 16]], "gives": "tortilla"},
			{"id": "pescador_puente", "at": [7, 12], "actor": "pescador", "facing": "up", "team": [["barbillo", 15], ["patuco", 15]], "gives": "pipas"},
			{"id": "pintora_puente", "at": [8, 7], "actor": "soldadora", "facing": "right", "team": [["latacol", 15], ["lagarroca", 15]], "gives": "palomitas"},
		],
		"finds": [{"id": "find_puente", "at": [18, 17], "item": "tortilla", "gives": {"tortilla": 3, "cantimplora": 2}, "text": "found_puente"},
			{"id": "find_puente_2", "at": [2, 5], "item": "palomitas"}],
		"obstacles": [{"id": "terraplen_puente", "at": [17, 16], "kind": "terraplen", "elements": ["roca"], "techniques": ["derrumbe", "almenazo"], "rank": 2}],
		"signs": [{"at": [13, 13], "text": "sign_puente"}, {"at": [6, 4], "text": "sign_aldovea"}], "pictures": {},
		"over": [
			{"foot": [9, 11], "picture": "puente_hierro"},
		],
		"wild": ["vencejin", "patuco", "barbillo", "cardillo"], "night": ["callejin", "nocturcio"], "rare": "lucerna", "levels": [14, 16],
	},
	"avalon": {
		"tune": "campo", "scene": "campo", "town": "Paracuellos de Jarama",
		"rows": [
			"$$$$$$$$$$$$aa$$$$$$$$$$$$",
			"$...........aa...f.RRRRRR$",
			"$.fffffff...aa.o.f.RRRRRR$",
			"$.f@@@@@f...aa...f.BWWDWB$",
			"$.f@@M@@f...aa~~~~~~~~~~.$",
			"$.f@@@@@f...aa...f.......$",
			"$.fffffff.s......ffffffff$",
			"$.......................o$",
			"$..o..l...........b.O....$",
			"$.......O...S..........o.$",
			"$....o...................$",
			"$...............,,,,,,,,.$",
			"$.,,,,,,....aa.h.,,,,,,,.$",
			"$.,,,,,,....aa...,,,,,,,.$",
			"$.,,,,,,.U..aa..O,,,,,,,.$",
			"$.,,,,,,.U..aas..,,,,,,,.$",
			"$.RRRRR.U...aa..U.RRRR...$",
			"$.RRRRR.U...aa..U.RRRR.h.$",
			"$.BWDWB.U...aa..U.BWDB.h.$",
			"$..aaaaaaaaaaaaaaaaaaaa..$",
			"$$$$$$$$$$$$aa$$$$$$$$$$$$",
			"$$$$$$$$$$$$aa$$$$$$$$$$$$",
			"$$$$$$$$$$$$aa$$$$$$$$$$$$",
			"$$$$$$$$$$$$aa$$$$$$$$$$$$",
			"$$$$$$$$$$$$aa$$$$$$$$$$$$",
			"$..o........aa.....o.....$",
			"$$$$$$$$$$$$aa$$$$$$$$$$$$",
		],
		"exits": [{"at": [12, 26], "to": "torrejon", "land": [21, 1]}, {"at": [13, 26], "to": "torrejon", "land": [22, 1]}, {"at": [12, 0], "to": "paracuellos", "land": [26, 21]}, {"at": [13, 0], "to": "paracuellos", "land": [27, 21]}],
		"npcs": [
			{"id": "ciclista_avalon", "at": [11, 13], "actor": "ciclista", "facing": "right", "team": [["antenillo", 18], ["liebarro", 18]], "gives": "cantimplora"},
			{"id": "spotter", "at": [14, 5], "actor": "viajero", "facing": "left", "team": [["antenillo", 18], ["planeon", 19]], "gives": "palomitas"},
			{"id": "jubilado_avalon", "at": [18, 9], "actor": "jubilado", "facing": "left", "name": "jubilado", "says": "jubilado_avalon"},
			{"id": "radarista", "at": [9, 4], "actor": "exploradora", "facing": "left", "team": [["antenillo", 17], ["torrejin", 18]], "pays": 0.1, "gives": "bocata"},
			{"id": "hortelana_avalon", "at": [16, 19], "actor": "hortelana", "facing": "up", "team": [["aceitun", 17], ["liebarro", 18]], "pays": 0.1, "gives": "tortilla"},
		],
		"finds": [{"id": "find_avalon", "at": [23, 4], "item": "tortilla", "gives": {"tortilla": 1, "cantimplora": 2}, "text": "found_avalon"}],
		"obstacles": [{"id": "barrera_avalon", "at": [17, 4], "kind": "barrera", "elements": ["rayo", "metal"], "rank": 1}],
		"signs": [{"at": [14, 15], "text": "sign_avalon"}, {"at": [10, 6], "text": "sign_avion"}, {"at": [5, 6], "text": "sign_radomo"}], "pictures": {"19,1": "nave_6", "2,16": "casa_5", "18,16": "casa_4"},
		"looks": {"M": "radomo", "S": "avion_glorieta"}, "dry": true,
		"over": [{"floor": [10, 6], "picture": "glorieta_avion"}, {"at": [-14, 20], "picture": "autovia", "tiles": [54, 5]}, {"at": [11, 23.75], "picture": "autovia_paso"}],
		"wild": ["cernillo", "antenillo", "liebarro", "sisillo"], "night": ["nocturcio"], "rare": "maletin", "levels": [15, 18],
	},
	"paracuellos": {
		"tune": "barrio", "scene": "plaza",
		"rows": [
			"wwwwj^^$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$",
			"wwwwj^^faRRRRRRR.RRRRRRRR.RRRRRRR$RRRRUUUUUUUUUUUUUUUUUUUUUUU$",
			"wwwwj^^faRRRRRRR.RRRRRRRR.RRRRRRR$RRRRUUUUUUUUUUUUUUUUUUUUUUU$",
			"wwwwj^^faBWWDWWB.BWWDWWWB.BWWDWWB$BWDBURRRRRRUUUUUUUUUURRRRRR$",
			"wwwwj^^fa====s==========X=========s===URRRRRRUURRRRRRUURRRRRR$",
			"wwwwj^^fa----------------------------=URRRRRRUURRRRRRUURRRRRR$",
			"wwwwj^^fa----------------------------=URRRRRRUURRRRRRUURRRRRR$",
			"wwwwj^^faa=============S=======s===--=UBWDWWBUUBWDDWBUUBWWDWB$",
			"wwwwj^^fba.C.lxxxxxxxxxxxxl......$=--=s====b=l=====s=l=====b=$",
			"wwwwj^^faa....xxxxxxxxxxxx..RRRR.$=--------------------------$",
			"wwwwj^^fsa...bxxxxxFxxxxxxb.RRRR.$=--------------------------$",
			"wwwwj^^fMa.C..xxxxxxxxxxxx..BWDB.$===========================$",
			"wwwwj^^fba...lxxxxxxxxxxxxl.aaaaa$$$$UUUUUUUaCxxxxxxxCaUUUUUU$",
			"wwwwj^^faaaaaaaaaaaaaaaaaaaaaaaaa$$$$U......ax.......xa......$",
			"wwwwj^^faaaaaaaaaaaaaaaaaaaaaaaaa$$$$URRRRRRax...P...xaRRRRRR$",
			"wwwwj^^faa.U...o....U...osaa.U...$$$$URRRRRRax.b...b.xaRRRRRR$",
			"wwwwj^^faa.RRRR.RRRR.RRRR.aa.....$$$$UBDWWDBaCxxxsxxxCaBDWWDB$",
			"wwwwj^^faa.RRRR.RRRR.RRRR.aa.C...$$$$aaaaaaaaaaaaaaaaaaaaaaaa$",
			"wwwwj^^faa.BWDB.BWDB.BWDB.aa..y..$$$$aaaaaaaaaaaaaaaaaaaaaaaa$",
			"wwwwj^^faa================aa=====$$$$.o.l...C....l..C..l.C.o.$",
			"wwwwj^^faa.o..v.....P.b...aa..oH.$$$$..........o...........s.$",
			"wwwwj^^faa................aa.....$$$$UUUUUUUUUUUUUUUUUUUUUUUU$",
			"wwwwj^^$aa$$$$$$$$$$$$$$$$aa$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$",
		],
		"exits": [{"at": [12, 3], "to": "control", "land": [5, 7]}, {"at": [26, 22], "to": "avalon", "land": [12, 1]}, {"at": [27, 22], "to": "avalon", "land": [13, 1]}, {"at": [8, 22], "to": "cuesta", "land": [4, 1], "stamp": "cantil", "notice": "road_needs_cantil"}, {"at": [9, 22], "to": "cuesta", "land": [5, 1], "stamp": "cantil", "notice": "road_needs_cantil"}],
		"npcs": [
			{"id": "vet_paracuellos", "at": [30, 12], "actor": "veterinaria", "facing": "down", "name": "vet", "vet": true},
			{"id": "tendero_paracuellos", "at": [13, 19], "actor": "tendero", "facing": "down", "name": "tendero", "shop": ["pipas", "palomitas", "chupete", "bocata", "tortilla", "cantimplora"]},
			{"id": "jubilado_balcon", "at": [9, 8], "actor": "jubilado", "facing": "left", "name": "jubilado", "says": "jubilado_balcon"},
			{"id": "nina_aviones", "at": [10, 11], "actor": "nina", "facing": "left", "name": "nina", "says": "nina_aviones"},
			{"id": "vecina_paracuellos", "at": [18, 4], "actor": "vecina", "facing": "down", "name": "vecina", "says": "vecina_paracuellos"},
			{"id": "peregrino_paracuellos", "at": [22, 14], "actor": "peregrino", "facing": "left", "name": "peregrino", "says": "peregrino_paracuellos"},
			{"id": "mirona", "at": [10, 17], "actor": "exploradora", "facing": "left", "team": [["maletin", 18], ["torrejin", 19]], "gives": "bocata"},
			{"id": "patinadora_paracuellos", "at": [30, 6], "actor": "patinadora", "facing": "left", "team": [["vencejin", 18], ["muellin", 19]], "pays": 0.1, "gives": "cantimplora"},
			{"id": "deposito_paracuellos", "at": [28, 18], "actor": "chatarrero", "facing": "left", "team": [["chatarraca", 19], ["patuco", 19]], "pays": 0.1, "gives": "bocata"},
			{"id": "vecino_miramadrid", "at": [41, 8], "actor": "vecino", "facing": "down", "name": "vecino", "says": "vecino_miramadrid"},
			{"id": "bibliotecaria_miramadrid", "at": [48, 8], "actor": "jubilada", "facing": "down", "name": "bibliotecaria", "says": "bibliotecaria_miramadrid"},
			{"id": "nino_miramadrid", "at": [50, 15], "actor": "nino", "facing": "left", "name": "nino", "says": "nino_miramadrid"},
			{"id": "madre_miramadrid", "at": [47, 13], "actor": "madre", "facing": "right", "name": "vecina", "says": "madre_miramadrid"},
			{"id": "corredor_miramadrid", "at": [56, 11], "actor": "corredor", "facing": "up", "team": [["vencejin", 19], ["maletin", 18]], "pays": 0.1, "gives": "cantimplora"},
			{"id": "viajero_miramadrid", "at": [40, 17], "actor": "viajero", "facing": "right", "team": [["muellin", 18], ["chatarraca", 19]], "pays": 0.1, "gives": "pipas"},
		],
		"finds": [{"id": "find_paracuellos", "at": [32, 15], "item": "palomitas"}, {"id": "find_cometas", "at": [8, 1], "item": "cantimplora", "gives": {"cantimplora": 2, "tortilla": 1}, "text": "found_cometas"}, {"id": "find_miramadrid", "at": [58, 19], "item": "palomitas"}],
		"obstacles": [{"id": "cometas_paracuellos", "at": [8, 3], "kind": "cometas", "elements": ["viento"], "rank": 1, "techniques": ["rasante"]}],
		"signs": [{"at": [8, 10], "text": "sign_mirador"}, {"at": [25, 15], "text": "sign_paracuellos"}, {"at": [13, 4], "text": "sign_control"}, {"at": [31, 7], "text": "sign_calle_real"}, {"at": [20, 3], "text": "sign_ayto_paracuellos"}, {"at": [29, 3], "text": "sign_iglesia_paracuellos"}, {"at": [30, 18], "text": "sign_deposito"}, {"at": [8, 11], "text": "sign_telescopio"}, {"at": [34, 4], "text": "sign_a_miramadrid"}, {"at": [38, 8], "text": "sign_miramadrid"}, {"at": [51, 8], "text": "sign_biblioteca_miramadrid"}, {"at": [49, 16], "text": "sign_parque_miramadrid"}, {"at": [59, 20], "text": "sign_fin_miramadrid"}],
		"pictures": {"9,1": "control_7", "17,1": "ayuntamiento_paracuellos_8", "26,1": "iglesia_sanvicente_7", "28,9": "vet_4", "11,16": "shop_4", "16,16": "casa_4", "21,16": "brick_4", "39,3": "bloque_arcos_6", "47,4": "library_6", "55,3": "bloque_ropa_6", "34,1": "piso_ropa_4", "38,14": "adosados_6", "55,14": "adosados_crema_6"},
		"looks": {"f": "baranda", "C": "pino", "M": "telescopio", "y": "deposito", "S": "parada_bus", "H": "coche_rojo"}, "dry": true, "paving": "losas_rosas", "view": [9, 2.5],
		"over": [{"at": [-14, -14], "picture": "vista_vega", "tiles": [21, 52]}],
		"wild": [], "night": [], "rare": "", "levels": [0, 0],
	},
	"control": {
		"tune": "barrio", "scene": "control",
		"rows": [
			"NNNNNNNNNNN",
			"NY4Y5Y7Y4YN",
			"NnnnnnnnnnN",
			"N6nnnnnnn6N",
			"NnnnnnnnnnN",
			"NnnnnnnnnnN",
			"NnnnngnnnnN",
			"NnnnnnnnnnN",
			"NNNNNnNNNNN",
		],
		"exits": [{"at": [5, 8], "to": "paracuellos", "land": [12, 4]}],
		"npcs": [
			{"id": "amparo", "at": [5, 2], "actor": "amparo", "facing": "down", "team": [["vencejin", 19], ["antenillo", 20], ["patuco", 20], ["cernillo", 23]], "harder": {"normal": {"levels": 2, "ace": 1}, "hard": {"levels": 2, "ace": 1}}, "stamp": "cantil", "key": "bici", "scene": "control", "needs": ["becario", "senalera"]},
			{"id": "becario", "at": [3, 4], "actor": "aprendiz", "facing": "down", "team": [["antenillo", 19], ["planeon", 20]]},
			{"id": "senalera", "at": [7, 4], "actor": "aprendiza", "facing": "down", "team": [["chatarraca", 20], ["antenillo", 21]]},
		],
		"signs": [{"at": [4, 1], "text": "sign_radar"}, {"at": [6, 1], "text": "sign_pista"}], "pictures": {},
		"looks": {"5": "radar", "7": "ventana_pista", "4": "ventanal", "6": "archivador"},
		"wild": [], "night": [], "rare": "", "levels": [0, 0],
	},
	"cuesta": {
		"tune": "campo", "scene": "carcavas", "town": "Paracuellos de Jarama",
		"rows": [
			"TTTTaaTTTTTTTTTTTTTTTTTT",
			"T...aa..,,,,,,....r....T",
			"T...aa.s,,,,,,........OT",
			"TaaaaaaaaaaaaaaaaaaaaaaT",
			"TeeeeeeeeeeeeeeeeeeeaaaT",
			"TOOO.....r....,,,,,,,..T",
			"T......o......,,,,,,,..T",
			"TOOO....r.....,,,,,,,r.T",
			"TaaaaaaaaaaaaaaaaaaaaaaT",
			"Taaa.eeeeeeeeeeeeeeeeeeT",
			"T.....,,,,,,,,..O...r..T",
			"T.r...,,,,,,,,.......O.T",
			"T.....,,,,,,,,....o....T",
			"TaaaaaaaaaaaaaaaaaaaaaaT",
			"TeeeeeeeeeeeeeeeeeeeaaaT",
			"T.,,,,,,..aa...........T",
			"T.,,,,,,..aa..@@@@@@@..T",
			"T.,,,,,,..aa..@@@@@@@..T",
			"T.........aas.@@@@@@@..T",
			"T....r....aa...o.......T",
			"T.........aa...r....O..T",
			"TTTTTTTTTTaaTTTTTTTTTTTT",
		],
		"exits": [{"at": [4, 0], "to": "paracuellos", "land": [8, 21]}, {"at": [5, 0], "to": "paracuellos", "land": [9, 21]}, {"at": [10, 21], "to": "berrocales", "land": [10, 1]}, {"at": [11, 21], "to": "berrocales", "land": [11, 1]}],
		"npcs": [
			{"id": "izan_cuesta", "at": [12, 6], "actor": "rival", "facing": "down", "name": "rival", "team": [["nocturcio", 19], ["vencejin", 19], ["cigona", 18]], "rival": 20},
			{"id": "corredora_cuesta", "at": [16, 2], "actor": "corredor", "facing": "left", "team": [["cabrasa", 19], ["liebarro", 18]], "gives": "cantimplora"},
			{"id": "ciclista_cuesta", "at": [15, 11], "actor": "ciclista", "facing": "left", "team": [["muellin", 19], ["torrejin", 20]], "gives": "bocata"},
			{"id": "arqueologa_cuesta", "at": [13, 17], "actor": "exploradora", "facing": "left", "team": [["torrejin", 19], ["lagarroca", 18]], "pays": 0.1, "gives": "tortilla"},
			{"id": "parapente_cuesta", "at": [3, 11], "actor": "viajero", "facing": "up", "team": [["cernillo", 18], ["vencejin", 18]], "pays": 0.1, "gives": "cantimplora"},
		],
		"finds": [{"id": "find_baliza", "at": [1, 6], "item": "palomitas", "gives": {"palomitas": 3, "tortilla": 2}, "text": "found_baliza"}, {"id": "find_cuesta", "at": [21, 19], "item": "bocata"}],
		"obstacles": [{"id": "baliza_cuesta", "at": [3, 6], "kind": "baliza", "elements": ["rayo"], "rank": 1, "techniques": ["tormenton"]}],
		"signs": [{"at": [7, 2], "text": "sign_cuesta"}, {"at": [12, 18], "text": "sign_malsobaco"}], "pictures": {},
		"looks": {"T": "retama", "e": "escarpe"}, "dry": "gold", "around": "scrub",
		"over": [{"foot": [14, 18], "picture": "malsobaco"}],
		"wild": ["cernillo", "taludin", "chivasco", "antenillo"], "night": ["maletin"], "rare": "estelilla", "levels": [16, 19],
	},
	"berrocales": {
		"tune": "campo", "scene": "humedal", "town": "Paracuellos de Jarama",
		"rows": [
			"TTTTTTTTTTaaTTTTTTTTTTTTTTTT",
			"TwwwwjC...aa.URRRR.CURRRRU.T",
			"Twwwwj....aa.URRRR..URRRRU.T",
			"Twwwwj.C..aa.UBWDB..UBWDBU.T",
			"Twwwwj....aaaaaaaaaaaaaaaa.T",
			"TwwwwjC...aas.U..o.UE..GC..T",
			"Twwwwj....aa.....wUUUUUUUUUT",
			"Twwwwj.C..aa.UUUUw.,,,,,,,.T",
			"Twwwwj....aa.RRRRw.,,,,,,,.T",
			"Twwwwj..C.aa.RRRRw.,,,,,,,.T",
			"Twwwwj....aa.BWDBw.,,,,,,,.T",
			"Twwwwj.A..aa.....w.........T",
			"Twwwwj....aas....w....o....T",
			"xxxyHyaaaaaaaaaaaaaaaaaaaaaT",
			"xxxxxxaaaaaaaaaaaw.........T",
			"Twwwwj...........w........TT",
			"Twwwwj.,,,,,,,...w..UUUUUUUT",
			"Twwwwj.,,,,,,o...w..URRRRUUT",
			"Twwwwj.,,,,,,,.b.w..URRRRUUT",
			"Twwwwj.,,,,,,,...w..UBWDBUUT",
			"Twwwwj...........w.o.......T",
			"TTTTTTTTTTTTTTTTTTTTTTTTTTTT",
		],
		"exits": [{"at": [10, 0], "to": "cuesta", "land": [10, 20]}, {"at": [11, 0], "to": "cuesta", "land": [11, 20]}, {"at": [0, 13], "to": "estacion", "land": [20, 4], "stamp": "cantil", "notice": "road_needs_cantil"}, {"at": [0, 14], "to": "estacion", "land": [20, 4], "stamp": "cantil", "notice": "road_needs_cantil"}],
		"npcs": [
			{"id": "pescador_jarama", "at": [6, 17], "actor": "pescador", "facing": "left", "team": [["barbazo", 19], ["patuco", 20]], "gives": "cantimplora"},
			{"id": "hortelano_berrocales", "at": [21, 15], "actor": "hortelana", "facing": "left", "team": [["aceitun", 19], ["erizal", 20], ["muellin", 20]], "gives": "tortilla"},
			{"id": "obrero_puente", "at": [7, 12], "actor": "obrero", "facing": "left"},
			{"id": "repartidor_berrocales", "at": [18, 5], "actor": "ciclista", "facing": "up", "team": [["muellin", 19], ["vencejin", 18]], "pays": 0.1, "gives": "bocata"},
			{"id": "corredor_berrocales", "at": [12, 9], "actor": "corredor", "facing": "left", "team": [["liebarro", 19], ["patuco", 18]], "pays": 0.1, "gives": "cantimplora"},
		],
		"finds": [{"id": "find_berrocales", "at": [24, 8], "item": "palomitas"}],
		"obstacles": [{"id": "compuerta_berrocales", "at": [17, 13], "kind": "compuerta", "elements": ["viento", "rayo"], "rank": 1}],
		"signs": [{"at": [12, 12], "text": "sign_viveros"}, {"at": [12, 5], "text": "sign_avenida_viveros"}], "pictures": {"14,1": "chalet_4", "21,1": "chalet_ocre_4", "13,8": "chalet_blanco_4", "21,17": "chalet_4"},
		"looks": {"C": "pino", "y": "cono", "H": "valla_obras", "E": "coche_blanco", "G": "coche_rojo"}, "paving": "losas_puente",
		"over": [{"foot": [0, 12], "picture": "viveros_pretil"}, {"at": [0, 14.7], "picture": "puente_viveros"}],
		"wild": ["patuco", "liebarro", "aceitun", "antenillo"], "night": ["maletin", "nocturcio"], "rare": "lucerna", "levels": [16, 19],
	},
	"garena": {
		"tune": "campo", "scene": "campo", "town": "Alcalá de Henares",
		"rows": [
			"TTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTT",
			"TTTTTTtttttttttttttttttttttttttttttt",
			"TTTTTTtttttttttttttttttttttttttttttt",
			"T.....ffwwffffffffffffffffppppppffTT",
			"T....v.jwwj.v..l...v..sv...==s=..l.T",
			"========kk==========================",
			"xxxxxxxxkkxxxxxxxxxxxxxxxxxxxxxxxxxx",
			"xxxxxxxxkkxxxxxxxxxxxxxxxxxxxxxxxxxx",
			"========kk==========================",
			"T..,,,,jwwj.RRRRRR.,,,,,.RRRRRR.=..T",
			"TA.,,,,.wwjoRRRRRR.,,,,,oRRRRRR.=oAT",
			"T..,,,,jwwjoBWWWWBo,,,,,.BWWDWBl=..T",
			"T..o...jww..=yM=====b==..=====ddH=oT",
			"T.A..o.jwwjo.o..y.....A.o.....===.AT",
			"TTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTT",
		],
		"exits": [{"at": [0, 5], "to": "torrejon_este", "land": [32, 8]}, {"at": [35, 5], "to": "alcala", "land": [1, 8]}, {"at": [0, 6], "to": "torrejon_este", "land": [32, 8]}, {"at": [35, 6], "to": "alcala", "land": [1, 9]}, {"at": [0, 7], "to": "torrejon_este", "land": [32, 9]}, {"at": [35, 7], "to": "alcala", "land": [1, 10]}, {"at": [0, 8], "to": "torrejon_este", "land": [32, 9]}, {"at": [35, 8], "to": "alcala", "land": [1, 11]}],
		"npcs": [
			{"id": "ciclista_garena_1", "at": [12, 6], "actor": "ciclista", "facing": "left", "team": [["almendrin", 22], ["legionin", 22]], "gives": "cantimplora"},
			{"id": "viajero_garena", "at": [28, 4], "actor": "viajero", "facing": "down", "team": [["maletin", 23], ["farolera", 23], ["almendrin", 22]], "gives": "bocata"},
			{"id": "ciclista_garena_2", "at": [22, 7], "actor": "ciclista", "facing": "left", "team": [["barrizal", 22], ["radiogrillo", 23]], "gives": "palomitas"},
			{"id": "ornitologo_torote", "at": [5, 10], "actor": "pescador", "facing": "right", "team": [["anadon", 22], ["ninfilla", 22]], "pays": 0.1, "gives": "tortilla"},
			{"id": "mozo_almacen", "at": [29, 12], "actor": "soldadora", "facing": "left", "team": [["chatarraca", 22], ["bidoncol", 22]], "pays": 0.1, "gives": "bocata"},
		],
		"finds": [{"id": "find_garena", "at": [12, 12], "item": "tortilla"}],
		"signs": [{"at": [22, 4], "text": "sign_garena"}, {"at": [29, 4], "text": "sign_garena_apeadero"}],
		"pictures": {"12,9": "nave_blanca_6", "25,9": "nave_ladrillo_6"},
		"over": [{"at": [2, 5.15625], "picture": "puente_tren", "tiles": [3, 24]}, {"at": [2, 0.71875], "picture": "puente_tren_curva"}, {"at": [11, 0.1], "picture": "tren_parado"}, {"foot": [26, 3], "picture": "marquesina_4"}],
		"looks": {"y": "cono", "M": "camion", "H": "coche_blanco", "d": "palet"}, "paving": "carril_bici",
		"wild": ["almendrin", "vencejin", "antenillo", "barrizal"], "night": ["nocturcio", "maletin"], "rare": "cuartillo", "levels": [19, 22],
	},
	"alcala": {
		"tune": "barrio", "scene": "plaza",
		"rows": [
			"UUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUU",
			"tttttttttttttttttttttttttttttttttttttttttttttttttttttttttttttttttttttt",
			"tttttttttttttttttttttttttttttttttttttttttttttttttttttttttttttttttttttt",
			"pppppppppppppppppppppppppppppppppppppppppppppppppppppppppppppppppppppp",
			"======================================================================",
			"=oARRRRRRR===RRRR=RRRRooRRRRRo=RRRR==RRRRRRooRRRR==RRRRRR=RRRR=RRRR=o=",
			"=ooRRRRRRR===RRRR=RRRRooRRRRRo=RRRR==RRRRRRoARRRR==RRRRRR=RRRR=RRRR=o=",
			"UooBWWDWWB=s=BWDB=BWDBoCBWDWBC=BWDB=sBBBBBBooBWDB==BWDWWB=BWDB=BWDBoA=",
			"==l===================l===========l=========ls====2====H=l====l=======",
			"------------------------------9---------------------------------------",
			"----------------------------------------------------------------------",
			"=========ls=====b=y=I======l=====by===l============y=======b=ydUUUUUs=",
			"U===s=CUUU=============================xU.vUUUvUU==s==========CRRRRRU=",
			"=RRRR=ooUU=RRRRRRRRRRRRRRRR==RRRRRRRR==x..o..b...=o=RRRRRRRRRRURRRRRU=",
			"=RRRR=UUUU=RRRRRRRRRRRRRRRR==RRRRRRRR==x.v...P..C===RRRRRRRRRRURRRRRU=",
			"UBWDB=oCUU=RRRRRRRRRRRRRRRR==RRRRRRRR==x.........=o=RRRRRRRRRRURRRRRU=",
			"======UUUU=BWWWWWWBBWWWWWWB==BWWWWWWB==xUUUUUUUUU===BWWWDDWWWBUBBDBBU=",
			"U=====ooUUxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx.........==C==================",
			"URRRRRRRRRx@x@xx@x@@x@xx@x@xx@x@xx@x@xxxRRRRRRRRR=============s=====UU",
			"=RRRRRRRRRxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxRRRRRRRRR==RRRRRRRR====RRRRRUo",
			"=RRRRRRRRRxxxxxxxxxxxxxxxxxsxxGGxxxGGxxxRRRRRRRRR==RRRRRRRR====RRRRRoo",
			"=BWWWDWWWBxxxxxxxxxxxxxxxxxxxAUUxdxUUAxxBWWWDWWWB==RRRRRRRR====DWBWBoo",
			"=xxsxxxxxxx@x@xx@x@@x@xx@x@xxxbxxxxxbxxxxxxxxxxxs==BWBWDBWB=UU========",
			"=lxxxxxxlxxxxxxxxxxxxxxxxxxxxxbxxxSsbxxxUUUxxxUUU=s=s=======CCs=======",
			"=xxxxxxxxxxxxxxxxxxxxxxxxxxxxxUUxxxUUxxxoGGxxxGGU=xxxxxxxxx=UUUUUUUUU=",
			"=xHxxxxxbx=RRRRRRRR=RRRRRR==xAGGxxxGGAxxUUUxxxUUU=xbxxxxxbx=RRRRRRRRRo",
			"=xxxxxxxxx=RRRRRRRR=RRRRRR==xxxxxxxxxxxxvUCxxxCov=dxxxFxxxs=RRRRRRRRRo",
			"=xHxxxxExy=RRRRRRRR=RRRRRR==xHxxxxxxxxxxxxxxxxxxx=xxxxxsxxx=RRRRRRRRRo",
			"=xxxxxxxxxlBWWDWWWByBWWDWBs=xxsx@@@xxxxx..oxxx.A.=yxxxxxxly=BWBWDWBWBU",
			"=xxxxxxxxx==================xxxx@@@xxxxaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa",
			"@@@@xx@@@@==H===H=l======y==xExxxxxxxxxaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa",
			".oC.aa.C.o=====o============xxxxxxxo@@Co.........============l=======U",
			".oooaa....=RRRRoRRRRoRRRRRR=xHxxxxxU@@ooRRRR.RRRR==RRRRRURRRRURRRRRUA=",
			".Coraao.Co=RRRRoRRRRoRRRRRR=xxxxxxxC@@CoRRRRCRRRR==RRRRRCRRRRCRRRRRUU=",
			"Crolaa....=BWDBoBWDBoBWWDWB=lxxxxxxUUUUCBWDBUBWDB==BWDWBUBWDBUBWDWBUU=",
			"UUUUaaUUUU============================================================",
		],
		"exits": [{"at": [44, 21], "to": "claustro", "land": [6, 9]}, {"at": [0, 8], "to": "garena", "land": [34, 5]}, {"at": [0, 9], "to": "garena", "land": [34, 6]}, {"at": [0, 10], "to": "garena", "land": [34, 7]}, {"at": [0, 11], "to": "garena", "land": [34, 8]}, {"at": [0, 16], "to": "palacio", "land": [40, 10]}, {"at": [4, 35], "to": "complutum", "land": [14, 1]}, {"at": [5, 35], "to": "complutum", "land": [15, 1]}, {"at": [69, 29], "to": "isla", "land": [1, 2]}, {"at": [69, 30], "to": "isla", "land": [1, 3]}],
		"npcs": [
			{"id": "taquillera_alcala", "at": [10, 6], "actor": "tendera", "facing": "down", "name": "taquillera", "says": "taquillera_alcala", "with": {"stamp": "yeso", "says": "taquillera_alcala_tren"}, "grows": "lost"},
			{"id": "bibliotecaria", "at": [42, 22], "actor": "jubilada", "facing": "down", "says": "bound_hint", "grows": "bound"},
			{"id": "tendero_alcala", "at": [14, 8], "actor": "tendero2", "facing": "down", "name": "tendero", "shop": ["pipas", "palomitas", "chupete", "bocata", "tortilla", "cantimplora"]},
			{"id": "vet_alcala", "at": [20, 8], "actor": "vet", "facing": "down", "name": "vet", "vet": true},
			{"id": "turista", "at": [6, 24], "actor": "viajero", "facing": "up"},
			{"id": "estudiante", "at": [33, 24], "actor": "aprendiza", "facing": "down", "team": [["cuartillo", 22], ["almendrin", 23]], "gives": "palomitas"},
			{"id": "confitera", "at": [41, 27], "actor": "tendera", "facing": "down"},
			{"id": "jubilado_alcala", "at": [31, 23], "actor": "abuelo", "facing": "right", "name": "jubilado", "says": "jubilado_alcala"},
			{"id": "izan_alcala", "at": [22, 17], "actor": "rival", "facing": "down", "name": "rival", "team": [["trasnochon", 21], ["vencejin", 21], ["antenillo", 21]], "rival": 22},
			{"id": "nino_ciguenas", "at": [8, 26], "actor": "nino", "facing": "up", "name": "nino", "says": "nino_ciguenas"},
			{"id": "javi", "at": [35, 6], "actor": "javi", "facing": "right", "court": true},
			{"id": "camarero_alcala", "at": [14, 30], "actor": "tendero", "facing": "down"},
			{"id": "paseante_alcala", "at": [13, 19], "actor": "vecina", "facing": "right", "walks": [25, 19]},
			{"id": "tuno", "at": [35, 30], "actor": "aprendiz", "facing": "left", "team": [["trasnochon", 22], ["cuartillo", 23]], "pays": 0.1, "gives": "palomitas"},
			{"id": "corredora_laredo", "at": [30, 6], "actor": "corredor", "facing": "down", "team": [["vencejet", 22], ["retrasin", 22]], "pays": 0.1, "gives": "cantimplora"},
			{"id": "restauradora", "at": [7, 22], "actor": "soldadora", "facing": "up", "team": [["cigona", 23], ["lagarrisco", 23]], "pays": 0.1, "gives": "bocata"},
			{"id": "bibliotecario_cuartel", "at": [51, 14], "actor": "jubilado", "facing": "left", "name": "bibliotecario", "says": "bibliotecario_cuartel"},
			{"id": "opositora", "at": [60, 11], "actor": "aprendiza", "facing": "left", "team": [["cigona", 23], ["trasnochon", 22], ["cuartillo", 23]], "pays": 0.1, "gives": "tortilla"},
			{"id": "vecina_estacion_este", "at": [56, 8], "actor": "vecina", "facing": "down", "name": "vecina", "says": "vecina_estacion_este"},
			{"id": "archivero", "at": [49, 8], "actor": "archivero", "facing": "down", "with": {"flag": "file_given", "says": "archivero_despues"}},
			{"id": "sacristan_arcos", "at": [68, 17], "actor": "abuelo", "facing": "down", "name": "vecino", "says": "sacristan_arcos"},
			{"id": "turista_colegios", "at": [62, 20], "actor": "viajero", "facing": "right", "name": "turista", "says": "turista_colegios"},
			{"id": "portero_colegio", "at": [54, 23], "actor": "guardia", "facing": "down", "name": "portero", "says": "portero_colegio"},
			{"id": "pintora_ermita", "at": [60, 20], "actor": "vecina", "facing": "right", "name": "pintora", "says": "pintora_ermita"},
			{"id": "jardinero_ermita", "at": [68, 20], "actor": "abuelo", "facing": "down", "name": "jardinero", "says": "jardinero_ermita"},
			{"id": "nina_fuente_colegios", "at": [53, 27], "actor": "nina", "facing": "right", "name": "nina", "says": "nina_fuente_colegios"},
			{"id": "abuela_colegios", "at": [52, 25], "actor": "abuela", "facing": "right", "name": "abuela", "says": "abuela_colegios"},
			{"id": "vecino_colegios", "at": [50, 32], "actor": "joven", "facing": "up", "name": "vecino", "says": "vecino_colegios"},
			{"id": "licenciado", "at": [60, 17], "actor": "aprendiz", "facing": "down", "team": [["cuartillo", 23], ["almendrin", 22]], "pays": 0.1, "gives": "palomitas"},
			{"id": "catedratica", "at": [56, 26], "actor": "jubilada", "facing": "left", "name": "vecina", "says": "catedratica"},
			{"id": "cartero_colegios", "at": [65, 10], "actor": "corredor", "facing": "left", "team": [["vencejet", 22], ["retrasin", 23]], "pays": 0.1, "gives": "cantimplora"},
			{"id": "pescador_isla", "at": [67, 31], "actor": "pescador", "facing": "up", "team": [["lagarrisco", 23], ["vencejin", 22]], "pays": 0.1, "gives": "bocata"},
		],
		"finds": [{"id": "find_alcala", "at": [47, 15], "item": "palomitas"}, {"id": "find_colegios", "at": [68, 23], "item": "chupete"}],
		"signs": [{"at": [11, 7], "text": "sign_alcala_estacion"}, {"at": [10, 11], "text": "sign_meco_carretera"}, {"at": [4, 12], "text": "sign_al_palacio"}, {"at": [27, 20], "text": "sign_calle_mayor"}, {"at": [30, 28], "text": "sign_cervantes"}, {"at": [48, 22], "text": "sign_universidad"}, {"at": [3, 22], "text": "sign_magistral"}, {"at": [36, 7], "text": "sign_pista_alcala"}, {"at": [35, 23], "text": "sign_banco_bronces"}, {"at": [51, 12], "text": "sign_biblioteca_cuartel"}, {"at": [62, 18], "text": "sign_iglesia_arcos"}, {"at": [52, 23], "text": "sign_colegio_portada"}, {"at": [62, 23], "text": "sign_ermita_alcala"}, {"at": [58, 26], "text": "sign_colegio_torre"}, {"at": [55, 27], "text": "sign_fuente_colegios"}, {"at": [68, 11], "text": "sign_fin_avenida"}, {"at": [50, 23], "text": "sign_calle_colegios"}, {"at": [45, 8], "text": "sign_archivo"}, {"at": [50, 8], "text": "sign_mesa_archivo"}, {"at": [26, 28], "text": "sign_sellos"}],
		"pictures": {"3,5": "station_7", "13,5": "shop_4", "18,5": "vet_4", "24,5": "laredo_5", "31,5": "block_4", "37,5": "padel_6", "45,5": "archivo_4", "1,13": "brick_4", "1,18": "magistral_9", "11,13": "soportal_tiendas_16", "29,13": "soportal_tiendas_8", "11,25": "casas_escritorios_8", "20,25": "ayuntamiento_6", "11,32": "brick_4", "16,32": "block_4", "21,32": "block_6", "40,18": "colegio_viejo_9", "40,32": "block_4", "45,32": "brick_4", "51,5": "block_6", "58,5": "brick_4", "63,5": "block_4", "52,13": "biblioteca_cuartel_10", "63,12": "iglesia_arcos_5", "51,19": "colegio_portada_8", "63,19": "ermita_paneles_5", "60,25": "colegio_torre_9", "51,32": "casa_miradores_rosa_5", "57,32": "brick_4", "62,32": "casa_miradores_verde_5"},
		"over": [{"foot": [11, 18], "picture": "soportal_a_8"}, {"foot": [19, 18], "picture": "soportal_b_8"}, {"foot": [29, 18], "picture": "soportal_a_8"},
			{"foot": [11, 22], "picture": "columnata_8"}, {"foot": [19, 22], "picture": "columnata_8"}, {"foot": [0, 30], "picture": "puerta_madrid"},
			{"foot": [32, 29], "picture": "quiosco_musica_3"}, {"foot": [36, 33], "picture": "torre_santamaria_2"},
			{"floor": [11, 17], "picture": "sombra_soportal", "tiles": [16, 2]}, {"floor": [29, 17], "picture": "sombra_soportal", "tiles": [8, 2]}, {"floor": [11, 23], "picture": "sombra_soportal", "tiles": [16, 2]}],
		"looks": {"2": "mesa_archivo", "S": "banco_bronces", "A": "platano", "C": "cipres", "v": "cedro", "H": "terraza", "G": "rosal", "d": "farola_fernandina", "y": "naranjo", "E": "palomas", "I": "parada_bus", "9": "coche_rojo"}, "paving": "losas_alcala",
		"wild": ["cigona"], "night": [], "rare": "", "levels": [20, 22], "lair": ".", "one_in": 10,
	},
	"palacio": {
		"tune": "barrio", "scene": "plaza", "town": "Alcalá de Henares",
		"rows": [
			"TTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTT",
			"TTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTT",
			"TCo.oCUTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTT",
			"T.....URRRRRRRRRRRRRRUCRRRRRRRUURRRRRRRRRT",
			"T.F.F.URRRRRRRRRRRRRRUURRRRRRRUURRRRRRRRRT",
			"T.....URRRRRRRRRRRRRRUURRRRRRRUURRRRRRRRRT",
			"T.FSF.oRRRRRRRRRRRRRRUCRRRRRRRUURRRRRRRRRT",
			"T.....CBBBBBDBBBBBBBBCoBBBDBBBUoBBBBBDBBBT",
			"T..xxxxxMxxMxMxsMxxxxxxxxxxxsxlxxxxsxxxxlT",
			"TxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxT",
			"Txlxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx",
			"Tbxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx",
			"TxxxAxbxxxxAxlxxlxAxxxxxAbxxxxxxAbxxxAxxlT",
			"TUUUoUUUUUUUUUxxUUUUUUUUUUoUUUUUUUUUUUUUUT",
			"TRRRRRRRRRRRR@xx@RRRRRRRRRRRRRRTTTTTTTTTTT",
			"TRRRRRRRRRRRR@xx@RRRRRRRRRRRRRRTTTTTTTTTTT",
			"TBBBBBBBBBBBB@aa@BBBBBBBBBBBBBBTTTTTTTTTTT",
			"T..o....o.....aa..o......o...o.TTTTTTTTTTT",
			"T.F,,F,,F.S.s.aa.....S..o.C..b.TTTTTTTTTTT",
			"Taaaaaaaaaaaaaaaaaaaaaaaaaaaaa.TTTTTTTTTTT",
			"Taaaaaaaaaaaaaaaaaaaaaaaaaaaaa.TTTTTTTTTTT",
			"T,F,,F,,F,,o...b..C..S....C..C.TTTTTTTTTTT",
			"T,,,,,,,,,,..o.......o.........TTTTTTTTTTT",
			"TTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTT",
		],
		"exits": [{"at": [41, 10], "to": "alcala", "land": [1, 16]}, {"at": [41, 11], "to": "alcala", "land": [1, 16]}],
		"npcs": [
			{"id": "contadora_nidos", "at": [18, 17], "actor": "exploradora", "facing": "up", "team": [["cigona", 21], ["cuartillo", 22]], "pays": 0.1, "gives": "palomitas"},
			{"id": "hortelano_palacio", "at": [9, 18], "actor": "chatarrero", "facing": "left", "team": [["almendrin", 21], ["erizal", 22]], "pays": 0.1, "gives": "bocata"},
			{"id": "portera_palacio", "at": [10, 9], "actor": "jubilada", "facing": "down", "says": "portera_palacio"},
			{"id": "nina_palacio", "at": [20, 11], "actor": "nina", "facing": "up", "name": "nina", "says": "nina_palacio"},
			{"id": "ruth", "at": [38, 8], "actor": "ruth", "facing": "down"},
		],
		"finds": [{"id": "find_palacio", "at": [5, 5], "item": "tortilla", "gives": {"tortilla": 1, "chupete": 2}, "text": "found_palacio"}],
		"signs": [{"at": [15, 8], "text": "sign_palacio"}, {"at": [28, 8], "text": "sign_bernardas"}, {"at": [35, 8], "text": "sign_museo"}, {"at": [12, 18], "text": "sign_muralla"}],
		"pictures": {"7,3": "palacio_14", "23,3": "bernardas_7", "32,3": "museo_9", "1,14": "muralla_oeste_12", "17,14": "muralla_este_14"},
		"over": [{"foot": [13, 16], "picture": "arco_bernardo"}],
		"looks": {"A": "platano", "C": "cipres", "F": "frutal", "S": "ciguena", "M": "maceta"}, "paving": "losas_alcala",
		"wild": ["cigona", "ciguin"], "night": ["nocturcio"], "rare": "almendrin", "levels": [20, 22],
	},
	"claustro": {
		"tune": "barrio", "scene": "claustro",
		"rows": [
			"NNNNNNNNNNNNN",
			"NY4YYY5YYY4YN",
			"NnnnnnnnnnNnN",
			"NnnnnnnnnnNnN",
			"NnnngggggnNnN",
			"Nnnngg6ggnnnN",
			"NnnngggggnnnN",
			"N2nnnnnnnn2nN",
			"N1nnnnnnnnnnN",
			"NnnnnnnnnnnnN",
			"NNNNNNnNNNNNN",
		],
		"exits": [{"at": [6, 10], "to": "alcala", "land": [44, 22]}],
		"npcs": [
			{"id": "fulgencio", "at": [6, 2], "actor": "fulgencio", "facing": "down", "team": [["estelilla", 21], ["cuartillo", 23], ["birretin", 24], ["incunablo", 27]], "harder": {"normal": {"levels": 3}, "hard": {"levels": 3, "ace": 1}}, "stamp": "claustro", "key": "linterna", "scene": "claustro", "needs": ["opositor", "doctoranda"]},
			{"id": "opositor", "at": [3, 5], "actor": "aprendiz", "facing": "right", "team": [["cuartillo", 23], ["farolera", 24]]},
			{"id": "doctoranda", "at": [9, 6], "actor": "aprendiza", "facing": "left", "team": [["birretin", 24], ["cuartillo", 25]]},
		],
		"finds": [{"id": "find_claustro", "at": [11, 2], "item": "bocata", "gives": {"bocata": 2, "tortilla": 1}, "text": "found_claustro"}],
		"obstacles": [{"id": "brasero_claustro", "at": [11, 5], "kind": "brasero", "elements": ["fuego", "rayo"], "rank": 1}],
		"signs": [{"at": [8, 1], "text": "sign_aula"}], "pictures": {},
		"over": [{"floor": [-1, -4], "picture": "patio_claustro"}],
		"looks": {"6": "pozo_claustro", "5": "puerta_aula", "4": "farol_claustro", "1": "banco_piedra", "2": "naranjo"},
		"wild": [], "night": [], "rare": "", "levels": [0, 0],
	},
	"complutum": {
		"tune": "campo", "scene": "campo", "town": "Alcalá de Henares",
		"rows": [
			"TTTTTTTTTTTTTTaaTTTTTTTTTTTTTT",
			"T.............aa......fffffffT",
			"T.,,,,,,,,....aaO.....f......T",
			"T.,,,,,,,,....aa.~~~~~a......T",
			"T.,,,,,,,,....aa......f......T",
			"Tv...........saa......fffffffT",
			"T..yxxxyxHyxyxxxyxHyx........T",
			"T.O.xxxxxxxxxxxxxxxxxx.v.RRRRT",
			"T...xxqqqqxxxxx@xxx@xx..oRRRRT",
			"T..yxxqqqqxxxxxxxxxxxx...BWDBT",
			"T...xxqqqqxxxxx@xxx@xH.O.....T",
			"T.OHxxxxxxRRRRxxxxxxxx...RRRRT",
			"T.,,,,,,,.BBBBaa.H.Hs.v..RRRRT",
			"T.,,,,,,,.....aa..,,,,,..BWDBT",
			"T.,,,,,,,..v..aav.,,,,,......T",
			"T.,,,,,,,....OQO..,,,,,..vdb.T",
			"T.............O..............T",
			"TTTTTTTTTTTTTTTTTTTTTTTTTTTTTT",
		],
		"exits": [{"at": [14, 0], "to": "alcala", "land": [4, 34]}, {"at": [15, 0], "to": "alcala", "land": [5, 34]}, {"at": [14, 15], "to": "galerias", "land": [3, 2], "stamp": "claustro", "notice": "road_needs_linterna"}],
		"npcs": [
			{"id": "arqueologa", "at": [15, 13], "actor": "senora", "facing": "left", "with": {"stamp": "claustro", "says": "arqueologa_luz"}},
			{"id": "excavador", "at": [5, 8], "actor": "chatarrero", "facing": "right", "team": [["legionin", 22], ["lagarrisco", 23]], "gives": "cantimplora"},
			{"id": "guia", "at": [12, 8], "actor": "exploradora", "facing": "left", "team": [["cuartillo", 23], ["legionin", 23], ["almendrin", 23]], "gives": "bocata"},
			{"id": "restaurador_mosaico", "at": [20, 2], "actor": "aprendiz", "facing": "down", "team": [["legionin", 22], ["birretin", 23]], "pays": 0.1, "gives": "tortilla"},
			{"id": "vecina_ruinas", "at": [24, 15], "actor": "patinadora", "facing": "up", "team": [["callejin", 22], ["farolera", 22]], "pays": 0.1, "gives": "pipas"},
		],
		"finds": [{"id": "find_complutum", "at": [26, 3], "item": "cantimplora", "gives": {"cantimplora": 3, "chupete": 1}, "text": "found_complutum"}],
		"obstacles": [{"id": "candado_complutum", "at": [22, 3], "kind": "candado", "elements": ["metal", "roca"], "rank": 1}],
		"signs": [{"at": [13, 5], "text": "sign_complutum"}, {"at": [20, 12], "text": "sign_paredon"}],
		"pictures": {"10,11": "paredon_4", "25,7": "brick_4", "25,11": "brick_4"},
		"over": [{"floor": [6, 8], "picture": "mosaico_barca"}, {"floor": [15, 8], "picture": "casa_pintada"}, {"foot": [15, 10], "picture": "cubierta_5"}],
		"looks": {"y": "columna_blanca", "H": "columna_rota", "d": "carretilla"}, "paving": "losas_foro",
		"wild": ["legionin", "almendrin", "callejin"], "night": ["nocturcio", "lucerna"], "rare": "castasca", "levels": [20, 23],
	},
	"galerias": {
		"tune": "barrio", "scene": "galeria",
		"rows": [
			"ZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZ",
			"ZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZ",
			"ZZQzzzzzzzzzzzZZZZZZZZZqqqqqZZ",
			"ZZzzzzzzzzzzzzZZZZZZZZZqqqqqZZ",
			"ZZZZZZZZZZZZzzZZZZZZzzzqqqqqZZ",
			"ZZZZZZZZZZZZzzZZZZZZzzzqqqqqZZ",
			"ZZZZZZZZZZZZzzZZZZZZzzZZZZZZZZ",
			"ZZZZZZZZZZZZzzZZZZZZzzZZZZZZZZ",
			"ZZZZzzzzzzzzzzzzzzzzzzZZZZZZZZ",
			"ZZZZzzzzzzzzzzzzzzzzzzZZZZZZZZ",
			"ZZZZzZZZZZZZZZZzZZZZzzZZZZZZZZ",
			"ZZZZzZZZZZZZZzzzzHZZzzZZZZZZZZ",
			"ZZZZzZZZzZZZZzzyzzZZzzZZZZZZZZ",
			"ZZZZzZZZzZZZZzzzzzZZzzZZZZZZZZ",
			"ZZZZzZZZzZZZZzzzzzZZzzZZZZZZZZ",
			"ZZZZZZZZzZZZZZZzZZZZzzZZZZZZZZ",
			"ZZZZZZZZzzzzzzzzzzzzzzzzzzzzzZ",
			"ZZZZZZZZzzzzzzzzzzzzzzzzzzzzzZ",
			"ZZZZZZZZZZZZZZZZZZZZZZZZZZZzzZ",
			"ZZZZZZZZZZZZZZZZZZZZZZZZZZZzzZ",
			"ZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZ",
			"ZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZ",
		],
		"exits": [{"at": [2, 2], "to": "complutum", "land": [14, 14]}, {"at": [27, 19], "to": "cerros", "land": [4, 2]}],
		"npcs": [
			{"id": "espeleologo", "at": [8, 2], "actor": "corredor", "facing": "down", "team": [["birretin", 23], ["legionin", 23]], "gives": "cantimplora"},
			{"id": "becaria_galerias", "at": [20, 12], "actor": "aprendiza", "facing": "right", "team": [["farolera", 24], ["centuron", 24]], "gives": "palomitas"},
			{"id": "perdido", "at": [14, 13], "actor": "viajero", "facing": "right", "team": [["tejagato", 24], ["bidoncol", 24]], "gives": "tortilla"},
		],
		"finds": [{"id": "find_galerias_1", "at": [4, 14], "item": "palomitas", "gives": {"palomitas": 3, "tortilla": 2}, "text": "found_galerias_1"}, {"id": "find_galerias_2", "at": [8, 12], "item": "cantimplora", "gives": {"cantimplora": 2, "bocata": 1}, "text": "found_galerias_2"}, {"id": "find_fosil_costilla", "at": [10, 17], "item": "fosil_costilla", "keeps": "fosil_costilla", "shown": "fosil_costilla", "gives": {}, "text": "found_fosil_costilla"}],
		"obstacles": [{"id": "candado_galerias", "at": [4, 11], "kind": "candado", "elements": ["metal", "roca"], "rank": 1}, {"id": "zanja_galerias", "at": [8, 14], "kind": "zanja", "elements": ["tierra", "roca"], "rank": 1}],
		"signs": [{"at": [5, 1], "text": "sign_galerias"}, {"at": [25, 1], "text": "sign_mosaico"}, {"at": [17, 11], "text": "sign_pozo"}], "pictures": {},
		"over": [{"floor": [23, 2], "picture": "mosaico_peces"}],
		"legends": [{"species": "mayriton", "sign": "sign_pozo", "rite": "pozo", "casts": 3, "late": "barrio", "shown": [18, 9], "grown": 1, "turned": true, "embers": [[16.6, 8.7], [15.9, 8.45], [15.2, 8.4], [14.5, 8.6], [13.9, 9.0], [13.3, 9.3], [12.7, 9.25], [12.3, 8.9], [12.2, 8.4]]}],
		"dark": true,
		"lair": "z",
		"one_in": 10,
		"looks": {"y": "columna", "H": "pozo_romano"},
		"wild": ["legionin", "callejin", "nocturcio", "farolera"], "night": [], "rare": "birretin", "levels": [21, 24],
	},
	"isla": {
		"tune": "campo", "scene": "humedal", "town": "Alcalá de Henares",
		"rows": [
			"TTTTTTTTTTTTTTTTTTTTTTTT",
			"T.o..,,,,...A..o..,,,,.T",
			"aaaaaaaaaaaaaaaaaaaaa..T",
			"aaaaaaaaaaaaaaaaaaaaa..T",
			"T.A..jaaj..RRRR..s..A..T",
			"TwwwwwkkwwwRRRRwwwwwwwww",
			"TwwwwwkkwwwBWWBwwwwwwwww",
			"Tww.sjaa..A....Ajjwwr^^^",
			"Tww.,,aaa.......b.wwr^^^",
			"Tww.,,aaa..RRR....wwr^^^",
			"Tww..Aaa...BDB...bwwr^^^",
			"Tww..,,,aaaaaaaa.jwwr^^^",
			"Twwww,,,,aa.,,,wwwwwr^^^",
			"Twwwwwww,.aa.jwwwwwwr^^^",
			"Twwwwwwwwwwkwwwwwwwwwwww",
			"Twwwwwwwww....wwwwwwwwww",
			"Twwwwwwwwwwwwwwwwwwwwwww",
		],
		"exits": [{"at": [0, 2], "to": "alcala", "land": [68, 29]}, {"at": [0, 3], "to": "alcala", "land": [68, 30]}],
		"npcs": [
			{"id": "pescadora_isla", "at": [16, 11], "actor": "hortelana", "facing": "right", "team": [["anadon", 23], ["barbazo", 23], ["ninfilla", 24]], "gives": "cantimplora"},
			{"id": "estudiante_isla", "at": [9, 7], "actor": "aprendiz", "facing": "down", "team": [["cuartillo", 22], ["almendrin", 22]], "pays": 0.1, "gives": "pipas"},
			{"id": "monitora_castillo", "at": [9, 10], "actor": "exploradora", "facing": "down", "team": [["tortillin", 22], ["anadon", 23]], "pays": 0.1, "gives": "tortilla"},
		],
		"finds": [{"id": "find_isla", "at": [11, 15], "item": "tortilla", "gives": {"tortilla": 2, "palomitas": 3}, "text": "found_isla"}],
		"obstacles": [{"id": "nidos_isla", "at": [11, 14], "kind": "nidos", "elements": ["viento"], "rank": 1, "techniques": ["campanada"]}],
		"signs": [{"at": [4, 7], "text": "sign_isla"}, {"at": [17, 4], "text": "sign_compuertas"}],
		"pictures": {"11,4": "compuertas_4", "11,9": "castillo_juegos_3"},
		"over": [{"floor": [21, 7], "picture": "cortado_isla"}],
		"wild": ["cigona", "patuco", "cuartillo"], "night": ["nocturcio"], "rare": "tortillin", "levels": [20, 23],
	},
	"cerros": {
		"tune": "campo", "scene": "carcavas", "town": "Alcalá de Henares",
		"rows": [
			"TTTTTATAATAAATAATAATATTTTTTT",
			"TOOOOjwwwwwwwwwwwwwwjA.A...T",
			"TOQaaaaaaas.iiiiiiiii.,,,,.T",
			"TOO..o..aa..i:S:::::i.,,,,.T",
			"T.RRRRR.aaO.iiiiiiiii.,,,,.T",
			"T.BBBBB.aa..^^^^Q^^^^.,,,,.T",
			"T.,,,,,.aa..^^^^Q^^^^.....mT",
			"T.,,,,,.aa.m.....s...o.....T",
			"T.,,,,,.aaaaaaaaaaaaaaaa.rrT",
			"T.......aaaaaaaaaaaaaaaa.OrT",
			"T....o...m.......o....aa.rCT",
			"T.,,,,,,,,.RRRRRRRR.m.aa.CrT",
			"T.,,,,,,,,.RRRRRRRR...aa.rCT",
			"T.,,,,,,,,..,,,,,,,,,.aa.CrT",
			"T.,,,,,,,,..,,,,,,,,,.aa.rCT",
			"T.,,,,,,,,.m,,,,,,,,,.aa.CrT",
			"Tr.v..m.v..r.m.v..r.m.aa.rCT",
			"TTTTTTTTTTTTTTTTTTTTTTaaTTTT",
		],
		"exits": [{"at": [2, 2], "to": "galerias", "land": [27, 18]}, {"at": [22, 17], "to": "villalbilla", "land": [3, 1]}, {"at": [23, 17], "to": "villalbilla", "land": [4, 1]}],
		"npcs": [
			{"id": "solitario", "at": [3, 10], "actor": "jubilado", "facing": "right", "says": "friend_hint", "grows": "friend"},
			{"id": "senderista_cerros", "at": [10, 7], "actor": "exploradora", "facing": "left", "team": [["raposin", 24], ["aceitun", 25]], "gives": "cantimplora"},
			{"id": "cabrero", "at": [20, 10], "actor": "remero", "facing": "up", "team": [["cabrasa", 26], ["cabrasa", 27]], "gives": "bocata"},
			{"id": "ciclista_cerros", "at": [24, 7], "actor": "ciclista", "facing": "down", "team": [["raposin", 24], ["gravilla", 25]], "pays": 0.1, "gives": "cantimplora"},
			{"id": "pajarera_cerros", "at": [10, 12], "actor": "exploradora", "facing": "up", "team": [["planeon", 25], ["espartin", 24]], "pays": 0.1, "gives": "palomitas"},
		],
		"finds": [{"id": "find_cerros", "at": [19, 3], "item": "tortilla"}, {"id": "find_fosil_pata", "at": [11, 14], "item": "fosil_pata", "keeps": "fosil_pata", "shown": "fosil_pata", "gives": {}, "text": "found_fosil_pata"}],
		"signs": [{"at": [10, 2], "text": "sign_cerros"}, {"at": [17, 7], "text": "sign_eccehomo"}], "pictures": {"2,4": "barranco_5", "11,11": "cerro_rojo_8"},
		"looks": {"T": "retama", "C": "pino", "S": "vertice", "^": "carcava", "m": "esparto"}, "dry": true, "around": "scrub",
		"wild": ["raposin", "espartin", "barrizal", "olivarro"], "night": ["trasnochon", "duquin"], "rare": "miliarin", "levels": [23, 26],
	},
	"villalbilla": {
		"tune": "barrio", "scene": "plaza",
		"rows": [
			"TTTaaTTTTTTTTTTTTTTTTTTTTTTTTT",
			"T.saa.^^^^^^^^^^^^^^^^^^^^^^^T",
			"T..aa......RRRRRRR...........T",
			"T..aa.RRRR.RRRRRRR.RRRR.RRRRRT",
			"T..aa.RRRR.RRRRRRR.RRRR.RRRRRT",
			"T..aa.BWDB.BWWDWWB.BWDB.BWDWBT",
			"Ts.aa..aa..xxxxxxx..aa.xsxxxxT",
			"aaaaaaaaaaaaaaaaaaaaaaaaaaaaaa",
			"aaaaaaaaaaaaaaaaaaaaaaaaaaaaaa",
			"T.o.........aa.......l.....b.T",
			"T..X...RRRR.aaRRRRRR.A.b...A.T",
			"T.v.v..RRRR.aaRRRRRR..A.....oT",
			"T......BWDB.aaBWWWWB......A..T",
			"T.v.v...aa.saawwwwwx.A...o...T",
			"T......o.v..aaa..o....r......T",
			"T..........oaas.....o........T",
			"T.RRRR.RRRR.aa.RRRRRR.RRRR.A.T",
			"T.RRRR.RRRR.aa.RRRRRR.RRRR...T",
			"T.BWDBlBWDB.aa.BDWWDBlBWDB.o.T",
			"TaaaaaaaaaaaaaaaaaaaaaaaaaaaaT",
			"T............................T",
			"TTTTTTTTTTTTTTTTTTTTTTTTTTTTTT",
		],
		"exits": [{"at": [3, 0], "to": "cerros", "land": [22, 16]}, {"at": [4, 0], "to": "cerros", "land": [23, 16]}, {"at": [29, 7], "to": "carcavas", "land": [1, 9]}, {"at": [29, 8], "to": "carcavas", "land": [1, 10]}, {"at": [0, 7], "to": "los_hueros", "land": [28, 9]}, {"at": [0, 8], "to": "los_hueros", "land": [28, 10]}],
		"npcs": [
			{"id": "tendero_villalbilla", "at": [8, 6], "actor": "tendero", "facing": "down", "name": "tendero", "shop": ["pipas", "palomitas", "chupete", "bocata", "tortilla", "cantimplora"]},
			{"id": "vet_villalbilla", "at": [21, 6], "actor": "veterinaria", "facing": "down", "name": "vet", "vet": true},
			{"id": "lavandera", "at": [13, 13], "actor": "hortelana", "facing": "right", "team": [["cubillo", 25], ["madejo", 26]], "gives": "cantimplora"},
			{"id": "abuela_hueros", "at": [20, 9], "actor": "abuela", "facing": "left", "name": "abuela_tortilla", "says": "abuela_hueros"},
			{"id": "nino_hueros", "at": [3, 9], "actor": "nino", "facing": "right", "name": "nino", "says": "nino_hueros"},
			{"id": "olivarero", "at": [5, 12], "actor": "chatarrero", "facing": "left", "team": [["aceitun", 25], ["cardillo", 25]], "pays": 0.1, "gives": "tortilla"},
			{"id": "patinadora_villalbilla", "at": [23, 9], "actor": "patinadora", "facing": "left", "team": [["cigona", 25], ["cubillo", 26]], "pays": 0.1, "gives": "cantimplora"},
			{"id": "alguacil_villalbilla", "at": [27, 6], "actor": "guardia", "facing": "down", "name": "alguacil", "says": "alguacil_villalbilla"},
			{"id": "vecina_baja", "at": [11, 18], "actor": "vecina", "facing": "down", "name": "vecina", "says": "vecina_baja"},
			{"id": "abuelo_baja", "at": [26, 18], "actor": "abuelo", "facing": "left", "name": "abuelo", "says": "abuelo_baja"},
		],
		"finds": [{"id": "find_villalbilla", "at": [23, 12], "item": "palomitas"}],
		"signs": [{"at": [2, 1], "text": "sign_hueros"}, {"at": [11, 13], "text": "sign_lavadero"}, {"at": [24, 6], "text": "sign_ayto_villalbilla"}, {"at": [14, 15], "text": "sign_calle_baja_villalbilla"}, {"at": [1, 6], "text": "sign_a_los_hueros"}], "pictures": {"6,3": "shop_4", "11,2": "iglesia_hastial_7", "19,3": "vet_4", "7,10": "casa_4", "14,10": "lavadero_6", "24,3": "casa_5", "2,16": "casa_4", "7,16": "chalet_4", "15,16": "adosados_b_6", "22,16": "casa_4"},
		"looks": {"T": "retama", "^": "carcava"}, "dry": true, "around": "scrub",
		"wild": [], "night": [], "rare": "", "levels": [0, 0],
	},
	"los_hueros": {
		"tune": "barrio", "scene": "plaza",
		"rows": [
			"TTTTTTTTTTTTTTTTTTTTTTTTTTTTTT",
			"T^^^^^^^^^^^^^^^^^^^^^^^^^^^^T",
			"T............................T",
			"T.......s......A....A........T",
			"T.RRRRRR..RRRRR.RRRR.RRRRRR..T",
			"T.RRRRRRo.RRRRR.RRRR.RRRRRRo.T",
			"T.BDWWDB..BWDWB.BWDB.BDWWDB..T",
			"T..o.........o..........o....T",
			"TaaaaaaaalaaaaaEaaaalaaaaaaHaT",
			"Taaaaaaaaaaaaaaaaaaaaaaaaaaaaa",
			"Taaaaaaaaaaaaaaaaaaaaaaaaaaaaa",
			"T........aaC.....Caa........sT",
			"TsA.....AaaxxxxxxxaaoRRRRRR..T",
			"T........aaxxxFxxxaa.RRRRRR..T",
			"T....P...aaxxxxxxxaa.RRRRRR..T",
			"T........aaxbxxxbxaa.BWDWWB..T",
			"T.A....b.aa.......aas.o...o.AT",
			"TaaaaaaaaaaaaaaaaaaaaaaaaaaaaT",
			"T...o..C....o..C.....o.......T",
			"TTTTTTTTTTTTTTTTTTTTTTTTTTTTTT",
		],
		"exits": [{"at": [29, 9], "to": "villalbilla", "land": [1, 7]}, {"at": [29, 10], "to": "villalbilla", "land": [1, 8]}],
		"npcs": [
			{"id": "vecino_hueros", "at": [5, 8], "actor": "vecino", "facing": "down", "name": "vecino", "says": "vecino_hueros"},
			{"id": "nina_hueros", "at": [6, 14], "actor": "nina", "facing": "left", "name": "nina", "says": "nina_hueros"},
			{"id": "lectora_hueros", "at": [15, 14], "actor": "jubilada", "facing": "left", "name": "vecina", "says": "lectora_hueros"},
			{"id": "paseante_hueros", "at": [24, 17], "actor": "joven", "facing": "up", "name": "vecino", "says": "paseante_hueros"},
			{"id": "ciclista_hueros", "at": [14, 10], "actor": "ciclista", "facing": "up", "team": [["cardillo", 25], ["aceitun", 26]], "pays": 0.1, "gives": "cantimplora"},
			{"id": "exploradora_hueros", "at": [3, 15], "actor": "exploradora", "facing": "right", "team": [["madejo", 26], ["cigona", 25]], "pays": 0.1, "gives": "pipas"},
			{"id": "hipolito", "at": [13, 13], "actor": "pescador", "facing": "right", "team": [["anadon", 25, ["savia", "chorro", "rafaga"]], ["charquin", 25, ["parrillada", "lodazo", "guardia"]], ["barbazo", 26, ["pinza", "buche", "chatarrazo"]]], "pays": 0.1, "dojo": "aguantar"},
		],
		"finds": [{"id": "find_hueros", "at": [27, 3], "item": "palomitas"}],
		"signs": [{"at": [28, 11], "text": "sign_los_hueros"}, {"at": [8, 3], "text": "sign_iglesia_hueros"}, {"at": [1, 12], "text": "sign_parque_hueros"}, {"at": [20, 16], "text": "sign_fuente_hueros"}], "pictures": {"2,4": "adosados_c_6", "10,4": "iglesia_hueros_5", "21,4": "adosados_crema_b_6", "16,4": "chalet_4", "21,12": "casa_cultura_6"},
		"looks": {"T": "retama", "^": "carcava", "C": "platano", "E": "coche_blanco", "H": "coche_rojo"}, "dry": true, "around": "scrub",
		"wild": [], "night": [], "rare": "", "levels": [0, 0],
	},
	"carcavas": {
		"tune": "campo", "scene": "carcavas", "town": "Los Santos de la Humosa",
		"rows": [
			"TTTTTTTTTTTTTTTTTTaaTTTTTTTTTT",
			"TRRRRRRRRa,,,,,,a^aasTTTTTTTTT",
			"TRRRRRRRRa,,,,,,aaaaaTTTTTTTTT",
			"TRRRRRRRRaavaaOaa^aaaRRRRRRRRT",
			"TRRRRRRRR^^^^^^^^^^aaRRRRRRRRT",
			"TBBBBBBBB^^^^^^^^^^aaRRRRRRRRT",
			"TBBBBBBBB^^^^^^^^^^aaBBBBBBBBT",
			"Taaaaaavama^^aaaaaaaaasaaaaamT",
			"Tasaaaaaaaa^^a,,,,,aaaaaaaaaaT",
			"aaaaaaaaaaaaaa,,,,,aaaaCaaaaaT",
			"aaaaaaaaaaa^^a,,,,,avaaaaaamaT",
			"T^^aa^^^^^^^^^^^^^^^^^^^^^aa^T",
			"T^^aa^^^^^^^^^^^^^^^^^^^^^aa^T",
			"T^^aa^^^^^^^^^^^^^^^^^^^^^aa^T",
			"TaaaaaaaaaaaaaaaaaaaaaaaaaaaaT",
			"TaaaaaaaaaaavaaaaaaaaaaaaaaaaT",
			"T^^^^^aaaaaaaaaAaAaAaAaAaAaAaT",
			"Taaaa^aHHHHaaa,,,,,,,,,,,,,,aT",
			"TaaaaaaaaaaGaa,,,,,,,,,,,,,,aT",
			"Taaaa^aaaaaMaaaAaAaAaAaAaAaAaT",
			"TaOva^ayaaaOaa,,,,,,,,,,,,,,aT",
			"TaaaaaaaaOaaamaaavaaaaamaavaaT",
			"TTTTTTTTTTTTTTTTTTTTTTTTTTTTTT",
		],
		"exits": [{"at": [0, 9], "to": "villalbilla", "land": [28, 7]}, {"at": [0, 10], "to": "villalbilla", "land": [28, 8]}, {"at": [18, 0], "to": "lossantos", "land": [13, 16]}, {"at": [19, 0], "to": "lossantos", "land": [14, 16]}],
		"npcs": [
			{"id": "geologo", "at": [8, 15], "actor": "viajero", "facing": "left", "team": [["yesin", 26], ["lagarrisco", 26], ["miliarin", 25]], "gives": "tortilla"},
			{"id": "ciclista_carcavas", "at": [20, 14], "actor": "ciclista", "facing": "left", "team": [["raposin", 27], ["cristalejo", 28]], "gives": "cantimplora"},
			{"id": "antenista", "at": [20, 3], "actor": "chatarrero", "facing": "left", "team": [["radiogrillo", 28], ["bidoncol", 27]], "gives": "bocata"},
			{"id": "pintora_carcavas", "at": [22, 9], "actor": "aprendiza", "facing": "right", "team": [["cristalejo", 27], ["espartin", 26]], "pays": 0.1, "gives": "palomitas"},
			{"id": "fosiles_carcavas", "at": [9, 18], "actor": "aprendiz", "facing": "down", "team": [["yesin", 25], ["gravilla", 25], ["lagarrisco", 26]], "pays": 0.1, "gives": "bocata"},
		],
		"finds": [{"id": "find_carcavas", "at": [10, 3], "item": "palomitas", "gives": {"palomitas": 2, "cantimplora": 2}, "text": "found_carcavas"}, {"id": "find_socavon", "at": [2, 18], "item": "tortilla", "gives": {"tortilla": 3, "chupete": 1}, "text": "found_socavon"}, {"id": "find_fosil_caparazon", "at": [12, 18], "item": "fosil_caparazon", "keeps": "fosil_caparazon", "shown": "fosil_caparazon", "gives": {}, "text": "found_fosil_caparazon"}],
		"obstacles": [{"id": "zanja_carcavas", "at": [12, 9], "kind": "zanja", "elements": ["tierra", "roca"], "rank": 1}, {"id": "secano_carcavas", "at": [17, 2], "kind": "secano", "elements": ["agua", "planta"], "rank": 1}, {"id": "socavon_carcavas", "at": [5, 18], "kind": "socavon", "elements": ["tierra"], "rank": 1, "techniques": ["atolladero"]}],
		"signs": [{"at": [20, 1], "text": "sign_anchuelo"}, {"at": [2, 8], "text": "sign_carcavas"}, {"at": [22, 7], "text": "sign_carcava_grande"},
			{"at": [15, 6], "text": "look_abejarucos"}, {"at": [9, 13], "text": "look_buho"}, {"at": [4, 6], "text": "look_pena"}, {"at": [23, 9], "text": "look_caballete"}, {"at": [9, 17], "text": "look_fosiles"}],
		"pictures": {"1,1": "pena_bermeja_8", "21,3": "carcava_grande_8"},
		"over": [{"at": [14, 4.1], "picture": "abejarucos"}, {"at": [9, 12], "picture": "hueco_buho"}],
		"looks": {"T": "retama", "^": "carcava_estratos", "m": "esparto", "A": "olive", "C": "caballete", "H": "valla_obras", "y": "cono", "G": "cubo_llana", "M": "monton_tierra"}, "dry": "gold", "around": "scrub",
		"pale": true,
		"wild": ["yesin", "raposin", "espartin", "barrizal"], "night": ["trasnochon", "duquin"], "rare": "miliarin", "levels": [24, 27],
	},
	"lossantos": {
		"tune": "barrio", "scene": "plaza",
		"rows": [
			".maam.......................",
			"T.aafffffffffffffff..ffffffT",
			"T.aa.......s..b...b.b..Ms..T",
			"T.aaRRRRRRR................T",
			"T.aaRRRRRRR................T",
			"T.aaRRRRRRR.RRRR.RRRRR.RRRRT",
			"T.aaBWWDWWB.RRRR.RRRRR.RRRRT",
			"T.aaiiiiiii.BWDB.BWDWB.BWDBT",
			"T.aa^^^Q^^^..aa..o.a.s..aa.T",
			"T.aaaaaaaaaaaaaaaaaaaaaaaaaT",
			"T.aaaaaaaaaaaaaaaaaaaaaaaaaT",
			"T.....lxxxxxxxxxl.........bT",
			"T.RRRR.xxxxFxxxx...RRRRRR..T",
			"T.RRRR.xxxxxxxxx...RRRRRR..T",
			"T.BWDB.xxxxxxxxx...BWDDWB..T",
			"T..aa........aas....xxxx...T",
			"T.o..r..v.o..aa..C.r.o..r.vT",
			"TTTTTTTTTTTTTaaTTTTTTTTTTTTT",
		],
		"exits": [{"at": [19, 7], "to": "yeseria", "land": [5, 7]}, {"at": [13, 17], "to": "carcavas", "land": [18, 1]}, {"at": [14, 17], "to": "carcavas", "land": [19, 1]}, {"at": [2, 0], "to": "ermita", "land": [11, 20]}, {"at": [3, 0], "to": "ermita", "land": [12, 20]}],
		"npcs": [
			{"id": "tendero_santos", "at": [14, 8], "actor": "tendero2", "facing": "down", "name": "tendero", "shop": ["pipas", "palomitas", "chupete", "bocata", "tortilla", "cantimplora"]},
			{"id": "vet_santos", "at": [25, 8], "actor": "vet", "facing": "down", "name": "vet", "vet": true},
			{"id": "jubilado_visera", "at": [13, 2], "actor": "jubilado", "facing": "up", "name": "jubilado", "says": "jubilado_visera"},
			{"id": "vecina_santos", "at": [5, 15], "actor": "vecina", "facing": "down", "name": "vecina", "says": "vecina_santos"},
			{"id": "peregrino_santos", "at": [16, 2], "actor": "peregrino", "facing": "up", "name": "peregrino", "says": "peregrino_santos"},
			{"id": "chaval_santos", "at": [17, 12], "actor": "corredor", "facing": "left", "team": [["espartin", 27], ["raposin", 28]], "gives": "palomitas"},
			{"id": "actriz_santos", "at": [21, 15], "actor": "hortelana", "facing": "down", "team": [["sedalia", 27], ["tejagato", 27]], "pays": 0.1, "gives": "tortilla"},
			{"id": "parapente_santos", "at": [21, 3], "actor": "viajero", "facing": "up", "team": [["planeon", 27], ["vencejet", 27]], "pays": 0.1, "gives": "palomitas"},
		],
		"finds": [{"id": "find_santos", "at": [25, 15], "item": "cantimplora"}, {"id": "find_penasco", "at": [20, 1], "item": "bocata", "gives": {"bocata": 2, "palomitas": 3}, "text": "found_penasco"}],
		"obstacles": [{"id": "penasco_santos", "at": [19, 1], "kind": "penasco", "elements": ["roca"], "rank": 1, "techniques": ["cantazo"]}],
		"signs": [{"at": [11, 2], "text": "sign_visera"}, {"at": [15, 15], "text": "sign_santos"}, {"at": [21, 8], "text": "sign_yeseria"}, {"at": [24, 2], "text": "sign_antenas"}], "pictures": {"4,3": "iglesia_santos_7", "12,5": "shop_4", "17,5": "casa_5", "23,5": "vet_4", "2,12": "casa_4", "19,12": "casa_cultura_6"},
		"looks": {"M": "antenas", "T": "retama", "C": "pino", "^": "carcava", "m": "esparto"}, "dry": true, "around": "scrub",
		"over": [{"foot": [14, 0], "picture": "vista_henares", "centred": true}], "lookout": 5,
		"wild": [], "night": [], "rare": "", "levels": [0, 0],
	},
	"yeseria": {
		"tune": "barrio", "scene": "yeseria",
		"rows": [
			"NNNNNNNNNNN",
			"NY4YY5YY4YN",
			"NnnnnnnnnnN",
			"N6nnnnnnn6N",
			"NnnnnnnnnnN",
			"NnnnnnnnnnN",
			"N1nnnnnnn1N",
			"NnnnnnnnnnN",
			"NNNNNnNNNNN",
		],
		"exits": [{"at": [5, 8], "to": "lossantos", "land": [19, 8]}],
		"npcs": [
			{"id": "casimiro", "at": [5, 2], "actor": "casimiro", "facing": "down", "team": [["yesin", 23], ["barrizal", 24], ["raposin", 25], ["espartin", 27], ["alpargaton", 31]], "harder": {"normal": {"levels": 3}, "hard": {"levels": 3}}, "stamp": "yeso", "key": "cana", "scene": "yeseria", "needs": ["peon", "enlucidora"]},
			{"id": "peon", "at": [3, 4], "actor": "aprendiz", "facing": "down", "team": [["yesin", 27], ["barrizal", 28]]},
			{"id": "enlucidora", "at": [7, 4], "actor": "aprendiza", "facing": "down", "team": [["raposin", 28], ["centuron", 29]]},
		],
		"signs": [{"at": [3, 1], "text": "sign_molde"}], "pictures": {},
		"looks": {"5": "moldes_yeso", "4": "window", "6": "sacos_yeso", "1": "cubo_llana"},
		"wild": [], "night": [], "rare": "", "levels": [0, 0],
	},
	"ermita": {
		"tune": "campo", "scene": "humedal", "town": "Los Santos de la Humosa",
		"rows": [
			"TTTTTTTTTTTaaTTTTTTTTTTT",
			"TA.A...A.A.aa.A....A.A.T",
			"T....A.....aa....A.....T",
			"TwwwwwwwwwwkkwwwwwwwwwwT",
			"TwwwwwwwwwwkkwwwwwwwwwwT",
			"TwwwwwwwwwwkkwwwwwwwwwwT",
			"TjjjjjjjjjjaajjjjjjjjjjT",
			"T......b...aas.RRRRRRR.T",
			"T,,,.......aa..RRRRRRR.T",
			"T,,,aaaaaaaaa..RRRRRRR.T",
			"T,,,aa.........BWWDWWB.T",
			"T,,,aa..C........aa....T",
			"T...aa...........aa..C.T",
			"T.C.aaaaaaaaaaaaaaaaa..T",
			"T.................aa...T",
			"T..,,,,,,,....o...aa.C.T",
			"T..,,,,,,,s.......aa...T",
			"T..,,,,,,,.aaaaaaaaa...T",
			"T..,,,,,,,.aa......$$$$T",
			"TT.........aa.,,,,.$$$$T",
			"T..o...r...aa.,,,,.$$$$T",
			"TTTTTTTTTTTaaTTTTTTTTTTT",
		],
		"exits": [{"at": [11, 21], "to": "lossantos", "land": [2, 1]}, {"at": [12, 21], "to": "lossantos", "land": [3, 1]}, {"at": [11, 0], "to": "galiana", "land": [13, 18], "stamp": "yeso", "notice": "road_needs_yeso"}, {"at": [12, 0], "to": "galiana", "land": [14, 18], "stamp": "yeso", "notice": "road_needs_yeso"}],
		"npcs": [
			{"id": "santero", "at": [16, 11], "actor": "abuelo", "facing": "down", "name": "santero", "says": "santero"},
			{"id": "pescador_humosa", "at": [9, 7], "actor": "pescador", "facing": "up", "team": [["barbazo", 27], ["gravilla", 28], ["barbazo", 28]], "gives": "cantimplora"},
			{"id": "pastora_ermita", "at": [7, 12], "actor": "hortelana", "facing": "down", "team": [["cabrasa", 26], ["espartin", 27]], "pays": 0.1, "gives": "bocata"},
			{"id": "corredor_ermita", "at": [13, 18], "actor": "corredor", "facing": "left", "team": [["barrizal", 26], ["raposin", 27]], "pays": 0.1, "gives": "cantimplora"},
		],
		"finds": [{"id": "find_ermita", "at": [2, 12], "item": "bocata"}],
		"signs": [{"at": [10, 16], "text": "sign_ermita"}, {"at": [13, 7], "text": "sign_puente_humosa"}], "pictures": {"15,7": "ermita_humosa_7"},
		"looks": {"T": "encina", "C": "encina"}, "dry": true, "around": "scrub",
		"fish": {"wild": ["barbazo", "anadon"], "rare": "ninfilla", "levels": [23, 25]},
		"wild": ["espartin", "anadon", "raposin", "sedalia"], "night": ["trasnochon"], "rare": "tortillin", "levels": [24, 27],
	},
	"galiana": {
		"tune": "campo", "scene": "campo", "town": "Meco",
		"rows": [
			"$$$$$$$$$$$$$~~$$$$$$$$$$$$$",
			"$...........~~~~...........$",
			"$.fffffff.v.~~~~..,,,,,,,,I$",
			"$.fcccccf...~~~~..,,,,,,,,.$",
			"$.fM........~~~~b.,,,,,,,,I$",
			"$.fcccccf...~~~~..,,,,,,,,.$",
			"$.fffffff...~~~~..,RRRRR,,.$",
			"$...........~~~~...RRRRR...$",
			"$o........yw~~~~.OsBWDWB.v.$",
			"$.........yw~~~~...........$",
			"$ffffffffffff~fffffffff..ff$",
			"$...........~~~~...........$",
			"$.$$$$$$$...~~~~..~~~~~~~~.$",
			"$.$$$$$$$...~~~~..~v~~v~~v.$",
			"$.$$$$$$$.v.~~~~..~~~~~~~~.$",
			"$...........~~~~..~v~~v~~v.$",
			"$.cvcvcvc...~~~~..~~~~~~~~.$",
			"$.cvcvcvco..~~~~so...P.....$",
			"$...........~~~~........h.h$",
			"TTTTTTTTTTTTT~~TTTTTTTTTTTTT",
		],
		"exits": [{"at": [13, 19], "to": "ermita", "land": [11, 1]}, {"at": [14, 19], "to": "ermita", "land": [12, 1]}, {"at": [13, 0], "to": "apeadero", "land": [13, 12]}, {"at": [14, 0], "to": "apeadero", "land": [14, 12]}],
		"npcs": [
			{"id": "pastor_galiana", "at": [22, 11], "actor": "remero", "facing": "left", "team": [["cabrasa", 29], ["barrizal", 29], ["espartin", 30]], "gives": "bocata", "brings": "mastuelo"},
			{"id": "segadora", "at": [9, 7], "actor": "hortelana", "facing": "right", "team": [["chicharrin", 29], ["olivarro", 28]], "gives": "cantimplora"},
			{"id": "trashumante", "at": [16, 14], "actor": "viajero", "facing": "left", "team": [["sedalia", 30], ["raposal", 31]], "gives": "tortilla"},
			{"id": "colmenera", "at": [26, 3], "actor": "hortelana", "facing": "left", "team": [["espartin", 30], ["sedalia", 30]], "pays": 0.1, "gives": "chupete"},
			{"id": "tractorista", "at": [19, 17], "actor": "chatarrero", "facing": "left", "team": [["barrizal", 30], ["miliarin", 31]], "pays": 0.1, "gives": "bocata"},
		],
		"finds": [{"id": "find_bandada", "at": [4, 4], "item": "tortilla", "gives": {"tortilla": 2, "cantimplora": 2}, "text": "found_bandada"}],
		"obstacles": [{"id": "rebano_galiana", "at": [13, 10], "kind": "rebano", "elements": ["agua", "planta"], "rank": 2}, {"id": "bandada_galiana", "at": [8, 4], "kind": "bandada", "elements": ["oscuridad", "viento"], "rank": 2}],
		"signs": [{"at": [16, 17], "text": "sign_galiana"}, {"at": [18, 8], "text": "sign_tractor"}], "pictures": {"19,6": "farm_5"},
		"over": [{"at": [-14, -5], "picture": "autovia", "tiles": [56, 5]}, {"at": [12, -1.25], "picture": "autovia_paso"}],
		"looks": {"M": "espantapajaros", "y": "abrevadero", "I": "colmenas", "P": "tractor"},
		"wild": ["chicharrin", "planeon", "barrizal", "vellocin"], "night": ["trasnochon", "duquin"], "rare": "miliarin", "levels": [27, 30],
	},
	"apeadero": {
		"tune": "campo", "scene": "estacion", "town": "Meco",
		"rows": [
			"$$$$$$$$$$$$$$$$$$$$$$$$$$$$",
			"$.RRRRRR..,,,,,,,..RRRRRR$$$",
			"$.RRRRRR..,,,,,,,..RRRRRR$$$",
			"$.BBBBBB..,,,,,,,..BBBBBB$$$",
			"------------------.s.....M$$",
			"---------------S--.........$",
			"$A.F..bRRRR..-----....sRRRR$",
			"$......RRRR..--........RRRR$",
			"$A....lBWDB.s--.o......BWDB$",
			"$pppppppppppppppppppypppppp$",
			"ttttttttttttt--ttttttttttttt",
			"ttttttttttttt--ttttttttttttt",
			"$pppppppppppp--pppppppp$$$$$",
			"$$$$$$$$$$$$$~~$$$$$$$$$$$$$",
		],
		"exits": [{"at": [13, 13], "to": "galiana", "land": [13, 1]}, {"at": [14, 13], "to": "galiana", "land": [14, 1]}, {"at": [0, 4], "to": "llanos", "land": [58, 5]}, {"at": [0, 5], "to": "llanos", "land": [58, 6]}],
		"npcs": [
			{"id": "revisor_meco", "at": [10, 9], "actor": "revisor", "facing": "down", "name": "revisor", "says": "revisor_meco", "with": {"flag": "league_champion", "says": "revisor_tren"}},
			{"id": "viajera_apeadero", "at": [4, 9], "actor": "exploradora", "facing": "down", "team": [["retrasin", 30], ["extravion", 31]], "gives": "palomitas"},
			{"id": "izan_apeadero", "at": [11, 9], "actor": "rival", "facing": "down", "name": "rival", "team": [["trasnochon", 26], ["vencejet", 26], ["incunablo", 27]], "rival": 28},
			{"id": "abuelo_fuente", "at": [4, 6], "actor": "abuelo", "facing": "left", "name": "abuelo", "says": "abuelo_fuente"},
			{"id": "cantinera_apeadero", "at": [21, 7], "actor": "tendera", "facing": "down", "name": "tendero", "shop": ["bocata", "tortilla", "cantimplora"]},
			{"id": "carretillera", "at": [9, 3], "actor": "soldadora", "facing": "down", "team": [["radiogrillo", 30], ["retrasin", 31]], "pays": 0.1, "gives": "cantimplora"},
			{"id": "ferroviario", "at": [22, 12], "actor": "revisor", "facing": "up", "team": [["extravion", 31], ["retrasin", 31]], "pays": 0.1, "gives": "palomitas"},
		],
		"finds": [{"id": "find_apeadero", "at": [19, 7], "item": "cantimplora"}],
		"signs": [{"at": [12, 8], "text": "sign_apeadero"}, {"at": [20, 9], "text": "sign_cartel_meco"}, {"at": [19, 4], "text": "sign_naves"}, {"at": [25, 4], "text": "sign_camion"}, {"at": [15, 5], "text": "sign_glorieta"}, {"at": [22, 6], "text": "sign_parada"}], "legends": [{"species": "travesierpe", "sign": "sign_parada", "rite": "parada", "night": true, "shakes": true, "shown": [22, 10], "grown": 1, "rises": "travesierpe_alza", "body": {"picture": "via_viva", "at": [23, 10]}}], "pictures": {"7,6": "parada_4", "2,1": "nave_6", "19,1": "nave_6", "23,6": "quiosco_4"},
		"over": [{"at": [15, 7.75], "picture": "marquesina_4"}, {"at": [3, 10.75], "picture": "marquesina_4"}],
		"looks": {"M": "camion", "S": "glorieta_vacia", "y": "cartel_meco"},
		"wild": ["chicharrin", "barrizal", "radiogrillo"], "night": ["retrasin", "farolera"], "rare": "", "levels": [28, 31],
	},
	"llanos": {
		"tune": "campo", "scene": "campo", "town": "Meco",
		"rows": [
			"$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$####$$$$$$$$$$$$$",
			"$...,,,,,,....,,,,,,,.$$$$$$$$$$RRRR,,,,,,,####,,,,,,,.$$$$$",
			"$OOO,,,,,,..v.,,,,,,,.$$$$$$$$$$RRRR,,,,,,,####,,,,,,,.$$$$$",
			"$...,,,,,,....,,,,o,,.$$$$$$$$$$BWDB,,,,,,,####,,,,,,,.$$$$$",
			"$OOO..s..............s.........s.s........s####........s.s.$",
			"------------------------------------------------------------",
			"------------------------------------------------------------",
			"$.......,,,,,,,..jaaaaaaaas.M.,,,,,,.......####...,,,,,,...$",
			"$.RRRRRR,,,,,,,..aaaOaaaajb...,,,,,,.....O.####...,,,,,,...$",
			"$.RRRRRR,,,,,,,..aaaaaaaaj....,,,,,,.h.h..A####...,,,,,,...$",
			"$.BBBBBB,,,,,,,..jaaaaaaj.....,,,,,,.......####.P.,,,,,,.v.$",
			"$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$####$$$$$$$$$$$$$",
		],
		"exits": [{"at": [59, 5], "to": "apeadero", "land": [1, 4]}, {"at": [59, 6], "to": "apeadero", "land": [1, 5]}, {"at": [0, 5], "to": "meco", "land": [28, 16]}, {"at": [0, 6], "to": "meco", "land": [28, 17]}],
		"npcs": [
			{"id": "corredor_llanos", "at": [52, 4], "actor": "corredor", "facing": "down", "team": [["barrizal", 31], ["retrasin", 31]], "gives": "cantimplora"},
			{"id": "ornitologa", "at": [34, 7], "actor": "exploradora", "facing": "up", "team": [["vencejet", 31], ["campanaria", 32]], "gives": "palomitas"},
			{"id": "acampado", "at": [29, 7], "actor": "viajero", "facing": "down", "team": [["barrizal", 30], ["charquin", 30]], "gives": "tortilla"},
			{"id": "caminante_llanos", "at": [27, 8], "actor": "joven", "facing": "left", "name": "caminante", "says": "caminante_llanos"},
			{"id": "ciclista_llanos", "at": [16, 7], "actor": "ciclista", "facing": "up", "team": [["radiogrillo", 30], ["achicharron", 30]], "gives": "bocata"},
			{"id": "alondrera", "at": [12, 3], "actor": "exploradora", "facing": "down", "team": [["planeon", 31], ["espartin", 30]], "pays": 0.1, "gives": "pipas"},
			{"id": "cosechadora", "at": [39, 8], "actor": "aprendiza", "facing": "up", "team": [["garrapinon", 31], ["achicharron", 32]], "pays": 0.1, "gives": "tortilla"},
		],
		"finds": [{"id": "find_horno", "at": [1, 3], "item": "tortilla", "gives": {"tortilla": 4, "bocata": 2}, "text": "found_horno"}, {"id": "find_llanos", "at": [24, 8], "item": "palomitas"}],
		"obstacles": [{"id": "horno_llanos", "at": [3, 3], "kind": "horno", "elements": ["fuego"], "rank": 1, "techniques": ["hornada"]}],
		"signs": [{"at": [55, 4], "text": "sign_llanos_1"}, {"at": [42, 4], "text": "sign_llanos_2"}, {"at": [33, 4], "text": "sign_llanos_3"}, {"at": [21, 4], "text": "sign_llanos_4"}, {"at": [6, 4], "text": "sign_llanos_5"}, {"at": [26, 7], "text": "sign_laguna"}, {"at": [57, 4], "text": "sign_mar"}, {"at": [31, 4], "text": "sign_casa_llanos"}], "pictures": {"32,1": "casa_4", "2,8": "nave_6"},
		"over": [{"at": [43, -14], "picture": "puente_r2", "tiles": [4.375, 40]}, {"at": [5, -1.9], "picture": "meco_lejos"}],
		"looks": {"M": "tienda_campana", "P": "tractor"},
		"wild": ["chicharrin", "planeon", "barrizal", "radiogrillo", "sisonazo"], "night": ["retrasin"], "rare": "charquin", "levels": [28, 31],
	},
	"meco": {
		"tune": "barrio", "scene": "plaza",
		"rows": [
			"$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$",
			"$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$",
			"$a$$$$$$$$$$$$$$$$$$$$$$$$$$$$",
			"$a$$$$$$$$aaaaaaaaaaaaaaaaaaa$",
			"$a$$$$$$$$a$$$$$$$$$$$$$$$$$$$",
			"$a$$$$$$$$a$$$$$$$$$$$$$$$$$$$",
			"$a$$$$$$$$a$$$$$$$$$$$$$$$$$$$",
			"$a$$$$$$$$a$$$$$$$$$$$$$$$$$$$",
			"$a$$$$$$$$a$$$$$$$$$$$$$$$$$$$",
			"$.RRRRRRR..RRRRR..RRRR..RRRR.$",
			"$.RRRRRRR..RRRRR..RRRR..RRRR.$",
			"$.BWWDWWB..BWDWB..BWDB..BWDB.$",
			"$.xxxxxxs.....s..............$",
			"$~xxxxxxxxxxxxxxxxxaaaaaaaaaaa",
			"$~xxxxxxCxxxxXxxxxCaa.b.o.aa.$",
			"$~sxxxxxxxxxxxxxxxxaa.ohCoaa.$",
			"$~xxxxxxxxxxxxxxxxxaaaaaaaaaaa",
			"$axxxxxxxxxxxxxxxxxaasaaaaaaaa",
			"$........lxxxxxxxxxl.........$",
			"$.RRRRR...xxxxFxxxx...RRRRR..$",
			"$.RRRRR...xxxxxxxxx...RRRRR..$",
			"$.BWDWB...bxxxxxxxb...BWDWB..$",
			"$.......RRRR..aa........as...$",
			"$.......RRRR..aa....h...a.RRR$",
			"$.......BWDBs.aa..........BBB$",
			"$aaaaaaaaaaaaaaaaaaaaaaaaaaa.$",
			"$.RRRRRR...o..aa..RRRRRR.....$",
			"$.RRRRRR......aa..RRRRRR..v..$",
			"$.RRRRRR.S....aa..BBBBBB.b.o.$",
			"$.BWDWWB......aaaaaaaaaaaa...$",
			"$...a....o....aa..RRRRRR.....$",
			"$...aaaaaaaaaaaa..RRRRRR..v..$",
			"$.................BBBBBB.s...$",
			"$..RRRR.s..RRRR..............$",
			"$..BBBBo...BBBB..C.$$$$$$$$$.$",
			"$.........======...$$$$$$$$$.$",
			"$.C...b...======xx.$$$$$$$$$.$",
			"$....o.........xx.........o..$",
			"$.RRRRRR.RRRRRRUxxURRRRRR..C.$",
			"$.RRRRRR.RRRRRRUxxURRRRRR....$",
			"$.BDWWWB.BDWWWBUxxUBDWWWBX.b.$",
			"$xxxxxxxxxxxxxxxxxxxxxxxxxxs.$",
			"$..l...o....l...b...l....o...$",
			"$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$",
		],
		"exits": [{"at": [29, 16], "to": "llanos", "land": [1, 5]}, {"at": [29, 17], "to": "llanos", "land": [1, 6]}, {"at": [24, 21], "to": "tahona", "land": [5, 7]}, {"at": [4, 29], "to": "chalet", "land": [5, 7]}, {"at": [13, 11], "to": "pan_era", "land": [5, 7]},
			{"at": [29, 13], "to": "tractores", "land": [1, 20], "flag": "league_champion", "notice": "road_needs_camino"}],
		"npcs": [
			{"id": "tendero_meco", "at": [20, 12], "actor": "tendero", "facing": "down", "name": "tendero", "shop": ["pipas", "palomitas", "chupete", "bocata", "tortilla", "cantimplora"]},
			{"id": "vet_meco", "at": [26, 12], "actor": "veterinaria", "facing": "down", "name": "vet", "vet": true},
			{"id": "vecina_meco", "at": [12, 15], "actor": "vecina", "facing": "down", "name": "vecina", "says": "vecina_meco"},
			{"id": "jubilado_meco", "at": [9, 20], "actor": "jubilado", "facing": "right", "name": "jubilado", "says": "jubilado_meco"},
			{"id": "nino_meco", "at": [16, 20], "actor": "nino", "facing": "left", "name": "nino", "says": "nino_meco"},
			{"id": "repartidora", "at": [20, 22], "actor": "patinadora", "facing": "left", "team": [["garrapinon", 31], ["tortillin", 32]], "gives": "bocata"},
			{"id": "guardia_villanueva", "at": [28, 14], "actor": "guardia", "facing": "up", "name": "guardia", "says": "guardia_villanueva", "with": {"flag": "league_champion", "says": "guardia_paso"}},
			{"id": "jugador_padel", "at": [25, 27], "actor": "corredor", "facing": "left", "team": [["miliarin", 31], ["radiogrillo", 32]], "gives": "cantimplora"},
			{"id": "pelotari", "at": [12, 36], "actor": "corredor", "facing": "up", "team": [["miliarin", 31], ["cabrasa", 31]], "pays": 0.1, "gives": "bocata"},
			{"id": "silera", "at": [21, 18], "actor": "hortelana", "facing": "left", "team": [["garrapinon", 32], ["chicharrin", 30], ["tortillin", 31]], "pays": 0.1, "gives": "cantimplora"},
			{"id": "guardia_cuartelillo", "at": [13, 24], "actor": "guardia", "facing": "down", "name": "guardia", "deal": "guard"},
			{"id": "negociante_meco", "at": [7, 24], "actor": "diego", "facing": "down", "name": "negociante", "deal": "held", "from": "deal_held", "until": "deal_freed"},
			{"id": "socio_meco_1", "at": [6, 24], "actor": "joven", "facing": "down", "name": "socio", "from": "deal_held", "until": "deal_freed"},
			{"id": "socio_meco_2", "at": [5, 24], "actor": "chaval", "facing": "down", "name": "socio", "from": "deal_held", "until": "deal_freed"},
			{"id": "jugadora_padel", "at": [25, 31], "actor": "corredora", "facing": "left", "name": "jugadora_padel", "says": "jugadora_padel"},
			{"id": "arturo_trigo", "at": [28, 9], "actor": "arturo", "facing": "up", "name": "arturo", "says": "arturo_trigo", "from": "league_champion", "until": "seen_villanueva"},
		],
		"finds": [{"id": "find_meco", "at": [6, 23], "item": "tortilla"}],
		"signs": [{"at": [8, 12], "text": "sign_asuncion"}, {"at": [12, 24], "text": "sign_cuartelillo"}, {"at": [14, 12], "text": "sign_pan_era"}, {"at": [21, 17], "text": "sign_meco"}, {"at": [25, 22], "text": "sign_tahona"}, {"at": [2, 15], "text": "sign_canada_meco"}, {"at": [8, 33], "text": "sign_lavadero_meco"}, {"at": [9, 28], "text": "sign_chalet"}, {"at": [27, 41], "text": "sign_urbanizacion"}, {"at": [25, 32], "text": "sign_padel"}],
		"pictures": {"8,22": "brick_4", "2,9": "iglesia_meco_7", "11,9": "pan_era_5", "18,9": "shop_4", "24,9": "vet_4", "22,19": "tahona_5", "2,19": "casa_5", "2,26": "casa_6", "18,26": "padel_6", "18,30": "padel_6", "26,23": "silos_3", "3,33": "lavadero_4", "11,33": "fronton_4", "2,38": "adosados_crema_6", "9,38": "adosados_6", "19,38": "adosados_crema_b_6"},
		"looks": {"S": "cartel_parlotin", "C": "pino"},
		"wild": [], "night": [], "rare": "", "levels": [0, 0],
	},
	"tahona": {
		"tune": "barrio", "scene": "tahona",
		"rows": [
			"NNNNNNNNNNN",
			"NY4Y5Y5Y4YN",
			"NnnnnnnnnnN",
			"N6nnnnnnn2N",
			"NnnnnnnnnnN",
			"NnnnnnnnnnN",
			"N1nnnnnnn3N",
			"NnnnnnnnnnN",
			"NNNNNnNNNNN",
		],
		"exits": [{"at": [5, 8], "to": "meco", "land": [24, 22]}],
		"npcs": [
			{"id": "candela", "at": [5, 2], "actor": "candela", "facing": "down", "team": [["castanazo", 29], ["tortillin", 30], ["farolera", 31], ["achicharron", 35]], "stamp": "hogaza", "key": "barca", "scene": "tahona", "needs": ["amasador", "hornera"]},
			{"id": "amasador", "at": [3, 4], "actor": "aprendiz", "facing": "down", "team": [["garrapinon", 29], ["achicharron", 30]]},
			{"id": "hornera", "at": [7, 4], "actor": "aprendiza", "facing": "down", "team": [["farolera", 30], ["cabrasa", 31]]},
		],
		"signs": [{"at": [9, 6], "text": "sign_barca"}, {"at": [4, 1], "text": "sign_horno"}], "pictures": {},
		"looks": {"5": "boca_horno", "4": "estante_pan", "6": "sacos_harina", "2": "artesa", "1": "pala_horno", "3": "barca_plegada"},
		"wild": [], "night": [], "rare": "", "levels": [0, 0],
	},
	"pan_era": {
		"tune": "barrio", "scene": "barrio",
		"rows": [
			"NNNNNNNNNNN",
			"NY7Y5Y6Y4YN",
			"NnnnnnnnnnN",
			"Nn1nnnnn2nN",
			"NnnnnnnnnnN",
			"Nn9nnggnn3N",
			"NnnnnggnnnN",
			"NnnnnnnnnnN",
			"NNNNNnNNNNN",
		],
		"exits": [{"at": [5, 8], "to": "meco", "land": [13, 12]}],
		"npcs": [
			{"id": "clienta_pan_era", "at": [5, 3], "actor": "abuela", "facing": "down", "name": "vecina", "says": "clienta_pan_era"},
		],
		"finds": [],
		"signs": [{"at": [8, 1], "text": "sign_pizarra"}, {"at": [4, 1], "text": "sign_pan_era_reloj"}, {"at": [6, 1], "text": "sign_pan_era_edades"}, {"at": [8, 3], "text": "sign_rosquillas"}, {"at": [2, 3], "text": "sign_pan_era_sacos"}, {"at": [2, 5], "text": "sign_pan_era_pan"}],
		"pictures": {},
		"looks": {"4": "pizarra", "7": "plantas_pared", "5": "reloj_cuco", "6": "cartel_edades", "2": "mostrador_rosquillas", "1": "saco_harina", "3": "planta", "9": "mesa"},
		"wild": [], "night": [], "rare": "", "levels": [0, 0],
	},
	"chalet": {
		"tune": "barrio", "scene": "salon",
		"rows": [
			"NNNNNNNNNNN",
			"NY4Y7YY5YYN",
			"NnnnnnnnnnN",
			"Nn1nnnnn6nN",
			"NnnnnggnnnN",
			"Nn2nnggn9nN",
			"NnnnnnnnnnN",
			"NnnnnnnnnnN",
			"NNNNNnNNNNN",
		],
		"exits": [{"at": [5, 8], "to": "meco", "land": [4, 30]}],
		"npcs": [
			{"id": "arturo", "at": [5, 2], "actor": "arturo", "facing": "down", "grade": true, "gives": "bocata", "team": [["dudu", 7, ["destello", "guardia", "embestida"]], ["torrejin", 7], ["mastuelo", 9], ["cardillo", 12, ["pincho", "susto", "guardia"]]]},
			{"id": "bebe", "at": [7, 6], "actor": "carrito", "facing": "down", "name": "bebe", "plays": "parlotin"},
			{"id": "parlotin_chalet", "at": [8, 6], "actor": "parlotin", "facing": "left", "name": "parlotin", "says": "parlotin_chalet"},
		],
		"finds": [],
		"signs": [{"at": [2, 1], "text": "sign_chalet_figuras"}, {"at": [4, 1], "text": "sign_chalet_percha"}, {"at": [7, 1], "text": "sign_chalet_libros"}, {"at": [8, 3], "text": "sign_chalet_cojines"}, {"at": [8, 5], "text": "sign_chalet_nota"}, {"at": [2, 3], "text": "sign_chalet_sofa"}],
		"pictures": {},
		"looks": {"4": "figuras", "7": "percha", "5": "libreria", "1": "sofa", "2": "planta", "6": "cojines", "9": "mesa"},
		"wild": [], "night": [], "rare": "", "levels": [0, 0],
	},
	"tractores": {
		"tune": "campo", "scene": "campo", "town": "Villanueva de la Torre",
		"rows": [
			"$$$$$$$$$$$$$$$$$$$$$$~~~$$$$$",
			"$umKjj$$$$$$$$$$$$$$$.~~~....$",
			"$umKjj$$$$$$$$$$$$$$$.~~~.h..$",
			"$umKjj$$$$$$$$$$$$$$$y~~~y.v.$",
			"$umKjj$$$$$$$$$$$$$$$s~~~s...$",
			"$umKjj$$$$$$$$$$$$$$$.~~~..o.$",
			"$umKjj$$$$$$$$$$$$$$$.~~~.,,,$",
			"$umKjj$$$$$$$$$$$$$$$.~~~.,,,$",
			"$umKjj$$$$$$$$$$$$$$$.~~~.,,,$",
			"$umKjj$$$$$$$$$$$$$$$.~~~.,,,$",
			"$umKjj$$$$$$$$$$$$$$$O~~~.,,,$",
			"$umKjj$$$$$$$$$$$$$$$.~~~.,,,$",
			"$umKjj$$$$$$$$$$$$$$$.~~~O,,,$",
			"$umKjj$$$$$$$$$$$$$$$.~~~.,,,$",
			"$umKjj$$$$$$$$$$$$$$$o~~~.,,,$",
			"$umKjj$$$$$$$$$$$$$$$.~~~.,,,$",
			"$....s................~~~.,,,$",
			"$..o..................~~~....$",
			"$.s..Ms...............~~~.h..$",
			"~~~~~~~~RRRRRRRRRR~~~~~~~..h.$",
			"~~~~~~~~RRRRRRRRRR~~~~~~~....$",
			"~~~~~~~~BBBBBBBBBB~~~~~~~....$",
			"$o....~~~~~~~~~~~~~~o....o..v$",
			"$.........s........v.........$",
			"$ccccc...............$$$$$$$$$",
			"$ccScc.P..,,,,,,,,,,.$$$$$$$$$",
			"$ccccc....,,,,,,,,,,.$$$$$$$$$",
			"$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$",
		],
		"exits": [{"at": [0, 19], "to": "meco", "land": [27, 13]}, {"at": [0, 20], "to": "meco", "land": [27, 13]}, {"at": [0, 21], "to": "meco", "land": [27, 13]}, {"at": [22, 0], "to": "villanueva", "land": [4, 28]}, {"at": [23, 0], "to": "villanueva", "land": [5, 28]}, {"at": [24, 0], "to": "villanueva", "land": [6, 28]}],
		"npcs": [
			{"id": "ciclista_tractores", "at": [25, 9], "actor": "ciclista", "facing": "left", "team": [["radiogrillo", 45], ["sisonazo", 45], ["abejarrayo", 46]], "pays": 0.1, "gives": "cantimplora"},
			{"id": "tractorista_camino", "at": [8, 24], "actor": "hortelana", "facing": "up", "team": [["trashumon", 46], ["caniculon", 47]], "pays": 0.1, "gives": "bocata"},
			{"id": "caminante_tractores", "at": [20, 18], "actor": "viajero", "facing": "down", "team": [["barrizal", 45], ["trasnochon", 46], ["trashumon", 46]], "pays": 0.1, "gives": "tortilla"},
			{"id": "peregrino_tractores", "at": [4, 22], "actor": "peregrino", "facing": "up", "name": "peregrino", "says": "peregrino_tractores"},
			{"id": "alberto", "at": [15, 23], "actor": "alberto", "facing": "down"},
			{"id": "gabriel_resalto", "at": [13, 23], "actor": "gabriel", "facing": "up", "name": "gabriel", "says": "gabriel_resalto", "from": "league_champion", "until": "jousts_open"},
		],
		"finds": [{"id": "find_tractores", "at": [28, 2], "item": "tortilla"}],
		"signs": [{"at": [21, 4], "text": "sign_linde_madrid"}, {"at": [25, 4], "text": "sign_linde_guadalajara"}, {"at": [6, 18], "text": "sign_resalto"}, {"at": [10, 23], "text": "sign_coche_resalto"}, {"at": [2, 18], "text": "sign_camino_tractores"}, {"at": [5, 16], "text": "sign_carretera_buena"}],
		"pictures": {"8,19": "resalto_coche_10"},
		"over": [{"floor": [17, 7], "picture": "surco_camino"}],
		"looks": {"M": "triangulo", "y": "mojon_linde", "S": "espantapajaros", "P": "tractor", "j": "carrizo_seco", "m": "asfalto_lejos", "K": "asfalto_rayas", "u": "carril_bici"},
		"wild": ["sisonazo", "trashumon", "caniculon", "barrizal"], "night": ["trasnochon", "radiogrillo"], "rare": "abejarrayo", "levels": [44, 46],
	},
	"villanueva": {
		"tune": "barrio", "scene": "plaza", "town": "Villanueva de la Torre",
		"rows": [
			"$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$",
			"$.RRRR.......RRRRRR.......=URRRRU$",
			"$.RRRR..o.o..RRRRRR.......=URRRRU$",
			"$.BWDB.s.....BDWWWB......s=UBWDBU$",
			"$===============================X$",
			"$===================......=......$",
			"$===================RRRRRR=RRRRRR$",
			"$.........RRRRRRR..=RRRRRR=RRRRRR$",
			"$o.o.....CRRRRRRRC.=BDWWWB=BDWWWB$",
			"$.........BWWWDWBs.======X========",
			"$.lxxxxxxxxxxxxxxxl==============$",
			"$.xxxxxxxxxxxxxxxxx=RRRRRR=RRRRRR$",
			"$.xxbxxFxxxxxxxxbxx=RRRRRR=RRRRRR$",
			"$.xxxxxxxxxxxxxxxxx=BDWWWB=BDWWWB$",
			"$.xxxxxxxxxxxxxxxxx=============X$",
			"$.xxxxx......xxxxxx==============$",
			"$.xxxxxRRRRRRxxbxxx=..o.v.=..vb..$",
			"$.xxxxxRRRRRRxxxxxx=.sb...=s..o..$",
			"$.lxxxxBWWDWBsxxxxl============s=$",
			"$===================--------=====$",
			"$..................=--xxxx--------",
			"$.o...o..RRRR.RRRR.=--x@@x--------",
			"$........RRRR.RRRR.=--------=====$",
			"$========BWDB.BWDB===============$",
			"$.v.~~~.===========...o......o...$",
			"$$$.~~~s$$$$$$$$$$$$$$$$$$$$$$$$$$",
			"$$$.~~~.$$$$$$$$$$$$$$$$$$$$$$$$$$",
			"$$$.~~~.$$$$$$$$$$$$$$$$$$$$$$$$$$",
			"$$$.~~~.$$$$$$$$$$$$$$$$$$$$$$$$$$",
			"$$$$~~~$$$$$$$$$$$$$$$$$$$$$$$$$$$",
		],
		"exits": [{"at": [4, 29], "to": "tractores", "land": [22, 1]}, {"at": [5, 29], "to": "tractores", "land": [23, 1]}, {"at": [6, 29], "to": "tractores", "land": [24, 1]}, {"at": [33, 9], "to": "alovera", "land": [1, 19]}, {"at": [33, 20], "to": "azuqueca", "land": [1, 3], "flag": "seen_alovera", "notice": "road_needs_alovera"}, {"at": [33, 21], "to": "azuqueca", "land": [1, 4], "flag": "seen_alovera", "notice": "road_needs_alovera"}],
		"npcs": [
			{"id": "pablo", "at": [31, 4], "actor": "pablo", "facing": "down"},
			{"id": "tendero_villanueva", "at": [11, 24], "actor": "tendero", "facing": "down", "name": "tendero", "shop": ["pipas", "palomitas", "chupete", "bocata", "tortilla", "cantimplora"]},
			{"id": "vet_villanueva", "at": [16, 24], "actor": "veterinaria", "facing": "down", "name": "vet", "vet": true},
			{"id": "jubilado_villanueva", "at": [5, 13], "actor": "jubilado", "facing": "down", "name": "jubilado", "says": "jubilado_villanueva"},
			{"id": "vecina_adosados", "at": [24, 9], "actor": "vecina", "facing": "left", "name": "vecina", "says": "vecina_adosados"},
			{"id": "nino_villanueva", "at": [25, 17], "actor": "nino", "facing": "left", "name": "nino", "says": "nino_villanueva"},
			{"id": "corredor_villanueva", "at": [31, 16], "actor": "corredor", "facing": "left", "team": [["sisonazo", 48], ["caniculon", 48], ["campanaria", 49]], "pays": 0.1, "gives": "cantimplora"},
			{"id": "patinadora_villanueva", "at": [21, 18], "actor": "patinadora", "facing": "down", "team": [["radiogrillo", 47], ["barrizal", 47], ["abejarrayo", 48]], "pays": 0.1, "gives": "palomitas"},
			{"id": "vecino_castillo", "at": [4, 22], "actor": "vecino", "facing": "right", "name": "vecino", "says": "vecino_castillo"},
			{"id": "abuela_villanueva", "at": [23, 16], "actor": "abuela", "facing": "down", "name": "abuela", "says": "abuela_villanueva"},
			{"id": "nina_rotonda", "at": [7, 22], "actor": "nina", "facing": "down", "name": "nina", "says": "nina_rotonda"},
			{"id": "bruno_rotonda", "at": [20, 16], "actor": "bruno", "facing": "down", "name": "bruno", "says": "bruno_rotonda", "from": "league_champion", "until": "jousts_open"},
		],
		"finds": [{"id": "find_villanueva", "at": [31, 24], "item": "bocata"}],
		"signs": [{"at": [17, 9], "text": "sign_iglesia_villanueva"}, {"at": [13, 18], "text": "sign_ayto_villanueva"}, {"at": [25, 3], "text": "sign_chalet_pablo"}, {"at": [7, 25], "text": "sign_camino_villanueva"}, {"at": [21, 17], "text": "sign_victoria"}, {"at": [7, 3], "text": "sign_calle_castillo"}, {"at": [31, 18], "text": "sign_azuqueca_cortada"}, {"at": [27, 17], "text": "sign_avenida_alovera"}],
		"pictures": {"2,1": "casa_4", "13,1": "adosados_crema_6", "28,1": "chalet_frances_4", "10,7": "iglesia_villanueva_7", "7,16": "ayto_villanueva_6", "9,21": "shop_4", "14,21": "vet_4", "20,6": "adosados_b_6", "27,6": "adosados_6", "20,11": "adosados_crema_b_6", "27,11": "adosados_c_6"},
		"over": [{"floor": [20, 19], "picture": "rotonda_mujer"}, {"foot": [22, 21], "picture": "victoria_3"}],
		"looks": {"C": "cipres", "f": "valla_playa"},
		"wild": [], "night": [], "rare": "", "levels": [0, 0],
	},
	"alovera": {
		"tune": "barrio", "scene": "plaza", "town": "Alovera",
		"rows": [
			"$$####$jwwj$$$$$$$$$$$$$$$$$$$$$$$$$",
			"$$####.jwwj.............RRRRR.RRRRR$",
			"$$####.jwwj.RRRRR.o.....RRRRR.RRRRR$",
			"$$####.jwwj.RRRRR.......BWDWB.RRRRR$",
			"$$####.jwwj.RRRRR.............RRRRR$",
			"$$####.jwwj.RRRRR.RRRRRRR...o.BWDWB$",
			"$$####.jwwj.BWDWB.RRRRRRR..o.......$",
			"$$####.jwwj.......BWWWDWBs...s.....$",
			"$$####.jwwj.lxxxxxxxxxxxxxxlxxRRRRR$",
			"$$####.jwwj.xxxxxxxxxxxxxxxxxxRRRRR$",
			"$$####.jwwj.xxbxxxxxxxxxxxxbxxRRRRR$",
			"$$####.jwwj.xxxxxxxxxSxxxxxxxxBWDWB$",
			"$$####.jwwj.xxxxxxxxxxxsxxxxxx.....$",
			"$$####.jwwj.lxxxxxxxxxxxxxxxxl.....$",
			"$$####.jwwj.xxxxxxxxxxxxxxxxxxRRRRR$",
			"$$####.jwwj.xxbxxxxxxxxxxxxbxxRRRRR$",
			"$$####.jwwj.xxxxxxRRRRRRxxxxxxRRRRR$",
			"$$####.jwwj.xxxxxxRRRRRRxxxxxxRRRRR$",
			"$s####.jww.slxxxxxBWDDWBxxxxxlBWDWB$",
			"=======kkkk====================....$",
			"=======kkkk====================....$",
			"$$####.jwwj..........==........b.v.$",
			"$$####.jwwjoRRRR.RRRR==.RRRRR..o...$",
			"$$####.jwwj.RRRR.RRRR==.RRRRR....o.$",
			"$$####.jwwj.BWDB.BWDB==.BWDWB......$",
			"$$####.jwwj===============......s..$",
			"$$####.jwwj.s........==...ffffffff.$",
			"$$####.jwwj.abaaaaba.==...fmGmmmmf.$",
			"$$####.jwwj.aaaaaaaa.==...fmmmmHmf.$",
			"$$####.jwwj.aaaPaaaa.==..sfmmMmmmf.$",
			"$$####.jwwj.CaaaaaaCs==...ffffffff.$",
			"$$####.jwwj..........==............$",
			"$$####.jwwj$$$RRRRRR$==$$$RRRRRRya$$",
			"$$####.jwwj$$$BBBBBB$==$$$RRRRRR$$$$",
			"$$####.jwwj$$$$$$$$$$==$$$BWWWWB$$$$",
			"$$####$jwwj$$$$$$$$$$==$$$$$$$$$$$$$",
		],
		"exits": [{"at": [0, 19], "to": "villanueva", "land": [32, 9]}, {"at": [0, 20], "to": "villanueva", "land": [32, 9]}, {"at": [21, 35], "to": "azuqueca", "land": [28, 1]}, {"at": [22, 35], "to": "azuqueca", "land": [29, 1]}],
		"npcs": [
			{"id": "tendero_alovera", "at": [14, 25], "actor": "tendero2", "facing": "down", "name": "tendero", "shop": ["pipas", "palomitas", "chupete", "bocata", "tortilla", "cantimplora"]},
			{"id": "vet_alovera", "at": [19, 25], "actor": "vet", "facing": "down", "name": "vet", "vet": true},
			{"id": "obrero_playa", "at": [25, 28], "actor": "obrero", "facing": "left", "name": "obrero", "says": "obrero_playa"},
			{"id": "cosechero", "at": [23, 29], "actor": "abuelo", "facing": "left", "name": "cosechero", "says": "cosechero"},
			{"id": "guia_alovera", "at": [28, 9], "actor": "funcionario", "facing": "down", "name": "guia", "says": "guia_alovera"},
			{"id": "nina_alovera", "at": [16, 28], "actor": "nina", "facing": "down", "name": "nina", "says": "nina_alovera"},
			{"id": "pescador_canal", "at": [11, 10], "actor": "pescador", "facing": "left", "team": [["barrizal", 48], ["campanaria", 48], ["trashumon", 49]], "pays": 0.1, "gives": "tortilla"},
			{"id": "exploradora_alovera", "at": [30, 23], "actor": "exploradora", "facing": "left", "team": [["abejarrayo", 49], ["sisonazo", 49], ["caniculon", 49]], "pays": 0.1, "gives": "bocata"},
			{"id": "banista_playa", "at": [25, 27], "actor": "joven", "facing": "right", "name": "banista_playa", "says": "banista_playa"},
			{"id": "vecina_pisos_alovera", "at": [28, 6], "actor": "vecina", "facing": "right", "name": "vecina", "says": "vecina_pisos_alovera"},
			{"id": "jubilado_alovera", "at": [28, 12], "actor": "jubilado", "facing": "right", "name": "jubilado", "says": "jubilado_alovera"},
			{"id": "nino_pisos_alovera", "at": [13, 7], "actor": "nino", "facing": "down", "name": "nino", "says": "nino_pisos_alovera"},
			{"id": "madre_alovera", "at": [27, 4], "actor": "madre", "facing": "down", "name": "vecina", "says": "madre_alovera"},
			{"id": "emma_playa", "at": [31, 25], "actor": "emma", "facing": "down", "name": "emma", "says": "emma_playa", "from": "league_champion", "until": "jousts_open"},
			{"id": "peajero_playa", "at": [30, 25], "actor": "revisor", "facing": "up", "name": "peajero", "from": "league_champion"},
		],
		"finds": [{"id": "find_alovera", "at": [6, 33], "item": "cantimplora"}, {"id": "find_duna", "at": [33, 32], "item": "cantimplora", "gives": {"cantimplora": 2, "tortilla": 1}, "text": "found_duna"}],
		"obstacles": [{"id": "duna_alovera", "at": [33, 31], "kind": "duna", "elements": ["viento"], "rank": 2}],
		"signs": [{"at": [25, 29], "text": "sign_playa_obras"}, {"at": [20, 30], "text": "sign_cosechadora"}, {"at": [11, 18], "text": "sign_canal_henares"}, {"at": [1, 18], "text": "sign_autopista_peaje"}, {"at": [25, 7], "text": "sign_iglesia_alovera"}, {"at": [12, 26], "text": "sign_parque_alovera"}, {"at": [23, 12], "text": "sign_obelisco"}, {"at": [29, 7], "text": "sign_pisos_alovera"}, {"at": [32, 25], "text": "sign_hueco_arena"}],
		"pictures": {"18,5": "iglesia_alovera_7", "18,16": "ayto_alovera_6", "12,22": "shop_4", "17,22": "vet_4", "24,22": "bloque_5", "14,32": "cosechadora_6", "30,1": "bloque_ropa_5", "30,8": "pisos_alovera_5", "30,14": "bloque_5", "26,32": "nave_blanca_6", "12,2": "bloque_ropa_5", "24,1": "casa_5"},
		"over": [{"at": [1.8, -14], "picture": "puente_r2", "tiles": [4.375, 58]}, {"floor": [30, 29], "picture": "hueco_arena"}],
		"looks": {"S": "fuente_obelisco", "f": "valla_playa", "G": "excavadora", "H": "monton_arena", "M": "sombrilla", "A": "poplar", "m": "arena_obra", "u": "camino_cortado", "y": "caseta_playa"},
		"wild": [], "night": [], "rare": "", "levels": [0, 0],
	},
	"azuqueca": {
		"tune": "barrio", "scene": "plaza", "town": "Azuqueca de Henares",
		"rows": [
			"$$$$$$$$$$$$$$$$$$$$$$$$$$$$==$$$$$$$$$$$$",
			"$...........v.......RRRRRR..==...........$",
			"$...................RRRRRR..==.AaaaaaaaA.$",
			"===================.BDWWDB..==.aaaRRRaaa.$",
			"===================.....o...==.aaaRRRaaa.$",
			"$aaAaaAaaaAaM....==s...o....==.aaaBDBaaa.$",
			"$yaaaaaaaaaaM.o..==.........==.abaaaaaba.$",
			"$aRRRRRRRRaaM....==......v..==.AaaaaaaaA.$",
			"$aBBBBBBBBaao....==.........==s..........$",
			"$aaaaaaaaaaa..v..==xxRRRRRRRxxx..........$",
			"$ba2aaaasaaa.....==xxRRRRRRRxxx..........$",
			"$.......xRRRRRRRx==xxBWWDWWBxxx..RRRRRR..$",
			"$RRRRR..xRRRRRRRx==lxxxxxxxxxxl..RRRRRR..$",
			"$RRRRRv.xBWWDWWBx==xxxxxxxCxxxx..BWWDWB..$",
			"$BWDWB..xxxxxxxxs==xxbxxxxxxbxx..........$",
			"$.......lxxxxxxlx==lsxxxxxxxxxl.....o.s..$",
			"$======================================RR$",
			"$======================================BB$",
			"$s.....-.........==......................$",
			"$.RRRRR-.abaaaba.==.RRRR.RRRR...RRRRR....$",
			"$.RRRRR-.aaaaaPa.==.RRRR.RRRR...RRRRR....$",
			"$.BDWWB-.aaPaaaas==.BWDB.BWDB...BWDWB....$",
			"$-------.aaaaaaa.=====================...$",
			"$--UUU--.Aaaaaaa.==......................$",
			"$--UUU--s.....A..==.....o.....RRRRRR..o..$",
			"$-------.........==..RRRRRR...RRRRRR.....$",
			"$................==..RRRRRR...BDWWDBv....$",
			"$.AaaaRRRaaaA....==..BDWWWBs..........v..$",
			"$.aabaBBBabaaspkkpppppppppppppppppp......$",
			"tttttttttttttttkkttttttttttttttttttttttttt",
			"tttttttttttttttkkttttttttttttttttttttttttt",
			"$$$$$$$$$$$$$$.kk...ffffffffffffffffffffff",
			"$$$$$$$$$$$$$$.==..s##u###################",
			"$$$$$$$$$$$$$$.==...####RRRRRRRRRRRR#uu###",
			"$$$$$$$$$$$$$$s==...#uu#RRRRRRRRRRRR######",
			"$$$$$$$$$$$$$$.==...####RRRRRRRRRRRR###uu#",
			"$$$$$$$$$$$$$$.==...#u##BBBBBBBBBBBB#u####",
			"$$$$$$$$$$$$$$$==$$$$$$$$$$$$$$$$$$$$$$$$$",
		],
		"exits": [{"at": [0, 3], "to": "villanueva", "land": [32, 20]}, {"at": [0, 4], "to": "villanueva", "land": [32, 21]}, {"at": [28, 0], "to": "alovera", "land": [21, 34]}, {"at": [29, 0], "to": "alovera", "land": [22, 34]}, {"at": [15, 37], "to": "carrizal", "land": [4, 1]}, {"at": [16, 37], "to": "carrizal", "land": [5, 1]}],
		"npcs": [
			{"id": "tendero_azuqueca", "at": [22, 22], "actor": "tendero2", "facing": "down", "name": "tendero", "shop": ["pipas", "palomitas", "chupete", "bocata", "tortilla", "cantimplora"]},
			{"id": "vet_azuqueca", "at": [27, 22], "actor": "vet", "facing": "down", "name": "vet", "vet": true},
			{"id": "carrocera", "at": [38, 16], "actor": "soldadora", "facing": "left", "says": "carrocera"},
			{"id": "vigia_trigo", "at": [14, 33], "actor": "jubilado", "facing": "left", "says": "vigia_trigo", "name": "jubilado"},
			{"id": "vidriero", "at": [19, 34], "actor": "chatarrero", "facing": "left", "team": [["bidoncol", 50], ["radiogrillo", 50], ["urracero", 51]], "pays": 0.1, "gives": "bocata"},
			{"id": "viajero_azuqueca", "at": [30, 28], "actor": "viajero", "facing": "left", "team": [["sisonazo", 49], ["adelanton", 50]], "pays": 0.1, "gives": "cantimplora"},
			{"id": "jardinera_lapices", "at": [12, 22], "actor": "hortelana", "facing": "right", "team": [["espadanon", 49], ["abejarrayo", 50], ["garrapinon", 50]], "pays": 0.1, "gives": "palomitas"},
			{"id": "pajarero_azuqueca", "at": [33, 7], "actor": "aprendiz", "facing": "left", "team": [["campanaria", 50], ["trashumon", 51]], "pays": 0.1, "gives": "tortilla"},
			{"id": "vecina_azuqueca", "at": [24, 14], "actor": "vecina", "facing": "down", "name": "vecina", "says": "vecina_azuqueca"},
			{"id": "nino_azuqueca", "at": [12, 15], "actor": "nino", "facing": "down", "name": "nino", "says": "nino_azuqueca"},
			{"id": "vigia_barco", "at": [5, 9], "actor": "nina", "facing": "left", "name": "nina", "says": "vigia_barco"},
			{"id": "vecino_adosados_azuqueca", "at": [19, 4], "actor": "vecino", "facing": "down", "name": "vecino", "says": "vecino_adosados_azuqueca"},
			{"id": "abuela_azuqueca", "at": [19, 7], "actor": "abuela", "facing": "right", "name": "abuela", "says": "abuela_azuqueca"},
			{"id": "madre_azuqueca", "at": [33, 27], "actor": "madre", "facing": "down", "name": "vecina", "says": "madre_azuqueca"},
			{"id": "nina_azuqueca", "at": [36, 27], "actor": "nina", "facing": "left", "name": "nina", "says": "nina_azuqueca"},
			{"id": "jubilado_azuqueca", "at": [4, 15], "actor": "jubilado", "facing": "down", "name": "jubilado", "says": "jubilado_azuqueca"},
			{"id": "estudiante_azuqueca", "at": [36, 14], "actor": "aprendiz", "facing": "left", "name": "estudiante", "says": "estudiante_azuqueca"},
			{"id": "repartidor_azuqueca", "at": [25, 23], "actor": "ciclista", "facing": "down", "name": "repartidor", "says": "repartidor_azuqueca"},
		],
		"finds": [{"id": "find_azuqueca", "at": [37, 5], "item": "tortilla"}, {"id": "find_varada", "at": [1, 7], "item": "tortilla", "gives": {"tortilla": 2, "palomitas": 2}, "text": "found_varada"}],
		"obstacles": [{"id": "varada_azuqueca", "at": [1, 8], "kind": "varada", "elements": ["agua"], "rank": 2}],
		"signs": [{"at": [16, 14], "text": "sign_ayto_azuqueca"}, {"at": [20, 15], "text": "sign_san_miguel"}, {"at": [1, 18], "text": "sign_santa_teresa"}, {"at": [8, 24], "text": "sign_bola_piedra"}, {"at": [27, 27], "text": "sign_estacion_azuqueca"}, {"at": [19, 32], "text": "sign_vidriera"}, {"at": [38, 15], "text": "sign_carrozas"}, {"at": [30, 8], "text": "sign_ermita_soledad"}, {"at": [13, 28], "text": "sign_quebradilla"}, {"at": [14, 34], "text": "sign_estela_trigo"}, {"at": [16, 21], "text": "sign_lapices"}, {"at": [19, 5], "text": "sign_azuqueca"}, {"at": [8, 10], "text": "sign_barco_parque"}],
		"pictures": {"21,9": "iglesia_azuqueca_7", "9,11": "ayto_azuqueca_7", "2,19": "santa_teresa_5", "34,3": "ermita_soledad_3", "21,25": "estacion_azuqueca_6", "20,19": "shop_4", "25,19": "vet_4", "32,19": "bloque_5", "33,11": "casa_cultura_6", "6,27": "quiosco_musica_3", "39,16": "carroza_2", "24,33": "vidriera_12", "2,7": "barco_juegos_8", "20,1": "adosados_6", "30,24": "adosados_crema_6", "1,12": "casa_5"},
		"over": [{"floor": [0, 31], "picture": "estela_trigo", "tiles": [14, 6]}, {"floor": [14.625, 27.8125], "picture": "pasarela_via"}, {"foot": [3, 24], "picture": "bola_piedra"}, {"foot": [23, 30], "picture": "tren_parado"}],
		"looks": {"C": "palmera", "P": "lapices", "A": "platano", "f": "valla_playa", "u": "palet", "2": "mesa_picnic", "M": "valla_colores", "y": "noray"},
		"wild": [], "night": [], "rare": "", "levels": [0, 0], "rides": true,
	},
	"carrizal": {
		"tune": "campo", "scene": "campo", "town": "Azuqueca de Henares",
		"rows": [
			"$$$$~~$$$$$$$$$$$$$$$$~~$wwww$$$",
			"$...~~..v......v.....~~~HwwwwrA$",
			"$v..~~s.....s........~~~Hwwwwrr$",
			"$...~~~~~~~~~~~~~~~~s~~~~wjwwrr$",
			"$..s~wwwjjwjj~wwwjwwwjj~.wjwwrA$",
			"$UUf~wwwwwwwj~wjwwwwwwj~,wjwwrr$",
			"$RRf~wjwSMwww~wwwSwwMww~,wjwwrr$",
			"$BBf~wjwwwwww~wwwwwwwww~,wjwwrA$",
			"$UUf~wwwwwwwj~wwwwFwwyw~,wjwwrr$",
			"$UUf~wwFwwwwj~wwwwwwSwj~,wjwwrr$",
			"$UUf~wwSwwSyw~wwSwwwwwj~,wjwwrA$",
			"$RRf~wwwwwwww~wwwwwwwwj~,wjwwrr$",
			"$BBf~wjwwjwjj~wjwwjjwww~,wjwwrr$",
			"$UUf~~jj~~~~~~~~jj~~~~~~,wjwwrA$",
			"$UUf~~~~~~jj~~~~~~~~jj~~,wjwwrr$",
			"$UUf~wwwj,,,,~wwwwj,,,,~,wjwwrr$",
			"$RRf~wwyw,,,,~wFwww,,,,~,wjwwrA$",
			"$BBf~wwSw,P,,~wwwwj,P,,~,wjwwrr$",
			"$UUf~wMwj,,,,~wwSwj,,,,~,wjwwrr$",
			"$UUf~wwwj,,,,~wwwww,,,,~,wjwwrA$",
			"$UUf~wjjw,,,,~wwjjw,,,,~,wjwwrr$",
			"$UUf~~~~~~~~~~~~~~~~~~~~~wjwwrr$",
			"$.s....s......s..........wjwwrA$",
			"$.o.............o........wjwwrr$",
			"$.v.....RRRRR........o...wjwwrr$",
			"$..o....BBBBBs....o......wjwwrA$",
			"$........................wjwwrr$",
			"wwwwwjjjjjjjjjjjjjjjjjjjjwwwwrr$",
			"wwwwwwwwwwwwwwwwwwwwwwwwwwwwwrA$",
			"wwwwwwwwwwwwwwwwwwwwwwwwwwwwwrr$",
			"$ArArArArArArArArArArArArArArAr$",
			"$rArArArArArArArArArArArArArArA$",
			"$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$",
		],
		"exits": [{"at": [4, 0], "to": "azuqueca", "land": [15, 36]}, {"at": [5, 0], "to": "azuqueca", "land": [16, 36]}, {"at": [22, 0], "to": "puente_arabe", "land": [4, 29]}, {"at": [23, 0], "to": "puente_arabe", "land": [5, 29]}],
		"npcs": [
			{"id": "pajarera_carrizal", "at": [21, 2], "actor": "pajarera", "facing": "right", "says": "ornitologa_carrizal", "name": "pajarera"},
			{"id": "pescador_carrizal", "at": [13, 9], "actor": "pescador", "facing": "left", "team": [["barbazo", 50], ["pinzarro", 51], ["bocarriega", 52]], "pays": 0.1, "gives": "bocata"},
			{"id": "patinadora_carrizal", "at": [10, 21], "actor": "patinadora", "facing": "right", "team": [["anadon", 50], ["libelulon", 51]], "pays": 0.1, "gives": "cantimplora"},
			{"id": "amaya_observatorio", "at": [14, 25], "actor": "amaya", "facing": "left", "name": "amaya", "says": "amaya_observatorio", "from": "league_champion", "until": "jousts_open"},
		],
		"finds": [{"id": "find_carrizal", "at": [24, 22], "item": "palomitas"}],
		"sightings": [{"id": "lomo_carrizal", "at": [25, 4], "picture": "lomo_carrizo", "text": "saw_lomo_carrizal", "until": "whale_joined"}],
		"signs": [{"at": [6, 2], "text": "sign_carrizal"}, {"at": [12, 2], "text": "sign_cuatro_lagunas"}, {"at": [20, 3], "text": "sign_camino_rio"}, {"at": [3, 4], "text": "sign_depuradora"}, {"at": [14, 22], "text": "sign_agua_depurada"}, {"at": [7, 22], "text": "sign_observatorio_aves"}, {"at": [2, 22], "text": "sign_henares_carrizal"}, {"at": [13, 25], "text": "sign_cuaderno_aves"}],
		"pictures": {"8,24": "observatorio_5", "1,6": "tanque_redondo", "1,11": "tanque_redondo", "1,16": "tanque_redondo"},
		"looks": {"A": "poplar", "f": "valla_playa", "H": "nidos", "S": "islote", "M": "patos_laguna", "F": "fochas", "y": "garza_real", "P": "calamon"},
		"wild": ["anadon", "barbazo", "espadanon", "libelulon"], "night": ["trasnochon"], "rare": "alcionin", "levels": [47, 50],
	},
	"puente_arabe": {
		"tune": "campo", "scene": "campo", "town": "Guadalajara",
		"rows": [
			"TTTTTTTTTTTTTTTTTTTTTTwwwwwwTTTTTTTT",
			"TA.......A............jwSwwwTTTTTTTT",
			"T,,,,A,,,,,o,....A....wwMwwjTTTTTTTT",
			"T,,o,,,,,,,,,A.......vwwwwSwTTTTTTTT",
			"T,,,,,,,A,,,,.........wwSwwwTTTTTTTT",
			"T.A............o...A..jwwwwwTTTTTTTT",
			"ttttttttttttttttH.....wSwwwjTTTTTTTT",
			"ttttttttttttttttH....vwwwSwwTTTTTTTT",
			"Tppppppppppppppp..s...jwwwwwTTTTTTTT",
			"T.............wjwwwwwwwwwjjjrrrrrrrT",
			"T...RRRRRRR..vwwwSwwSwwwwwwwwwwwwwww",
			"T...RRRRRRR...jwwwwSwwSwwwj..jj..j.T",
			"Tys.BWWDWWBs..wwSwwwMwwwwj...A...A.T",
			"T============-----------===========T",
			"T============-----------===========T",
			"T...==so....swwwwwwwwwww.s==.......T",
			"T,,,==,,..A..wwwwwwwwwww..==RRRRRRRT",
			"T,,,==,,,,...wwwwwwwwwww..==RRRRRRRT",
			"T,,,==,,,,...wwwwwwwwwwwj.==BWWDWWBT",
			"T,,,==,,,,...wwwSwwMwwwwrG==s......T",
			"T,,,==,,,,.wwwSwwj~ffffff~==..o....T",
			"T,,,==,,,,vjwwwSww~f1#dCf~==.......T",
			"T,,,==,,,,.wwSwwww~f#3#2f~==RRRRRR.T",
			"T,,,==,,...jMwwwSw~ffffff~==RRRRRR.T",
			"T,,,==,,wwwwwwrv.s~~~~~~s~==BWDWWB.T",
			"T,,,==,,wwSwSwjaaa~ffffff~==.......T",
			"T,,,==,vjwwwwwjaas~fCPP4f~==.o....oT",
			"T,,,==,,wwSwwj.aba~ffffff~==.....s.T",
			"T,,,==,,wwwSwwjaaa~~~~~~~~=======..T",
			"T,,,==,,jwMwww.aaA.A...A..=======..T",
			"TTTT==TTwwwwwwTTTTTTTTTTTTTTTTT==TTT",
		],
		"exits": [{"at": [4, 30], "to": "carrizal", "land": [22, 1]}, {"at": [5, 30], "to": "carrizal", "land": [23, 1]}, {"at": [31, 30], "to": "guadalajara", "land": [7, 1]}, {"at": [32, 30], "to": "guadalajara", "land": [8, 1]}],
		"npcs": [
			{"id": "cuidador_zoo", "at": [25, 22], "actor": "guardia", "facing": "left", "name": "cuidador", "says": "cuidador_zoo"},
			{"id": "contador_zoo", "at": [18, 26], "actor": "chaval", "facing": "right", "name": "visitante", "says": "contador_zoo"},
			{"id": "jefe_estacion", "at": [9, 8], "actor": "revisor", "facing": "down", "team": [["adelanton", 50], ["retrason", 51], ["paradon", 52]], "pays": 0.1, "gives": "bocata"},
			{"id": "remera_henares", "at": [12, 17], "actor": "remero", "facing": "right", "team": [["anadon", 50], ["bocarriega", 51], ["libelulon", 51]], "pays": 0.1, "gives": "cantimplora"},
			{"id": "ciclista_puente_arabe", "at": [27, 21], "actor": "ciclista", "facing": "left", "team": [["sisonazo", 52], ["mangaviento", 52]], "pays": 0.1, "gives": "tortilla"},
			{"id": "vecina_puente", "at": [24, 14], "actor": "jubilada", "facing": "left", "name": "jubilada", "says": "vecina_puente"},
			{"id": "caminante_azuqueca", "at": [2, 14], "actor": "peregrino", "facing": "right", "name": "caminante", "says": "caminante_azuqueca"},
		],
		"finds": [{"id": "find_puente_arabe", "at": [16, 28], "item": "cantimplora"}],
		"signs": [{"at": [11, 12], "text": "sign_estacion_guadalajara"}, {"at": [18, 8], "text": "sign_fin_lejanias"}, {"at": [2, 12], "text": "sign_carretera_azuqueca"}, {"at": [12, 15], "text": "sign_puente_arabe"}, {"at": [25, 15], "text": "sign_rio_piedras"}, {"at": [17, 26], "text": "sign_zoo"}, {"at": [17, 24], "text": "sign_zoo_piedras"}, {"at": [6, 15], "text": "sign_camino_lagunas_norte"}, {"at": [28, 19], "text": "sign_hospital_puente"}, {"at": [33, 27], "text": "sign_cuesta_ciudad"}, {"at": [24, 24], "text": "sign_zoo_ciervos"}],
		"pictures": {"4,10": "estacion_guadalajara_7", "28,16": "hospital_7", "28,22": "casa_miradores_baja_6"},
		"over": [{"floor": [0, 0], "picture": "rio_verde"}, {"floor": [22, -14], "picture": "rio_verde_lejos", "tiles": [6, 14]}, {"floor": [8, 31], "picture": "rio_verde_lejos", "tiles": [6, 14]},
			{"floor": [36, 10], "picture": "rio_verde_brazo", "tiles": [14, 1]}, {"floor": [13, 13], "picture": "tablero_puente"}, {"floor": [26, 20], "picture": "escalones"}, {"floor": [13, 15], "picture": "puente_arabe_cara"}, {"floor": [13, 12.625], "picture": "baranda_puente"}, {"foot": [3, 7], "picture": "tren_parado"}],
		"looks": {"A": "poplar", "S": "isla_juncos", "M": "patos_laguna", "H": "tope_via", "y": "poste_rojo", "f": "baranda_troncos", "d": "gamo", "C": "pino", "G": "puerta_zoo", "P": "muflon", "2": "gama", "v": "sauce", "3": "gamos_echados", "4": "tronco_caido", "1": "caseta_piedra"},
		"rides": true, "wild": ["anadon", "barbazo", "libelulon", "sisonazo"], "night": ["trasnochon"], "rare": "bocarriega", "levels": [48, 51],
	},
	"guadalajara": {
		"tune": "barrio", "scene": "plaza", "town": "Guadalajara",
		"rows": [
			"TTTTTTT==TTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTT",
			"T.....#==TTTTTTTTTTTTTTTTTTTT########TTTTTTTTT",
			"T..s..s==###########.RRRRRR..########UUUUUUUUT",
			"T,,,..#==###########.RRRRRR.C########UUUUURRRT",
			"T,,,..#==###########.BBBBBB..RRRRRRRRURRRURRRT",
			"T,,,..#==###########.........RRRRRRRRURRRUBBBT",
			"T,,,A.#==RRRRRRRRRRR..As....sBWWDWWWBUBDB====T",
			"T,,,..#==RRRRRRRRRRR.....A.xxxxxxxxxxs========",
			"T,,,..#==BWWDWWWWWWB.......xxxxxxxxxx=========",
			"T.....#xxsxxxxxxxxxxxxlbxblxxx##########s#w,,T",
			"T.....#xxxxxxxSsxxFxxxxxxxxxxx############w,,T",
			"TA.,,,#xxxxxxxxxxxxxxxxxxxxxxx############w,,T",
			"T..,,,#==#######==##########==RRRRRRURRRRRw,,T",
			"T..,,,Q==#######==##########==RRRRRRURRRRRw,,T",
			"T..,,,#==#######==##########==BWWDWBUBWDWBw,,T",
			"T.RRR,#==RRRRRRR==RRRRRRRRRR=s======s=====w,AT",
			"T.RRR.#==RRRRRRR==RRRRRRRRRR==============w,,T",
			"T#BBB##==BWWDWWB==BWDWWWWWWB===A======A===UQQT",
			"T....s#xlxxxxxxxsxxxxxxxxxxxlxlRRR======l===oT",
			"T.....#xxxxxxxxxxxxxxxxxxxxxxx=RRR==RRRR====oT",
			"T,,...#xxxxbxxxxxxxxxxbxxxxxxx=RRR==RRRR=A===T",
			"T,,...#xxxxxxxxxxxxxxxxxxxxxxx=BBB==BWDB=====T",
			"T,,.A.#xlxxxxxxxxxsxxxxxxxxxlx====sb====s####T",
			"T,,...#==#####=s===###########=#####=====####T",
			"T,,...#==#####=====###########=#####=====####T",
			"T,,...#==RRRRR=====RRRRR=RRRRR=RRRRR====RRRRRT",
			"T.....Q==RRRRR=====RRRRR=RRRRR=RRRRR====RRRRRT",
			"T..,,,#==BWDWB=====BWDWB=BWDWB=BWDWB====BWDWBT",
			"T.A,,,#xsxxxxxx===============l==============T",
			"T..,,,#xxxxxxxx===============xxxxxxxxxxxxxxxT",
			"T..,,,#xRRRRRRxs===RRRRR=RRRRRxxxAxxxxxxAxxxxT",
			"T..,,,#xRRRRRRx====RRRRR=RRRRRxxxxxxPxxxxxxxxT",
			"T,,,..#xBWDWWBx====BWDWB=BWDWBxxxxbxxxxbxxxxxT",
			"T,,,..#xxxxxxxx===============xoAooxxxxooAoxxT",
			"T,,,..#lxvxxvxl==============================T",
			"TTTTTTTTTTTTTTTT==TTTTTTTTTTTTTTTTTTTTTTTTTTTT",
		],
		"exits": [{"at": [7, 0], "to": "puente_arabe", "land": [31, 29]}, {"at": [8, 0], "to": "puente_arabe", "land": [32, 29]}, {"at": [12, 8], "to": "patio_leones", "land": [6, 22]}, {"at": [16, 35], "to": "calle_mayor", "land": [16, 1]}, {"at": [17, 35], "to": "calle_mayor", "land": [17, 1]}, {"at": [45, 7], "to": "campina", "land": [1, 24], "flag": "seen_patio_leones", "notice": "road_needs_cuento"}, {"at": [45, 8], "to": "campina", "land": [1, 25], "flag": "seen_patio_leones", "notice": "road_needs_cuento"}],
		"npcs": [
			{"id": "vecina_ocho", "at": [19, 9], "actor": "vecina", "facing": "down", "name": "vecina", "says": "vecina_ocho"},
			{"id": "director_tenorio", "at": [41, 6], "actor": "funcionario", "facing": "down", "name": "director", "says": "director_tenorio", "with": {"flag": "seen_patio_leones", "says": "director_estreno"}},
			{"id": "tendero_guadalajara", "at": [21, 18], "actor": "tendero2", "facing": "down", "name": "tendero", "shop": ["pipas", "palomitas", "chupete", "bocata", "tortilla", "cantimplora"]},
			{"id": "vet_guadalajara", "at": [25, 18], "actor": "vet", "facing": "down", "name": "vet", "vet": true},
			{"id": "jubilado_concatedral", "at": [33, 7], "actor": "jubilado", "facing": "down", "name": "jubilado", "says": "jubilado_concatedral"},
			{"id": "vecino_alamin", "at": [36, 7], "actor": "vecino", "facing": "right", "name": "vecino", "says": "vecino_alamin"},
			{"id": "exploradora_guadalajara", "at": [3, 9], "actor": "exploradora", "facing": "right", "team": [["sisonazo", 52], ["libelulon", 52], ["mangaviento", 52]], "pays": 0.1, "gives": "cantimplora"},
			{"id": "aprendiz_guadalajara", "at": [13, 18], "actor": "aprendiz", "facing": "down", "team": [["adelanton", 51], ["paradon", 52]], "pays": 0.1, "gives": "bocata"},
			{"id": "sacristan_santiago", "at": [34, 15], "actor": "jubilado", "facing": "down", "name": "sacristan", "says": "sacristan_santiago"},
			{"id": "estudiante_mendoza", "at": [40, 15], "actor": "nina", "facing": "down", "name": "estudiante", "says": "estudiante_mendoza"},
			{"id": "bibliotecaria_davalos", "at": [11, 33], "actor": "vecina", "facing": "down", "name": "bibliotecaria", "says": "bibliotecaria_davalos"},
			{"id": "vecino_miradores", "at": [23, 28], "actor": "vecino", "facing": "down", "name": "vecino", "says": "vecino_miradores"},
			{"id": "ruben_palacio", "at": [16, 9], "actor": "ruben", "facing": "up", "name": "ruben", "says": "ruben_palacio", "from": "league_champion", "until": "jousts_open"},
			{"id": "adela_puente", "at": [42, 8], "actor": "adela", "facing": "down", "name": "adela", "says": "adela_puente", "from": "league_champion", "until": "jousts_open"},
		],
		"finds": [{"id": "find_guadalajara", "at": [43, 11], "item": "tortilla"}, {"id": "find_porton", "at": [20, 2], "item": "tortilla", "gives": {"tortilla": 2, "cantimplora": 2}, "text": "found_porton"}],
		"obstacles": [{"id": "porton_guadalajara", "at": [20, 4], "kind": "porton", "elements": ["metal", "roca"], "rank": 2}],
		"signs": [{"at": [6, 2], "text": "sign_entrada_guadalajara"}, {"at": [3, 2], "text": "sign_jardin_oeste"}, {"at": [5, 18], "text": "sign_torreon_cinco"}, {"at": [9, 9], "text": "sign_palacio_puntas"}, {"at": [15, 10], "text": "sign_cardenal"}, {"at": [23, 6], "text": "sign_alcazar"}, {"at": [16, 18], "text": "sign_ayuntamiento_guadalajara"}, {"at": [8, 28], "text": "sign_mercado_guadalajara"}, {"at": [37, 7], "text": "sign_torreon"}, {"at": [40, 9], "text": "sign_tablado"}, {"at": [29, 15], "text": "sign_santiago"}, {"at": [36, 15], "text": "sign_palacio_escuela"}, {"at": [34, 22], "text": "sign_abside"}, {"at": [40, 22], "text": "sign_cotilla"}, {"at": [28, 6], "text": "sign_concatedral"}, {"at": [15, 23], "text": "sign_calle_mayor_guadalajara"}, {"at": [15, 30], "text": "sign_davalos"}, {"at": [18, 22], "text": "sign_plaza_mayor"}],
		"pictures": {"2,15": "torreon_cinco_3", "21,2": "alcazar_ruinas_6", "9,6": "palacio_puntas_11", "9,15": "ayuntamiento_guadalajara_7", "18,15": "casas_plaza_mayor_10", "30,12": "santiago_6", "37,12": "palacio_mendoza_5", "38,4": "torreon_alamin_3", "42,3": "tablado_3", "31,18": "abside_3", "36,19": "palacio_cotilla_4", "29,4": "concatedral_8", "31,25": "casa_miradores_azul_5", "40,25": "casa_miradores_verde_5", "9,25": "mercado_abastos_5", "19,25": "casa_miradores_5", "25,25": "casa_miradores_ocre_5", "8,30": "palacio_davalos_6", "19,30": "casa_miradores_rosa_5", "25,30": "casa_miradores_verde_5"},
		"over": [{"floor": [16, 23], "picture": "calle_mayor", "tiles": [2, 12]}, {"floor": [0, 0], "picture": "suelo_guadalajara"}, {"floor": [42, 9], "picture": "puente_infantas"}],
		"looks": {"A": "platano", "S": "cardenal", "F": "fuente_plana", "C": "cipres", "v": "arbolito"},
		"rides": true, "wild": ["sisonazo", "libelulon"], "night": ["trasnochon"], "rare": "mangaviento", "levels": [48, 51],
	},
	"calle_mayor": {
		"tune": "barrio", "scene": "plaza", "town": "Guadalajara",
		"rows": [
			"TTTTTTTTTTTTTTTT==TTTTTTTTTTTTTTTTTTTT",
			"T=========#####====######============T",
			"T=######==#####====######=RRRRR=RRRRRT",
			"T=######==#####====######=RRRRR=RRRRRT",
			"T=######==RRRRR====RRRRRR=BWDWB=BWDWBT",
			"T=######==RRRRR====RRRRRR============T",
			"T=######==BWDWB====BWDWWB============T",
			"T=RRRRRR==========s==========######==T",
			"T=RRRRRR=====================######==T",
			"T=BWDWWB=====================######==T",
			"TCxxxxxxC=RRRRR====RRRRR=====RRRRRR==T",
			"Txxxxxxxs=RRRRR====RRRRR=====RRRRRR==T",
			"Txxbxxxxx=BWDWB====BWDWB=====BWDWWB==T",
			"T==================lxxxxxxxxsxxxl====T",
			"T==RRRRRR==========xxxxsxxxxxxxxx=RRRT",
			"T==RRRRRR==========xxbxxRRRxxxbxx=RRRT",
			"T==BWDWWB==========xxxxxBBBxxxxxx=BBBT",
			"T==================lxxvxxxxxxvxxls===T",
			"T=s=======================s==========T",
			"T=xlxxxxxxxxxxxxxxxxxxxxl=...aAaaaaaaT",
			"T=xxxxxxxxxxxxxxxxRRRxxxx=.o.aaaaRRRaT",
			"T=xxxbxxxxxxbxxxxxBBBxbxx=...aaaaRRRaT",
			"T=xxxxxxxxxxxxxxxxxxxxxxx=aaaaaabBBBaT",
			"T=lxxxxxxxxxxxxxxsxxxxxxl=Aaaaaaa....T",
			"T========#######==========aaRRRas.o..T",
			"T========#######==========aaRRRaa....T",
			"T=RRRRR==#######==RRRRR===aaBBBaaaaaaT",
			"T=RRRRR==RRRRRRR==RRRRR===abaaaaaaaaa=",
			"T=BWDWB==RRRRRRR==BWDWB===asaaaaaaaaa=",
			"T========BWWDWWB==========.....aaaaaaT",
			"T=xxxxxxCxxxxxxxCxxxxxxxx=..o..aaa..AT",
			"T=xxxxxxsxvxxxvxxxxxxxxxx=.....aAa...T",
			"TUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUT",
			"TTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTT",
		],
		"exits": [{"at": [16, 0], "to": "guadalajara", "land": [16, 34]}, {"at": [17, 0], "to": "guadalajara", "land": [17, 34]}, {"at": [37, 27], "to": "sanroque", "land": [1, 10]}, {"at": [37, 28], "to": "sanroque", "land": [1, 11]}],
		"npcs": [
			{"id": "viajero_guadalajara", "at": [17, 8], "actor": "viajero", "facing": "left", "team": [["retrason", 51], ["barbazo", 52], ["bocarriega", 52]], "pays": 0.1, "gives": "tortilla"},
			{"id": "patinadora_guadalajara", "at": [31, 26], "actor": "patinadora", "facing": "left", "team": [["libelulon", 52], ["sisonazo", 52], ["mangaviento", 52]], "pays": 0.1, "gives": "palomitas"},
			{"id": "nina_templete", "at": [29, 27], "actor": "nina", "facing": "up", "name": "nina", "says": "nina_templete"},
			{"id": "corredor_calle_mayor", "at": [12, 18], "actor": "corredor", "facing": "down", "team": [["adelanton", 52], ["sisonazo", 52]], "pays": 0.1, "gives": "pipas"},
			{"id": "pescador_jardinillo", "at": [27, 14], "actor": "pescador", "facing": "left", "team": [["bocarriega", 52], ["barbazo", 52], ["libelulon", 51]], "pays": 0.1, "gives": "chupete"},
			{"id": "vecino_carmen", "at": [6, 10], "actor": "jubilado", "facing": "down", "name": "vecino", "says": "vecino_carmen"},
			{"id": "vecina_san_nicolas", "at": [33, 13], "actor": "jubilada", "facing": "down", "name": "vecina", "says": "vecina_san_nicolas"},
			{"id": "paseante_santo_domingo", "at": [14, 22], "actor": "vecino", "facing": "up", "name": "vecino", "says": "paseante_santo_domingo"},
			{"id": "jardinero_concordia", "at": [34, 27], "actor": "abuelo", "facing": "left", "name": "jardinero", "says": "jardinero_concordia"},
		],
		"signs": [{"at": [18, 7], "text": "sign_calle_mayor_sur"}, {"at": [8, 11], "text": "sign_carmen"}, {"at": [28, 13], "text": "sign_san_nicolas"}, {"at": [23, 14], "text": "sign_jardinillo"}, {"at": [33, 17], "text": "sign_puerta_vieja"}, {"at": [17, 23], "text": "sign_fuente_seta"}, {"at": [8, 31], "text": "sign_media_iglesia"}, {"at": [27, 28], "text": "sign_templete"}, {"at": [32, 24], "text": "sign_fuente_corona"}, {"at": [26, 18], "text": "sign_parque_concordia"}, {"at": [2, 18], "text": "sign_santo_domingo"}],
		"pictures": {"10,4": "casa_miradores_5", "19,4": "casa_miradores_6", "2,7": "carmen_6", "10,10": "casa_miradores_rosa_5", "19,10": "casa_miradores_azul_5", "29,10": "san_nicolas_6", "26,2": "casa_miradores_verde_5", "32,2": "casa_miradores_rosa_5", "24,15": "neptuno_3", "34,14": "puerta_bejanque_3", "3,14": "casa_miradores_baja_6", "18,20": "fuente_seta_3", "9,27": "iglesia_plaza_7", "2,26": "casa_miradores_azul_5", "18,26": "casa_miradores_verde_5", "28,24": "templete_blanco_3", "33,20": "fuente_corona_3"},
		"over": [{"floor": [16, 1], "picture": "calle_mayor", "tiles": [2, 18]}, {"floor": [0, 0], "picture": "suelo_calle_mayor"}],
		"looks": {"A": "platano", "C": "cipres", "v": "arbolito"},
		"rides": true, "wild": [], "night": [], "rare": "", "levels": [0, 0],
	},
	"sanroque": {
		"tune": "campo", "scene": "campo", "town": "Guadalajara",
		"rows": [
			"TTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTT",
			"T,,,,,,,,A.....................T",
			"T,,,,,,,,,.~~~~~~~~.A........A.T",
			"T,,,,,,,,,.~wwwwww~...oRRRRR...T",
			"T..........~wwwwww~....RRRRRo..T",
			"T.Aaaaaaa.A~wwwwww~..A.BWDWB..AT",
			"T..aaPaaa..~wwwwww~...s.~~~.,,,T",
			"T..aaaaaa..~~~~~~~~.,,,.~~~.,,,T",
			"TA.baaaab.As..~~....,,,.~~~.,,,T",
			"T.s...o....o..~~...A,,,.~~~.s,,T",
			"=============================b.T",
			"===========s=================b.T",
			"T......yy~yyyyyyyyyyyy.......=.T",
			"T,,,,,s1.~...........1.rrrrrr=.T",
			"T,A,,,.1.~...o.....o.1.......=AT",
			"T,,,,,.1.~......o....1.RRRRRR=.T",
			"T,,,,,.1o~C.......C..1.RRRRRR=.T",
			"T,,,,,.1.~.RRRRRRR.so1.BWDWWB=.T",
			"T,,,,A.1.~.RRRRRRR...1.=======.T",
			"T,,,,,.1.~CBWWDWWBC..1s........T",
			"T,,A,,.1.~~~~~~~~~~~.1........AT",
			"T......1.............1.........T",
			"TTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTT",
		],
		"exits": [{"at": [0, 10], "to": "calle_mayor", "land": [36, 27]}, {"at": [0, 11], "to": "calle_mayor", "land": [36, 28]}],
		"npcs": [
			{"id": "jardinero_panteon", "at": [19, 19], "actor": "obrero", "facing": "right", "name": "jardinero", "says": "jardinero_panteon"},
			{"id": "abuela_paseo", "at": [28, 10], "actor": "abuela", "facing": "left", "name": "jubilada", "says": "abuela_paseo"},
			{"id": "nino_bloques", "at": [6, 7], "actor": "nino", "facing": "left", "name": "nino", "says": "nino_bloques"},
			{"id": "corredor_sanroque", "at": [17, 10], "actor": "corredor", "facing": "left", "team": [["sisonazo", 52], ["mangaviento", 52], ["libelulon", 52]], "pays": 0.1, "gives": "cantimplora"},
			{"id": "hortelana_sanroque", "at": [25, 8], "actor": "hortelana", "facing": "down", "team": [["barbazo", 51], ["anadon", 52], ["bocarriega", 52]], "pays": 0.1, "gives": "bocata"},
			{"id": "nela", "at": [18, 9], "actor": "aprendiza", "facing": "right", "team": [["mangaviento", 51, ["abollon", "cernida", "pedrada"]], ["libelulon", 51, ["enredo", "tornasol", "descarga"]], ["sedalia", 52, ["corral", "urdimbre", "portazo"]]], "pays": 0.1, "dojo": "liarla"},
		],
		"finds": [{"id": "find_sanroque", "at": [20, 19], "item": "bocata"}],
		"signs": [{"at": [2, 9], "text": "sign_paseo_sanroque"}, {"at": [11, 8], "text": "sign_piscinas_sanroque"}, {"at": [22, 6], "text": "sign_ermita_sanroque"}, {"at": [11, 11], "text": "sign_jardin_panteon"}, {"at": [6, 13], "text": "sign_hierba_sanroque"}, {"at": [19, 17], "text": "sign_panteon"}, {"at": [28, 9], "text": "sign_fin_paseo"}, {"at": [22, 19], "text": "sign_casas_sanroque"}],
		"pictures": {"23,3": "ermita_5", "23,15": "casa_miradores_6", "11,17": "panteon_7"},
		"over": [{"floor": [12, 3], "picture": "piscina"}],
		"looks": {"A": "poplar", "C": "cipres", "P": "juego_bloques", "y": "tapia", "1": "tapia_lado"},
		"rides": true, "wild": ["sisonazo", "libelulon"], "night": ["trasnochon"], "rare": "mangaviento", "levels": [49, 52],
	},
	"patio_leones": {
		"tune": "barrio", "scene": "claustro",
		"rows": [
			"NNNNNNNNNNNNN",
			"NNNNNNNNNNNNN",
			"NNNNNNNNNNNNN",
			"NNNNNNNNNNNNN",
			"NNNNNNNNNNNNN",
			"NNNNNNNNNNNNN",
			"NNNNNNNNNNNNN",
			"NnynnnnnnnynN",
			"NnnnnnnnnnnnN",
			"NnynnnnnnnynN",
			"NnnnnnnnnnnnN",
			"NnynnnnnnnynN",
			"NnnnnnnnnnnnN",
			"NnynnnnnnnynN",
			"NnnnnnnnnnnnN",
			"NnynnnnnnnynN",
			"NnnnnnnnnnnnN",
			"NnynnnnnnnynN",
			"NnnnnnnnnnnnN",
			"NnynnnnnnnynN",
			"NnnnnnnnnnnnN",
			"NnynnnnnnnynN",
			"NnnnnnnnnnnnN",
			"NNNNNNnNNNNNN",
		],
		"exits": [{"at": [6, 23], "to": "guadalajara", "land": [12, 9]}],
		"npcs": [
			{"id": "cuentacuentos", "at": [6, 8], "actor": "abuelo", "facing": "down", "name": "cuentacuentos", "says": "cuentacuentos"},
			{"id": "oyente_patio", "at": [4, 10], "actor": "nino", "facing": "up", "name": "nino", "says": "oyente_patio"},
			{"id": "oyente_dormida", "at": [8, 10], "actor": "jubilada", "facing": "up", "name": "jubilada", "says": "oyente_dormida"},
		],
		"signs": [], "pictures": {},
		"over": [{"floor": [-1, -1], "picture": "patio_leones"}],
		"looks": {"y": "columna_patio"},
		"wild": [], "night": [], "rare": "", "levels": [0, 0],
	},
	"campina": {
		"tune": "campo", "scene": "campo",
		"rows": [
			"$$$$$$$$$$$$$$$$$$$$$$$$--$$$$$$$T",
			"$$$$$$$$$$$$$$$$$$$$$$$.--.v.O.,,T",
			"$$$$$$$$$$$$$$$$$$$$$$$.--..,,,,,T",
			"$$$$$$$$$$$$$$$$$$.-------..v,,,,T",
			"$AAAAAAAAAAA.,,,,,.-------.s.,,,OT",
			"$ARRRRRRRA.,,,,,,,s--.o...O..v.,.T",
			"$.BBBBBBBs.,,,,,,,.--..v.....o..vT",
			"$.~~~~~~~~~~~~~~~~~--.....v......T",
			"$jjjjAj.jjjAjjAjAjj--.jjjAjAjjAjAT",
			"$wwwwwwwwwwwwwwwwww--wwwwwwwwwwwwT",
			"$wwwwwwwwwwwwwwwwww--wwwwwwwwwwwwT",
			"$jjjjjjjjjjjjjjjjjj--.jjjjjjjjjjjT",
			"$.ccccc.h.s......M.--.RRRR.RRRRTTT",
			"$.ccccc.....---------.BWDB.BWDBTTT",
			"$.ccccc.o...---------.s~~~~~~~~TTT",
			"$.v......o..--.....o.........v.TTT",
			"$,,,,,,,,...--.$$$$$$$$$.s,,,,.TTT",
			"$,,,,,,,,Ov.--.$$$$$$$$$.,,,,,.TTT",
			"$,,,,,,,,...--.$$$$$$$$$..,,,,.TTT",
			"$...----------.$$$$$$$$$.s.,,..TTT",
			"$...----------..o......v....O..TTT",
			"$..o--......o..............v...TTT",
			"$$$o--..CRRRRRC.RRRR.RRRR.,,,,.TTT",
			"$.s.--...BBDBB..BWDB.BWDB.,,,,.TTT",
			"------~~xxxxxxxSxxxbxxxxx..,,..TTT",
			"------..xxxxxsxxxxxxxxxxx...o..TTT",
			"$.o....v.......................TTT",
			"$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$T",
		],
		"exits": [{"at": [0, 24], "to": "guadalajara", "land": [44, 7]}, {"at": [0, 25], "to": "guadalajara", "land": [44, 8]}, {"at": [24, 0], "to": "hita", "land": [1, 33]}, {"at": [25, 0], "to": "hita", "land": [2, 33]}],
		"npcs": [
			{"id": "corredor_tortola", "at": [6, 22], "actor": "corredor", "facing": "left", "team": [["trashumon", 50], ["abejarrayo", 51]], "pays": 0.1, "gives": "bocata"},
			{"id": "ciclista_campina", "at": [14, 17], "actor": "ciclista", "facing": "left", "team": [["alpargaton", 50], ["barrizal", 51], ["caniculon", 51]], "pays": 0.1, "gives": "cantimplora"},
			{"id": "hortelana_burgo", "at": [7, 14], "actor": "hortelana", "facing": "right", "team": [["olivarro", 51], ["trashumon", 52]], "pays": 0.1, "gives": "tortilla"},
			{"id": "parapentista_muela", "at": [22, 6], "actor": "viajero", "facing": "left", "team": [["mangaviento", 52], ["incunablo", 52]], "pays": 0.1, "gives": "palomitas"},
			{"id": "vecina_tortola", "at": [17, 25], "actor": "vecina", "facing": "left", "name": "vecina", "says": "vecina_tortola"},
			{"id": "nino_burgo", "at": [27, 14], "actor": "nino", "facing": "down", "name": "nino", "says": "nino_burgo"},
			{"id": "arturo_badiel", "at": [18, 12], "actor": "arturo", "facing": "up", "name": "arturo", "says": "arturo_badiel", "from": "league_champion", "until": "jousts_open"},
			{"id": "abuelo_sopetran", "at": [10, 5], "actor": "abuelo", "facing": "up", "name": "abuelo", "says": "abuelo_sopetran"},
		],
		"finds": [{"id": "find_campina", "at": [7, 8], "item": "cantimplora"}, {"id": "find_campina_2", "at": [1, 6], "item": "tortilla", "gives": {"tortilla": 2, "cantimplora": 1}}],
		"obstacles": [{"id": "pacas_sopetran", "at": [2, 7], "kind": "pacas", "elements": ["tierra", "fuego"], "rank": 1}],
		"sightings": [{"id": "estela_badiel", "at": [17, 3], "picture": "estela_viva", "text": "saw_estela_badiel", "until": "whale_joined"}],
		"signs": [{"at": [2, 23], "text": "sign_carretera_hita"}, {"at": [13, 25], "text": "sign_tortola"}, {"at": [10, 12], "text": "sign_poste_heras"}, {"at": [22, 14], "text": "sign_torre_burgo"}, {"at": [25, 16], "text": "sign_poste_canizar"}, {"at": [25, 19], "text": "sign_poste_ciruelas"}, {"at": [18, 5], "text": "sign_badiel"}, {"at": [9, 6], "text": "sign_sopetran"}, {"at": [27, 4], "text": "sign_dos_cerros"}],
		"pictures": {"2,5": "sopetran_7", "9,22": "iglesia_tortola_5", "16,22": "casa_4", "21,22": "casa_hita_4", "22,12": "casa_hita_4", "27,12": "casa_4"},
		"over": [{"foot": [17, 0], "picture": "vista_campina", "centred": true}, {"floor": [8, 0], "picture": "estela_campina"}, {"floor": [18, 8.5], "picture": "puente_badiel"}],
		"looks": {"A": "poplar", "C": "pino", "S": "espartero", "T": "encina", "M": "mastin_capa"},
		"lookout": 5, "wild": ["trashumon", "mangaviento", "alpargaton", "barrizal"], "night": ["granducon"], "rare": "abejarrayo", "levels": [49, 52],
	},
	"hita": {
		"tune": "barrio", "scene": "plaza", "town": "Hita",
		"rows": [
			"T--TTTTTTTTTTTTTTTTTTTTTTTTTTTTTTT",
			"T--.,,,,..O....,,,,,,.....~~s....T",
			"T--,,,,,,......,,,,,,,...~~....O.T",
			"T--.,,,,...O....,,,,,....~~......T",
			"T--^^^^^^^^^^^^^^^^^^^^^^^^Q^^^^^T",
			"T--^RRR^^^^RRR^^^^^RRR^^^^^Q^^^^^T",
			"T--^BDBs^^^BDB^^^^^BDB^^^^^Q^^^^^T",
			"T--~~~~~~~~~~~~~~~~~~~~~~~~~~~~~.T",
			"T--s.o.......o......o.....l~.....T",
			"T--..RRRR.RRRR.RRRR.RRRR...~RRRR.T",
			"T--..BWDB.BWDB.BWDB.BWDB...~BWDB.T",
			"T--1bs~~~~~~~~~~~~~~~~~~~~~~~~~~.T",
			"T--1.......ol.......l..o.C.......T",
			"T--1..RRR....RRRRR.......RRRRRRR.T",
			"T--1..RRR....RRRRR.RRRRR.RRRRRRR.T",
			"T--1..BDBs..sBWDWBsBBBBBsBWWDWWB.T",
			"T--1xxxxxxxlxxxxxxxxxxxx~~~~~~~~.T",
			"T--1yyyyyyyyyQQyyyyy...........v.T",
			"T--1xxxxxxxxxxxxRRRR.RRRR.RRRR...T",
			"T--1xxxxxxxxxxxxBWDB.BWDB.BWDB...T",
			"T--1xlxxxxxxxxFxxxxxl~~~~~~~~~...T",
			"T--1xxxxxxxxxsxxxxAx....o.....hh.T",
			"T--RRRR@xx@RRxxlxxxx.....v....hh.T",
			"T--BBBB@xx@BB....................T",
			"T--..H.sxx...RRRRRRRRRRRRRRR.....T",
			"T--.....xx...RRRRRRRRRRRRRRR.....T",
			"T--.,,M.xxl..BBBBBBBBBBBBBBB.....T",
			"T--,,,,.xx.Sfaaaaaaaaaaaaaaflv,,,T",
			"T--,,,,.xxaaaaaaaaaaaaaaasGf..,,,T",
			"T--,,,,.xx.sfaaaammmmmmaaaaf..,,,T",
			"T--.,,..xx..faaaaaaaaaaaaaaf.O,,.T",
			"T--.....xx..ffffffffffffffff.v...T",
			"T--xxxxxxxs....o.......s.........T",
			"T--....v...................o.....T",
			"T--TTTTTTTTTTTTTTTTTTTTTTTTTTTTTTT",
		],
		"exits": [{"at": [1, 34], "to": "campina", "land": [24, 1]}, {"at": [2, 34], "to": "campina", "land": [25, 1]}, {"at": [15, 15], "to": "casa_museo", "land": [5, 7]}, {"at": [20, 6], "to": "bodego", "land": [3, 5]}],
		"npcs": [
			{"id": "exploradora_cerro", "at": [21, 3], "actor": "exploradora", "facing": "right", "team": [["granducon", 51], ["tejagato", 52]], "pays": 0.1, "gives": "cantimplora"},
			{"id": "pescador_pilon", "at": [4, 24], "actor": "pescador", "facing": "right", "team": [["barbazo", 51], ["anadon", 51], ["bocarriega", 52]], "pays": 0.1, "gives": "tortilla"},
			{"id": "patinadora_cuesta", "at": [10, 30], "actor": "patinadora", "facing": "left", "team": [["mangaviento", 52], ["libelulon", 52]], "pays": 0.1, "gives": "palomitas"},
			{"id": "aprendiz_palenque", "at": [29, 25], "actor": "aprendiz", "facing": "left", "team": [["carlancon", 52], ["olivarro", 52]], "pays": 0.1, "gives": "bocata"},
			{"id": "librada", "at": [15, 27], "actor": "jubilada", "facing": "down", "says": "librada"},
			{"id": "tendero_hita", "at": [23, 20], "actor": "tendero2", "facing": "down", "name": "tendero", "shop": ["pipas", "palomitas", "chupete", "bocata", "tortilla", "cantimplora"]},
			{"id": "vet_hita", "at": [28, 20], "actor": "vet", "facing": "down", "name": "vet", "vet": true},
			{"id": "vecina_plaza_hita", "at": [11, 19], "actor": "vecina", "facing": "down", "name": "vecina", "says": "vecina_plaza_hita"},
			{"id": "jubilado_balcon", "at": [6, 11], "actor": "jubilado", "facing": "left", "name": "jubilado", "says": "jubilado_balcon"},
			{"id": "abuela_bodego", "at": [9, 7], "actor": "abuela", "facing": "down", "name": "abuela", "says": "abuela_bodego"},
			{"id": "nino_palenque", "at": [22, 28], "actor": "nino", "facing": "down", "name": "nino", "says": "nino_palenque"},
			{"id": "justa_gabriel", "at": [17, 27], "actor": "gabriel", "facing": "down", "name": "gabriel", "says": "justa_gabriel", "from": "jousts_open"},
			{"id": "justa_bruno", "at": [19, 27], "actor": "bruno", "facing": "down", "name": "bruno", "says": "justa_bruno", "from": "jousts_open"},
			{"id": "justa_emma", "at": [23, 27], "actor": "emma", "facing": "down", "name": "emma", "says": "justa_emma", "from": "jousts_open"},
			{"id": "justa_adela", "at": [13, 27], "actor": "adela", "facing": "down", "name": "adela", "says": "justa_adela", "from": "jousts_open"},
			{"id": "justa_amaya", "at": [24, 30], "actor": "amaya", "facing": "up", "name": "amaya", "says": "justa_amaya", "from": "jousts_open"},
			{"id": "justa_ruben", "at": [26, 30], "actor": "ruben", "facing": "up", "name": "ruben", "says": "justa_ruben", "from": "jousts_open"},
			{"id": "justa_arturo", "at": [14, 30], "actor": "arturo", "facing": "up", "name": "arturo", "says": "justa_arturo", "from": "jousts_open"},
			{"id": "juez_justas", "at": [26, 29], "actor": "carrito", "facing": "left", "says": "juez_justas", "from": "jousts_open"},
		],
		"finds": [{"id": "find_hita", "at": [31, 1], "item": "tortilla"}],
		"signs": [{"at": [28, 1], "text": "sign_cumbre_hita"}, {"at": [7, 6], "text": "sign_bodegos"}, {"at": [3, 8], "text": "sign_poste_espinosa"}, {"at": [5, 11], "text": "sign_mirador_hita"}, {"at": [9, 15], "text": "sign_ayuntamiento_hita"}, {"at": [12, 15], "text": "sign_casa_museo"}, {"at": [18, 15], "text": "sign_san_pedro"}, {"at": [24, 15], "text": "sign_san_juan"}, {"at": [13, 21], "text": "sign_plaza_hita"}, {"at": [7, 24], "text": "sign_puerta_hita"}, {"at": [11, 29], "text": "sign_palenque"}, {"at": [25, 28], "text": "sign_estafermo"}, {"at": [23, 32], "text": "sign_camino_padilla"}, {"at": [10, 32], "text": "sign_km_hita"}],
		"pictures": {"4,5": "bodego_3", "11,5": "bodego_3", "19,5": "bodego_3", "5,9": "casa_hita_4", "10,9": "casa_ladrillo_4", "15,9": "casa_hita_4", "20,9": "casa_ladrillo_4", "28,9": "casa_hita_4",
			"6,13": "ayuntamiento_hita_3", "13,13": "casa_museo_5", "19,14": "san_pedro_5", "25,13": "san_juan_7", "16,18": "casa_soportal_4", "21,18": "shop_4", "26,18": "vet_4",
			"3,22": "muralla_hita_4", "11,22": "muralla_hita_2", "13,24": "gradas_palenque_15"},
		"over": [{"foot": [17, 0], "picture": "vista_cerro", "centred": true}, {"foot": [7, 23], "picture": "puerta_hita"}],
		"looks": {"T": "retama", "m": "tela_justa", "1": "muralla_lado", "y": "parapeto", "A": "arbolito", "C": "cipres", "H": "pilon", "M": "picota", "S": "guerrero", "G": "estafermo", "f": "valla_palenque", "^": "talud_rojo"},
		"rides": true, "dry": true, "around": "scrub", "lookout": 5,
		"wild": ["olivarro", "incunablo", "tejagato"], "night": ["granducon"], "rare": "birretin", "levels": [49, 52],
	},
	"bodego": {
		"tune": "barrio", "scene": "plaza",
		"rows": [
			"ZZZZZZZ",
			"ZzzzzzZ",
			"ZzzzzzZ",
			"ZZZzZZZ",
			"ZzzzzzZ",
			"ZzzzzzZ",
			"ZZZzZZZ",
		],
		"exits": [{"at": [3, 6], "to": "hita", "land": [20, 7]}],
		"npcs": [],
		"finds": [{"id": "find_bodego", "at": [3, 1], "item": "cantimplora", "gives": {"cantimplora": 2, "tortilla": 1}}],
		"obstacles": [{"id": "oscuro_bodego", "at": [3, 3], "kind": "fondo_oscuro", "elements": ["luz", "fuego", "rayo"], "rank": 1}],
		"signs": [], "pictures": {},
		"wild": [], "night": [], "rare": "", "levels": [0, 0],
	},
	"casa_museo": {
		"tune": "barrio", "scene": "plaza",
		"rows": [
			"NNNNNNNNNNN",
			"NY4YYGYY7YN",
			"NnnnngnnnnN",
			"N6nnngnnn6N",
			"NnnnngnnnnN",
			"NnnnngnnnnN",
			"NnnnnnnnnnN",
			"NnnnnnnnnnN",
			"NNNNNnNNNNN",
		],
		"exits": [{"at": [5, 8], "to": "hita", "land": [15, 16]}],
		"npcs": [
			{"id": "guia_libro", "at": [3, 4], "actor": "funcionario", "facing": "right", "says": "guia_libro"},
		],
		"signs": [{"at": [5, 1], "text": "sign_libro_hita"}, {"at": [8, 1], "text": "sign_raton_guadalajara"}], "pictures": {},
		"looks": {"G": "atril_libro", "7": "vitrina", "4": "window"},
		"wild": [], "night": [], "rare": "", "levels": [0, 0],
	},
	"riosur": {
		"tune": "campo", "scene": "humedal", "town": "Mejorada del Campo",
		"rows": [
			"TTTTTTTTTTTaaTTTTTTTTTTT",
			"TRRRRRRRR..aa..P...A...T",
			"TRRRRRRRR..aa.o..b..v..T",
			"TRRRRRRRR.saa.....,,,..T",
			"TRRRRRRRRwwkkwwwwwwwwwjT",
			"TBBBBBBBBwwwwwwwwwwwwwjT",
			"TjAjjjjjjwwwwwwwwwwwwwjT",
			"TjMwwwwwwwwwwwwwwwwwwwjT",
			"TjjjjjjjjjjjjjjjwwwwwwjT",
			"TjwwwwwwwwwwwwwwwwwwwwjT",
			"TjwwMwwww,,O..wwww,,,aaa",
			"Tjwwwwwww,,...wwww,,,aaa",
			"TjwwwwwwwwwwwwwwwwwwwwjT",
			"Tccc.wwwjjjjjjjjjjjjjjjT",
			"TcSc..wwwwwwwjjjjjjjjjjT",
			"Tcc,,wwwwwwwwjwwwwwwwwjT",
			"Tj,,,wwwwwwwwwwwww..wwjT",
			"Tj,,,wwwwwwwwjwwwwwwwwjT",
			"TjwwwwwwwwwwwjjjjjjjjjjT",
			"ttttwwwwwwwwwwwwwwwwtttt",
			"TjjwwwwwwwwwwwwwwwwjjjjT",
			"Tjjwwwww@wwwwww@www...jT",
			"TjwwwwwwwmwkkwwwwMwwwwjT",
			"T.,,,......aa.....A....T",
			"T.,,,o..b..aas....v..b.T",
			"T..........aa..........T",
			"TTTTTTTTTTTaaTTTTTTTTTTT",
		],
		"exits": [{"at": [11, 0], "to": "mejorada", "land": [4, 35]}, {"at": [12, 0], "to": "mejorada", "land": [5, 35]}, {"at": [23, 10], "to": "velilla", "land": [1, 9]}, {"at": [23, 11], "to": "velilla", "land": [1, 10]}, {"at": [11, 26], "to": "rivas", "land": [30, 1]}, {"at": [12, 26], "to": "rivas", "land": [31, 1]}],
		"npcs": [
			{"id": "piraguista_sur", "at": [17, 6], "actor": "piraguista", "facing": "left", "team": [["gravilla", 34], ["libelin", 34]], "gives": "cantimplora"},
			{"id": "remera", "at": [7, 16], "actor": "remero", "facing": "right", "team": [["juncalin", 34], ["barbazo", 35]], "gives": "bocata"},
			{"id": "pescadora_sur", "at": [19, 10], "actor": "pescador", "facing": "left", "team": [["gravilla", 35], ["acequion", 35]], "gives": "tortilla"},
			{"id": "hortelana_piul", "at": [5, 14], "actor": "hortelana", "facing": "right", "team": [["erizal", 34], ["juncalin", 34]], "pays": 0.1, "gives": "chupete"},
			{"id": "trenero_puente", "at": [20, 21], "actor": "chatarrero", "facing": "left", "team": [["bidoncol", 34], ["torreon", 35]], "pays": 0.1, "gives": "pipas"},
		],
		"finds": [{"id": "find_remanso", "at": [18, 16], "item": "tortilla", "gives": {"tortilla": 3, "chupete": 1}, "text": "found_remanso"}, {"id": "find_isla_sur", "at": [13, 11], "item": "cantimplora"}],
		"obstacles": [{"id": "carrizo_riosur", "at": [13, 16], "kind": "carrizo", "elements": ["metal", "planta"], "rank": 2}],
		"signs": [{"at": [10, 3], "text": "sign_riosur"}, {"at": [13, 24], "text": "sign_desembarco"}], "pictures": {"1,1": "convento_rivas_8"},
		"looks": {"M": "patos_laguna", "P": "poste_ciguena", "S": "espantapajaros", "m": "barca"},
		"over": [{"at": [4, 19], "picture": "puente_poveda"}],
		"boat": true,
		"fish": {"wild": ["barbazo", "gravilla", "pinzarro"], "rare": "alcionin", "levels": [31, 34]},
		"wild": ["juncalin", "libelin", "anadon", "abejarrayo"], "night": ["trasnochon", "mapachorro"], "rare": "alcionin", "levels": [31, 34],
	},
	"velilla": {
		"tune": "campo", "scene": "humedal",
		"rows": [
			"TTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTT",
			"TjAjjjjjjjjjjjA.TTTTTTTTTTTTTTTTTTTT",
			"TAjjwwwwwwwwwj..UTTTTTTTUTTTTTTTTTTT",
			"Tjjwwwwwwwwwwwj.URRRRRRRU.oRRRRRR..T",
			"Tjwwwwwwwwwwwwj.URRRRRRRUo.RRRRRRo.T",
			"TjwwwwMwwwwwwwj.oRRRRRRRU..BDWWDB.oT",
			"TCjwwwwwwwwwwj..ABBBDBBBAxlxxxxxxlxT",
			"T..jjwkkwwjjj.HoxxxxxxxxxxxxxxxxxxxT",
			"Ts...okko...o...xxxxxxxxlxsA.o.o.AxT",
			"aaaaaaaaaaaaaaaaxxxxSxxxxxx...P...xT",
			"aaaaaaaaaaaaaaaaxxxxxxxxxxx.......xT",
			"T.o.......b.Caa.xbxxxxxbxxx.b...b.xT",
			"TRRRRR.,,,,..aa.lxxxxxxxxxxxxxxxxxxT",
			"TRRRRRo,,,,,.aa.sxoxxxoxlxsUUUUUUxxT",
			"TBBDBB.,,,,,.aao.....o...xxRRRRRRxxT",
			"T..a...,,A,,.aa.RRRR.RRRRxxRRRRRRxxT",
			"T.sa.jjj.,,..aa.RRRR.RRRRxxRRRRRRxxT",
			"T.a.jwwwj.,oCaa.BDWBUBWDBxxBWDDWBxxT",
			"T.a.jwwwwjA..aaaaaaaaaaaaaaaaaaaaaaT",
			"T.b..jjjj..o.aaaaaaaaaaaaaaaaaaaaaaT",
			"T..o......o.saa...o....s..o.....o..T",
			"T.......A....aa.RRRRRRA......A.....T",
			"T.RRRRRRURRRRaaFRRRRRRURRRRRRURRRR.T",
			"T.RRRRRRURRRRaa.RRRRRRURRRRRRURRRR.T",
			"T.BDWWDBlBWDBaa.BWDWWBlBDWWDBlBWDB.T",
			"TaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaT",
			"TUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUT",
			"TTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTT",
		],
		"exits": [{"at": [0, 9], "to": "riosur", "land": [22, 10]}, {"at": [0, 10], "to": "riosur", "land": [22, 11]}],
		"npcs": [
			{"id": "pescador_raso", "at": [7, 7], "actor": "pescador", "facing": "up", "team": [["barbazo", 33], ["charquin", 34]], "pays": 0.1, "gives": "tortilla"},
			{"id": "patinadora_velilla", "at": [21, 11], "actor": "patinadora", "facing": "down", "team": [["libelin", 33], ["anadon", 33]], "pays": 0.1, "gives": "cantimplora"},
			{"id": "primo_velilla", "at": [18, 9], "actor": "vecino", "facing": "down", "name": "vecino", "says": "primo_velilla"},
			{"id": "abuela_velilla", "at": [22, 12], "actor": "jubilada", "facing": "left", "name": "abuela_tortilla", "says": "abuela_velilla"},
			{"id": "bibliotecaria_velilla", "at": [30, 18], "actor": "jubilada", "facing": "down", "name": "bibliotecaria", "says": "bibliotecaria_velilla"},
			{"id": "nino_velillas", "at": [31, 10], "actor": "nino", "facing": "left", "name": "nino", "says": "nino_velillas"},
			{"id": "madre_velillas", "at": [29, 11], "actor": "madre", "facing": "up", "name": "vecina", "says": "madre_velillas"},
			{"id": "acomodador_velilla", "at": [15, 24], "actor": "jubilado", "facing": "down", "name": "vecino", "says": "acomodador_velilla"},
			{"id": "vecina_adosados_velilla", "at": [1, 24], "actor": "vecina", "facing": "down", "name": "vecina", "says": "vecina_adosados_velilla"},
			{"id": "ciclista_velilla", "at": [28, 7], "actor": "ciclista", "facing": "down", "team": [["libelin", 34], ["juncalin", 33]], "pays": 0.1, "gives": "cantimplora"},
			{"id": "musica_velilla", "at": [34, 24], "actor": "aprendiza", "facing": "down", "team": [["anadon", 33], ["trasnochon", 34]], "pays": 0.1, "gives": "palomitas"},
		],
		"finds": [{"id": "find_velilla", "at": [10, 19], "item": "bocata", "gives": {"bocata": 2, "cantimplora": 1}, "text": "found_velilla"}, {"id": "find_velilla_sur", "at": [33, 20], "item": "pipas"}],
		"signs": [{"at": [1, 8], "text": "sign_raso"}, {"at": [16, 13], "text": "sign_velilla"}, {"at": [2, 16], "text": "sign_observatorio_raso"}, {"at": [26, 13], "text": "sign_biblioteca_velilla"}, {"at": [23, 20], "text": "sign_auditorio_velilla"}, {"at": [26, 8], "text": "sign_plaza_velillas"}, {"at": [12, 20], "text": "sign_calle_sur_velilla"}],
		"pictures": {"17,3": "iglesia_velilla_7", "1,12": "observatorio_5", "16,15": "chalet_4", "21,15": "ayto_velilla_4", "27,3": "adosados_b_6", "27,14": "library_6", "2,22": "adosados_crema_6", "9,22": "chalet_4", "16,21": "casa_cultura_6", "23,22": "adosados_6", "30,22": "chalet_4"},
		"looks": {"M": "patos_laguna", "H": "penasco_blanco", "C": "tamarisco", "S": "fuente_vigas", "l": "farola_columna"},
		"fish": {"wild": ["cubillo", "barbazo"], "rare": "charquin", "levels": [25, 27]},
		"wild": ["juncalin", "anadon", "libelin"], "night": ["trasnochon"], "rare": "alcionin", "levels": [31, 34],
	},
	"rivas": {
		"tune": "barrio", "scene": "humedal",
		"rows": [
			"TTTTTTaTTTTTTTTTTTTTTTTTTTTTTTaaTT",
			"T.....a....U....URRRRRRRRRRRRRaaAT",
			"TRRRRRaRRRRURRRRURRRRRRRRRRRRRaa.T",
			"TRRRRRaRRRRURRRRURRRRRRRRRRRRRaa.T",
			"TBWDWBaBWDBUBWDBUBBBBBBBBBBBBBaa.T",
			"Ts.a.s...a.s..a.stttttttttttttkktt",
			"aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa.T",
			"aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa.T",
			"T.aa.......s.....l.....b....o.aa.T",
			"T.aajjjjjjjjkkjjjjjjjjjjjjjjjjaa.T",
			"TPaajwwwwwwwwwmwwwwwwwwwwMwwwjaarT",
			"T.aajwwMwwwwwwwwwwMwwwwwwwwwwjaa.T",
			"TAaajwwwwwwwwwwwwwwwrOrwwwwwwjaaPT",
			"T.aajwwwwwwwwwwwwwwwwwwwwwwMwjaa.T",
			"TraajwwwwwRRRRRRRwwwwwRRRRRwwjaa.T",
			"T.aajwMwwwRRRRRRRwwwwwRRRRRwwjaaPT",
			"T.aajjjjjjBWWDWWBjjjjjBWDWBjjjaa.T",
			"T.aa.ov..H...a...@@@....as..P.aa.T",
			"TAaa...b..y..a..s@@@..l.a.o.b.aa.T",
			"T.aaaaaaaaaaaaaaaaaaaaaaaaaaaaaa.T",
			"T.aaaaaaaaaaaaaaaaaaaaaaaaaaaaaa.T",
			"TAs.........s..A..b.v......A..o..T",
			"TjjRRRRRRRRRjjjjjjjjjjjjjjjjjjjjjT",
			"TwwBBBBBBBBBwwwwwwwwwwwwwwwwwwwwwT",
			"wwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwww",
			"TTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTT",
		],
		"exits": [{"at": [6, 0], "to": "rivas_centro", "land": [10, 28]}, {"at": [30, 0], "to": "riosur", "land": [11, 25]}, {"at": [31, 0], "to": "riosur", "land": [12, 25]}, {"at": [0, 6], "to": "cantiles", "land": [26, 9]}, {"at": [0, 7], "to": "cantiles", "land": [26, 10]}, {"at": [24, 16], "to": "observatorio", "land": [5, 7]}],
		"npcs": [
			{"id": "tendera_rivas", "at": [9, 5], "actor": "tendera", "facing": "down", "name": "tendera", "shop": ["pipas", "palomitas", "chupete", "bocata", "tortilla", "cantimplora"]},
			{"id": "vet_rivas", "at": [14, 5], "actor": "veterinaria", "facing": "down", "name": "vet", "vet": true},
			{"id": "guia_rivas", "at": [13, 17], "actor": "exploradora", "facing": "down", "name": "guia_rivas", "says": "guia_rivas"},
			{"id": "vecino_rivas", "at": [28, 8], "actor": "vecino", "facing": "left", "name": "vecino", "says": "vecino_rivas"},
			{"id": "nina_rivas", "at": [15, 8], "actor": "nina", "facing": "down", "name": "nina", "says": "nina_rivas"},
			{"id": "fotografo", "at": [20, 17], "actor": "viajero", "facing": "up", "team": [["libelin", 35], ["alcionin", 35], ["juncalin", 36]], "gives": "palomitas"},
			{"id": "jubilada_rivas", "at": [21, 21], "actor": "jubilada", "facing": "up", "name": "jubilada", "says": "jubilada_rivas"},
			{"id": "ciclista_campillo", "at": [3, 13], "actor": "ciclista", "facing": "down", "team": [["vencejet", 35], ["libelin", 35]], "pays": 0.1, "gives": "cantimplora"},
			{"id": "maquinista_campillo", "at": [26, 7], "actor": "revisor", "facing": "up", "team": [["bidoncol", 35], ["cabrasa", 36]], "pays": 0.1, "gives": "bocata"},
			{"id": "pajarera_campillo", "at": [31, 14], "actor": "exploradora", "facing": "left", "team": [["anadon", 35], ["alcionin", 36]], "pays": 0.1, "gives": "chupete"},
		],
		"finds": [{"id": "find_rivas", "at": [28, 21], "item": "tortilla"}],
		"sightings": [{"id": "martinebla", "at": [13, 11], "picture": "garza_niebla", "text": "saw_martinebla"}],
		"signs": [{"at": [2, 21], "text": "sign_arganda"}, {"at": [11, 5], "text": "sign_rivas"}, {"at": [11, 8], "text": "sign_laguna_campillo"}, {"at": [25, 17], "text": "sign_observatorio"}, {"at": [1, 5], "text": "sign_cortados"}, {"at": [5, 5], "text": "sign_subida_rivas"},
			{"at": [16, 18], "text": "sign_elefantes"}, {"at": [12, 21], "text": "sign_puente_hierro"}, {"at": [16, 5], "text": "sign_tren_laguna"}],
		"pictures": {"1,2": "iglesia_rivas_5", "7,2": "shop_4", "12,2": "vet_4", "10,14": "centro_campillo_7", "22,14": "observatorio_5", "17,1": "acantilado_13", "3,22": "puente_arganda_9"},
		"looks": {"M": "patos_laguna", "P": "poste_ciguena", "H": "bicis", "y": "papelera", "m": "barca"},
		"over": [{"foot": [20, 5], "picture": "tren_vapor"}, {"foot": [17, 18], "picture": "elefantes_3"}],
		"fish": {"wild": ["barbazo", "gravilla", "libelin"], "rare": "alcionin", "levels": [32, 35]},
		"wild": [], "night": [], "rare": "", "levels": [0, 0],
	},
	"rivas_centro": {
		"tune": "barrio", "scene": "barrio",
		"rows": [
			"TTTTTTTTTTTTTTTTTTTTT--TTTTTTTTTTTTTTTTTTTTT",
			"TTTTTTTTTTTTTTTTTTTTT--TTTTTTTTTTTTTTTTTTTTT",
			"UURRRRRRUA.o.ARRRRRRU--URRRRRRURRRRUUUUUUUUU",
			"UURRRRRRUb....RRRRRRU--URRRRRRURRRRUUUUUUUUU",
			"UURRRRRRU..F..RRRRRRU--URRRRRRURRRRURRRRRRRU",
			"UURRRRRRU....oRRRRRRU--URRRRRRURRRRURRRRRRRU",
			"UUBWWWDBU.o.b.BWWWDBU--UBWWWDBUBWDBUBDWWWWBU",
			"U===l=========s==l==s--s===l==s====s=====l=U",
			"U----H----------------------------G--------U",
			"U--------------E------------H--------------U",
			"U,,,,A..oUUUUUUUUUyxxxxxyUUUUUUUUUUUUUUUUUUU",
			"U,,,,....UUUUUUUUUsbxxxbxUUUUUUUURRRRRRRRRUU",
			"U,,,,...AURRRRRRRRxxxxxxxRRRRRRRURRRRRRRRRUU",
			"U....o...URRRRRRRRxxxFxxxRRRRRRRURRRRRRRRRUU",
			"UA.....b.URRRRRRRRxxxxxxxRRRRRRRURRRRRRRRRUU",
			"U..o..A..UBWWDDWWBlxxxxxlBDDBWWBUBWBWDWBWBUU",
			"U==l=====s========xMxxxxs=======s========l=U",
			"U------------------------------E------H----U",
			"U-----G------------------------------------U",
			"UUUUUUUUUaaUUUUUUUUUUUUUUUUUUUUUUC........CU",
			"UUUUUUUUUaaUUUUUUUURRRRRRURRRRRRU.......o..U",
			"UURRRRRRUaaURRRRRRURRRRRRURRRRRRUs..C......U",
			"UURRRRRRUaaURRRRRRURRRRRRURRRRRRU....,,,,,.U",
			"UURRRRRRUaaURRRRRRURRRRRRURRRRRRU.o..,,,,,CU",
			"UUBDWWDBUaaUBDWWDBUBWWDWBUBWWWDBU....,,,,,.U",
			"U====l===aas============l=======U...o,,,,,.U",
			"U..r......Q...r.......O......r..U..b...b...U",
			"U....O.r..Q.O...r..r....r.......UffffffffffU",
			"UUUUUUUUUUQUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUU",
			"UUUUUUUUUUQUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUU",
		],
		"exits": [{"at": [21, 0], "to": "covibar", "land": [17, 28]}, {"at": [22, 0], "to": "covibar", "land": [18, 28]}, {"at": [10, 29], "to": "rivas", "land": [6, 1]}],
		"npcs": [
			{"id": "funcionaria_rivas", "at": [19, 14], "actor": "funcionario", "facing": "right", "name": "funcionaria", "says": "funcionaria_rivas"},
			{"id": "nino_fuente_rivas", "at": [22, 14], "actor": "nino", "facing": "up", "name": "nino", "says": "nino_fuente_rivas"},
			{"id": "bibliotecaria_rivas", "at": [27, 16], "actor": "vecina", "facing": "down", "name": "bibliotecaria", "says": "bibliotecaria_rivas"},
			{"id": "acomodador_rivas", "at": [38, 16], "actor": "joven", "facing": "down", "name": "vecino", "says": "acomodador_rivas"},
			{"id": "jubilado_encuentro", "at": [10, 5], "actor": "jubilado", "facing": "right", "name": "jubilado", "says": "jubilado_encuentro"},
			{"id": "vecina_urbanizacion", "at": [4, 25], "actor": "senora", "facing": "down", "name": "vecina", "says": "vecina_urbanizacion"},
			{"id": "abuelo_bellavista", "at": [36, 26], "actor": "abuelo", "facing": "down", "name": "abuelo", "says": "abuelo_bellavista"},
			{"id": "nina_montarco", "at": [4, 14], "actor": "nina", "facing": "left", "name": "nina", "says": "nina_montarco"},
			{"id": "monitor_pabellon", "at": [39, 7], "actor": "corredor", "facing": "down", "name": "vecino", "says": "monitor_pabellon"},
			{"id": "vecino_bajada", "at": [9, 22], "actor": "vecino", "facing": "right", "name": "vecino", "says": "vecino_bajada"},
			{"id": "corredora_rivas", "at": [26, 8], "actor": "corredor", "facing": "left", "team": [["vencejet", 35], ["raposal", 36]], "pays": 0.1, "gives": "cantimplora"},
			{"id": "ciclista_rivas", "at": [13, 17], "actor": "ciclista", "facing": "right", "team": [["libelin", 35], ["abejarrayo", 35], ["alpargaton", 36]], "pays": 0.1, "gives": "bocata"},
			{"id": "exploradora_bellavista", "at": [38, 21], "actor": "exploradora", "facing": "down", "team": [["raposal", 36], ["vencejet", 36]], "pays": 0.1, "gives": "chupete"},
			{"id": "patinadora_rivas", "at": [21, 11], "actor": "patinadora", "facing": "down", "team": [["anadon", 35], ["juncalin", 36]], "pays": 0.1, "gives": "palomitas"},
		],
		"finds": [{"id": "find_rivas_centro", "at": [2, 26], "item": "bocata"}, {"id": "find_bellavista", "at": [41, 21], "item": "palomitas"}],
		"signs": [{"at": [20, 7], "text": "sign_rivas_centro"}, {"at": [18, 11], "text": "sign_ayto_rivas"}, {"at": [24, 16], "text": "sign_casa_cultura_rivas"}, {"at": [32, 16], "text": "sign_auditorio_rivas"}, {"at": [14, 7], "text": "sign_parque_encuentro"}, {"at": [35, 7], "text": "sign_pabellon_azul"}, {"at": [9, 16], "text": "sign_parque_montarco"}, {"at": [33, 21], "text": "sign_bellavista"}, {"at": [11, 25], "text": "sign_bajada_laguna"}, {"at": [30, 7], "text": "sign_adosados_rivas"}, {"at": [23, 7], "text": "sign_covibar_camino"}],
		"pictures": {"2,2": "bloque_puerto_6", "14,2": "bloque_puerto2_6", "24,2": "bloque_puerto_6", "31,2": "piso_ropa_4", "36,4": "pabellon_azul_7", "10,12": "ayto_rivas_8", "25,12": "casa_cultura_rivas_7", "33,11": "auditorio_rivas_9", "2,21": "adosados_c_6", "12,21": "adosados_crema_b_6", "19,20": "bloque_ropa_6", "26,20": "bloque_puerto3_6"},
		"looks": {"A": "platano", "C": "pino", "y": "macetero_cubo", "H": "coche_rojo", "E": "coche_blanco", "G": "coche_azul", "M": "parada_bus", "f": "baranda"},
		"wild": ["vencejet", "abejarrayo", "raposal"], "night": ["trasnochon", "mapachorro"], "rare": "", "levels": [32, 35],
	},
	"covibar": {
		"tune": "barrio", "scene": "barrio",
		"rows": [
			"TTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTT",
			"TTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTT",
			"U........UTTTTTTUUUURRRRRRURRRRRRUUU",
			"U.@@@@@@.URRRRRRUUUURRRRRRURRRRRRUUU",
			"U.@@@@@@.URRRRRRUUUURRRRRRURRRRRRUUU",
			"U.@@@@@@.URRRRRRUUUURRRRRRURRRRRRUUU",
			"U.@@@@@@.UBWDDWBUUUUBWWWDBUBWWWDBUUU",
			"U===l====s=====Ms==s===l========l==U",
			"U-----------E----------------------U",
			"U----H-------------------------G---U",
			"UUUUUUUUAUUUUxxxx--UUUUUUUUUUUUUUUUU",
			"UURRRRRRxRRRRxbxx--URRRRRRURRRRRRRRU",
			"UURRRRRRxRRRRxxxs--URRRRRRURRRRRRRRU",
			"UURRRRRRxBWDBxxxx--URRRRRRURRRRRRRRU",
			"UURRRRRRxxxxxxFxx--URRRRRRURRRRRRRRU",
			"UUBWWWDBxxbxbxxxx--UBWWWDBUBDDBBBBBU",
			"U===l===lxxxxxxxl--===l===s======l=U",
			"U------G-----------------------H---U",
			"U----------------------E-----------U",
			"UCaaaCaaaaUUUUUUU--=A..b...A......AU",
			"UabaaaaaaCURRRRRR--=...............U",
			"UaaaaaaaaaURRRRRR--=F.F.F.F.F.F....U",
			"UaaCaaaaaaURRRRRR--s.............o.U",
			"UaaaaaPaaaURRRRRR--aaaaaaaaaaaaaaaaU",
			"U,,,,aaaaaUBWWWDB--=..b....b.......U",
			"U,,,,aaaCa===l===--=....o.......RRRU",
			"U,,,,aaaaas======--s.o...A..o...BBBU",
			"U,,,,aabaA=======--=A............sAU",
			"UUUUUUUUUUUUUUUUU--UUUUUUUUUUUUUUUUU",
			"UUUUUUUUUUUUUUUUU--UUUUUUUUUUUUUUUUU",
		],
		"exits": [{"at": [17, 29], "to": "rivas_centro", "land": [21, 1]}, {"at": [18, 29], "to": "rivas_centro", "land": [22, 1]}],
		"npcs": [
			{"id": "socorrista_covibar", "at": [8, 5], "actor": "joven", "facing": "left", "name": "vecino", "says": "socorrista_covibar"},
			{"id": "vecina_covibar", "at": [12, 7], "actor": "vecina", "facing": "down", "name": "vecina", "says": "vecina_covibar"},
			{"id": "abuela_plazas", "at": [11, 15], "actor": "abuela", "facing": "right", "name": "abuela", "says": "abuela_plazas"},
			{"id": "nino_plazas", "at": [14, 12], "actor": "nino", "facing": "down", "name": "nino", "says": "nino_plazas"},
			{"id": "sacristan_monica", "at": [29, 16], "actor": "jubilado", "facing": "down", "name": "vecino", "says": "sacristan_monica"},
			{"id": "turista_monica", "at": [32, 16], "actor": "viajero", "facing": "up", "name": "turista", "says": "turista_monica"},
			{"id": "madre_asturias", "at": [6, 20], "actor": "madre", "facing": "down", "name": "vecina", "says": "madre_asturias"},
			{"id": "nina_asturias", "at": [7, 22], "actor": "nina", "facing": "down", "name": "nina", "says": "nina_asturias"},
			{"id": "jardinero_lineal", "at": [26, 22], "actor": "abuelo", "facing": "up", "name": "jardinero", "says": "jardinero_lineal"},
			{"id": "guardia_mirador", "at": [31, 26], "actor": "guardia", "facing": "left", "name": "guardia", "says": "guardia_mirador"},
			{"id": "chatarrero_covibar", "at": [24, 8], "actor": "chatarrero", "facing": "left", "team": [["alpargaton", 35], ["raposal", 35], ["vencejet", 36]], "pays": 0.1, "gives": "tortilla"},
			{"id": "aprendiz_covibar", "at": [13, 16], "actor": "aprendiz", "facing": "right", "team": [["abejarrayo", 36], ["libelin", 35]], "pays": 0.1, "gives": "pipas"},
			{"id": "pajarera_lineal", "at": [29, 23], "actor": "exploradora", "facing": "left", "team": [["vencejet", 36], ["anadon", 35], ["juncalin", 35]], "pays": 0.1, "gives": "cantimplora"},
			{"id": "eustaquio", "at": [22, 22], "actor": "corredor", "facing": "up", "team": [["abejarrayo", 35, ["buche", "calambre", "lodazo"]], ["tejagato", 35, ["pelusilla", "acecho", "amago"]], ["vencejet", 36, ["sombrajo", "rafaga", "calambre"]]], "pays": 0.1, "dojo": "respirar", "needs": ["reme"]},
		],
		"finds": [{"id": "find_covibar", "at": [2, 26], "item": "tortilla"}, {"id": "find_lineal", "at": [29, 25], "item": "pipas"}],
		"signs": [{"at": [19, 7], "text": "sign_covibar"}, {"at": [9, 7], "text": "sign_piscinas_covibar"}, {"at": [16, 7], "text": "sign_sala_covibar"}, {"at": [16, 12], "text": "sign_plazas_covibar"}, {"at": [26, 16], "text": "sign_santa_monica"}, {"at": [10, 26], "text": "sign_parque_asturias"}, {"at": [19, 22], "text": "sign_parque_lineal"}, {"at": [33, 27], "text": "sign_mirador_acero"}, {"at": [19, 26], "text": "sign_rivas_centro_camino"}],
		"pictures": {"10,3": "casa_cultura_6", "20,2": "bloque_puerto_6", "27,2": "bloque_puerto3_6", "2,11": "bloque_puerto2_6", "9,11": "quiosco_4", "20,11": "bloque_puerto_6", "27,11": "santa_monica_8", "11,20": "bloque_puerto3_6", "32,25": "mirador_acero_3"},
		"looks": {"A": "platano", "C": "cedro", "H": "coche_rojo", "E": "coche_blanco", "G": "coche_azul", "M": "parada_bus", "F": "chorro"},
		"over": [{"floor": [2, 3], "picture": "piscina"}],
		"wild": ["vencejet", "abejarrayo", "raposal"], "night": ["trasnochon", "mapachorro"], "rare": "", "levels": [32, 35],
	},
	"observatorio": {
		"tune": "barrio", "scene": "mirador",
		"rows": [
			"NNNNNNNNNNN",
			"NY4Y5Y5Y4YN",
			"NnnnnnnnnnN",
			"N6nnnnnnn2N",
			"NnnnnnnnnnN",
			"NnnnnnnnnnN",
			"N1nnnnnnn3N",
			"NnnnnnnnnnN",
			"NNNNNnNNNNN",
		],
		"exits": [{"at": [5, 8], "to": "rivas", "land": [24, 17]}],
		"npcs": [
			{"id": "reme", "at": [5, 2], "actor": "reme", "facing": "down", "team": [["anadon", 33], ["juncalin", 33], ["barbazo", 34], ["graveron", 35], ["espadanon", 39]], "harder": {"normal": {"levels": 1}, "hard": {"levels": 1}}, "stamp": "carrizo", "key": "tijeras", "scene": "mirador", "needs": ["anillador", "censista"]},
			{"id": "anillador", "at": [3, 4], "actor": "aprendiz", "facing": "down", "team": [["libelin", 35], ["anadon", 36]]},
			{"id": "censista", "at": [7, 4], "actor": "aprendiza", "facing": "down", "team": [["juncalin", 35], ["graveron", 37]]},
		],
		"signs": [{"at": [9, 6], "text": "sign_cuaderno"}, {"at": [4, 1], "text": "sign_ventanuco"}], "pictures": {},
		"looks": {"5": "ventanuco", "4": "lamina_aves", "6": "telescopio", "2": "botas_agua", "1": "tijeras_podar", "3": "cuaderno_campo"},
		"wild": [], "night": [], "rare": "", "levels": [0, 0],
	},
	"cantiles": {
		"tune": "campo", "scene": "carcavas", "town": "Rivas-Vaciamadrid",
		"rows": [
			"TTTTTTTTTTTTTTTTTTTTTTTTTTTT",
			"TiiimiiiiOiimiiimiSiimiiimiT",
			"TiiiiiMiiOii::::::::::::::iT",
			"Tiiiiiiiiiii::::::::::::::iT",
			"TiiiOiiiiOiiiiiiiiii::iiiiiT",
			"T^^^^^^^^^^^^^^^^^^^Q^^^^^^T",
			"T^^^^^^^^^^^^^^^^^^^Q^^^^^^T",
			"T^^^^^^^^^^^^^^^^^^^Q^^^^^^T",
			"T...s.o.OO.......C...so..O.T",
			"aaaaaaaaaaaaaaaaaaaaaaaaaaaa",
			"aaaaaaaaaaaaaaaaaaaaaaaaaaaa",
			"T......M......s............T",
			"T.,,,,,,,,......,,,,,,,,.b.T",
			"T.,,,,,,,,......,,,,,,,,...T",
			"TjjjjjjjjjjjkkjjjjjjjjjjjjjT",
			"wwwwwwwwwwwwwwwwwwwwwwwwwwww",
			"wwwwwwwwwwwwwwwwwwwwwwwwwwww",
			"TjjjAjjjjjjjAjjjjjAjjjjjAjjT",
			"T..v....,,,......v....,,...T",
			"TTTTTTTTTTTTTTTTTTTTTTTTTTTT",
		],
		"exits": [{"at": [27, 9], "to": "rivas", "land": [1, 6]}, {"at": [27, 10], "to": "rivas", "land": [1, 7]},
			{"at": [0, 9], "to": "valdecarros", "land": [30, 8], "stamp": "carrizo", "notice": "road_needs_carrizo"}, {"at": [0, 10], "to": "valdecarros", "land": [30, 9], "stamp": "carrizo", "notice": "road_needs_carrizo"}],
		"npcs": [
			{"id": "escaladora", "at": [22, 3], "actor": "corredor", "facing": "left", "team": [["raposal", 35], ["gravilla", 36]], "gives": "cantimplora"},
			{"id": "geologa_cantiles", "at": [12, 8], "actor": "exploradora", "facing": "down", "team": [["lagarrisco", 35], ["cristalejo", 36]], "gives": "bocata"},
			{"id": "pastor_cantiles", "at": [5, 11], "actor": "viajero", "facing": "up", "team": [["raposal", 34], ["alpargaton", 35]], "gives": "tortilla"},
			{"id": "ciclista_cantiles", "at": [14, 3], "actor": "ciclista", "facing": "right", "team": [["vencejet", 35], ["miliarin", 36]], "pays": 0.1, "gives": "pipas"},
			{"id": "pajarera_cantiles", "at": [22, 11], "actor": "exploradora", "facing": "up", "team": [["urracero", 35], ["trasnochon", 36]], "pays": 0.1, "gives": "palomitas"},
		],
		"finds": [{"id": "find_cortado", "at": [2, 2], "item": "tortilla", "gives": {"tortilla": 3, "bocata": 3}, "text": "found_cortado"}, {"id": "find_cantiles", "at": [25, 4], "item": "palomitas"}],
		"obstacles": [{"id": "cortado_cantiles", "at": [9, 3], "kind": "cortado", "elements": ["planta"], "rank": 1, "techniques": ["urdimbre"]}],
		"signs": [{"at": [21, 8], "text": "sign_cantiles"}, {"at": [4, 8], "text": "sign_valdecarros"}, {"at": [14, 11], "text": "sign_obras"}], "pictures": {},
		"looks": {"^": "cortado_yeso", "T": "retama", "S": "vertice", "m": "esparto", "M": "cabras", "C": "aguja_yeso"}, "dry": true, "around": "scrub",
		"over": [{"at": [12, 4], "picture": "baranda_troncos", "tiles": [7, 1]}],
		"fish": {"wild": ["barbazo", "gravilla"], "rare": "alcionin", "levels": [33, 35]},
		"wild": ["gravilla", "vencejet", "raposal", "alpargaton"], "night": ["trasnochon", "granducon"], "rare": "miliarin", "levels": [32, 35],
	},
	"ambroz": {
		"tune": "campo", "scene": "carcavas", "town": "Madrid",
		"rows": [
			"TTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTT",
			"TiiiiOiiiiiOiiiiimiiiiOiiiiiiiiiiT",
			"Tii::::::::::::::::::::::::::::iiT",
			"Ti@@iiiimiiiii@@iiiOiiiimi@@iiiOiT",
			"T^^^^^Q^^^^^^iiiiiiiiii^^^^^^^^^^T",
			"T^^^^^Q^^^^^^^^^^^^^^^^^^^^^^^^^^T",
			"Tiiiiiiiiiiim^^^^^^^^^^iiiiiiiimiT",
			"TiOOi:::::y::::::::::::::::::iiOiT",
			"T^^^^^^^^OiiiiiimiiiisiimiiiiiiiiT",
			"T^^^^^^^^^^^^^^^^^^^^^^^^^^^Q^^^^T",
			"T...m....^^^^^^^^^^^^^^^^^^^Q^^^^T",
			"T......H..jwwwwwwwwwwwwwwj..aa...T",
			"T.H......jwwwwwwwwwwwwMwwwj.aa.v.T",
			"T....H...jwwwMwwwwwwwwwwwwj.aa...T",
			"T,,,,,,,...jwwwwwwkkwwwwwwwjaa.,,T",
			"T,.........jwwMwwwkkwwwMwwwjaa.,,T",
			"T,.......s...jwwwwkkwwwwwj..aa.,,T",
			"T.@@@@@@@....jjjjjkkjjjjjjj.aa...T",
			"T....,,,,,,,,,.b..aa.s..,,,.aas..T",
			"T.................aa........aa...T",
			"----------------------------------",
			"----------------------------------",
			"T.v..,,,,,,,,...v...,,,,,,,,...v.T",
			"TTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTT",
		],
		"exits": [{"at": [33, 20], "to": "humedal", "land": [1, 14], "stamp": "barrio", "notice": "road_needs_ring", "late": true}, {"at": [33, 21], "to": "humedal", "land": [1, 15], "stamp": "barrio", "notice": "road_needs_ring", "late": true}, {"at": [0, 20], "to": "vicalvaro", "land": [36, 17]}, {"at": [0, 21], "to": "vicalvaro", "land": [36, 18]}],
		"npcs": [
			{"id": "pescador_ambroz", "at": [18, 15], "actor": "pescador", "facing": "left", "team": [["barbazo", 38], ["graveron", 39]], "pays": 0.1, "gives": "bocata"},
			{"id": "pajarera_ambroz", "at": [30, 15], "actor": "exploradora", "facing": "left", "team": [["anadon", 38], ["vencejet", 39]], "pays": 0.1, "gives": "chupete"},
			{"id": "maquinista_ambroz", "at": [13, 7], "actor": "soldadora", "facing": "right", "team": [["somierana", 38], ["cristalejo", 39]], "pays": 0.1, "gives": "cantimplora"},
			{"id": "vigilante_ambroz", "at": [10, 18], "actor": "jubilado", "facing": "right", "name": "vigilante_ambroz", "says": "vigilante_ambroz"},
		],
		"finds": [{"id": "find_ambroz", "at": [31, 1], "item": "tortilla", "gives": {"tortilla": 3, "cantimplora": 2}, "text": "found_ambroz"}, {"id": "find_tolva", "at": [1, 17], "item": "palomitas"}],
		"signs": [{"at": [30, 18], "text": "sign_ambroz"}, {"at": [9, 16], "text": "sign_tolva"}, {"at": [21, 18], "text": "sign_ambroz_bano"}, {"at": [21, 8], "text": "sign_ambroz_cantera"}], "pictures": {},
		"looks": {"^": "cantera", "T": "retama", "M": "patos_laguna", "H": "monton_blanco", "m": "esparto", "y": "excavadora"}, "dry": true, "around": "scrub",
		"over": [{"at": [-3, -1.5], "picture": "tendido"}, {"at": [9, -1.5], "picture": "tendido"}, {"at": [21, -1.5], "picture": "tendido"}, {"at": [33, -1.5], "picture": "tendido"}, {"foot": [2, 17], "picture": "tolva"}],
		"fish": {"wild": ["barbazo", "graveron", "anadon"], "rare": "alcionin", "levels": [37, 39]},
		"wild": ["anadon", "cristalejo", "libelin", "raposal"], "night": ["trasnochon"], "rare": "alcionin", "levels": [36, 39],
	},
	"vicalvaro": {
		"tune": "barrio", "scene": "barrio", "town": "Madrid",
		"rows": [
			"UUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUU",
			"UUUUUUUUUUUU=UUUURRRRU==RRRRR=RRRRRRUU",
			"UUUUUUUUUUUU=UUUURRRRU==RRRRR=RRRRRRUU",
			"URRRRRRRRRRR=UUUUBWWBU==BWDWB=BWDWWBUU",
			"URRRRRRRRRRR=UUUUUUUUU=l============UU",
			"URRRRRRRRRRR=UUUUUUUUU===A===A===A==UU",
			"UBWWWWDWWWWB=UUUUUUUUU=====b===b====UU",
			"U=======s====UUUUUUUUU=====U====U====U",
			"Uaaaaaaaaaa==RRRRRRRRU=RRRRURRRRURRRRU",
			"UaaMaaaaaMa==RRRRRRRRU=RRRRURRRRURRRRU",
			"Uaaaaaaaaaa==RRRRRRRRU=BWDBUBWDBUBWDBU",
			"Uaaaaaaaaaa==BWWWWDWBU===============U",
			"Uaaaaaaaaaa=lxxsxxxxxxl==============U",
			"Uaaaaaaaaaa=xAxxxxxxxAx=X============U",
			"Uaaaaaaaaaa=xxxxxFxxxxx===A==b==A==l=U",
			"U===========xxbxxxxxbxx==============U",
			"======================================",
			"---------------------------H----------",
			"--------y-----------------------------",
			"======================================",
			"U================l==s================U",
			"URRRRRRURRRRURRRR=====RRRRRUUURRRRRUUU",
			"URRRRRRURRRRURRRR=====RRRRRUUURRRRRUUU",
			"UBWWDWBUBWDBUBWDB=====BWDWBUUUBWDWBUUU",
			"U================s====s===========l==U",
			"ppppppppppppppppppkkppppppppppbppppppp",
			"ttttttttttttttttttkktttttttttttttttttt",
			"ttttttttttttttttttkktttttttttttttttttt",
			"T....o......o.....aa.............o...T",
			"T...O....v........aa..........O......T",
			"TTTTTTTTTTTTTTTTTTaaTTTTTTTTTTTTTTTTTT",
		],
		"exits": [{"at": [37, 16], "to": "ambroz", "land": [1, 20]}, {"at": [37, 17], "to": "ambroz", "land": [1, 20]}, {"at": [37, 18], "to": "ambroz", "land": [1, 21]}, {"at": [37, 19], "to": "ambroz", "land": [1, 21]}, {"at": [18, 30], "to": "almodovar", "land": [28, 1]}, {"at": [19, 30], "to": "almodovar", "land": [29, 1]}],
		"npcs": [
			{"id": "tendera_vicalvaro", "at": [25, 11], "actor": "tendera", "facing": "down", "name": "tendera", "shop": ["pipas", "palomitas", "chupete", "bocata", "tortilla", "cantimplora"]},
			{"id": "vet_vicalvaro", "at": [30, 11], "actor": "veterinaria", "facing": "down", "name": "vet", "vet": true},
			{"id": "opositor_vicalvaro", "at": [5, 7], "actor": "aprendiz", "facing": "down", "team": [["incunablo", 39], ["farolera", 39]], "pays": 0.1, "gives": "chupete"},
			{"id": "portera_vicalvaro", "at": [9, 11], "actor": "corredor", "facing": "left", "team": [["torreon", 39], ["raposal", 39]], "pays": 0.1, "gives": "cantimplora"},
			{"id": "panadera_vicalvaro", "at": [33, 15], "actor": "hortelana", "facing": "left", "team": [["castanazo", 39], ["olivarro", 40]], "pays": 0.1, "gives": "bocata"},
			{"id": "campanero_vicalvaro", "at": [19, 12], "actor": "abuelo", "facing": "down", "name": "campanero_vicalvaro", "says": "campanero_vicalvaro"},
			{"id": "vecina_vicalvaro", "at": [15, 15], "actor": "vecina", "facing": "right", "name": "vecina", "says": "vecina_vicalvaro"},
			{"id": "nino_vicalvaro", "at": [4, 12], "actor": "nino", "facing": "up", "name": "nino", "says": "nino_vicalvaro"},
			{"id": "viajera_vicalvaro", "at": [26, 25], "actor": "senora", "facing": "down", "name": "viajera_vicalvaro", "says": "viajera_vicalvaro"},
		],
		"finds": [{"id": "find_vicalvaro", "at": [1, 14], "item": "tortilla"}],
		"signs": [{"at": [22, 24], "text": "sign_estacion_vicalvaro"}, {"at": [20, 20], "text": "sign_vicalvaro"}, {"at": [15, 12], "text": "sign_vicalvaro_1854"}, {"at": [8, 7], "text": "sign_cuartel"}, {"at": [17, 24], "text": "sign_vicalvaro_sur"}],
		"pictures": {"1,3": "cuartel_11", "13,8": "iglesia_vicalvaro_8", "17,1": "brick_4", "24,1": "casa_ocre_5", "30,1": "casa_6", "23,8": "shop_4", "28,8": "vet_4", "33,8": "casa_4", "1,21": "adosados_b_6", "8,21": "casa_4", "13,21": "brick_4", "22,21": "casa_5", "30,21": "bloque_5"},
		"looks": {"T": "retama", "M": "porteria_vieja", "A": "olive", "F": "macetero_cubo", "H": "coche_blanco", "y": "coche_azul"},
		"over": [{"at": [25, 22.75], "picture": "marquesina_4"}],
		"dry": true, "around": "scrub",
		"wild": [], "night": [], "rare": "", "levels": [0, 0],
	},
	"almodovar": {
		"tune": "campo", "scene": "carcavas", "town": "Vicálvaro, Madrid",
		"rows": [
			"T@@@@@@@@@@@@@@@@@@@@@@@@@@@aarT",
			"T@@....O...,,,...........@@.aa.T",
			"T@@........,,,......O....@@.aa.T",
			"T@@.@.,,,.....S.s........@@raa.T",
			"T@@...,,,........,,,,....@@.aa.T",
			"T@@...,,,a.......,,,,....@@.aa.T",
			"T@@......a..b....,,,,....@@.aa.T",
			"T@@.....aa...............@@.aa.T",
			"T@@@@@@@aa@@@@@@@@@@@@@@@@@.aarT",
			"T@@@@@@@..@@@@@@@@@@@@@@@@@.aa.T",
			"T@@......................@@.aa.T",
			"T@@......................@@.aa.T",
			"T@@@@@@@@@@@@@@@@@@@..@@@@@.aa.T",
			"T@@@@@@@@@@@@@@@@@@@..@@@@@.aa.T",
			"T@.......................@@.aarT",
			"T@.......................@@.aa.T",
			"T@@@@@..@@@@@@@@@@@@@@@@@@@.aa.T",
			"T@@@@@..@@@@@@@@@@@@@@@@@@@.aa.T",
			"T@......................r@..aa.T",
			"T@......................r@..aa.T",
			"T@@@@@@@@@@@@@@@@@@@@@..r@.saa.T",
			"T.....................aa....aa.T",
			"T.,,,,,,.@@s......O.s.aaaaaaaa.T",
			"T.,,,,,,..............aaaaaaaa.T",
			"T.,,,,,,..v..,,,,,,...aa...H.H.T",
			"T.,,,,,,.....,,,,,,...aa.,,,,,.T",
			"T..v........O,,,,,,...aa.,,,,,.T",
			"T.....................aa.,,,,,.T",
			"TTTTTTTTTTTTTTTTTTTTTTaaTTTTTTTT",
		],
		"exits": [{"at": [28, 0], "to": "vicalvaro", "land": [18, 29]}, {"at": [29, 0], "to": "vicalvaro", "land": [19, 29]}, {"at": [22, 28], "to": "valdecarros", "land": [22, 1], "stamp": "barrio", "notice": "road_needs_ring", "late": true}, {"at": [23, 28], "to": "valdecarros", "land": [23, 1], "stamp": "barrio", "notice": "road_needs_ring", "late": true}],
		"npcs": [
			{"id": "aeromodelista", "at": [18, 3], "actor": "viajero", "facing": "left", "team": [["mangaviento", 40], ["campanaria", 40]], "pays": 0.1, "gives": "palomitas"},
			{"id": "geologa_almodovar", "at": [12, 23], "actor": "exploradora", "facing": "up", "team": [["murallon", 39], ["cristalejo", 40]], "pays": 0.1, "gives": "tortilla"},
			{"id": "ciclista_almodovar", "at": [13, 15], "actor": "ciclista", "facing": "right", "team": [["caniculon", 40], ["raposal", 39]], "pays": 0.1, "gives": "cantimplora"},
			{"id": "merendera_almodovar", "at": [13, 6], "actor": "jubilada", "facing": "up", "name": "jubilada", "says": "merendera_almodovar"},
		],
		"finds": [{"id": "find_almodovar", "at": [21, 1], "item": "tortilla", "gives": {"tortilla": 3, "bocata": 2}, "text": "found_almodovar"}, {"id": "find_silex", "at": [28, 24], "item": "pipas", "gives": {"pipas": 5}, "text": "found_silex"}],
		"signs": [{"at": [16, 3], "text": "sign_almodovar"}, {"at": [20, 22], "text": "sign_almodovar_subida"}, {"at": [11, 22], "text": "sign_tortuga"}, {"at": [27, 20], "text": "sign_canaveral"}], "pictures": {},
		"looks": {"T": "retama", "r": "retama_seca", "S": "vertice", "v": "encina", "H": "silex"}, "dry": true, "around": "scrub",
		"over": [{"floor": [1, 0], "picture": "cerro_almodovar"}, {"foot": [15, 0], "picture": "vista_vicalvaro", "centred": true}, {"foot": [9, 22], "picture": "tortuga_piedra"}, {"foot": [4, 3], "picture": "antena_almodovar", "centred": true}, {"at": [16.8, 2], "picture": "planeador"}], "lookout": 5,
		"wild": ["planeon", "barrizal", "raposal", "achicharron"], "night": ["trasnochon"], "rare": "atardecin", "levels": [37, 40],
	},
	"valdecarros": {
		"tune": "campo", "scene": "campo", "town": "Madrid",
		"rows": [
			"ffffffffffffffffffffff--ffffffff",
			"fRRRHf=--=...........=--=...H..f",
			"fBDB.f=--=RRRRRRH....=--=.,,,,,f",
			"f..u.f=--lRRRRRR.,,,,l--=.,,,,,f",
			"f.....=--=RRRRRR.,,,,=--=.,,,,,f",
			"f....f=--=BWWWWB.,,,,=--=.,,,,,f",
			"ffffff=--=..y....@...=--=.s....f",
			"=====f=--=============--======lf",
			"-----f--------------------------",
			"--------------------------------",
			"=.S..fs--=============--========",
			"f,,,,f=--=s..........=--=.....of",
			"f,,,,f=--=..,,,,,,M,.=--=,,,,,.f",
			"f,,,,f=--l..,,,,,,,,.=--l,,,,,.f",
			"f,,,,f=--=..,,,,,,,,.=--=,,,,,.f",
			"f,,,,f=--=..,,,,,,,,.=--=,,,,,.f",
			"f.m.of=--=.m..b...H..=--=u.H.o.f",
			"ffffffffffffffffffffffffffffffff",
		],
		"exits": [{"at": [31, 8], "to": "cantiles", "land": [1, 9]}, {"at": [31, 9], "to": "cantiles", "land": [1, 10]}, {"at": [31, 10], "to": "cantiles", "land": [1, 10]}, {"at": [0, 7], "to": "villa", "land": [34, 9]}, {"at": [0, 8], "to": "villa", "land": [34, 10]}, {"at": [0, 9], "to": "villa", "land": [34, 11]}, {"at": [0, 10], "to": "villa", "land": [34, 12]},
			{"at": [22, 0], "to": "almodovar", "land": [22, 27], "stamp": "barrio", "notice": "road_needs_ring", "late": true}, {"at": [23, 0], "to": "almodovar", "land": [23, 27], "stamp": "barrio", "notice": "road_needs_ring", "late": true}],
		"npcs": [
			{"id": "aparejador", "at": [20, 7], "actor": "revisor", "facing": "down", "team": [["somierana", 37], ["torreon", 37]], "gives": "bocata"},
			{"id": "grafitera", "at": [12, 10], "actor": "aprendiza", "facing": "up", "team": [["garabato", 37], ["tejagato", 37]], "gives": "palomitas"},
			{"id": "chatarrero_valdecarros", "at": [24, 15], "actor": "chatarrero", "facing": "left", "team": [["urracero", 37], ["bidoncol", 38]], "gives": "tortilla"},
			{"id": "gruista_valdecarros", "at": [14, 6], "actor": "soldadora", "facing": "up", "team": [["torreon", 36], ["bidoncol", 36]], "pays": 0.1, "gives": "cantimplora"},
			{"id": "visitante_valdecarros", "at": [28, 7], "actor": "viajero", "facing": "up", "team": [["urracero", 36], ["farolera", 37]], "pays": 0.1, "gives": "pipas"},
		],
		"finds": [{"id": "find_caseta_obra", "at": [2, 4], "item": "tortilla", "gives": {"tortilla": 3, "cantimplora": 3}, "text": "found_caseta_obra"}, {"id": "find_valdecarros", "at": [24, 6], "item": "palomitas"}],
		"obstacles": [{"id": "maleza_valdecarros", "at": [5, 9], "kind": "maleza", "item": "tijeras"}, {"id": "cierre_valdecarros", "at": [5, 4], "kind": "cierre", "elements": ["rayo", "metal"], "rank": 2}],
		"signs": [{"at": [26, 6], "text": "sign_valdecarros_1"}, {"at": [10, 11], "text": "sign_valdecarros_2"}, {"at": [6, 10], "text": "sign_maleza"}, {"at": [2, 10], "text": "sign_charca"}, {"at": [18, 12], "text": "sign_pisos"}], "pictures": {"1,1": "caseta_obra_3", "10,2": "esqueleto_6"},
		"legends": [{"species": "cantanoche", "sign": "sign_charca", "rite": "charca", "night": true, "elements": ["oscuridad"], "rank": 2, "starry": true, "shown": [3, 12], "grown": 1}],
		"looks": {"S": "charca", "y": "excavadora", "M": "cartel_pisos", "H": "monton_tierra"},
		"over": [{"foot": [17, 6], "picture": "grua", "centred": true}], "dry": true, "around": "scrub",
		"wild": ["garabato", "achicharron", "raposal", "radiogrillo"], "night": ["trasnochon"], "rare": "atardecin", "levels": [35, 38],
	},
	"villa": {
		"tune": "barrio", "scene": "barrio", "town": "Madrid",
		"rows": [
			"TTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTT",
			"tttttttttttttttttttttttttttttttttttt",
			"tttttttttttttttttttttttttttttttttttt",
			"UppppppppppRRRRRRRUUUUUUUUUUUUUUUUUU",
			"U==RRRR====RRRRRRRUUUUUUUUUUUUUUUUUU",
			"U==RRRR====RRRRRRRUURRRRR=UUUUUUUUUU",
			"U==BWDB====RRRRRRRUURRRRR=RRRR=RRRRU",
			"U=======s==RRRRRRRUURRRRR=RRRR=RRRRU",
			"U=l=======CRRRRRRRCUBWDWB=BWDB=BWDBU",
			"=========l=BWWDWWB=s================",
			"---------------H--------------------",
			"--------------------y-----H---------",
			"====================================",
			"U===========xxlxxxxxlxx============U",
			"U=RRRR==RRR=xxxxxxxxxxx=l=====b====U",
			"U=RRRR==RRR=xAxxxxxxxAx==RRRRR=RRRRU",
			"U=RRRR==RRR=xxxxxFxxxxx==RRRRR=RRRRU",
			"U=BWDB==BWB=xxxbxxxbxxx==BWDWB=BWDBU",
			"U===========xxxxxxxxxxx============U",
			"U======b====xAxxxxxxxAx===========.U",
			"U===========xxxxxxxxxxx========....U",
			"U=qqqqqq====xxxxxxxxxxx==RRRRRR=...U",
			"U=qqqqqq=b==xxxxxFxsxxx==RRRRRR.P..U",
			"U=q@qq@q====xAxbxxxbxAx==RRRRRR....U",
			"U=qqqqqq====xxxxxxxxxxx==BWWDWB.bo.U",
			"U=q@qq@q====xxxxxxxxxxx=======X====U",
			"U=======s==lxxxxxxxxxxxl===========U",
			"UUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUU",
		],
		"exits": [{"at": [35, 9], "to": "valdecarros", "land": [1, 7]}, {"at": [35, 10], "to": "valdecarros", "land": [1, 8]}, {"at": [35, 11], "to": "valdecarros", "land": [1, 9]}, {"at": [35, 12], "to": "valdecarros", "land": [1, 10]}, {"at": [0, 9], "to": "albufera", "land": [28, 6]}, {"at": [0, 10], "to": "albufera", "land": [28, 7]}, {"at": [0, 11], "to": "albufera", "land": [28, 8]}, {"at": [0, 12], "to": "albufera", "land": [28, 9]}],
		"npcs": [
			{"id": "taquillero_villa", "at": [5, 7], "actor": "revisor", "facing": "down", "name": "revisor_villa", "says": "taquillero_villa"},
			{"id": "izan_villa", "at": [8, 4], "actor": "rival", "facing": "down", "name": "rival", "team": [["trasnochon", 34], ["vencejet", 35], ["incunablo", 35]], "rival": 36},
			{"id": "tendero_villa", "at": [28, 9], "actor": "tendero2", "facing": "down", "name": "tendero", "shop": ["pipas", "palomitas", "chupete", "bocata", "tortilla", "cantimplora"]},
			{"id": "vet_villa", "at": [33, 9], "actor": "veterinaria", "facing": "down", "name": "vet", "vet": true},
			{"id": "repartidor_villa", "at": [24, 12], "actor": "ciclista", "facing": "down", "team": [["barrenon", 37], ["garabato", 38]], "gives": "cantimplora"},
			{"id": "abuelo_villa", "at": [24, 18], "actor": "abuelo", "facing": "left", "name": "abuelo", "says": "abuelo_villa"},
			{"id": "vecina_villa", "at": [18, 20], "actor": "vecina", "facing": "up", "name": "vecina", "says": "vecina_villa"},
			{"id": "nino_villa", "at": [15, 14], "actor": "nino", "facing": "right", "name": "nino", "says": "nino_villa"},
			{"id": "frutera_villa", "at": [29, 18], "actor": "hortelana", "facing": "down", "team": [["castanazo", 37], ["olivarro", 37]], "pays": 0.1, "gives": "bocata"},
			{"id": "muralista_villa", "at": [9, 18], "actor": "aprendiza", "facing": "up", "team": [["garabato", 37], ["grafiton", 37]], "pays": 0.1, "gives": "palomitas"},
			{"id": "botanica_villa", "at": [8, 23], "actor": "exploradora", "facing": "left", "team": [["vencejet", 37], ["olivarro", 37]], "pays": 0.1, "gives": "cantimplora"},
			{"id": "jubilado_villa", "at": [15, 25], "actor": "jubilado", "facing": "up", "name": "jubilado", "says": "jubilado_villa"},
		],
		"finds": [{"id": "find_villa", "at": [33, 20], "item": "tortilla"}],
		"signs": [{"at": [8, 7], "text": "sign_estacion_villa"}, {"at": [19, 9], "text": "sign_villa"}, {"at": [19, 22], "text": "sign_plaza_villa"}, {"at": [8, 26], "text": "sign_arbol_aire"}], "pictures": {"3,4": "apeadero_4", "11,3": "iglesia_villa_7", "20,5": "casa_ocre_5", "26,6": "shop_4", "31,6": "vet_4", "8,14": "medianera_mural_3", "25,15": "mercado_5", "31,15": "brick_4", "2,14": "piso_ropa_4", "25,21": "bloque_ropa_6"},
		"looks": {"A": "platano", "H": "coche_rojo", "y": "coche_azul", "F": "fuente_gemela"},
		"over": [{"foot": [2, 25], "picture": "arbol_aire"}],
		"wild": [], "night": [], "rare": "", "levels": [0, 0],
	},
	"albufera": {
		"tune": "barrio", "scene": "barrio", "town": "Puente de Vallecas, Madrid",
		"rows": [
			"UUUUUUUUUUUUUU--UUUUUUUUUUUUUU",
			"=@RRRRR=UUUUU=--RRRRRUUUUUUUUU",
			"=@RRRRR==RRRRR--RRRRRUUUUUUU.U",
			"=@RRRRR==RRRRR--RRRRRURRRRRR=U",
			"=@RRRRR==RRRRR--RRRRRURRRRRR=U",
			"=@BWWWB==BWDWB--BWWWBUBBBBBB=U",
			"=@sQM===l====s--s===El========",
			"------------------------H-----",
			"-----------y------------------",
			"=@s=====b==--====l=b==========",
			"=@=========--================U",
			"=@=RRRR====--===RRRRRR=RRRRRRU",
			"=@=RRRR====--===RRRRRR=RRRRRRU",
			"=@=RRRR====--===RRRRRR=RRRRRRU",
			"=@=BWDB==A=--=A=BWWDWB=BWDWWBU",
			"=@======b==--s===============U",
			"=@==o=Xl===--===l===b====o==bU",
			"UUUUUUUUUUU--UUUUUUUUUUUUUUUUU",
		],
		"exits": [{"at": [29, 6], "to": "villa", "land": [1, 9]}, {"at": [29, 7], "to": "villa", "land": [1, 10]}, {"at": [29, 8], "to": "villa", "land": [1, 11]}, {"at": [29, 9], "to": "villa", "land": [1, 12]}, {"at": [14, 0], "to": "tiopio", "land": [14, 25]}, {"at": [15, 0], "to": "tiopio", "land": [15, 25]}, {"at": [11, 17], "to": "palomeras", "land": [12, 1]}, {"at": [12, 17], "to": "palomeras", "land": [13, 1]}, {"at": [11, 5], "to": "bar", "land": [6, 7]}, {"at": [3, 6], "to": "lago", "land": [7, 19], "stamp": "barrio", "notice": "road_needs_metro"}],
		"npcs": [
			{"id": "patinadora_albufera", "at": [8, 8], "actor": "patinadora", "facing": "right", "team": [["altavocin", 37], ["tejagato", 38]], "gives": "palomitas"},
			{"id": "senora_carro", "at": [21, 9], "actor": "hortelana", "facing": "up", "team": [["incunablo", 38], ["castanazo", 38], ["olivarro", 38]], "gives": "tortilla"},
			{"id": "jubilado_albufera", "at": [9, 6], "actor": "jubilado", "facing": "down", "name": "jubilado", "says": "jubilado_albufera"},
			{"id": "madre_albufera", "at": [22, 6], "actor": "madre", "facing": "down", "name": "madre", "says": "madre_albufera"},
			{"id": "guardia_metro", "at": [5, 6], "actor": "guardia", "facing": "down", "name": "guardia", "says": "guardia_metro", "with": {"stamp": "barrio", "says": "guardia_metro_pulsera"}},
			{"id": "mensajero_albufera", "at": [26, 9], "actor": "ciclista", "facing": "up", "team": [["vencejet", 37], ["relampardal", 37]], "pays": 0.1, "gives": "cantimplora"},
			{"id": "quiosquero_albufera", "at": [19, 6], "actor": "viajero", "facing": "down", "team": [["incunablo", 37], ["garabato", 37]], "pays": 0.1, "gives": "pipas"},
		],
		"signs": [{"at": [13, 6], "text": "sign_bar"}, {"at": [2, 6], "text": "sign_metro"}, {"at": [13, 15], "text": "sign_palomeras_abajo"}, {"at": [16, 6], "text": "sign_cerro_arriba"}, {"at": [2, 9], "text": "sign_viaducto"}], "pictures": {"2,1": "bloque_ropa_5", "9,2": "bar_5", "16,1": "bloque_5", "22,3": "grada_estadio_6", "3,11": "piso_ropa_4", "16,11": "bloque_ropa_6", "23,11": "block_6"},
		"looks": {"M": "boca_metro", "A": "platano", "H": "coche_rojo", "y": "coche_azul", "E": "quiosco"},
		"over": [{"at": [-2, -14], "picture": "puente_r2", "tiles": [4.375, 44]}],
		"wild": [], "night": [], "rare": "", "levels": [0, 0],
	},
	"bar": {
		"tune": "barrio", "scene": "bar",
		"rows": [
			"NNNNNNNNNNNNN",
			"NY4Y5Y6Y7YYYN",
			"Nnnnnnnn2123N",
			"NnnnnnnnnnnnN",
			"NnGnnnnnnnnnN",
			"NnnnnnggnnnnN",
			"Nn9nnnggnnGnN",
			"NnnnnnnnnnnnN",
			"NNNNNNnNNNNNN",
		],
		"exits": [{"at": [6, 8], "to": "albufera", "land": [11, 6]}],
		"npcs": [
			{"id": "primo_ruben", "at": [1, 2], "actor": "primo_ruben", "facing": "right", "figure": "primos", "team": [["relampardal", 38], ["urracero", 39], ["bafleton", 43], ["cubitin", 33], ["galletin", 33]], "offers": ["cubitin", "galletin"], "turns": ["primo_ruben", "primo_fabio", "primo_ruben", "primo_fabio", "primo_ruben"], "harder": {"normal": {"levels": 1}, "hard": {"levels": 1}}, "stamp": "barrio", "key": "pulsera", "scene": "bar", "needs": ["apuntadora", "camarero_bar"], "instead": {"camarero_bar": ["won_darts", "cola_done"]}, "partner": "primo_fabio", "keepsake": "figura"},
			{"id": "primo_fabio", "at": [3, 2], "actor": "primo_fabio", "facing": "left", "sides_with": "primo_ruben"},
			{"id": "tabernero", "at": [7, 2], "actor": "tabernero", "facing": "down", "says": "tabernero"},
			{"id": "apuntadora", "at": [3, 5], "actor": "aprendiza", "facing": "up", "team": [["altavocin", 39], ["farolera", 40]]},
			{"id": "camarero_bar", "at": [9, 4], "actor": "aprendiz", "facing": "left", "team": [["chisparron", 39], ["radiogrillo", 40]]},
		],
		"finds": [],
		"signs": [{"at": [2, 1], "text": "darts_ask"}, {"at": [4, 1], "text": "sign_marcador"}, {"at": [6, 1], "text": "sign_figuras_bar"}, {"at": [9, 2], "text": "sign_tapas"}, {"at": [11, 2], "text": "sign_impresora"}, {"at": [2, 6], "text": "sign_vaso"}],
		"pictures": {},
		"looks": {"4": "diana", "5": "marcador_impreso", "6": "figuras_impresas", "7": "bufandas", "1": "barra_tapas", "2": "barra_zinc", "3": "impresora_3d", "G": "mesa_bar", "9": "vaso_cola"},
		"wild": [], "night": [], "rare": "", "levels": [0, 0],
	},
	"palomeras": {
		"tune": "barrio", "scene": "barrio", "town": "Puente de Vallecas, Madrid",
		"rows": [
			"UUUUUUUUUUUU--UUUUUUUUUUUU",
			"U=RRRRRR====--===RRRRRR==U",
			"U=RRRRRR==A=--=A=RRRRRR==U",
			"U=BWDWWB====--===BWDWWB=lU",
			"U===========--s==========U",
			"-M----------------------M-",
			"-H----------------------H-",
			"U================s=======U",
			"URRRRR=lxxxxxxxxxxl=RRRRRU",
			"URRRRR==xxxxxxxxxx==RRRRRU",
			"URRRRR==xxxxFxxxxx==RRRRRU",
			"URRRRR==xSxxxxxxxx==RRRRRU",
			"UBWDWB==xxSxxxxxxx==BWWWBU",
			"U======bxxxxxxxxxxb=fffffU",
			"U,,,,,=============.,,,,,U",
			"U,.,,,=======RRRR==f,,.,,U",
			"U,,,,,=======BWWBs=f,,,,,U",
			"U......A...........ffffffU",
			"UaaaaaaaaaaaaaaaaaaaaaaaaU",
			"U.jwwwwwwj..............lU",
			"Uowwwwwwwww.b..RRRRRR.P..U",
			"U.wwwwwwwwwj...RRRRRR....U",
			"U.jjwwwwwjj..A.BWWWWB..o.U",
			"UUUUUUUUUUUUUUUUUUUUUUUUUU",
		],
		"exits": [{"at": [12, 0], "to": "albufera", "land": [11, 16]}, {"at": [13, 0], "to": "albufera", "land": [12, 16]}],
		"npcs": [
			{"id": "vecina_muro", "at": [12, 14], "actor": "vecina", "facing": "right", "says": "vecina_muro"},
			{"id": "chaval_cubo", "at": [9, 9], "actor": "aprendiz", "facing": "right", "team": [["barrenon", 38], ["garabato", 38]], "gives": "cantimplora"},
			{"id": "chavala_manguera", "at": [16, 12], "actor": "patinadora", "facing": "left", "team": [["barrenon", 38], ["acequion", 39]], "gives": "cantimplora", "brings": "cubillo"},
			{"id": "vecino_balcon", "at": [13, 7], "actor": "pescador", "facing": "down", "team": [["barrenon", 39], ["graveron", 39]], "gives": "bocata"},
			{"id": "abuela_palomeras", "at": [6, 7], "actor": "abuela", "facing": "right", "name": "abuela", "says": "abuela_palomeras"},
			{"id": "nina_palomeras", "at": [11, 13], "actor": "nina", "facing": "up", "name": "nina", "says": "nina_palomeras"},
			{"id": "pescador_palomeras", "at": [11, 20], "actor": "pescador", "facing": "left", "team": [["anadon", 37], ["barbazo", 37]], "pays": 0.1, "gives": "bocata"},
			{"id": "remero_palomeras", "at": [22, 22], "actor": "remero", "facing": "up", "team": [["acequion", 37], ["somierana", 37]], "pays": 0.1, "gives": "chupete"},
		],
		"finds": [{"id": "find_gato", "at": [22, 15], "item": "tortilla", "gives": {"tortilla": 2, "palomitas": 3}, "text": "found_gato"}, {"id": "find_palomeras", "at": [2, 15], "item": "cantimplora"}],
		"obstacles": [{"id": "gato_palomeras", "at": [19, 14], "kind": "gato", "elements": ["oscuridad", "agua"], "rank": 2}],
		"signs": [{"at": [14, 4], "text": "sign_palomeras"}, {"at": [17, 7], "text": "sign_fuente_barrio"}, {"at": [17, 16], "text": "sign_muro"}], "pictures": {"2,1": "bloque_arcos_6", "17,1": "bloque_arcos_6", "1,8": "bloque_ropa_5", "20,8": "bloque_5", "13,15": "muro_4", "15,20": "padel_6"},
		"looks": {"A": "platano", "S": "cubo_agua", "M": "valla_obras", "H": "valla_obras"},
		"wild": ["barrenon", "altavocin", "tejagato", "garabato"], "night": ["trasnochon", "mapachorro"], "rare": "", "levels": [35, 38],
	},
	"tiopio": {
		"tune": "campo", "scene": "campo", "town": "Puente de Vallecas, Madrid",
		"rows": [
			"TffffffffffffffffffffffffffffT",
			"TiiiiijiiiiiiiiiiiiiRRRRiiiiiT",
			"TiiiiijiiOil::::::liRRRRiRRRRT",
			"TiiiiiiiiiiH::::::HsBDWBiRRRRT",
			"TiiiiijiiiiiiiiiiiiiiiiiiBWWBT",
			"TjjjjjjiiiiiiiiiiiiiiiiiiiiiiT",
			"TiiiiiiiiiiiiiiiiiiiiiiiiiiiiT",
			"TiiiiiiiiiiiiiiiiiiiiiiiiiiiiT",
			"TiiiiiiiiiiisiiiiiiiiiiiiiiiiT",
			"T^^^^^^^Q^^^^^^^^^^^^Q^^^^^^^T",
			"T.,,,....,,,........,,,...,,,T",
			"T.,,,....,,,........,,,...,,,T",
			"T............l....l....s.....T",
			"TaaaaaaaaaaaaaaaaaaaaaaaaaaaaT",
			"TaaaaaaaaaaaaaaaaaaaaaaaaaaaaT",
			"T.............aas............T",
			"T..v..b.......aa......b...v..T",
			"TRRRRRR.RRRRRRaa.RRRRRR.RRRRRT",
			"TRRRRRR.RRRRRRaa.RRRRRR.RRRRRT",
			"TBWWWWB.BWWWWBaa.BWWWWB.BWWWBT",
			"TaaaaaaaaaaaaaaaaaaaaaaaaaaaaT",
			"T..o..........aa......l.o....T",
			"TRRRRRR.RRRRRRaa.RRRRRR.v.P..T",
			"TRRRRRR.RRRRRRaa.RRRRRR......T",
			"TBWWWWB.BWWWWBaa.BWWWWB.b.,,.T",
			"T........o....aa.......,,,,,.T",
			"TTTTTTTTTTTTTTaaTTTTTTTTTTTTTT",
		],
		"exits": [{"at": [14, 26], "to": "albufera", "land": [14, 1]}, {"at": [15, 26], "to": "albufera", "land": [15, 1]}],
		"npcs": [
			{"id": "paqui", "at": [15, 3], "actor": "paqui", "facing": "down", "team": [["radiogrillo", 39], ["grafiton", 39], ["bafleton", 40]], "gives": "tortilla"},
			{"id": "montador", "at": [13, 5], "actor": "remero", "facing": "down", "team": [["bafleton", 38], ["bidoncol", 39]]},
			{"id": "tecnica_luces", "at": [17, 5], "actor": "soldadora", "facing": "down", "team": [["farolera", 38], ["relampardal", 39]]},
			{"id": "corredor_cerro", "at": [18, 13], "actor": "corredor", "facing": "down", "team": [["radiogrillo", 38], ["campanaria", 38]], "gives": "cantimplora"},
			{"id": "pareja_atardecer", "at": [22, 6], "actor": "exploradora", "facing": "left", "team": [["atardecin", 38], ["farolera", 38]], "gives": "palomitas"},
			{"id": "guitarrista", "at": [7, 12], "actor": "viajero", "facing": "down", "team": [["altavocin", 38], ["radiogrillo", 38]], "gives": "bocata"},
			{"id": "tendera_terraza", "at": [21, 4], "actor": "tendera", "facing": "down", "name": "tendera", "shop": ["pipas", "palomitas", "chupete", "bocata", "tortilla", "cantimplora"]},
			{"id": "padelista_tiopio", "at": [7, 24], "actor": "patinadora", "facing": "left", "team": [["vencejet", 37], ["tejagato", 37]], "pays": 0.1, "gives": "pipas"},
			{"id": "cometa_tiopio", "at": [26, 13], "actor": "aprendiz", "facing": "up", "team": [["vencejet", 38], ["campanaria", 37]], "pays": 0.1, "gives": "cantimplora"},
		],
		"finds": [{"id": "find_cajas", "at": [3, 2], "item": "tortilla", "gives": {"tortilla": 4, "chupete": 2}, "text": "found_cajas"}, {"id": "find_tiopio", "at": [24, 7], "item": "palomitas"}],
		"obstacles": [{"id": "cajas_tiopio", "at": [6, 3], "kind": "cajas_plastico", "elements": ["metal"], "rank": 2, "techniques": ["bidonazo"]}],
		"sightings": [{"id": "sietelomas", "at": [15, 10], "picture": "lomas_niebla", "text": "saw_sietelomas"}],
		"signs": [{"at": [16, 15], "text": "sign_tiopio"}, {"at": [12, 8], "text": "sign_escenario"}, {"at": [23, 12], "text": "sign_siete"}, {"at": [19, 3], "text": "sign_terraza"}], "pictures": {"20,1": "quiosco_4", "25,2": "loma_4", "1,17": "loma_6", "8,17": "loma_b_6", "17,17": "loma_c_6", "24,17": "loma_5", "1,22": "padel_6", "8,22": "loma_c_6", "17,22": "loma_b_6"},
		"looks": {"H": "bafle"},
		"over": [{"foot": [14, 0], "picture": "vista_madrid", "centred": true}], "lookout": 5,
		"wild": ["altavocin", "garabato", "vencejet", "achicharron"], "night": ["trasnochon", "farolera"], "rare": "atardecin", "levels": [36, 39],
	},
	"lago": {
		"tune": "campo", "scene": "humedal", "town": "Madrid",
		"rows": [
			"TTTTTTTTTTTTTTTTTTTTTTTTTT",
			"T.o..C......C..bjjjjjjjTTT",
			"T.,,,,,,,,,,....jw.wjwjTTT",
			"T.,,,,,,,,,,....jw.wjwjTTT",
			"T..l.......wwwwwwwwwwwwjTT",
			"T.C...wwwwwwwwwwwwwwwwwjTT",
			"T....wwwwwwwwwwwwww.....lT",
			"T.b.wwwwwwwwwwwwwww.RRRRRT",
			"T...wwwwwwwFwwwwwww.RRRRRT",
			"T.C.wwwwwwwwwwwwwww.BWDWBT",
			"T...wwwwwwwwwwwwwww.....oT",
			"T.b..wwwwwwwwwwwwww.C..b.T",
			"T.o...wwwwIwwIwwwwkkRRRRRT",
			"T..RRRR.ls.....l..kkRRRRRT",
			"T..RRRR.....o...b.s.BWDWBT",
			"Ty.BWDB................l.T",
			"aaaaaaaaaaaaaaaaaaaaaaaaaT",
			"aaaaaaaaaaaaaaaaaaaaaaaaaT",
			"TysRRRR......o......b..o.T",
			"T..RRRR.Q.l.....C....l...T",
			"T..BWDB...s.s............T",
			"TppppppppppppppppppppppppT",
			"tttttttttttttttttttttttttt",
			"tttttttttttttttttttttttttt",
			"TTTTTTTTTTTTTTTTTTTTTTTTTT",
		],
		"exits": [{"at": [8, 19], "to": "albufera", "land": [4, 7]}, {"at": [0, 16], "to": "feria", "land": [32, 10], "stamp": "barrio", "notice": "road_needs_pulsera"}, {"at": [0, 17], "to": "feria", "land": [32, 11], "stamp": "barrio", "notice": "road_needs_pulsera"}],
		"npcs": [
			{"id": "taquillero_lago", "at": [7, 20], "actor": "revisor", "facing": "down", "name": "revisor", "says": "taquillero_lago", "with": {"flag": "league_champion", "says": "taquillero_tren"}},
			{"id": "quiosquera", "at": [7, 15], "actor": "tendera", "facing": "down", "name": "tendera", "shop": ["pipas", "palomitas", "chupete", "bocata", "tortilla", "cantimplora"]},
			{"id": "socorrista", "at": [13, 15], "actor": "veterinaria", "facing": "down", "name": "vet", "vet": true},
			{"id": "remero_lago", "at": [18, 13], "actor": "remero", "facing": "left", "team": [["anadon", 42], ["espadanon", 42], ["acequion", 43]], "gives": "cantimplora"},
			{"id": "corredora_lago", "at": [12, 15], "actor": "corredor", "facing": "right", "name": "corredora", "says": "corredora_lago"},
			{"id": "pescador_lago", "at": [13, 2], "actor": "pescador", "facing": "down", "team": [["barbazo", 41], ["graveron", 41]], "pays": 0.1, "gives": "bocata"},
			{"id": "piraguista_lago", "at": [16, 5], "actor": "piraguista", "facing": "up", "team": [["acequion", 42], ["relampardal", 42]], "pays": 0.1, "gives": "tortilla"},
		],
		"finds": [{"id": "find_islote", "at": [18, 3], "item": "tortilla", "gives": {"tortilla": 3, "cantimplora": 3}, "text": "found_islote"}],
		"signs": [{"at": [9, 13], "text": "sign_lago"}, {"at": [2, 18], "text": "sign_feria_puerta"}, {"at": [12, 20], "text": "sign_casa_campo"}, {"at": [10, 20], "text": "sign_parada"}, {"at": [18, 14], "text": "sign_barcas"}], "legends": [{"species": "travesierpe", "sign": "sign_parada", "rite": "parada", "night": true, "shakes": true, "shown": [10, 22], "grown": 1, "rises": "travesierpe_alza", "body": {"picture": "via_viva", "at": [11, 22]}}], "pictures": {"3,18": "apeadero_4", "3,13": "quiosco_4", "20,7": "caseta_lago_5", "20,12": "embarcadero_5"},
		"looks": {"y": "torno", "C": "pino", "F": "surtidor", "I": "barcas_fila"},
		"sky": "night",
		"boat": true,
		"fish": {"wild": ["barbazo", "acequion", "graveron"], "rare": "alcionin", "levels": [39, 41]},
		"wild": ["anadon", "espadanon", "tejagato", "raposal"], "night": ["trasnochon"], "rare": "alcionin", "levels": [39, 41],
	},
	"feria": {
		"tune": "barrio", "scene": "feria", "town": "Madrid",
		"rows": [
			"TTTTTTTTTTTTTTTTxxTTTTTTTTTTTTTTTT",
			"T..,,,,.o.....laxxal...,,,,,,,,,.T",
			"T..,,,,........axxsa...,,,,,,,,,.T",
			"T..RRRRR..RRRRRaxxaRRRRR,,,,,,,,.T",
			"T.aRRRRRaaRRRRRaxxaRRRRRa,,,,,,,.T",
			"TlaBWDWBaaBWWWBaxxaBWWWBaaaaaaa..T",
			"TaaaaaasaJaaaaaaxxaaaaaaaaaaaaaaaT",
			"TaaaaaaaaaaaaaaaxxaaaaaaaaaaaaaaaT",
			"Taaaaaaaaaaaaaaaxxaaaaaa@@@aa@@@aT",
			"TlaabaaalaaaabalxxlaaabaalaaaaaalT",
			"Txxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx",
			"Txxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx",
			"TaaaaaaaaaaaaaaaaasaaaaaaaaaaasaaT",
			"T..,,,,,....lxxxxxxxxlaafffffffffT",
			"TaaaaaaaaaaaaxxRRRRxxaaafaaafaaaaT",
			"TaRRRRRRRRaaaxxRRRRxxaasfaHafaHHaT",
			"TaRRRRRRRRaaaxxRRRRxxaaaaaaafaaaaT",
			"TaRRRRRRRRaaaxxBWWBxxaCafaHafaaaaT",
			"TaBWWWWWWBaalxxxxxxxxlaafaaaaaaaaT",
			"TaaaaaaaaaaaabaaxxaaaaaafaaafaHaaT",
			"TaaaaaaaaaaaaaaaxxadaadafaaafaaaaT",
			"TaRRRRRaaRRRRRaaxxaaaaaafffffffffT",
			"TaRRRRRaaRRRRRaaxxaadabaaaaaaaaaaT",
			"TaBWWWBaaBWWWBaaxxaaa,,,,,,,,,,,aT",
			"TaaaaaaaaaaaaaalxxlaaaaaaaaaaaaaaT",
			"T..,,,,,,,,,aaaaaaaaa,,,,,,,,,,,.T",
			"T..,,,,,,,,,,..o...,,,,,,,,,,,,..T",
			"TTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTT",
		],
		"exits": [{"at": [33, 10], "to": "lago", "land": [1, 16]}, {"at": [33, 11], "to": "lago", "land": [1, 17]}, {"at": [5, 5], "to": "bruja", "land": [3, 16], "stamp": "claustro", "notice": "road_needs_linterna"}, {"at": [16, 0], "to": "noria", "land": [11, 16], "after": "sereno", "notice": "road_needs_sereno"}, {"at": [17, 0], "to": "noria", "land": [12, 16], "after": "sereno", "notice": "road_needs_sereno"}],
		"npcs": [
			{"id": "limpiadora", "at": [13, 7], "actor": "hortelana", "facing": "down", "team": [["bidoncol", 42], ["bocarriega", 42]], "gives": "cantimplora"},
			{"id": "chocolatera", "at": [9, 12], "actor": "tendera", "facing": "down", "shop": ["chocolate", "palomitas", "bocata"]},
			{"id": "nino_chocolate", "at": [11, 12], "actor": "nino", "facing": "left", "says": "nino_chocolate"},
			{"id": "feriante", "at": [21, 6], "actor": "chatarrero", "facing": "down", "team": [["porrazo", 42], ["urracero", 43]], "gives": "bocata"},
			{"id": "nina_patitos", "at": [7, 22], "actor": "nina", "facing": "left", "name": "nina", "says": "nina_patitos"},
			{"id": "montador_feria", "at": [15, 19], "actor": "remero", "facing": "up", "team": [["bidoncol", 41], ["tiovivon", 41]], "pays": 0.1, "gives": "palomitas"},
		],
		"finds": [{"id": "find_feria_luces", "at": [26, 18], "item": "tortilla", "gives": {"tortilla": 3, "bocata": 2}, "text": "found_feria_luces"}, {"id": "find_caseta", "at": [30, 17], "item": "tortilla", "gives": {"tortilla": 5, "chupete": 3}, "text": "found_caseta"}, {"id": "find_feria", "at": [1, 25], "item": "palomitas"}],
		"obstacles": [{"id": "generador_feria", "at": [24, 16], "kind": "generador", "elements": ["rayo", "fuego"], "rank": 2}, {"id": "tombola_feria", "at": [28, 18], "kind": "tombola", "elements": ["oscuridad"], "rank": 2, "techniques": ["trasnochada"]}],
		"signs": [{"at": [30, 12], "text": "sign_feria"}, {"at": [7, 6], "text": "sign_tren_bruja"}, {"at": [18, 12], "text": "sign_tiovivo"}, {"at": [18, 2], "text": "sign_puerta_personal"}, {"at": [23, 15], "text": "sign_generador"},
			{"at": [26, 8], "text": "look_portada"}, {"at": [5, 18], "text": "look_coches"}, {"at": [4, 23], "text": "look_patos"}, {"at": [22, 17], "text": "look_martillo"}, {"at": [9, 6], "text": "look_algodon"}], "pictures": {"3,3": "tren_bruja_5", "10,3": "caseta_tiro_5", "19,3": "caseta_churros_5", "9,21": "caseta_tombola_5", "2,15": "coches_choque_8", "2,21": "pesca_patos_5", "15,14": "tiovivo_4"},
		"over": [{"foot": [24, 8], "picture": "portada_feria_8"}, {"foot": [0, 0], "picture": "montana_rusa"}, {"foot": [19, 0], "picture": "noria_5"},
			{"at": [1.5, 8.2], "picture": "farolillos_7"}, {"at": [8.5, 8.2], "picture": "farolillos_7"}, {"at": [18.5, 8.2], "picture": "farolillos_7"}, {"at": [25.5, 8.2], "picture": "farolillos_7"},
			{"at": [12.5, 12.2], "picture": "guirnalda_9"}], "lookout": 5,
		"lights": [{"at": [28, 6], "wide": 9, "tint": "ffb45a"}, {"at": [6, 16.5], "wide": 9, "tint": "8f7bff"}, {"at": [4.5, 22], "wide": 6, "tint": "5ab4ff"}, {"at": [17, 16], "wide": 7, "tint": "ffc860"},
			{"at": [5.5, 4.5], "wide": 5, "tint": "b46aff"}, {"at": [12.5, 4.5], "wide": 5, "tint": "ff7a5a"}, {"at": [21.5, 4.5], "wide": 5, "tint": "ffc860"}, {"at": [21.5, -5], "wide": 9, "tint": "6ac8ff"}],
		"looks": {"H": "peluches", "C": "martillo_feria", "J": "carrito_algodon", "d": "terraza"},
		"sky": "night",
		"rides": true,
		"wild": ["churrin", "caballitin", "altavocin", "tejagato"], "night": ["trasnochon"], "rare": "", "levels": [39, 41],
	},
	"bruja": {
		"tune": "barrio", "scene": "galeria",
		"rows": [
			"NNNNNNNNNNNNNNNNNNNNNNNNNN",
			"N,,,,,nnnnnNNnnnnnnnnNNnnN",
			"N,,,,,nnnnnNNnMnnnnnnNNnMN",
			"N,,,,,NNnnnNNnnnnnnnnNNnnN",
			"NnnnnnNNnnnNNnnnNNnnnNNnnN",
			"NnnnnnNNnMnNNnnnNNnnnNNnnN",
			"NnnnnnNNnnnNNnnnNNnMnNNnnN",
			"NnnnnnNNnnnNNnnnNNnnnNNnnN",
			"NnnnnnNNnnnNNnnnNNnnnnnnnn",
			"NnMnnnNNnnnnnnnnNNNNnnnnnn",
			"NnnnnnNNnnnNNnnnNNNNnnnnnN",
			"NnnnnnNNnnnNNnnnNNnnnNNnnN",
			"NnnnnnNNnSnNNnnnNNnnnNN,,N",
			"NnnnnnNNnnnNNnnnNNnnnNN,,N",
			"NnnnnnNNnnnnn,,,NNnMnNN,,N",
			"NnnnnnNNnnnnn,,,NNnnnNN,,N",
			"NnnnnnNNnnnnn,,,NNnnnNNnnN",
			"NNNnNNNNNNNNNNNNNNNNNNNNNN",
		],
		"exits": [{"at": [3, 17], "to": "feria", "land": [5, 6]}, {"at": [25, 8], "to": "rusa", "land": [1, 16]}, {"at": [25, 9], "to": "rusa", "land": [1, 17]}],
		"npcs": [
			{"id": "nino_escondido", "at": [4, 6], "actor": "aprendiz", "facing": "down", "team": [["escobruja", 42], ["retrason", 42]], "gives": "palomitas"},
			{"id": "mecanico_guardia", "at": [14, 8], "actor": "revisor", "facing": "left", "team": [["radiogrillo", 43], ["somierana", 43], ["bidoncol", 43]], "gives": "bocata"},
		],
		"finds": [{"id": "find_bruja", "at": [24, 14], "item": "tortilla", "gives": {"tortilla": 2, "cantimplora": 2}, "text": "found_bruja"}, {"id": "find_caldero", "at": [2, 2], "item": "palomitas"}],
		"obstacles": [{"id": "generador_bruja", "at": [11, 9], "kind": "generador", "elements": ["rayo", "fuego"], "rank": 2}],
		"signs": [{"at": [9, 12], "text": "sign_caldero"}, {"at": [19, 14], "text": "sign_bruja_muneca"}], "pictures": {},
		"dark": true,
		"looks": {"M": "bruja_carton", "S": "caldero"},
		"wild": ["trasnochon", "extravion", "grafiton"], "night": ["trasnochon"], "rare": "escobruja", "levels": [40, 42],
	},
	"rusa": {
		"tune": "barrio", "scene": "feria", "town": "Madrid",
		"rows": [
			"TTTTTTTTTTTTTTTTTTTTTTTTTTTTTT",
			"TkkkkkkkkkkkkHkkkkkCkkkkkkkkkT",
			"TkkkkkkkkkkkkCkkkkkHkkkkkkkkkk",
			"TkkkkkkkkkkkkHHHkHHHkkkkkkkkkk",
			"TkkkkkkkkkkkkkkkkkkkkkskkkkkkT",
			"TyyyQyyyyyyyyyyyyyyyyyyyyyyyyT",
			"TxxxxxxxxxxxHxxxxxxxMxxxxxPxxT",
			"TxxxxxxxxxxxxxxxxxxxxxxxxxxxxT",
			"TxxbxxxxxxxxCxxxxxxxxxxxsxxxxT",
			"TxxxxxxxxxxxCxxxxxxxSxxxxxxxxT",
			"TyyyyyyyyyyyyyyyyyyyyyyyyQyyyT",
			"T=========S=============P====T",
			"T====b============M==========T",
			"T============================T",
			"T=========C=======l==========T",
			"TyyyQyyyyyyyyyyyyyyyyyyyyyyyyT",
			"............o.........o......T",
			"...s..b...C...o...C.l.b..o...T",
			"T.o..r.........v..CC...H..o..T",
			"TTTTTTTTTTTTTTTTTTTTTTTTTTTTTT",
		],
		"exits": [{"at": [0, 16], "to": "bruja", "land": [24, 8], "stamp": "claustro", "notice": "road_needs_linterna"}, {"at": [0, 17], "to": "bruja", "land": [24, 9], "stamp": "claustro", "notice": "road_needs_linterna"}, {"at": [29, 2], "to": "noria", "land": [1, 9]}, {"at": [29, 3], "to": "noria", "land": [1, 10]}],
		"npcs": [
			{"id": "maquinista_rusa", "at": [14, 13], "actor": "soldadora", "facing": "left", "team": [["tiovivon", 44], ["relampardal", 44]], "gives": "bocata"},
			{"id": "novios", "at": [9, 7], "actor": "viajero", "facing": "right", "team": [["mangaviento", 43], ["tiovivon", 44]], "gives": "palomitas"},
		],
		"finds": [{"id": "find_rusa_cima", "at": [16, 1], "item": "tortilla", "gives": {"tortilla": 4, "bocata": 4}, "text": "found_rusa_cima"}, {"id": "find_rusa", "at": [27, 12], "item": "cantimplora"}],
		"obstacles": [{"id": "generador_rusa", "at": [16, 3], "kind": "generador", "elements": ["rayo", "fuego"], "rank": 2}],
		"signs": [{"at": [3, 17], "text": "sign_rusa"}, {"at": [24, 8], "text": "sign_rusa_altura"}, {"at": [22, 4], "text": "sign_rusa_cima"}], "pictures": {},
		"over": [{"at": [5, 0], "picture": "montana_rusa"}],
		"looks": {"H": "vagoneta", "y": "andamio", "C": "cajas", "M": "tombola", "S": "carrito_algodon", "P": "valla_colores"},
		"sky": "night",
		"wild": [], "night": [], "rare": "", "levels": [0, 0],
	},
	"noria": {
		"tune": "barrio", "scene": "feria", "town": "Madrid",
		"rows": [
			"TTTTTTTTTTTTTTTTTTTTTTTT",
			"T.o..v...o.......v...o.T",
			"T.l.b.....RRRRR....b.l.T",
			"T....o....RRRRR..o.....T",
			"T.o.......BWDWB.....o..T",
			"TxxxxxxxxlxxxxxlxsxxxxxT",
			"TxxRRRRRxxxxxxxxxxxxxxxT",
			"TxxRRRRRxxxxxxxxxxxxxxxT",
			"TxxRRRRRxJxxxxJxRRRRRxxT",
			"xxxRRRRRxxxxxxxxRRRRRxxT",
			"xxxRRRRRxxxxxxxHBWWWBHxT",
			"TxxRRRRRxJxxxxJxxxxxxxxT",
			"TxxBWWWBxxxxxxxxxxxxxxxT",
			"TxsxxxxxxxxxxxxxxxxxxxxT",
			"TxxxxxxxlxxxxxxlxxxxxxxT",
			"TxbxJxxxxxxxxxxxxxxJxbxT",
			"TxxxxxxxxxxxxxxxxxxxxxxT",
			"TTTTTTTTTTTxxTTTTTTTTTTT",
		],
		"exits": [{"at": [0, 9], "to": "rusa", "land": [28, 2]}, {"at": [0, 10], "to": "rusa", "land": [28, 3]}, {"at": [11, 17], "to": "feria", "land": [16, 1], "after": "sereno", "notice": "road_needs_sereno"}, {"at": [12, 17], "to": "feria", "land": [17, 1], "after": "sereno", "notice": "road_needs_sereno"}, {"at": [12, 4], "to": "sol", "land": [4, 5], "after": "sereno", "notice": "road_needs_sereno"}],
		"npcs": [
			{"id": "sereno", "at": [11, 5], "actor": "sereno", "facing": "down", "with": {"flag": "league_champion", "says": "sereno_campeon"}, "team": [["trasnochon", 38], ["farolera", 39], ["tejagato", 39], ["grafiton", 40], ["porrazo", 40], ["tiovivon", 43]], "scene": "barrio", "boss": true},
			{"id": "feriante_tombola", "at": [18, 12], "actor": "pescador", "facing": "left", "team": [["grafiton", 44], ["bafleton", 44], ["porrazo", 45]], "gives": "tortilla"},
		],
		"signs": [{"at": [17, 5], "text": "sign_teleferico"}, {"at": [2, 13], "text": "sign_noria"}], "pictures": {"10,2": "teleferico_5", "3,6": "noria_5", "16,8": "caseta_tiro_5"},
		"over": [{"at": [8.5, 12], "picture": "guirnalda_7"}],
		"looks": {"H": "peluches", "J": "jardinera"},
		"sky": "night",
		"rides": true,
		"wild": [], "night": [], "rare": "", "levels": [0, 0],
	},
	"sol": {
		"tune": "barrio", "scene": "barrio", "town": "Madrid",
		"rows": [
			"@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@",
			"@@@@@@@@@@JRRRRRRRRRJ@@@@@@@@@",
			"JxxRRRRRxxxRRRRRRRRRxxxRRRRRxJ",
			"JxxRRRRRxxxBWWWDWWWBxxxRRRRRxJ",
			"JxxBWDWBsxxxxxxxxxsxxxxBWWWBxJ",
			"JxxxxxxxxxFxxxxxxxxxFxsxxxxsxJ",
			"JxxxxxxxxxxxxxxxsxxxxxxxxxxxxJ",
			"@@@@xxxxxxxxxxxxxxxxxxxxxx@@@@",
			"@@@@xxRRRRRxxxxPxxRRRRRxxx@@@@",
			"@@@@xxRRRRRxxxxxxxRRRRRxxx@@@@",
			"@@@@xxBWWWBxxxxxxxBBBBBxSx@@@@",
			"@@@@xxxxxxxxxxxxxxxxxxxxxx@@@@",
			"@@@@xxxxxxxxxxxxxxxxxxxxxx@@@@",
			"JxxxxxxxxxxxxxxxxxxxJJJJJJJJJJ",
			"JxxxsxxxxxxxxxxxPxxxJHHHHGJJJJ",
			"@@@@xxxxxxxbxbxxxxxxJH9HHHJ@@@",
			"@@@@FxxxxxxxxxxxxxxxJHHHHHJ@@@",
			"@@@@bxxxbxxxxxxFxxxxJHHGHHJ@@@",
			"@@@@xxxxxxxxxxxxxxxsJJJJJJJ@@@",
			"@@@@xxxxxxxxxsxxxxxxxxxxxxx@@@",
			"@@@@xxxxxxxxxxxxxxxxxxxxxxx@@@",
			"@@@@@@JJ@@@@@@JJ@@@@@@JJ@@@@@@",
			"@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@",
			"@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@",
			"@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@",
			"@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@",
			"@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@",
		],
		"exits": [{"at": [5, 4], "to": "noria", "land": [13, 5]}, {"at": [15, 3], "to": "sala_1", "land": [5, 7], "stamp": "barrio", "notice": "road_needs_nine"}],
		"npcs": [
			{"id": "segismundo_sol", "at": [8, 13], "actor": "presidente", "facing": "down", "name": "presidente", "from": "league_champion", "until": "ending_owed"},
			{"id": "ujier", "at": [14, 4], "actor": "funcionario", "facing": "down", "name": "ujier", "says": "ujier", "with": {"flag": "league_champion", "says": "ujier_campeon"}},
			{"id": "sanitaria_sol", "at": [6, 12], "actor": "veterinaria", "facing": "down", "name": "vet", "vet": true},
			{"id": "churrera", "at": [10, 12], "actor": "tendera", "facing": "down", "name": "tendera", "shop": ["pipas", "palomitas", "chupete", "bocata", "tortilla", "cantimplora"]},
			{"id": "obrero_sol", "at": [19, 16], "actor": "obrero", "facing": "right", "name": "obrero", "says": "obrero_sol", "with": {"flag": "league_champion", "says": "obrero_sol_campeon"}},
			{"id": "turista_sol", "at": [13, 9], "actor": "viajero", "facing": "up", "name": "turista", "says": "turista_sol"},
			{"id": "chaval_sol", "at": [11, 7], "actor": "chaval", "facing": "up", "says": "chaval_sol", "with": {"flag": "league_champion", "says": "chaval_sol_campeon"}},
			{"id": "vecina_sol", "at": [17, 12], "actor": "vecina", "facing": "right", "name": "vecina", "says": "vecina_sol"},
			{"id": "estatua_humana", "at": [12, 17], "actor": "estatua_humana", "facing": "down", "team": [["retrason", 41], ["extravion", 41]], "pays": 0.1, "gives": "cantimplora"},
			{"id": "guitarrista_sol", "at": [23, 11], "actor": "aprendiz", "facing": "down", "team": [["altavocin", 40], ["bafleton", 42]], "pays": 0.1, "gives": "bocata"},
			{"id": "opositora_sol", "at": [28, 2], "actor": "aprendiza", "facing": "down", "team": [["incunablo", 41], ["tejagato", 41]], "pays": 0.1, "gives": "chupete"},
			{"id": "funcionaria_sol", "at": [25, 5], "actor": "funcionario", "facing": "down", "name": "funcionaria", "says": "funcionaria_sol", "with": {"flag": "league_champion", "says": "funcionaria_sol_campeon"}},
		],
		"signs": [{"at": [16, 6], "text": "sign_km0"}, {"at": [19, 18], "text": "sign_pozo"}, {"at": [18, 4], "text": "sign_casa_reloj"}, {"at": [8, 4], "text": "sign_teleferico_sol"}, {"at": [22, 5], "text": "sign_sellos"}, {"at": [4, 14], "text": "sign_alcala_calle"}, {"at": [27, 5], "text": "sign_mayor"}, {"at": [13, 19], "text": "sign_preciados"}], "pictures": {"3,2": "teleferico_5", "11,1": "casa_sellos_9", "23,2": "ventanilla_5", "6,8": "cupula_cristal_5", "18,8": "jinete_5"},
		"over": [
			{"foot": [0, 1], "picture": "fachada_sol_4"}, {"foot": [4, 1], "picture": "fachada_sol_6"}, {"foot": [21, 1], "picture": "fachada_sol_6"}, {"foot": [27, 1], "picture": "fachada_sol_4"},
			{"foot": [0, 12], "picture": "fachada_sol_4"}, {"foot": [26, 12], "picture": "fachada_sol_4"}, {"foot": [0, 20], "picture": "fachada_sol_4"}, {"foot": [27, 20], "picture": "fachada_sol_4"},
			{"foot": [0, 26], "picture": "fachada_sol_6"}, {"foot": [8, 26], "picture": "fachada_sol_6"}, {"foot": [16, 26], "picture": "fachada_sol_6"}, {"foot": [24, 26], "picture": "fachada_sol_6"},
		],
		"looks": {"H": "pozo_obra", "F": "farola_sol", "9": "andamio_pozo", "G": "escalera_pozo", "S": "mariblanca", "J": "valla_amarilla", "P": "palomas"}, "paving": "granito", "rides": true,
		"wild": [], "night": [], "rare": "", "levels": [0, 0],
	},
	"sala_1": {
		"tune": "barrio", "scene": "etapa",
		"rows": [
			"NNNNNNNNNNN",
			"NY4Y5Y5Q4YN",
			"NnnnnnnnnnN",
			"N6nnnnnnn2N",
			"NnnnnnnnnnN",
			"NnnnnnnnnnN",
			"N1nnnnnnn3N",
			"NnnnnnnnnnN",
			"NNNNNnNNNNN",
		],
		"exits": [{"at": [5, 8], "to": "sol", "land": [15, 4]}, {"at": [7, 1], "to": "sala_2", "land": [5, 7], "after": "izan_etapa", "notice": "road_needs_izan_etapa"}],
		"npcs": [
			{"id": "izan_etapa", "at": [5, 3], "actor": "rival", "facing": "down", "name": "rival", "team": [["trasnochon", 41], ["vencejet", 41], ["radiogrillo", 42]], "rival": 43, "scene": "etapa", "stage": 1, "heals": true, "with": {"flag": "league_champion", "says": "izan_etapa_campeon"}},
		],
		"signs": [], "pictures": {},
		"looks": {"5": "reloj_pared", "4": "retrato_sello", "6": "paraguero", "2": "banco_espera", "1": "planta_oficina", "3": "numero_turno"},
		"wild": [], "night": [], "rare": "", "levels": [0, 0],
	},
	"sala_2": {
		"tune": "barrio", "scene": "etapa",
		"rows": [
			"NNNNNNNNNNN",
			"NY4Y5Y5Q4YN",
			"NnnnnnnnnnN",
			"N6nnnnnnn2N",
			"NnnnnnnnnnN",
			"NnnnnnnnnnN",
			"N1nnnnnnn3N",
			"NnnnnnnnnnN",
			"NNNNNnNNNNN",
		],
		"exits": [{"at": [5, 8], "to": "sala_1", "land": [5, 2]}, {"at": [7, 1], "to": "sala_3", "land": [5, 7], "after": "fermin", "notice": "road_needs_fermin"}],
		"npcs": [
			{"id": "fermin", "at": [5, 3], "actor": "fermin", "facing": "down", "team": [["torreon", 41], ["bidoncol", 42], ["somierana", 42], ["murallon", 44]], "scene": "etapa", "stage": 2, "heals": true},
		],
		"signs": [], "pictures": {},
		"looks": {"5": "plano_obra", "4": "casco_obra", "6": "maqueta_tunel", "2": "cono", "1": "pala", "3": "valla_mini"},
		"wild": [], "night": [], "rare": "", "levels": [0, 0],
	},
	"sala_3": {
		"tune": "barrio", "scene": "etapa",
		"rows": [
			"NNNNNNNNNNN",
			"NY4Y5Y5Q4YN",
			"NnnnnnnnnnN",
			"N6nnnnnnn2N",
			"NnnnnnnnnnN",
			"NnnnnnnnnnN",
			"N1nnnnnnn3N",
			"NnnnnnnnnnN",
			"NNNNNnNNNNN",
		],
		"exits": [{"at": [5, 8], "to": "sala_2", "land": [5, 2]}, {"at": [7, 1], "to": "sala_4", "land": [5, 7], "after": "marga", "notice": "road_needs_marga"}],
		"npcs": [
			{"id": "marga", "at": [5, 3], "actor": "marga", "facing": "down", "team": [["incunablo", 42], ["rosayeso", 43], ["urracero", 43], ["grafiton", 45]], "scene": "etapa", "stage": 3, "heals": true},
		],
		"signs": [], "pictures": {},
		"looks": {"5": "archivador", "4": "sello_goma", "6": "torre_papel", "2": "ventanilla_mini", "1": "bandeja_entrada", "3": "bandeja_salida"},
		"wild": [], "night": [], "rare": "", "levels": [0, 0],
	},
	"sala_4": {
		"tune": "barrio", "scene": "etapa",
		"rows": [
			"NNNNNNNNNNN",
			"NY4Y5Y5Q4YN",
			"NnnnnnnnnnN",
			"N6nnnnnnn2N",
			"NnnnnnnnnnN",
			"NnnnnnnnnnN",
			"N1nnnnnnn3N",
			"NnnnnnnnnnN",
			"NNNNNnNNNNN",
		],
		"exits": [{"at": [5, 8], "to": "sala_3", "land": [5, 2]}, {"at": [7, 1], "to": "despacho", "land": [6, 7], "after": "elvira", "notice": "road_needs_elvira"}],
		"npcs": [
			{"id": "elvira", "at": [5, 3], "actor": "elvira", "facing": "down", "team": [["olivarro", 42], ["alpargaton", 43], ["mangaviento", 43], ["libelulon", 46]], "scene": "etapa", "stage": 4, "heals": true},
		],
		"signs": [], "pictures": {},
		"looks": {"5": "jardinera", "4": "cartel_parque", "6": "regadera", "2": "maceta", "1": "banco_parque", "3": "papelera"},
		"wild": [], "night": [], "rare": "", "levels": [0, 0],
	},
	"despacho": {
		"tune": "barrio", "scene": "etapa",
		"rows": [
			"NNNNNNNNNNNNN",
			"NY4Y5YYY5Q4YN",
			"NnnnnnnnnnnnN",
			"N6nnn7n7nnn2N",
			"NnnnnnnnnnnnN",
			"NnnnnnnnnnnnN",
			"N1nnnnnnnnn3N",
			"NnnnnnnnnnnnN",
			"NNNNNNnNNNNNN",
		],
		"exits": [{"at": [6, 8], "to": "sala_4", "land": [5, 2]}, {"at": [9, 1], "to": "reloj", "land": [6, 9], "after": "presidente", "notice": "road_needs_presidente"}],
		"npcs": [
			{"id": "presidente", "at": [6, 3], "actor": "presidente", "facing": "down", "team": [["pretorion", 42], ["caniculon", 43], ["bocarriega", 44], ["bafleton", 45], ["tiovivon", 47]], "scene": "etapa", "stage": 5, "heals": true},
		],
		"signs": [{"at": [1, 6], "text": "sign_sello_grande"}, {"at": [11, 6], "text": "sign_formularios"}], "pictures": {},
		"looks": {"5": "ventanal", "4": "retrato_sello", "6": "globo_terraqueo", "2": "perchero", "1": "sello_gigante", "3": "armario_formularios", "7": "mesa_presidente"},
		"wild": [], "night": [], "rare": "", "levels": [0, 0],
	},
	"reloj": {
		"tune": "barrio", "scene": "reloj",
		"rows": [
			"NNNNNNNNNNNNN",
			"NY4Y5Y5Y5Y4YN",
			"NnnnnnnnnnnnN",
			"NnnnnnnnnnnnN",
			"N6nnnnnnnnn2N",
			"NnnnnnnnnnnnN",
			"NnnnnnnnnnnnN",
			"NnnnnnnnnnnnN",
			"N1nnnnnnnnn3N",
			"NnnnnnnnnnnnN",
			"NNNNNNnNNNNNN",
		],
		"exits": [{"at": [6, 10], "to": "despacho", "land": [6, 2]}],
		"npcs": [
			{"id": "luisin_etapa", "at": [6, 3], "actor": "luisin", "facing": "down", "name": "luisin", "team": [["campanaria", 42], ["acequion", 43], ["hornazo", 43], ["cardonal", 44], ["relampardal", 45], ["trasnochon", 50]], "scene": "reloj", "stage": 6, "final": true},
		],
		"signs": [{"at": [1, 8], "text": "sign_maquinaria"}, {"at": [11, 8], "text": "sign_bola"}], "pictures": {},
		"looks": {"5": "esfera_reloj", "4": "engranaje", "6": "pesas", "2": "campana", "1": "maquinaria", "3": "bola_dorada"},
		"wild": [], "night": [], "rare": "", "levels": [0, 0],
	},
	"torrejon": {
		"tune": "barrio", "scene": "barrio",
		"rows": [
			"TTTTTTTTTTTTTTTTTTTTTaaTTTTTTTTTTTTTTTTTTTTT",
			"TTTTTTTTTTTTTTTTTTTTTaaTTTTTTTTTTTTTTTTTTTTT",
			"URRRRRR=RRRRR=A.....Aaa.A.....=RRRRR=TTTTTTU",
			"URRRRRR=RRRRR=.RRRRR.aa..o..A.=RRRRR=RRRRRRU",
			"URRRRRR=RRRRR=.RRRRRdaaaaaaaaa=RRRRR=RRRRRRU",
			"URRRRRR=RRRRR=.BBBBB.aad..ab..=RRRRR=RRRRRRU",
			"UBWWDWB=BWDWB=o...bsoaa.A.a..A=BWWWB=BWDWWBU",
			"U====================aa===a================U",
			"U====================aa===a================U",
			"URRRRR=..oUUUUUUUU.o.aao=======C======RRRRRU",
			"URRRRR=.A.UUUUUUUU.A.aa.UUUUUUU=======RRRRRU",
			"URRRRR=o..UUUUUUUUd..aaCUUUUUUU=======RRRRRU",
			"URRRRR=.b.UUUUUUUU===aa=UUUUUUU=RRRR==RRRRRU",
			"UBWDWB=A==RRRRRRRR===aa=RRRRRRR=RRRR=yBWDWBU",
			"U=========RRRRRRRR===aa=RRRRRRR=BDWBds=====U",
			"U======Ao=BWBBDBWB=o=aaABWBDBWB=------------",
			"U======s=lxxxxxxxxxxxxxxxxxxxxxl------------",
			"URRRRRR==xxxxxxxxxxxxxxsxUUxxUUx..o..=UUUUUU",
			"URRRRRR==xxxxxxxxxFxSxxxxxxxxxxxAo.P.=RRRRRU",
			"URRRRRRv=xxxbxxbxxxxsxxxxxbxxbxx.ov..=RRRRRU",
			"UBWWDWB=slxxxxxxxxxxxxxxxxxxxxxl..bo.=BWDWBU",
			"--------------------------------------------",
			"--------------------------------------------",
			"UUUUU============v===aa=========UUUUUUU==d=U",
			"URRRR===RRRR=RRRR====aa=RRRRRRR=RRRRRRR====U",
			"URRRRy==RRRR=RRRR=M=saalRRRRRRR=RRRRRRR=yb=U",
			"UBWDB===BWDB=BWDB=b==aa=BWBDBWB=BWDWBWB====U",
			"UaaaaaaaaaaaXaaaaXaaaaaaaaaaaaasaaaaaaasaaaU",
			"UppppppppppppppppppppkkppppppppppppppppppppU",
			"UttttttttttttttttttttkkttttttttttttttttttttU",
			"UffffffffffffffffffffaaffffffffffffffffffffU",
			"UUUUUUUUUUUUUUUUUUUUUaaUUUUUUUUUUUUUUUUUUUUU",
		],
		"exits": [{"at": [21, 31], "to": "puente", "land": [10, 1]}, {"at": [22, 31], "to": "puente", "land": [11, 1]}, {"at": [21, 0], "to": "avalon", "land": [12, 25], "stamp": "maqueta", "notice": "road_needs_maqueta"}, {"at": [22, 0], "to": "avalon", "land": [13, 25], "stamp": "maqueta", "notice": "road_needs_maqueta"}, {"at": [43, 15], "to": "torrejon_este", "land": [1, 8]}, {"at": [43, 16], "to": "torrejon_este", "land": [1, 9]}, {"at": [43, 21], "to": "torrejon_este", "land": [1, 17]}, {"at": [43, 22], "to": "torrejon_este", "land": [1, 18]}, {"at": [0, 21], "to": "torrejon_oeste", "land": [36, 15]}, {"at": [0, 22], "to": "torrejon_oeste", "land": [36, 16]}],
		"npcs": [
			{"id": "vet_torrejon", "at": [10, 27], "actor": "veterinaria", "facing": "down", "name": "vet", "vet": true},
			{"id": "tendero_torrejon", "at": [15, 27], "actor": "tendero", "facing": "down", "name": "tendero", "shop": ["pipas", "palomitas", "chupete", "bocata", "tortilla", "cantimplora"]},
			{"id": "concejal", "at": [14, 16], "actor": "funcionario", "facing": "down"},
			{"id": "jubilado_torrejon", "at": [11, 19], "actor": "jubilado", "facing": "right", "name": "jubilado", "says": "jubilado_torrejon"},
			{"id": "nino_torrejon", "at": [19, 19], "actor": "nino", "facing": "up", "name": "nino", "says": "nino_torrejon"},
			{"id": "vecina_torrejon", "at": [28, 27], "actor": "vecina", "facing": "down", "name": "vecina", "says": "vecina_torrejon"},
			{"id": "turista_torrejon", "at": [16, 17], "actor": "viajero", "facing": "down", "name": "turista", "says": "turista_torrejon"},
			{"id": "patinadora_torrejon", "at": [24, 20], "actor": "patinadora", "facing": "left", "team": [["antenillo", 15], ["callejin", 15], ["cigona", 16]], "gives": "cantimplora"},
			{"id": "guardia_alcala", "at": [20, 12], "actor": "guardia", "facing": "right", "name": "guardia", "says": "guardia_alcala"},
			{"id": "campanero_torrejon", "at": [27, 16], "actor": "sereno", "facing": "down", "team": [["cigona", 16], ["nocturcio", 15]], "gives": "bocata"},
			{"id": "cartero_torrejon", "at": [33, 21], "actor": "revisor", "facing": "left", "team": [["latacol", 15], ["callejin", 15], ["antenillo", 15]], "gives": "pipas"},
			{"id": "hostelero_torrejon", "at": [30, 18], "actor": "aprendiz", "facing": "left", "team": [["tortillin", 16], ["chivasco", 15]], "gives": "tortilla"},
			{"id": "paseante_parque_central", "at": [15, 6], "actor": "vecino", "facing": "up", "name": "vecino", "says": "paseante_parque_central"},
			{"id": "nina_estanque", "at": [17, 6], "actor": "nina", "facing": "up", "name": "nina", "says": "nina_estanque"},
			{"id": "jardinero_parque_central", "at": [25, 5], "actor": "abuelo", "facing": "right", "name": "jardinero", "says": "jardinero_parque_central"},
			{"id": "abuela_mayores", "at": [19, 19], "actor": "jubilada", "facing": "right", "name": "vecina", "says": "abuela_mayores"},
			{"id": "guia_libro", "at": [36, 27], "actor": "joven", "facing": "down", "name": "guia", "says": "guia_libro"},
			{"id": "vecino_soportales", "at": [4, 21], "actor": "vecino", "facing": "down", "name": "vecino", "says": "vecino_soportales"},
			{"id": "corredora_parque_central", "at": [27, 4], "actor": "corredor", "facing": "left", "team": [["callejin", 15], ["cigona", 16]], "gives": "palomitas"},
			{"id": "ciclista_torrejon", "at": [14, 22], "actor": "ciclista", "facing": "right", "team": [["latacol", 15], ["antenillo", 16], ["chivasco", 15]], "gives": "pipas"},
			{"id": "aprendiza_soportales", "at": [40, 21], "actor": "aprendiza", "facing": "down", "team": [["tortillin", 16], ["nocturcio", 15]], "gives": "bocata"},
		],
		"finds": [{"id": "find_torrejon", "at": [32, 19], "item": "chupete"}, {"id": "find_parque_central", "at": [29, 2], "item": "palomitas"}],
		"signs": [{"at": [23, 17], "text": "sign_torrejon"}, {"at": [31, 27], "text": "sign_estacion_torrejon"}, {"at": [19, 6], "text": "sign_parque_central"}, {"at": [20, 19], "text": "sign_mayores"}, {"at": [20, 25], "text": "sign_musicos"}, {"at": [39, 27], "text": "sign_museo_torrejon"}, {"at": [7, 16], "text": "sign_soportales_torrejon"}, {"at": [37, 14], "text": "sign_torrejon_este_camino"}, {"at": [8, 20], "text": "sign_torrejon_oeste_camino"}],
		"pictures": {"10,13": "ayuntamiento_torrejon_8", "24,13": "iglesia_torrejon_7", "32,12": "casa_4", "8,24": "vet_4", "13,24": "shop_4", "24,24": "estacion_torrejon_7", "1,2": "bloque_ropa_6", "8,2": "pisos_torrejon_5", "31,2": "bloque_ropa_5", "37,3": "block_6", "15,3": "lago_isla_5", "1,9": "bloque_5", "1,17": "pisos_soportal_torrejon_6", "1,24": "brick_4", "38,9": "bloque_5", "38,18": "pisos_soportal_torrejon_5", "32,24": "museo_torrejon_7"},
		"looks": {"A": "platano", "C": "cipres", "y": "palmera", "d": "farola_fernandina", "S": "banco_mayores", "M": "musicos_bronce"},
		"wild": [], "night": [], "rare": "", "levels": [0, 0],
	},
	"torrejon_este": {
		"tune": "barrio", "scene": "barrio",
		"rows": [
			"UUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUU",
			"UTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTU",
			"U=RRRRRRUURRRRRRRRUURRRRRRUURRRR=U",
			"U=RRRRRRUURRRRRRRRUURRRRRRUURRRR=U",
			"U=RRRRRRUURRRRRRRRUURRRRRRUURRRR=U",
			"U=RRRRRRUURRRRRRRRUURRRRRRUURRRR=U",
			"U=BWWDWB=yBWWDDWWBy=BWWDWBy=BWDB=U",
			"U=================s==============U",
			"----------------------------------",
			"----------------------------------",
			"U========aaaaaaaaaaaas=====s=====U",
			"U=RRRRR==Ao......o..A=UUUUUU=o...U",
			"U=RRRRR==...RRRRR....=RRRRRR=.A.oU",
			"U=RRRRR==.b.RRRRR.bC.=RRRRRR=....U",
			"U=RRRRR==...BBBBB....=RRRRRR=.b.AU",
			"U=BWDWB==A.o......o.A=BWDWWB=..o.U",
			"U========aaaaaaaaaaaa=M=======s==U",
			"-------H-----------------G--------",
			"----------------E-----------------",
			"U.o...b......s....b.....b....o...U",
			"U..A.....A..o..A.....A.....A...A.U",
			"UUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUU",
		],
		"exits": [{"at": [0, 8], "to": "torrejon", "land": [42, 15]}, {"at": [0, 9], "to": "torrejon", "land": [42, 16]}, {"at": [0, 17], "to": "torrejon", "land": [42, 21]}, {"at": [0, 18], "to": "torrejon", "land": [42, 22]}, {"at": [33, 8], "to": "garena", "land": [1, 5], "stamp": "cantil", "notice": "road_needs_bici"}, {"at": [33, 9], "to": "garena", "land": [1, 6], "stamp": "cantil", "notice": "road_needs_bici"}, {"at": [33, 17], "to": "parque", "land": [1, 6]}, {"at": [33, 18], "to": "parque", "land": [1, 7]}],
		"npcs": [
			{"id": "taquillera_teatro", "at": [13, 7], "actor": "vecina", "facing": "down", "name": "taquillera", "says": "taquillera_teatro"},
			{"id": "lector_biblioteca", "at": [16, 7], "actor": "nino", "facing": "down", "name": "nino", "says": "lector_biblioteca"},
			{"id": "guardia_carril", "at": [31, 7], "actor": "guardia", "facing": "down", "name": "guardia", "says": "guardia_carril"},
			{"id": "jubilado_ferrocarril", "at": [19, 19], "actor": "jubilado", "facing": "down", "name": "jubilado", "says": "jubilado_ferrocarril"},
			{"id": "vecina_agua", "at": [11, 13], "actor": "senora", "facing": "right", "name": "vecina", "says": "vecina_agua"},
			{"id": "madre_agua", "at": [17, 16], "actor": "madre", "facing": "up", "name": "vecina", "says": "madre_agua"},
			{"id": "ciclista_carril", "at": [26, 9], "actor": "ciclista", "facing": "left", "team": [["callejin", 16], ["latacol", 15], ["cigona", 15]], "gives": "cantimplora"},
			{"id": "exploradora_torrejon", "at": [8, 12], "actor": "exploradora", "facing": "down", "team": [["chivasco", 16], ["antenillo", 15]], "gives": "chupete"},
			{"id": "viajero_torrejon", "at": [23, 18], "actor": "viajero", "facing": "up", "team": [["nocturcio", 16], ["tortillin", 15], ["callejin", 15]], "gives": "tortilla"},
		],
		"finds": [{"id": "find_torrejon_este", "at": [1, 20], "item": "bocata"}],
		"signs": [{"at": [18, 7], "text": "sign_casa_cultura_torrejon"}, {"at": [21, 10], "text": "sign_estanque_este"}, {"at": [27, 10], "text": "sign_carril_alcala"}, {"at": [30, 16], "text": "sign_camino_parque_europa"}, {"at": [13, 19], "text": "sign_parque_ferrocarril"}],
		"pictures": {"2,2": "bloque_ropa_6", "10,2": "casa_cultura_torrejon_8", "20,2": "pisos_torrejon_6", "28,2": "piso_ropa_4", "2,11": "bloque_5", "12,12": "estanque_5", "22,12": "block_6"},
		"looks": {"A": "platano", "C": "cipres", "y": "palmera", "d": "farola_fernandina", "H": "coche_rojo", "E": "coche_blanco", "G": "coche_azul", "M": "parada_bus"},
		"wild": [], "night": [], "rare": "", "levels": [0, 0],
	},
	"torrejon_oeste": {
		"tune": "barrio", "scene": "barrio",
		"rows": [
			"UUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUU",
			"UTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTU",
			"U=RRRRRR==RRRRR==TTTTTTTTTTTTT=RRRR==U",
			"U=RRRRRR==RRRRR==..CCCCCCCCC..=RRRR==U",
			"U=RRRRRR==RRRRR==A.RRRRRRRRR..=RRRR==U",
			"U=RRRRRR==RRRRR==..RRRRRRRRR.A=RRRR==U",
			"U=BWWDWBy=BWDWB=yo.BWWWWWWDB..yBWDB==U",
			"U================.o...b.o...o.=======U",
			"U=================s==================U",
			"U=========RRRRR==A...aao..A==UUUUUU==U",
			"U=UUUUU===RRRRR==..bdaa..o.==RRRRRR==U",
			"U=RRRRR===RRRRR==aaaaaaaaaa==RRRRRR==U",
			"U=RRRRR=s=RRRRR=s.o..aadb..==RRRRRR==U",
			"U=BWDWB===BWDWB==A..oaa...A==BWDWWB==U",
			"U=s======d======M===========d=======sU",
			"U=-------H--------G-------------------",
			"U=-------------------------E----------",
			"U===========s=======================dU",
			"U=RRRRRR==A..A....A..A=RRRRRR========U",
			"U=RRRRRR==...b..o.....=RRRRRR=======AU",
			"U=RRRRRR==aaaaaaaaaaaa=RRRRRR==H=E===U",
			"U=RRRRRR==.o.......b..=RRRRRR========U",
			"U=BWWDWB=y..P..RRR..o.=BWWDWBy=G==H==U",
			"U=========A...oBBB..CA==============AU",
			"U==================s=================U",
			"UUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUU",
		],
		"exits": [{"at": [37, 15], "to": "torrejon", "land": [1, 21]}, {"at": [37, 16], "to": "torrejon", "land": [1, 22]}],
		"npcs": [
			{"id": "hortelana_mercado", "at": [5, 14], "actor": "hortelana", "facing": "down", "name": "hortelana", "says": "hortelana_mercado"},
			{"id": "tendera_mercado", "at": [8, 13], "actor": "tendera", "facing": "left", "name": "tendera", "says": "tendera_mercado"},
			{"id": "jubilado_casa_grande", "at": [20, 7], "actor": "jubilado", "facing": "up", "name": "jubilado", "says": "jubilado_casa_grande"},
			{"id": "turista_casa_grande", "at": [24, 8], "actor": "viajero", "facing": "up", "name": "turista", "says": "turista_casa_grande"},
			{"id": "nino_marquesas", "at": [19, 12], "actor": "nino", "facing": "right", "name": "nino", "says": "nino_marquesas"},
			{"id": "abuela_marquesas", "at": [24, 11], "actor": "abuela", "facing": "left", "name": "abuela", "says": "abuela_marquesas"},
			{"id": "chatarrero_torrejon", "at": [12, 14], "actor": "chatarrero", "facing": "right", "team": [["latacol", 16], ["antenillo", 15], ["nocturcio", 15]], "gives": "cantimplora"},
			{"id": "patinadora_marquesas", "at": [12, 20], "actor": "patinadora", "facing": "right", "team": [["cigona", 16], ["chivasco", 15]], "gives": "tortilla"},
			{"id": "eufrasia", "at": [7, 11], "actor": "hortelana", "facing": "right", "team": [["aceitun", 17, ["bachazo", "pincho", "guardia"]], ["cigona", 17, ["timbrazo", "rafaga", "brio"]], ["barbazo", 18, ["soplido", "chorro", "chatarrazo"]]], "pays": 0.1, "dojo": "delante"},
		],
		"finds": [{"id": "find_torrejon_oeste", "at": [1, 23], "item": "pipas"}],
		"signs": [{"at": [18, 8], "text": "sign_casa_grande"}, {"at": [8, 12], "text": "sign_mercado_torrejon"}, {"at": [16, 12], "text": "sign_parque_marquesas"}, {"at": [12, 17], "text": "sign_parque_columpios"}, {"at": [19, 24], "text": "sign_obelisco_calado"}, {"at": [36, 14], "text": "sign_torrejon_centro_camino"}, {"at": [2, 14], "text": "sign_fondo_saco"}],
		"pictures": {"2,2": "bloque_ropa_6", "10,2": "bloque_5", "31,2": "piso_ropa_4", "19,4": "casa_grande_9", "2,11": "mercado_5", "10,9": "pisos_torrejon_5", "29,10": "block_6", "2,18": "bloque_ropa_6", "23,18": "pisos_torrejon_6", "15,22": "obelisco_calado_3"},
		"looks": {"A": "platano", "C": "cipres", "y": "palmera", "d": "farola_fernandina", "H": "coche_rojo", "E": "coche_blanco", "G": "coche_azul", "M": "parada_bus"},
		"wild": [], "night": [], "rare": "", "levels": [0, 0],
	},
	"parque": {
		"tune": "campo", "scene": "campo", "town": "Torrejón de Ardoz",
		"rows": [
			"TTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTT",
			"T,,,,,,,,,C.....,,,,TTTTTTTTwwTTTTTTTTTTTTTT",
			"T,,,,,,,o,......,,,,TTTTTTTTwwTTTTTTTTTTTTTT",
			"T@@@@....P.UUUUU,,,,A.....OAwwTTTTTTTTTTTTTT",
			"T...RRRR...U...U.@@@...,,,,.wwTTTTTTTTTTTTTT",
			"T.bsWBDW.b.UUaUU.@@@...,,,,.wwTTTTTTTTTTTTTT",
			"aaaaaaaaaaaaaaaaaaaa....,,,.wwTTTTTTTTTTTTTT",
			"aaaaaaaaaaaaaaaaaaaa....,,,.wwTTUUUUUUUUUUUT",
			"T..l.o....A.o..o.baa.......OwwUU@x@x@x@x@x@T",
			"T,,,,,,,,..UUUUUU.aao@@so@o@ww@@@x@x@x@x@x@T",
			"TUUUUUU,,,.TTTTTT.aaaaaaaaakkkkaaaaaaaaaaaaT",
			"TUo.o.U,,,.TTTTTT.aaaaaaaaakkkkaaaaaaaaaaaaT",
			"TU....aaa,ATTTTTT@aa.jwwwwwwwww.saaUUUUUUUUT",
			"TUUUUUUUUUUTTTTTT.aa.wwwwwwwwwwwwaaTTTTTTTTT",
			"TTTTTTTTTTjwwwwwwjaa.wwwwwwwwwwwwaaTTTTTTTTT",
			"TTTTTTTTTTwwwwwwwwaabwwwwwwwwwwwwaaTTTTTTTTT",
			"TTTTTTTTTTw@@@@@@waa.wwwwwwwwwwwwaaTTTTTTTTT",
			"TTTTTTTTTTw@@@@@@waa.wwwwwwwwwwwwaa@@@@@@@@T",
			"TTTTTTTTTTjwwwwwwjaaswwwwwwwwwwwwaa@@@@@@@@T",
			"TTTTTTTTT....a...baakkkkkkkkkkkkkkalxxxxxxlT",
			"TTTTTTTTTb...a...baakkkkkkkkkkkkkkaxxxxxxxxT",
			"TTTTTTTTT.oooaooo.aa.wwwwwwwwwwwwaaxxx9xxxxT",
			"TTTTTTTTT....a....aalwwwwwwwwwwwwaaxbxxxxxxT",
			"TTTTTTTTT@@x@x@x@@aa.wwwwwwwwwwwwaa.ob.....T",
			"TTTTTTTTT@@x@x@x@@aa.jwwwwwwwwwwjaa...o@@@@T",
			"TTTTTTTTTUUxxxxxxsaas...o.....@s.aajwww@@@jT",
			"TTTTTTTTTUUA.....vxxxxxxxxxxxlxxxaawwwwwwwwT",
			"TTTTTTTTTUUU@@@@@.xxxxxxxxxxxx@@xaawwwwwwwwT",
			"TU@@aaa@@UUU@@@@@.xxxx@x@x@xxx@@xaawwwwwwwwT",
			"TU@@aaa@@UUvxxxxxvxx@@xx@xx@@lxxxaawwwwwwwwT",
			"ToaaaaaaasUaaaaaaaaaaaaaaaaaaaaaaaawwwwwwwwT",
			"TSaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaajwwwwwwjT",
			"T.A.........A.......................A......T",
			"TTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTT",
		],
		"exits": [{"at": [0, 6], "to": "torrejon_este", "land": [32, 17]}, {"at": [0, 7], "to": "torrejon_este", "land": [32, 18]}],
		"npcs": [
			{"id": "maximo", "at": [5, 30], "actor": "maquetista", "facing": "down", "team": [["vencejin", 16], ["lagarroca", 17], ["callejin", 17], ["torrejin", 19]], "harder": {"team": [["vencejin", 16], ["lagarroca", 17], ["latacol", 17], ["torrejin", 19]], "normal": {"levels": 3}, "hard": {"levels": 4, "ace": -1}}, "stamp": "maqueta", "scene": "maqueta", "needs": ["jardinera", "guarda_parque"]},
			{"id": "jardinera", "at": [18, 23], "actor": "hortelana", "facing": "left", "team": [["aceitun", 16], ["erizal", 16], ["torrejin", 17]], "gives": "bocata"},
			{"id": "guarda_parque", "at": [34, 20], "actor": "revisor", "facing": "left", "team": [["callejin", 16], ["latacol", 17], ["torrejin", 17]], "gives": "tortilla"},
			{"id": "turista_parque", "at": [33, 13], "actor": "abuela", "facing": "left", "name": "abuela_tortilla", "says": "turista_parque"},
			{"id": "nino_parque", "at": [24, 10], "actor": "nino", "facing": "up", "name": "nino", "says": "nino_parque"},
			{"id": "negociante", "at": [37, 21], "actor": "diego", "facing": "down", "deal": "dealer", "until": "deal_held", "back": "deal_freed"},
			{"id": "socio_1", "at": [36, 21], "actor": "joven", "facing": "down", "name": "socio", "until": "deal_held", "back": "deal_freed", "with": {"flag": "deal_freed", "says": "socio_puesto_1"}},
			{"id": "socio_2", "at": [39, 21], "actor": "chaval", "facing": "down", "name": "socio", "until": "deal_held", "back": "deal_freed", "with": {"flag": "deal_freed", "says": "socio_puesto_2"}},
			{"id": "quiosquera", "at": [5, 6], "actor": "tendera", "facing": "down", "shop": ["pipas", "palomitas", "bocata", "cantimplora"]},
			{"id": "patinadora_parque", "at": [9, 8], "actor": "patinadora", "facing": "up", "team": [["callejin", 15], ["antenillo", 15]], "gives": "pipas"},
			{"id": "remero_parque", "at": [20, 17], "actor": "remero", "facing": "left", "team": [["patuco", 16], ["barbillo", 16]], "gives": "bocata"},
			{"id": "corredor_parque", "at": [33, 28], "actor": "corredor", "facing": "up", "team": [["cigona", 16], ["vencejin", 16], ["callejin", 16]], "gives": "cantimplora"},
			{"id": "guia_parque", "at": [30, 29], "actor": "exploradora", "facing": "down", "team": [["lagarroca", 16], ["cardillo", 16]], "gives": "palomitas"},
			{"id": "fotografo_parque", "at": [15, 30], "actor": "viajero", "facing": "up", "team": [["lucerna", 17], ["vencejin", 16]], "gives": "tortilla"},
		],
		"finds": [{"id": "find_parque", "at": [8, 9], "item": "palomitas"}, {"id": "find_parque_hierba", "at": [18, 2], "item": "chupete"},
			{"id": "find_parque_parra", "at": [3, 12], "item": "tortilla", "gives": {"tortilla": 3, "chupete": 2}, "text": "found_parque_parra"},
			{"id": "find_parque_caseta", "at": [13, 4], "item": "cantimplora", "gives": {"cantimplora": 3, "bocata": 2}, "text": "found_parque_caseta"}],
		"obstacles": [
			{"id": "palomas_parque", "at": [10, 31], "kind": "palomas", "elements": ["neutral"], "rank": 0},
			{"id": "parra_parque", "at": [6, 12], "kind": "parra", "elements": ["agua"], "techniques": ["riada", "chapoteo"], "rank": 2},
			{"id": "caseta_parque", "at": [13, 5], "kind": "caseta", "elements": ["rayo", "luz"], "techniques": ["verbenazo", "farolazo"], "rank": 2}],
		"looks": {"9": "mesa_negocios", "S": "copa_piedra"},
		"signs": [{"at": [3, 5], "text": "sign_parque"}, {"at": [38, 21], "text": "sign_negocios"}, {"at": [9, 30], "text": "sign_torre"}, {"at": [20, 25], "text": "sign_atomium"}, {"at": [20, 18], "text": "sign_puente_torre"}, {"at": [32, 12], "text": "sign_muro_parque"}, {"at": [17, 25], "text": "sign_puerta_alcala"}, {"at": [31, 25], "text": "sign_sirenita"}, {"at": [23, 9], "text": "sign_molinos"}],
		"pictures": {"4,4": "quiosco_4"},
		"over": [
			{"foot": [2, 29], "picture": "eiffel"},
			{"foot": [20, 29], "picture": "atomium"},
			{"foot": [22, 18], "picture": "puente_torre"},
			{"foot": [20, 21], "picture": "puente_torre_baranda"},
			{"foot": [32, 9], "picture": "brandeburgo"},
			{"foot": [11, 17], "picture": "belem"},
			{"foot": [9, 24], "picture": "puerta_alcala"},
			{"foot": [20, 9], "picture": "molino"},
			{"foot": [24, 9], "picture": "molino_chico"},
			{"foot": [35, 18], "picture": "puerta_sol"},
			{"foot": [12, 28], "picture": "trevi"},
			{"foot": [37, 29], "picture": "barco_vikingo"},
			{"foot": [27, 9], "picture": "puente_van_gogh"},
			{"foot": [31, 9], "picture": "muro", "centred": true},
			{"foot": [30, 25], "picture": "sirenita", "centred": true},
			{"foot": [17, 12], "picture": "tres_gracias", "centred": true},
			{"foot": [1, 3], "picture": "teatro_griego"},
			{"foot": [17, 5], "picture": "giganta"},
			{"foot": [39, 25], "picture": "cascada"},
			{"foot": [30, 28], "picture": "fuente_europa"},
		],
		"wild": ["torrejin", "vencejin", "aceitun", "cardillo"], "night": ["callejin", "nocturcio"], "rare": "castasca", "levels": [15, 17],
	},
	"casa": {
		"tune": "barrio", "scene": "barrio",
		"rows": [
			"NNNNNNNNNN",
			"NY4Y5YY3YN",
			"NnnnnnnnnN",
			"N6nn2nnndN",
			"NnnnnnnnnN",
			"Nn1nnnnn6N",
			"NnnngnnnnN",
			"NNNNnNNNNN",
		],
		"exits": [{"at": [4, 7], "to": "valleaguado", "land": [4, 4]}],
		"npcs": [],
		"finds": [],
		"signs": [{"at": [4, 1], "text": "sign_tele"}, {"at": [2, 1], "text": "sign_libros"}, {"at": [8, 3], "text": "sign_cama"}, {"at": [6, 1], "text": "sign_balda"}], "pictures": {},
		"trophy": {"picture": "copa_balda", "at": [6, 1]},
		"wild": [], "night": [], "rare": "", "levels": [0, 0],
	},
	"luisin": {
		"tune": "barrio", "scene": "barrio",
		"rows": [
			"NNNNNNNNNNNN",
			"NYGY4Y5Y7YYN",
			"NnnnnnnnnnnN",
			"Nn21nnnnnndN",
			"NnnnnnnnnnnN",
			"Nn9nnnnnnn6N",
			"NnnnngnnnnnN",
			"NNNNNnNNNNNN",
		],
		"exits": [{"at": [5, 7], "to": "casco", "land": [3, 4]}],
		"npcs": [
			{"id": "luisin", "at": [6, 3], "actor": "luisin", "facing": "down",
				"champion": ["campanaria", "acequion", "hornazo", "cardonal", "relampardal", "trasnochon"],
				"champion_after": ["cortadon", "teselonte", "alcarrion", "avutarca", "martinebla", "sietelomas"]},
		],
		"finds": [],
		"signs": [{"at": [8, 1], "text": "sign_vitrina"}, {"at": [4, 1], "text": "sign_figuras"}, {"at": [6, 1], "text": "sign_consola"},
			{"at": [2, 3], "text": "sign_pc"}, {"at": [2, 5], "text": "sign_comics"}, {"at": [10, 3], "text": "sign_peluche"}],
		"pictures": {},
		"looks": {"G": "poster", "4": "figuras", "5": "consola", "7": "vitrina", "2": "pc", "1": "silla", "9": "comics", "d": "cama_peluche"},
		"wild": [], "night": [], "rare": "", "levels": [0, 0],
	},
	"catedral": {
		"tune": "barrio", "scene": "catedral", "town": "Mejorada del Campo",
		"rows": [
			"ZZZZZZZZZZZZ",
			"ZZZVZZZZVZZZ",
			"ZzzzzzzzzzzZ",
			"ZzyzzzzzzyzZ",
			"ZzzzzHzzzzzZ",
			"ZzyzzzzzzyzZ",
			"ZzzzzzmuzzzZ",
			"ZzyzzzzzzyzZ",
			"ZzzzzzzzzzQZ",
			"ZZZZZzzZZZZZ",
		],
		"exits": [{"at": [5, 9], "to": "mejorada", "land": [15, 23]}, {"at": [6, 9], "to": "mejorada", "land": [15, 23]},
			{"at": [10, 8], "to": "cripta", "land": [2, 2]}],
		"npcs": [],
		"finds": [{"id": "find_catedral", "at": [10, 2], "item": "tortilla"}],
		"signs": [{"at": [2, 3], "text": "sign_catedral"}], "pictures": {},
		"wild": ["chatarraca", "latacol", "muellin"], "night": ["nocturcio"], "rare": "lucerna", "levels": [11, 13], "lair": "z", "one_in": 12,
	},
}


## The picture of a thing of `map` that the tiles call `usual`: the map's own for that letter when
## it is drawn, else the usual one.
static func look(map: String, letter: String, usual: String) -> String:
	var own: String = MAPS[map].get("looks", {}).get(letter, "")
	return own if own != "" and ResourceLoader.exists("res://assets/objects/%s.png" % own) else usual


## The champion's team, or the one he keeps at home `after` the Last Stage: every creature at
## CHAMPION_LEVEL, with its strongest techniques picked.
static func champion_team(npc: Dictionary, after := false) -> Array:
	var team: Array = []
	for species: String in npc.get("champion_after" if after else "champion", []):
		var m := LillomonMonster.new(species, CHAMPION_LEVEL)
		m.train()
		team.append(m)
	return team


static func rows(map: String) -> Array:
	return MAPS[map].rows


## The tune that plays on `map`, and the picture of assets/battle behind its fights.
static func tune(map: String) -> String:
	return MAPS[map].tune if MAPS.has(map) else "campo"


## The town `map` lies in: its own `town`, or that of the place its building stands in; "" when
## nothing says it, or when the place's `name` already does.
static func town(map: String, name := "", outside_name := "") -> String:
	var outside := LillomonAtlas.outdoors(map)
	var at := map
	while not MAPS.get(at, {}).has("town") and LillomonAtlas.PLACES.get(at, {}).has("in"):
		at = LillomonAtlas.PLACES[at]["in"]
	var said: String = MAPS.get(at, {}).get("town", outside_name.get_slice(" · ", 0) if outside != map else "")
	return "" if said != "" and name.contains(said) else said


static func scene(map: String) -> String:
	return MAPS[map].scene if MAPS.has(map) else "campo"


## True for a map with no light of its own: only the round a lantern lights is seen.
static func dark(map: String) -> bool:
	return MAPS.has(map) and MAPS[map].get("dark", false)


## True for a map on gypsum: its sand and its earth faces are drawn white.
static func pale(map: String) -> bool:
	return MAPS.has(map) and MAPS[map].get("pale", false)


## True for a map whose water holds something to fish.
static func fished(map: String) -> bool:
	return MAPS.has(map) and not LillomonBestiary.each_once(MAPS[map].get("fish", {}).get("wild", [])).is_empty()


## What a cast into the water of `map` brings at `roll`, `pick` and `luck` (each 0 to 1): {} for
## nothing, else {species, level, rare}. It never stands above `best` - 1.
static func cast(map: String, roll: float, pick: float, luck := 1.0, best := 99) -> Dictionary:
	if not fished(map) or roll >= 1.0 / BITE_ONE_IN:
		return {}
	var fish: Dictionary = MAPS[map].fish
	var around := LillomonBestiary.each_once(fish.wild)
	var which: String = around[mini(int(pick * around.size()), around.size() - 1)]
	var rare: bool = fish.get("rare", "") != "" and luck < 1.0 / RARE_ONE_IN
	if rare:
		which = fish.rare
	var span: int = fish.levels[1] - fish.levels[0] + 1
	var level: int = fish.levels[0] + int(pick * 97.0) % span
	return {"species": which, "level": clampi(level, 2, maxi(2, best - 1)), "rare": rare}


## True for the inside of a building: a map whose top row is a wall of a room.
static func indoors(map: String) -> bool:
	if not MAPS.has(map):
		return false
	var top: String = rows(map)[0]
	return top != "" and Array(top.split("")).all(func(c: String) -> bool: return c in INSIDE_WALLS)


static func size(map: String) -> Vector2i:
	return Vector2i(str(MAPS[map].rows[0]).length(), MAPS[map].rows.size())


## The tile at `at`, "T" outside the map.
static func tile(map: String, at: Vector2i) -> String:
	var s := size(map)
	if at.x < 0 or at.y < 0 or at.x >= s.x or at.y >= s.y:
		return "T"
	return str(MAPS[map].rows[at.y])[at.x]


## The halts the train joins: map -> the panel that sells the ticket there, the square the train
## leaves the player on, and the way they look, at the panel.
const STATIONS := {
	"lago": {"sign": "sign_casa_campo", "at": [12, 21], "look": "up"},
	"villa": {"sign": "sign_estacion_villa", "at": [8, 6], "look": "down"},
	"vicalvaro": {"sign": "sign_estacion_vicalvaro", "at": [22, 25], "look": "up"},
	"casco": {"sign": "sign_central", "at": [16, 20], "look": "up"},
	"estacion": {"sign": "sign_estacion", "at": [6, 8], "look": "up"},
	"torrejon": {"sign": "sign_estacion_torrejon", "at": [31, 28], "look": "up"},
	"garena": {"sign": "sign_garena_apeadero", "at": [29, 5], "look": "up"},
	"alcala": {"sign": "sign_alcala_estacion", "at": [11, 8], "look": "up"},
	"apeadero": {"sign": "sign_apeadero", "at": [12, 9], "look": "up"},
	"azuqueca": {"sign": "sign_estacion_azuqueca", "at": [27, 28], "look": "up"},
	"puente_arabe": {"sign": "sign_estacion_guadalajara", "at": [11, 13], "look": "up"},
}
## The stamp after which the trains run.
const TRAINS_FROM := "yeso"


## True for whoever holds `stamps` when the trains run: the one place that opens them.
static func trains_run(stamps: Array) -> bool:
	return stamps.has(TRAINS_FROM)


## The halt whose panel `sign` is on `map`, "" when it is not one.
static func halt_of(map: String, sign: String) -> String:
	return map if STATIONS.has(map) and STATIONS[map].sign == sign else ""


## The halts a ticket is sold to from `here`: those already walked, as `flags` record them, in the
## order of the line.
static func halts(flags: Dictionary, here: String) -> Array:
	return STATIONS.keys().filter(func(map: String) -> bool: return map != here and flags.get(LillomonAtlas.SEEN + map, false))


## True when a walker can stand on `at`: walkable ground with nobody on it, in sight, and not the
## end of a street that leaves the map without a way out.
static func walkable(map: String, at: Vector2i, away: Array = []) -> bool:
	if tile(map, at) == "D" and not exit_at(map, at).is_empty():
		return true
	if not WALKABLE.contains(tile(map, at)) or closed_way(map, at):
		return false
	# A building's picture rises over the row behind its roof, and the tops of the woods along the
	# bottom of a map over the row behind them: whoever stood there would not be seen.
	var under := tile(map, at + Vector2i.DOWN)
	if under == "R" or (under == "T" and at.y + 2 == size(map).y):
		return false
	return npc_at(map, at, away).is_empty()


## True for ground on the rim of `map` that no exit takes anywhere: a street drawn on past the
## map, for towns the demo does not hold.
static func closed_way(map: String, at: Vector2i) -> bool:
	var s := size(map)
	if at.x != 0 and at.y != 0 and at.x != s.x - 1 and at.y != s.y - 1:
		return false
	if not WALKABLE.contains(tile(map, at)):
		return false
	for e in MAPS[map].exits:
		if Vector2i(e.at[0], e.at[1]) == at:
			return false
	return true


## Whoever stands on `at` for good; somebody walking a beat ("walks", its far end) holds no tile,
## and neither does anybody whose id is in `away`.
static func npc_at(map: String, at: Vector2i, away: Array = []) -> Dictionary:
	for n in MAPS[map].npcs:
		if not n.has("walks") and Vector2i(n.at[0], n.at[1]) == at and not away.has(n.id):
			return n
	return {}


## A leader's strongest creature stands at LEADER_BASE with no stamps held and LEADER_STEP higher for each.
const LEADER_BASE := 11
const LEADER_STEP := 4


## A leader's `team` [[species, level]] for a player with `stamps` stamps, `offset` levels by the
## difficulty: every creature moved by the same levels, its strongest by `ace` more, and grown into
## what it would be by then.
## Levels taken off by the difficulty do not take a form back.
static func leader_team(team: Array, stamps: int, offset := 0, ace := 0) -> Array:
	var top := 0
	for member in team:
		top = maxi(top, int(member[1]))
	var shift := LEADER_BASE + LEADER_STEP * stamps + offset - top
	var out := []
	for member in team:
		var level := clampi(int(member[1]) + shift + (ace if int(member[1]) == top else 0), 1, LillomonMonster.MAX_LEVEL)
		out.append([LillomonBestiary.grown(LillomonBestiary.base_of(member[0]), level - mini(offset, 0)), level])
	return out


## A beaten trainer's `team` for a rematch with a player whose strongest stands at `best`: every
## creature moved by the same levels, so that the strongest is `under` levels below it, and grown into
## what it would be by then; never lower than the first time.
static func rematch_team(team: Array, best: int, under := 1) -> Array:
	var top := 0
	for member in team:
		top = maxi(top, int(member[1]))
	var shift := maxi(0, best - under - top)
	return team.map(func(member: Array) -> Array:
		var level := mini(int(member[1]) + shift, LillomonMonster.MAX_LEVEL)
		return [LillomonBestiary.grown(LillomonBestiary.base_of(member[0]), level), level])


## Everybody who waits for a fight and can be asked for another once beaten, leaders and the champion
## aside: id -> their map, in the order of their ids.
## The fighters of the Last Stage, in the order they are met: the ids of those with `stage`.
static func stage_fighters() -> Array:
	var met := {}
	for map: String in MAPS:
		for n: Dictionary in MAPS[map].npcs:
			if n.has("stage"):
				met[int(n.stage)] = n.id
	var order := met.keys()
	order.sort()
	return order.map(func(step: int) -> String: return met[step])


## What a scout may ask to be shown in a game that knows the maps `known`: element -> the highest
## level its kind is met at in their grass.
static func scouted(known: Array) -> Dictionary:
	var out := {}
	for map: String in known:
		for species: String in residents(map):
			for element: String in LillomonMonster.new(species, 1).elements():
				out[element] = maxi(int(out.get(element, 0)), int(MAPS[map].levels[1]))
	return out


## What the scout asks for on `day` of a game with so many `stamps`: {element, level}, of what
## `scouted` holds; any creature at all when it holds nothing.
static func scout_request(day: int, stamps: int, around: Dictionary) -> Dictionary:
	if around.is_empty():
		return {"element": "", "level": 1}
	var elements := around.keys()
	elements.sort()
	var element: String = elements[posmod(day, elements.size())]
	return {"element": element, "level": mini(SCOUT_LEVEL[0] + SCOUT_LEVEL[1] * stamps, int(around[element]))}


## True when the player of a game with `flags` can be standing on `at`: ground nobody holds in that
## game, or the water of a map that is sailed once they have the boat.
static func stands(map: String, at: Vector2i, flags: Dictionary) -> bool:
	if not MAPS.has(map):
		return false
	var away := _absent(map, flags)
	if tile(map, at) == WATER and sailed(map) and flags.get("has_barca", false):
		return npc_at(map, at, away).is_empty()
	return walkable(map, at, away)


## The ids of those `map` has a place for and who, by `flags`, are not there.
static func _absent(map: String, flags: Dictionary) -> Array:
	return MAPS[map].get("npcs", []).filter(func(who: Dictionary) -> bool: return not present(who, flags)).map(func(who: Dictionary) -> String: return who.id)


## The tile nearest to `at` on `map` where a player holding `stamps` and `flags` can stand and walk out
## from, with whatever still lies or blocks the way there left alone: where a game kept on ground that
## is no longer ground goes on. (-1, -1) when there is none.
static func nearest_free(map: String, at: Vector2i, stamps: Array, flags: Dictionary) -> Vector2i:
	var best := -Vector2i.ONE
	var least := INF
	for here: Vector2i in _open_ground(map, stamps, flags):
		if Vector2(here).distance_squared_to(at) < least:
			best = here
			least = Vector2(here).distance_squared_to(at)
	return best


## The last answer of _open_ground and the game it was for: a kept place asks twice for the same one.
static var _open := {"key": [], "ground": []}


## Every tile of `map` but its ways out, open or shut, that can be walked to from an open one, in the order they are reached.
static func _open_ground(map: String, stamps: Array, flags: Dictionary) -> Array:
	var key := [map, stamps.hash(), flags.hash()]
	if _open.key == key:
		return _open.ground
	var shut := {}
	for o: Dictionary in obstacles(map):
		if not flags.get(OPENED + o.id, false):
			shut[Vector2i(o.at[0], o.at[1])] = true
	for f: Dictionary in finds(map):
		if not flags.get(FOUND + f.id, false):
			shut[Vector2i(f.at[0], f.at[1])] = true
	var away := _absent(map, flags)
	var afloat: bool = flags.get("has_barca", false)
	var seen := {}
	var queue: Array = []
	for exit: Dictionary in MAPS[map].exits:
		if exit_open(exit, stamps, flags):
			var way := Vector2i(exit.at[0], exit.at[1])
			seen[way] = true
			queue.append(way)
	var ground: Array = []
	while not queue.is_empty():
		var here: Vector2i = queue.pop_front()
		if exit_at(map, here).is_empty():
			ground.append(here)
		for side: Vector2i in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
			if not can_step(map, here, here + side, afloat, away):
				continue
			var there := landing(map, here + side)
			if not seen.has(there) and not shut.has(there):
				seen[there] = true
				queue.append(there)
	_open = {"key": key, "ground": ground}
	return ground


## The tiles shut_in has found a way out from, and the map and flags it was for: whoever reaches one gets out.
static var _outs := {"key": [], "from": {}}


## True when a player on `at` of `map` has no way out but through what still blocks it: no game walks in
## there, so one kept there comes from before the map took its shape.
static func shut_in(map: String, at: Vector2i, flags: Dictionary) -> bool:
	if sailed(map) or MAPS[map].get("closed", false):
		return false
	var shut := {}
	for o: Dictionary in obstacles(map):
		if not flags.get(OPENED + o.id, false):
			shut[Vector2i(o.at[0], o.at[1])] = true
	if shut.has(at):
		return true
	var key := [map, flags.hash()]
	if _outs.key != key:
		_outs = {"key": key, "from": {}}
	var away: Array = MAPS[map].npcs.map(func(who: Dictionary) -> String: return who.id)
	var seen := {at: true}
	var queue: Array = [at]
	var stopped := false
	while not queue.is_empty():
		var here: Vector2i = queue.pop_front()
		if _outs.from.has(here) or not exit_at(map, here).is_empty():
			_outs.from[at] = true
			return false
		for side: Vector2i in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
			if shut.has(here + side):
				stopped = true
			elif can_step(map, here, here + side, false, away):
				var there := landing(map, here + side)
				if not seen.has(there):
					seen[there] = true
					queue.append(there)
	return stopped


## True when `who` is on their map in a game with `flags` (see `from`, `until` and `back`).
static func present(who: Dictionary, flags: Dictionary) -> bool:
	if who.has("from") and not flags.get(who.from, false):
		return false
	return not (who.has("until") and flags.get(who.until, false)) or bool(flags.get(who.get("back", ""), false))


static func trainers() -> Dictionary:
	var where := {}
	for map: String in MAPS:
		for n: Dictionary in MAPS[map].npcs:
			if n.has("team") and not n.has("stamp") and not n.get("boss", false) and not n.has("stage") and not n.has("dojo"):
				where[n.id] = map
	var out := {}
	var ids := where.keys()
	ids.sort()
	for id: String in ids:
		out[id] = where[id]
	return out


## The person `id` of `map`, {} for nobody.
static func npc(map: String, id: String) -> Dictionary:
	for n in MAPS[map].npcs:
		if n.id == id:
			return n
	return {}


static func sign_at(map: String, at: Vector2i) -> String:
	for s in MAPS[map].signs:
		if Vector2i(s.at[0], s.at[1]) == at:
			return s.text
	return ""


## True when the way out `exit` is open to whoever holds `stamps`: some ask for one (its `stamp`).
static func exit_open(exit: Dictionary, stamps: Array, flags: Dictionary = {}) -> bool:
	if exit.has("after") and not flags.get("beat_" + str(exit.after), false):
		return false
	if exit.has("flag") and not flags.get(exit.flag, false):
		return false
	return not exit.has("stamp") or stamps.has(exit.stamp)


## The ground of `map` that creatures come out of.
static func lair(map: String) -> String:
	return MAPS[map].get("lair", ",")


## True when a walker on `from` may step toward `to`, the next tile: onto open ground, or down a
## ledge when the ground under it is open (the stride then ends there, see landing). Whoever is
## `afloat` has the boat, and goes on the water of a map that is sailed.
static func can_step(map: String, from: Vector2i, to: Vector2i, afloat := false, away: Array = []) -> bool:
	if tile(map, to) == LEDGE:
		return to - from == Vector2i.DOWN and walkable(map, to + Vector2i.DOWN, away)
	var here := tile(map, from)
	var there := tile(map, to)
	if RAISED.contains(here) != RAISED.contains(there) and here != STAIRS and there != STAIRS \
			and not (RAISED.contains(here) and to - from == Vector2i.DOWN):
		return false
	if afloat and there == WATER and sailed(map):
		return npc_at(map, to, away).is_empty()
	return walkable(map, to, away)


## True for a map whose water the boat goes on.
static func sailed(map: String) -> bool:
	return MAPS.has(map) and MAPS[map].get("boat", false)


## Where a stride from `from` toward `to` ends: `to`, or the tile under a ledge.
static func landing(map: String, to: Vector2i) -> Vector2i:
	return to + Vector2i.DOWN if tile(map, to) == LEDGE else to


## The first trainers of a leader's grade, in the order a player has always been shown them.
const GRADED_FIRST := ["gabriel", "adela", "bruno", "emma", "amaya", "ruben", "arturo"]


## The trainers who fight at a leader's grade: the first of them in their known order wherever
## they stand, then any other in the order the maps give them.
static func graded() -> Array:
	var found: Array = []
	for map: String in MAPS:
		for n: Dictionary in MAPS[map].npcs:
			if n.get("grade", false):
				found.append(n.id)
	var ids: Array = GRADED_FIRST.filter(func(id: String) -> bool: return found.has(id))
	for id: String in found:
		if not ids.has(id):
			ids.append(id)
	return ids


## True for a room with no air (see MAPS).
static func closed(map: String) -> bool:
	return bool(MAPS[map].get("closed", false))


## The things in the way on `map`.
static func obstacles(map: String) -> Array:
	return MAPS[map].get("obstacles", [])


static func finds(map: String) -> Array:
	return MAPS[map].get("finds", [])


## The exit under `at`: {to, land} or {}.
static func exit_at(map: String, at: Vector2i) -> Dictionary:
	for e in MAPS[map].exits:
		if Vector2i(e.at[0], e.at[1]) == at:
			return e
	return {}


static func is_night(hour: int) -> bool:
	return hour >= NIGHT[0] or hour < NIGHT[1]


## The level a legendary is met at, and the flag of the ending, before which its place is only a sign.
const LEGEND_LEVEL := 52
const LEGEND_AFTER := "league_champion"


## The legendary met at the sign `sign` of `map`, {} for none: its `species`, the `rite` its lines
## are named after, the tile it is `shown` on, and what brings it: `night` (the map lit as by
## night), `casts` of the rod, or, with `elements` and `rank` as an obstacle has them, a technique
## that brings the night by day. In its scene it stands `grown` times its size, `turned` to the right if so, drawn as the object `rises` when it has one, with `embers` lit
## at those places (in tiles and parts of one), or the ground shaken (`shakes`) and a `body` (an
## object picture and the tile of its left end) laid along the ground; `starry` puts stars over
## its fight.
static func legend(map: String, sign: String) -> Dictionary:
	for legend: Dictionary in MAPS[map].get("legends", []):
		if legend.sign == sign:
			return legend
	return {}


## Every legendary met on a map, each once, in the order of the maps.
static func legends() -> Array:
	var out: Array = []
	for map: String in MAPS:
		for legend: Dictionary in MAPS[map].get("legends", []):
			if not out.has(legend.species):
				out.append(legend.species)
	return out


## True when `map` is lit and lived in as by night at `hour`: after dark, or always where its
## `sky` says night.
static func night_at(map: String, hour: int) -> bool:
	return is_night(hour) or MAPS[map].get("sky", "") == "night"


## The species that come out of `map`'s tall grass at `hour`, the rare one aside.
static func pool(map: String, hour: int) -> Array:
	var m: Dictionary = MAPS[map]
	return LillomonBestiary.each_once(m.wild + (m.night if night_at(map, hour) else []))


## Every species that lives in the grass of `map`, by day, by night and the rare one, each once.
static func residents(map: String) -> Array:
	return LillomonBestiary.each_once(MAPS[map].wild + MAPS[map].night + ([MAPS[map].rare] if MAPS[map].rare != "" else []))


## Where `species` lives: [{map, when: "" (at any hour), "night" or "rare"}], in the maps' order. One that
## lives in no grass is looked for in the waters: "fish".
static func homes(species: String) -> Array:
	var out: Array = []
	for map: String in MAPS:
		for kind: Array in [["", MAPS[map].wild], ["night", MAPS[map].night], ["rare", [MAPS[map].rare]]]:
			if LillomonBestiary.each_once(kind[1]).has(species):
				out.append({"map": map, "when": kind[0]})
				break
	if out.is_empty():
		for map: String in MAPS:
			var water: Dictionary = MAPS[map].get("fish", {})
			if not water.is_empty() and (water.wild + [water.rare]).has(species):
				out.append({"map": map, "when": "fish"})
	return out


## Every species that lives wild in some map.
static func locals() -> Array:
	var out: Array = []
	for id: String in MAPS:
		for species: String in residents(id):
			if not out.has(species):
				out.append(species)
	return out


## A wild creature for a step on tall grass at `roll`, `pick` and `luck` (each 0 to 1): {} for
## none, else {species, level, rare (true for the map's rare one, which is none while what stands
## in for it already lives in that grass)}. It never stands above `best` - 1, the level under the player's strongest creature.
static func encounter(map: String, at: Vector2i, roll: float, pick: float, hour := 12, best := 99, luck := 1.0) -> Dictionary:
	var m: Dictionary = MAPS[map]
	var around := pool(map, hour)
	if not lair(map).contains(tile(map, at)) or around.is_empty() or roll >= 1.0 / int(m.get("one_in", ENCOUNTER_ONE_IN)):
		return {}
	var which: String = around[mini(int(pick * around.size()), around.size() - 1)]
	var rare: bool = m.rare != "" and luck < 1.0 / RARE_ONE_IN and not around.has(m.rare)
	if rare:
		which = m.rare
	var span: int = m.levels[1] - m.levels[0] + 1
	var level: int = m.levels[0] + int(pick * 97.0) % span
	return {"species": which, "level": clampi(level, 2, maxi(2, best - 1)), "rare": rare}
