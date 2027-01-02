---
name: lillomon-top
description: The X strongest lillomon, measured, as a table and a phone-width picture, and the best team of five a game can hold. Use when the owner asks for a top, a tier list, the strongest creatures or the strongest team of Lillomon.
---

# The strongest lillomon

One script does it, with the game's real rules and nothing written by hand:

```bash
.venv/bin/python engine/lillomon/tools/top.py [how many] [--team] [--level 60] [--quick] [--lang es|en] [--out DIR]
```

- `how many` (6): the places in the list and the picture.
- `--team`: also climbs to the best five under the game's rules (one starter's line, one form of the
  mascot, no creature twice) and draws them.
- `--level` (60): the level everybody plays at.
- `--quick`: fewer fights, about a minute; the default takes about three, and `--team` two to ten more.
- `--lang` (es): the words in the picture and the table.
- `--out`: where the table (`top.txt`) and the pictures (`top.png`, `team.png`) go. Without it, a new
  temporary folder, whose path is printed. It writes nowhere else.

The repo's `.venv` Python has Pillow; with another Python the table still comes out and the picture is
skipped, and the script says so.

## What it measures

- **Duels**: every creature a finished game can field (last forms that grew from another, the
  legendaries that can be caught, the ones of one form that somebody hands over, as `LillomonAlbum.given()` lists them) against every other, one against one,
  the bot that thinks against the game's own foe on normal. The figure is fights won of 100.
- **In a team**: random teams of five against the six Old Ones on hard, healed every three as the game
  does. The figure is how many more visits of 100 the teams with that creature win than the average.
- The list is ordered by the sum of both places. The line under each creature is its data: legendary
  or not, its don, its highest figure.

Both come from `tools/playthrough.gd` (`rank`, `teams`, `climb`), so a change to a creature shows in
the next run with no other step, and a new creature is measured as soon as it is in the bestiary.

The picture with every creature, not only the strongest, is `tools/sheet.py`, in the skill `lillomon-cards`.

## Before running

- One Godot process at a time on this Mac: do not run it beside the tests or another measure.
- A new creature or class needs `scripts/godot.sh --headless --path engine/lillomon --import` first.

## Reading the result

- A creature far above the rest in both columns is too strong: that is how Pretorión was found
  (`docs/plans/lillomon-strategy.md`, "How strong a grown creature is").
- The quick run is rough: places near each other swap between runs. Say so when showing it.
- Send the owner the picture and the first lines of the table, in Spanish.
