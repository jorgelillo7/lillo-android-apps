# Lillomon: stamps 4 to 9, the fairground, the Last Stage and Luisín's final

Design for the chapters after the first full release (three stamps, 52 creatures). Written to be
built stamp by stamp: each numbered section is whole on its own (maps, people, teams, every line
of text in Spanish and English, creatures, tests). It follows `docs/plans/monster-rpg.md`,
`docs/plans/lillomon-strategy.md`, the four Lillomon lines of `PENDING.md`, the town studies and
the formats of `engine/lillomon/game/` as they stood with stamp 2 built (`maps.gd` with `closed`,
`crossed` and `scene`; 52 species in `bestiary.gd`).

**What this document is now.** The design the game was built from, kept for its reasoning and for
what is still unbuilt. Everything in sections 2 to 9 is in the game except the road east past Meco's
guard and what follows the cup (section 9). Where this text and the game differ, the game and
`openspec/specs/lillomon/` are right. The known differences:

- **Names**: the journey is the Way of Stamps and its end the Last Stage at the invented Casa de los
  Sellos; this text still says league, leader and president in places.
- **Creatures**: all 122 are drawn and in `game/bestiary.gd`; the `PLANNED` table and the stand-ins
  this text speaks of are gone. The three starter lines were drawn again.
- **Levels and rules**: the cap is 60, a level's cost stops growing at 32, the end of the road stands
  three levels over the figures here (the watchman at 43, the Last Stage from 43 to 47, Luisín at
  50), the legendaries are met at 52 and the Old Ones rest the player after every three. Teams
  changed after measuring; `game/maps.gd` has them.
- **The Big Match, the deals of the park, the scout, the five ways of growing and the Wayfarers** were
  designed after this document; their specs are in `openspec/specs/lillomon/story/spec.md`.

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
is the walk west from Rivas. The stamps are won in one fixed order: each key item opens the next
road (section 10.1, decided).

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
   sol ⇄ sala_1 ⇄ sala_2 ⇄ sala_3 ⇄ sala_4 ⇄ despacho ⇄ reloj          [Last Stage]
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
| Last Stage | — | — | — | 46, 47, 47, 48, President 49 | 46 (first fight of the Last Stage) |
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
| 4 | `cuesta` `[12, 6]`, half-way down the cliff, on a bike of his own | with the Cliff Stamp, on the way down to the bridge | RIVAL best−1, trasnochon best−2, vencejín's line best−2, cernillo's line best−3 |
| 5 | `alcala`, under the arcades | on arriving, before the university | RIVAL best−1, trasnochon best−2, vencejet best−2, radiogrillo best−3 |
| 6 | `apeadero`, on the platform, waiting for a train | on arriving from the Cañada | RIVAL best−1, trasnochon best−1, vencejet best−2, radiogrillo best−2, incunablo best−3 |
| 7 | `villa`, at Vallecas' station (his train did come) | on arriving from Valdecarros | RIVAL best−1, trasnochon best−1, vencejet best−1, radiogrillo best−2, incunablo best−2 |
| 8 | `sala_1`, the first fight of the Last Stage | — | RIVAL 46, trasnochon 45, vencejet 45, radiogrillo 45, incunablo 44, mangaviento 44 |

He softens as he goes: from "aparta o pelea" to keeping the player's seat on the train. He never
learns to lose well.

### 1.5 The thread: who is waking the old creatures of the Henares

**The answer.** The Community has been boring a tunnel to bring Lejanías into the Puerta del Sol.
The boring machine, christened **La Puntual**, got stuck under the square years ago and has been
turning ever since: nobody can switch it off, because switching it off needs the green form, and
the green form ran out (the clerk of El Casco says so in the first hour of the game:
`funcionario_2`). Its hum travels down the river terraces and wakes, one by one, six creatures that
slept under the Corredor: **los Antiguos**. Nobody is a villain. When the player wins the Last Stage,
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
| 8 | Martinebla, on the lagoon at dawn | Reme has measured the rings on the lagoon: north-west, some fifteen kilometres, under the Puerta del Sol; a works notice names the tunnel and its machine |
| 9 | Sietelomas, on the Cerro: one evening there are eight hills | the lights of the neighbourhood dip each time the machine turns |
| Fairground | — | the night watchman has complained of the noise every night for eleven years, on the blue form |
| Last Stage | all six, in the square, when the hum stops | the President, the green form, the pass |

### 1.6 Creatures: 52 → 111

The plan's 150 by the ending is not what this document proposes. At 3 images a creature
(0.12 US$) and with the review each batch needs, **eight new creatures a stamp** is what a chapter
can carry with its maps and text: 48 for stamps 4 to 9, 5 for the fairground and the 6 Antiguos,
59 in all, 111 in the game at the ending. The other forty or so are left for the Guadalajara
towns, where the plan already wants "rarer creatures" (open question 2).

| Stretch | New (ids, by line) | Last forms with a signature |
|---|---|---|
| 4 | cernillo → planeon → mangaviento; maletin → extravion; antenillo → radiogrillo; estelilla | 3 |
| 5 | almendrin → garrapinon; legionin → centuron → pretorion; cuartillo → incunablo; birretin | 3 |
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
| 4 | `barrera`: rayo, metal, 1 · `compuerta` on the meadows' channel: viento, rayo, 1 | barrera | Relampardal's Tormentón wakes a dead radio beacon (`baliza`) |
| 5 | `brasero`: fuego, rayo, 1 · `oscuro` in the galleries · `candado`: metal, roca, 1 | brasero, candado | Campanaria's Campanada rings the storks off a roof walk (`nidos`) |
| 6 | `zanja` · `secano`: agua, planta, 1 | secano | Barrizal's Atasco fills a washed-out path with mud (`socavon`) |
| 7 | `rebano` (sheep in the way): agua, planta, 2 · `bandada` (birds on the seed): oscuridad, viento, 2 | rebano, bandada | Hornazo's Hornada fires the village's old bread oven (`horno`) |
| 8 | `carrizo` (a wall of reeds): metal, planta, 2 | carrizo | Sedalia's Maraña throws a silk line across a gap in the cliff (`cortado`) |
| 9 | `maleza` (cut with the shears, the one obstacle on the road itself) · `cierre` (a shutter): rayo, metal, 2 · `gato`: oscuridad, agua, 2 | maleza, cierre, gato | Bidoncol's Bidonazo flattens a wall of stacked crates (`cajas`) |
| Fairground | `generador`: rayo, fuego, 2 (one a ride) | generador | Trasnochón's Trasnochada slips through the shutter of a closed booth (`tombola`) |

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
| E13 | The Last Stage | rooms entered in order with no vet between; flag `league_champion` on winning the last; the home champion's list changes with it (section 9) |
| E14 | `STAMPS` in `main.gd` | `["pano", "chatarra", "maqueta", "cantil", "claustro", "yeso", "hogaza", "carrizo", "barrio"]` |
| E15 | A trainer who stands in the way | `"steps_aside": [x, y]`: he moves there when beaten (the Sereno, the President) |
| E16 | Maps that are always night | `"sky": "night"` (the fairground): drawn dark and using the night list at any hour |
| E17 | A door that waits for a fight | an exit's `"after": "<npc or rival fight id>"`, text `road_needs_<id>`; an exit's `"stamps": 9` for the Last Stage's door |
| E18 | A creature handed over | an NPC's `"gives_lillomon": [species, level]` with `"after": [trainer ids]` (Cubillo, in Palomeras); optional, see 7.4 |
| E19 | Trainers afloat | on a `"boat"` map an NPC may stand on `w` (the Jarama, the lake) |
| E20 | Records and the cup | optional save keys `league_record`, `antiguos_record`; flag `beat_antiguos`; the cup `copa` as a picture at home; the champion's `"champion_after"` list |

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
| 4 Paracuellos | 24 | 3 | 3 | 1 | 8: avion_glorieta, control_7, cantil, barandilla, radar, ventanal, archivador, terraplen | 16 | 55 | 2.20 |
| 5 Alcalá | 24 | 3 | 3 | 1 | 16: universidad_9, magistral_5, quiosco, soportal, jardin_claustro, pozo, puerta_aula, arco, banco_piedra, columna_romana, mosaico, boca_galeria, mosaico_peces, losa_romana, muro_romano, escalera_piedra | 19 | 66 | 2.64 |
| 6 Los Santos | 24 | 3 | 3 | 1 | 12: pilar_lavadero, yeso_suelo, yeso_talud, yeso_escalon, iglesia_6, yeseria_5, antenas, moldes_yeso, ventana_polvo, sacos_yeso, cubo_llana, ermita_5 | 18 | 61 | 2.44 |
| 7 Meco | 24 | 3 | 3 | 1 | 12: espantapajaros, abrevadero, apeadero_4, laguna_seca, iglesia_cupula_7, tahona_5, boca_horno, estante_pan, sacos_harina, artesa, pala_horno, barca_plegada | 18 | 61 | 2.44 |
| 8 Rivas | 24 | 3 | 3 | 1 | 8: centro_5, observatorio_5, ventanuco, lamina_aves, telescopio, botas_agua, tijeras_podar, cuaderno_campo | 16 | 55 | 2.20 |
| 9 Vallecas | 24 | 3 | 3 | 1 | 6: iglesia_torre_7, bloque_5, bar_5, mercado_5, bafle, tarima | 15 | 52 | 2.08 |
| Fairground | 15 | 3 | — | 1 | 17: quiosco_4, tren_bruja_5, caseta_tiro_5, caseta_churros_5, caseta_tombola_5, tiovivo, suelo_feria, peluches, bruja_carton, caldero, telaranas, via_tren, via_madera, andamio, vagoneta, teleferico_5, noria | 15 | 51 | 2.04 |
| Last Stage | — | 12 (President and three councillors) | — | 2 | 43: casa_reloj_9, ventanilla_5, pozo_obra, farola_sol, valla_obra, adoquin, tapiz, retrato_serio, paraguero, banco_espera, planta_oficina, numero_turno, plano_obra, casco_obra, maqueta_tunel, cono, pala, valla_mini, sello_goma, torre_papel, ventanilla_mini, bandeja_entrada, bandeja_salida, jardinera, cartel_parque, regadera, maceta, banco_parque, papelera, bandera_lisa, globo_terraqueo, perchero, sello_gigante, armario_formularios, mesa_presidente, esfera_reloj, engranaje, pesas, campana, maquinaria, bola_dorada, la_puntual, impreso_verde | 23 | 80 | 3.20 |
| **Total** | 159 | 33 | 18 | 9 | 122 | 140 | 481 | **19.24** |

As drawn: every backdrop of the table exists, and so do nine more that the fights of whole
stretches share or that a leader's own room wanted: `control`, `claustro`, `carcavas`, `yeseria`,
`tahona`, `mirador`, `bar`, `plaza` and `feria`. Each leader fights in front of their own room
(Amparo `control`, Fulgencio `claustro`, Casimiro `yeseria`, Candela `tahona`, Reme `mirador`, the
cousins `bar`). Each backdrop has a floor line (`LillomonBackdrop.FLOORS`): the picture is placed
so that its floor starts behind the far creature's feet on any screen. Los Santos has its church
(`iglesia_6`, whose door leads nowhere) and the path its hermitage (`ermita_5`); the roundabout's
plane, the radar and the control room's runway window have the looks written here. Of the
creatures, `garabato` is drawn as its row says (one thick line of spray paint that never closes
into a ball) and `graveron`, shown as Pedregón, as a walking pond ringed with river cobbles and
not as a stone giant.

The same list with no retries is 341 images, 13.64 US$. The props column names every picture a
map asks for in `pictures` or `looks` that the game does not have yet, counted where first
used. The Last Stage's 43 are six props for each of six rooms and the square: giving the four lower
rooms one shared set saves 18 pictures and their retries (about 1 US$).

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

- `torrejon` (stamp 3): a north exit of two tiles with `"stamp": "maqueta"`, landing in `avalon` at
  `[12, 16]` and `[13, 16]`. `avalon`'s own `land` in Torrejón is written `[12, 1]`, `[13, 1]` and
  must be set to the tiles under that exit once Torrejón's map is final.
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
			{"id": "spotter", "at": [14, 5], "actor": "viajero", "facing": "left", "team": [["antenillo", 18], ["planeon", 19]], "gives": "palomitas"},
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
| `spotter` (Goyo) | `viajero` | `avalon` | antenillo 18, planeon 19 | palomitas |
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
| `cernillo` | grass of `avalon`, `cuesta`; later the plains of Meco | A round falcon chick in pale grey down with a white belly, a hooked beak and a dark cheek stripe, a head too big for it and a short tail of orange and white rings, with the same rings on its wing tips: a windsock just begun. It hangs in the air with its wings out and a worried look. | The genre's small brown route birds and their later forms, its grey and white birds, and its red-tailed hawk line; in this game, Ciguin's white chick: ours is a falcon chick in grey down, read by the orange-and-white windsock rings on its tail and wing tips, a hooked beak and a dark cheek stripe; no crest, no brown, no red-and-black coat. |
| `planeon` | — | The same falcon a step older, compact, hovering with short stiff wings held flat like a glider's: slate grey and white, the windsock tail now a half-filled ringed cone and the wing tips ringed orange and white. | as above; compact and flat-winged, the rings grown on tail and wing tips. |
| `mangaviento` | — | A bigger kestrel hovering with long wings spread up, slate grey and white, orange-and-white bands across each wing, a ringed ruff round its neck and a long ringed windsock tail that opens at its mouth like a real one. | as above; the long wings, the ruff and the open-mouthed windsock tail keep it away from the genre's grey, brown and sleek last-form birds. |
| `maletin` | night on `avalon`, `cuesta`, `berrocales` | A small rounded cabin case, navy blue, standing on two wheels as feet. A torn blank label hangs like one ear; the zip is half open into a grin with two eyes shining inside the dark. No brand, no airline tag. | Chest "mimics" of old RPGs and the genre leader's coin chest: ours has wheels, labels and no treasure. |
| `extravion` | — | A large hard trunk covered in blank stickers of many shapes, metal corner guards, four wheels, the handle pulled up like a crest. The zip mouth is wide, a striped sock hanging from it; the eyes inside are calm. | as above |
| `antenillo` | grass of `avalon`, `cuesta`, `berrocales` | A bright green cricket with a big head and two long telescopic aerials for feelers, one bent. One hind leg taps as if keeping time. | The genre's musical cricket: ours carries no instrument, only radio parts. |
| `radiogrillo` | — | A stout dark-green cricket with grey metal plates, feelers ending in small crossed aerials, a round speaker grille on the belly, hind legs planted like a tripod. Small sparks between the feelers. | as above |
| `estelilla` | rare on `cuesta` | A thin streak of white cloud shaped like a comma: a round sleepy face at the front, the tail drawn out to nothing. Its underside glows pink and gold as at sunset. | The genre's cloud and cotton creatures are puffs; this one is a line. |
| `cortadon` | glimpsed at `paracuellos`; Luisín's after the Last Stage | An enormous vulture seen from below, wings spread without a beat. The body is flat layers of ochre, cream and grey stone, with dark round holes like nest burrows across the chest and gaps in the wing tips where the wind whistles; a pale bald head with a ruff of dry grass, heavy-lidded old eyes. | The genre's bone-wearing vulture and its sleek legendary birds: ours is a piece of cliff, with no bones, flames, ice or lightning. |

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

The biggest town of the game, reached by bike along the lane beside the railway, overtaking a
train that has stopped "for reasons beyond our control". An arcaded main street, storks on every
tower, a university whose leader is not a professor but the beadle: the man with every key, who
turns off the lights. The stamp gives the lantern, and the lantern opens the long dungeon of the
plan: the Roman galleries under the town, which come out south of the Henares, on the hills.

Kept from the study: the arcaded Calle Mayor, the square with its bandstand, the golden stone of
the university, the storks (105 pairs in 2024), sugared almonds and costrada, Complutum with its
fish mosaics, the Isla del Colegio. **Not used**: any statue, character or quotation of the
writer the square is named after (the square's name is on one sign, as a place name: open
question 5); the fair's giant; the convent by name; the 2025 dispute about nests. The inside of
the galleries is invented, as the study says it must be.

### 3.1 Maps

| Id | Real place | Size | What is on it | Exits |
|---|---|---|---|---|
| `garena` | the lane by the railway, past La Garena | 36×13 | route by bike: the tracks behind a fence, almond trees, three patches of grass, 3 trainers (one a passenger off the stopped train) | W `torrejon` (asks for `bici`), E `alcala` |
| `alcala` | Centro: the station, Calle Mayor, Plaza de Cervantes, the university's front | 38×24 | town: Lejanías, shop, vet, arcades, the square with its bandstand, a tower with nests, the university's door, 1 trainer, Izan | W `garena`, door `claustro`, S `complutum`, E `isla` |
| `claustro` | the university's cloister (inside invented) | 13×11 | Fulgencio after his two students; a cold brazier (`brasero`: fuego or rayo, rank 1) in front of a find | `alcala` |
| `complutum` | the Roman town, south-west | 30×18 | route: forum paving, columns, a mosaic, three patches of grass, 2 trainers, the archaeologist, a locked store (`candado`: metal or roca, rank 1), the mouth of the galleries | N `alcala`, down `galerias` (asks for `linterna`) |
| `galerias` | invented: Roman galleries under town and river | 30×22 | the long dungeon, dark: a wide way through, a hall, the mosaic room with the glimpse of Teselonte, two side vaults behind `candado` and `zanja`, 3 trainers, creatures from the floor | up `complutum`, up `cerros` (section 4) |
| `isla` | Isla del Colegio | 24×16 | side trip: the river, a footbridge, poplars, 1 trainer, storks nesting on the plank to the island's tip, which only Campanada moves (side reward); fishing once the rod is held | W `alcala` |

Change to a map that exists: `torrejon`'s Alcalá road loses its guard and gets four exit tiles to
`garena` `[1, 5]` to `[1, 8]` with `"item": "bici"`; `garena`'s `land` in Torrejón is written
`[28, 5]` to `[28, 8]` and is set to Torrejón's real tiles when this is built.

```gdscript
	"garena": {
		"rows": [
			"TTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTT",
			"tttttttttttttttttttttttttttttttttttt",
			"tttttttttttttttttttttttttttttttttttt",
			"TffffffffffffffffffffffffffffffffffT",
			"T....v...l..v......v..s....v....l..T",
			"====================================",
			"------------------------------------",
			"------------------------------------",
			"====================================",
			"T..,,,,,,,,....,,,,,,,....,,,,,,,..T",
			"TT.,,,,,,,,.o..,,,,,,,.b..,,,,,,,.TT",
			"T..,,,,,,,,..O.,,,,,,,..o.,,,,,,,..T",
			"TTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTT",
		],
		"exits": [{"at": [0, 5], "to": "torrejon", "land": [28, 5]}, {"at": [35, 5], "to": "alcala", "land": [1, 8]}, {"at": [0, 6], "to": "torrejon", "land": [28, 6]}, {"at": [35, 6], "to": "alcala", "land": [1, 9]}, {"at": [0, 7], "to": "torrejon", "land": [28, 7]}, {"at": [35, 7], "to": "alcala", "land": [1, 10]}, {"at": [0, 8], "to": "torrejon", "land": [28, 8]}, {"at": [35, 8], "to": "alcala", "land": [1, 11]}],
		"npcs": [
			{"id": "ciclista_garena_1", "at": [8, 6], "actor": "ciclista", "facing": "left", "team": [["vencejet", 22], ["planeon", 22]], "gives": "cantimplora"},
			{"id": "viajero_garena", "at": [16, 4], "actor": "viajero", "facing": "down", "team": [["maletin", 23], ["farolera", 23], ["almendrin", 22]], "gives": "bocata"},
			{"id": "ciclista_garena_2", "at": [26, 7], "actor": "ciclista", "facing": "left", "team": [["barrizal", 22], ["radiogrillo", 23]], "gives": "palomitas"},
		],
		"finds": [{"id": "find_garena", "at": [33, 10], "item": "tortilla"}],
		"signs": [{"at": [22, 4], "text": "sign_garena"}], "pictures": {},
		"wild": ["almendrin", "vencejin", "antenillo", "barrizal"], "night": ["nocturcio", "maletin"], "rare": "cuartillo", "levels": [19, 22],
	},
```

```gdscript
	"alcala": {
		"rows": [
			"TTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTT",
			"tttttttttttttttttttttttttttttttttttttt",
			"tttttttttttttttttttttttttttttttttttttt",
			"TppppppppppppppppppppppppppppppppppppT",
			"T=============s======================T",
			"T.aaRRRR..RRRR..RRRRR.aaRRRRRRRRR.aa.T",
			"T.aaRRRR..RRRR..RRRRR.aaRRRRRRRRR.aa.T",
			"T.aaBWDB..BWDB..BWDWB.aaBWWWDWWWB.aa.T",
			"=====================s====s==========T",
			"=====================================T",
			"=====================================T",
			"=====================================T",
			"T.y.y.y.y.y.y.y.y.y.y.y.y.y.y.y.y.y..T",
			"T....................................T",
			"T..RRRRR.C.lxxxxxxxxxxxxxxxl..RRRRR..T",
			"T..RRRRR....xxxoxxxxxxxoxxx...RRRRR..T",
			"T..BWDWBs...xxxxxxxMxxxxxxx...BWDWB..T",
			"T...........xbxxxxxxxxxxxbx..........T",
			"T........C..xxxoxxxxxxxoxxx........T.T",
			"T....o.....lxxxxxxxxxxxxxxxl.C..o....T",
			"T.T....UU.........as.................T",
			"T.................aaaaaaaaaaaaaaaaaaaa",
			"T.................aa.................T",
			"TTTTTTTTTTTTTTTTTTaaTTTTTTTTTTTTTTTTTT",
		],
		"exits": [{"at": [28, 7], "to": "claustro", "land": [6, 9]}, {"at": [0, 8], "to": "garena", "land": [34, 5]}, {"at": [0, 9], "to": "garena", "land": [34, 6]}, {"at": [0, 10], "to": "garena", "land": [34, 7]}, {"at": [0, 11], "to": "garena", "land": [34, 8]}, {"at": [18, 23], "to": "complutum", "land": [14, 1]}, {"at": [19, 23], "to": "complutum", "land": [15, 1]}, {"at": [37, 21], "to": "isla", "land": [1, 8]}],
		"npcs": [
			{"id": "taquillera_alcala", "at": [8, 4], "actor": "tendera", "facing": "up", "name": "taquillera", "says": "taquillera_alcala", "station": true},
			{"id": "tendero_alcala", "at": [6, 8], "actor": "tendero2", "facing": "down", "name": "tendero", "shop": ["pipas", "palomitas", "chupete", "bocata", "tortilla", "cantimplora"]},
			{"id": "vet_alcala", "at": [12, 8], "actor": "vet", "facing": "down", "name": "vet", "vet": true},
			{"id": "turista", "at": [5, 17], "actor": "viajero", "facing": "up"},
			{"id": "estudiante", "at": [14, 13], "actor": "chavala", "facing": "down", "team": [["cuartillo", 22], ["almendrin", 23]], "gives": "palomitas"},
			{"id": "confitera", "at": [31, 17], "actor": "tendera", "facing": "down"},
			{"id": "jubilado_alcala", "at": [14, 17], "actor": "abuelo", "facing": "left", "name": "jubilado", "says": "jubilado_alcala"},
			{"id": "nino_ciguenas", "at": [8, 17], "actor": "nino", "facing": "left", "name": "nino", "says": "nino_ciguenas"},
		],
		"finds": [{"id": "find_alcala", "at": [35, 13], "item": "palomitas"}],
		"signs": [{"at": [14, 4], "text": "sign_alcala_estacion"}, {"at": [21, 8], "text": "sign_calle_mayor"}, {"at": [19, 20], "text": "sign_cervantes"}, {"at": [26, 8], "text": "sign_universidad"}, {"at": [8, 16], "text": "sign_magistral"}], "pictures": {"4,5": "shop_4", "10,5": "vet_4", "16,5": "casa_5", "24,5": "universidad_9", "3,14": "magistral_5", "30,14": "casa_5"},
		"looks": {"M": "quiosco", "y": "soportal"},
		"wild": [], "night": [], "rare": "", "levels": [0, 0],
	},
```

```gdscript
	"claustro": {
		"rows": [
			"NNNNNNNNNNNNN",
			"NY4YYY5YYY4YN",
			"NnnnnnnnnnNnN",
			"NnnnnnnnnnNnN",
			"NnnngggggnNnN",
			"Nnnngg6ggnnnN",
			"NnnngggggnnnN",
			"NnnnnnnnnnnnN",
			"N1nnnnnnnnnnN",
			"NnnnnnnnnnnnN",
			"NNNNNNnNNNNNN",
		],
		"exits": [{"at": [6, 10], "to": "alcala", "land": [28, 8]}],
		"npcs": [
			{"id": "fulgencio", "at": [6, 2], "actor": "fulgencio", "facing": "down", "team": [["estelilla", 24], ["farolera", 25], ["birretin", 26], ["incunablo", 27]], "stamp": "claustro", "key": "linterna", "scene": "claustro", "needs": ["opositor", "doctoranda"]},
			{"id": "opositor", "at": [3, 5], "actor": "aprendiz", "facing": "right", "team": [["cuartillo", 23], ["farolera", 24]]},
			{"id": "doctoranda", "at": [9, 6], "actor": "aprendiza", "facing": "left", "team": [["birretin", 24], ["cuartillo", 25]]},
		],
		"finds": [{"id": "find_claustro", "at": [11, 2], "item": "bocata", "gives": {"bocata": 2, "tortilla": 1}, "text": "found_claustro"}],
		"obstacles": [{"id": "brasero_claustro", "at": [11, 5], "kind": "brasero", "elements": ["fuego", "rayo"], "rank": 1}],
		"signs": [{"at": [8, 1], "text": "sign_aula"}], "pictures": {},
		"looks": {"g": "jardin_claustro", "6": "pozo", "5": "puerta_aula", "4": "arco", "1": "banco_piedra"},
		"wild": [], "night": [], "rare": "", "levels": [0, 0],
	},
```

```gdscript
	"complutum": {
		"rows": [
			"TTTTTTTTTTTTTTaaTTTTTTTTTTTTTT",
			"T.............aa......fffffffT",
			"T.,,,,,,,,....aaO.....f......T",
			"T.,,,,,,,,....aa.~~~~~a......T",
			"T.,,,,,,,,....aa......f......T",
			"T............saa......fffffffT",
			"T..y....yxxyxxyxxyxxyx.......T",
			"T....O..xxxxxxxxxxxxxx.....T.T",
			"T.......xxxqqqqxxxxxxx..O....T",
			"T...O...xxxqqqqxxxxxxx.......T",
			"T.......xxxxxxxxxxxxxx...y...T",
			"T.............aa.............T",
			"T.,,,,,,,.....aa....,,,,,,,,.T",
			"T.,,,,,,,...v.aa....,,,,,,,,.T",
			"T.,,,,,,,.....aav...,,,,,,,,.T",
			"T.,,,,,,,....OQO....,,,,,,,,.T",
			"T.............O..............T",
			"TTTTTTTTTTTTTTTTTTTTTTTTTTTTTT",
		],
		"exits": [{"at": [14, 0], "to": "alcala", "land": [18, 22]}, {"at": [15, 0], "to": "alcala", "land": [19, 22]}, {"at": [14, 15], "to": "galerias", "land": [3, 2], "item": "linterna"}],
		"npcs": [
			{"id": "arqueologa", "at": [15, 13], "actor": "exploradora", "facing": "left"},
			{"id": "excavador", "at": [10, 7], "actor": "obrero", "facing": "right", "team": [["legionin", 22], ["lagarrisco", 23]], "gives": "cantimplora"},
			{"id": "guia", "at": [19, 9], "actor": "joven", "facing": "left", "team": [["cuartillo", 23], ["cigona", 23], ["almendrin", 23]], "gives": "bocata"},
		],
		"finds": [{"id": "find_complutum", "at": [26, 3], "item": "cantimplora", "gives": {"cantimplora": 3, "chupete": 1}, "text": "found_complutum"}],
		"obstacles": [{"id": "candado_complutum", "at": [22, 3], "kind": "candado", "elements": ["metal", "roca"], "rank": 1}],
		"signs": [{"at": [13, 5], "text": "sign_complutum"}], "pictures": {},
		"looks": {"y": "columna_romana", "q": "mosaico", "Q": "boca_galeria"},
		"wild": ["legionin", "almendrin", "callejin", "lucerna"], "night": ["nocturcio"], "rare": "castasca", "levels": [20, 23],
	},
```

```gdscript
	"galerias": {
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
			"ZZZZzZZZZZZZZzzzzzZZzzZZZZZZZZ",
			"ZZZZzZZZzZZZZzzyzzZZzzZZZZZZZZ",
			"ZZZZzZZZzZZZZzzzzzZZzzZZZZZZZZ",
			"ZZZZzZZZzZZZZzzzzzZZzzZZZZZZZZ",
			"ZZZZZZZZzZZZZZZzZZZZzzZZZZZZZZ",
			"ZZZZZZZZzzzzzzzzzzzzzzzzzzzzzZ",
			"ZZZZZZZZzzzzzzzzzzzzzzzzzzzzzZ",
			"ZZZZZZZZZZZZZZZZZZZZZZZZZZZzzZ",
			"ZZZZZZZZZZZZZZZZZZZZZZZZZZZQzZ",
			"ZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZ",
			"ZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZ",
		],
		"exits": [{"at": [2, 2], "to": "complutum", "land": [14, 14]}, {"at": [27, 19], "to": "cerros", "land": [3, 2]}],
		"npcs": [
			{"id": "espeleologo", "at": [8, 2], "actor": "exploradora", "facing": "down", "team": [["trasnochon", 23], ["legionin", 23]], "gives": "cantimplora"},
			{"id": "becaria_galerias", "at": [20, 12], "actor": "aprendiza", "facing": "right", "team": [["farolera", 24], ["centuron", 24]], "gives": "palomitas"},
			{"id": "perdido", "at": [14, 13], "actor": "viajero", "facing": "right", "team": [["tejagato", 24], ["bidoncol", 24]], "gives": "tortilla"},
		],
		"finds": [{"id": "find_galerias_1", "at": [4, 14], "item": "palomitas", "gives": {"palomitas": 3, "tortilla": 2}, "text": "found_galerias_1"}, {"id": "find_galerias_2", "at": [8, 12], "item": "cantimplora", "gives": {"cantimplora": 2, "bocata": 1}, "text": "found_galerias_2"}],
		"obstacles": [{"id": "candado_galerias", "at": [4, 11], "kind": "candado", "elements": ["metal", "roca"], "rank": 1}, {"id": "zanja_galerias", "at": [8, 14], "kind": "zanja", "elements": ["tierra", "roca"], "rank": 1}],
		"sightings": [{"id": "teselonte", "at": [24, 4], "species": "teselonte", "text": "saw_teselonte"}],
		"signs": [{"at": [5, 1], "text": "sign_galerias"}, {"at": [25, 1], "text": "sign_mosaico"}], "pictures": {},
		"dark": true,
		"lair": "z",
		"one_in": 10,
		"looks": {"q": "mosaico_peces", "z": "losa_romana", "Z": "muro_romano", "Q": "escalera_piedra"},
		"wild": ["legionin", "callejin", "nocturcio", "farolera"], "night": [], "rare": "birretin", "levels": [21, 24],
	},
```

```gdscript
	"isla": {
		"rows": [
			"TTTTTTTTTTTTTTTTTTTTTTTT",
			"T.....www.........wwwwwT",
			"T.....www.,,,,,,A.wwwwwT",
			"T.....wwwA,,,,,,..wwwwwT",
			"T.....www.,,,,,,..wwwwwT",
			"T.....www.,,,,,,..wwwwwT",
			"T..A..www.........wwwwwT",
			"T.....wwws..A...A.wwwwwT",
			"aaaaaakkkaaaaaaaajwwwwwT",
			"T.....www....b...jwwwwwT",
			"T.....wwwwwkwwwwwwwwwwwT",
			"T.A...www.....wwwwwwwwwT",
			"T...o.wwwA...owwwwwwwwwT",
			"T.....www.....wwwwwwwwwT",
			"T.....www.....wwwwwwwwwT",
			"TTTTTTTTTTTTTTTTTTTTTTTT",
		],
		"exits": [{"at": [0, 8], "to": "alcala", "land": [36, 21]}],
		"npcs": [
			{"id": "pescadora_isla", "at": [16, 9], "actor": "jubilada", "facing": "right", "team": [["anadon", 23], ["barbazo", 23], ["cigona", 24]], "gives": "cantimplora"},
		],
		"finds": [{"id": "find_isla", "at": [11, 13], "item": "tortilla", "gives": {"tortilla": 2, "palomitas": 3}, "text": "found_isla"}],
		"obstacles": [{"id": "nidos_isla", "at": [11, 10], "kind": "nidos", "technique": "campanada"}],
		"signs": [{"at": [9, 7], "text": "sign_isla"}], "pictures": {},
		"fish": {"wild": ["barbazo", "patuco"], "rare": "pinzarro", "levels": [18, 20]},
		"wild": ["cigona", "patuco", "cuartillo"], "night": ["nocturcio"], "rare": "tortillin", "levels": [20, 23],
	},
```

`"station": true` marks the clerk who sells Lejanías tickets (E12); `"dark"` is E4; `"fish"` is E5.
In `galerias` creatures come out of the floor (`lair`), one step in ten.

### 3.2 Story beats

1. The lane: the player overtakes a stopped train. A passenger has got off to stretch his legs,
   two hours ago. The loudspeaker has moved on from "an incident" to "a tremor on the line".
2. Alcalá: under the arcades Izan, who arrived first (the day before yesterday) and cannot get an
   appointment with the beadle. Goal: `goal_claustro`.
3. The square: storks leave the towers at night now; something will not let them sleep.
4. The cloister: the man who has been sitting the same exam for fourteen years, the doctoral
   student of storks, then Fulgencio. He stamps the pass and hands over the lantern of his rounds.
   He hears a hum coming up the pipes, and it is not the boiler: the boiler he turns off himself.
5. Complutum: the archaeologist lets nobody down without a light. With the lantern she does, and
   warns about the mosaic. Goal: `goal_galerias`.
6. The galleries: in the mosaic room six fish swim round a hole the shape of a seventh.
   **Teselonte** swims through the wall and is gone (`saw_teselonte`). A tourist has been lost
   since the guided visit of Tuesday. The way comes out on the hills (section 4).

### 3.3 People and teams

Leader levels are written for four stamps held.

| Id (name) | Actor | Where | Team | Gives |
|---|---|---|---|---|
| `fulgencio` (Fulgencio), leader | `fulgencio` (new art) | `claustro` | estelilla 24, farolera 25, birretin 26, incunablo 27 | stamp `claustro`, key `linterna` |
| `opositor` (Ramón), helper | `aprendiz` | `claustro` | cuartillo 23, farolera 24 | — |
| `doctoranda` (Elvira), helper | `aprendiza` | `claustro` | birretin 24, cuartillo 25 | — |
| `ciclista_garena_1` (Íñigo) | `ciclista` | `garena` | vencejet 22, planeon 22 | cantimplora |
| `viajero_garena` (Fermín) | `viajero` | `garena` | maletin 23, farolera 23, almendrin 22 | bocata |
| `ciclista_garena_2` (Lola) | `ciclista` | `garena` | barrizal 22, radiogrillo 23 | palomitas |
| `estudiante` (Bea) | `chavala` | `alcala` | cuartillo 22, almendrin 23 | palomitas |
| `excavador` (Tomás) | `obrero` | `complutum` | legionin 22, lagarrisco 23 | cantimplora |
| `guia` (Pilar) | `joven` | `complutum` | cuartillo 23, cigona 23, almendrin 23 | bocata |
| `espeleologo` (Quique) | `exploradora` | `galerias` | trasnochon 23, legionin 23 | cantimplora |
| `becaria_galerias` (Noemí) | `aprendiza` | `galerias` | farolera 24, centuron 24 | palomitas |
| `perdido` (Julio) | `viajero` | `galerias` | tejagato 24, bidoncol 24 | tortilla |
| `pescadora_isla` (Rosa) | `jubilada` | `isla` | anadon 23, barbazo 23, cigona 24 | cantimplora |
| Izan, fight 5 | `rival` | `alcala` `[20, 10]`, from arriving until beaten | RIVAL best−1, trasnochon best−2, vencejet best−2, radiogrillo best−3 | — |

Fulgencio's plan: Farolera burns, Birretín dazzles with Contraluz so that nothing lands strong,
Incunablo is fed the bocata. Oscuridad beats him, and the road hands it out: Maletín on the lane
at night, Trasnochón and Callejín in the ruins.
*Reused lines*: Farolera, Vencejet, Barrizal, Lagarrisco, Cigoña, Trasnochón, Tejagato, Bidoncol,
Anadón, Barbazo; wild Cigoña on the island, at last a stork where the storks are.

### 3.4 Creatures (8, and the Antiguo)

```gdscript
	"almendrin": {"name": "Almendrín", "element": "planta", "don": "caparazon", "hp": 46, "attack": 44, "defence": 60, "speed": 38, "techniques": [["embestida", 1], ["pincho", 1], ["guardia", 5], ["ascua", 12], ["enredo", 15], ["chamusquina", 20], ["fogonazo", 27]], "catch": 0.4, "evolves": "garrapinon", "at": 26},
	"garrapinon": {"name": "Garrapiñón", "element": "planta", "don": "caparazon", "second": "fuego", "hp": 74, "attack": 80, "defence": 92, "speed": 48, "techniques": [["embestida", 1], ["pincho", 1], ["guardia", 5], ["ascua", 12], ["enredo", 15], ["chamusquina", 20], ["fogonazo", 27]], "catch": 0.4, "evolves": "", "at": 0},
	"legionin": {"name": "Legionín", "element": "tierra", "don": "tenaz", "hp": 44, "attack": 50, "defence": 56, "speed": 38, "techniques": [["pinza", 1], ["lodazo", 1], ["guardia", 4], ["chatarrazo", 10], ["polvareda", 16], ["brio", 22], ["limadura", 28], ["secarral", 32]], "catch": 0.35, "evolves": "centuron", "at": 24},
	"centuron": {"name": "Centurón", "element": "tierra", "don": "tenaz", "hp": 60, "attack": 68, "defence": 78, "speed": 51, "techniques": [["pinza", 1], ["lodazo", 1], ["guardia", 4], ["chatarrazo", 10], ["polvareda", 16], ["brio", 22], ["limadura", 28], ["secarral", 32]], "catch": 0.35, "evolves": "pretorion", "at": 38},
	"pretorion": {"name": "Pretorión", "element": "tierra", "don": "tenaz", "second": "metal", "hp": 84, "attack": 84, "defence": 98, "speed": 53, "techniques": [["pinza", 1], ["lodazo", 1], ["guardia", 4], ["chatarrazo", 10], ["polvareda", 16], ["brio", 22], ["limadura", 28], ["secarral", 32]], "catch": 0.35, "evolves": "", "at": 0},
	"cuartillo": {"name": "Cuartillo", "element": "luz", "don": "sacudida", "hp": 40, "attack": 52, "defence": 38, "speed": 58, "techniques": [["embestida", 1], ["destello", 1], ["amago", 5], ["rafaga", 11], ["contraluz", 15], ["clarear", 20], ["soplido", 26]], "catch": 0.4, "evolves": "incunablo", "at": 27},
	"incunablo": {"name": "Incunablo", "element": "luz", "don": "sacudida", "second": "viento", "hp": 66, "attack": 84, "defence": 62, "speed": 82, "techniques": [["embestida", 1], ["destello", 1], ["amago", 5], ["rafaga", 11], ["contraluz", 15], ["clarear", 20], ["soplido", 26]], "catch": 0.4, "evolves": "", "at": 0},
	"birretin": {"name": "Birretín", "element": "luz", "don": "caracter", "hp": 50, "attack": 52, "defence": 50, "speed": 60, "techniques": [["embestida", 1], ["destello", 1], ["guardia", 5], ["contraluz", 12], ["clarear", 18], ["amago", 24], ["zancadilla", 30]], "catch": 0.2, "evolves": "", "at": 0},
	"teselonte": {"name": "Teselonte", "element": "luz", "don": "caparazon", "second": "roca", "hp": 100, "attack": 92, "defence": 104, "speed": 76, "techniques": [["embestida", 1], ["destello", 1], ["pedrada", 1], ["parapeto", 1], ["contraluz", 1], ["clarear", 1], ["guardia", 1]], "catch": 0.0, "evolves": "", "at": 0},
```

```gdscript
	"caramelazo": {"es": "Caramelazo", "en": "Brittle Crunch", "of": "garrapinon", "element": "fuego", "power": [55, 80, 140], "cost": [6, 10, 16],
		"state": "enredado", "chance": [50, 60, 70]},
	"formacion": {"es": "Formación", "en": "Shield Wall", "of": "pretorion", "element": "tierra", "power": [55, 80, 130], "cost": [6, 10, 16], "pierce": true},
	"leccion": {"es": "Lección magistral", "en": "Master Class", "of": "incunablo", "element": "luz", "power": [55, 80, 140], "cost": [6, 10, 16],
		"state": "deslumbrado", "chance": [60, 70, 80]},
	"mosaico": {"es": "Mosaico", "en": "Mosaic Burst", "of": "teselonte", "element": "luz", "power": [60, 90, 145], "cost": [6, 10, 16],
		"state": "deslumbrado", "chance": [40, 50, 60]},
```

| Id | Lives | Look, for the art prompt | Checked against |
|---|---|---|---|
| `almendrin` | grass of `garena`, `complutum` | An almond in its pale, pitted shell, standing on two tiny feet, with two green leaves on top like untidy hair and a sulky look. | The genre's acorn and seed creatures: ours is an almond with no cap and no mask, and its grown form is a sweet, not a tree spirit. |
| `garrapinon` | — | The shell cracked open and coated in lumpy dark-amber caramel that shines, with strands of it pulled out as two short arms; a wisp of steam; a pleased grin. | as above |
| `legionin` | grass of `complutum`, floor of `galerias` | A small round beetle with a terracotta-red shell and a short brush of stiff bristles front to back on its head, like a helmet's crest. It stands very straight. | The genre's horned blue beetle and its stag beetles: ours has no horn; it is read by the crest and the shield-like wing cases. |
| `centuron` | — | The beetle upright on its hind legs, crest now turned side to side, one wing case held in front like a curved shield with an earth-brown rim. A stern brow. | as above |
| `pretorion` | — | A massive beetle in bronze-edged plates the colour of fired clay, a tall red-brown crest, both wing cases open and held forward as two tall rectangular shields. No weapon. | as above |
| `cuartillo` | rare on `garena`, grass of `isla` | A sheet of cream paper folded once, one corner turned down like a fringe, two ink dots for eyes; rows of scribble that are not letters. It flutters. | Paper and book creatures are few in the genre; old RPGs have flying spell books. Ours has a face on the page and no magic signs. |
| `incunablo` | — | A thick old book flying open, its leather covers beating like wings, brass clasps, warm light coming off the pages, a red ribbon marker as a tail. The pages show blocks of grey lines and one large ornament, no readable letter. | as above |
| `birretin` | rare in `galerias` | A round black academic cap with a fringe of pale blue threads all round its rim, floating like a small jellyfish; two shy eyes under the brim. | The genre's witch-hat line: ours is a tasselled cap with no body, hair or hat brim to grow. |
| `teselonte` | glimpsed in `galerias`; Luisín's after the Last Stage | A large broad fish made wholly of small square stone tiles in ochre, white, black, terracotta and blue-green, half inside a wall as if the wall were water, the tiles rippling round it. Light shows through where tiles are missing. A round calm eye of ringed tiles. | Nothing close found from memory; the genre's angular digital creature is polygons, not stone tiles. |

### 3.5 Texts

```gdscript
	# es
	"map_garena": "Carril bici de La Garena", "map_alcala": "Alcalá de Henares · Centro", "map_claustro": "Claustro de la Universidad",
	"map_complutum": "Complutum", "map_galerias": "Galerías romanas", "map_isla": "Isla del Colegio",
	"stamp_claustro": "Sello del Claustro", "item_linterna": "Linterna",
	"name_fulgencio": "Fulgencio", "name_opositor": "Ramón", "name_doctoranda": "Elvira", "name_ciclista_garena_1": "Íñigo",
	"name_viajero_garena": "Fermín", "name_ciclista_garena_2": "Lola", "name_estudiante": "Bea", "name_excavador": "Tomás", "name_guia": "Pilar",
	"name_espeleologo": "Quique", "name_becaria_galerias": "Noemí", "name_perdido": "Julio", "name_pescadora_isla": "Rosa",
	"name_arqueologa": "Marga", "name_confitera": "Confitera",
	"goal_alcala": "Coge el carril bici de Torrejón a Alcalá",
	"goal_claustro": "Gana el Sello del Claustro en la universidad de Alcalá",
	"goal_galerias": "Cruza con la linterna las galerías romanas de Complutum",
	"road_needs_linterna": "Ahí abajo no se ve nada. Sin linterna, ni un paso. Lo dice el cartel. No lo ves porque no tienes linterna.",
	"got_linterna": "¡Recibes la linterna! Con ella puedes entrar donde no se ve nada. Pilas no incluidas. Es broma: van dentro.",
	"lejanias_ask": "¿A qué estación?",
	"lejanias_only": "Solo se venden billetes a estaciones donde ya has estado. Para perderse, primero hay que conocer.",
	"lejanias_go": "Megafonía: «Tren con destino %s. Efectuará su salida. Algún día.» … Y sale.",
	"lejanias_stay": "Me quedo",
	"sign_garena": "CARRIL BICI TORREJÓN–ALCALÁ. 9 km. El tren hace el mismo trayecto en 7 minutos. En teoría.",
	"sign_alcala_estacion": "LEJANÍAS · ALCALÁ DE HENARES. Próximo tren: sí.",
	"sign_calle_mayor": "CALLE MAYOR. Soportales a los dos lados. En Alcalá llueve poco, pero se pasea a cubierto por si acaso.",
	"sign_cervantes": "PLAZA DE CERVANTES. Quiosco de música. Concierto de hoy: suspendido. El músico venía en tren.",
	"sign_universidad": "UNIVERSIDAD. Fachada de piedra dorada. Horario del bedel: el que diga el bedel.",
	"sign_magistral": "TORRE. Nidos de cigüeña: once. Campanas: seis. Se oye más a las cigüeñas.",
	"sign_aula": "AULA MAGNA. Aforo: 200. Asistencia habitual: el bedel.",
	"sign_complutum": "COMPLUTUM. Ciudad romana. Aquí hubo foro, termas y atascos de carros. Hay cosas que no cambian.",
	"sign_galerias": "GALERÍAS ROMANAS. Salida a los cerros: siga recto. Si lleva más de una hora siguiendo recto, no era recto.",
	"sign_mosaico": "Mosaico de los peces. Seis peces alrededor y, en el centro, un hueco con forma de pez grande. Las teselas del borde están tibias.",
	"sign_isla": "ISLA DEL COLEGIO. Chopos, patos y estudiantes haciendo que estudian.",
	"brasero_face": "Un brasero apagado en mitad del pasillo, frío como un lunes. ¿Quién lo enciende?",
	"brasero_hint": "Un brasero apagado corta el pasillo. Una técnica de fuego lo prendería, y una chispa de rayo también.",
	"brasero_strength": "Un brasero apagado corta el pasillo. A tus lillomon aún les falta fuerza para prenderlo.",
	"brasero_opened": "%s usa %s. ¡El brasero prende! Ya da gusto arrimarse, y apartarlo.",
	"candado_face": "Una reja con un candado oxidado. ¿Quién lo abre?",
	"candado_hint": "Una reja con un candado oxidado. Una técnica de metal lo cortaría, y una de roca lo reventaría.",
	"candado_strength": "Una reja con un candado oxidado. A tus lillomon aún les falta fuerza para abrirlo.",
	"candado_opened": "%s usa %s. ¡El candado salta! Dos mil años de historia, y lo más viejo era el candado.",
	"nidos_face": "Las cigüeñas han anidado en mitad de la pasarela y no piensan moverse. ¿Quién las convence?",
	"nidos_hint": "Las cigüeñas han anidado en mitad de la pasarela. Harían falta campanas: la Campanada de una Campanaria.",
	"nidos_opened": "%s usa %s. ¡Las cigüeñas levantan el vuelo, ofendidas, y se mudan a una torre!",
	"found_claustro": "¡Detrás del brasero había unos apuntes y la merienda de alguien: dos bocatas y una tortilla! A la mochila. Los apuntes no: son de Derecho.",
	"found_complutum": "¡En el almacén había material de excavación: tres cantimploras y un chupete! A la mochila. El chupete no es romano.",
	"found_galerias_1": "¡Una vitrina olvidada: tres de palomitas y dos tortillas! A la mochila. Romanas no son. Antiguas, puede.",
	"found_galerias_2": "¡Alguien se dejó aquí la mochila: dos cantimploras y un bocata! A la mochila. A la tuya.",
	"found_isla": "¡En la punta de la isla alguien olvidó la merienda: dos tortillas y tres de palomitas! A la mochila.",
	"saw_teselonte": ["El suelo ondula. Algo hecho de piedrecitas nada por dentro de la pared, como por un río, y te mira con un ojo redondo.", "Luego el muro vuelve a ser muro. A ti te faltan palabras. Al mosaico, un pez."],
	"ciclista_garena_1": ["Llevo tres trenes adelantados esta mañana. Parados los tres, pero cuentan."],
	"ciclista_garena_1_lost": ["Se me ha salido la cadena."],
	"ciclista_garena_1_after": ["En Alcalá hay más cigüeñas que plazas de aparcamiento. Y plazas hay pocas."],
	"viajero_garena": ["Mi tren se ha parado ahí mismo «por causas ajenas». Me he bajado a estirar las piernas. Hace dos horas."],
	"viajero_garena_lost": ["Y encima esto."],
	"viajero_garena_after": ["Dicen por megafonía que es un temblor en la vía. Antes era «una incidencia». Vamos progresando."],
	"viajero_garena_after_2": ["Si ves que el tren arranca, avísame. No corras: te da tiempo."],
	"ciclista_garena_2": ["Carril bici quiere decir carril de bicis. Y de combates, por lo visto. ¡Venga!"],
	"ciclista_garena_2_lost": ["Freno, freno."],
	"ciclista_garena_2_after": ["Los almendros de la cuneta están llenos de Almendrines. Si mueves la rama, caen. Enfadados."],
	"taquillera_alcala": ["Billetes a Coslada, a Torrejón y a donde ya hayas estado. A donde no has estado no vendo: luego reclamáis."],
	"turista": ["He venido a contar cigüeñas. Llevo ciento cuatro. La ciento cinco me está contando a mí."],
	"turista_2": ["Les hago fotos y no salen movidas. Es que no se mueven. Yo creo que cobran del ayuntamiento."],
	"estudiante": ["Tengo examen mañana y estoy en la plaza, peleando. Se llama gestión del tiempo."],
	"estudiante_lost": ["Suspenso. Otro."],
	"estudiante_after": ["El bedel tiene todas las llaves de la universidad. Y apaga las luces. Aquí manda el que apaga las luces."],
	"estudiante_after_2": ["Mi Cuartillo eran mis apuntes. Un día echaron a volar. Aprobé igual, que conste."],
	"confitera": ["Almendras garrapiñadas, receta de convento. El secreto es remover y no contarlo.", "A los Almendrines no les hace ninguna gracia. Yo los entiendo."],
	"confitera_2": ["La costrada lleva hojaldre, crema y merengue. Si alguien te cuenta las calorías, es que no te quiere."],
	"jubilado_alcala": ["Yo estudié aquí. Derecho. Bueno, lo empecé. Bueno, pasé por delante."],
	"jubilado_alcala_2": ["De noche las cigüeñas se van de las torres. Antes no se iban. Algo no las deja dormir, y no soy yo."],
	"jubilado_alcala_3": ["Debajo de Alcalá hay otra Alcalá, de romanos. Y debajo, decían, algo que roncaba. Ya no ronca."],
	"nino_ciguenas": ["¿A que no sabes cómo hace la cigüeña? Clo-clo-clo-clo. No es que hable: aplaude con el pico."],
	"nino_ciguenas_2": ["Dice mi madre que a mí me trajo una. Las he mirado a todas y ninguna me reconoce."],
	"rival_alcala": ["¿Has visto? He llegado antes.", "Vale: anteayer. Y no me dejan entrar en la universidad sin «cita previa con el bedel».", "Llevo dos días debajo de estos soportales. Por lo menos no me mojo. ¡Pelea, que me desahogo!"],
	"rival_alcala_no": ["¿No? Pues me planto en mitad de la calle Mayor. Es ancha, pero yo ocupo mucho."],
	"rival_alcala_lost": ["…Otra vez. Vale. Vale.", "¿Sabes qué? Paso del bedel. Me voy a Meco en tren, que allí seguro que no hay cola.", "Tú ve por donde quieras. Por debajo de la tierra, si te hace ilusión."],
	"rival_alcala_won": ["¡Por fin! Lo sabía. Los soportales me dan suerte.", "Entrena un poco y vuelve. Yo de aquí no me muevo: está nublado."],
	"opositor": ["Llevo catorce años preparando la oposición. Me sé el temario, el del año pasado y el del que viene. ¡Pregúntame con un combate!"],
	"opositor_lost": ["Este tema no entraba."],
	"opositor_after": ["Don Fulgencio lleva aquí más que las piedras. Las piedras, cuando llegaron, ya le pidieron la llave."],
	"doctoranda": ["Mi tesis estudia por qué las cigüeñas eligen las torres altas. Conclusión provisional: por las vistas."],
	"doctoranda_lost": ["Tendré que revisar la metodología."],
	"doctoranda_after": ["El brasero del pasillo lleva frío desde el curso pasado. Con fuego o con una chispa prende. Detrás alguien se dejó algo. En la universidad todo el mundo se deja algo."],
	"fulgencio": ["Fulgencio, bedel. Abro a las ocho, cierro a las nueve y apago las luces. Los catedráticos pasan; el que apaga soy yo.", "¿El Sello del Claustro? Lo guardo con las llaves. Se lo doy a quien no me deje a oscuras."],
	"fulgencio_wait": ["Sin cita no atiendo. La cita son mis dos alumnos: el opositor y la doctoranda. Por ese orden o por el otro."],
	"fulgencio_no": ["Vuelva usted mañana. Es tradición."],
	"fulgencio_lost": ["Me ha fundido usted hasta el piloto de emergencia. Y eso que era nuevo.", "La credencial, haga el favor. Sello del Claustro, con todas las de la ley.", "Y tenga: la linterna de mis rondas. Yo ya me sé los pasillos a oscuras. Los de abajo, los romanos, no tanto."],
	"fulgencio_after": ["Debajo de la ciudad hay galerías romanas. Salen al otro lado del río, por los cerros: el camino de Villalbilla y de Los Santos.", "De noche sube un zumbido por las cañerías. La caldera no es: la caldera la apago yo."],
	"fulgencio_after_2": ["Si ve usted un birrete flotando ahí abajo, no es un fantasma. Es de la promoción del 87. Nadie bajó a buscarlo."],
	"arqueologa": ["Cuidado dónde pisas: ese pedrusco tiene dos mil años. Ese otro es de la obra de al lado.", "Las galerías están ahí abajo, pero sin luz no entra nadie. Normas de la universidad. Y del sentido común."],
	"arqueologa_2": ["¿Te ha dado la linterna el bedel? Entonces pasa. Sigue el pasillo ancho y sales a los cerros.", "Y si ves un mosaico de peces con un hueco en medio… no lo hemos quitado nosotros. El pez se ha ido solo. Lo pondré en el informe y no me van a creer."],
	"arqueologa_3": ["Pega la oreja a la piedra. ¿Lo oyes? Un zumbido. Viene de Madrid. Como todo."],
	"excavador": ["Excavo con pincel. Llevo tres años con este metro cuadrado. Va quedando muy limpio."],
	"excavador_lost": ["Me has levantado polvo."],
	"excavador_after": ["Los Legionines salen de entre las piedras en fila de a uno. Si uno se para, se paran todos."],
	"guia": ["Y a su derecha, señores, una visita que va a perder un combate. Entra en el precio."],
	"guia_lost": ["Fin de la visita. La salida, por la tienda."],
	"guia_after": ["La reja del almacén tiene un candado de los de antes. Metal, o una buena pedrada. Yo no he dicho nada: soy la guía."],
	"espeleologo": ["¡Alto! ¿Quién vive? …Perdona. Llevo mucho aquí abajo y se me ha ido la mano con el ambiente."],
	"espeleologo_lost": ["Apago y me voy."],
	"espeleologo_after": ["El pasillo ancho lleva a la salida. Los estrechos llevan a sitios más estrechos."],
	"becaria_galerias": ["Estoy catalogando ladrillos. Este es el 4.012. Es igual que el 4.011, pero no se lo digas."],
	"becaria_galerias_lost": ["Me has descolocado. Ahora tengo que volver a contar."],
	"becaria_galerias_after": ["Hay un socavón en la galería baja. Con tierra o con roca se tapa. Lo dejó así algo grande al pasar. No pregunté."],
	"perdido": ["¿La salida? Yo entré con una visita guiada. El martes. No sé de qué semana."],
	"perdido_lost": ["Perdido y derrotado. Qué día. Qué días."],
	"perdido_after": ["Si sales, dile a la guía que el grupo de las once sigue aquí. Bueno: yo."],
	"pescadora_isla": ["Aquí no se pesca nada desde que los estudiantes vienen a «repasar». Los peces ya se saben el temario."],
	"pescadora_isla_lost": ["Y encima sin cena."],
	"pescadora_isla_after": ["En la pasarela de la punta han anidado las cigüeñas y no dejan pasar. Dicen que con una buena campanada levantan el vuelo."],
	"page_almendrin": "Almendra con cáscara y mal despertar. Si sacudes su rama, cae. Y luego cae sobre ti.",
	"page_garrapinon": "Se rebozó en caramelo en la olla de un convento y salió crujiente. Pega fuerte y, además, pega.",
	"page_legionin": "Escarabajo que desfila en fila de a uno entre las ruinas. Si el primero se equivoca, se equivocan todos.",
	"page_centuron": "Manda a diez Legionines y lleva la cresta de lado para que se note. Se nota.",
	"page_pretorion": "Cierra los élitros como dos escudos. Lleva dos mil años guardando una puerta que ya no existe.",
	"page_cuartillo": "Hoja de apuntes que echó a volar en mitad de un examen. Nadie ha conseguido leerle la letra.",
	"page_incunablo": "Libro antiguo que vuela con las tapas. Siempre se abre por la página que no te habías estudiado.",
	"page_birretin": "Birrete perdido en una graduación de 1987. Flota por los sótanos buscando una cabeza de su talla.",
	"page_teselonte": "Uno de los Antiguos. Un pez de teselas que nadaba en un mosaico de Complutum hasta que el suelo empezó a zumbar. Entonces se fue por la pared.",
```

```gdscript
	# en
	"map_garena": "La Garena Cycle Lane", "map_alcala": "Alcalá de Henares · Centre", "map_claustro": "University Cloister",
	"map_complutum": "Complutum", "map_galerias": "Roman Galleries", "map_isla": "Isla del Colegio",
	"stamp_claustro": "Cloister Stamp", "item_linterna": "Lantern",
	"name_fulgencio": "Fulgencio", "name_opositor": "Ramón", "name_doctoranda": "Elvira", "name_ciclista_garena_1": "Íñigo",
	"name_viajero_garena": "Fermín", "name_ciclista_garena_2": "Lola", "name_estudiante": "Bea", "name_excavador": "Tomás", "name_guia": "Pilar",
	"name_espeleologo": "Quique", "name_becaria_galerias": "Noemí", "name_perdido": "Julio", "name_pescadora_isla": "Rosa",
	"name_arqueologa": "Marga", "name_confitera": "Sweet Seller",
	"goal_alcala": "Take the cycle lane from Torrejón to Alcalá",
	"goal_claustro": "Win the Cloister Stamp at the university of Alcalá",
	"goal_galerias": "Cross Complutum's Roman galleries with the lantern",
	"road_needs_linterna": "You can't see a thing down there. Without a lantern, not one step. The sign says so. You can't see it because you have no lantern.",
	"got_linterna": "You get the lantern! With it you can go in where nothing can be seen. Batteries not included. Just joking: they are inside.",
	"lejanias_ask": "Which station?",
	"lejanias_only": "Tickets are only sold to stations you have already been to. To get lost, first you have to know the place.",
	"lejanias_go": "Loudspeaker: “Train for %s. It will depart. Some day.” … And it does.",
	"lejanias_stay": "I'll stay",
	"sign_garena": "CYCLE LANE TORREJÓN–ALCALÁ. 9 km. The train does the same run in 7 minutes. In theory.",
	"sign_alcala_estacion": "LEJANÍAS · ALCALÁ DE HENARES. Next train: yes.",
	"sign_calle_mayor": "CALLE MAYOR. Arcades on both sides. It rarely rains in Alcalá, but people stroll under cover just in case.",
	"sign_cervantes": "PLAZA DE CERVANTES. Bandstand. Today's concert: cancelled. The musician was coming by train.",
	"sign_universidad": "UNIVERSITY. A front of golden stone. Beadle's hours: whatever the beadle says.",
	"sign_magistral": "TOWER. Stork nests: eleven. Bells: six. You hear the storks more.",
	"sign_aula": "GREAT HALL. Seats: 200. Usual attendance: the beadle.",
	"sign_complutum": "COMPLUTUM. Roman town. It had a forum, baths and cart jams. Some things never change.",
	"sign_galerias": "ROMAN GALLERIES. Way out to the hills: straight on. If you have gone straight on for over an hour, it was not straight.",
	"sign_mosaico": "The mosaic of the fish. Six fish round the edge and, in the middle, a gap the shape of a large fish. The tiles at its rim are warm.",
	"sign_isla": "ISLA DEL COLEGIO. Poplars, ducks and students pretending to study.",
	"brasero_face": "A dead brazier in the middle of the passage, cold as a Monday. Who lights it?",
	"brasero_hint": "A dead brazier blocks the passage. A fire technique would light it, and so would a spark of lightning.",
	"brasero_strength": "A dead brazier blocks the passage. Your lillomon are not strong enough to light it yet.",
	"brasero_opened": "%s uses %s. The brazier catches! Now it is a pleasure to stand by, and to push aside.",
	"candado_face": "A grille with a rusty padlock. Who opens it?",
	"candado_hint": "A grille with a rusty padlock. A metal technique would cut it, and a rock one would burst it.",
	"candado_strength": "A grille with a rusty padlock. Your lillomon are not strong enough to open it yet.",
	"candado_opened": "%s uses %s. The padlock flies off! Two thousand years of history, and the oldest thing here was the padlock.",
	"nidos_face": "The storks have nested in the middle of the footbridge and do not mean to move. Who talks them round?",
	"nidos_hint": "The storks have nested in the middle of the footbridge. It would take bells: a Campanaria's Bell Toll.",
	"nidos_opened": "%s uses %s. The storks take off, offended, and move to a tower!",
	"found_claustro": "Behind the brazier were somebody's notes and somebody's tea: two bocatas and a tortilla! Into the bag. Not the notes: they are Law.",
	"found_complutum": "The store held digging supplies: three canteens and a dummy! Into the bag. The dummy is not Roman.",
	"found_galerias_1": "A forgotten display case: three bags of popcorn and two tortillas! Into the bag. Not Roman. Old, possibly.",
	"found_galerias_2": "Somebody left their rucksack here: two canteens and a bocata! Into the bag. Yours.",
	"found_isla": "Somebody forgot their picnic at the tip of the island: two tortillas and three bags of popcorn! Into the bag.",
	"saw_teselonte": ["The floor ripples. Something made of little stones swims inside the wall, as if in a river, and looks at you with a round eye.", "Then the wall is a wall again. You are short of words. The mosaic is short of a fish."],
	"ciclista_garena_1": ["I have overtaken three trains this morning. All three were standing still, but they count."],
	"ciclista_garena_1_lost": ["My chain has come off."],
	"ciclista_garena_1_after": ["Alcalá has more storks than parking spaces. And there are not many spaces."],
	"viajero_garena": ["My train stopped right there “for reasons beyond our control”. I got off to stretch my legs. Two hours ago."],
	"viajero_garena_lost": ["And now this."],
	"viajero_garena_after": ["The loudspeaker says it is a tremor on the line. It used to be “an incident”. We are making progress."],
	"viajero_garena_after_2": ["If you see the train move, tell me. No need to run: there is time."],
	"ciclista_garena_2": ["A cycle lane is a lane for bikes. And for fights, it seems. Come on!"],
	"ciclista_garena_2_lost": ["Braking, braking."],
	"ciclista_garena_2_after": ["The almond trees on the verge are full of Almendrines. Shake a branch and they fall. Cross."],
	"taquillera_alcala": ["Tickets to Coslada, to Torrejón and to wherever you have been. I don't sell to where you haven't: you only complain afterwards."],
	"turista": ["I came to count storks. A hundred and four so far. Number one hundred and five is counting me."],
	"turista_2": ["I take their picture and it is never blurred. They just don't move. I think the council pays them."],
	"estudiante": ["I have an exam tomorrow and here I am in the square, fighting. It is called time management."],
	"estudiante_lost": ["Failed. Another one."],
	"estudiante_after": ["The beadle has every key in the university. And he turns off the lights. Here, whoever turns off the lights is in charge."],
	"estudiante_after_2": ["My Cuartillo used to be my notes. One day they flew off. I passed anyway, for the record."],
	"confitera": ["Sugared almonds, a convent recipe. The secret is to stir and not to tell.", "The Almendrines do not find it funny. I see their point."],
	"confitera_2": ["Costrada is puff pastry, custard and meringue. Anyone who tells you the calories does not love you."],
	"jubilado_alcala": ["I studied here. Law. Well, I started. Well, I walked past."],
	"jubilado_alcala_2": ["At night the storks leave the towers. They never used to. Something will not let them sleep, and it is not me."],
	"jubilado_alcala_3": ["Under Alcalá there is another Alcalá, the Romans'. And under that, they used to say, something snored. It does not snore now."],
	"nino_ciguenas": ["Bet you don't know what a stork says. Clack-clack-clack-clack. It is not talking: it claps with its beak."],
	"nino_ciguenas_2": ["My mum says one of them brought me. I have looked at every one and none of them knows me."],
	"rival_alcala": ["See? I got here first.", "All right: the day before yesterday. And they will not let me into the university without “an appointment with the beadle”.", "Two days under these arcades. At least I stay dry. Fight me, I need to let off steam!"],
	"rival_alcala_no": ["No? Then I am standing in the middle of the Calle Mayor. It is wide, but I take up a lot of room."],
	"rival_alcala_lost": ["…Again. Fine. Fine.", "You know what? Forget the beadle. I am taking the train to Meco: no queue there, for sure.", "You go whichever way you like. Under the ground, if that is your idea of fun."],
	"rival_alcala_won": ["At last! I knew it. The arcades bring me luck.", "Train a bit and come back. I am not moving: it looks like rain."],
	"opositor": ["Fourteen years I have been studying for the civil service exam. I know the syllabus, last year's and next year's. Test me with a fight!"],
	"opositor_lost": ["That topic was not on the list."],
	"opositor_after": ["Don Fulgencio has been here longer than the stones. When the stones arrived, they asked him for the key."],
	"doctoranda": ["My thesis asks why storks choose the tall towers. Provisional finding: the view."],
	"doctoranda_lost": ["I shall have to review my method."],
	"doctoranda_after": ["The brazier in the passage has been cold since last year. Fire or a spark will light it. Somebody left something behind it. At university everybody leaves something behind."],
	"fulgencio": ["Fulgencio, beadle. I open at eight, close at nine and turn off the lights. Professors come and go; I am the one who turns them off.", "The Cloister Stamp? I keep it with the keys. It goes to whoever does not leave me in the dark."],
	"fulgencio_wait": ["No appointment, no service. The appointment is my two students: the exam candidate and the doctoral student. In that order or the other."],
	"fulgencio_no": ["Come back tomorrow. It is a tradition."],
	"fulgencio_lost": ["You have blown everything down to my emergency light. And it was new.", "Your pass, if you please. The Cloister Stamp, all above board.", "And take this: the lantern of my rounds. I know these corridors in the dark by now. The ones below, the Romans', not so well."],
	"fulgencio_after": ["There are Roman galleries under the town. They come out across the river, on the hills: the road to Villalbilla and Los Santos.", "At night a hum comes up the pipes. It is not the boiler: I turn the boiler off myself."],
	"fulgencio_after_2": ["If you see an academic cap floating down there, it is no ghost. It belongs to the class of '87. Nobody went down for it."],
	"arqueologa": ["Mind where you tread: that stone is two thousand years old. That other one is from the building site next door.", "The galleries are down there, but nobody goes in without a light. University rules. And common sense."],
	"arqueologa_2": ["The beadle gave you his lantern? Then in you go. Keep to the wide passage and you come out on the hills.", "And if you see a mosaic of fish with a gap in the middle… we did not take it. The fish left by itself. I will put it in the report and nobody will believe me."],
	"arqueologa_3": ["Put your ear to the stone. Hear it? A hum. It comes from Madrid. Like everything."],
	"excavador": ["I dig with a paintbrush. Three years on this square metre. It is coming up very clean."],
	"excavador_lost": ["You have raised dust on me."],
	"excavador_after": ["Legionines come out from among the stones in single file. If one stops, they all stop."],
	"guia": ["And on your right, ladies and gentlemen, a visitor about to lose a fight. It is included in the price."],
	"guia_lost": ["End of the visit. The way out is through the shop."],
	"guia_after": ["The store's grille has an old-fashioned padlock. Metal, or a well-thrown stone. I said nothing: I am the guide."],
	"espeleologo": ["Halt! Who goes there? …Sorry. I have been down here a long time and got carried away by the mood."],
	"espeleologo_lost": ["Lights out. I am off."],
	"espeleologo_after": ["The wide passage leads to the way out. The narrow ones lead to narrower places."],
	"becaria_galerias": ["I am cataloguing bricks. This is number 4,012. It is the same as 4,011, but don't tell it."],
	"becaria_galerias_lost": ["You have put me off. Now I have to count again."],
	"becaria_galerias_after": ["There is a hole in the floor of the low gallery. Earth or rock will fill it. Something big left it that way going past. I did not ask."],
	"perdido": ["The way out? I came in with a guided visit. On Tuesday. I am not sure of which week."],
	"perdido_lost": ["Lost and beaten. What a day. What days."],
	"perdido_after": ["If you get out, tell the guide the eleven o'clock group is still here. Well: I am."],
	"pescadora_isla": ["Nothing bites here since the students started coming to “revise”. The fish know the syllabus by now."],
	"pescadora_isla_lost": ["And no supper either."],
	"pescadora_isla_after": ["The storks have nested on the plank to the tip and let nobody by. They say a good toll of a bell gets them into the air."],
	"page_almendrin": "An almond in its shell, bad at waking up. Shake its branch and it falls. Then it falls on you.",
	"page_garrapinon": "It rolled in caramel in a convent's pan and came out crunchy. It hits hard and, besides, it sticks.",
	"page_legionin": "A beetle that marches in single file among the ruins. If the first one goes wrong, they all go wrong.",
	"page_centuron": "It commands ten Legionines and wears its crest sideways so that it shows. It shows.",
	"page_pretorion": "It closes its wing cases like two shields. For two thousand years it has guarded a door that is no longer there.",
	"page_cuartillo": "A page of notes that flew off in the middle of an exam. Nobody has managed to read its handwriting.",
	"page_incunablo": "An old book that flies with its covers. It always opens at the page you had not studied.",
	"page_birretin": "An academic cap lost at a graduation in 1987. It floats round the cellars looking for a head its size.",
	"page_teselonte": "One of the Old Ones. A fish of mosaic tiles that swam in a floor of Complutum until the ground began to hum. Then it left through the wall.",
```

The archaeologist says `arqueologa` until the lantern is held, then `arqueologa_2` once and
`arqueologa_3` after. The ticket clerk of every station says her own line and then offers
`lejanias_ask` with the stations seen, or `lejanias_only` when there is none but hers.

### 3.6 Goals

| Key | Shown while |
|---|---|
| `goal_alcala` | Izan's fourth fight is won (or `seen_berrocales`), `seen_alcala` not set |
| `goal_claustro` | `seen_alcala` set, `claustro` not held |
| `goal_galerias` | `claustro` held, `seen_cerros` not set |

### 3.7 Tests to write

- The six maps pass the map checks; `galerias` counts as indoors (its top row is wall) and as dark.
- Torrejón's east exit is closed without `has_bici` (`road_needs_bici`) and open with it; the mouth
  of the galleries is closed without `has_linterna` and open with it, and the dark map cannot be
  entered any other way.
- Fulgencio waits for `opositor` and `doctoranda`; beating him adds `claustro` and `has_linterna`;
  with four stamps his team is Estelilla 24, Farolera 25, Birretín 26, Incunablo 27.
- In `galerias` the way from `complutum` to `cerros` needs no technique: neither obstacle stands
  on it, and no trainer's tile closes a passage (every passage a trainer stands in is two wide).
- `candado_complutum`, `candado_galerias` open with metal or roca at rank 1, `zanja_galerias` with
  tierra or roca, `brasero_claustro` with fuego or rayo; `nidos_isla` only with `campanada`.
- The glimpse in the mosaic room plays once and sets `saw_teselonte`.
- The clerk at `alcala` offers only stations whose map has been seen, and travelling lands on that
  station's platform.
- A cast on `isla` is refused without `has_cana` and can bring up each species of its `fish` list.
- Every new species can be met or grown, has both page texts, and each last form of a line its
  signature (`caramelazo`, `formacion`, `leccion`).
- Reference team at 27 with a Trasnochón beats Fulgencio on normal about three times in four.

<!-- S4 -->
## 4. Stamp 6: Los Santos de la Humosa

The galleries come out on the hills south of the Henares. The road crosses Villalbilla's tableland
(Los Hueros and its wash-house), climbs through gullies of white gypsum that the tremors have
cracked, and reaches a village at 912 metres hung over the valley, the river three hundred metres
below. The leader is the village plasterer. The stamp gives the rod, because he owns one and the
river is three hundred metres away, downwards. The first place to use it is the hermitage by the
river, at the bottom of the path, where the bridge to Meco waits for the stamp.

Kept from the study: Los Hueros and the seventeenth-century wash-house, the hills (Ecce Homo), the
village on the edge of the tableland with its viewpoints (La Visera) and the hill of antennas, the
hermitage by the river and the path between it and the village. The plan's caves went to Hita;
the gullies stand in for them, as the owner decided. **Not used**: the images, the brotherhoods or
the name of the procession (the path is just a path people walk up once a year "carrying something
heavy"); the churches' real dedications. **Unverified**: that the gullies are gypsum (the study
could not confirm the ground of these hills; the plan says gypsum).

### 4.1 Maps

| Id | Real place | Size | What is on it | Exits |
|---|---|---|---|---|
| `cerros` | Los Cerros, Ecce Homo | 28×18 | route: the mouth of the galleries among rocks, a flat-topped hill with stairs and a find, four patches of grass, 2 trainers | down `galerias`, E `villalbilla` |
| `villalbilla` | Los Hueros | 26×16 | hamlet: shop, vet, the wash-house (water under a roof on pillars), 1 trainer | W `cerros`, E `carcavas` |
| `carcavas` | the gullies below Los Santos | 30×20 | route on white ground: walls of gypsum make the walker go round by the south; a crack (`zanja`: tierra or roca, rank 1) is the short cut; a dry plot (`secano`: agua or planta, rank 1) closes a pen with grass and a find; a washed-out path only Atasco fills (side reward); the glimpse of Alcarrión; 3 trainers | W `villalbilla`, N `lossantos` |
| `lossantos` | the village: square, church, La Visera | 28×18 | town: a railing with benches over the valley, church, shop, vet, the plasterer's door, the antennas, 1 trainer | S `carcavas`, door `yeseria`, N `ermita` |
| `yeseria` | invented: a plasterer's workshop | 11×9 | Casimiro after his two hands | `lossantos` |
| `ermita` | the path down, the hermitage, the Henares | 24×22 | route: a winding path, the hermitage, reeds, the river with a bridge; the first fishing; 1 trainer, the keeper | S `lossantos`, N `galiana` (asks for `yeso`) |

```gdscript
	"cerros": {
		"rows": [
			"TTTTTTTTTTTTTTTTTTTTTTTTTTTT",
			"TOOOO......................T",
			"TOQaaaaaaas.iiiiiiiii.,,,,.T",
			"TOO.....aa..i:::::::i.,,,,.T",
			"T.......aaO.iiiiiiiii.,,,,.T",
			"T.,,,,,.aa..iiiiQiiii.,,,,.T",
			"T.,,,,,.aa..^^^^Q^^^^......T",
			"T.,,,,,.aa.......s...o.....T",
			"T.,,,,,.aaaaaaaaaaaaaaaaaaaa",
			"T.......aaaaaaaaaaaaaaaaaaaa",
			"T....o.....................T",
			"T.,,,,,,,,....,,,,,,,....T.T",
			"T.,,,,,,,,.v..,,,,,,,.v....T",
			"T.,,,,,,,,....,,,,,,,......T",
			"T.,,,,,,,,..v.,,,,,,,...O..T",
			"T.,,,,,,,,....,,,,,,,......T",
			"T..........U...........o...T",
			"TTTTTTTTTTTTTTTTTTTTTTTTTTTT",
		],
		"exits": [{"at": [2, 2], "to": "galerias", "land": [27, 18], "item": "linterna"}, {"at": [27, 8], "to": "villalbilla", "land": [1, 7]}, {"at": [27, 9], "to": "villalbilla", "land": [1, 8]}],
		"npcs": [
			{"id": "senderista_cerros", "at": [10, 7], "actor": "exploradora", "facing": "left", "team": [["planeon", 26], ["olivarro", 26]], "gives": "cantimplora"},
			{"id": "cabrero", "at": [20, 10], "actor": "pastor", "facing": "up", "team": [["cabrasa", 26], ["cabrasa", 27]], "gives": "bocata"},
		],
		"finds": [{"id": "find_cerros", "at": [19, 3], "item": "tortilla"}],
		"signs": [{"at": [10, 2], "text": "sign_cerros"}, {"at": [17, 7], "text": "sign_eccehomo"}], "pictures": {},
		"looks": {"Q": "boca_galeria"},
		"wild": ["raposin", "espartin", "barrizal", "olivarro"], "night": ["trasnochon"], "rare": "miliarin", "levels": [23, 26],
	},
```

```gdscript
	"villalbilla": {
		"rows": [
			"TTTTTTTTTTTTTTTTTTTTTTTTTT",
			"T........................T",
			"T..RRRR...RRRRR...RRRR..TT",
			"T..RRRR...RRRRR...RRRR...T",
			"TT.BWDB...BWDWB...BWDB...T",
			"T...aa......a......aa..o.T",
			"T...aa.X....a.s....aa....T",
			"aaaaaaaaaaaaaaaaaaaaaaaaaa",
			"aaaaaaaaaaaaaaaaaaaaaaaaaa",
			"T........kkkkkk.s....l...T",
			"T.v.....ywwwwwwy.b.......T",
			"T........wwwwww....v.....T",
			"T...v...ywwwwwwy.........T",
			"T.....o...............v..T",
			"T........................T",
			"TTTTTTTTTTTTTTTTTTTTTTTTTT",
		],
		"exits": [{"at": [0, 7], "to": "cerros", "land": [26, 8]}, {"at": [0, 8], "to": "cerros", "land": [26, 9]}, {"at": [25, 7], "to": "carcavas", "land": [1, 9]}, {"at": [25, 8], "to": "carcavas", "land": [1, 10]}],
		"npcs": [
			{"id": "tendero_villalbilla", "at": [5, 5], "actor": "tendero", "facing": "down", "name": "tendero", "shop": ["pipas", "palomitas", "chupete", "bocata", "tortilla", "cantimplora"]},
			{"id": "vet_villalbilla", "at": [20, 5], "actor": "veterinaria", "facing": "down", "name": "vet", "vet": true},
			{"id": "lavandera", "at": [12, 9], "actor": "senora", "facing": "down", "team": [["anadon", 26], ["sedalia", 27]], "gives": "cantimplora"},
			{"id": "abuela_hueros", "at": [18, 9], "actor": "abuela", "facing": "left", "name": "abuela_tortilla", "says": "abuela_hueros"},
			{"id": "nino_hueros", "at": [3, 9], "actor": "nino", "facing": "right", "name": "nino", "says": "nino_hueros"},
		],
		"finds": [{"id": "find_villalbilla", "at": [23, 12], "item": "palomitas"}],
		"signs": [{"at": [14, 6], "text": "sign_hueros"}, {"at": [16, 9], "text": "sign_lavadero"}], "pictures": {"3,2": "shop_4", "10,2": "casa_5", "18,2": "vet_4"},
		"looks": {"y": "pilar_lavadero"},
		"wild": [], "night": [], "rare": "", "levels": [0, 0],
	},
```

```gdscript
	"carcavas": {
		"rows": [
			"TTTTTTTTTTTTTTTTTTaaTTTTTTTTTT",
			"Ta,,,,,,aa^aaaaaaaaaaaaaaaTaaT",
			"Ta,,,,,,aa^aaavaaaaaaaaaOaaaaT",
			"Ta,,,,,,aaaaaaaaaaaaaaaaaaaOaT",
			"Taaaaaaaaa^aaaaaaaaaaaaaaaaaaT",
			"T^^^^^^^^^^^^^^^^^aa^^^^^^^^^T",
			"Taaaaaaaaaaa^aaaaaaaaaaaaaaaaT",
			"Taaaaaaaaaaa^a,,,,,aaaavaaaaaT",
			"Tasaaaaaaaaaaa,,,,,aaaaaaaaOaT",
			"aaaaaaaaaaaa^a,,,,,aaaaaaaaaaT",
			"aaaaaaaaaaaa^aaaaaaaaaaaaaaaaT",
			"T^^aa^^^^^^^^^^^^^^^^^^^^^aaaT",
			"TaaaaaaaaaaaaaaaaaaaaaaaaaaaaT",
			"Taaaaaaaaavaaa,,,,,,a,,,,,,aaT",
			"T^^^^aaaaaaaaa,,,,,,a,,,,,,aaT",
			"Taaa^aaaaaaaaa,,,,,,a,,,,,,aaT",
			"TaaaaaaaaOaaaa,,,,,,a,,,,,,aaT",
			"Taaa^aaOaaaaaaaaaaaaa,,,,,,aaT",
			"TOOOOaaaaaaaaaaaaaaaaaaaaaaaaT",
			"TTTTTTTTTTTTTTTTTTTTTTTTTTTTTT",
		],
		"exits": [{"at": [0, 9], "to": "villalbilla", "land": [24, 7]}, {"at": [0, 10], "to": "villalbilla", "land": [24, 8]}, {"at": [18, 0], "to": "lossantos", "land": [13, 16]}, {"at": [19, 0], "to": "lossantos", "land": [14, 16]}],
		"npcs": [
			{"id": "geologo", "at": [7, 13], "actor": "viajero", "facing": "left", "team": [["yesin", 27], ["lagarrisco", 27], ["miliarin", 26]], "gives": "tortilla"},
			{"id": "ciclista_carcavas", "at": [20, 12], "actor": "ciclista", "facing": "left", "team": [["raposin", 27], ["vencejet", 28]], "gives": "cantimplora"},
			{"id": "antenista", "at": [22, 3], "actor": "obrero", "facing": "left", "team": [["radiogrillo", 28], ["bidoncol", 27]], "gives": "bocata"},
		],
		"finds": [{"id": "find_carcavas", "at": [2, 4], "item": "palomitas", "gives": {"palomitas": 2, "cantimplora": 2}, "text": "found_carcavas"}, {"id": "find_socavon", "at": [2, 16], "item": "tortilla", "gives": {"tortilla": 3, "chupete": 1}, "text": "found_socavon"}],
		"obstacles": [{"id": "zanja_carcavas", "at": [12, 8], "kind": "zanja", "elements": ["tierra", "roca"], "rank": 1}, {"id": "secano_carcavas", "at": [10, 3], "kind": "secano", "elements": ["agua", "planta"], "rank": 1}, {"id": "socavon_carcavas", "at": [4, 16], "kind": "socavon", "technique": "atolladero"}],
		"sightings": [{"id": "alcarrion", "at": [24, 12], "species": "alcarrion", "text": "saw_alcarrion"}],
		"signs": [{"at": [2, 8], "text": "sign_carcavas"}], "pictures": {},
		"looks": {"a": "yeso_suelo", "^": "yeso_talud", "e": "yeso_escalon"},
		"wild": ["yesin", "raposin", "espartin", "barrizal"], "night": ["trasnochon", "tejagato"], "rare": "miliarin", "levels": [24, 27],
	},
```

```gdscript
	"lossantos": {
		"rows": [
			"TTTTTTTTTTTTTTTTTTTTaaTTTTTT",
			"TfffffffffffffffffffaafffffT",
			"T...b.s..b.....b....aa.....T",
			"To..................aa...T.T",
			"T...................aa.....T",
			"TaaaaaaaaaaaaaaaaaaaaaaaaaaT",
			"TaaaaaaaaaaaaaaaaaaaaaaaaaaT",
			"T.RRRRRR..RRRR..RRRRR..RRRRT",
			"T.RRRRRR..RRRR..RRRRR..RRRRT",
			"T.BWWDWB..BWDB..BWDWB..BWDBT",
			"T..................s.......T",
			"T.......lxxxxxxxxxl........T",
			"T..v.....xxxxFxxxx....Ms...T",
			"T........xxxxxxxxx.........T",
			"T....v...xxxxxxxxx......o..T",
			"T.o..........aas....UU.....T",
			"T............aa............T",
			"TTTTTTTTTTTTTaaTTTTTTTTTTTTT",
		],
		"exits": [{"at": [18, 9], "to": "yeseria", "land": [5, 7]}, {"at": [13, 17], "to": "carcavas", "land": [18, 1]}, {"at": [14, 17], "to": "carcavas", "land": [19, 1]}, {"at": [20, 0], "to": "ermita", "land": [11, 20]}, {"at": [21, 0], "to": "ermita", "land": [12, 20]}],
		"npcs": [
			{"id": "tendero_santos", "at": [12, 10], "actor": "tendero2", "facing": "down", "name": "tendero", "shop": ["pipas", "palomitas", "chupete", "bocata", "tortilla", "cantimplora"]},
			{"id": "vet_santos", "at": [25, 10], "actor": "vet", "facing": "down", "name": "vet", "vet": true},
			{"id": "jubilado_visera", "at": [10, 2], "actor": "jubilado", "facing": "up", "name": "jubilado", "says": "jubilado_visera"},
			{"id": "vecina_santos", "at": [6, 11], "actor": "vecina", "facing": "right", "name": "vecina", "says": "vecina_santos"},
			{"id": "peregrino_santos", "at": [16, 3], "actor": "peregrino", "facing": "up", "name": "peregrino", "says": "peregrino_santos"},
			{"id": "chaval_santos", "at": [20, 12], "actor": "chaval", "facing": "left", "team": [["espartin", 27], ["raposin", 28]], "gives": "palomitas"},
		],
		"finds": [{"id": "find_santos", "at": [26, 15], "item": "cantimplora"}],
		"signs": [{"at": [6, 2], "text": "sign_visera"}, {"at": [15, 15], "text": "sign_santos"}, {"at": [19, 10], "text": "sign_yeseria"}, {"at": [23, 12], "text": "sign_antenas"}], "pictures": {"2,7": "iglesia_6", "10,7": "shop_4", "16,7": "yeseria_5", "23,7": "vet_4"},
		"looks": {"M": "antenas", "f": "barandilla"},
		"wild": [], "night": [], "rare": "", "levels": [0, 0],
	},
```

```gdscript
	"yeseria": {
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
		"exits": [{"at": [5, 8], "to": "lossantos", "land": [18, 10]}],
		"npcs": [
			{"id": "casimiro", "at": [5, 2], "actor": "casimiro", "facing": "down", "team": [["barrizal", 28], ["somierana", 29], ["centuron", 29], ["raposal", 30], ["alpargaton", 31]], "stamp": "yeso", "key": "cana", "scene": "yeseria", "needs": ["peon", "enlucidora"]},
			{"id": "peon", "at": [3, 4], "actor": "aprendiz", "facing": "down", "team": [["yesin", 27], ["barrizal", 28]]},
			{"id": "enlucidora", "at": [7, 4], "actor": "aprendiza", "facing": "down", "team": [["raposin", 28], ["centuron", 29]]},
		],
		"signs": [{"at": [3, 1], "text": "sign_molde"}], "pictures": {},
		"looks": {"5": "moldes_yeso", "4": "ventana_polvo", "6": "sacos_yeso", "1": "cubo_llana"},
		"wild": [], "night": [], "rare": "", "levels": [0, 0],
	},
```

```gdscript
	"ermita": {
		"rows": [
			"TTTTTTTTTTTaaTTTTTTTTTTT",
			"T..........aa..........T",
			"T..........aa..........T",
			"TwwwwwwwwwwkkwwwwwwwwwwT",
			"TwwwwwwwwwwkkwwwwwwwwwwT",
			"TwwwwwwwwwwkkwwwwwwwwwwT",
			"TjjjjjjjjjjaajjjjjjjjjjT",
			"T..RRRRR..saa...b......T",
			"T..RRRRR...aa.......,,,T",
			"T..BWDWB...aaaaaaaaa,,,T",
			"T...aa............aa,,,T",
			"T...aa..A......A..aa,,,T",
			"T...aa............aa...T",
			"T..aaaaaaaaaaaaaaaaa.A.T",
			"T..aa..................T",
			"TA.aa....o....,,,,,,,..T",
			"T..aa........s,,,,,,,..T",
			"T..aaaaaaaaaa.,,,,,,,..T",
			"T..........aa.,,,,,,,..T",
			"T.O...,,,,.aa.........TT",
			"T.....,,,,.aa..........T",
			"TTTTTTTTTTTaaTTTTTTTTTTT",
		],
		"exits": [{"at": [11, 21], "to": "lossantos", "land": [20, 2]}, {"at": [12, 21], "to": "lossantos", "land": [21, 2]}, {"at": [11, 0], "to": "galiana", "land": [13, 18], "stamp": "yeso"}, {"at": [12, 0], "to": "galiana", "land": [14, 18], "stamp": "yeso"}],
		"npcs": [
			{"id": "santero", "at": [6, 10], "actor": "abuelo", "facing": "down", "name": "santero", "says": "santero"},
			{"id": "pescador_humosa", "at": [14, 7], "actor": "pescador", "facing": "up", "team": [["barbazo", 27], ["anadon", 28], ["barbazo", 28]], "gives": "cantimplora"},
		],
		"finds": [{"id": "find_ermita", "at": [22, 10], "item": "bocata"}],
		"signs": [{"at": [13, 16], "text": "sign_ermita"}, {"at": [10, 7], "text": "sign_puente_humosa"}], "pictures": {"3,7": "ermita_5"},
		"fish": {"wild": ["barbazo", "anadon"], "rare": "ninfilla", "levels": [23, 25]},
		"wild": ["espartin", "anadon", "raposin", "sedalia"], "night": ["trasnochon"], "rare": "tortillin", "levels": [24, 27],
	},
```

### 4.2 Story beats

1. Daylight after the galleries. Behind, Alcalá's towers; ahead, hills. A goatherd whose goats all
   have the same name. Goal: `goal_santos`.
2. Los Hueros: at the wash-house a woman who washes by hand "because the machine does not
   gossip". The road east turns white.
3. The gullies: the tremors have opened a crack across the short way. Deep in, **Alcarrión** stands
   up out of the hillside, shakes off a bush and lies down again as a hill (`saw_alcarrion`).
4. Los Santos: a village that looks down on everything, weather included. Casimiro has plastered
   every white wall in sight; what is not white he has not got round to. Goal: `goal_yeso`.
5. He stamps the pass and gives the rod: "I have a rod and the river is three hundred metres
   away. Downwards." His grandfather said the hill had an eye; it has opened.
6. Down the path to the hermitage: the keeper explains fishing in two sentences and a warning.
   The bridge opens with the Gypsum Stamp. Goal: `goal_meco` (section 5).

### 4.3 People and teams

Leader levels are written for five stamps held.

| Id (name) | Actor | Where | Team | Gives |
|---|---|---|---|---|
| `casimiro` (Casimiro), leader | `casimiro` (new art) | `yeseria` | barrizal 28, somierana 29, centuron 29, raposal 30, alpargaton 31 | stamp `yeso`, key `cana` |
| `peon` (Blas), helper | `aprendiz` | `yeseria` | yesin 27, barrizal 28 | — |
| `enlucidora` (Trini), helper | `aprendiza` | `yeseria` | raposin 28, centuron 29 | — |
| `senderista_cerros` (Maribel) | `exploradora` | `cerros` | planeon 26, olivarro 26 | cantimplora |
| `cabrero` (Eulogio) | `pastor` | `cerros` | cabrasa 26, cabrasa 27 | bocata |
| `lavandera` (Feli) | `senora` | `villalbilla` | anadon 26, sedalia 27 | cantimplora |
| `geologo` (Arturo) | `viajero` | `carcavas` | yesin 27, lagarrisco 27, miliarin 26 | tortilla |
| `ciclista_carcavas` (Nuria) | `ciclista` | `carcavas` | raposin 27, vencejet 28 | cantimplora |
| `antenista` (Sebas) | `obrero` | `carcavas` | radiogrillo 28, bidoncol 27 | bocata |
| `chaval_santos` (Hugo) | `chaval` | `lossantos` | espartin 27, raposin 28 | palomitas |
| `pescador_humosa` (Matías) | `pescador` | `ermita` | barbazo 27, anadon 28, barbazo 28 | cantimplora |

No fight with Izan here: he went to Meco by train (section 5).

Casimiro's plan: Barrizal slows with Atasco, Somierana and Centurón wear down defence with Lija,
Raposal winds with Secarral, Alpargatón, fed the bocata, is the one that answers Agua. Planta
beats four of the five; Viento beats the lot but Somierana. The simulation called the sixth leader
the hardest: this is the team to tune first.
*Reused lines*: Barrizal, Somierana, Planeón, Olivarro, Cabrasa, Anadón, Sedalia, Lagarrisco,
Vencejet, Radiogrillo, Bidoncol, Barbazo.

### 4.4 Creatures (8, and the Antiguo)

```gdscript
	"raposin": {"name": "Raposín", "element": "tierra", "don": "arranque", "hp": 42, "attack": 52, "defence": 38, "speed": 56, "techniques": [["mordisco", 1], ["lodazo", 1], ["amago", 5], ["susto", 11], ["secarral", 15], ["acecho", 21], ["polvareda", 27]], "catch": 0.35, "evolves": "raposal", "at": 30},
	"raposal": {"name": "Raposal", "element": "tierra", "don": "arranque", "second": "oscuridad", "hp": 66, "attack": 86, "defence": 60, "speed": 82, "techniques": [["mordisco", 1], ["lodazo", 1], ["amago", 5], ["susto", 11], ["secarral", 15], ["acecho", 21], ["polvareda", 27]], "catch": 0.35, "evolves": "", "at": 0},
	"yesin": {"name": "Yesín", "element": "roca", "don": "caparazon", "hp": 46, "attack": 44, "defence": 62, "speed": 36, "techniques": [["embestida", 1], ["pedrada", 1], ["guardia", 4], ["destello", 10], ["parapeto", 16], ["contraluz", 22], ["clarear", 28], ["brio", 33]], "catch": 0.35, "evolves": "cristalejo", "at": 28},
	"cristalejo": {"name": "Cristalejo", "element": "roca", "don": "caparazon", "second": "luz", "hp": 62, "attack": 62, "defence": 84, "speed": 49, "techniques": [["embestida", 1], ["pedrada", 1], ["guardia", 4], ["destello", 10], ["parapeto", 16], ["contraluz", 22], ["clarear", 28], ["brio", 33]], "catch": 0.35, "evolves": "rosayeso", "at": 42},
	"rosayeso": {"name": "Rosayeso", "element": "roca", "don": "caparazon", "second": "luz", "hp": 84, "attack": 86, "defence": 110, "speed": 53, "techniques": [["embestida", 1], ["pedrada", 1], ["guardia", 4], ["destello", 10], ["parapeto", 16], ["contraluz", 22], ["clarear", 28], ["brio", 33]], "catch": 0.35, "evolves": "", "at": 0},
	"espartin": {"name": "Espartín", "element": "planta", "don": "sacudida", "hp": 44, "attack": 50, "defence": 46, "speed": 48, "techniques": [["embestida", 1], ["pincho", 1], ["zancadilla", 5], ["lodazo", 11], ["enredo", 15], ["savia", 21], ["polvareda", 27]], "catch": 0.45, "evolves": "alpargaton", "at": 31},
	"alpargaton": {"name": "Alpargatón", "element": "planta", "don": "sacudida", "second": "tierra", "hp": 76, "attack": 84, "defence": 78, "speed": 56, "techniques": [["embestida", 1], ["pincho", 1], ["zancadilla", 5], ["lodazo", 11], ["enredo", 15], ["savia", 21], ["polvareda", 27]], "catch": 0.45, "evolves": "", "at": 0},
	"miliarin": {"name": "Miliarín", "element": "roca", "don": "tenaz", "hp": 60, "attack": 50, "defence": 70, "speed": 32, "techniques": [["embestida", 1], ["pedrada", 1], ["guardia", 4], ["fichar", 8], ["parapeto", 15], ["polvareda", 22], ["brio", 28]], "catch": 0.2, "evolves": "", "at": 0},
	"alcarrion": {"name": "Alcarrión", "element": "tierra", "don": "arranque", "second": "luz", "hp": 104, "attack": 100, "defence": 96, "speed": 72, "techniques": [["embestida", 1], ["lodazo", 1], ["destello", 1], ["polvareda", 1], ["brio", 1], ["secarral", 1], ["contraluz", 1]], "catch": 0.0, "evolves": "", "at": 0},
```

```gdscript
	"enyesado": {"es": "Enyesado", "en": "Plaster Cast", "of": "raposal", "element": "tierra", "power": [55, 80, 140], "cost": [6, 10, 16],
		"state": "sofocado", "chance": [60, 70, 80]},
	"espejazo": {"es": "Espejazo", "en": "Mirror Glare", "of": "rosayeso", "element": "luz", "power": [55, 80, 135], "cost": [6, 10, 16], "pierce": true},
	"alpargatazo": {"es": "Alpargatazo", "en": "Sandal Smack", "of": "alpargaton", "element": "planta", "power": [55, 80, 140], "cost": [6, 10, 16],
		"state": "aturdido", "chance": [30, 40, 50]},
	"cristalazo": {"es": "Cristalazo", "en": "Crystal Gore", "of": "alcarrion", "element": "tierra", "power": [65, 95, 150], "cost": [6, 10, 16], "recoil": 0.2},
```

| Id | Lives | Look, for the art prompt | Checked against |
|---|---|---|---|
| `raposin` | grass of `cerros`, `carcavas`, `ermita` | A fox cub with a tawny coat dusted white as if it had rolled in flour, big ears, a short tail whose tip is one clear crystal shard. It leaves white paw prints. | The genre has several foxes (a fire one of many tails, a dark trickster with a red mane, an ice one). Ours has one tail, no flame and no mane, and is read by the plaster dust and crystal; its name keeps away from "zorro". The closest call of this document. |
| `raposal` | — | A lean grown fox, the coat plaster white with tawny showing at the joints like cracks in a wall, dark legs and a dark mask, the tail a fan of translucent crystal blades. | as above |
| `yesin` | grass of `carcavas` | A rounded lump of chalk-white gypsum, like a pebble with two sleepy eyes; it leaves a white streak where it drags itself. No arms. | The genre's pebble with arms and its crystal-ore lines: ours never has arms or a face of rock plates, and ends as a mineral flower. |
| `cristalejo` | — | The lump now carries flat honey-clear crystal plates on its back, like panes of glass set on edge; light bounces off them in small squares. | as above |
| `rosayeso` | — | A "desert rose": a low rosette of curved sand-coloured crystal blades arranged like petals round a small calm face. It sits rather than stands. | as above |
| `espartin` | grass of `cerros`, `carcavas`, `ermita` | A tuft of dry straw-yellow esparto grass tied round the middle with a loop of the same grass, two eyes peering out between the blades. It walks on its frayed ends. | The genre's walking weed: ours is dry grass, tied, and grows into footwear. |
| `alpargaton` | — | A big rope-soled espadrille woven of esparto, the toe curled up like a nose, a face woven into the canvas upper, two canvas ribbons for arms. It stamps. | No shoe creature known in the genre leader. |
| `miliarin` | rare on `cerros`, `carcavas` | A short stone milestone, a weathered cylinder with a cap of moss and worn strokes that are not numbers; two small eyes in a crack. It hops. | The genre's standing-stone and compass-nose rocks: ours is small, plain and upright. |
| `alcarrion` | glimpsed in `carcavas`; Luisín's after the Last Stage | An enormous wild boar lying like a hill: a hide of cracked sun-baked clay with thyme and a small olive bush growing on it, a ridge of tall translucent gypsum blades down the spine, clear crystal tusks, one amber eye half open. | The genre's shaggy ice boar and mammoth, and its fire pig: ours is hairless clay and crystal. |

### 4.5 Texts

```gdscript
	# es
	"map_cerros": "Los Cerros", "map_villalbilla": "Villalbilla · Los Hueros", "map_carcavas": "Las Cárcavas",
	"map_lossantos": "Los Santos de la Humosa", "map_yeseria": "Yesería de Casimiro", "map_ermita": "Camino de la Ermita",
	"stamp_yeso": "Sello del Yeso", "item_cana": "Caña",
	"name_casimiro": "Casimiro", "name_peon": "Blas", "name_enlucidora": "Trini", "name_senderista_cerros": "Maribel", "name_cabrero": "Eulogio",
	"name_lavandera": "Feli", "name_geologo": "Arturo", "name_ciclista_carcavas": "Nuria", "name_antenista": "Sebas",
	"name_chaval_santos": "Hugo", "name_pescador_humosa": "Matías", "name_santero": "Santero",
	"goal_santos": "Cruza los cerros y las cárcavas hasta Los Santos de la Humosa",
	"goal_yeso": "Gana el Sello del Yeso en la yesería",
	"road_needs_yeso": "PUENTE DE LA ERMITA. Paso solo con el Sello del Yeso. El puente es viejo y solo se fía de los conocidos.",
	"got_cana": "¡Recibes la caña! Ponte de cara al agua y pulsa. Pescar es esperar: ya vienes entrenado de Lejanías.",
	"fish_no_rod": "Agua. Peces, seguramente. Sin caña, solo agua.",
	"fish_cast": "Lanzas el anzuelo…",
	"fish_none": "…y nada. El pez ha leído el cartel y no pica.",
	"fish_bite": "…¡pican!",
	"sign_cerros": "LOS CERROS. A la espalda, Alcalá. De frente, cuesta. Siempre hay cuesta.",
	"sign_eccehomo": "CERRO. Desde arriba se ve hasta donde alcanza la vista. Para lo demás hay que bajar.",
	"sign_hueros": "LOS HUEROS. Población: la justa. Lavadero del siglo XVII, en uso.",
	"sign_lavadero": "LAVADERO. Se lava la ropa y, de paso, el nombre de los vecinos.",
	"sign_carcavas": "LAS CÁRCAVAS. Terreno blanco y blando. No se salga del camino. Si no hay camino, no se salga de usted.",
	"sign_visera": "MIRADOR DE LA VISERA. Abajo, el Henares. Enfrente, media provincia. El río está a 300 metros. Hacia abajo.",
	"sign_santos": "LOS SANTOS DE LA HUMOSA. Altitud: 912 m. Tren: no ha subido nunca nada tan arriba.",
	"sign_yeseria": "YESERÍA. Se enluce, se alisa y se sella. Lo del sello es nuevo.",
	"sign_antenas": "ANTENAS. Dan la tele a toda la comarca. Aquí arriba, con tanta antena, se ve regular.",
	"sign_molde": "Moldes de escayola: una roseta, un florón y una oreja. La oreja nadie sabe de qué es.",
	"sign_ermita": "CAMINO DE LA ERMITA. Una vez al año el pueblo lo sube cargando con algo que pesa. El resto del año lo sube quien quiere, que es nadie.",
	"sign_puente_humosa": "PUENTE DE LA ERMITA. Al otro lado: la Cañada y la estación de Meco. Meco queda más allá. Bastante más allá.",
	"secano_face": "Un bancal seco, duro como la suela, lleno de cardos tiesos. ¿Quién lo arregla?",
	"secano_hint": "Un bancal seco lleno de cardos tiesos cierra el paso. Una técnica de agua lo ablandaría, y una de planta apartaría los cardos.",
	"secano_strength": "Un bancal seco lleno de cardos tiesos cierra el paso. A tus lillomon aún les falta fuerza para arreglarlo.",
	"secano_opened": "%s usa %s. ¡Los cardos se ablandan y se echan a un lado!",
	"socavon_face": "La última tormenta se llevó el camino: queda un socavón. ¿Quién lo rellena?",
	"socavon_hint": "Un socavón donde antes había camino. Haría falta un atasco de barro en condiciones: el Atasco de un Barrizal.",
	"socavon_opened": "%s usa %s. ¡El socavón se llena de barro hasta arriba y se queda como una acera!",
	"found_carcavas": "¡Entre los cardos alguien guardaba la merienda: dos de palomitas y dos cantimploras! A la mochila.",
	"found_socavon": "¡Una fiambrera de romería: tres tortillas y, quién sabe por qué, un chupete! A la mochila.",
	"saw_alcarrion": ["El cerro de enfrente se levanta. Se sacude una mata de tomillo de la espalda, te mira con un ojo color miel y vuelve a tumbarse.", "Ahora es un cerro otra vez. Tiene un ojo abierto. Los cerros no suelen."],
	"senderista_cerros": ["Hago la ruta de los cerros. Dos horas, decía el folleto. Llevo cuatro y aún veo el coche."],
	"senderista_cerros_lost": ["Me vuelvo al coche. Se ve desde aquí."],
	"senderista_cerros_after": ["Al cerro llano se sube por la escalera. Arriba no hay nada. Bueno: vistas. Y algo que se dejó alguien."],
	"cabrero": ["Tengo cuarenta cabras y todas se llaman Paca. Así, cuando llamo, vienen todas. ¡A por él, Paca!"],
	"cabrero_lost": ["Paca, me has fallado. Tú también, Paca."],
	"cabrero_after": ["Las cabras ya no suben a las cárcavas. Dicen que el cerro se mueve. Las cabras no dicen nada, pero se les nota."],
	"lavandera": ["Yo lavo a mano. La lavadora lava, pero no cuenta nada."],
	"lavandera_lost": ["Me has dejado como una sábana."],
	"lavandera_after": ["Camino de Los Santos todo se vuelve blanco. Es yeso. Luego no hay quien lo quite de la ropa. Lo sé yo."],
	"abuela_hueros": ["¿De dónde sales tú? ¿De debajo de la tierra? Pues tienes buena cara, para venir de ahí."],
	"abuela_hueros_2": ["En Los Santos hay un yesero que da un sello. Y una caña de pescar, dicen. Arriba, donde no hay río. Así es él."],
	"nino_hueros": ["Mi pueblo tiene nombre de huevo y no hay ni una gallina. Yo ya no me creo nada."],
	"nino_hueros_2": ["El otro día tembló el lavadero y se salió el agua. Me echaron la culpa a mí. Estaba en el cole."],
	"geologo": ["Esto es yeso del bueno. Lo he probado. No hagas eso: sabe a pared."],
	"geologo_lost": ["Sedimentado."],
	"geologo_after": ["La grieta del atajo se abrió con el último temblor. Con tierra o con piedra se tapa. Por el sur se da la vuelta, pero es una vuelta."],
	"ciclista_carcavas": ["¡Bici de montaña! ¡Naturaleza! ¡Barro! Bueno: yeso. Se me ha quedado la bici blanca. Y la cara."],
	"ciclista_carcavas_lost": ["Me rindo. Limpia no me la deja nadie."],
	"ciclista_carcavas_after": ["Ahí delante he visto moverse un cerro. No pienso contarlo: bastante raro es ya ir en bici por aquí."],
	"antenista": ["Subo a arreglar las antenas. Desde el martes en toda la comarca solo se ve un zumbido. En todos los canales. Y con audiencia."],
	"antenista_lost": ["Sin señal."],
	"antenista_after": ["El zumbido no sale de las antenas: les entra por abajo, por los cimientos. Yo de cimientos no entiendo. Yo soy de arriba."],
	"jubilado_visera": ["Desde aquí veo si llueve en Guadalajara, si hay atasco en la autovía y si mi cuñado ha salido de casa.", "No me hace falta la tele. Menos mal, porque no se ve."],
	"jubilado_visera_2": ["El río está ahí abajo. Trescientos metros. De joven bajaba en diez minutos. Subir, no he subido todavía."],
	"vecina_santos": ["Aquí el aire es más limpio, el pan más grande y la cuesta más larga. Una cosa por otra."],
	"vecina_santos_2": ["Casimiro ha enlucido el pueblo entero. Si te quedas quieto delante de su puerta, te da una mano de yeso."],
	"peregrino_santos": ["¡Hombre! Tú sí que sabes de caminos. Me han dicho que desde lo más alto se ve Santiago.", "Se ve Guadalajara. No es lo mismo, pero ya es otra provincia. Voy mejorando."],
	"peregrino_santos_2": ["Novecientos doce metros. La credencial sigue vacía, pero las pantorrillas las tengo de exposición."],
	"chaval_santos": ["En este pueblo todo es cuesta. Para ir a por el pan, cuesta. Para volver, también. ¿Peleamos, que es en llano?"],
	"chaval_santos_lost": ["Cuesta abajo y sin frenos."],
	"chaval_santos_after": ["Al río se baja por el camino de la ermita. Subirlo es otra cosa. Una vez al año lo sube el pueblo entero, y luego duerme dos días."],
	"peon": ["Yo amaso el yeso. Media hora de más y fragua en el cubo. Media de menos y fragua en mí."],
	"peon_lost": ["Se me ha cortado la masa."],
	"peon_after": ["El jefe alisa una pared mirándola. Yo creo que la pared se alisa sola, del respeto."],
	"enlucidora": ["Dicen que no dejo una grieta. A ver si tú dejas alguna."],
	"enlucidora_lost": ["Una grieta. Pequeña. La tapo mañana."],
	"enlucidora_after": ["Con los temblores se nos agrieta todo lo que enlucimos. Tenemos trabajo para tres vidas. El jefe está encantado y preocupado."],
	"casimiro": ["Casimiro, yesero. Todo lo blanco que ves desde aquí lo he enlucido yo. Lo que no está blanco es que no me ha dado tiempo.", "¿El Sello del Yeso? Se gana como se enluce: sin prisa, sin grietas y de abajo arriba."],
	"casimiro_wait": ["Primero la masa y la primera mano: Blas y Trini. Yo doy la última, que es la que se ve."],
	"casimiro_no": ["Tranquilo. El yeso tiene prisa. Yo no."],
	"casimiro_lost": ["Me has dejado fino. Fino de verdad, sin una rebaba.", "Trae la credencial. El Sello del Yeso seca en un minuto: no soples.", "Y llévate esto: mi caña. Tengo caña y el río me pilla a trescientos metros. Para abajo."],
	"casimiro_after": ["Mi abuelo decía que el cerro de las cárcavas tenía un ojo. Nos reíamos de él. El ojo se ha abierto, y mi abuelo ya no está para reírse de nosotros.", "Lo que lo despierta viene de poniente. De Madrid. De ahí no ha venido nunca nada con silenciador."],
	"casimiro_after_2": ["Meco queda al otro lado del río. Baja a la ermita y cruza el puente. La estación de Meco te pilla al lado. Meco, no."],
	"santero": ["Cuido la ermita. Nadie me lo ha pedido, pero tampoco me han dicho que pare.", "¿Traes caña? Ponte de cara al agua y ten paciencia. El río ha visto pasar a los romanos: a ti te va a esperar lo justo."],
	"santero_2": ["El puente es viejo y solo deja pasar a quien trae el sello de arriba. No lo digo yo. Lo pone en el cartel, y el cartel lo puse yo."],
	"santero_3": ["De madrugada el agua tiembla sola, como un vaso encima de una lavadora. Los barbos están que no duermen."],
	"pescador_humosa": ["Llevo aquí desde el amanecer y no he sacado nada. Tú acabas de llegar y me vas a sacar de quicio."],
	"pescador_humosa_lost": ["Ni peces ni combates. Hoy no era."],
	"pescador_humosa_after": ["Si el corcho se hunde, tira. Si no se hunde, no tires. Hasta aquí mi sabiduría."],
	"page_raposin": "Zorrillo de las cárcavas, blanco de revolcarse en el yeso. Sus huellas parecen de panadero.",
	"page_raposal": "Zorro blanco como una pared recién dada. Si se queda quieto delante de una tapia, te quedas tú sin bocadillo.",
	"page_yesin": "Terrón de yeso con sueño. Por donde pasa deja una raya, como una tiza que vuelve a casa.",
	"page_cristalejo": "Le han salido láminas de espejuelo en el lomo. Se pasa el día cegando a las lagartijas sin querer.",
	"page_rosayeso": "Una rosa de yeso con cara. Tarda mil años en abrirse y no piensa moverse del sitio.",
	"page_espartin": "Manojo de esparto atado por la cintura. Pincha poco, pero rasca mucho.",
	"page_alpargaton": "Alpargata de esparto del tamaño de una madre enfadada. No la lanza nadie: viene sola.",
	"page_miliarin": "Mojón de un camino antiguo. Marca una distancia a un sitio que ya nadie recuerda.",
	"page_alcarrion": "Uno de los Antiguos. Un jabalí tan viejo que le crecieron tomillos encima y lo tomaron por cerro. Ha abierto un ojo.",
```

```gdscript
	# en
	"map_cerros": "Los Cerros", "map_villalbilla": "Villalbilla · Los Hueros", "map_carcavas": "The Gullies",
	"map_lossantos": "Los Santos de la Humosa", "map_yeseria": "Casimiro's Plasterworks", "map_ermita": "Hermitage Path",
	"stamp_yeso": "Gypsum Stamp", "item_cana": "Rod",
	"name_casimiro": "Casimiro", "name_peon": "Blas", "name_enlucidora": "Trini", "name_senderista_cerros": "Maribel", "name_cabrero": "Eulogio",
	"name_lavandera": "Feli", "name_geologo": "Arturo", "name_ciclista_carcavas": "Nuria", "name_antenista": "Sebas",
	"name_chaval_santos": "Hugo", "name_pescador_humosa": "Matías", "name_santero": "Keeper",
	"goal_santos": "Cross the hills and the gullies to Los Santos de la Humosa",
	"goal_yeso": "Win the Gypsum Stamp at the plasterworks",
	"road_needs_yeso": "HERMITAGE BRIDGE. No way through without the Gypsum Stamp. The bridge is old and only trusts people it knows.",
	"got_cana": "You get the rod! Face the water and press. Fishing is waiting: Lejanías has trained you well.",
	"fish_no_rod": "Water. Fish, most likely. Without a rod, just water.",
	"fish_cast": "You cast the hook…",
	"fish_none": "…and nothing. The fish has read the sign and will not bite.",
	"fish_bite": "…a bite!",
	"sign_cerros": "LOS CERROS. Behind you, Alcalá. Ahead, a slope. There is always a slope.",
	"sign_eccehomo": "HILL. From the top you can see as far as the eye can reach. For the rest you have to go down.",
	"sign_hueros": "LOS HUEROS. Population: just enough. Wash-house of the 17th century, in use.",
	"sign_lavadero": "WASH-HOUSE. Clothes are washed here and, while at it, the neighbours' names.",
	"sign_carcavas": "THE GULLIES. White, soft ground. Keep to the path. If there is no path, keep to yourself.",
	"sign_visera": "LA VISERA VIEWPOINT. Below, the Henares. Opposite, half a province. The river is 300 metres away. Downwards.",
	"sign_santos": "LOS SANTOS DE LA HUMOSA. Height: 912 m. Train: nothing has ever climbed this high.",
	"sign_yeseria": "PLASTERWORKS. Walls rendered, smoothed and stamped. The stamping is new.",
	"sign_antenas": "ANTENNAS. They give the whole district its television. Up here, with so many antennas, the picture is so-so.",
	"sign_molde": "Plaster moulds: a rosette, a finial and an ear. Nobody knows what the ear is from.",
	"sign_ermita": "HERMITAGE PATH. Once a year the village walks up it carrying something heavy. The rest of the year whoever wants to walks up it, which is nobody.",
	"sign_puente_humosa": "HERMITAGE BRIDGE. On the far side: the drovers' road and Meco's station. Meco is further on. A good deal further on.",
	"secano_face": "A dry terrace, hard as a shoe sole, full of stiff thistles. Who sorts it out?",
	"secano_hint": "A dry terrace full of stiff thistles blocks the way. A water technique would soften it, and a plant one would part the thistles.",
	"secano_strength": "A dry terrace full of stiff thistles blocks the way. Your lillomon are not strong enough to sort it out yet.",
	"secano_opened": "%s uses %s. The thistles soften and lean aside!",
	"socavon_face": "The last storm took the path: a washed-out hole is left. Who fills it?",
	"socavon_hint": "A hole where the path used to be. It would take a proper jam of mud: a Barrizal's Bog Down.",
	"socavon_opened": "%s uses %s. The hole fills with mud to the brim and sets like a pavement!",
	"found_carcavas": "Somebody kept their tea among the thistles: two bags of popcorn and two canteens! Into the bag.",
	"found_socavon": "A picnic box from the yearly walk: three tortillas and, for some reason, a dummy! Into the bag.",
	"saw_alcarrion": ["The hill opposite stands up. It shakes a thyme bush off its back, looks at you with one honey-coloured eye and lies down again.", "Now it is a hill once more. With one eye open. Hills, as a rule, have none."],
	"senderista_cerros": ["I am doing the hill walk. Two hours, the leaflet said. I have been four and I can still see the car."],
	"senderista_cerros_lost": ["Back to the car. You can see it from here."],
	"senderista_cerros_after": ["The flat-topped hill has stairs. There is nothing at the top. Well: a view. And something somebody left."],
	"cabrero": ["I have forty goats and every one is called Paca. That way, when I call, they all come. Get him, Paca!"],
	"cabrero_lost": ["Paca, you let me down. You too, Paca."],
	"cabrero_after": ["The goats will not go up to the gullies any more. They say the hill moves. The goats say nothing, but you can tell."],
	"lavandera": ["I wash by hand. The machine washes, but it never has any news."],
	"lavandera_lost": ["You have wrung me out like a sheet."],
	"lavandera_after": ["On the way to Los Santos everything turns white. It is gypsum. There is no getting it out of clothes afterwards. Trust me."],
	"abuela_hueros": ["Where did you spring from? Out of the ground? Well, you look well on it."],
	"abuela_hueros_2": ["In Los Santos there is a plasterer who gives a stamp. And a fishing rod, they say. Up there, where there is no river. That is him all over."],
	"nino_hueros": ["My village is named after eggs and there is not one hen. I don't believe anything any more."],
	"nino_hueros_2": ["The other day the wash-house shook and the water slopped out. They blamed me. I was at school."],
	"geologo": ["This is good gypsum. I have tasted it. Don't: it tastes of wall."],
	"geologo_lost": ["Laid down, like a sediment."],
	"geologo_after": ["The crack on the short cut opened with the last tremor. Earth or stone will fill it. You can go round by the south, but it is a long way round."],
	"ciclista_carcavas": ["Mountain biking! Nature! Mud! Well: gypsum. My bike has gone white. So has my face."],
	"ciclista_carcavas_lost": ["I give up. Nobody is going to get this clean anyway."],
	"ciclista_carcavas_after": ["I saw a hill move, just ahead. I am not telling anyone: riding a bike round here is odd enough."],
	"antenista": ["I am up here to mend the antennas. Since Tuesday the whole district gets nothing but a hum. On every channel. And people watch it."],
	"antenista_lost": ["No signal."],
	"antenista_after": ["The hum does not come out of the antennas: it comes into them from below, through the footings. I know nothing about footings. I work at the top."],
	"jubilado_visera": ["From here I can see whether it is raining in Guadalajara, whether the motorway is jammed and whether my brother-in-law has left his house.", "I don't need the telly. Just as well: you can't get a picture."],
	"jubilado_visera_2": ["The river is down there. Three hundred metres. As a lad I was down in ten minutes. I have not come back up yet."],
	"vecina_santos": ["Up here the air is cleaner, the loaves are bigger and the hill is longer. You win some, you lose some."],
	"vecina_santos_2": ["Casimiro has plastered the whole village. Stand still in front of his door and you get a coat too."],
	"peregrino_santos": ["Well, well! You do know your roads. They told me you can see Santiago from the highest point.", "You can see Guadalajara. Not the same, but it is another province. I am getting better."],
	"peregrino_santos_2": ["Nine hundred and twelve metres. The pass is still empty, but my calves are fit for a museum."],
	"chaval_santos": ["Everything in this village is a hill. Going for bread: a hill. Coming back: a hill. Shall we fight? At least that is on the flat."],
	"chaval_santos_lost": ["Downhill and no brakes."],
	"chaval_santos_after": ["The hermitage path takes you down to the river. Coming up is another matter. Once a year the whole village climbs it, then sleeps for two days."],
	"peon": ["I mix the plaster. Half an hour too long and it sets in the bucket. Half an hour too short and it sets on me."],
	"peon_lost": ["My mix has gone off."],
	"peon_after": ["The boss smooths a wall by looking at it. I think the wall smooths itself, out of respect."],
	"enlucidora": ["They say I never leave a crack. Let us see whether you leave one."],
	"enlucidora_lost": ["A crack. A small one. I will fill it tomorrow."],
	"enlucidora_after": ["With the tremors everything we render cracks again. We have work for three lifetimes. The boss is delighted and worried."],
	"casimiro": ["Casimiro, plasterer. Everything white you can see from here, I rendered. What is not white, I have not got round to.", "The Gypsum Stamp? You win it the way you render a wall: no hurry, no cracks, from the bottom up."],
	"casimiro_wait": ["First the mix and the first coat: Blas and Trini. I give the last coat, the one that shows."],
	"casimiro_no": ["Easy. Plaster is in a hurry. I am not."],
	"casimiro_lost": ["You have left me smooth. Properly smooth, not a burr on me.", "Hand me the pass. The Gypsum Stamp dries in a minute: do not blow on it.", "And take this: my rod. I have a rod and the river is three hundred metres away. Downwards."],
	"casimiro_after": ["My grandfather used to say the hill of the gullies had an eye. We laughed at him. The eye has opened, and my grandfather is not here to laugh at us.", "Whatever wakes it comes from the west. From Madrid. Nothing ever came from there with a silencer on."],
	"casimiro_after_2": ["Meco is across the river. Go down to the hermitage and over the bridge. Meco's station is right there. Meco is not."],
	"santero": ["I look after the hermitage. Nobody asked me to, but nobody has told me to stop.", "Got a rod? Face the water and be patient. The river watched the Romans go by: it will wait for you just long enough."],
	"santero_2": ["The bridge is old and only lets through whoever carries the stamp from up top. It is not me saying so. The sign says so, and I put up the sign."],
	"santero_3": ["Before dawn the water shivers by itself, like a glass on top of a washing machine. The barbel cannot sleep."],
	"pescador_humosa": ["I have been here since dawn and caught nothing. You have just arrived and you are going to catch me on the raw."],
	"pescador_humosa_lost": ["No fish and no fights. Not my day."],
	"pescador_humosa_after": ["If the float goes under, pull. If it doesn't, don't. That is all I know."],
	"page_raposin": "A fox cub of the gullies, white from rolling in gypsum. Its tracks look like a baker's.",
	"page_raposal": "A fox as white as a freshly rendered wall. If it stands still against one, it is your sandwich that disappears.",
	"page_yesin": "A sleepy lump of gypsum. It leaves a line wherever it goes, like a piece of chalk walking home.",
	"page_cristalejo": "Plates of clear selenite have grown on its back. It spends the day dazzling lizards by accident.",
	"page_rosayeso": "A rose of gypsum with a face. It takes a thousand years to open and has no plans to move.",
	"page_espartin": "A handful of esparto grass tied at the waist. It does not prick much, but it does scratch.",
	"page_alpargaton": "An esparto sandal the size of an angry mother. Nobody throws it: it comes by itself.",
	"page_miliarin": "The milestone of an old road. It marks a distance to somewhere nobody remembers.",
	"page_alcarrion": "One of the Old Ones. A boar so old that thyme grew on it and it was taken for a hill. It has opened one eye.",
```

### 4.6 Goals

| Key | Shown while |
|---|---|
| `goal_santos` | `seen_cerros` set, `seen_lossantos` not set |
| `goal_yeso` | `seen_lossantos` set, `yeso` not held |

### 4.7 Tests to write

- The six maps pass the map checks; `cerros` is entered from `galerias` beside its stairs.
- In `carcavas` the way from the west exit to the north exit exists with no obstacle opened (round
  by the south) and is shorter once `zanja_carcavas` is; the pen behind `secano_carcavas` and the
  nook behind `socavon_carcavas` are reached only through them.
- `secano` opens with agua or planta at rank 1; `socavon_carcavas` only with `atolladero`.
- Casimiro waits for `peon` and `enlucidora`; beating him adds `yeso` and `has_cana`; with five
  stamps his team is Barrizal 28, Somierana 29, Centurón 29, Raposal 30, Alpargatón 31.
- The hermitage bridge is closed without `yeso` and open with it, from both sides.
- Without the rod, facing water says `fish_no_rod`; with it, a cast on `ermita` gives `fish_none`
  or a fight with a species of its `fish` list within its levels; a cast never happens on a map
  with no `fish`.
- The glimpse in the gullies plays once and sets `saw_alcarrion`.
- Every new species can be met or grown, has both page texts, and each last form of a line its
  signature (`enyesado`, `espejazo`, `alpargatazo`).
- Reference team at 31 with one Planta and one Viento creature beats Casimiro on normal about
  three times in four: this is the leader to watch.

<!-- S5 -->
## 5. Stamp 7: Meco

Across the hermitage bridge the drovers' road runs north to a railway halt called Meco, which is
three kilometres from Meco. The walk between the two is the chapter's joke and its route: a plain
of cereal with a church that is seen from the first step and does not get nearer. The leader is
the baker, up at four. The stamp gives a boat, bought the year it rained for a lagoon that has not
existed since.

Kept from the study: the Cañada Real Galiana, the halt far from the town ("about 2 km" or 3,
depending on the source), the fountain of the Alameda, the plain with its steppe birds, the
temporary lagoons of El Listón, the big church seen from afar with its dome, the tradition of
bread, a field really called El Mar. **Not used**: the prison, the golf course, coats of arms on
the houses, the name of the fiestas (a child mentions that floats go through the square).

### 5.1 Maps

| Id | Real place | Size | What is on it | Exits |
|---|---|---|---|---|
| `galiana` | Cañada Real Galiana | 28×20 | route: a broad drove road; a fence with a flock of sheep in its gap (`rebano`: agua or planta, rank 2) or the way round through the pasture; a sown plot behind sparrows (`bandada`: oscuridad or viento, rank 2) with a find; 3 trainers | S `ermita`, N `apeadero` |
| `apeadero` | the halt of Meco, the Alameda | 28×14 | Lejanías, a shelter, the fountain and its poplars, two patches of grass (the clock creature at night), 1 trainer, Izan on the platform | S `galiana`, W `llanos` |
| `llanos` | the plain of El Listón | 60×11 | route, the widest map of the game: a straight road with five signs counting down, seven patches of grass, the dry bed of a lagoon, the glimpse of Avutarca crossing the road, an old bread oven only Hornada lights (side reward), 3 trainers | E `apeadero`, W `meco` |
| `meco` | Casco: the church, Plaza de la Constitución | 30×18 | town: church with a dome, shop, vet, the square, the bakery's door, 1 trainer, a guard on the road to Villanueva de la Torre (after the Last Stage) | E `llanos`, door `tahona` |
| `tahona` | invented: a bakery | 11×9 | Candela after her two bakers; a folded boat in a corner | `meco` |

```gdscript
	"galiana": {
		"rows": [
			"TTTTTTTTTTTTT~~TTTTTTTTTTTTT",
			"T...........~~~~...........T",
			"T.fffffff.v.~~~~..,,,,,,,,.T",
			"T.fcccccf...~~~~..,,,,,,,,.T",
			"T.fM........~~~~b.,,,,,,,,.T",
			"T.fcccccf...~~~~..,,,,,,,,.T",
			"T.fffffff...~~~~..,,,,,,,,.T",
			"T...........~~~~...........T",
			"To........yw~~~~.O.......T.T",
			"T.........yw~~~~...........T",
			"Tffffffffffff~fffffffff..ffT",
			"T...........~~~~...........T",
			"T.,,,,,,,...~~~~..,,,,,,,,.T",
			"T.,,,,,,,...~~~~..,,,,,,,,.T",
			"T.,,,,,,,.v.~~~~..,,,,,,,,.T",
			"T.,,,,,,,...~~~~..,,,,,,,,.T",
			"T.,,,,,,,...~~~~..,,,,,,,,.T",
			"T........o..~~~~so.........T",
			"T...........~~~~...........T",
			"TTTTTTTTTTTTT~~TTTTTTTTTTTTT",
		],
		"exits": [{"at": [13, 19], "to": "ermita", "land": [11, 1]}, {"at": [14, 19], "to": "ermita", "land": [12, 1]}, {"at": [13, 0], "to": "apeadero", "land": [13, 12]}, {"at": [14, 0], "to": "apeadero", "land": [14, 12]}],
		"npcs": [
			{"id": "pastor_galiana", "at": [22, 11], "actor": "pastor", "facing": "left", "team": [["cabrasa", 30], ["barrizal", 30], ["espartin", 30]], "gives": "bocata"},
			{"id": "segadora", "at": [9, 7], "actor": "hortelana", "facing": "right", "team": [["chicharrin", 30], ["olivarro", 31]], "gives": "cantimplora"},
			{"id": "trashumante", "at": [16, 14], "actor": "abuelo", "facing": "left", "team": [["sedalia", 31], ["raposal", 31]], "gives": "tortilla"},
		],
		"finds": [{"id": "find_bandada", "at": [4, 4], "item": "tortilla", "gives": {"tortilla": 2, "cantimplora": 2}, "text": "found_bandada"}],
		"obstacles": [{"id": "rebano_galiana", "at": [13, 10], "kind": "rebano", "elements": ["agua", "planta"], "rank": 2}, {"id": "bandada_galiana", "at": [8, 4], "kind": "bandada", "elements": ["oscuridad", "viento"], "rank": 2}],
		"signs": [{"at": [16, 17], "text": "sign_galiana"}], "pictures": {},
		"looks": {"M": "espantapajaros", "y": "abrevadero"},
		"wild": ["chicharrin", "planeon", "barrizal", "espartin"], "night": ["trasnochon"], "rare": "miliarin", "levels": [27, 30],
	},
```

```gdscript
	"apeadero": {
		"rows": [
			"TTTTTTTTTTTTTTTTTTTTTTTTTTTT",
			"tttttttttttttttttttttttttttt",
			"tttttttttttttttttttttttttttt",
			"TppppppppppppppppppppppppppT",
			"T...RRRR.....~~......,,,,,.T",
			"T...RRRR..bl.~~..A..A,,,,,.T",
			"T...BWDB.....~~...F..,,,,,.T",
			"T............~~s...b.......T",
			"~~~~~~~~~~~~~~~~~~~~~~~~~~~T",
			"~~~~~~~~~~~~~~~~~~~~~~~~~~~T",
			"T.,,,,,,,,...~~............T",
			"T.,,,,,,,,...~~.oA...A...o.T",
			"T.,,,,,,,,...~~............T",
			"TTTTTTTTTTTTT~~TTTTTTTTTTTTT",
		],
		"exits": [{"at": [13, 13], "to": "galiana", "land": [13, 1]}, {"at": [14, 13], "to": "galiana", "land": [14, 1]}, {"at": [0, 8], "to": "llanos", "land": [58, 5]}, {"at": [0, 9], "to": "llanos", "land": [58, 6]}],
		"npcs": [
			{"id": "revisor_meco", "at": [6, 7], "actor": "revisor", "facing": "down", "name": "revisor", "says": "revisor_meco", "station": true},
			{"id": "viajera_apeadero", "at": [9, 4], "actor": "joven", "facing": "down", "team": [["retrasin", 30], ["extravion", 31]], "gives": "palomitas"},
			{"id": "abuelo_fuente", "at": [19, 6], "actor": "abuelo", "facing": "left", "name": "abuelo", "says": "abuelo_fuente"},
		],
		"finds": [{"id": "find_apeadero", "at": [26, 10], "item": "cantimplora"}],
		"signs": [{"at": [15, 7], "text": "sign_apeadero"}], "pictures": {"4,4": "apeadero_4"},
		"wild": ["chicharrin", "barrizal", "radiogrillo"], "night": ["retrasin"], "rare": "", "levels": [28, 31],
	},
```

```gdscript
	"llanos": {
		"rows": [
			"TTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTT",
			"T...,,,,,,....,,,,,,,.jaaaaaaaa.....,,,,,,,....,,,,,,,.....T",
			"TOOO,,,,,,..T.,,,,,,,.aaaOaaaaaj....,,,,,,,.T..,,,,,,,...o.T",
			"T...,,,,,,....,,,,o,,.aaaaaaaaj.....,,,,,,,....,,,,,,,.....T",
			"TOOO..s..............s..s..................s...........s...T",
			"~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~",
			"~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~",
			"T.......,,,,,,,...............,,,,,,..............,,,,,,...T",
			"T.......,,,,,,,.....T.....b...,,,,,,.....O...o....,,,,,,...T",
			"T.......,,,,,,,...............,,,,,,..............,,,,,,...T",
			"TTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTT",
		],
		"exits": [{"at": [59, 5], "to": "apeadero", "land": [1, 8]}, {"at": [59, 6], "to": "apeadero", "land": [1, 9]}, {"at": [0, 5], "to": "meco", "land": [28, 8]}, {"at": [0, 6], "to": "meco", "land": [28, 9]}],
		"npcs": [
			{"id": "corredor_llanos", "at": [52, 4], "actor": "corredor", "facing": "down", "team": [["barrizal", 31], ["planeon", 31]], "gives": "cantimplora"},
			{"id": "ornitologa", "at": [34, 7], "actor": "pajarera", "facing": "up", "team": [["vencejet", 31], ["campanaria", 32]], "gives": "palomitas"},
			{"id": "ciclista_llanos", "at": [16, 7], "actor": "ciclista", "facing": "up", "team": [["radiogrillo", 32], ["achicharron", 32]], "gives": "bocata"},
		],
		"finds": [{"id": "find_horno", "at": [1, 3], "item": "tortilla", "gives": {"tortilla": 4, "bocata": 2}, "text": "found_horno"}, {"id": "find_llanos", "at": [28, 2], "item": "palomitas"}],
		"obstacles": [{"id": "horno_llanos", "at": [3, 3], "kind": "horno", "technique": "hornada"}],
		"sightings": [{"id": "avutarca", "at": [33, 5], "species": "avutarca", "text": "saw_avutarca"}],
		"signs": [{"at": [55, 4], "text": "sign_llanos_1"}, {"at": [43, 4], "text": "sign_llanos_2"}, {"at": [21, 4], "text": "sign_llanos_3"}, {"at": [6, 4], "text": "sign_llanos_4"}, {"at": [24, 4], "text": "sign_laguna"}], "pictures": {},
		"looks": {"a": "laguna_seca"},
		"wild": ["chicharrin", "planeon", "barrizal", "radiogrillo"], "night": ["retrasin"], "rare": "charquin", "levels": [28, 31],
	},
```

```gdscript
	"meco": {
		"rows": [
			"TTTTTTTTTTTTTTTTTTTTTTTTTTTTTT",
			"T.RRRRRRR..RRRRR..RRRR..RRRR.T",
			"T.RRRRRRR..RRRRR..RRRR..RRRR.T",
			"T.BWWDWWB..BWDWB..BWDB..BWDB.T",
			"T.......s....................T",
			"Taaaaaaaaaaaaaaaaaaaaaaaaaaaaa",
			"T...aa..hh...X.....aa..h.aa..T",
			"T...aa.............aa....aa..T",
			"Taaaaaaaaaaaaaaaaaaaaaaaaaaaaa",
			"Taaaaaaaaaaaaaaaaaaaasaaaaaaaa",
			"T........lxxxxxxxxxl.........T",
			"T.RRRRR...xxxxFxxxx...RRRRR..T",
			"T.RRRRR...xxxxxxxxx...RRRRR..T",
			"T.BWDWB...xxxxxxxxx...BWDWB..T",
			"T.......................as...T",
			"Tcccs...v.......o...h...a....T",
			"T.........UU................TT",
			"TTTTTTTTTTTTTTTTTTTTTTTTTTTTTT",
		],
		"exits": [{"at": [29, 8], "to": "llanos", "land": [1, 5]}, {"at": [29, 9], "to": "llanos", "land": [1, 6]}, {"at": [24, 13], "to": "tahona", "land": [5, 7]}],
		"npcs": [
			{"id": "tendero_meco", "at": [20, 4], "actor": "tendero", "facing": "down", "name": "tendero", "shop": ["pipas", "palomitas", "chupete", "bocata", "tortilla", "cantimplora"]},
			{"id": "vet_meco", "at": [26, 4], "actor": "veterinaria", "facing": "down", "name": "vet", "vet": true},
			{"id": "vecina_meco", "at": [12, 7], "actor": "vecina", "facing": "down", "name": "vecina", "says": "vecina_meco"},
			{"id": "jubilado_meco", "at": [9, 12], "actor": "jubilado", "facing": "right", "name": "jubilado", "says": "jubilado_meco"},
			{"id": "nino_meco", "at": [16, 12], "actor": "nino", "facing": "left", "name": "nino", "says": "nino_meco"},
			{"id": "repartidora", "at": [20, 14], "actor": "chavala", "facing": "left", "team": [["garrapinon", 31], ["tortillin", 32]], "gives": "bocata"},
			{"id": "guardia_villanueva", "at": [28, 5], "actor": "guardia", "facing": "left", "name": "guardia", "says": "guardia_villanueva"},
		],
		"finds": [{"id": "find_meco", "at": [6, 15], "item": "tortilla"}],
		"signs": [{"at": [8, 4], "text": "sign_asuncion"}, {"at": [21, 9], "text": "sign_meco"}, {"at": [25, 14], "text": "sign_tahona"}, {"at": [4, 15], "text": "sign_mar"}], "pictures": {"2,1": "iglesia_cupula_7", "11,1": "casa_5", "18,1": "shop_4", "24,1": "vet_4", "22,11": "tahona_5", "2,11": "casa_5"},
		"wild": [], "night": [], "rare": "", "levels": [0, 0],
	},
```

```gdscript
	"tahona": {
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
		"exits": [{"at": [5, 8], "to": "meco", "land": [24, 14]}],
		"npcs": [
			{"id": "candela", "at": [5, 2], "actor": "candela", "facing": "down", "team": [["castanazo", 32], ["farolera", 33], ["tortillin", 33], ["hornazo", 34], ["achicharron", 35]], "stamp": "hogaza", "key": "barca", "scene": "tahona", "needs": ["amasador", "hornera"]},
			{"id": "amasador", "at": [3, 4], "actor": "aprendiz", "facing": "down", "team": [["garrapinon", 31], ["achicharron", 32]]},
			{"id": "hornera", "at": [7, 4], "actor": "aprendiza", "facing": "down", "team": [["farolera", 32], ["hornazo", 33]]},
		],
		"signs": [{"at": [9, 6], "text": "sign_barca"}, {"at": [4, 1], "text": "sign_horno"}], "pictures": {},
		"looks": {"5": "boca_horno", "4": "estante_pan", "6": "sacos_harina", "2": "artesa", "1": "pala_horno", "3": "barca_plegada"},
		"wild": [], "night": [], "rare": "", "levels": [0, 0],
	},
```

`meco`'s tile `[29, 5]` is a street that leaves the map with no exit, as the closed roads of the
beta: the guard stands in front of it.

### 5.2 Story beats

1. The drovers' road: sheep have right of way, twice. A man walking from Soria to Extremadura
   since some October or other. Goal: `goal_meco`.
2. The halt: Izan, on the bench. He took the train to Meco to get ahead; the train arrived; Meco
   was not there. He has been waiting since yesterday for a train from Meco's station to Meco.
3. The plain: signs count the distance down without mercy. Half-way, **Avutarca** crosses the road
   without looking, decides the player is nothing, and goes on (`saw_avutarca`).
4. Meco: "you have arrived; not even Meco expected it". The dough has been rising by itself for
   weeks. Goal: `goal_hogaza`.
5. The bakery: the kneader, the oven hand, then Candela. She stamps the pass hot and gives the
   boat, never used. She has timed the hum: four, twelve and eight, like factory shifts. "That is
   no animal, child. That is a machine. And in this region the machines are all in Madrid."
6. Lejanías from the halt to anywhere seen; the road to Rivas starts in Mejorada. Goal:
   `goal_rivas` (section 6).

### 5.3 People and teams

Leader levels are written for six stamps held.

| Id (name) | Actor | Where | Team | Gives |
|---|---|---|---|---|
| `candela` (Candela), leader | `candela` (new art) | `tahona` | castanazo 32, farolera 33, tortillin 33, hornazo 34, achicharron 35 | stamp `hogaza`, key `barca` |
| `amasador` (Cosme), helper | `aprendiz` | `tahona` | garrapinon 31, achicharron 32 | — |
| `hornera` (Luci), helper | `aprendiza` | `tahona` | farolera 32, hornazo 33 | — |
| `pastor_galiana` (Demetrio) | `pastor` | `galiana` | cabrasa 30, barrizal 30, espartin 30 | bocata |
| `segadora` (Aurora) | `hortelana` | `galiana` | chicharrin 30, olivarro 31 | cantimplora |
| `trashumante` (Leandro) | `abuelo` | `galiana` | sedalia 31, raposal 31 | tortilla |
| `viajera_apeadero` (Conchi) | `joven` | `apeadero` | retrasin 30, extravion 31 | palomitas |
| `corredor_llanos` (Isra) | `corredor` | `llanos` | barrizal 31, planeon 31 | cantimplora |
| `ornitologa` (Blanca) | `pajarera` | `llanos` | vencejet 31, campanaria 32 | palomitas |
| `ciclista_llanos` (Toni) | `ciclista` | `llanos` | radiogrillo 32, achicharron 32 | bocata |
| `repartidora` (Mari Luz) | `chavala` | `meco` | garrapinon 31, tortillin 32 | bocata |
| Izan, fight 6 | `rival` | `apeadero` `[12, 3]`, from arriving until beaten | RIVAL best−1, trasnochon best−1, vencejet best−2, radiogrillo best−2, incunablo best−3 | — |

Candela's plan: Farolera and Hornazo burn, Tortillín takes the Rayo and Agua meant for the others
badly but soaks Roca, Achicharrón winds with Secarral's cousin, its own Chamusquina, and is fed.
Agua and Tierra beat her; the rod came one stamp earlier for this.
*Reused lines*: Castañazo, Farolera, Tortillín, Hornazo, Cabrasa, Barrizal, Olivarro, Sedalia,
Raposal, Extravión, Planeón, Vencejet, Campanaria, Radiogrillo, Garrapiñón.

### 5.4 Creatures (8, and the Antiguo)

The station clock is the game's second forked line: at 34 it grows by temperament, as Parlanchón
does, and each of its three last forms has a signature.

```gdscript
	"chicharrin": {"name": "Chicharrín", "element": "fuego", "don": "fuelle", "hp": 38, "attack": 54, "defence": 36, "speed": 60, "techniques": [["mordisco", 1], ["ascua", 1], ["amago", 5], ["rafaga", 11], ["chamusquina", 16], ["fogonazo", 22], ["soplido", 28], ["brio", 33]], "catch": 0.4, "evolves": "achicharron", "at": 32},
	"achicharron": {"name": "Achicharrón", "element": "fuego", "don": "fuelle", "hp": 54, "attack": 74, "defence": 50, "speed": 79, "techniques": [["mordisco", 1], ["ascua", 1], ["amago", 5], ["rafaga", 11], ["chamusquina", 16], ["fogonazo", 22], ["soplido", 28], ["brio", 33]], "catch": 0.4, "evolves": "caniculon", "at": 42},
	"caniculon": {"name": "Caniculón", "element": "fuego", "don": "fuelle", "second": "viento", "hp": 74, "attack": 100, "defence": 66, "speed": 93, "techniques": [["mordisco", 1], ["ascua", 1], ["amago", 5], ["rafaga", 11], ["chamusquina", 16], ["fogonazo", 22], ["soplido", 28], ["brio", 33]], "catch": 0.4, "evolves": "", "at": 0},
	"retrasin": {"name": "Retrasín", "element": "metal", "don": "siesta", "hp": 46, "attack": 46, "defence": 56, "speed": 40, "techniques": [["embestida", 1], ["chatarrazo", 1], ["zancadilla", 5], ["guardia", 11], ["limadura", 16], ["fichar", 22], ["amago", 28]], "catch": 0.35, "evolves": "", "at": 34,
		"branches": {"madrugador": "adelanton", "siestero": "paradon", "trasnochador": "retrason"}},
	"adelanton": {"name": "Adelantón", "element": "metal", "don": "siesta", "second": "rayo", "hp": 62, "attack": 82, "defence": 60, "speed": 86, "techniques": [["embestida", 1], ["chatarrazo", 1], ["zancadilla", 5], ["guardia", 11], ["limadura", 16], ["fichar", 22], ["amago", 28], ["calambre", 34], ["descarga", 36]], "catch": 0.35, "evolves": "", "at": 0},
	"paradon": {"name": "Paradón", "element": "metal", "don": "siesta", "second": "tierra", "hp": 90, "attack": 62, "defence": 96, "speed": 42, "techniques": [["embestida", 1], ["chatarrazo", 1], ["zancadilla", 5], ["guardia", 11], ["limadura", 16], ["fichar", 22], ["amago", 28], ["lodazo", 34], ["polvareda", 36]], "catch": 0.35, "evolves": "", "at": 0},
	"retrason": {"name": "Retrasón", "element": "metal", "don": "siesta", "second": "oscuridad", "hp": 72, "attack": 86, "defence": 76, "speed": 56, "techniques": [["embestida", 1], ["chatarrazo", 1], ["zancadilla", 5], ["guardia", 11], ["limadura", 16], ["fichar", 22], ["amago", 28], ["susto", 34], ["acecho", 36]], "catch": 0.35, "evolves": "", "at": 0},
	"charquin": {"name": "Charquín", "element": "agua", "don": "siesta", "second": "tierra", "hp": 54, "attack": 50, "defence": 58, "speed": 50, "techniques": [["mordisco", 1], ["chorro", 1], ["lodazo", 1], ["guardia", 6], ["buche", 14], ["polvareda", 20], ["rociada", 26]], "catch": 0.2, "evolves": "", "at": 0},
	"avutarca": {"name": "Avutarca", "element": "fuego", "don": "caracter", "second": "tierra", "hp": 100, "attack": 104, "defence": 92, "speed": 76, "techniques": [["picotazo", 1], ["ascua", 1], ["lodazo", 1], ["brio", 1], ["fogonazo", 1], ["polvareda", 1], ["amago", 1]], "catch": 0.0, "evolves": "", "at": 0},
```

```gdscript
	"solanera": {"es": "Solanera", "en": "Scorcher", "of": "caniculon", "element": "fuego", "power": [55, 80, 135], "cost": [6, 10, 16],
		"state": "sofocado", "chance": [60, 70, 80]},
	"antesdehora": {"es": "Antes de hora", "en": "Ahead of Time", "of": "adelanton", "element": "rayo", "power": [55, 80, 120], "cost": [6, 10, 16], "first": true},
	"horamuerta": {"es": "Hora muerta", "en": "Dead Hour", "of": "paradon", "element": "metal", "power": [55, 80, 130], "cost": [6, 10, 16],
		"state": "aturdido", "chance": [40, 50, 60]},
	"retrasoindefinido": {"es": "Retraso indefinido", "en": "Indefinite Delay", "of": "retrason", "element": "oscuridad", "power": [55, 80, 140], "cost": [6, 10, 16],
		"stat": "speed", "by": -1, "on": "foe", "chance": [100, 100, 100]},
	"pavoneo": {"es": "Pavoneo", "en": "Grand Strut", "of": "avutarca", "element": "fuego", "power": [65, 95, 150], "cost": [6, 10, 16],
		"state": "asustado", "chance": [50, 60, 70]},
```

| Id | Lives | Look, for the art prompt | Checked against |
|---|---|---|---|
| `chicharrin` | grass of `galiana`, `apeadero`, `llanos` | A cicada nymph the colour of dry earth, with big round red eyes, two tiny clear wings and a belly that glows orange like an ember. | The genre's cicada line (a ground nymph, a fast "ninja" adult and an empty shell): ours is heat and song, with no ninja and no shell. |
| `achicharron` | — | A grown cicada with wings veined like cracked earth, the drum on its belly glowing, wavy lines of heat rising off it. | as above |
| `caniculon` | — | A large cicada with wide clear wings rimmed in orange, a sun disc drawn by the markings of its back, feelers like the beards of wheat; the air round it wavers. | as above |
| `retrasin` | night on `apeadero`, `llanos` | A small round platform clock on two short legs, cream face with dots for hours, the two hands drooping to twenty-five to five like a sad moustache, sleepy eyes above them. | No clock creature in the genre leader (it has gears and bells); the digital-pet tradition has one. Ours is a station clock and its three ends are a joke about trains. |
| `adelanton` | grown from an early-bird Retrasín | A sleek clock with a bright yellow rim, hands swept forward to five to, a seconds hand like a small bolt of lightning, long legs caught in mid-stride. | as above |
| `paradon` | grown from a napper | A fat square clock half sunk in a block of concrete, both hands on twelve, a cobweb in one corner, heavy eyelids. | as above |
| `retrason` | grown from a night owl | A tall thin two-faced clock on a post, dark blue, each face showing a different wrong time, a small red lamp lit on top. No words on it. | as above |
| `charquin` | rare on `llanos` | A plump tadpole with a clay-coloured back cracked like dry mud, asleep in a puddle no bigger than itself, a single blade of reed stuck to its head. | The genre's round tadpole with a spiral belly, and its dome-shelled fossil: ours has neither spiral nor shell (a tadpole shrimp was the first idea and was dropped for being too near that fossil). |
| `avutarca` | glimpsed on `llanos`; Luisín's after the Last Stage | A huge great bustard in mid-stride: heavy body, long neck, plumage in bars of stubble gold and burnt umber like ploughed fields seen from the air, long white whiskers like the beards of wheat, the tail turned up and over in a fan whose edge glows like burning stubble. A proud half-closed eye. | The genre's three-headed running bird and its flaming legendary birds: one head, no wings of fire, the colours of a field. |

### 5.5 Texts

```gdscript
	# es
	"map_galiana": "Cañada Real Galiana", "map_apeadero": "Apeadero de Meco", "map_llanos": "Llanos de El Listón",
	"map_meco": "Meco", "map_tahona": "Tahona de Candela",
	"stamp_hogaza": "Sello de la Hogaza", "item_barca": "Barca",
	"name_candela": "Candela", "name_amasador": "Cosme", "name_hornera": "Luci", "name_pastor_galiana": "Demetrio", "name_segadora": "Aurora",
	"name_trashumante": "Leandro", "name_viajera_apeadero": "Conchi", "name_corredor_llanos": "Isra", "name_ornitologa": "Blanca",
	"name_ciclista_llanos": "Toni", "name_repartidora": "Mari Luz",
	"goal_meco": "Cruza el puente de la ermita y llega a Meco. A Meco, no a su estación",
	"goal_hogaza": "Gana el Sello de la Hogaza en la tahona de Meco",
	"got_barca": "¡Recibes la barca hinchable! Con ella cruzas ríos y lagunas. Se hincha sola: en este pueblo el aire sobra.",
	"sign_galiana": "CAÑADA REAL GALIANA. Vía pecuaria. Preferencia de paso: 1.º ovejas, 2.º ovejas, 3.º usted.",
	"sign_apeadero": "LEJANÍAS · MECO (apeadero). A Meco: 3 km. No es una errata.",
	"sign_llanos_1": "MECO 3 km.",
	"sign_llanos_2": "MECO 2,9 km. Ánimo.",
	"sign_laguna": "LAGUNA DE EL LISTÓN. Solo existe cuando llueve. Hoy: no existe.",
	"sign_llanos_3": "MECO 2 km. La iglesia se ve desde hace una hora. No se acerca.",
	"sign_llanos_4": "MECO 1 km. Ahora sí. Casi.",
	"sign_meco": "MECO. Ha llegado usted. No se lo esperaba ni Meco.",
	"sign_asuncion": "IGLESIA. Se ve desde toda la llanura. Desde aquí, tan cerca, no cabe en la vista.",
	"sign_tahona": "TAHONA. El pan de Meco se llevaba a Alcalá, a Guadalajara y a Madrid. Ahora viene usted a por él, que es más cómodo.",
	"sign_mar": "PARAJE DE «EL MAR». Secano. El nombre se lo puso un optimista.",
	"sign_barca": "Una barca hinchable, plegada, con la etiqueta puesta. Al lado, dos remos sin estrenar y un flotador de pato.",
	"sign_horno": "El horno. Leña de encina. Encendido desde antes de que nacieras; apagado, nunca.",
	"rebano_face": "Un rebaño de ovejas ocupa el paso y te mira sin ningún interés. ¿Quién las mueve?",
	"rebano_hint": "Un rebaño ocupa el paso. Si una técnica de agua llenara el abrevadero, irían a beber; con una de planta brotaría hierba al otro lado.",
	"rebano_strength": "Un rebaño ocupa el paso. A tus lillomon aún les falta fuerza para convencer a una oveja. A cuarenta, ni te cuento.",
	"rebano_opened": "%s usa %s. ¡Las ovejas se van todas a una, como si lo hubieran decidido ellas!",
	"bandada_face": "Una bandada de gorriones se come la siembra y no deja pasar. ¿Quién la espanta?",
	"bandada_hint": "Una bandada de gorriones no deja pasar. Una técnica de oscuridad los asustaría, y una de viento se los llevaría.",
	"bandada_strength": "Una bandada de gorriones no deja pasar. A tus lillomon aún les falta fuerza para espantarla.",
	"bandada_opened": "%s usa %s. ¡Los gorriones se van al campo de al lado, que es de otro!",
	"horno_face": "Un horno de pan antiguo, de adobe, frío y con la puerta atrancada. ¿Quién lo enciende?",
	"horno_hint": "Un horno de pan antiguo, frío desde hace cincuenta años. Haría falta una hornada de las de antes: la Hornada de un Hornazo.",
	"horno_opened": "%s usa %s. ¡El horno ruge, la puerta salta y sale olor a pan de hace cincuenta años!",
	"found_bandada": "¡A los pies del espantapájaros había un zurrón: dos tortillas y dos cantimploras! A la mochila.",
	"found_horno": "¡Dentro del horno, recién hechas no se sabe cómo: cuatro tortillas y dos bocatas! A la mochila. No lo pienses mucho.",
	"saw_avutarca": ["Un pájaro del tamaño de una furgoneta cruza la carretera sin mirar. Lleva el secano pintado en las plumas y la cola encendida como un rastrojo.", "Se para. Te mira de arriba abajo. Decide que no eres nada. Sigue."],
	"pastor_galiana": ["Por la cañada mandan las ovejas. Yo las sigo y hago como que decido."],
	"pastor_galiana_lost": ["Beee. Perdón. Se pega."],
	"pastor_galiana_after": ["Si les llenas el abrevadero, se apartan. Si no, da la vuelta por el pasto. Ellas de ahí no se mueven hasta San Miguel."],
	"pastor_galiana_after_2": ["Antes bajaban por aquí hasta Madrid. Ahora en Madrid hay otra clase de rebaños."],
	"segadora": ["Cosecho de sol a sol. Y el sol, este año, hace horas extra."],
	"segadora_lost": ["Me has segado."],
	"segadora_after": ["Con el calor salen los Chicharrines. Si cantan todos a la vez es que pasa de cuarenta. Cantan todos a la vez."],
	"trashumante": ["Voy de Soria a Extremadura andando. Salí en octubre. De qué octubre, ya no lo sé."],
	"trashumante_lost": ["Pues sigo andando."],
	"trashumante_after": ["La cañada mide setenta y cinco metros de ancho. Lo dice la ley. Las ovejas la usan entera."],
	"revisor_meco": ["Apeadero de Meco. Meco no está aquí. La estación la pusieron donde les venía bien a las vías, no a Meco."],
	"viajera_apeadero": ["He bajado en Meco para ir a Meco. Llevo andado un kilómetro y sigo en la estación de Meco."],
	"viajera_apeadero_lost": ["Y encima he perdido el autobús. No hay autobús."],
	"viajera_apeadero_after": ["Los relojes de este andén dan cada uno una hora. De noche se bajan del poste y se dan un paseo. Yo ya no pregunto qué hora es."],
	"abuelo_fuente": ["La fuente de la Alameda no se ha secado nunca. Este mes sale a borbotones, como si alguien empujara el agua desde abajo."],
	"abuelo_fuente_2": ["Yo vengo a la estación a ver pasar los trenes. Hay días que acierto."],
	"rival_meco": ["…No digas nada.", "Cogí el tren a Meco para adelantarte. El tren llegó. Tarde, pero llegó. Y Meco no estaba.", "Llevo desde ayer esperando otro tren que me lleve de la estación de Meco a Meco. Dicen que no existe. ¡Pelea, que estoy que muerdo!"],
	"rival_meco_no": ["¿No? Pues siéntate. Hay banco para los dos. El próximo tren pasa «en breve»."],
	"rival_meco_lost": ["…Vale.", "Oye. ¿Tú vas andando a Meco? ¿Tres kilómetros? …¿Puedo ir detrás? No contigo. Detrás.", "Da igual. Me vuelvo a Coslada, cojo la bici y me voy a Vallecas. Allí la estación está DENTRO del sitio. Lo he mirado."],
	"rival_meco_won": ["¡JA! ¡Por fin sale algo bien en esta estación!", "Vuelve cuando quieras. Yo voy a estar aquí. Por lo visto, bastante."],
	"corredor_llanos": ["Entreno aquí porque es llano. Lo malo es que nunca sé cuánto llevo: es todo igual."],
	"corredor_llanos_lost": ["Flato."],
	"corredor_llanos_after": ["¿Ves la iglesia? Yo también. Desde que salí. No hay manera de que se acerque."],
	"ornitologa": ["¡No te muevas! Avutardas. Pesan como un niño de seis años y vuelan. Yo peso más y no vuelo. No es justo."],
	"ornitologa_lost": ["Se han espantado. Ellas y yo."],
	"ornitologa_after": ["Anoche cruzó la carretera una avutarda como un autobús. La apunté en el cuaderno. Luego taché el cuaderno entero."],
	"ornitologa_after_2": ["Cuando llueve sale la laguna, y en la laguna un bicho que duerme en el barro desde la última vez. Charquín, lo llaman."],
	"ciclista_llanos": ["Viento de cara. Aquí siempre. Dicen que en Meco el viento da la vuelta contigo para no dejarte solo."],
	"ciclista_llanos_lost": ["Viento de cara y derrota de frente."],
	"ciclista_llanos_after": ["Al final del camino, entre unas peñas, hay un horno de pan de los de antes. Frío desde hace cincuenta años. Haría falta una hornada de verdad para despertarlo."],
	"vecina_meco": ["¿Vienes andando de la estación? Criatura. Aquí decimos: «quien va a la estación de Meco conoce Meco y la provincia»."],
	"vecina_meco_2": ["El pan sube solo desde hace semanas. Candela dice que es la masa madre. La masa madre dice que ella no ha sido."],
	"jubilado_meco": ["Tenemos un paraje que se llama El Mar. Y una barca, en la tahona. Lo que no tenemos es agua. Somos un pueblo previsor."],
	"jubilado_meco_2": ["Cuando zumba el suelo se me mueve la dentadura en el vaso. Ya la dejo puesta."],
	"nino_meco": ["En fiestas pasan carrozas por esta plaza. El resto del año pasa mi abuelo."],
	"nino_meco_2": ["Yo de mayor quiero ser panadero. O dormir. Las dos cosas no se puede."],
	"repartidora": ["Reparto el pan en bici. A Alcalá, veinte minutos. A la estación de Meco, media hora. Mira si está lejos."],
	"repartidora_lost": ["Se me ha enfriado el pan."],
	"repartidora_after": ["La jefa hornea a las cuatro de la mañana y los suyos son todos madrugadores. Si le llevas un trasnochador, vas con ventaja. Yo no he dicho nada."],
	"guardia_villanueva": ["Por ahí se va a Villanueva de la Torre. Eso ya es Guadalajara: otra provincia, otros sellos.", "Primero gana la Liga. Luego hablas con el guardia de allí. Si lo encuentras."],
	"amasador": ["Amaso desde las tres. A estas horas ya no sé si la masa soy yo."],
	"amasador_lost": ["Me he quedado sin fuerza. Como la harina floja."],
	"amasador_after": ["Últimamente la masa sube sin levadura. Tiembla el suelo, y sube. Nos ahorramos un dineral y dormimos fatal."],
	"hornera": ["Meto y saco palas de un horno a doscientos cincuenta grados. Tú a mí no me das calor."],
	"hornera_lost": ["Me has sacado del horno antes de tiempo."],
	"hornera_after": ["A la jefa se le gana con agua o con tierra, como a cualquier lumbre. No se lo digas. Ya lo sabe, y le da igual."],
	"candela": ["Candela, panadera. Enciendo el horno a las cuatro, y a las siete medio corredor desayuna de lo mío.", "¿El Sello de la Hogaza? Sale del horno como todo: cuando está, y ni un minuto antes."],
	"candela_wait": ["Antes de la hornada va el amasado: Cosme y Luci. Aquí nada entra al horno sin pasar por sus manos."],
	"candela_no": ["Pues vuelve cuando tengas hambre de verdad."],
	"candela_lost": ["Me has dejado como un pan sin sal. Bien hecho, y me duele decirlo.", "Venga esa credencial. El Sello de la Hogaza se pone en caliente.", "Y llévate la barca. Sí, la barca. La compramos para la laguna de El Listón el año que llovió. No ha vuelto a llover. Está sin estrenar."],
	"candela_after": ["La masa me sube sola cada vez que zumba el suelo. Y zumba a sus horas: a las cuatro, a las doce y a las ocho. Como los turnos de una fábrica.", "Eso no es un animal, criatura. Eso es una máquina. Y en esta comunidad las máquinas las tienen todas en Madrid."],
	"candela_after_2": ["El octavo sello está en Rivas, en las lagunas: Jarama abajo desde Mejorada. En barca, que para eso te la llevas."],
	"page_chicharrin": "Ninfa de chicharra. Empieza a cantar a los treinta y cinco grados. Los del tiempo se fían más de ella que del termómetro.",
	"page_achicharron": "Canta tan fuerte que tuesta el aire. Donde se posa a mediodía, por la tarde hay una calva en el trigo.",
	"page_caniculon": "Su zumbido es la siesta misma. Cuando abre las alas, el horizonte se pone a temblar.",
	"page_retrasin": "Reloj de andén que nunca marca la hora buena. Según su carácter, de mayor adelanta, atrasa o se para.",
	"page_adelanton": "Va cinco minutos por delante de todo el mundo. Llega a los sitios antes de que abran, y se enfada.",
	"page_paradon": "Se paró a las doce de un día cualquiera y decidió que así estaba bien. Acierta la hora dos veces al día.",
	"page_retrason": "Cada esfera marca una hora y ninguna es. Cuando por megafonía dicen «en breve», sonríe.",
	"page_charquin": "Duerme años enterrado en el barro seco de una laguna que solo existe cuando llueve. Despierta con la primera gota.",
	"page_avutarca": "Uno de los Antiguos. Una avutarda del tamaño de una furgoneta, con el secano pintado en las plumas. Cruza las carreteras sin mirar: ella estaba antes.",
```

```gdscript
	# en
	"map_galiana": "Cañada Real Galiana", "map_apeadero": "Meco Halt", "map_llanos": "Plains of El Listón",
	"map_meco": "Meco", "map_tahona": "Candela's Bakery",
	"stamp_hogaza": "Loaf Stamp", "item_barca": "Boat",
	"name_candela": "Candela", "name_amasador": "Cosme", "name_hornera": "Luci", "name_pastor_galiana": "Demetrio", "name_segadora": "Aurora",
	"name_trashumante": "Leandro", "name_viajera_apeadero": "Conchi", "name_corredor_llanos": "Isra", "name_ornitologa": "Blanca",
	"name_ciclista_llanos": "Toni", "name_repartidora": "Mari Luz",
	"goal_meco": "Cross the hermitage bridge and reach Meco. Meco, not its station",
	"goal_hogaza": "Win the Loaf Stamp at the bakery in Meco",
	"got_barca": "You get the inflatable boat! With it you cross rivers and lagoons. It blows itself up: this town has air to spare.",
	"sign_galiana": "CAÑADA REAL GALIANA. Drovers' road. Right of way: 1st sheep, 2nd sheep, 3rd you.",
	"sign_apeadero": "LEJANÍAS · MECO (halt). To Meco: 3 km. This is not a misprint.",
	"sign_llanos_1": "MECO 3 km.",
	"sign_llanos_2": "MECO 2.9 km. Keep going.",
	"sign_laguna": "EL LISTÓN LAGOON. It only exists when it rains. Today: it does not exist.",
	"sign_llanos_3": "MECO 2 km. The church has been in sight for an hour. It is not getting nearer.",
	"sign_llanos_4": "MECO 1 km. This time, yes. Nearly.",
	"sign_meco": "MECO. You have arrived. Not even Meco expected it.",
	"sign_asuncion": "CHURCH. Seen from all over the plain. From here, this close, it does not fit in your eyes.",
	"sign_tahona": "BAKERY. Meco's bread used to be carried to Alcalá, Guadalajara and Madrid. Now you come for it, which is handier.",
	"sign_mar": "THE FIELD CALLED “EL MAR”, THE SEA. Dry farmland. An optimist named it.",
	"sign_barca": "An inflatable boat, folded, with the label still on. Beside it, two unused oars and a duck-shaped float.",
	"sign_horno": "The oven. Holm-oak logs. Lit since before you were born; out, never.",
	"rebano_face": "A flock of sheep fills the way and looks at you with no interest at all. Who moves them?",
	"rebano_hint": "A flock fills the way. If a water technique filled the trough they would go and drink; a plant one would sprout grass on the far side.",
	"rebano_strength": "A flock fills the way. Your lillomon are not strong enough to persuade one sheep yet. Forty, don't ask.",
	"rebano_opened": "%s uses %s. The sheep all leave at once, as if it had been their idea!",
	"bandada_face": "A flock of sparrows is eating the seed and will not let you by. Who scares them off?",
	"bandada_hint": "A flock of sparrows will not let you by. A dark technique would frighten them, and a wind one would carry them off.",
	"bandada_strength": "A flock of sparrows will not let you by. Your lillomon are not strong enough to scare it off yet.",
	"bandada_opened": "%s uses %s. The sparrows move to the next field, which is somebody else's!",
	"horno_face": "An old bread oven of mud brick, cold, its door jammed. Who lights it?",
	"horno_hint": "An old bread oven, cold for fifty years. It would take a batch like the old ones: a Hornazo's Furnace Blast.",
	"horno_opened": "%s uses %s. The oven roars, the door flies open and out comes the smell of bread from fifty years ago!",
	"found_bandada": "There was a shepherd's bag at the scarecrow's feet: two tortillas and two canteens! Into the bag.",
	"found_horno": "Inside the oven, freshly made nobody knows how: four tortillas and two bocatas! Into the bag. Do not think about it too much.",
	"saw_avutarca": ["A bird the size of a van crosses the road without looking. The fields are painted on its feathers and its tail burns like stubble.", "It stops. It looks you up and down. It decides you are nothing. It goes on."],
	"pastor_galiana": ["On the drovers' road the sheep are in charge. I follow them and pretend to decide."],
	"pastor_galiana_lost": ["Baaa. Sorry. It rubs off."],
	"pastor_galiana_after": ["Fill their trough and they move. If not, go round by the pasture. They are not shifting from there before Michaelmas."],
	"pastor_galiana_after_2": ["They used to come down this way as far as Madrid. Madrid has another kind of flock now."],
	"segadora": ["I harvest from sunrise to sunset. And this year the sun is doing overtime."],
	"segadora_lost": ["You have mown me down."],
	"segadora_after": ["The heat brings out the Chicharrines. If they all sing at once it is over forty degrees. They are all singing at once."],
	"trashumante": ["I am walking from Soria to Extremadura. I set out in October. Which October, I no longer know."],
	"trashumante_lost": ["Well, I walk on."],
	"trashumante_after": ["The drovers' road is seventy-five metres wide. The law says so. The sheep use all of it."],
	"revisor_meco": ["Meco halt. Meco is not here. They put the station where it suited the tracks, not where it suited Meco."],
	"viajera_apeadero": ["I got off at Meco to go to Meco. I have walked a kilometre and I am still at Meco station."],
	"viajera_apeadero_lost": ["And I have missed the bus as well. There is no bus."],
	"viajera_apeadero_after": ["Every clock on this platform shows a different time. At night they climb down from their posts and go for a walk. I have stopped asking the time."],
	"abuelo_fuente": ["The fountain of the Alameda has never run dry. This month it comes out in gushes, as if somebody were pushing the water from below."],
	"abuelo_fuente_2": ["I come to the station to watch the trains go by. Some days I am lucky."],
	"rival_meco": ["…Say nothing.", "I took the train to Meco to get ahead of you. The train arrived. Late, but it arrived. And Meco was not there.", "Since yesterday I have been waiting for another train to take me from Meco station to Meco. They say there isn't one. Fight me, I am ready to bite!"],
	"rival_meco_no": ["No? Then sit down. The bench takes two. The next train is due “shortly”."],
	"rival_meco_lost": ["…Fine.", "Listen. Are you walking to Meco? Three kilometres? …Can I follow? Not with you. Behind.", "Never mind. I am going back to Coslada for my bike and on to Vallecas. The station there is INSIDE the place. I checked."],
	"rival_meco_won": ["HA! At last something goes right at this station!", "Come back whenever you like. I will be here. For quite a while, by the look of it."],
	"corredor_llanos": ["I train here because it is flat. The trouble is I never know how far I have gone: it all looks the same."],
	"corredor_llanos_lost": ["Stitch."],
	"corredor_llanos_after": ["See the church? So do I. Ever since I set out. It just will not come any closer."],
	"ornitologa": ["Don't move! Great bustards. They weigh as much as a six-year-old and they fly. I weigh more and I can't. It is not fair."],
	"ornitologa_lost": ["They have taken fright. So have I."],
	"ornitologa_after": ["Last night a bustard the size of a bus crossed the road. I wrote it in my notebook. Then I crossed out the whole notebook."],
	"ornitologa_after_2": ["When it rains the lagoon comes out, and in the lagoon a creature that has slept in the mud since the last time. Charquín, they call it."],
	"ciclista_llanos": ["Headwind. Always, here. They say that in Meco the wind turns round with you so as not to leave you alone."],
	"ciclista_llanos_lost": ["A headwind and a head-on defeat."],
	"ciclista_llanos_after": ["At the end of the road, among some rocks, there is an old bread oven. Cold for fifty years. It would take a real batch to wake it."],
	"vecina_meco": ["You walked from the station? Poor thing. We have a saying: “whoever goes to Meco station gets to know Meco and the province”."],
	"vecina_meco_2": ["The bread has been rising by itself for weeks. Candela says it is the sourdough. The sourdough says it was not her."],
	"jubilado_meco": ["We have a field called The Sea. And a boat, in the bakery. What we have not got is water. We are a village that plans ahead."],
	"jubilado_meco_2": ["When the ground hums, my false teeth move in the glass. I just leave them in now."],
	"nino_meco": ["At the fiestas, floats go through this square. The rest of the year, my grandad does."],
	"nino_meco_2": ["When I grow up I want to be a baker. Or to sleep. You can't do both."],
	"repartidora": ["I deliver the bread by bike. Alcalá: twenty minutes. Meco station: half an hour. That is how far it is."],
	"repartidora_lost": ["My bread has gone cold."],
	"repartidora_after": ["The boss bakes at four in the morning and hers are all early birds. Bring a night owl and you start ahead. I said nothing."],
	"guardia_villanueva": ["That way lies Villanueva de la Torre. That is Guadalajara already: another province, other stamps.", "Win the Last Stage first. Then talk to the guard over there. If you can find him."],
	"amasador": ["I have been kneading since three. By this time I am not sure whether the dough is me."],
	"amasador_lost": ["I have no strength left. Like weak flour."],
	"amasador_after": ["Lately the dough rises without yeast. The ground shakes, and up it goes. We save a fortune and sleep terribly."],
	"hornera": ["I work the peels of an oven at two hundred and fifty degrees. You do not make me sweat."],
	"hornera_lost": ["You have taken me out of the oven too soon."],
	"hornera_after": ["You beat the boss with water or earth, like any fire. Don't tell her. She knows, and she doesn't care."],
	"candela": ["Candela, baker. I light the oven at four, and by seven half the Corredor is having my bread for breakfast.", "The Loaf Stamp? It comes out of the oven like everything else: when it is done, and not a minute before."],
	"candela_wait": ["Before the baking comes the kneading: Cosme and Luci. Nothing goes into this oven without passing through their hands."],
	"candela_no": ["Then come back when you are really hungry."],
	"candela_lost": ["You have left me like bread without salt. Well done, and it hurts to say so.", "Let me have that pass. The Loaf Stamp goes on hot.", "And take the boat. Yes, the boat. We bought it for the lagoon of El Listón the year it rained. It has not rained since. Never used."],
	"candela_after": ["My dough rises by itself every time the ground hums. And it hums on the hour: at four, at twelve and at eight. Like the shifts of a factory.", "That is no animal, child. That is a machine. And in this region the machines are all in Madrid."],
	"candela_after_2": ["The eighth stamp is in Rivas, at the lagoons: down the Jarama from Mejorada. By boat, which is what I gave it to you for."],
	"page_chicharrin": "A cicada nymph. It starts singing at thirty-five degrees. The weather people trust it more than the thermometer.",
	"page_achicharron": "It sings so loud that it toasts the air. Where it sits at noon, by evening there is a bald patch in the wheat.",
	"page_caniculon": "Its hum is the siesta itself. When it opens its wings, the horizon starts to shake.",
	"page_retrasin": "A platform clock that never shows the right time. Depending on its temper, it grows up to run fast, run slow or stop.",
	"page_adelanton": "It runs five minutes ahead of everyone. It gets to places before they open, and takes offence.",
	"page_paradon": "It stopped at twelve on some day or other and decided that was fine. It is right twice a day.",
	"page_retrason": "Each face shows a different time and neither is right. When the loudspeaker says “shortly”, it smiles.",
	"page_charquin": "It sleeps for years buried in the dry mud of a lagoon that only exists when it rains. The first drop wakes it.",
	"page_avutarca": "One of the Old Ones. A bustard the size of a van, with the dry fields painted on its feathers. It crosses roads without looking: it was here first.",
```

### 5.6 Goals

| Key | Shown while |
|---|---|
| `goal_meco` | `yeso` held, `seen_meco` not set |
| `goal_hogaza` | `seen_meco` set, `hogaza` not held |

### 5.7 Tests to write

- The five maps pass the map checks; `llanos` is 60 tiles wide and the minimap still fits it.
- On `galiana` the north exit is reached from the south with no obstacle opened (through the
  pasture's gap) and directly once `rebano_galiana` is; the plot is reached only through
  `bandada_galiana`. `rebano` opens with agua or planta at rank 2, `bandada` with oscuridad or
  viento at rank 2, `horno_llanos` only with `hornada`.
- Candela waits for `amasador` and `hornera`; beating her adds `hogaza` and `has_barca`; with six
  stamps her team is Castañazo 32, Farolera 33, Tortillín 33, Hornazo 34, Achicharrón 35.
- A Retrasín at 34 grows into Adelantón, Paradón or Retrasón by its temperament, and
  `LillomonBestiary.nexts("retrasin")` lists the three; each has its signature. A leader's or
  trainer's team that holds `retrasin` above 33 keeps it as Retrasín (`grown` follows `evolves`).
- The halt's inspector sells tickets; `meco` has no station, and its closed street cannot be
  stepped on.
- The glimpse on the plain plays once and sets `saw_avutarca`. Izan waits at the halt from the
  first visit until he is beaten.
- Every new species can be met or grown, with both page texts; `charquin` only as the rare one of
  `llanos`.
- Reference team at 35 with one Agua and one Tierra creature beats Candela on normal about three
  times in four.

### 5.8 Built, and how it differs from the above

- The halt stands in an industrial estate drawn by code (two warehouses, a lorry, a roundabout
  with nothing on it, no company names), with MECO in big letters on the platform and nothing of
  the town in sight. Along the plain five signs read "3 km", "3 km", "not so far now", "3 km" and
  "you can see the bell tower, if you stand on something"; a walker rests on a bench and a
  trainer (`acampado`) has pitched a tent half way. The inspector, a neighbour in the town and
  Izan each tell the same joke from their side, and the inspector says the bike makes it
  bearable. The map is no longer than designed: the joke is read and seen. It is about the
  distance, never the town or its people.
- `meco` is 30×27: a southern quarter was added below the square, with two padel courts
  (`padel_6`, glass and mesh, no names or marks) and an ordinary trainer beside them, and
  **Chalet Lillomon** (`chalet`), an invented house one goes into, with a carved Parlotín on its
  wooden sign. The house of the north row beside the church is **Pan-Era** (`pan_era`), a café
  one goes into, with a sign that says only its name: a counter of glazed doughnuts, flour
  sacks, a cuckoo clock, plants, a blackboard and a poster of the ages of bread, from which the
  name comes (bread and era): an invented place, arranged as no real room is. Nobody serves in it; the doughnuts heal the team once a day
  for nothing and are no place to wake at, so the vet two doors away keeps her use.
- In the chalet: Arturo, the sixth trainer of a leader's grade (`lillomon-gang.md`); a baby in a
  pram with a Parlotín, whose "fight" is a scene of a few lines (`plays` on the npc: no team, no
  fight screen, nothing of the game changes); figures, cushions, a perch and a note from whoever
  lives there, who is out feeding lillomon and has no name or trade.
- Not built: Lejanías from the halt, the glimpse of Avutarca, any use for the boat, `goal_rivas`.
  The game closes at this stamp: Candela says the river is running too high for the boat.
- The eight creatures are in `PLANNED` with stand-ins (Chicharrín's line: Chivasco's, whose
  figures are nearly the same form by form; Retrasín: Bidoncol, its three ends: Radiogrillo,
  Somierana, Extravión; Charquín: Barbazo). Lines of talk that described them are neutral until
  they are drawn.
- Teams as built, after measuring: Candela leads four, Castañazo 29, Tortillín 30, Farolera 31
  and Achicharrón 35 (the five of 5.3 were a wall for a careless player); her bakers, the
  reaper and the cyclist of the plain stand one to three levels lower than in 5.3, and Izan
  brings three and his own at 30.
- People without a fight figure of their own borrow one: the shepherd the rower's, the drover
  the traveller's, the passenger and the birdwatcher the explorer's, the delivery girl the
  skater's.

<!-- S6 -->
## 6. Stamp 8: Rivas-Vaciamadrid

Mejorada's south road ends at a jetty that has waited since stamp 2. With the boat, the Jarama
carries the player down between reed beds to a lagoon that was a gravel pit, a hamlet of people
who whisper so as not to scare the birds, and a hide on stilts where the leader has kept count of
everything with feathers for thirty years. She gives the shears, because the reeds have been
winning. West, under cliffs, the road to the city is closed by the same reeds.

**Unverified, all of it.** No town study covers Rivas. What is used here is what the plan says
("lagoons and cliffs by the Jarama, south of Mejorada, on the way to the city") and four things
taken as common knowledge that must be checked before the chapter is built: that the lagoons are
flooded gravel pits; that one is called El Campillo; that the cliffs (`cortados`) stand over the
river; that there is a visitors' centre. If any is wrong, the names on the signs change and the
maps do not. The town's modern half (the housing, the metro) is left out on purpose.

**Changes to `mejorada`**: `guardia_velilla` goes; the tiles `[19, 19]` and `[20, 19]` become
exits to `riosur` (land `[11, 1]` and `[12, 1]`) with `"item": "barca"` (E2).

### 6.1 Maps

| Id | Real place (unverified) | Size | What is on it | Exits |
|---|---|---|---|---|
| `riosur` | the Jarama below Mejorada | 24×24 | route by boat (`"boat": true`, E6): reeds line both edges, so the only way from the north jetty to the south one is the water; two walls of reeds make the river an S; landings on an island (a find), a beach on the east (the angler) and a meadow on the west, all with grass; a backwater behind a reed wall (`carrizo`: metal or planta, rank 2) with a cool box afloat; 3 trainers, two of them afloat | N `mejorada` (asks for `barca`), S `rivas` |
| `rivas` | the lagoon of El Campillo | 30×20 | town: shop, vet, visitors' centre, the lagoon inside its reeds with a jetty, the hide's door, the glimpse of Martinebla, 1 trainer; fishing | N `riosur`, W `cantiles`, door `observatorio` |
| `observatorio` | invented: a bird hide on stilts | 11×9 | Reme after her two counters; everybody whispers | `rivas` |
| `cantiles` | the cliffs over the river | 28×20 | route: the road under the cliff, stairs up to the cliff top (a bank), a gap in the top only Maraña bridges (side reward), meadows, the river below; the works notice; 3 trainers; fishing | E `rivas`, W `valdecarros` (asks for `carrizo`) |

On `riosur` the two kayakers stand on water: they are met from the boat. `rivas` is not a boat
map: its lagoon is looked at and fished.

```gdscript
	"riosur": {
		"rows": [
			"TTTTTTTTTTTaaTTTTTTTTTTT",
			"T..........aa..........T",
			"T.v........aa.......T..T",
			"T.........saa..........T",
			"TjwwwwwwwwwkkwwwwwwwwwjT",
			"TjwwwwwwwwwwwwwwwwwwwwjT",
			"TjwwwwwwwwwwwwwwwwwwwwjT",
			"TjwwwwwwwwwwwwwwwwwwwwjT",
			"TjjjjjjjjjjjjjjjwwwwwwjT",
			"TjwwwwwwwwwwwwwwwwwwwwjT",
			"Tjwwwwwww,,O..wwww,,,.jT",
			"Tjwwwwwww,,...wwww,,,.jT",
			"TjwwwwwwwwwwwwwwwwwwwwjT",
			"TjwwwwwwjjjjjjjjjjjjjjjT",
			"TjwwwwwwwwwwwjjjjjjjjjjT",
			"Tj,,,wwwwwwwwjwwwwwwwwjT",
			"Tj,,,wwwwwwwwwwwwwwwwwjT",
			"Tj,,,wwwwwwwwjwwwwwwwwjT",
			"TjwwwwwwwwwwwjjjjjjjjjjT",
			"TjwwwwwwwwwkkwwwwwwwwwjT",
			"T..........aa..........T",
			"T....o.....aas....v....T",
			"T..........aa..........T",
			"TTTTTTTTTTTaaTTTTTTTTTTT",
		],
		"exits": [{"at": [11, 0], "to": "mejorada", "land": [19, 18]}, {"at": [12, 0], "to": "mejorada", "land": [20, 18]}, {"at": [11, 23], "to": "rivas", "land": [14, 1]}, {"at": [12, 23], "to": "rivas", "land": [15, 1]}],
		"npcs": [
			{"id": "piraguista_sur", "at": [17, 6], "actor": "piraguista", "facing": "left", "team": [["anadon", 34], ["libelin", 34]], "gives": "cantimplora"},
			{"id": "remera", "at": [7, 16], "actor": "remero", "facing": "right", "team": [["juncalin", 34], ["barbazo", 35]], "gives": "bocata"},
			{"id": "pescadora_sur", "at": [19, 10], "actor": "pescador", "facing": "left", "team": [["gravilla", 35], ["acequion", 35]], "gives": "tortilla"},
		],
		"finds": [{"id": "find_remanso", "at": [18, 16], "item": "tortilla", "gives": {"tortilla": 3, "chupete": 1}, "text": "found_remanso"}, {"id": "find_isla_sur", "at": [13, 11], "item": "cantimplora"}],
		"obstacles": [{"id": "carrizo_riosur", "at": [13, 16], "kind": "carrizo", "elements": ["metal", "planta"], "rank": 2}],
		"signs": [{"at": [10, 3], "text": "sign_riosur"}, {"at": [13, 21], "text": "sign_desembarco"}], "pictures": {},
		"boat": true,
		"fish": {"wild": ["barbazo", "gravilla", "pinzarro"], "rare": "alcionin", "levels": [31, 34]},
		"wild": ["juncalin", "libelin", "anadon", "gravilla"], "night": ["trasnochon"], "rare": "alcionin", "levels": [31, 34],
	},
```

```gdscript
	"rivas": {
		"rows": [
			"TTTTTTTTTTTTTTaaTTTTTTTTTTTTTT",
			"T.............aa.............T",
			"T.RRRR..RRRR..aa..RRRRR..RRRRT",
			"T.RRRR..RRRR..aa..RRRRR..RRRRT",
			"T.BWDB..BWDB..aa..BWDWB..BWDBT",
			"Ts.aa.....a...aas...a......a.T",
			"aaaaaaaaaaaaaaaaaaaaaaaaaaaaaT",
			"aaaaaaaaaaaaaaaaaaaaaaaaaaaaaT",
			"T..........s.......a.........T",
			"T.jjjjjjjkkjjjjjjj.a.......b.T",
			"T.jwwwwwwwwwwwwwwj.a.RRRRR...T",
			"T.jwwwwwwwwwwwwwwj.a.RRRRR...T",
			"Tojwwwwwwwwwwwwwwj.a.BWDWB..TT",
			"T.jwwwwwwwwwwwwwwjha...a.....T",
			"T.jwwwwwwwwwwwwwwj.a...as....T",
			"T.jwwwwwwwwwwwwwwj.aaaaaaaaaaT",
			"T.jwwwwwwwwwwwwwwj..,,,,,,,,.T",
			"T.jjjjjjjjjjjjjjjj..o,,,,,,,.T",
			"T............................T",
			"TTTTTTTTTTTTTTTTTTTTTTTTTTTTTT",
		],
		"exits": [{"at": [14, 0], "to": "riosur", "land": [11, 22]}, {"at": [15, 0], "to": "riosur", "land": [12, 22]}, {"at": [0, 6], "to": "cantiles", "land": [26, 9]}, {"at": [0, 7], "to": "cantiles", "land": [26, 10]}, {"at": [23, 12], "to": "observatorio", "land": [5, 7]}],
		"npcs": [
			{"id": "tendera_rivas", "at": [4, 5], "actor": "tendera", "facing": "down", "name": "tendera", "shop": ["pipas", "palomitas", "chupete", "bocata", "tortilla", "cantimplora"]},
			{"id": "vet_rivas", "at": [10, 5], "actor": "veterinaria", "facing": "down", "name": "vet", "vet": true},
			{"id": "guia_rivas", "at": [20, 5], "actor": "exploradora", "facing": "down", "name": "guia_rivas", "says": "guia_rivas"},
			{"id": "vecino_rivas", "at": [26, 8], "actor": "vecino", "facing": "left", "name": "vecino", "says": "vecino_rivas"},
			{"id": "nina_rivas", "at": [12, 8], "actor": "nina", "facing": "down", "name": "nina", "says": "nina_rivas"},
			{"id": "fotografo", "at": [18, 10], "actor": "viajero", "facing": "left", "team": [["libelin", 35], ["alcionin", 35], ["anadon", 36]], "gives": "palomitas"},
			{"id": "jubilada_rivas", "at": [22, 16], "actor": "jubilada", "facing": "up", "name": "jubilada", "says": "jubilada_rivas"},
		],
		"finds": [{"id": "find_rivas", "at": [28, 17], "item": "tortilla"}],
		"sightings": [{"id": "martinebla", "at": [9, 8], "species": "martinebla", "text": "saw_martinebla"}],
		"signs": [{"at": [16, 5], "text": "sign_rivas"}, {"at": [11, 8], "text": "sign_laguna_campillo"}, {"at": [24, 14], "text": "sign_observatorio"}, {"at": [1, 5], "text": "sign_cortados"}], "pictures": {"2,2": "shop_4", "8,2": "vet_4", "18,2": "centro_5", "25,2": "casa_4", "21,10": "observatorio_5"},
		"fish": {"wild": ["barbazo", "gravilla", "libelin"], "rare": "alcionin", "levels": [32, 35]},
		"wild": [], "night": [], "rare": "", "levels": [0, 0],
	},
```

```gdscript
	"observatorio": {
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
		"exits": [{"at": [5, 8], "to": "rivas", "land": [23, 13]}],
		"npcs": [
			{"id": "reme", "at": [5, 2], "actor": "reme", "facing": "down", "team": [["anadon", 36], ["barbazo", 37], ["graveron", 37], ["acequion", 38], ["espadanon", 39]], "stamp": "carrizo", "key": "tijeras", "scene": "observatorio", "needs": ["anillador", "censista"]},
			{"id": "anillador", "at": [3, 4], "actor": "aprendiz", "facing": "down", "team": [["libelin", 35], ["anadon", 36]]},
			{"id": "censista", "at": [7, 4], "actor": "aprendiza", "facing": "down", "team": [["juncalin", 35], ["graveron", 37]]},
		],
		"signs": [{"at": [9, 6], "text": "sign_cuaderno"}, {"at": [4, 1], "text": "sign_ventanuco"}], "pictures": {},
		"looks": {"5": "ventanuco", "4": "lamina_aves", "6": "telescopio", "2": "botas_agua", "1": "tijeras_podar", "3": "cuaderno_campo"},
		"wild": [], "night": [], "rare": "", "levels": [0, 0],
	},
```

```gdscript
	"cantiles": {
		"rows": [
			"TTTTTTTTTTTTTTTTTTTTTTTTTTTT",
			"Tiiiiiiii^iiiiiiiiiiiiiiiiiT",
			"Tiiiiiiii^iiii::::iiiiiioiiT",
			"Tiiiiiiiiiiiii::::iiiiiiiiiT",
			"TiiiOiiii^iiii::::iiiiiiiiiT",
			"Tiiiiiiii^iiiiiiiiiiiiiiiiiT",
			"T^^^^^^^^^^^^^^^^^^^Q^^^^^^T",
			"T..........................T",
			"T.s...o..............sv....T",
			"aaaaaaaaaaaaaaaaaaaaaaaaaaaa",
			"aaaaaaaaaaaaaaaaaaaaaaaaaaaa",
			"T...........T.s............T",
			"T.,,,,,,,,......,,,,,,,,.b.T",
			"T.,,,,,,,,......,,,,,,,,...T",
			"TjjjjjjjjjjjkkjjjjjjjjjjjjjT",
			"TwwwwwwwwwwwwwwwwwwwwwwwwwwT",
			"TwwwwwwwwwwwwwwwwwwwwwwwwwwT",
			"TwwwwwwwwwwwwwwwwwwwwwwwwwwT",
			"TwwwwwwwwwwwwwwwwwwwwwwwwwwT",
			"TTTTTTTTTTTTTTTTTTTTTTTTTTTT",
		],
		"exits": [{"at": [27, 9], "to": "rivas", "land": [1, 6]}, {"at": [27, 10], "to": "rivas", "land": [1, 7]}, {"at": [0, 9], "to": "valdecarros", "land": [30, 8], "stamp": "carrizo"}, {"at": [0, 10], "to": "valdecarros", "land": [30, 9], "stamp": "carrizo"}],
		"npcs": [
			{"id": "escaladora", "at": [22, 3], "actor": "exploradora", "facing": "left", "team": [["vencejet", 35], ["gravilla", 36]], "gives": "cantimplora"},
			{"id": "geologa_cantiles", "at": [12, 8], "actor": "joven", "facing": "down", "team": [["lagarrisco", 35], ["cristalejo", 36]], "gives": "bocata"},
			{"id": "pastor_cantiles", "at": [5, 11], "actor": "pastor", "facing": "up", "team": [["hornazo", 35], ["raposal", 36], ["alpargaton", 36]], "gives": "tortilla"},
		],
		"finds": [{"id": "find_cortado", "at": [2, 2], "item": "tortilla", "gives": {"tortilla": 3, "bocata": 3}, "text": "found_cortado"}, {"id": "find_cantiles", "at": [25, 4], "item": "palomitas"}],
		"obstacles": [{"id": "cortado_cantiles", "at": [9, 3], "kind": "cortado", "technique": "urdimbre"}],
		"signs": [{"at": [21, 8], "text": "sign_cantiles"}, {"at": [2, 8], "text": "sign_valdecarros"}, {"at": [14, 11], "text": "sign_obras"}], "pictures": {},
		"fish": {"wild": ["barbazo", "gravilla"], "rare": "alcionin", "levels": [33, 35]},
		"wild": ["gravilla", "vencejet", "raposal", "juncalin"], "night": ["trasnochon"], "rare": "miliarin", "levels": [32, 35],
	},
```

### 6.2 Story beats

1. The jetty at Mejorada. The boat inflates itself. Goal: `goal_rivas`.
2. Down the river: the current does the work, the reeds decide the way. A kayaker who trains for
   a race nobody has called.
3. Rivas: a sign asks for silence and everybody obeys, the dogs included. At the jetty, in the
   mist, **Martinebla** stands on one leg on the water, looks at the player, and is mist again
   (`saw_martinebla`).
4. The hide: the ringer and the counter, then Reme, all in whispers; the fight is the only loud
   thing that has happened there since 1994. Goal: `goal_carrizo`.
5. She stamps the pass without a sound and hands over the shears. She has measured the rings the
   hum draws on the lagoon: they come from the north-west, some fifteen kilometres, "under the
   Puerta del Sol or under the bar next door".
6. The cliffs road: a works notice names the thing for the first time. "TUNNEL OF LEJANÍAS TO
   SOL. Machine: La Puntual. End of works:" three dates crossed out and "shortly". Goal:
   `goal_vallecas` (section 7).

### 6.3 People and teams

Leader levels are written for seven stamps held.

| Id (name) | Actor | Where | Team | Gives |
|---|---|---|---|---|
| `reme` (Reme), leader | `reme` (new art) | `observatorio` | anadon 36, barbazo 37, graveron 37, acequion 38, espadanon 39 | stamp `carrizo`, key `tijeras` |
| `anillador` (Goyo), helper | `aprendiz` | `observatorio` | libelin 35, anadon 36 | — |
| `censista` (Maite), helper | `aprendiza` | `observatorio` | juncalin 35, graveron 37 | — |
| `piraguista_sur` (Dani) | `piraguista` | `riosur`, afloat | anadon 34, libelin 34 | cantimplora |
| `remera` (Olga) | `remero` | `riosur`, afloat | juncalin 34, barbazo 35 | bocata |
| `pescadora_sur` (Encarna) | `pescador` | `riosur` | gravilla 35, acequion 35 | tortilla |
| `fotografo` (Julián) | `viajero` | `rivas` | libelin 35, alcionin 35, anadon 36 | palomitas |
| `escaladora` (Vero) | `exploradora` | `cantiles`, cliff top | vencejet 35, gravilla 36 | cantimplora |
| `geologa_cantiles` (Sara) | `joven` | `cantiles` | lagarrisco 35, cristalejo 36 | bocata |
| `pastor_cantiles` (Anselmo) | `pastor` | `cantiles` | hornazo 35, raposal 36, alpargaton 36 | tortilla |

Reme's plan: every one of hers soaks (`empapado`) and Acequión cashes it in with Crecida;
Graverón takes the Rayo meant for the others badly but stops Fuego dead; Espadañón answers
Tierra and Roca. Rayo and Planta beat her. Libelulón, whose nymph has been the rare bite at the
hermitage since the rod was given, is the reward for whoever raises one for Vallecas.
*Reused lines*: Anadón, Barbazo, Acequión, Vencejet, Cristalejo, Lagarrisco, Hornazo, Raposal,
Alpargatón.

### 6.4 Creatures (8, and the Antiguo)

```gdscript
	"ninfilla": {"name": "Ninfilla", "element": "agua", "don": "arranque", "hp": 40, "attack": 48, "defence": 40, "speed": 60, "techniques": [["mordisco", 1], ["chorro", 1], ["amago", 5], ["calambre", 11], ["buche", 16], ["rafaga", 22], ["descarga", 28], ["rociada", 33]], "catch": 0.4, "evolves": "libelin", "at": 26},
	"libelin": {"name": "Libelín", "element": "agua", "don": "arranque", "hp": 54, "attack": 66, "defence": 54, "speed": 83, "techniques": [["mordisco", 1], ["chorro", 1], ["amago", 5], ["calambre", 11], ["buche", 16], ["rafaga", 22], ["descarga", 28], ["rociada", 33]], "catch": 0.4, "evolves": "libelulon", "at": 40},
	"libelulon": {"name": "Libelulón", "element": "agua", "don": "arranque", "second": "rayo", "hp": 72, "attack": 92, "defence": 70, "speed": 99, "techniques": [["mordisco", 1], ["chorro", 1], ["amago", 5], ["calambre", 11], ["buche", 16], ["rafaga", 22], ["descarga", 28], ["rociada", 33]], "catch": 0.4, "evolves": "", "at": 0},
	"juncalin": {"name": "Juncalín", "element": "planta", "don": "siesta", "hp": 46, "attack": 46, "defence": 52, "speed": 44, "techniques": [["embestida", 1], ["pincho", 1], ["guardia", 5], ["chorro", 10], ["enredo", 15], ["savia", 21], ["buche", 27], ["brio", 33]], "catch": 0.4, "evolves": "espadanon", "at": 36},
	"espadanon": {"name": "Espadañón", "element": "planta", "don": "siesta", "second": "agua", "hp": 82, "attack": 78, "defence": 84, "speed": 50, "techniques": [["embestida", 1], ["pincho", 1], ["guardia", 5], ["chorro", 10], ["enredo", 15], ["savia", 21], ["buche", 27], ["brio", 33]], "catch": 0.4, "evolves": "", "at": 0},
	"gravilla": {"name": "Gravilla", "element": "roca", "don": "tenaz", "hp": 48, "attack": 50, "defence": 58, "speed": 32, "techniques": [["embestida", 1], ["pedrada", 1], ["guardia", 4], ["chorro", 10], ["parapeto", 16], ["lodazo", 22], ["buche", 27], ["polvareda", 32]], "catch": 0.4, "evolves": "graveron", "at": 37},
	"graveron": {"name": "Graverón", "element": "roca", "don": "tenaz", "second": "agua", "hp": 84, "attack": 82, "defence": 92, "speed": 36, "techniques": [["embestida", 1], ["pedrada", 1], ["guardia", 4], ["chorro", 10], ["parapeto", 16], ["lodazo", 22], ["buche", 27], ["polvareda", 32]], "catch": 0.4, "evolves": "", "at": 0},
	"alcionin": {"name": "Alcionín", "element": "agua", "don": "arranque", "second": "luz", "hp": 48, "attack": 58, "defence": 40, "speed": 64, "techniques": [["picotazo", 1], ["chorro", 1], ["destello", 1], ["amago", 6], ["buche", 14], ["contraluz", 20], ["rociada", 26]], "catch": 0.2, "evolves": "", "at": 0},
	"martinebla": {"name": "Martinebla", "element": "agua", "don": "arranque", "second": "oscuridad", "hp": 96, "attack": 98, "defence": 84, "speed": 94, "techniques": [["picotazo", 1], ["chorro", 1], ["susto", 1], ["rociada", 1], ["acecho", 1], ["coco", 1], ["brio", 1]], "catch": 0.0, "evolves": "", "at": 0},
```

```gdscript
	"tornasol": {"es": "Tornasol", "en": "Shimmer Dart", "of": "libelulon", "element": "rayo", "power": [55, 80, 120], "cost": [6, 10, 16], "first": true},
	"espadanazo": {"es": "Espadañazo", "en": "Cattail Whack", "of": "espadanon", "element": "planta", "power": [55, 80, 140], "cost": [6, 10, 16],
		"state": "empapado", "chance": [60, 70, 80]},
	"cantazo": {"es": "Cantazo", "en": "Cobble Crash", "of": "graveron", "element": "roca", "power": [60, 90, 145], "cost": [6, 10, 16], "recoil": 0.15},
	"neblinazo": {"es": "Neblinazo", "en": "Fog Bank", "of": "martinebla", "element": "agua", "power": [65, 95, 150], "cost": [6, 10, 16],
		"state": "deslumbrado", "chance": [50, 60, 70]},
```

| Id | Lives | Look, for the art prompt | Checked against |
|---|---|---|---|
| `ninfilla` | the rare bite of the rod at `ermita` (section 4), from stamp 6 on | A dragonfly nymph: a stubby mud-brown water bug with six short legs, enormous round eyes and three little leaf-shaped tails, a bubble on its nose. | The genre has a dragonfly pair (a green one with red eyes and its giant grown form), both Bicho/Volador and neither aquatic. Ours starts under water as a brown nymph, is Agua and ends Agua/Rayo in blue and yellow. Close in subject, apart in shape, colour and idea. |
| `libelin` | grass of `riosur`; the rod on `rivas` | A slim young dragonfly, pale and still damp, its four wings crumpled like wet paper, clinging to a reed; eyes too big for its head. | as above |
| `libelulon` | — | A large dragonfly with a body banded electric blue and yellow like a live cable, four long glassy wings that shimmer pink to green, eyes like two domes of honeycomb. It hovers level, never looping. | as above |
| `juncalin` | grass of `riosur`, `cantiles` | A single bulrush standing in a puddle: a brown velvet sausage of a head with two calm eyes, on a green stalk with two leaf arms held like a soldier's. | No cattail creature known in the genre leader. |
| `espadanon` | — | A tall clump of bulrushes with one face on the thickest head, which is bursting into white fluff at the top like an untidy wig; leaves like sword blades; roots in a ball of wet mud it carries along. | as above |
| `gravilla` | grass of `riosur`, `cantiles`; the rod | A handful of wet rounded river pebbles in greys and ochres stuck together, the largest carrying two eyes; it rattles when it walks. | The genre's rock with arms and its rolling boulder: ours is many small cobbles and has no arms. |
| `graveron` | — | A heap of river cobbles the size of a small car, hollow on top, the hollow full of clear water with one reed growing in it: a walking gravel pit turned lagoon. Small bright eyes under a brow of flat stones. | The genre's stone giants and its turtle with cannons: no shell, no guns; the water sits still. |
| `alcionin` | rare on `riosur`; rare on the rod | A kingfisher chick: a round turquoise back, an orange belly, a beak a little too long for it that catches the light like a blade. | The genre's water birds are a penguin, a duck, a pelican and a cormorant. No kingfisher among the well-known ones. |
| `martinebla` | glimpsed on `rivas`; Luisín's after the Last Stage | A night heron as tall as a house standing on one leg on the water: hunched, short-necked, a slate-black cap and back, wings of grey that fray into mist at the tips, one round red eye, two long white plumes down its nape that drift like smoke. | The genre's legendary birds (ice, lightning, fire, a silver guardian of the sea, a rainbow one): ours spreads no wings, has no element in its feathers and is hunched and still. |

### 6.5 Texts

Everything said inside the hide is whispered: written in parentheses, lower case after the first
word, and no exclamation marks until somebody loses.

```gdscript
	# es
	"map_riosur": "Jarama abajo", "map_rivas": "Rivas · Laguna de El Campillo", "map_observatorio": "Observatorio de Reme", "map_cantiles": "Los Cantiles",
	"stamp_carrizo": "Sello del Carrizo", "item_tijeras": "Tijeras",
	"name_reme": "Reme", "name_anillador": "Goyo", "name_censista": "Maite", "name_piraguista_sur": "Dani", "name_remera": "Olga",
	"name_pescadora_sur": "Encarna", "name_fotografo": "Julián", "name_escaladora": "Vero", "name_geologa_cantiles": "Sara",
	"name_pastor_cantiles": "Anselmo", "name_guia_rivas": "Guía", "name_jubilada": "Jubilada", "name_tendera": "Tendera",
	"goal_rivas": "Con la barca, baja por el Jarama desde Mejorada hasta Rivas",
	"goal_carrizo": "Gana el Sello del Carrizo en el observatorio de la laguna",
	"road_needs_barca": "EMBARCADERO. De aquí para abajo, solo en barca. Nadando no: hay normas, y hay barbos.",
	"road_needs_carrizo": "El carrizo ha cerrado el camino de Vallecas. Un cartel: «Paso con el Sello del Carrizo. Firmado: el carrizo, no. Reme.»",
	"got_tijeras": "¡Recibes las tijeras de podar! Cortan la maleza que cierra un camino. La maleza vuelve a crecer; tú ya habrás pasado.",
	"sign_riosur": "EMBARCADERO DE MEJORADA. Río abajo: Rivas. Río arriba: remando.",
	"sign_desembarco": "DESEMBARCO. Ate la barca. Si es hinchable, átela mejor.",
	"sign_rivas": "RIVAS · LAGUNAS. Silencio, por favor: las aves descansan. Los vecinos también, pero eso da igual.",
	"sign_laguna_campillo": "LAGUNA DE EL CAMPILLO. Antes, gravera. La hizo una excavadora y la terminaron los patos.",
	"sign_observatorio": "OBSERVATORIO DE AVES. Se entra callado y se sale callado. Lo de en medio, bajito.",
	"sign_cortados": "A LOS CANTILES. Camino de Vallecas. Cuidado con los desprendimientos y con mirar para arriba andando.",
	"sign_cuaderno": "El cuaderno de campo de Reme. Treinta años de aves, una por línea. Última línea: «1 (una). Tamaño: casa. Especie: no».",
	"sign_ventanuco": "Un ventanuco a la altura de los ojos. Fuera, la laguna. La laguna también te mira.",
	"sign_cantiles": "LOS CANTILES. Arriba se sube por la escalera. Abajo se baja solo.",
	"sign_valdecarros": "A VALLECAS POR VALDECARROS. Solares, maleza y la ciudad al fondo.",
	"sign_obras": "OBRAS. Túnel de Lejanías a Sol. Tuneladora: «La Puntual». Fin de obra: ~~2011~~ ~~2015~~ ~~2019~~ en breve. Disculpen las molestias. El zumbido es normal.",
	"carrizo_face": "Una pared de carrizo, más alta que tú y bastante más terca. ¿Quién la abre?",
	"carrizo_hint": "Una pared de carrizo cierra el paso. Una técnica de metal la segaría, y a una de planta le haría caso y se apartaría.",
	"carrizo_strength": "Una pared de carrizo cierra el paso. A tus lillomon aún les falta fuerza para abrirla.",
	"carrizo_opened": "%s usa %s. ¡El carrizo se abre como un telón!",
	"cortado_face": "El cantil se corta: tres metros de nada y luego sigue. ¿Quién tiende algo?",
	"cortado_hint": "Un corte en el cantil, tres metros de aire. Haría falta un hilo de seda de los gordos: la Maraña de una Sedalia.",
	"cortado_opened": "%s usa %s. ¡Un puente de seda de lado a lado! Aguanta. No mires abajo. Aguanta.",
	"found_remanso": "¡En el remanso flotaba una nevera de pescador: tres tortillas y un chupete! A la mochila.",
	"found_cortado": "¡Una mochila de escalador olvidada: tres tortillas y tres bocatas! A la mochila. El escalador, ni rastro: mejor así.",
	"saw_martinebla": ["La niebla del embarcadero tiene una pata. Y un ojo rojo. Es una garza del tamaño de una casa, encogida, de pie sobre el agua.", "Te mira sin prisa. Luego ya no es una garza: es niebla, y se levanta con la mañana."],
	"piraguista_sur": ["Entreno para el descenso del Jarama. No lo han convocado nunca. Cuando lo convoquen, voy a estar muy preparado."],
	"piraguista_sur_lost": ["Me has volcado."],
	"piraguista_sur_after": ["El carrizo hace de pared. Sigue el agua: primero a la derecha, luego a la izquierda. Como la política, pero llegas."],
	"remera": ["Aquí rema la corriente. Yo pongo la cara de esfuerzo."],
	"remera_lost": ["A la deriva."],
	"remera_after": ["Detrás del carrizo de la orilla hay un remanso. Con algo de metal lo siegas. O con algo de planta, que se entienden entre ellos."],
	"pescadora_sur": ["Yo pesco desde la orilla. Los de las piraguas me espantan los peces. Tú vienes en barca. Empezamos mal."],
	"pescadora_sur_lost": ["Se me ha escapado. Era así de grande."],
	"pescadora_sur_after": ["Con caña, aquí sale Barbazo, sale Gravilla y, si madrugas, un pajarillo azul que no es un pez pero pica igual."],
	"guia_rivas": ["(Bienvenido al centro de visitantes. Hablamos bajito por las aves.)", "(La laguna era una gravera. Sacaron la grava, salió el agua, vinieron los patos y ya nadie se atrevió a decirles nada.)"],
	"guia_rivas_2": ["(El observatorio es la caseta de los pilotes. Dentro está Reme. Lleva treinta años contando aves y no ha repetido ninguna.)"],
	"vecino_rivas": ["(Aquí hasta los perros ladran bajito.)", "(Guau.)"],
	"vecino_rivas_2": ["(Desde hace un mes la laguna hace ondas sola. Redondas. Reme las mide con una regla. Nosotros la dejamos.)"],
	"nina_rivas": ["(En el cole nos han dicho que la laguna es artificial.)", "(Los patos no lo saben. No se lo digas.)"],
	"nina_rivas_2": ["(Esta mañana había una garza más alta que mi casa. Mi madre dice que era niebla. La niebla no tiene ojos, mamá.)"],
	"jubilada_rivas": ["(Vengo a pasear. Doy la vuelta a la laguna y ya he visto mundo.)"],
	"jubilada_rivas_2": ["(A Vallecas se va por los cantiles. Ahora no: el carrizo ha cerrado el camino. Reme tiene las tijeras, y tiene carácter.)"],
	"fotografo": ["(Llevo seis horas esperando a un martín pescador. Si me lo espantas, lo arreglamos aquí mismo.)"],
	"fotografo_lost": ["(Se ha ido. El pájaro. Y la tarde.)"],
	"fotografo_after": ["(Lo tengo. Movido. Es una raya azul. La voy a titular «Martín pescador, probablemente».)"],
	"anillador": ["(Anillo aves. Una anilla por pata. Se dejan todas menos una, y no pienso decir cuál.)"],
	"anillador_lost": ["(Me has anillado tú a mí.)"],
	"anillador_after": ["(A la grande no hay quien la anille. No hay anilla. No hay escalera.)"],
	"censista": ["(Yo cuento. Hoy: cuatrocientos doce patos, noventa fochas y un intruso. El intruso eres tú.)"],
	"censista_lost": ["(Apunto: un intruso, cero derrotas suyas, una mía.)"],
	"censista_after": ["(A la jefa se le gana con rayo o con planta. No lo apunto en ningún sitio. Te lo digo y lo niego.)"],
	"reme": ["(Reme. Guardo esta laguna. Treinta años aquí dentro, sin levantar la voz.)", "(¿El Sello del Carrizo? Se gana en silencio. El combate, no: eso va a hacer ruido. Que me perdonen los patos.)"],
	"reme_wait": ["(Primero el anillado y el censo: Goyo y Maite. Aquí todo se cuenta antes de tocarse.)"],
	"reme_no": ["(Mejor. Así no espantamos nada.)"],
	"reme_lost": ["¡PERO BUENO!", "(…Perdón. Treinta años. Se me ha escapado.)", "(Dame la credencial. El Sello del Carrizo se pone sin hacer ruido. Así.)", "(Y llévate las tijeras. Llevo treinta años podando carrizo. Va ganando el carrizo. A ver si tú tienes más suerte camino de Vallecas.)"],
	"reme_after": ["(La laguna hace ondas sola. Las he medido: vienen del noroeste, de unos quince kilómetros.)", "(He puesto la regla en el mapa. Sale debajo de la Puerta del Sol. O del bar de al lado: mi regla no es tan fina.)"],
	"reme_after_2": ["(La garza grande la tengo apuntada en el cuaderno. «Una». Es el único número que me ha temblado en treinta años.)"],
	"escaladora": ["Subo cantiles. Este es de yeso y arcilla: te agarras y te quedas con el agarre en la mano. Por eso me gusta."],
	"escaladora_lost": ["Me he caído. De pie, pero me he caído."],
	"escaladora_after": ["Al fondo el cantil se corta. Tres metros. Yo no salto. Una Sedalia te tiende un hilo y pasas; yo ni con hilo."],
	"geologa_cantiles": ["Esto es un cortado: el río se comió medio cerro y se dejó el otro medio por si acaso."],
	"geologa_cantiles_lost": ["Erosionada."],
	"geologa_cantiles_after": ["¿Has leído el cartel de obras? Yo estudio lo que tarda un río en hacer un valle. Esa obra va más despacio."],
	"pastor_cantiles": ["Mis cabras suben por donde no sube nadie. Luego no saben bajar y subo yo. No sé quién pastorea a quién."],
	"pastor_cantiles_lost": ["Pues hoy bajo yo solo."],
	"pastor_cantiles_after": ["Vallecas queda detrás de aquellos solares. Hace diez años iban a ser pisos. Ahora son de la maleza, y de quien lleve tijeras."],
	"page_ninfilla": "Ninfa de libélula. Vive dos años bajo el agua con cara de pocos amigos. Luego se le pasa.",
	"page_libelin": "Recién salido del agua, con las alas arrugadas. Necesita una hora al sol y que nadie le mire.",
	"page_libelulon": "Sus alas hacen aguas de todos los colores. Caza al vuelo, de frente y sin avisar, como un rayo con ojos.",
	"page_juncalin": "Un junco muy tieso con los pies en remojo. Hace guardia en la orilla y nadie sabe de qué.",
	"page_espadanon": "Espadaña a punto de soltar la pelusa. Cuando estornuda, nieva en agosto.",
	"page_gravilla": "Puñado de cantos de río que decidió ir junto a todas partes. Suena como una maraca.",
	"page_graveron": "Una gravera con patas. Lleva su propia laguna a cuestas, y a veces un pato de visita.",
	"page_alcionin": "Polluelo de martín pescador. Una raya azul sobre el agua: quien lo ve, tarda una semana en callarse.",
	"page_martinebla": "Uno de los Antiguos. Una garza de niebla del tamaño de una casa. Solo se la ve al amanecer, y solo quien no hace ruido.",
```

```gdscript
	# en
	"map_riosur": "Down the Jarama", "map_rivas": "Rivas · El Campillo Lagoon", "map_observatorio": "Reme's Bird Hide", "map_cantiles": "The Cliffs",
	"stamp_carrizo": "Reed Stamp", "item_tijeras": "Shears",
	"name_reme": "Reme", "name_anillador": "Goyo", "name_censista": "Maite", "name_piraguista_sur": "Dani", "name_remera": "Olga",
	"name_pescadora_sur": "Encarna", "name_fotografo": "Julián", "name_escaladora": "Vero", "name_geologa_cantiles": "Sara",
	"name_pastor_cantiles": "Anselmo", "name_guia_rivas": "Guide", "name_jubilada": "Pensioner", "name_tendera": "Shopkeeper",
	"goal_rivas": "With the boat, go down the Jarama from Mejorada to Rivas",
	"goal_carrizo": "Win the Reed Stamp at the hide on the lagoon",
	"road_needs_barca": "JETTY. From here down, by boat only. No swimming: there are rules, and there are barbel.",
	"road_needs_carrizo": "The reeds have closed the road to Vallecas. A notice: “Open to holders of the Reed Stamp. Signed: not the reeds. Reme.”",
	"got_tijeras": "You get the pruning shears! They cut the undergrowth that closes a path. It grows back; by then you are through.",
	"sign_riosur": "MEJORADA JETTY. Downstream: Rivas. Upstream: rowing.",
	"sign_desembarco": "LANDING. Tie up your boat. If it is inflatable, tie it better.",
	"sign_rivas": "RIVAS · THE LAGOONS. Quiet, please: the birds are resting. So are the neighbours, but that does not matter.",
	"sign_laguna_campillo": "EL CAMPILLO LAGOON. Formerly a gravel pit. A digger made it and the ducks finished it.",
	"sign_observatorio": "BIRD HIDE. Come in quietly and leave quietly. In between, keep it down.",
	"sign_cortados": "TO THE CLIFFS. The road to Vallecas. Beware of falling rocks and of looking up while walking.",
	"sign_cuaderno": "Reme's field notebook. Thirty years of birds, one a line. Last line: “1 (one). Size: house. Species: no.”",
	"sign_ventanuco": "A slot at eye height. Outside, the lagoon. The lagoon is looking back.",
	"sign_cantiles": "THE CLIFFS. The way up is the stairs. The way down finds you.",
	"sign_valdecarros": "TO VALLECAS BY VALDECARROS. Empty plots, undergrowth and the city beyond.",
	"sign_obras": "WORKS. Lejanías tunnel to Sol. Boring machine: “La Puntual”. End of works: ~~2011~~ ~~2015~~ ~~2019~~ shortly. We apologise for the inconvenience. The hum is normal.",
	"carrizo_face": "A wall of reeds, taller than you and a good deal more stubborn. Who opens it?",
	"carrizo_hint": "A wall of reeds blocks the way. A metal technique would mow it, and it would listen to a plant one and step aside.",
	"carrizo_strength": "A wall of reeds blocks the way. Your lillomon are not strong enough to open it yet.",
	"carrizo_opened": "%s uses %s. The reeds part like a curtain!",
	"cortado_face": "The cliff top breaks off: three metres of nothing, then it goes on. Who throws something across?",
	"cortado_hint": "A break in the cliff top, three metres of air. It would take a thick silk line: a Sedalia's Silk Snare.",
	"cortado_opened": "%s uses %s. A bridge of silk from side to side! It holds. Do not look down. It holds.",
	"found_remanso": "An angler's cool box was floating in the backwater: three tortillas and a dummy! Into the bag.",
	"found_cortado": "A climber's forgotten rucksack: three tortillas and three bocatas! Into the bag. No sign of the climber: just as well.",
	"saw_martinebla": ["The mist at the jetty has a leg. And a red eye. It is a heron the size of a house, hunched, standing on the water.", "It looks at you, in no hurry. Then it is no longer a heron: it is mist, and it lifts with the morning."],
	"piraguista_sur": ["I am training for the Jarama descent. It has never been held. When it is, I shall be very ready."],
	"piraguista_sur_lost": ["You have capsized me."],
	"piraguista_sur_after": ["The reeds make walls. Follow the water: first right, then left. Like politics, except you get somewhere."],
	"remera": ["The current does the rowing here. I supply the look of effort."],
	"remera_lost": ["Adrift."],
	"remera_after": ["Behind the reeds on the bank there is a backwater. Something metal will mow them. Or something plant: they understand each other."],
	"pescadora_sur": ["I fish from the bank. The kayak lot scare my fish. You come by boat. A bad start."],
	"pescadora_sur_lost": ["It got away. It was this big."],
	"pescadora_sur_after": ["With a rod you get Barbazo here, and Gravilla, and, if you are up early, a little blue bird that is no fish but bites all the same."],
	"guia_rivas": ["(Welcome to the visitors' centre. We keep our voices down for the birds.)", "(The lagoon was a gravel pit. They took out the gravel, the water came up, the ducks moved in and nobody dared say a word to them.)"],
	"guia_rivas_2": ["(The hide is the hut on stilts. Reme is inside. She has been counting birds for thirty years and has not counted one twice.)"],
	"vecino_rivas": ["(Even the dogs bark quietly here.)", "(Woof.)"],
	"vecino_rivas_2": ["(For a month now the lagoon has been making rings by itself. Round ones. Reme measures them with a ruler. We let her.)"],
	"nina_rivas": ["(At school they told us the lagoon is artificial.)", "(The ducks don't know. Don't tell them.)"],
	"nina_rivas_2": ["(This morning there was a heron taller than my house. Mum says it was mist. Mist has no eyes, Mum.)"],
	"jubilada_rivas": ["(I come for a walk. Once round the lagoon and I have seen the world.)"],
	"jubilada_rivas_2": ["(The way to Vallecas is by the cliffs. Not now: the reeds have closed the road. Reme has the shears, and a temper.)"],
	"fotografo": ["(I have waited six hours for a kingfisher. Scare it off and we settle this right here.)"],
	"fotografo_lost": ["(Gone. The bird. And the afternoon.)"],
	"fotografo_after": ["(Got it. Blurred. It is a blue streak. I shall call it “Kingfisher, probably”.)"],
	"anillador": ["(I ring birds. One ring a leg. They all let me except one, and I am not saying which.)"],
	"anillador_lost": ["(You have ringed me.)"],
	"anillador_after": ["(Nobody rings the big one. There is no ring that size. There is no ladder that size.)"],
	"censista": ["(I count. Today: four hundred and twelve ducks, ninety coots and one intruder. The intruder is you.)"],
	"censista_lost": ["(Noted: one intruder, no defeats of theirs, one of mine.)"],
	"censista_after": ["(You beat the boss with lightning or with plants. I am not writing that down anywhere. I tell you and I deny it.)"],
	"reme": ["(Reme. I keep this lagoon. Thirty years in here without raising my voice.)", "(The Reed Stamp? It is won in silence. Not the fight: that will make a noise. May the ducks forgive me.)"],
	"reme_wait": ["(First the ringing and the count: Goyo and Maite. Here everything is counted before it is touched.)"],
	"reme_no": ["(Better so. Nothing gets scared off.)"],
	"reme_lost": ["WELL I NEVER!", "(…Sorry. Thirty years. It slipped out.)", "(Give me the pass. The Reed Stamp goes on without a sound. Like so.)", "(And take the shears. I have been cutting reeds for thirty years. The reeds are winning. See if you have better luck on the road to Vallecas.)"],
	"reme_after": ["(The lagoon makes rings by itself. I have measured them: they come from the north-west, some fifteen kilometres off.)", "(I laid the ruler on the map. It comes out under the Puerta del Sol. Or under the bar next door: my ruler is not that fine.)"],
	"reme_after_2": ["(I have the big heron down in the notebook. “One.” The only number my hand has shaken on in thirty years.)"],
	"escaladora": ["I climb cliffs. This one is gypsum and clay: you grab a hold and the hold comes home with you. That is why I like it."],
	"escaladora_lost": ["I fell. On my feet, but I fell."],
	"escaladora_after": ["Further along the cliff top breaks off. Three metres. I do not jump it. A Sedalia throws a line and you cross; I wouldn't, line or no line."],
	"geologa_cantiles": ["This is a river cliff: the river ate half the hill and left the other half just in case."],
	"geologa_cantiles_lost": ["Eroded."],
	"geologa_cantiles_after": ["Have you read the works notice? I study how long a river takes to cut a valley. Those works are slower."],
	"pastor_cantiles": ["My goats climb where nobody else can. Then they cannot get down and up I go. I am not sure who herds whom."],
	"pastor_cantiles_lost": ["Well, today I go down alone."],
	"pastor_cantiles_after": ["Vallecas is beyond those empty plots. Ten years ago they were going to be flats. Now they belong to the weeds, and to whoever carries shears."],
	"page_ninfilla": "A dragonfly nymph. It lives two years under water looking cross. Then it gets over it.",
	"page_libelin": "Just out of the water, wings still crumpled. It needs an hour in the sun and nobody watching.",
	"page_libelulon": "Its wings shimmer in every colour. It hunts on the wing, head-on and without warning, like lightning with eyes.",
	"page_juncalin": "A very upright rush with its feet in the water. It stands guard on the bank and nobody knows over what.",
	"page_espadanon": "A bulrush about to shed its fluff. When it sneezes, it snows in August.",
	"page_gravilla": "A handful of river pebbles that decided to go everywhere together. It sounds like a maraca.",
	"page_graveron": "A gravel pit on legs. It carries its own lagoon on its back, and now and then a visiting duck.",
	"page_alcionin": "A kingfisher chick. A blue streak over the water: whoever sees one talks about it for a week.",
	"page_martinebla": "One of the Old Ones. A heron of mist the size of a house. Seen only at dawn, and only by those who make no noise.",
```

The crossed-out years in `sign_obras` are drawn struck through by the sign's picture; if the text
box cannot strike through, the line reads "Fin de obra: 2011, 2015, 2019, en breve" /
"End of works: 2011, 2015, 2019, shortly".

### 6.6 Goals

| Key | Shown while |
|---|---|
| `goal_rivas` | `hogaza` held, `seen_rivas` not set |
| `goal_carrizo` | `seen_rivas` set, `carrizo` not held |

### 6.7 Tests to write

- The four maps pass the map checks. `mejorada`'s south exit is closed without `has_barca` and
  says `road_needs_barca`; with it, it lands on `riosur`.
- On `riosur`, with the boat, the south exit is reached from the north with no obstacle opened;
  `find_remanso` only through `carrizo_riosur`; a hero without the boat cannot step on `w` there
  (a save loaded on the map without the flag is put on the nearest land).
- The two trainers afloat stand on `w`, see the hero along the water and fight from the boat.
- `rivas` is not a boat map: `w` is not walked on with the boat.
- Reme waits for `anillador` and `censista`; beating her adds `carrizo` and `has_tijeras`; with
  seven stamps her team is Anadón 36, Barbazo 37, Graverón 37, Acequión 38, Espadañón 39.
- `cantiles`' west exit asks for `carrizo` from this side; from `valdecarros` it is always open.
- The cliff top is left only by its stairs or southwards; `find_cortado` is reached only through
  `cortado_cantiles`, which opens only with `urdimbre`.
- The rod on the three maps gives their `fish` lists; `alcionin` is the rare one of `riosur` and of
  the rod.
- The glimpse at the jetty plays once and sets `saw_martinebla`.
- Reference team at 39 with one Rayo and one Planta creature beats Reme on normal about three
  times in four.

### 6.8 Built, and how it differs from the above

- The four facts marked unverified were checked: the lagoon is a flooded gravel pit, is called El
  Campillo, lies under river cliffs, and has a visitors' centre beside it. The centre in the game
  carries no name.
- The jetty at Mejorada asks for the Loaf Stamp, with which the boat always comes, and says the
  boat's notice; no exit asks for an item (E2 is not built).
- The boat (E6): `"boat": true` on `riosur`, `LillomonMaps.can_step(..., afloat)` and the world's
  `afloat`. Trainers afloat (E19): the kayaker and the rower wait on the water, each in a kayak. The cool box of the backwater lies on an islet.
- The glimpse (E9) is a map's `sightings` with a `picture`: a heron-shaped patch of mist drawn by
  code stands on the lagoon while its two lines are said, once. Martinebla itself is not drawn.
- `cortado_cantiles` is written like the other technique-only obstacles.
- The nine creatures of 6.4 are in `PLANNED` with stand-ins of like figures (Ninfilla's line as
  Chispín's, Juncalín as Aceitún and Espadañón as Siestal, which like it has no rock in it for Rayo to break on, Gravilla's as Torrejín's, Alcionín as Estelilla); their own
  techniques and album pages wait for the drawings. Lines that named them are neutral.
- Two people changed sheet for want of a fight figure: the climber is Sergio (`corredor`) and the
  goatherd carries a rucksack (`viajero`).

<!-- S7 -->
## 7. Stamp 9: Vallecas

**Changed before it was built.** The stamp is given by two leaders at once, Rubén and Fabio,
cousins who have played the same game of darts for years in a neighbourhood bar and cannot agree
on the score; this Rubén is a grown man and nobody in the game links him to the boy of the same
name in San Fernando. One fight against both: one team of six at the most in which their
creatures take turns, each with his own line when his turn comes, one who hits hard (Rubén) and
one patient and precise (Fabio); the type stays Rayo. The crown mark stands over the pair, and
they hand the Neighbourhood Stamp and the wristband over together, arguing about who does it.
Two helpers come before them; a short darts game by code (three throws, one button) is one of the
two ways in, never compulsory, and a helper or the barman may instead ask the player to carry
Fabio the right glass. The bar is invented and plain ("Bar de la Esquina"): zinc counter,
tortilla and bravas, soft drinks, coffee and tapas only, no alcohol, no betting, no brand or
club; a small 3D printer on the counter that is never finished, a row of printed figures and a
printed scoreboard, since Rubén prints everything; Fabio drinks a cola that has to be the normal
one. Paqui stays as the sound technician on the hill, an ordinary trainer on a recoloured sheet.
Art: one fight picture of both and a walking sheet each (3 images) in place of Paqui's three.
Everything below that names Paqui as the leader is read with this change.


West of the cliffs the city begins before it has been built: streets, lamp posts and zebra
crossings laid out for flats that never came, and undergrowth that took the plots instead. The
shears open it. Beyond are the old village of Vallecas with its station (inside the place, as Izan
points out), the avenue, a neighbourhood that throws water at itself every summer, and the park
of the seven hills, where the last leader is setting up the sound for a concert as the sun goes
down. She is the one who knows where the cables go.

Kept from the study: Villa de Vallecas as the old village with its church and Lejanías; the
avenue (Avenida de la Albufera, a public street name); Palomeras as the neighbourhood; the Cerro
del Tío Pío and its seven hills with the view of the whole city at sunset; the summer water fight
as "a water fight", with no name, date or slogan; Valdecarros as the unbuilt development.
**Not used**: the football club, its ground and its colours; any band, singer or venue; the
festival's name and motto; the market's and the bars' names; the metro's brand (a closed mouth
with a guard is all there is). **Unverified**: that Valdecarros lies between Rivas' cliffs and
the Villa (the study places it south-east of the Villa; the map joins them directly).

### 7.1 Maps

| Id | Real place | Size | What is on it | Exits |
|---|---|---|---|---|
| `valdecarros` | Valdecarros | 32×18 | route: a grid of empty streets, a crane over a block still in concrete, five plots of tall grass, a fence across the west with the undergrowth in its one gap (`maleza`: the shears), a site hut behind a shutter (`cierre`: rayo or metal, rank 2) with a find; 5 trainers | E `cantiles`, W `villa` |
| `villa` | Villa de Vallecas | 36×28 | town: Lejanías, the church with its spire, shop, vet, the promenade with two fountains, the air tree; 4 trainers; Izan on the platform | E `valdecarros`, W `albufera` |
| `albufera` | Avenida de la Albufera | 30×18 | a street of blocks under the motorway's bridge: the closed metro mouth and its guard, 4 trainers; no wild creatures | E `villa`, N `tiopio`, S `palomeras` |
| `palomeras` | Palomeras | 26×24 | the neighbourhood's square between brick estates, in the middle of the water fight: 3 trainers with buckets and 2 by the pond; a yard behind a cat that will not move (`gato`: oscuridad or agua, rank 2) with a find; grass | N `albufera` |
| `tiopio` | Cerro del Tío Pío | 30×27 | the park: seven hills, Madrid beyond the railing, a path, four slopes of grass, two flights of stairs to the hilltop (a bank), the stage with Paqui after her two riggers, a corner behind stacked crates only Bidonazo flattens (side reward), the glimpse of Sietelomas; 5 trainers | S `albufera` |

The leader stands outdoors for once: the stage is the `:` ground of the hilltop, drawn as
boards (`looks`), and the fight's backdrop is the city at sunset.

```gdscript
	"valdecarros": {
		"rows": [
			"TTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTT",
			"Tccc.f..aa.....UU.....aa.......T",
			"T....f.laa...........laa.,,,,,.T",
			"T....f..aaaaaaaaaaaaaaaa.,,,,,.T",
			"T.......aa.,,,,,,,,,,.aa.,,,,,.T",
			"Tc.U.f..aal,,,,,,,,,,.aa.,,,,,.T",
			"Tfffff..aa.,,,,,,,,,,.aa.,,,,,.T",
			"T....f..aa............aa..s.O..T",
			"aaaaafaaaaaaaaaaaaaaaaaaaaaaaaaa",
			"aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa",
			"T....fs.aas...........aa.......T",
			"T.,,,f,.aa.,,,,,,,,,,.aa.,,,,,.T",
			"T.,,,f,.aal,,,,,,,,,,.aal,,,,,.T",
			"T.,,,f,.aa.,,,,,,,,,,.aa.,,,,,.T",
			"T.,,,f,.aaaaaaaaaaaaaaaa.,,,,,.T",
			"T.,,,f,.aa............aa.,,,,,.T",
			"T....fo.aa....b.......aa..o....T",
			"TTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTT",
		],
		"exits": [{"at": [31, 8], "to": "cantiles", "land": [1, 9]}, {"at": [31, 9], "to": "cantiles", "land": [1, 10]}, {"at": [0, 8], "to": "villa", "land": [34, 10]}, {"at": [0, 9], "to": "villa", "land": [34, 11]}],
		"npcs": [
			{"id": "aparejador", "at": [20, 7], "actor": "funcionario", "facing": "down", "team": [["somierana", 38], ["torreon", 38]], "gives": "bocata"},
			{"id": "grafitera", "at": [12, 10], "actor": "chavala", "facing": "up", "team": [["garabato", 38], ["tejagato", 38]], "gives": "palomitas"},
			{"id": "chatarrero_valdecarros", "at": [24, 15], "actor": "chatarrero", "facing": "left", "team": [["urracero", 38], ["bidoncol", 39]], "gives": "tortilla"},
		],
		"finds": [{"id": "find_caseta_obra", "at": [2, 4], "item": "tortilla", "gives": {"tortilla": 3, "cantimplora": 3}, "text": "found_caseta_obra"}, {"id": "find_valdecarros", "at": [28, 4], "item": "palomitas"}],
		"obstacles": [{"id": "maleza_valdecarros", "at": [5, 9], "kind": "maleza", "item": "tijeras"}, {"id": "cierre_valdecarros", "at": [5, 4], "kind": "cierre", "elements": ["rayo", "metal"], "rank": 2}],
		"signs": [{"at": [26, 7], "text": "sign_valdecarros_1"}, {"at": [10, 10], "text": "sign_valdecarros_2"}, {"at": [6, 10], "text": "sign_maleza"}], "pictures": {},
		"wild": ["garabato", "achicharron", "raposal", "radiogrillo"], "night": ["trasnochon"], "rare": "atardecin", "levels": [35, 38],
	},
```

```gdscript
	"villa": {
		"rows": [
			"TTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTT",
			"tttttttttttttttttttttttttttttttttttt",
			"tttttttttttttttttttttttttttttttttttt",
			"TppppppppppppppppppppppppppppppppppT",
			"T..RRRR............................T",
			"T..RRRR...RRRRRRR...RRRR...RRRR..o.T",
			"T..BWDB...RRRRRRR...RRRR...RRRR....T",
			"T...aa..s.BWWDWWB...BWDB...BWDB....T",
			"T...aa..hh...aa......aa..h..aa.....T",
			"T...aa.......aa..s...aa.....aa.....T",
			"aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa",
			"aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa",
			"T..........lxxxxxxxxxxl............T",
			"T..RRRRR....xxxxxxxxxx....RRRRR....T",
			"T..RRRRR....xxxxFxxxxx....RRRRR..T.T",
			"T..BWDWB....xxxxxxxxxx....BWDWB....T",
			"T..........bxxxxxxxxxxb............T",
			"T.o......UU.............v..........T",
			"T......................s...........T",
			"TTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTT",
		],
		"exits": [{"at": [35, 10], "to": "valdecarros", "land": [1, 8]}, {"at": [35, 11], "to": "valdecarros", "land": [1, 9]}, {"at": [0, 10], "to": "albufera", "land": [28, 7]}, {"at": [0, 11], "to": "albufera", "land": [28, 8]}],
		"npcs": [
			{"id": "taquillero_villa", "at": [5, 7], "actor": "revisor", "facing": "down", "name": "revisor", "says": "taquillero_villa", "station": true},
			{"id": "tendero_villa", "at": [22, 8], "actor": "tendero2", "facing": "down", "name": "tendero", "shop": ["pipas", "palomitas", "chupete", "bocata", "tortilla", "cantimplora"]},
			{"id": "vet_villa", "at": [29, 8], "actor": "veterinaria", "facing": "down", "name": "vet", "vet": true},
			{"id": "repartidor_villa", "at": [18, 9], "actor": "chaval", "facing": "down", "team": [["barrenon", 38], ["vencejet", 39]], "gives": "cantimplora"},
			{"id": "abuelo_villa", "at": [23, 14], "actor": "abuelo", "facing": "left", "name": "abuelo", "says": "abuelo_villa"},
			{"id": "vecina_villa", "at": [14, 17], "actor": "vecina", "facing": "up", "name": "vecina", "says": "vecina_villa"},
			{"id": "nino_villa", "at": [10, 14], "actor": "nino", "facing": "right", "name": "nino", "says": "nino_villa"},
		],
		"finds": [{"id": "find_villa", "at": [33, 17], "item": "tortilla"}],
		"signs": [{"at": [8, 7], "text": "sign_estacion_villa"}, {"at": [17, 9], "text": "sign_villa"}, {"at": [23, 18], "text": "sign_plaza_villa"}], "pictures": {"3,4": "apeadero_4", "10,5": "iglesia_torre_7", "20,5": "shop_4", "27,5": "vet_4", "3,13": "casa_5", "26,13": "casa_5"},
		"wild": [], "night": [], "rare": "", "levels": [0, 0],
	},
```

```gdscript
	"albufera": {
		"rows": [
			"TTTTTTTTTTTTTTaaTTTTTTTTTTTTTT",
			"T.............aa.............T",
			"T.............aas............T",
			"T.RRRRR..RRRRRaaRRRRR..RRRRR.T",
			"T.RRRRR..RRRRRaaRRRRR..RRRRR.T",
			"T.BWWWB..BWWWBaaBWWWB..BWWWB.T",
			"TMsxxxxlxxxxxsaaxxxxxlxxxxxxxT",
			"Taaaaaaaaaaaaaaaaaaaaaaaaaaaaa",
			"Taaaaaaaaaaaaaaaaaaaaaaaaaaaaa",
			"TxxxxxxxbxxxxxxlxxxxxxxxxxxxxT",
			"T.RRRRR..aaaaa..RRRRR..RRRRR.T",
			"T.RRRRR..aaaaa..RRRRR..RRRRR.T",
			"T.BWWWB..aaaaa..BWWWB..BWWWB.T",
			"T........aaaaas.............oT",
			"T..v.....aaaaa........U......T",
			"TTTTTTTTTTTaaTTTTTTTTTTTTTTTTT",
		],
		"exits": [{"at": [29, 7], "to": "villa", "land": [1, 10]}, {"at": [29, 8], "to": "villa", "land": [1, 11]}, {"at": [14, 0], "to": "tiopio", "land": [14, 18]}, {"at": [15, 0], "to": "tiopio", "land": [15, 18]}, {"at": [11, 15], "to": "palomeras", "land": [12, 1]}, {"at": [12, 15], "to": "palomeras", "land": [13, 1]}],
		"npcs": [
			{"id": "patinadora_albufera", "at": [6, 7], "actor": "patinadora", "facing": "right", "team": [["altavocin", 38], ["tejagato", 39]], "gives": "palomitas"},
			{"id": "senora_carro", "at": [21, 9], "actor": "senora", "facing": "up", "team": [["incunablo", 39], ["castanazo", 39], ["olivarro", 39]], "gives": "tortilla"},
			{"id": "jubilado_albufera", "at": [9, 6], "actor": "jubilado", "facing": "down", "name": "jubilado", "says": "jubilado_albufera"},
			{"id": "madre_albufera", "at": [22, 6], "actor": "madre", "facing": "down", "name": "madre", "says": "madre_albufera"},
			{"id": "guardia_metro", "at": [1, 9], "actor": "guardia", "facing": "right", "name": "guardia", "says": "guardia_metro"},
		],
		"signs": [{"at": [13, 6], "text": "sign_albufera"}, {"at": [2, 6], "text": "sign_metro"}, {"at": [14, 13], "text": "sign_palomeras_abajo"}, {"at": [16, 2], "text": "sign_cerro_arriba"}], "pictures": {"2,3": "bloque_5", "9,3": "bar_5", "16,3": "bloque_5", "23,3": "mercado_5", "2,10": "bloque_5", "16,10": "bloque_5", "23,10": "bloque_5"},
		"wild": [], "night": [], "rare": "", "levels": [0, 0],
	},
```

```gdscript
	"palomeras": {
		"rows": [
			"TTTTTTTTTTTTaaTTTTTTTTTTTT",
			"T.RRRRR.....aa..RRRRR....T",
			"T.RRRRR...h.aa..RRRRR....T",
			"T.BWWWB.v...aa..BWWWB.cccT",
			"T...........aas..........T",
			"TaaaaaaaaaaaaaaaaaaaaaaaaT",
			"TaaaaaaaaaaaaaaaaaaaaaaaaT",
			"T................s.......T",
			"T......lxxxxxxxxxxl......T",
			"TRRRRR..xxxxxxxxxx..RRRRRT",
			"TRRRRR..xxxxFFxxxx..RRRRRT",
			"TBWWWB..xxxxxxxxxx..BWWWBT",
			"T.......xxxxxxxxxx.......T",
			"T......bxxxxxxxxxxb.fffffT",
			"T,,,,,..............,,,,,T",
			"T,,,,,.............f,,,,,T",
			"T,,,,,...UU....o...f,,,,,T",
			"TTTTTTTTTTTTTTTTTTTTTTTTTT",
		],
		"exits": [{"at": [12, 0], "to": "albufera", "land": [11, 14]}, {"at": [13, 0], "to": "albufera", "land": [12, 14]}],
		"npcs": [
			{"id": "chaval_cubo", "at": [9, 9], "actor": "chaval", "facing": "right", "team": [["barrenon", 39], ["anadon", 39]], "gives": "cantimplora"},
			{"id": "chavala_manguera", "at": [16, 12], "actor": "chavala", "facing": "left", "team": [["barrenon", 39], ["acequion", 40]], "gives": "cantimplora"},
			{"id": "vecino_balcon", "at": [13, 7], "actor": "vecino", "facing": "down", "team": [["barrenon", 40], ["graveron", 40]], "gives": "bocata"},
			{"id": "abuela_palomeras", "at": [6, 7], "actor": "abuela", "facing": "right", "name": "abuela", "says": "abuela_palomeras"},
			{"id": "nina_palomeras", "at": [11, 14], "actor": "nina", "facing": "up", "name": "nina", "says": "nina_palomeras", "gives_lillomon": ["cubillo", 10], "after": ["chaval_cubo", "chavala_manguera", "vecino_balcon"]},
		],
		"finds": [{"id": "find_gato", "at": [22, 15], "item": "tortilla", "gives": {"tortilla": 2, "palomitas": 3}, "text": "found_gato"}, {"id": "find_palomeras", "at": [2, 15], "item": "cantimplora"}],
		"obstacles": [{"id": "gato_palomeras", "at": [19, 14], "kind": "gato", "elements": ["oscuridad", "agua"], "rank": 2}],
		"signs": [{"at": [14, 4], "text": "sign_palomeras"}, {"at": [17, 7], "text": "sign_fuente_barrio"}], "pictures": {"2,1": "bloque_5", "16,1": "bloque_5", "1,9": "bloque_5", "20,9": "bloque_5"},
		"wild": ["barrenon", "altavocin", "tejagato", "garabato"], "night": ["trasnochon"], "rare": "", "levels": [35, 38],
	},
```

```gdscript
	"tiopio": {
		"rows": [
			"TTTTTTTTTTTTTTTTTTTTTTTTTTTTTT",
			"TiiiiijiiiiiiiiiiiiiiiiiiiiiiT",
			"TiiiiijiiOil::::::liiiiiiiiOiT",
			"TiiiiiiiiiiH::::::HiiiiiiiiiiT",
			"TiiiiijiiiiiiiiiiiiiiiiiiiiiiT",
			"TjjjjjjiiiiiiiiiiiiiiiiiiOiiiT",
			"TiiiiiiiiiiiiiiiiiiiiiiiiiiiiT",
			"TiiiiiiiiiiiiiiiiiiiiiiiiiiiiT",
			"TiiiiiiiiiiisiiiiiiiiiiiiiiiiT",
			"T^^^^^^^Q^^^^^^^^^^^^Q^^^^^^^T",
			"T.,,,....,,,........,,,...,,,T",
			"T.,,,....,,,........,,,...,,,T",
			"T......................s.....T",
			"TaaaaaaaaaaaaaaaaaaaaaaaaaaaaT",
			"TaaaaaaaaaaaaaaaaaaaaaaaaaaaaT",
			"T.............aas............T",
			"T.....b.......aa......b......T",
			"T..T......v...aa...o......T..T",
			"T.............aa.............T",
			"TTTTTTTTTTTTTTaaTTTTTTTTTTTTTT",
		],
		"exits": [{"at": [14, 19], "to": "albufera", "land": [14, 1]}, {"at": [15, 19], "to": "albufera", "land": [15, 1]}],
		"npcs": [
			{"id": "paqui", "at": [15, 3], "actor": "paqui", "facing": "down", "team": [["relampardal", 40], ["radiogrillo", 41], ["grafiton", 41], ["libelulon", 42], ["bafleton", 43]], "stamp": "barrio", "key": "pulsera", "scene": "tiopio", "needs": ["montador", "tecnica_luces"]},
			{"id": "montador", "at": [13, 5], "actor": "obrero", "facing": "down", "team": [["bafleton", 40], ["bidoncol", 40]]},
			{"id": "tecnica_luces", "at": [17, 5], "actor": "soldadora", "facing": "down", "team": [["farolera", 40], ["relampardal", 41]]},
			{"id": "corredor_cerro", "at": [18, 13], "actor": "corredor", "facing": "down", "team": [["radiogrillo", 39], ["campanaria", 40]], "gives": "cantimplora"},
			{"id": "pareja_atardecer", "at": [22, 6], "actor": "joven", "facing": "left", "team": [["atardecin", 39], ["farolera", 40]], "gives": "palomitas"},
			{"id": "guitarrista", "at": [7, 12], "actor": "viajero", "facing": "down", "team": [["altavocin", 39], ["radiogrillo", 40]], "gives": "bocata"},
		],
		"finds": [{"id": "find_cajas", "at": [3, 2], "item": "tortilla", "gives": {"tortilla": 4, "chupete": 2}, "text": "found_cajas"}, {"id": "find_tiopio", "at": [24, 7], "item": "palomitas"}],
		"obstacles": [{"id": "cajas_tiopio", "at": [6, 3], "kind": "cajas", "technique": "bidonazo"}],
		"sightings": [{"id": "sietelomas", "at": [15, 10], "species": "sietelomas", "text": "saw_sietelomas"}],
		"signs": [{"at": [16, 15], "text": "sign_tiopio"}, {"at": [12, 8], "text": "sign_escenario"}, {"at": [23, 12], "text": "sign_siete"}], "pictures": {},
		"looks": {"H": "bafle", ":": "tarima"},
		"wild": ["altavocin", "garabato", "vencejet", "achicharron"], "night": ["trasnochon"], "rare": "atardecin", "levels": [36, 39],
	},
```

### 7.2 Story beats

1. Valdecarros: the shears cut the way in; a surveyor still carries the plans of flats that are
   "about to start". Goal: `goal_vallecas`.
2. Villa de Vallecas: Izan steps off a train, delighted: the station is inside the place. Fight 7.
   When he loses he says where he is going next: the Last Stage. "With eight stamps and a letter
   from my mother."
3. The avenue: the street lights dip all at once, every few minutes. Nobody looks up any more.
4. Palomeras: the water fight. Three neighbours with buckets, and no way through the square
   without getting wet.
5. The hill at dusk: the riggers, then Paqui at her mixing desk. Goal: `goal_barrio`. On the way
   up, the player counts the hills: there are eight, and the eighth breathes (`saw_sietelomas`).
6. She stamps the pass and hands over a staff wristband. She has followed the dip in the voltage
   along the lines: it comes from under Sol. The Last Stage is at Sol too, in the building with the
   clock, and its street door has been closed for works for years; the way in is from above, by
   the old cable car of the fairground she keeps the wiring of. Lejanías now sells a ticket to
   "Casa de Campo". Goal: `goal_feria` (section 8).

### 7.3 People and teams

Leader levels are written for eight stamps held.

| Id (name) | Actor | Where | Team | Gives |
|---|---|---|---|---|
| `paqui` (Paqui), leader | `paqui` (new art) | `tiopio`, on the stage | relampardal 40, radiogrillo 41, grafiton 41, libelulon 42, bafleton 43 | stamp `barrio`, key `pulsera` |
| `montador` (Chema), helper | `obrero` | `tiopio` | bafleton 40, bidoncol 40 | — |
| `tecnica_luces` (Lore), helper | `soldadora` | `tiopio` | farolera 40, relampardal 41 | — |
| `aparejador` (Ramiro) | `funcionario` | `valdecarros` | somierana 38, torreon 38 | bocata |
| `grafitera` (Noa) | `chavala` | `valdecarros` | garabato 38, tejagato 38 | palomitas |
| `chatarrero_valdecarros` (Julio) | `chatarrero` | `valdecarros` | urracero 38, bidoncol 39 | tortilla |
| `repartidor_villa` (Kevin) | `chaval` | `villa` | barrenon 38, vencejet 39 | cantimplora |
| `patinadora_albufera` (Jenny) | `patinadora` | `albufera` | altavocin 38, tejagato 39 | palomitas |
| `senora_carro` (Puri) | `senora` | `albufera` | incunablo 39, castanazo 39, olivarro 39 | tortilla |
| `chaval_cubo` (Yeray) | `chaval` | `palomeras` | barrenon 39, anadon 39 | cantimplora |
| `chavala_manguera` (Aitana) | `chavala` | `palomeras` | barrenon 39, acequion 40 | cantimplora |
| `vecino_balcon` (Manolo) | `vecino` | `palomeras` | barrenon 40, graveron 40 | bocata |
| `corredor_cerro` (Rubén) | `corredor` | `tiopio` | radiogrillo 39, campanaria 40 | cantimplora |
| `pareja_atardecer` (Sonia) | `joven` | `tiopio`, hilltop | atardecin 39, farolera 40 | palomitas |
| `guitarrista` (Fede) | `viajero` | `tiopio` | altavocin 39, radiogrillo 40 | bocata |
| Izan, fight 7 | `rival` | `villa` `[8, 3]`, from arriving until beaten | RIVAL best−1, trasnochon best−1, vencejet best−1, radiogrillo best−2, incunablo best−2 | — |

Paqui's plan: Relampardal opens with Tormentón, Grafitón marks a target (`fichado`), Libelulón
strikes first and covers the Tierra the rest fear with water, Bafletón stuns. Tierra beats four of the five;
whoever kept Barrizal or Raposal from Los Santos has the answer, and Libelulón is there to punish
exactly that.
*Reused lines*: Relampardal, Radiogrillo, Bidoncol, Farolera, Somierana, Torreón,
Tejagato, Urracero, Vencejet, Incunablo, Castañazo, Olivarro, Anadón, Acequión, Graverón,
Campanaria.

### 7.4 Creatures (8, and the Antiguo)

```gdscript
	"cubillo": {"name": "Cubillo", "element": "agua", "don": "sacudida", "hp": 42, "attack": 50, "defence": 44, "speed": 52, "techniques": [["embestida", 1], ["chorro", 1], ["zancadilla", 5], ["chatarrazo", 11], ["buche", 16], ["limadura", 22], ["rociada", 28], ["brio", 33]], "catch": 0.4, "evolves": "barrenon", "at": 28},
	"barrenon": {"name": "Barreñón", "element": "agua", "don": "sacudida", "second": "metal", "hp": 60, "attack": 68, "defence": 70, "speed": 59, "techniques": [["embestida", 1], ["chorro", 1], ["zancadilla", 5], ["chatarrazo", 11], ["buche", 16], ["limadura", 22], ["rociada", 28], ["brio", 33]], "catch": 0.4, "evolves": "bocarriega", "at": 42},
	"bocarriega": {"name": "Bocarriega", "element": "agua", "don": "sacudida", "second": "metal", "hp": 84, "attack": 94, "defence": 96, "speed": 59, "techniques": [["embestida", 1], ["chorro", 1], ["zancadilla", 5], ["chatarrazo", 11], ["buche", 16], ["limadura", 22], ["rociada", 28], ["brio", 33]], "catch": 0.4, "evolves": "", "at": 0},
	"altavocin": {"name": "Altavocín", "element": "rayo", "don": "fuelle", "hp": 40, "attack": 54, "defence": 38, "speed": 56, "techniques": [["embestida", 1], ["calambre", 1], ["amago", 5], ["susto", 11], ["descarga", 17], ["acecho", 23], ["coco", 29], ["brio", 34]], "catch": 0.4, "evolves": "bafleton", "at": 40},
	"bafleton": {"name": "Bafletón", "element": "rayo", "don": "fuelle", "second": "oscuridad", "hp": 78, "attack": 90, "defence": 70, "speed": 56, "techniques": [["embestida", 1], ["calambre", 1], ["amago", 5], ["susto", 11], ["descarga", 17], ["acecho", 23], ["coco", 29], ["brio", 34]], "catch": 0.4, "evolves": "", "at": 0},
	"garabato": {"name": "Garabato", "element": "oscuridad", "don": "arranque", "hp": 40, "attack": 54, "defence": 38, "speed": 56, "techniques": [["embestida", 1], ["susto", 1], ["amago", 5], ["destello", 11], ["acecho", 16], ["contraluz", 22], ["coco", 28], ["clarear", 33]], "catch": 0.4, "evolves": "grafiton", "at": 39},
	"grafiton": {"name": "Grafitón", "element": "oscuridad", "don": "arranque", "second": "luz", "hp": 70, "attack": 88, "defence": 64, "speed": 72, "techniques": [["embestida", 1], ["susto", 1], ["amago", 5], ["destello", 11], ["acecho", 16], ["contraluz", 22], ["coco", 28], ["clarear", 33]], "catch": 0.4, "evolves": "", "at": 0},
	"atardecin": {"name": "Atardecín", "element": "fuego", "don": "caracter", "second": "luz", "hp": 50, "attack": 56, "defence": 44, "speed": 60, "techniques": [["embestida", 1], ["ascua", 1], ["destello", 1], ["amago", 6], ["fogonazo", 14], ["contraluz", 20], ["clarear", 26]], "catch": 0.2, "evolves": "", "at": 0},
	"sietelomas": {"name": "Sietelomas", "element": "rayo", "don": "siesta", "second": "oscuridad", "hp": 108, "attack": 96, "defence": 100, "speed": 68, "techniques": [["mordisco", 1], ["calambre", 1], ["susto", 1], ["descarga", 1], ["acecho", 1], ["coco", 1], ["brio", 1]], "catch": 0.0, "evolves": "", "at": 0},
```

```gdscript
	"abordaje": {"es": "Abordaje", "en": "Boarding Party", "of": "bocarriega", "element": "agua", "power": [55, 80, 140], "cost": [6, 10, 16], "drain": [4, 5, 6]},
	"acople": {"es": "Acople", "en": "Feedback Howl", "of": "bafleton", "element": "rayo", "power": [55, 80, 135], "cost": [6, 10, 16],
		"state": "aturdido", "chance": [40, 50, 60]},
	"firmazo": {"es": "Firmazo", "en": "Big Tag", "of": "grafiton", "element": "oscuridad", "power": [55, 80, 135], "cost": [6, 10, 16],
		"state": "fichado", "chance": [60, 70, 80]},
	"horapunta": {"es": "Hora punta", "en": "Rush Hour", "of": "sietelomas", "element": "rayo", "power": [65, 95, 150], "cost": [6, 10, 16],
		"stat": "speed", "by": -1, "on": "foe", "chance": [100, 100, 100]},
```

| Id | Lives | Look, for the art prompt | Checked against |
|---|---|---|---|
| `cubillo` | given by `nina_palomeras` (see the note below) | A child's plastic beach bucket, bright blue, brim-full of water that slops as it hops; two eyes on the side, the handle up like a quiff. | No bucket creature known in the genre leader (it has a teapot, a bin bag and a sand castle). |
| `barrenon` | grass of `palomeras` | A dented zinc washtub with two handles like ears, a wave always about to go over its rim, a rubber duck riding in it that is not part of the creature and looks worried. | as above |
| `bocarriega` | — | A squat street hydrant of red-painted iron and worn brass, cap pushed back like a beret, two brass outlets as fists, water standing in a fan behind it like a peacock's tail of spray. | The genre's water-cannon turtle: no shell, no animal; a piece of street. |
| `altavocin` | grass of `palomeras`, `tiopio` | A small battered portable speaker with a round grille for a mouth, two knobs for eyes, a wire tail ending in a jack plug; it trembles when it is about to make a noise. | The genre's loud line (a whispering blob that becomes a beast with speaker-ears and organ pipes) and its music-box and boombox-chested toad: ours is the object itself, a box on a wire. |
| `bafleton` | — | A black stage speaker cabinet as tall as a person on four castors, two grille mouths one above the other, small red lights for eyes, cables for arms, the air in front of it drawn as rings. | as above |
| `garabato` | grass of `valdecarros`, `palomeras`, `tiopio` | A scribble come off a wall: a tangle of one thick black line with two dots for eyes, three drips for legs. Flat, like a drawing standing up. | The genre's painter dog with a brush tail and its ink squid: ours is the mark, not the painter, and has no brush. |
| `grafiton` | — | A big rounded bubble-letter shape (no real letter) in black with a fluorescent green and pink outline that glows, arrow tips for hands, a halo of spray dots, drips for feet. | as above |
| `atardecin` | rare on `valdecarros`, `tiopio` | A small round cloud lit from below: rose on top, burning orange underneath, two half-closed contented eyes, a wisp of a tail going violet. | The genre's weather sprite that changes shape with the sky and its cotton-winged bird: ours is one evening cloud and never changes. |
| `sietelomas` | glimpsed on `tiopio`; Luisín's after the Last Stage | An immense lizard asleep along a skyline: its back is seven rounded grassy hillocks with paths and a bench on one, dusk-violet flanks, a tail curled round a street lamp, pale threads of lightning running from hump to hump like tram wires, one eye open like an amber street light. | The genre's ground and sky dragons and its three thunder beasts: no wings, no mane of cloud, no fangs; a park lying down. |

**Cubillo's place.** At levels 35 to 38 a wild Cubillo would already be Barreñón, so the wild
one in `palomeras` is Barreñón and Cubillo is **given**: `nina_palomeras` hands one over at level
10 after the three water-fighters are beaten (an NPC's `"gives_lillomon": ["cubillo", 10]` with
`"after": [ids]`; if the implementer would rather not add it, Cubillo is entered in the album
when Barreñón is caught, as earlier forms already are, and her lines `_2` and `_3` are dropped).

### 7.5 Texts

```gdscript
	# es
	"map_valdecarros": "Valdecarros", "map_villa": "Villa de Vallecas", "map_albufera": "Avenida de la Albufera",
	"map_palomeras": "Palomeras", "map_tiopio": "Cerro del Tío Pío",
	"stamp_barrio": "Sello del Barrio", "item_pulsera": "Pulsera",
	"name_paqui": "Paqui", "name_montador": "Chema", "name_tecnica_luces": "Lore", "name_aparejador": "Ramiro", "name_grafitera": "Noa",
	"name_chatarrero_valdecarros": "Julio", "name_repartidor_villa": "Kevin", "name_patinadora_albufera": "Jenny", "name_senora_carro": "Puri",
	"name_chaval_cubo": "Yeray", "name_chavala_manguera": "Aitana", "name_vecino_balcon": "Manolo", "name_corredor_cerro": "Rubén",
	"name_pareja_atardecer": "Sonia", "name_guitarrista": "Fede", "name_abuela": "Abuela",
	"goal_vallecas": "Corta la maleza de Valdecarros y entra en Vallecas",
	"goal_barrio": "Gana el Sello del Barrio en lo alto del Cerro del Tío Pío",
	"got_pulsera": "¡Recibes la pulsera de montaje! Abre el torno de la feria de la Casa de Campo. No destiñe, no se quita y pone «PERSONAL».",
	"got_cubillo": "¡La niña te da un Cubillo! Viene lleno. Llévalo derecho.",
	"sign_valdecarros_1": "VALDECARROS. Próxima construcción de 51.000 viviendas. El cartel es de hace veinte años. Las farolas ya están: es lo primero que ponen.",
	"sign_valdecarros_2": "CALLE EN PROYECTO, esquina con AVENIDA EN PROYECTO. Ceda el paso.",
	"sign_maleza": "A VALLECAS. Camino cerrado por la maleza. La maleza no tiene licencia, pero tampoco le hace falta.",
	"sign_estacion_villa": "LEJANÍAS · VALLECAS. La estación está dentro del pueblo. Lo ponemos porque hay quien no se lo cree.",
	"sign_villa": "VILLA DE VALLECAS. Fue pueblo antes que barrio y barrio antes que Madrid. Por ese orden lo quiere.",
	"sign_plaza_villa": "PLAZA. Bancos al sol y bancos a la sombra. La conversación es la misma.",
	"sign_albufera": "AVENIDA DE LA ALBUFERA. Todo recto se llega a Madrid. Aquí nadie tiene prisa por llegar.",
	"sign_metro": "METRO. Cerrado por obras de Lejanías. Sí: las de otra línea, de otra empresa, debajo de otra plaza.",
	"sign_palomeras_abajo": "PALOMERAS, hacia abajo. Aviso: en verano se sale mojado. En invierno también, pero es lluvia.",
	"sign_cerro_arriba": "CERRO DEL TÍO PÍO, hacia arriba. Siete colinas. Cuéntelas al subir y al bajar.",
	"sign_palomeras": "PALOMERAS. Este barrio lo levantaron sus vecinos. Si algo está torcido, es a propósito.",
	"sign_fuente_barrio": "FUENTE. Un día al año, todo el barrio viene a por agua a la vez. No es para beber.",
	"sign_tiopio": "CERRO DEL TÍO PÍO. Siete colinas y el mejor atardecer de Madrid. Madrid, desde aquí, parece hasta tranquila.",
	"sign_escenario": "ESCENARIO. Concierto del barrio al caer el sol. Entrada: subir la cuesta.",
	"sign_siete": "COLINAS: 7. Si cuenta 8, no avise. Ya lo sabemos.",
	"maleza_face": "Zarzas, cardos y un colchón: la maleza de veinte años cierra el camino.",
	"maleza_hint": "La maleza de veinte años cierra el camino. Ningún lillomon se quiere meter ahí. Harían falta unas buenas tijeras de podar.",
	"maleza_opened": "¡Chas, chas! Las tijeras de Reme abren un pasillo. El colchón se queda: es patrimonio.",
	"cierre_face": "Un cierre metálico bajado y con el motor muerto. ¿Quién lo sube?",
	"cierre_hint": "Un cierre metálico bajado, con el motor muerto. Una técnica de rayo arrancaría el motor, y una de metal lo levantaría a pulso.",
	"cierre_strength": "Un cierre metálico bajado, con el motor muerto. A tus lillomon aún les falta fuerza para subirlo.",
	"cierre_opened": "%s usa %s. ¡El cierre sube con un quejido de lunes!",
	"gato_face": "Un gato enorme duerme en mitad del paso. Abre un ojo, te mide y lo cierra. ¿Quién lo convence?",
	"gato_hint": "Un gato duerme en mitad del paso y no piensa moverse. Una técnica de oscuridad lo intrigaría, y una de agua… a ningún gato le gusta el agua.",
	"gato_strength": "Un gato duerme en mitad del paso. A tus lillomon aún les falta fuerza para impresionarlo. Es un gato de Vallecas.",
	"gato_opened": "%s usa %s. ¡El gato se levanta muy despacio, para que conste que se va porque quiere!",
	"cajas_face": "Un muro de cajas de equipo apiladas hasta arriba, con una pegatina: «FRÁGIL (mentira)». ¿Quién lo tumba?",
	"cajas_hint": "Un muro de cajas de equipo. Pesan lo que pesa un concierto. Haría falta un golpe de bidón: el Bidonazo de un Bidoncol.",
	"cajas_opened": "%s usa %s. ¡Las cajas caen como fichas de dominó y dejan paso!",
	"found_caseta_obra": "¡En la caseta de obra, la nevera del encargado seguía llena: tres tortillas y tres cantimploras! A la mochila.",
	"found_gato": "¡En el patio del gato había una merienda que el gato vigilaba: dos tortillas y tres de palomitas! A la mochila, deprisa.",
	"found_cajas": "¡El catering de los músicos, sin tocar: cuatro tortillas y dos chupetes! A la mochila. Lo de los chupetes es cosa de ellos.",
	"saw_sietelomas": ["Cuentas las colinas mientras subes: una, dos, tres, cuatro, cinco, seis, siete. Ocho.", "La octava respira. Tiene la cola enroscada en una farola y un ojo abierto del color de las farolas. Parpadea, y todas las luces del barrio parpadean con él."],
	"aparejador": ["¡Cuidado, que pisas el salón! Aquí va un tercero exterior con terraza. Las obras empiezan ya mismo. Lo dice el plano."],
	"aparejador_lost": ["Habrá que rehacer el proyecto. Otra vez."],
	"aparejador_after": ["Llevo veinte años viniendo a replantear. Pongo las estacas, vuelvo al año y la maleza se las ha comido. A ella sí le dan licencia."],
	"grafitera": ["No es vandalismo: aquí no hay ni pared. He tenido que traer la mía."],
	"grafitera_lost": ["Me has tachado."],
	"grafitera_after": ["Los Garabatos salen de los muros a medio hacer. Si un muro lo terminan, se van. Por eso aquí hay tantos."],
	"chatarrero_valdecarros": ["Farolas nuevas, sin estrenar, en mitad del campo. Yo no digo nada. Solo las miro. Con cariño."],
	"chatarrero_valdecarros_lost": ["Me llevo un disgusto. Es lo único que me llevo."],
	"chatarrero_valdecarros_after": ["La caseta de obra tiene el cierre bajado y el motor muerto. Con un calambrazo arranca. O con un buen empujón de hierro."],
	"taquillero_villa": ["Lejanías, estación de Vallecas. La estación está en Vallecas. No se ría: hay sitios donde no pasa."],
	"rival_villa": ["¡MIRA! ¡Mira dónde está la estación! ¡DENTRO! ¡Bajas del tren y ya estás!", "He venido en bici a Coslada, en tren hasta aquí y he llegado ANTES que tú. Por primera vez en la vida.", "No pienso desaprovecharlo. ¡Pelea!"],
	"rival_villa_no": ["¿No? Vale. Yo me quedo en el andén, disfrutando. Mira qué cerca está todo."],
	"rival_villa_lost": ["…Bueno. Llegar antes sí que he llegado. Eso no me lo quitas.", "¿Sabes qué? Me voy a la Liga. A Sol. Tengo ocho sellos y una carta de mi madre.", "Dice que soy «muy constante». Si no me dejan entrar con eso, es que no tienen madre."],
	"rival_villa_won": ["¡HE GANADO! ¡Y HE LLEGADO ANTES! Que alguien me haga una foto con la estación detrás."],
	"repartidor_villa": ["Reparto por todo Vallecas. Conozco cada portal, cada perro y cada tercero sin ascensor."],
	"repartidor_villa_lost": ["Ausente en el momento de la entrega."],
	"repartidor_villa_after": ["La jefa del barrio está en el Cerro, montando el concierto. Sube por la Albufera. Y lleva algo de tierra: los suyos son todos de enchufe."],
	"abuelo_villa": ["Yo nací en Vallecas cuando Vallecas era un pueblo. Luego vino Madrid a vivir aquí. No al revés."],
	"abuelo_villa_2": ["Se va la luz un segundo cada dos por tres. En mi época se iba la tarde entera y no nos quejábamos. Nos quejábamos de otras cosas."],
	"vecina_villa": ["¿De Coslada, andando? ¿Y por Meco? Hijo, tú lo que tienes es mucha moral. Aquí vas a encajar."],
	"vecina_villa_2": ["La Paqui lleva la luz de medio barrio y el sonido del otro medio. Si se pone mala, nos quedamos a oscuras y en silencio. La cuidamos mucho."],
	"nino_villa": ["Mi padre dice que Vallecas es otro país. Mi madre dice que es un continente. Yo creo que es un planeta, pero no me dejan votar."],
	"nino_villa_2": ["En Palomeras se están tirando agua. No vayas con nada que no se pueda mojar. O sea: no vayas."],
	"patinadora_albufera": ["Esta avenida es cuesta abajo hasta Madrid. Lo malo es volver. Por eso no vamos."],
	"patinadora_albufera_lost": ["Frenazo."],
	"patinadora_albufera_after": ["¿Has visto las farolas? Bajan todas a la vez, cada cinco minutos. Como si algo muy gordo enchufara una tostadora."],
	"senora_carro": ["Llevo el carro lleno y dos barras de pan. No me entretengas, que se me descongela el pescado. Venga: una rápida."],
	"senora_carro_lost": ["El pescado. Lo sabía."],
	"senora_carro_after": ["Al Cerro se sube por arriba y a Palomeras se baja por abajo. Yo no doy más indicaciones, que luego me echan la culpa."],
	"jubilado_albufera": ["Me siento aquí a ver pasar la avenida. Pasa despacio, pero pasa."],
	"jubilado_albufera_2": ["El metro lo tienen cerrado por unas obras del tren. Del tren. En el metro. A mí que me lo expliquen despacio."],
	"madre_albufera": ["¿Tú eres el de los sellos? Mi hijo dice que ha visto ocho colinas en el Cerro. Le he quitado la merienda con azúcar."],
	"madre_albufera_2": ["…Luego he subido yo a tender. Hay ocho. Le he devuelto la merienda."],
	"guardia_metro": ["Boca de metro. Cerrada. No me preguntes hasta cuándo: yo pregunté y me dieron un formulario.", "Era azul. Hacía falta el verde."],
	"chaval_cubo": ["¡AGUA VA!", "…Era un aviso. Así es más deportivo."],
	"chaval_cubo_lost": ["¡Me he quedado seco!"],
	"chaval_cubo_after": ["Aquí hay mar un día al año. Lo traemos nosotros, en cubos. No es mucho mar, pero es nuestro."],
	"chavala_manguera": ["Tengo la manguera del portal y permiso de la comunidad. Bueno: de mi abuela, que es la presidenta."],
	"chavala_manguera_lost": ["Me han cortado el agua."],
	"chavala_manguera_after": ["Los Barreñones salen cuando hay jaleo de agua. El resto del año duermen en los patios, boca abajo, como todo barreño decente."],
	"vecino_balcon": ["Yo bajaba a por el pan. Vivo en el segundo. Llevo tres horas en esta plaza y voy por el cuarto cubo. ¡Toma!"],
	"vecino_balcon_lost": ["Pues me subo. Sin pan y calado."],
	"vecino_balcon_after": ["Detrás de la valla hay un patio. Y delante del patio, un gato. Ese gato no se aparta ni por el alcalde. Prueba con agua. O dale un susto, si te atreves."],
	"abuela_palomeras": ["Este barrio lo hicimos nosotros, de noche, ladrillo a ladrillo. Por eso cuando se va la luz no nos asustamos: ya sabemos trabajar a oscuras."],
	"abuela_palomeras_2": ["Tú mójate, hijo. Lo que se moja en Vallecas se seca en Vallecas."],
	"nina_palomeras": ["Si ganas a los tres de los cubos, te doy una cosa. No es un cubo. Bueno, sí."],
	"nina_palomeras_2": ["¡Les has ganado! Toma. Se llama Cubillo. No lo vuelques, que se enfada y te lo devuelve."],
	"nina_palomeras_3": ["¿A que pesa? Es que viene con agua de aquí."],
	"montador": ["Uno, dos. Uno, dos. Sí. Sí. Probando.", "…Ah, que vienes a pelear. Creía que eras el de los cables."],
	"montador_lost": ["Se ha ido la señal."],
	"montador_after": ["He subido cuarenta cajas por esa cuesta. La jefa dice que faltan dos. Siempre faltan dos."],
	"tecnica_luces": ["Yo llevo las luces. Con el atardecer que hay aquí, mi trabajo es no estorbar. Contigo voy a hacer una excepción."],
	"tecnica_luces_lost": ["Fundido a negro."],
	"tecnica_luces_after": ["Cada cinco minutos me baja la tensión del cuadro. No es el barrio: el barrio gasta lo de siempre. Es algo que tira del otro extremo del cable."],
	"corredor_cerro": ["Subo y bajo las siete colinas cada tarde. Hoy me ha salido un minuto más y juraría que no he ido más lento."],
	"corredor_cerro_lost": ["Hoy me han sobrado cuestas."],
	"corredor_cerro_after": ["Te lo digo a ti porque no me vas a creer: he corrido por encima de la octava. Estaba templada."],
	"pareja_atardecer": ["Chsss. Está atardeciendo. He venido a verlo en silencio con mi novio. Mi novio no ha venido. Me vale igual. ¡En guardia!"],
	"pareja_atardecer_lost": ["Se ha puesto el sol. Y yo."],
	"pareja_atardecer_after": ["Si te quedas hasta el último minuto de luz, aparece una nubecilla rosa que no es del cielo. Atardecín. Dura lo que dura."],
	"guitarrista": ["Toco esta noche. Bueno: toco antes de los que tocan. Bueno: mientras montan. ¿Me escuchas una? Es con combate."],
	"guitarrista_lost": ["Era mi mejor tema."],
	"guitarrista_after": ["La Paqui no deja subir al escenario a nadie que no haya pasado por Chema y por Lore. Yo llevo tres años intentándolo. Y eso que toco."],
	"paqui": ["Paqui. Electricista. Y técnica de sonido, y de luces, y la que tiene la llave del cuadro. Si en este barrio se enciende algo, he sido yo.", "¿El Sello del Barrio? Eso no se pide, se gana. Sube al escenario, que te pongo monitores."],
	"paqui_wait": ["Al escenario se sube con la prueba hecha: primero Chema, luego Lore. Yo no pincho a nadie sin probar."],
	"paqui_no": ["Sin prisa. Hasta que no se vaya el sol no empezamos."],
	"paqui_lost": ["Me has fundido los plomos. Los de casa y los de repuesto.", "Trae la credencial. El Sello del Barrio. Nueve de nueve. Aquí arriba se te ve desde todo Madrid, que lo sepas.", "Ahora escucha, que esto no lo digo por megafonía."],
	"paqui_after": ["La luz baja cada cinco minutos. He seguido la caída cable a cable, de centro de transformación en centro de transformación. Termina debajo de Sol. Algo muy grande gira ahí abajo y no para.", "La Liga también es en Sol, en el edificio del reloj. Pero la puerta de la calle lleva años en obras. Se entra por arriba: por el teleférico viejo de la feria de la Casa de Campo.", "Yo les llevo la instalación. Toma mi pulsera de montaje: abre el torno. De noche está cerrada, no hay nadie… casi nadie. En la estación ya te venden billete hasta allí."],
	"paqui_after_2": ["Lo de la colina que sobra ya lo sé. Le he puesto una toma de tierra. No se ha quejado."],
	"page_cubillo": "Un cubo de playa lleno hasta arriba. Si lo vuelcas se enfada, y te devuelve el agua con intereses.",
	"page_barrenon": "Barreño de zinc de los de antes. Duerme boca abajo en los patios y se despierta cuando oye un grifo.",
	"page_bocarriega": "Boca de riego con mucho carácter. Los días de calor se abre sola y el barrio entero se lo agradece.",
	"page_altavocin": "Altavoz pequeño con mucho que decir. Antes de sonar hace «pop», para que te dé tiempo a arrepentirte.",
	"page_bafleton": "Bafle de escenario. Su grave se nota en el pecho a tres calles. Los cristales le tienen manía.",
	"page_garabato": "Un garabato que se despegó de un muro a medio hacer. Nadie sabe qué pone. Él tampoco.",
	"page_grafiton": "Una firma enorme que brilla de noche. Donde se apoya, deja su nombre. No se le entiende, pero se le respeta.",
	"page_atardecin": "Nubecilla que solo sale en los veinte minutos del atardecer. Hay quien sube al cerro cada tarde solo por si acaso.",
	"page_sietelomas": "Uno de los Antiguos. Un lagarto dormido tan grande que le pusieron bancos y caminos encima. Cuando parpadea, parpadean las farolas.",
```

```gdscript
	# en
	"map_valdecarros": "Valdecarros", "map_villa": "Villa de Vallecas", "map_albufera": "Avenida de la Albufera",
	"map_palomeras": "Palomeras", "map_tiopio": "Cerro del Tío Pío",
	"stamp_barrio": "Neighbourhood Stamp", "item_pulsera": "Wristband",
	"name_paqui": "Paqui", "name_montador": "Chema", "name_tecnica_luces": "Lore", "name_aparejador": "Ramiro", "name_grafitera": "Noa",
	"name_chatarrero_valdecarros": "Julio", "name_repartidor_villa": "Kevin", "name_patinadora_albufera": "Jenny", "name_senora_carro": "Puri",
	"name_chaval_cubo": "Yeray", "name_chavala_manguera": "Aitana", "name_vecino_balcon": "Manolo", "name_corredor_cerro": "Rubén",
	"name_pareja_atardecer": "Sonia", "name_guitarrista": "Fede", "name_abuela": "Grandmother",
	"goal_vallecas": "Cut through the undergrowth of Valdecarros and enter Vallecas",
	"goal_barrio": "Win the Neighbourhood Stamp on top of the Cerro del Tío Pío",
	"got_pulsera": "You get the crew wristband! It opens the turnstile of the fairground in the Casa de Campo. It does not run, it does not come off and it says “STAFF”.",
	"got_cubillo": "The girl gives you a Cubillo! It comes full. Carry it level.",
	"sign_valdecarros_1": "VALDECARROS. 51,000 homes to be built here shortly. The board is twenty years old. The street lamps are already in: they always come first.",
	"sign_valdecarros_2": "PLANNED STREET, corner of PLANNED AVENUE. Give way.",
	"sign_maleza": "TO VALLECAS. Road closed by undergrowth. The undergrowth has no permit, but then it does not need one.",
	"sign_estacion_villa": "LEJANÍAS · VALLECAS. The station is inside the town. We say so because some people do not believe it.",
	"sign_villa": "VILLA DE VALLECAS. A village before it was a neighbourhood, and a neighbourhood before it was Madrid. It likes them in that order.",
	"sign_plaza_villa": "SQUARE. Benches in the sun and benches in the shade. The conversation is the same.",
	"sign_albufera": "AVENIDA DE LA ALBUFERA. Straight on for Madrid. Nobody here is in a hurry to get there.",
	"sign_metro": "METRO. Closed for Lejanías works. Yes: another line's, another company's, under another square.",
	"sign_palomeras_abajo": "PALOMERAS, downhill. Warning: in summer you come out wet. In winter too, but that is rain.",
	"sign_cerro_arriba": "CERRO DEL TÍO PÍO, uphill. Seven hills. Count them on the way up and on the way down.",
	"sign_palomeras": "PALOMERAS. The neighbours built this place themselves. If anything is crooked, it is on purpose.",
	"sign_fuente_barrio": "FOUNTAIN. One day a year the whole neighbourhood comes for water at once. Not to drink.",
	"sign_tiopio": "CERRO DEL TÍO PÍO. Seven hills and the best sunset in Madrid. From here, Madrid even looks calm.",
	"sign_escenario": "STAGE. Neighbourhood concert at sundown. Admission: walking up the hill.",
	"sign_siete": "HILLS: 7. If you count 8, there is no need to report it. We know.",
	"maleza_face": "Brambles, thistles and a mattress: twenty years of undergrowth close the road.",
	"maleza_hint": "Twenty years of undergrowth close the road. No lillomon wants to go in there. It would take a good pair of pruning shears.",
	"maleza_opened": "Snip, snip! Reme's shears open a corridor. The mattress stays: it is heritage.",
	"cierre_face": "A metal shutter, down, its motor dead. Who raises it?",
	"cierre_hint": "A metal shutter, down, its motor dead. A lightning technique would start the motor, and a metal one would lift it by main force.",
	"cierre_strength": "A metal shutter, down, its motor dead. Your lillomon are not strong enough to raise it yet.",
	"cierre_opened": "%s uses %s. The shutter goes up with a Monday-morning groan!",
	"gato_face": "A huge cat is asleep in the middle of the way. It opens one eye, sizes you up and shuts it. Who persuades it?",
	"gato_hint": "A cat is asleep in the way and has no plans to move. A dark technique would make it curious, and a water one… no cat likes water.",
	"gato_strength": "A cat is asleep in the way. Your lillomon are not strong enough to impress it yet. It is a Vallecas cat.",
	"gato_opened": "%s uses %s. The cat gets up very slowly, so that it is clear it is leaving because it wants to!",
	"cajas_face": "A wall of flight cases stacked to the top, with a sticker: “FRAGILE (a lie)”. Who knocks it down?",
	"cajas_hint": "A wall of flight cases. They weigh what a concert weighs. It would take a blow from a barrel: a Bidoncol's Barrel Slam.",
	"cajas_opened": "%s uses %s. The cases go down like dominoes and leave a way through!",
	"found_caseta_obra": "In the site hut the foreman's fridge was still full: three tortillas and three canteens! Into the bag.",
	"found_gato": "In the cat's yard there was a picnic the cat was guarding: two tortillas and three bags of popcorn! Into the bag, quickly.",
	"found_cajas": "The musicians' catering, untouched: four tortillas and two dummies! Into the bag. The dummies are their business.",
	"saw_sietelomas": ["You count the hills as you climb: one, two, three, four, five, six, seven. Eight.", "The eighth is breathing. Its tail is curled round a street lamp and one eye is open, the colour of the street lamps. It blinks, and every light in the neighbourhood blinks with it."],
	"aparejador": ["Careful, you are standing in the living room! This is a third-floor flat with a terrace. Building starts any day now. The plan says so."],
	"aparejador_lost": ["The project will have to be redrawn. Again."],
	"aparejador_after": ["I have been coming to mark this out for twenty years. I set the stakes, come back in a year and the weeds have eaten them. The weeds get their permit."],
	"grafitera": ["It is not vandalism: there is not even a wall here. I had to bring my own."],
	"grafitera_lost": ["You have painted over me."],
	"grafitera_after": ["Garabatos come off half-built walls. If the wall is ever finished, they leave. That is why there are so many here."],
	"chatarrero_valdecarros": ["Brand new street lamps, never lit, in the middle of a field. I am saying nothing. I just look at them. Fondly."],
	"chatarrero_valdecarros_lost": ["All I am taking home is the upset."],
	"chatarrero_valdecarros_after": ["The site hut has its shutter down and its motor dead. A good jolt will start it. Or a good shove of iron."],
	"taquillero_villa": ["Lejanías, Vallecas station. The station is in Vallecas. Do not laugh: there are places where it is not."],
	"rival_villa": ["LOOK! Look where the station is! INSIDE! You get off the train and there you are!", "I cycled to Coslada, took the train here and got in BEFORE you. For the first time in my life.", "I am not wasting it. Fight!"],
	"rival_villa_no": ["No? Fine. I shall stay on the platform, enjoying it. Look how near everything is."],
	"rival_villa_lost": ["…Well. I did get here first. You cannot take that away.", "You know what? I am going to the Last Stage. To Sol. I have eight stamps and a letter from my mother.", "It says I am “very persistent”. If that does not get me in, they have no mothers."],
	"rival_villa_won": ["I WON! AND I GOT HERE FIRST! Somebody take my picture with the station behind me."],
	"repartidor_villa": ["I deliver all over Vallecas. I know every doorway, every dog and every third floor without a lift."],
	"repartidor_villa_lost": ["Nobody in at the time of delivery."],
	"repartidor_villa_after": ["The boss of the neighbourhood is up on the Cerro, setting up the concert. Go up by the avenue. And take something of earth: hers all run off a plug."],
	"abuelo_villa": ["I was born in Vallecas when Vallecas was a village. Then Madrid came to live here. Not the other way round."],
	"abuelo_villa_2": ["The light goes for a second every other minute. In my day it went for the whole evening and we did not complain. We complained about other things."],
	"vecina_villa": ["From Coslada, on foot? By way of Meco? Son, what you have is a lot of spirit. You will fit in here."],
	"vecina_villa_2": ["Paqui runs the lights of half the neighbourhood and the sound of the other half. If she catches a cold we are left in the dark and in silence. We look after her."],
	"nino_villa": ["My dad says Vallecas is another country. My mum says it is a continent. I think it is a planet, but they don't let me vote."],
	"nino_villa_2": ["They are throwing water in Palomeras. Don't take anything that can't get wet. So: don't go."],
	"patinadora_albufera": ["This avenue is downhill all the way to Madrid. The trouble is coming back. So we don't go."],
	"patinadora_albufera_lost": ["Emergency stop."],
	"patinadora_albufera_after": ["Seen the street lamps? They all dip together, every five minutes. As if something very big had plugged in a toaster."],
	"senora_carro": ["My trolley is full and I have two loaves. Don't keep me, my fish is thawing. Go on then: a quick one."],
	"senora_carro_lost": ["The fish. I knew it."],
	"senora_carro_after": ["Up for the Cerro, down for Palomeras. I give no more directions: I only get the blame afterwards."],
	"jubilado_albufera": ["I sit here and watch the avenue go by. It goes slowly, but it goes."],
	"jubilado_albufera_2": ["They have shut the metro for some railway works. Railway. In the metro. Somebody explain it to me slowly."],
	"madre_albufera": ["Are you the one with the stamps? My son says he saw eight hills on the Cerro. I have stopped his sugary snacks."],
	"madre_albufera_2": ["…Then I went up to hang the washing. There are eight. He has his snacks back."],
	"guardia_metro": ["Metro entrance. Closed. Don't ask me until when: I asked and they gave me a form.", "It was blue. I needed the green one."],
	"chaval_cubo": ["WATER COMING!", "…That was a warning. It is more sporting that way."],
	"chaval_cubo_lost": ["I have run dry!"],
	"chaval_cubo_after": ["We have a sea here one day a year. We bring it ourselves, in buckets. Not much of a sea, but it is ours."],
	"chavala_manguera": ["I have the hose from our doorway and the residents' permission. Well: my gran's, and she chairs the residents."],
	"chavala_manguera_lost": ["They have cut off my water."],
	"chavala_manguera_after": ["Barreñones come out when there is water and a racket. The rest of the year they sleep in the yards, face down, like any decent washtub."],
	"vecino_balcon": ["I was going down for bread. I live on the second floor. I have been in this square three hours and I am on my fourth bucket. Take that!"],
	"vecino_balcon_lost": ["Up I go, then. No bread and soaked through."],
	"vecino_balcon_after": ["Behind the fence there is a yard. And in front of the yard, a cat. That cat would not move for the mayor. Try water. Or give it a fright, if you dare."],
	"abuela_palomeras": ["We built this neighbourhood ourselves, at night, brick by brick. So when the light goes we do not panic: we know how to work in the dark."],
	"abuela_palomeras_2": ["Get wet, son. What gets wet in Vallecas dries in Vallecas."],
	"nina_palomeras": ["If you beat the three with the buckets I will give you something. It is not a bucket. Well, it is."],
	"nina_palomeras_2": ["You beat them! Here. Its name is Cubillo. Don't tip it over: it gets cross and gives it all back."],
	"nina_palomeras_3": ["Heavy, isn't it? That is because the water in it is from here."],
	"montador": ["One, two. One, two. Yes. Yes. Testing.", "…Oh, you are here to fight. I thought you were the one with the cables."],
	"montador_lost": ["The signal has gone."],
	"montador_after": ["I have carried forty cases up that hill. The boss says we are two short. We are always two short."],
	"tecnica_luces": ["I do the lights. With the sunset you get here, my job is to keep out of the way. For you I will make an exception."],
	"tecnica_luces_lost": ["Fade to black."],
	"tecnica_luces_after": ["Every five minutes the voltage drops on my board. It is not the neighbourhood: it uses what it always uses. Something is pulling from the other end of the cable."],
	"corredor_cerro": ["I run up and down the seven hills every evening. Today it took a minute longer and I swear I was no slower."],
	"corredor_cerro_lost": ["Too many hills for me today."],
	"corredor_cerro_after": ["I am telling you because you will not believe me: I ran over the eighth. It was warm."],
	"pareja_atardecer": ["Shh. The sun is going down. I came to watch it in silence with my boyfriend. My boyfriend has not come. It will do anyway. On guard!"],
	"pareja_atardecer_lost": ["The sun has gone down. So have I."],
	"pareja_atardecer_after": ["Stay until the last minute of light and a little pink cloud turns up that does not belong to the sky. Atardecín. It lasts as long as it lasts."],
	"guitarrista": ["I am playing tonight. Well: before the ones who play. Well: while they set up. Will you hear one? It comes with a fight."],
	"guitarrista_lost": ["That was my best song."],
	"guitarrista_after": ["Paqui lets nobody on that stage who has not got past Chema and Lore. I have been trying for three years. And I can play."],
	"paqui": ["Paqui. Electrician. And sound, and lights, and the one with the key to the fuse box. If anything lights up round here, it was me.", "The Neighbourhood Stamp? You do not ask for that, you earn it. Come up on stage, I will give you monitors."],
	"paqui_wait": ["Nobody comes on stage without a sound check: Chema first, then Lore. I plug in nobody untested."],
	"paqui_no": ["No hurry. We do not start until the sun goes."],
	"paqui_lost": ["You have blown my fuses. The ones in the box and the spares.", "Hand me the pass. The Neighbourhood Stamp. Nine out of nine. All Madrid can see you up here, just so you know.", "Now listen, because I am not putting this through the speakers."],
	"paqui_after": ["The light dips every five minutes. I have followed the drop cable by cable, from one substation to the next. It ends under Sol. Something very big is turning down there and will not stop.", "The Last Stage is at Sol too, in the building with the clock. But its street door has been closed for works for years. The way in is from above: the old cable car of the fairground in the Casa de Campo.", "I keep their wiring. Take my crew wristband: it opens the turnstile. At night it is shut and nobody is there… nearly nobody. The station will sell you a ticket there now."],
	"paqui_after_2": ["I know about the hill too many. I have earthed it. It did not complain."],
	"page_cubillo": "A beach bucket full to the brim. Tip it over and it gets cross, and gives the water back with interest.",
	"page_barrenon": "A zinc washtub of the old kind. It sleeps face down in the yards and wakes when it hears a tap.",
	"page_bocarriega": "A street hydrant with a temper. On hot days it opens by itself and the whole neighbourhood is grateful.",
	"page_altavocin": "A small speaker with a lot to say. It goes “pop” before it sounds, to give you time to regret it.",
	"page_bafleton": "A stage speaker. You feel its bass in your chest three streets away. Windows cannot stand it.",
	"page_garabato": "A scribble that peeled off a half-built wall. Nobody knows what it says. Neither does it.",
	"page_grafiton": "A huge tag that glows at night. Where it leans, it leaves its name. Nobody can read it, everybody respects it.",
	"page_atardecin": "A little cloud that comes out only for the twenty minutes of sunset. Some people climb the hill every evening just in case.",
	"page_sietelomas": "One of the Old Ones. A sleeping lizard so big that benches and paths were laid on it. When it blinks, the street lamps blink.",
```

### 7.6 Goals

| Key | Shown while |
|---|---|
| `goal_vallecas` | `carrizo` held, `seen_villa` not set |
| `goal_barrio` | `seen_villa` set, `barrio` not held |

### 7.7 Tests to write

- The five maps pass the map checks. `valdecarros`' west half is reached only through
  `maleza_valdecarros`, which opens with `has_tijeras` and nothing else, for good, with no breath
  spent; the site hut only through `cierre_valdecarros` (rayo or metal, rank 2).
- `villa` is a station; after `has_pulsera` every clerk also offers `lago` (section 8) though it
  has not been seen.
- Izan waits on `villa`'s platform from the first visit until beaten; losing to him has no cost
  beyond the usual.
- `nina_palomeras` gives one Cubillo at level 10, once, after `chaval_cubo`, `chavala_manguera`
  and `vecino_balcon` are beaten; with a full team it goes to the box.
- `gato` opens with oscuridad or agua at rank 2; `cajas_tiopio` only with `bidonazo`.
- The hilltop of `tiopio` is reached only by its two stairs; Paqui stands on `:` and is fought
  from `[15, 4]`; she waits for `montador` and `tecnica_luces`; beating her adds `barrio` and
  `has_pulsera`; with eight stamps her team is Relampardal 40, Radiogrillo 41, Grafitón 41,
  Libelulón 42, Bafletón 43.
- The glimpse on the hill plays once and sets `saw_sietelomas`.
- With nine stamps the pass screen shows nine and the goal turns to `goal_feria`.
- Reference team at 43 with two Tierra creatures beats Paqui on normal about three times in four;
  with none, about one in three.

### 7.8 Built, and how it differs from the above

- The stamp is in the bar, not on the hill: `bar` is a room off `albufera` ("Bar de la Esquina"),
  with a zinc counter, omelette and bravas under a cover, a 3D printer that never finishes, a
  shelf of printed figures, a printed scoreboard, napkins and two scarves of invented colours, and
  Fabio's glass of regular cola on a high table. No alcohol, no betting, no brand.
- The two leaders are `primo_ruben` (who carries the team, the stamp and the key) and
  `primo_fabio` (`sides_with`): one fight, `turns` saying who calls each creature out, `figure`
  the one picture of both. Five creatures, not six: Relampardal, Radiogrillo, Urracero, Vencejet
  and Bafletón (as Chulapal until it is drawn). A fight of two against two is not built.
- Two helpers: Vane, who keeps the score, is always fought; Lolo the waiter may be replaced
  (`instead`) by a first win at the dartboard or by carrying Fabio the glass the barman hands
  over. Darts: `game/darts.gd` and `view/darts_view.gd`, three throws with one button.
- They give the stamp, the wristband and a printed Parlotín (`keepsake`: a flag and a line; the
  bag has no place for keepsakes).
- Paqui is a trainer on the stage with three creatures; her after-line keeps the lead about the
  lights and sends the player to the bar. Chus and Lore are trainers beside the stage and gate
  nothing.
- The road: the west exits of `cantiles` ask for the Reed Stamp; the brush in `valdecarros` is an
  obstacle with `item` (E2 as a one-line rule): the shears the player holds open it, no creature
  does. The wall of crates is a technique-only obstacle like the others (Barrel Slam).
- The Last Stage is named as the invented Casa de los Sellos wherever a line mentioned its building.
- The station of the Villa has a clerk and Izan, who fights there; its panel is a halt of the train (`LillomonMaps.STATIONS`).
  The girl of Palomeras gives nothing; the girl with the hose hands over Cubillo once beaten
  (`brings`). The glimpse on the hill is a shape drawn by code (`lomas_niebla`).
- The tall blocks (`bloque_5`) and the church with a tower (`iglesia_torre_7`) stand on as many
  rows of roof as they are tall, so nobody walks behind them.
- The nine creatures of 7.4 are in `PLANNED` with stand-ins; their four own techniques are not in
  `game/techniques.gd` until they are drawn. People whose sheet has no fight figure borrowed one
  (the surveyor is Fidel, the runner Borja; there is no second Ramiro and no third Rubén).

<!-- S8 -->
## 8. The fairground at night

An invented amusement park by the lake of the Casa de Campo, the **Feria del Lago**, shut for
the night. Nothing in it is the real park: no ride, mascot, layout or name is taken from it, and
the zoo next door does not exist here. The rides are the way through: the witch train is a dark
maze walked along its rails, the roller coaster is climbed on foot up three tiers of track, and
the big wheel's square holds the one person awake, the night watchman, and behind him an old
cable car that goes down to the Puerta del Sol and is on no map.

It is the last dungeon: no stamp, no leader, a boss at 46 and the only vet at its door.

**How the player gets here.** Lejanías sells a ticket to the invented stop `lago`
("Casa de Campo") from the moment `has_pulsera` is set, though the map has not been seen (E12,
one exception). The park's gate asks for the wristband. The maps are always drawn at night
(`"sky": "night"`, E16) and use their night lists at any hour.

### 8.1 Maps

| Id | Place | Size | What is on it | Exits |
|---|---|---|---|---|
| `lago` | the lake of the Casa de Campo (real place; the stop is invented) | 26×17 | Lejanías, a kiosk (shop), the lifeguard (vet), the lake crossed by boat to an islet with a find, grass, 1 trainer afloat; fishing | W `feria` (asks for `pulsera`) |
| `feria` | invented | 34×22 | the avenue, the witch train's door, three shut booths, the carousel, weeds where creatures live, a yard of prizes behind a dead generator (`generador`: rayo or fuego, rank 2) and inside it a booth's shutter only Trasnochada slips through (side reward); the staff gate north, shut until the watchman is beaten; 2 trainers | E `lago`, door `bruja`, N `noria` (after `sereno`) |
| `bruja` | invented: the witch train | 26×18 | dark (`linterna`): four walls make the track go up, down, up and down; cardboard witches, a cauldron, cobwebs (its grass); a generator opens the tunnel door through the second wall (a short cut, never needed); 2 trainers | `feria`, E `rusa` |
| `rusa` | invented: the roller coaster | 30×20 | three tiers of wooden track joined by stairs at alternate ends, parked cars to walk round, a siding at the top behind a generator with a find; 2 trainers | W `bruja`, E (top) `noria` |
| `noria` | invented: the big wheel | 24×18 | the wheel, the cable car's hut, the watchman on its doorstep, 1 trainer | W `rusa`, S `feria`, door `sol` |

Three additions, all small: an exit's `"after": "<npc id>"` (shut until that trainer is beaten,
E17, text `road_needs_<npc id>`); a trainer's `"steps_aside": [x, y]` (he moves there when beaten,
E15); `"sky": "night"` (E16).

```gdscript
	"lago": {
		"rows": [
			"TTTTTTTTTTTTTTTTTTTTTTTTTT",
			"tttttttttttttttttttttttttt",
			"tttttttttttttttttttttttttt",
			"TppppppppppppppppppppppppT",
			"T..RRRR.....s.......RRRR.T",
			"To.RRRR.lwwwwwwwwwwlRRRR.T",
			"T..BWDB..wwwwwwwwww.BWDB.T",
			"T.......swwwwwwwwww.....oT",
			"T.......kwwww..wwwwk.....T",
			"T.,,,,,..wwww..wwww.,,,,.T",
			"T.,,,,,..wwwwwwwwww.,,,,.T",
			"T.,,,,,.bwwwwwwwwwwb,,,,.T",
			"T.s.....................TT",
			"aaaaaaaaaaaaaaaaaaaaaaaaaT",
			"aaaaaaaaaaaaaaaaaaaaaaaaaT",
			"T........................T",
			"TTTTTTTTTTTTTTTTTTTTTTTTTT",
		],
		"exits": [{"at": [0, 13], "to": "feria", "land": [32, 10], "item": "pulsera"}, {"at": [0, 14], "to": "feria", "land": [32, 11], "item": "pulsera"}],
		"npcs": [
			{"id": "taquillero_lago", "at": [5, 7], "actor": "revisor", "facing": "down", "name": "revisor", "says": "taquillero_lago", "station": true},
			{"id": "quiosquera", "at": [22, 7], "actor": "tendera", "facing": "down", "name": "tendera", "shop": ["pipas", "palomitas", "chupete", "bocata", "tortilla", "cantimplora"]},
			{"id": "socorrista", "at": [17, 12], "actor": "veterinaria", "facing": "down", "name": "vet", "vet": true},
			{"id": "remero_lago", "at": [11, 10], "actor": "remero", "facing": "right", "team": [["anadon", 42], ["espadanon", 42], ["acequion", 43]], "gives": "cantimplora"},
			{"id": "corredora_lago", "at": [4, 12], "actor": "corredor", "facing": "right", "name": "corredora", "says": "corredora_lago"},
		],
		"finds": [{"id": "find_islote", "at": [14, 8], "item": "tortilla", "gives": {"tortilla": 3, "cantimplora": 3}, "text": "found_islote"}],
		"signs": [{"at": [8, 7], "text": "sign_lago"}, {"at": [2, 12], "text": "sign_feria_puerta"}, {"at": [12, 4], "text": "sign_casa_campo"}], "pictures": {"3,4": "apeadero_4", "20,4": "quiosco_4"},
		"boat": true,
		"fish": {"wild": ["barbazo", "acequion", "graveron"], "rare": "alcionin", "levels": [39, 41]},
		"wild": ["anadon", "espadanon", "tejagato", "raposal"], "night": ["trasnochon"], "rare": "alcionin", "levels": [39, 41],
	},
```

```gdscript
	"feria": {
		"rows": [
			"TTTTTTTTTTTTTTTTxxTTTTTTTTTTTTTTTT",
			"T...............xx...............T",
			"T...............xxs..............T",
			"T..RRRRR..RRRRR.xx.RRRRR..RRRRR..T",
			"T..RRRRR..RRRRR.xx.RRRRR..RRRRR..T",
			"T..BWDWB..BWWWB.xx.BWWWB..BWWWB..T",
			"T....x.s........xx...............T",
			"T....x..........xx.......,,,,,,..T",
			"T.o..x...b......xx....b..,,,,,,..T",
			"T....x..........xx............s..T",
			"Txxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx",
			"Txxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx",
			"T.................s..............T",
			"T.,,,,,,....lxxxxxxxxl..fffffffffT",
			"T.,,,,,,.....xxxxxxxx...f...f....T",
			"T.,,,,,,.....xxxFFxxx..sf.c.f.cc.T",
			"T.,,,,,,.....xxxxxxxx.......f....T",
			"T.,,,,,,....lxxxxxxxxl..f.c.f....T",
			"T.......................f........T",
			"T........v.....o........f...f.U..T",
			"TT..................U...f........T",
			"TTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTT",
		],
		"exits": [{"at": [33, 10], "to": "lago", "land": [1, 13]}, {"at": [33, 11], "to": "lago", "land": [1, 14]}, {"at": [5, 5], "to": "bruja", "land": [3, 15], "item": "linterna"}, {"at": [16, 0], "to": "noria", "land": [11, 16], "after": "sereno"}, {"at": [17, 0], "to": "noria", "land": [12, 16], "after": "sereno"}],
		"npcs": [
			{"id": "limpiadora", "at": [12, 9], "actor": "senora", "facing": "down", "team": [["bidoncol", 42], ["bocarriega", 42]], "gives": "cantimplora"},
			{"id": "feriante", "at": [21, 6], "actor": "tendero", "facing": "down", "team": [["porrazo", 42], ["urracero", 43]], "gives": "bocata"},
		],
		"finds": [{"id": "find_feria_luces", "at": [26, 18], "item": "tortilla", "gives": {"tortilla": 3, "bocata": 2}, "text": "found_feria_luces"}, {"id": "find_caseta", "at": [30, 17], "item": "tortilla", "gives": {"tortilla": 5, "chupete": 3}, "text": "found_caseta"}, {"id": "find_feria", "at": [3, 19], "item": "palomitas"}],
		"obstacles": [{"id": "generador_feria", "at": [24, 16], "kind": "generador", "elements": ["rayo", "fuego"], "rank": 2}, {"id": "tombola_feria", "at": [28, 18], "kind": "tombola", "technique": "trasnochada"}],
		"signs": [{"at": [30, 9], "text": "sign_feria"}, {"at": [7, 6], "text": "sign_tren_bruja"}, {"at": [18, 12], "text": "sign_tiovivo"}, {"at": [18, 2], "text": "sign_puerta_personal"}, {"at": [23, 15], "text": "sign_generador"}], "pictures": {"3,3": "tren_bruja_5", "10,3": "caseta_tiro_5", "19,3": "caseta_churros_5", "26,3": "caseta_tombola_5"},
		"looks": {"F": "tiovivo", "x": "suelo_feria", "c": "peluches"},
		"wild": ["churrin", "caballitin", "altavocin", "tejagato"], "night": ["trasnochon"], "rare": "", "levels": [39, 41],
	},
```

```gdscript
	"bruja": {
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
			"NnnnnnNNnYnNNnnnNNnnnNN,,N",
			"NnnnnnNNnnnNNnnnNNnnnNN,,N",
			"NnnnnnNNnnnnn,,,NNnYnNN,,N",
			"NnnnnnNNnnnnn,,,NNnnnNN,,N",
			"NnnnnnNNnnnnn,,,NNnnnNNnnN",
			"NNNnNNNNNNNNNNNNNNNNNNNNNN",
		],
		"exits": [{"at": [3, 17], "to": "feria", "land": [5, 6]}, {"at": [25, 8], "to": "rusa", "land": [1, 16]}, {"at": [25, 9], "to": "rusa", "land": [1, 17]}],
		"npcs": [
			{"id": "nino_escondido", "at": [4, 6], "actor": "nino", "facing": "down", "team": [["escobruja", 42], ["trasnochon", 42]], "gives": "palomitas"},
			{"id": "mecanico_guardia", "at": [14, 8], "actor": "obrero", "facing": "left", "team": [["radiogrillo", 43], ["somierana", 43], ["bidoncol", 43]], "gives": "bocata"},
		],
		"finds": [{"id": "find_bruja", "at": [24, 14], "item": "tortilla", "gives": {"tortilla": 2, "cantimplora": 2}, "text": "found_bruja"}, {"id": "find_caldero", "at": [2, 2], "item": "palomitas"}],
		"obstacles": [{"id": "generador_bruja", "at": [11, 9], "kind": "generador", "elements": ["rayo", "fuego"], "rank": 2}],
		"signs": [{"at": [9, 12], "text": "sign_caldero"}, {"at": [19, 14], "text": "sign_bruja_muneca"}], "pictures": {},
		"dark": true,
		"looks": {"M": "bruja_carton", "Y": "caldero", ",": "telaranas", "n": "via_tren"},
		"wild": ["trasnochon", "extravion", "grafiton"], "night": ["trasnochon"], "rare": "escobruja", "levels": [40, 42],
	},
```

```gdscript
	"rusa": {
		"rows": [
			"TTTTTTTTTTTTTTTTTTTTTTTTTTTTTT",
			"TiiiiiiiiiiiijiiiiijiiiiiiiiiT",
			"TiiiiiiiOiiiijiiiiijiiiiiiiiii",
			"TiiiiiiiiiiiijjjijjjiiiiOiiiii",
			"TiiiiiiiiiiiiiiiiiiiiisiiiiiiT",
			"T^^^Q^^^^^^^^^^^^^^^^^^^^^^^^T",
			"TiiiiiiiiiiijiiiiiiijiiiiiiiiT",
			"TiiiiiiiiiiiiiiiiiiijiiiiiiiiT",
			"TiiiiiiiiiiijiiiiiiiiiiisiiiiT",
			"TiiiiiiiiiiijiiiiiiijiiiiiiiiT",
			"T^^^^^^^^^^^^^^^^^^^^^^^^Q^^^T",
			"TiiiiiiiiijiiiiiiiiiiiiiiiiiiT",
			"TiiiiiiiiijiiiiiiijiiiiiiiiiiT",
			"TiiiiiiiiiiiiiiiiijiiiiiiiiiiT",
			"TiiiiiiiiijiiiiiiijiiiiiiiiiiT",
			"T^^^Q^^^^^^^^^^^^^^^^^^^^^^^^T",
			".............................T",
			"...s..b.............l........T",
			"T...........U.............o..T",
			"TTTTTTTTTTTTTTTTTTTTTTTTTTTTTT",
		],
		"exits": [{"at": [0, 16], "to": "bruja", "land": [24, 8], "item": "linterna"}, {"at": [0, 17], "to": "bruja", "land": [24, 9], "item": "linterna"}, {"at": [29, 2], "to": "noria", "land": [1, 9]}, {"at": [29, 3], "to": "noria", "land": [1, 10]}],
		"npcs": [
			{"id": "maquinista_rusa", "at": [14, 13], "actor": "soldadora", "facing": "left", "team": [["tiovivon", 44], ["relampardal", 44]], "gives": "bocata"},
			{"id": "novios", "at": [9, 7], "actor": "joven", "facing": "right", "team": [["mangaviento", 43], ["vencejet", 44]], "gives": "palomitas"},
		],
		"finds": [{"id": "find_rusa_cima", "at": [16, 1], "item": "tortilla", "gives": {"tortilla": 4, "bocata": 4}, "text": "found_rusa_cima"}, {"id": "find_rusa", "at": [27, 12], "item": "cantimplora"}],
		"obstacles": [{"id": "generador_rusa", "at": [16, 3], "kind": "generador", "elements": ["rayo", "fuego"], "rank": 2}],
		"signs": [{"at": [3, 17], "text": "sign_rusa"}, {"at": [24, 8], "text": "sign_rusa_altura"}, {"at": [22, 4], "text": "sign_rusa_cima"}], "pictures": {},
		"looks": {"i": "via_madera", "^": "andamio", "j": "vagoneta"},
		"wild": [], "night": [], "rare": "", "levels": [0, 0],
	},
```

```gdscript
	"noria": {
		"rows": [
			"TTTTTTTTTTTTTTTTTTTTTTTT",
			"T......................T",
			"T.........RRRRR........T",
			"T.........RRRRR........T",
			"T.........BWDWB........T",
			"TxxxxxxxxlxxxxxlxsxxxxxT",
			"TxxsxxxxxxxxxxxxxxxxxxxT",
			"TxxFFFFFxxxxxxxxxxxxxxxT",
			"TxxFFFFFxxxxxxxxxxccxxxT",
			"xxxFFFFFxxxxxxxxxxccxxxT",
			"xxxFFFFFxxxxxxxxxxxxxxxT",
			"TxxFFFFFxxxxxxxxxxxxxxxT",
			"TxxxxxxxxxxxxxxxxxxxxxxT",
			"TxxxxxxxxxxxxxxxxxxxxxxT",
			"TxxxxxxxlxxxxxxlxxxxxxxT",
			"TxbxxxxxxxxxxxxxxxxxxbxT",
			"TxxxxxxxxxxxxxxxxxxxxxxT",
			"TTTTTTTTTTTxxTTTTTTTTTTT",
		],
		"exits": [{"at": [0, 9], "to": "rusa", "land": [28, 2]}, {"at": [0, 10], "to": "rusa", "land": [28, 3]}, {"at": [11, 17], "to": "feria", "land": [16, 1], "after": "sereno"}, {"at": [12, 17], "to": "feria", "land": [17, 1], "after": "sereno"}, {"at": [12, 4], "to": "sol", "land": [5, 5]}],
		"npcs": [
			{"id": "sereno", "at": [12, 5], "actor": "sereno", "facing": "down", "team": [["trasnochon", 43], ["extravion", 44], ["tejagato", 44], ["grafiton", 45], ["porrazo", 45], ["tiovivon", 46]], "steps_aside": [13, 5], "scene": "noria"},
			{"id": "feriante_tombola", "at": [17, 10], "actor": "tendero2", "facing": "left", "team": [["grafiton", 44], ["bafleton", 44], ["porrazo", 45]], "gives": "tortilla"},
		],
		"signs": [{"at": [17, 5], "text": "sign_teleferico"}, {"at": [3, 6], "text": "sign_noria"}], "pictures": {"10,2": "teleferico_5"},
		"looks": {"F": "noria", "x": "suelo_feria", "c": "peluches"},
		"wild": [], "night": [], "rare": "", "levels": [0, 0],
	},
```

### 8.2 Story beats

1. The stop by the lake, at night. The kiosk is open "because closing it is more work". The
   lifeguard heals: nobody has needed saving from the lake since it was drained and refilled.
   Goal: `goal_feria`.
2. The gate: the turnstile reads the wristband and says "STAFF. GOOD EVENING, PAQUI."
3. The fair in the dark: every bulb off, the carousel turning a quarter of a turn by itself each
   time the ground hums. A cleaner who has not been told the day shift ended.
4. The witch train, by lantern. A boy who hid at closing time to see whether the witch is real.
   She is cardboard. He is disappointed and will not leave.
5. The coaster, on foot. At the top, a couple who got on at six in the evening and are waiting
   for it to start again.
6. The wheel. **Nicasio, el Sereno**, has been the night watchman for eleven years and has
   reported the hum every morning for eleven years, on the blue form. He takes the player for the
   noise and arrests it. Beaten, he hears that the hum goes on, steps aside and opens the cable
   car. Goal: `goal_sol` (section 9).

### 8.3 People and teams

Nothing here moves with the stamps: the teams are as written.

| Id (name) | Actor | Where | Team | Gives |
|---|---|---|---|---|
| `sereno` (Nicasio), boss | `sereno` (new art: a tall thin man in a long coat and cap, a ring of keys, a torch) | `noria` | trasnochon 43, extravion 44, tejagato 44, grafiton 45, porrazo 45, tiovivon 46 | the way to `sol` |
| `remero_lago` (Borja) | `remero` | `lago`, afloat | anadon 42, espadanon 42, acequion 43 | cantimplora |
| `limpiadora` (Charo) | `senora` | `feria` | bidoncol 42, bocarriega 42 | cantimplora |
| `feriante` (Ginés) | `tendero` | `feria` | porrazo 42, urracero 43 | bocata |
| `nino_escondido` (Lucas) | `nino` | `bruja` | escobruja 42, trasnochon 42 | palomitas |
| `mecanico_guardia` (Tomás) | `obrero` | `bruja` | radiogrillo 43, somierana 43, bidoncol 43 | bocata |
| `maquinista_rusa` (Petra) | `soldadora` | `rusa`, first tier | tiovivon 44, relampardal 44 | bocata |
| `novios` (Álex) | `joven` | `rusa`, second tier | mangaviento 43, vencejet 44 | palomitas |
| `feriante_tombola` (Amador) | `tendero2` | `noria` | grafiton 44, bafleton 44, porrazo 45 | tortilla |

The Sereno's six are the fair itself at night: the owl, the lost suitcase, the roof cat, the tag
on the shutter, yesterday's fried dough and the carousel. Luz and Tierra carry the fight; Tiovivón
is the one that punishes a team of only Luz.
*Reused lines*: Trasnochón, Extravión, Tejagato, Grafitón, Anadón, Espadañón, Acequión,
Bidoncol, Bocarriega, Urracero, Radiogrillo, Somierana, Relampardal, Mangaviento, Vencejet,
Bafletón.

### 8.4 Creatures (5)

```gdscript
	"churrin": {"name": "Churrín", "element": "fuego", "don": "fuelle", "hp": 44, "attack": 52, "defence": 40, "speed": 52, "techniques": [["embestida", 1], ["ascua", 1], ["zancadilla", 5], ["pedrada", 11], ["chamusquina", 16], ["parapeto", 22], ["fogonazo", 28], ["brio", 33]], "catch": 0.4, "evolves": "porrazo", "at": 42},
	"porrazo": {"name": "Porrazo", "element": "fuego", "don": "fuelle", "second": "roca", "hp": 80, "attack": 92, "defence": 78, "speed": 44, "techniques": [["embestida", 1], ["ascua", 1], ["zancadilla", 5], ["pedrada", 11], ["chamusquina", 16], ["parapeto", 22], ["fogonazo", 28], ["brio", 33]], "catch": 0.4, "evolves": "", "at": 0},
	"caballitin": {"name": "Caballitín", "element": "metal", "don": "caracter", "hp": 44, "attack": 50, "defence": 48, "speed": 46, "techniques": [["embestida", 1], ["chatarrazo", 1], ["amago", 5], ["destello", 11], ["limadura", 16], ["contraluz", 22], ["clarear", 28], ["brio", 33]], "catch": 0.35, "evolves": "tiovivon", "at": 43},
	"tiovivon": {"name": "Tiovivón", "element": "metal", "don": "caracter", "second": "luz", "hp": 76, "attack": 84, "defence": 80, "speed": 54, "techniques": [["embestida", 1], ["chatarrazo", 1], ["amago", 5], ["destello", 11], ["limadura", 16], ["contraluz", 22], ["clarear", 28], ["brio", 33]], "catch": 0.35, "evolves": "", "at": 0},
	"escobruja": {"name": "Escobruja", "element": "oscuridad", "don": "arranque", "second": "viento", "hp": 46, "attack": 56, "defence": 42, "speed": 66, "techniques": [["embestida", 1], ["susto", 1], ["rafaga", 1], ["amago", 6], ["acecho", 14], ["soplido", 20], ["coco", 26]], "catch": 0.2, "evolves": "", "at": 0},
```

```gdscript
	"fritanga": {"es": "Fritanga", "en": "Deep Fry", "of": "porrazo", "element": "fuego", "power": [55, 80, 140], "cost": [6, 10, 16],
		"state": "quemado", "chance": [50, 60, 70]},
	"ultimavuelta": {"es": "Última vuelta", "en": "Last Lap", "of": "tiovivon", "element": "metal", "power": [50, 75, 130], "cost": [6, 10, 16], "pounce": 1.5},
```

| Id | Lives | Look, for the art prompt | Checked against |
|---|---|---|---|
| `churrin` | weeds of `feria` | A loop of freshly fried ridged dough, golden, tied in a knot like a ribbon, steam rising, two bright eyes on the knot and a dusting of sugar like freckles. | The genre's food creatures are ice cream, whipped cream, an apple, a candy-floss puff and a puppy of bread dough. No fried loop. The dough puppy is why Meco, the bread town, has no bread creature. |
| `porrazo` | — | A thick, dark, day-old fried dough club as big as a forearm with two short arms and a scowl, hard as a brick, wrapped round the middle in a cone of grey paper stained with oil. | as above |
| `caballitin` | weeds of `feria` | A small carousel horse come off its ride: cream paint a little chipped, a red saddle, a golden twisted pole still through its back, which it carries proudly like a lance. | The genre's fire pony and its unicorn; ours is painted wood and brass on a pole, with no flame, horn or flesh. |
| `tiovivon` | — | A whole small carousel walking on its base: a striped red and cream canopy for a hat, a ring of warm bulbs (three of them out), four tiny empty horses going round its middle, a sleepy fairground face on the central drum. | No carousel creature known in the genre leader. |
| `escobruja` | rare in `bruja` | A witch's broom flying by itself: a crooked handle with a knot for an eye, bristles of straw blown back like hair, a small purple rag tied on that flutters like a cape. No witch. | The genre's witch-hatted crow and its wailing ghost in a witch's shape: ours is only the broom. |

### 8.5 Texts

```gdscript
	# es
	"map_lago": "Lago de la Casa de Campo", "map_feria": "Feria del Lago", "map_bruja": "El Tren de la Bruja",
	"map_rusa": "La Montaña Rusa", "map_noria": "La Noria",
	"name_sereno": "Nicasio", "name_remero_lago": "Borja", "name_limpiadora": "Charo", "name_feriante": "Ginés", "name_nino_escondido": "Lucas",
	"name_mecanico_guardia": "Tomás", "name_maquinista_rusa": "Petra", "name_novios": "Álex", "name_feriante_tombola": "Amador", "name_corredora": "Corredora",
	"goal_feria": "Coge el Lejanías hasta Casa de Campo y cruza la feria de noche hasta el teleférico",
	"road_needs_pulsera": "El torno no gira. Un cartel: «CERRADO. Solo personal con pulsera».",
	"road_needs_sereno": "PUERTA DE PERSONAL. Cerrada por dentro. La llave la lleva el sereno, y el sereno no la suelta.",
	"turnstile_pulsera": "El torno lee la pulsera. «PERSONAL. BUENAS NOCHES, PAQUI.» Gira.",
	"sign_casa_campo": "LEJANÍAS · CASA DE CAMPO. Última parada antes de Sol. Sol: en breve.",
	"sign_lago": "LAGO. Barcas de remo. Si trae la suya, reme usted. Patos con preferencia.",
	"sign_feria_puerta": "FERIA DEL LAGO. Abierta de 12 a 24. Ahora: no.",
	"sign_feria": "BIENVENIDOS A LA FERIA DEL LAGO. Diversión para toda la familia. De noche, la familia se va y la diversión se queda sola.",
	"sign_tren_bruja": "EL TREN DE LA BRUJA. No recomendado a menores de 6 años, cardiacos ni escobas.",
	"sign_tiovivo": "TIOVIVO. Fuera de servicio. Si gira solo, no es una avería: es lo del suelo.",
	"sign_puerta_personal": "PUERTA DE PERSONAL → NORIA. Solo personal.",
	"sign_generador": "GRUPO ELECTRÓGENO. No tocar. Si no hay más remedio: darle un calambrazo o prenderle la mecha. Firmado: Paqui.",
	"sign_caldero": "El caldero de la bruja. Dentro hay luz verde, humo de mentira y un bocadillo de verdad a medio comer.",
	"sign_bruja_muneca": "Una bruja de cartón piedra con la escoba en alto. Le falta la escoba. La peana dice: «NO SE VA SOLA». Pues se ha ido.",
	"sign_rusa": "MONTAÑA RUSA. Altura mínima: 1,20 m. A pie: bajo su responsabilidad y la de sus piernas.",
	"sign_rusa_altura": "Está usted a 18 metros. No mire abajo. Ha mirado. Todos miran.",
	"sign_rusa_cima": "CIMA. Sonría a la cámara. La foto se recoge a la salida. La salida es por la noria.",
	"sign_noria": "NORIA. Desde arriba se ve todo Madrid. De noche se ve Madrid encendida y un punto que parpadea: Vallecas.",
	"sign_teleferico": "TELEFÉRICO FERIA–SOL. Inaugurado. Nunca abierto al público. Tampoco cerrado.",
	"generador_face": "Un grupo electrógeno, frío y callado. ¿Quién lo arranca?",
	"generador_hint": "Un grupo electrógeno apagado. Una técnica de rayo lo arrancaría de un calambrazo, y una de fuego le prendería la mecha.",
	"generador_strength": "Un grupo electrógeno apagado. A tus lillomon aún les falta fuerza para arrancarlo.",
	"generador_opened": "%s usa %s. ¡El generador tose, arranca y se enciende una ristra de bombillas! La verja se abre sola.",
	"tombola_face": "Una caseta con el cierre echado. Por la rendija se ven peluches del tamaño de un niño. ¿Quién se cuela?",
	"tombola_hint": "El cierre de la caseta no cede: ni rayo ni hierro. Haría falta algo que se cuele de noche por una rendija: la Trasnochada de un Trasnochón.",
	"tombola_opened": "%s usa %s. ¡Se cuela por la rendija y abre desde dentro! Sale con cara de no haber roto un plato.",
	"found_islote": "¡En el islote, la merienda de un remero que no volvió a por ella: tres tortillas y tres cantimploras! A la mochila.",
	"found_feria_luces": "¡Con las bombillas encendidas se ve una caja de premios: tres tortillas y dos bocatas! A la mochila. Siempre toca.",
	"found_caseta": "¡El premio gordo de la tómbola, sin dueño desde 1998: cinco tortillas y tres chupetes! A la mochila. Enhorabuena al agraciado.",
	"found_bruja": "¡Detrás de las telarañas, las propinas del maquinista: dos tortillas y dos cantimploras! A la mochila.",
	"found_rusa_cima": "¡En la vía muerta, el vagón del almuerzo: cuatro tortillas y cuatro bocatas! A la mochila. A esta altura saben mejor.",
	"taquillero_lago": ["Lejanías, Casa de Campo. La siguiente es Sol. Lleva once años siendo la siguiente."],
	"corredora_lago": ["Corro alrededor del lago de noche. De día hay patos, niños y opiniones."],
	"corredora_lago_2": ["La feria está cerrada, pero se oye. No música: un zumbido. Y a veces el tiovivo, que da un cuarto de vuelta y se para. Yo aprieto el paso."],
	"remero_lago": ["Alquilé la barca a las cinco. Media hora. No encuentro el embarcadero y me da apuro preguntar. Ya que estás: ¡combate naval!"],
	"remero_lago_lost": ["Hundido. Moralmente."],
	"remero_lago_after": ["En el islote hay una merienda desde antes de que yo llegara. No es mía. La mía me la comí a las seis, de los nervios."],
	"limpiadora": ["¡No pises, que está fregado! …¿Qué hora es? ¿LAS QUÉ? A mí nadie me ha dicho que se acabó el turno."],
	"limpiadora_lost": ["Encima me lo has puesto todo perdido."],
	"limpiadora_after": ["El tren de la bruja está a oscuras y la puerta de personal la cierra el sereno por dentro. Si quieres llegar a la noria, es por las atracciones. Andando. Ay, criatura."],
	"feriante": ["Zzz… ¡Tres bolas un euro! ¡Siempre toca!… Ah. Es de noche. Da igual: ¡siempre toca! Te toca a ti."],
	"feriante_lost": ["Pues esta vez no ha tocado."],
	"feriante_after": ["El patio de los premios está detrás del generador. Y la tómbola tiene el cierre echado desde el noventa y ocho. Por esa rendija solo cabe la noche."],
	"nino_escondido": ["¡Chsss! Me he escondido al cerrar para ver si la bruja es de verdad.", "Es de cartón. Llevo cuatro horas con una bruja de cartón. Estoy MUY enfadado."],
	"nino_escondido_lost": ["Y encima pierdo. Qué noche."],
	"nino_escondido_after": ["La escoba sí que es de verdad. Se fue volando ella sola. A la bruja le dio igual: es de cartón."],
	"mecanico_guardia": ["Guardia de mantenimiento. Si algo se rompe de noche, lo arreglo. De noche no funciona nada, así que no se rompe nada. Es el mejor trabajo del mundo. No me lo estropees."],
	"mecanico_guardia_lost": ["Parte de avería: yo."],
	"mecanico_guardia_after": ["La puerta del túnel la abre el generador. Si no, se da la vuelta por la vía, como el tren. El tren tarda dos minutos. Tú, lo que tardes."],
	"maquinista_rusa": ["¿Subiendo la montaña rusa ANDANDO? Treinta años en esta cabina y es la primera vez que veo a alguien hacer cola para eso."],
	"maquinista_rusa_lost": ["Descarrilada."],
	"maquinista_rusa_after": ["Son tres pisos. Escalera en una punta, escalera en la otra. Arriba del todo hay una vía muerta con el vagón del almuerzo; el cambio de agujas va con el generador."],
	"novios": ["Nos subimos a las seis de la tarde. Se paró arriba. Dijeron «un momentito». Mi novia se ha dormido. Yo ya he repasado toda mi vida dos veces."],
	"novios_lost": ["Tampoco se me da bien esto. Lo apunto para la tercera vuelta."],
	"novios_after": ["Desde aquí se ve la caseta del teleférico, y a un señor con una linterna que no ha parado de pasear en toda la noche. Yo no bajaba."],
	"feriante_tombola": ["¡Pasen y vean! ¡La tómbola de la suerte! …Cerrada. La suerte también descansa. Pero el combate es gratis y siempre hay premio. Para mí."],
	"feriante_tombola_lost": ["El premio era para ti. Quién lo iba a decir."],
	"feriante_tombola_after": ["A Nicasio no le lleves la contraria con lo del ruido. Lleva once años oyéndolo. Nosotros ya ni lo oímos; él no ha dejado de oírlo ni un día."],
	"sereno": ["¡ALTO! ¿Quién anda? A estas horas aquí solo ando yo, y ando porque me pagan.", "¿Pulsera de montaje? Esa es de la Paqui. La Paqui mide uno sesenta y no lleva mochila.", "Ya sé quién eres. Once años zumba el suelo de esta feria cada noche. Once años bajo cada mañana a Sol a denunciarlo. Y hoy, por fin, lo tengo delante.", "¡Date preso, ruido!"],
	"sereno_no": ["¿Que no? Los ruidos no eligen. De aquí no te mueves."],
	"sereno_lost": ["…Tú no eres el ruido.", "Calla. Escucha. …¿Lo oyes? Sigue. Once años así. Cuatro mil diecisiete formularios azules. Uno por noche.", "Me contestan siempre lo mismo: «Para ruidos, el verde». Y el verde se acabó."],
	"sereno_after": ["El teleférico baja a Sol. No sale en ningún plano: lo pusieron para una inauguración, cortaron la cinta y se les olvidó quitarlo. Yo lo engraso.", "Sube. Y si ahí abajo encuentras a alguien que mande, dile que Nicasio, el de la feria, sigue esperando contestación. Sin prisa. Ya son once años."],
	"sereno_after_2": ["Si ves formularios verdes, cógeme uno. Dos, por si me equivoco al rellenarlo."],
	"sereno_after_Last Stage": ["Esta noche no se oye nada. NADA. He dado la ronda entera esperando el zumbido.", "No sé qué hacer con tanto silencio. He pedido un formulario para quejarme. Era el verde. Ya hay."],
	"page_churrin": "Churro recién hecho, con lazo. Va dejando un rastro de azúcar y a los niños detrás.",
	"page_porrazo": "Una porra de ayer. Dura como un ladrillo, y con la misma conversación. Con chocolate se ablanda, pero nadie se atreve.",
	"page_caballitin": "Caballito que se soltó del tiovivo. Sigue dando vueltas, por costumbre, a todo lo que le gusta.",
	"page_tiovivon": "Un tiovivo entero que echó a andar. Tiene tres bombillas fundidas y se niega a que se las cambien.",
	"page_escobruja": "La escoba de la bruja del tren. Se cansó de esperar a que la bruja fuera de verdad y se fue a volar por su cuenta.",
```

```gdscript
	# en
	"map_lago": "Casa de Campo Lake", "map_feria": "Feria del Lago", "map_bruja": "The Witch Train",
	"map_rusa": "The Roller Coaster", "map_noria": "The Big Wheel",
	"name_sereno": "Nicasio", "name_remero_lago": "Borja", "name_limpiadora": "Charo", "name_feriante": "Ginés", "name_nino_escondido": "Lucas",
	"name_mecanico_guardia": "Tomás", "name_maquinista_rusa": "Petra", "name_novios": "Álex", "name_feriante_tombola": "Amador", "name_corredora": "Runner",
	"goal_feria": "Take Lejanías to Casa de Campo and cross the fairground by night to the cable car",
	"road_needs_pulsera": "The turnstile will not turn. A notice: “CLOSED. Staff with wristbands only.”",
	"road_needs_sereno": "STAFF GATE. Locked from inside. The night watchman has the key, and he does not part with it.",
	"turnstile_pulsera": "The turnstile reads the wristband. “STAFF. GOOD EVENING, PAQUI.” It turns.",
	"sign_casa_campo": "LEJANÍAS · CASA DE CAMPO. Last stop before Sol. Sol: shortly.",
	"sign_lago": "LAKE. Rowing boats. If you have brought your own, row it yourself. Ducks have right of way.",
	"sign_feria_puerta": "FERIA DEL LAGO. Open from 12 to 24. Now: no.",
	"sign_feria": "WELCOME TO THE FERIA DEL LAGO. Fun for all the family. At night the family goes home and the fun stays on by itself.",
	"sign_tren_bruja": "THE WITCH TRAIN. Not recommended for under-sixes, weak hearts or brooms.",
	"sign_tiovivo": "CAROUSEL. Out of service. If it turns by itself, that is not a fault: it is the thing in the ground.",
	"sign_puerta_personal": "STAFF GATE → BIG WHEEL. Staff only.",
	"sign_generador": "GENERATOR. Do not touch. If you must: give it a jolt or light its fuse. Signed: Paqui.",
	"sign_caldero": "The witch's cauldron. Inside: a green light, pretend smoke and a real half-eaten sandwich.",
	"sign_bruja_muneca": "A papier-mâché witch holding her broom up high. The broom is missing. The plinth says: “IT DOES NOT FLY OFF”. It has.",
	"sign_rusa": "ROLLER COASTER. Minimum height: 1.20 m. On foot: at your own risk, and your legs'.",
	"sign_rusa_altura": "You are 18 metres up. Do not look down. You looked. Everybody looks.",
	"sign_rusa_cima": "SUMMIT. Smile for the camera. Collect your photo at the exit. The exit is by the big wheel.",
	"sign_noria": "BIG WHEEL. From the top you can see all Madrid. At night you see Madrid lit up and one dot that flickers: Vallecas.",
	"sign_teleferico": "CABLE CAR, FAIR–SOL. Inaugurated. Never opened to the public. Never closed either.",
	"generador_face": "A generator, cold and silent. Who starts it?",
	"generador_hint": "A dead generator. A lightning technique would jolt it awake, and a fire one would light its fuse.",
	"generador_strength": "A dead generator. Your lillomon are not strong enough to start it yet.",
	"generador_opened": "%s uses %s. The generator coughs, catches, and a string of bulbs comes on! The gate swings open.",
	"tombola_face": "A booth with its shutter down. Through the slit you can see soft toys the size of a child. Who slips in?",
	"tombola_hint": "The booth's shutter will not give, for lightning or iron. It would take something that slips through a slit by night: a Trasnochón's Dead of Night.",
	"tombola_opened": "%s uses %s. It slips through the slit and opens up from inside! It comes out looking as if butter would not melt.",
	"found_islote": "On the islet, the picnic of a rower who never came back for it: three tortillas and three canteens! Into the bag.",
	"found_feria_luces": "With the bulbs on you can see a box of prizes: three tortillas and two bocatas! Into the bag. Everyone's a winner.",
	"found_caseta": "The tombola's first prize, unclaimed since 1998: five tortillas and three dummies! Into the bag. Congratulations to the lucky winner.",
	"found_bruja": "Behind the cobwebs, the driver's tips: two tortillas and two canteens! Into the bag.",
	"found_rusa_cima": "On the siding, the lunch car: four tortillas and four bocatas! Into the bag. They taste better at this height.",
	"taquillero_lago": ["Lejanías, Casa de Campo. Next stop, Sol. It has been the next stop for eleven years."],
	"corredora_lago": ["I run round the lake at night. By day there are ducks, children and opinions."],
	"corredora_lago_2": ["The fair is shut, but you can hear it. Not music: a hum. And sometimes the carousel, a quarter of a turn and then it stops. I pick up my pace."],
	"remero_lago": ["I hired the boat at five. Half an hour. I cannot find the jetty and I am too embarrassed to ask. Since you are here: sea battle!"],
	"remero_lago_lost": ["Sunk. In spirit."],
	"remero_lago_after": ["There has been a picnic on the islet since before I got here. Not mine. I ate mine at six, out of nerves."],
	"limpiadora": ["Mind the floor, it is wet! …What time is it? WHAT time? Nobody told me the shift was over."],
	"limpiadora_lost": ["And now you have got it all dirty again."],
	"limpiadora_after": ["The witch train is in the dark and the watchman locks the staff gate from inside. If you want the big wheel, it is through the rides. On foot. Oh, you poor thing."],
	"feriante": ["Zzz… Three balls a euro! Everyone's a winner!… Oh. It is night. Never mind: everyone's a winner! Your turn."],
	"feriante_lost": ["Well, not everyone, this time."],
	"feriante_after": ["The prize yard is behind the generator. And the tombola has had its shutter down since ninety-eight. Only the night fits through that slit."],
	"nino_escondido": ["Shh! I hid at closing time to see whether the witch is real.", "She is cardboard. I have spent four hours with a cardboard witch. I am VERY cross."],
	"nino_escondido_lost": ["And now I lose as well. What a night."],
	"nino_escondido_after": ["The broom is real, though. It flew off by itself. The witch did not mind: she is cardboard."],
	"mecanico_guardia": ["Night maintenance. If anything breaks at night, I fix it. At night nothing runs, so nothing breaks. Best job in the world. Do not spoil it for me."],
	"mecanico_guardia_lost": ["Fault report: me."],
	"mecanico_guardia_after": ["The generator opens the tunnel door. Otherwise you go round by the track, like the train. The train takes two minutes. You take as long as you take."],
	"maquinista_rusa": ["Going up the roller coaster ON FOOT? Thirty years in this cabin and it is the first time I have seen anyone queue for that."],
	"maquinista_rusa_lost": ["Derailed."],
	"maquinista_rusa_after": ["Three levels. Stairs at one end, stairs at the other. Right at the top there is a siding with the lunch car on it; the points run off the generator."],
	"novios": ["We got on at six in the evening. It stopped at the top. They said “just a moment”. My girlfriend has fallen asleep. I have been through my whole life twice."],
	"novios_lost": ["I am no good at this either. I shall note it for the third time through."],
	"novios_after": ["You can see the cable car's hut from here, and a man with a torch who has not stopped walking all night. I would not go down there."],
	"feriante_tombola": ["Roll up, roll up! The lucky tombola! …Closed. Luck needs its rest too. But the fight is free and there is always a prize. For me."],
	"feriante_tombola_lost": ["The prize was for you. Who would have thought."],
	"feriante_tombola_after": ["Do not argue with Nicasio about the noise. He has heard it for eleven years. The rest of us no longer notice; he has not stopped hearing it for a single day."],
	"sereno": ["HALT! Who goes there? At this hour nobody walks here but me, and I walk because they pay me.", "A crew wristband? That is Paqui's. Paqui is five foot three and carries no rucksack.", "I know who you are. For eleven years the ground of this fair has hummed every night. For eleven years I have gone down to Sol every morning to report it. And today, at last, here it is in front of me.", "You are under arrest, noise!"],
	"sereno_no": ["No? Noises do not get a say. You are going nowhere."],
	"sereno_lost": ["…You are not the noise.", "Quiet. Listen. …Hear it? Still going. Eleven years of that. Four thousand and seventeen blue forms. One a night.", "The answer never changes: “For noise, the green one.” And the green one has run out."],
	"sereno_after": ["The cable car goes down to Sol. It is on no map: they put it up for an opening, cut the ribbon and forgot to take it away. I keep it greased.", "Go on up. And if you find anyone in charge down there, say that Nicasio, from the fair, is still waiting for an answer. No hurry. It has only been eleven years."],
	"sereno_after_2": ["If you see any green forms, get me one. Two, in case I fill it in wrong."],
	"sereno_after_Last Stage": ["There is nothing to hear tonight. NOTHING. I did my whole round waiting for the hum.", "I do not know what to do with this much silence. I asked for a form to complain. It was the green one. They have them now."],
	"page_churrin": "A freshly fried churro, tied in a bow. It leaves a trail of sugar, and of children following.",
	"page_porrazo": "Yesterday's fried dough. Hard as a brick, with the same conversation. Chocolate softens it, but nobody dares.",
	"page_caballitin": "A little horse that came off the carousel. Out of habit it still goes round and round whatever it likes.",
	"page_tiovivon": "A whole carousel that walked off. Three of its bulbs are out and it will not have them changed.",
	"page_escobruja": "The broom of the witch on the train. It got tired of waiting for the witch to be real and went flying by itself.",
```

The Sereno is fought when spoken to and cannot be refused (`sereno_no` is said and the fight
starts): he is the one trainer in the game who stands on the way.

### 8.6 Goals

| Key | Shown while |
|---|---|
| `goal_feria` | `barrio` held, `seen_sol` not set |

### 8.7 Tests to write

- The five maps pass the map checks; all five are drawn at night at noon.
- With `has_pulsera` and `lago` unseen, every station's clerk offers `lago`; without it, none does.
- `lago`'s west exit is shut without the wristband (`road_needs_pulsera`) and says
  `turnstile_pulsera` the first time it opens.
- `bruja` is entered only with `has_linterna`; with no generator started, the way from its door to
  its east exit exists (round the four walls); `generador_bruja` only shortens it.
- On `rusa` each tier is left only by its stairs; the top tier's east rim leads to `noria`; the
  siding is reached only through `generador_rusa`.
- In `feria` the prize yard is reached only through `generador_feria` and the booth inside it
  only through `tombola_feria`, which opens only with `trasnochada`.
- The Sereno blocks the cable car's door; beaten, he stands on `[13, 5]`, the door leads to `sol`
  and `feria`'s north gate opens both ways. His team is the written six at 43 to 46 whatever the
  stamps.
- After `league_champion` he says `sereno_after_league`.
- Churrín and Caballitín are wild in `feria`, Escobruja only as the rare one of `bruja`; each new
  last form has its signature.
- Reference team at 46 beats the Sereno on normal about two times in three with no healing
  between `lago` and him beyond the bag.

### 8.8 Built, and how it differs from the above

- The way in is the metro (the train also stops at the lake for whoever has walked there): the stairs beside the metro
  entrance on the avenue of Vallecas are an exit that asks for the Neighbourhood Stamp, with which
  the wristband comes, and the same stairs at the lake lead back. The turnstile line is not said.
- `"sky": "night"` is built (`LillomonMaps.night_at`); an exit's `"after"` is built; `steps_aside`
  is not: the watchman stands beside the cable car's door, which is shut and has a sign until
  the Last Stage exists, and his after-lines say the cable car is being greased.
- The dark ride asks for the Cloister Stamp, as the galleries do, not for an item.
- The carousel and the big wheel are buildings (`tiovivo_4`, `noria_5`); the coaster's track is
  boards, its tiers are edged by trestles (`andamio`) and its parked cars are `vagoneta`.
- Measured, the watchman at the designed 43 to 46 cost ten to thirty-three lost fights a win on
  normal, and at 38 to 42 one to ten; he stands at 35 to 40 (none to three). Six creatures weigh
  more than their levels say: the Last Stage's written levels need the same measuring.
- The watchman's six: Trasnochón, Farolera (for Extravión, whose picture Grafitón borrows),
  Tejagato, Grafitón, Porrazo and Tiovivón; he is a `boss`: a backdrop, no stamp, no rematch. He
  carries a burning torch, as he was drawn.
- The boatman stands on the jetty. People borrow sheets that have a fight figure.
- The five creatures of 8.4 are in `PLANNED` with stand-ins; their two own techniques wait.

<!-- S9 -->
## 9. The Last Stage at the Puerta del Sol, the President and Luisín

The cable car comes down inside a square fenced off for works for eleven years. The building
with the clock is open to whoever carries nine stamps. Inside, the Last Stage is a queue: a waiting
room, three departments, the President's office and, at the top, under the clock, the champion.
The champion is Luisín, who has been saying so from his sofa since the first hour of the game.

Real things used: the square, its name, the kilometre-zero plaque and the fact that a building
with a clock stands on it. **Invented**: everything inside, the offices, the President and his
three councillors, who are nobody: an elderly man and three civil servants with first names,
departments that do not exist ("Works Shortly", "Counters", "Parks and Benches") and no party,
badge, flag or likeness. **Not used**: the statue of the bear, any coat of arms or flag, the
building's real name and use, any broadcast, presenter or brand of New Year's Eve (the golden ball of the clock is a prop
that is stuck; the ending has one line about nobody having grapes, and that is all).

### 9.1 How the Last Stage works (E13)

- **The door** asks for nine stamps: an exit's `"stamps": 9` (text `road_needs_nine`).
- **Six fights in a row**: Izan (46), Don Fermín (47), Doña Marga (47), Doña Elvira (48), the
  President (49), Luisín (50). Levels are as written and do not move with anything. Inside the
  building nobody heals, with one exception: the President has the team "as good as new, by
  decree" after his fight, before the stairs to the clock. His heal does not move the rest
  point: a player who then loses to Luisín still wakes at the vet of `sol`. The bag works as always.
- **The run**: each room's far door opens when its fighter is beaten (`"after"`, E17). Losing a
  fight wakes the player at the vet of `sol` and starts the run again from the waiting room: the
  beaten flags of the six (`rival_liga`, `fermin`, `marga`, `elvira`, `presidente`,
  `luisin_liga`: the ones the doors' `"after"` reads) are cleared, and nobody else's. Walking out
  of the building by choice does not reset it (a player who leaves to buy tortillas is not
  punished); healing at the vet does.
- **Winning** sets `league_champion`, adds the stamp `campeon` (shown apart on the pass, as
  `save.gd` already says), and keeps `league_record` = {seconds, team}, written once, beside the
  beta's `champion_record`, which is not touched.
- **After**: Luisín is back in his house the next time `luisin` (the map) is entered; his
  `"champion"` list is replaced by `"champion_after"`, the six Antiguos, still at
  `CHAMPION_LEVEL` 60.

### 9.2 Maps

| Id | Place | Size | What is on it | Exits |
|---|---|---|---|---|
| `sol` | Puerta del Sol | 30×18 | the square inside its works fence: the cable car's hut, the building with the clock, a shut counter, the shaft down to the machine behind its own fence, a vet, a stall (shop), the kilometre-zero plaque | door `noria`, door `sala_1` (asks for nine stamps) |
| `sala_1` | waiting room | 11×9 | Izan, who got in | `sol`, up `sala_2` (after Izan) |
| `sala_2` | Department of Works Shortly | 11×9 | Don Fermín | `sala_1`, up `sala_3` |
| `sala_3` | Department of Counters | 11×9 | Doña Marga | `sala_2`, up `sala_4` |
| `sala_4` | Department of Parks and Benches | 11×9 | Doña Elvira | `sala_3`, up `despacho` |
| `despacho` | the President's office | 13×9 | Don Segismundo behind his desk; the big stamp; the cupboard of forms | `sala_4`, up `reloj` (after him) |
| `reloj` | the clock room | 13×11 | the clock's works, the golden ball, Luisín | `despacho` |

Izan is placed by `RIVAL_FIGHTS` (E10) at `sala_1` `[5, 3]`; the room's far door waits for the
flag `rival_liga`.

```gdscript
	"sol": {
		"rows": [
			"ffffffffffffffffffffffffffffff",
			"f..........RRRRRRRRR.........f",
			"f..RRRRR...RRRRRRRRR...RRRRR.f",
			"f..RRRRR...BWWWDWWWB...RRRRR.f",
			"f..BWDWBs.........s....BWWWB.f",
			"fxxxxxxxxxlxxxxxxxxxlxsxxxxxxf",
			"fxxxxxxxxxxxxxxxsxxxxxxxxxxxxf",
			"fxxxxxxxxxxxxxxxxxxxxxxxxxxxxf",
			"fxxxxxxxxxxxxxxxxxxxfffffffxxf",
			"fxlxxxxxFxxxxxxxxxxxfHHHHHfxxf",
			"fxxxxxxxxxxxxxxxxxxxfHHHHHfxxf",
			"fxxxxxxxxxxxxxxxxxxxxHHHHHfxxf",
			"fxxxxxxxxxxxxxxxxxxxfHHHHHfxxf",
			"fxxxxxxxxxxxxxxxxxxxfffffffxxf",
			"fxxbxxxxxxxxbxxxxxxsxxxxxxxxxf",
			"fxxxxxxxxxxxxxxxxxxxxxxxxxxlxf",
			"f............................f",
			"ffffffffffffffffffffffffffffff",
		],
		"exits": [{"at": [5, 4], "to": "noria", "land": [12, 6]}, {"at": [15, 3], "to": "sala_1", "land": [5, 7], "stamps": 9}],
		"npcs": [
			{"id": "ujier", "at": [14, 4], "actor": "funcionario", "facing": "down", "name": "ujier", "says": "ujier"},
			{"id": "sanitaria_sol", "at": [6, 12], "actor": "veterinaria", "facing": "down", "name": "vet", "vet": true},
			{"id": "churrera", "at": [10, 12], "actor": "tendera", "facing": "down", "name": "tendera", "shop": ["pipas", "palomitas", "chupete", "bocata", "tortilla", "cantimplora"]},
			{"id": "obrero_sol", "at": [19, 11], "actor": "obrero", "facing": "right", "name": "obrero", "says": "obrero_sol"},
			{"id": "turista_sol", "at": [13, 9], "actor": "viajero", "facing": "up", "name": "turista", "says": "turista_sol"},
			{"id": "funcionaria_sol", "at": [25, 5], "actor": "funcionario", "facing": "down", "name": "funcionaria", "says": "funcionaria_sol"},
		],
		"signs": [{"at": [16, 6], "text": "sign_km0"}, {"at": [19, 14], "text": "sign_pozo"}, {"at": [18, 4], "text": "sign_casa_reloj"}, {"at": [8, 4], "text": "sign_teleferico_sol"}, {"at": [22, 5], "text": "sign_ventanilla"}], "pictures": {"3,2": "teleferico_5", "11,1": "casa_reloj_9", "23,2": "ventanilla_5"},
		"looks": {"H": "pozo_obra", "F": "farola_sol", "f": "valla_obra", "x": "adoquin"},
		"wild": [], "night": [], "rare": "", "levels": [0, 0],
	},
```

```gdscript
	"sala_1": {
		"rows": [
			"NNNNNnNNNNN",
			"NY4Y5n5Y4YN",
			"NnnnnnnnnnN",
			"N6nnnnnnn2N",
			"NnnnnnnnnnN",
			"NnnnnnnnnnN",
			"N1nnnnnnn3N",
			"NnnnnnnnnnN",
			"NNNNNnNNNNN",
		],
		"exits": [{"at": [5, 8], "to": "sol", "land": [15, 4]}, {"at": [5, 0], "to": "sala_2", "land": [5, 7], "after": "rival_liga"}],
		"npcs": [
		],
		"signs": [], "pictures": {},
		"looks": {"5": "tapiz", "4": "retrato_serio", "6": "paraguero", "2": "banco_espera", "1": "planta_oficina", "3": "numero_turno"},
		"wild": [], "night": [], "rare": "", "levels": [0, 0],
	},
```

```gdscript
	"sala_2": {
		"rows": [
			"NNNNNnNNNNN",
			"NY4Y5n5Y4YN",
			"NnnnnnnnnnN",
			"N6nnnnnnn2N",
			"NnnnnnnnnnN",
			"NnnnnnnnnnN",
			"N1nnnnnnn3N",
			"NnnnnnnnnnN",
			"NNNNNnNNNNN",
		],
		"exits": [{"at": [5, 8], "to": "sala_1", "land": [5, 1]}, {"at": [5, 0], "to": "sala_3", "land": [5, 7], "after": "fermin"}],
		"npcs": [
			{"id": "fermin", "at": [5, 3], "actor": "fermin", "facing": "down", "team": [["torreon", 46], ["bidoncol", 46], ["somierana", 46], ["graveron", 47], ["murallon", 47]], "scene": "liga"},
		],
		"signs": [], "pictures": {},
		"looks": {"5": "plano_obra", "4": "casco_obra", "6": "maqueta_tunel", "2": "cono", "1": "pala", "3": "valla_mini"},
		"wild": [], "night": [], "rare": "", "levels": [0, 0],
	},
```

```gdscript
	"sala_3": {
		"rows": [
			"NNNNNnNNNNN",
			"NY4Y5n5Y4YN",
			"NnnnnnnnnnN",
			"N6nnnnnnn2N",
			"NnnnnnnnnnN",
			"NnnnnnnnnnN",
			"N1nnnnnnn3N",
			"NnnnnnnnnnN",
			"NNNNNnNNNNN",
		],
		"exits": [{"at": [5, 8], "to": "sala_2", "land": [5, 1]}, {"at": [5, 0], "to": "sala_4", "land": [5, 7], "after": "marga"}],
		"npcs": [
			{"id": "marga", "at": [5, 3], "actor": "marga", "facing": "down", "team": [["incunablo", 46], ["birretin", 46], ["urracero", 47], ["grafiton", 47], ["extravion", 47]], "scene": "liga"},
		],
		"signs": [], "pictures": {},
		"looks": {"5": "archivador", "4": "sello_goma", "6": "torre_papel", "2": "ventanilla_mini", "1": "bandeja_entrada", "3": "bandeja_salida"},
		"wild": [], "night": [], "rare": "", "levels": [0, 0],
	},
```

```gdscript
	"sala_4": {
		"rows": [
			"NNNNNnNNNNN",
			"NY4Y5n5Y4YN",
			"NnnnnnnnnnN",
			"N6nnnnnnn2N",
			"NnnnnnnnnnN",
			"NnnnnnnnnnN",
			"N1nnnnnnn3N",
			"NnnnnnnnnnN",
			"NNNNNnNNNNN",
		],
		"exits": [{"at": [5, 8], "to": "sala_3", "land": [5, 1]}, {"at": [5, 0], "to": "despacho", "land": [6, 7], "after": "elvira"}],
		"npcs": [
			{"id": "elvira", "at": [5, 3], "actor": "elvira", "facing": "down", "team": [["olivarro", 47], ["alpargaton", 47], ["espadanon", 47], ["mangaviento", 48], ["libelulon", 48]], "scene": "liga"},
		],
		"signs": [], "pictures": {},
		"looks": {"5": "jardinera", "4": "cartel_parque", "6": "regadera", "2": "maceta", "1": "banco_parque", "3": "papelera"},
		"wild": [], "night": [], "rare": "", "levels": [0, 0],
	},
```

```gdscript
	"despacho": {
		"rows": [
			"NNNNNNnNNNNNN",
			"NY4Y5YnY5Y4YN",
			"NnnnnnnnnnnnN",
			"N6nnnUnUnnn2N",
			"NnnnnnnnnnnnN",
			"NnnnnnnnnnnnN",
			"N1nnnnnnnnn3N",
			"NnnnnnnnnnnnN",
			"NNNNNNnNNNNNN",
		],
		"exits": [{"at": [6, 8], "to": "sala_4", "land": [5, 1]}, {"at": [6, 0], "to": "reloj", "land": [6, 9], "after": "presidente"}],
		"npcs": [
			{"id": "presidente", "at": [6, 3], "actor": "presidente", "facing": "down", "team": [["pretorion", 48], ["rosayeso", 48], ["caniculon", 48], ["bocarriega", 48], ["bafleton", 49], ["tiovivon", 49]], "scene": "liga", "steps_aside": [4, 2]},
		],
		"signs": [{"at": [1, 6], "text": "sign_sello_grande"}, {"at": [11, 6], "text": "sign_formularios"}], "pictures": {},
		"looks": {"5": "ventanal", "4": "bandera_lisa", "6": "globo_terraqueo", "2": "perchero", "1": "sello_gigante", "3": "armario_formularios", "U": "mesa_presidente"},
		"wild": [], "night": [], "rare": "", "levels": [0, 0],
	},
```

```gdscript
	"reloj": {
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
		"exits": [{"at": [6, 10], "to": "despacho", "land": [6, 1]}],
		"npcs": [
			{"id": "luisin_liga", "at": [6, 3], "actor": "luisin", "facing": "down", "team": [["campanaria", 50], ["acequion", 50], ["hornazo", 50], ["cardonal", 50], ["relampardal", 50], ["trasnochon", 50]], "scene": "reloj", "name": "luisin"},
		],
		"signs": [{"at": [1, 8], "text": "sign_maquinaria"}, {"at": [11, 8], "text": "sign_bola"}], "pictures": {},
		"looks": {"5": "esfera_reloj", "4": "engranaje", "6": "pesas", "2": "campana", "1": "maquinaria", "3": "bola_dorada"},
		"wild": [], "night": [], "rare": "", "levels": [0, 0],
	},
```

### 9.3 Story beats

1. **The square.** Works fences all round, a shaft with a guard rail, a counter with its blind
   down. A workman has kept watch by the hole for eleven years: "it is not that it is broken; it
   is that it works". A tourist is looking for the gate the square is named after. Goal:
   `goal_liga`.
2. **The waiting room.** Izan got in with eight stamps and a letter from his mother. He lost
   count of the number he drew. Fight 8, at fixed levels, the only time he is not scaled.
3. **Works Shortly.** Don Fermín has been about to finish the tunnel since before the player was
   born. His whole speech is in the future tense.
4. **Counters.** Doña Marga asks for the form to fight her. There is none. She fights under
   protest and files the result.
5. **Parks and Benches.** Doña Elvira has received six reports of hills, cliffs, mosaics, herons
   and bustards "out of place" and has answered each with a bench.
6. **The office.** Don Segismundo fights because the rules say the President fights last but
   one, and he wrote the rules. Beaten, he heals the team by decree and sends the player up: the
   business of the noise can wait five minutes; it has waited eleven years.
7. **The clock.** Luisín. Level 50, six against six, "and no tips: I gave you all of them, that
   was my mistake".
8. **The ending**, played as one scene in `reloj` (`ending_1` … `ending_9`): the President comes
   up with the big stamp; the Champion's Stamp goes on the pass; a pass with every stamp on it
   "is worth any form" (article 1 of the Stamp Rules, written by him one slow afternoon so as not
   to queue); he stamps the stop order with the pass itself; the hum stops; the clock, stuck for
   eleven years at five to, strikes. From the window, the square: six creatures the size of
   buildings, awake, looking up. They cannot go back (their hills have roundabouts now). Luisín:
   "I'll take them." The credits roll over the cable car going back up, six shapes following it
   on foot along the skyline.
9. **After.** The player wakes at home. Tía Tere has seen it on the news. New lines for the
   clerk of El Casco (the green forms have arrived: three pallets), the Sereno (the silence
   keeps him awake) and Izan (at home, training: "next year"). Luisín's house has a new sign on
   the door: "DO NOT RING. THEY WAKE UP." His six are the Antiguos. Goal: `goal_antiguos`, then
   `goal_guadalajara` (the guard at Meco's east road lets the champion through; that road is the
   next document).

### 9.4 People and teams

| Id (name) | Actor | Where | Team | Then |
|---|---|---|---|---|
| Izan, fight 8 | `rival` | `sala_1` | RIVAL 46, trasnochon 45, vencejet 45, radiogrillo 45, incunablo 44, mangaviento 44 | the door to `sala_2` |
| `fermin` (Don Fermín) | `fermin` (new art: a heavy man in a suit and a white site helmet, a rolled plan under his arm) | `sala_2` | torreon 46, bidoncol 46, somierana 46, graveron 47, murallon 47 | door |
| `marga` (Doña Marga) | `marga` (new art: a thin woman with glasses on a chain, sleeve protectors, a rubber stamp in each hand) | `sala_3` | incunablo 46, birretin 46, urracero 47, grafiton 47, extravion 47 | door |
| `elvira` (Doña Elvira) | `elvira` (new art: a brisk woman in a green quilted waistcoat with a watering can and a clipboard) | `sala_4` | olivarro 47, alpargaton 47, espadanon 47, mangaviento 48, libelulon 48 | door |
| `presidente` (Don Segismundo) | `presidente` (new art: a small, very old, very upright man with a white moustache, a dark three-piece suit, a fountain pen in his pocket and a rubber stamp as big as his head; he is nobody) | `despacho` | pretorion 48, rosayeso 48, caniculon 48, bocarriega 48, bafleton 49, tiovivon 49 | heals; door |
| `luisin_liga` (Luisín) | `luisin` | `reloj` | campanaria 50, acequion 50, hornazo 50, cardonal 50, relampardal 50, trasnochon 50 | the ending |

Each of the three councillors is a wall of one kind, so a team of six different elements is
what the Last Stage asks for: Fermín is Roca, Metal and Tierra (Agua and Planta); Marga is Luz and
Oscuridad with a thief (no single answer: she is the one to out-speed); Elvira is Planta, Agua
and Viento (Fuego for three, Rayo for two, and each covers the other). The President has one
last form from each stretch of the road, in the order walked: Alcalá, Los Santos, Meco, Vallecas,
and the fair. Luisín's six are today's six, at the cap: the fight the beta's players already
know, twenty levels fairer.

No team in the building holds a forked last form (Pregonal, Siestal, Chulapal, Adelantón,
Paradón, Retrasón): `leader_team` and the rematch regrow a team from its bases, and a fork has no
single answer there.

**Luisín at home, afterwards** (`"champion_after"`, all at 60, each with its three family
techniques at rank 3 and its signature):

| Antiguo | Elements | Total | Signature | Glimpsed |
|---|---|---|---|---|
| Cortadón | Viento / Roca | 372 | Despeñe · Sheer Drop | Paracuellos, over the cliff |
| Teselonte | Luz / Roca | 372 | Mosaico · Mosaic Burst | the galleries under Alcalá |
| Alcarrión | Tierra / Luz | 372 | Cristalazo · Crystal Gore | the gullies of Los Santos |
| Avutarca | Fuego / Tierra | 372 | Pavoneo · Grand Strut | the plain of Meco |
| Martinebla | Agua / Oscuridad | 372 | Neblinazo · Fog Bank | the lagoon of Rivas |
| Sietelomas | Rayo / Oscuridad | 372 | Hora punta · Rush Hour | the hill of Vallecas |

Ten levels over the cap and thirty-odd points over any last form: it is meant to be lost a few
times. Between them they are weak to Agua three times, Planta and Tierra twice; nothing sweeps
them, and Martinebla is there for whoever brings only water. Beating them sets `beat_antiguos`,
gives the cup (`copa`, an object for the player's room, drawn on the shelf at home) and writes
`antiguos_record` once. They cannot be caught (`catch` 0.0) and are never met wild: their album
pages fill when Luisín's are fought, and the album counts them apart ("Antiguos 0/6"), so the
album can be completed without them.

### 9.5 Beta saves, the scarf and the record

The beta lets the player beat Luisín at home, at 60, with today's six. Nothing of that is lost
and nothing is replayed.

| A save has | It keeps | What changes |
|---|---|---|
| `beat_luisin` | the flag, the scarf and `champion_record` ("You beat Luisín · N played" stays on the pass screen, reworded `champion_record` → "You beat Luisín at home · N played") | at the clock he opens with `luisin_liga_again` ("that was a friendly") instead of `luisin_liga`; winning the Last Stage does not give a second scarf |
| no `beat_luisin` | — | the home fight at 60 stays on offer before the Last Stage exactly as now, and still gives the scarf and the record; winning the Last Stage first also gives the scarf (`got_scarf`), from his neck, in the ending |
| `league_champion` | all of the above | the home team is the Antiguos; `luisin_again` and `luisin_offer` are replaced by `luisin_home_after`, `luisin_antiguos_offer` |

The save format gains two optional keys (`league_record`, `antiguos_record`) read with a default
of empty, so format 6 loads unchanged; a seventh format is not needed unless stamps 2 and 3 have
already taken it.

### 9.6 Texts

```gdscript
	# es
	"map_sol": "Puerta del Sol", "map_sala_1": "Sala de Espera", "map_sala_2": "Consejería de Obras en Breve",
	"map_sala_3": "Consejería de Ventanillas", "map_sala_4": "Consejería de Parques y Bancos", "map_despacho": "Despacho del Presidente", "map_reloj": "Sala del Reloj",
	"name_ujier": "Ujier", "name_obrero": "Obrero", "name_funcionaria": "Funcionaria", "name_fermin": "Don Fermín", "name_marga": "Doña Marga",
	"name_elvira": "Doña Elvira", "name_presidente": "Don Segismundo", "item_copa": "Copa de la Liga",
	"goal_sol": "Baja en el teleférico a la Puerta del Sol",
	"goal_liga": "Gana la Liga Lillomon en el edificio del reloj",
	"goal_antiguos": "Vuelve a Coslada: Luisín tiene visita en casa",
	"goal_guadalajara": "El guardia de Meco deja pasar al campeón: más allá está Guadalajara",
	"road_needs_nine": "LIGA LILLOMON. Acceso con credencial de nueve sellos. Con ocho y una carta de su madre, pregunte al ujier.",
	"road_needs_rival_liga": "La puerta de dentro no se abre: en la sala de espera hay alguien delante de ti. Y no te va a dejar pasar por las buenas.",
	"road_needs_fermin": "«Obras en Breve. Disculpe las molestias.» La puerta se abrirá cuando Don Fermín termine. Contigo.",
	"road_needs_marga": "«Ventanilla cerrada. Vuelva usted mañana.» O gane a Doña Marga hoy.",
	"road_needs_elvira": "«No pisar el césped.» La puerta está detrás del césped. Y de Doña Elvira.",
	"road_needs_presidente": "La escalera del reloj. Un cordón de terciopelo y un cartel: «El Presidente primero».",
	"Last Stage_healed": "Don Segismundo firma un papel. Tus lillomon quedan como nuevos, «por decreto».",
	"Last Stage_lost": "Despiertas en la plaza. La sanitaria: «Ya lo sé. Les pasa a todos en la tercera planta». La Liga empieza otra vez desde la sala de espera.",
	"got_campeon": "¡El Sello del Campeón! Va aparte, en la última página. Es dorado, es enorme y está un poco torcido: le temblaba la mano.",
	"got_copa": "¡Recibes la Copa de la Liga! En la placa pone «Luisín, campeón, otra vez». Debajo, a boli: «y luego tú».",
	"Last Stage_record": "Campeón de la Liga · %s de juego",
	"antiguos_record": "Ganaste a los seis Antiguos · %s de juego",
	"sign_km0": "KILÓMETRO CERO. De aquí salen todas las carreteras. Volver ya es cosa tuya. Tú has venido por la más larga.",
	"sign_pozo": "POZO DE ATAQUE. Túnel de Lejanías a Sol. Tuneladora «La Puntual». Estado: en funcionamiento. Avance: 0 m. Desde: hace once años.",
	"sign_casa_reloj": "LIGA LILLOMON. Presidencia. Planta baja: espera. Plantas 1 a 3: consejerías. Planta 4: Presidente. Arriba: el reloj y el campeón.",
	"sign_teleferico_sol": "TELEFÉRICO A LA FERIA. No figura en este plano. Tampoco en los otros.",
	"sign_ventanilla": "VENTANILLA ÚNICA. Cerrada. Para solicitar su apertura, impreso verde. Impresos verdes: en la ventanilla.",
	"sign_sello_grande": "El Gran Sello de la Liga. Pesa cuatro kilos. Se usa una vez cada muchos años, con las dos manos.",
	"sign_formularios": "Armario de impresos. Azul: lleno. Amarillo: lleno. Rosa: lleno. Verde: una telaraña y una nota: «pedidos más (con el verde)».",
	"sign_maquinaria": "La maquinaria del reloj. Parada en las doce menos cinco desde hace once años. Tiembla un poco, como todo.",
	"sign_bola": "La bola dorada del reloj. Atascada arriba. Nadie se atreve a darle un golpecito.",
	"ujier": ["Liga Lillomon. Seis combates, de abajo arriba. Dentro no hay enfermería: es un edificio protegido y no nos dejan poner ni un enchufe.", "Si pierde, empieza de nuevo. Si gana, también empieza algo. No me pregunte el qué: yo solo abro la puerta."],
	"ujier_2": ["Hace un rato ha entrado un chaval con ocho sellos y una carta de su madre. La carta era muy buena. He llorado. Está en la sala de espera."],
	"ujier_after_Last Stage": ["Campeón. Pase, pase. Ya no hay que hacer cola. No la había antes tampoco, pero ahora es oficial."],
	"obrero_sol": ["Once años de guardia junto al agujero. Tres turnos. Abajo está La Puntual, girando.", "No es que esté rota. Es que funciona. No avanza, pero funciona. Y para pararla hace falta un papel que no hay."],
	"obrero_sol_2": ["Le hemos cogido cariño. En Navidad le bajamos turrón. Lo tritura."],
	"obrero_sol_after_Last Stage": ["Se ha parado. Once años y se ha parado. Hemos bajado a verla. Está templada. Yo creo que está contenta."],
	"turista_sol": ["Busco la Puerta del Sol. Me dicen que es esta plaza. Llevo una hora y no veo ninguna puerta.", "Hay muchas vallas. ¿Es una de las vallas?"],
	"turista_sol_2": ["He preguntado a un señor. Me ha dicho que la puerta la quitaron hace quinientos años. Le han puesto el nombre a un sitio por algo que no está. Me encanta este país."],
	"funcionaria_sol": ["La ventanilla está cerrada. Yo estoy fuera porque dentro no hay nada que hacer.", "¿El verde? Uy. El verde. El último lo usó Don Segismundo en el dos mil… para pedir más verdes. Se traspapeló."],
	"funcionaria_sol_after_Last Stage": ["¡Han llegado! Tres palés de impreso verde. Ahora no sabemos dónde ponerlos. Hay que rellenar un impreso para almacenarlos. El rosa."],
	"rival_liga": ["¡TÚ! ¡Me han dejado entrar! Ocho sellos y la carta. El ujier ha llorado.", "He cogido número. No sé qué número era: me lo he comido de los nervios.", "Da igual. Soy el primero de la Liga. El primero que te toca, digo. ¡Y el último!"],
	"rival_liga_lost": ["…", "No he perdido. He quedado segundo. De dos.", "Coslada, San Fernando, Torrejón, una cuesta, Alcalá, una estación sin pueblo, Vallecas y la Puerta del Sol. He perdido en ocho sitios. ¿Tú sabes la de mundo que he visto perdiendo?", "Sube. Y gana, haz el favor. Que yo pueda decir que a mí solo me gana el campeón."],
	"rival_liga_won": ["¡JA! ¡EN LA PUERTA DEL SOL! ¡Que lo apunten! ¡Ujier! ¡UJIER!", "…Vuelve cuando quieras. Yo de esta sala no me muevo. Tengo número."],
	"rival_after_Last Stage": ["Estoy entrenando. No me hables. El año que viene la Liga es mía.", "…Oye. Enhorabuena. No lo voy a repetir. Y si lo cuentas, lo niego."],
	"fermin": ["Don Fermín, Consejero de Obras en Breve. Le atenderé en breve. El combate comenzará en breve y concluirá, previsiblemente, en breve.", "El túnel también. En breve."],
	"fermin_lost": ["Ha concluido antes de lo previsto. Es la primera vez que me pasa.", "Habrá que estudiar las causas. Encargaré un informe. Estará en breve."],
	"fermin_after": ["¿La Puntual? Marcha estupendamente. Gira a pleno rendimiento desde el primer día. Lo único que no hace es avanzar, pero eso es un matiz."],
	"marga": ["Doña Marga, Ventanillas. ¿Trae el impreso de solicitud de combate? No lo trae. No existe. Entonces no puedo atenderle.", "…Lleva usted nueve sellos. Qué bien puestos. Está bien: combato bajo protesta, y luego lo archivo."],
	"marga_lost": ["Derrota. Por triplicado. Firme aquí, aquí y aquí.", "No tiene boli. Nadie trae boli. Tenga el mío. Devuélvamelo. Nadie lo devuelve."],
	"marga_after": ["Tengo cuatro mil diecisiete reclamaciones por ruido de un mismo señor, todas en impreso azul. No puedo tramitar ninguna: van en verde. Las guardo por orden. Son preciosas."],
	"elvira": ["Doña Elvira, Parques y Bancos. Este mes he recibido seis avisos: un cantil con alas, un pez de mosaico, un cerro con ojo, una avutarda como un autobús, una garza de niebla y una colina de más.", "A los seis les he puesto un banco delante, para que la gente los mire sentada. No sé qué más se puede hacer. ¿Usted qué viene a pedir, otro banco?"],
	"elvira_lost": ["Me ha dejado usted como un parque en agosto.", "Pase. Y si ve al Presidente, dígale que los seis avisos siguen abiertos. Y que se me acaban los bancos."],
	"elvira_after": ["Esos seis no son un problema de parques. Son más viejos que los parques. Estaban dormidos debajo, y algo no les deja dormir. Yo de eso entiendo: vivo encima de un bar."],
	"presidente": ["Don Segismundo. Presidente de la Liga. Llevo en este despacho desde antes de que hubiera despacho: empecé con una silla.", "El reglamento dice que el Presidente combate el penúltimo. Lo escribí yo, una tarde que no venía nadie.", "Ha venido usted. Qué contrariedad, y qué alegría. En guardia."],
	"presidente_no": ["Como guste. Yo no me muevo de aquí. No me he movido en cuarenta años."],
	"presidente_lost": ["Derrotado en mi propio despacho. Constará en acta. La redacto yo, así que constará con elegancia.", "Sus lillomon, como nuevos. Por decreto. Es de las pocas cosas que aún puedo hacer sin impreso.", "¿El ruido? Ah. Sí. La Puntual. Es un asunto largo. Suba primero: arriba le espera el campeón, y lleva esperando más que el ruido. Luego hablamos. Ese zumbido ha aguantado once años; aguantará cinco minutos."],
	"presidente_after": ["Suba, suba. Yo voy detrás. Despacio: son cuarenta y dos escalones y yo ya los subo de memoria."],
	"luisin_liga": ["¡Hombre! ¡Tú! Sabía que eras tú por cómo subías la escalera: sin prisa. Eso te lo enseñé yo.", "Aquí arriba no es mi casa. Aquí hay reglamento: nivel 50, seis contra seis y nada de consejos.", "Los consejos ya te los di todos. Ese fue mi error. ¡Venga!"],
	"luisin_liga_again": ["¡Hombre! La única persona que me ha ganado. En mi casa. Aquello era un amistoso.", "Esto es la Liga: nivel 50, seis contra seis, reglamento. Aquí no me ha ganado nadie. Nunca.", "No pongas esa cara. Ya sé que «nunca» también lo decía en casa."],
	"luisin_liga_won": ["¡Eh! Ha estado bien. Has llegado hasta el reloj, que no llega nadie.", "Baja, cúrate y vuelve. Yo de aquí no me muevo: es el único sitio de Madrid donde no se oye el zumbido. Mentira. También se oye."],
	"luisin_liga_after": ["Sube el Presidente. Se le oye contar los escalones. Va por el treinta."],
	"name_luisin_liga": "Luisín",
	"luisin_liga_lost": ["…", "Vale. Esto ha pasado.", "Campeón nuevo. Se dice pronto. Llevaba tantos años que en la copa ya solo cabía «otra vez».", "¿Sabes lo mejor? Que mañana no tengo que defender nada. Pienso dormir hasta las once."],
	"ending_1": ["Pasos en la escalera. Cuarenta y dos. Don Segismundo llega con el Gran Sello en brazos, como quien trae un bebé."],
	"ending_2": ["«Queda usted proclamado Campeón de la Liga Lillomon.» ¡POM! El Sello del Campeón, en la última página."],
	"ending_3": ["«Y ahora, lo otro. Para parar La Puntual hace falta la orden de parada. La orden va en impreso verde. Y el verde se acabó. Para pedir verdes hace falta un verde. Así llevamos once años.»"],
	"ending_4": ["«Pero usted trae una credencial con todos los sellos. Reglamento de Sellos, artículo primero, que también escribí yo: “Una credencial completa vale por cualquier impreso”. Lo puse para ahorrarme colas. Nunca pensé que nadie la completaría.»"],
	"ending_5": ["Don Segismundo apoya tu credencial sobre la orden de parada y sella encima con las dos manos. ¡POM!"],
	"ending_6": ["…", "El suelo deja de zumbar.", "El reloj, parado once años en las doce menos cinco, da las doce. La bola baja. Nadie tiene uvas. Da igual."],
	"ending_7": ["Luisín mira por la ventana. «Eh. Venid a ver esto.»", "En la plaza hay un cantil con alas, un pez de mosaico, un cerro con un ojo abierto, una avutarda como un autobús, una garza de niebla y una colina que respira. Miran hacia arriba. Están despiertos del todo."],
	"ending_8": ["«No pueden volver», dice Don Segismundo. «Donde dormían hay ahora rotondas.»", "«Me los llevo yo», dice Luisín. «¿Qué? Tengo patio. …No tengo patio. Tengo terraza. Ya nos apañaremos. A mi madre se lo explico yo.»"],
	"ending_9": ["Luisín se quita la bufanda y te la pone. «Esta es la buena. La de casa era la de repuesto.»", "«Campeón. De campeón a campeón: pásate un día por casa. Trae a los tuyos. Vas a alucinar con los míos.»"],
	"ending_9_scarf": ["Luisín te mira la bufanda. «Esa ya la llevas. Te queda mejor que a mí, y me fastidia.»", "«Campeón. De campeón a campeón: pásate un día por casa. Trae a los tuyos. Vas a alucinar con los míos.»"],
	"credits_line": "Lejanías informa: el túnel a Sol abrirá en breve.",
	"tere_after_Last Stage": ["¡Has salido en la tele! Detrás de un señor con un sello enorme. He llamado a todo el bloque.", "Te he guardado tortilla. Los campeones también cenan."],
	"funcionario_after_Last Stage": ["¡Han llegado los impresos verdes! Tres palés. Ya puede usted pedir el azul. ¿Para qué quería reclamar?", "…¿Ya no se acuerda? Normal. Han pasado nueve sellos."],
	"sign_luisin_puerta": "Casa de Luisín. Un cartel nuevo, a rotulador: «NO LLAMAR AL TIMBRE. SE DESPIERTAN».",
	"luisin_home_after": ["Pasa, pasa. No pises la cola. Esa no: la otra. Es que hay seis.", "El pez vive en la bañera. La garza, en la terraza: de madrugada no se ve el tendedero. La avutarda cruza el pasillo sin mirar. Y la colina… la colina es el sofá. Ya no tengo sofá.", "Mi madre dice que o ellos o yo. Luego les ha hecho croquetas."],
	"luisin_antiguos_offer": ["¿Quieres probarlos? Nivel 60. No saben perder: no han perdido en diez mil años. Tampoco han combatido, ojo."],
	"luisin_antiguos_no": ["Bien pensado. Entra de lado, que el cerro está en el recibidor."],
	"luisin_antiguos_won": ["¿Ves? Diez mil años durmiendo y míralos. Ven, que te curo a los tuyos. La garza ayuda: da un fresquito."],
	"luisin_antiguos_lost": ["…", "A los seis. Les has ganado a los seis. El cerro no se lo cree: ha cerrado el ojo.", "Toma. La copa. En la vitrina ya no cabe: hay un pez. Y es tuya desde el reloj: se me pasó dártela, con el lío."],
	"luisin_antiguos_again": ["¿La revancha? Vale. Pero bajito, que la avutarda acaba de dormirse y tiene muy mal despertar."],
	"saw_all_antiguos": "En el álbum, una página nueva: «Antiguos, 6 de 6».",
```

```gdscript
	# en
	"map_sol": "Puerta del Sol", "map_sala_1": "Waiting Room", "map_sala_2": "Department of Works Shortly",
	"map_sala_3": "Department of Counters", "map_sala_4": "Department of Parks and Benches", "map_despacho": "The President's Office", "map_reloj": "The Clock Room",
	"name_ujier": "Usher", "name_obrero": "Workman", "name_funcionaria": "Clerk", "name_fermin": "Don Fermín", "name_marga": "Doña Marga",
	"name_elvira": "Doña Elvira", "name_presidente": "Don Segismundo", "item_copa": "Last Stage Cup",
	"goal_sol": "Take the cable car down to the Puerta del Sol",
	"goal_liga": "Win the Lillomon Last Stage in the building with the clock",
	"goal_antiguos": "Go back to Coslada: Luisín has guests at home",
	"goal_guadalajara": "The guard at Meco lets the champion through: beyond lies Guadalajara",
	"road_needs_nine": "LILLOMON LEAGUE. Admission with a pass of nine stamps. With eight and a letter from your mother, ask the usher.",
	"road_needs_rival_liga": "The inner door will not open: somebody in the waiting room is ahead of you. And he is not going to let you by nicely.",
	"road_needs_fermin": "“Works Shortly. We apologise for the inconvenience.” The door opens when Don Fermín is finished. With you.",
	"road_needs_marga": "“Counter closed. Come back tomorrow.” Or beat Doña Marga today.",
	"road_needs_elvira": "“Keep off the grass.” The door is behind the grass. And behind Doña Elvira.",
	"road_needs_presidente": "The stairs to the clock. A velvet rope and a notice: “The President first.”",
	"Last Stage_healed": "Don Segismundo signs a paper. Your lillomon are as good as new, “by decree”.",
	"Last Stage_lost": "You wake in the square. The medic: “I know. It happens to everyone on the third floor.” The Last Stage starts again from the waiting room.",
	"got_campeon": "The Champion's Stamp! It goes apart, on the last page. It is golden, it is huge and it is a little crooked: his hand was shaking.",
	"got_copa": "You get the Last Stage Cup! The plate says “Luisín, champion, again”. Under it, in biro: “and then you”.",
	"Last Stage_record": "Last Stage champion · %s played",
	"antiguos_record": "You beat the six Old Ones · %s played",
	"sign_km0": "KILOMETRE ZERO. Every road starts here. Getting back is up to you. You came by the longest one.",
	"sign_pozo": "ACCESS SHAFT. Lejanías tunnel to Sol. Boring machine “La Puntual”. Status: running. Progress: 0 m. Since: eleven years ago.",
	"sign_casa_reloj": "LILLOMON LEAGUE. Presidency. Ground floor: waiting. Floors 1 to 3: departments. Floor 4: the President. Top: the clock and the champion.",
	"sign_teleferico_sol": "CABLE CAR TO THE FAIR. Not shown on this map. Nor on the others.",
	"sign_ventanilla": "SINGLE COUNTER. Closed. To request its opening, use the green form. Green forms: at the counter.",
	"sign_sello_grande": "The Great Stamp of the Last Stage. It weighs four kilos. It is used once every many years, with both hands.",
	"sign_formularios": "The forms cupboard. Blue: full. Yellow: full. Pink: full. Green: a cobweb and a note: “more on order (on the green one)”.",
	"sign_maquinaria": "The works of the clock. Stopped at five to twelve for eleven years. Shaking a little, like everything.",
	"sign_bola": "The golden ball of the clock. Stuck at the top. Nobody dares give it a tap.",
	"ujier": ["Lillomon Last Stage. Six fights, from the bottom up. There is no infirmary inside: it is a listed building and they will not let us fit so much as a socket.", "If you lose, you start again. If you win, something starts too. Do not ask me what: I only open the door."],
	"ujier_2": ["A while ago a lad came in with eight stamps and a letter from his mother. It was a very good letter. I cried. He is in the waiting room."],
	"ujier_after_Last Stage": ["Champion. Go in, go in. No need to queue any more. There was no queue before either, but now it is official."],
	"obrero_sol": ["Eleven years on watch by the hole. Three shifts. La Puntual is down there, turning.", "It is not that it is broken. It is that it works. It does not move forward, but it works. And stopping it takes a piece of paper that does not exist."],
	"obrero_sol_2": ["We have grown fond of it. At Christmas we send it down some nougat. It grinds it up."],
	"obrero_sol_after_Last Stage": ["It has stopped. Eleven years, and it has stopped. We went down to look. It is warm. I think it is happy."],
	"turista_sol": ["I am looking for the Puerta del Sol, the Gate of the Sun. They tell me it is this square. I have been here an hour and I see no gate.", "There are a lot of fences. Is it one of the fences?"],
	"turista_sol_2": ["I asked a gentleman. He said the gate was taken down five hundred years ago. They named a place after something that is not there. I love this country."],
	"funcionaria_sol": ["The counter is closed. I am out here because there is nothing to do in there.", "The green one? Oh. The green one. Don Segismundo used the last in two thousand and… to order more green ones. It got mislaid."],
	"funcionaria_sol_after_Last Stage": ["They have come! Three pallets of green forms. Now we have nowhere to put them. Storing them needs a form. The pink one."],
	"rival_liga": ["YOU! They let me in! Eight stamps and the letter. The usher cried.", "I took a number. I do not know what it was: I ate it, out of nerves.", "Never mind. I am first in the Last Stage. The first you get, I mean. And the last!"],
	"rival_liga_lost": ["…", "I did not lose. I came second. Out of two.", "Coslada, San Fernando, Torrejón, a hill, Alcalá, a station with no town, Vallecas and the Puerta del Sol. I have lost in eight places. Do you know how much of the world I have seen, losing?", "Go up. And win, do me the favour. So I can say that only the champion beats me."],
	"rival_liga_won": ["HA! AT THE PUERTA DEL SOL! Somebody write it down! Usher! USHER!", "…Come back whenever you like. I am not leaving this room. I have a number."],
	"rival_after_Last Stage": ["I am training. Do not talk to me. Next year the Last Stage is mine.", "…Listen. Well done. I am not saying it twice. And if you tell anyone, I shall deny it."],
	"fermin": ["Don Fermín, Councillor for Works Shortly. I shall be with you shortly. The fight will begin shortly and should, in all likelihood, end shortly.", "So will the tunnel. Shortly."],
	"fermin_lost": ["It has ended ahead of schedule. That has never happened to me before.", "The causes will have to be looked into. I shall commission a report. It will be ready shortly."],
	"fermin_after": ["La Puntual? Running beautifully. Turning at full power since the first day. The one thing it does not do is move forward, but that is a detail."],
	"marga": ["Doña Marga, Counters. Have you brought the fight application form? You have not. It does not exist. Then I cannot attend to you.", "…You have nine stamps. And so neatly placed. Very well: I shall fight under protest, and file it afterwards."],
	"marga_lost": ["Defeat. In triplicate. Sign here, here and here.", "You have no pen. Nobody brings a pen. Take mine. Give it back. Nobody gives it back."],
	"marga_after": ["I hold four thousand and seventeen noise complaints from one gentleman, all on the blue form. I cannot process any of them: they go on the green. I keep them in order. They are beautiful."],
	"elvira": ["Doña Elvira, Parks and Benches. This month I have had six reports: a cliff with wings, a mosaic fish, a hill with an eye, a bustard like a bus, a heron of mist and one hill too many.", "I have put a bench in front of each, so that people can look at them sitting down. I do not know what else can be done. And what have you come to ask for, another bench?"],
	"elvira_lost": ["You have left me like a park in August.", "Go through. And if you see the President, tell him the six reports are still open. And that I am running out of benches."],
	"elvira_after": ["Those six are not a parks matter. They are older than parks. They were asleep underneath, and something will not let them sleep. I know about that: I live over a bar."],
	"presidente": ["Don Segismundo. President of the Last Stage. I have been in this office since before there was an office: I started with a chair.", "The rules say the President fights last but one. I wrote them, one afternoon when nobody came.", "And now you have come. How vexing, and what a joy. On guard."],
	"presidente_no": ["As you wish. I am not going anywhere. I have not gone anywhere in forty years."],
	"presidente_lost": ["Defeated in my own office. It shall be minuted. I write the minutes, so it shall be minuted gracefully.", "Your lillomon, as good as new. By decree. One of the few things I can still do without a form.", "The noise? Ah. Yes. La Puntual. It is a long story. Go up first: the champion is waiting, and he has waited longer than the noise. We shall talk afterwards. That hum has lasted eleven years; it will last five minutes."],
	"presidente_after": ["Up you go. I shall follow. Slowly: there are forty-two steps and I climb them from memory these days."],
	"luisin_liga": ["Well, well! You! I knew it was you by the way you came up the stairs: no hurry. I taught you that.", "Up here is not my house. Up here there are rules: level 50, six against six and no tips.", "I gave you all the tips already. That was my mistake. Come on!"],
	"luisin_liga_again": ["Well, well! The only person who ever beat me. At my house. That was a friendly.", "This is the Last Stage: level 50, six against six, rules. Nobody has beaten me here. Ever.", "Don't give me that look. I know I used to say “ever” at home too."],
	"luisin_liga_won": ["Hey! That was good. You got as far as the clock, and nobody gets this far.", "Go down, heal up and come back. I am staying put: this is the one place in Madrid where you cannot hear the hum. A lie. You can hear it here too."],
	"luisin_liga_after": ["The President is on his way up. You can hear him counting the steps. He is on thirty."],
	"name_luisin_liga": "Luisín",
	"luisin_liga_lost": ["…", "Fine. That happened.", "A new champion. Easily said. It had been so many years that the cup only had room for “again”.", "You know the best part? Tomorrow I have nothing to defend. I mean to sleep until eleven."],
	"ending_1": ["Footsteps on the stairs. Forty-two. Don Segismundo arrives with the Great Stamp in his arms, like a man carrying a baby."],
	"ending_2": ["“I hereby proclaim you Champion of the Lillomon Last Stage.” THUMP! The Champion's Stamp, on the last page."],
	"ending_3": ["“And now, the other matter. Stopping La Puntual takes a stop order. The order goes on the green form. And the green form ran out. Ordering green forms takes a green form. That is how we have spent eleven years.”"],
	"ending_4": ["“But you carry a pass with every stamp on it. Stamp Rules, article one, which I also wrote: ‘A complete pass is worth any form.’ I put it in to save myself the queues. I never thought anybody would complete one.”"],
	"ending_5": ["Don Segismundo lays your pass on the stop order and stamps over it with both hands. THUMP!"],
	"ending_6": ["…", "The ground stops humming.", "The clock, stopped for eleven years at five to twelve, strikes twelve. The ball comes down. Nobody has any grapes. It does not matter."],
	"ending_7": ["Luisín is looking out of the window. “Hey. Come and see this.”", "In the square there are a cliff with wings, a mosaic fish, a hill with one eye open, a bustard like a bus, a heron of mist and a hill that breathes. They are looking up. They are wide awake."],
	"ending_8": ["“They cannot go back,” says Don Segismundo. “Where they slept there are roundabouts now.”", "“I'll take them,” says Luisín. “What? I have a yard. …I have no yard. I have a balcony. We'll manage. I'll explain it to my mother.”"],
	"ending_9": ["Luisín takes off his scarf and puts it on you. “This is the good one. The one at home was the spare.”", "“Champion. One champion to another: drop by the house some day. Bring yours. Mine will blow your mind.”"],
	"ending_9_scarf": ["Luisín looks at your scarf. “You are wearing that one already. It suits you better than me, which is annoying.”", "“Champion. One champion to another: drop by the house some day. Bring yours. Mine will blow your mind.”"],
	"credits_line": "Lejanías announces: the tunnel to Sol will open shortly.",
	"tere_after_Last Stage": ["You were on the telly! Behind a gentleman with an enormous stamp. I rang the whole block.", "I kept you some tortilla. Champions have supper too."],
	"funcionario_after_Last Stage": ["The green forms have arrived! Three pallets. You may now ask for the blue one. What was it you wanted to complain about?", "…You no longer remember? Only natural. Nine stamps have gone by."],
	"sign_luisin_puerta": "Luisín's house. A new notice, in felt-tip: “DO NOT RING THE BELL. THEY WAKE UP.”",
	"luisin_home_after": ["Come in, come in. Mind the tail. Not that one: the other. There are six, you see.", "The fish lives in the bath. The heron, on the balcony: before dawn you cannot see the washing line. The bustard crosses the corridor without looking. And the hill… the hill is the sofa. I no longer have a sofa.", "My mother says it is them or me. Then she made them croquettes."],
	"luisin_antiguos_offer": ["Want to try them? Level 60. They do not know how to lose: they have not lost in ten thousand years. Nor have they fought, mind."],
	"luisin_antiguos_no": ["Good thinking. Come in sideways, the hill is in the hall."],
	"luisin_antiguos_won": ["See? Ten thousand years asleep, and look at them. Come here, I'll heal yours. The heron helps: she gives off a nice chill."],
	"luisin_antiguos_lost": ["…", "All six. You beat all six. The hill does not believe it: it has shut its eye.", "Here. The cup. It does not fit in the cabinet any more: there is a fish. And it has been yours since the clock: I forgot to hand it over, what with everything."],
	"luisin_antiguos_again": ["A rematch? Fine. But quietly: the bustard has just dropped off and she wakes up in a foul mood."],
	"saw_all_antiguos": "A new page in the album: “Old Ones, 6 of 6”.",
```

Sietelomas "is the sofa" and the hill "in the hall" are the same creature, moving about; Alcarrión
is the one in the corridor's way when the art is drawn. The house's map does not change: the six
are in the text and in the fight.

### 9.7 Goals

| Key | Shown while |
|---|---|
| `goal_sol` | the Sereno beaten, `seen_sol` not set |
| `goal_liga` | `seen_sol` set, `league_champion` not set |
| `goal_antiguos` | `league_champion` set, `luisin` not entered since |
| `goal_guadalajara` | after that, until the next document gives the game somewhere to go |

### 9.8 Tests to write

- The seven maps pass the map checks. `sol` has no rim exit; its door to `sala_1` is shut with
  eight stamps and open with nine.
- Each inner door is shut until its fighter's flag is set; the six are met in order and cannot
  be skipped; the President heals after his fight and nobody else in the building does.
- The six teams are exactly the written ones at any stamp count, date or best level (Izan's
  fight 8 is the one fight of his that is not scaled).
- Losing any Last Stage fight wakes the player at `sol`'s vet with the six flags cleared; walking out
  and in again without healing keeps them.
- Beating `luisin_liga` plays `ending_1` to `ending_9`, sets `league_champion`, adds `campeon`
  (the pass screen still counts nine leader stamps and shows the tenth apart), writes
  `league_record` once and gives the scarf if the player has none (`ending_9`), else
  `ending_9_scarf`.
- A format-6 beta save with `beat_luisin`, the scarf and `champion_record` loads with all three;
  at the clock Luisín says `luisin_liga_again`; `champion_record` is never rewritten.
- Before `league_champion`, Luisín at home fights with `champion` at 60 exactly as today; after
  it, with `champion_after` (the six Antiguos at 60, each holding its signature); beating them
  sets `beat_antiguos`, gives `copa` and writes `antiguos_record` once.
- The Antiguos cannot be caught or met wild; the album counts them apart and is complete
  without them.
- After `league_champion`: the Sereno, the clerk of El Casco, Tía Tere, the usher, the workman,
  the clerk of `sol` and Izan say their `_after_league` lines.
- No team in the document holds Pregonal, Siestal, Chulapal, Adelantón, Paradón or Retrasón.
- Reference team of six at 48 to 50, one of each of six elements, wins the Last Stage on normal
  about one run in two with a full bag; the same team loses to the Antiguos at 60 nine times
  in ten, and a team at 60 about half the time.

### 9.9 Built, and how it differs from the above

- Names: the journey is the Way of Stamps and this is its Last Stage; the building is the invented
  Casa de los Sellos, its head the "Presidente de la Casa de los Sellos", and the three offices
  are "Negociado de…". No flag, badge or party anywhere. Ids: `izan_etapa`, `luisin_etapa`.
- The way in is the cable car beside the big wheel, behind the watchman (an exit with `after`).
- Rooms are one floor each; the way up is a flight of stairs in the far wall, beside the
  fighter, shut by `after`.
- Measured, the written levels (44 to 50) could not be passed: at 38 to 45 with only the
  President healing, a win cost 30 to 45 lost fights at Fermín alone on normal. Built: after each
  of the first five the team is healed (a trolley of files; the President by decree), and the
  teams are fewer and higher so that the numbers climb: Izan three and his starter (38 to 40),
  Fermín four (to 41), Marga four (to 42), Elvira four (to 43), the President five (to 44) and
  Luisín six, his Trasnochón at 50, the highest of the road, and his other five at 39 to 42.
  Measured on normal: one to eight lost fights before the President and three to six before
  Luisín for a player who only attacks, and up to four and three for one who chooses.
- Pictures: a team shows no creature twice; the creatures left out are those whose stand-in
  another of the team already showed.
- A loss wakes the player before the square's medic and clears the six flags; nothing else.
- The ending is staged with what exists: the clock room shakes and the tune stops, the player is
  taken down to the square, ten neighbours of the Way stand in a row, six dark shapes drawn by
  code cross it, and the Lillostela (a certificate drawn by code) is shown over the whole screen. The Lillostela is the flag `league_champion` and the mark `campeon`, with the time
  played beside it (`stage_seconds`); `champion_record` and beta saves are untouched.
- Not built: the Antiguos (9.4's `champion_after`, the cup, their lines), the road east, drawn
  ending scenes, the usher stepping aside (the door asks for the ninth stamp).

<!-- S10 -->
## 10. Open questions and what could not be verified

### 10.1 Decisions the owner should make

1. **Decided: the order of the stamps is fixed.** From stamp 4 on, each key item opens the next
   road (bike → lantern → rod → boat → shears → wristband), so the order is the one written. It
   stays so for simplicity, and so that every path a player can take is one that has been
   played and measured.
2. **111 creatures at the ending, not 150.** 59 new (53 and the 6 Antiguos), at eight a stamp.
   The other forty are left for Guadalajara. If 150 by the Last Stage matters more than the art
   budget, the cheapest additions are a third stage for the two-stage lines (12 creatures, 36
   images, about 1.5 US$).
3. **A sixth key item, the wristband**, is not in the plan: Vallecas needed to give something and
   the fairground needed a gate.
4. **The President.** He is "President of the Last Stage", a very old man with a white moustache who
   started "with a chair", and his three councillors have departments that do not exist. But the
   real building on the square is the seat of the regional government, so a reader may still
   take him for its president. If that is a risk the owner does not want, the Last Stage moves to an
   invented "Casa de los Sellos" elsewhere on the square and loses nothing but the clock.
5. **La Puntual and the tunnel.** A joke about public works that never end, with no real
   company, contract, date or politician. The real commuter railway does reach Sol; the game's
   Lejanías does not yet. Owner's call whether that is far enough from the real line.
6. **Plaza de Cervantes** (section 3) is used as the name of a public square, with no statue,
   character or quotation. It is a place name that carries a real person's name.
7. **The fair's cable car to Sol** is invented geography (the real cable car of the Casa de
   Campo goes elsewhere and is not named). The stop "Casa de Campo" of Lejanías is invented too.
8. **Vallecas' water fight** has no name, date or motto. One child's line ("we have a sea here
   one day a year; we bring it in buckets") is close in idea to the real festival's motto and
   can be cut without loss (`chaval_cubo_after`).
9. **Grapes.** `ending_6` says "nobody has any grapes". It names no broadcast or brand; it is the
   only nod to New Year's Eve.
10. **The hermitage path of Los Santos** is "walked up once a year carrying something heavy":
    no image, brotherhood or date. Cut `sign_ermita`'s second sentence if even that is too near.
11. **Cubillo is given, not caught** (7.4), which needs E18. The fallback is written there.
12. **Losing in the Last Stage restarts it** (9.1), with one heal after the President. Kinder
    variants: a heal after every fight, or keeping beaten rooms beaten. The teams were written
    for the harsh one.
13. **The cup and the Antiguos' album page** are the only rewards after the ending. Whether the
    six should ever be catchable (a seventh, post-Guadalajara chapter) is open; here they are not.

### 10.2 What the engine must gain

E1 to E20 in 1.8. The ones the story cannot do without: E1 and E2 (key items and the roads they
open), E4 (dark maps), E6 (the boat), E9 (glimpses), E12 (Lejanías), E13 and E17 (the Last Stage and
its doors). The ones with a written fallback: E3 (the bike can be only a key), E5 (the rod: drop
the `fish` lists; Ninfilla becomes the rare one of `ermita`'s grass and Alcionín stays the
rare one of `riosur`'s), E7 (the shears can be an
exit's `"item"` instead of an obstacle), E8 (field powers: the six side rewards become plain
finds), E15 (the two bosses can stand aside from the door and the door use `"after"`), E16, E18,
E19 (the two kayakers and the rower move to the bank), E20.

### 10.3 What could not be verified

- **The maps were checked by a script of mine, not by the game's tests**, on the maps as parsed
  back from this document's code blocks. It checks row lengths, the legend, open rims, that
  people, finds and obstacles stand on standable tiles, that exits land on standable tiles and
  have a way back, and that everything is reached from the first exit, with banks, stairs and
  ledges as `field.gd` reads them. With obstacles as walls it also checks that every exit,
  leader, vet, shop and station is reached with no element obstacle opened (the shears'
  undergrowth is the one obstacle on a road); that each obstacle hides a find, or is one of the
  three short cuts (`zanja_carcavas`, `rebano_galiana`, `generador_bruja`); that `riosur`'s far
  exit is not reached without the boat; and that every door into a dark map asks for the
  lantern. One trainer (`hortelano_berrocales`) stands behind an obstacle, on purpose. The
  game's own `field.gd` may still read a tile differently from my copy of its rules.
- **Stamps 2 and 3 were being built while this was written.** `torrejon`, `parque` and `puente`
  were not in `maps.gd` yet: `avalon`'s and `garena`'s landings in `torrejon`, and `mejorada`'s
  south exit, are written against the plan and the layout found, and must be matched to what is
  merged. The same goes for the encoding of field powers (1.7).
- **Rivas** has no town study: every place name in section 6 is unverified. **Los Santos'**
  gypsum, **Valdecarros'** position and **Meco's** "3 km" (the study says about 2 to 3) are
  marked in their sections.
- **Difficulty figures** ("about three times in four") are targets for the simulation, not
  results: nothing was run. The sixth leader (Casimiro) is the one `lillomon-strategy.md`
  expects to be hardest.
- **Tile letters with `looks`** (`H`, `M`, `Y`, `U`, the digits, `:` as a stage, `,` as cobwebs)
  assume a map's `looks` may redraw any letter, as Luisín's room does for its furniture. If
  `looks` only covers some letters, the pictures become `pictures` entries.
- **Team consistency** was checked by script against every evolution level, existing and new:
  no team names a form below the level it appears at or a base form past it; no team holds a
  forked last form. Wild lists follow the existing maps' habit (a base form may be listed a
  little past its level; a grown form never below it).
- **Texts**: every `says`, trainer, sign, find, obstacle kind, map, stamp, key item and species
  in the maps has its key in both languages (checked by script: 637 keys asked for by the data,
  none missing; 867 keys written per language, none clashing with a key, an NPC id or an
  obstacle kind the game already has). Line lengths against the text box were not
  measured: the long ones (`paqui_after`, `ending_3`, `ending_4`, `luisin_home_after`) may need
  splitting into more pages.
- **Actors**: every trainer uses a figure that exists in `maps.gd` today; the eleven new ones
  (six leaders, the Sereno, three councillors, the President) are in the art list.
- **`verbenal` is now called Chulapal** in the bestiary; the id is unchanged and this document
  uses ids.

### 10.4 Names

`python3 scripts/check_names.py`, run from the worktree root on the final text:

- All 59 creature names, all 27 signature names in Spanish and English, the six stamps in both
  languages, the key items, the six leaders, the Sereno, the President and the three
  councillors, Izan, Luisín, "La Puntual", "Feria del Lago", "Tren de la Bruja", "Antiguos",
  "Old Ones", "Lejanías": **161 names checked, 0 hits** (exit 0).
- Earlier runs while writing: 140 names, 1 hit ("Rocío", a Golden Sun name: the leader of Rivas
  became Reme); then 6, 10 and 10 names, 0 hits each.

Renamed or dropped by hand, beyond what the script can see: a key-ring creature (too near a
well-known one: Birretín took its place), a bread-dough creature for Meco (too near a dough
puppy: the town got a cicada and a clock), a tadpole shrimp (too near a fossil: Charquín is a
tadpole), "Chicharrón" (too near the game's own Chisparrón: Achicharrón), a cat for the last
Antiguo (too near a thunder beast: Sietelomas is a lizard). The closest calls left are the fox of
Los Santos (the genre has several foxes; ours is plaster and crystal) and the dragonfly of Rivas
(the genre has a dragonfly pair; ours is an aquatic nymph that ends Agua/Rayo). Each stamp's
table says what its creatures were checked against.

### 10.5 Counts

| | |
|---|---|
| New maps | 43 (5 + 6 + 6 + 5 + 4 + 5 + 5 + 7), all written as rows; 3 existing maps changed (`torrejon`, `estacion`, `mejorada`) |
| New creatures | 59: 53 in lines and the 6 Antiguos (9 + 9 + 9 + 9 + 9 + 9 + 5) |
| New signatures | 27 |
| New obstacle kinds | 18: 11 opened by elements or a key item (`barrera`, `brasero`, `candado`, `secano`, `rebano`, `bandada`, `carrizo`, `maleza`, `cierre`, `gato`, `generador`) and 7 field powers (`baliza`, `nidos`, `socavon`, `horno`, `cortado`, `cajas`, `tombola`) |
| Text keys | 867 in Spanish and 867 in English |
| Leaders, bosses and Last Stage | 6 leaders with 12 helpers, 1 boss, 3 councillors, the President, Luisín twice (the Last Stage at 50, home at 60) |
| Rival fights | 5 (four scaled, one fixed) |
| Images to draw | 481 with retries, about 19 US$; 341 without (1.9) |

<!-- END -->
