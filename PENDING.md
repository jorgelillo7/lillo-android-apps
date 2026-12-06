# Pending work

What is still open, one line per item; the detail lives in the linked docs, PRs or `git log`.
Lines go once done. What shipped is in each app's `release-notes.md`.

**👤 you** · **🔨 ready to pick up** · **⏳ waiting on a date or a dependency**

---

| | What | When / waiting on |
|---|---|---|
| ⏳ | **Play's quality thresholds** (memory, code optimisation), enforced from February 2027: run `scripts/play_vitals.py` and compare | January 2027 |
| ⏳ | **Engine games to API 37**: today 36, from Godot 4.7.2's template (checked 2026-12-02: no Godot release targets 37 yet); move to a Godot whose template targets 37, re-export with `--aab`, smoke test | A Godot release targeting 37 · before Play's deadline (summer 2027) |
| 🔨 | **Putt Dash follow-ups**: ~~Blender-made landmarks~~ (in 1.2); Blender-made track pieces (still drawn in code by `view/world.gd`); then `LilloShareCode` and the link plugin move to the core · [docs/plans/minigolf.md](docs/plans/minigolf.md) | After 1.0 |
| 👤 | **Putt Dash 1.2 before upload**: play ice by hand on sierra-1 ("Pista de hielo") and the rail-less coast-2 ("La pasarela") before the first icy day, 16 Dec; ask the group whether every gold time is reachable (the Gold flag needs 18); run `engine/minigolf/tools/smoke_test.sh`, which now opens a challenge link warm, again and cold | Before the 1.2 upload |
| 🔨 | **Putt Dash small ones** (worth low): queue several New! cards when one hole crosses two goals; a ghost past two minutes stops (thin samples or say so); assert mirrored bumpers, movers and props, and pass and play's tie order; `fit` after a screen rebuilt in the same frame; the settings strings into a core `LilloTexts.common` with summandos; `MinigolfDaily.today` → `LilloDaily.today`; with the next game, `LilloArgs` and `LilloAudio.load_effects` · `git show de5c45dc:docs/audit/minigolf.md` | When convenient |
| 🔨 | **Back button on `LilloBack`**: summandos' and minigolf's `main.gd` still write their own `NOTIFICATION_WM_GO_BACK_REQUEST` ladders (they work); move each onto core's `LilloBack` when that file is next touched (league-cards wires it in its own audit PR) | When the file is next touched |
| 🔨 | **Next game**: pull the pin (lava, gold, a trapped hero; its engine profile keeps 2D physics) · [docs/plans/fake-ad-games.md](docs/plans/fake-ad-games.md) | When you want |
| 🔨 | **Smoke flake, Maven Central 429**: parallel Smoke jobs start with no Gradle dependency cache, and Maven Central sometimes refuses one (seen on `compose-group-mapping`); a re-run passes. Fix: let the Smoke job read the cache CI writes on master, or run Smoke on master so setup-gradle saves one; failed log in Smoke run 47558515660, attempt 1 | When it gets in the way |
| 🔨 | **¿Hay jaleo? small ones** (worth low): make the app refuse a feed whose `version` is newer than it reads, with a test (B7; today `OPERATIONS.md` asks for a new file instead); test that Android 12 and older never show the notifications question (S4); `TestStadiumEventsApplication` still starts WorkManager by hand rather than on core's `TestWorkManager` (D16); on Android 11 and older the widget's text colour is fixed when it is drawn, so after a light/dark switch it may not match the background until the next update (up to 30 min): check on an old phone · `git show b2b00017:docs/audit/stadium-events.md` | When stadium-events is next touched |
| ⏳ | **¿Hay jaleo? store captures**: `tools/capture_store_screenshots.sh` uses the Valencia match of 13 Dec 2026, which leaves the feed once past; pick days still in the feed before the next capture | Before the next capture |
| 🔨 | **slipper's run of the day at midnight**: `SlipperViewModel` reads the day once and `SlipperApp` during composition, so a home left open past midnight shows yesterday's until it recomposes (worth low) | When slipper is next touched |
| ⏳ | **More for Christmas** in christmas-countdown: grow the advent pool (activities, songs, public-domain villancicos), never during an Advent in progress | January to November |
