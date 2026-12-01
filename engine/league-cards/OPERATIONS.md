# League Cards 2.0: operations

Every command runs from the repo root.

## Tests and checks
```bash
scripts/engine-test.sh engine/league-cards          # GUT tests (rules, rivals, tournament, codes, palette)
python3 scripts/engine_profile_check.py engine/league-cards
```

## Balance
```bash
scripts/godot.sh --headless --path engine/league-cards --script res://tools/balance.gd -- 300 1 normal,listo
scripts/godot.sh --headless --path engine/league-cards --script res://tools/matchups.gd -- 40
```
- `balance.gd` takes the number of runs, the divisions (`1,3,5`) and the strategies.
- For each strategy it prints the rates of reaching the semis and the final, of winning the
  tournament and of becoming the Gran Llorón. It also prints comebacks (duels won after losing the
  first asalto), the snowball rate (duels won by whoever won the first asalto), asaltos per
  tournament and ticks per asalto.
- Around 300 runs take 5–10 minutes per division. Run divisions in parallel in the background.
- The latest numbers are in `docs/plans/league-cards-2.0.md` § 13.
- `tools/steal_duel.gd` measures the asalto right after a buyout (thief's win rate before and after,
  for six stars); `balance.gd`'s "roba porteros" and "siempre clausula" measure buyouts over
  whole tournaments.

## Icon and Play listing
```bash
.venv/bin/python engine/league-cards/tools/generate_icon.py            # assets/icons/ and store/play-icon-512.png
.venv/bin/python scripts/engine_icon_preview.py engine/league-cards /tmp/icon.png   # check it at every size
engine/league-cards/tools/capture_store_screenshots.sh                 # store/raw/<locale>/, off-screen
.venv/bin/python engine/league-cards/tools/generate_store_assets.py    # play/src/main/play/listings/
```
- The listing's texts are in `play/src/main/play/listings/<locale>/*.txt`; the game is in Spanish,
  so the English listing shows the Spanish shots and says so.
- Look at the cards at full size (1080x1920) before an upload: reading text must stay sharp.

## Screenshots
```bash
scripts/engine-shot.sh --store engine/league-cards out/home.png 1.5 -- --me=fabio
scripts/engine-shot.sh --store engine/league-cards out/who.png 1.5 -- --screen=who
scripts/engine-shot.sh --store engine/league-cards out/shop.png 3.2 -- --demo --seed=6 --me=fabio
scripts/engine-shot.sh --store engine/league-cards out/fight.png 6 -- --demo --seed=6 --me=fabio
scripts/engine-shot.sh --store --progress engine/league-cards/tools/samples/veteran.cfg engine/league-cards out/coach.png 1.5 -- --screen=tutorial --steps=1
```
- `--demo` makes the player's side shop and play by itself, so a time picks a moment.
- `--seed` fixes the tournament and `--level` fixes the division.
- `--screen=tutorial` opens the first tournament's first shop with its walk-through; `--steps=N`
  takes N of its steps (0 the pair, 1 the fusion, 2 the arena).
- Screens that read the save (home, the jornada) take `--progress tools/samples/<file>.cfg`, so a
  shot never depends on the Mac's own save. `tools/sample_jornada.gd` writes one with this week's codes in
  (`scripts/godot.sh --headless --path engine/league-cards --script res://tools/sample_jornada.gd -- /tmp/j.cfg`).

## Sounds
```bash
.venv/bin/python engine/league-cards/tools/generate_sounds.py   # rewrite assets/sounds/*.wav
```

## Players
```bash
.venv/bin/python engine/league-cards/tools/generate_kit.py   # redraw kit.png and kit_mask.png
```
- The model and its clips (Kenney's Animated Characters, CC0) are committed in `assets/players/`.
- Change the kit in `generate_kit.py` and regenerate; never edit the PNGs by hand.

## A build for the phone
```bash
scripts/engine-export.sh --arm64 engine/league-cards engine/league-cards/export/league-cards.apk
```
- The build is the Play app (`com.jorgelillo.leaguecards`), signed with the upload key from
  `keystore.properties` (git-ignored; the same key as the Compose app). It installs over the Play
  version on a phone; without the file it is signed with the debug key and Android refuses it as
  an update.

## Smoke test (before every upload)
```bash
scripts/emulator.sh start
engine/league-cards/tools/smoke_test.sh          # exports the release APK, plays it, PASSED/FAILED
```
- It installs clean, picks Rubén, opens a tournament (the first, so its shop shows the walk-through;
  ¡A LA ARENA! stays where it was and can always be tapped) and plays two asaltos; it fails on a crash, the
  process gone or any error Godot logs. Taps go by screen position (1080x2424, Pixel_9_API_37):
  when a screen moves, update them from its screenshots in `build/smoke-test/league-cards/`.

## Release
```bash
scripts/engine-release.sh engine/league-cards --listing      # from a clean master: internal testing
gh workflow run release.yml -f app=league-cards -f action=promote -f track=production   # waits for approval
```
- Bump `version/code` and `version/name` in `export_presets.cfg` (and `config/version` in
  `project.godot`), write `play/src/main/play/release-notes/{es-ES,en-US}/default.txt` and add a row
  to `release-notes.md`.
- It runs on the slim engine once `export/template-release.apk` exists. Build it with
  `scripts/engine-template.sh`, or copy Summandos' build: the profile is the same.
