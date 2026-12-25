# Lillomon: fight strategy and field techniques, after 0.15

Beta 0.15 shipped the first slice: four states (winded, spooked, dazzled, marked),
support techniques that always leave their state (picked by choice, never
auto-equipped), Fichar (the next hit counts double), and techniques used on the map
at one bramble in La Cañada. This plan holds what was designed and agreed for
stamps 2 and 3. Rules that shipped are in `openspec/specs/lillomon/`.

## Constraints

- A fight lasts about four turns: nothing new may add a dead turn. Every piece
  rides on something the player already does (hit, rest, switch, a state in place).
- Our own mechanics and names only. Golden Sun lends the *spirit* of field
  puzzles and Psynergy-like breath; no names, look or exact rules. No poison or
  fighting element, to stay away from Pokémon's type list.
- Every name is checked against PokeAPI move names (es, es-419, en) and the
  Golden Sun wiki lists, and must be understood by any player.
- Balance is measured with `tools/playthrough.gd` (`duel`, `audit`, `champion`,
  `marks`, `rank`, `visit`, `trials`), and the bots and foes must use a new piece, or it reads as balanced
  only because nobody uses it.

## How strong a grown creature is

`tools/playthrough.gd -- rank [times]` plays every creature a finished game can field (the 45 last forms
that grew from another and the three legendaries that can be caught) against every other, one against
one at level 60 on normal, the bot that thinks against the game's own foe, each pair `times` times each
way, and prints the fights each wins of 100. `-- visit [visits] <five species>` takes a team to the six
Old Ones on normal and on hard. A creature far above the rest in both is too strong.

With four fights each way the top reads: Mayritón 87, Hornazo 80, Pretorión 76, Rosayeso 76, Murallón 75,
Bocarriega 75, Acequión 74, Travesierpe 72, Pregonal 68; the median is 49.

Pretorión stood at 93, over the legendaries. What made it so, each taken away alone: its own technique
Formación 93 to 75, and of that the defence it raised with every hit 93 to 83; its second element 93 to
87; its attack at 80, or its defence at 92, 93 to 90; its gift (never stunned) 93 to 92. It now has
attack 84 and defence 98 (from 92 and 104), and Formación no longer raises its defence: it goes through
a foe's rest and raised defence instead, as Cardazo and Espejazo do. A creature that raises its defence
each time it hits wins every long fight, and a chance of one in five still left it at 81. Three teams
with it against the Old Ones went from 100, 100 and 77 visits won of 100 on normal to 97, 89 and 68, and
on hard from 84, 88 and 93 to 96, 70 and 85. Only the President brings one on the road: the seeded route
loses to him 0.0 to 1.3 times a game where it lost 0.2 to 2.2.

## Cubitín and Galletín

Two creatures of one form with the figures of a last form (`game/bestiary.gd`), given by the keepers of
the ninth stamp and met nowhere else. Cubitín is oscuridad and agua, fast and fragile, with the don
that doubles its temperament's edge; its own technique Chispa de Gas (agua) can dazzle. Galletín is luz
and tierra, slow and sturdy, with the don that fills its bar at its first rest; its own technique
Mojada Doble (tierra) gives back part of what it hits for. Neither pair of elements is held by any
creature a game can own, and the keepers' team had three of rayo and none of the four.

`-- rank 8 cubitin galletin`: Cubitín wins 56 duels of 100 and Galletín 62, between Relampardal and
Navileón. In the keepers' team they stand ten levels under its strongest (33 against 43, in the place
of Radiogrillo and Vencejet): at 40 and 43 the seeded route lost that fight 1.0 to 8.9 times a game
where it lost 0.1 to 0.7. At 33 five of the six cells (three starters, two bots) lose it as often as
before, 0.1 to 0.2 times a game; the bot that only hits hardest and begins with Cangrillo loses it
1.5 times where it lost 0.7.

## The board of trials, measured

`tools/playthrough.gd -- trials [fights]`: each trial played as the game plays it by three ordinary
teams of five (led by Acequión, by Murallón and by Relampardal) at level 60, five tortillas and five
bocatas in the bag where it is open; fights won of 100 by the bot that thinks, 40 fights a cell.

| Trial | Condition | Normal | Hard |
|---|---|---|---|
| Hilaria | the bag shut | 100, 100, 100 | 100, 100, 100 |
| Sole | the first two | 45, 22, 100 | 80, 8, 22 |
| Máximo | first forms only | 100 with five at his level; 0 with five that grow by a deed at 60 | the same |
| Amparo | roca stays at home | 100, 70, 100 | 82, 25, 35 |
| Fulgencio | 18 turns | 85, 95, 45 | 78, 100, 22 |
| Casimiro | the first two | 100, 90, 2 | 100, 48, 8 |
| Candela | 18 turns | 85, 10, 60 | 95, 38, 90 |
| Reme | 30 turns | 100, 22, 75 | 75, 12, 55 |
| Rubén and Fabio | the first two | 100, 100, 22 | 65, 55, 15 |
| The President | the first three | 88, 28, 98 | 22, 32, 50 |
| Luisín | the first four | 90, 85, 78 | 78, 85, 80 |
| The gang in a row | each their star, no rest | 95, 88, 98 | 92, 55, 98 |
| The six Old Ones, beside them | | 100, 90, 80 | 72, 45, 38 |

What the figures say. A shut bag costs this bot nothing against anybody, Luisín included: it is the
board's way in, not a test. Where only some of the team come, who stands first decides, which is the
point of it. The turn limits were set from the turns the wins take (16 and 20 lost almost every fight to
the slowest team; the median win is 11 to 26 turns). The foes of a trial grow with their level as a
rematch's do, so first forms that stay small at 60 lose to them: that trial is for a team raised to it,
five that have not grown at the leader's own level, and then the fight itself is easy. The row with
three or two of each trainer was never won; with their star alone, four levels under the player's
best, it is won about as often as the Old Ones on normal and more often on hard, with nothing learnt
and nothing lost in it. The keepers' two since their team holds Cubitín and Galletín: the team led by
Relampardal, which won it most, now loses it most.

The den's mask on a visit to the six Old Ones (`visit 100 … mask`, a team of five at 60 led by
Acequión): 97 visits won of 100 without it and 98 with it on normal, 85 and 94 on hard.

## Dropped

House spirits (an equipped second don that can be unleashed): one more system on
top of breath, rest, rank, elements, temperament, states, don, bag and switch,
and too close to Golden Sun's Djinn once combined with field powers.

## Stamp 2

- **Every obstacle type**, each opened by an element and a rank, with two
  elements per obstacle so no starter is shut out:

  | Element | On the map |
  |---|---|
  | Fire | burns dry brambles, lights a brazier |
  | Water | fills a channel or trough to cross, waters a dry plot |
  | Plant | parts a hedge |
  | Wind | turns a weathervane that lifts a sluice |
  | Rock | throws a stone far (a bell, a switch across water) |
  | Lightning | powers a level-crossing barrier, a garage shutter, a lamp post |
  | Metal | cuts a padlock or a fence, crushes a scrap heap |
  | Earth | fills a ditch, builds a mud ramp up a ledge |
  | Light | lights a dark room (no "reveal the invisible") |
  | Dark | scares off pigeons, a cat, a dog in the way |
  | Neutral | pushes a drum, pulls something from a crack, gnaws a rope |

  Candidate spots: a weathervane in El Humedal, a mud ramp on the Vega's ledge,
  a drum and scrap by the cathedral, a dark room to add inside it.
- **The first closed room**: breath does not come back by walking and there are
  no fights, so breath is a budget and the puzzle is real.
- **A second don to choose**: each line gets two; the player picks one on the
  team screen. Candidates: Rematador (+25 % against a foe with a state), Liante
  (its states last a turn longer), Sin prisa (its hit after a rest always marks),
  Apurado (×1.25 under a third of its breath), Aguafiestas (clears the foe's
  raises on entry), Racha (a knock-out makes its next technique free), Telonero
  (whoever comes in for it takes less of the entry hit and gets +1 speed).
- **Time of day** (morning, after lunch, night), finally giving temperaments
  weight; Campanero sets it for three turns.
- **Reactions** between a state and an element (lightning on a soaked foe, wind
  on a burning one); Chispero keeps the state when it reacts.
- **Foes with a plan**: leaders that telegraph their move; a trainer carrying a
  support mark (none in the demo has the level to know one).

## Stamp 3

- Last forms use their signature technique on the map for the big obstacles:
  Murallón brings down a bank, Acequión waters a dry plant, Chulapal lights a dark
  place (also in `PENDING.md`).
- Optionally one element of our own, **Jaleo** (noise and fiesta), whose hits go
  through a rest.

## Open questions

- Hilaria's fight lasts 19-26 turns, the longest of the demo. No team change
  shortens it without moving her win rates; the only lever is a tempo rule
  (harder hits in a leader's fight), left for the owner after a phone playthrough.
- Raising the level cap past 50 needs Luisín raised too (his planned
  legendary-equivalents at 60): at level 60 a planned team beats him.
