# Summandos: operations

Shared engine commands and setup: [engine/OPERATIONS.md](../OPERATIONS.md). Run from the repo root.

```bash
scripts/engine-test.sh engine/summandos                     # tests
engine/summandos/tools/smoke_test.sh                        # release APK played on the emulator (before an upload)
scripts/godot.sh --path engine/summandos                    # open in the editor
scripts/godot.sh --path engine/summandos --print-fps --disable-vsync -- --mode=stress   # performance test (not in the menu; prints draw calls and primitives every 120 frames)
scripts/godot.sh --headless --path engine/summandos --script tools/balance.gd   # difficulty curve
.venv/bin/python engine/summandos/tools/generate_sounds.py  # regenerate effects and music
.venv/bin/python engine/summandos/tools/art/stationery.py   # the screens' paper, buttons and stickers
.venv/bin/python engine/summandos/tools/art/doodles.py      # the crayon drawings
.venv/bin/python engine/summandos/tools/generate_deck.py    # the ruler's digits and grain
/Applications/Blender.app/Contents/MacOS/Blender -b -P engine/summandos/tools/blender/<script>.py   # models: soldiers, hats, sharpener, stationery_bosses, desk
.venv/bin/python scripts/engine_icon_preview.py engine/summandos /tmp/icon.png  # check them
scripts/engine-template.sh engine/summandos                 # slim engine (5 min, once per profile change)
scripts/engine-export.sh --arm64 engine/summandos           # APK for a phone (export/, upload key if keystore.properties exists, else debug key)
```

Every model and picture is made by those scripts and committed; nothing is fetched to build the game.
The one third-party piece is the pencils' skeleton and its clips, from KayKit's Adventurers (CC0): `soldiers.py`
downloads the file from the author's repository, pinned to a commit and checked by SHA-256.

Icons and store graphics (8 phone, 8 tablet and 3 foldable cards and the feature graphic, Spanish
and English):

```bash
engine/summandos/tools/capture_store_screenshots.sh         # store/raw[-tablet]/<locale>/ and the foldable set
engine/summandos/tools/capture_store_screenshots.sh --foldables   # only store/raw-foldable/<locale>/ (3)
.venv/bin/python engine/summandos/tools/generate_store_assets.py   # icons, play/src/main/play/listings/, and store/foldable/<locale>/ to upload by hand (--cards: no icons)
```

Screenshots (`scripts/engine-shot.sh`, add `--landscape` for sideways, `--store` for 1080x2424):

```bash
scripts/engine-shot.sh engine/summandos menu.png 2
scripts/engine-shot.sh --progress engine/summandos/tools/samples/progress-easy.cfg \
  engine/summandos levels.png 2 -- --levels
scripts/engine-shot.sh engine/summandos run.png 2.5 -- --mode=play --autosteer
scripts/engine-shot.sh engine/summandos adult.png 2.5 -- --mode=play --difficulty=adult --level=12
```

Game options after `--`: `--mode=play|stress` starts a run at once, `--difficulty=easy|normal|adult|expert`
and `--level=<n>` pick it, `--autosteer` takes the better gate, `--endless` plays the endless run from `--level`, `--daily` today's daily level, `--levels` opens the level map,
`--palette=sunset|night` overrides the saved choice, `--shot=<png> --after=<s>` saves a
screenshot and quits. `main.gd`'s header lists the rest (`--lang`, `--squad`, `--paused` for any run, `--about`,
`--settings`, `--help-card`, `--colours`, `--leaders`, `--bosses`, `--practice`, `--result` with `--lost` or `--daily`).

## Play Console answers

| Section | Answer |
|---|---|
| Package name | `com.jorgelillo.summandos` (the first release was versionCode 1, version 1.0; later ones are in `release-notes.md`) |
| App or game | Game · category **Casual** · Free · default language Spanish (Spain) |
| Privacy policy | `https://jorgelillo7.github.io/privacy/summandos/` (also linked from the game's About card) |
| App access | All functionality is available without special access |
| Ads | No |
| Content rating | IARC questionnaire, category **Game**. Violence: **yes**, against humans (the questionnaire was answered for the first look, with human soldiers) and against non-humans: today pencils, ink blots and stationery bosses; fantasy, childlike style, unrealistic reactions, often shown from a distance, no blood; the creatures don't act human, no sinister characters, violent sounds or dark settings; no fear content, sex, nudity, language, drugs, alcohol, tobacco or gambling; no purchases; users can't interact, chat or share content; no location shared. Result: PEGI 3 / ESRB Everyone 10+ (Korea 12+) |
| Target audience | 13+ (13–15, 16–17, 18+), as slipper: under-13s bring in the Families policy (more review, its own rules). Appeal to children: say yes only if Play asks about the listing; nothing in it is aimed at children |
| Data safety | **No data collected, no data shared.** No internet permission; the only permission is vibration. Data encrypted in transit: not applicable. Deletion request: not applicable (nothing leaves the phone) |
| Advertising ID | No |
| Government, financial, health, news | No / no financial features / no health features / not a news app |
| Countries | All, like the other apps |
| Store settings | App category **Casual**; tags: up to 5 from Play's list, the closest to casual, arcade, maths and shooting; contact e-mail the developer account's, website `https://jorgelillo7.github.io/` |
| Store listing | `play/src/main/play/listings/<locale>/`: title, short and full description, icon, feature graphic, phone, 7" and 10" tablet screenshots (Spanish and English) |
| Release notes | `play/src/main/play/release-notes/<locale>/default.txt` |

## Release

**The first release, kept as a record: straight to production as a draft** (Play only takes a draft until the app has
been published once; the API cannot create the app, so it is all by hand):

1. Upload key, in your own terminal: `scripts/new-upload-key.sh summandos` (asks for a password,
   writes `engine/summandos/keystore.properties`, git-ignored, and backs the key up to Google
   Drive). Copy the serial and fingerprints into the table below.
2. Signed bundle: `scripts/engine-export.sh --aab engine/summandos`, then
   `scripts/verify-bundle.sh engine/summandos/export/summandos.aab`: the owner `CN=Jorge Lillo`,
   versionCode 1, `android.permission.VIBRATE` only. Smoke test the same build first
   (`engine/summandos/tools/smoke_test.sh`).
3. Play Console → Create app: "Sumandos: suma y dispara", package name
   `com.jorgelillo.summandos` (it can never change), Spanish (Spain), Game, Free. Answer the
   App content forms (table above), pick the countries. The store listing goes from here:
   `./gradlew :engine:summandos:play:publishReleaseListing` (the `play/` module, Gradle Play
   Publisher), the first time with `listings/*/graphics` moved aside, then again with them: Play
   rejects a language's graphics until its listing exists.
4. Production → Create release → upload `summandos.aab` (Play App Signing on), release notes from
   `play/release-notes/` → save as draft → Publishing overview → Send changes for review.
   The review warns of native code without debug symbols (Godot's `.so`): accept it.
5. Android developer verification: Play registers an app it distributes by itself, as it did for
   the Kotlin apps. Only if Play Console raises a task for it, register `com.jorgelillo.summandos`
   with the **app signing key** fingerprint (Protected with Play → Manage Play app signing; docs/publishing-on-google-play.md §0).
6. Later releases: bump `version/code` and `version/name` in `export_presets.cfg`, rewrite
   `play/src/main/play/release-notes/<locale>/default.txt`, add a row to `release-notes.md`, merge,
   run the smoke test, then upload from master on the Mac:

   ```bash
   scripts/engine-release.sh engine/summandos                        # internal testing; --listing, --dry-run
   gh workflow run release.yml -f app=summandos -f action=promote -f track=production
   ```

   The upload stays on the Mac, where the slim engine is built and the game is signed. The
   Release workflow promotes it and publishes the listing (`-f action=listing`), with the same
   production approval as the apps. The script tags the commit `summandos/v<versionCode>`.

Upload key (created 24 Nov 2026 with `scripts/new-upload-key.sh`, see [docs/signing.md](../../docs/signing.md)):

| | |
|---|---|
| File | `~/Projects/documentation/keys/summandos/upload-summandos.jks` (+ Google Drive backup) |
| Alias | `upload` |
| Serial | `3ee65971bab61913` (valid until Apr 2054) |
| SHA-1 | `03:50:CA:63:09:02:76:59:92:D1:BA:B7:14:13:25:AB:9D:73:14:21` |
| SHA-256 | `B2:9B:D4:00:3E:72:A5:B0:7C:68:3C:1C:43:77:43:49:0F:75:1B:F9:84:B3:28:55:11:14:D6:C2:C7:A1:BD:0A` |

Version history: [release-notes.md](release-notes.md).
