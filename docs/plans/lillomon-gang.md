# Lillomon: the gang (trainers of a leader's grade)

Six special trainers stand in the first towns, and a seventh in Meco. Each fights as a stamp leader does and gives no
stamp. They are invented characters with first names only. They come back, much stronger, once the Lillostela is won
("After the Lillostela", below).

## Who, where, and with what

| Trainer | Town, place | Look | Element and plan | Star creature now | Star in the expansion |
|---|---|---|---|---|---|
| Gabriel | Coslada, the fountain of the Puerto | the smallest: a mop of light brown curls, a light blue shirt too big for him, a long wooden stick held up like a treasure | Water: soaks with Rociada, then hits what is soaked; Cangrillo walls with Guardia | Cangrillo line | Acequión |
| Adela | Coslada, the paving by the pond of the Puerto | as small as Arturo: long wavy dark brown hair held with a gold clip, a green princess dress with a gold sash, pink wellingtons | Earth: trips first (Zancadilla), then mud, then the charge; a Cernillo that marks with Fichar | Liebarro line | the meadow hare (`praderon`) |
| Bruno | Coslada, the square of the Casco | short brown curls, a light blue striped shirt, eyes on an orange handheld console | Rock: marks first with Fichar, then Pedrada; two walls with Guardia | Lagarroca line | Murallón |
| Emma | Coslada, the coloured floor of Valleaguado | hair in a big bun with a black ribbon, face paint (a wreath of leaves round one eye), loose black clothes with a gold belt, bright trainers, a phone to film her dance steps | Lightning: goes first (Soplido), stuns (Calambre), marks (Fichar), raises attack (Coraje) | Chispín line | Relampardal |
| Amaya | San Fernando, the square of the Real Sitio | the tallest: a short messy ponytail with a red bow, a pink tartan shirt, a long green patchwork skirt, an open book | Wind with a gift box of light: scares and trips first, the box dazzles and guards, Cigüín stuns (Calambre) | Cigüín line | Campanaria |
| Arturo | Meco, inside Chalet Lillomon | small, with a big grin and brown hair: a red cape over a navy sweatshirt with a plain yellow star, a model boat of red and white blocks held up in both hands | Plant: Cardillo holds with Guardia and scares with Susto, a Lucerna dazzles and bluffs | Cardillo line | Cardonal |
| Rubén | San Fernando, the square of the Real Sitio | a long fringe, a red T-shirt with a small flame, bright blue trainers, a half-built tower of building bricks | Fire: burns (Fogata), bluffs with Farol so nothing hits hard, a Tortillín that slows | Chivasco line | Hornazo |

Each star but Adela's is one of the six first creatures the game has had (the three given today and the three
of earlier versions); hers is the hare of the first meadows, which grew a third form for her. Nobody shares a
star, though Bruno carries a hare on his bench: it grows with his team and is never his star. The sixth, Cardillo, is
Arturo's: he is reached with six stamps held, and so is first met with his strongest at 35,
with techniques of that level. He returns in the expansion with the others.

The four of Coslada know each other (a stick, a console, a dance and a rabbit), and so do the two of San
Fernando (Rubén means to beat Amaya; he has meant to since March).

## Rules

- Key `grade` on the map's npc. The team is written at the first leader's level and grows with the
  stamps held: its strongest stands `GRADE_OVER` (0 today) over the leader of the moment
  (`Game.challenge_team`). A third element in a team member is the techniques planned for it
  (`Game.with_plan`).
- The fight is a leader's for the rules (changes creature, eats, works on the figures) and for the
  music; the backdrop is the street's.
- `spares` on the npc: how many of the team's first stay at home while the player has no stamp.
- `brings` on the npc: the species handed over at the first win, once in a game (Amaya: Regalín, the gift box, which
  she also fights with; a game that had already beaten her gets it at the next talk).
- A warning comes before the question. A loss leaves the game where it stood, healed, with nothing
  taken. A win pays coins, a thing (Amaya: the gift box in its place) and a pin counted on the pass. A lost rematch with one of them also leaves the game where it stood. They join the daily rematches
  with a line of their own.

## Measured

`tools/playthrough.gd -- grade`: fights won of 100 on normal by the bot that thinks (150 fights),
with the team a game has when it reaches the leader of the moment (lead at 10 with no stamp, at 14
with one).

| | No stamp (Hilaria 64) | One stamp (Sole 49) | Hard, one stamp (Sole 27) |
|---|---|---|---|
| Gabriel | 47 | 24 | 7 |
| Bruno | 29 | 61 | 47 |
| Emma | 19 | 56 | 20 |
| Amaya | 17 | 52 | 35 |
| Rubén | 32 | 43 | 57 |

Measured with the fight's later rules in (reactions, the four marks, called moves, the gifts of a
temperament). The same run on the rules before them gave Hilaria 62, Sole 48 and 29, and by column
45, 40, 25, 12, 23; 17, 57, 55, 51, 51; 7, 50, 19, 35, 55: over the whole mode the bot that thinks
moved 0.0 points and the one that only hits hardest -1.4.

Amaya and Rubén leave the first of their four at home while the player holds no stamp (`spares`),
which is what makes them hard and not hopeless that early. The bot that only hits hardest wins 2 to
29 of 100 with one stamp.

## After the Lillostela

Once the Lillostela is won they fight again in their usual places (`game/gang.gd`, `LillomonGang.BACK`;
`_comeback` in `story/road.gd`): teams of six in place of the four, the star in its last form (Acequión,
Murallón, Relampardal, Campanaria, Hornazo, Cardonal, the meadow hare) with its own technique in either of two plans, of
which a fight brings one. The levels follow the rematch rule in place of the stamp rule: the star one
under the player's best (`LillomonGang.UNDER`), nobody under the level written (44 to 48). Losing costs
nothing. Winning pays and polishes their pin (flag `back_<id>`, counted on the pass); whoever had never
beaten them gets the first pin and its present too. Their daily rematch brings the six from then on.
All of them in a row, each with their star alone, are the last trial of the board (`game/trials.gd`): its list is
the comeback's, its card names no number, and a diploma won when they were six is kept.

Measured with `tools/playthrough.gd -- trials`: fights won of 100 by the bot that thinks, 40 fights a
cell, ordinary teams of five carrying five tortillas and five bocatas, first plan / second plan.

| | Normal, as the story ends (50) | Normal, at 60 | Hard, as the story ends | Hard, at 60 |
|---|---|---|---|---|
| Gabriel | 60 to 100 | 72 to 100 | 22 to 100 | 32 to 100 |
| Bruno | 85 to 100 | 92 to 100 | 35 to 82 | 42 to 100 |
| Emma | 98 to 100 | 98 to 100 | 80 to 100 | 98 to 100 |
| Amaya | 90 to 100 | 75 to 100 | 70 to 100 | 80 to 100 |
| Rubén | 92 to 100 | 95 to 100 | 32 to 100 | 52 to 100 |
| Arturo | 100 | 100 | 72 to 100 | 82 to 100 |
| The six Old Ones, for the same teams | 0 | 80 to 100 | 0 | 38 to 72 |

Each cell is the lowest and the highest of three teams and both plans. On normal they are a fight a
finished team wins. For the team that is weak to a star the comeback is as hard as the Old Ones or
harder: Gabriel's second plan against the team led by Murallón wins 72 of 100 at 60 on normal where the
Old Ones give that team 90, and 32 on hard where they give it 45. As the story ends a team cannot beat
the Old Ones (they stand at 60) and can beat every one of the six.
