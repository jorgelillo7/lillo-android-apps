# El Gran Llorón: operations

Every command runs from the repo root.

## Tests and checks
```bash
scripts/engine-test.sh engine/league-cards          # GUT tests: shootout, cup, cards, palette, footballer, screens
python3 scripts/engine_profile_check.py engine/league-cards
```

## Balance
```bash
scripts/godot.sh --headless --path engine/league-cards --script res://tools/pen_balance.gd -- --runs=2100
```
- Plays many tournaments with a few made-up players and prints, for each, the first-try win rate per
  round, the shootouts a cup takes and how the kicks end. `random` aims and dives anywhere: it should
  win a quarter-final at the first try about half the time. `corner` is a newcomer who aims at the
  top corners, `sensible` keeps off the posts: the gap between them is what the screen has to teach.
  `bisonte` has El Bisonte from the start and follows his tell; `peeker` reads it and shoots with
  another card, which must not win more.

## Screenshots
```bash
scripts/engine-shot.sh engine/league-cards /tmp/home.png 2.5 -- --me=ruben
scripts/engine-shot.sh --landscape engine/league-cards /tmp/pick.png 3 -- --me=ruben --screen=pick --seed=7
```
- `--me` sets the manager, `--seed` the tournament.
- `--screen=`: `who` (pick a manager), `bracket`, `pack`, `pick` (a card marked, the chart's
  preview), `shoot` (the first kick; `--card=bisonte`
  puts that shooter in the team and chooses it, `--aim=0.6,0.5` shows the circle with a
  finger there), `keep` (the rival's first kick, waiting), `wide` (a shot going past the
  post; try 1.6 to 1.9 seconds), `leave` (the question back asks during a shootout), `end` (a
  lost match), `sudden` (a long sudden death), `duo` and `curtain` (2 players), `about`.

## Icon and Play listing
```bash
.venv/bin/python engine/league-cards/tools/art/icon_from_art.py        # assets/icons/ and store/play-icon-512.png
.venv/bin/python scripts/engine_icon_preview.py engine/league-cards /tmp/icon.png   # check it at every size
engine/league-cards/tools/capture_store_screenshots.sh                 # store/raw{,-tablet}/<locale>/, off-screen and the foldable set
engine/league-cards/tools/capture_store_screenshots.sh --foldables   # only store/raw-foldable/<locale>/ (3)
.venv/bin/python engine/league-cards/tools/generate_store_assets.py    # play/src/main/play/listings/
```
- The icon art is `assets/art/icon.png`, drawn with `scripts/gemini_image.py` (prompt beside it).
- The listing's texts are in `play/src/main/play/listings/<locale>/*.txt`; the game is in Spanish,
  so the English listing shows the Spanish shots and says so.
- Look at the cards at full size (1080x1920) before an upload: reading text must stay sharp.

## Art, sounds and players
```bash
.venv/bin/python engine/league-cards/tools/art/ui_art.py     # stat icons and title banner (Gemini)
.venv/bin/python engine/league-cards/tools/generate_sounds.py   # assets/sounds/*.wav
.venv/bin/python engine/league-cards/tools/generate_kit.py   # kit.png, kit_mask.png, look_mask.png, ball.png
```
- Change the kit, the masks or the ball in `generate_kit.py` and regenerate; never edit the PNGs.
- After changing an asset: `scripts/godot.sh --headless --path engine/league-cards --import`.

## A build for the phone
```bash
scripts/engine-export.sh --arm64 engine/league-cards engine/league-cards/export/league-cards.apk
```
- The build is the Play app (`com.jorgelillo.leaguecards`), signed with the upload key from
  `keystore.properties` (git-ignored). Without the file it is signed with the debug key and
  Android refuses it as an update of the Play version.

## Smoke test (before every upload)
```bash
scripts/emulator.sh start --headless
engine/league-cards/tools/smoke_test.sh          # exports the release APK, plays it, PASSED/FAILED
```
- It installs clean, starts a tournament as Rubén, keeps a card, plays three kicks each, then
  relaunches and plays a 2-player turn through the curtain. It fails on a crash, the process gone
  or any error Godot logs. Taps go by screen fraction (1080x2424, Pixel_9_API_37): when a screen
  moves, update them from its screenshots in `build/smoke-test/league-cards/`.

## Release
```bash
scripts/engine-release.sh engine/league-cards      # from a clean master: internal testing
gh workflow run release.yml -f app=league-cards -f action=promote -f track=production   # waits for approval
gh workflow run release.yml -f app=league-cards -f action=listing -f track=production   # texts and graphics
```
- Bump `version/code` and `version/name` in `export_presets.cfg` (and `config/version` in
  `project.godot`), write `play/src/main/play/release-notes/{es-ES,en-US}/default.txt` and add a row
  to `release-notes.md`.
- It runs on the slim engine once `export/template-release.apk` exists. Build it with
  `scripts/engine-template.sh`, or copy Summandos' build: the profile is the same.
