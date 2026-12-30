---
name: lillomon-cards
description: A card for each child and each friend of Lillomon, with their picture, their teams, their title and a line of theirs, the check that no two children carry the same creature, and one picture with every lillomon in the order of the bestiary. Use when the owner asks for the children, the friends, their teams or their cards, for a picture of all the lillomon, or after a team, a trainer or a title changes.
---

# Cards of the children and the friends, and the sheet of every lillomon

```bash
.venv/bin/python engine/lillomon/tools/cards.py [who ...] [--game DIR] [--out DIR] [--shared]
```

- `who`: ids of `PEOPLE` in the script (`arturo`, `javi`, `primos`…). None: all, and two sheets,
  `children.png` and `friends.png`.
- `--game`: the `engine/lillomon` of another checkout, for a team that is not merged yet.
- `--out`: where the PNGs go. Without it, a new temporary folder, whose path is printed.
- `--shared`: no picture; lists each creature two children carry in the same set of teams
  (`maps` the first time, `back` after the Lillostela, `jousts` in Hita) and exits 1 when there is any.

It takes seconds and starts no Godot.

## What comes from the game and what is written in the script

Teams, levels, names, elements, the children's titles and their colours are read from the game's files.
The line under each title is taken from `texts.gd` and the script stops if that person no longer says
it. The friends' titles, their notes and the pictures beside them are written in `PEOPLE`.

## When somebody new comes, or a friend gets a team

- Add the entry to `PEOPLE` and the id to `CHILDREN` or `FRIENDS`. A child needs only `name` and `says`,
  once they have a first team, a comeback and a place in the Jousts.
- A friend's team is a row: `[heading, set, id, size]`, with the set `maps`, `match` or `house` (see
  `Game.team`). Four creatures fit at 192, six at 128.
- First names only, and nothing that tells who anybody is outside the game.

## Every lillomon in one picture

```bash
.venv/bin/python engine/lillomon/tools/sheet.py [--hide] [--lang es|en] [--game DIR] [--out DIR]
```

Seven abreast, in the order of the pages, with a dot per element. Nothing is written in the script: a new
creature is in it as soon as it is in the bestiary. For somebody still playing use `--hide`: the Old
Ones and the legendaries are shapes without a name.

## Showing them

Look at the pictures before sending them. Send the owner one picture a person, in Spanish; the sheets
are for looking at them all at once.
