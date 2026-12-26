# Lillomon: the back room of the lemonade stall

Status: built on `feat/lillomon-back-room`, not released. Behaviour is in
[`openspec/specs/lillomon/story/spec.md`](../../openspec/specs/lillomon/story/spec.md)
("The back room of the stall"); this note keeps the reasons and the figures.

## What it is

Once the deals have ended in a lemonade stall, the free glass a day stays, and after it the one
who deals offers, once a day, a fight of one against one behind the stall. The player puts up
creatures, he puts up a rare one, and his fights on a sugar rush: it has had the special
lemonade of the house, and he says it is only lemonade.

Before a version with it is uploaded the content-rating questionnaire has to be answered again
(`engine/lillomon/OPERATIONS.md`): a creature is put up on the result of a fight.

## Decisions

- **Nothing is lost by accident.** Every question that can cost a creature waits on the no.
  What is lost stays with him, whole, until it is won back in a fight where nothing is put up.
  The only way to lose a creature for good is to win that fight and then choose his rare one
  over one's own, which is asked twice.
- **Taking his closes the matter.** If he went on keeping them, the fight to have them back
  would be a free try at a rare one every day.
- **His offer does not change while he keeps something**, so nobody waits days for a better one.
- **What can be put up is derived, not listed**: `LillomonBackRoom.met_wild` reads every map's
  grass, night, rare one and water, and takes the whole line of each. One of a kind,
  legendaries, Old Ones, the starters' lines and whatever a person of the maps brings or offers
  are out. It goes by species: a creature given by somebody whose species also lives wild can
  be put up.
- **Rarity is derived too**: `commonness` adds up each line's appearances in those lists, an
  appearance at night, as a rare one or in the water counting for less (`WEIGHTS`). The third of
  the lines that comes up least is rare, the third that comes up most is common.
- **A common one is worth a third**: three common ones go together, so nobody puts up the first
  bird of the grass for a rare one. Only those two cases exist.
- **The guards work on the whole group**: the team keeps somebody able to fight, and somebody
  of team and box can still open each obstacle closed in a place already reached.
- **The rush is the only cheat and it is said**: the fight opens with it in words and his box
  carries a "Subidón" chip beside the usual chips of raised figures. It lasts the whole fight.
  There is no crash and no second sip.
- **No pairing he wins however it is played**: `standing` counts the hits each needs with its
  hardest technique; he offers only what stands between one hit behind and one ahead for the
  player (`HARDEST`, `EASIEST`; one hit lower between creatures at their highest strength, whose
  fights are longer, `LONGER`), and of those the ones that stand worst. With nothing in that
  band he says he has nothing for that creature and the player chooses another.
- **What he shows is what is won**: the question names his creature in the form and at the level
  it fights, and it joins exactly so, temperament included. Of a rare line he brings the form
  nearest in build to the player's creature, whatever level it grows at. A low creature put up
  wins a low one. In the fight to have them back it joins at the level of that fight.
- **His creature is settled with the offer**: species, form and temperament come from the day and
  the player's creature, and while he keeps something they are in the save.
- **One and many**: every line said of what he keeps has a form for one and one for several
  (`_varios`).
- **There is no tie**: `LillomonBattle._least` keeps whoever decides a fight on its feet, so two
  creatures never fall in the same turn, and the fight has no turn limit.
- **Closing the game during the fight** leaves it as before, the day unspent, as every fight
  does. The same pairing can then be tried again that day.

## Left as it is, and worth knowing

- The fight to have them back uses the band of the first one: a creature that would stand over
  it is dimmed ("Contra ese iría sobrado"), one that would stand under it too, and with nobody
  inside it the nearest one fights, so what he keeps can be fought for on any day. Without the
  band a bot sending its best of five won 65 to 78 of 100 at level 25; the "Back" columns are
  with it.
- A single pairing can still be one a bot never wins in eight fights; the band keeps him at most
  one hit ahead (two at the highest strength), not every pairing winnable.

## Where thinking pays

The fight system is even on purpose: bracing or resting through a raised attack gives back
about what it costs, and the bots confirm it (a bot that braces first wins no more than one that
only hits). What a careful player has is the choice: the rare one he puts up depends on the
creature chosen and is shown before the last question, so looking at what he puts up against
each of one's own and taking the best pairing is where the fight is won.

## Figures

`tools/playthrough.gd -- backroom [fights] [teams]`: teams of five ordinary creatures at each
level. "First" puts up the first he has something for and only hits; "careful" looks at all five
and takes the fight that stands best; the third column is the careful one's fights in which its
creature has the better element. Fights won of 100.

| Level | Difficulty | First | Careful | Careful, better element (fights) | Back: first let in | Back: best let in | Creatures he has nothing for, of 100 |
|---|---|---|---|---|---|---|---|
| 12 | easy | 31 | 55 | 53 (32) | 24 | 48 | 0 |
| 12 | normal | 21 | 42 | 47 (32) | 12 | 24 | 0 |
| 12 | hard | 5 | 16 | 9 (32) | 5 | 8 | 0 |
| 25 | easy | 39 | 51 | 53 (88) | 30 | 53 | 9 |
| 25 | normal | 25 | 29 | 26 (88) | 18 | 41 | 9 |
| 25 | hard | 14 | 22 | 28 (88) | 11 | 32 | 9 |
| 40 | easy | 29 | 50 | 62 (152) | 25 | 38 | 4 |
| 40 | normal | 18 | 30 | 40 (152) | 21 | 28 | 4 |
| 40 | hard | 21 | 34 | 42 (152) | 18 | 16 | 4 |

30 teams of five and 8 fights a pairing: 240 fights a cell for the first two columns. Single pairings still come out at 0 of 8 for a bot.

The aim was about 10-15 for the first, 35-40 for the careful one and 50-60 with the better
element: on normal the first is a little over it, the careful one near it at level 12 and under it above,
and the third is short of it. The rush raises speed two stages and attack one, two from the level at which
creatures hit at their highest strength (`LillomonBattle.RUSH`, `RUSH_AT_TOP`).
