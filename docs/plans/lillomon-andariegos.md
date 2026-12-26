# Lillomon: three legendaries, "los Andariegos" (the Wayfarers)

Built and in the game since 0.18 (`engine/lillomon/story/legends.gd`); this is the design it followed,
and `openspec/specs/lillomon/` says what the game does. Formats follow
`engine/lillomon/game/bestiary.gd`, `techniques.gd`, `tools/art/creatures.py` and the creature
tables of `docs/plans/lillomon-stamps-4-9.md`. Catching follows `lillomon-catching.md`.

## 1. The idea in five lines

The Corredor del Henares is three roads side by side: the **road of iron** (the railway: "camino
de hierro" is the old Spanish word for it), the **road of water** (the river, and the water that
runs under Madrid) and the **road of the night** (the sky the drovers followed). Each has a
walker: a small animal of the ditch, real and local, that walked its road for so long that it
grew huge and **the road stayed drawn on its back**. This is true of the three real animals: the
ladder snake has two lines and rungs like a track, the ribbed newt a row of orange dots like
embers, the natterjack toad (in Spanish *sapo corredor*, "runner toad": the Corredor's own) a
yellow line down its spine like the middle of a road.

The player walks the fourth road, on foot: El Camino de los Sellos. A Wayfarer does not join
whoever traps it, it joins **another walker who shares a snack**, which is exactly how catching
already works.

## 2. Wayfarers and Antiguos, side by side

| | The six Antiguos (designed, not drawn) | The three Andariegos (new) |
|---|---|---|
| What they are | Pieces of the land, each asleep under one ground: a cliff, a mosaic, a hill, a plain, a fog, seven hills | Small animals of the roadside that never slept: they walk a road from end to end |
| Idea of each | A big animal that *is* a place | A small animal that *carries a road* |
| Animals | vulture, fish, boar, bustard, heron, lizard | snake, newt, toad (no bird: the Antiguos have three) |
| Elements | Viento, Roca, Luz, Tierra, Fuego, Agua, Oscuridad, Rayo; never Metal | Metal/Rayo, Agua/Fuego, Oscuridad/Luz |
| The machine under Sol | Its hum woke them | Its hum spoilt their roads: the rails hummed, the water ran warm, the night was never quiet. They hid. They come back when it stops |
| Met | Glimpsed once a stamp, they leave | Never glimpsed: each leaves a sign on its road (a notice, a drip, a song) from the stamps on, and is met after the ending |
| Caught | No (`catch` 0.0; plan, section 9.4): Luisín takes them home | Yes, one each, after "La Última Etapa" |
| Fought | Luisín's six at 60, to be lost a few times | Each alone, at 48, to be won *well* |
| Figures | 372 in all, signatures of 150 | 348 in all, signatures of 120-135 (a last form has 333 and 140) |
| Album | "Antiguos 0/6", apart | "Andariegos 0/3", apart: the album is still complete without them |
| What for | The last wall of the game | The reward that helps climb it: between the three they have an element that hits each of the six Antiguos hard |

**Would three Antiguos serve better?** No. They are the better *sight* (the size of a building)
and they cost no new design, but the ending needs them uncaught (Luisín takes all six home, and
the fight at 60 is the last wall), and at 372 a caught one would stand 12 % over every team in a
game capped at 50. The plan itself leaves their catching to "a seventh chapter" (open question
13). The Andariegos are made for the opposite job: something to catch that is yours. If only one
thing could be afforded, I would draw the Antiguos first (the story stops without them) and
these three after.

## 3. What the three share

**Rows.** One stage, no evolution, `catch` 0.40, each with a signature (`of`), which
`monster.gd:66-76` gives a species whatever its level. No figure is above the best a catchable
creature already has (speed 100, attack 100, defence 110, health 90).

**The meeting.** One new, small piece of engine, used three times (call it E21, a map's
`legend`): `{"id", "species", "level": 48, "at": [x, y], "after": "league_champion", "item": "<key
id>" (asked as exits and obstacles already ask for a key), and one of "night": true /
"casts": 3}`. Acting on the tile with
the conditions met starts a wild fight with `rare` set (so the dummy does not work,
`battle.gd:571`) at a fixed level (the wild cap of best − 1 only applies to grass and rod). The
flag `andariego_<id>` is set **only when it joins**; until then the meeting can be repeated
without limit by leaving the map and doing its small rite again. Estimate: about 60 lines in
`main.gd`, the map format's comment, 6 tests, about 30 text keys a language.

**The catching moment.** No new rule: it is beaten, it gives in, one offer. What makes it special
is that the hidden rule of catching (win without losing anybody) becomes the whole fight. One
creature against five cannot beat the player, but it does knock out whoever stays in front too
long. Measured on a scratch copy of the real rules with the rows below, 600 fights a row, the
Wayfarer at 48 against a full team of five (the copy is deleted):

| Player | Travesierpe | Mayritón | Cantanoche |
|---|---|---|---|
| Five last forms at 50, only ever pressing the hardest hit | clean win 62 % | 2 % | 11 % |
| The same five, changing creature when the one out is under 40 % health | 97 % | 100 % | 99 % |
| Five at 47-48, hardest hit only | 7 % | 0 % | 2 % |
| The same, changing in time | 96 % | 99 % | 99 % |
| Fight lost | never, in 7,200 fights | never | never |

So the offer reads:

| | Pipas | Palomitas |
|---|---|---|
| Somebody fell | 56 % "posible" | 76 % "fácil" |
| Clean win | 70 % "fácil" | 94.5 % "fácil" |

- The child who changes creature in time and brings palomitas: 1.06 meetings on average.
- The child who only attacks, with pipas: 1.8 meetings; 3.7 % are still without it after four.
  With improvement 1 of `lillomon-catching.md` ("it remembers who fed it") the offers go 56, 71, 86,
  95 % and that 3.7 % becomes 0.09 %.
- Lost for good: impossible. It always comes back, and a bag without treats is caught before the
  fight: the rite does not start ("No llevas nada que compartir. Un andariego no se para por
  menos.").

**Balance.** Met at 48 after the Last Stage (whose last fight is at 50), so nothing before the ending
changes. In a team at the cap each is 4.5 % over a three-stage last form and 6.5 % under an
Antiguo. Against Luisín's six at 60 they bring Metal (hard on Cortadón and Teselonte), Agua
(Avutarca, Cortadón, Teselonte), Rayo (Martinebla), Oscuridad and Luz (Teselonte, Alcarrión,
Martinebla, Sietelomas). The plan's target is that a team at 50 loses that fight nine times in
ten; with the three it should lose less. **How much is not measured**: I ran the six at 60 (rows
and signatures from the plan) against teams of five at 50 with none, one and three Wayfarers,
played by the simple player of the table above, and it won none of 600 in any case; the same
player wins 0 % and 2 % against Luisín's team of the Last Stage at 50, so it is too poor a player to tell.
`tools/playthrough.gd` is the instrument for this, and it was not run.

**On the pass.** Each one that joins puts a small "sello de paso" (a way stamp) on the pass,
beside the nine: a rung, a drop, a star. They open nothing. With the three, the Lillostela gains
one line: "con mención de andariego" / "with a wayfarer's mention".

## 4. Travesierpe (road of iron)

*Traviesa* (a railway sleeper, and also "naughty girl") + *travesía* (a crossing, a journey) +
*sierpe* (serpent). In English it reads as "traverse serpent".

```gdscript
	"travesierpe": {"name": "Travesierpe", "element": "metal", "don": "arranque", "second": "rayo", "hp": 84, "attack": 92, "defence": 80, "speed": 92, "techniques": [["mordisco", 1], ["chatarrazo", 1], ["calambre", 1], ["descarga", 1], ["zancadilla", 1], ["limadura", 1], ["brio", 1]], "catch": 0.4, "evolves": "", "at": 0},
```
```gdscript
	"enpunto": {"es": "En punto", "en": "On the Dot", "of": "travesierpe", "element": "metal", "power": [55, 80, 120], "cost": [6, 10, 16], "first": true},
```

Metal/Rayo is the pair of the game's other railway creature, Adelantón, the station clock that
runs early. Its don, `arranque`, makes its first technique free: it arrives already moving.
"En punto" always goes first, as Rasante and Trasnochada do, at their 120.

| Id | Lives | Look, for the art prompt | Checked against |
|---|---|---|---|
| `travesierpe` | the platform of `apeadero` by night, or of `lago` at any hour | A great ladder snake in two loose coils with its head raised: warm ochre and sand scales, and along the whole back two thin dark lines joined by short rungs, a railway track that follows every curve, with a dull steel glint. Round amber eyes, a calm small smile, a few sparks where the belly drags. Lying still along a platform it cannot be told from the other track. | The genre leader's iron snake of boulders and its steel earthworm (ours has no segments, no metal body, no jaw: it is a soft scaled snake and the track is only a drawing on it); its green sky dragon (ours does not fly and has no fins or horns); its battery grub shaped like a bus (ours is no vehicle); the train-monsters of the digital-monster series, which are locomotives with faces, wheels and funnels (ours has no wheel, funnel, carriage or cab); and, outside the genre, the many-legged cat that is a bus in a famous animated film: my first draft had lit windows down the flanks, headlamp eyes and a red tail light, which is that creature's whole look, so all three lights are gone and nothing on it glows. Two web searches found no track-backed snake in the collecting games, and little else: the comparison is from memory. Closest call of the three: see doubts. |

Art prompt, as an entry of `CREATURES`:

```python
  "travesierpe": (FINAL + "Unlike the round creatures, this one is a very long snake with no legs, lying in two loose coils with its head raised high at the front. A ladder snake: smooth warm ochre and sand-coloured scales with a cream belly, and along the whole length of its back two thin parallel dark steel-grey lines joined by short dark rungs, exactly like a railway track with its sleepers seen from above, following every curve of the body, with a thin pale highlight along each line like polished steel. A broad rounded head with two large round amber eyes, one white highlight each, and a small calm closed smile. The tail tapers to a plain point. Two or three tiny yellow sparks under the belly. It is a living snake with a track drawn on it: no windows, no lamps, no lights, nothing that glows, no wheels, no chimney, no smoke, no carriages, no metal plates, no rock segments, no wings, no horns, no fangs. Metal and lightning element.", "blue"),
```

**Character.** Proud, exact, playful in a dry way. It has run the line from end to end every
night since there was a line and has never been late, which in a game whose trains are called
Lejanías is its whole joke. It likes being raced and never says who won.

**Album.**
- es: "Uno de los Andariegos. Una culebra de escalera que siguió la vía tantos años que se le quedó dibujada en el lomo. Nunca ha llegado tarde. No lo dice por nadie."
- en: "One of the Wayfarers. A ladder snake that followed the railway for so many years that the track stayed drawn on its back. It has never been late. It is not saying that about anyone."

**The mystery: the train that is not on the board.**
- *Signs, from stamp 7 on (text only):* the halt of Meco (`apeadero`) has an old notice,
  "PARADA FACULTATIVA. Si quiere subir, haga una señal al maquinista." / "REQUEST STOP. To board,
  signal the driver." Signalling by day brings nothing: "No viene nada. Ni lo que tenía que
  venir."
- *After the ending:* the ticket clerks have a new line: "Anoche pasó uno que no sale en el
  panel. Sin maquinista. Y a su hora. A SU HORA." / "One went by last night that is not on the
  board. No driver. And on time. ON TIME." The clerk of the lake adds: "Solo pasa de noche. Aquí
  siempre es de noche, cariño." / "It only runs at night. It is always night here, love."
- *The rite:* with the **lantern**, stand at the end of the platform and act on the notice
  **while the map is lit as night**: `apeadero` from 20:00 to 6:00 by the real clock, or `lago`,
  where the sky is always night (`maps.gd`, `"sky": "night"`), at any hour. So no child is shut
  out by bedtime. The halt has two tracks. The lantern is swung; the rails ring; and **one of the two tracks
  lifts its head**. It had been lying there all along. "Una de las dos vías se mueve." "Hace
  parada. Un minuto. Ni uno más." / "One of the two tracks is moving." "It makes its stop. One
  minute. Not one more."
- *The fight:* it is the fastest of the three and its signature goes first, so the creature in
  front is always hit before it acts: the one to change out of in time.
- *If the offer fails:* "Se lo come y sale. En punto." It runs again the next time the player
  comes onto either platform.
- *Awe:* the child has walked past it on every visit to that halt: the second track was never
  a track. Its length is the platform's.

## 5. Mayritón (road of water)

*Mayrit*, the oldest name of Madrid, which meant a place of water channels, + *tritón* (newt).
The same in English.

```gdscript
	"mayriton": {"name": "Mayritón", "element": "agua", "don": "caparazon", "second": "fuego", "hp": 90, "attack": 88, "defence": 98, "speed": 72, "techniques": [["mordisco", 1], ["chorro", 1], ["ascua", 1], ["buche", 1], ["guardia", 1], ["chamusquina", 1], ["rociada", 1]], "catch": 0.4, "evolves": "", "at": 0},
```
```gdscript
	"pedernal": {"es": "Pedernal", "en": "Flint Spark", "of": "mayriton", "element": "agua", "power": [55, 80, 135], "cost": [6, 10, 16],
		"state": "quemado", "chance": [50, 60, 70]},
```

Agua/Fuego is a pair nobody has. It comes from the old saying about Madrid, "built on water,
with walls of fire" (the walls were of flint and sparked when struck): the newt is the water and
its ribs are the flint. "Pedernal" is the only water technique that burns; the engine already
lets a technique of any element leave any state.

| Id | Lives | Look, for the art prompt | Checked against |
|---|---|---|---|
| `mayriton` | the well at the end of `galerias`, by lantern | A giant ribbed newt, long and low on four short splayed legs, a flat paddle tail curled beside it: smooth dark olive skin, cream belly, a wide flat head like a spade with two small amber eyes far apart and a broad calm smile. Along each flank a row of eight round warts glowing ember orange, each with the grey tip of a flint rib poking through and a spark or two. Wet shine on its back, a wisp of steam at the embers. | The genre leader's fire lizard with a flame on its tail and its poison-fire newt (ours has no flame anywhere, only a row of embers on the flanks, and stands on four legs); its round blue mud amphibians and its giant mud salamander (ours is long, olive and lit); its one water-and-fire creature, a steam beast with cannon arms on its back (ours has no arms, rings or cannon, and is the only reason the pair repeats: it is the saying's); its slimy dragon line (ours has no horns or goo). Nothing near found in the other collecting games. The real animal does push its ribs through orange warts: the design exaggerates one true thing. |

```python
  "mayriton": (FINAL + LOW + "A giant Iberian ribbed newt, long body close to the ground on four short splayed legs with round toes, and a long flat paddle tail curled forward along its side: smooth dark olive-grey skin with a pale cream belly and a wet glossy highlight along the back, a wide flat rounded head shaped like a spade, two small round amber eyes set far apart with one white highlight each, and a broad calm closed smile. Along each flank one single row of eight round warts glowing ember orange with a yellow core, and from the middle of each wart the short pale-grey pointed tip of a flint rib pokes out, with one or two tiny sparks beside it. Two small wisps of white steam rising from the embers. No flame on the tail, no fire on the head or back, no fins, no feathery gills, no crest, no spikes along the spine, no wings, no horns. Water and fire element.", "blue"),
```

**Character.** Slow, kind, very old without being wise about it. It has carried water under the
city since before the city and thinks of the streets above as a ceiling somebody keeps changing.
It is fussy about one thing: water.

**Album.**
- es: "Uno de los Andariegos. Un gallipato que anda por el agua que corre debajo de Madrid. Las costillas, de pedernal, le asoman por los costados y echan chispas. De lejos parece una hilera de brasas que anda."
- en: "One of the Wayfarers. A ribbed newt that walks the water running under Madrid. Its ribs, of flint, poke out of its sides and throw sparks. From far off it looks like a row of embers out for a walk."

**The mystery: fishing where there is no river.**
- *Signs, from stamp 5 on (text only):* in the galleries under Alcalá a notice on a round stone
  rim, "Pozo. Seco desde siempre." / "Well. Dry since for ever." After stamp 9: "Gotea. Antes no
  goteaba." / "It drips. It did not use to."
- *After the ending:* the clerk of El Casco, counting green forms: "En la obra han dado con un
  túnel más viejo que el formulario. Con agua. Y luces naranjas al fondo, dicen. Luces no puede
  haber." / "The works hit a tunnel older than the form. With water in it. And orange lights at
  the far end, they say. There cannot be lights."
- *The rite:* with the **lantern** (the galleries are a dark map) and the **rod**, cast into the
  well three times. Nothing here is luck: the first cast, "Algo mira el corcho."; the second, "El
  agua está templada."; the third, the float glows orange and, beyond the lantern's circle, a
  row of small lights comes on one by one along the gallery: its ribs. / "Something is watching
  the float." "The water is warm." It needs one new tile (the well) in an existing chamber of
  `galerias`; the exact tile is the implementer's.
- *The fight:* by lantern light. It is the hardest to beat cleanly (a team that only attacks
  loses somebody almost every time): it rests behind its don, burns with a water technique and
  outlasts whoever stays in. Changing creature is not optional here.
- *If the offer fails:* "Se lo come, bebe un trago y se hunde." Three casts bring it back.
- *Tie with the Antiguos:* Teselonte's mosaic, with its fish-shaped hole, is in the same
  galleries. The mosaic's fish swam in this well's water; the two knew each other. One line for
  Luisín at home: "El pez pregunta por un tritón. Yo no pregunto."
- *Awe:* in the dark, a row of embers comes on one by one, and then the row turns round.

## 6. Cantanoche (road of the night)

*Canta* + *noche*, after the streets called Cantarranas ("frogs sing") in Madrid and Alcalá. In
English it reads as it is.

```gdscript
	"cantanoche": {"name": "Cantanoche", "element": "oscuridad", "don": "fuelle", "second": "luz", "hp": 88, "attack": 90, "defence": 84, "speed": 86, "techniques": [["embestida", 1], ["susto", 1], ["destello", 1], ["acecho", 1], ["clarear", 1], ["coco", 1], ["contraluz", 1]], "catch": 0.4, "evolves": "", "at": 0},
```
```gdscript
	"nocturno": {"es": "Nocturno", "en": "Nocturne", "of": "cantanoche", "element": "oscuridad", "power": [55, 80, 130], "cost": [6, 10, 16],
		"state": "sofocado", "chance": [50, 60, 70]},
```

Oscuridad/Luz: the night and its stars in one body (only Grafitón, a wall painting, shares the
pair). Its don, `fuelle`, is its lungs. "Nocturno" leaves the foe winded (`sofocado`, which today
only the support technique Secarral gives): a song that takes the breath away.

| Id | Lives | Look, for the art prompt | Checked against |
|---|---|---|---|
| `cantanoche` | a rain pond in the overgrown plots of `valdecarros`, behind undergrowth | A huge squat natterjack toad, wider than tall, with an enormous round throat sac blown up in front, bigger than its head, like a glass globe full of night: midnight blue with tiny white and pale yellow stars and one faint band of star dust. Dark indigo skin with a few paler round warts, cream belly, and one thin bright yellow line from between its eyes down the middle of its back, like the line of a road. Round golden eyes half closed, content. | The genre leader's green cheering frog, its blue toad with drumming lumps, its red-sacked fighting toad and its round electric frog (none holds a sky; ours has no curl, lumps, claws or dynamo); its small nebula-in-a-shell legendary and the moon bat it becomes (ours is an animal with a throat, not a floating orb, and has no moon, wings or third eye); the horn-and-tuba frogs of the digital-monster series (ours carries no instrument). Web search found no toad or frog with a starry sac in the collecting games. In this game: Sietelomas is the night skyline and Atardecín and Estelilla are evening clouds; this is the sky after them, with stars, and nothing here has a yellow road line. |

```python
  "cantanoche": (FINAL + "A huge natterjack toad sitting squat and upright, wider than it is tall, short thick front legs planted wide apart. In front of it an enormous perfectly round throat sac blown up like a glass globe, bigger than its own head: the sac is deep midnight blue and full of tiny white and pale-yellow stars, with one faint pale band of star dust across it. Its skin is dark indigo-violet with a few round paler warts, a cream belly, and one thin bright yellow line running from between its eyes straight down the middle of its back, like the line painted down the middle of a road. Two large round golden eyes with a flat dark pupil, half closed and content, one white highlight each, and a wide gentle closed mouth. No moon, no crown, no horns, no musical instrument, no tongue showing, no lightning, no wings, no cloud. Darkness and light element.", "green"),
```

**Character.** The friendliest of the three and the vainest. It walks, never hops (the real toad
runs), sings only when it thinks nobody is there, and is always right about tomorrow's rain. For
eleven years it could not hear itself over the machine.

**Album.**
- es: "Uno de los Andariegos. Un sapo corredor: no salta, anda. Cuando hincha la garganta le cabe dentro el cielo entero. Si canta, mañana llueve."
- en: "One of the Wayfarers. A runner toad: it does not hop, it walks. When it puffs up its throat the whole sky fits inside. If it sings, it rains tomorrow."

**The mystery: the pond that shows stars at noon.**
- *Signs, from stamp 9 on (text only):* the Sereno, the night watchman who has complained of the
  noise for eleven years: "Antes de la máquina, en los solares cantaba uno. Uno solo. Se oía desde
  aquí." / "Before the machine, one used to sing in the empty plots. Just one. You could hear it
  from here."
- *After the ending:* the Sereno cannot sleep for the silence: "Ha vuelto. Ahora no duermo por
  otra cosa." / "It is back. Now something else keeps me awake."
- *The rite:* in `valdecarros`, one more patch of undergrowth to cut with the **shears** (the
  existing `maleza`) hides a rain pond. By night (20:00 to 6:00) it is there, singing, and acting
  on the pond starts the meeting. By day there is only a mound of sand that breathes, and stars
  in the water: "Duerme enterrado. Solo sale de noche." / "It sleeps buried. It only comes out at
  night." The way in for a child who never plays after eight: the pond is also an obstacle that
  **any technique of Oscuridad** opens (the existing format, `"elements": ["oscuridad"]`, rank
  2): a creature of the dark brings the night with it, and the toad comes out, fooled. Such a
  creature can be caught at any hour: Nocturcio lives in the dark galleries of Alcalá and
  Trasnochón in the fair's dark ride, both in the plain `wild` list.
- *The fight:* its song winds the creature in front, which then cannot use its strongest
  technique for lack of breath: again the answer is to change creature, not to insist.
- *If the offer fails:* "Se lo come y se entierra. Qué morro." Back the next night, or when the dark is
  brought again.
- *Awe:* when it puffs up, the sky of the fight's backdrop is the inside of its throat.

## 7. Art: what to send and what it costs

Nothing was sent. At 0.04 US$ an image and three images a creature (front with the prompt above,
poses sheet, back sheet, by `creatures.py`, `poses.py` and `backs.py`):

| | Images | US$ |
|---|---|---|
| Three creatures, no retries | 9 | 0.36 |
| With retries at the plan's rate (481 for 341, 1.4) | 13 | 0.52 |
| Optional: three way stamps for the pass, the well's rim, the pond | 5 | 0.20 |
| **Most** | **18** | **0.72** |

Travesierpe is the risky picture (a legless coil with a head "raised high" tends to come out as a
cobra or a worm): it may need a `SHAPE` paragraph of its own, as Cernillo has `FALCON`.

## 8. Checked, and what I changed on the way

- Names: `python3 -B scripts/check_names.py` on Travesierpe, Mayritón, Cantanoche, En punto, On
  the Dot, Pedernal, Flint Spark, Nocturno, Nocturne, Andariegos, Wayfarers and seven spares: 18
  names, 0 hits. A web search for the three creature names found no creature called so. The
  script knows move names and one RPG's lists only: creature *designs* were compared by hand, from
  memory, plus two web searches that found nothing nearer.
- Dropped for being too near something: a cloud mastiff whose bark is thunder (the thunder beast
  with a storm on its back, and the plan already dropped a cat for the same reason); a star bear
  for Madrid's bear (the genre's moon bears, and the city's emblem); a turtle with a grove on its
  shell (the genre's tree-backed tortoise); a river otter of running water (the legendary beast
  that runs on water); a steam engine with a face (the train-monsters); a stag, a bat and a horse
  for the night (three existing legendaries).
- Dropped for repeating this game: anything of evening cloud (Atardecín, Estelilla), fog
  (Martinebla), a skyline or street lamps (Sietelomas, Farolera), a station clock (Retrasín), a
  bell (Campanaria), a bird of any kind.
- Not proposed: a "favourite food" for each Wayfarer. It would make a nice clue, but it is the
  food rule of another collecting game, and the method works without it.
- Kid-safe: no religion (the road of stars is never called by its usual Spanish name, and the
  credential is the game's own), no brand, no real person or institution. See doubt 3 for the
  saying about Madrid.

## 9. Doubts

1. **Travesierpe is the closest call**: "long legendary serpent" and "metal snake" both exist in
   the genre. The track drawn on a soft, ochre, real snake is what keeps it apart; if the first
   picture reads as a steel snake, I would change the element to Tierra/Rayo before changing the
   animal.
2. All three wait for
   `league_champion`. To ship them earlier, gate them on the nine stamps and the fair's boss
   instead: the texts about the machine stopping would need another reason, and three creatures
   of 348 at 48 would make the Last Stage a little easier.
3. **"Built on water, walls of fire"** is a centuries-old saying about the city, not an
   institution's motto in use, and the design never quotes it in the game. Mayrit is a place name.
   Owner's call, like the plan's Plaza de Cervantes.
4. **Two of three are amphibians.** It is on purpose (three humble animals of the ditch), and
   the silhouettes are a coil, a long low lizard shape and a ball. A reader may still want one
   mammal.
5. **A 64-pixel picture cannot be huge.** The awe rests on staging (the track that lifts its head, the
   lights coming on, the sky in the throat), which is engine work beyond E21: three short
   scenes, not costed here.
6. **Mayritón in Alcalá, not in Madrid.** It walks under both; `galerias` is the only dark map
   with a reason for water. When `sol` exists, its well could move or gain a second mouth there.
7. **The real clock.** Two of the rites use the night. Each has a way round (the lake station;
   any creature of Oscuridad), but a child must read a clue to find it.
8. **The whole engine bill**, beyond E21: the album's second group apart ("Andariegos 0/3"),
   the three way stamps on the pass and the line on the Lillostela, three short scenes, one
   well tile, one pond and its obstacle, and improvement 1 of `lillomon-catching.md` if wanted. Each is
   small; together they are a chapter's side dish, not an afternoon.
