# Lillomon: operations

A beta sent as an APK, not on Google Play. Commands run from the repo root.

## Test, look, build

```bash
scripts/engine-test.sh engine/lillomon                       # GUT: rules, maps, tiles and the story through main.gd
scripts/engine-shot.sh [--landscape] engine/lillomon /tmp/a.png 3 -- --lang=es --fresh --at=casco,12,9 --screen=team
scripts/engine-export.sh --arm64 engine/lillomon /tmp/lillomon.apk   # signed with Godot's debug key
```

Screens also include `difficulty`; on `--screen=leader`, `--strike=<element>,<flight>,<mark>[,foe]`
freezes an attack (both 0 to 1) `--evolve=1` grows the creature that is out and `--nearly=1` leaves it one point from its next level. `--state=<state>` starts the fight with both creatures in that state, and `--team=a,b,c` on the team screen fills the party. `--screen=techniques --of=<species> --level=N` opens the picker of any creature. A switch with no
value other than `--fresh` is written `--name=1`.

Options after `--`: `--lang=es|en`, `--fresh` (ignore the saved game), `--at=<map>,<x>,<y>`,
`--starter=<species>`, `--level=<n>` and `--screen=<name>`. Screens: `battle`, `wild` (`--foe=`,
`--known`), `rematch`, `leader` (`--foes=<species>:<level>,…`, `--foe-hp=<n>`, `--play=<choice>`
plays one turn), `offer`, `dialog`, `team`, `summary`, `techniques`, `box`, `bag`, `bestiary`,
`entry` (`--entry=<species>`), `shop`, `pass`, `board`, `demo`.

## Before sending a build

1. `scripts/engine-test.sh engine/lillomon`.
2. `scripts/emulator.sh start --headless`, then `engine/lillomon/tools/smoke_test.sh`: the exported
   APK installed clean, the opening played to the first fight, the team screen closed with back,
   the game killed and continued, then turned sideways. Read its screenshots in
   `build/smoke-test/lillomon/`: a tap that misses still passes. `scripts/emulator.sh stop` after.
3. Bump `version/code` and `version/name` in `export_presets.cfg` and `config/version` in
   `project.godot` (the closing screen and the feedback message show it), and add a row to
   `release-notes.md`.

Right after the emulator boots another app can take the screen from a game started by hand; the
smoke test checks the game is in front.

## Balance

```bash
scripts/godot.sh --headless --path engine/lillomon --script tools/playthrough.gd
```

A bot plays the demo's route under the real rules (wild levels, treats, the vet's fee, prizes) for
each starter and difficulty, and prints wild fights, lost fights, coins and levels at each gate.
On normal it reaches the stamp after about ten wild fights and one to three lost fights; on tough,
about twenty-five wild fights. Run it after changing a team, a reward or a price.

## Maps and art

- The `MAPS` block of `game/maps.gd` is generated: edit its generator, not the block.
- Tiles, people, marks, the icon and sounds: `tools/generate_*.py` (`.venv/bin/python`).
- Creatures, portraits, buildings, backdrops and the cover: `tools/art/*.py`, drawn by Gemini and
  billed per image. A prompt never names an existing character; every new creature is checked by
  eye against the known ones of the genre before it is kept.

## Saved games

`game/save.gd` writes version 5. Older saves load: a missing difficulty is normal, an item's
former name is mapped (`LillomonItems.FORMER`), and a creature with no chosen techniques uses its
usual ones. `test_a_saved_game_of_the_last_beta_still_loads` pins it.

## Slim engine

`engine-profile.py` leaves out of Godot what the game does not use (Summandos' set): the arm64
APK is 21 MB instead of 30. `scripts/engine-template.sh engine/lillomon` builds the template
(`export/template-release.apk`, git-ignored) when the profile or Godot's version changes, and
`scripts/engine-export.sh` uses it by itself. Run the smoke test after any rebuild: what the
profile removes only fails on the phone.
