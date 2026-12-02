# Putt Dash: operations

Shared engine commands and setup: [engine/README.md](../README.md). Run from the repo root.

```bash
scripts/engine-test.sh engine/minigolf                      # tests (GUT, headless)
engine/minigolf/tools/smoke_test.sh                         # release APK played on the emulator (before an upload)
scripts/godot.sh --path engine/minigolf                     # open in the editor
scripts/godot.sh --path engine/minigolf --print-fps --disable-vsync -- --mode=stress   # performance test: the biggest hole, eight ghosts, the reference shots; prints the frame time every 120 frames
scripts/godot.sh --headless --path engine/minigolf --script res://tools/solve.gd -- all   # reference runs and medal times (or one hole id)
.venv/bin/python engine/minigolf/tools/generate_sounds.py   # regenerate effects and music
.venv/bin/python engine/minigolf/tools/generate_icon.py     # regenerate the launcher icons
.venv/bin/python scripts/engine_icon_preview.py engine/minigolf /tmp/icon.png  # check them
scripts/engine-template.sh engine/minigolf                  # slim engine (6 min, once per profile change)
scripts/engine-export.sh --arm64 engine/minigolf            # APK for a phone (export/, debug key)
```

## Holes

A hole is data in `game/courses.gd` (the text form is explained at the top of `game/hole.gd`).
After changing one, find its reference run and medal times and paste them in:

```bash
scripts/godot.sh --headless --path engine/minigolf --script res://tools/solve.gd -- coast-4
```

The solver keeps only runs that still hole out when every shot is nudged, so a hole whose only
runs are knife-edge is reported as unsolved: make it more forgiving rather than the test looser.

## Screenshots

`scripts/engine-shot.sh` (`--landscape` sideways, `--store` 1080x2424, `--tablet` 2560x1600):

```bash
scripts/engine-shot.sh engine/minigolf menu.png 3 -- --menu
scripts/engine-shot.sh engine/minigolf hole.png 3 -- --hole=meadow-6 --aim=-80,0.6
scripts/engine-shot.sh engine/minigolf run.png 5 -- --hole=coast-5 --autoplay
scripts/engine-shot.sh engine/minigolf table.png 4 -- --demo --table
```

Game options after `--`: `--hole=<id>` plays a hole (`--stroll` without the clock), `--autoplay`
plays its reference shots, `--aim=<angle>,<power>` shows the aim line, `--daily` today's round,
`--demo` puts four made-up friends in today's table (written to the save: use it with
`engine-shot.sh`, which restores the player's own afterwards), `--menu`, `--courses`,
`--map=<course>`, `--party`, `--table`, `--settings`, `--help-card`, `--about`, `--profile`,
`--hole-result`, `--round-result`, `--mode=stress`, `--look=day|dusk`, `--lang=es|en`.
