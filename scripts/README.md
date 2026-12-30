# scripts/

Every script of the repo. Each states its contract and flags in its own docstring or
header; this is the index, so you know which one to open. An app's own tools live in
`apps/<app>/tools/` and a game's in `engine/<game>/`, described in their READMEs.

`scripts/check_scripts_index.py`, run by CI's Lint job, fails when a script here is
not in this index or the index names one that is gone. Add the row in the same PR as
the script.

**Runs:** *CI* means a workflow runs it; *hand* means a person or a session runs it;
*library* means other scripts source or import it.

## CI and checks

| Script | What it does | Runs |
|---|---|---|
| `check_specs.py` | Every test a behaviour spec cites exists | CI |
| `check_paid_assets.py` | No file from a bought asset pack is in git, or about to be | CI |
| `check_app_links.py` | Each App Link path on jorgelillo7.github.io is its own folder ending in `/`, so no app catches another page (such as `/privacy/`) | CI |
| `engine_manifest.py` | Declares in a game's Android template the device changes (a fold's colour mode, the text size) that must not restart it | `engine-export.sh` |
| `check_link_targets.py` | Each link a built APK or bundle answers has one component, so Android shows no chooser | `engine-export.sh` |
| `check_registrations.py` | Every app folder is registered where the repo lists apps (Gradle, Release choices, docs, specs) | CI |
| `new_app.py` | Generates a new Compose app from `templates/compose-app/` (module files, tests, listing, docs, spec, Gradle include, Release choice) that builds and passes its tests; CI's New app workflow generates and builds one | hand, CI |
| `check_names.py` | Checks game names (or every technique in a `.gd` file with `--from-gd`) against Pokémon move names and Golden Sun ability names, so a game never reuses one | hand |
| `check_scripts_index.py` | Every `scripts/` folder has a README naming each of its scripts | CI |
| `check_android_env.py` | The local Android setup's health against what the repo says about it, as one table | hand |
| `play_status.py` | Every app's version here next to what each Google Play track holds | CI |
| `play_vitals.py` | Android vitals of every app on Google Play and its memory metrics, as two tables; `--devices` lists the models with the most slow frames | hand |
| `verify-bundle.sh` | Checks a release bundle before it is uploaded to Play | CI |
| `check_page_size.py` | Fails when a bundle's 64-bit native libraries do not support 16 KB pages (Play's rule from February 2027); `verify-bundle.sh` runs it | CI |

## Releasing

| Script | What it does | Runs |
|---|---|---|
| `merge_checked.sh` | Squash-merges a PR only at the head GitHub checked and with every check green, the engine tests too when it touches `engine/` | hand |
| `set-release-secrets.sh` | Puts what the Release workflow needs into GitHub, from this Mac | hand |
| `new-upload-key.sh` | Creates an app's Play upload key outside the repo, and the git-ignored `keystore.properties` | hand |
| `backup-upload-key.sh` | Backs up an app's upload key and its credentials to the Google Drive folder, and verifies the copy | hand |
| `generate-baseline-profiles.sh` | Regenerates an app's baseline profile (or every app's) on the emulator or a phone | hand |
| `project_dir.sh` | Where an app or game lives (`apps/<name>` or `engine/<name>`), for the scripts that need its `keystore.properties` | library |

## Game engine (Godot)

| Script | What it does | Runs |
|---|---|---|
| `godot.sh` | Runs the pinned Godot, downloading it first from the official release, checksum verified | CI |
| `godot-templates.sh` | Installs the pinned Godot's Android export templates, checksum verified | hand |
| `engine-test.sh` | Runs a game's GDScript tests (GUT) headless | CI |
| `engine-export.sh` | Exports a game for Android | hand |
| `engine-release.sh` | Builds a game's signed Play bundle on this Mac and uploads it through its `play/` module | hand |
| `engine-beta.sh` | An engine game's beta: `prepare` raises the version and plays the smoke test, `publish` merges the PR, uploads and promotes to open testing | hand |
| `engine-template.sh` | Builds a game's slim Android release template | hand |
| `engine-shot.sh` | A screenshot of a game drawn by the real renderer on the Mac | hand |
| `engine_capture_lib.sh` | The loop of a game's store-screenshot capture: every device and locale, its raw folder made | library |
| `engine-assets.sh` | Fetches a game's third-party models, each pinned by checksum | hand |
| `engine_board.py` | Several screenshots of an engine game on one board, upright, sideways or both | hand |
| `place_map.py` | A street map with named places marked, to lay a game's maps out as the real town is | hand |
| `commons_refs.py` | Photos of a real place from Wikimedia Commons on one board, to draw a building from | hand |
| `engine_icon_preview.py` | One image to judge a game's launcher icon before a release | hand |
| `engine_profile_check.py` | A game's code uses nothing its engine profile leaves out | hand |
| `engine_unused.py` | Functions, constants and texts of a game that nothing uses | hand |
| `glb_add_animations.py` | Copies named animations from rig `.glb` files into a character that ships without them | hand |

## The emulator and the device

| Script | What it does | Runs |
|---|---|---|
| `emulator.sh` | Starts, stops and prepares the emulator for tests and store screenshots | hand |
| `screenshot.sh` | A screenshot of the connected device, closing "isn't responding" dialogs first | hand |
| `tap-text.sh` | Taps the element whose text, description or test tag matches, instead of coordinates | hand |
| `ui_lib.py` | Drives any app by what is on screen (text, description or test tag) | library |
| `ui_lib.sh` | The shell side of the same: tap, type, swipe and back by text or tag | library |
| `smoke_lib.sh` | A release build's smoke test: install, the app's own steps, crashes and the process checked | library |
| `capture_lib.sh` | The frame of every app's store-screenshot capture: upright, demo status bar, clean install | library |
| `env.sh` | The shared environment for the scripts and for `./gradlew` from a terminal | library |

## Art and the store listing

| Script | What it does | Runs |
|---|---|---|
| `setup-python.sh` | Creates the local `.venv` with what the art and asset generators need | hand |
| `gemini_image.py` | Generates an illustration with Gemini, for game art and store graphics (Android's own key) | hand |
| `art_lib.py` | The shared driver of each app's `tools/art/illustrations.py` | library |
| `icon_lib.py` | The shared part of each app's and engine game's `tools/generate_icon.py` (`write_engine_icon` for a game) | library |
| `store_assets.py` | The Play listing graphics every app shares, from raw emulator screenshots | hand |
| `status_bar_sheet.py` | The status bar of every raw store screenshot of an app on one sheet | hand |

## This Mac

| Script | What it does | Runs |
|---|---|---|
| `update_android_studio.sh` | Updates Android Studio to the latest stable release from Google's list | hand |
