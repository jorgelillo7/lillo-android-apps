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
| Sole | the first two | 52, 22, 100 | 68, 5, 22 |
| Máximo | first forms only | 100 with five at his level; 0 with five that grow by a deed at 60 | the same |
| Amparo | roca stays at home | 100, 70, 100 | 82, 28, 35 |
| Fulgencio | 18 turns | 80, 100, 35 | 80, 98, 22 |
| Casimiro | the first two | 100, 92, 5 | 92, 32, 5 |
| Candela | 18 turns | 85, 20, 65 | 95, 38, 90 |
| Reme | 30 turns | 95, 18, 75 | 72, 5, 45 |
| Rubén and Fabio | the first two | 100, 100, 22 | 62, 55, 15 |
| The President | the first three | 75, 15, 95 | 22, 25, 48 |
| Luisín | the first four | 85, 88, 90 | 75, 85, 80 |
| The gang in a row | each their star, no rest | 98, 90, 98 | 90, 62, 98 |
| The six Old Ones, beside them | | 88, 90, 78 | 72, 45, 32 |

These are the figures with reactions, the four marks, the called moves and the gifts in. Run on the
rules before them, the same cells gave, in the order of the table: 100, 100, 100 and 100, 100, 100;
45, 22, 100 and 80, 8, 22; (Máximo the same); 100, 70, 100 and 82, 25, 35; 85, 95, 45 and 78, 100,
22; 100, 90, 2 and 100, 48, 8; 85, 10, 60 and 95, 38, 90; 100, 22, 75 and 75, 12, 55; 100, 100, 22
and 65, 55, 15; 88, 28, 98 and 22, 32, 50; 90, 85, 78 and 78, 85, 80; 95, 88, 98 and 92, 55, 98;
100, 90, 80 and 72, 45, 38. Over the 322 cells of the mode the mean move is -0.1 points; a cell of
40 fights moves 15 when its dice are reshuffled, and none of the table moved twice that.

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

## What the fight has since 0.21

Five rules, each shown by the screen that plays it, with nothing to learn by heart. Rules that
shipped are in `openspec/specs/lillomon/fights/spec.md`; this keeps the reasons.

- **Reactions come from the chart the player already knows.** A state belongs to the element whose
  colour its chip wears, and a hit of an element that beats it lands half as hard again and ends the
  state. There is no second table: lightning on a soaked creature and fire on a tangle are the wheel
  read once more. The button shows a spark while it would react. Ending the state is the price: a
  burn that would have ticked twice more is gone.
- **Every element has a mark.** Wind's leaves its target ruffled (its don and its temperament's gift
  do nothing), rock's cornered (it cannot be changed for another), metal's dented (hit through its
  rest and its raised defence), and lightning's stunned. Three new states, each on something no
  other state touched: the gifts, the change of creature and the cover of a rest. Lightning got no
  state of its own: it had one, and a sure stun is a soft hit paid for a turn of the foe's, not a
  free turn.
  Despeine is the narrowest of the four: a pick against one creature (a shell that rests, a napper
  about to), not a habit. The bot that always carries its creature's mark won 5.8 fights of 100
  fewer against the special trainers once the stork's line had one to carry in place of a hit; the
  bot that never marks did not move.
- **A Stampkeeper calls the play.** What a leader's creature does is settled a turn ahead and shown
  as a chip on its side. It gives the player something to answer (rest through the big hit, change
  before it lands, hit while it rests) where there was a guess.
- **A gift by temperament, in place of a second don to choose.** An early bird acts first on a
  fight's first turn, a napper's first rest gives health back, a night owl left alone of its team
  hits harder. The plan's second don was picked on the team screen from seven more names; this one
  is read off a word the creature already wears, and the choice is which creature to bring.
  A leader calls on gentle and normal only. Read by the bot that thinks, the call was worth 7
  fights of 100 against the first Stampkeeper on normal and 19 to 25 on tough, where the foe plays
  its best nine turns in ten and works on its figures: there she keeps the play to herself, as
  Luisín does.

Measured against the rules before, with `tools/playthrough.gd` and the same seeds. Leaders (`duel`,
112 cells): 1.4 fights of 100 fewer, one cell 8 away. The rival's rematch and the first Stampkeeper
on the three difficulties (`audit`): no cell more than 8 away, the gentle ones included. The
champion and the Old Ones: under a point. The Big Match: 0.3, and one cell 16 up (rock, the bot
that thinks, a team at 40 on normal: it reads the call). The gifts were measured apart, on teams
given the three temperaments in turn against trainers who are all early birds, with the gifts on
and off: 0.9 fewer, one cell 8 away. No team was changed.

## Dropped

Two against two for the two Stampkeepers of Vallecas: not built. A fight is one creature a side all
the way down: `game/battle.gd` names `mine` and `foe` in 111 lines, `view/battle_view.gd` in 124 and
lays out two status boxes that already fill a near-square screen with every chip up, and the bots
that hold the balance in 101. Two a side asks each turn for two choices and a target for each, four
taps where there is one, a second box a side, the order of four, a fall that empties one place and
not the other, and a foe that picks targets: a second fight engine, its own view and its own bots,
for one fight of the game. Their team taking turns already tells that there are two of them.

A second don chosen on the team screen: see above.

The Jaleo, in either shape. As an eleventh element its one job, going through a rest, already
belongs to four techniques, and it wanted creatures, a row of the chart and powers on the map. As a
rule of the fight (every hit of both sides a tenth harder for each turn from the seventh, up to
double) it was built and measured, and taken out. It ended the long fights by taking away what
thinking is worth: against the first Stampkeeper on normal the bot that thinks fell from 67 fights
won of 100 to 44 and the one that only hits hardest stayed where it was, the trials with a turn
limit stopped being one (Candela in 18 turns, from 8 and 20 of 100 to 62 and 82), and a team that
hits hardest and eats nothing won all 40 visits to the Old Ones where it won 37. Made late and
gentle (a twentieth a turn from the fifteenth, up to half as much again) it left the first
Stampkeeper alone and still moved the two longest fights, Reme's thirty turns and the Last Stage's
last room (85 of 100 to 45 for one team on normal), for a rule most fights would never reach and
every player would still have to be told. Hilaria's long fight stays an open question.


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
- **Time of day** (morning, after lunch, night), finally giving temperaments
  weight; Campanero sets it for three turns.

## Stamp 3

- Last forms use their signature technique on the map for the big obstacles:
  Murallón brings down a bank, Acequión waters a dry plant, Chulapal lights a dark
  place (also in `PENDING.md`).

## Open questions

- Hilaria's fight lasts 19-26 turns, the longest of the demo. No team change
  shortens it without moving her win rates; the only lever is a tempo rule
  (harder hits in a leader's fight), left for the owner after a phone playthrough.
- Raising the level cap past 50 needs Luisín raised too (his planned
  legendary-equivalents at 60): at level 60 a planned team beats him.
