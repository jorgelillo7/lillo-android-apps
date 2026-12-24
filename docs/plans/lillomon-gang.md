# Lillomon: the gang (five trainers of a leader's grade)

Five young trainers stand in the first towns. Each fights as a stamp leader does and gives no
stamp. They are invented characters with first names only. They come back, much stronger, in the
after-game expansion (Guadalajara province): that return is not built, and is listed in
`PENDING.md`.

## Who, where, and with what

| Trainer | Town, place | Look | Element and plan | Star creature now | Star in the expansion |
|---|---|---|---|---|---|
| Gabriel | Coslada, the fountain of the Puerto | the smallest: yellow raincoat with its hood up, blue wellies, a red bucket | Water: soaks with Rociada, then hits what is soaked; Cangrillo walls with Guardia | Cangrillo line | Acequión |
| Bruno | Coslada, the square of the Casco | green cap worn backwards, padded vest, a backpack of stones, one in his hand | Rock: marks first with Fichar, then Pedrada; two walls with Guardia | Lagarroca line | Murallón |
| Emma | Coslada, the coloured floor of Valleaguado | yellow beanie, round glasses, teal dungarees, a handheld console | Lightning: goes first (Soplido), stuns (Calambre), marks (Fichar), raises attack (Coraje) | Chispín line | Relampardal |
| Amaya | San Fernando, the square of the Real Sitio | the eldest: long braid, white headphones, lilac jacket, a long sky-blue scarf | Wind: lowers defence (Ventolera) and attack (Farol), then sweeps with Coraje | Cigüín line | Campanaria |
| Rubén | San Fernando, the square of the Real Sitio | red hoodie with the hood up, a football under his arm | Fire: burns (Fogata), bluffs with Farol so nothing hits hard, a Tortillín that slows | Chivasco line | Hornazo |

Each star is one of the six first creatures the game has had (the three given today and the three
of earlier versions); nobody shares one, so no town repeats a line. The sixth, Cardillo, is free
for a later trainer.

The three of Coslada know each other (stones, puddles and numbers), and so do the two of San
Fernando (Rubén means to beat Amaya; he has meant to since March).

## Rules

- Key `grade` on the map's npc. The team is written at the first leader's level and grows with the
  stamps held: its strongest stands `GRADE_OVER` (0 today) over the leader of the moment
  (`Game.challenge_team`). A third element in a team member is the techniques planned for it
  (`Game.with_plan`).
- The fight is a leader's for the rules (changes creature, eats, works on the figures) and for the
  music; the backdrop is the street's.
- A warning comes before the question. A loss leaves the game where it stood, healed, with nothing
  taken. A win pays coins, a thing and a pin counted on the pass. They join the daily rematches
  with a line of their own.

## Measured

Filled from `tools/playthrough.gd -- grade` (see the PR): fights won of 100 by each bot against the
first leader and against each of the five, with the team a game has when it reaches her.

## The expansion (not built)

They return in the after-game expansion with teams of six, their star in its last form with its
own technique, and a second plan each. Nothing of it is in the game yet.
