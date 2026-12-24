# Lillomon: stamps 4 to 9, the fairground, the league and Luisín's final

Design for the chapters after the first full release (three stamps, 52 creatures). Written to be
built stamp by stamp: each numbered section is whole on its own (maps, people, teams, every line
of text in Spanish and English, creatures, tests). It follows `docs/plans/monster-rpg.md`,
`docs/plans/lillomon-strategy.md`, the four Lillomon lines of `PENDING.md`, the town studies and
the formats of `engine/lillomon/game/` as they stood with stamp 2 built (`maps.gd` with `closed`,
`crossed` and `scene`; 52 species in `bestiary.gd`).

Status of this document, section by section:

| # | Section | Status |
|---|---|---|
| 1 | Overview | done |
| 2 | Stamp 4, Paracuellos de Jarama | done |
| 3 | Stamp 5, Alcalá de Henares | todo |
| 4 | Stamp 6, Los Santos de la Humosa | todo |
| 5 | Stamp 7, Meco | todo |
| 6 | Stamp 8, Rivas-Vaciamadrid | todo |
| 7 | Stamp 9, Vallecas | todo |
| 8 | The fairground at night | todo |
| 9 | The league, the President and Luisín | todo |
| 10 | Open questions and what could not be verified | todo |

<!-- S1 -->
## 1. Overview

### 1.1 Order, leaders and what each stamp gives

Stamps 1 to 3 exist or are being built (Hilaria, Planta, `pano`; Sole, Metal, `chatarra`; Máximo,
Roca, `maqueta`). The six below use six of the seven elements left; the seventh, Oscuridad, is the
fairground's. A leader hands the key item with the stamp, in the same breath as `<id>_lost`.

| Stamp | Town | Stamp id and name (es / en) | Leader, trade | Element | Ace | Key item given (id) | What the item opens |
|---|---|---|---|---|---|---|---|
| 4 | Paracuellos de Jarama | `cantil` · Sello del Cantil / Cliff Stamp | Amparo, retired air-traffic controller | Viento | 23 | Bici (`bici`) | the cycle lane from Torrejón to Alcalá; the ride down the cliff and home over the Viveros bridge |
| 5 | Alcalá de Henares | `claustro` · Sello del Claustro / Cloister Stamp | Fulgencio, beadle of the university (he has every key and turns off every light) | Luz | 27 | Linterna (`linterna`) | the Roman galleries under the town, which come out south of the river |
| 6 | Los Santos de la Humosa | `yeso` · Sello del Yeso / Gypsum Stamp | Casimiro, plasterer | Tierra | 31 | Caña (`cana`) | fishing in river, lagoon and pond; nothing on the main road |
| 7 | Meco | `hogaza` · Sello de la Hogaza / Loaf Stamp | Candela, baker | Fuego | 35 | Barca (`barca`) | the Jarama south of Mejorada, down to Rivas |
| 8 | Rivas-Vaciamadrid | `carrizo` · Sello del Carrizo / Reed Stamp | Reme, keeper of the lagoons | Agua | 39 | Tijeras (`tijeras`) | the overgrown building plots of Valdecarros, the way into Vallecas |
| 9 | Vallecas | `barrio` · Sello del Barrio / Neighbourhood Stamp | Paqui, the neighbourhood's electrician and sound technician | Rayo | 43 | Pulsera (`pulsera`), a wristband for the fair | the gate of the fairground |

The plan lists five key items (bike, rod, boat, lantern, shears) for six stamps, so the ninth
gives the wristband, which is not in the plan. The order above is the one that never doubles back
on foot: Paracuellos is a detour north of Torrejón, Alcalá follows by bike, Los Santos is reached
under the river and over Villalbilla's hills, Meco is across the river from Los Santos' hermitage,
Rivas is a boat ride south of Mejorada (reached by Lejanías from Meco's far station), and Vallecas
is the walk west from Rivas. The plan's wish that the Madrid stamps can be won in any order is not
kept past stamp 3: each key item closes the next road (open question 1).

### 1.2 Map graph

New map ids (43), with the exits between them. `⇄` is a walked exit, `⇒` a ride on Lejanías or a
cable car. Stations of Lejanías (fast travel once seen): `casco`, `estacion`, `torrejon`,
`alcala`, `apeadero` (Meco), `villa` (Vallecas), `lago` (an invented stop, "Casa de Campo").

```
 estacion ⇄ berrocales ⇄ cuesta ⇄ paracuellos ⇄ control              [4]
 (Viveros bridge, opens          ⇅
  with the Cliff Stamp)        avalon
                                 ⇅
        ... torrejon ───────────────⇄ garena ⇄ alcala ⇄ claustro      [5]
        (north needs `maqueta`,                  ⇅  └⇄ isla
         east needs `bici`)                  complutum
                                                 ⇅ (needs `linterna`)
                                             galerias
                                                 ⇅
   cerros ⇄ villalbilla ⇄ carcavas ⇄ lossantos ⇄ yeseria               [6]
                                        ⇅
                                     ermita
                                        ⇅ (needs `yeso`)
   meco ⇄ tahona      meco ⇄ llanos ⇄ apeadero ⇄ galiana ⇄ ermita      [7]

   mejorada ⇄ riosur ⇄ rivas ⇄ observatorio                            [8]
   (south needs `barca`)  ⇅
                       cantiles ⇄ valdecarros (needs `carrizo`; its thicket needs `tijeras`)
                                      ⇅
                    villa ⇄ albufera ⇄ tiopio                          [9]
                              ⇅
                          palomeras
   villa ⇒ lago ⇄ feria ⇄ bruja ⇄ rusa ⇄ noria ⇒ sol                   [fairground]
   (the gate of `feria` needs `pulsera`)
   sol ⇄ sala_1 ⇄ sala_2 ⇄ sala_3 ⇄ sala_4 ⇄ despacho ⇄ reloj          [league]
```

Stamps 2 and 3 leave three guards that this document removes: on Torrejón's Alcalá road, on
Mejorada's south road (`guardia_velilla`) and at the Viveros bridge in `estacion`
(`guardia_puente`).

### 1.3 Levels

The rule of `LillomonMaps.leader_team` stands (ace 11 + 4 × stamps held, the team moved with it),
so the levels below are what a player meets in the written order. Route trainers stand 3 to 5
under the next leader; wild creatures one to three under the trainers.

| Stretch | Wild | Trainers | Helpers | Leader's ace | Rival's best (player's best − 1, about) |
|---|---|---|---|---|---|
| 4 Paracuellos | 15–19 | 18–20 | 20, 21 | 23 | 21 |
| 5 Alcalá | 19–23 | 22–24 | 24, 25 | 27 | 26 |
| 6 Los Santos | 23–27 | 26–28 | 28, 29 | 31 | — |
| 7 Meco | 27–31 | 30–32 | 32, 33 | 35 | 33 |
| 8 Rivas | 31–35 | 34–36 | 36, 37 | 39 | — |
| 9 Vallecas | 35–39 | 38–40 | 40, 41 | 43 | 42 |
| Fairground | 39–43 | 42–45 | — | boss 46 | — |
| League | — | — | — | 46, 47, 47, 48, President 49 | 46 (first fight of the league) |
| Final | — | — | — | Luisín 50 (the cap) | — |
| Home, after | — | — | — | Luisín's six Antiguos at 60 | — |

Technique ranks open at 1, 8 and 26, so obstacles ask rank 1 up to stamp 6 and rank 2 from Meco
on. Last forms come at 30 to 36: from Meco on, wild lists may hold middle forms and trainers last
forms. Each leader is to be simulated with `tools/playthrough.gd` when its team lands; the sixth
came out hardest in the old crude run.

### 1.4 The rival

Izan's fights after the iron bridge. His team is written with `RIVAL` for the starter line that
beats the player's (grown to its level); levels follow the player's best, as today.

| # | Where | When | Team (best = the player's strongest) |
|---|---|---|---|
| 4 | `cuesta`, half-way down the cliff, on a bike of his own | with the Cliff Stamp, before the bridge | RIVAL best−1, trasnochon best−2, vencejín's line best−2, cernillo's line best−3 |
| 5 | `alcala`, under the arcades | on arriving, before the university | RIVAL best−1, trasnochon best−2, vencejet best−2, radiogrillo best−3 |
| 6 | `apeadero`, on the platform, waiting for a train | on arriving from the Cañada | RIVAL best−1, trasnochon best−1, vencejet best−2, radiogrillo best−2, incunablo best−3 |
| 7 | `villa`, at Vallecas' station (his train did come) | on arriving from Valdecarros | RIVAL best−1, trasnochon best−1, vencejet best−1, radiogrillo best−2, incunablo best−2 |
| 8 | `sala_1`, the first fight of the league | — | RIVAL 46, trasnochon 45, vencejet 45, radiogrillo 45, incunablo 44, mangaviento 44 |

He softens as he goes: from "aparta o pelea" to keeping the player's seat on the train. He never
learns to lose well.

### 1.5 The thread: who is waking the old creatures of the Henares

**The answer.** The Community has been boring a tunnel to bring Lejanías into the Puerta del Sol.
The boring machine, christened **La Puntual**, got stuck under the square years ago and has been
turning ever since: nobody can switch it off, because switching it off needs the green form, and
the green form ran out (the clerk of El Casco says so in the first hour of the game:
`funcionario_2`). Its hum travels down the river terraces and wakes, one by one, six creatures that
slept under the Corredor: **los Antiguos**. Nobody is a villain. When the player wins the league,
the President rules that a pass with every stamp on it outranks any form, stamps it once more and
the machine stops. The six are awake for good and do not fit anywhere, so Luisín takes them home:
they are the team he fights with afterwards, at level 60.

One beat a stamp, always the same three pieces: a tremor somebody mentions, a glimpse of the
Antiguo of that ground (it is seen and leaves; it is never fought before Luisín's house), and a
clue that points west.

| Stamp | Antiguo glimpsed | The clue |
|---|---|---|
| 4 | Cortadón, over the cliff at dusk | Amparo's old radar shows something big under the meadows "and it files no flight plan" |
| 5 | Teselonte, in the galleries: a mosaic with a hole the shape of a fish | the archaeologist hears a hum in the stone: "it comes from Madrid, like everything" |
| 6 | Alcarrión, in the gullies | "My grandfather said the hill had an eye. It has opened." |
| 7 | Avutarca, crossing the road to the station | the bread rises by itself when the ground hums |
| 8 | Martinebla, on the lagoon at dawn | Reme has measured it: west-north-west, forty kilometres, under the centre; a works notice names the tunnel |
| 9 | Sietelomas, on the Cerro: one evening there are eight hills | the lights of the neighbourhood dip each time the machine turns |
| Fairground | — | the night watchman has complained of the noise every night for eleven years, on the blue form |
| League | all six, in the square, when the hum stops | the President, the green form, the pass |

### 1.6 Creatures: 52 → 111

The plan's 150 by the ending is not what this document proposes. At 3 images a creature
(0.12 US$) and with the review each batch needs, **eight new creatures a stamp** is what a chapter
can carry with its maps and text: 48 for stamps 4 to 9, 5 for the fairground and the 6 Antiguos,
59 in all, 111 in the game at the ending. The other forty or so are left for the Guadalajara
towns, where the plan already wants "rarer creatures" (open question 2).

| Stretch | New (ids, by line) | Last forms with a signature |
|---|---|---|
| 4 | cernillo → planeon → mangaviento; maletin → extravion; antenillo → radiogrillo; estelilla | 3 |
| 5 | almendrin → garrapinon; legionin → centuron → pretorion; cuartillo → incunablo; llaverin | 3 |
| 6 | raposin → raposal; yesin → cristalejo → rosayeso; espartin → alpargaton; miliarin | 3 |
| 7 | chicharrin → achicharron → caniculon; retrasin → adelanton / paradon / retrason (by temperament); charquin | 4 |
| 8 | ninfilla → libelin → libelulon; juncalin → espadanon; gravilla → graveron; alcionin | 3 |
| 9 | cubillo → barrenon → bocarriega; altavocin → bafleton; garabato → grafiton; atardecin | 3 |
| Fairground | churrin → porrazo; caballitin → tiovivon; escobruja | 2 |
| Antiguos | cortadon, teselonte, alcarrion, avutarca, martinebla, sietelomas | 6 |

- **One-stage creatures have no signature**, as Tortillín has none. If a test asks one of every
  species with no `evolves`, the implementer adds it there; none is designed here.
- **Existing lines do the rest of the work for free.** Every wild list and team below leans on
  grown forms already drawn (Cigoña on Alcalá's towers, Barrizal in the gullies, Vencejet over the
  cliff, Tejagato in Vallecas). Each stamp's section marks them as *reused*.
- **A second forked line** (the station clock of Meco, by temperament) uses the `branches` the
  bestiary already has. Forks by hour or place are not used: they need code.
- Figures follow the totals of the 52 (base about 188, middle 257, last of three 333, last of two
  294, one-stage 210). The Antiguos stand at 372, above any last form.
- Only the 37 technique families and the existing dons are used; each new last form adds its
  signature in the `FAMILIES` format.

**Names.** `python3 scripts/check_names.py` was run from the worktree root on every creature,
signature (Spanish and English), leader, stamp and key-item name of this document: the first run
of 140 names gave one hit (the leader of Rivas was "Rocío", a Golden Sun name; she is now Reme).
The final run is recorded in section 10. The script only knows the genre leader's move names and
Golden Sun's lists, so it says nothing about creature *designs*: each creature below carries a
line, written by hand and from memory, on the well-known creatures it could be confused with.

### 1.7 Field obstacles and field powers

Kinds that exist with stamp 2: `zarza` (fuego, metal), `zanja` (tierra, roca), `compuerta`
(viento, rayo), `bidon` (neutral), `chatarra` (metal, roca), `oscuro` (luz, fuego, rayo). Each new
kind needs four texts (`<kind>_face`, `_hint`, `_strength`, `_opened` with two `%s`) and a picture.

| Stamp | Obstacles on the road (kind: elements, rank) | New kinds | Side reward: a last form's signature used on the map |
|---|---|---|---|
| 4 | `barrera`: rayo, metal, 1 · `compuerta` reused as a windsock winch: viento, rayo, 1 | barrera | Relampardal's Tormentón wakes a dead radio beacon (`baliza`) |
| 5 | `brasero`: fuego, rayo, 1 · `oscuro` in the galleries · `candado`: metal, roca, 1 | brasero, candado | Campanaria's Campanada rings the storks off a roof walk (`nidos`) |
| 6 | `zanja` · `secano`: agua, planta, 1 | secano | Barrizal's Atasco fills a washed-out path with mud (`socavon`) |
| 7 | `rebano` (sheep in the way): agua, planta, 2 · `bandada` (birds on the seed): oscuridad, viento, 2 | rebano, bandada | Hornazo's Hornada fires the village's old bread oven (`horno`) |
| 8 | `compuerta` · `carrizo` (a wall of reeds): metal, planta, 2 | carrizo | Sedalia's Maraña throws a silk line across a gap in the cliff (`cortado`) |
| 9 | `cierre` (a shutter): rayo, metal, 2 · `gato`: oscuridad, agua, 2 | cierre, gato | Bidoncol's Bidonazo flattens a wall of stacked crates (`cajas`) |
| Fairground | `generador`: rayo, fuego, 2 (one a ride) | generador | Trasnochón's Trasnochada slips through the shutter of a closed booth (`caseta`) |

A field power is never on the way to a stamp. It is written in the maps below as an obstacle with
`"technique": "<signature id>"` in place of `elements` and `rank`; stamp 3 will have encoded
Murallón's bank on the iron bridge by the time this is built, and its encoding wins.

### 1.8 What the engine needs that it does not have

Each is small, and each is named where it is first used.

| # | Addition | Format proposed |
|---|---|---|
| E1 | Key items | `LillomonItems.KEYS := ["bici", "linterna", "cana", "barca", "tijeras", "pulsera"]`, held as flags `has_<id>` (no change to the save format); a leader's `"key": "<id>"` gives it with the stamp; text `got_<id>` |
| E2 | Roads closed by an item or by any stamp | an exit's `"item": "<id>"` beside the existing `"stamp"`; texts `road_needs_<stamp or item id>` instead of the one `road_needs_stamp` |
| E3 | Bike | outdoors, walking speed doubles and the hero's sheet changes; nothing else |
| E4 | Lantern | a map's `"dark": true`: entered only through an exit with `"item": "linterna"`; drawn as a circle of light |
| E5 | Rod | a map's `"fish": {"wild": [...], "rare": "", "levels": [a, b]}`; the action button facing `w` casts; one cast in three bites |
| E6 | Boat | a map's `"boat": true`: with `barca`, `w` is walked on (the hero is drawn in the boat); `r` and `j` stay closed |
| E7 | Shears | an obstacle with `"item": "tijeras"` in place of `elements` (kind `maleza`): cut for good, no breath spent |
| E8 | Field powers | an obstacle with `"technique": "<signature>"` (see 1.7) |
| E9 | Glimpses | a map's `"sightings": [{"id", "at", "species", "text"}]`: the first time the player stands within three tiles, the creature is shown, its line is said and it leaves; flag `saw_<id>` |
| E10 | The rival as data | a list `RIVAL_FIGHTS` [{id, map, at, when (a flag or stamp), team}] in place of the two fights written into `main.gd` |
| E11 | Goals as data | each section gives its goals as `key: condition`; `screens.goal_line` walks them in order |
| E12 | Lejanías | `STATIONS := {map: [x, y]}`; the ticket clerk of each offers every station whose `seen_<map>` flag is set |
| E13 | The league | rooms entered in order with no vet between; flag `league_champion` on winning the last; the home champion's list changes with it (section 9) |
| E14 | `STAMPS` in `main.gd` | `["pano", "chatarra", "maqueta", "cantil", "claustro", "yeso", "hogaza", "carrizo", "barrio"]` |

No tile letter is added: every lowercase letter is taken and only E, G, I, J, K, L and the digits
7 to 9 and 0 are free. New ground is drawn with the existing letters and each map's `looks` (a
picture of its own for a letter, as Luisín's room does). Where a section's map uses `looks`, the
pictures it names are in that stamp's art list.

### 1.9 Art list and cost

At 0.04 US$ an image, three images a creature (front, poses sheet, back sheet) and three a leader
(portrait, fight figure, walking sheet). Trainers reuse the drawn figures with new first names.
Retries are budgeted at 40 %.

| Stretch | Creatures | Leader or boss | Antiguo | Backdrop | Props and `looks` | Retries | Images | Cost (US$) |
|---|---|---|---|---|---|---|---|---|
| 4 Paracuellos | 24 | 3 | 3 | 1 | 6 (railing, control desk, radar, windsock, barrier, beacon) | done | 52 | 2.08 |
| 5 Alcalá | 24 | 3 | 3 | 1 | 7 (arcade, stork nest, cloister, brazier, padlock, mosaic, bandstand) | done | 53 | 2.12 |
| 6 Los Santos | 24 | 3 | 3 | 1 | 5 (gypsum face, wash-house, milestone, dry plot, antennas) | done | 50 | 2.00 |
| 7 Meco | 24 | 3 | 3 | 1 | 6 (oven, sheep, flock of birds, halt shelter, dome church, lagoon bed) | done | 52 | 2.08 |
| 8 Rivas | 24 | 3 | 3 | 1 | 5 (hide, reed wall, boat, sluice wheel, cliff) | done | 50 | 2.00 |
| 9 Vallecas | 24 | 3 | 3 | 1 | 6 (hill, shutter, cat, crates, stage, metro mouth) | done | 52 | 2.08 |
| Fairground | 15 | 3 | — | 1 | 10 (gate, carousel, wheel, coaster track, witch train, booth, generator, cable car, lake boat, bulbs) | done | 41 | 1.64 |
| League | — | 12 (President and three councillors) | — | 2 | 4 (clock, kilometre zero, the machine, the green form) | done | 25 | 1.00 |
| **Total** | 159 | 33 | 18 | 9 | 49 | 107 | 375 | **15.00** |

The same list with no retries is 268 images, 10.72 US$.

<!-- S2 -->
## 2. Stamp 4: Paracuellos de Jarama

A detour: north of Torrejón the road climbs to a town on the edge of a cliff, with the meadows of
the Jarama below and aeroplanes taking off opposite. The leader is a retired air-traffic
controller who still talks like the tower. The stamp gives the bike, and the bike gives the
chapter its treat: the ride down the cliff and home to Coslada over the Viveros bridge, which the
guard of the Barrio de la Estación has been keeping "under repair" since the first beta.

Left out, as the plan says: the cemetery and its cross, the air base, any airline or airport mark.
The aeroplane on the roundabout is a generic propeller plane. From the study: the cliff with its
viewpoints, the town with no train, the first air-traffic rooms, the Viveros bridge.

### 2.1 Maps

| Id | Real place | Size | What is on it | Exits |
|---|---|---|---|---|
| `avalon` | the road by El Avalón, north of Torrejón | 26×18 | route: three patches of tall grass, a roundabout with a retired propeller plane, a lane behind a barrier (`barrera`: rayo or metal, rank 1) with a find, 2 trainers | S `torrejon` (its new north exit asks for `maqueta`), N `paracuellos` |
| `paracuellos` | Casco: the square, the viewpoints on the cliff | 30×20 | town: railing and benches over the drop, town hall, shop, vet, the Control Room's door, 1 trainer, the glimpse of Cortadón at the viewpoint | SE `avalon`, door `control`, SW `cuesta` (asks for `cantil`) |
| `control` | invented: a retired control room | 11×9 | Amparo after her two helpers; a radar and a window to read | `paracuellos` |
| `cuesta` | the slope of the cliff | 24×20 | route: four terraces joined by ramps at alternate ends, and banks to drop down (`e`), so the way down is fast and the way up is a zigzag; 2 trainers, Izan; a dead beacon only Tormentón wakes (side reward) | N `paracuellos`, S `berrocales` |
| `berrocales` | Los Berrocales, the Jarama's meadows, the Viveros bridge | 28×16 | route: river on the west with the bridge, a channel with a sluice (`compuerta`: viento or rayo, rank 1) in front of untrodden grass, 2 trainers, a bridge worker | N `cuesta`, W `estacion` (asks for `cantil` from both sides) |

Changes to maps that exist:

- `torrejon` (stamp 3): a north exit to `avalon` `[12, 16]` and `[13, 16]` with `"stamp": "maqueta"`;
  `avalon`'s `land` for it is written `[12, 1]`, `[13, 1]` and must be set to the tiles under that
  exit once Torrejón's map is final.
- `estacion`: `guardia_puente` leaves; its west platform tile becomes
  `{"at": [0, 4], "to": "berrocales", "land": [6, 8], "stamp": "cantil"}`.

All five maps as they go into `MAPS` (checked by script: rows of equal length, only letters of the
legend, everybody on ground that can be stood on, every exit and person reached, exits answered
from the other side):

```gdscript
	"avalon": {
		"rows": [
			"TTTTTTTTTTTTaaTTTTTTTTTTTT",
			"TT.......T..aa.o.........T",
			"T.,,,,,,,...aa...ffffffffT",
			"T.,,,,,,,...aa...f.......T",
			"T.,,,,,,,...aa~~~~~~~~~~.T",
			"T.,,,,,,,...aa...f.......T",
			"T..........saa...ffffffffT",
			"T.........xxxxxx.........T",
			"T..o.....lxxMxxxb...O....T",
			"T.......O.xxxxxx......o.TT",
			"TT....o...xxxxxx.........T",
			"T...........aa...,,,,,,,.T",
			"T.,,,,,,....aa...,,,,,,,.T",
			"T.,,,,,,....aa...,,,,,,,.T",
			"T.,,,,,,.U..aa..T,,,,,,,.T",
			"T.,,,,,,.U..aas..,,,,,,,.T",
			"T...........aa...........T",
			"TTTTTTTTTTTTaaTTTTTTTTTTTT",
		],
		"exits": [{"at": [12, 17], "to": "torrejon", "land": [12, 1]}, {"at": [13, 17], "to": "torrejon", "land": [13, 1]}, {"at": [12, 0], "to": "paracuellos", "land": [22, 18]}, {"at": [13, 0], "to": "paracuellos", "land": [23, 18]}],
		"npcs": [
			{"id": "ciclista_avalon", "at": [11, 13], "actor": "ciclista", "facing": "right", "team": [["vencejin", 18], ["liebarro", 18]], "gives": "cantimplora"},
			{"id": "spotter", "at": [14, 5], "actor": "viajero", "facing": "left", "team": [["antenillo", 18], ["cernillo", 19]], "gives": "palomitas"},
			{"id": "jubilado_avalon", "at": [16, 9], "actor": "jubilado", "facing": "left", "name": "jubilado", "says": "jubilado_avalon"},
		],
		"finds": [{"id": "find_avalon", "at": [22, 4], "item": "tortilla", "gives": {"tortilla": 1, "cantimplora": 2}, "text": "found_avalon"}],
		"obstacles": [{"id": "barrera_avalon", "at": [17, 4], "kind": "barrera", "elements": ["rayo", "metal"], "rank": 1}],
		"signs": [{"at": [14, 15], "text": "sign_avalon"}, {"at": [11, 6], "text": "sign_avion"}], "pictures": {},
		"looks": {"M": "avion_glorieta"},
		"wild": ["cernillo", "antenillo", "liebarro", "vencejin"], "night": ["nocturcio"], "rare": "maletin", "levels": [15, 18],
	},
```

```gdscript
	"paracuellos": {
		"rows": [
			"TTTTTTTTTTTTTTTTTTTTTTTTTTTTTT",
			"T^^f..RRRRRR..RRRRRRR..RRRR..T",
			"T^^f..RRRRRR..RRRRRRR..RRRR..T",
			"T^^f..BWWDWB..BWWDWWB..BWDB..T",
			"T^^f.........X....s........o.T",
			"T^^faaaaaaaaaaaaaaaaaaaaaaaaaT",
			"T^^faaaaaaaaaaaaaaaaaaaaaaaaaT",
			"T^^faa.......................T",
			"T^^fba....lxxxxxxxxxl.......TT",
			"T^^faa.o...xxxxxxxxx..RRRR...T",
			"T^^fsa.....xxxxFxxxx..RRRR...T",
			"T^^faa..v..xxxxxxxxx..BWDB...T",
			"T^^fba.....xxxxxxxxx..aa.....T",
			"T^^faaaaaaaaaaaaaaaaasaa.....T",
			"T^^faa..RRRRR.........aa...U.T",
			"T^^faa..RRRRR...o.....aa...U.T",
			"T^^faa..BWDWB.....v...aa.....T",
			"T^^faaU.......o.......aa..o..T",
			"T^^faa................aa.....T",
			"TTTTaaTTTTTTTTTTTTTTTTaaTTTTTT",
		],
		"exits": [{"at": [17, 3], "to": "control", "land": [5, 7]}, {"at": [22, 19], "to": "avalon", "land": [12, 1]}, {"at": [23, 19], "to": "avalon", "land": [13, 1]}, {"at": [4, 19], "to": "cuesta", "land": [4, 1], "stamp": "cantil"}, {"at": [5, 19], "to": "cuesta", "land": [5, 1], "stamp": "cantil"}],
		"npcs": [
			{"id": "vet_paracuellos", "at": [24, 12], "actor": "veterinaria", "facing": "down", "name": "vet", "vet": true},
			{"id": "tendero_paracuellos", "at": [25, 4], "actor": "tendero", "facing": "down", "name": "tendero", "shop": ["pipas", "palomitas", "chupete", "bocata", "tortilla", "cantimplora"]},
			{"id": "jubilado_mirador", "at": [5, 8], "actor": "jubilado", "facing": "left", "name": "jubilado", "says": "jubilado_mirador"},
			{"id": "nina_aviones", "at": [5, 11], "actor": "nina", "facing": "left", "name": "nina", "says": "nina_aviones"},
			{"id": "vecina_paracuellos", "at": [9, 4], "actor": "vecina", "facing": "down", "name": "vecina", "says": "vecina_paracuellos"},
			{"id": "peregrino_paracuellos", "at": [18, 13], "actor": "peregrino", "facing": "left", "name": "peregrino", "says": "peregrino_paracuellos"},
			{"id": "mirona", "at": [6, 15], "actor": "exploradora", "facing": "left", "team": [["maletin", 19], ["cigona", 20]], "gives": "bocata"},
		],
		"finds": [{"id": "find_paracuellos", "at": [27, 16], "item": "palomitas"}],
		"sightings": [{"id": "cortadon", "at": [5, 9], "species": "cortadon", "text": "saw_cortadon"}],
		"signs": [{"at": [4, 10], "text": "sign_mirador"}, {"at": [21, 13], "text": "sign_paracuellos"}, {"at": [18, 4], "text": "sign_control"}], "pictures": {"6,1": "ayuntamiento_6", "14,1": "control_7", "23,1": "shop_4", "22,9": "vet_4", "8,14": "casa_5"},
		"looks": {"^": "cantil", "f": "barandilla"},
		"wild": [], "night": [], "rare": "", "levels": [0, 0],
	},
```

```gdscript
	"control": {
		"rows": [
			"NNNNNNNNNNN",
			"NY4Y5Y5Y4YN",
			"NnnnnnnnnnN",
			"N6nnnnnnn6N",
			"NnnnnnnnnnN",
			"NnnnnnnnnnN",
			"NnnnngnnnnN",
			"NnnnnnnnnnN",
			"NNNNNnNNNNN",
		],
		"exits": [{"at": [5, 8], "to": "paracuellos", "land": [17, 4]}],
		"npcs": [
			{"id": "amparo", "at": [5, 2], "actor": "amparo", "facing": "down", "team": [["cigona", 20], ["anadon", 21], ["vencejet", 22], ["planeon", 23]], "stamp": "cantil", "key": "bici", "scene": "control", "needs": ["becario", "senalera"]},
			{"id": "becario", "at": [3, 4], "actor": "aprendiz", "facing": "down", "team": [["antenillo", 19], ["planeon", 20]]},
			{"id": "senalera", "at": [7, 4], "actor": "aprendiza", "facing": "down", "team": [["chatarraca", 20], ["vencejin", 21]]},
		],
		"signs": [{"at": [4, 1], "text": "sign_radar"}, {"at": [6, 1], "text": "sign_pista"}], "pictures": {},
		"looks": {"5": "radar", "4": "ventanal", "6": "archivador"},
		"wild": [], "night": [], "rare": "", "levels": [0, 0],
	},
```

```gdscript
	"cuesta": {
		"rows": [
			"TTTTaaTTTTTTTTTTTTTTTTTT",
			"T...aa..,,,,,,....T....T",
			"T...aa.s,,,,,,........OT",
			"TaaaaaaaaaaaaaaaaaaaaaaT",
			"TeeeeeeeeeeeeeeeeeeeaaaT",
			"TOOO..........,,,,,,,..T",
			"T......o......,,,,,,,..T",
			"TOOO..........,,,,,,,..T",
			"TaaaaaaaaaaaaaaaaaaaaaaT",
			"Taaa.eeeeeeeeeeeeeeeeeeT",
			"T.....,,,,,,,,..O......T",
			"T.....,,,,,,,,.......T.T",
			"T.....,,,,,,,,....o....T",
			"TaaaaaaaaaaaaaaaaaaaaaaT",
			"TeeeeeeeeeeeeeeeeeeeaaaT",
			"T.,,,,,,..aa...........T",
			"T.,,,,,,..aa...T.......T",
			"T.,,,,,,..aa..o.....O..T",
			"T.........aa...........T",
			"TTTTTTTTTTaaTTTTTTTTTTTT",
		],
		"exits": [{"at": [4, 0], "to": "paracuellos", "land": [4, 18]}, {"at": [5, 0], "to": "paracuellos", "land": [5, 18]}, {"at": [10, 19], "to": "berrocales", "land": [10, 1]}, {"at": [11, 19], "to": "berrocales", "land": [11, 1]}],
		"npcs": [
			{"id": "corredora_cuesta", "at": [16, 2], "actor": "corredor", "facing": "left", "team": [["cabrasa", 19], ["liebarro", 18]], "gives": "cantimplora"},
			{"id": "ciclista_cuesta", "at": [15, 11], "actor": "ciclista", "facing": "left", "team": [["planeon", 19], ["vencejin", 20]], "gives": "bocata"},
		],
		"finds": [{"id": "find_baliza", "at": [1, 6], "item": "palomitas", "gives": {"palomitas": 3, "tortilla": 2}, "text": "found_baliza"}, {"id": "find_cuesta", "at": [21, 16], "item": "bocata"}],
		"obstacles": [{"id": "baliza_cuesta", "at": [3, 6], "kind": "baliza", "technique": "tormenton"}],
		"signs": [{"at": [7, 2], "text": "sign_cuesta"}], "pictures": {},
		"looks": {"e": "terraplen"},
		"wild": ["cernillo", "vencejin", "chivasco", "antenillo"], "night": ["maletin"], "rare": "estelilla", "levels": [16, 19],
	},
```

```gdscript
	"berrocales": {
		"rows": [
			"TTTTTTTTTTaaTTTTTTTTTTTTTTTT",
			"Twwwwj....aa.....w.........T",
			"Twwwwj.A..aa..A..w.,,,,,,,.T",
			"Twwwwj....aa.....w.,,,,,,,.T",
			"Twwwwj..A.aa.....w.,,,,,,,.T",
			"Twwwwj....aa...A.w.,,,,,,,.T",
			"Twwwwj.A..aa.....w.........T",
			"Twwwwj....aas....w....o....T",
			"kkkkkkaaaaaaaaaaaaaaaaaaaaaT",
			"Twwwwj...........w........TT",
			"Twwwwj.,,,,,,,...w.........T",
			"Twwwwj.,,,,,,o...w..cccccc.T",
			"Twwwwj.,,,,,,,.b.w..cccccc.T",
			"Twwwwj.,,,,,,,...w..cccccc.T",
			"Twwwwj...........w.........T",
			"TTTTTTTTTTTTTTTTTTTTTTTTTTTT",
		],
		"exits": [{"at": [10, 0], "to": "cuesta", "land": [10, 18]}, {"at": [11, 0], "to": "cuesta", "land": [11, 18]}, {"at": [0, 8], "to": "estacion", "land": [1, 4], "stamp": "cantil"}],
		"npcs": [
			{"id": "pescador_jarama", "at": [6, 11], "actor": "pescador", "facing": "left", "team": [["barbazo", 19], ["patuco", 20]], "gives": "cantimplora"},
			{"id": "hortelano_berrocales", "at": [21, 9], "actor": "hortelana", "facing": "left", "team": [["aceitun", 19], ["erizal", 20], ["muellin", 20]], "gives": "tortilla"},
			{"id": "obrero_puente", "at": [7, 7], "actor": "obrero", "facing": "left"},
		],
		"finds": [{"id": "find_berrocales", "at": [24, 3], "item": "palomitas"}],
		"obstacles": [{"id": "compuerta_berrocales", "at": [17, 8], "kind": "compuerta", "elements": ["viento", "rayo"], "rank": 1}],
		"signs": [{"at": [12, 7], "text": "sign_viveros"}], "pictures": {},
		"wild": ["patuco", "liebarro", "aceitun", "antenillo"], "night": ["maletin", "nocturcio"], "rare": "lucerna", "levels": [16, 19],
	},
```

`key`, `technique`, `sightings` and `looks` are additions E1, E8, E9 and the existing `looks`.
`"scene": "control"` is the fight's backdrop, as Sole's `"scene": "catedral"`.

### 2.2 Story beats

1. Máximo's `maximo_after` (stamp 3) is left as it is; the guard on Torrejón's Alcalá road now says
   the cycle lane is for bikes only (`road_needs_bici`), and the town's north road opens with the
   Model Stamp. Goal: `goal_paracuellos`.
2. El Avalón: a cyclist complains that it is uphill both ways; a plane spotter has four thousand
   registrations and no life.
3. Paracuellos: nobody misses the train. At the viewpoint, the first time the player stands by the
   sign, **Cortadón** rises from the cliff and is gone (`saw_cortadon`). The bench trembled the
   other evening, says the pensioner. Goal: `goal_cantil`.
4. The Control Room: the eternal intern, the marshaller, then Amparo, who clears the player "for
   take-off". She stamps the pass and gives the intern's bike. Her radar paints a large slow stain
   under the meadows.
5. The slope opens. Half-way down, Izan, with a bike bought with his own money ("my
   grandmother's"). Goal: `goal_viveros`.
6. Los Berrocales: the Viveros bridge is open at last, one lane, and the worker ties the other lane
   to "the boring machine at Sol": the first naming of the works. Coslada is across it: the map
   closes into a loop and the player is home with a bike. Goal: `goal_alcala` (section 3).

### 2.3 People and teams

Leader levels are written for three stamps held; `leader_team` moves them.

| Id (name) | Actor | Where | Team | Gives |
|---|---|---|---|---|
| `amparo` (Amparo), leader | `amparo` (new art) | `control` | cigona 20, anadon 21, vencejet 22, planeon 23 | stamp `cantil`, key `bici` |
| `becario` (Óscar), helper | `aprendiz` | `control` | antenillo 19, planeon 20 | — |
| `senalera` (Maite), helper | `aprendiza` | `control` | chatarraca 20, vencejin 21 | — |
| `ciclista_avalon` (Rubén) | `ciclista` | `avalon` | vencejin 18, liebarro 18 | cantimplora |
| `spotter` (Goyo) | `viajero` | `avalon` | antenillo 18, cernillo 19 | palomitas |
| `mirona` (Charo) | `exploradora` | `paracuellos` | maletin 19, cigona 20 | bocata |
| `corredora_cuesta` (Vero) | `corredor` | `cuesta` | cabrasa 19, liebarro 18 | cantimplora |
| `ciclista_cuesta` (Santi) | `ciclista` | `cuesta` | planeon 19, vencejin 20 | bocata |
| `pescador_jarama` (Anselmo) | `pescador` | `berrocales` | barbazo 19, patuco 20 | cantimplora |
| `hortelano_berrocales` (Juliana) | `hortelana` | `berrocales` | aceitun 19, erizal 20, muellin 20 | tortilla |
| Izan, fight 4 | `rival` | `cuesta` `[12, 6]`, once `cantil` is held | RIVAL best−1, trasnochon best−2, vencejin's line best−2, cernillo's line best−3 | — |

Amparo's plan, for the simulation: Vencejet opens with Fichar's mark where it has one, Anadón
soaks, Planeón is fed the bocata. Rayo and Roca beat her; a Lagarrisco walks through.
*Reused lines*: Cigoña, Anadón, Vencejet, Chatarraca, Cabrasa, Barbazo, Erizal, Muellín.

### 2.4 Creatures (8, and the Antiguo)

For `SPECIES`:

```gdscript
	"cernillo": {"name": "Cernillo", "element": "viento", "don": "tenaz", "hp": 40, "attack": 52, "defence": 38, "speed": 58, "techniques": [["picotazo", 1], ["rafaga", 1], ["fichar", 5], ["pedrada", 11], ["soplido", 16], ["brio", 22], ["parapeto", 28]], "catch": 0.4, "evolves": "planeon", "at": 17},
	"planeon": {"name": "Planeón", "element": "viento", "don": "tenaz", "hp": 56, "attack": 72, "defence": 52, "speed": 77, "techniques": [["picotazo", 1], ["rafaga", 1], ["fichar", 5], ["pedrada", 11], ["soplido", 16], ["brio", 22], ["parapeto", 28]], "catch": 0.4, "evolves": "mangaviento", "at": 33},
	"mangaviento": {"name": "Mangaviento", "element": "viento", "don": "tenaz", "second": "roca", "hp": 76, "attack": 96, "defence": 72, "speed": 89, "techniques": [["picotazo", 1], ["rafaga", 1], ["fichar", 5], ["pedrada", 11], ["soplido", 16], ["brio", 22], ["parapeto", 28]], "catch": 0.4, "evolves": "", "at": 0},
	"maletin": {"name": "Maletín", "element": "oscuridad", "don": "caparazon", "hp": 50, "attack": 44, "defence": 58, "speed": 36, "techniques": [["embestida", 1], ["susto", 1], ["guardia", 5], ["chatarrazo", 12], ["coco", 15], ["acecho", 20], ["limadura", 27]], "catch": 0.35, "evolves": "extravion", "at": 25},
	"extravion": {"name": "Extravión", "element": "oscuridad", "don": "caparazon", "second": "metal", "hp": 80, "attack": 72, "defence": 96, "speed": 46, "techniques": [["embestida", 1], ["susto", 1], ["guardia", 5], ["chatarrazo", 12], ["coco", 15], ["acecho", 20], ["limadura", 27]], "catch": 0.35, "evolves": "", "at": 0},
	"antenillo": {"name": "Antenillo", "element": "rayo", "don": "fuelle", "hp": 38, "attack": 54, "defence": 36, "speed": 60, "techniques": [["mordisco", 1], ["calambre", 1], ["zancadilla", 5], ["chatarrazo", 11], ["descarga", 16], ["amago", 21], ["limadura", 28]], "catch": 0.45, "evolves": "radiogrillo", "at": 22},
	"radiogrillo": {"name": "Radiogrillo", "element": "rayo", "don": "fuelle", "second": "metal", "hp": 62, "attack": 84, "defence": 64, "speed": 84, "techniques": [["mordisco", 1], ["calambre", 1], ["zancadilla", 5], ["chatarrazo", 11], ["descarga", 16], ["amago", 21], ["limadura", 28]], "catch": 0.45, "evolves": "", "at": 0},
	"estelilla": {"name": "Estelilla", "element": "viento", "don": "fuelle", "second": "luz", "hp": 48, "attack": 56, "defence": 44, "speed": 64, "techniques": [["rafaga", 1], ["destello", 1], ["amago", 6], ["soplido", 12], ["clarear", 18], ["contraluz", 24], ["zancadilla", 30]], "catch": 0.2, "evolves": "", "at": 0},
	"cortadon": {"name": "Cortadón", "element": "viento", "don": "tenaz", "second": "roca", "hp": 96, "attack": 98, "defence": 100, "speed": 78, "techniques": [["picotazo", 1], ["rafaga", 1], ["pedrada", 1], ["parapeto", 1], ["soplido", 1], ["brio", 1], ["fichar", 1]], "catch": 0.0, "evolves": "", "at": 0},
```

For `FAMILIES`:

```gdscript
	"cernida": {"es": "Cernida", "en": "Hover Dive", "of": "mangaviento", "element": "viento", "power": [55, 80, 125], "cost": [6, 10, 16],
		"stat": "speed", "by": 1, "on": "self", "chance": [100, 100, 100]},
	"facturazo": {"es": "Facturazo", "en": "Lost Luggage", "of": "extravion", "element": "oscuridad", "power": [55, 80, 140], "cost": [6, 10, 16], "drain": [4, 5, 6]},
	"interferencia": {"es": "Interferencia", "en": "Static Burst", "of": "radiogrillo", "element": "rayo", "power": [55, 80, 130], "cost": [6, 10, 16],
		"state": "asustado", "chance": [50, 60, 70]},
	"despene": {"es": "Despeñe", "en": "Sheer Drop", "of": "cortadon", "element": "roca", "power": [65, 95, 150], "cost": [6, 10, 16],
		"stat": "defence", "by": -1, "on": "foe", "chance": [50, 60, 70]},
```

| Id | Lives | Look, for the art prompt | Checked against |
|---|---|---|---|
| `cernillo` | grass of `avalon`, `cuesta`; later the plains of Meco | A round kestrel chick, rust brown with dark spots, a head too big for it and a short tail of orange and white rings: a windsock just begun. It hangs in the air with its wings out and a worried look. | The genre's small brown route birds and its red-tailed hawk line: ours is read by the windsock tail and never has a crest or a red-and-black coat. |
| `planeon` | — | The same bird grown lean, wings held stiff and flat like a glider's, the ringed tail twice as long and filling with wind. Half-closed, confident eyes. | as above |
| `mangaviento` | — | A big kestrel hovering head-on, the tail a full airfield windsock streaming to one side, the chest in flat bands of ochre and cream like the layers of the cliff, two small holes in each wing. | as above; the rock bands keep it away from the genre's sleek last-form birds. |
| `maletin` | night on `avalon`, `cuesta`, `berrocales` | A small rounded cabin case, navy blue, standing on two wheels as feet. A torn blank label hangs like one ear; the zip is half open into a grin with two eyes shining inside the dark. No brand, no airline tag. | Chest "mimics" of old RPGs and the genre leader's coin chest: ours has wheels, labels and no treasure. |
| `extravion` | — | A large hard trunk covered in blank stickers of many shapes, metal corner guards, four wheels, the handle pulled up like a crest. The zip mouth is wide, a striped sock hanging from it; the eyes inside are calm. | as above |
| `antenillo` | grass of `avalon`, `cuesta`, `berrocales` | A bright green cricket with a big head and two long telescopic aerials for feelers, one bent. One hind leg taps as if keeping time. | The genre's musical cricket: ours carries no instrument, only radio parts. |
| `radiogrillo` | — | A stout dark-green cricket with grey metal plates, feelers ending in small crossed aerials, a round speaker grille on the belly, hind legs planted like a tripod. Small sparks between the feelers. | as above |
| `estelilla` | rare on `cuesta` | A thin streak of white cloud shaped like a comma: a round sleepy face at the front, the tail drawn out to nothing. Its underside glows pink and gold as at sunset. | The genre's cloud and cotton creatures are puffs; this one is a line. |
| `cortadon` | glimpsed at `paracuellos`; Luisín's after the league | An enormous vulture seen from below, wings spread without a beat. The body is flat layers of ochre, cream and grey stone, with dark round holes like nest burrows across the chest and gaps in the wing tips where the wind whistles; a pale bald head with a ruff of dry grass, heavy-lidded old eyes. | The genre's bone-wearing vulture and its sleek legendary birds: ours is a piece of cliff, with no bones, flames, ice or lightning. |

### 2.5 Texts

Keys for `WORDS`, Spanish and then English. A line with `%s` or `%d` takes the same values as its
namesakes in the game.

```gdscript
	# es
	"map_avalon": "Camino de El Avalón", "map_paracuellos": "Paracuellos de Jarama", "map_control": "Sala de Control",
	"map_cuesta": "Cuesta del Cantil", "map_berrocales": "Los Berrocales · Vega del Jarama",
	"stamp_cantil": "Sello del Cantil", "item_bici": "Bici",
	"name_amparo": "Amparo", "name_becario": "Óscar", "name_senalera": "Maite", "name_ciclista_avalon": "Rubén", "name_spotter": "Goyo",
	"name_mirona": "Charo", "name_corredora_cuesta": "Vero", "name_ciclista_cuesta": "Santi", "name_pescador_jarama": "Anselmo",
	"name_hortelano_berrocales": "Juliana", "name_obrero_puente": "Obrero",
	"goal_paracuellos": "Sube a Paracuellos por El Avalón, al norte de Torrejón",
	"goal_cantil": "Gana el Sello del Cantil en la Sala de Control",
	"goal_viveros": "Baja el cantil en bici hasta el puente de Viveros",
	"road_needs_maqueta": "CAMINO DE EL AVALÓN. Paso solo con el Sello de la Maqueta. A escala 1:1.",
	"road_needs_cantil": "Paso solo con el Sello del Cantil. Órdenes de la torre.",
	"road_needs_bici": "CARRIL BICI A ALCALÁ. Solo bicis. Los peatones, por donde puedan. No pueden.",
	"got_bici": "¡Recibes la bici! Al aire libre irás el doble de rápido. Tiene timbre. Úsalo con responsabilidad.",
	"sign_avalon": "CAMINO DE EL AVALÓN. Paracuellos: todo recto y hacia arriba. Sobre todo hacia arriba.",
	"sign_avion": "Avión de hélice, jubilado. Aterrizó en esta glorieta y ya no encontró la salida.",
	"sign_mirador": "MIRADOR DEL CANTIL. A sus pies, la vega del Jarama. Enfrente, los aviones. Al fondo, Madrid. No se asome más de lo que ya se ha asomado.",
	"sign_paracuellos": "PARACUELLOS DE JARAMA. Altitud: bastante. Tren: no. Vistas: todas.",
	"sign_control": "SALA DE CONTROL (jubilada). Se atiende por orden de llegada, como a los aviones.",
	"sign_radar": "Un radar viejo. Una raya verde da vueltas. Cada vuelta pinta una mancha grande donde no hay aeropuerto: debajo de la vega.",
	"sign_pista": "Por el ventanal se ven las pistas, al otro lado del río. Hay cola para despegar. Hasta ahí hay cola.",
	"sign_cuesta": "CUESTA DEL CANTIL. Bajada: 2 minutos. Subida: depende de lo que hayas desayunado.",
	"sign_viveros": "PUENTE DE VIVEROS. Coslada, al otro lado. En obras desde [ilegible]. Fin de obra: [ilegible].",
	"barrera_face": "Una barrera bajada corta el paso. ¿Quién la levanta?",
	"barrera_hint": "Una barrera bajada corta el paso. Una técnica de rayo le daría corriente, y una de metal forzaría el cierre.",
	"barrera_strength": "Una barrera bajada corta el paso. A tus lillomon aún les falta fuerza para levantarla.",
	"barrera_opened": "%s usa %s. ¡La barrera se levanta!",
	"baliza_face": "Una radiobaliza apagada, con el cable roído, tapa un hueco entre las rocas. ¿Quién la despierta?",
	"baliza_hint": "Una radiobaliza apagada tapa un hueco entre las rocas. Para despertarla haría falta una tormenta entera: el Tormentón de un Relampardal.",
	"baliza_opened": "%s usa %s. ¡La baliza pita, da tres vueltas y se aparta sola del susto!",
	"found_avalon": "¡En el almacén quedaba el almuerzo de alguien: una tortilla y dos cantimploras! A la mochila. No preguntes de cuándo.",
	"found_baliza": "¡El equipo de emergencia de la baliza: tres de palomitas y dos tortillas! A la mochila. Las palomitas caducaron en 1994. Las tortillas no caducan.",
	"saw_cortadon": ["Una sombra enorme sube del cantil, planea sin mover un ala y se pierde contra el sol.", "Olía a piedra mojada. Los pájaros, por lo general, no huelen a piedra."],
	"ciclista_avalon": ["De Torrejón a Paracuellos todo es cuesta arriba. A la vuelta también. No sé cómo lo hacen.", "¿Vas andando? Qué valor. ¡Un combate, que así descanso!"],
	"ciclista_avalon_lost": ["Pinchazo."],
	"ciclista_avalon_after": ["Arriba hay una señora que da un sello y una bici. La bici yo ya la traía. El sello no hay manera."],
	"ciclista_avalon_after_2": ["Aquí el viento siempre viene de cara. Vayas hacia donde vayas. Está estudiado."],
	"spotter": ["¡Chsss! Estoy apuntando matrículas de aviones. Llevo cuatro mil. Ninguna repetida. Creo.", "¿Combate? Vale, pero rápido, que a y veinte despega uno gordo."],
	"spotter_lost": ["Me lo he perdido. El avión y el combate."],
	"spotter_after": ["Mi Antenillo capta la torre de control. También capta una emisora de coplas. No sabe elegir."],
	"spotter_after_2": ["Detrás de la barrera hay un almacén. Con un calambrazo se levanta. La barrera. El almacén no."],
	"jubilado_avalon": ["Ese avión de la glorieta lleva ahí aparcado desde que yo tenía pelo.", "Es el único de por aquí que no se retrasa: no sale."],
	"jubilado_avalon_2": ["Antes esto era todo campo. Ahora es todo campo con una glorieta."],
	"jubilado_mirador": ["Desde este banco se ve Madrid entero, la sierra y los aviones. Y no hay que hablar con nadie.", "Hasta ahora."],
	"jubilado_mirador_2": ["La otra tarde tembló el banco. El banco, no yo. A mi edad eso se distingue."],
	"jubilado_mirador_3": ["Dicen que algo se despereza debajo de la vega. Lo entiendo: a mí también me cuesta arrancar."],
	"nina_aviones": ["¡Cuarenta y uno, cuarenta y dos…! Cuento aviones. Cuando llegue a mil me compran una bici.", "Voy por cuarenta y dos desde marzo. Es que parpadeo."],
	"nina_aviones_2": ["La señora Amparo sabe cómo se llama cada avión. Yo creo que se los inventa, pero cuela."],
	"vecina_paracuellos": ["Aquí no llega el tren. Tampoco lo echamos de menos: para no llegar ya tenemos el autobús."],
	"vecina_paracuellos_2": ["Paracuellos tiene siete miradores. Cuando no hay nada que hacer, que es siempre, miramos."],
	"vecina_paracuellos_3": ["¿El cuarto sello? En la Sala de Control. Llama antes de entrar: si no, te deja en espera."],
	"peregrino_paracuellos": ["¡Tú otra vez! Me dijeron: «el Camino, todo recto». He subido un cantil.", "Las vistas, eso sí, de catedral."],
	"peregrino_paracuellos_2": ["Desde aquí arriba se ve muchísimo. Santiago no. Pero muchísimo."],
	"mirona": ["Vigilo las maletas que se caen de los aviones. No se cae ninguna, pero el día que caiga, aquí estoy yo.", "Mientras tanto, peleo."],
	"mirona_lost": ["Extraviada. Como mi equipaje."],
	"mirona_after": ["De noche salen Maletines por la cuesta. Nadie los reclama. Yo tampoco: bastante tengo con la mía."],
	"mirona_after_2": ["Un Maletín nunca enseña lo que lleva dentro. Yo creo que ni él lo sabe."],
	"becario": ["Llevo once años de becario en una torre que cerró hace doce. No pregunto. ¡Solicito combate!"],
	"becario_lost": ["Recibido. Fuerte y claro."],
	"becario_after": ["Cuando la jefa dice «mantenga posición», se mantiene posición. Una vez estuve en esa silla hasta el martes."],
	"senalera": ["Yo aparco aviones con dos palas. A ti te aparco con dos lillomon."],
	"senalera_lost": ["Me has dejado en doble fila."],
	"senalera_after": ["Brazos arriba: pasa. Brazos cruzados: para. Brazos en jarras: soy mi madre."],
	"amparo": ["Paracuellos torre, le recibo. Soy Amparo: cuarenta años ordenando aviones desde aquí arriba, y ni uno se me ha chocado.", "¿Quieres el Sello del Cantil? Autorizado a despegar. Aterrizar ya es cosa tuya."],
	"amparo_wait": ["Negativo. Tienes tráfico por delante: mi becario y mi señalera. Cuando despejes, me llamas."],
	"amparo_no": ["Recibido. Queda usted en espera. De esperar yo sé un rato."],
	"amparo_lost": ["Toma de tierra perfecta. En cuarenta años no he dicho esto por la radio: enhorabuena.", "Trae la credencial, que te sello el Cantil. Y llévate la bici del becario: él no va a ningún sitio.", "Cuesta abajo no frenes mucho. Cuesta arriba… cuesta arriba, suerte."],
	"amparo_after": ["Mi radar ya solo pilla la lluvia y los estorninos. Y desde hace unas semanas, otra cosa: algo grande, bajo la vega, despacio.", "No ha presentado plan de vuelo. En mis tiempos eso era de mala educación."],
	"amparo_after_2": ["El quinto sello está en Alcalá. En bici, por el carril de Torrejón, llegas antes que el tren. Tampoco es decir mucho."],
	"corredora_cuesta": ["Subo el cantil corriendo cada mañana. Bajarlo no: bajarlo da miedo."],
	"corredora_cuesta_lost": ["Me falta el aire. Será la altura."],
	"corredora_cuesta_after": ["Si saltas un terraplén no hay vuelta atrás. Como cuando le das a «enviar»."],
	"ciclista_cuesta": ["¡Aparta, que no tengo frenos! Es broma. Lo que no tengo es timbre."],
	"ciclista_cuesta_lost": ["Me bajo y empujo."],
	"ciclista_cuesta_after": ["En bici se llega al puente de Viveros en nada. Lo han abierto, ¿sabes? Un carril. El otro, ya si eso."],
	"ciclista_cuesta_after_2": ["Hay una baliza vieja entre las rocas. Dicen que una tormenta de las buenas la despertaría. Yo la bici no la arrimo."],
	"rival_cuesta": ["¡Eh! Frena. O no frenes, a ver qué pasa.", "Sí, tengo bici. No, no me la ha dado nadie: me la he comprado. Con MI dinero. De mi abuela.", "El cuarto sello lo tengo casi. Me quedé en el becario. ¡Pelea!"],
	"rival_cuesta_no": ["¿No? Pues por aquí no bajas. La cuesta es mía hasta nuevo aviso."],
	"rival_cuesta_lost": ["…Ha sido la cuesta. Mis lillomon pelean mal en cuesta.", "Nos vemos en Alcalá. Voy por el carril bici y pienso llegar el primero. Tú para en los semáforos."],
	"rival_cuesta_won": ["¡Ja! Y en llano te gano igual.", "Sube otra vez, anda. Andando, que es lo tuyo."],
	"pescador_jarama": ["Al Jarama se viene a pensar. A pescar también, pero sobre todo a pensar por qué no pican."],
	"pescador_jarama_lost": ["Hoy tampoco pican."],
	"pescador_jarama_after": ["En Los Santos regalan una caña al que gana el sello. La mía la heredé. Los barbos me conocen: por eso no pican."],
	"hortelano_berrocales": ["¡Quieto ahí! Esas lechugas tienen nombre y apellidos."],
	"hortelano_berrocales_lost": ["Me has pisado el caballón. Y el orgullo."],
	"hortelano_berrocales_after": ["La compuerta del caz se abre con viento o con corriente. Detrás hay hierba que no ha pisado nadie. Yo no cuento: yo riego."],
	"obrero_puente": ["Puente de Viveros: abierto al fin. Un carril. Para peatones. Con sello.", "El otro carril lo abrimos cuando acabe la tuneladora de Sol. O sea."],
	"obrero_puente_2": ["¿Que cuánto llevamos de obra? Yo entré de aprendiz. Me jubilo en marzo."],
	"obrero_puente_3": ["Si notas que tiembla, no es el puente. El puente está perfecto. Es el suelo."],
	"page_cernillo": "Cría de cernícalo que se queda quieta en el aire. Todavía no sabe para qué, pero le sale muy bien.",
	"page_planeon": "Planea horas sin mover un ala. Los controladores lo tienen fichado: nunca pide permiso.",
	"page_mangaviento": "Lleva por cola la manga de viento de un aeródromo. Sabe de dónde sopla antes que el parte.",
	"page_maletin": "Maleta de cabina que nadie reclamó. De noche rueda sola por la cuesta buscando su cinta.",
	"page_extravion": "Facturado a un destino, enviado a otro, entregado en ninguno. Lo que lleva dentro es asunto suyo.",
	"page_antenillo": "Grillo con dos antenas que sintonizan la torre de control. Canta el parte del tiempo, con interferencias.",
	"page_radiogrillo": "Emite en todas las frecuencias a la vez. Los pilotos lo oyen por la radio y le piden que repita.",
	"page_estelilla": "Raya de nube que se le cayó a un avión. Al atardecer se pone rosa y se deja ver, si quiere.",
	"page_cortadon": "Uno de los Antiguos. Durmió dentro del cantil hasta que el suelo empezó a zumbar. Planea sin mover un ala y huele a piedra mojada.",
```

```gdscript
	# en
	"map_avalon": "El Avalón Road", "map_paracuellos": "Paracuellos de Jarama", "map_control": "Control Room",
	"map_cuesta": "Cliff Slope", "map_berrocales": "Los Berrocales · Jarama Meadows",
	"stamp_cantil": "Cliff Stamp", "item_bici": "Bike",
	"name_amparo": "Amparo", "name_becario": "Óscar", "name_senalera": "Maite", "name_ciclista_avalon": "Rubén", "name_spotter": "Goyo",
	"name_mirona": "Charo", "name_corredora_cuesta": "Vero", "name_ciclista_cuesta": "Santi", "name_pescador_jarama": "Anselmo",
	"name_hortelano_berrocales": "Juliana", "name_obrero_puente": "Workman",
	"goal_paracuellos": "Climb to Paracuellos by El Avalón, north of Torrejón",
	"goal_cantil": "Win the Cliff Stamp in the Control Room",
	"goal_viveros": "Ride down the cliff to the Viveros bridge",
	"road_needs_maqueta": "EL AVALÓN ROAD. No way through without the Model Stamp. At a scale of 1:1.",
	"road_needs_cantil": "No way through without the Cliff Stamp. Orders from the tower.",
	"road_needs_bici": "CYCLE LANE TO ALCALÁ. Bikes only. Walkers, wherever they can. They can't.",
	"got_bici": "You get the bike! Outdoors you will go twice as fast. It has a bell. Use it responsibly.",
	"sign_avalon": "EL AVALÓN ROAD. Paracuellos: straight on and up. Mostly up.",
	"sign_avion": "Propeller plane, retired. It landed on this roundabout and never found the exit.",
	"sign_mirador": "CLIFF VIEWPOINT. Below, the meadows of the Jarama. Opposite, the planes. Beyond, Madrid. Do not lean out any further than you already have.",
	"sign_paracuellos": "PARACUELLOS DE JARAMA. Height: plenty. Train: none. Views: all of them.",
	"sign_control": "CONTROL ROOM (retired). Served in order of arrival, like the planes.",
	"sign_radar": "An old radar. A green line goes round. Every turn paints a large stain where there is no airport: under the meadows.",
	"sign_pista": "Through the big window you can see the runways across the river. There is a queue to take off. Even there, a queue.",
	"sign_cuesta": "CLIFF SLOPE. Down: 2 minutes. Up: depends on what you had for breakfast.",
	"sign_viveros": "VIVEROS BRIDGE. Coslada, on the other side. Under repair since [illegible]. Works end: [illegible].",
	"barrera_face": "A lowered barrier blocks the way. Who lifts it?",
	"barrera_hint": "A lowered barrier blocks the way. A lightning technique would power it, and a metal one would force the lock.",
	"barrera_strength": "A lowered barrier blocks the way. Your lillomon are not strong enough to lift it yet.",
	"barrera_opened": "%s uses %s. The barrier goes up!",
	"baliza_face": "A dead radio beacon, its cable gnawed, plugs a gap between the rocks. Who wakes it?",
	"baliza_hint": "A dead radio beacon plugs a gap between the rocks. Waking it would take a whole storm: a Relampardal's Storm Front.",
	"baliza_opened": "%s uses %s. The beacon beeps, spins three times and moves aside by itself in fright!",
	"found_avalon": "Somebody's lunch was still in the store: a tortilla and two canteens! Into the bag. Do not ask from when.",
	"found_baliza": "The beacon's emergency kit: three bags of popcorn and two tortillas! Into the bag. The popcorn went out of date in 1994. Tortilla never does.",
	"saw_cortadon": ["A huge shadow rises from the cliff, glides without a wingbeat and is lost against the sun.", "It smelt of wet stone. Birds, as a rule, do not smell of stone."],
	"ciclista_avalon": ["From Torrejón to Paracuellos it is uphill all the way. On the way back too. I don't know how they do it.", "You're walking? Brave. A fight, then: I could use the rest!"],
	"ciclista_avalon_lost": ["Puncture."],
	"ciclista_avalon_after": ["Up there a lady gives out a stamp and a bike. The bike I brought myself. The stamp is another matter."],
	"ciclista_avalon_after_2": ["Here the wind is always against you. Whichever way you go. It has been studied."],
	"spotter": ["Shhh! I am writing down aeroplane registrations. Four thousand so far. No repeats. I think.", "A fight? Fine, but quick: a big one takes off at twenty past."],
	"spotter_lost": ["I missed it. The plane and the fight."],
	"spotter_after": ["My Antenillo picks up the control tower. It also picks up a station of old ballads. It cannot choose."],
	"spotter_after_2": ["There is a store behind the barrier. A good jolt lifts it. The barrier. Not the store."],
	"jubilado_avalon": ["That plane on the roundabout has been parked there since I had hair.", "It is the only one round here that is never delayed: it never leaves."],
	"jubilado_avalon_2": ["This used to be all fields. Now it is all fields with a roundabout."],
	"jubilado_mirador": ["From this bench you can see all Madrid, the mountains and the planes. And you need not talk to anybody.", "Until now."],
	"jubilado_mirador_2": ["The bench shook the other evening. The bench, not me. At my age you can tell."],
	"jubilado_mirador_3": ["They say something is stretching awake under the meadows. I understand: I am slow to get going too."],
	"nina_aviones": ["Forty-one, forty-two…! I am counting planes. When I get to a thousand they will buy me a bike.", "I have been on forty-two since March. I keep blinking."],
	"nina_aviones_2": ["Mrs Amparo knows what every plane is called. I think she makes them up, but she gets away with it."],
	"vecina_paracuellos": ["The train does not come here. We don't miss it either: for not arriving we already have the bus."],
	"vecina_paracuellos_2": ["Paracuellos has seven viewpoints. When there is nothing to do, which is always, we look."],
	"vecina_paracuellos_3": ["The fourth stamp? In the Control Room. Knock before you go in, or she puts you on hold."],
	"peregrino_paracuellos": ["You again! They told me: “the Way, straight on”. I have climbed a cliff.", "The views, I grant you, are fit for a cathedral."],
	"peregrino_paracuellos_2": ["You can see a great deal from up here. Not Santiago. But a great deal."],
	"mirona": ["I watch for suitcases falling off planes. None ever falls, but the day one does, here I am.", "Meanwhile, I fight."],
	"mirona_lost": ["Lost. Like my luggage."],
	"mirona_after": ["At night Maletines come out on the slope. Nobody claims them. Nor do I: mine is trouble enough."],
	"mirona_after_2": ["A Maletín never shows what it has inside. I doubt it knows itself."],
	"becario": ["Eleven years an intern in a tower that closed twelve years ago. I don't ask. Requesting a fight!"],
	"becario_lost": ["Received. Loud and clear."],
	"becario_after": ["When the boss says “hold position”, you hold position. I once sat in that chair until Tuesday."],
	"senalera": ["I park aeroplanes with two paddles. You I will park with two lillomon."],
	"senalera_lost": ["You have left me double-parked."],
	"senalera_after": ["Arms up: come on. Arms crossed: stop. Hands on hips: I am my mother."],
	"amparo": ["Paracuellos tower, receiving you. I am Amparo: forty years lining up planes from up here, and not one has bumped into another.", "You want the Cliff Stamp? Cleared for take-off. Landing is your own business."],
	"amparo_wait": ["Negative. You have traffic ahead: my intern and my marshaller. Call me when you are clear."],
	"amparo_no": ["Received. You are on hold. I know a thing or two about waiting."],
	"amparo_lost": ["A perfect touchdown. In forty years I never said this on the radio: congratulations.", "Hand me the pass and I will stamp the Cliff on it. And take the intern's bike: he is not going anywhere.", "Downhill, go easy on the brakes. Uphill… uphill, good luck."],
	"amparo_after": ["My radar only picks up rain and starlings these days. And for some weeks, something else: something big, under the meadows, slow.", "It has filed no flight plan. In my day that was bad manners."],
	"amparo_after_2": ["The fifth stamp is in Alcalá. By bike, along the lane from Torrejón, you get there before the train. Which is not saying much."],
	"corredora_cuesta": ["I run up the cliff every morning. Not down: down is scary."],
	"corredora_cuesta_lost": ["I am short of breath. Must be the height."],
	"corredora_cuesta_after": ["Jump off a bank and there is no going back. Like pressing “send”."],
	"ciclista_cuesta": ["Out of the way, I have no brakes! Just joking. What I haven't got is a bell."],
	"ciclista_cuesta_lost": ["I will get off and push."],
	"ciclista_cuesta_after": ["By bike the Viveros bridge is no distance. They opened it, you know. One lane. The other, some day."],
	"ciclista_cuesta_after_2": ["There is an old beacon among the rocks. They say a proper storm would wake it. I am keeping my bike well away."],
	"rival_cuesta": ["Hey! Brake. Or don't, and let's see what happens.", "Yes, I have a bike. No, nobody gave it to me: I bought it. With MY money. My grandmother's.", "I nearly have the fourth stamp. I got as far as the intern. Fight!"],
	"rival_cuesta_no": ["No? Then you are not going down this way. The slope is mine until further notice."],
	"rival_cuesta_lost": ["…It was the slope. My lillomon fight badly on a slope.", "See you in Alcalá. I am taking the cycle lane and I mean to get there first. You stop at the lights."],
	"rival_cuesta_won": ["Ha! And I'd beat you on the flat too.", "Up you go again. On foot, as usual."],
	"pescador_jarama": ["You come to the Jarama to think. To fish too, but mostly to think about why they don't bite."],
	"pescador_jarama_lost": ["Not biting today either."],
	"pescador_jarama_after": ["In Los Santos they give a rod to whoever wins the stamp. Mine was handed down. The barbel know me: that is why they don't bite."],
	"hortelano_berrocales": ["Stop right there! Those lettuces have first names and surnames."],
	"hortelano_berrocales_lost": ["You have trodden on my ridge. And on my pride."],
	"hortelano_berrocales_after": ["The sluice on the channel opens with wind or with current. Behind it there is grass nobody has walked on. I don't count: I water."],
	"obrero_puente": ["Viveros bridge: open at last. One lane. For walkers. With a stamp.", "We open the other lane when the boring machine at Sol is done. So there you are."],
	"obrero_puente_2": ["How long have the works been going? I started as an apprentice. I retire in March."],
	"obrero_puente_3": ["If you feel a tremble, it is not the bridge. The bridge is perfect. It is the ground."],
	"page_cernillo": "A kestrel chick that hangs still in the air. It does not yet know what for, but it does it very well.",
	"page_planeon": "It glides for hours without a wingbeat. The controllers have it on file: it never asks for clearance.",
	"page_mangaviento": "It wears an airfield's windsock for a tail. It knows where the wind is from before the forecast does.",
	"page_maletin": "A cabin case nobody claimed. At night it rolls down the slope alone, looking for its carousel.",
	"page_extravion": "Checked in for one place, sent to another, delivered to neither. What is inside is its own business.",
	"page_antenillo": "A cricket whose two aerials tune in to the control tower. It sings the weather report, with interference.",
	"page_radiogrillo": "It broadcasts on every frequency at once. Pilots hear it on the radio and ask it to say again.",
	"page_estelilla": "A streak of cloud that fell off an aeroplane. At dusk it turns pink and lets itself be seen, if it feels like it.",
	"page_cortadon": "One of the Old Ones. It slept inside the cliff until the ground began to hum. It glides without a wingbeat and smells of wet stone.",
```

Lines ending in `_2` and `_3` are what the same person says on being spoken to again, as in the
towns that exist. The vet's and the shopkeeper's lines are the game's own.

### 2.6 Goals

In this order, the first whose condition holds:

| Key | Shown while |
|---|---|
| `goal_paracuellos` | `maqueta` held, `seen_paracuellos` not set |
| `goal_cantil` | `seen_paracuellos` set, `cantil` not held |
| `goal_viveros` | `cantil` held, `seen_berrocales` not set |

### 2.7 Tests to write

- `avalon`, `paracuellos`, `control`, `cuesta` and `berrocales` pass the checks every map passes
  (walked by the existing map tests): equal rows, exits that land on open ground and are answered.
- Torrejón's north exit and the Viveros bridge are closed without their stamp and open with it,
  from both sides of the bridge; `guardia_puente` is gone.
- Amparo waits for `becario` and `senalera`; beating her adds `cantil`, sets `has_bici` and says
  `got_bici`; with three stamps her ace is at 23 and her team is Cigoña, Anadón, Vencejet, Planeón.
- With the bike the hero covers two tiles in the time of one outdoors and one indoors.
- From the top of `cuesta` a walker reaches the bottom exit both by the ramps and by the banks,
  and from the bottom reaches the top only by the ramps; nobody can be locked in.
- `baliza_cuesta` is opened by a Relampardal that knows `tormenton` and by nothing else;
  `barrera_avalon` by rayo or metal at rank 1; `compuerta_berrocales` as the sluice of `lagunas`.
- The sighting at the viewpoint plays once, sets `saw_cortadon` and never starts a fight.
- Izan stands on `cuesta` only between winning `cantil` and his fourth fight; his team holds the
  starter line that beats the player's.
- Every new species can be met or grown (`cernillo`, `maletin`, `antenillo`, `estelilla` wild; the
  rest by level), has a page text in both languages and, for a last form of a line, a signature.
  `cortadon` is exempt from "can be met" until section 9.
- Reference team: a starter at 23 with five caught on the road beats Amparo on normal about three
  times in four; to tune with `tools/playthrough.gd`.

<!-- S3 -->
## 3. Stamp 5: Alcalá de Henares

todo

<!-- S4 -->
## 4. Stamp 6: Los Santos de la Humosa

todo

<!-- S5 -->
## 5. Stamp 7: Meco

todo

<!-- S6 -->
## 6. Stamp 8: Rivas-Vaciamadrid

todo

<!-- S7 -->
## 7. Stamp 9: Vallecas

todo

<!-- S8 -->
## 8. The fairground at night

todo

<!-- S9 -->
## 9. The league, the President and Luisín

todo

<!-- S10 -->
## 10. Open questions and what could not be verified

todo
<!-- END -->
