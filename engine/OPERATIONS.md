# engine/: operations

What every game shares; each game's own commands are in its `OPERATIONS.md`. Run from the repo root.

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
scripts/engine-beta.sh prepare engine/<game> <version>       # version, checks and smoke test, before the PR
scripts/engine-beta.sh publish engine/<game> <PR>            # merge, upload, open testing
python3 scripts/engine_unused.py engine/<game>               # functions, constants and texts nothing uses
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

## Upgrading Godot or GUT

Change the version and checksums at the top of `scripts/godot.sh` and
`scripts/godot-templates.sh` (Godot), or `scripts/engine-test.sh` (GUT). A new Godot can
simplify meshes differently: look at Summandos' squad and skeletons and El Gran Llorón's fans
again, since their triangle budgets (`SQUAD_TRIANGLES`, `ENEMY_TRIANGLES`, `FAN_TRIANGLES`) sit
just above a level of this version's simplifier, and a figure that no longer fits drops to the
next level down.
