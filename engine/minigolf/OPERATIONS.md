# Putt Dash: operations

Shared engine commands and setup: [engine/OPERATIONS.md](../OPERATIONS.md). Run from the repo root.

```bash
scripts/engine-test.sh engine/minigolf                      # tests (GUT, headless)
engine/minigolf/tools/smoke_test.sh                         # release APK played on the emulator (before an upload)
scripts/godot.sh --path engine/minigolf                     # open in the editor
scripts/godot.sh --path engine/minigolf --print-fps --disable-vsync -- --mode=stress   # performance test: the biggest hole, eight ghosts, the reference shots; prints the frame time every 120 frames
scripts/godot.sh --headless --path engine/minigolf --script res://tools/solve.gd -- all   # reference runs and medal times (or one hole id)
scripts/godot.sh --headless --path engine/minigolf --script res://tools/frame_points.gd     # ball places at tee, midway and a short putt for every hole (shots with --ball=x,z --ball-from=x,z)
.venv/bin/python engine/minigolf/tools/generate_sounds.py   # regenerate effects and music
/Applications/Blender.app/Contents/MacOS/Blender -b -P engine/minigolf/tools/blender/landmarks.py -- [name ...]   # rebuild the landmark glbs, then --import
/Applications/Blender.app/Contents/MacOS/Blender -b -P engine/minigolf/tools/blender/preview.py -- /tmp/pv engine/minigolf/assets/landmarks/*.glb   # renders to check them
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

Each hole's `par` is one more than its reference run's shots. Hole in one's ladder
(`MinigolfCourses.ACE_LADDER`) comes from how forgiving each one-shot hole is; after changing a
hole or the ball, measure again and keep the ladder to holes with room (about 1° and 0.1 of power,
or a window that reaches full power):

```bash
scripts/godot.sh --headless --path engine/minigolf --script res://tools/ace_window.gd
```

## Screenshots

`scripts/engine-shot.sh` (`--landscape` sideways, `--store` 1080x2424, `--tablet` 2560x1600):

```bash
scripts/engine-shot.sh engine/minigolf menu.png 3 -- --menu
scripts/engine-shot.sh engine/minigolf hole.png 3 -- --hole=meadow-6 --aim=-80,0.6
scripts/engine-shot.sh engine/minigolf run.png 5 -- --hole=coast-5 --autoplay
scripts/engine-shot.sh engine/minigolf table.png 4 -- --demo --table
```

Game options after `--`: `--hole=<id>` plays a hole, `--autoplay`
plays its reference shots, `--aim=<angle>,<power>` shows the aim line, `--daily` today's round,
`--aim-pull=<0..1>` how far the camera pulls out for it (the store shot uses 0, the close chase), `--demo` puts four made-up friends in today's table (written to the save: use it with
`engine-shot.sh`, which restores the player's own afterwards), `--menu`, `--courses`,
`--map=<course>`, `--normal` (Normal's round), `--normal-card` (a finished round's scorecard), `--ace`
(Hole in one), `--ace-result` (a run ended on its fourth hole), `--party`, `--table`, `--settings`, `--help-card`, `--about`, `--profile`,
`--hole-result`, `--round-result`, `--party-card` (a local-play scorecard half played; with `--strokes`, a finished one without the clock and a tie on top), `--challenge` (a demo friend's challenge card; `--challenge-play` plays it, `--challenge-result` shows its end, `--lost` the losing one), `--race-check` (an autoplayed round shared and pasted back, printing the table), `--ball=<x>,<z>` and `--ball-from=<x>,<z>` (the resting ball and where the camera comes from), `--no-name` (with `--profile`), `--mode=stress`, `--look=day|dusk`, `--lang=es|en`.
`--twist=none|mirrored|icy|small_cup|night` sets today's twist (with `--hole=<id>`, that hole
alone as today's round on it), `--round-intro` shows the round's card before it starts (`--daily`
skips it), `--locker` the ball, trail and flag picker, `--unlocked` the "New!" card a new trail gets. `--progress
engine/minigolf/tools/samples/cosmetics.cfg` (an `engine-shot.sh` option, before the project)
loads a player with every course medalled and some cosmetics earned, for the locker and table.

## Store listing

```bash
engine/minigolf/tools/capture_store_screenshots.sh          # store/raw[-tablet]/<locale>/ (8 each) and the foldable set
engine/minigolf/tools/capture_store_screenshots.sh --foldables   # only store/raw-foldable/<locale>/ (3)
.venv/bin/python engine/minigolf/tools/generate_store_assets.py   # play/src/main/play/listings/, and store/foldable/<locale>/ to upload by hand
.venv/bin/python engine/minigolf/tools/art/illustrations.py [icon-art|feature-art]   # Gemini, billed per image
```

## Play Console answers

| Section | Answer |
|---|---|
| Package name | `com.jorgelillo.minigolf` (version and versionCode in `export_presets.cfg`) |
| App or game | Game · category **Sports** (or Casual) · Free · default language Spanish (Spain) |
| Privacy policy | `https://jorgelillo7.github.io/privacy/minigolf/` (linked from About; the page lives in that repo) |
| App access | All functionality is available without special access |
| Ads | No |
| Content rating | IARC questionnaire, category **Game**: no violence, fear, sex, language, drugs or gambling; no purchases; users can't chat; results are shared only by the player sending a message through Android's share sheet (or the clipboard) to their own chat app (no in-app sharing of user content to others through a service); no location. Expected PEGI 3 / ESRB Everyone |
| Target audience | 13+ as the other games (under-13s bring in the Families policy) |
| Data safety | **No data collected, no data shared.** No internet permission; the only permission is vibration. A result or challenge code holds a name the player types and goes out only through the share sheet (or the clipboard) to the app the player picks; the game sends nothing itself. `https://jorgelillo7.github.io/g/#<code>` and `puttdash://g/<code>` links are read like a paste |
| Advertising ID | No |

## Release

**First release, as for Summandos** (OPERATIONS of `engine/summandos`, "Release"): the owner runs
`scripts/new-upload-key.sh minigolf`, creates the app "¿Hoyo en uno?" with package
`com.jorgelillo.minigolf` in Play Console and answers the forms above; then a signed bundle
(`scripts/engine-export.sh --aab engine/minigolf`, `scripts/verify-bundle.sh`), the smoke test on
the same build, the listing with `./gradlew :engine:minigolf:play:publishReleaseListing` (graphics
moved aside the first time) and the bundle as a production draft. The game has no bought models,
so nothing in it has to stay on the Mac. Later releases: bump `version/code` and `version/name` in
`export_presets.cfg` (and `config/version` in `project.godot`), rewrite the release notes, add a
row to `release-notes.md`, merge, smoke test, `scripts/engine-release.sh engine/minigolf`, then
promote with the Release workflow (`-f app=minigolf -f action=promote`), which waits for the
owner's approval.

Upload key (created 2 Dec 2026 with `scripts/new-upload-key.sh`, see [docs/signing.md](../../docs/signing.md)):

| | |
|---|---|
| File | `~/Projects/documentation/keys/minigolf/upload-minigolf.jks` (+ Google Drive backup) |
| Alias | `upload` |
| Serial | `c79b03d83e308606` (valid until Apr 2054) |
| SHA-1 | `3A:77:9C:E2:D0:67:20:6E:3C:E0:AF:A7:22:33:F3:4F:FB:A7:5C:B2` |
| SHA-256 | `34:74:C1:9A:8A:F0:D6:5E:2D:35:D7:42:C0:84:AA:A5:90:8F:16:05:57:2C:B0:9D:1E:EB:48:22:24:3E:28:04` |
