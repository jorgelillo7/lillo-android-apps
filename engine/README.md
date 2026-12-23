# engine/

Games built on a game engine (Godot today) instead of Kotlin and Compose: Summandos,
El Gran Llorón ("¿Quién llora esta jornada?", League Cards 3.0: penalties with cards),
Putt Dash ("¿Hoyo en uno?", a minigolf race; its ball is our own simulation, not the
engine's physics) and Lillomon (a monster-taming RPG, in open testing).
Games written in Compose, such as `whos-lying` or `slipper`, stay in `apps/`: this folder is
about the tool, not the genre. Plans: [docs/plans/fake-ad-games.md](../docs/plans/fake-ad-games.md) and
[the technology study](../docs/plans/fake-ad-games-tech.md). Working on a game: the
[`engine-game`](../.claude/skills/engine-game/SKILL.md) skill.

```
engine/
  core/                       Godot project holding the shared addon and its tests
    addons/lillo_core/
      crowd/                  LilloFormation (where each member of a crowd stands, or a mob),
                              LilloCrowdView (hundreds of copies of a mesh in one draw call),
                              LilloFigure (cartoon characters, monsters, streaks; toon material),
                              LilloPoseBaker (an animated model as a few still, simplified
                              poses) and LilloAnimatedCrowd (a crowd stepping through them)
      maths/                  LilloGate (a maths gate), LilloMathPuzzle (a number as a sum to
                              work out, four tiers)
      render/                 LilloMaterials (flat, banded ground, camera-facing badge, a
                              textured model repainted in a team colour) and their shaders,
                              LilloBurst (a cartoon impact: a flash and a spray of stars),
                              LilloSky (a painted sky, ambient light and fog for a 3D world),
                              LilloRibbonTrail (a fading ribbon behind a moving thing, coloured
                              along its length by the game)
      fonts/                  Luckiest Guy (Apache 2.0) and Fredoka (OFL) with their licences,
                              shared by every game
      ui/                     LilloTheme (the two typefaces as TITLE_FONT and BODY_FONT, outlined
                              text, buttons with a lip, cards, an optional illustrated card frame),
                              LilloTexts (the Settings and About words every game shares, in
                              Spanish and English),
                              LilloUnlockRow (a row of choices to earn: padlocks that say how),
                              LilloLevelMap (paged level map with stars and padlocks; a hook
                              dresses each tile),
                              LilloStars, LilloBackdrop (rays, clouds, hills), LilloSticker
                              (a waving soldier or a swaying monster for corners), LilloFx
                              (pop-ins, squishy buttons, rising numbers, confetti), LilloSafeArea,
                              LilloAbout (name, version, credit blocks with links; shrinks to
                              fit), LilloInfoCard (titled sections, each with an optional icon, for How to play), LilloSwatchPicker,
                              LilloFit (a card too big for the screen moves up, then shrinks, or
                              shrinks about its middle),
                              LilloModelStage (an animated 3D character standing in a 2D screen),
                              LilloIconButton (small round drawn icons: gear, sound, muted, info),
                              LilloSecretTaps (taps counted towards a hidden unlock),
                              LilloBack (the Android back button as a ladder of steps; quits
                              on the first screen),
                              LilloColours (ΔE under simulated colour blindness, for palette tests)
                              LilloSkin (glossy 9-slice buttons, panels, ribbons and bars from
                              ui/skins/, tinted to any colour), LilloStatChart (two sides
                              compared stat by stat on glossy bars, with a previewed gain)
                              LilloAudio (effects, looping music and vibration, each with a saved
                              switch; throttles rapid effects; clicks on every button; loads a
                              game's effects by name)
      save/                   LilloSettings (player preferences and progress, kept on the phone;
                              parsed once; `write_all` and `erase` for several keys in one
                              save; an unreadable file is set aside, never overwritten, and
                              read from its `.bak`),
                              LilloDaily (the day number daily content is drawn from)
      platform/               LilloAndroid (the link the game was opened with, sharing text
                              through the share sheet; no plugin, nothing off Android)
      dev/                    LilloCapture (--shot screenshots), LilloArgs (the --name=value
                              options after `--`), keep_animations.gd (import script that
                              drops a model's unused animations)
    tests/                    GUT tests, res://tests/test_*.gd
    tools/lillo_sfx.py        a tiny synthesiser (tones, noise, sequences, loops → WAV) for a
                              game's tools/generate_sounds.py: every sound is ours
  <game>/                     one Godot project per game, laid out as below
```

## A game's layout

The same shape as an app in `apps/` wherever the two overlap (README, DESIGN, OPERATIONS,
`store/`, `tools/`), plus what a Godot project needs:

```
engine/<game>/
  README.md                   what the game is, its status and structure
  DESIGN.md                   palette, type, characters, screens
  OPERATIONS.md               commands to run, test, screenshot, export and release
  engine-profile.py           the Godot modules this game's engine leaves out (slim-engine skill)
  project.godot, export_presets.cfg, main.tscn (league-cards: penalties.tscn)
  main.gd                     entry point (league-cards: penalties.gd): wires game/ and view/, input, back button, options
  game/                       rules without drawing (levels, a run, progress, palette, texts),
                              unit tested
  view/                       drawing: the 3D world and the screens; no rules
  assets/                     what the game loads, for example icons/ (launcher), models/
                              (third-party models listed in models.txt, fetched, not committed;
                              their .import files are), sounds/ (generated by
                              tools/generate_sounds.py, committed), any small free CC0 models
                              committed whole (summandos: weapons/); fonts come from lillo_core
  store/                      play-icon-512.png; raw/, raw-tablet/ and raw-foldable/<locale>/, the
                              screenshots the listing graphics come from; foldable/<locale>/, the
                              foldable cards, uploaded by hand
  play/                       src/main/play/: the generated Play listing graphics (listings/) and
                              the current version's release notes (release-notes/<locale>/)
  release-notes.md            version history, as for an app
  tools/                      game-specific scripts (icon generator, balance report, samples/) and
                              smoke_test.sh: the exported release APK played on the emulator
  tests/                      GUT tests of game/ and of view/'s pure helpers (test_core_link.gd
                              checks the addon link); each cited by openspec/specs/<game>/
  addons/lillo_core           symlink to ../../core/addons/lillo_core
```

## Bought assets

Packs bought from their authors (KayKit Skeletons EXTRA) may be CC0, but they are paid for and
never go in this public repo. They are unpacked in `~/Projects/documentation/assets/<pack>/`;
models.txt names them with a `~/` source, which `scripts/engine-assets.sh` copies in when this
Mac has it and skips elsewhere, where the game draws a free stand-in. CI therefore never sees
them, and the store screenshots are taken on this Mac.

`scripts/check_paid_assets.py` keeps them out, by name (a model with a `~/` source may only be
committed as its `.import`) and by content (`engine/paid-assets.sha256`, the checksum of every
file in every bought pack). It runs in three places: CI's Lint job, the git pre-commit hook
(`git config core.hooksPath .githooks`, once per clone) and a Claude Code PreToolUse hook
(`.claude/settings.json`) before `git add`, `commit`, `push` and `gh pr create`. After buying a
pack, add it to `PAID_PACKS` in the script and run it with `--update`.

## Commands

```bash
scripts/godot.sh --version                                   # pinned Godot, downloaded on first use
scripts/godot.sh --path engine/<game>                        # open a project in the editor
scripts/engine-test.sh engine/core                           # a project's tests, headless
scripts/engine-assets.sh engine/<game>                       # fetch its models (pinned, checksummed)
scripts/engine-shot.sh engine/<game> out.png 3 -- --levels   # screenshot (--landscape, --progress f.cfg)
.venv/bin/python scripts/engine_icon_preview.py engine/<game> out.png   # icon at every size
scripts/engine-template.sh engine/<game>                     # slim engine from its engine-profile.py
scripts/godot-templates.sh                                   # Android export templates (once per machine)
scripts/engine-export.sh [--arm64] engine/<game>             # Android APK
scripts/engine-export.sh --aab engine/<game>                 # Play bundle, through Godot's Gradle build
scripts/engine-release.sh engine/<game>                      # build and upload the bundle from the Mac
                                                             # (clean origin/master; --dry-run: any clean branch)
engine/<game>/tools/smoke_test.sh                            # the exported release APK on the emulator
```

CI's **Engine** workflow runs every project's tests when `engine/`, `scripts/godot.sh` or
`scripts/engine-test.sh` change.

Exporting needs, once per machine, Godot's Android export templates for the pinned version in
Godot's data folder (`scripts/godot-templates.sh` keeps `android_release.apk`, `android_debug.apk`
and `android_source.zip` from the release's `.tpz`, checksum verified), and the Android SDK.
`scripts/engine-export.sh` points Godot at the JDK from `scripts/env.sh` and signs with the
game's upload key when `engine/<game>/keystore.properties` exists (`scripts/new-upload-key.sh
<game>`, [docs/signing.md](../docs/signing.md)), else with Godot's debug key. An APK signed with
one does not install over the other: uninstall first.

The Play bundle (`--aab`) goes through Godot's Gradle build: the script reinstalls the Android
build template in `engine/<game>/android/` (git-ignored), swaps the slim engine into its library
when the game has one, and runs the template's Gradle 8 on a JDK 17 to 23 (`brew install
openjdk@21`, or `ENGINE_JAVA_HOME`): Android Studio's JDK 25 is too new for it.

## Large screens and foldables

From August 2027 Play takes a game's update only if it meets [Tier 3 for games](https://developer.android.com/games/large-screen/tier-3).
Look at a changed screen in its shapes with `scripts/engine-shot.sh --size <W>x<H>`, on the UI's 720-unit
base: `720x720` (1:1), `800x720` and `720x800` (10:9), `960x720` and `720x960` (4:3), `1152x720` and
`720x1152` (16:10); half a split screen adds `900x720`, `720x900`, `1080x720` and `720x1080`. These shots leave a camera's room at the top.

| Guideline | How the games meet it | Still to see on a device |
|---|---|---|
| `Landscape_Display`, `Portrait_Display`, rotation | Every game turns freely and fills the screen both ways; the export declares `resizeableActivity=true` (Godot's `display/window/size/resizable`, on by default) | |
| `Insets_And_Cutouts` | `LilloSafeArea` keeps the HUD clear of cutouts, also after a turn or a resize | Immersive, Godot reports the cutout only: a split screen's or a desktop window's header and a tablet's fixed taskbar are not in its margins |
| `Config_Changes` | Godot's activity takes turns, folds and resizes itself. Its template leaves out the changes of colour mode (two screens of a foldable can differ), text size and touchscreen, and Android would recreate the activity, which ends the game: `scripts/engine_manifest.py` declares them in every Gradle build, the Play bundle's included. An APK from the prebuilt template (`engine-export.sh` without `--aab`, except Putt Dash) lacks them | A game kept through a fold in the middle of play |
| `Multi-Window_Functionality` | The layouts follow the window's size, not the device's; the main screens fit the shapes of a 50/50 split | Touches landing on the buttons in a split |
| `Multi-Resume` | `LilloAudio` pauses the music without the focus; Summandos pauses the run | A game beside another app, focus lost and back |
| Camera, projection | Not used | |

## Rules

- **Reuse first**: anything a second game would need lives in `core/addons/lillo_core` from the
  start, with its tests there; a game links it, never copies it. Core classes take colours and
  callbacks as arguments and never read a game's palette or progress themselves.
- **Rules apart from drawing**: `game/` never touches a node; `view/` never decides an outcome.
- **Upright and turned sideways**: projects use the sensor orientation and `canvas_items` /
  `expand` stretching, so a rotated phone gets a real layout, never a stretched one.
- **New `class_name` scripts need an import** (`scripts/godot.sh --headless --path <project>
  --import`) before other scripts can name them; `engine-test.sh` and `engine-export.sh` do it.
- Godot's `.godot/` cache, exports, GUT and third-party models are git-ignored. Models are pinned
  by URL and SHA-256 in `assets/models/models.txt`; a game still runs without them, drawing
  `LilloFigure` characters instead. The exception is a small free CC0 kit used whole (Kenney's
  blasters in summandos, Kenney's Animated Characters in league-cards), committed with its credit on the About card.
- **Characters from models**: hundreds of skinned characters are too much for a phone, so crowds
  use `LilloPoseBaker` (a few poses, each figure held to a triangle budget) and only the few hero characters
  (leader, boss) play the full animation.
- Upgrading Godot or GUT: change the version and checksums at the top of `scripts/godot.sh` and
  `scripts/godot-templates.sh` (Godot), or `scripts/engine-test.sh` (GUT). A new Godot can
  simplify meshes differently: look at Summandos' squad and skeletons and El Gran Llorón's fans
  again, since their triangle budgets (`SQUAD_TRIANGLES`, `ENEMY_TRIANGLES`, `FAN_TRIANGLES`) sit
  just above a level of this version's simplifier, and a figure that no longer fits drops to the
  next level down.
