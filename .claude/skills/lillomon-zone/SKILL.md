---
name: lillomon-zone
description: Add or redraw places of Lillomon so that somebody who lives there recognises them from one screen, with research of the real place, building, the check of how all zones fit, the whole-game checks and the two reviews before a release. Use when a new town or road is added, when maps are compared with the real ground, or before a Lillomon release that changes maps.
---

# A zone of Lillomon, from the real place to the release

Read `engine/lillomon/README.md` and `OPERATIONS.md` ("The real places") first. The bar is the
owner's: each place is identified at a glance, without its sign; nothing looks empty; no mistakes.

One zone is a town with its roads, three to six maps. With several zones, one agent per zone does
the research at the same time; building goes two or three at a time (8 GB: one Godot per agent, no
emulator while they work). The owner's rule for long subagents holds: push after each step, a
progress file, reports in parts.

## 1. Research (read only, one report per zone)

- The real layout from OpenStreetMap (`scripts/place_map.py`; Overpass and Nominatim, one request every
  5 seconds, no personal data), Wikipedia, tourism and town hall pages, photos (`scripts/commons_refs.py`).
  Google Maps does not read by script.
- Per map: **errors** with their source (compass side, order, neighbours, names; distance is free);
  the **two to five landmarks** that make it recognisable, each with footprint in tiles, silhouette,
  hex colours and the three details that identify it; a **new layout** only where the present one is
  wrong or anonymous; and **life**: every 15 x 20 tiles with nothing in them and what is really there,
  trainers, signs worth reading.
- Ranked must, should, nice. What could not be verified is marked.
- Then one agent reads all the reports together: exits both ways, rivers, roads and stations in one
  order. Where it disagrees with a zone report, it wins.

Out: brands, chains, clubs, coats of arms, cemeteries, prisons, private homes, real people's likeness,
the mark of any transport service (the train is the invented Lejanías). It is a children's game: no
alcohol, tobacco, betting. Nothing in the repo says that a character is somebody real.

## 2. Build (one worktree, one branch, one pull request per zone)

- Landmarks are pictures drawn by Python, in `tools/generate_<zone>.py`, with the helpers of
  `tools/kit.py`; what several towns share goes in `generate_street.py`. No paid art without the owner's
  yes. A flat geometric drawing beside the others is drawn again: Parque Europa and Torrejón are the reference.
- Gates, bridges and monuments are the map's `over` list; streets instead of woods come from
  `LillomonTown.MAPS`; each map has `tune`, `scene`, `town` and its `map_<id>` name in both languages.
- Where two places touch in the game and not in reality, a short map of what lies between, with its
  own identity, a fight and a find.
- New trainers are optional and pay little (`pays`), but each gives something. The leaders' win rate
  stays within 8 points (`tools/playthrough.gd -- duel`).
- What moves people by coordinates follows the change: `story/`, stations, `playthrough.gd`,
  `staging.gd`, the store capture. Trainers, finds and obstacles keep their ids.
- Look at each map whole and in three phone screens, both ways round, and ask which place it is.
- Every zone changes the trainer count in `tests/test_rules.gd`: rebase, set it to what the maps hold,
  run the suite again.

## 3. Checks of the whole game

From the repo root, `G="scripts/godot.sh --path engine/lillomon"`:

| Check | Command |
|---|---|
| Every map drawn whole, to look at | `$G --script tools/draw_maps.gd -- OUT_DIR 12 2 all` (hour, tiles of edge, maps) |
| No old saved game wakes shut in | `git show lillomon/v<N>:engine/lillomon/game/maps.gd > OLD.gd`, then `$G --headless --script tools/old_saves.gd -- OLD.gd` |
| The road can be played from the door to the ninth stamp, following only the goal's mark | `$G --headless --script tools/player/road.gd -- --out=DIR --tag=road` |
| The fair, the Last Stage and the ending, closed half way | `$G --headless --script tools/player/ending.gd -- --out=DIR --tag=ending --from=DIR/saves/road_9.cfg` |
| Fights end and keep their rules | `$G --headless --script tools/fuzz_battle.gd -- 700 1` |
| Balance | `$G --headless --script tools/playthrough.gd -- duel` |

`player/bot.gd` plays the scene the player sees; a run of your own extends it and fills `play()`. Its log
(`DIR/logs/<tag>.log`) marks trouble with `!!!`: "no way from" before an obstacle it then opens is
normal, "SOFTLOCK", "STALLED" and "gave up" are not. DIR is an absolute path.

## 4. Two reviews, then the release

Two reviewers one after the other, the second on what the first's fixes left: one reads the rules, the
maps and the texts; the other plays with the bot, on every screen shape and in English. Check a
reviewer's claim in the running game before acting on it.

The release is the `release-android-app` skill and the game's `OPERATIONS.md`: smoke test on the
emulator with its pictures looked at, internal, then open testing **with the owner's yes for that
version**; never production without theirs.

Merge each pull request with `scripts/merge_checked.sh <PR>`: only the head GitHub checked, with
every check green, the engine tests among them.

## 5. The page

The game's page (jorgelillo7.github.io, `lillomon/`) shows the maps. `tools/site_maps.py` draws every picture
of it at every width and at full size; its header has the commands. A new town also needs its stretch in
`REG`, its place in `SPALL`, its name in `TOWN`, and its text in both pages.
