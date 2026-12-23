---
name: engine-game
description: Build, test, look at and ship a game in engine/ (Godot): start a new game from the shared core, run its tests, take screenshots upright and sideways, check its icon, export an APK for the owner's phone, and tune its difficulty. Use when working on Summandos or any other game under engine/, or when starting a new one.
---

# Work on an engine game

Background: `engine/README.md` (layout, core classes, rules). Game specifics:
`engine/<game>/OPERATIONS.md` and `DESIGN.md`. Plans: `docs/plans/fake-ad-games*.md`.

## Before writing code

- **Reuse the core first.** Read the class list in `engine/README.md`. Anything a second game
  would want (a crowd, a gate, a menu piece, an effect) goes in
  `engine/core/addons/lillo_core/<area>/` with a test in `engine/core/tests/`, taking colours and
  callbacks as arguments. Never copy core code into a game.
- **Rules in `game/`, drawing in `view/`.** `game/` is plain `RefCounted` scripts, unit tested;
  `view/` builds nodes; `main.gd` only wires them.
- Colours only in `game/palette.gd`, words only in one texts file in `game/` (`game/texts.gd`, English and Spanish; league-cards: `game/pen_texts.gd`, Spanish only).
- **Behaviour lives in `openspec/specs/<game>/`** (shared addon: `engine-core/`). A change to a
  rule updates its spec in the same PR, and each scenario names its GUT test
  (`` `test_a_small_squad_is_overrun` ``); `python3 scripts/check_specs.py` checks the names.

## Loop

```bash
scripts/engine-assets.sh engine/<game>                       # third-party models, once
scripts/godot.sh --headless --path engine/<game> --import   # after adding a class_name script
scripts/engine-test.sh engine/core
scripts/engine-test.sh engine/<game>
scripts/engine-shot.sh engine/<game> /tmp/a.png 2            # upright 540x1170
scripts/engine-shot.sh --landscape engine/<game> /tmp/b.png 2 # sideways
```

- **Look at every screen you touched, both ways round**, before saying it works: Read the PNGs.
  Put several on one board with `scripts/engine_board.py` when comparing.
- Screens that need progress (stars, unlocked levels): `--progress
  engine/<game>/tools/samples/<file>.cfg`. The game runs on a copy of it, so the player's own settings are never opened.
- A run at a given moment: `-- --mode=play --autosteer` and pick the seconds; options per game in
  its `OPERATIONS.md`.
- **No picture?** `engine-shot.sh` fails and prints Godot's errors: almost always a script that
  does not compile (GDScript cannot infer a type from an untyped Array element, say). Read them
  before blaming the screen; the owner's Mac stays awake (KeepAwake).
- **Screen locked** (owner away, rare): Godot draws grey or nothing on the Mac. Use the emulator
  (`scripts/emulator.sh start --headless`, install the APK, `adb exec-out screencap`).
- Difficulty: `scripts/godot.sh --headless --path engine/<game> --script tools/balance.gd` where
  the game has one; early levels should be won by random choices about half the time or more.

## A game set in a real place

When the maps stand for real streets (Lillomon: Coslada and San Fernando), place them from the
street map and draw them from photos, never from memory:

```bash
.venv/bin/python scripts/place_map.py /tmp/town.png "Humedal=Parque del Humedal, Coslada" "Town hall=Ayuntamiento de Coslada"
.venv/bin/python scripts/commons_refs.py /tmp/refs.png "Biblioteca Coslada" "Estación de Coslada Central"
.venv/bin/python scripts/engine_board.py engine/<game> /tmp/board.png --both --common="--lang=es --fresh=1" --shot="--at=casco,9,17"
```

- Read the map first: which place is west or north of which, and what sits between two of them.
  The game's maps join in that order; a place the game invents is named as such.
- Send the marked map to the owner before building: they know the town and correct it.
- A building is drawn from its photos (shape, material, colour), with no logos or letters; the
  photos are a reference and never enter the repo.
- Keep a table of each map against its real place in the game's `OPERATIONS.md`.
- A new map on the route must not let the player skip a trainer or a zone: walk the route in
  shots, not only its exits, and run the game's balance bots again.

## Third-party models

- Only CC0 (or similarly free) packs from the author's official source; pin the file by commit
  URL and SHA-256 in `assets/models/models.txt`, with the animations the game uses in the fourth
  column, then `scripts/engine-assets.sh engine/<game>`.
- After the first import, set `import_script/path="res://addons/lillo_core/dev/keep_animations.gd"`
  in the model's `.glb.import` and commit that file: it drops unused animations (a KayKit model
  shrinks from ~4 MB of animations to one).
- Crowds: `LilloPoseBaker.bake(...)` into a `LilloAnimatedCrowd`; one hero model at most per role
  plays the real animation. Wash textures with the palette so the teams still read.
- Credit the pack on the game's About card (`game/texts.gd`, `credits`).

## Sound

Effects come from `engine/<game>/tools/generate_sounds.py` on the shared synthesiser
`engine/core/tools/lillo_sfx.py`; play them through `LilloAudio` (switches, throttling, button
clicks). Third-party music is CC0 only, credited on the About card like models.

## Icons

```bash
.venv/bin/python engine/<game>/tools/generate_icon.py
.venv/bin/python scripts/engine_icon_preview.py engine/<game> /tmp/icon.png
```

Read the preview: 48 px must still say what the game is; nothing important outside the round
mask; the monochrome layer must read (cut details out rather than lose them). Send it to the owner
before committing a new icon.

## Store listing graphics

The apps' pipeline, fed by the game: `tools/capture_store_screenshots.sh` takes 1080x2424 raws
with `scripts/engine-shot.sh --store`, and 2560x1600 tablet raws with `--tablet` (drawn off-screen, so taller than the Mac's screen; the main
scene calls `LilloCapture.rehost(self)` first), in every locale (`--lang=`), then
`tools/generate_store_assets.py` frames them with headlines on `scripts/store_assets.py` into
`play/src/main/play/listings/`. The foldable set (`capture_store_screenshots.sh --foldables`, one shot
in each shape Play asks for) becomes `store/foldable/<locale>/`, uploaded by hand
(`docs/publishing-on-google-play.md`, §5). Pick moments by reading the level data (gate z, think rows):
the run moves 9 m/s. Keep the frame rate and test-only labels off the pictures.

**Read every card at full size (1080x1920) before showing it.** The phone shrinks to about 60% in
a card, and a downscaled contact sheet hides the problem. Text that read fine in the game turned to
mush in League Cards' first listing: translucent cards let a busy 3D scene run through the text, and
a thick outline on small letters blurs them. Keep panels behind text nearly opaque and keep thick
outlines for titles.

**Web pages: the Mac has Google Chrome.** `"/Applications/Google Chrome.app/Contents/MacOS/Google
Chrome" --headless=new --hide-scrollbars --window-size=600,1000 --screenshot=<png> <url>`
screenshots a page served by `python3 -m http.server`. Below about 500 px wide, headless Chrome lays
the page out wider than the window and crops the right side, so a narrow shot looks cut off when the
page is fine. `rtk` can drop `ls /Applications` output: use `mdfind` or `rtk proxy ls` before
concluding a browser is missing.

## Smoke test before an upload

```bash
scripts/emulator.sh start --headless
engine/summandos/tools/smoke_test.sh          # exports the release APK, plays it, PASSED/FAILED
```

The tests and the editor never run the exported build: the smoke test is what catches a script
error or a resource the export or the slim engine left out (it fails on any Godot error in
logcat, a crash or the process gone). Taps go by screen fractions on the Pixel_9_API_37 AVD;
when a screen moves, update them from its screenshots in `build/smoke-test/<game>/`. Add a line
to `release-notes.md` and `play/src/main/play/release-notes/<locale>/default.txt` with each version.

## Release

Bump `version/code` and `version/name` in `export_presets.cfg`, merge, smoke test, then upload from
master on the Mac with `scripts/engine-release.sh engine/<game>` (`--listing`, `--draft`,
`--dry-run`), which uploads to internal testing only. It refuses uncommitted changes in the game or
`engine/core`, an upload from anything but `origin/master` and a game whose slim engine is not built;
`--dry-run` builds and checks the bundle from any clean branch. Production is always the Release workflow's
promote, which waits for the owner's approval as for every app, even when the owner asked for
production: League Cards 2.0 once went straight to production from the Mac and skipped that gate.
Promote and listing-only runs go through the Release workflow (`-f app=<game> -f action=promote|listing`); its `upload` refuses an engine game, whose
bundle carries bought models that never leave the Mac. Steps: the game's `OPERATIONS.md` → Release.

## A build for the owner's phone

```bash
scripts/engine-export.sh --arm64 engine/<game> /tmp/<game>.apk
```

About 25 MB with arm64 only (a game with an Android export plugin, such as Putt Dash with its
/g/ link, builds through Gradle and stores the engine uncompressed: about 55 MB, over the file
limit, so send the link to the internal track instead) (the full APK with x86_64 is twice that and over the 30 MB file
limit); send it with SendUserFile. It is signed with Godot's debug key: the owner may need to
uninstall a build signed otherwise.

## Starting a new game

The files and registrations are listed in `docs/adding-a-new-app.md` ("Godot engine game",
"Registrations"); read `engine/minigolf/` for each one. Steps:

1. Plan in `docs/plans/`, competitors studied as for an app (the `new-android-app` skill's study
   step), package `com.jorgelillo.<englishname>`.
2. The layout in `engine/README.md` ("A game's layout"): `project.godot` (sensor orientation,
   720x720 base, `canvas_items` + `expand`, mobile renderer, ETC2/ASTC on), `export_presets.cfg`
   with the package and `version/code=1`, the `addons/lillo_core` symlink,
   `tests/test_core_link.gd`. CI's Engine workflow finds the project by its `project.godot`.
3. README, DESIGN, OPERATIONS and `release-notes.md` from the start; its capabilities in
   `openspec/specs/<game>/`.
4. The thin `play/` module (`play/build.gradle.kts` on `jorgelillo.engine.play`, which reads the
   package and version from `export_presets.cfg`; `play/.gdignore`; listings and release notes
   under `play/src/main/play/`); the upload key with `scripts/new-upload-key.sh <game>`
   (`engine/<game>/keystore.properties`, on the Mac only).
5. `engine-profile.py` for the slim engine (the `slim-engine` skill) and `tools/smoke_test.sh` on
   `scripts/smoke_lib.sh` (it runs the exported release APK by screen position).
6. The registrations: `python3 scripts/check_registrations.py` names each one still missing.
   Then the privacy page in `jorgelillo7.github.io`.

## Pitfalls already met

- `Preload file ... has no resource loaders`: a new font or image was never imported; run the
  import line above.
- `Identifier "LilloX" not declared`: the class cache is stale; same fix.
- Containers set children's position and size, not scale: `LilloFx.pop_in` and `squishy` are
  safe on grid tiles and buttons.
- A model still shows a T-pose or lacks an animation after editing `models.txt`: Godot did not
  reimport it. Delete `engine/<game>/.godot/imported/<Model>.glb-*` and import again.
- A Label3D left in world space falls behind a moving squad: parent rising text to something
  that moves with it (`LilloFx.rising_text(count_label, …)`).
- The camera looks down +z, so screen-right is world −x: go through `world_x()`.
