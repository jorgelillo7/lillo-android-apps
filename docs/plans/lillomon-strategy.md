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
